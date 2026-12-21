// site/scad/contraction.scad — the contraction pulled apart, for the build guide. Never printed.
// Same frame as tunnel.scad: air moves along +X. One colour per kind of part.
// GAP spreads the three rings along X and the pieces of each ring outwards.

GAP = 45;
ORIG = "../../parts/fusion/";
$fa = 3; $fs = 1;

module ring(dx, name, dir, colour)
    for (a = [0 : 90 : 270]) rotate([a, 0, 0])
        translate([dx, -250 + dir.x * GAP, -250 + dir.y * GAP])
            color(colour) import(str(ORIG, name, ".stl"));

ring(-1.6 * GAP, "inlet_corner", [-0.7, 0.7], "#f7b200");
ring(-1.6 * GAP, "inlet_middle", [0, 0.7], "#7fa9c4");
ring(0, "middle_corner", [-0.7, 0.7], "#e9ecee");
color("#5b6770") translate([1.8 * GAP, -250, -250]) import(str(ORIG, "contraction_collar.stl"));
