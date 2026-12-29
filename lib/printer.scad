// lib/printer.scad — single source of truth for the machine and measured fits.
// Elegoo Centauri Carbon 2, 0.4 mm hardened-steel nozzle, ElegooSlicer.
//
// Change FIT_TABLE / HOLE_SHRINK / FOOT_CHAMFER ONLY after a calibration print
// (calibration/fit_test.scad), and log the change in docs/print-log.md.
//
// Every part must define MATERIAL = "PLA", "PETG" or "TPU" before rendering.

EPS = 0.01;                          // overlap for boolean cuts

// ---- Machine (from profile "Elegoo Centauri Carbon 2 0.4 nozzle") ----------
BED          = [256, 256, 256];      // X, Y, Z mm
BED_EXCLUDE  = [[246, 0], [256, 20]];// purge/wipe corner: [min XY, max XY]
BED_MARGIN   = 5;                    // keep-off margin each side
NOZZLE       = 0.4;
LINE_W       = 0.45;                 // typical extrusion width
LAYER_H      = 0.20;                 // "0.20mm Standard @Elegoo CC2 0.4 nozzle"

// ---- Fits -----------------------------------------------------------------
// Gap PER SIDE between two PRINTED parts, mm.
// PLA:  measured, fit_test 2026-11-30 (commit f83a41c, 0.20mm Standard). Peg printed Ø7.90.
//       tight/slide/loose = smallest hole label with that fit. press and pip were not
//       directly testable: press is below the smallest hole (0.05 was already tight),
//       pip = slide + 0.20.
// PETG: STARTING VALUES — replace with results from calibration/fit_test.scad.
//            fit       PLA    PETG
FIT_TABLE = [["press",  0.00,  0.10],   // PLA: extrapolated, not measured
             ["tight",  0.05,  0.15],
             ["slide",  0.10,  0.25],
             ["loose",  0.15,  0.35],
             ["pip",    0.30,  0.50]];   // print-in-place moving parts

// Vertical holes print undersize. Amount added to the DIAMETER of holes that
// take metal parts (screws, rods, bearings, dowels).
// PLA:  measured, fit_test 2026-11-30 row B: Ø3 -> 2.94, Ø5 -> 4.94, Ø8 -> 7.95 (mean 0.057).
// PETG: STARTING VALUE — measure with calibration/fit_test.scad row B.
HOLE_SHRINK = [["PLA", 0.06], ["PETG", 0.20]];

// Bottom-edge chamfer that cancels elephant's foot.
FOOT_CHAMFER = 0.4;

// ---- Material check -------------------------------------------------------
// TPU (95A) is for seals, grommets and bumpers. It has no fit values: gap() and hole_d()
// refuse it, so a TPU part is sized as a deliberate squeeze against its fitted shape.
assert(MATERIAL == "PLA" || MATERIAL == "PETG" || MATERIAL == "TPU",
       str("Set MATERIAL = \"PLA\", \"PETG\" or \"TPU\" in the part file (got ", MATERIAL, ")"));

// ---- Functions ------------------------------------------------------------
function _row(table, key) =
    let(i = search([key], table)[0])
    assert(i != [], str("Unknown key: ", key))
    table[i];

function _mat_col(material) =
    material == "PLA"  ? 1 :
    material == "PETG" ? 2 :
    assert(false, str("No fit values for ", material, " (lib/printer.scad FIT_TABLE)")) 0;

// Gap per side for a printed-to-printed fit. gap("slide") -> 0.10 for PLA
function gap(fit, material = MATERIAL) = _row(FIT_TABLE, fit)[_mat_col(material)];

// Diameter to model so a printed vertical hole comes out at nominal d.
function hole_d(d, material = MATERIAL) = d + _row(HOLE_SHRINK, material)[1];

// ---- Bed check ------------------------------------------------------------
function _fits2(s, r) = (s.x <= r.x && s.y <= r.y) || (s.y <= r.x && s.x <= r.y);

function fits_bed(size) =
    let(m = 2 * BED_MARGIN,
        a = [BED_EXCLUDE[0].x - m, BED.y - m],                    // left of purge corner
        b = [BED.x - m,             BED.y - BED_EXCLUDE[1].y - m]) // behind purge corner
    size.z <= BED.z && (_fits2(size, a) || _fits2(size, b));

// Call in every part with the part's bounding box [x, y, z].
module assert_fits_bed(size) {
    assert(fits_bed(size),
           str("Part ", size, " mm does not fit the Centauri Carbon 2 bed. Split it (AGENTS.md section 4)."));
}
