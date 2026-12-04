// ASSEMBLY:    fan_grille — two guard halves + hose clip on the ruck EM 250's outlet spigot.
//              Never printed. World frame and assembly order: parts/fan_grille/common.scad.
//
// MODE "view"    everything assembled (EXPLODE pulls the halves apart along Y)
// MODE "section" cut through the axis (x = 0) to see the mesh, rim, sleeve and clip groove
// MODE "clash"   must render EMPTY (make clash):
//                  1. both halves vs the fan and the clip, assembled; half A vs half B
//                  2. half A on its way in (along -Y) vs the fan
//                  3. half B on its way in (along +Y) vs the fan and half A

MATERIAL = "PETG";
MODE     = "view";   // [view, section, clash, clash_fit, clash_insert]
EXPLODE  = 0;        // mm

include <../parts/fan_grille/common.scad>

$fa = 1;
$fs = 0.4;

PATH = R_MAX + 10;   // straight run each half makes onto the spigot

module half_a() { grille_half(); }
module half_b() { rotate([0, 0, 180]) grille_half(); }

module assembled() {
    color("#e8e8e8") translate([0, EXPLODE, 0]) half_a();
    color("#9ec5e8") translate([0, -EXPLODE, 0]) half_b();
    em250();
    grille_clip();
}

module clash_fit() {
    intersection() { union() { half_a(); half_b(); } union() { em250(); grille_clip(); } }
    intersection() { half_a(); half_b(); }
}

module clash_insert() {
    intersection() { em250(); sweep([0, 1, 0], PATH) half_a(); }
    intersection() { union() { em250(); half_a(); } sweep([0, -1, 0], PATH) half_b(); }
}

if (MODE == "view") {
    assembled();
} else if (MODE == "section") {
    intersection() {
        assembled();
        translate([0, -200, -300]) cube([200, 400, 400]);
    }
} else if (MODE == "clash") {
    clash_fit();
    clash_insert();
} else if (MODE == "clash_fit") {
    clash_fit();
} else if (MODE == "clash_insert") {
    clash_insert();
}
