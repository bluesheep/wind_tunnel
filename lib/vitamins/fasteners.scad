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

// Button / pan head screw, head the size screw_hole(..., "dome") recesses for (DOME_TABLE).
// Same origin as socket_screw(): underside of the head, head +Z, shank -Z to -l.
module dome_screw(size, l) {
    color("#444") {
        cylinder(d = m_dome_d(size), h = m_dome_h(size));
        translate([0, 0, -l]) cylinder(d = m_d(size), h = l + EPS);
    }
}

// Grub (set) screw, flat point (ISO 4026). Origin: centre of the outer, hex-socket end.
// Body runs -Z to -l, as the others' shanks do.
module grub_screw(size, l) {
    color("#444") translate([0, 0, -l]) cylinder(d = m_d(size), h = l);
}

// Countersunk screw (ISO 10642), head the size screw_hole(..., "csk") cuts for.
// Origin: centre of the flat top of the head. Head cone and shank run -Z; l is the
// overall length, head included (how countersunk screws are sold).
module csk_screw(size, l) {
    D = m_csk_d(size);
    color("#444") {
        translate([0, 0, -(D - m_d(size)) / 2]) cylinder(d1 = m_d(size), d2 = D, h = (D - m_d(size)) / 2);
        translate([0, 0, -l]) cylinder(d = m_d(size), h = l + EPS);
    }
}

// 1/4"-20 UNC D-ring camera screw (a fold-flat ring on the head, turned by hand).
// One bought for light_mount_carrier (3/8" thread); it pulls the light tight. Sizes are
// typical, NOT from a drawing: measure it before designing another part around them.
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
