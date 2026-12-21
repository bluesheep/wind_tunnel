// PART:        balance_case_plunger
// PURPOSE:     Presses the Core2's power button from outside the balance case's left wall.
//              The pin runs in two guides across the cable bay; the flange on the inner end
//              stops it falling out and rests 0.75 mm off the button. Fitted from inside the
//              empty Core2 pocket (assembly step 3 in parts/balance_case/common.scad).
// MATERIAL:    PLA — indoor, under 45 °C, only pushed end-on (AGENTS.md section 3)
// PROFILE:     0.12mm Fine @Elegoo CC2 0.4 nozzle (small sliding fit)
// ORIENTATION: Flange on the bed, pin standing up.
// SUPPORTS:    None
// INFILL:      100% (it is all walls at this size)
// HARDWARE:    None
// STATUS:      printed-ok (reported 2026-12-21, print date not recorded)
// SOURCE:      Original.

MATERIAL = "PLA";   // [PLA, PETG]

include <balance_case/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == CASE_MATERIAL, "Change CASE_MATERIAL in balance_case/common.scad, not MATERIAL here");
assert_fits_bed([PL_FLANGE.x, PL_FLANGE.x, PL_L]);

foot_relief() plunger_part();
