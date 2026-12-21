// ASSEMBLY:    smoke_rake — Rake Base (existing) + foot + N_MID mid-sections + head + nozzle.
//              Never printed. World frame and assembly order: parts/smoke_rake/common.scad.
//
// MODE "view"    everything assembled (EXPLODE spreads the parts along their insertion paths)
// MODE "section" cut through the chord line (x = 0), front half removed, to see the smoke path
// MODE "clash"   must render EMPTY (make clash):
//                  1. every pair of parts, assembled
//                  2. foot on its way in (down, -Z) vs the base
//                  3. each mid-section and the head on their way in (-Z) vs what is below
//                  4. nozzle on its way in (-Y) vs everything else

MATERIAL = "PLA";
MODE     = "view";   // [view, section, clash, clash_fit, clash_insert]
N_MID    = 1;        // [0, 1, 2] mid-sections fitted
NOZ_BORE = 6;        // [4, 6, 8]
EXPLODE  = 0;        // mm

include <../parts/smoke_rake/common.scad>

$fa = 1;
$fs = 0.4;

PATH_Z = TAIL_DROP + SPIGOT_L + 10;   // straight run down for each part
PATH_Y = SOCK_L + 10;                 // straight run in for the nozzle

module placed(i) {   // 0 foot, 1..N_MID mid-sections, N_MID + 1 head, N_MID + 2 nozzle
    e = EXPLODE * i;
    if (i == 0)
        translate([0, 0, POCKET_FLOOR_Z + e]) rake_foot();
    else if (i <= N_MID)
        translate([0, 0, POCKET_FLOOR_Z + (i - 1) * MID_H + e]) rake_mid(MID_H);
    else if (i == N_MID + 1)
        translate([0, 0, POCKET_FLOOR_Z + N_MID * MID_H + e]) rake_head();
    else
        translate([0, Y_SHOULDER + EXPLODE * 3, outlet_z(N_MID) + EXPLODE * (N_MID + 1)])
            rotate([-90, 0, 0]) rake_nozzle(NOZ_BORE);
}

LAST = N_MID + 2;
COLOURS = ["#d9822b", "#9aa5ad", "#3a7bc8", "#2e9b6a"];
function colour(i) = i == 0 ? COLOURS[0] : i <= N_MID ? COLOURS[1] : i == N_MID + 1 ? COLOURS[2] : COLOURS[3];

module assembled() {
    color("#333333") rake_base();
    for (i = [0 : LAST]) color(colour(i)) placed(i);
}

module clash_fit() {
    for (i = [0 : LAST]) intersection() { rake_base(); placed(i); }
    for (i = [0 : LAST - 1], j = [i + 1 : LAST]) intersection() { placed(i); placed(j); }
}

module clash_insert() {
    // parts 0 .. N_MID + 1 go down onto what is already there
    for (i = [0 : N_MID + 1])
        intersection() {
            union() { rake_base(); if (i > 0) for (k = [0 : i - 1]) placed(k); }
            sweep([0, 0, 1], PATH_Z) placed(i);
        }
    // the nozzle comes in from downstream
    intersection() {
        union() { rake_base(); for (k = [0 : LAST - 1]) placed(k); }
        sweep([0, 1, 0], PATH_Y) placed(LAST);
    }
}

if (MODE == "view") {
    assembled();
} else if (MODE == "section") {
    intersection() {
        assembled();
        translate([-100, -100, -100]) cube([100, 300, 400]);
    }
} else if (MODE == "clash") {
    clash_fit();
    clash_insert();
} else if (MODE == "clash_fit") {
    clash_fit();
} else if (MODE == "clash_insert") {
    clash_insert();
}
