// PART:        car_mount_collar   (print 2)
// PURPOSE:     Grips the 3 mm rod outside each tether guide, so the car can't slide along it.
//              Geometry: parts/car_mount/common.scad.
// MATERIAL:    TPU — has to squeeze onto the rod
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle - Copy (TPU), printer profile "TPU Normal Z-hop"
// ORIENTATION: As modelled: bore vertical.
// SUPPORTS:    None
// INFILL:      Solid (100%)
// HARDWARE:    None
// STATUS:      printed-ok (2026-12-29, see docs/print-log.md)
// SOURCE:      Original

MATERIAL = "TPU";   // [TPU]

include <car_mount/common.scad>

$fa = 1;
$fs = 0.4;

assert_fits_bed([COLLAR_OD, COLLAR_OD, COLLAR_L]);

collar(printed = true);
