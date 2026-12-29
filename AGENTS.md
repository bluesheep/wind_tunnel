# AGENTS.md — 3D-printed parts

Rules for any agent (or human) designing parts in this repo.
Goal: **every part can be regenerated exactly, and nothing is designed twice.**

**This repo is public** (since 2026-12-29). Read section 10 before committing or pushing.

---

## 1. Golden rules

1. **Parts are code.** Every part is an OpenSCAD file. STL/3MF files are build outputs in `out/` and are never edited or committed. The one exception is `parts/fusion/`: 19 older parts drawn in Fusion 360, kept as STLs until they are redrawn (see its README).
2. **No magic numbers.** Every dimension is a named parameter at the top of the part file, with units and a comment.
3. **Measured printer behaviour lives in one place: `lib/printer.scad`.** Clearances, hole shrink and elephant's-foot values are never typed into a part. If a fit is wrong, fix the table, not the part.
4. **Reuse before writing.** Read `lib/` before adding geometry. If you write the same helper twice, move it into `lib/` and use it from both places.
5. **Model in print orientation.** The file renders the part sitting on Z=0 exactly as it goes on the bed. Nobody rotates parts in the slicer.
6. **Variants are parameter sets, not copies.** Use `parts/<name>.json` (OpenSCAD customizer sets) and `make variant`. Never copy-paste a `.scad` to change a number.
7. **Every print gets a line in `docs/print-log.md`:** date, part, git commit, material, profile, result, what changed.
8. **Bought parts are modelled once, in `lib/vitamins/`,** from the maker's drawing (source URL in the file header). Cases are designed around these models, never around numbers retyped into a part.
9. **Multi-part designs share one geometry file** (`parts/<project>/common.scad`) and have an assembly in `assemblies/` that must pass `make clash`.
10. **Every bought part needs a straight path in.** Write the assembly order in `common.scad`. The clash check sweeps each group along its insertion path, as well as checking the final position. Nothing may overhang a part's footprint: no ledges, hooks or lips sticking into the cavity. Put them inside the wall thickness. Ports and connectors that pass through a wall get open-topped slots, not holes, unless the part can go in from outside.

---

## 2. Printer: Elegoo Centauri Carbon 2

Values taken from the installed ElegooSlicer profiles.

| Item | Value |
|---|---|
| Build volume | 256 × 256 × 256 mm (X × Y × Z) |
| No-print zone | X 246–256, Y 0–20 (purge/wipe corner) |
| Max footprint, with 5 mm margin | 236 × 246 mm, or 246 × 226 mm |
| Nozzle | 0.4 mm hardened steel (0.2 / 0.6 / 0.8 profiles exist) |
| Kinematics | Enclosed CoreXY |
| Slicer | ElegooSlicer (OrcaSlicer also installed) |
| Printer profile | `Elegoo Centauri Carbon 2 0.4 nozzle - Normal Z-hop` |

Process profiles (0.4 nozzle):

| Use | Profile |
|---|---|
| Default | `0.20mm Standard @Elegoo CC2 0.4 nozzle` |
| Load-bearing / functional | `0.20mm Strength @Elegoo CC2 0.4 nozzle` |
| Detail, small fits, text | `0.12mm Fine @Elegoo CC2 0.4 nozzle` |
| Fast drafts / fit checks | `0.24mm Draft @Elegoo CC2 0.4 nozzle` |

`assert_fits_bed([x, y, z])` in `lib/printer.scad` checks the footprint. Call it in every part.

---

## 3. Materials

| | PLA | PETG | TPU 95A |
|---|---|---|---|
| Filament profile | `Elegoo PLA @ECC2 - Copy` | `Elegoo RAPID PETG @ECC2 - Copy` | `Generic TPU @System - Copy` |
| Nozzle temp | 210 °C | 250 °C | 230 °C |
| Tuned values | flow 1.00 | flow 0.95, PA 0.062 | none |
| Max volumetric speed | 21 mm³/s | 18 mm³/s | profile default |
| Softens at | about 55 °C | about 75 °C | flexible already |
| Strengths | Stiff, accurate, sharp detail, easy | Tough, flexes before breaking, UV/water OK | Squeezes to seal and grip, takes impacts, water OK |
| Weaknesses | Brittle, creeps under constant load, sun/car heat | Strings, slightly less precise, sticks hard to smooth PEI | Slow, strings, no fit values (`gap()` refuses it) |
| Enclosure | Lid/door open (avoids heat creep) | Lid closed | not recorded |
| Density (for mass) | 1.24 g/cm³ | 1.26 g/cm³ | about 1.21 g/cm³ (typical) |

**Choose PLA unless** any of these is true. Then choose PETG:

1. Above 45 °C in use (sunlight, car, near a motor or heater)
2. Outdoors or wet
3. Snap-fits, clips or anything that must bend
4. Takes impacts or constant load (clamps, brackets holding weight)

**TPU 95A** only for parts that must squeeze or flex: seals, grommets, feet, bumpers.
Print it with printer profile `Elegoo Centauri Carbon 2 0.4 nozzle - TPU Normal Z-hop`
(no retraction) and process `0.20mm Standard @Elegoo CC2 0.4 nozzle - Copy (TPU)`. There
are no TPU fit values: model the shape it is squeezed to when fitted, and make the printed
part bigger by a named squeeze parameter (example: `grommet()` in `parts/splice_box/common.scad`).

Every part file declares `MATERIAL = "PLA";`, `"PETG"` or `"TPU"`. The lib refuses to render without it, because clearances depend on it.

PETG on smooth PEI: use the textured plate or glue stick as a release layer, or it can rip the plate surface.

---

## 4. FDM design rules (0.4 nozzle)

### Walls and features
- Wall thickness in multiples of 0.45 mm: 0.9, 1.35, 1.8, 2.25. Functional minimum 1.6 mm. Structural 2.4 mm+.
- Smallest pin or post: 2 mm diameter. Smallest slot or gap: 0.5 mm.
- Z features that matter (ledges, lips, pocket floors) in multiples of 0.2 mm.
- Embossed or engraved text: 0.6 mm minimum stroke, 0.4 mm depth/height, size ≥ 4 mm. Put it on top faces.

### Overhangs and bridges
- Overhangs up to 45° print without support. Design to that and avoid supports.
- Bridges: up to 10 mm clean in PLA, 5 mm in PETG.
- Holes whose axis is horizontal: use `hole_horiz()` (teardrop shape, prints without support).
- Counterbore printed above a hole (bottom-up): needs a 1-layer sacrificial bridge, or flip the part.

### Edges
- **Bottom edges: chamfer, never fillet.** A bottom fillet is an overhang. `rbox()` adds `FOOT_CHAMFER` (0.4 mm) automatically to cancel elephant's foot.
- Top and vertical edges: fillet or chamfer as wanted.

### Strength
- Layers are the weak direction. Orient so loads run along layers, not peeling them apart.
- Strength comes from perimeters, not infill. For load-bearing parts: 4–6 walls, 25–40% gyroid.
- Add 1–2 mm fillets at inside corners that carry load.

### Fasteners: design to what is in the drawer
On hand (source of truth: `STOCK_*` tables at the top of `lib/fit.scad`):

| Item | Sizes |
|---|---|
| Bolts, standard lengths | M3, M4, M5 |
| M3 head types | Socket cap (`"socket"`), countersunk (`"csk"`), domed button/pan (`"dome"`) |
| M4, M5 head types | Socket cap |
| Grub (set) screws | M3 (`STOCK_GRUBS`) |
| Heat-set inserts | M3 only |
| T-nuts (2020 profile) | M5 drop-in / hammer (`STOCK_TNUTS`) |

1. **Default joint: M3 bolt into an M3 heat-set insert** (`screw_hole()` + `insert_hole()`).
2. Use M4/M5 only where load needs it. There are no M4/M5 inserts: through-bolt with a nut (`nut_trap()`), or ask the user.
3. Lengths: pick with `std_len(need)`. It returns the shortest ISO length (6, 8, 10, 12, 16, 20, 25, 30, 35, 40). Size bosses and pockets so a stock length works. Never assume a 7 mm or 14 mm bolt.
4. List every fastener in the part header `HARDWARE:` line, for example `4x M3x10 csk, 4x M3 insert`.
5. `screw_hole()` and `insert_hole()` stop the build if a size or head type is not in stock. To use something new, add it to the `STOCK_*` table, and only when it has actually been bought.
6. Do not print threads below M6.
7. Clearance holes use ISO 273 medium-fit sizes plus hole-shrink compensation. Insert hole sizes assume ruthex-style M3 × 5.7 mm inserts: Ø4.0 hole, 6.7 mm deep. Check against the real inserts.

### Fits between parts
Use `gap(fit)` from `lib/printer.scad`. Never type a clearance.

| `fit` | Meaning |
|---|---|
| `"press"` | Pushed together hard, holds by friction |
| `"tight"` | Pushed by hand, no wobble |
| `"slide"` | Moves freely by hand, little play |
| `"loose"` | Drops in, visible play |
| `"pip"` | Print-in-place moving parts |

Printed-to-printed parts use `gap()`. Metal-in-plastic (screws, rods, bearings, dowels) uses `hole()` / `hole_d()`, which correct for printed holes coming out small.

### Parts larger than the bed
1. Split along a flat face, away from the highest stress.
2. Align halves with `dowel_hole()` (3 mm steel dowels or printed pins), at least 2 per joint, 20 mm+ apart.
3. Clamp with screws through flanges (`screw_hole()` + `insert_hole()`), or glue: CA for PLA, epoxy for PETG.
4. Each half is its own part file, sharing one parameter file for the joint so the halves always match.

---

## 5. Repo layout

```
README.md            front page: what this is and where to start
AGENTS.md            this file
CLAUDE.md            imports AGENTS.md for Claude Code
Makefile             build entry point
lib/
  all.scad           include this from every part
  printer.scad       machine + measured fits (single source of truth)
  fit.scad           holes, screws, nuts, inserts, pegs, dowels
  shapes.scad        rounded/chamfered boxes, 2D helpers, labels
  iso13857.scad      guard openings vs distance to moving parts (BS EN ISO 13857 Table 4)
  vitamins/          models of bought parts (boards, sensors, connectors)
parts/
  _template.scad     copy this to start a part
  <name>.scad        one printable part per file, in print orientation
  <name>.json        optional variants (customizer parameter sets)
  <project>/common.scad   shared geometry for a multi-part design (not built directly)
  fusion/            19 older parts drawn in Fusion 360: committed STLs, source and licence in its README.
                     The Fusion files themselves (*.f3z) are git-ignored
assemblies/
  <project>.scad     printed parts + vitamins; MODE view / section / clash. Never printed.
calibration/
  fit_test.scad      prints once per material to fill in printer.scad
scripts/
  stlinfo.py         bounding box, volume, mass of an STL
docs/
  print-log.md       every print, what happened, what changed
  wind-tunnel.md     the rig, parts already on it, open items, lessons (read first)
  labels.md          the stickers on the rig; label-placement.html says where each one goes
  datasheets/        makers' data sheets for bought parts (never published on the site)
firmware/            programs for the airspeed display and the force balance
site/                the web guide (site/README.md); `make site` builds it into out/site/
out/                 generated, git-ignored
```

---

## 6. Workflow for a new part

1. Read `lib/` (all five files are short). For a part on the wind tunnel, also read `docs/wind-tunnel.md`.
   For any other part, write "Not part of the wind tunnel" in its header and leave that file alone.
2. `cp parts/_template.scad parts/<name>.scad`. Names: lowercase, underscores, noun first (`fan_mount_80mm`, `tube_clamp_25mm`).
3. Fill the header: purpose, material and why, profile, orientation, supports, hardware, status.
4. Put every dimension in the `/* [Parameters] */` block with units.
5. Build: `make out/<name>.stl out/<name>.png`
6. Check, before calling it done:
   - OpenSCAD printed no `WARNING` or `ERROR`
   - Look at `out/<name>.png`. Part sits flat on Z=0, correct way up.
   - `make info` shows the expected size and a sane mass
   - No overhang over 45° unless the header says supports are needed
   - Parts that hold bought parts: `make clash` says `ok`, and `make out/<project>.png` looks right
7. Report to the user: file, material, profile, orientation, supports, hardware list, size, mass, then `open -a ElegooSlicer out/<name>.stl`.
8. After printing: add a line to `docs/print-log.md` and update `STATUS:` in the part header, plus the
   parts table in `docs/wind-tunnel.md` if it's on the rig. If a fit was off, change `lib/printer.scad` and say which calibration it came from.

---

## 7. Commands

```bash
make                       # build every part and calibration piece to out/*.stl
make out/foo.stl           # build one part
make out/foo.png           # render a preview image (agents: look at this)
make info                  # size, volume, mass for every STL in out/
make clash                 # every assembly: no overlap when assembled, or on the way in
make site                  # build the web guide into out/site/ (see site/README.md)
make variant PART=foo SET=long   # build parts/foo.scad with set "long" from parts/foo.json
make clean
open -a ElegooSlicer out/foo.stl
```

Override a parameter for a one-off check: `openscad -D 'length=120' -o /tmp/x.stl parts/foo.scad`. If it is worth keeping, make it a parameter set.

---

## 8. OpenSCAD notes

- Installed: OpenSCAD development snapshot 2026.10.11 (Homebrew cask `openscad@snapshot`). The Makefile pins `--backend=Manifold`: `fit_test` renders in about 1 second (the old CGAL backend took 3 minutes).
- The snapshot updates with `brew upgrade`. If an STL changes unexpectedly between builds, check `openscad --version` first.
- Avoid `minkowski()` on complex shapes even with Manifold; `hull()` and `offset()` are faster and predictable.
- Resolution: parts set `$fa = 1; $fs = 0.4;`. Do not set a global `$fn`. Use `$fn = 6` only for hex shapes.
- `include <../lib/all.scad>` (not `use`): the lib defines constants.
- Overlap cuts by 0.01 mm (`EPS`) so faces never coincide.
- Customizer sections: `/* [Parameters] */` for user-facing values, `/* [Hidden] */` for derived ones.

---

## 9. Do not

- Edit STL/3MF files, or commit any outside `parts/fusion/`
- Type a clearance, hole offset or tolerance number into a part
- Copy a part file to make a variant
- Import an external STL without recording its source and licence in the part header
- Add supports to fix a design problem that a chamfer, teardrop or reorientation would fix
- Change `lib/printer.scad` without a calibration print backing the new number

---

## 10. Public repo: what stays out

1. **No personal data** in files, file names, photos or commit messages: no names, email addresses, home
   folder paths (write `~/`), private links or order details. Strip photos of location data first.
2. **Commit with the GitHub noreply address.** It is set in this clone's git config. Set it again in a new clone.
3. **Never push history from before 2026-12-29.** It was rewritten to remove personal data, so older commit IDs
   don't exist here. The IDs in `docs/print-log.md` are the new ones.
4. **Git-ignored on purpose:** `site/PRICES.md`, `site/private_words.txt` and `parts/fusion/*.f3z`.
   Don't force-add them. They are not backed up by a push.
5. Ask the owner before pushing.
