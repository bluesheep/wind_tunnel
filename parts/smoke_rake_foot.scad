// PART:        smoke_rake_foot
// PURPOSE:     Bottom of the single-outlet smoke rake. Glued into the existing Rake Base's
//              aerofoil pocket; the strut sections push down over its plug, and its hose tail
//              hangs down through the base and the inlet floor. Geometry, assembly order and
//              what holds it: parts/smoke_rake/common.scad.
// MATERIAL:    PLA — what is being printed (2026-12-19). Fog fluid (glycol/glycerine) and
//              its condensate at room temperature don't harm PLA, and PLA fits are calibrated.
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: Tail up: the plug's open end is on the bed. The file flips it.
// SUPPORTS:    None. The plug floor bridges about 3 mm; the tail's neck widens at 45°.
// INFILL:      4 walls, 15% gyroid (the 1.35-1.8 mm walls print solid, so it holds smoke)
// HARDWARE:    1x cable tie; 8 mm ID silicone hose (not in lib: bought to suit)
// STATUS:      printed-ok (reported 2026-12-21, print date not recorded)
// SOURCE:      Original. Ported from single_rake.py (CadQuery), claude.ai chat 2026-12-19.

MATERIAL = "PLA";    // [PLA, PETG]

include <smoke_rake/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == RAKE_MATERIAL, "Change RAKE_MATERIAL in smoke_rake/common.scad, not MATERIAL here");
assert_fits_bed([2 * foil_half(0.3 * FOIL_C), POCKET_L, FOOT_PLUG_H + TAIL_DROP]);

foot_relief() translate([0, 0, FOOT_PLUG_H]) rotate([180, 0, 0]) rake_foot();
