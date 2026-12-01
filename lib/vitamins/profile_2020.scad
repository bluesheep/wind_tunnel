// VITAMIN:  2020 aluminium profile (V-slot or B-type slot 6) plus a drop-in T-nut.
// SOURCES:  B-type: Motedis "Profile 20x20 B type slot 6"
//             https://www.motedis.es/en/Profile-20x20-B-type-slot-6
//             Gives: 20 x 20, groove width 6 mm, groove depth 5.5 mm.
//           V-slot: OpenBuilds V-Slot 20x20 linear rail
//             https://openbuildspartstore.com/v-slot-20x20-linear-rail/
//           Lip thickness, channel width, depth (V-slot), corner radius and bore are
//           typical values, NOT read off a drawing. Measure your profile and fix them here.
// T-NUT:    generic M5 drop-in (roll-in / hammer) nut. Typical body size, NOT from a
//           drawing. Measure yours.
//
// Origin: centre of the front face, front face at y = 0 facing +Y, profile running
// along +Z from z = 0. The profile body is y = -20 .. 0.

P2020 = 20;   // outer size

//               type     slot_w  slot_d  lip_t  chan_w  v_face  corner_r  bore
P2020_TABLE = [["vslot",  6.2,    6.0,    1.8,   11.0,   9.2,    1.5,      4.2],
               ["btype",  6.0,    5.5,    1.8,   11.0,   6.0,    1.5,      4.2]];
//  slot_w  narrowest opening      slot_d  face to channel floor
//  lip_t   lip thickness          chan_w  channel width behind the lips
//  v_face  opening width at the face (V chamfer; = slot_w for no V)

function p2020_slot_w(t) = _row(P2020_TABLE, t)[1];
function p2020_slot_d(t) = _row(P2020_TABLE, t)[2];
function p2020_lip_t(t)  = _row(P2020_TABLE, t)[3];
function p2020_chan_w(t) = _row(P2020_TABLE, t)[4];
function p2020_v_face(t) = _row(P2020_TABLE, t)[5];
function p2020_r(t)      = _row(P2020_TABLE, t)[6];
function p2020_bore(t)   = _row(P2020_TABLE, t)[7];

//            size  length  width  height   (length along the slot, height behind the lip)
TNUT_TABLE = [["M5", 10.0,  10.0,  4.0]];
function tnut_l(s) = _row(TNUT_TABLE, s)[1];
function tnut_w(s) = _row(TNUT_TABLE, s)[2];
function tnut_h(s) = _row(TNUT_TABLE, s)[3];

// How far a bolt tip may reach below the profile face: at least 3/4 through the
// T-nut, and 0.3 mm short of the channel floor.
function tnut_reach_min(t, s) = p2020_lip_t(t) + 0.75 * tnut_h(s);
function tnut_reach_max(t)    = p2020_slot_d(t) - 0.3;

module profile_2020_2d(t) {
    w = p2020_slot_w(t);
    v = p2020_v_face(t);
    l = p2020_lip_t(t);
    difference() {
        translate([0, -P2020 / 2]) rrect2d([P2020, P2020], p2020_r(t), center = true);
        translate([0, -P2020 / 2]) circle(d = p2020_bore(t));
        for (a = [0, 90, 180, 270])
            translate([0, -P2020 / 2]) rotate(a) translate([0, P2020 / 2]) {
                // opening, with the V chamfer at the face
                polygon([[-v / 2, EPS], [v / 2, EPS], [w / 2, -(v - w) / 2],
                         [w / 2, -l - EPS], [-w / 2, -l - EPS], [-w / 2, -(v - w) / 2]]);
                p2020_channel_2d(t);
            }
    }
}

// Channel behind the lips: chan_w wide at the lips, tapering to slot_w at the floor,
// so the corner webs reach the core (as on the real extrusion). Face at y = 0.
module p2020_channel_2d(t) {
    c = p2020_chan_w(t);
    w = p2020_slot_w(t);
    l = p2020_lip_t(t);
    d = p2020_slot_d(t);
    polygon([[-c / 2, -l + EPS], [c / 2, -l + EPS], [w / 2, -d], [-w / 2, -d]]);
}

module profile_2020(t, len) {
    color("#c0c4c8") linear_extrude(len) profile_2020_2d(t);
}

// T-nut in the front slot, thread axis along Y through (0, *, 0), sitting behind the lips.
// Shaped to the channel, like a real drop-in nut.
module tnut(t, size) {
    color("#888") intersection() {
        translate([-tnut_w(size) / 2, -p2020_lip_t(t) - tnut_h(size), -tnut_l(size) / 2])
            cube([tnut_w(size), tnut_h(size), tnut_l(size)]);
        translate([0, 0, -tnut_l(size)]) linear_extrude(2 * tnut_l(size)) offset(delta = -EPS) p2020_channel_2d(t);
    }
}
