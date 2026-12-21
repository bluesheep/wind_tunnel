// PART:        splice_box_lid
// PURPOSE:     Lid for splice_box_base: sits on the base's rim, a skirt hangs down outside
//              its walls, and a key at each end fills the cable slot and grips the cable.
//              Geometry, assembly order and what holds what: parts/splice_box/common.scad.
//              Not part of the wind tunnel.
// MATERIAL:    PETG — outdoors and wet (AGENTS.md section 3, rule 2).
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle (printer lid closed). Textured plate
//              or glue stick.
// ORIENTATION: Upside down: top plate on the bed, skirt, keys and bosses standing up.
// SUPPORTS:    None
// INFILL:      4 walls, 20% gyroid (more walls keep water out of the print itself)
// HARDWARE:    2x M3 heat-set insert (pressed into the bosses' ends). Screws: see
//              splice_box_base.
// STATUS:      draft
// SOURCE:      Original.

MATERIAL = "PETG";   // [PLA, PETG]

include <splice_box/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == SB_MATERIAL, "Change SB_MATERIAL in splice_box/common.scad, not MATERIAL here");
assert_fits_bed([2 * (LUG_X + BOSS_D / 2), LID_OUT.y, Z_TOP - Z_BOSS]);

foot_relief() lid_print();
