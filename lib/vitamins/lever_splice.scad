// VITAMIN:  Inline lever splice connector, 3 poles: one lever per wire, wires go in both
//           ends (clear body, orange levers, marked 0.08-4 mm² / AWG 28-12, CE, CCC).
//           No maker name on it.
// SOURCE:   NOT from a drawing. Overall size measured by the user, 2026-12-11:
//           39 x 18 x 14 mm (levers closed). 18 is the width across the three levers, read
//           off the user's top-view photo (width / length = 0.46 there). Pole pitch scaled
//           off the same photo. Wire entry height not known.
//
// Origin: centre of the underside. Wires go in along ±X; the poles sit side by side
// along Y; levers on top (+Z).

SPLICE3       = [39, 18, 14];  // length (end to end), width (across poles), height, levers closed
SPLICE3_PITCH = 4.8;           // pole pitch, centre to centre (scaled from the photo)
SPLICE3_LEVER = [16, 2.7];     // one lever on the top face: length along X, width (photo)

module lever_splice3() {
    color("#e8eef2", 0.7)
        translate([-SPLICE3.x / 2, -SPLICE3.y / 2, 0]) cube(SPLICE3);
    // levers, for the picture only: inside the envelope above
    color("#f07a1a")
        for (s = [-1, 1], i = [-1 : 1])
            translate([s * (SPLICE3.x / 2 - SPLICE3_LEVER.x / 2 - 1) - SPLICE3_LEVER.x / 2,
                       i * SPLICE3_PITCH - SPLICE3_LEVER.y / 2, SPLICE3.z - 1])
                cube([SPLICE3_LEVER.x, SPLICE3_LEVER.y, 1]);
}
