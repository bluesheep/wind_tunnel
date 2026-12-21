// parts/splice_box/common.scad — shared geometry for the LED strip splice box.
// Included by parts/splice_box_base.scad, parts/splice_box_lid.scad,
// parts/splice_box_grommet.scad and assemblies/splice_box.scad. Change layout here only,
// so the parts always match. Not part of the wind tunnel.
//
// Holds: one 3-pole inline lever connector (lib/vitamins/lever_splice.scad) joining two
// 12 V LED strip cables (6 x 2 mm flat, lib/vitamins/flat_cable.scad), one in each end.
// Where: outdoors inside a bay tree: no direct rain, but wet. Splashproof, not sealed.
//
// Frame: X along the cable, Y across, Z up, lid on top. The base's underside is z = 0,
// centred on x = y = 0. The box is the same turned 180° about Z, so the lid fits either
// way round.
//
// Three printed parts: base and lid in PETG, and two TPU grommets.
//
// Keeping water out:
//   - The lid sits on the base's rim, and its skirt hangs SKIRT_D down outside the walls.
//     Water running off the lid drips from the skirt's bottom edge, below the joint: to
//     get in it would have to run upwards.
//   - Each cable passes through a TPU grommet: a U channel, slightly too small for the
//     cable and slightly too big for its slot in the end wall. A key on the lid presses
//     down on its top and on the cable. TPU squeezes the cable on 3 sides, the key on the
//     4th, and the grommet presses on its slot all round.
//   - Two drain holes in the floor let condensation, and anything that does get in, out.
//   - Both screws go up from underneath, outside the walls, so their holes face down.
//   - The connector stands on rails, above any water on the floor.
// Fit it lid up. Let each cable dip below the box before it comes up to the grommet (a
// drip loop), so water running along the cable drips off before it reaches the box.
//
// Assembly order. Every part goes in along a straight path; `make clash` sweeps each one.
//   1. On the bench: wire both cables into the connector (lever up, wire in, lever down).
//   2. Press each cable down into a grommet's channel (grooved sides across the cable),
//      the grommet's inner face FANOUT_L (14 mm) from the connector's end.
//   3. Lower the connector, cables and grommets straight down into the base: connector
//      onto the rails between the end stops, each grommet into its end-wall slot with
//      its grooves over the slot's ribs.
//   4. Lower the lid straight down: keys onto the grommets, skirt over the walls.
//   5. 2x M3x10 countersunk up through the base's lugs into the lid's heat-set inserts.
//
// What holds what (gravity and friction not counted):
//   Connector: along X by the end stops; along Y by the side walls; down by the rails;
//              up by the lid's underside (CONN_CLR above it), which also stops the levers
//              opening. Turning: the walls.
//   Grommets:  along X by the ribs in their grooves (and outwards by the skirt too);
//              along Y by the slot sides; down by the slot floor; up by the lid's key.
//   Cables:    down by the grommet; up by the key; across by the grommet's sides.
//              Along the cable: only the TPU's grip. A hard pull goes to the connector's
//              levers, so tie the cables to a branch near the box.
//   Lid:       down by the base's rim; up by the 2 screws; every way across by the skirt
//              round the walls.

include <../../lib/all.scad>
include <../../lib/vitamins/lever_splice.scad>
include <../../lib/vitamins/flat_cable.scad>
include <../../lib/vitamins/fasteners.scad>

// ---- Layout choices -----------------------------------------------------------------
// The PETG parts' fits, whichever file includes this one (the grommets are TPU).
SB_MATERIAL = "PETG";        // outdoors and wet (AGENTS.md section 3, rule 2)

// ---- Inside -------------------------------------------------------------------------
CONN_CLR  = gap("loose", SB_MATERIAL);   // connector to walls, stops and lid, per side
FANOUT_L  = 14;              // connector end to end wall: room for the cores to bend from
                             // the cable to the connector's poles
RAIL_H    = 1.2;             // connector stands on two rails along the side walls
RAIL_W    = 2.0;             // rail width, clear of the wire entries (outer pole ±4.8)
STOP_H    = 3.0;             // end stops, above the rails
STOP_L    = 2.0;             // end stops, along X
DRAIN_D   = 3.0;             // drain hole in the floor, one at each end

// ---- Walls --------------------------------------------------------------------------
WALL      = 2.25;            // side walls, 5 lines
END_WALL  = 6.3;             // end walls, 14 lines: the grommet's length along the cable
FLOOR     = 2.4;             // floor, 12 layers
CORNER_R  = 3.0;             // base's outside vertical edges
LID_T     = 2.4;             // lid's top plate
SKIRT_T   = 2.25;            // lid skirt, 5 lines
SKIRT_D   = 12;              // skirt hangs this far down the base's walls, from the rim

// ---- Cable and grommets -------------------------------------------------------------
CABLE_Z   = 5.6;             // cable underside above the floor: its centre about 40% up
                             // the connector, a guess at the wire entries (not measured)
CABLE_CLR = gap("tight", SB_MATERIAL);   // cable in the skirt's notch, per side
GROM_WALL = 2.0;             // TPU beside and under the cable (fitted)
GROM_SQ   = 0.3;             // TPU squeeze: channel this much narrower each side and
                             // shallower than the cable, top this much above the key
GROM_SIDE = 0.15;            // TPU squeeze: grommet this much wider than its slot, per side
RIB_D     = 0.8;             // rib on each side of the slot, into the grommet's groove
RIB_W     = 1.6;             // rib width along the cable
KEY_CLR   = gap("slide", SB_MATERIAL);   // lid key in the base's slot, per side
SKIRT_CLR = gap("slide", SB_MATERIAL);   // skirt over the base's walls, per side

// ---- Screws -------------------------------------------------------------------------
SCREW     = "M3";
LUG_H     = 4.0;             // base lug under each screw
BOSS_D    = 8.0;             // lid boss round each insert
SEAT_CLR  = gap("loose", SB_MATERIAL);   // lid boss above the lug: lid seats on the rim
ENGAGE_MIN = 4.0;            // M3 thread in the insert, at least
WEB_MIN   = 1.6;             // plastic between a boss and the cable

/* [Hidden] */
function layer_up(z) = ceil(z / LAYER_H - 1e-6) * LAYER_H;   // next whole layer

IN      = [SPLICE3.x + 2 * FANOUT_L, SPLICE3.y + 2 * CONN_CLR];  // cavity, X x Y
OUT     = [IN.x + 2 * END_WALL, IN.y + 2 * WALL];                 // base, outside
Z_CONN  = FLOOR + RAIL_H;                                         // connector underside
Z_RIM   = layer_up(Z_CONN + SPLICE3.z + CONN_CLR);                // rim = lid underside
Z_TOP   = Z_RIM + LID_T;                                          // lid top
Z_CB    = FLOOR + CABLE_Z;                                        // cable underside
Z_CT    = Z_CB + FLAT_CABLE.y;                                    // cable top = key underside
Z_GF    = Z_CB - GROM_WALL;                                       // grommet slot floor
Z_SB    = Z_RIM - SKIRT_D;                                        // skirt bottom edge
Z_BOSS  = layer_up(LUG_H + SEAT_CLR);                             // lid boss underside

GROM_W  = FLAT_CABLE.x + 2 * GROM_WALL;                           // grommet slot width
X_SLOT  = (IN.x + END_WALL) / 2;                                  // slot centre, +X end
NOTCH_W = FLAT_CABLE.x + 2 * CABLE_CLR;                           // skirt notch width
KEY_W   = GROM_W - 2 * KEY_CLR;
SKIRT_IN  = OUT + 2 * [SKIRT_CLR, SKIRT_CLR];                     // skirt, inside
LID_OUT   = SKIRT_IN + 2 * [SKIRT_T, SKIRT_T];                    // skirt, outside
R_SKIRT_IN  = CORNER_R + SKIRT_CLR;
R_SKIRT_OUT = R_SKIRT_IN + SKIRT_T;

// Screws: one at each end, beside the cable, on opposite sides (180° symmetric).
LUG_X   = SKIRT_IN.x / 2 + BOSS_D / 2;          // boss reaches the skirt's inside face line
LUG_Y   = LID_OUT.y / 2 - BOSS_D / 2;           // flush with the lid's side
LUGS    = [[LUG_X, LUG_Y], [-LUG_X, -LUG_Y]];
SCREW_L = std_len(Z_BOSS + ENGAGE_MIN);
INSERT_DEPTH = m_insert_l(SCREW) + 1;           // insert_hole() default extra_depth

DRAIN_X = SPLICE3.x / 2 + CONN_CLR + STOP_L + (FANOUT_L - CONN_CLR - STOP_L) / 2;

assert(Z_SB <= Z_GF, "Skirt must cover the grommets' outer faces");
assert(Z_SB > LUG_H, "Skirt must stop above the base lugs");
assert(Z_GF > FLOOR, "Grommet slot floor below the box floor");
assert(GROM_WALL - RIB_D >= 1.0, "TPU too thin behind the grooves");
assert(LUG_Y - BOSS_D / 2 - NOTCH_W / 2 >= WEB_MIN, "Screw boss too close to the cable");
assert(SCREW_L - Z_BOSS >= ENGAGE_MIN, "Screw too short for the insert");
assert(SCREW_L - Z_BOSS <= INSERT_DEPTH, "Screw too long: it would bottom in the insert hole");

// Outline of a rounded rectangle centred on the origin.
module _rr(size, r) { rrect2d(size, r, center = true); }

// Box from corner a to corner b.
module _box(a, b) { translate(a) cube(b - a); }

// ---- Base -------------------------------------------------------------------------
module base_lug(p) {
    hull() {
        translate([p.x, p.y, 0]) cylinder(d = BOSS_D, h = LUG_H);
        translate([sign(p.x) * (OUT.x / 2 - END_WALL / 2), p.y, LUG_H / 2])
            cube([END_WALL, BOSS_D, LUG_H], center = true);
    }
}

module base() {
    difference() {
        union() {
            rbox([OUT.x, OUT.y, Z_RIM], r = CORNER_R, center = true);
            for (p = LUGS) base_lug(p);
        }
        // cavity
        translate([0, 0, FLOOR]) linear_extrude(Z_RIM)
            _rr(IN, max(CORNER_R - WALL, 0.5));
        // grommet slots, open at the top
        for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0])
            _box([IN.x / 2 - EPS, -GROM_W / 2, Z_GF], [OUT.x / 2 + 1, GROM_W / 2, Z_RIM + 1]);
        // drains
        for (s = [-1, 1]) translate([s * DRAIN_X, 0, 0]) hole(DRAIN_D, FLOOR);
        // screws, heads underneath
        for (p = LUGS) translate([p.x, p.y, LUG_H]) mirror([0, 0, 1])
            screw_hole(SCREW, LUG_H, head = "csk");
    }
    // ribs on the slot sides, into the grommets' grooves; up to the grommet's top only
    for (mx = [0, 1], my = [0, 1]) mirror([mx, 0, 0]) mirror([0, my, 0])
        _box([X_SLOT - RIB_W / 2, GROM_W / 2 - RIB_D, Z_GF - EPS],
             [X_SLOT + RIB_W / 2, GROM_W / 2 + EPS, Z_CT]);
    // rails and end stops, against the side walls
    for (my = [0, 1]) mirror([0, my, 0]) {
        _box([-SPLICE3.x / 2 - CONN_CLR - EPS, IN.y / 2 - RAIL_W, FLOOR - EPS],
             [ SPLICE3.x / 2 + CONN_CLR + EPS, IN.y / 2 + EPS, Z_CONN]);
        for (mx = [0, 1]) mirror([mx, 0, 0])
            _box([SPLICE3.x / 2 + CONN_CLR, IN.y / 2 - RAIL_W, FLOOR - EPS],
                 [SPLICE3.x / 2 + CONN_CLR + STOP_L, IN.y / 2 + EPS, Z_CONN + STOP_H]);
    }
}

// ---- Lid (as fitted, right way up) -------------------------------------------------
module lid() {
    difference() {
        union() {
            // top plate
            translate([0, 0, Z_RIM]) linear_extrude(LID_T) _rr(LID_OUT, R_SKIRT_OUT);
            // skirt
            translate([0, 0, Z_SB]) linear_extrude(Z_RIM - Z_SB + EPS)
                difference() { _rr(LID_OUT, R_SKIRT_OUT); _rr(SKIRT_IN, R_SKIRT_IN); }
            // keys: fill each slot above the grommet, out to the skirt
            for (mx = [0, 1]) mirror([mx, 0, 0])
                _box([IN.x / 2, -KEY_W / 2, Z_CT], [SKIRT_IN.x / 2 + EPS, KEY_W / 2, Z_RIM + EPS]);
            // screw bosses
            for (p = LUGS) translate([p.x, p.y, Z_BOSS]) cylinder(d = BOSS_D, h = Z_TOP - Z_BOSS);
        }
        // cable notch in each end of the skirt, open at the bottom
        for (mx = [0, 1]) mirror([mx, 0, 0])
            _box([SKIRT_IN.x / 2 - 1, -NOTCH_W / 2, Z_SB - 1], [LID_OUT.x / 2 + 1, NOTCH_W / 2, Z_CT]);
        // inserts, from the bosses' undersides
        for (p = LUGS) translate([p.x, p.y, Z_BOSS]) mirror([0, 0, 1]) insert_hole(SCREW);
    }
}

// Lid in print orientation: top plate on the bed.
module lid_print() { translate([0, 0, Z_TOP]) rotate([180, 0, 0]) lid(); }

// ---- Grommet ----------------------------------------------------------------------
// One grommet, in its own frame: centred on x = y = 0, underside z = 0, channel open at
// the top. fitted = true: the shape it is squeezed to in the box (for clash checks).
// fitted = false: the shape to print, bigger by the GROM_SQ / GROM_SIDE squeezes.
module grommet(fitted = false) {
    sq = fitted ? 0 : GROM_SQ;
    sd = fitted ? 0 : GROM_SIDE;
    h  = GROM_WALL + FLAT_CABLE.y + sq;           // floor to top
    difference() {
        _box([-END_WALL / 2, -GROM_W / 2 - sd, 0], [END_WALL / 2, GROM_W / 2 + sd, h]);
        // cable channel
        _box([-END_WALL / 2 - 1, -FLAT_CABLE.x / 2 + sq, GROM_WALL + sq],
             [ END_WALL / 2 + 1,  FLAT_CABLE.x / 2 - sq, h + 1]);
        // grooves for the slot's ribs
        for (my = [0, 1]) mirror([0, my, 0])
            _box([-RIB_W / 2, GROM_W / 2 - RIB_D, -1], [RIB_W / 2, GROM_W / 2 + sd + 1, h + 1]);
    }
}

// ---- Bought parts, assembled ---------------------------------------------------------
CABLE_OUT = 25;   // cable drawn this far beyond the box, for views and clash checks

// Everything that goes in at step 3: connector, both cables, both grommets (fitted).
module wired_connector() {
    translate([0, 0, Z_CONN]) lever_splice3();
    for (mx = [0, 1]) mirror([mx, 0, 0]) {
        translate([IN.x / 2 - 3, 0, Z_CB]) flat_cable(LUG_X + BOSS_D / 2 + CABLE_OUT - IN.x / 2 + 3);
        translate([X_SLOT, 0, Z_GF]) color("#333", 0.9) grommet(fitted = true);
    }
}

module screws() {
    for (p = LUGS) translate([p.x, p.y, 0]) mirror([0, 0, 1]) csk_screw(SCREW, SCREW_L);
}
