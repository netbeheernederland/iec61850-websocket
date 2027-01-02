// ============================================================
// Raspberry Pi 5 Extended Case — BODY / TRAY
// ============================================================
//
// Coordinates match the original STL.
// Origin = centre of Pi mounting-hole pattern's Y axis.
// Floor top = z = 0.
//
// This file contains ONLY:
//   - Extended tray/body
//   - Pi standoffs
//   - Pi mounting holes / nut traps
//   - USB / Ethernet / HDMI / USB-C windows
//   - Lid screw bosses
//
// The lid is in a separate file:
//   rpi5_case_lid.scad
// ============================================================

$fn = 48;
eps = 0.01;

// ---------- overall body ----------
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
cav_r  = corner_r - wall;

// ---------- Pi mounting ----------
holes_x = [-39, 19];
holes_y = [-24.5, 24.5];

standoff_r = 3.1;
standoff_h = 2.9;

screw_d = 2.96;

nut_af  = 5.25;
nut_top = 0.1;

pin_pockets = [
    [-39, -18.5],
    [19, 18.5]
];

pin_d = 2.56;

// ---------- lid bosses ----------
boss_d       = 7;
boss_pilot   = 2.8;
boss_inset   = 3;
boss_z_right = 21;


// ============================================================
// HELPERS
// ============================================================

module rrect2(x0, x1, y0, y1, r) {
    hull() {
        translate([x0 + r[0], y0 + r[0]])
            circle(r = max(r[0], 0.001));

        translate([x1 - r[1], y0 + r[1]])
            circle(r = max(r[1], 0.001));

        translate([x1 - r[2], y1 - r[2]])
            circle(r = max(r[2], 0.001));

        translate([x0 + r[3], y1 - r[3]])
            circle(r = max(r[3], 0.001));
    }
}


// ============================================================
// OUTER BODY
// ============================================================

module outer_body() {
    r = corner_r;

    hull() {
        translate([0, 0, z_min])
            linear_extrude(eps)
                rrect2(
                    x_min + edge_ch,
                    x_max - edge_ch,
                    y_min + edge_ch,
                    y_max - edge_ch,
                    [r-edge_ch,r-edge_ch,r-edge_ch,r-edge_ch]
                );

        translate([0, 0, z_min + edge_ch])
            linear_extrude(z_max - z_min - 2*edge_ch)
                rrect2(
                    x_min,
                    x_max,
                    y_min,
                    y_max,
                    [r,r,r,r]
                );

        translate([0, 0, z_max - eps])
            linear_extrude(eps)
                rrect2(
                    x_min + edge_ch,
                    x_max - edge_ch,
                    y_min + edge_ch,
                    y_max - edge_ch,
                    [r-edge_ch,r-edge_ch,r-edge_ch,r-edge_ch]
                );
    }
}


// ============================================================
// CAVITY
// ============================================================

module cavity() {

    translate([0, 0, 0])
        linear_extrude(z_max - edge_ch)
            rrect2(
                cav_x0,
                cav_x1,
                cav_y0,
                cav_y1,
                [cav_r,cav_r,cav_r,cav_r]
            );

    hull() {
        translate([0, 0, z_max - edge_ch - eps])
            linear_extrude(eps)
                rrect2(
                    cav_x0,
                    cav_x1,
                    cav_y0,
                    cav_y1,
                    [cav_r,cav_r,cav_r,cav_r]
                );

        translate([0, 0, z_max])
            linear_extrude(eps)
                rrect2(
                    cav_x0 - edge_ch,
                    cav_x1 + edge_ch,
                    cav_y0 - edge_ch,
                    cav_y1 + edge_ch,
                    [cav_r+edge_ch,cav_r+edge_ch,
                     cav_r+edge_ch,cav_r+edge_ch]
                );
    }

    translate([0, 0, z_max])
        linear_extrude(1)
            rrect2(
                cav_x0 - edge_ch,
                cav_x1 + edge_ch,
                cav_y0 - edge_ch,
                cav_y1 + edge_ch,
                [cav_r+edge_ch,cav_r+edge_ch,
                 cav_r+edge_ch,cav_r+edge_ch]
            );
}


// ============================================================
// WINDOWS
// ============================================================

module window_profile(u0, u1, v0, v1, r) {
    rrect2(u0, u1, v0, v1, r);
}


module window_x(y0, y1, z0, z1, r) {

    translate([cav_x1 - 1, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(25)
                window_profile(
                    y0, y1,
                    z0, z1,
                    r
                );
}


module window_y(x0, x1, z0, z1, r) {

    translate([0, cav_y0 + 1, 0])
        rotate([90, 0, 0])
            linear_extrude(25)
                window_profile(
                    x0, x1,
                    z0, z1,
                    r
                );
}


// ============================================================
// STANDOFFS
// ============================================================

module standoffs() {

    for (x = holes_x, y = holes_y)
        translate([x, y, -eps])
            cylinder(
                r = standoff_r,
                h = standoff_h + eps
            );
}


// ============================================================
// MOUNTING CUTS
// ============================================================

module mount_cuts() {

    for (x = holes_x, y = holes_y)
        translate([x, y, 0]) {

            // Screw hole
            translate([0, 0, -1])
                cylinder(
                    d = screw_d,
                    h = standoff_h + 2
                );

            // Hex nut trap
            translate([0, 0, z_min - 1])
                cylinder(
                    d = nut_af / cos(30),
                    h = nut_top - z_min + 1,
                    $fn = 6
                );
        }

    for (p = pin_pockets)
        translate([p[0], p[1], z_min - 1])
            cylinder(
                d = pin_d,
                h = -0.1 - z_min + 1
            );
}


// ============================================================
// LID SCREW BOSSES
// ============================================================

module lid_bosses() {

    // LEFT PAIR — full height
    for (sy = [-1, 1])
        translate([
            cav_x0 + boss_inset,
            sy < 0
                ? cav_y0 + boss_inset
                : cav_y1 - boss_inset,
            z_min
        ])
            difference() {

                cylinder(
                    d = boss_d,
                    h = z_max - z_min
                );

                translate([
                    0,
                    0,
                    (z_max - z_min) - 8
                ])
                    cylinder(
                        d = boss_pilot,
                        h = 9
                    );
            }


    // RIGHT PAIR — starts above USB windows
    for (sy = [-1, 1])
        translate([
            cav_x1 - boss_inset,
            sy < 0
                ? cav_y0 + boss_inset
                : cav_y1 - boss_inset,
            boss_z_right
        ])
            difference() {

                cylinder(
                    d = boss_d,
                    h = z_max - boss_z_right
                );

                translate([0, 0, 0.5])
                    cylinder(
                        d = boss_pilot,
                        h = (z_max - boss_z_right) + 1
                    );
            }
}


// ============================================================
// WINDOWS
// ============================================================

module right_windows() {

    // Ethernet
    window_x(
        -26.4, -9.2,
        4.5, 19.0,
        [0.4,0.4,0.4,0.4]
    );

    // USB
    window_x(
        -6.38, 8.58,
        5.5, 20.9,
        [0.4,0.4,0.4,0.4]
    );

    // USB
    window_x(
        11.52, 26.48,
        5.5, 20.9,
        [0.4,0.4,0.4,0.4]
    );
}


module front_windows() {

    // USB-C
    window_y(
        -37.44, -25.16,
        2.96, 9.44,
        [2.2,2.2,2.2,2.2]
    );

    // HDMI 0
    window_y(
        -21.74, -11.66,
        2.86, 9.24,
        [2.6,2.6,1.5,1.5]
    );

    // HDMI 1
    window_y(
        -8.34, 1.74,
        2.86, 9.24,
        [2.6,2.6,1.5,1.5]
    );
}


module left_cuts() {
    // Solid -X wall.
}


// ============================================================
// BODY
// ============================================================

module rpi5_case() {

    difference() {

        union() {

            // Main tray
            difference() {
                outer_body();
                cavity();
            }

            // Pi standoffs
            intersection() {
                standoffs();
                outer_body();
            }

            // Lid bosses
            intersection() {
                lid_bosses();
                outer_body();
            }
        }

        // Pi mounting cuts
        mount_cuts();

        // Port windows
        right_windows();
        front_windows();

        // Left wall
        left_cuts();
    }
}


// ============================================================
// EXPORT
// ============================================================

rpi5_case();