// parts/fan_grille/common.scad — exhaust guard for the ruck EM 250 fan's outlet spigot.
// Included by parts/fan_grille_half.scad and assemblies/fan_grille.scad.
//
// What it is: a flat square-mesh guard with a sleeve that slips over the outlet spigot
// (Ø248.9, 25 mm long) and is clamped on with a worm-drive hose clip ("Jubilee clip").
// Too big for the bed in one piece, so it is two identical halves, split across a diameter.
// The halves are NOT glued or screwed together: the gap between them is what lets the clip
// squeeze both halves onto the spigot.
//
// Standards (see the "Guard" section and the asserts at the bottom):
//   BS EN ISO 13857:2019 Table 4: every opening is small enough for its distance to the
//     fan's moving parts (lib/iso13857.scad). Square cells 9.5 mm: need >= 25 mm, have > 25
//     (8 mm mesh + blade measured > 17 mm inside the spigot end, 2026-12-04).
//     Joint gap 1.1-1.9 mm (a slot <= 4 mm): needs >= 2 mm.
//   BS EN ISO 14120 (fixed guards): it comes off only with a tool (screwdriver on the clip),
//     and the loosened clip stays on the guard, held between the ridges.
//
// World frame: Z is the fan axis, air leaves along +Z. z = 0 is the outlet spigot's end face.
// The guard's outer face (the one people can touch) is at z = GRID_H. The split is the plane
// y = 0: half A on +Y, half B on -Y. B is A turned 180° about Z (the same printed part).
// On the rig the split can sit at any angle; turn the pair so the clip screw is reachable.
//
// Assembly order. Every part goes on along a straight path; `make clash` sweeps each one.
//   1. Open the hose clip fully.
//   2. Hold half A against the spigot's end and slide it sideways (along -Y) onto the spigot
//      until its curved sleeve sits on it.
//   3. Slide half B on from the other side (along +Y). Its tongues go into A's notches and
//      A's tongues into B's.
//   4. Wrap the clip round both halves in the groove between the ridges and tighten.
//      The halves close in until they grip the spigot; the gap between them stays open.
//
// What holds each half:
//   towards the fan (-Z)   the solid rim behind the mesh lands on the spigot's end face
//   away from the fan (+Z) the clip's grip on the spigot only (friction). Same as any duct
//                          on a spigot. The clip itself cannot slide off the guard (ridges).
//   outwards (radial)      the clip band
//   inwards (radial)       the spigot
//   along the split (±X)   the spigot inside the half-sleeve
//   one half in or out of line with the other (±Z): the tongues in the notches
//   turning about the axis the clip's grip only. Turning does not open anything.

include <../../lib/all.scad>
include <../../lib/vitamins/ruck_em250.scad>
include <../../lib/vitamins/hose_clip.scad>

// Fits are sized for this material, whichever file includes this one.
GRILLE_MATERIAL = "PETG";

// ---- Guard ------------------------------------------------------------------------------
CELL      = 9.5;     // square opening side. ISO 13857: 8 < e <= 10 needs 25 mm to the hazard.
                     // 0.5 under the band limit, as printed openings vary.
RIB       = 1.8;     // mesh rib, 4 lines
GRID_H    = 8;       // mesh depth: a finger goes through this before it reaches the bore
RIM_W     = 4;       // solid ring behind the mesh that lands on the spigot's end face

// ---- Sleeve -----------------------------------------------------------------------------
SLEEVE_T  = 2.7;     // 6 lines
END_CLR   = 1.4;     // sleeve stops this short of the fan housing
LEAD_IN   = 0.8;     // chamfer inside the sleeve's open end

// ---- Clip groove ------------------------------------------------------------------------
CLIP_SLACK = 1.5;    // groove is this much wider than the band, each side (room for the housing)
RIDGE_H    = 1.0;    // ridge height either side of the groove
RIDGE_TOP  = 1.0;    // flat on top of each ridge; flanks are 45°

// ---- Joint between the halves -----------------------------------------------------------
JOINT_GAP  = 2.0;    // gap between the flat faces when both halves sit centred
TONGUE     = 6;      // tongue reach beyond the face, and its height at the face (45° side)
TONGUE_SEG = [[2, 4], [7, 9]];   // tongue / notch spans, in mesh pitches from the axis
TONGUE_CLR = gap("slide");       // tongue clearance in its notch, all round

// ---- Derived ----------------------------------------------------------------------------
PITCH    = CELL + RIB;
R_IN     = EM250_SPIGOT_D / 2 + gap("slide");   // sleeve bore
R_OUT    = R_IN + SLEEVE_T;
R_MAX    = R_OUT + RIDGE_H;
R_MESH   = R_IN - RIM_W;                        // mesh edge, inside the rim
ENGAGE   = EM250_SPIGOT_L - END_CLR;            // sleeve length over the spigot
GROOVE_W = HOSE_CLIP_W + 2 * CLIP_SLACK;
CLIP_Z   = -ENGAGE / 2;                         // band centre
RIDGE_B  = RIDGE_TOP + 2 * RIDGE_H;             // ridge width at its base
Y0       = JOINT_GAP / 2;                       // half A's flat face
H        = GRID_H + ENGAGE;                     // overall height
SR       = GRID_H + EM250_REACH_MIN;            // outer face -> nearest moving part, at least

// The clip pulls each half in until it touches the spigot, so the real gap depends on the
// spigot's actual diameter (±EM250_SPIGOT_TOL).
GAP_MIN  = JOINT_GAP - (2 * R_IN - (EM250_SPIGOT_D - EM250_SPIGOT_TOL));
GAP_MAX  = JOINT_GAP - max(0, 2 * R_IN - (EM250_SPIGOT_D + EM250_SPIGOT_TOL));

// ---- Checks -----------------------------------------------------------------------------
assert_guard(CELL, "square", SR, "mesh cell");
assert_guard(GAP_MAX, "slot", SR, "joint gap");
assert(GAP_MIN >= 0.5, str("Halves would close up before gripping the spigot: min gap ", GAP_MIN));
assert(TONGUE - GAP_MAX >= 3, "Tongues too short for the widest joint gap");
assert(TONGUE <= GRID_H, "Tongue taller than the mesh");
assert(TONGUE_SEG[len(TONGUE_SEG) - 1][1] * PITCH < sqrt(R_MESH * R_MESH - PITCH * PITCH),
       "Outer tongue runs into the rim");
assert(GROOVE_W + 2 * RIDGE_B <= ENGAGE, "Clip groove and ridges longer than the sleeve");
assert(HOSE_CLIP_HOUSING.y <= GROOVE_W, "Clip screw housing wider than the groove");

// ---- Geometry (half A, world frame) -------------------------------------------------------
BIG = 2 * R_MAX + 20;

// Mesh ribs as a 2D outline, reaching into the rim. Rows start at A's flat face.
module mesh_2d() {
    n = ceil(R_MAX / PITCH) + 1;
    intersection() {
        circle(r = R_MESH + RIM_W / 2);
        union() {
            for (j = [-n : n]) translate([j * PITCH - RIB / 2, -BIG / 2]) square([RIB, BIG]);
            for (k = [0 : n])  translate([-BIG / 2, Y0 + k * PITCH]) square([BIG, RIB]);
        }
    }
}

// Rim, sleeve and clip ridges as one solid of revolution (r, z), so no surfaces coincide.
// Includes the elephant's-foot chamfer on the outer face's edge and the sleeve's lead-in.
module rim_sleeve() {
    function ridge(zc) = [[R_OUT, zc - RIDGE_B / 2], [R_MAX, zc - RIDGE_TOP / 2],
                          [R_MAX, zc + RIDGE_TOP / 2], [R_OUT, zc + RIDGE_B / 2]];
    dz = (GROOVE_W + RIDGE_B) / 2;
    rotate_extrude() polygon(concat(
        [[R_IN + LEAD_IN, -ENGAGE], [R_OUT, -ENGAGE]],
        ridge(CLIP_Z - dz), ridge(CLIP_Z + dz),
        [[R_OUT, GRID_H - FOOT_CHAMFER], [R_OUT - FOOT_CHAMFER, GRID_H],
         [R_MESH, GRID_H], [R_MESH, 0], [R_IN, 0], [R_IN, -ENGAGE + LEAD_IN]]));
}

// Profile (y, z) of A's tongue: 45° on the outer-face side, so it prints without support.
module _tongue_yz() {
    polygon([[Y0 + RIB, 0], [Y0 + RIB, TONGUE], [Y0, TONGUE], [Y0 - TONGUE, 0]]);
}

// Profile (y, z) of A's notch: B's tongue with the halves pushed right together, plus clearance.
module _notch_yz() {
    t = TONGUE + TONGUE_CLR * sqrt(2) + 1;
    polygon([[Y0 - 1, -1], [Y0 - 1, t], [Y0 + t, -1]]);
}

// Extrude a (y, z) profile along X from x0 to x1.
module _along_x(x0, x1) {
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();
}

module grille_half() {
    difference() {
        union() {
            intersection() {
                union() {
                    linear_extrude(GRID_H) mesh_2d();
                    rim_sleeve();
                    // fill the first row of cells behind each tongue and notch
                    for (sg = TONGUE_SEG, s = [-1, 1])
                        translate([s > 0 ? sg[0] * PITCH : -sg[1] * PITCH, Y0, 0])
                            cube([(sg[1] - sg[0]) * PITCH, PITCH, GRID_H]);
                }
                translate([-BIG / 2, Y0, -BIG / 2]) cube(BIG);
            }
            for (sg = TONGUE_SEG)   // tongues on -X
                _along_x(-sg[1] * PITCH + TONGUE_CLR, -sg[0] * PITCH - TONGUE_CLR) _tongue_yz();
        }
        for (sg = TONGUE_SEG)       // notches on +X take B's tongues
            _along_x(sg[0] * PITCH, sg[1] * PITCH) _notch_yz();
    }
}

// The clip, tightened, as modelled: band on the sleeve, screw housing on +X.
module grille_clip() {
    translate([0, 0, CLIP_Z]) hose_clip(2 * R_OUT);
}
