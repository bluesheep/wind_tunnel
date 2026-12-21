// PART:        light_mount_base
// PURPOSE:     Foot and hinge cheeks for the Neewer 176S LED light, on the top face of the
//              inspection chamber's back top 2020 rail. The light_mount_carrier hangs
//              between the cheeks on two M3 pivot screws; an arc of index holes sets the
//              beam 30-90° below horizontal in 10° steps. Geometry, assembly order and what
//              holds what: parts/light_mount/common.scad.
// MATERIAL:    PETG — a bracket holding a constant load next to a warm light (AGENTS.md
//              section 3, rule 4).
// PROFILE:     0.20mm Strength @Elegoo CC2 0.4 nozzle (printer lid closed). Textured plate
//              or glue stick.
// ORIENTATION: As fitted: foot on the bed, cheeks standing up.
// SUPPORTS:    None (teardrop pivot and index holes, cheek edges within 45°)
// INFILL:      5 walls, 30% gyroid
// HARDWARE:    2x M5x10 socket cap + 2x M5 drop-in T-nut (rail). Hinge screws: see
//              light_mount_carrier.
// STATUS:      printed-ok (2026-12-06, see docs/print-log.md)
// SOURCE:      Original.

MATERIAL = "PETG";   // [PLA, PETG]

include <light_mount/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == LM_MATERIAL, "Change LM_MATERIAL in light_mount/common.scad, not MATERIAL here");
assert_fits_bed([L_FOOT, ix_pos(A_HI)[0] + R_IXB - (Y_AX - R_AX), H_AX + R_AX]);

foot_relief() base();
