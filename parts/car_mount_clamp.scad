// PART:        car_mount_clamp
// PURPOSE:     Holds a STEM Racing car on the balance's sting (a 16 x 0.5 steel rule) by a 3 mm
//              rod through the car's two tether guides. Geometry: parts/car_mount/common.scad.
// MATERIAL:    PLA — user's choice over PETG: small loads, indoors. It creeps: check the screws
// PROFILE:     0.20mm Strength @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled: pad's top face on the bed, aerofoil body standing up.
// SUPPORTS:    None (side holes are teardrops)
// INFILL:      5 walls, 40% gyroid
// HARDWARE:    3x M3 insert, 2x M3x8 csk, 1x M3x6 grub (flat point),
//              1x 3 mm rod 230 mm long (knitting needle),
//              4 pieces of soft foam, 1.5-2 mm thick, about 8 x 8 mm (trim: see common.scad)
// STATUS:      draft: check the tether guide height on the real car before printing
// SOURCE:      Original

MATERIAL = "PLA";   // [PLA]

include <car_mount/common.scad>

$fa = 1;
$fs = 0.4;

assert(MATERIAL == CLAMP_MATERIAL, "Fits are sized for CLAMP_MATERIAL");
assert_fits_bed([X_TAIL - X_NOSE, PAD_W, PAD_TOP - FLOOR_CLR]);

foot_relief() translate([0, 0, PAD_TOP]) rotate([180, 0, 0]) clamp();
