// VITAMIN:  ISO metric bolts, for assembly checks. Sizes from M_TABLE in lib/fit.scad.
// SOURCE:   ISO 4762 (socket head cap screw) nominal dimensions, via M_TABLE.
//
// Origin: centre of the underside of the head. Head runs +Z, shank runs -Z to -l.

module socket_screw(size, l) {
    color("#444") {
        cylinder(d = m_head_d(size), h = m_head_h(size));
        translate([0, 0, -l]) cylinder(d = m_d(size), h = l + EPS);
    }
}

// 1/4"-20 UNC D-ring camera screw (a fold-flat ring on the head, turned by hand).
// NOT in stock: buy one with a 3/8" thread. Sizes are typical, NOT from a drawing:
// measure yours and fix them here.
UNC_QUARTER_D = 6.35;       // 1/4"-20 UNC major diameter
DRING_HEAD   = [16, 4.5];   // head disc diameter, thickness with the ring folded flat
DRING_THREAD = 9.5;         // thread length under the head (3/8")
DRING_CLEAR  = 6.8;         // clearance hole for 1/4"-20 (6.35 major)
DRING_TURN   = [24, 13];    // room to turn it, ring raised: diameter, depth beyond the head

// Same origin as socket_screw(): head runs +Z, thread runs -Z.
module dring_screw() {
    color("#999") {
        cylinder(d = DRING_HEAD.x, h = DRING_HEAD.y);
        translate([0, 0, -DRING_THREAD]) cylinder(d = UNC_QUARTER_D, h = DRING_THREAD + EPS);
    }
}

// Space a hand needs to turn the raised ring, beyond the head (for clash checks).
module dring_turn_space() {
    translate([0, 0, DRING_HEAD.y]) cylinder(d = DRING_TURN.x, h = DRING_TURN.y);
}
