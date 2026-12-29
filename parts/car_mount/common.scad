// parts/car_mount/common.scad — shared geometry for the car mount on the balance's sting.
// Included by parts/car_mount_*.scad and assemblies/car_mount.scad.
//
// The sting is a 200 mm steel rule, edge-on to the wind, up through the chamber floor. A slim
// aerofoil clamp grips its plain top end. A 3 mm rod (a knitting needle) runs through both of the car's
// tether guides and through the clamp, so nothing is glued to, or cut into, the car.
//
// World frame: +X downstream (to the RIGHT seen from the front of the rig), +Y away from the
// viewer, z = 0 the tunnel floor. x = 0 is the rule's centre, the clamp's lock screw, and the
// middle of the gap in the car's skirts. The car's centreline is y = 0.
//
// The parts:
//   clamp    pad on top, aerofoil body below it. The rod runs through at y = 0. The rule lies
//            in a shallow recess on the far (+Y) side, a thin wall away from the rod.
//            A funnel at the tail guides the rod in from behind.
//   block    fitting aid, NOT there during a run: a flat fork that slides in from the near side
//            under the clamp. Pushes down go through it into the floor, not the lift cell. Its two
//            end stops take pushes along the tunnel, not the drag cell, while its tab is held down.
//            It is also the gauge for the rule's height.
//   plate    closes the far side: two countersunk screws squeeze the rule against the clamp.
//   collar   TPU ring that grips the rod, one outside each tether guide (print 2).
//   foam     4 small pieces of 1.5-2 mm soft foam at the pad's corners, squeezed to FOAM_FIT: all
//            that touches the body. They push the car up until the needle bears on the bottom of both
//            guide holes, which takes out the slack. NOT one full-size piece: that could push 0.3 kg
//            (soft foam) to 2.5 kg (sponge tape) up on the guides, which are tested to only 200-300 g.
//            Trim on a kitchen scale: all 4 pressed to 1 mm should read FOAM_PUSH.
//
// Assembly order. Every part goes in along a straight path; `make clash` sweeps each one.
//   1. Press the 3 M3 inserts into the clamp: 2 in the recessed (far) side, 1 in the near side.
//      Trim the 4 foam pieces on a scale, then stick them on the pad.
//   2. Rule, plain end up, into the recess until its end meets the pad. Plate on, 2x M3x8 csk.
//      Block on the floor, fork round the rule. Set the rule's height so the clamp just rests on it.
//   For each car, block in:
//   3. One collar on the rod, near its rear end. Rod's front tip through the rear guide from
//      behind, stopping short of the clamp. Lower the car onto the foam, nose upstream.
//   4. Push the rod forward through the clamp and the front guide, pressing the car down lightly
//      on the foam. Centre it under the car, rear collar up to the rear guide.
//   5. Tighten the lock screw (M3x6 grub, left in the clamp between cars) onto the rod, with a
//      1.5 mm hex key through the gap in the near skirt.
//   6. Second collar onto the front end of the rod, up to the front guide.
//   7. PULL THE BLOCK OUT towards the near side, under the skirts. Zero the balance.
//
// What holds what:
//   Clamp on rule   down: the rule's end against the pad. Fore and aft: the recess's edges.
//                   Sideways: clamp and plate. UP: GRIP ONLY, the user's choice (2026-12-28);
//                   PLA creeps, so re-tighten the 2 screws about a week after fitting, and
//                   check them before each session.
//   Rod in clamp    up, down, sideways: its hole. Along: the lock screw.
//   Car on rod      up, sideways, pitch, yaw: the rod through both guides. Down and roll: the
//                   pad on the flat underside. Aft (drag): rear guide on the rear collar.
//                   Forward: front guide on the front collar. The collars grip by squeeze only.

include <../../lib/all.scad>
include <../../lib/vitamins/fasteners.scad>
include <../../lib/vitamins/steel_rule.scad>
include <../../lib/vitamins/stem_car.scad>

// ---- Choices ------------------------------------------------------------------------
CLAMP_MATERIAL = "PLA";   // user's choice, 2026-12-29, over PETG (AGENTS.md section 3: constant load)
METAL_FIT   = "slide";    // needle and rule in the clamp: true-size metal, so "tight" (PLA 0.05) is too snug
WHEEL_LIFT  = 1.0;        // wheels off the floor: if they touch, the floor carries load
FLOOR_CLR   = 2.0;        // clamp bottom above the floor
ROD_D       = 3.0;        // steel rod (guide holes are 3.5-6 mm by regulation T6.2 / D9.2)
ROD_L       = 230;        // the user's double-ended 3 mm knitting needle, uncut
SCREW       = "M3";
SCREW_L     = 8;          // plate screws, M3x8 csk

PAD_T       = 2.4;        // pad thickness
PAD_W       = 20;         // pad width: the roll stop
PAD_R       = 6;          // pad corner radius
FOAM_FIT    = 1.0;        // foam thickness once squeezed
FOAM_SQ     = 8;          // foam pieces, starting size (square): trim to FOAM_PUSH
FOAM_PUSH   = [100, 150]; // grams, all 4 pieces at FOAM_FIT: a 50 g car plus 50-100 g on the guides

BODY_NOSE   = 8;          // aerofoil nose length ahead of the flat middle
BODY_TAIL   = 18;         // tail length behind it
TAIL_WALL   = 0.9;        // round the rod where it leaves the tail
ROD_WALL    = 0.9;        // rod hole to the rule: 2 lines. Without it the hole opens into the
                          // recess and leaves a strip printed in mid-air
RECESS      = 0.3;        // rule's recess: under RULE_T, so the plate squeezes the rule
PLATE_T     = 2.6;        // plate thickness
PLATE_HALF  = 15.2;       // plate pocket, half length
CL_X        = 11.2;       // plate screws, either side of the rule
CL_UP       = 4.7;        // plate screws above the rod centre
LOCK_L      = 6;          // lock screw, M3x6 grub, flat point: ends flush with the clamp's side
FUNNEL_D    = 6.0;        // mouth of the rod hole at the tail
FUNNEL_L    = 5.0;        // funnel length
LOCK_WALL   = 0.4;        // lock insert's inner end to the rod hole

COLLAR_OD   = 6.0;
COLLAR_L    = 5.0;
COLLAR_SQZ  = 0.4;        // TPU bore printed this much smaller than the rod: grips 50 g or more (2026-12-29)

BLK_STOP_H  = 1.2;        // end stops above the clamp's bottom; must pass under the car's skirts
BLK_STOP_W  = 4;          // end stops, along the tunnel
BLK_STOP_Y  = [-8, 6];    // end stops, across: inside the car's channel
BLK_FAR_Y   = 8;          // fork's tips
BLK_RULE_CLR = 1.0;       // fork to the rule: it must not touch, the end stops do the work
BLK_TAB_Y   = -66;        // outer end of the tab, clear of the car's side
BLK_GRIP    = [4, 4.4];   // ridge to pull on: width, height above the floor (hex key passes over it)
BLK_R       = 2;          // corner radius
BLK_TEXT    = 6;          // engraved text size

// ---- Heights ------------------------------------------------------------------------
UNDER_Z  = WHEEL_LIFT + CAR_UNDER;                               // car's underside
PAD_TOP  = UNDER_Z - FOAM_FIT;
PAD_BOT  = PAD_TOP - PAD_T;                                      // the rule's end stops here
// The foam lifts the car until the guides' lower edges bear on the rod: no slack.
ROD_Z    = WHEEL_LIFT + GUIDE_Z - (GUIDE_BORE - ROD_D) / 2;
CL_Z     = ROD_Z + CL_UP;

// ---- Across the car (Y) ---------------------------------------------------------------
ROD_HOLE = ROD_D + 2 * gap(METAL_FIT, CLAMP_MATERIAL);           // true size once printed
RULE_Y   = ROD_HOLE / 2 + ROD_WALL;                              // rule's near face
SPLIT_Y  = RULE_Y + RECESS;                                      // clamp face under the plate
PLATE_Y  = RULE_Y + RULE_T;                                      // plate's inner face
FAR_Y    = PLATE_Y + PLATE_T;
NEAR_Y   = -(ROD_HOLE / 2 + LOCK_WALL + m_insert_l(SCREW));
MID_Y    = (FAR_Y + NEAR_Y) / 2;
HALF_W   = (FAR_Y - NEAR_Y) / 2;
INS_EXTRA = 0.5;                                                 // plate insert holes, past the insert

// ---- Along the car (X) ------------------------------------------------------------------
X_NOSE   = -PLATE_HALF - BODY_NOSE;
X_TAIL   = PLATE_HALF + BODY_TAIL;
TAIL_HALF = FUNNEL_D / 2 + TAIL_WALL;                            // half width of the flat tail end
CAR_X    = -(CAR_GAP[0] + CAR_GAP[1]) / 2;                       // front axle's place in the world
PLATE_G  = gap("slide", CLAMP_MATERIAL);
PLATE_L  = 2 * (PLATE_HALF - PLATE_G);
PLATE_H  = PAD_BOT - PLATE_G - FLOOR_CLR;
ROD_X0   = CAR_X + (CAR_NOSE + CAR_TAIL) / 2 - ROD_L / 2;           // centred under the car
ROD_PARK = X_TAIL + 1;                                           // front tip, while the car goes down

assert(TAIL_HALF <= ROD_Z - FLOOR_CLR + EPS, "Funnel breaks through the clamp's bottom");
assert(FLOOR_CLR + BLK_STOP_H < WHEEL_LIFT + CAR_SKIRT_Z - 0.2, "Block's end stops hit the car's skirts");
assert(RECESS < RULE_T - 0.1, "Recess too deep: the plate would meet the clamp, not the rule");
assert(ROD_D < GUIDE_BORE, "Rod does not fit the tether guides");
assert(FLOOR_CLR + 1.6 <= ROD_Z - m_insert_d(SCREW) / 2, "Under 1.6 mm below the lock insert");
assert(CL_UP >= ROD_HOLE / 2 + m_insert_d(SCREW) / 2 + 0.9, "Plate inserts too close to the rod hole");
assert(CL_Z + m_csk_d(SCREW) / 2 < FLOOR_CLR + PLATE_H, "Countersink breaks out of the plate's top");
assert(PAD_BOT - CL_Z - m_insert_d(SCREW) / 2 >= 1.2, "Plate inserts too close to the pad");
assert(CL_X - m_insert_d(SCREW) / 2 - 0.5 >= RULE_W / 2 + gap(METAL_FIT, CLAMP_MATERIAL) + 0.5,
       "Plate inserts too close to the rule's recess: melted plastic would get under the rule");
assert(CL_X + m_csk_d(SCREW) / 2 < PLATE_L / 2, "Countersink breaks out of the plate's end");
assert(FAR_Y - SCREW_L > SPLIT_Y - m_insert_l(SCREW) - INS_EXTRA, "Plate screws bottom out");
assert(SPLIT_Y - m_insert_l(SCREW) - INS_EXTRA - NEAR_Y >= 1.6, "Plate insert holes too near the near face");
assert(in_list(SCREW, STOCK_GRUBS), "Grub screw not in stock (lib/fit.scad STOCK_GRUBS)");
assert(ROD_D / 2 + LOCK_L <= -NEAR_Y, "Lock screw sticks out of the clamp's side");
assert(ROD_D / 2 + LOCK_L - ROD_HOLE / 2 - LOCK_WALL >= 3, "Lock screw has under 3 mm of thread in the insert");
assert(PAD_W / 2 < CAR_CHANNEL / 2, "Pad wider than the car's channel");
assert(ROD_L > GUIDE_X[1] - GUIDE_X[0] + GUIDE_T + 2 * COLLAR_L, "Rod too short for both collars");
assert(ROD_X0 > CAR_X + CAR_NOSE + 3 && ROD_X0 + ROD_L < CAR_X + CAR_TAIL - 3,
       "Rod sticks out past the car's nose or tail");
assert(COLLAR_OD > GUIDE_BORE + 1, "Collar would pull through the guide");

// ---- Clamp (world position) ---------------------------------------------------------------
module body_2d() {
    hull() {
        translate([-PLATE_HALF, MID_Y]) intersection() {
            scale([BODY_NOSE / HALF_W, 1]) circle(HALF_W);
            translate([-BODY_NOSE, -HALF_W]) square([BODY_NOSE + EPS, 2 * HALF_W]);
        }
        translate([0, MID_Y]) square([2 * PLATE_HALF, 2 * HALF_W], center = true);
        translate([X_TAIL - 1, -TAIL_HALF]) square([1, 2 * TAIL_HALF]);
    }
}

module pad_2d() {
    translate([X_NOSE, -PAD_W / 2]) rrect2d([X_TAIL - X_NOSE, PAD_W], PAD_R);
}

module _rule_recess() {
    w = RULE_W + 2 * gap(METAL_FIT, CLAMP_MATERIAL);
    translate([-w / 2, RULE_Y, FLOOR_CLR - 1]) cube([w, HALF_W * 2, PAD_BOT - FLOOR_CLR + 1]);
}

module clamp() {
    difference() {
        union() {
            translate([0, 0, PAD_BOT]) linear_extrude(PAD_T) pad_2d();
            translate([0, 0, FLOOR_CLR]) linear_extrude(PAD_BOT - FLOOR_CLR + EPS) body_2d();
        }
        translate([-PLATE_HALF, SPLIT_Y, FLOOR_CLR - 1])                       // plate pocket
            cube([2 * PLATE_HALF, HALF_W * 2, PAD_BOT - FLOOR_CLR + 1]);
        _rule_recess();
        // Printed upside down, so the teardrops point down here.
        translate([(X_NOSE + X_TAIL) / 2, 0, ROD_Z]) mirror([0, 0, 1])
            hole_horiz(ROD_HOLE, X_TAIL - X_NOSE + 2);
        translate([X_TAIL, 0, ROD_Z]) mirror([0, 0, 1]) hull() {                // funnel
            translate([-FUNNEL_L, 0, 0]) hole_horiz(ROD_HOLE, EPS);
            hole_horiz(FUNNEL_D - (hole_d(0, CLAMP_MATERIAL)), 2 * EPS);   // no shrink allowance: wall comes first
        }
        for (x = [-1, 1] * CL_X) translate([x, SPLIT_Y, CL_Z]) mirror([0, 0, 1])
            rotate([0, 0, 90]) insert_hole_horiz(SCREW, extra_depth = INS_EXTRA);
        translate([0, NEAR_Y, ROD_Z]) mirror([0, 0, 1])
            rotate([0, 0, -90]) insert_hole_horiz(SCREW, extra_depth = LOCK_WALL + 0.5);
    }
}

// ---- Plate: print frame (inner face on z = 0) and its place in the world ---------------------
module plate() {
    difference() {
        translate([-PLATE_L / 2, 0, 0]) rbox([PLATE_L, PLATE_H, PLATE_T], r = 0.5);
        for (x = [-1, 1] * CL_X) translate([x, FLOOR_CLR + PLATE_H - CL_Z, 0])
            screw_hole(SCREW, PLATE_T, head = "csk");
    }
}
module plate_placed() {
    translate([0, PLATE_Y, FLOOR_CLR + PLATE_H]) rotate([-90, 0, 0]) plate();
}

// ---- Collar: fitted shape, or as printed (bore smaller by the squeeze) -------------------------
module collar(printed = false) {
    difference() {
        cylinder(d = COLLAR_OD, h = COLLAR_L);
        translate([0, 0, -1]) cylinder(d = ROD_D - (printed ? COLLAR_SQZ : 0), h = COLLAR_L + 2);
    }
}

// ---- Support block: print frame = its place in the world (z = 0 on the floor) --------------------
BLK_GAP = gap("loose", CLAMP_MATERIAL);
BLK_X0  = X_NOSE - BLK_GAP - BLK_STOP_W;
BLK_X1  = X_TAIL + BLK_GAP + BLK_STOP_W;
module block(text = true) {                                       // text = false: faster sweeps
    w = RULE_W / 2 + BLK_RULE_CLR;
    difference() {
        union() {
            translate([BLK_X0, BLK_TAB_Y, 0]) rbox([BLK_X1 - BLK_X0, BLK_FAR_Y - BLK_TAB_Y, FLOOR_CLR], r = BLK_R);
            for (x = [BLK_X0, BLK_X1 - BLK_STOP_W]) translate([x, BLK_STOP_Y[0], FLOOR_CLR - EPS])
                cube([BLK_STOP_W, BLK_STOP_Y[1] - BLK_STOP_Y[0], BLK_STOP_H + EPS]);
            translate([BLK_X0, BLK_TAB_Y, 0]) rbox([BLK_X1 - BLK_X0, BLK_GRIP[0], BLK_GRIP[1]], r = BLK_GRIP[0] / 2 - EPS);
        }
        translate([-w, RULE_Y - BLK_RULE_CLR, -1]) cube([2 * w, BLK_FAR_Y, FLOOR_CLR + 2]);      // fork
        if (text) translate([(BLK_X0 + BLK_X1) / 2, BLK_TAB_Y + BLK_GRIP[0] + 12, FLOOR_CLR]) label("REMOVE", BLK_TEXT);
        if (text) translate([(BLK_X0 + BLK_X1) / 2, BLK_TAB_Y + BLK_GRIP[0] + 4, FLOOR_CLR]) label("BEFORE RUN", BLK_TEXT);
    }
}

// ---- Bought parts in place ----------------------------------------------------------------------
module rule_placed() { translate([0, RULE_Y, PAD_BOT]) steel_rule(); }
module car_placed()  { translate([CAR_X, 0, WHEEL_LIFT]) stem_car(); }
module rod() { color("#8d9299") translate([ROD_X0, 0, ROD_Z]) rotate([0, 90, 0]) cylinder(d = ROD_D, h = ROD_L); }
module foam() { color("#999", 0.8) translate([0, 0, PAD_TOP]) linear_extrude(FOAM_FIT)
    for (x = [X_NOSE + FOAM_SQ, X_TAIL - FOAM_SQ], y = [-1, 1] * (PAD_W / 2 - 1 - FOAM_SQ / 2))
        translate([x, y]) square(FOAM_SQ, center = true); }
module plate_screws() {
    for (x = [-1, 1] * CL_X) translate([x, FAR_Y, CL_Z]) rotate([-90, 0, 0]) csk_screw(SCREW, SCREW_L);
}
module lock_screw() {
    translate([0, -ROD_D / 2 - LOCK_L, ROD_Z]) rotate([90, 0, 0]) grub_screw(SCREW, LOCK_L);
}
function collar_x(i) = i == 0 ? CAR_X + GUIDE_X[0] - GUIDE_T / 2 - COLLAR_L : CAR_X + GUIDE_X[1] + GUIDE_T / 2;
module collar_placed(i) { color("#e8a700") translate([collar_x(i), 0, ROD_Z]) rotate([0, 90, 0]) collar(); }
