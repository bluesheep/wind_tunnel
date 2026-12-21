// Site picture only: light bracket and light at 60 deg, in the light mount's world frame.
MATERIAL = "PETG";
include <../../parts/light_mount/common.scad>
$fa = 2; $fs = 0.8;
base(); multmatrix(carrier_m(60)) { carrier(); light_group(); } pivot_screws(); index_screws(60);
