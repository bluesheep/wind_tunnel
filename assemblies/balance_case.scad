// ASSEMBLY:    balance_case — body + cover + Core2 + PaHub + 2x Weight-I2C + rail, T-nuts
//              and bolts. Never printed. World frame and assembly order:
//              parts/balance_case/common.scad.
//
// MODE "view"    everything assembled (EXPLODE drops the cover)
// MODE "section" cut through the middle channel (x = 0) to see the tilt and the stack-up
// MODE "front"   as seen standing in front of the rig (for the front-view render)
// MODE "clash"   must render EMPTY (make clash):
//                  1. body + cover vs every bought part, assembled
//                  2. body vs each part on its way in, in assembly order:
//                     bolts from below, Core2 + Port A plug up its pocket, USB plug through
//                     the left wall, units from the back, late plugs, then the cover from
//                     below vs the body and everything in it
//                  3. bolt tips short of the rail's channel floor

MATERIAL = "PLA";
MODE     = "view";   // [view, section, front, clash, clash_fit, clash_insert]
EXPLODE  = 0;        // mm

include <../parts/balance_case/common.scad>

$fa = 1;
$fs = 0.4;

// Straight run a plug needs before it seats. Further out, the hand steers it.
LATE_PLUG_PATH = 15;

module assembled() {
    color("#e8e8e8") body();
    color("#9ec5e8") translate([0, 0, -EXPLODE]) cover();
    vitamins();
    rail(); tnuts(); rail_bolts();
}

module clash_fit() {
    intersection() {
        union() { body(); cover(); }
        union() { vitamins(); rail(); tnuts(); rail_bolts(); }
    }
    intersection() { rail_bolts(); rail(); }
}

module clash_insert() {
    intersection() { body(); sweep([0, 0, -1], 70) rail_bolts(); }
    intersection() { body(); sweep(-CORE_UP, H / cos(TILT) + 5) core2_group(bend = false); }
    intersection() { body(); sweep([-1, 0, 0], 30) core2_usb(); }
    for (i = [0 : len(UNITS) - 1]) {
        intersection() { body(); sweep([0, 1, 0], unit_l(UNITS[i]) + 30) unit_group(i); }
        intersection() {
            body();
            if (UNITS[i] == "pahub") sweep([0, 0, -1], LATE_PLUG_PATH) unit_late_plugs(i);
            else sweep([0, 1, 0], LATE_PLUG_PATH) unit_late_plugs(i);
        }
    }
    intersection() { union() { body(); vitamins(); } sweep([0, 0, -1], H + 5) cover(); }
}

if (MODE == "view") {
    assembled();
} else if (MODE == "section") {
    intersection() {
        assembled();
        translate([0, -100, -100]) cube([200, 300, 200]);
    }
} else if (MODE == "front") {
    assembled();
} else if (MODE == "clash") {
    clash_fit();
    clash_insert();
} else if (MODE == "clash_fit") {
    clash_fit();
} else if (MODE == "clash_insert") {
    clash_insert();
}
