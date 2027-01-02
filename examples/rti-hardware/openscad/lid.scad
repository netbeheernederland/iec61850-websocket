// ============================================================
// Raspberry Pi 5 Extended Case — LID
// ============================================================
//
// Separate lid for rpi5_case_body.scad
//
// Coordinates are identical to the body file.
// The lid is modeled with its OUTER FACE at z = 0.
// When assembled:
//     translate([0,0,z_max]) lid();
//
// For STL export, simply render this file by itself.
// ============================================================

$fn = 48;
eps = 0.01;


// ============================================================
// BODY / COORDINATE PARAMETERS
// Keep these synchronized with rpi5_case_body.scad
// ============================================================

grow_left  = 142;
grow_right = 0;
grow_y_neg = 0;
grow_y_pos = 130;

y_min = -32.5 - grow_y_neg;
y_max =  32.5 + grow_y_pos;

x_min = -47 - grow_left;
x_max = 48.6 + grow_right;

z_min = -2.5;
z_max = 47.5;

wall     = 2.5;
corner_r = 5.5;
edge_ch  = 0.5;


// ---------- cavity ----------
cav_x0 = x_min + wall;
cav_x1 = x_max - wall;
cav_y0 = y_min + wall;
cav_y1 = y_max - wall;

cav_r = corner_r - wall;


// ============================================================
// LID PARAMETERS
// ============================================================

lid_th    = 3;
lid_lip_h = 6;
lid_gap   = 0.3;

lid_screw_d  = 3.2;
lid_screw_cs = 6.5;

boss_d     = 7;
boss_inset = 3;


// ============================================================
// SCREEN
// ============================================================

screen_w = 217;
screen_h = 136;

screen_cx = (cav_x0 + cav_x1) / 2;

screen_cy =
    cav_y1 - 3 - screen_h/2;


// ============================================================
// CONTROLS
// ============================================================

// Button row
band_y  = -2;
band_y2 = -19;

btn_d       = 16;
btn_spacing = 30;

btn_cx = -140;
btn_cy = band_y2;


// Potentiometers
pot_hole_d = 6.6;
pot_spacing = 30;

pot_cx = -140;
pot_cy = band_y;

pot_thread_d = 9.5;


// LEDs
led_d       = 5.2;
led_spacing = 14;

led_cx =
    (screen_cx + screen_w/2)
    - 10
    - led_spacing;

led_cy = band_y;


// ============================================================
// HELPERS
// ============================================================

module rrect2(x0, x1, y0, y1, r) {

    hull() {

        translate([
            x0 + r[0],
            y0 + r[0]
        ])
            circle(
                r = max(r[0], 0.001)
            );

        translate([
            x1 - r[1],
            y0 + r[1]
        ])
            circle(
                r = max(r[1], 0.001)
            );

        translate([
            x1 - r[2],
            y1 - r[2]
        ])
            circle(
                r = max(r[2], 0.001)
            );

        translate([
            x0 + r[3],
            y1 - r[3]
        ])
            circle(
                r = max(r[3], 0.001)
            );
    }
}


// ============================================================
// SCREW POSITIONS
// ============================================================

module lid_screw_positions() {

    for (
        sx = [-1, 1],
        sy = [-1, 1]
    )
        translate([
            sx < 0
                ? cav_x0 + boss_inset
                : cav_x1 - boss_inset,

            sy < 0
                ? cav_y0 + boss_inset
                : cav_y1 - boss_inset
        ])
            children();
}


// ============================================================
// LID
// ============================================================

module lid() {

    difference() {

        union() {

            // ------------------------------------------------
            // MAIN LID PLATE
            // ------------------------------------------------

            hull() {

                translate([
                    0,
                    0,
                    -lid_th + edge_ch
                ])
                    linear_extrude(
                        lid_th - edge_ch
                    )
                        rrect2(
                            x_min,
                            x_max,
                            y_min,
                            y_max,
                            [
                                corner_r,
                                corner_r,
                                corner_r,
                                corner_r
                            ]
                        );


                translate([
                    0,
                    0,
                    -lid_th
                ])
                    linear_extrude(
                        edge_ch + eps
                    )
                        rrect2(
                            x_min + edge_ch,
                            x_max - edge_ch,
                            y_min + edge_ch,
                            y_max - edge_ch,
                            [
                                corner_r-edge_ch,
                                corner_r-edge_ch,
                                corner_r-edge_ch,
                                corner_r-edge_ch
                            ]
                        );
            }


            // ------------------------------------------------
            // ALIGNMENT LIP
            // ------------------------------------------------

            lip_t = 3;

            translate([
                0,
                0,
                -lid_th - lid_lip_h
            ])
                linear_extrude(lid_lip_h)
                    difference() {

                        // Outer lip
                        rrect2(
                            cav_x0 + lid_gap,
                            cav_x1 - lid_gap,
                            cav_y0 + lid_gap,
                            cav_y1 - lid_gap,
                            [
                                cav_r-lid_gap,
                                cav_r-lid_gap,
                                cav_r-lid_gap,
                                cav_r-lid_gap
                            ]
                        );

                        // Inner opening
                        rrect2(
                            cav_x0 + lid_gap + 2*lip_t,
                            cav_x1 - lid_gap - 2*lip_t,
                            cav_y0 + lid_gap + 2*lip_t,
                            cav_y1 - lid_gap - 2*lip_t,
                            [
                                cav_r-lid_gap,
                                cav_r-lid_gap,
                                cav_r-lid_gap,
                                cav_r-lid_gap
                            ]
                        );
                    }
        }


        // ====================================================
        // COMPONENT CUTOUTS
        // ====================================================

        translate([0, 0, -1])
            linear_extrude(lid_th + 2)
                union() {

                    // 10.1" touchscreen
                    translate([
                        screen_cx,
                        screen_cy
                    ])
                        square(
                            [screen_w, screen_h],
                            center = true
                        );


                    // Push buttons
                    for (
                        dx = [
                            -btn_spacing/2,
                             btn_spacing/2
                        ]
                    )
                        translate([
                            btn_cx + dx,
                            btn_cy
                        ])
                            square(
                                [btn_d, btn_d],
                                center = true
                            );


                    // Potentiometers
                    for (
                        dx = [
                            -pot_spacing/2,
                             pot_spacing/2
                        ]
                    )
                        translate([
                            pot_cx + dx,
                            pot_cy
                        ])
                            circle(
                                d = pot_hole_d
                            );


                    // LEDs
                    for (
                        i = [-1, 0, 1]
                    )
                        translate([
                            led_cx + i*led_spacing,
                            led_cy
                        ])
                            circle(
                                d = led_d
                            );
                }


        // ====================================================
        // POTENTIOMETER COLLAR POCKETS
        // ====================================================

        for (
            dx = [
                -pot_spacing/2,
                 pot_spacing/2
            ]
        )
            translate([
                pot_cx + dx,
                pot_cy,
                -lid_th + 1.5 - 0.1
            ])
                cylinder(
                    d = pot_thread_d,
                    h = 1.6
                );


        // ====================================================
        // LID SCREW HOLES + COUNTERSINKS
        // ====================================================

        lid_screw_positions() {

            // M3 clearance hole
            translate([
                0,
                0,
                -lid_th - lid_lip_h - 1
            ])
                cylinder(
                    d = lid_screw_d,
                    h = lid_th + lid_lip_h + 2
                );


            // Countersink
            cs_depth =
                (lid_screw_cs - lid_screw_d) / 2;

            translate([
                0,
                0,
                -cs_depth
            ])
                cylinder(
                    d1 = lid_screw_d,
                    d2 = lid_screw_cs,
                    h = cs_depth + 0.01
                );


            // Boss relief through the alignment lip
            translate([
                0,
                0,
                -lid_th - lid_lip_h - 0.5
            ])
                cylinder(
                    d = boss_d + 1.2,
                    h = lid_lip_h + 0.5
                );
        }
    }
}


// ============================================================
// EXPORT
// ============================================================

lid();