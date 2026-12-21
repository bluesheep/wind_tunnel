// PART:        splice_box_grommet   (print 2, one per cable)
// PURPOSE:     TPU seal round a 6 x 2 mm flat LED strip cable where it passes through an
//              end wall of splice_box_base. A U channel, a little too small for the cable
//              and a little too big for its slot; the lid's key presses on top. Grooves
//              on its sides take the slot's ribs. Geometry, assembly order and what holds
//              what: parts/splice_box/common.scad. Not part of the wind tunnel.
// MATERIAL:    TPU 95A — it has to squeeze round the cable and into the slot to seal.
// PRINTER:     Elegoo Centauri Carbon 2 0.4 nozzle - TPU Normal Z-hop (no retraction)
// FILAMENT:    Generic TPU @System - Copy (230 °C)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle - Copy (TPU)
// ORIENTATION: As fitted: floor on the bed, channel open at the top.
// SUPPORTS:    None
// INFILL:      100% (solid: it is a seal)
// HARDWARE:    None
// STATUS:      draft
// SOURCE:      Original.

MATERIAL = "TPU";   // [TPU]

include <splice_box/common.scad>

/* [Hidden] */
$fa = 1;
$fs = 0.4;

assert(MATERIAL == "TPU", "The grommet only seals in TPU");
assert_fits_bed([END_WALL, GROM_W + 2 * GROM_SIDE, GROM_WALL + FLAT_CABLE.y + GROM_SQ]);

foot_relief() grommet();
