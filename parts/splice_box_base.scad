// PART:        splice_box_base
// PURPOSE:     Tray for a 3-pole inline lever connector joining two 12 V LED strip cables
//              (6 x 2 mm flat), outdoors in a bay tree. Cables lie in open-topped slots in
//              the end walls; the splice_box_lid closes them. Geometry, assembly order and
//              what holds what: parts/splice_box/common.scad. Not part of the wind tunnel.
// MATERIAL:    PETG — outdoors and wet (AGENTS.md section 3, rule 2).
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle (printer lid closed). Textured plate
//              or glue stick.
// ORIENTATION: As fitted: floor on the bed, slots open at the top.
// SUPPORTS:    None (countersinks under the lugs are 45°)
// INFILL:      4 walls, 20% gyroid (more walls keep water out of the print itself)
// HARDWARE:    2x M3x10 csk (up through the lugs into the lid's inserts)
// STATUS:      draft
// SOURCE:      Original.

MATERIAL = "PETG";   // [PLA, PETG]

include <splice_box/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == SB_MATERIAL, "Change SB_MATERIAL in splice_box/common.scad, not MATERIAL here");
assert_fits_bed([2 * (LUG_X + BOSS_D / 2), LID_OUT.y, Z_RIM]);

foot_relief() base();
