// parts/smoke_rake/common.scad — single-outlet smoke rake that stands in the existing Rake Base
// on the inlet floor. Included by parts/smoke_rake_*.scad and assemblies/smoke_rake.scad.
//
// Origin: designed in a claude.ai chat on 2026-12-19 as CadQuery (single_rake.py). Ported here to OpenSCAD and the
// repo rules. Changes from the chat version: walls 1.8 (was 1.2) and spigot walls 1.35 (was
// 1.0); fits from lib/printer.scad (the chat typed 0.15 everywhere); bore, socket and keel
// reshaped as teardrops so nothing overhangs past 45°; foot tail has a 45° neck; core tapers
// over 10 mm (the chat's 3 mm taper overhung about 68° at the tail).
//
// What it is: a hollow vertical strut with the same aerofoil outline as the base's pocket. Smoke
// comes up a hose through the inlet floor, up the strut, and out of ONE nozzle pointing
// downstream at the top. Bottom to top:
//   foot          glued in the base's pocket; hose tail hangs down through the base and floor
//   mid-section   0, 1 or 2 of them, MID_H each, to set the outlet height
//   head          strut with a pod at the top that holds the nozzle socket
//   nozzle        6 mm or 8 mm bore (parts/smoke_rake_nozzle.json), pushed into the socket
//
// World frame (assembly): +Y is downstream (the way the air flows), +Z up, z = 0 the inlet
// floor (the base's underside), origin on the base disc's centre. Seen from the front of the
// rig the inspection chamber is left of the exhaust chamber, so the air flows left to right:
// +Y is the viewer's RIGHT, +X points towards the viewer. The nozzle points right.
//
// Heights: the contraction takes the 500 × 500 inlet to the 200 × 200 test section (user,
// 2026-12-19), 2.5:1 in height. A streak is assumed to keep its share of the height, so it lands
// at (outlet height) / 2.5 in the inspection chamber. Not measured: check it with smoke.
//   mid-sections   outlet above inlet floor   streak above inspection chamber floor
//        0                 62.5                          about 25
//        1                125                            about 50
//        2                187.5                          about 75
//
// Assembly order. Every part goes in along a straight path; `make clash` sweeps each one.
//   1. Drill a 9-10 mm hole through the inlet floor and stick the base over it (base hole over
//      floor hole, rounded end of the pocket facing upstream). Not part of this repo.
//   2. Foot: drop it into the pocket (-Z), tail down through the base and the floor. Glue the
//      plug's underside to the pocket floor.
//   3. Mid-sections: push each one down (-Z) over the spigot below, dry, with a smear of
//      silicone grease. The lowest one also drops into the pocket.
//   4. Head: push down (-Z) onto the top spigot the same way.
//   5. Nozzle: push it into the head's socket from downstream (-Y) until it stops on the bore
//      step, with a smear of silicone grease.
//   6. Under the floor: push 8 mm ID silicone hose onto the tail, cable tie over the groove.
//
// What holds each part (gravity and friction are not counted):
//   foot      down: the pocket floor. Up, sideways and turning: the glue only. The strut around
//             it also stops it turning and sliding (the strut sits in the pocket).
//   mid-section, head
//             down: the part below (the lowest one: the pocket floor)
//             sideways (±X, ±Y), turning: the spigot in the socket; the lowest one's outside also
//             sits 1 mm deep in the pocket
//             up (+Z): NOTHING but gravity and the grease. On purpose, so the height can be
//             changed. What could lift it: the strut is symmetric and stands straight into the
//             flow, so it makes no lift; smoke pressure inside is a few Pa (well under 0.01 N).
//             If a joint lifts, wrap one turn of PTFE tape round the spigot.
//   nozzle    into the socket (-Y): the bore step. Sideways (±X, ±Z) and tipping: the 15 mm
//             socket. Out (+Y): NOTHING but the grease. Air drag pulls this way, about 0.001 N at
//             1.2 m/s (estimate). Turning about its axis does not matter (round).
//
// Smoke path: hose → tail bore → foot cavity → strut core → spigot bores (narrowest point,
// about 45 mm², 1.6× the 6 mm nozzle's bore) → head core → Ø8 bore → nozzle. Fog fluid that
// condenses inside drains back down the same way into the hose.

include <../../lib/all.scad>

// Fits are sized for this material, whichever file includes this one.
RAKE_MATERIAL = "PLA";   // was PETG; PLA is what is printed (2026-12-19)

// ---- Existing part: Rake Base -------------------------------------------------------------
// Printed before this repo existed and already on the rig (user, 2026-12-19). Not built here.
// Measured 2026-12-19 from ~/Downloads/Rake Base.stl (dated 2026-07-13) by slicing it.
BASE_D      = 48;        // disc diameter
BASE_T      = 2;         // disc thickness
BASE_EDGE   = [4, 2];    // top edge rounded as a quarter ellipse: [inwards, down]
POCKET_D    = 1;         // aerofoil pocket depth
POCKET_LE_Y = -19.0;     // pocket's leading (rounded) edge, from the disc centre
POCKET_L    = 38.1;      // pocket length, leading edge to trailing edge
HOLE_Y      = -8.1;      // smoke hole centre, from the disc centre (on the chord line)
HOLE_D      = 9.0;       // smoke hole, through the pocket floor
// Pocket outline, fitted: a NACA 4-digit symmetric section of chord FOIL_C and thickness ratio
// FOIL_T, cut short and capped with a half circle so it is POCKET_L long. Largest difference
// from the STL's pocket: 0.04 mm.
FOIL_C      = 41.85;     // chord of the full (uncut) section
FOIL_T      = 0.2385;    // thickness / chord (about NACA 0024). Pocket is 10.0 wide.

// ---- Tunnel (user, 2026-12-19) -------------------------------------------------------------
INLET_H     = 500;       // inlet height, where the rake stands
TEST_H      = 200;       // inspection chamber height
STEP_TEST   = 25;        // streak height step in the inspection chamber, per mid-section
OUTLET_TEST = 25;        // streak height in the inspection chamber with no mid-section

// ---- Strut --------------------------------------------------------------------------------
POCKET_FIT  = "slide";   // strut in the base's pocket
JOINT_FIT   = "tight";   // spigot in socket, nozzle in its socket: by hand, no wobble
WALL        = 1.8;       // strut and socket walls, 4 lines
SPIGOT_WALL = 1.35;      // 3 lines. Under the 1.6 functional minimum on purpose: it only works
                         // inside a socket, and 1.8 would close the bore to a 2 mm slot
SPIGOT_L    = 10;        // spigot length
SPIGOT_LEAD = 0.5;       // lead-in chamfer on every spigot's top edge
SPIGOT_ROOT = 3;         // full-thickness ring just under each spigot
SPIGOT_TAPER = 10;       // height over which the core narrows to the spigot bore (45° or less)
MIN_SLOT    = 1.0;       // inset outlines lose any tail thinner than this (rounded off)

// ---- Head ---------------------------------------------------------------------------------
NOZ_OD      = 10;        // nozzle outside diameter in the socket. A bought 10 × 8 mm tube also fits.
SOCK_L      = 15;        // socket depth from the trailing edge
BORE_D      = 8;         // smoke bore behind the socket, along the flow
CORE_OPEN   = 3;         // length where the core opens full height into the bore
POD_NOSE    = 16;        // pod nose length (quarter ellipse) from the strut's leading edge

// ---- Foot ---------------------------------------------------------------------------------
FOOT_PLUG_H = 15;        // plug height above the pocket floor (inside the strut's socket)
FOOT_FLOOR  = 2;         // plug floor
TAIL_DROP   = 14;        // tail length below the pocket floor, ends 13 below the inlet floor
                         // (user, 2026-12-20; was 36)
TAIL_WALL   = 1.8;       // tail wall, 4 lines
TAIL_TIP_C  = 0.8;       // chamfer on the tail's end, eases the hose on
GROOVE_Z    = [4];       // cable-tie groove(s), distance of each from the tail's end, ascending
GROOVE_W    = 1.2;       // groove width
GROOVE_D    = 0.35;      // groove depth
HOSE_PAST   = 2;         // hose needed past the top groove so the cable tie sits on hose

// ---- Nozzle -------------------------------------------------------------------------------
NOZ_PROJ    = 80;        // projection past the strut's trailing edge: 10 tube diameters
NOZ_WALL    = 2.25;      // wall of the projecting part, 5 lines (less where NOZ_OD caps it).
                         // 1.35 wobbled near the top while printing (2026-12-19)
NOZ_TIP_WALL = 0.9;      // wall at the very tip, 2 lines: thin edge, small wake
NOZ_COLLAR  = 3;         // full OD this far past the trailing edge
NOZ_NECK    = 15;        // length over which the OD steps down to the projecting size
NOZ_TIP_L   = 12;        // length of the taper to the thin tip
NOZ_ENTRY   = 0.6;       // 45° chamfer into a bore smaller than BORE_D

// ---- Derived ------------------------------------------------------------------------------
CONTRACTION   = INLET_H / TEST_H;
MID_H         = STEP_TEST * CONTRACTION;            // 62.5
POCKET_FLOOR_Z = BASE_T - POCKET_D;                 // 1
OUTLET_Z0     = OUTLET_TEST * CONTRACTION;          // 62.5, outlet above the floor, no mids
HEAD_H        = OUTLET_Z0 - POCKET_FLOOR_Z;         // head: its bottom to the outlet axis

I_OUT = gap(POCKET_FIT, RAKE_MATERIAL);             // insets from the pocket outline
I_CORE = I_OUT + WALL;                              //   strut cavity = socket
I_SPO = I_CORE + gap(JOINT_FIT, RAKE_MATERIAL);     //   spigot outside
I_SPI = I_SPO + SPIGOT_WALL;                        //   spigot bore

Y_LE  = POCKET_LE_Y + I_OUT;                        // strut leading edge
Y_TE  = POCKET_LE_Y + POCKET_L - I_OUT;             // strut trailing edge
SOCK_D = NOZ_OD + 2 * gap(JOINT_FIT, RAKE_MATERIAL);
POD_R = SOCK_D / 2 + WALL;                          // pod radius: one wall round the socket
Y_SHOULDER = Y_TE - SOCK_L;                         // socket floor = bore step
Y_ROOF1 = Y_SHOULDER - POD_R;                       // core stays a wall below the socket
BORE_Y0 = Y_ROOF1 - CORE_OPEN;                      // bore's closed (upstream) end

TAIL_OD = HOLE_D - 2 * gap("slide", RAKE_MATERIAL); // printed tail in the printed base's hole
TAIL_ID = TAIL_OD - 2 * TAIL_WALL;
NECK_H  = TAIL_OD / 2;                              // 45° neck from the plug's width to the tail's
// Thickest inlet floor that still leaves the groove(s) and HOSE_PAST below it.
FLOOR_MAX = TAIL_DROP - (BASE_T - POCKET_D) - (max(GROOVE_Z) + GROOVE_W + HOSE_PAST);
echo(FLOOR_MAX = FLOOR_MAX);

// ---- Aerofoil outline -----------------------------------------------------------------------
function _naca(xi) = 0.2969 * sqrt(xi) - 0.1260 * xi - 0.3516 * pow(xi, 2)
                     + 0.2843 * pow(xi, 3) - 0.1015 * pow(xi, 4);
// Half thickness of the uncut section at s mm behind the leading edge.
function foil_half(s) = 5 * FOIL_T * FOIL_C * _naca(max(s, 0) / FOIL_C);
// Where the section is cut: cut + half thickness there (the cap's radius) = POCKET_L.
function _cut(l, n = 40) = n == 0 ? l : _cut(POCKET_L - foil_half(l), n - 1);
FOIL_CUT  = _cut(POCKET_L);
FOIL_TE_R = foil_half(FOIL_CUT);
FOIL_N    = 60;
function _st(i) = FOIL_CUT * (1 - cos(90 * i / FOIL_N));   // stations, close at the nose

// The base's pocket in the world frame (chord along Y). Convex.
module pocket_2d() {
    hull() {
        polygon(concat(
            [for (i = [0 : FOIL_N]) [foil_half(_st(i)), POCKET_LE_Y + _st(i)]],
            [for (i = [FOIL_N : -1 : 1]) [-foil_half(_st(i)), POCKET_LE_Y + _st(i)]]));
        translate([0, POCKET_LE_Y + FOIL_CUT]) circle(r = FOIL_TE_R);
    }
}

// Pocket outline moved in by `inset`, with any tail thinner than MIN_SLOT rounded off.
module foil_2d(inset) {
    if (inset == 0) pocket_2d();
    else offset(r = MIN_SLOT / 2) offset(delta = -inset - MIN_SLOT / 2) pocket_2d();
}

module foil_prism(inset, z0, z1) {
    translate([0, 0, z0]) linear_extrude(z1 - z0) foil_2d(inset);
}

module _foil_slice(inset, z) {
    translate([0, 0, z]) linear_extrude(EPS) foil_2d(inset);
}

// Solid that changes from one inset at z0 to another at z1 (outlines are convex, so hull works).
module foil_taper(i0, i1, z0, z1) {
    hull() { _foil_slice(i0, z0); _foil_slice(i1, z1 - EPS); }
}

// Spigot from z0 to z1, with a lead-in chamfer on its top edge.
module spigot(z0, z1) {
    hull() {
        _foil_slice(I_SPO, z0);
        _foil_slice(I_SPO, z1 - SPIGOT_LEAD - EPS);
        _foil_slice(I_SPO + SPIGOT_LEAD, z1 - EPS);
    }
}

// Trailing-edge station of an inset outline (from the pocket's leading edge), for the taper check.
// Behind the thickest point the inset edge ends where the half thickness equals the inset; the
// MIN_SLOT rounding then shortens the wedge by r (1 / sin(half angle) - 1).
function _slope(s) = (foil_half(s + 0.01) - foil_half(s - 0.01)) / 0.02;
function _te(d, lo = 0.3 * FOIL_C, hi = FOIL_CUT, n = 30) =
    n == 0 ? (lo + hi) / 2 :
    let(m = (lo + hi) / 2) foil_half(m) > d ? _te(d, m, hi, n - 1) : _te(d, lo, m, n - 1);
function foil_te(d) =
    d <= FOIL_TE_R ? POCKET_L - d :
    let(s = _te(d), a = atan(-_slope(s))) s - MIN_SLOT / 2 * (1 / sin(a) - 1);

// ---- Placement helpers ------------------------------------------------------------------------
// Extrude a 2D shape drawn in (x, z) along +Y, from y0 to y1, centred at height zc.
module y_prism(y0, y1, zc) {
    translate([0, y1, zc]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();
}

// Outlet height above the inlet floor with n mid-sections.
function outlet_z(n) = POCKET_FLOOR_Z + n * MID_H + HEAD_H;

// ---- Checks ---------------------------------------------------------------------------------
TAPER_NEED = max(I_SPI - I_CORE, foil_te(I_CORE) - foil_te(I_SPI));
CORE_TOP_MID = MID_H - SPIGOT_ROOT - SPIGOT_TAPER;   // socket depth in a mid-section
function pod_r(y) = let(u = (y - Y_LE) / POD_NOSE)
    u >= 1 ? POD_R : POD_R * sqrt(max(0, 1 - pow(1 - u, 2)));

assert(TAPER_NEED <= SPIGOT_TAPER,
       str("Core taper overhangs past 45°: needs ", TAPER_NEED, " mm, has ", SPIGOT_TAPER));
assert(CORE_TOP_MID >= max(FOOT_PLUG_H, SPIGOT_L) + 5, "Mid-section socket too shallow");
assert(BORE_Y0 > Y_LE + I_CORE + 5, "Bore starts too near the leading edge");
assert(pod_r(BORE_Y0) >= BORE_D / 2 + WALL, "Pod wall too thin round the bore's upstream end");
assert(BORE_D < SOCK_D, "Bore must be smaller than the socket, or the nozzle has no stop");
assert(TAIL_ID >= 4, "Tail bore under 4 mm");
assert(max(GROOVE_Z) + GROOVE_W < TAIL_DROP - NECK_H, "Grooves run into the neck");
assert(min(GROOVE_Z) - GROOVE_D > TAIL_TIP_C, "Groove runs into the tail's end chamfer");
assert([for (i = [1:1:len(GROOVE_Z) - 1]) if (GROOVE_Z[i] - GROOVE_Z[i - 1] < GROOVE_W + 1) 1] == [],
       "GROOVE_Z must ascend, with at least 1 mm between grooves");
assert(FLOOR_MAX > 0, "Tail too short to reach through the floor with a groove below it");

// ---- Existing part: Rake Base (assembly only, never printed here) -------------------------------
module rake_base() {
    r0 = BASE_D / 2 - BASE_EDGE.x;
    difference() {
        rotate_extrude() polygon(concat([[0, 0]],
            [for (a = [0 : 10 : 90]) [r0 + BASE_EDGE.x * cos(a), BASE_EDGE.y * sin(a)]],
            [[0, BASE_T]]));
        translate([0, 0, POCKET_FLOOR_Z]) linear_extrude(POCKET_D + 1) pocket_2d();
        translate([0, HOLE_Y, -1]) cylinder(d = HOLE_D, h = BASE_T + 2);
    }
}

// ---- Foot -----------------------------------------------------------------------------------
// z = 0 is the pocket floor: the plug stands on it, the tail hangs below.
// Tail outline (r, z) from the neck down: cable-tie groove(s) and a chamfered end. The groove
// side facing the tail's end is 45°, so it prints upwards (tail up) without overhang.
module _tail() {
    ro = TAIL_OD / 2;
    function groove(g) = let(z = -TAIL_DROP + g)
        [[ro, z + GROOVE_W], [ro - GROOVE_D, z + GROOVE_W], [ro - GROOVE_D, z], [ro, z - GROOVE_D]];
    translate([0, HOLE_Y, 0]) rotate_extrude() polygon(concat(
        [[0, -NECK_H], [ro, -NECK_H]],
        [for (i = [len(GROOVE_Z) - 1 : -1 : 0]) each groove(GROOVE_Z[i])],
        [[ro, -TAIL_DROP + TAIL_TIP_C], [ro - TAIL_TIP_C, -TAIL_DROP], [0, -TAIL_DROP]]));
    // Neck: from where the tail's circle overlaps the plug, out to the full tail at 45° or less.
    hull() {
        translate([0, 0, -EPS]) linear_extrude(EPS) intersection() {
            translate([0, HOLE_Y]) circle(d = TAIL_OD);
            foil_2d(I_SPO);
        }
        translate([0, HOLE_Y, -NECK_H]) cylinder(d = TAIL_OD, h = EPS);
    }
}

module rake_foot() {
    difference() {
        union() {
            spigot(0, FOOT_PLUG_H);
            _tail();
        }
        foil_prism(I_SPI, FOOT_FLOOR, FOOT_PLUG_H + 1);                 // plug cavity
        translate([0, HOLE_Y, -TAIL_DROP - 1])                           // round bore in the tail
            cylinder(d = TAIL_ID, h = TAIL_DROP + 1 - NECK_H + EPS);
        intersection() {                                                 // through the neck and
            translate([0, HOLE_Y, -NECK_H - EPS])                        // floor: only where it
                cylinder(d = TAIL_ID, h = NECK_H + FOOT_FLOOR + 2 * EPS);  // fits inside the plug
            foil_prism(I_SPI, -NECK_H - 1, FOOT_FLOOR + 1);
        }
    }
}

// ---- Mid-section ----------------------------------------------------------------------------
// z = 0 is its bottom (socket end); spigot on top, from h to h + SPIGOT_L.
module rake_mid(h = MID_H) {
    z1 = h - SPIGOT_ROOT;
    z0 = z1 - SPIGOT_TAPER;
    difference() {
        union() {
            foil_prism(I_OUT, 0, h);
            spigot(h - EPS, h + SPIGOT_L);
        }
        foil_prism(I_CORE, -1, z0 + EPS);
        foil_taper(I_CORE, I_SPI, z0, z1 + EPS);
        foil_prism(I_SPI, z1, h + SPIGOT_L + 1);
    }
}

// ---- Head -----------------------------------------------------------------------------------
// z = 0 is its bottom (socket end); the outlet axis is at z = HEAD_H, along +Y.
// Pod round the socket: a body of revolution about the outlet axis with a 45° keel under it
// (each cross-section is a teardrop pointing down), built as hulls of thin slices.
module _pod_slice(y, y_end = false) {
    y_prism(y_end ? y - EPS : y, y_end ? y : y + EPS, HEAD_H)
        rotate(180) teardrop2d(max(pod_r(y), 0.05), truncate = false);
}

module _pod() {
    ys = concat([for (a = [0 : 7.5 : 90]) Y_LE + POD_NOSE * (1 - cos(a))], [Y_TE]);
    for (k = [0 : len(ys) - 2])
        hull() { _pod_slice(ys[k]); _pod_slice(ys[k + 1], k == len(ys) - 2); }
}

// Region the core may fill, as (y, z): flat top at the outlet axis from BORE_Y0 to Y_ROOF1, 45°
// roofs down on both sides.
module _core_roof() {
    lo = POCKET_LE_Y - 1;
    hi = Y_TE + 1;
    rotate([90, 0, 90]) linear_extrude(BASE_D, center = true) polygon([
        [lo, -2], [hi, -2], [hi, HEAD_H - (hi - Y_ROOF1)], [Y_ROOF1, HEAD_H],
        [BORE_Y0, HEAD_H], [lo, HEAD_H - (BORE_Y0 - lo)]]);
}

module rake_head() {
    difference() {
        union() {
            foil_prism(I_OUT, 0, HEAD_H);
            _pod();
        }
        intersection() {
            foil_prism(I_CORE, -1, HEAD_H);
            _core_roof();
        }
        y_prism(BORE_Y0, Y_SHOULDER + EPS, HEAD_H) teardrop2d(BORE_D / 2);
        y_prism(Y_SHOULDER, Y_TE + 1, HEAD_H) teardrop2d(SOCK_D / 2);
    }
}

// ---- Nozzle ---------------------------------------------------------------------------------
// Axis Z, socket end on z = 0 (print orientation). In the assembly it points along +Y.
module rake_nozzle(bore) {
    rb = bore / 2;
    ro = NOZ_OD / 2;
    rp = min(rb + NOZ_WALL, ro);                    // projecting part
    rt = rb + NOZ_TIP_WALL;                         // tip
    e  = min(NOZ_ENTRY, BORE_D / 2 - rb);           // entry chamfer, none for an 8 mm bore
    l  = SOCK_L + NOZ_PROJ;
    assert(bore <= BORE_D, "Nozzle bore larger than the head's bore");
    assert(ro - rb >= 2 * LINE_W, str("Nozzle wall in the socket under 2 lines: ", ro - rb));
    rotate_extrude() polygon(concat(
        [[rb + e, 0], [ro - FOOT_CHAMFER, 0], [ro, FOOT_CHAMFER],
         [ro, SOCK_L + NOZ_COLLAR], [rp, SOCK_L + NOZ_COLLAR + NOZ_NECK],
         [rp, l - NOZ_TIP_L], [rt, l], [rb, l]],
        e > 0 ? [[rb, e]] : []));
}
