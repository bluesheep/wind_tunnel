# Print log

One row per print, newest first.
- **Commit**: `git rev-parse --short HEAD` when the STL was built.
- **Result**: `ok`, `fit-tight`, `fit-loose`, `warped`, `failed: <reason>`.
- **Change made**: what was edited because of this print (file + value), or `none`.

| Date | Part (variant) | Commit | Material | Profile | Result | Change made |
|---|---|---|---|---|---|---|
| 2026-11-30 | fit_test (PLA) | eef863e | PLA | 0.20mm Standard @Elegoo CC2 0.4 nozzle | ok | `lib/printer.scad` PLA: FIT_TABLE press 0.05→0.00 (extrapolated), tight 0.10→0.05, slide 0.20→0.10, loose 0.30→0.15, pip 0.40→0.30 (slide + 0.20); HOLE_SHRINK 0.15→0.06. Measured: peg Ø7.90; row B 3→2.94, 5→4.94, 8→7.95. Insert and csk good. Nut flush but falls out when inverted; trap uses `gap("tight")`, now 0.05 smaller per side, recheck next print. |
