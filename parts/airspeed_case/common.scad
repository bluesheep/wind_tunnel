// parts/airspeed_case/common.scad — shared geometry for the airspeed display case.
// Included by parts/airspeed_case_base.scad, parts/airspeed_case_lid.scad and
// assemblies/airspeed_case.scad. Change layout here only, so base and lid always match.
//
// Contents: 30 x 70 perf board carrying a Waveshare ESP32-C6-Touch-LCD-1.47 (screen up
// through the lid) and a JST-XH header; SDP810 on a 4-wire JST-XH lead. USB-C out of
// the -X end wall.
//
// Assembly, all straight down with the lid off:
//   1. Perf board (display, headers, JST) drops onto its rails.
//   2. SDP810 drops in at the +X end: its port necks slide down open slots in the end
//      wall, flanges and barbs outside, body inside. The wall now takes tube push/pull.
//   3. Lid: slide the -X end under the lip, lower it. Its two fingers fill the port
//      slots and hold the sensor down. Two screws at the +X end.
// Nothing may stick into the cavity above a part's footprint: `make clash` checks it.
//
// Coordinates: origin at the inner -X/-Y corner of the cavity, on the floor's top face.

include <../../lib/all.scad>
include <../../lib/vitamins/proto.scad>
include <../../lib/vitamins/waveshare_c6_lcd147.scad>
include <../../lib/vitamins/sdp810.scad>
include <../../lib/vitamins/profile_2020.scad>
include <../../lib/vitamins/fasteners.scad>

// ---- Layout choices -------------------------------------------------------
// The case is sized with this material's fits, whichever part file includes this one
// (the mount below has its own MOUNT_MATERIAL but must hold a CASE_MATERIAL case).
CASE_MATERIAL = "PLA";
// "socket": display plugs into 2x female headers on the perf board (removable).
// "solder": display soldered to the perf board, sitting on its own 4 mm standoffs.
//           Case is 3.2 mm lower, but a vertical JST-XH plug no longer fits.
DISP_MOUNT = "socket";
PORTS_HIGH = true;          // SDP810 ports in the upper half of the end wall
JST_PINS   = 4;             // sensor lead: SCL, VDD, GND, SDA

// ---- Shell ------------------------------------------------------------------
WALL       = 1.8;           // side walls, 4 lines
WALL_USB   = 3.6;           // -X end wall: holds the lid lip and the USB plug pocket
WALL_END   = 2.25;          // +X end wall: must be thinner than the SDP810 neck (2.6)
FLOOR      = 1.6;           // 8 layers
LID_T      = 1.6;           // = how far the touch glass sits below the lid surface
R_OUT      = 3;             // vertical edge radius
R_IN       = 0.5;           // inside corners: <= 0.8 so the sensor and perf corners clear
TOP_CHAMFER = 0.5;
UNDER_PERF = 2.5;           // solder-side clearance under the perf board
RAIL_W     = 1.2;           // perf board support rails
// The lid sits in a step cut into the top of every wall (nothing overhangs the cavity).
REB_SIDE   = 0.9;           // step width in the side walls
REB_USB    = 1.8;           // step width in the -X wall
REB_PORT   = 1.0;           // step width in the +X wall
WEDGE      = 1.0;           // 45° lip over the step in the -X wall: holds that end down
BOSS_D     = 8;             // M3 insert bosses
WINDOW_CHAMFER = 1.0;       // finger chamfer round the screen opening
LID_SCREW  = "M3";
LID_HEAD   = "csk";

// USB-C cable plug overmold, typical. Measure your cable.
USB_PLUG   = [12.5, 7.0];   // width (y), height (z)
USB_SKIN   = 0.6;           // wall left between the overmold pocket and the receptacle

// ---- Derived ----------------------------------------------------------------
CLR  = gap("loose", CASE_MATERIAL);   // bought part to printed wall
FIT  = gap("slide", CASE_MATERIAL);   // lid to base

PERF_SIZE  = [70, 30];
HDR_STACK  = DISP_MOUNT == "socket" ? HDR_FEMALE_H + HDR_MALE_PLASTIC : WS147_STANDOFF_L;
DISP_STACK = HDR_STACK + WS147_FRONT_Z;          // perf top -> screen front
SDP_H      = SDP810_BODY.y + SDP810_TOL.y;        // sensor standing on the floor

INT_W  = PERF_SIZE.y + 2 * CLR;
INT_H  = max(SDP_H + CLR, UNDER_PERF + PERF_T + DISP_STACK + FIT);
H_TOP  = INT_H + LID_T;                           // top of walls = top of lid

PERF_X = CLR;
PERF_Y = CLR;
PERF_Z = INT_H - FIT - DISP_STACK - PERF_T;       // perf board underside
DISP_X = CLR;                                     // USB-C edge of the display board
DISP_Z = PERF_Z + PERF_T + HDR_STACK;             // display PCB back face

BOSS_X = PERF_X + PERF_SIZE.x + CLR + BOSS_D / 2;
BOSS_Y = [BOSS_D / 2, INT_W - BOSS_D / 2];

SDP_BACK_X = BOSS_X + BOSS_D / 2 + CLR + SDP810_LATCH_H;
INT_L  = SDP_BACK_X + SDP810_BODY.z + SDP810_TOL.z;

OUT    = [INT_L + WALL_USB + WALL_END, INT_W + 2 * WALL, FLOOR + H_TOP];
LID_O  = [-REB_USB + FIT, -REB_SIDE + FIT];       // lid outline origin
LID_S  = [INT_L + REB_USB + REB_PORT - 2 * FIT, INT_W + 2 * REB_SIDE - 2 * FIT];

JST_POS = [PERF_X + PERF_SIZE.x - 2 - JST_XH_D / 2, INT_W / 2, PERF_Z + PERF_T];

// SDP810 placement: ports -> +X, port face on the inner face of the end wall,
// body standing on the floor.
SDP_M = PORTS_HIGH
    ? [[0, 0, 1, INT_L], [-1, 0, 0, INT_W / 2], [0, -1, 0, SDP810_BODY.y / 2], [0, 0, 0, 1]]
    : [[0, 0, 1, INT_L], [ 1, 0, 0, INT_W / 2], [0,  1, 0, SDP810_BODY.y / 2], [0, 0, 0, 1]];
function sdp_port(i) = m_apply(SDP_M, [SDP810_PORTS[i].x, SDP810_PORTS[i].y, 0]);
SLOT_W   = SDP810_NECK_D + 2 * CLR;               // port neck slots in the +X wall
function finger_bottom(i) = sdp_port(i).z + SDP810_NECK_D / 2 + FIT;

USB_C  = [0, INT_W / 2, DISP_Z + WS147_USB_Z];   // x unused

assert(WALL_END < SDP810_FLANGE[1] - 0.1,
       "WALL_END must be thinner than the SDP810 neck, or the flange cannot sit outside");

// ---- Base ---------------------------------------------------------------------
module base() {
    difference() {
        union() {
            difference() {
                translate([-WALL_USB, -WALL, -FLOOR]) rbox(OUT, r = R_OUT, top = TOP_CHAMFER);
                linear_extrude(H_TOP + 1) rrect2d([INT_L, INT_W], R_IN);
                translate([-REB_USB, -REB_SIDE, INT_H])
                    linear_extrude(LID_T + 1)
                        rrect2d([INT_L + REB_USB + REB_PORT, INT_W + 2 * REB_SIDE], R_IN);
            }
            perf_rails();
            lid_lip();
            for (y = BOSS_Y) boss(y);
        }
        usb_cut();
        port_slots();
        port_labels();
        for (y = BOSS_Y) translate([BOSS_X, y, INT_H]) insert_hole(LID_SCREW);
    }
}

module perf_rails() {
    l = PERF_X + PERF_SIZE.x;
    cube([l, RAIL_W, PERF_Z]);                                    // -Y side
    translate([0, INT_W - RAIL_W, 0]) cube([l, RAIL_W, PERF_Z]);  // +Y side
    cube([PERF_X + RAIL_W, INT_W, PERF_Z]);                       // -X end
}

// 45° lip over the lid step in the -X wall; the lid's bevelled end slides under it.
module lid_lip() {
    translate([0, INT_W + REB_SIDE, 0]) rotate([90, 0, 0])
        linear_extrude(INT_W + 2 * REB_SIDE)
            polygon([[-REB_USB, H_TOP - WEDGE], [-REB_USB, H_TOP], [-REB_USB + WEDGE, H_TOP]]);
}

module boss(y) {
    wall_y = y < INT_W / 2 ? 0 : INT_W - EPS;
    hull() {
        translate([BOSS_X, y, 0]) cylinder(d = BOSS_D, h = INT_H);
        translate([BOSS_X - BOSS_D / 2, wall_y, 0]) cube([BOSS_D, EPS, INT_H]);
    }
}

module usb_cut() {
    o = [WS147_USB.y + 2 * CLR, WS147_USB.z + 2 * CLR];
    p = [USB_PLUG.x + 2 * CLR, USB_PLUG.y + 2 * CLR];
    depth = WALL_USB - USB_SKIN;
    // through-opening for the plug shell
    translate([-WALL_USB - 1, USB_C.y, USB_C.z]) rotate([0, 90, 0])
        linear_extrude(WALL_USB + 2) rotate(90) rrect2d(o, o.y / 2 - EPS, center = true);
    // pocket for the overmold; roof sloped at 45° so it prints without a long bridge
    hull() {
        translate([-USB_SKIN - EPS, USB_C.y - p.x / 2, USB_C.z - p.y / 2]) cube([EPS, p.x, p.y]);
        translate([-WALL_USB - 1, USB_C.y - p.x / 2, USB_C.z - p.y / 2])
            cube([EPS, p.x, p.y + depth + 1]);
    }
}

// Open-topped U slots: the port necks drop in from above.
module port_slots() {
    for (i = [0 : len(SDP810_PORTS) - 1]) {
        p = sdp_port(i);
        translate([INT_L - 1, p.y, p.z]) rotate([0, 90, 0])
            linear_extrude(WALL_END + 2)
                hull() {
                    circle(d = SLOT_W);
                    translate([-(H_TOP - p.z + 1), -SLOT_W / 2]) square([1, SLOT_W]);
                }
    }
}

module port_labels() {
    for (i = [0 : len(SDP810_PORTS) - 1]) {
        p = sdp_port(i);
        translate([INT_L + WALL_END, p.y, p.z - SDP810_FLANGE[0] / 2 - 1.5 - 4])
            rotate([90, 0, 90]) label(SDP810_PORTS[i][2], 4);
    }
}

// ---- Lid (in assembled position: underside at z = INT_H) -------------------------
module lid() {
    difference() {
        union() {
            translate([LID_O.x, LID_O.y, INT_H])
                linear_extrude(LID_T) rrect2d(LID_S, max(R_IN - FIT, 0));
            port_fingers();
        }
        // screen window with a finger chamfer on top
        translate([DISP_X, INT_W / 2, 0]) {
            translate([0, 0, INT_H - 1]) linear_extrude(LID_T + 2) ws147_glass2d(FIT);
            hull() {
                translate([0, 0, H_TOP - WINDOW_CHAMFER]) linear_extrude(EPS) ws147_glass2d(FIT);
                translate([0, 0, H_TOP]) linear_extrude(EPS) ws147_glass2d(FIT + WINDOW_CHAMFER);
            }
        }
        // bevel that slides under the -X lip
        d = FIT * sqrt(2);
        translate([0, INT_W + REB_SIDE + 1, 0]) rotate([90, 0, 0])
            linear_extrude(INT_W + 2 * REB_SIDE + 2)
                polygon([[-REB_USB - 1, H_TOP - WEDGE - 1 - d],
                         [-REB_USB - 1, H_TOP + 1],
                         [-REB_USB + WEDGE + 1 + d, H_TOP + 1]]);
        for (y = BOSS_Y) translate([BOSS_X, y, INT_H]) screw_hole(LID_SCREW, LID_T, head = LID_HEAD);
    }
}

// Fill the port slots down to the necks, flush with the outside of the end wall.
module port_fingers() {
    for (i = [0 : len(SDP810_PORTS) - 1]) {
        p = sdp_port(i);
        z0 = finger_bottom(i);
        translate([INT_L + CLR, p.y - SLOT_W / 2 + FIT, z0])
            cube([WALL_END - CLR, SLOT_W - 2 * FIT, H_TOP - z0]);
    }
}

// ---- Bought parts, for assembly checks ------------------------------------------
// Perf board with everything on it: goes in as one piece, straight down.
module board_group(holes = true) {
    translate([PERF_X, PERF_Y, PERF_Z]) perfboard(PERF_SIZE, holes = holes);
    translate([DISP_X, INT_W / 2, DISP_Z]) ws147(header = DISP_MOUNT == "socket" ? "male" : "none");
    if (DISP_MOUNT == "socket")
        for (s = [-1, 1])
            translate([DISP_X + WS147_HDR_X0, INT_W / 2 + s * WS147_HDR_ROW_Y, PERF_Z + PERF_T])
                female_header(WS147_HDR_PINS);
    translate(JST_POS) jst_xh_mated(JST_PINS);
}

module sensor_group() { multmatrix(SDP_M) sdp810(); }

module vitamins(holes = true) {
    board_group(holes);
    sensor_group();
}

// Space a part sweeps through while being lowered straight down into the base.
module sweep_down(h = H_TOP + 5, step = 1) {
    for (dz = [0 : step : h]) translate([0, 0, dz]) children();
}

// Lid screw length: lid + full insert engagement, rounded up to a stock length.
LID_SCREW_L = std_len(LID_T + m_insert_l(LID_SCREW));

// =================================================================================
// ---- Mount: tilted holster on the front face of a 2020 upright --------------------
// The case lies along the tunnel (long axis horizontal), screen towards you, tipped up
// by TILT. Its USB end sits over the upright; the rest reaches out in front of the
// exhaust. One M5 bolt into a T-nut; a key in the V-groove stops it turning.
//
// Assembly, with the case closed:
//   1. Drop an M5 T-nut into the front slot of the upright and twist it square.
//   2. Hold the holster on the face, key in the groove. M5 socket bolt through the
//      holster floor into the T-nut; tighten with a 4 mm hex key.
//   3. Slide the case in from the open (exhaust) end, USB end first, under the lips,
//      until it hits the end stop.
//   4. Plug the USB-C cable in through the notch in the end stop.
//   5. Push the tubes onto the barbs. That pushes the case into the stop.
// Lips over the lid's long edges stop it falling forward; the stop and the tubes hold it
// along its length. It can only leave by sliding back out of the open end.
//
// World frame (assemblies/airspeed_mount.scad): Y out of the profile face towards you,
// Z up, X along the tunnel. Seen from the front, +X is on your LEFT: the exhaust is at -X.
// Upright front face at y = 0, slot at x = 0.
// Case frame -> world: case +X (ports) -> -X (towards the exhaust), case +Z (screen) ->
// towards you, case +Y -> up; then tipped up by TILT about world X.

MOUNT_MATERIAL = "PLA";    // user's choice. AGENTS.md rule 4 says PETG for a constant
                           // load; this one is ~45 g, but PLA creeps under the bolt head.
PROFILE     = "vslot";     // [vslot, btype] lib/vitamins/profile_2020.scad. Bolt suits both.
TILT        = 15;          // deg, screen tipped up from vertical
MT_WALL     = 2.25;        // holster long walls, 5 lines
MT_FLOOR    = 2.4;         // holster floor under the case
MT_STOP     = 3.0;         // end stop at the USB end
MT_LEAD     = 1.0;         // 45° lead-in round the open end, for sliding the case in
LIP_W       = 2.0;         // lips reach this far over the lid's long edges (screw heads
                           // start 2.6 in, screen window 5 in)
LIP_T       = 1.8;         // lip thickness, 4 lines as printed
MT_STANDOFF = 3.0;         // holster back to the profile face plane at its top edge; clears
                           // an end plate or trim standing up to this proud of the face
FOOT_W      = P2020;       // foot on the profile face: never wider than the profile
KEY_H       = 1.0;         // key depth into the V-groove (shallower than the V, so the foot seats)
KEY_END     = 1.0;         // key stops short of the foot's top and bottom
SLOT_BOLT   = "M5";
SLOT_REACH  = 5.0;         // bolt tip below the profile face
SEAT_MIN    = 4.0;         // plastic under the bolt head
HEAD_CLR    = 0.4;         // bolt head below the case seat
USB_PLUG_L  = 25;          // cable overmold + strain relief, for the checks only

// ---- Derived ----
MT_GAP  = gap("slide", MOUNT_MATERIAL);          // case to walls, and lid to lips
MT_CLR  = gap("loose", MOUNT_MATERIAL);
KEY_GAP = gap("slide", MOUNT_MATERIAL);          // key to the V-groove flanks
CASE_LO = [-WALL_USB, -WALL, -FLOOR];            // case outer box, case frame
CASE_HI = [INT_L + WALL_END, INT_W + WALL, H_TOP];
HOL_LO  = [CASE_LO.x - MT_GAP - MT_STOP, CASE_LO.y - MT_GAP - MT_WALL, CASE_LO.z - MT_FLOOR];
LIP_Z   = CASE_HI.z + MT_GAP;                    // lip underside
HOL_HI  = [CASE_HI.x, CASE_HI.y + MT_GAP + MT_WALL, LIP_Z + LIP_T];

USB_OPEN_W = USB_PLUG.x + 2 * MT_CLR;            // notch in the end stop
STOP_BAR_Z = USB_C.z - USB_PLUG.y / 2 - MT_CLR;  // notch bottom, below the plug

CASE_AXES = [[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]];
HOL_PIVOT = [HOL_LO.x, HOL_HI.y, HOL_LO.z];      // USB end, top edge, underside
// HOL_PIVOT -> the foot's +X edge, MT_STANDOFF out from the face, z = 0.
CASE_M    = m_tr([FOOT_W / 2, MT_STANDOFF, 0]) * m_rx(TILT) * CASE_AXES * m_tr(-HOL_PIVOT);
function case_to_world(p) = m_apply(CASE_M, p);

Z_BOT_W = case_to_world([HOL_LO.x, HOL_LO.y, HOL_LO.z]).z;   // lowest point (foot top is z = 0)
Z_HI_W  = case_to_world([HOL_LO.x, HOL_HI.y, HOL_HI.z]).z;   // highest point
Y_HI_W  = case_to_world([HOL_LO.x, HOL_LO.y, HOL_HI.z]).y;   // furthest from the face
MOUNT_SIZE = [Z_HI_W - Z_BOT_W, Y_HI_W + KEY_H, HOL_HI.x - HOL_LO.x];  // as printed

SLOT_BOLT_L = std_len(SEAT_MIN + SLOT_REACH);
SEAT_Y   = SLOT_BOLT_L - SLOT_REACH;             // bolt head seat, above the profile face
CB_D     = hole_d(m_head_d(SLOT_BOLT), MOUNT_MATERIAL) + 2 * MT_CLR;
// The holster floor gets further from the face towards the bottom edge. Put the bolt
// at the middle, or lower if the head would stand proud of the floor there.
BOLT_NEED = SEAT_Y + m_head_h(SLOT_BOLT) + HEAD_CLR - MT_STANDOFF - MT_FLOOR / cos(TILT);
BOLT_S   = BOLT_NEED <= 0 ? -Z_BOT_W / 2
         : max(-Z_BOT_W / 2, CB_D / 2 + BOLT_NEED / tan(TILT));   // depth below the foot top
BOLT_Z_W = -BOLT_S;

assert(in_list(SLOT_BOLT, STOCK_TNUTS), str(SLOT_BOLT, " T-nuts are not in stock (lib/fit.scad)"));
assert(SLOT_REACH >= tnut_reach_min(PROFILE, SLOT_BOLT) && SLOT_REACH <= tnut_reach_max(PROFILE),
       str("SLOT_REACH ", SLOT_REACH, " must be ", tnut_reach_min(PROFILE, SLOT_BOLT), "..",
           tnut_reach_max(PROFILE), " for ", PROFILE));
assert(SEAT_Y >= SEAT_MIN);
assert(BOLT_S + CB_D / 2 + 2 <= -Z_BOT_W,
       "Bolt head does not fit under the case: raise MT_STANDOFF or TILT");

module mount() {
    difference() {
        union() {
            hull() {
                multmatrix(CASE_M) translate(HOL_LO)
                    cube([FOOT_W, HOL_HI.y - HOL_LO.y, MT_FLOOR]);
                translate([-FOOT_W / 2, 0, Z_BOT_W]) cube([FOOT_W, EPS, -Z_BOT_W]);
            }
            slot_key();
            multmatrix(CASE_M) holster();
        }
        // bolt along +Y; teardrop points along -X, which is up as printed
        h = Y_HI_W + KEY_H + 2;
        translate([0, -KEY_H - 1, BOLT_Z_W]) rotate([0, 180, 0]) rotate([90, 0, 90])
            screw_hole_horiz(SLOT_BOLT, h, head = "socket", head_depth = h - (SEAT_Y + KEY_H + 1));
    }
}

// 45° key that sits in the groove's V (or the opening of a plain slot).
module slot_key() {
    b = p2020_v_face(PROFILE) - 2 * KEY_GAP;     // width at the face
    t = b - 2 * KEY_H;
    assert(t >= 2, "Key too narrow: reduce KEY_H");
    translate([0, 0, Z_BOT_W + KEY_END]) linear_extrude(-Z_BOT_W - 2 * KEY_END)
        polygon([[-b / 2, EPS], [b / 2, EPS], [t / 2, -KEY_H], [-t / 2, -KEY_H]]);
}

// Floor, long walls with lips, and USB-end stop, case frame.
module holster() {
    yi = CASE_LO.y - MT_GAP;                      // inner faces of the long walls
    yo = CASE_HI.y + MT_GAP;
    li = CASE_LO.y + LIP_W;                       // lip edges
    lo = CASE_HI.y - LIP_W;
    difference() {
        union() {
            translate([HOL_LO.x, 0, 0]) rotate([90, 0, 90])
                linear_extrude(HOL_HI.x - HOL_LO.x)
                    polygon([[HOL_LO.y, HOL_LO.z], [HOL_HI.y, HOL_LO.z], [HOL_HI.y, HOL_HI.z],
                             [lo, HOL_HI.z], [lo, LIP_Z], [yo, LIP_Z], [yo, CASE_LO.z],
                             [yi, CASE_LO.z], [yi, LIP_Z], [li, LIP_Z], [li, HOL_HI.z],
                             [HOL_LO.y, HOL_HI.z]]);
            difference() {
                translate(HOL_LO) cube([MT_STOP, HOL_HI.y - HOL_LO.y, HOL_HI.z - HOL_LO.z]);
                translate([HOL_LO.x - 1, INT_W / 2 - USB_OPEN_W / 2, STOP_BAR_Z])
                    cube([MT_STOP + 2, USB_OPEN_W, HOL_HI.z]);
            }
        }
        // 45° lead-in round the walls and lips at the open end (floor left flat)
        hull() {
            translate([HOL_HI.x - MT_LEAD, yi, CASE_LO.z]) cube([EPS, yo - yi, LIP_Z - CASE_LO.z]);
            translate([HOL_HI.x, yi - MT_LEAD, CASE_LO.z])
                cube([EPS + 1, yo - yi + 2 * MT_LEAD, LIP_Z - CASE_LO.z + MT_LEAD]);
        }
    }
}

// ---- Mount checks (world frame unless stated) ----
module usb_plug() {   // case frame
    color("#222")
        translate([-USB_SKIN - USB_PLUG_L, USB_C.y - USB_PLUG.x / 2, USB_C.z - USB_PLUG.y / 2])
            cube([USB_PLUG_L, USB_PLUG.x, USB_PLUG.y]);
}

// What slides into the holster as one piece: closed case and sensor barbs (case frame).
// The USB plug goes in afterwards, through the end stop.
module case_unit() {
    color("#d8d8d8") translate(CASE_LO) rbox(CASE_HI - CASE_LO, r = R_OUT, top = TOP_CHAMFER);
    sensor_group();
}

// Space a part sweeps through while sliding along case X (dir = +1 or -1), case frame.
module sweep_x(l, dir = 1, step = 1) {
    for (dx = [0 : step : l]) translate([dir * dx, 0, 0]) children();
}

module slot_bolt() {
    translate([0, SEAT_Y, BOLT_Z_W]) rotate([-90, 0, 0]) socket_screw(SLOT_BOLT, SLOT_BOLT_L);
}

module slot_tnut() { translate([0, 0, BOLT_Z_W]) tnut(PROFILE, SLOT_BOLT); }

module upright(margin = 40) {
    translate([0, 0, Z_BOT_W - margin]) profile_2020(PROFILE, Z_HI_W - Z_BOT_W + 2 * margin);
}
