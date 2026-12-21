// Site picture only: smoke rake with one mid-section and the 4 mm nozzle, on its base.
MATERIAL = "PLA";
include <../../parts/smoke_rake/common.scad>
$fa = 2; $fs = 0.8;
N = 1;
rake_base();
translate([0, 0, POCKET_FLOOR_Z]) { rake_foot(); rake_mid(MID_H); translate([0, 0, N * MID_H]) rake_head(); }
translate([0, Y_SHOULDER, outlet_z(N)]) rotate([-90, 0, 0]) rake_nozzle(4);
