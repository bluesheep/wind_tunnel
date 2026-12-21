// PART:        balance_case_body
// PURPOSE:     Electronics case for the balance, under the inspection chamber's front bottom
//              2020 rail. Holds an M5Stack Core2 v1.1 on the front (screen tipped up 15°)
//              and, behind it, a Unit PaHub v2.1 and 2x Unit Weight-I2C in channels that
//              hang from the top. Bolts up into the rail's bottom slot. Open at the bottom
//              and back; balance_case_cover closes them. Guides for balance_case_plunger
//              (power button) cross the cable bay. Geometry and assembly order:
//              parts/balance_case/common.scad.
// MATERIAL:    PLA — indoor, under 45 °C, no snap-fits (AGENTS.md section 3)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: Upside down: the top face (the one against the rail) is on the bed.
// SUPPORTS:    None (open-bottomed window and port slot, 45° channel lips and boss tops,
//              teardrop USB hole and plunger bores, plunger guides grow from the top plate)
// INFILL:      4 walls, 20% gyroid
// HARDWARE:    2x M5x10 socket cap + 2x M5 drop-in T-nut (rail), 4x M3 heat-set insert
//              (cover screws: see balance_case_cover)
// STATUS:      printed-ok (reported 2026-12-21, print date not recorded). v2 (2026-12-04): plunger guides replace the 6 mm power poke hole;
//              unit channels 0.05 per side (were 0.15, units rattled side to side).
//              v1 printed-ok 2026-12-02, see docs/print-log.md.
// SOURCE:      Original.

MATERIAL = "PLA";   // [PLA, PETG]

include <balance_case/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == CASE_MATERIAL, "Change CASE_MATERIAL in balance_case/common.scad, not MATERIAL here");
assert_fits_bed([W, Y_BACK - yplane(Z_SKIN, Z_BOT), -Z_BOT]);

foot_relief() rotate([180, 0, 0]) body();
