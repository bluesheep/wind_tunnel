// site/scad/tunnel.scad — the whole rig, for the pictures on the build guide. Never printed.
//
// Frame: X along the air (left to right, seen from the front), Y away from you, Z up.
// x = 0 is the upstream face of the test section's 2020 frame, y = z = 0 the tunnel's centreline.
//
// Where the numbers come from:
//   original parts   parts/fusion/*.stl. Each keeps the coordinates it was exported in, so
//                    the offsets below are read off the STLs (bolt patterns and faces line up).
//   repo parts       out/site-build/kit_*.stl, exported from parts/*/common.scad by build.py
//   settling chamber the "settling chamber rev 8" drawing (500 x 500 x 350). Panels are
//                    3 mm (order). Rail positions and straightener cell size are for the picture only.
//   fan              ruck data sheet; overall length and foot height from the maker's CAD file
//
// HL picks the stage to colour; everything else goes pale. "all" shows real-life colours.

HL = "all";   // [all, inlet, contraction, frame, panels, exhaust, fan, airspeed, balance, smoke, light]

include <../../lib/vitamins/profile_2020.scad>
include <../../lib/shapes.scad>
use <cartridge.scad>
EPS = 0.01;
function _row(table, key) = table[search([key], table)[0]];

$fa = 3; $fs = 1;

ORIG = "../../parts/fusion/";
KIT  = "../../out/site-build/kit_";

FRAME_L = 500;  // the long rails run full length (photos, and panels ordered at 460)
OPEN_L  = FRAME_L - 40;             // window opening, between the uprights
FLOOR_Z = -290; // everything stands on this line
GRILLE_T = 2;
X_EXH   = FRAME_L + GRILLE_T;       // exhaust chamber flange
EXH_L   = 145;
SPIGOT  = 25;
FAN_L   = 215;                      // spigot face to spigot face
X_FAN   = X_EXH + EXH_L - SPIGOT;   // fan inlet face
BOX_L   = 350;
X_BOX   = -420 - BOX_L;

ACTIVE = "#f7b200";
GHOST  = "#dde2e5";

// alpha < 1 marks clear panels. They are only drawn while their own stage is highlighted:
// anywhere else they would hide what is behind them.
module paint(stage, real, alpha = 1) {
    if (alpha == 1) color(HL == "all" ? real : HL == stage ? ACTIVE : GHOST) children();
    else if (HL == stage) color(ACTIVE, 0.35) children();
}

module rail_x(l) { rotate([90, 0, 90]) translate([0, 10]) linear_extrude(l) profile_2020_2d("vslot"); }
module rail_y(l) { rotate([-90, 0, 0]) translate([0, 10]) linear_extrude(l) profile_2020_2d("vslot"); }
module rail_z(l) { translate([0, 10]) linear_extrude(l) profile_2020_2d("vslot"); }

// ---- Settling chamber: straightener, screens ------------------------------------------------
module box() {
    paint("inlet", "#b9c0c5") for (y = [-1, 1], z = [-1, 1]) translate([X_BOX, y * 260, z * 260]) rail_x(BOX_L);
    paint("inlet", "#b9c0c5") for (x = [X_BOX + 10, -430]) {
        for (y = [-1, 1]) translate([x, y * 260, -250]) rail_z(500);
        for (z = [-1, 1]) translate([x, -250, z * 260]) rail_y(500);
    }
    if (HL != "smoke") paint("inlet", "#8f7f69") {   // panels off to show the rake inside
        translate([X_BOX + 20, -250, 250]) cube([BOX_L - 40, 500, 3]);
        translate([X_BOX + 20, -250, -253]) cube([BOX_L - 40, 500, 3]);
        translate([X_BOX + 20, 250, -250]) cube([BOX_L - 40, 3, 500]);
    }
    // flow straightener: 4 mm Correx strips, 40 mm deep, drawn coarse
    paint("inlet", "#5d6b75") translate([X_BOX + 35, 0, 0]) for (i = [-250 : 20 : 250]) {
        translate([0, i - 0.75, -250]) cube([40, 1.5, 500]);
        translate([0, -250, i - 0.75]) cube([40, 500, 1.5]);
    }
    // one mesh, in a printed cartridge between ramps (position scaled off a photo)
    if (HL != "smoke") paint("inlet", "#a9b4bb") translate([X_BOX + 192, -250, -250]) cube([1, 500, 500]);
    paint("inlet", "#1b1d20") translate([X_BOX + 192, 0, 0]) rings();
    paint("inlet", "#f2f2f0") {
        translate([X_BOX + 185, 0, 0]) front_ramps();
        translate([X_BOX + 199, 0, 0]) rear_ramps();
    }
    paint("inlet", "#cfe8ff", 0.25) translate([X_BOX + 20, -253, -250]) cube([BOX_L - 40, 3, 500]);
    paint("inlet", "#f2f2f0") for (x = [X_BOX, -440], y = [-270, 250])
        translate([x, y, -270]) import(str(ORIG, "chamber_foot.stl"));
}

// ---- Contraction ------------------------------------------------------------------------------
module contraction() {
    paint("contraction", "#f2f2f0") translate([-420, 0, 0]) for (a = [0 : 90 : 270]) rotate([a, 0, 0])
        translate([0, -250, -250]) {
            import(str(ORIG, "inlet_corner.stl"));
            import(str(ORIG, "inlet_middle.stl"));
            import(str(ORIG, "middle_corner.stl"));
        }
    paint("contraction", "#f2f2f0") translate([-420, -250, -250]) import(str(ORIG, "contraction_collar.stl"));
}

// ---- Test section -----------------------------------------------------------------------------
module frame() {
    paint("frame", "#b9c0c5") {
        for (y = [-1, 1], z = [-1, 1]) {
            translate([0, y * 110, z * 110]) rail_x(FRAME_L);
        }
        for (x = [10, FRAME_L - 10]) {
            for (y = [-1, 1]) translate([x, y * 110, -100]) rail_z(200);
            for (z = [-1, 1]) translate([x, -100, z * 110]) rail_y(200);
        }
    }
    paint("frame", "#1b1d20") {
        translate([20, -100, -103]) cube([OPEN_L, 200, 3]);
        translate([20, 100, -100]) cube([OPEN_L, 3, 200]);
    }
    paint("frame", "#f2f2f0") {
        multmatrix([[0, 0, -1, FRAME_L], [1, 0, 0, 120], [0, -1, 0, -120], [0, 0, 0, 1]])
            import(str(ORIG, "chamber_riser.stl"));
        multmatrix([[0, 0, 1, 0], [-1, 0, 0, -120], [0, -1, 0, -120], [0, 0, 0, 1]])
            import(str(ORIG, "chamber_riser.stl"));
    }
}

// Corner frame of the clip: opening is +x +y, outside is +z.
module clips() { for (mx = [0, 1], my = [0, 1])
    translate([OPEN_L * mx, 200 * my, 0]) mirror([mx, 0, 0]) mirror([0, my, 0]) import(str(KIT, "clip.stl")); }
module panel_xy() { cube([OPEN_L, 200, 3]); }
module panels() {
    for (m = [[[1, 0, 0, 20], [0, 0, -1, -100], [0, 1, 0, -100], [0, 0, 0, 1]],     // front
              [[1, 0, 0, 20], [0, 1, 0, -100], [0, 0, 1, 100], [0, 0, 0, 1]]])      // roof
        multmatrix(m) {
            paint("panels", "#e8a33c") clips();
            paint("panels", "#cfe8ff", 0.3) panel_xy();
        }
}

// ---- Exhaust chamber, fan, guard ------------------------------------------------------------------
module exhaust() {
    m = [[0, 1, 0, 0], [-1, 0, 0, 100], [0, 0, 1, -100], [0, 0, 0, 1]];
    paint("exhaust", "#f2f2f0") translate([FRAME_L, 0, 0]) multmatrix(m) import(str(ORIG, "safety_grille.stl"));
    paint("exhaust", "#ffffff") translate([X_EXH, 0, 0]) multmatrix(m) import(str(ORIG, "exhaust_chamber.stl"));
}
module fan() {
    paint("fan", "#33373b") translate([X_FAN, 0, 0]) rotate([0, 90, 0]) {
        difference() {
            union() {
                cylinder(d = 248.9, h = FAN_L);
                translate([0, 0, SPIGOT]) cylinder(d = 263.4, h = FAN_L - 2 * SPIGOT);
            }
            translate([0, 0, -1]) cylinder(d = 243, h = FAN_L + 2);
        }
        translate([0, 0, 70]) cylinder(d = 110, h = 90);
        for (a = [0 : 60 : 300]) rotate(a) translate([0, -2, 90]) cube([122, 4, 40]);
    }
    paint("fan", "#f2c200") for (x = [X_FAN + SPIGOT - 4, X_FAN + FAN_L - SPIGOT - 8])   // part of the fan
        translate([x, 0, 0]) rotate([0, 90, 0]) difference() {
            cylinder(d = 276, h = 12);
            translate([0, 0, -1]) cylinder(d = 262, h = 14);
        }
    paint("fan", "#33373b") {
        translate([X_FAN + FAN_L / 2 - 65, -76, -136.25]) cube([130, 152, 22]);
        translate([X_FAN + 60, -168, -75]) cube([100, 50, 90]);
    }
    paint("fan", "#f2f2f0")
        multmatrix([[0, 0, 1, X_FAN + FAN_L / 2 + 175.31], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
            import(str(ORIG, "fan_stand.stl"));
    paint("fan", "#3a7bc8") translate([X_FAN + FAN_L, 0, 0]) rotate([0, 90, 0]) import(str(KIT, "guard.stl"));
}

// ---- Instruments ------------------------------------------------------------------------------------
module airspeed() { paint("airspeed", "#3a7bc8") translate([FRAME_L - 10, -120, 0]) rotate(180) import(str(KIT, "airspeed.stl")); }
module balance()  { paint("balance", "#3a7bc8") translate([FRAME_L / 2, -120, -120]) import(str(KIT, "balance.stl")); }
module light()    { paint("light", "#3a7bc8") translate([FRAME_L / 2, 110, 120]) import(str(KIT, "light.stl")); }
module smoke()    { paint("smoke", "#3a7bc8") translate([-500, 0, -250]) rotate(-90) import(str(KIT, "rake.stl")); }

box();
if (HL == "smoke") intersection() {   // cut in half to show the rake behind it
    contraction();
    translate([-500, 0, -400]) cube([600, 400, 800]);
} else contraction();
frame();
panels();
exhaust();
fan();
airspeed();
balance();
light();
smoke();
