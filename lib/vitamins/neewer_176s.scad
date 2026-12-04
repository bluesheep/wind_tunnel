// VITAMIN:  Neewer 176S LED video light (wired, bi-colour 3200-5600 K), used WITHOUT its
//           ball-head shoe mount: the only fixing point is the 1/4"-20 socket.
// SOURCE:   Neewer listing drawing ("Neewer Upgraded 176S Version, 264 LED Video Light",
//           Amazon): body 14.2 x 9.4 x 3.3 cm (5.6 x 3.7 x 1.3 in).
//           Socket centred on the bottom edge, seen landscape: the user, 2026-12-02.
//           NOT measured: the depth at the bottom edge, the socket's distance from the back,
//           the socket's thread depth, the corner radius, the knobs on the back. Measure them
//           and fix them here.
//
// Needs lib/vitamins/fasteners.scad (UNC_QUARTER_D).
//
// Origin: centre of the socket mouth on the bottom edge, light standing landscape.
// +X along its length, +Z up the light, LED face towards -Y, back (screen, knobs) towards +Y.

NEEWER_176S         = [142, 33, 94];  // length (X), depth (Y), height (Z)
NEEWER_SOCKET_BACK  = 16.5;           // socket centre to the back face (assumed centred)
NEEWER_SOCKET_DEPTH = 6.0;            // usable thread depth of the socket
NEEWER_R            = 4;              // corner radius, seen from the front

module neewer_176s() {
    s = NEEWER_176S;
    color("#2a2a2a") difference() {
        translate([0, NEEWER_SOCKET_BACK, 0]) rotate([90, 0, 0])
            linear_extrude(s.y) translate([-s.x / 2, 0]) rrect2d([s.x, s.z], NEEWER_R);
        translate([0, 0, -EPS]) cylinder(d = UNC_QUARTER_D, h = NEEWER_SOCKET_DEPTH + EPS);
    }
    // LED face, to show which way it points
    color("#fff4d0")
        translate([-s.x / 2 + 6, NEEWER_SOCKET_BACK - s.y - 0.2, 6]) cube([s.x - 12, 0.2 + EPS, s.z - 12]);
}
