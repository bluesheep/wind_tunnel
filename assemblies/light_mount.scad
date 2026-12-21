// ASSEMBLY:    light_mount — base + carrier + Neewer 176S light + D-ring screw + the back top
//              rail, T-nuts, bolts, hinge screws, and the clear roof. Never printed.
//              World frame and assembly order: parts/light_mount/common.scad.
//
// MODE "view"    everything assembled at ANGLE
// MODE "front"   as seen standing in front of the rig (for the front-view render)
// MODE "side"    from the right-hand end, every index angle at once (light ghosts)
// MODE "clash"   must render EMPTY (make clash):
//                  1. at every index angle: base and carrier vs every bought part, and vs
//                     each other; the light vs the screws
//                  2. tilting between holes (index screws out): carrier, light and D-ring
//                     screw vs base, rail, roof, rail bolts and pivot screws
//                  3. on the way in: rail bolts down the foot, carrier + light lowered
//                     between the cheeks, hinge screws along X, light down onto the plate,
//                     D-ring screw up through it, and room to turn the D-ring
//                  4. rail bolt tips short of the rail's channel floor

MATERIAL = "PETG";
MODE     = "view";   // [view, front, side, clash]
ANGLE    = 60;       // deg, must be one of ANGLES

include <../parts/light_mount/common.scad>

$fa = 1;
$fs = 0.4;

assert(in_list(ANGLE, ANGLES), str("ANGLE ", ANGLE, " has no index hole; ANGLES = ", ANGLES));

// ---- Chamber context (for views and clash; not measured beyond what the user gave) ----
CHAMBER_W = 200;                   // inside, front to back
RAIL_SPAN = CHAMBER_W + P2020;     // back top rail to front top rail, centre to centre
ROOF_T    = 3;                     // clear acrylic roof (user's order, 2026-12-21)
SLOT_IN   = 4;                     // roof edge into each rail's inner slot

module roof() {
    color("#cfe8ff", 0.35)
        translate([-RAIL_LEN / 2, -RAIL_SPAN + P2020 / 2 - SLOT_IN, -P2020 / 2 - ROOF_T / 2])
            cube([RAIL_LEN, RAIL_SPAN - P2020 + 2 * SLOT_IN, ROOF_T]);
}
module front_rail() { translate([0, -RAIL_SPAN, 0]) rail(); }

module fixed_vitamins() { rail(); roof(); tnuts(); rail_bolts(); }

module assembled(a) {
    color("#e8a33c") base();
    multmatrix(carrier_m(a)) { color("#9ec5e8") carrier(); light_group(); }
    fixed_vitamins();
    pivot_screws();
    index_screws(a);
}

module clash_fit(a) {
    intersection() {
        union() { base(); multmatrix(carrier_m(a)) carrier(); }
        union() { fixed_vitamins(); pivot_screws(); index_screws(a); multmatrix(carrier_m(a)) light_group(); }
    }
    intersection() { base(); multmatrix(carrier_m(a)) carrier(); }
    intersection() { multmatrix(carrier_m(a)) light_on(); union() { pivot_screws(); index_screws(a); rail_bolts(); } }
}

module clash_tilt() {
    intersection() {
        union() { base(); fixed_vitamins(); pivot_screws(); }
        for (a = [A_LO : 2 : A_HI]) multmatrix(carrier_m(a)) { carrier(); light_group(); }
    }
}

module clash_insert() {
    intersection() { base(); sweep([0, 0, 1], 20) rail_bolts(); }
    intersection() {
        union() { base(); fixed_vitamins(); }
        sweep([0, 0, 1], 60, 2) multmatrix(carrier_m(ANGLE)) { carrier(); light_group(); }
    }
    for (m = [0, 1]) mirror([m, 0, 0]) intersection() {
        union() { base(); multmatrix(carrier_m(ANGLE)) carrier(); }
        sweep([1, 0, 0], HINGE_L + 5) { hinge_screw([Y_AX, H_AX]); hinge_screw(ix_pos(ANGLE)); }
    }
    intersection() { carrier(); sweep([0, 0, 1], 30) light_on(); }
    intersection() { carrier(); sweep([0, 0, -1], DRING_THREAD + 5) dring_in(); }
    intersection() { carrier(); dring_turn(); }
}

if (MODE == "view") {
    assembled(ANGLE);
} else if (MODE == "front") {
    assembled(ANGLE);
    front_rail();
} else if (MODE == "side") {
    color("#e8a33c") base();
    fixed_vitamins();
    front_rail();
    pivot_screws();
    for (a = ANGLES) multmatrix(carrier_m(a)) {
        if (a == ANGLE) { color("#9ec5e8") carrier(); light_group(); }
        else %light_on();
    }
} else if (MODE == "clash") {
    for (a = ANGLES) clash_fit(a);
    clash_tilt();
    clash_insert();
    intersection() { rail_bolts(); rail(); }
}
