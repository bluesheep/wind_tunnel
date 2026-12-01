// parts/balance_case/common.scad — shared geometry for the balance electronics case.
// Included by parts/balance_case_body.scad, parts/balance_case_cover.scad and
// assemblies/balance_case.scad. Change layout here only, so the parts always match.
//
// Holds: an M5Stack Core2 v1.1 on the front, screen tipped up by TILT; behind it 1x Unit
// PaHub v2.1 and 2x Unit Weight-I2C in channels that hang from the top plate.
// Where: under the inspection chamber, bolted up into the downward-facing slot of the
// chamber's front bottom 2020 rail with 2 M5 T-nuts.
//
// World frame: X along the rail, +X to your RIGHT as you face the rig. Y away from you
// (back, under the chamber). Z up. The rail's front face is y = 0, its bottom face z = 0;
// its bottom slot runs along X at y = RAIL_SLOT_Y. The case is centred on x = 0.
//
// Two printed parts:
//   body   top plate, side walls, front face with the screen window, Core2 pocket, cable
//          bay, unit channels. Open at the bottom and the back. Printed upside down.
//   cover  floor and back plate in one L. Closes the bottom and back, and holds the Core2
//          and the units in. 4 screws from below.
//
// Assembly order. Every part goes in along a straight path; `make clash` sweeps each one.
//   1. Drop 2 M5 T-nuts into the rail's bottom slot, about BOLT_DX apart.
//   2. Hold the empty body up to the rail. Push an M5x10 up through each bolt pad from below
//      (left one in the cable bay, right one in the right bay) and tighten with a 4 mm hex
//      key. Nothing else is in the body yet, so the key goes straight up.
//   3. Plug a Grove cable into the Core2's Port A. Slide the Core2 up into its pocket from
//      below, screen out. The plug rides up the open slot in the pocket wall into the bay.
//   4. Plug the USB-C cable in through the left wall.
//   5. Plug the Core2's Grove cable into the PaHub's input and a Grove cable into each
//      Weight unit. Slide each unit in from the back, Grove end first, until it stops:
//      PaHub on the left, Weight units in the middle and right.
//   6. Plug the Weight cables into the PaHub's two far-end outputs, from below.
//   7. Plug the load-cell plugs onto the Weight units' back ends.
//   8. Lift the cover on from below; the notches in its back plate pass round the load-cell
//      plugs. 4x M3x8 countersunk screws up into the body's inserts.
//
// Units are held: up by the top plate, down by the 45° lips on the channel rails, sideways
// by the rails, forwards by the front posts, backwards by the cover's back plate.
// The Core2 is held: back by the pocket wall, forwards by the lips round the window (the
// bottom lip is on the cover), up by the top plate, down by the cover's wedge, sideways by
// the pocket walls.

include <../../lib/all.scad>
include <../../lib/vitamins/usb_c.scad>
include <../../lib/vitamins/m5stack.scad>
include <../../lib/vitamins/profile_2020.scad>
include <../../lib/vitamins/fasteners.scad>

// ---- Layout choices -----------------------------------------------------------------
// Fits are sized for this material, whichever part file includes this one.
CASE_MATERIAL = "PLA";
PROFILE    = "vslot";       // [vslot, btype] the chamber rail, lib/vitamins/profile_2020.scad
TILT       = 15;            // deg, screen tipped up from vertical (same as the airspeed display)
FRONT_Y    = 0;             // case front edge at the top: flush with the rail's front face
RAIL_SLOT_Y = P2020 / 2;    // bottom slot centre, from the rail's front face
UNITS      = ["pahub", "weight", "weight"];   // channels, left to right as you face it

// ---- Shell ----------------------------------------------------------------------------
WALL       = 2.25;          // side walls, 5 lines
SKIN       = 1.8;           // front face in front of the Core2, 4 lines
TOP_T      = 3.0;           // top plate, 15 layers
PW         = 1.8;           // Core2 pocket side and back walls
BAY_W      = 14;            // cable bay left of the Core2, and the bolt bay right of it
LIP_W      = 1.5;           // window lips over the Core2's front rim (rim is CORE2_RIM)
WINDOW_CHAMFER = 1.0;       // finger chamfer round the window
R_OUT      = 3;             // outer vertical edge radius
WEDGE_MIN  = 1.0;           // cover wedge under the Core2, at its thinnest
FLOOR_T    = 2.25;          // cover floor
BACK_T     = 2.25;          // cover back plate
TONGUE     = [1.2, 1.2];    // back plate tongue into the top plate: width (y), height (z)

// ---- Rail bolts -------------------------------------------------------------------------
RAIL_BOLT  = "M5";
SLOT_REACH = 5.0;           // bolt tip above the rail's bottom face
SEAT_MIN   = 4.0;           // plastic under the bolt head
PAD_D      = 12;            // bolt pad under the top plate

// ---- Unit channels ----------------------------------------------------------------------
RAIL_T     = 1.8;           // channel rails, 4 lines
UNIT_LIP   = 1.5;           // lip under each long edge of a unit (PaHub side sockets start 2.4 in)
LIP_TIP    = 0.6;           // lip thickness at its tip
POST       = [5, 2];        // front stops: width across the channel, length along Y
PLUG_SPACE = GROVE_PLUG_L + GROVE_BEND;   // in front of the PaHub's input socket

// ---- Cover screws ---------------------------------------------------------------------
COVER_SCREW = "M3";
COVER_HEAD  = "csk";
BOSS        = 8;            // insert boss, square
BOSS_FRONT_Y = 20;          // front bosses: behind the bolt access in the bays

// ---- Derived ------------------------------------------------------------------------------
CLR  = gap("loose", CASE_MATERIAL);    // bought parts to printed walls
FIT  = gap("slide", CASE_MATERIAL);    // cover to body
UCLR = CLR;                            // units in their channels

C2   = CORE2_SIZE;
POCKET = [C2.x / 2 + CLR, C2.y / 2 + CLR];        // pocket half-width, top (Core2 frame)
Z_FRONT = CLR;                                    // pocket front = skin inner face (z_C)
Z_SKIN  = CLR + SKIN;                             // case front face (z_C)
Z_PBACK = -C2.z - CLR;                            // pocket back (z_C)
W       = 2 * (POCKET.x + PW + BAY_W + WALL);     // case width

// Core2 frame -> world: x -> X, y (up the screen) -> up and back, z (out of the screen) ->
// towards you and up.
CORE_AXES = [[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0], [0, 0, 0, 1]];
function _c2z(p) = p.y * cos(TILT) + p.z * sin(TILT);       // world z of a Core2-frame point, before P
function _c2y(p) = p.y * sin(TILT) - p.z * cos(TILT);       // world y, before P
// Pocket's top front corner touches the top plate.
P_Z  = -TOP_T - _c2z([0, POCKET.y, Z_FRONT]);
// The front face meets the top face at y = FRONT_Y.
_YC_TOP = (-P_Z - Z_SKIN * sin(TILT)) / cos(TILT);
P_Y  = FRONT_Y - _c2y([0, _YC_TOP, Z_SKIN]);
CORE_M = m_tr([0, P_Y, P_Z]) * m_rx(-TILT) * CORE_AXES;
function c2w(p) = m_apply(CORE_M, p);

// World y of the plane z_C = zc (Core2 frame) at world height z.
function yplane(zc, z) = let(yc = (z - P_Z - zc * sin(TILT)) / cos(TILT))
    P_Y + yc * sin(TILT) - zc * cos(TILT);

// Body bottom: below the Core2's lowest corner by the wedge.
Z_BOT  = c2w([0, -POCKET.y, Z_PBACK]).z - WEDGE_MIN;
Z_LOW  = Z_BOT - FLOOR_T;                          // bottom of the cover
H      = -Z_LOW;

// Units hang under the top plate, face A down.
Z_UTOP = -TOP_T - UCLR;                            // unit back face (up)
Z_UA   = Z_UTOP - UNIT_T;                          // unit face A (down)
Z_LIP  = Z_UA - UCLR;                              // top of the lips at the rails
Z_RAIL_BOT = Z_LIP - UNIT_LIP - LIP_TIP;
CH_W   = UNIT_W + 2 * UCLR;                        // channel width
CH_PITCH = CH_W + RAIL_T;
function ch_x(i) = (i - (len(UNITS) - 1) / 2) * CH_PITCH;
function unit_l(t) = t == "pahub" ? PAHUB_L : WEIGHT_L;

// Depth: the PaHub's input plug needs PLUG_SPACE behind the pocket wall at the top.
Y_WALL_TOP = yplane(Z_PBACK - PW, -TOP_T);         // pocket wall's back face, highest point
Y_UBACK = Y_WALL_TOP + PLUG_SPACE + PAHUB_L + UCLR;   // units' back ends
Y_BACK  = Y_UBACK + UCLR + BACK_T;                 // case back face
function unit_front(t) = Y_UBACK - unit_l(t);
Y_RAIL_FRONT = min([for (t = UNITS) unit_front(t)]) - UCLR - POST.y;

// Unit frame (lying face A up) -> world (hanging face A down, Grove end to the front).
function unit_m(i) = m_tr([ch_x(i), unit_front(UNITS[i]), Z_UTOP]) *
                     [[-1, 0, 0, 0], [0, 1, 0, 0], [0, 0, -1, 0], [0, 0, 0, 1]];

// Rail bolts
RAIL_BOLT_L = std_len(SEAT_MIN + SLOT_REACH);
SEAT    = RAIL_BOLT_L - SLOT_REACH;                // top plate thickness at the pads
BOLT_X  = POCKET.x + PW + BAY_W / 2;
BOLT_DX = 2 * BOLT_X;
BOLTS   = [[-BOLT_X, RAIL_SLOT_Y], [BOLT_X, RAIL_SLOT_Y]];

// Cover screws
COVER_SCREW_L = std_len(FLOOR_T + m_insert_l(COVER_SCREW));
_BX = W / 2 - WALL - BOSS / 2;
BOSSES = [[-_BX, BOSS_FRONT_Y], [_BX, BOSS_FRONT_Y],
          [-_BX, Y_BACK - BACK_T - FIT - BOSS / 2], [_BX, Y_BACK - BACK_T - FIT - BOSS / 2]];

// Notches in the back plate for the Weight units' load-cell plugs.
NOTCH_W  = HT396_PLUG.x + 2 * CLR;
NOTCH_Z  = Z_UTOP - (UNIT_T - HT396_IN + HT396_PLUG.y) - CLR;   // notch bottom

assert(in_list(RAIL_BOLT, STOCK_TNUTS), str(RAIL_BOLT, " T-nuts are not in stock (lib/fit.scad)"));
assert(SLOT_REACH >= tnut_reach_min(PROFILE, RAIL_BOLT) && SLOT_REACH <= tnut_reach_max(PROFILE),
       str("SLOT_REACH ", SLOT_REACH, " must be ", tnut_reach_min(PROFILE, RAIL_BOLT), "..",
           tnut_reach_max(PROFILE), " for ", PROFILE));
assert(SEAT >= SEAT_MIN);
assert(len(UNITS) * CH_PITCH + RAIL_T <= W - 2 * WALL, "Unit channels wider than the case");
assert(PAD_D <= BAY_W - 1, "Bolt pad does not fit the bay");
assert(abs(BOSS_FRONT_Y - RAIL_SLOT_Y) >= BOSS / 2 + m_head_d(RAIL_BOLT) / 2 + 1,
       "Front cover bosses block the hex key path to the rail bolts");

// ---- Shapes shared by body and cover ----------------------------------------------------
// Side profile (y, z) of the case, extruded along X, from z0 up to the top.
module _profile(z0) {
    rotate([90, 0, 90]) linear_extrude(W + 2, center = true)
        polygon([[yplane(Z_SKIN, 0), 0], [Y_BACK, 0], [Y_BACK, z0], [yplane(Z_SKIN, z0), z0]]);
}

// Outer shape with rounded vertical edges (front edges follow the tilt).
module envelope(z0 = Z_LOW) {
    intersection() {
        _profile(z0);
        // back corners
        translate([0, 0, z0 - 1]) linear_extrude(-z0 + 2)
            translate([-W / 2, -200]) rrect2d([W, Y_BACK + 200], R_OUT);
        // front corners, in the Core2 frame (edges run up the screen)
        multmatrix(CORE_M) rotate([90, 0, 0]) linear_extrude(400, center = true)
            translate([-W / 2, Z_SKIN - 200]) rrect2d([W, 200], R_OUT);
    }
}

// Core2-frame box helper: x, y and z ranges as [min, max].
module c2box(xr, yr, zr) {
    multmatrix(CORE_M) translate([xr[0], yr[0], zr[0]])
        cube([xr[1] - xr[0], yr[1] - yr[0], zr[1] - zr[0]]);
}

// ---- Body -------------------------------------------------------------------------------
module body() {
    difference() {
        union() {
            difference() {
                envelope(Z_BOT);
                interior();
            }
            intersection() {
                envelope(Z_BOT);
                union() { pocket_walls(); bolt_pads(); }
            }
            channels();
            bosses();
        }
        pocket_cavity();
        window();
        port_slot();
        left_wall_holes();
        for (b = BOLTS) translate([b.x, b.y, -SEAT]) hole(m_clear(RAIL_BOLT), SEAT);
        for (b = BOSSES) translate([b.x, b.y, Z_BOT]) mirror([0, 0, 1]) insert_hole(COVER_SCREW);
        tongue_groove();
    }
}

// Everything inside the side walls, under the top plate and behind the front skin.
module interior() {
    rotate([90, 0, 90]) linear_extrude(W - 2 * WALL, center = true)
        polygon([[yplane(Z_FRONT, -TOP_T), -TOP_T], [Y_BACK + 1, -TOP_T],
                 [Y_BACK + 1, Z_BOT - 1], [yplane(Z_FRONT, Z_BOT - 1), Z_BOT - 1]]);
}

// Back wall and side walls round the Core2, plus a wedge that fills the gap between the
// Core2's tilted top and the flat top plate.
module pocket_walls() {
    xo = POCKET.x + PW;
    big = 200;
    c2box([-xo, xo], [-big, big], [Z_PBACK - PW, Z_PBACK]);           // back
    c2box([-xo, -POCKET.x], [-big, big], [Z_PBACK - PW, Z_FRONT]);    // left (port side)
    c2box([POCKET.x, xo], [-big, big], [Z_PBACK - PW, Z_FRONT]);      // right
    intersection() {                                                   // top wedge
        c2box([-xo, xo], [POCKET.y, big], [Z_PBACK - PW, Z_FRONT]);
        translate([-W, -big, -TOP_T - 1]) cube([2 * W, 2 * big, 1 + EPS]);
    }
}

module pocket_cavity() {
    c2box([-POCKET.x, POCKET.x], [-200, POCKET.y], [Z_PBACK, Z_FRONT]);
}

// Screen window, open at the bottom (the cover carries the bottom lip).
module window() {
    w = C2.x / 2 - LIP_W;
    top = C2.y / 2 - LIP_W;
    r = CORE2_R - LIP_W;
    module w2d(g) { translate([-w - g, -200]) rrect2d([2 * (w + g), top + g + 200], r + g); }
    multmatrix(CORE_M) {
        translate([0, 0, Z_FRONT - 1]) linear_extrude(SKIN + 2) w2d(0);
        hull() {
            translate([0, 0, Z_SKIN - WINDOW_CHAMFER]) linear_extrude(EPS) w2d(0);
            translate([0, 0, Z_SKIN]) linear_extrude(1) w2d(WINDOW_CHAMFER);
        }
    }
}

// Open-bottomed slot in the left pocket wall: the Port A plug rides up it, and the power
// button and USB-C show through it.
function _band(name) = let(c = core2_left_yz(name), s = core2_left_size(name))
    [c[1] - s[0] / 2, c[1] + s[0] / 2, c[0] + s[1] / 2];   // z min, z max, y top
module port_slot() {
    bands = [for (r = CORE2_LEFT) _band(r[0])];
    z0 = min([for (b = bands) b[0]]) - CLR;
    z1 = max([for (b = bands) b[1]]) + CLR;
    y1 = max([for (b = bands) b[2]]) + CLR;
    c2box([-POCKET.x - PW - 1, -POCKET.x + 1], [-200, y1], [z0, z1]);
}

// Hole through a side wall (along x, len long, centred on x = 0) for an outline given as
// (y, z) points in the Core2 frame. A 45° point is added underneath in the world, so the
// hole prints without support with the body upside down.
module _drop_hole(pts_c2, len) {
    w = [for (p = pts_c2) let(q = c2w([0, p.x, p.y])) [q.y, q.z]];
    u = min([for (p = w) p[1] - p[0]]);              // apex of the smallest 45° V under it
    v = min([for (p = w) p[1] + p[0]]);
    rotate([90, 0, 90]) linear_extrude(len, center = true)
        hull() { polygon(w); translate([(v - u) / 2, (u + v) / 2]) circle(0.05); }
}

function _rect_pts(c, size) = [for (s = [[-1, -1], [1, -1], [1, 1], [-1, 1]])
    [c.x + s.x * size.x / 2, c.y + s.y * size.y / 2]];
function _circle_pts(c, d, n = 32) = [for (i = [0 : n - 1])
    c + d / 2 * [cos(360 * i / n), sin(360 * i / n)]];

POWER_HOLE_D = 6;           // poke hole for the power button (pen or 2 mm hex key)
module left_wall_holes() {
    translate([-W / 2 + WALL / 2, 0, 0]) {
        // USB-C overmold: width along the Core2's height, thickness along its depth
        _drop_hole(_rect_pts(core2_left_yz("usb"), [USBC_PLUG.x + 2 * CLR, USBC_PLUG.y + 2 * CLR]), WALL + 2);
        _drop_hole(_circle_pts(core2_left_yz("power"), POWER_HOLE_D), WALL + 2);
    }
}

module bolt_pads() {
    for (b = BOLTS) translate([b.x, b.y, -SEAT]) cylinder(d = PAD_D, h = SEAT);
}

// Rails hanging from the top plate, with 45° lips under the units' long edges, and posts
// that stop each unit at the front.
module channels() {
    n = len(UNITS);
    l = Y_UBACK + UCLR - Y_RAIL_FRONT;
    for (k = [0 : n])
        translate([0, Y_RAIL_FRONT + l, 0]) rotate([90, 0, 0]) linear_extrude(l)
            rail2d(ch_x(k) - CH_PITCH / 2, left = k > 0, right = k < n);
    for (i = [0 : n - 1]) {
        y1 = unit_front(UNITS[i]) - UCLR;
        for (s = [-1, 1])
            translate([ch_x(i) + s * (CH_W / 2 - POST.x / 2) - POST.x / 2, y1 - POST.y, Z_RAIL_BOT])
                cube([POST.x, POST.y, -TOP_T - Z_RAIL_BOT + EPS]);
    }
}

// Rail section in world (x, z), centred on x = xr. Lips reach into the channel on each
// side that has one. Lip tops slope down 45° away from the rail (they print upside down).
module rail2d(xr, left, right) {
    t = RAIL_T / 2;
    translate([xr - t, Z_RAIL_BOT]) square([RAIL_T, -TOP_T - Z_RAIL_BOT + EPS]);
    for (s = [-1, 1]) if ((s > 0 && right) || (s < 0 && left))
        polygon([[xr + s * t, Z_LIP], [xr + s * (t + UNIT_LIP), Z_LIP - UNIT_LIP],
                 [xr + s * (t + UNIT_LIP), Z_RAIL_BOT], [xr + s * t, Z_RAIL_BOT]]);
}

module bosses() {
    for (b = BOSSES) translate([b.x, b.y, Z_BOT]) {
        h = m_insert_l(COVER_SCREW) + 1 + 1.2;
        toward = sign(b.x);
        // block against the side wall, top chamfered 45° into the wall (prints upside down)
        hull() {
            translate([-BOSS / 2, -BOSS / 2, 0]) cube([BOSS, BOSS, h]);
            translate([toward * BOSS / 2 - (toward > 0 ? EPS : 0), -BOSS / 2, 0])
                cube([EPS, BOSS, h + BOSS]);
        }
    }
}

module tongue_groove() {
    yc = Y_BACK - BACK_T / 2;
    translate([-W / 2 + WALL - EPS, yc - TONGUE.x / 2 - FIT, -TOP_T - EPS])
        cube([W - 2 * WALL + 2 * EPS, TONGUE.x + 2 * FIT, TONGUE.y + FIT + EPS]);
}

// ---- Cover (in assembled position) -----------------------------------------------------
module cover() {
    xi = W / 2 - WALL - FIT;                         // back plate fits between the side walls
    difference() {
        intersection() {
            envelope(Z_LOW);
            union() {
                translate([-W, -200, Z_LOW - 1]) cube([2 * W, 400, 1 + FLOOR_T]);   // floor
                translate([-xi, Y_BACK - BACK_T, Z_LOW])                             // back
                    cube([2 * xi, BACK_T + 1, -TOP_T - FIT - Z_LOW]);
                translate([-xi, Y_BACK - BACK_T / 2 - TONGUE.x / 2, Z_LOW])          // tongue
                    cube([2 * xi, TONGUE.x, -TOP_T + TONGUE.y - Z_LOW]);
                core2_support();
            }
        }
        for (i = [0 : len(UNITS) - 1]) if (UNITS[i] == "weight")
            translate([ch_x(i) - NOTCH_W / 2, Y_BACK - BACK_T - 1, NOTCH_Z]) cube([NOTCH_W, BACK_T + 2, -NOTCH_Z + 1]);
        for (b = BOSSES) translate([b.x, b.y, Z_BOT]) mirror([0, 0, 1])
            screw_hole(COVER_SCREW, FLOOR_T, head = COVER_HEAD);
        // finger chamfer on the bottom lip, matching the window
        lip = C2.x / 2 - LIP_W;
        multmatrix(CORE_M) hull() {
            translate([-lip, -C2.y / 2 + LIP_W, Z_SKIN - WINDOW_CHAMFER]) cube([2 * lip, 60, EPS]);
            translate([-lip - WINDOW_CHAMFER, -C2.y / 2 + LIP_W - WINDOW_CHAMFER, Z_SKIN])
                cube([2 * (lip + WINDOW_CHAMFER), 60, 1]);
        }
    }
}

// Wedge under the Core2's tilted bottom face, and the bottom lip of the window.
// The pocket's back wall leans 15° back over the wedge, so the wedge's back face is cut
// vertical where it meets the floor: the cover then drops straight out without scraping it.
module core2_support() {
    lip = C2.x / 2 - LIP_W - FIT;
    y_back = yplane(Z_PBACK + FIT, Z_BOT);
    intersection() {
        union() {
            c2box([-POCKET.x + FIT, POCKET.x - FIT], [-200, -POCKET.y], [Z_PBACK + FIT, Z_FRONT - FIT]);
            c2box([-lip, lip], [-200, -POCKET.y], [Z_PBACK + FIT, Z_SKIN]);
            c2box([-lip, lip], [-200, -C2.y / 2 + LIP_W], [Z_FRONT, Z_SKIN]);
        }
        translate([-W, y_back - 200, Z_LOW - 1]) cube([2 * W, 200, 200]);
    }
}

// ---- Bought parts, world frame ---------------------------------------------------------
RAIL_LEN = W + 60;
// 2020 rail along X: vitamin front face -> rail bottom face (z = 0), slot at y = RAIL_SLOT_Y.
RAIL_M = [[0, 0, 1, -RAIL_LEN / 2], [-1, 0, 0, RAIL_SLOT_Y], [0, -1, 0, 0], [0, 0, 0, 1]];

module rail()  { multmatrix(RAIL_M) profile_2020(PROFILE, RAIL_LEN); }
module tnuts() { for (b = BOLTS) multmatrix(RAIL_M) translate([0, 0, b.x + RAIL_LEN / 2]) tnut(PROFILE, RAIL_BOLT); }
module rail_bolt(b) { translate([b.x, b.y, -SEAT]) rotate([180, 0, 0]) socket_screw(RAIL_BOLT, RAIL_BOLT_L); }
module rail_bolts() { for (b = BOLTS) rail_bolt(b); }

// Core2 with its Port A plug: goes in as one piece, up the pocket from below.
module core2_group(bend = true) { multmatrix(CORE_M) { m5_core2(); m5_core2_porta_plug(bend); } }
module core2_usb() { multmatrix(CORE_M) m5_core2_usb_plug(); }
CORE_UP = [0, sin(TILT), cos(TILT)];               // the Core2's slide direction, world

// Unit i with its Grove plug: slides in from the back as one piece.
module unit_group(i) {
    multmatrix(unit_m(i)) {
        if (UNITS[i] == "pahub") m5_pahub(); else m5_weight();
        m5_unit_grove_plug();
    }
}
// Plugs fitted after the unit is in: load-cell plug (Weight) or the two far-end outputs (PaHub).
module unit_late_plugs(i) {
    multmatrix(unit_m(i))
        if (UNITS[i] == "pahub") { m5_pahub_out_plug(0); m5_pahub_out_plug(1); }
        else m5_weight_ht_plug();
}

module vitamins() {
    core2_group(); core2_usb();
    for (i = [0 : len(UNITS) - 1]) { unit_group(i); unit_late_plugs(i); }
}

// The part headers quote these screw lengths.
assert(RAIL_BOLT_L == 10, str("Rail bolt is now M5x", RAIL_BOLT_L, ": update the HARDWARE lines"));
assert(COVER_SCREW_L == 8, str("Cover screw is now M3x", COVER_SCREW_L, ": update the HARDWARE lines"));
