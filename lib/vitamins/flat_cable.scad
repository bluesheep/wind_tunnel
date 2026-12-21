// VITAMIN:  Flat 12 V LED strip cable: cores side by side in one flat jacket.
// SOURCE:   NOT from a drawing. Measured by the user, 2026-12-11: 6 x 2 mm.
//
// Origin: centre of the cable's underside at x = 0. It runs along +X, width along Y,
// thickness along Z.

FLAT_CABLE = [6.0, 2.0];   // width, thickness

// l: length along +X. t: thickness, less than FLAT_CABLE.y where something squeezes it.
module flat_cable(l, t = FLAT_CABLE.y) {
    color("#1a1a1a")
        translate([0, -FLAT_CABLE.x / 2, 0]) cube([l, FLAT_CABLE.x, t]);
}
