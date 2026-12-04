# Print log

One row per print, newest first.
- **Commit**: `git rev-parse --short HEAD` when the STL was built.
- **Result**: `ok`, `fit-tight`, `fit-loose`, `warped`, `failed: <reason>`.
- **Change made**: what was edited because of this print (file + value), or `none`.

| Date | Part (variant) | Commit | Material | Profile | Result | Change made |
|---|---|---|---|---|---|---|
| 2026-12-04 | fan_grille_half (x2) | 1a671da + uncommitted fan_grille files | PETG | 0.20mm Strength @Elegoo CC2 0.4 nozzle, per-object 6 walls / 25% gyroid | ok | none. Both halves fit the EM 250's outlet spigot and the hose clip holds the pair on. PETG `gap("slide")` 0.25 (uncalibrated starting value) worked for the sleeve and tongues. Still not measured: spigot end to nearest blade (`EM250_REACH_MIN`). |
| 2026-12-02 | balance_case_cover | 1a671da | PLA | 0.20mm Standard @Elegoo CC2 0.4 nozzle, per-object 3 walls / 15% | ok | none. Lifts on from below past the load-cell plugs; 4x M3x8 csk into the body's inserts. |
| 2026-12-02 | balance_case_body | 1a671da | PLA | 0.20mm Standard @Elegoo CC2 0.4 nozzle, per-object 4 walls / 20% gyroid | ok | none. Core2 (pocket `gap("loose")` 0.15), PaHub and 2x Weight-I2C (channels 0.15) fit; USB-C and power hole line up with the scaled port positions. 2x M5x10 + M5 drop-in T-nuts under the front bottom rail. Re-tighten about 2026-12-09 (PLA creep). |
| 2026-12-01 | airspeed_case_mount | c3d5b21 | PLA | 0.20mm Standard @Elegoo CC2 0.4 nozzle, per-object 4 walls / 20% gyroid | ok | none. Case slides in under the lips (`gap("slide")` 0.10) and stays put. V-slot key fits the upright's groove; 1x M5x10 + M5 drop-in T-nut holds it. Re-tighten the bolt about 2026-12-08 (PLA creep). |
| 2026-12-01 | airspeed_case_lid | c3d5b21 | PLA | 0.20mm Standard @Elegoo CC2 0.4 nozzle | ok | none. Printed on the same plate as the mount. |
| 2026-12-01 | airspeed_case_base | c3d5b21 | PLA | 0.20mm Standard @Elegoo CC2 0.4 nozzle | ok | none. Printed on the same plate as the mount. |
| 2026-11-30 | fit_test (PLA) | eef863e | PLA | 0.20mm Standard @Elegoo CC2 0.4 nozzle | ok | `lib/printer.scad` PLA: FIT_TABLE press 0.05→0.00 (extrapolated), tight 0.10→0.05, slide 0.20→0.10, loose 0.30→0.15, pip 0.40→0.30 (slide + 0.20); HOLE_SHRINK 0.15→0.06. Measured: peg Ø7.90; row B 3→2.94, 5→4.94, 8→7.95. Insert and csk good. Nut flush but falls out when inverted; trap uses `gap("tight")`, now 0.05 smaller per side, recheck next print. |
