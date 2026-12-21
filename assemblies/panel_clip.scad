// ASSEMBLY:    panel_clip — one corner of a clear panel: two rails and their joint, the
//              panel, the clip and its screw. Never printed.
//              World frame and assembly order: parts/panel_clip/common.scad.
//
// MODE "view"     fitted, fingers held FIT_BEND back by the rail's V (bump end shown straight)
// MODE "printed"  the clip as printed (fingers leaning towards the rails), in place on the panel
// MODE "section"  cut across rail A through the bump: bump in the V, lip on the rail
// MODE "clash"    must render EMPTY (make clash):
//                   1. fitted: clip vs rails, joint, panel, screw
//                   2. on the way in: panel + clip body + screw swept along Z, vs the rails
//                   3. fingers pushed fully back (bump tip off the rail face) swept along Z,
//                      vs the rails; and vs the clip body (room behind each finger)
//                   4. fingers as printed vs the clip body and lips (they join only at the root)
//                   5. screw up through the panel into the insert hole
//                 The leaning finger's way in (lead-in) and its bent shape are checked by the
//                 asserts in common.scad, not here: a sweep cannot bend a finger.

MATERIAL = "PETG";
MODE     = "view";   // [view, printed, section, clash]

include <../parts/panel_clip/common.scad>

$fa = 1;
$fs = 0.4;

SWEEP  = P2020 + 5;                       // in from this far out
X_CUT  = X_FREE - BUMP_L / 2;             // section plane, through rail A's bump
D_FULL = BUMP_DEPTH + CONTACT_CLR;        // finger pushed back until the bump clears the face

module vitamins() { rails(); panel(); screw(); }

module fitted() {
    color("#e8a33c") clip_body();
    color("#f2c27a") fingers();
    vitamins();
}

if (MODE == "view") {
    fitted();
} else if (MODE == "printed") {
    color("#e8a33c") clip_body();
    color("#f2c27a") fingers_printed();
    panel();
    screw();
} else if (MODE == "section") {
    intersection() {
        fitted();
        translate([X_CUT, -50, -50]) cube([100, 200, 200]);
    }
} else if (MODE == "clash") {
    intersection() {
        union() { clip_body(); fingers(CONTACT_CLR); }
        vitamins();
    }
    intersection() {
        rails();
        sweep([0, 0, 1], SWEEP) { panel(); clip_body(); screw(); }
    }
    intersection() { rails(); sweep([0, 0, 1], SWEEP) fingers(D_FULL); }
    intersection() { clip_body(); fingers(D_FULL, root = false); }
    intersection() { clip_body(); fingers_printed(root = false); }
    intersection() { union() { clip_body(); panel(); } sweep([0, 0, -1], SCREW_L, 0.5) screw(); }
}
