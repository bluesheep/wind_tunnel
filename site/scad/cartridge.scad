// site/scad/cartridge.scad — the mesh cartridge between its ramps, for the build guide. Never printed.
//
// Two identical clamp rings, back to back, with the mesh between them. One ring is turned over, so
// the joints of one never sit on the joints of the other (every screw hole still lines up).
// All shapes are the original STLs; the slot between the ramps is drawn SLOT wide.
//
// Frame: X along the air, box floor at z = 0, y = 0 the middle of the box.

SLOT   = 14;        // front ramp to rear ramp (scaled off a photo of the box)
RING_T = 5;         // one clamp ring, along the air
MESH_T = 0.5;       // #20 mesh, 0.25 mm wire, woven
BOX    = 500;       // inside of the box
SHOW   = 170;       // how much of the box's corner to draw

ORIG = "../../parts/fusion/";
$fa = 3; $fs = 0.6;

// ring in the YZ plane, recessed side at x = 0, mesh side at x = RING_T
module ring() for (a = [0 : 90 : 270]) rotate([a, 0, 0]) translate([0, 0, -BOX / 2]) {
    // STL x runs along the side, STL y is the thickness (5 = recesses), STL z points into the box
    multmatrix([[0, -1, 0, RING_T], [1, 0, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]) {
        import(str(ORIG, "clamp_corner.stl"));
        import(str(ORIG, "clamp_straight.stl"));
        translate([150, 0, 0]) import(str(ORIG, "clamp_straight.stl"));
    }
}
module front_ramps() for (a = [0 : 90 : 270]) rotate([a, 0, 0]) translate([0, 0, -BOX / 2]) rotate(-90) {
    import(str(ORIG, "ramp_front_left.stl"));
    import(str(ORIG, "ramp_front_right.stl"));
}
module rear_ramps() for (a = [0 : 90 : 270]) rotate([a, 0, 0]) translate([-5, 0, -BOX / 2]) rotate(-90) {
    import(str(ORIG, "ramp_back_right.stl"));
    translate([-250, 0, 0]) import(str(ORIG, "ramp_back_left.stl"));
}
module rings() for (m = [0, 1]) mirror([m, 0, 0]) translate([-RING_T - MESH_T / 2, 0, 0]) ring();
module mesh() {
    for (y = [-BOX / 2 : 5 : BOX / 2]) {
        translate([-MESH_T / 2, y, -BOX / 2]) cube([MESH_T, 0.8, BOX]);
        translate([-MESH_T / 2, -BOX / 2, y]) cube([MESH_T, BOX, 0.8]);
    }
}

// one corner of it. Cut inside each colour, so the cut faces keep the colour.
module cut() intersection() {
    translate([-60, -BOX / 2 - 1, -BOX / 2 - 1]) cube([120, SHOW, SHOW]);
    children();
}
color("#f7b200") cut() translate([-SLOT / 2, 0, 0]) front_ramps();
color("#f7b200") cut() translate([SLOT / 2, 0, 0]) rear_ramps();
color("#22262a") cut() rings();
color("#aab4bc") cut() mesh();
