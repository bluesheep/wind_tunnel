// lib/iso13857.scad — guard opening sizes vs safety distance.
// BS EN ISO 13857:2019 "Safety of machinery — Safety distances to prevent hazard zones being
// reached by upper and lower limbs", Table 4: reaching through regular openings, persons
// 14 years and over. Values copied from the table as reproduced in the Troax "Safety Guide"
// brochure (202005-1655-EN), checked 2026-12-02. Not valid for children under 14.
//
// e   = opening: diameter of a round hole, side of a square, width of a slot (mm)
// sr  = safety distance: from the opening to the nearest hazard (moving part), mm
// Irregular opening: work out the smallest round, square and slot it fits inside, and
// use the shortest of the three distances.

//            e_max  slot  square  round
ISO13857_T4 = [[  4,    2,     2,     2],   // fingertip
               [  6,   10,     5,     5],
               [  8,   20,    15,     5],   // finger to knuckle
               [ 10,   80,    25,    20],
               [ 12,  100,    80,    80],   // hand
               [ 20,  120,   120,   120],
               [ 30,  850,   120,   120],   // arm to shoulder. Slot: 200 if slot length <= 65
               [ 40,  850,   200,   120],
               [120,  850,   850,   850]];

// Minimum safety distance for an opening e of shape "slot", "square" or "round".
// slot_len: only for slots; a slot no longer than 65 mm stops the thumb (Table 4 note 1).
function iso13857_sr(e, shape, slot_len = undef) =
    let(col  = shape == "slot" ? 1 : shape == "square" ? 2 : shape == "round" ? 3 :
               assert(false, str("iso13857_sr: shape must be slot, square or round, got ", shape)) 0,
        rows = [for (r = ISO13857_T4) if (e <= r[0]) r])
    assert(e > 0, "iso13857_sr: opening must be > 0")
    assert(len(rows) > 0, str("Opening ", e, " mm is over 120 mm: ISO 13857 Table 4 does not cover it"))
    (shape == "slot" && e > 20 && e <= 30 && !is_undef(slot_len) && slot_len <= 65)
        ? 200 : rows[0][col];

// Stop the build if an opening is too big for the distance to the hazard behind it.
module assert_guard(e, shape, sr, what = "opening") {
    need = iso13857_sr(e, shape);
    assert(sr >= need,
           str(what, ": ", shape, " ", e, " mm needs ", need, " mm to the hazard (ISO 13857 Table 4), only ",
               sr, " mm available"));
}
