# Wind tunnel: rig notes

Read this before designing a part that mounts on the tunnel or works next to one that does.
Update it when a part is finished or something about the rig is learned.

## The rig

- **Layout, seen from the front:** inspection chamber (with a window) on the left, white
  exhaust chamber on the right.
- **Test section:** 200 × 200 mm. About 10 m/s at full fan speed (2026-12-02), so the fan
  moves about 1,440 m³/h: on the steep part of its curve, where any extra resistance costs
  airspeed quickly.
- **Inspection chamber:** 500 long × 200 wide × 200 tall (user's figures, 2026-12-02), framed
  by 4 × 500 mm and 8 × 200 mm 2020. The 500 mm rails run the full length, so the frame is 500 mm
  long outside and each window opening is 460 × 200. Panels fill the openings: bottom and back
  3 mm MDF, top and front 3 mm clear acrylic, 200 × 460 mm (user's order, 2026-12-21; replaces
  "polycarbonate, 200 × 500"). The inlet box has 3 of the same MDF and 1 acrylic, 310 × 500 mm,
  the acrylic held by the same clips. Both clear panels
  come out: each is held by a bolted-on bracket at every corner (the "Snap In Corner"
  brackets, designed outside this repo; `panel_clip` is the replacement). Nothing above the
  tunnel. The window corners are clear: no brackets or fixings on the rail faces facing the
  opening (user's photo, 2026-12-14). Each clear panel has an M3 bolt hole at every corner,
  on the 45° line, 19.8 mm in from both edges (worked out from the printed Snap In Corner
  brackets and a photo, 2026-12-14).
- **Air path, upstream to downstream** (user, 2026-12-14): flow straightener (4 mm Correx,
  500 × 500 sheets cut into strips about 40 mm wide and stacked, its back in line with the end of the inlet box's corner
  brackets; user, 2026-12-21), one mesh screen (#20, SS316L woven,
  1.02 mm holes, 0.25 mm wire; a #30 sheet was bought but not used) between two
  printed clamp rings (a cartridge that slides in and out, about 190 mm behind the front of the inlet box, from a
  photo), with printed ramps in front and behind so it makes no step: glued on, both on all three
  MDF sides; the clear side has one of the two so far, the other still to add (user, 2026-12-21),
  a barb where smoke goes in for flow visualisation, contraction, inspection chamber (test
  section), white exhaust chamber, fan, exhaust guard. Not recorded: whether the exhaust
  chamber tapers to the fan.
- **Contraction:** 500 × 500 inlet to the 200 × 200 test section (user, 2026-12-19): 2.5:1 in
  height and width, 6.25:1 by area, so inlet air moves at 1/6.25 of the test speed.
- **Smoke generator** (user's photo, 2026-12-19): handheld, a vape-style cartridge with a small
  3 V air pump (JQB1523210) pushing air through it. Flow not measured: no published spec,
  similar pumps give 0.6-0.8 L/min. To measure it, time it filling a 500 mL bottle held upside
  down in water (38 s = 0.8 L/min). Run the coil in bursts of about 10 s and never dry; plain
  PG/VG only; vent the exhaust outdoors. The cell's wrap looked torn at the wire end in the
  photo: re-wrap it before closing the case.
- **Model and balance:** the model stands on a strut up through the floor: a 200 mm steel rule,
  edge-on to the wind, "appears to be 16 x 0.5", its hanging-hole end at the bottom (user, 2026-12-28).
  Not recorded: where the floor slot is, and how long the rule stands free above its lower clamp. The two load
  cells (read by the balance case's Weight-I2C units) measure lift and drag. Which plug is
  which isn't recorded. The lift cell was calibrated again after August 2026 (user, 2026-12-21), but the new
  numbers are only on the Core2: `firmware/balance/lift_drag.py` still has the old ones.
- **Pitot tube:** at the end of the inspection chamber (user, 2026-12-14). A standard metal
  model-aircraft tube, sold as "Broco Pitot Tube, Airspeed Sensor, Metal" (user, 2026-12-21; length
  not recorded). It sits in the post built into the exhaust chamber: 4.1 mm hole, 32 mm below the
  roof line, on the centre line. The hoses leave through two holes in the chamber roof (photo),
  drilled by hand (user, 2026-12-21, "I think"), so they are not in the STL. `parts/fusion/pitot_holder.stl` is the same post on its own, with a 4.0 mm hole.
- **Fan speed:** a Heschen SZW26-20/0-3.2 rotary cam switch, 0-1-2-3 (user, 2026-12-21). The fan's
  motor has a live terminal per speed (1, 2, 3) and N; max 0.81 A, 6 A fuse (wiring
  diagram on page 8 of `docs/datasheets/ruck_em250_e2m01_127317.pdf`, which also lists ruck's own switch, MTS 10). The two yellow rings are part of the fan. The ~10 m/s above is at full speed. Speed 1 gives
  about 6 m/s (user's estimate, 2026-12-19, not measured); speed 2 isn't measured.
- **Frame:** 2020 aluminium profile. Ordered (user, 2026-12-21): 16 × 500 mm (4 spare), 4 × 350,
  8 × 200, all plain ends, not tapped; 16 standard and 16 heavy-duty outside butt connectors
  (two at each of the 16 corners of the two frames); 50 M3 drop-in nuts; 2 × 1 m slot covers. The airspeed mount is built for V-slot
  (`PROFILE = "vslot"`) and its key fits the groove, so treat the frame as V-slot.
  The slot sizes in `lib/vitamins/profile_2020.scad` are typical values, not measured.
- **Joints** (user, 2026-12-21): foam tape between the big sections. Contraction to inlet box: 28 × M5 into
  T-nuts. Contraction and exhaust chamber to test section: side bolts only; the four corner holes at each end,
  in line with the rails' centre bores, are empty. The contraction is PETG, wide flange down.
- **MDF panels** (user, 2026-12-21): printed corner brackets (`parts/fusion/corner_bracket.stl`) with M3 screws and
  M3 drop-in nuts, two per bracket. The face marked M3 has a pocket for an M3 nut behind it and goes against the
  panel: 17 mm + 3 mm MDF = flush with the 20 mm rail; matt black spray paint on the inside.
- **Fixing to the frame:** M5 drop-in T-nuts plus M5 socket caps (`STOCK_TNUTS`, `STOCK_SCREWS`).
  A bolt must reach 3/4 through the T-nut but stop 0.3 mm above the channel floor:
  `tnut_reach_min()` / `tnut_reach_max()`.
- **Taken:** the upright between the inspection chamber and the exhaust chamber carries the
  airspeed display. The USB plug sticks out about 25 mm to the left of that upright, over
  the window frame.
- **Taken:** the underside of the inspection chamber's front bottom rail carries the balance
  electronics case: 90 mm along the rail, reaching 85 mm back under the chamber floor and
  63 mm down. Its USB-C cable comes out of the left side.
- **Taken (once `panel_clip` is fitted):** at each corner of both windows, the rail faces
  facing the opening (a finger clicks into each slot) and the rails' outer faces, 5 mm in
  from the window edge, for 48 mm from the corner (the lips, 2 mm proud).
- **Taken:** the top face of the inspection chamber's back top rail carries the LED
  light mount: 90 mm along the rail, wherever lines up with the model. The light sits above
  the roof and reaches up to about 140 mm above the rail at its 30° setting.

## Parts on the rig

| Part | Files | Status |
|---|---|---|
| Airspeed display: case (base + lid) on a holster on the 2020 upright | `parts/airspeed_case_*.scad`, `parts/airspeed_case/common.scad`, `assemblies/airspeed_case.scad`, `assemblies/airspeed_mount.scad` | printed-ok 2026-12-01 |
| Balance electronics: Core2 + PaHub + 2x Weight-I2C, under the front bottom rail | `parts/balance_case_*.scad`, `parts/balance_case/common.scad`, `assemblies/balance_case.scad` | v1 printed-ok 2026-12-02; v2 (plunger, microSD window, tighter channels) printed-ok, reported 2026-12-21 |
| Fan exhaust guard: 2 halves + hose clip on the ruck EM 250's outlet spigot | `parts/fan_grille_half.scad` (print 2), `parts/fan_grille/common.scad`, `assemblies/fan_grille.scad` | printed-ok 2026-12-04 |
| Clear panel clips: 4 per panel, bolted on; panel clicks into the frame flush with the inside | `parts/panel_clip.scad` (print 8), `parts/panel_clip/common.scad`, `assemblies/panel_clip.scad` | v2 (fingers printed leaning in) printed-ok 2026-12-19: 4 of 8, one panel's set; 4 still to print for the other panel. The inlet box's clear panel takes 4 more of the same clip (not recorded as printed). v1 test clip (2026-12-16) was bendy |
| LED light: Neewer 176S on a tilting bracket on the back top rail | `parts/light_mount_base.scad`, `parts/light_mount_carrier.scad`, `parts/light_mount/common.scad`, `assemblies/light_mount.scad` | printed-ok 2026-12-06 |
| Car mount: clamp on the steel rule, 3 mm rod through the car's tether guides | `parts/car_mount_*.scad` (clamp, plate, block, print 2 collars), `parts/car_mount/common.scad`, `assemblies/car_mount.scad` | draft 2026-12-28; collars printed ok 2026-12-29, clamp, plate and block not printed |
| Smoke rake, one outlet: strut in the existing Rake Base on the inlet floor | `parts/smoke_rake_*.scad` (print 2 mids), `parts/smoke_rake_nozzle.json`, `parts/smoke_rake/common.scad`, `assemblies/smoke_rake.scad` | printed-ok, reported 2026-12-21 |

### Airspeed display

- **Contents:** Waveshare ESP32-C6-Touch-LCD-1.47 on a 30 × 70 perf board, plus an SDP810
  differential pressure sensor. Pitot tubes push onto the SDP810 barbs.
- **On the rig:** landscape. USB end on the left, over the upright; tubes come out to the
  right. Screen tipped up 15° (`TILT`).
- **Holding it:** the holster is fixed by one M5 bolt into a T-nut, and a key in the V-groove
  stops it turning. The case slides in from the right (tubes) end under two 2 mm lips to an
  end stop. Assembly order is in the `common.scad` header.
- **All PLA.** Because of that, the holster bolt needs re-tightening about a week after
  fitting (due about 2026-12-08; not recorded as done).

**Open items** (none blocks use):

1. ~~Firmware has to rotate the screen~~: done. `firmware/airspeed/landscape.py` turns it (`ROTATION = 90`).
2. **USB plug:** it overhangs the window frame by about 25 mm. If it gets in the way, add an
   X offset parameter to `CASE_M` in `common.scad`. No such parameter exists yet.
3. **Not measured:** V-slot sizes, perf board thickness, the USB-C height on the display
   board, the JST plug height. They printed fine with typical values. Measure them only if
   a fit goes wrong.

### Balance electronics

- **Contents:** M5Stack Core2 v1.1 on the front, screen tipped up 15°. Behind it, three
  channels hanging from the top plate: PaHub v2.1 on the left, two Weight-I2C units in the
  middle and right. Vitamins: `lib/vitamins/m5stack.scad`, `lib/vitamins/usb_c.scad`.
- **On the rig:** the flat top bolts up into the rail's downward slot with 2 M5x10 into
  M5 drop-in T-nuts, 72 mm apart. Two bolts stop it turning, so no key.
- **Cables:** USB-C in through the left wall, always plugged in. Core2 Port A to the PaHub
  input inside the case: a 20 cm Grove cable. Load-cell wires come down from above onto the
  HT3.96 plugs, which stick out of the back through notches in the cover.
- **Buttons and card (v2):** power: press the plunger end that sticks out 3.5 mm above the
  USB plug (`balance_case_plunger`, 2 guides across the cable bay). microSD: fingertip window
  in the cover, under the Core2, left of centre. Reset: 4 mm poke hole in the cover, right of
  centre. In v1 the power button was 16 mm behind a 6 mm hole and the card and reset were
  covered by the cover's wedge.
- **Assembly order and what holds each part:** header of `parts/balance_case/common.scad`.
- **All PLA,** no heat source nearby.

**Open items** (none blocks use):

1. **Rail bolts:** re-tighten (PLA creeps). Due about 2026-12-09; not recorded as done.
2. **Not measured:** Core2 side-port positions (scaled off the drawing), PaHub output
   socket positions, Grove and HT3.96 plug sizes, USB-C overmold size. They fitted fine with
   these values. Measure them only if a fit goes wrong (`lib/vitamins/m5stack.scad`).
3. **v2 is printed and fits** (user, 2026-12-21). Not reported one by one: the microSD and reset positions (scaled off the
   drawing's bottom view), the power button's travel (`PL_PRESS` 0.5 assumed), and whether
   0.05 per side (`UCLR_X`) is snug but still slides.

### Fan exhaust guard

- **Fan:** ruck ETAMASTER EM 250 E2M 01 (art. 127317), mixed-flow tube fan, PP-GF30 housing.
  Spigots Ø248.9 ±0.4, 25 mm long. Air up to 50 °C. Vitamin: `lib/vitamins/ruck_em250.scad`.
- **Guard:** flat square mesh (9.5 mm cells, 1.8 mm ribs, 8 mm deep, about 63% open) with a
  sleeve over the outlet spigot. Two identical halves; one hose clip round both holds them on.
  PETG. Assembly order and what holds it: header of `parts/fan_grille/common.scad`.
- **Standards:** openings checked against BS EN ISO 13857:2019 Table 4 by `assert_guard()`
  (`lib/iso13857.scad`) at build time. Fixed guard per BS EN ISO 14120: needs a screwdriver
  to remove, and the loosened clip stays on between the ridges.

- **Airspeed cost (estimate, not measured):** 10 m/s becomes about 9.5 m/s (range 9.3–9.6).
  A taller guard, with 29 mm cells at least 120 mm from the impeller, would give about
  9.85 m/s. Not built; its height needs the exact blade distance, which wasn't recorded.

**Open items:**

1. ~~Measure the blade distance~~: more than 17 mm from the outlet spigot's end face
   (2026-12-04), so the cells are more than 25 mm from the guard's outer face, as ISO 13857
   needs. `EM250_REACH_MIN` = 17, the proven lower bound; the exact value wasn't recorded.
2. ~~Hose clip fits the groove and closes enough~~: works on the printed guard (2026-12-04).
   The values in `lib/vitamins/hose_clip.scad` are still typical, not measured.
3. **Inlet:** if the fan's inlet is ever open (not on the tunnel), it needs a guard too, sized
   for the impeller's distance from that end.
4. **PETG fits are uncalibrated** (`lib/printer.scad` starting values). Here only the sleeve
   slide fit and tongue clearance use them, and the clip takes up any play. `gap("slide")`
   0.25 worked on the first print (2026-12-04); that is not a calibration, so leave the table.

### LED light

- **Light:** Neewer 176S (wired, bi-colour), 142 × 94 × 33 mm, without its ball-head shoe
  mount. The only fixing is the 1/4"-20 socket centred on its bottom edge. Vitamin:
  `lib/vitamins/neewer_176s.scad`.
- **On the rig:** landscape, above the clear roof, on the top face of the back top rail.
  It tips forward and shines down through the roof towards you: 30° to 90° below
  horizontal in 10° steps. 90° is straight down.
- **Holding it:** the light stands on the carrier's plate, back against a lip, held by one
  1/4"-20 D-ring screw up into its socket. The carrier hangs between the base's two cheeks
  on two M3 pivot screws; two M3 index screws through the matching holes set the angle. The
  base bolts to the rail with 2 M5x10 into T-nuts, 76.6 mm apart. Assembly order and what
  holds each part: header of `parts/light_mount/common.scad`.
- **PETG:** a bracket holding a constant load, touching a light that runs warm.
- **Through the roof (calculated 2026-12-04, not measured):**
  - Light heading for the model meets the roof 13–21° from square on. About 90% gets
    through at every setting. A 3 mm acrylic sheet reflects about 8% until light
    hits it more than 40° from square on.
  - Over the whole beam, assuming a bare LED panel that spreads light widely:
    - 7–12% reflects off the roof.
    - 17–51% never reaches the roof.
  - The gap to the roof (33–48 mm to the light's lowest corner) does not change the
    share reflected. Distance does: 50 mm higher gives about 60% of the light on the
    model, 100 mm higher about 40%.
  - 70° points the beam at the chamber centre. 90° puts the most light on the model.
  - At 30° the beam centre crosses under the roof and leaves through the top of the
    front panel, towards the viewer.

**Open items** (printed and fit-checked 2026-12-06; the D-ring screw pulls the light tight):

1. **Light dimensions are still assumed** in `lib/vitamins/neewer_176s.scad` (socket centred
   in the 33 mm depth, 6 mm thread). The printed carrier fits the real light, and the socket
   takes at least 5.5 mm of thread, so measure only before changing the carrier.
2. **PETG fits are uncalibrated.** Here `gap("slide")` 0.25 (carrier between the cheeks) and
   `gap("loose")` 0.35 (light against the lip) worked.

### Smoke rake

- **What:** one smoke streak. A hollow aerofoil strut stands in the inlet, upstream of the
  contraction (behind the mesh, centred; user, 2026-12-21), in the existing Rake Base (48 mm disc with an aerofoil pocket and a 9 mm hole,
  printed before this repo). One nozzle at the top points downstream: right, seen from the
  front. Designed in a claude.ai chat on 2026-12-19 as CadQuery, then ported here. The chat's
  STLs in `~/Downloads` are not these parts: their walls and joints differ, so don't mix them.
  The nozzle is the exception: the repo's 4, 6 and 8 mm nozzles slide into the chat's head and
  stop on its bore step (checked against `head_short.stl`, 2026-12-19). The user printed the
  chat's version first (2026-12-19).
- **Parts:** foot (glued in the pocket, hose tail down through the floor), 0-2 mid-sections,
  head (pod with the nozzle socket), nozzle (4, 6 or 8 mm bore: `make variant
  PART=smoke_rake_nozzle SET=4mm`).
- **Height:** 0, 1 or 2 mid-sections put the outlet 62.5, 125 or 187.5 mm above the inlet
  floor: about 25, 50 or 75 mm above the inspection chamber floor (scaled by the 2.5:1
  contraction, not measured).
- **Smoke:** the smoke must leave the nozzle at the local air speed (test speed / 6.25), or it
  smears in the nozzle's wake. Flow each nozzle needs at 6 m/s (fan speed 1): 4 mm 0.72 L/min,
  6 mm 1.6, 8 mm 2.9. So the generator's pump (0.6-0.8 L/min, estimated) suits the 4 mm
  nozzle; the 3 L/min pump suggested in the chat would suit the 8 mm. At full speed (10 m/s)
  the 4 mm nozzle's smoke runs at about 2/3 of the air speed. The streak's width in the
  inspection chamber is set by the smoke flow, not the bore: about 1.7 mm at 0.8 L/min and
  6 m/s, 3.3 mm at 3 L/min. A full 15-tube rake at 6-8 mm bore needs a fog machine, a
  settling box and a blower (12-72 L/min).
- **Holding it:** the foot is glued. Sections and nozzle push together dry with silicone
  grease, so only gravity and the grease stop them lifting or pulling out: on purpose, so the
  height can change. Each direction is listed in the header of `parts/smoke_rake/common.scad`.
- **PLA** (was PETG until 2026-12-19, changed to match what is printed): fog fluid condenses
  inside and drains back down through the foot into the hose; glycol and glycerine at room
  temperature don't harm PLA. A knocked nozzle snaps rather than bends: reprint it.
- **Base pocket outline:** fitted to `Rake Base.stl` as a NACA 4-digit section (chord 41.85,
  thickness 23.85%) cut short with a round end, to within 0.04 mm. Hole and pocket positions
  measured from the same STL.

**Open items:**

1. **Printed and works** (user, 2026-12-21). For a reprint, print the foot first: it checks the strut outline against the real
   pocket (`gap("slide")` 0.10, calibrated PLA, against a base of unknown material) and the
   tail against the 9 mm hole.
2. **Not recorded:** where the base sits in the inlet (relative to the flow straightener and
   screen, and across the width) and how thick the inlet floor is. The tail was cut from 36 to
   14 mm (user, 2026-12-20; reason not recorded): it ends 13 mm below the inlet floor and the
   hose needs about 7 mm of it (one groove), so floors up to 5.8 mm thick work (`FLOOR_MAX`).
   The chat's foot still has the 36 mm tail.
3. **Streak heights are estimates.** Check them with smoke. For in-between heights, add a
   parameter set with another `STEP_TEST` for `smoke_rake_mid`.

### Car mount

- **What:** holds a STEM Racing car on the rule without glue or marks. A 3 mm rod (the user's
  230 mm double-ended knitting needle, uncut) runs through
  both tether guides (3.5-6 mm holes by regulation) and through an aerofoil clamp under the car. The
  body rests on soft foam on the clamp's pad. Assembly order and what holds each part: header of
  `parts/car_mount/common.scad`. Car model: `lib/vitamins/stem_car.scad` (team drawings v8).
- **Clamp on rule is grip only** (user's choice, 2026-12-28, instead of notching the rule).
  Clamp and plate are PLA (user's choice, 2026-12-29), which creeps: re-tighten the two plate screws
  about a week after fitting, and check them before each session.
- **Support block (`car_mount_block`) in while a car goes on, OUT before zeroing.** The load cells are
  SparkFun 500 g, and a firm push can pass their overload limit (150% safe, 200% breaking, from a
  general TAL221 data sheet, not confirmed for these cells). The block carries pushes into the floor
  while its tab is held down. It also sets the rule's height: the clamp just rests on it.
- **Compare cars, don't quote absolute drag:** the mount fills about 48% of the channel under the
  car (calculated). Measure the mount alone with no car and subtract it. Racing-car models are
  sensitive to their supports and no reliable correction exists (SAE 2006-01-0565).
- **Sideways the rule is soft:** about 5-6 Hz and 1 mm per 10 g, if 100 mm stands free (calculated).
  The wheels are only 1 mm off the floor.

**Open items:**

1. **Measure on the real car before printing:** tether guide hole height above the table
   (`GUIDE_Z`, 5.5 from the drawings) and underside height (`CAR_UNDER`, 17). The user says one
   guide is missing from the drawings (2026-12-28).
2. **Needle and rule fits are untested:** both use the PLA `gap("slide")`, which was measured between
   printed parts, not on metal or on a long horizontal hole.
3. **Foam is untested.** 4 small pieces, trimmed on a kitchen scale to 100-150 g when pressed to 1 mm. A
   full-size piece could overload the tether guides. The sums use typical foam stiffness and a 50 g car.
4. **Room behind the rule:** the needle reaches 265 mm downstream of the rule's centre while the car goes on.
   Not measured in the chamber. The needle must also miss the front wing (not in the car model).

## Lessons for the next part

1. **Left and right:** each project's world frame is in its `common.scad` header, and they
   differ: airspeed mount +X is on the viewer's LEFT, balance case +X is on the RIGHT.
   Render a front view and check it before calling a layout done. Balance case (has a
   `MODE="front"`):
   `openscad -q --backend=Manifold --render --projection=ortho --camera=0,0,0,90,0,0,200 --viewall --autocenter -D 'MODE="front"' -o out/front.png assemblies/balance_case.scad`
   Airspeed mount:
   `openscad -q --backend=Manifold --render --projection=ortho --camera=0,0,0,70,0,200,0 --viewall --autocenter -o out/front.png assemblies/airspeed_mount.scad`
2. **Retention:** for anything that holds another part, write down what stops it moving in
   each direction (±X, ±Y, ±Z and turning). Gravity and friction do not count.
3. **Fixing to the rail:** one bolt plus a key in the V-groove is enough for parts under
   about 50 g. For heavier parts, or where a key won't fit, two bolts far apart stop turning
   (balance case: 2x M5, 72 mm apart, about 150 g with electronics).
4. **Clash checks:** sweep along the real insertion path with `sweep(v, l)`
   (`lib/shapes.scad`), then break a gap on purpose with `-D` (for example
   `-D UCLR=-0.3` on the balance case) to prove the check catches it. When nothing clashes,
   OpenSCAD writes no STL; `make clash` reports that as `ok`.
5. **Tilted walls:** a wall leaning over a part that drops straight out is an undercut, even
   at 15°. The clash sweep catches it; fix it with a vertical face on the moving part.
6. **Buttons and cards:** list every button, card slot and port on a bought part and say how
   a finger reaches each one once it is assembled. The balance case v1 missed the Core2's
   power button depth, microSD and reset. Model them in the vitamin and sweep the card out.
7. **Snap fingers:** print a spring finger leaning towards its catch, so it is already bent
   when fitted (`panel_clip` v2: 1 mm). A finger that is straight when fitted holds with
   whatever tolerance is left, and a 0.2 mm error halves or doubles it. Two things follow
   from the finger being a bent cantilever, not a hinged bar: past the load point it runs
   on straight, so its free end swings back further than the bump (size the slot behind it
   for that); and a finger leaning in may stand proud of the face it slides along, so give
   its leading end a 45° lead-in. Both are asserts in `parts/panel_clip/common.scad`.
8. **Reusable code:**
   - 2020 profile and T-nut: `lib/vitamins/profile_2020.scad`
   - Socket screw: `lib/vitamins/fasteners.scad`
   - Guard opening vs distance check (ISO 13857): `assert_guard()` in `lib/iso13857.scad`
   - Worm-drive hose clip: `lib/vitamins/hose_clip.scad`. Fan: `lib/vitamins/ruck_em250.scad`
   - One revolved profile for coaxial rings (no coinciding cylinder surfaces, clean mesh):
     `rim_sleeve()` in `parts/fan_grille/common.scad`
   - Horizontal hole: `screw_hole_horiz()`
   - Elephant's-foot relief: `foot_relief()`
   - Insertion sweep for clash checks: `sweep(v, l)` in `lib/shapes.scad`
   - M5Stack Core2 v1.1, Unit PaHub, Unit Weight-I2C, Grove and HT3.96 plugs:
     `lib/vitamins/m5stack.scad`. USB-C cable plug: `lib/vitamins/usb_c.scad`
   - Placement matrices: `m_tr()` / `m_rx()` with `m_apply()`
   - Profile mount pattern (key, bolt, placement matrix): the Mount section of
     `parts/airspeed_case/common.scad`. Move it into `lib/` when a second part needs it
     (AGENTS.md rule 4).
   - Hole through a side wall for a part held at an angle, with a 45° point so it prints
     upside down without support: `_drop_hole()` in `parts/balance_case/common.scad`.
     Move it into `lib/` when a second part needs it.
   - Tilted device pocket (Core2 at `TILT`), units hanging in channels from the top plate,
     cover with an L back plate: `parts/balance_case/common.scad`.
   - Heat-set insert in a side face (teardrop, prints without support): `insert_hole_horiz()`.
   - Hinge with an arc of index holes (pivot height worked out from the angle range) and a
     part printed on its back face: `parts/light_mount/common.scad`.
   - 1/4"-20 D-ring camera screw: `dring_screw()` in `lib/vitamins/fasteners.scad`.
   - Spring finger printed leaning in, with its cantilever checks (lead-in, slot, rub):
     `finger_printed()` and the asserts in `parts/panel_clip/common.scad`.
   - Aerofoil outline (NACA 4-digit, cut short with a round end) with insets, tapers and
     push-fit spigots between stacked sections: `foil_2d()`, `foil_taper()`, `spigot()` in
     `parts/smoke_rake/common.scad`.
   - Horizontal pod that prints without support (teardrop slices hulled along its axis):
     `_pod()` in `parts/smoke_rake/common.scad`. Extrude an (x, z) shape along Y: `y_prism()`
     there too. Move them into `lib/` when a second part needs them.
9. **Shapes from an existing STL:** slice it with OpenSCAD (`projection(cut = true)` of an
   `import()` at a few heights, exported as SVG), then fit a formula to the outline and record
   the fit error. Don't import the STL into a part (smoke rake, 2026-12-19).
