// PART:        balance_case_cover
// PURPOSE:     Floor and back plate of the balance electronics case, in one L. Carries the
//              wedge under the Core2 and the window's bottom lip; its back plate stops the
//              units, with notches for the Weight units' load-cell plugs. A fingertip window
//              reaches the Core2's microSD slot and a poke hole its reset button. Lifted on from
//              below and screwed up into balance_case_body. Geometry: parts/balance_case/common.scad.
// MATERIAL:    PLA — indoor, under 45 °C, no snap-fits (AGENTS.md section 3)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As assembled: floor on the bed, back plate standing up.
// SUPPORTS:    None (the microSD window's lead-in is a 45° chamfer at the bed)
// INFILL:      3 walls, 15% gyroid
// HARDWARE:    4x M3x8 countersunk (into the body's M3 inserts)
// STATUS:      printed-ok (reported 2026-12-21, print date not recorded). v2 (2026-12-04): microSD window and reset hole (v1 blocked both).
//              v1 printed-ok 2026-12-02, see docs/print-log.md.
// SOURCE:      Original.

MATERIAL = "PLA";   // [PLA, PETG]

include <balance_case/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == CASE_MATERIAL, "Change CASE_MATERIAL in balance_case/common.scad, not MATERIAL here");
assert_fits_bed([W, Y_BACK - yplane(Z_SKIN, Z_LOW), -TOP_T - Z_LOW]);

foot_relief() translate([0, 0, -Z_LOW]) cover();
