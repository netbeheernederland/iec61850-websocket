// ============================================================
//  Raspberry Pi 5 case (open-top base tray) — EXTENDED
//  Parametric OpenSCAD reconstruction of RPi5_case.stl,
//  with a screw-on lid added.
//
//  Coordinates match the STL exactly (origin = centre of the
//  Pi mounting-hole pattern's Y axis; floor top at z = 0).
//    +X side  : USB-A x4 / Ethernet windows
//    -Y side  : USB-C + 2x micro-HDMI windows
//    -X side  : solid wall (SD/DSI/CSI cuts removed)
//    top (+Z) : closed by the LID (Part 2), 4x M3 CSK screws
//
//  WHAT CHANGED vs. the original STL:
//   - grow_left: the tray is grown on the -X side so the two
//     left corner bosses clear the Pi 5 board outline. The Pi
//     mounting pattern, standoffs and all windows are NOT
//     scaled — the Pi still drops in at the same spot.
//   - 4 corner screw bosses are fused to the walls. The LEFT
//     pair is full height; the RIGHT pair starts above the
//     USB/Ethernet windows (z = 21) so it doesn't block them.
//   - NEW lid(): plate + alignment lip, with relief holes in
//     the lip so it drops over the bosses. 4x M3x8 CSK screws
//     from the top hold it on.
// ============================================================

$fn = 48;
eps = 0.01;

// ---------- overall body ----------
// The Pi corner (+X, -Y) is UNTOUCHED from the original STL:
// grow_right = 0 and grow_y_neg = 0 mean the walls around the
// Pi's ports stay exactly as the original case (thin, flush
// windows). All the extra room for the 10.1" LCD is added on
// the FAR sides: -X and +Y.
grow_left  = 142;   // big empty space on -X
grow_right = 0;     // original +X wall (USB-A / Ethernet)
grow_y_neg = 0;     // original -Y wall
grow_y_pos = 130;   // big empty space on +Y
y_min = -32.5 - grow_y_neg;
y_max =  32.5 + grow_y_pos;

x_min = -47 - grow_left;   x_max = 48.6 + grow_right; // outer X extents
z_min = -2.5;   z_max = 47.5;       // floor underside / top rim
wall     = 2.5;
corner_r = 5.5;                   // outer vertical-corner radius
edge_ch  = 0.5;                   // chamfer on top & bottom outer edges

// cavity (inside faces) — derived from the outer body + wall
cav_x0 = x_min + wall;  cav_x1 = x_max - wall;
cav_y0 = y_min + wall;  cav_y1 = y_max - wall;
cav_r  = corner_r - wall;         // 3.0

// ---------- Pi 5 mounting (NOT scaled — Pi stays put) ----------
holes_x = [-39, 19];              // 58 mm spacing
holes_y = [-24.5, 24.5];          // 49 mm spacing
standoff_r = 3.1;
standoff_h = 2.9;
screw_d    = 2.96;
nut_af     = 5.25;                // hex nut trap, across flats
nut_top    = 0.1;                 // trap ceiling (z)
pin_pockets = [[-39, -18.5], [19, 18.5]];  // small blind pockets in floor
pin_d = 2.56;

// ---------- LID ----------
lid_th     = 3;      // lid plate thickness
lid_lip_h  = 6;      // alignment lip depth into the cavity
lid_gap    = 0.3;     // clearance between lip and cavity walls
lid_screw_d  = 3.2;   // M3 clearance through the lid
lid_screw_cs = 6.5;   // M3 CSK head diameter
boss_d     = 7;       // corner boss diameter
boss_pilot = 2.8;     // M3 self-tapping pilot in the boss
boss_inset = 3;       // boss centre inset from cavity corner
                           // (fuses the boss into both walls)
boss_z_right = 21;    // right bosses start above the USB windows
                           // (window tops are at z = 20.9)

// ---------- LID COMPONENT CUTOUTS ----------
// Positions are in lid coordinates (same origin as the tray).
// Outer ~238 x 195 mm. Layout: ONE horizontal band in the
// strip BELOW the screen, left-aligned like the reference:
//   [BTN][BTN]  [pot][pot]  [LED][LED][LED]
// (2 big 16mm button holes far left, 2 small pot holes next
//  to them, 3 small LED holes in a row to the right)
screen_w = 217;     // 10.1" viewable width  — CHECK YOUR PANEL
screen_h = 136;     // 10.1" viewable height
screen_cx = (cav_x0 + cav_x1)/2;   // centred in the cavity
screen_cy = cav_y1 - 3 - screen_h/2;  // flush to the top rim,
                   // 3mm margin

band_y = -2;         // row 1 (pots + LEDs), pushed further down
band_y2 = -19;       // row 2 (buttons), below the pots — max
                   // depth that keeps the holes inside the rim

btn_d = 16;          // 16mm panel-mount push button
btn_spacing = 30;
btn_cx = -140;       // directly below the pot holes
btn_cy = band_y2;

pot_hole_d  = 6.6;   // 6.35mm D-shaft knob, clearance fit
pot_spacing = 30;
pot_cx = -140;       // under the LEFT side of the LCD
pot_cy = band_y;
pot_thread_d = 9.5;  // outer-face pocket for the pot's collar

led_d = 5.2;         // 5mm LED + clearance
led_spacing = 14;
led_cx = (screen_cx + screen_w/2) - 10 - led_spacing;  // last LED
                   // 10mm inside the LCD's right edge — directly
                   // under the right side of the LCD
led_cy = band_y;

// ============================================================
//  helpers
// ============================================================

// 2D rectangle with an individual radius per corner
// r = [bottom-left, bottom-right, top-right, top-left]
module rrect2(x0, x1, y0, y1, r) {
    hull() {
        translate([x0 + r[0], y0 + r[0]]) circle(r = max(r[0], 0.001));
        translate([x1 - r[1], y0 + r[1]]) circle(r = max(r[1], 0.001));
        translate([x1 - r[2], y1 - r[2]]) circle(r = max(r[2], 0.001));
        translate([x0 + r[3], y1 - r[3]]) circle(r = max(r[3], 0.001));
    }
}

// Outer shell with chamfered top and bottom edges
module outer_body() {
    r = corner_r;
    hull() {
        translate([0, 0, z_min])
            linear_extrude(eps)
                rrect2(x_min + edge_ch, x_max - edge_ch,
                       y_min + edge_ch, y_max - edge_ch, [r-edge_ch,r-edge_ch,r-edge_ch,r-edge_ch]);
        translate([0, 0, z_min + edge_ch])
            linear_extrude(z_max - z_min - 2*edge_ch)
                rrect2(x_min, x_max, y_min, y_max, [r,r,r,r]);
        translate([0, 0, z_max - eps])
            linear_extrude(eps)
                rrect2(x_min + edge_ch, x_max - edge_ch,
                       y_min + edge_ch, y_max - edge_ch, [r-edge_ch,r-edge_ch,r-edge_ch,r-edge_ch]);
    }
}

// Cavity with a small chamfer on the inside top edge
module cavity() {
    translate([0, 0, 0])
        linear_extrude(z_max - edge_ch)
            rrect2(cav_x0, cav_x1, cav_y0, cav_y1, [cav_r,cav_r,cav_r,cav_r]);
    hull() {
        translate([0, 0, z_max - edge_ch - eps])
            linear_extrude(eps)
                rrect2(cav_x0, cav_x1, cav_y0, cav_y1, [cav_r,cav_r,cav_r,cav_r]);
        translate([0, 0, z_max])
            linear_extrude(eps)
                rrect2(cav_x0 - edge_ch, cav_x1 + edge_ch,
                       cav_y0 - edge_ch, cav_y1 + edge_ch,
                       [cav_r+edge_ch,cav_r+edge_ch,cav_r+edge_ch,cav_r+edge_ch]);
    }
    translate([0, 0, z_max]) linear_extrude(1)
        rrect2(cav_x0 - edge_ch, cav_x1 + edge_ch, cav_y0 - edge_ch, cav_y1 + edge_ch,
               [cav_r+edge_ch,cav_r+edge_ch,cav_r+edge_ch,cav_r+edge_ch]);
}

// Window in a wall.  Profile is drawn in (u,v) = (along wall, z),
// then extruded through the wall thickness.
module window_profile(u0, u1, v0, v1, r) {
    rrect2(u0, u1, v0, v1, r);
}

// cut through the +X wall (profile u = Y) — long enough to
// pass through the grown wall at the Pi corner
module window_x(y0, y1, z0, z1, r) {
    translate([cav_x1 - 1, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(25)
                window_profile(y0, y1, z0, z1, r);
}

// cut through the -Y wall (profile u = X)
module window_y(x0, x1, z0, z1, r) {
    translate([0, cav_y0 + 1, 0])
        rotate([90, 0, 0])
            linear_extrude(25)
                window_profile(x0, x1, z0, z1, r);
}

// ============================================================
//  features
// ============================================================

module standoffs() {
    for (x = holes_x, y = holes_y)
        translate([x, y, -eps]) cylinder(r = standoff_r, h = standoff_h + eps);
}

module mount_cuts() {
    for (x = holes_x, y = holes_y) translate([x, y, 0]) {
        // screw hole through standoff
        translate([0, 0, -1]) cylinder(d = screw_d, h = standoff_h + 2);
        // hex nut trap from underneath (corners point along X)
        translate([0, 0, z_min - 1])
            cylinder(d = nut_af / cos(30), h = nut_top - z_min + 1, $fn = 6);
    }
    for (p = pin_pockets)
        translate([p[0], p[1], z_min - 1])
            cylinder(d = pin_d, h = -0.1 - z_min + 1);
}

// ---- corner bosses for the lid screws ----
// Left pair is full height; right pair sits above the
// USB/Ethernet windows (which top out at z = 20.9).
module lid_bosses() {
    // left pair — full height, 8mm pilot drilled from the top
    for (sy = [-1, 1])
        translate([cav_x0 + boss_inset, sy < 0 ? cav_y0 + boss_inset : cav_y1 - boss_inset, z_min])
            difference() {
                cylinder(d = boss_d, h = z_max - z_min);
                translate([0, 0, (z_max - z_min) - 8])
                    cylinder(d = boss_pilot, h = 8 + 1);
            }
    // right pair — starts above the USB windows, pilot drilled
    // from the top, leaving a 0.5mm floor at the boss bottom
    for (sy = [-1, 1])
        translate([cav_x1 - boss_inset, sy < 0 ? cav_y0 + boss_inset : cav_y1 - boss_inset, boss_z_right])
            difference() {
                cylinder(d = boss_d, h = z_max - boss_z_right);
                translate([0, 0, 0.5])
                    cylinder(d = boss_pilot, h = (z_max - boss_z_right) + 1);
            }
}

// boss centres (used by the lid for its holes and reliefs)
module lid_screw_positions() {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx < 0 ? cav_x0 + boss_inset : cav_x1 - boss_inset,
                   sy < 0 ? cav_y0 + boss_inset : cav_y1 - boss_inset])
            children();
}

// +X side: Ethernet + 2 x USB windows  (y-range, z-range)
module right_windows() {
    window_x(-26.4, -9.2, 4.5, 19.0, [0.4,0.4,0.4,0.4]);   // Ethernet
    window_x(-6.38,  8.58, 5.5, 20.9, [0.4,0.4,0.4,0.4]);  // USB
    window_x(11.52, 26.48, 5.5, 20.9, [0.4,0.4,0.4,0.4]);  // USB
}

// -Y side: USB-C power + 2x micro-HDMI — EXACT original
// RPi5_case.stl values, so the Pi corner looks identical to
// the default Raspberry Pi 5 case
module front_windows() {
    window_y(-37.44, -25.16, 2.96, 9.44, [2.2,2.2,2.2,2.2]);   // USB-C
    window_y(-21.74, -11.66, 2.86, 9.24, [2.6,2.6,1.5,1.5]);   // HDMI 0
    window_y( -8.34,   1.74, 2.86, 9.24, [2.6,2.6,1.5,1.5]);   // HDMI 1
}

// -X side: no cutouts — the SD-card slot, DSI/CSI slot and the
// small chamfered slot were REMOVED. The -X wall is solid;
// the SD card / camera / display cables are accessed by
// removing the lid.
module left_cuts() {
}
// NOTE: the original also has a print-in-place power button at
// y = -11.1..-8.1 (z -2.5..6.9), outlined by 0.1 mm gaps. It is
// solid wall in this reconstruction.

// ============================================================
//  PART 1 — extended tray with corner bosses
// ============================================================

module rpi5_case() {
    difference() {
        union() {
            difference() {
                outer_body();
                cavity();
            }
            intersection() {          // keep standoffs inside the cavity
                standoffs();
                outer_body();
            }
            intersection() {          // bosses stay inside the walls
                lid_bosses();
                outer_body();
            }
        }
        mount_cuts();
        right_windows();
        front_windows();
        left_cuts();
    }
}

// ============================================================
//  PART 2 — LID
//  Built with outer face at z = 0, lip hanging down.
//  In the assembled position it sits at z = z_max.
// ============================================================

module lid() {
    difference() {
        union() {
            // Plate (chamfered top edge to match the tray rim)
            hull() {
                translate([0, 0, -lid_th + edge_ch])
                    linear_extrude(lid_th - edge_ch)
                        rrect2(x_min, x_max, y_min, y_max,
                               [corner_r,corner_r,corner_r,corner_r]);
                translate([0, 0, -lid_th])
                    linear_extrude(edge_ch + eps)
                        rrect2(x_min + edge_ch, x_max - edge_ch,
                               y_min + edge_ch, y_max - edge_ch,
                               [corner_r-edge_ch,corner_r-edge_ch,corner_r-edge_ch,corner_r-edge_ch]);
            }
            // Alignment lip into the cavity — a 3mm RING around
            // the cavity mouth (open centre, so it doesn't sit
            // on the Pi / cooler and wiring stays visible).
            // No clearance pockets needed: the button/pot
            // columns sit in the side strips and the LED row
            // at y = -8, all clear of the 6mm ring band.
            lip_t = 3;
            translate([0, 0, -lid_th - lid_lip_h])
                linear_extrude(lid_lip_h)
                    difference() {
                        rrect2(cav_x0 + lid_gap, cav_x1 - lid_gap,
                               cav_y0 + lid_gap, cav_y1 - lid_gap,
                               [cav_r-lid_gap,cav_r-lid_gap,cav_r-lid_gap,cav_r-lid_gap]);
                        rrect2(cav_x0 + lid_gap + 2*lip_t, cav_x1 - lid_gap - 2*lip_t,
                               cav_y0 + lid_gap + 2*lip_t, cav_y1 - lid_gap - 2*lip_t,
                               [cav_r-lid_gap,cav_r-lid_gap,cav_r-lid_gap,cav_r-lid_gap]);
                    }
        }

        // --- component cutouts through the PLATE only ---
        translate([0, 0, -1])
            linear_extrude(lid_th + 2)
                union() {
                    // 10.1" touchscreen cutout
                    translate([screen_cx, screen_cy])
                        square([screen_w, screen_h], center = true);
                    // 2 push-button holes (square, below the pots)
                    for (dx = [-btn_spacing/2, btn_spacing/2])
                        translate([btn_cx + dx, btn_cy])
                            square([btn_d, btn_d], center = true);
                    // 2 potentiometer shaft holes (next to buttons)
                    for (dx = [-pot_spacing/2, pot_spacing/2])
                        translate([pot_cx + dx, pot_cy])
                            circle(d = pot_hole_d);
                    // 3 LEDs in a horizontal row (right of the pots)
                    for (i = [-1, 0, 1])
                        translate([led_cx + i*led_spacing, led_cy])
                            circle(d = led_d);
                };

        // Pot thread collar pockets on the outer face
        for (dx = [-pot_spacing/2, pot_spacing/2])
            translate([pot_cx + dx, pot_cy, -lid_th + 1.5 - 0.1])
                cylinder(d = pot_thread_d, h = 1.6);

        lid_screw_positions() {
            // M3 clearance through plate + lip, countersunk from top
            translate([0, 0, -lid_th - lid_lip_h - 1])
                cylinder(d = lid_screw_d, h = lid_th + lid_lip_h + 2);
            cs_depth = (lid_screw_cs - lid_screw_d)/2;
            translate([0, 0, -cs_depth])
                cylinder(d1 = lid_screw_d, d2 = lid_screw_cs, h = cs_depth + 0.01);
            // Relief hole in the LIP ONLY so it drops over the bosses
            translate([0, 0, -lid_th - lid_lip_h - 0.5])
                cylinder(d = boss_d + 1.2, h = lid_lip_h + 0.5);
        }
    }
}

// ============================================================
//  PREVIEW / EXPORT
//  To export an STL, comment out the other part's call.
// ============================================================

explode = 15;

rpi5_case();
translate([0, 0, z_max + explode]) lid();   // assembled: translate([0,0,z_max]) lid();

// ============================================================
//  PRINTING / ASSEMBLY NOTES
//  - Tray: print floor down, no supports.
//  - Lid: print outer-face down; the lip prints in the air only
//    over the boss relief holes — enable supports for the lip,
//    or set lid_lip_h = 0 and rely on the screws alone.
//  - 4x M3x8 countersunk screws hold the lid (about 5 mm thread
//    engagement in the bosses). For repeated opening, drill the
//    pilots out to 3.2 and add M3 brass heat-set inserts.
//  - grow_left/grow_y_pos enlarge the tray on the -X and +Y
//    sides only; the Pi corner (+X,-Y) stays original.
// ============================================================