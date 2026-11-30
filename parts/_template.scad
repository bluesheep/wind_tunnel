// PART:        _template            (rename to match the file name)
// PURPOSE:     What it does and what it attaches to.
// MATERIAL:    PLA — why (AGENTS.md section 3)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled. <Which face is on the bed.>
// SUPPORTS:    None
// INFILL:      3 walls, 15% gyroid
// HARDWARE:    2x M3x6 socket head  (every screw, insert, nut, with stock lengths)
// STATUS:      draft                (draft | printed-ok | needs-change)
// SOURCE:      Original             (or URL + licence if derived from another model)

include <../lib/all.scad>

/* [Parameters] */
MATERIAL    = "PLA";   // [PLA, PETG]
length      = 60;      // mm, X
width       = 20;      // mm, Y
thickness   = 4;       // mm, Z
corner_r    = 3;       // mm, vertical edge radius
screw       = "M3";    // [M2, M2.5, M3, M4, M5]
screw_pitch = 40;      // mm between screw centres

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert_fits_bed([length, width, thickness]);

part();

module part() {
    difference() {
        rbox([length, width, thickness], r = corner_r);
        for (x = [-1, 1] * screw_pitch / 2)
            translate([length / 2 + x, width / 2, 0])
                screw_hole(screw, thickness);
    }
}
