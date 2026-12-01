// PART:        airspeed_case_mount
// PURPOSE:     Holster that holds the closed airspeed case on the front face of a 2020
//              upright: long axis along the tunnel, screen tipped up by TILT (default 15°),
//              USB end over the upright. One bolt; a key in the V-groove stops it turning.
//              The case slides in from the open end under two lips. Assembly order and
//              geometry: parts/airspeed_case/common.scad.
// MATERIAL:    PLA — user's choice. AGENTS.md rule 4 would pick PETG for a constant load;
//              this is ~45 g, but PLA creeps under the bolt head: re-tighten after a week.
// PROFILE:     0.20mm Strength @Elegoo CC2 0.4 nozzle (printer lid open)
// ORIENTATION: Standing on its USB end (the end with the stop), profile face vertical.
// SUPPORTS:    None (lips and walls vertical, teardrop bolt hole, 45° key and lead-in)
// INFILL:      4 walls, 20% gyroid
// HARDWARE:    1x M5x10 socket cap, 1x M5 drop-in T-nut (2020 slot)
// STATUS:      printed-ok (2026-12-01, see docs/print-log.md)
// SOURCE:      Original.

MATERIAL = "PLA";   // [PLA, PETG]

include <airspeed_case/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == MOUNT_MATERIAL, "Change MOUNT_MATERIAL in airspeed_case/common.scad, not MATERIAL here");
assert(SLOT_BOLT_L == 10, str("Slot bolt is now M5x", SLOT_BOLT_L, ": update HARDWARE line"));
assert_fits_bed(MOUNT_SIZE);

// World frame -> bed: world -X (towards the exhaust) becomes up; the USB end is on the bed.
foot_relief()
    translate([-Z_BOT_W, KEY_H, FOOT_W / 2]) rotate([0, 90, 0]) mount();
