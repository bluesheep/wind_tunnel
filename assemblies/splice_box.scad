// ASSEMBLY:    splice_box — base + lid + 2 TPU grommets + 3-pole lever connector + two flat
//              LED strip cables + 2 M3 countersunk screws. Never printed. Not part of the
//              wind tunnel.
//              Frame and assembly order: parts/splice_box/common.scad.
//
// MODE "view"     lid lifted EXPLODE mm, to see inside
// MODE "closed"   everything assembled
// MODE "section"  closed, cut along the cable's centre line (y = 0)
// MODE "clash"    must render EMPTY (make clash):
//                   1. assembled: base and lid vs connector, cables, grommets and screws,
//                      and vs each other; grommets vs cables
//                   2. on the way in: connector + cables + grommets lowered into the base,
//                      lid lowered over them, screws pushed up through the lugs
// The grommets are drawn as fitted (squeezed), so they touch the cable, slot and key
// exactly; the printed ones are GROM_SQ / GROM_SIDE bigger.

MATERIAL = "PETG";
MODE     = "view";   // [view, closed, section, clash]
EXPLODE  = 25;       // mm, lid lift in "view"

include <../parts/splice_box/common.scad>

$fa = 1;
$fs = 0.4;

LIFT = Z_TOP + 5;    // sweeps start this far above / below the final position

module assembled(lift = 0) {
    color("#4a7a4a") base();
    wired_connector();
    translate([0, 0, lift]) color("#6aa06a", lift > 0 ? 0.5 : 1) lid();
    if (lift == 0) screws();
}

if (MODE == "view") {
    assembled(EXPLODE);
} else if (MODE == "closed") {
    assembled();
} else if (MODE == "section") {
    intersection() {
        assembled();
        translate([-100, 0, -10]) cube([200, 100, 100]);
    }
} else if (MODE == "clash") {
    // 1. assembled
    intersection() { union() { base(); lid(); } union() { wired_connector(); screws(); } }
    intersection() { base(); lid(); }
    for (mx = [0, 1]) mirror([mx, 0, 0])
        intersection() { translate([X_SLOT, 0, Z_GF]) grommet(fitted = true); translate([0, 0, Z_CB]) flat_cable(100); }
    // 2. on the way in
    intersection() { base(); sweep([0, 0, 1], LIFT) wired_connector(); }
    intersection() { union() { base(); wired_connector(); } sweep([0, 0, 1], LIFT) lid(); }
    intersection() { union() { base(); lid(); } sweep([0, 0, -1], LIFT) screws(); }
}
