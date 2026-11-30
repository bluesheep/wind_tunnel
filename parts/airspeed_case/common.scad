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

// ---- Layout choices -------------------------------------------------------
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
CLR  = gap("loose");        // bought part to printed wall
FIT  = gap("slide");        // lid to base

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
