<!--
SPDX-FileCopyrightText: 2026 Netbeheer Nederland

SPDX-License-Identifier: Apache-2.0
-->

# RTI demo box hardware

The hardware sources of the RTI demo box: a Raspberry Pi 5 in a 3D-printed case, with a 10.1" screen and an IO board
that carries the LEDs, buttons and potentiometers. The [dr_panel](../rti-plugins/dr_panel/README.md) plugin drives the
IO board. The box is optional: the demo also runs without it.

| Folder | Tool | Contents |
|---|---|---|
| [`openscad/`](openscad) | OpenSCAD | The case, with STL exports for printing |
| [`kicad/`](kicad) | KiCad 10 | The IO board: schematic, PCB layout, and Gerber and drill files in `fab/` |

## Case (OpenSCAD)

| File | What it is |
|---|---|
| `body.scad`, `body.stl` | The tray, with the Raspberry Pi 5 standoffs and port openings |
| `lid.scad`, `lid.stl` | The lid, with openings for the screen, 2 buttons, 2 potentiometers and 3 LEDs |
| `full_box.scad`, `full_box.stl` | Tray and lid together, as an exploded view |

The case is about 238 x 195 mm, and 50 mm high without the lid; check that it fits your printer. The lid is fixed with
four M3x8 countersunk screws. Printing and assembly notes are at the end of `full_box.scad`. Each file has its own copy
of the dimensions, so make a change in all three. Check `screen_w` and `screen_h` against your screen before printing.

To export an STL again:

```bash
openscad -o body.stl body.scad
```

## IO board (KiCad)

Open `kicad/project.kicad_pro`. The board plugs onto the Raspberry Pi's 40-pin header.

| Reference | Part | Connected to | Device in `io_config.json` |
|---|---|---|---|
| J1 | 2x20 socket, 2.54 mm | Raspberry Pi header | |
| U1 | MCP3008, DIP-16 | SPI0, CE0 | |
| D1, D2, D3 | LED, 5 mm | GPIO 17, 18, 22 | `led1`, `led2`, `led3` |
| R3, R5, R4 | LED series resistor (220-470 Ω) | D1, D2, D3 to GND | |
| SW2, SW1 | Push button, Omron B3F-40xx footprint | GPIO 4, 23 | `button1`, `button2` |
| RV1, RV2 | Potentiometer (10 kΩ) | MCP3008 CH0, CH1 | `pot1`, `pot2` |
| R7, R6 | Series resistor, value not in the schematic | RV1, RV2 wiper to CH0, CH1 | |
| C3, C2 | Capacitor, value not in the schematic | RV1, RV2 pin 3 to GND | |

The schematic has no component values. The values above are those the
[dr_panel README](../rti-plugins/dr_panel/README.md#hardware-requirements) recommends. The shipped `io_config.json` also
has `button3`, `pot3`, `pot4` and two LCDs, which are not on this board.

### Known issues

Solve these before ordering boards:

- MCP3008 pin 9 (DGND) is not connected. It has to go to GND.
- The board has no outline on `Edge.Cuts`, so the Gerber outline file is empty. A rectangle of about 93.5 x 86.9 mm is
  drawn on the front copper layer instead.
- RV1 and RV2 pin 3 reaches GND only through C3 and C2, so the potentiometers have no direct connection to GND.
