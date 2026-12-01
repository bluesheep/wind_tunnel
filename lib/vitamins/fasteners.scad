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
