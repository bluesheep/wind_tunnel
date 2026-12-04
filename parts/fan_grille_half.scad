// PART:        fan_grille_half
// PURPOSE:     Half of the exhaust guard on the ruck EM 250 fan's outlet spigot. Print TWO.
//              The two halves slide onto the spigot from opposite sides and a hose clip
//              ("Jubilee clip") holds both on. Geometry, assembly order and what holds it:
//              parts/fan_grille/common.scad. Openings sized to BS EN ISO 13857:2019 Table 4.
// MATERIAL:    PETG — the fan's air can reach 50 °C (data sheet), and a guard must take knocks
//              without cracking open (AGENTS.md section 3, rules 1 and 4)
// PROFILE:     0.20mm Strength @Elegoo CC2 0.4 nozzle
// ORIENTATION: Outer (mesh) face on the bed, sleeve up. Turned 45° so it fits the bed corner
//              to corner: leave the rotation as it is in the slicer.
// SUPPORTS:    None. Tongues have a 45° underside; notches are open at the top.
// INFILL:      6 walls, 25% gyroid (makes the 2.7 mm sleeve and 1.8 mm ribs solid)
// HARDWARE:    1x worm-drive hose clip that closes to Ø255 mm (a 250 mm duct clip), band up
//              to 14 mm wide — for the pair of halves
// STATUS:      printed-ok (2026-12-04, see docs/print-log.md)
// SOURCE:      Original.

MATERIAL = "PETG";   // [PLA, PETG]

include <fan_grille/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;
PRINT_ROT = 45;      // deg about Z: the half's flat edge runs corner to corner

assert(MATERIAL == GRILLE_MATERIAL, "Change GRILLE_MATERIAL in fan_grille/common.scad, not MATERIAL here");

// Footprint once flipped and turned: arc plus the tongue tips.
function _turn(p) = [p.x * cos(PRINT_ROT) + p.y * sin(PRINT_ROT),
                     p.x * sin(PRINT_ROT) - p.y * cos(PRINT_ROT)];
_outline = concat([for (a = [0 : 2 : 180]) _turn(R_MAX * [cos(a), sin(a)])],
                  [for (sg = TONGUE_SEG, x = [-sg[1], -sg[0]]) _turn([x * PITCH, Y0 - TONGUE])]);
_xs = [for (p = _outline) p.x];
_ys = [for (p = _outline) p.y];
assert_fits_bed([max(_xs) - min(_xs), max(_ys) - min(_ys), H]);

rotate([0, 0, PRINT_ROT]) translate([0, 0, GRID_H]) rotate([180, 0, 0]) grille_half();
