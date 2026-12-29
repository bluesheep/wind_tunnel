// PART:        fit_test
// PURPOSE:     Measure this printer's real clearances. Results go into FIT_TABLE and
//              HOLE_SHRINK in lib/printer.scad.
// MATERIAL:    Print once per material:  make variant PART=fit_test SET=PLA  (and SET=PETG)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle (the profile used most)
// ORIENTATION: As modelled. Plate and peg flat on the bed.
// SUPPORTS:    None
// INFILL:      3 walls, 15% gyroid
// STATUS:      printed-ok in PLA (2026-11-30, see docs/print-log.md). PETG not printed yet
// SOURCE:      Original
//
// HOW TO READ IT — always test from the TOP face of the plate.
//  Row A (back): the Ø8 peg into holes labelled with gap PER SIDE in hundredths of a mm.
//      Needs a firm press or a tap            -> FIT_TABLE "press"
//      Pushes in by hand, no wobble            -> "tight"
//      Slides in and turns freely, little play -> "slide"
//      Drops in with visible play              -> "loose"
//      "pip" = slide value + 0.15 to 0.20
//  Row B (front left): raw holes Ø3, Ø5, Ø8, no compensation. Measure with calipers or
//      a drill-bit shank. HOLE_SHRINK = average of (nominal - measured).
//  Row C (front right): M3 heat-set insert, M3 countersunk clearance, M3 nut trap.
//      Check real hardware fits. Adjust M_TABLE in lib/fit.scad if not.

include <../lib/all.scad>

/* [Parameters] */
MATERIAL  = "PLA";     // [PLA, PETG]
peg_d     = 8;         // mm, nominal peg diameter
peg_h     = 12;        // mm
gaps      = [0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.40];  // mm per side, row A
raw_holes = [3, 5, 8]; // mm, row B

/* [Hidden] */
$fa = 1;
$fs = 0.2;             // finer than usual: this is a measuring tool
T        = 4;          // plate thickness
PLATE    = [96, 48, T];
ROW_A_Y  = 35;
ROW_BC_Y = 13;
LABEL_DY = -10;        // label baseline below hole centre
TXT      = 4;          // label size
BOSS_H   = 9;          // insert boss height

assert_fits_bed([PLATE.x + 20, PLATE.y, peg_h]);

plate();
translate([PLATE.x + 10, PLATE.y / 2, 0]) peg(peg_d, peg_h);

module plate() {
    difference() {
        union() {
            rbox(PLATE, r = 2);
            translate([60, ROW_BC_Y, 0]) cylinder(d = 10, h = BOSS_H);
        }
        // Row A: sockets for the printed peg
        for (i = [0 : len(gaps) - 1]) {
            x = 9 + i * 13;
            translate([x, ROW_A_Y, -EPS]) cylinder(d = peg_d + 2 * gaps[i], h = T + 2 * EPS);
            translate([x, ROW_A_Y + LABEL_DY, T]) label(str(round(gaps[i] * 100)), TXT);
        }
        // Row B: raw holes, deliberately uncompensated
        for (i = [0 : len(raw_holes) - 1]) {
            x = [8, 18, 30][i];
            translate([x, ROW_BC_Y, -EPS]) cylinder(d = raw_holes[i], h = T + 2 * EPS);
            translate([x, ROW_BC_Y + LABEL_DY, T]) label(str(raw_holes[i]), TXT);
        }
        translate([44, ROW_BC_Y + LABEL_DY, T]) label(MATERIAL, TXT);
        // Row C: hardware, using the lib modules so the lib itself gets tested
        translate([60, ROW_BC_Y, BOSS_H]) insert_hole("M3");
        translate([60, ROW_BC_Y + LABEL_DY, T]) label("INS", TXT);
        translate([74, ROW_BC_Y, 0]) screw_hole("M3", T, head = "csk");
        translate([74, ROW_BC_Y + LABEL_DY, T]) label("CSK", TXT);
        translate([88, ROW_BC_Y, 0]) hole(m_clear("M3"), T);
        translate([88, ROW_BC_Y, T - m_nut_h("M3") - 0.2]) nut_trap("M3", m_nut_h("M3") + 0.2);
        translate([88, ROW_BC_Y + LABEL_DY, T]) label("NUT", TXT);
    }
}
