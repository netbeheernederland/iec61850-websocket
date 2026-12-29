# SPDX-FileCopyrightText: 2026 Netbeheer Nederland
# SPDX-License-Identifier: Apache-2.0

import asyncio
from types import SimpleNamespace
from unittest.mock import AsyncMock

import pytest
import websockets

from ws61850.endpoint.active_endpoint import ActiveEndpoint
from ws61850.endpoint.base import WebSocketInfo
from ws61850.endpoint.passive_endpoint import PassiveEndpoint
from ws61850.iec61850.client.request_handling import create_tpaa_associate_request
from ws61850.iec61850.server import iec61850_server as module

REF = "LD0/LLN0.ActualValues"
POWER = SimpleNamespace(
    type="float",
    attr_type=SimpleNamespace(name="float32"),
    mms_value=42.5,
    get_objRef=lambda: "LD0/MMXU1.TotW.mag.f",
)


ASSOCIATE = module.encode_tpaa_message(create_tpaa_associate_request("CP2", 65000))


@pytest.fixture
def server():
    rcb = SimpleNamespace(
        buffered=False,
        client_connection=None,
        dataset_name="LD0/LLN0.Power",
        trg_ops={"dchg": True},
        get_objRef=lambda: REF,
        rpt_id="ActualValues",
        opt_flds={},
        conf_rev=1,
    )
    node = SimpleNamespace(rcbs=[rcb], data_objects=[])
    model = SimpleNamespace(logical_devices=[SimpleNamespace(logical_nodes=[node])])
    server = module.IEC61850Server(model, "CP2")
    server.find_ds_in_tree = lambda ref: SimpleNamespace(
        fcdas=[SimpleNamespace(variable_name="MMXU1.TotW")]
    )
    return server


async def set_urcb(server, session, **values):
    request = (
        "request",
        {"service": ("setURCBValues", {"urcbRef": REF, **values})},
    )
    return await server._report_service.set_urcb_values(
        1, "CP2", request, session, server
    )


@pytest.mark.asyncio
async def test_expired_socket_replaced_once_per_reassociation(server):
    endpoint = ActiveEndpoint()
    endpoint.add_iec61850_server(server)
    peers = asyncio.Queue()

    async def connected(ws):
        await peers.put(ws)
        await ws.wait_closed()

    control = server.server_report_controls[0]
    provider = SimpleNamespace(
        get_access_token=AsyncMock(side_effect=["first", "second", "third"])
    )
    stale = []
    async with websockets.serve(connected, "127.0.0.1", 0) as listener:
        task = asyncio.create_task(
            endpoint.start(
                "127.0.0.1",
                listener.sockets[0].getsockname()[1],
                "CP2",
                credentials_provider=provider,
            )
        )
        try:
            for index, token in enumerate(("first", "second", "third")):
                peer = await asyncio.wait_for(peers.get(), 3)
                assert peer.request.headers["Authorization"] == "Bearer " + token
                await server.check_for_changed_trigger(POWER)
                assert control.rcb.client_connection is None
                await peer.send(ASSOCIATE)
                assert (
                    module.decode_tpaa_message(await asyncio.wait_for(peer.recv(), 3))[
                        0
                    ]
                    == "associate"
                )
                session = endpoint.websocket_info_list[0]
                if index == 0:
                    await set_urcb(server, session, rptEna=True)
                    control.seq_num = 502
                else:
                    assert control.rcb.client_connection is session
                    session.websocket.send = AsyncMock(wraps=session.websocket.send)
                    power = SimpleNamespace(**vars(POWER))
                    power.mms_value += index
                    await server.check_for_changed_trigger(power)
                    kind, body = module.decode_tpaa_message(
                        await asyncio.wait_for(peer.recv(), 3)
                    )
                    assert kind == "unconfirmed"
                    service, report = body["service"]
                    assert service == "report"
                    assert report["sqNum"] == 501 + index
                    (entry,) = report["entry"]["entryData"]
                    assert entry["reasonCode"]["dataChange"]
                    assert entry["value"][0]["data"] == ("float32", 42.5 + index)
                    session.websocket.send.assert_awaited_once()
                    assert control.seq_num == 502 + index
                if index < 2:
                    session.websocket.send = AsyncMock()
                    stale.append(session.websocket.send)
                    await PassiveEndpoint()._close_on_expiry_impl(peer, 0)
                    assert peer.close_code == 4401
            for send in stale:
                send.assert_not_awaited()
        finally:
            task.cancel()
            await asyncio.gather(task, return_exceptions=True)


@pytest.mark.asyncio
async def test_only_authenticated_owner_can_resume_and_disable(server, caplog):
    def session(scope, cp="CP2"):
        info = WebSocketInfo(SimpleNamespace(send=AsyncMock()), "", cp)
        info.report_scope = scope
        return info

    old = session("owner")
    control = server.server_report_controls[0]
    await set_urcb(server, old, rptEna=True)
    old.websocket.send.side_effect = RuntimeError("send failed")
    await server.check_for_changed_trigger(POWER)
    assert "send failed" in caplog.text
    server.detach_reports(old)
    for other in (session(None), session("other"), session("owner", "CP3")):
        await server.handle_request(ASSOCIATE, other.cp, other)
        response, gi = await set_urcb(server, other, gi=True)
        assert response[1]["service"] == ("serviceError", "instanceLockedByOtherClient")
        assert gi is None
        assert control.rcb.client_connection is None
    current = session("owner")
    await server.handle_request(ASSOCIATE, "CP2", current)
    assert control.rcb.client_connection is current
    await set_urcb(server, current, rptEna=False)
    server.detach_reports(current)
    new = session("owner")
    await server.handle_request(ASSOCIATE, "CP2", new)
    await server.check_for_changed_trigger(POWER)
    new.websocket.send.assert_awaited_once()
    assert not control.rptEna
