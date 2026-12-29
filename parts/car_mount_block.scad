// PART:        car_mount_block
// PURPOSE:     Fitting aid: sits under car_mount_clamp while a car goes on, so pushes go into the
//              tunnel floor and not the 500 g load cells. Also the gauge for the rule's height.
//              PULL IT OUT before zeroing the balance. Geometry: parts/car_mount/common.scad.
// MATERIAL:    PLA — stiff, indoors, no lasting load
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled: flat on the bed, text up. Print it in a bright colour.
// SUPPORTS:    None
// INFILL:      Default (the plate is only 2 mm thick, so it comes out almost solid)
// HARDWARE:    None
// STATUS:      draft
// SOURCE:      Original

MATERIAL = "PLA";   // [PLA]

include <car_mount/common.scad>

$fa = 1;
$fs = 0.4;

assert(MATERIAL == CLAMP_MATERIAL, "Fits are sized for CLAMP_MATERIAL");
assert_fits_bed([BLK_X1 - BLK_X0, BLK_FAR_Y - BLK_TAB_Y, BLK_GRIP[1]]);

block();
