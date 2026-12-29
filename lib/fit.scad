// lib/fit.scad — holes, screws, nuts, heat-set inserts, pegs, dowels.
// All cutters run along +Z from z=0 to z=h unless stated. Subtract them with difference().
// Requires lib/printer.scad (included by lib/all.scad).

// ---- Hardware on hand — EDIT THIS when stock changes ----------------------
// screw_hole() and insert_hole() refuse sizes or head types not listed here,
// so every part can be built from what is in the drawer.
STOCK_SCREWS  = [["M3", ["socket", "csk", "dome"]],  // head types on hand per size
                 ["M4", ["socket"]],
                 ["M5", ["socket"]]];
STOCK_GRUBS   = ["M3"];                              // headless set screws (user, 2026-12-29)
STOCK_INSERTS = ["M3"];
STOCK_TNUTS   = ["M5"];                              // drop-in / hammer, for 2020 profile
STOCK_LENGTHS = [6, 8, 10, 12, 16, 20, 25, 30, 35, 40];  // mm, ISO preferred lengths

function in_list(x, l) = len([for (e = l) if (e == x) 1]) > 0;

// Shortest stock screw length >= need. std_len(13.2) -> 16
function std_len(need) =
    let(ok = [for (l = STOCK_LENGTHS) if (l >= need) l])
    assert(len(ok) > 0, str("No stock screw length >= ", need, " mm"))
    ok[0];

module _check_screw(size, head) {
    row = [for (r = STOCK_SCREWS) if (r[0] == size) r];
    assert(len(row) > 0, str(size, " screws are not in stock (lib/fit.scad STOCK_SCREWS)"));
    assert(head == "none" || in_list(head, row[0][1]),
           str(size, " ", head, " head is not in stock (lib/fit.scad STOCK_SCREWS)"));
}

// ---- ISO metric hardware table (mm) ---------------------------------------
// Insert columns are ruthex / CNC-Kitchen style. VERIFY against the inserts you own.
//        name     d    clear  head_d head_h nut_af nut_h ins_d ins_l
M_TABLE = [["M2",   2.0, 2.4,  3.8,   2.0,   4.0,   1.6,  3.2,  4.0],
           ["M2.5", 2.5, 2.9,  4.5,   2.5,   5.0,   2.0,  3.6,  5.7],
           ["M3",   3.0, 3.4,  5.5,   3.0,   5.5,   2.4,  4.0,  5.7],
           ["M4",   4.0, 4.5,  7.0,   4.0,   7.0,   3.2,  5.6,  8.1],
           ["M5",   5.0, 5.5,  8.5,   5.0,   8.0,   4.0,  6.4,  9.5],
           ["M6",   6.0, 6.6, 10.0,   6.0,  10.0,   5.0,  8.0, 12.7]];

function m_d(s)        = _row(M_TABLE, s)[1];  // nominal thread diameter
function m_clear(s)    = _row(M_TABLE, s)[2];  // ISO 273 medium clearance hole
function m_head_d(s)   = _row(M_TABLE, s)[3];  // socket head cap (ISO 4762)
function m_head_h(s)   = _row(M_TABLE, s)[4];
function m_nut_af(s)   = _row(M_TABLE, s)[5];  // hex nut across flats (ISO 4032)
function m_nut_h(s)    = _row(M_TABLE, s)[6];
function m_insert_d(s) = _row(M_TABLE, s)[7];  // heat-set insert hole diameter
function m_insert_l(s) = _row(M_TABLE, s)[8];  // heat-set insert length
function m_csk_d(s)    = 2 * m_d(s) + 0.4;       // countersunk head (ISO 10642 ≈ 2d)

// Domed heads: the larger of ISO 7380 button and ISO 7045 / DIN 7985 pan,
// so one recess fits either.
//          name  head_d head_h
DOME_TABLE = [["M3", 6.0, 2.4],
              ["M4", 8.0, 3.1],
              ["M5", 9.5, 3.7]];
function m_dome_d(s) = _row(DOME_TABLE, s)[1];
function m_dome_h(s) = _row(DOME_TABLE, s)[2];

// ---- 2D helpers -----------------------------------------------------------
// Teardrop with the point towards +Y. truncate=true flattens the tip at y=r
// (a short bridge instead of a sharp point).
module teardrop2d(r, truncate = true) {
    tip = r * sqrt(2);
    intersection() {
        union() {
            circle(r);
            polygon([[-r * cos(45), r * sin(45)], [r * cos(45), r * sin(45)], [0, tip]]);
        }
        translate([-r - EPS, -r - EPS])
            square([2 * r + 2 * EPS, (truncate ? 2 * r : r + tip) + 2 * EPS]);
    }
}

// ---- Holes for metal parts ------------------------------------------------
// Vertical hole (axis Z) that prints at true diameter d.
module hole(d, h) {
    translate([0, 0, -EPS]) cylinder(d = hole_d(d), h = h + 2 * EPS);
}

// Horizontal hole (axis X), centred on the origin, printable without support.
module hole_horiz(d, l, truncate = true) {
    rotate([0, 90, 0]) rotate([0, 0, 90])
        linear_extrude(height = l + 2 * EPS, center = true)
            teardrop2d(hole_d(d) / 2, truncate);
}

// Screw clearance hole through 0..h with a head recess at the top (z = h).
// head: "socket" (counterbore), "dome" (shallower counterbore for button/pan heads),
//       "csk" (90° countersink) or "none".
module screw_hole(size, h, head = "socket", head_depth = undef) {
    _check_screw(size, head);
    hole(m_clear(size), h);
    if (head == "socket" || head == "dome") {
        dia = head == "socket" ? m_head_d(size) : m_dome_d(size);
        hh  = head == "socket" ? m_head_h(size) : m_dome_h(size);
        hd  = is_undef(head_depth) ? hh + 0.2 : head_depth;
        translate([0, 0, h - hd])
            cylinder(d = hole_d(dia) + 2 * gap("loose"), h = hd + EPS);
    } else if (head == "csk") {
        D = m_csk_d(size);
        dc = hole_d(m_clear(size));
        translate([0, 0, h - (D - dc) / 2])
            cylinder(d1 = dc, d2 = D + 2 * EPS, h = (D - dc) / 2 + EPS);   // 90°, also past the face
    }
}

// screw_hole() with a horizontal axis: along +X from x = 0 to h, head recess at x = h.
// Teardrop sections point up (+Z), so it prints without support.
module screw_hole_horiz(size, h, head = "socket", head_depth = undef) {
    _check_screw(size, head);
    assert(head == "socket" || head == "dome" || head == "none",
           "screw_hole_horiz: countersunk heads need a vertical hole");
    translate([h / 2, 0, 0]) hole_horiz(m_clear(size), h);
    if (head != "none") {
        dia = head == "socket" ? m_head_d(size) : m_dome_d(size);
        hh  = head == "socket" ? m_head_h(size) : m_dome_h(size);
        hd  = is_undef(head_depth) ? hh + 0.2 : head_depth;
        translate([h - hd / 2, 0, 0]) hole_horiz(dia + 2 * gap("loose"), hd);
    }
}

// Hex nut pocket from z=0 up to depth. slot > 0 extends it along +X so the nut
// can be slid in from the side.
module nut_trap(size, depth, slot = 0) {
    af = m_nut_af(size) + 2 * gap("tight");
    translate([0, 0, -EPS]) {
        rotate([0, 0, 30]) cylinder(d = af / cos(30), h = depth + 2 * EPS, $fn = 6);
        if (slot > 0) translate([0, -af / 2, 0]) cube([slot, af, depth + 2 * EPS]);
    }
}

// Heat-set insert hole from the top face (z = 0 is the top, cuts downward).
// Not shrink-compensated: the insert supplier's hole size already assumes a printed hole.
module insert_hole(size, extra_depth = 1, lead_in = 0.5) {
    assert(in_list(size, STOCK_INSERTS),
           str(size, " heat-set inserts are not in stock (lib/fit.scad STOCK_INSERTS)"));
    d = m_insert_d(size);
    l = m_insert_l(size) + extra_depth;
    translate([0, 0, -l]) cylinder(d = d, h = l + EPS);
    translate([0, 0, -lead_in]) cylinder(d1 = d, d2 = d + 2 * lead_in, h = lead_in + EPS);
}

// insert_hole() in a side face: the face is x = 0 and the hole runs along -X into the part.
// Teardrop sections point up (+Z), so it prints without support; the flat at the top is
// only 2r wide and the insert melts it round.
module insert_hole_horiz(size, extra_depth = 1, lead_in = 0.5) {
    assert(in_list(size, STOCK_INSERTS),
           str(size, " heat-set inserts are not in stock (lib/fit.scad STOCK_INSERTS)"));
    d = m_insert_d(size);
    l = m_insert_l(size) + extra_depth;
    rotate([0, -90, 0]) {
        translate([0, 0, -EPS]) linear_extrude(l + EPS) rotate(-90) teardrop2d(d / 2);
        translate([0, 0, -EPS]) cylinder(d1 = d + 2 * lead_in, d2 = d, h = lead_in + EPS);
    }
}

// ---- Printed-to-printed fits ----------------------------------------------
// Peg standing on z=0, with a chamfered top and elephant's-foot chamfer at the base.
module peg(d, h, chamfer = 0.5) {
    c = FOOT_CHAMFER;
    cylinder(d1 = d - 2 * c, d2 = d, h = c);
    translate([0, 0, c]) cylinder(d = d, h = h - c - chamfer);
    translate([0, 0, h - chamfer]) cylinder(d1 = d, d2 = d - 2 * chamfer, h = chamfer);
}

// Socket for a peg of diameter d.
module socket(d, h, fit = "slide") {
    translate([0, 0, -EPS]) cylinder(d = d + 2 * gap(fit), h = h + 2 * EPS);
}

// ---- Joining split parts --------------------------------------------------
// Hole for a steel dowel pin (snug). Put the same hole in both halves.
module dowel_hole(d = 3, depth = 6) {
    translate([0, 0, -EPS]) cylinder(d = hole_d(d), h = depth + EPS);
    translate([0, 0, -EPS]) cylinder(d1 = hole_d(d) + 0.6, d2 = hole_d(d), h = 0.3 + EPS);
}
