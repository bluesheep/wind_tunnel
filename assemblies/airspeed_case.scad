// ASSEMBLY:    airspeed_case — base + lid + bought parts. Never printed.
//
// MODE "view"    everything assembled (EXPLODE lifts the lid)
// MODE "section" cut along the centreline (y) to see the stack-up
// MODE "clash"   must render EMPTY (make clash):
//                  1. printed parts vs bought parts in their final positions
//                  2. the base vs each group's path as it is lowered straight in
//                     (board group, then sensor), with the lid off
//
//   make out/airspeed_case.png
//   make clash

MATERIAL = "PLA";
MODE     = "view";   // [view, section, clash, clash_fit, clash_insert]
EXPLODE  = 0;        // mm

include <../parts/airspeed_case/common.scad>

$fa = 1;
$fs = 0.4;

module clash_fit()    intersection() { union() { base(); lid(); } vitamins(); }
module clash_insert() {
    intersection() { base(); sweep_down() board_group(holes = false); }
    intersection() { base(); sweep_down() sensor_group(); }
}

if (MODE == "view") {
    color("#d8d8d8") base();
    color("#9ec5e8", 0.85) translate([0, 0, EXPLODE]) lid();
    vitamins();
} else if (MODE == "section") {
    intersection() {
        union() {
            color("#d8d8d8") base();
            color("#9ec5e8") lid();
            vitamins();
        }
        translate([-50, INT_W / 2, -50]) cube([300, 100, 100]);
    }
} else if (MODE == "clash") {
    clash_fit();
    clash_insert();
} else if (MODE == "clash_fit") {
    clash_fit();
} else if (MODE == "clash_insert") {
    clash_insert();
}
