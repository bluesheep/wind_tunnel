// VITAMIN:  200 mm steel rule: the sting that comes up through the inspection chamber floor.
// SOURCE:   user, 2026-12-28: "appears to be 16 x 0.5", hanging hole at one end only. That end
//           has too much steel past the hole, so it goes at the bottom, away from the model.
//           The hole's size and position are not measured, and nothing here uses them.
//
// Origin: middle of the plain (top) end. The rule runs -Z, its width along X (edge-on to the
// wind), its thickness from y = 0 to +RULE_T.

RULE_W = 16;    // width
RULE_T = 0.5;   // thickness
RULE_L = 200;   // length

module steel_rule(l = RULE_L) {
    color("#b8bcc2") translate([-RULE_W / 2, 0, -l]) cube([RULE_W, RULE_T, l]);
}
