// PART:        smoke_rake_mid
// PURPOSE:     Height step for the single-outlet smoke rake: each one lifts the outlet MID_H
//              (62.5 mm in the inlet, about 25 mm in the inspection chamber). Fit 0, 1 or 2
//              between the foot and the head; print 2. Socket underneath, spigot on top, pushed
//              together dry with silicone grease. Geometry, assembly order and what holds it:
//              parts/smoke_rake/common.scad.
// MATERIAL:    PLA — what is being printed (2026-12-19). Fog fluid (glycol/glycerine) and
//              its condensate at room temperature don't harm PLA, and PLA fits are calibrated.
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled: socket end on the bed, spigot up.
// SUPPORTS:    None. Brim recommended (72.5 mm tall on a 9.5 × 38 mm footprint).
// INFILL:      4 walls, 15% gyroid (the 1.35-1.8 mm walls print solid, so it holds smoke)
// HARDWARE:    None
// STATUS:      printed-ok (reported 2026-12-21, print date not recorded)
// SOURCE:      Original. Ported from single_rake.py (CadQuery), claude.ai chat 2026-12-19.

MATERIAL = "PLA";    // [PLA, PETG]

include <smoke_rake/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == RAKE_MATERIAL, "Change RAKE_MATERIAL in smoke_rake/common.scad, not MATERIAL here");
assert_fits_bed([2 * foil_half(0.3 * FOIL_C), POCKET_L, MID_H + SPIGOT_L]);

foot_relief() rake_mid(MID_H);
