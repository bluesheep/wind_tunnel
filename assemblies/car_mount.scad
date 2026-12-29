// ASSEMBLY:    car_mount — clamp + plate + collars on the steel rule, with the rod, screws, foam,
//              a simplified SRWF-6.2 car and the tunnel floor. Never printed.
//              World frame and assembly order: parts/car_mount/common.scad.
//
// MODE "view"     everything
// MODE "fitting"  the same with the support block in, as when a car goes on
// MODE "mount"    the mount without the car
// MODE "section"  cut across at x = 0, seen from upstream: rod, rule, lock screw
// MODE "exploded" every part pulled out along the path it goes in, labelled. (cameras below)
//      "exploded_back" the clamp and rule parts, from the back
// MODE "clash"    must render EMPTY (make clash):
//                   1. fitted: printed parts vs every bought part, the car, the floor, each other
//                   2. on the way in: rule and plate from the far side (+Y), plate screws,
//                      car down with the rod parked in its rear guide, rod forward, lock screw and its key through the skirt gap,
//                      front collar from the front, support block in and out from the near side
// Checked by hand, not here: whether the real car matches the drawings.

MATERIAL = "PLA";
MODE     = "view";   // [view, fitting, mount, section, exploded, exploded_back, clash]

include <../parts/car_mount/common.scad>

$fa = 1;
$fs = 0.4;

FLOOR_T   = 3;       // MDF floor (docs/wind-tunnel.md)
FLOOR_SLOT = [22, 6]; // hole for the rule: NOT measured, only for the picture
KEY_D     = 1.8;     // 1.5 mm hex key, across corners

// Exploded views: how far each part is pulled out (mm). Labels face EX_CAM, the camera's angle.
// The car is left out: it goes on from above, between the foam and the needle.
//   E="openscad --backend=Manifold --render --projection=o --colorscheme=Tomorrow"
//   exploded       from the front: --imgsize=2000,760 --camera=125,0,29,60,0,20,497
//   exploded_back  from the back, clamp and rule only: --imgsize=2000,1100 --camera=0,20,0,60,0,205,400
EX_CAM    = MODE == "exploded_back" ? [60, 0, 205] : [60, 0, 20];
EX_FOAM   = 28;      // foam, up
EX_INS    = 14;      // inserts, out of their holes
EX_RULE   = 45;      // rule, to the far side
EX_PLATE  = 75;      // plate, to the far side
EX_CSK    = 100;     // plate screws, to the far side
EX_LOCK   = 38;      // lock screw, to the near side
EX_ROD    = 25;      // needle's front tip behind the clamp's tail
EX_COLLAR = 15;      // collars, off the needle's end / off the clamp's nose
EX_RULE_L = 60;      // length of rule drawn

module floor_panel() {
    color("#555") difference() {
        translate([-150, -100, -FLOOR_T]) cube([300, 200, FLOOR_T]);
        translate([-FLOOR_SLOT.x / 2, RULE_Y + RULE_T / 2 - FLOOR_SLOT.y / 2, -FLOOR_T - 1])
            cube([FLOOR_SLOT.x, FLOOR_SLOT.y, FLOOR_T + 2]);
    }
}
module key() {
    translate([0, -ROD_D / 2 - LOCK_L, ROD_Z]) rotate([90, 0, 0]) cylinder(d = KEY_D, h = 60);
}
module mount() {
    color("#e8a33c") clamp();
    color("#f2c27a") plate_placed();
    rule_placed(); rod(); plate_screws(); lock_screw(); foam();
    for (i = [0, 1]) collar_placed(i);
}
module printed() { clamp(); plate_placed(); for (i = [0, 1]) collar_placed(i); }

module insert_model() { color("#c9962b") cylinder(d = m_insert_d(SCREW), h = m_insert_l(SCREW)); }
// Label for the point p: a line to the text, d = [right, up] on the picture, in mm.
module tag(s, p, d, size) {
    color("#111") translate(p) rotate(EX_CAM) translate([0, 0, 200]) {
        linear_extrude(0.2) hull() { circle(0.25); translate(d) circle(0.25); }
        translate(d + [d.x < 0 ? -1.5 : 1.5, 0]) linear_extrude(0.2)
            text(s, size = size, halign = d.x < 0 ? "right" : "left", valign = "center");
    }
}
module centre_line(a, b) { color("#888") hull() { translate(a) sphere(0.2); translate(b) sphere(0.2); } }

EX_ROD_X = X_TAIL + EX_ROD;                                 // needle's front tip
EX_REAR  = EX_ROD_X + ROD_L + EX_COLLAR;                    // rear collar
EX_FRONT = X_NOSE - EX_COLLAR - COLLAR_L;                   // front collar
module exploded_clamp() {
    color("#e8a33c") clamp();
    translate([0, 0, EX_FOAM]) foam();
    for (x = [-1, 1] * CL_X) {
        translate([x, SPLIT_Y + EX_INS, CL_Z]) rotate([-90, 0, 0]) insert_model();
        centre_line([x, SPLIT_Y, CL_Z], [x, FAR_Y + EX_CSK, CL_Z]);
    }
    translate([0, NEAR_Y - EX_INS, ROD_Z]) rotate([90, 0, 0]) insert_model();
    centre_line([0, NEAR_Y, ROD_Z], [0, -EX_LOCK - LOCK_L, ROD_Z]);
    translate([0, EX_RULE + RULE_Y, PAD_BOT]) steel_rule(EX_RULE_L);
    color("#f2c27a") translate([0, EX_PLATE, 0]) plate_placed();
    translate([0, EX_CSK, 0]) plate_screws();
    translate([0, -EX_LOCK, 0]) lock_screw();
}
module exploded_needle() {
    translate([EX_ROD_X - ROD_X0, 0, 0]) rod();
    color("#e8a700") for (x = [EX_FRONT, EX_REAR]) translate([x, 0, ROD_Z]) rotate([0, 90, 0]) collar();
    centre_line([EX_FRONT, 0, ROD_Z], [EX_REAR, 0, ROD_Z]);
}

if (MODE == "exploded") {
    exploded_clamp();
    exploded_needle();
    s = 6;
    tag("Foam x4", [X_NOSE + FOAM_SQ, -PAD_W / 2 + 5, PAD_TOP + EX_FOAM], [-22, 12], s);
    tag("Clamp", [X_NOSE + 3, -PAD_W / 2, PAD_BOT - 4], [-22, -22], s);
    tag("Front collar", [EX_FRONT + 2, 0, ROD_Z], [-8, 14], s);
    tag("Lock screw M3x6 grub", [0, -EX_LOCK - LOCK_L, ROD_Z], [14, -26], s);
    tag("M3 insert", [0, NEAR_Y - EX_INS - 5, ROD_Z], [-24, -20], s);
    tag("Steel rule, plain end up", [6, EX_RULE, PAD_BOT - EX_RULE_L + 8], [18, -18], s);
    tag("Plate", [PLATE_HALF - 2, EX_PLATE + FAR_Y, 10], [26, 6], s);
    tag("2x M3x8 countersunk", [CL_X, EX_CSK + FAR_Y, CL_Z], [22, 14], s);
    tag("Knitting needle, 3 x 230", [EX_ROD_X + ROD_L * 0.45, 0, ROD_Z], [14, 24], s);
    tag("Rear collar", [EX_REAR + 2, 0, ROD_Z], [-10, -18], s);
} else if (MODE == "exploded_back") {
    exploded_clamp();
    s = 4;
    tag("Foam x4", [X_NOSE + FOAM_SQ, PAD_W / 2 - 5, PAD_TOP + EX_FOAM], [16, 8], s);
    tag("Clamp", [X_NOSE + 6, SPLIT_Y, PAD_BOT - 5], [18, 2], s);
    tag("Steel rule, plain end up", [-6, EX_RULE + 2, PAD_BOT - EX_RULE_L + 10], [22, -4], s);
    tag("2x M3 insert", [-CL_X, SPLIT_Y + EX_INS + 3, CL_Z], [32, -4], s);
    tag("Plate", [PLATE_HALF - 2, EX_PLATE + FAR_Y, 8], [-18, 4], s);
    tag("2x M3x8 countersunk", [CL_X, EX_CSK + FAR_Y, CL_Z], [-16, -10], s);
    tag("Lock screw M3x6 grub + M3 insert", [0, -EX_LOCK - LOCK_L, ROD_Z], [14, -2], s);
} else if (MODE == "view") {
    mount(); car_placed(); floor_panel();
} else if (MODE == "fitting") {
    mount(); car_placed(); floor_panel(); color("#d9482b") block();
} else if (MODE == "mount") {
    mount();
} else if (MODE == "section") {
    intersection() {
        union() { mount(); car_placed(); floor_panel(); }
        translate([0, -40, -8]) cube([4, 80, 60]);
    }
} else if (MODE == "clash") {
    intersection() { printed(); union() { rule_placed(); rod(); plate_screws(); floor_panel(); car_placed(); } }
    // The lock screw is threaded into the insert: check it only against what it should miss.
    intersection() { union() { lock_screw(); key(); } union() { car_placed(); rule_placed(); floor_panel(); } }
    intersection() { clamp(); plate_placed(); }
    intersection() { rod(); union() { rule_placed(); plate_screws(); car_placed(); } }
    intersection() { rule_placed(); union() { plate_screws(); floor_panel(); } }
    // 2. On the way in
    intersection() { clamp(); sweep([0, 1, 0], 20) { rule_placed(); plate_placed(); plate_screws(); } }
    intersection() { sweep([0, 0, 1], 40, 2) car_placed(); union() { clamp(); plate_placed(); rule_placed(); plate_screws(); foam(); } }
    intersection() { sweep([0, 0, 1], 40, 2) translate([ROD_PARK - ROD_X0, 0, 0]) rod(); union() { clamp(); plate_placed(); rule_placed(); plate_screws(); foam(); } }
    intersection() { sweep([1, 0, 0], ROD_L, 5) rod(); union() { clamp(); plate_placed(); rule_placed(); plate_screws(); car_placed(); } }
    intersection() { sweep([0, -1, 0], 60) lock_screw(); union() { car_placed(); clamp_near(); } }
    // The support block, in place and on its way out with everything else fitted
    intersection() { sweep([0, -1, 0], 80, 2) block(text = false); union() { printed(); rule_placed(); rod(); plate_screws(); lock_screw(); car_placed(); floor_panel(); } }
    intersection() { block(text = false); union() { key(); sweep([0, 0, 1], 40, 2) car_placed(); } }
    intersection() { sweep([-1, 0, 0], 40, 2) collar_placed(0); union() { car_placed(); clamp(); } }
}
// The near half of the clamp away from the lock screw's own insert.
module clamp_near() {
    difference() { clamp(); translate([0, 0, ROD_Z]) rotate([90, 0, 0]) cylinder(d = m_insert_d(SCREW) + 2, h = 50); }
}
