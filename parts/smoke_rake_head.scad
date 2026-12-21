// PART:        smoke_rake_head
// PURPOSE:     Top of the single-outlet smoke rake: strut with a pod that turns the smoke from
//              the core into a bore along the flow and holds the nozzle socket. With no
//              mid-section the outlet is 62.5 mm above the inlet floor (about 25 mm in the
//              inspection chamber). Geometry, assembly order and what holds it:
//              parts/smoke_rake/common.scad.
// MATERIAL:    PLA — what is being printed (2026-12-19). Fog fluid (glycol/glycerine) and
//              its condensate at room temperature don't harm PLA, and PLA fits are calibrated.
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled: socket end on the bed, pod at the top.
// SUPPORTS:    None. Bore and socket are teardrops; the pod has a 45° keel; the core's roof
//              is 45°. Brim recommended (68 mm tall on a 9.5 × 38 mm footprint).
// INFILL:      4 walls, 15% gyroid (the 1.8 mm walls print solid, so it holds smoke)
// HARDWARE:    None
// STATUS:      printed-ok (reported 2026-12-21, print date not recorded)
// SOURCE:      Original. Ported from single_rake.py (CadQuery), claude.ai chat 2026-12-19.

MATERIAL = "PLA";    // [PLA, PETG]

include <smoke_rake/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == RAKE_MATERIAL, "Change RAKE_MATERIAL in smoke_rake/common.scad, not MATERIAL here");
assert_fits_bed([2 * POD_R, POCKET_L, HEAD_H + POD_R]);

foot_relief() rake_head();
