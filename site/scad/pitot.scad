// site/scad/pitot.scad — the exhaust chamber cut down its middle, with the Pitot tube in its post, for the
// build guide. Never printed. The chamber and the grille are the original STLs.
//
// Read off the chamber STL: the post runs 17.5 to 50 mm behind the flange, with a 4.1 mm hole 68 mm above
// the middle and a 6 mm wide pocket behind it, open at the back.
// NOT measured: the tube's length (REACH), and the hoses' size and exits (HOSE_*), judged from a photo.
//
// Frame: as the STLs. Y along the air, flange at y = 0, middle of the tunnel at x = z = MID.

MID    = 100;
TUBE_D = 4;         // the hole is 4.1
TUBE_Z = 168;       // height of the hole
REACH  = 70;        // tip to the front of the flange
TUBE_BACK = 36;     // where the metal tube ends, inside the pocket
HOSE_D = 4;
HOSE_Y = [60, 75];  // where the hoses leave through the roof
SHOW_D = 100;       // how much of the chamber to draw, along the air
GRILLE_T = 2;

ORIG = "../originals/";
$fa = 6; $fs = 0.4;

module half(y0, y1) intersection() {
    translate([MID - 70, y0, 130]) cube([70, y1 - y0, 120]);
    children();
}
module hose(p) for (i = [0 : len(p) - 2]) hull() for (q = [p[i], p[i + 1]])
    translate([MID, q[0], q[1]]) sphere(d = HOSE_D);
// quarter turn of radius r about (y, z), from angle a to b
function arc(y, z, r, a, b, n = 10) = [for (i = [0 : n]) let (t = a + (b - a) * i / n) [y + r * cos(t), z + r * sin(t)]];

color("#e9edf0") half(0, SHOW_D) {
    difference() {
        import(str(ORIG, "exhaust_chamber.stl"));
        for (y = HOSE_Y) translate([MID, y, 190]) cylinder(d = HOSE_D, h = 40);
    }
}
color("#aab4bc") translate([0, -GRILLE_T, 0]) half(0, GRILLE_T) import(str(ORIG, "safety_grille.stl"));
color("#f7b200") translate([MID, -REACH, TUBE_Z]) rotate([-90, 0, 0]) {
    translate([0, 0, TUBE_D / 2]) cylinder(d = TUBE_D, h = REACH + TUBE_BACK - TUBE_D / 2);
    translate([0, 0, TUBE_D / 2]) sphere(d = TUBE_D);
}
color("#3f8fd0") {
    hose(concat([[TUBE_BACK - 4, TUBE_Z]], arc(HOSE_Y[1] - 14, TUBE_Z + 14, 14, -90, 0), [[HOSE_Y[1], 250]]));
    hose(concat([[TUBE_BACK - 6, TUBE_Z + 5]], arc(HOSE_Y[0] - 12, TUBE_Z + 17, 12, -90, 0), [[HOSE_Y[0], 250]]));
}
