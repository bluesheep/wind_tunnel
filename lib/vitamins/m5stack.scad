// lib/vitamins/m5stack.scad — M5Stack Core2 v1.1, Unit Weight-I2C, Unit PaHub v2.1, and
// the plugs that go into them.
//
// SOURCES (all "Model size" drawings, first-angle projection, unit mm):
//   Core2 v1.1 (SKU K010-V11): https://docs.m5stack.com/en/core/Core2_v1.1
//     Dimensioned: 54 x 54 x 16.5; back holes 4x Ø3.2 on 44 x 44; keyhole Ø2.7.
//     Left side, top to bottom: power button, USB-C, Port A (red Grove). Bottom: microSD,
//     reset. Right side: speaker. Side and bottom feature positions are SCALED off the
//     drawing (about ±0.5), not dimensioned; first-angle, so the bottom view sits above the
//     front view with the back face nearest it. Front rim width and corner radius are estimates.
//   microSD card: SD Association microSD outline, 11 x 15 x 1.0 (max).
//   Unit Weight-I2C (SKU U180): https://docs.m5stack.com/en/unit/Unit-Weight%20I2C
//     Dimensioned: 32 x 24 x 8 body, 11.3 over the HT3.96 header, R4 corners, Grove 10 x 5.2,
//     header 16 wide and 7.4 tall, LEGO holes Ø5 16 apart, 12 from the Grove end.
//     Header length along the unit (10) is scaled off the drawing.
//   Unit PaHub v2.1 (SKU U040-B-V21): https://docs.m5stack.com/en/unit/Unit-PaHub%20v2.1
//     Dimensioned: 48 x 24 x 8 body, 10.8 over the sockets, R4 corners, Grove 10 x 5.2,
//     LEGO holes Ø5 16 apart, 12 from the input end. Output socket positions are scaled.
//   Plugs (Grove HY2.0-4P, HT3.96 pluggable terminal block): APPROX clearance boxes, not
//   from drawings. Measure yours if a fit is tight.
//
// Requires lib/all.scad and lib/vitamins/usb_c.scad (include them first).

// ---- Plugs ------------------------------------------------------------------------
GROVE_PLUG   = [10.0, 5.2];  // cross-section = the socket opening (long side, short side)
GROVE_PLUG_L = 8;            // approx: housing + strain relief beyond the socket face
GROVE_BEND   = 6;            // approx: space for the cable to turn

// Grove plug in a side-entry socket. Origin: centre of the socket face. Plug runs along
// -Y (out of the socket); long side along X, short side along Z.
module grove_plug(bend = true) {
    p = GROVE_PLUG;
    color("white") translate([-p.x / 2, -GROVE_PLUG_L, -p.y / 2]) cube([p.x, GROVE_PLUG_L, p.y]);
    if (bend) color("red", 0.4)
        translate([-p.x / 2, -GROVE_PLUG_L - GROVE_BEND, -p.y / 2]) cube([p.x, GROVE_BEND, p.y]);
}

// ---- Units (Weight-I2C, PaHub) -----------------------------------------------------
// Unit frame: lying with face A (the connector face, not the "M5" face) up.
// x across the 24 mm width (centred), y along the length from the Grove (input) end at
// y = 0, z from the back face at z = 0 to face A at z = UNIT_T.
UNIT_W      = 24;
UNIT_T      = 8;
UNIT_R      = 4;             // plan corner radius
UNIT_LEGO_D = 5;
UNIT_LEGO   = [[-8, 12], [8, 12]];
WEIGHT_L    = 32;
PAHUB_L     = 48;

// Grove socket: flush with face A, centred across the width, opening on the y = 0 end.
UNIT_GROVE_Z = UNIT_T - GROVE_PLUG.y / 2;    // socket centre height

// Weight-I2C load-cell header (HT3.96, 4 pin) at the far end, standing proud of face A.
HT396_W     = 16;            // header width (x)
HT396_L     = 10;            // header length along the unit (scaled)
HT396_PROUD = 3.3;           // above face A (11.3 - 8)
HT396_IN    = 4.1;           // opening reaches this far below face A, inside the body
// Mating plug with screw terminals: APPROX envelope behind the far end.
HT396_PLUG   = [17, 12];     // width (x), height (z, from the bottom of the opening)
HT396_PLUG_L = 12;           // beyond the unit's end
HT396_BEND   = 6;            // wires leaving the plug

// PaHub outputs: top-entry sockets on face A, [x, y-from-far-end, size x, size y].
PAHUB_PROUD = 2.8;           // socket housings above face A (10.8 - 8)
PAHUB_OUTS  = [[-4.85,  6.85, 9.5, 4.9], [ 5.15,  6.85, 9.5, 4.9],
               [-7.25, 15.25, 4.7, 9.5], [ 7.25, 15.25, 4.7, 9.5],
               [-7.25, 25.75, 4.7, 9.5], [ 7.25, 25.75, 4.7, 9.5]];
PAHUB_OUT_PLUG_H = 7;        // approx: plug above the socket top
PAHUB_OUT_BEND   = 6;

module _unit_body(l) {
    difference() {
        translate([0, 0, 0]) linear_extrude(UNIT_T)
            translate([-UNIT_W / 2, 0]) rrect2d([UNIT_W, l], UNIT_R);
        for (h = UNIT_LEGO) translate([h.x, h.y, -1]) cylinder(d = UNIT_LEGO_D, h = UNIT_T + 2);
        // Grove socket opening
        translate([-GROVE_PLUG.x / 2, -EPS, UNIT_T - GROVE_PLUG.y]) cube([GROVE_PLUG.x, 3, GROVE_PLUG.y + 1]);
    }
}

module m5_weight() {
    color("#d9d9d9") _unit_body(WEIGHT_L);
    color("#2a6f2a") translate([-HT396_W / 2, WEIGHT_L - HT396_L, UNIT_T])
        cube([HT396_W, HT396_L, HT396_PROUD]);
}

module m5_pahub() {
    color("#d9d9d9") _unit_body(PAHUB_L);
    color("white") for (o = PAHUB_OUTS)
        translate([o[0] - o[2] / 2, PAHUB_L - o[1] - o[3] / 2, UNIT_T]) cube([o[2], o[3], PAHUB_PROUD]);
}

// Plug in a unit's input Grove socket (unit frame).
module m5_unit_grove_plug(bend = true) {
    translate([0, 0, UNIT_GROVE_Z]) grove_plug(bend);
}

// HT3.96 plug in a Weight-I2C unit's header (unit frame).
module m5_weight_ht_plug(bend = true) {
    z0 = UNIT_T - HT396_IN;
    color("#2f8f2f") translate([-HT396_PLUG.x / 2, WEIGHT_L, z0])
        cube([HT396_PLUG.x, HT396_PLUG_L, HT396_PLUG.y]);
    if (bend) color("red", 0.4) translate([-HT396_PLUG.x / 2, WEIGHT_L + HT396_PLUG_L, z0])
        cube([HT396_PLUG.x, HT396_BEND, HT396_PLUG.y]);
}

// Plug in PaHub output i (0, 1: far end; 2..5: sides), unit frame.
module m5_pahub_out_plug(i, bend = true) {
    o = PAHUB_OUTS[i];
    z0 = UNIT_T + PAHUB_PROUD;
    color("white") translate([o[0] - o[2] / 2, PAHUB_L - o[1] - o[3] / 2, z0])
        cube([o[2], o[3], PAHUB_OUT_PLUG_H]);
    if (bend) color("red", 0.4) translate([o[0] - o[2] / 2, PAHUB_L - o[1] - o[3] / 2, z0 + PAHUB_OUT_PLUG_H])
        cube([o[2], o[3], PAHUB_OUT_BEND]);
}

// ---- Core2 v1.1 ----------------------------------------------------------------------
// Origin: centre of the front (screen) face. x to the right as you face the screen, y up,
// z out of the screen. The body fills z = -CORE2_SIZE.z .. 0.
CORE2_SIZE = [54, 54, 16.5];
CORE2_R    = 4;              // plan corner radius (estimate)
CORE2_RIM  = 1.5;            // plastic rim round the touch glass (estimate)
CORE2_SCREEN = [40.8, 30.6]; // 2.0" 320 x 240 active area (visual only)
CORE2_SCREEN_Y = 4;          // screen centre above the body centre (visual only)

// Left-side features: [name, centre from the top edge, centre from the BACK face,
//                      size along the depth (z), size along the height (y)]. Scaled.
CORE2_LEFT = [["power", 13.9, 8.3, 10.0, 7.6],
              ["usb",   27.0, 8.5,  3.4, 9.3],
              ["porta", 40.9, 7.6,  5.5, 10.4]];

// Bottom-face features: [name, centre from the LEFT edge (facing the screen), centre from
//                        the BACK face, size along x, size along the depth (z)]. Scaled.
CORE2_BOTTOM = [["sd",    20.4, 8.5, 13.0, 2.3],     // microSD slot, card goes in upwards
                ["reset", 42.1, 9.2,  9.6, 7.0]];    // RST button

MICROSD = [11, 15, 1.0];     // card width, length, thickness

function _core2_left(name) = [for (r = CORE2_LEFT) if (r[0] == name) r][0];
// [y, z] of a left-side feature centre, Core2 frame.
function core2_left_yz(name) = let(r = _core2_left(name))
    [CORE2_SIZE.y / 2 - r[1], -CORE2_SIZE.z + r[2]];
// [depth (z), height (y)] of a left-side feature.
function core2_left_size(name) = let(r = _core2_left(name)) [r[3], r[4]];

function _core2_bottom(name) = [for (r = CORE2_BOTTOM) if (r[0] == name) r][0];
// [x, z] of a bottom-face feature centre, Core2 frame.
function core2_bottom_xz(name) = let(r = _core2_bottom(name))
    [r[1] - CORE2_SIZE.x / 2, -CORE2_SIZE.z + r[2]];
// [width (x), depth (z)] of a bottom-face feature.
function core2_bottom_size(name) = let(r = _core2_bottom(name)) [r[3], r[4]];

module core2_outline2d(grow = 0) {
    rrect2d([CORE2_SIZE.x + 2 * grow, CORE2_SIZE.y + 2 * grow], CORE2_R + grow, center = true);
}

module m5_core2() {
    s = CORE2_SIZE;
    color("#3a3a3a") translate([0, 0, -s.z]) linear_extrude(s.z - 0.3) core2_outline2d();
    color("#151515") translate([0, 0, -0.3]) linear_extrude(0.3) core2_outline2d(-CORE2_RIM);
    color("#2b4fa8") translate([0, CORE2_SCREEN_Y, -0.1])
        linear_extrude(0.11) square(CORE2_SCREEN, center = true);
    // left-side features, shown as shallow dark patches
    color("#111") for (r = CORE2_LEFT) let(c = core2_left_yz(r[0]))
        translate([-s.x / 2 - 0.05, c[0] - r[4] / 2, c[1] - r[3] / 2]) cube([0.1, r[4], r[3]]);
    color("#111") for (r = CORE2_BOTTOM) let(c = core2_bottom_xz(r[0]))
        translate([c[0] - r[3] / 2, -s.y / 2 - 0.05, c[1] - r[4] / 2]) cube([r[3], 0.1, r[4]]);
}

// microSD card fully in its slot (Core2 frame): its end is flush with the bottom face and it
// comes out straight down the screen's -y.
module m5_core2_sd_card() {
    c = core2_bottom_xz("sd");
    color("#333") translate([c[0] - MICROSD.x / 2, -CORE2_SIZE.y / 2, c[1] - MICROSD.z / 2])
        cube([MICROSD.x, MICROSD.y, MICROSD.z]);
}

// Cable plugs in the Core2's left side (Core2 frame).
module m5_core2_usb_plug(l = USBC_PLUG_L) {
    c = core2_left_yz("usb");
    // receptacle is upright: overmold width along y, thickness along z, cable along -x
    translate([-CORE2_SIZE.x / 2, c[0], c[1]]) usbc_plug(l);
}

module m5_core2_porta_plug(bend = true) {
    c = core2_left_yz("porta");
    // socket is upright: long side along y, short side along z; plug runs along -x
    translate([-CORE2_SIZE.x / 2, c[0], c[1]]) rotate([0, 0, -90]) grove_plug(bend);
}
