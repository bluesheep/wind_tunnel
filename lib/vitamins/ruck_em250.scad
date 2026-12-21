// lib/vitamins/ruck_em250.scad — ruck ETAMASTER EM 250 E2M 01 (art. 127317) mixed-flow tube fan.
// The wind tunnel's fan.
// Source: ruck data sheet 127317, dimension drawing "127317 03", Stand 23.10.25:
//   https://cdn2.lueftungsmarkt.de/artikel/pdf/systemair/vents/127317/127317_de_datenblatt.pdf
//   English sheet: https://www.justfans.co.uk/250-e2m-etamaster-250-p-1187.html
//   Copy kept here: docs/datasheets/ruck_em250_e2m01_127317.pdf (2025-05-08, from
//   https://www.ventila.cz/user/related_files/em_250_e2m_01_katalog-1.pdf)
// Housing PP-GF30 (plastic). Air 50 °C max in continuous use (data sheet).
//
// Origin: centre of the OUTLET spigot's end face. Axis along Z, air leaves along +Z, so the
// fan is below (z < 0). Only the spigots are used for fits; the housing and foot are drawn
// roughly, for pictures.
//
// Not on the drawing:
//   - spigot wall thickness (EM250_SPIGOT_WALL is a guess, NOT measured)
//   - where the impeller sits. Measured 2026-12-04 from the outlet end face to the nearest
//     blade: more than 17 mm (exact value not recorded). EM250_REACH_MIN holds that proven
//     lower bound. If a design needs more (a taller guard with bigger cells), measure the
//     exact distance and put it here.

EM250_SPIGOT_D    = 248.9;   // ±0.40, both spigots
EM250_SPIGOT_TOL  = 0.40;    // ± on the diameter
EM250_SPIGOT_L    = 25;      // plain spigot beyond the housing, each end
EM250_SPIGOT_WALL = 2.5;     // GUESS, not on the drawing
EM250_BODY_L      = 215;     // ±1, housing between the spigots
EM250_BODY_D      = 263.4;   // housing end rings
EM250_HEIGHT      = 299.3;   // ±1, foot underside to housing top
EM250_FOOT        = [125, 80];  // foot hole pattern, 4x Ø5: across, along the axis
EM250_REACH_MIN   = 17;      // outlet end face -> nearest moving part, at least. Measured > 17, 2026-12-04

module em250_spigot() {
    difference() {
        cylinder(d = EM250_SPIGOT_D, h = EM250_SPIGOT_L);
        translate([0, 0, -1]) cylinder(d = EM250_SPIGOT_D - 2 * EM250_SPIGOT_WALL, h = EM250_SPIGOT_L + 2);
    }
}

// Where moving parts may be: everything inside the bore deeper than EM250_REACH_MIN.
module em250_hazard() {
    l = EM250_BODY_L + 2 * EM250_SPIGOT_L - 2 * EM250_REACH_MIN;
    translate([0, 0, -EM250_REACH_MIN - l])
        cylinder(d = EM250_SPIGOT_D - 2 * EM250_SPIGOT_WALL, h = l);
}

module em250() {
    color("#3a3d40") {
        translate([0, 0, -EM250_SPIGOT_L]) em250_spigot();
        translate([0, 0, -EM250_SPIGOT_L - EM250_BODY_L]) difference() {
            cylinder(d = EM250_BODY_D, h = EM250_BODY_L);
            translate([0, 0, -1]) cylinder(d = EM250_SPIGOT_D - 2 * EM250_SPIGOT_WALL, h = EM250_BODY_L + 2);
        }
        translate([0, 0, -2 * EM250_SPIGOT_L - EM250_BODY_L]) em250_spigot();
        // foot, roughly
        translate([-EM250_FOOT.x / 2 - 10, -EM250_HEIGHT + EM250_BODY_D / 2,
                   -EM250_SPIGOT_L - EM250_BODY_L / 2 - EM250_FOOT.y / 2 - 10])
            cube([EM250_FOOT.x + 20, EM250_HEIGHT - EM250_BODY_D + 2, EM250_FOOT.y + 20]);
    }
    // guide vanes / impeller zone, for section views
    color("#f2c200", 0.35) em250_hazard();
}
