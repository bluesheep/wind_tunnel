// parts/light_mount/common.scad — shared geometry for the LED light mount.
// Included by parts/light_mount_base.scad, parts/light_mount_carrier.scad and
// assemblies/light_mount.scad. Change layout here only, so the parts always match.
//
// Holds: a Neewer 176S LED panel (no ball head: its 1/4"-20 socket is the only fixing),
// landscape, above the inspection chamber's clear roof, tipped forward so it shines down
// through the roof towards you, at one of the angles in ANGLES.
// Where: on the top face of the chamber's BACK top 2020 rail, with 2 M5 T-nuts.
//
// World frame: X along the rail, +X to your RIGHT as you face the rig. Y away from you
// (towards the back). Z up. The back top rail's top face is z = 0 and its top slot is at
// y = 0, so its chamber-side face is y = -10. The bracket is centred on x = 0: slide it
// along the rail to line up with the model.
//
// Two printed parts:
//   base     foot on the rail (2 M5 bolts into T-nuts) and two cheeks, each with the pivot
//            hole and an arc of index holes, one per angle.
//   carrier  plate the light's bottom edge stands on (a D-ring screw up into its socket),
//            a lip along the light's back, and two walls that hang between the cheeks with
//            a pivot insert and an index insert each.
//
// Carrier frame: pivot on the origin, X along the rail. At angle 0 the light would stand
// upright on the plate, LED face towards -Y. Angle a turns it forward about X (m_rx(a)): the
// beam points a degrees below horizontal, towards you. 90 is straight down.
// Index holes: the lowest is 30°; each hole further round adds 10°; the one level with the
// pivot, straight behind it, is 90°.
//
// Assembly order. Every part goes in along a straight path; `make clash` sweeps each one.
//   1. Drop 2 M5 T-nuts into the back top rail's top slot, about 2 * BOLT_X apart.
//   2. Stand the base on the rail, pivot towards the chamber. M5x10 down through each end
//      of the foot into the T-nuts; tighten with a 4 mm hex key.
//   3. On the bench: stand the light on the carrier's plate, back against the lip. Screw the
//      D-ring screw up through the plate into its socket, finger tight.
//   4. Lower the carrier, light on it, straight down between the cheeks.
//   5. Tilt it to the angle you want. Each side: an M3x10 through the pivot hole, and one
//      through the index hole that lines up, into the carrier's inserts.
//   To change the angle: loosen the two pivot screws, take out the two index screws, tilt,
//   refit the index screws, tighten all four.
//
// What holds what (gravity and friction not counted):
//   Light:   down by the plate. Up, and every way across, by the D-ring screw in its socket.
//            Turning about the screw by the back lip.
//   Carrier: along X by the cheeks. Up, down, forward and back by the two pivot screws.
//            Turning about the pivot by the two index screws.
//   Base:    2 M5 bolts into T-nuts, 2 * BOLT_X apart; two bolts in one slot stop it turning.

include <../../lib/all.scad>
include <../../lib/vitamins/profile_2020.scad>
include <../../lib/vitamins/fasteners.scad>
include <../../lib/vitamins/neewer_176s.scad>

// ---- Layout choices -----------------------------------------------------------------
// Fits are sized for this material, whichever part file includes this one.
LM_MATERIAL = "PETG";       // bracket holding a constant load next to a warm light
PROFILE     = "vslot";      // [vslot, btype] the chamber rail, lib/vitamins/profile_2020.scad
ANGLES      = [30, 40, 50, 60, 70, 80, 90];   // deg below horizontal, one index hole each
Y_AX        = -10;          // pivot above the rail's chamber-side edge

// ---- Light seat ---------------------------------------------------------------------
PLATE_MIN   = 3.0;          // plate under the light, at least
SCREW_STOP  = 0.5;          // D-ring screw tip short of the socket bottom
THREAD_MIN  = 4.0;          // D-ring screw thread in the socket, at least (3 turns)
LIP_T       = 2.25;         // back lip, 5 lines
LIP_H       = 6.0;          // back lip above the plate
LIP_LEAD    = 0.8;          // 45° lead-in on the lip's top inside edge

// ---- Hinge --------------------------------------------------------------------------
W_IN        = 36;           // between the carrier walls: room to turn the D-ring
WALL_T      = 6.3;          // carrier walls, deep enough for a whole insert, 14 lines
CHEEK_T     = 5.0;          // base cheeks
R_AX        = 6.0;          // boss round the pivot
R_IX        = 32;           // index holes and inserts: radius from the pivot
R_IXB       = 4.5;          // boss round each index hole and insert
HINGE_CLR   = 2.0;          // light to base, and carrier to foot, at every angle
HINGE_SCREW = "M3";
ENGAGE_MIN  = 4.0;          // M3 thread in an insert, at least
WEB_MIN     = 1.6;          // plastic between neighbouring index holes

// ---- Rail fixing ----------------------------------------------------------------------
RAIL_BOLT   = "M5";
SLOT_REACH  = 5.0;          // bolt tip below the rail's top face
SEAT_MIN    = 4.0;          // plastic under the bolt head
KEY_ROOM    = 1.5;          // M5 head to the cheek's M3 screw heads
FOOT_END    = 2.5;          // foot beyond each M5 head
FOOT_R      = 2.0;          // foot corner radius

// ---- Derived --------------------------------------------------------------------------
FIT = gap("slide", LM_MATERIAL);       // carrier walls to cheeks
CLR = gap("loose", LM_MATERIAL);       // light to the back lip

LS        = NEEWER_176S;
PLATE_T   = max(PLATE_MIN, DRING_THREAD - NEEWER_SOCKET_DEPTH + SCREW_STOP);
THREAD_IN = DRING_THREAD - PLATE_T;    // D-ring thread in the socket
Z_SEAT    = R_AX + HINGE_CLR;          // light's bottom face, carrier frame
HC        = Z_SEAT - PLATE_T;          // plate underside, carrier frame
Y_FRONT   = NEEWER_SOCKET_BACK - LS.y; // LED face = plate front edge
Y_LIP     = NEEWER_SOCKET_BACK + CLR;  // lip's front face
Y_BACK    = Y_LIP + LIP_T;             // carrier's back face (on the bed)
Z_WBOT    = -R_IX - R_IXB;             // carrier walls' bottom
X_WALL    = W_IN / 2;                  // carrier walls' inner faces
X_COUT    = X_WALL + WALL_T;           // carrier's outer faces
X_CHEEK   = X_COUT + FIT;              // cheeks' inner faces
X_CHOUT   = X_CHEEK + CHEEK_T;         // cheeks' outer faces

HINGE_L   = std_len(CHEEK_T + FIT + ENGAGE_MIN);
ENGAGE    = HINGE_L - CHEEK_T - FIT;   // M3 thread into the carrier wall

RAIL_BOLT_L = std_len(SEAT_MIN + SLOT_REACH);
FOOT_T    = RAIL_BOLT_L - SLOT_REACH;
BOLT_X    = X_CHOUT + m_head_h(HINGE_SCREW) + KEY_ROOM + m_head_d(RAIL_BOLT) / 2;
L_FOOT    = 2 * (BOLT_X + m_head_d(RAIL_BOLT) / 2 + FOOT_END);

A_LO = min(ANGLES);
A_HI = max(ANGLES);

// Carrier wall outline (y, z), carrier frame. Its back edge is straight, so the carrier
// prints standing on its back face; everything in front of that only gets narrower.
WALL_PTS = [[Y_BACK, Z_SEAT], [Y_FRONT, Z_SEAT], [Y_FRONT, HC], [-R_IXB, Z_WBOT], [Y_BACK, Z_WBOT]];

// Height of a carrier-frame point (y, z) above the pivot after tilting by a.
function _zrel(p, a) = p[0] * sin(a) + p[1] * cos(a);
// Pivot height: the carrier's lowest point clears the foot by HINGE_CLR at every angle.
Z_CARRIER_LOW = min([for (a = [A_LO : 1 : A_HI]) for (p = WALL_PTS) _zrel(p, a)]);
H_AX = FOOT_T + HINGE_CLR - min(Z_CARRIER_LOW, -R_AX);

function carrier_m(a) = m_tr([0, Y_AX, H_AX]) * m_rx(a);
function ix_pos(a) = [Y_AX + R_IX * sin(a), H_AX - R_IX * cos(a)];   // world (y, z)

// Teardrop hole's furthest point from its centre (the flat's corners).
function td_r(d) = hole_d(d) / 2 * sqrt(1 + pow(sqrt(2) - 1, 2));

assert(in_list(RAIL_BOLT, STOCK_TNUTS), str(RAIL_BOLT, " T-nuts are not in stock (lib/fit.scad)"));
assert(SLOT_REACH >= tnut_reach_min(PROFILE, RAIL_BOLT) && SLOT_REACH <= tnut_reach_max(PROFILE),
       str("SLOT_REACH ", SLOT_REACH, " must be ", tnut_reach_min(PROFILE, RAIL_BOLT), "..",
           tnut_reach_max(PROFILE), " for ", PROFILE));
assert(THREAD_IN >= THREAD_MIN,
       str("D-ring screw only ", THREAD_IN, " mm into the socket: buy a longer one"));
assert(HC >= 0, "Plate thicker than the room under the light: raise HINGE_CLR");
assert(DRING_TURN.x / 2 < X_WALL, "No room to turn the D-ring between the carrier walls");
assert(ENGAGE >= ENGAGE_MIN && ENGAGE <= WALL_T, str("M3 thread in the insert: ", ENGAGE));
for (i = [0 : len(ANGLES) - 2])
    assert(2 * R_IX * sin((ANGLES[i + 1] - ANGLES[i]) / 2) - 2 * td_r(m_clear(HINGE_SCREW)) >= WEB_MIN,
           str("Index holes ", ANGLES[i], "° and ", ANGLES[i + 1], "° too close: raise R_IX"));
assert(A_LO > 0 && A_HI <= 90, "ANGLES must be in 1..90");

// ---- Base ---------------------------------------------------------------------------
// Cheek outline (y, z), world: foot strip, pivot boss and index bosses in one hull.
module cheek2d() {
    hull() {
        translate([-P2020 / 2, 0]) square([P2020, FOOT_T]);
        translate([Y_AX, H_AX]) circle(R_AX);
        for (a = ANGLES) translate(ix_pos(a)) circle(R_IXB);
    }
}

module base() {
    difference() {
        union() {
            rbox([L_FOOT, P2020, FOOT_T], r = FOOT_R, center = true);
            for (m = [0, 1]) mirror([m, 0, 0])
                translate([X_CHEEK, 0, 0]) rotate([90, 0, 90]) linear_extrude(CHEEK_T) cheek2d();
        }
        for (s = [-1, 1]) translate([s * BOLT_X, 0, 0]) screw_hole(RAIL_BOLT, FOOT_T, head = "none");
        for (m = [0, 1]) mirror([m, 0, 0]) {
            translate([X_CHEEK + CHEEK_T / 2, Y_AX, H_AX])
                hole_horiz(m_clear(HINGE_SCREW), CHEEK_T + 1);
            for (a = ANGLES) translate([X_CHEEK + CHEEK_T / 2, ix_pos(a)[0], ix_pos(a)[1]])
                hole_horiz(m_clear(HINGE_SCREW), CHEEK_T + 1);
        }
    }
}

// ---- Carrier (carrier frame) ----------------------------------------------------------
module wall2d() {
    hull() { polygon(WALL_PTS); circle(R_AX); }
}

module carrier() {
    difference() {
        union() {
            translate([-X_COUT, Y_FRONT, HC]) cube([2 * X_COUT, Y_BACK - Y_FRONT, PLATE_T]);
            translate([-X_COUT, Y_LIP, Z_SEAT - EPS]) cube([2 * X_COUT, LIP_T, LIP_H + EPS]);
            for (m = [0, 1]) mirror([m, 0, 0])
                translate([X_WALL, 0, 0]) rotate([90, 0, 90]) linear_extrude(WALL_T) wall2d();
        }
        // lead-in on the lip's top inside edge
        translate([-X_COUT - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * X_COUT + 2)
            polygon([[Y_LIP - EPS, Z_SEAT + LIP_H + EPS], [Y_LIP + LIP_LEAD, Z_SEAT + LIP_H + EPS],
                     [Y_LIP - EPS, Z_SEAT + LIP_H - LIP_LEAD - EPS]]);
        // D-ring screw, teardrop pointing -Y (up as printed)
        translate([0, 0, HC - 1]) linear_extrude(PLATE_T + 2)
            rotate(180) teardrop2d(hole_d(DRING_CLEAR) / 2);
        // pivot and index inserts, pressed in from the outer faces; teardrops point -Y
        for (m = [0, 1]) mirror([m, 0, 0]) for (z = [0, -R_IX])
            translate([X_COUT, 0, z]) rotate([90, 0, 0]) insert_hole_horiz(HINGE_SCREW);
    }
}

// ---- Bought parts ---------------------------------------------------------------------
// Carrier frame: the light on the plate, and the D-ring screw up through it.
module dring_in()   { translate([0, 0, HC]) rotate([180, 0, 0]) dring_screw(); }
module dring_turn() { translate([0, 0, HC]) rotate([180, 0, 0]) dring_turn_space(); }
module light_on()   { translate([0, 0, Z_SEAT]) neewer_176s(); }
module light_group() { light_on(); dring_in(); }

// World frame.
RAIL_LEN = 300;
// 2020 rail along X: vitamin front face -> rail top face (z = 0), slot at y = 0.
RAIL_M = [[0, 0, 1, -RAIL_LEN / 2], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]];

module rail()  { multmatrix(RAIL_M) profile_2020(PROFILE, RAIL_LEN); }
module tnuts() { for (s = [-1, 1]) multmatrix(RAIL_M) translate([0, 0, s * BOLT_X + RAIL_LEN / 2]) tnut(PROFILE, RAIL_BOLT); }
module rail_bolts() { for (s = [-1, 1]) translate([s * BOLT_X, 0, FOOT_T]) socket_screw(RAIL_BOLT, RAIL_BOLT_L); }

// M3 screw through a cheek, head out, at world (y, z). Right side; mirror for the left.
module hinge_screw(p) {
    translate([X_CHOUT, p[0], p[1]]) rotate([0, 90, 0]) socket_screw(HINGE_SCREW, HINGE_L);
}
module pivot_screws() { for (m = [0, 1]) mirror([m, 0, 0]) hinge_screw([Y_AX, H_AX]); }
module index_screws(a) { for (m = [0, 1]) mirror([m, 0, 0]) hinge_screw(ix_pos(a)); }

// The part headers quote these screw lengths.
assert(RAIL_BOLT_L == 10, str("Rail bolt is now M5x", RAIL_BOLT_L, ": update the HARDWARE lines"));
assert(HINGE_L == 10, str("Hinge screws are now M3x", HINGE_L, ": update the HARDWARE lines"));
