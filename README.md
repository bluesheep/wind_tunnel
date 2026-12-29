# Wind tunnel

A 1.6 m desktop wind tunnel, mostly 3D printed, that pushes about 10 m/s of air through a
200 × 200 mm test section. It has an airspeed display, a force balance for lift and drag, and smoke.

![The tunnel from the front, before the displays were added](site/photos/rig-whole.jpg)

**Want to build one? Start with the [build guide](https://bluesheep.github.io/wind-tunnel-guide/).**
It has the steps, the shopping list and the files to print. This repo is the source behind it.

## What's here

| Folder | What's in it |
|---|---|
| `parts/` | Printed parts drawn in OpenSCAD, one file each |
| `parts/fusion/` | 19 older parts drawn in Fusion 360, as STLs: the contraction, exhaust chamber, stands and mesh clamps |
| `assemblies/` | Parts fitted together with the bought items, to check nothing clashes |
| `lib/` | Shared shapes, measured fits, and models of the bought items |
| `calibration/` | A fit test to print first, to measure your own printer |
| `firmware/` | MicroPython for the airspeed display and the force balance |
| `docs/` | [Rig notes](docs/wind-tunnel.md), [print log](docs/print-log.md), [labels](docs/labels.md), fan data sheet |
| `site/` | Source of the build guide |

## OpenSCAD designs

| Design | Files | Status |
|---|---|---|
| Airspeed display case | `airspeed_case_*` | Printed, works |
| Force balance case | `balance_case_*` | Printed, works |
| Fan exhaust guard | `fan_grille_half` | Printed, works |
| LED light bracket | `light_mount_*` | Printed, works |
| Clear panel clip | `panel_clip` | Printed, works |
| Smoke rake | `smoke_rake_*` | Printed, works |
| Car mount for the balance | `car_mount_*` | Draft: only the collars are printed |
| Splice box for an outdoor LED strip (not part of the tunnel) | `splice_box_*` | Draft |

## Build the parts

You need [OpenSCAD](https://openscad.org) (a 2026 development snapshot; the 2021 release is too old),
`make` and Python 3.

```bash
make                         # every OpenSCAD part, into out/
make out/panel_clip.stl      # just one
make clash                   # check that nothing overlaps
```

The fits are measured on one printer, an Elegoo Centauri Carbon 2. Print `calibration/fit_test.scad`
and put your own numbers in `lib/printer.scad`. Only the PLA fits are measured: the PETG ones are
starting values.

## Safety

The fan can take a finger and runs on 230 V. Read the guide's
[safety notes](https://bluesheep.github.io/wind-tunnel-guide/start.html) before you build or run it.

## Licence

The designs, programs, words and pictures are [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/):
use them for anything, no credit needed. The exceptions are the fan's data sheet, which belongs to ruck
Ventilatoren, and the logos in the photos, which belong to their owners.

Rules for changing or adding parts are in [AGENTS.md](AGENTS.md).
