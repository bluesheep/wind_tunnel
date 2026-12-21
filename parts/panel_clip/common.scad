// parts/panel_clip/common.scad — shared geometry for the clear-panel corner clips.
// Included by parts/panel_clip.scad and assemblies/panel_clip.scad.
//
// Replaces the "Snap In Corner" brackets (made outside this repo). Same panels, same holes:
// each 3 mm clear acrylic panel of the inspection chamber (front and roof, 200 x 460, the
// size of the opening) has an M3 hole at each corner, HOLE_IN from both edges.
//
// One clip per panel corner, 4 per panel, all the same part (it is symmetric about its 45°
// line). Each clip is bolted to the panel for good. Panel + 4 clips push into the frame as
// one piece, inside face flush with the rails' inside face, and pull out again.
//
// World frame: one corner of a window opening, seen from outside the rig.
//   Rail A runs along +X, its opening face (with its slot) at y = 0, its body at y < 0.
//   Rail B runs along +Y, its opening face at x = 0, its body at x < 0.
//   The opening is x > 0, y > 0. z = 0 is the rails' inside (tunnel) face, z = P2020 their
//   outside face. The panel fills z = 0 .. PANEL_T.
//   Every rail-B feature is the rail-A one mirrored about the plane x = y.
//
// The clip:
//   body     sits on the panel's outside face in the corner of the opening, from the panel
//            up to TOP_T beyond the rails' outside face. An M3 insert in its boss takes the
//            screw from the panel's inside face.
//   lips     one along each rail, lying on the rail's outside face (LIP_W, clear of the
//            slot's V). They stop the clip going into the tunnel.
//   fingers  one along each rail, standing just off the rail's opening face. A bump at the
//            free end clicks into that face's slot V. Each finger is printed leaning towards
//            its rail (TILT_A), so fitted, the V's outer flank holds it FIT_BEND back. That
//            spring pulls the lips onto the rail (no rattle) and sets how hard it holds.
//
// Assembly order. Every part goes in along a straight path; `make clash` sweeps each one.
//   1. Press an M3 heat-set insert into each clip's boss (the open, pocketed face).
//   2. Panel on the bench, inside face down. Stand a clip on each corner, pocketed face on
//      the panel, lips hanging over the two edges. M3x8 button head up through the panel
//      hole into the insert. Square the clip to the edges, tighten.
//   3. Push the panel, clips outwards, straight into the opening until all 8 lips sit on
//      the rails (8 clicks).
//   To take it out: pull it straight out. If it is hard to grip, put a coin under a lip at
//   its chamfer and twist, one corner at a time.
//
// What holds what (gravity and friction not counted):
//   Inward (into the tunnel, the suction load): the 8 lips on the rails' outside faces.
//   Outward: the 8 bumps in the rails' slot V's, sprung. This is the way it comes out;
//            nothing pushes that way in use.
//   In the panel's plane: the panel's own edges against the rails (panel = opening). The
//            clips stand GAP back from the panel edge, so they never make it wider.
//   Clip on panel: the M3 screw into the insert clamps the clip's face onto the panel.

include <../../lib/all.scad>
include <../../lib/vitamins/profile_2020.scad>
include <../../lib/vitamins/fasteners.scad>

// ---- Fixed by what is already on the rig --------------------------------------------
CLIP_MATERIAL = "PETG";   // the fingers must bend (AGENTS.md section 3)
PROFILE    = "vslot";     // [vslot, btype] the chamber frame, lib/vitamins/profile_2020.scad
PANEL_T    = 3.0;         // clear acrylic thickness (user's order, 2026-12-21)
PANEL_GAP  = 0;           // panel edge to rail opening face: the panel is the opening size
HOLE_IN    = 19.8;        // panel hole centre from each edge (old brackets + photo, 2026-12-14)
SCREW      = "M3";
SCREW_HEAD = "dome";      // [dome, csk] the button heads already on the panels
THREAD_MIN = 4.0;         // screw thread in the insert, at least
SCREW_MAX  = 10;          // longest screw the insert hole takes (the old brackets' may be M3x10)

// ---- Body ---------------------------------------------------------------------------
TOP_T      = 2.0;         // clip top and lips, beyond the rails' outside face
END_W      = 8.0;         // body width at the end of each leg, off the rail face
TAIL       = 5.0;         // body past the finger's free end
WALL       = 2.25;        // pocket walls, 5 lines
BOSS_R     = 4.5;         // round the insert
POCKET_TOP = 3.0;         // solid top over the pocket

// ---- Lips ---------------------------------------------------------------------------
LIP_W      = 5.0;         // onto the rail's outside face (its V starts 5.4 in)
LIP_PRY    = 1.0;         // 45° chamfer on the lip's rail side at its outer edge: coin slot

// ---- Fingers ------------------------------------------------------------------------
FINGER_T     = 1.8;       // 4 lines. Thinner = easier to pull out (force goes with T^3)
FINGER_ROOT  = 6.0;       // root, from the clip's corner
FINGER_L     = 36;        // root to free end. Longer = softer: force goes with 1/(L - 4)^3
FINGER_SLOT  = 2.4;       // free space behind a straight finger: it swings back into this
FINGER_END   = 1.0;       // gap at the free end
FINGER_FRONT = 0.6;       // finger to the lip strip in front of it (0.5 is the smallest slot)
FINGER_LIFT  = 0.4;       // finger end short of the panel, so it does not rub
FINGER_LEAD  = 1.0;       // 45° lead-in on the rail side of the finger's panel end
BUMP_L       = 8.0;       // bump length along the rail, at the free end
BUMP_DEPTH   = 1.0;       // bump into the V when fitted
FIT_FACE     = 0.55;      // fitted: finger's face off the rail's face, at the bump
FIT_BEND     = 1.0;       // fitted: finger bent back this far at the bump (sets the hold;
                          //   more = firmer, but more to creep). The finger is printed leaning
                          //   towards the rail to get it.
FLANK_GAP    = 0.3;       // bump to the V's inner flank when fitted (never pushes the clip out)

// ---- Derived ------------------------------------------------------------------------
GAP     = gap("slide", CLIP_MATERIAL);   // clip faces back from the panel edge
C       = PANEL_GAP + GAP;               // clip's rail-side faces, off the rail opening face
HOLE    = PANEL_GAP + HOLE_IN;           // hole centre: x = y = HOLE
Z_IN    = PANEL_T;                       // clip face on the panel
Z_OUT   = P2020 + TOP_T;                 // clip's outside face (on the bed when printed)
X_FREE  = FINGER_ROOT + FINGER_L;        // finger free end
LEG     = X_FREE + FINGER_END + TAIL;    // clip length along each rail
CLIP_H  = Z_OUT - Z_IN;

V_FACE  = p2020_v_face(PROFILE);
V_DEEP  = (V_FACE - p2020_slot_w(PROFILE)) / 2;   // depth of the 45° V
V_LO    = P2020 / 2 - V_FACE / 2;        // V's inner flank at the face (z)
V_HI    = P2020 / 2 + V_FACE / 2;        // V's outer flank at the face (z)

// The lean. A straight finger from the body face (y = C) would sit FIT_FACE - C short of
// its fitted place; the lean makes up the rest of FIT_BEND, at the bump centre.
L_BUMP  = FINGER_L - BUMP_L / 2;         // root to bump centre
TILT    = FIT_BEND - (FIT_FACE - C);     // printed bump centre this much nearer the rail
TILT_A  = atan(TILT / L_BUMP);           // printed finger's lean towards the rail, about its root
PROUD   = FINGER_L * tan(TILT_A) - C;    // printed finger's face past the rail face at its free end

// The finger as a cantilever. The bending puts its bump end at a slope, so the bump bears
// at its near end, both fitted (on the V's flank) and pushed fully back (on the rail face).
X_NEAR  = FINGER_L - BUMP_L;             // root to the bump's near end
T_NEAR  = TILT * X_NEAR / L_BUMP;        // printed lean there
B_FIT   = FIT_FACE - C + T_NEAR;         // fitted bend there
B_FULL  = B_FIT + BUMP_DEPTH;            // bend there, bump tip on the rail face
//   fitted: face C - T_NEAR*s + B_FIT*s^2*(3 - s)/2 off the rail face (s = x / X_NEAR); nearest at
FIT_S   = 1 - sqrt(1 - 2 * T_NEAR / (3 * B_FIT));
FIT_MIN = C - T_NEAR * FIT_S + B_FIT * FIT_S * FIT_S * (3 - FIT_S) / 2;
//   pushed fully back: past the bump's near end the finger runs on straight, so its free end
//   swings back further. Its back face, behind where a straight finger's is:
END_BACK = B_FULL * (1 + 3 * (FINGER_L - X_NEAR) / (2 * X_NEAR)) - TILT * FINGER_L / L_BUMP;

SCREW_L = std_len(PANEL_T + THREAD_MIN); // dome: under the head; csk: overall (head in the panel)
INSERT_EXTRA = SCREW_MAX - PANEL_T - m_insert_l(SCREW) + 0.5;   // hole past the insert
INSERT_DEPTH = m_insert_l(SCREW) + INSERT_EXTRA;
CONTACT_CLR  = 0.05;                     // clash checks only: faces meant to touch

// Bump section in (y, z), finger fitted, from inside the finger out to the tip. Its outer
// flank lies on the V's outer flank; its inner flank stands FLANK_GAP off the V's inner one.
BUMP_PTS = [[FIT_FACE + EPS, V_HI + FIT_FACE],
            [-BUMP_DEPTH,    V_HI - BUMP_DEPTH],
            [-BUMP_DEPTH,    V_LO + FLANK_GAP + BUMP_DEPTH],
            [FIT_FACE + EPS, V_LO + FLANK_GAP - FIT_FACE]];

assert(BUMP_DEPTH < V_DEEP, "Bump deeper than the V: it would hit the slot lips");
assert(BUMP_PTS[1][1] - BUMP_PTS[2][1] >= 2, "Bump tip under 2 mm wide");
assert(BUMP_PTS[3][1] > Z_IN + FINGER_LIFT + FINGER_LEAD, "Bump runs into the finger's lead-in");
assert(TILT >= 0, "FIT_BEND under FIT_FACE - C: the finger would lean away from the rail");
assert(FINGER_LEAD > PROUD, "Lead-in too small: the leaning finger's end would catch the rail's edge");
assert(FIT_MIN > 0, "Fitted finger rubs the rail face between its root and the bump");
assert(FINGER_SLOT >= END_BACK + gap("loose", CLIP_MATERIAL),
       "Finger slot too narrow: pushed fully back, the free end hits the back of it");
assert(LIP_W < (P2020 - V_FACE) / 2, "Lip reaches the rail's outside-face V");
assert(SCREW_L <= SCREW_MAX, "Screw longer than the insert hole takes");
assert(HOLE - BOSS_R - WALL > FINGER_ROOT, "Insert boss runs into the finger roots");

// ---- Geometry -----------------------------------------------------------------------
module mirror_xy() { children(); mirror([1, -1, 0]) children(); }

// Plan of the body, before the finger slots.
module outline_2d() {
    polygon([[C, C], [LEG, C], [LEG, END_W], [END_W, LEG], [C, LEG]]);
}

// Room the rail-A finger moves in: behind it, its free end, and in front of it (y < C).
module finger_zone_2d(front) {
    translate([FINGER_ROOT, front])
        square([X_FREE + FINGER_END - FINGER_ROOT, C + FINGER_T + FINGER_SLOT - front]);
}

// Rail-A finger, straight, `defl` back (+y) from where it sits fitted (face at FIT_FACE).
// A fitted finger is really bent; this is its bump end, which is what the clash checks need.
// root = true runs it into the corner block, so the leaning one joins solidly.
module finger(defl = 0, root = true) {
    x0 = root ? FINGER_ROOT - FINGER_T : FINGER_ROOT + EPS;
    translate([0, defl, 0]) {
        difference() {
            translate([x0, FIT_FACE, Z_IN + FINGER_LIFT])
                cube([X_FREE - x0, FINGER_T, CLIP_H - FINGER_LIFT]);
            // lead-in: the panel end goes into the frame first
            translate([x0 - EPS, FIT_FACE, Z_IN + FINGER_LIFT]) rotate([90, 0, 90])
                linear_extrude(X_FREE - x0 + 2 * EPS)
                    polygon([[-EPS, -EPS], [FINGER_LEAD, -EPS], [-EPS, FINGER_LEAD]]);
        }
        multmatrix([[0, 0, 1, X_FREE - BUMP_L], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
            linear_extrude(BUMP_L) polygon(BUMP_PTS);
    }
}

// Turn about the rail-A finger's root: its rail-side corner, on the body face.
module about_root(a) {
    translate([FINGER_ROOT, C]) rotate(a) translate([-FINGER_ROOT, -C]) children();
}

// Rail-A finger as printed: straight out of the body face, leaning TILT_A towards the rail.
module finger_printed(root = true) { about_root(-TILT_A) finger(C - FIT_FACE, root); }

module fingers(defl = 0, root = true) { mirror_xy() finger(defl, root); }
module fingers_printed(root = true) { mirror_xy() finger_printed(root); }

// Rail-A lip: on the rail's outside face, from the clip's corner face to the leg end.
module lip() {
    difference() {
        translate([C, -LIP_W, P2020]) cube([LEG - C, LIP_W + C + EPS, TOP_T]);
        translate([0, 0, P2020 - EPS]) linear_extrude(TOP_T + 2 * EPS) {
            finger_zone_2d(C - FINGER_FRONT);
            about_root(-TILT_A) finger_zone_2d(C - FINGER_FRONT);   // printed, it leans in
        }
        // coin slot: 45° chamfer along the lip's outer edge, rail side
        translate([C - EPS, -LIP_W, P2020]) rotate([90, 0, 90])
            linear_extrude(LEG - C + 2 * EPS)
                polygon([[-EPS, -EPS], [LIP_PRY, -EPS], [-EPS, LIP_PRY]]);
    }
}

module pocket_2d() {
    difference() {
        offset(delta = -WALL) difference() {
            outline_2d();
            mirror_xy() finger_zone_2d(C - 1);
        }
        translate([HOLE, HOLE]) circle(BOSS_R);
        square(FINGER_ROOT + WALL);                       // solid corner: the finger roots
        rotate(45) translate([0, -WALL / 2]) square([2 * LEG, WALL]);   // rib, corner to boss
    }
}

// Everything but the fingers: body, lips, pocket and insert hole.
module clip_body() {
    difference() {
        union() {
            translate([0, 0, Z_IN]) linear_extrude(CLIP_H) difference() {
                outline_2d();
                mirror_xy() finger_zone_2d(C - 1);
            }
            mirror_xy() lip();
        }
        translate([0, 0, Z_IN - EPS]) linear_extrude(Z_OUT - POCKET_TOP - Z_IN + EPS) pocket_2d();
        translate([HOLE, HOLE, Z_IN]) rotate([180, 0, 0]) insert_hole(SCREW, INSERT_EXTRA);
    }
}

module clip() { clip_body(); fingers_printed(); }   // as printed

// ---- Bought parts and the frame (assembly only) ------------------------------------
RAIL_LEN = 80;            // length of each rail shown

// Rail A: along +X from the corner, opening face at y = 0, slot centred at z = P2020 / 2.
module rail_a() {
    multmatrix([[0, 0, 1, 0], [0, 1, 0, 0], [-1, 0, 0, P2020 / 2], [0, 0, 0, 1]])
        profile_2020(PROFILE, RAIL_LEN);
}
module rails() {
    mirror_xy() rail_a();
    color("#c0c4c8") translate([-P2020, -P2020, 0]) cube([P2020, P2020, P2020]);  // the joint
}

module panel() {
    color("#cfe8ff", 0.4) difference() {
        translate([PANEL_GAP, PANEL_GAP, 0]) cube([RAIL_LEN - PANEL_GAP, RAIL_LEN - PANEL_GAP, PANEL_T]);
        translate([HOLE, HOLE, -EPS]) cylinder(d = m_clear(SCREW), h = PANEL_T + 2 * EPS);  // drilled
    }
}

// Screw from the panel's inside face, up into the insert.
module screw() {
    translate([HOLE, HOLE, 0]) rotate([180, 0, 0])
        if (SCREW_HEAD == "dome") dome_screw(SCREW, SCREW_L);
        else csk_screw(SCREW, SCREW_L);
}
