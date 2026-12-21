// PART:        panel_clip
// PURPOSE:     Corner clip for the inspection chamber's clear panels (front and roof). Bolts to
//              the panel through its existing corner hole; panel + 4 clips push into the 2020
//              frame, inside face flush with the rails, and pull out to change the model.
//              Replaces the "Snap In Corner" brackets. Geometry: parts/panel_clip/common.scad.
// MATERIAL:    PETG — the fingers bend every time the panel goes in or out (AGENTS.md 3)
// PROFILE:     0.20mm Standard @Elegoo CC2 0.4 nozzle
// ORIENTATION: As modelled: outside face (top and lips) on the bed, pocket and insert hole up.
// SUPPORTS:    None (bump flanks and finger lead-ins are 45°)
// INFILL:      4 walls, 25% gyroid
// HARDWARE:    per clip: 1x M3x8 button head (or the M3x10 already in the panel), 1x M3 insert.
//              4 clips per panel.
// STATUS:      v2 printed-ok (4 of 8, one panel, 2026-12-19): fingers printed leaning towards
//              the rails. v1 (straight fingers, 1 test clip 2026-12-16) was bendy.
// SOURCE:      Original

MATERIAL = "PETG";   // [PETG]

include <panel_clip/common.scad>

$fa = 1;
$fs = 0.4;

assert(MATERIAL == CLIP_MATERIAL, "Fits are sized for CLIP_MATERIAL");
assert_fits_bed([LEG + LIP_W, LEG + LIP_W, CLIP_H]);

foot_relief() translate([0, 0, Z_OUT]) rotate([180, 0, 0]) clip();
