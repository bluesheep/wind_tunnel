# Wind tunnel labels

Stick-on labels for the rig, printed on the Niimbot D110_M from `~/niimbot`
(roll sizes in its `rolls.py`). Drafted 2026-12-14.

Student-facing labels carry an **ID**: a number for each stage, in the order the air goes
through, and a letter for each thing that measures or shows the flow. The notes for students are
keyed by these IDs, so **never renumber or reuse an ID**. Add a new one at the end instead.

Quick-reference and safety labels say everything they need to, so they have no ID.

Generators (in `~/niimbot`, 12×40 landscape): ID labels `make_id_label.py ID "NAME|LINE 2"
--size 49` (one text size for the set), arrows `make_arrow_label.py "TEXT" --size 72` (drawn arrow:
the font has none), warnings `make_hazard_label.py`, plain text `make_rect_label.py`. Images are
`scratch/wt_*.png`. Arrows point right: the way the air goes, seen from the front.

## Stages (12×40 white)

All printed 2026-12-14.

| ID | Label | Where |
|---|---|---|
| 1 | FLOW STRAIGHTENER | Flow straightening section |
| 2 | MESH SCREEN | Mesh |
| 3 | CONTRACTION | Contraction section |
| 4 | TEST SECTION | Front panel of the inspection chamber |
| 5 | EXHAUST CHAMBER | White exhaust chamber |
| 6 | FAN | Fan body |
| – | AIR IN ➜ (drawn) | Inlet end |
| – | AIR OUT ➜ (drawn) | By the fan guard |
| – | AIRFLOW ➜ (drawn, ×3) | Along the side |

## Seeing and measuring (12×40 white)

All printed 2026-12-14.

| ID | Label | Where |
|---|---|---|
| A | SMOKE IN | Smoke barb |
| B | PITOT TUBE | End of the inspection chamber |
| C | AIRSPEED | Airspeed display |
| D | STRUT | Model strut |
| E | LIFT | Lift load cell |
| F | DRAG | Drag load cell |
| G | FORCE BALANCE | Balance case |

## Quick reference (no ID)

| Label | Roll | Where |
|---|---|---|
| POWER · RESET | 2-lane 6×22 | Balance case: plunger end, 4 mm reset hole (printed 2026-12-14) |
| microSD · USB: KEEP IN | 2-lane 6×22 | Balance case: card window, USB cable (printed 2026-12-14) |
| TOTAL / STATIC | Twin round, 1 frame each (printed 2026-12-14) | Matching pair: one dot by the tube, its twin by the barb it goes on |
| LIFT / DRAG | Twin round, 1 frame each (printed 2026-12-14) | Matching pair: one dot on the load-cell plug, its twin by its socket |
| FAN SPEED | 12×40 | Fan speed controller (printed 2026-12-14) |
| FAN OFF BEFORE REMOVING (×2) | 12×40 | Clear top and front panels |

The light mount's angle scale is not a label: its index holes are 5.6 mm apart, too close for
any roll. Mould the angles into the base if it is reprinted.

## Safety (no ID)

All printed 2026-12-14, with the two FAN OFF BEFORE REMOVING panel labels (quick reference).

| Label | Roll | Where |
|---|---|---|
| ⚠ DANGER / MOVING BLADES | 12×40, warning triangle (`make_hazard_label.py`) | Fan guard |
| NOTHING LOOSE INSIDE | 12×40 | Test section |
| KEEP INLET CLEAR | 12×40 | Inlet |
| 230 V | Yellow cable flag | Fan's mains cable |

## Totals

Every label in this file is printed (2026-12-14). Where each sticker goes, as a one-page A4
checklist: `docs/label-placement.html`, printed to `out/label-placement.pdf` with
`"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --no-pdf-header-footer --print-to-pdf="$PWD/out/label-placement.pdf" "file://$PWD/docs/label-placement.html"`.


24 on the 12×40 roll, 4 frames (8 dots) on the twin-round roll, 2 frames on the 2-lane roll,
1 yellow cable flag.

Each twin-round frame prints the same word in both dots, so each frame is one matching pair.
Text height on a dot: LIFT 4.6 mm, DRAG 3.6, TOTAL 3.5, STATIC 3.1: fine close up.
