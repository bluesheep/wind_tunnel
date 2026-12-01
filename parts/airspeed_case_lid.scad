// PART:        airspeed_case_lid
// PURPOSE:     Flush lid for airspeed_case_base, sitting in a step round the wall tops.
//              Screen window with finger chamfer. -X end slides under the base's lip;
//              two fingers fill the port slots and hold the SDP810 down; two screws.
// MATERIAL:    PLA — indoor, no load, no heat (AGENTS.md section 3)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: Flipped: the outside (top) face is on the bed, port fingers pointing up.
// SUPPORTS:    None
// INFILL:      3 walls, 15% gyroid
// HARDWARE:    2x M3x8 countersunk (into the base's M3 inserts)
// STATUS:      printed-ok (2026-12-01, see docs/print-log.md)
// SOURCE:      Original. Geometry in parts/airspeed_case/common.scad

MATERIAL = "PLA";   // [PLA, PETG]

include <airspeed_case/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == CASE_MATERIAL, "Change CASE_MATERIAL in airspeed_case/common.scad, not MATERIAL here");

assert(LID_SCREW_L == 8, str("Lid screw is now M3x", LID_SCREW_L, ": update HARDWARE line"));
assert_fits_bed([LID_S.x, LID_S.y, H_TOP - finger_bottom(0)]);

translate([0, INT_W, H_TOP]) rotate([180, 0, 0]) lid();
