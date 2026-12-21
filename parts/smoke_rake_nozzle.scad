// PART:        smoke_rake_nozzle
// PURPOSE:     Swappable nozzle for the smoke rake head: pushes into the head's socket from
//              downstream and sticks out NOZ_PROJ (80 mm) past the trailing edge. Bore set by
//              NOZ_BORE. `make variant PART=smoke_rake_nozzle SET=4mm` (or 6mm, 8mm).
//              Geometry: parts/smoke_rake/common.scad.
// MATERIAL:    PLA — what is being printed (2026-12-19). Fog fluid (glycol/glycerine) and
//              its condensate at room temperature don't harm PLA, and PLA fits are calibrated.
//              PLA snaps where PETG would bend if the tube is knocked: reprint it (6 g).
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled: standing on its socket end.
// SUPPORTS:    None. Brim needed (95 mm tall on a 10 mm footprint): outer brim only, 8-10 mm
//              wide, brim-object gap 0 (it moved on the bed without one). Print 3-4 at once,
//              about 40 mm apart, so each layer cools before the next.
// INFILL:      Solid (walls only). Tube wall 2.25 mm for the 4 mm bore, 2 mm for 6 mm, 1 mm for
//              8 mm (the 10 mm OD caps it); 0.9 mm at the tip. The tip and the 8 mm's wall are
//              under the 1.6 functional minimum on purpose: the nozzle carries only itself.
//              A bought 10 × 8 mm tube cut to 95 mm is the sturdier 8 mm option.
// HARDWARE:    None
// STATUS:      printed-ok (reported 2026-12-21, print date not recorded)
// SOURCE:      Original. Ported from single_rake.py (CadQuery), claude.ai chat 2026-12-19.

MATERIAL = "PLA";    // [PLA, PETG]

include <smoke_rake/common.scad>

/* [Parameters] */
NOZ_BORE = 6;        // [4, 6, 8] mm, smoke bore

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == RAKE_MATERIAL, "Change RAKE_MATERIAL in smoke_rake/common.scad, not MATERIAL here");
assert_fits_bed([NOZ_OD, NOZ_OD, SOCK_L + NOZ_PROJ]);

rake_nozzle(NOZ_BORE);
