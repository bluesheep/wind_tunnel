// PART:        car_mount_plate
// PURPOSE:     Squeezes the steel rule against car_mount_clamp. Geometry: parts/car_mount/common.scad.
// MATERIAL:    PLA — user's choice over PETG: small loads, indoors. It creeps: check the screws
// PROFILE:     0.20mm Strength @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled: the face that grips the rule on the bed, countersinks up.
// SUPPORTS:    None
// INFILL:      Solid (100%): it is only 2.6 mm thick
// HARDWARE:    2x M3x8 csk (listed with the clamp)
// STATUS:      draft
// SOURCE:      Original

MATERIAL = "PLA";   // [PLA]

include <car_mount/common.scad>

$fa = 1;
$fs = 0.4;

assert(MATERIAL == CLAMP_MATERIAL, "Fits are sized for CLAMP_MATERIAL");
assert_fits_bed([PLATE_L, PLATE_H, PLATE_T]);

plate();
