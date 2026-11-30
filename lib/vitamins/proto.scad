// lib/vitamins/proto.scad — prototyping hardware: perf board, 2.54 mm headers, JST-XH.
// Header and JST sizes are typical catalogue values. Envelopes marked "approx" are
// clearance boxes, not exact shapes.

PITCH          = 2.54;
PERF_T         = 1.6;     // FR4 perf board thickness (some boards are 1.2: measure)

HDR_FEMALE_H   = 8.5;     // standard female header insulator height
HDR_MALE_PLASTIC = 2.5;   // male header spacer

JST_XH_PITCH   = 2.5;
JST_XH_D       = 5.75;    // B#B-XH-A vertical header, depth
JST_XH_H       = 7.0;     // header height above board
JST_XH_MATED_H = 10.0;    // approx: header + XHP plug above board
JST_XH_WIRE_BEND = 3.0;   // approx: space for wires leaving the top of the plug
function jst_xh_w(n) = (n - 1) * JST_XH_PITCH + 4.9;

// Perf board lying on z = 0, corner at the origin.
module perfboard(size, t = PERF_T, holes = true) {
    nx = floor((size.x - 2) / PITCH);
    ny = floor((size.y - 2) / PITCH);
    color("#4e7d3a") difference() {
        cube([size.x, size.y, t]);
        if (holes)
            for (i = [0 : nx - 1], j = [0 : ny - 1])
                translate([(size.x - (nx - 1) * PITCH) / 2 + i * PITCH,
                           (size.y - (ny - 1) * PITCH) / 2 + j * PITCH, -EPS])
                    cylinder(d = 1.0, h = t + 2 * EPS, $fn = 8);
    }
}

// Female header, n pins along +X, first pin centred on the origin, sitting on z = 0.
module female_header(n) {
    color("#303030") translate([-PITCH / 2, -PITCH / 2, 0]) cube([n * PITCH, PITCH, HDR_FEMALE_H]);
}

// JST-XH vertical header with mated plug and wire-bend envelope (approx).
// Pins along +Y, centred on the origin, sitting on z = 0.
module jst_xh_mated(n) {
    w = jst_xh_w(n);
    color("white") translate([-JST_XH_D / 2, -w / 2, 0]) cube([JST_XH_D, w, JST_XH_MATED_H]);
    color("red", 0.4) translate([-JST_XH_D / 2, -w / 2, JST_XH_MATED_H])
        cube([JST_XH_D, w, JST_XH_WIRE_BEND]);
}
