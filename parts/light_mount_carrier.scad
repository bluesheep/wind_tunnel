// PART:        light_mount_carrier
// PURPOSE:     Tilting seat for the Neewer 176S LED light. The light's bottom edge stands on
//              the plate, its back against the lip, held by a 1/4"-20 D-ring screw up into
//              its socket. Two walls hang between the light_mount_base cheeks; each takes a
//              pivot insert and an index insert. Geometry, assembly order and what holds
//              what: parts/light_mount/common.scad.
// MATERIAL:    PETG — touches the light, which runs warm; holds a constant load.
// PROFILE:     0.20mm Strength @Elegoo CC2 0.4 nozzle (printer lid closed). Textured plate
//              or glue stick.
// ORIENTATION: On its back: the lip's back face is on the bed, the light seat faces +Y.
// SUPPORTS:    None (back face flat, walls only narrow upwards, teardrop screw and insert
//              holes)
// INFILL:      5 walls, 30% gyroid
// HARDWARE:    4x M3 heat-set insert. 4x M3x10 socket cap (2 pivot, 2 index, through the
//              base cheeks). 1x 1/4"-20 D-ring camera screw, 3/8" thread (bought for this part).
// STATUS:      printed-ok (2026-12-06, see docs/print-log.md)
// SOURCE:      Original.

MATERIAL = "PETG";   // [PLA, PETG]

include <light_mount/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == LM_MATERIAL, "Change LM_MATERIAL in light_mount/common.scad, not MATERIAL here");
assert_fits_bed([2 * X_COUT, Z_SEAT + LIP_H - Z_WBOT, Y_BACK - Y_FRONT]);

// Carrier frame -> bed: +Y (back) goes down, the back face sits on z = 0.
foot_relief() translate([0, 0, Y_BACK]) rotate([-90, 0, 0]) carrier();
