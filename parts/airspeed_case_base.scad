// PART:        airspeed_case_base
// PURPOSE:     Base of the wind-tunnel airspeed display: holds the 30x70 perf board
//              (ESP32-C6-Touch-LCD-1.47 + JST-XH) and the SDP810. The sensor's port
//              necks drop into open slots in the +X end wall, so the wall takes tube
//              push/pull. USB-C cutout in the -X end wall. Assembly order: common.scad.
// MATERIAL:    PLA — indoor, no load, no heat (AGENTS.md section 3)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled. Floor on the bed.
// SUPPORTS:    None (45° lid lip, 45° USB pocket roof, open-topped port slots)
// INFILL:      3 walls, 15% gyroid
// HARDWARE:    2x M3 heat-set insert (lid screws: see airspeed_case_lid)
// STATUS:      printed-ok (2026-12-01, see docs/print-log.md)
// SOURCE:      Original. Geometry in parts/airspeed_case/common.scad

MATERIAL = "PLA";   // [PLA, PETG]

include <airspeed_case/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == CASE_MATERIAL, "Change CASE_MATERIAL in airspeed_case/common.scad, not MATERIAL here");

assert_fits_bed(OUT);

translate([WALL_USB, WALL, FLOOR]) base();
