// ASSEMBLY:    airspeed_mount — 2020 upright + T-nut + bolt + holster + closed case.
//              Never printed. World frame: see the mount section of
//              parts/airspeed_case/common.scad.
//
// MODE "view"    everything assembled (EXPLODE pulls the case out of the holster)
// MODE "section" cut through the bolt (x = 0) to see the tilt, key and bolt
// MODE "clash"   must render EMPTY (make clash):
//                  1. holster vs upright, bolt, T-nut and the case unit, assembled
//                  2. bolt vs the upright (tip short of the channel floor) and vs the case
//                  3. holster vs the case sliding in from the open end, then the
//                     USB plug going in through the end stop
//                  4. holster vs the bolt going in down its counterbore
// MATERIAL is the holster's. The case's own fits come from CASE_MATERIAL.

MATERIAL = "PLA";
MODE     = "view";   // [view, section, clash]
EXPLODE  = 0;        // mm, along the screen normal

include <../parts/airspeed_case/common.scad>

$fa = 1;
$fs = 0.4;

SLIDE_L = HOL_HI.x - HOL_LO.x + 5;   // case slides this far along case X to be clear

module assembled() {
    color("#e8a33c") mount();
    upright();
    slot_tnut();
    slot_bolt();
    multmatrix(CASE_M) translate([0, 0, EXPLODE]) {
        base();
        color("#9ec5e8") lid();
        vitamins();
        usb_plug();
    }
}

if (MODE == "view") {
    assembled();
} else if (MODE == "section") {
    intersection() {
        assembled();
        translate([0, -50, -200]) cube([200, 200, 400]);
    }
} else if (MODE == "clash") {
    intersection() {
        mount();
        union() { upright(); slot_tnut(); slot_bolt(); multmatrix(CASE_M) { case_unit(); usb_plug(); } }
    }
    intersection() { slot_bolt(); union() { upright(); multmatrix(CASE_M) case_unit(); } }
    intersection() { mount(); multmatrix(CASE_M) sweep_x(SLIDE_L, +1) case_unit(); }
    intersection() { mount(); multmatrix(CASE_M) sweep_x(USB_PLUG_L + 5, -1) usb_plug(); }
    intersection() { mount(); for (dy = [0 : 1 : Y_HI_W]) translate([0, dy, 0]) slot_bolt(); }
}
