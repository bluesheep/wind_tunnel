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
  by 4 × 500 mm and 8 × 200 mm 2020. Bottom and back are MDF; top and front are clear
  polycarbonate held in the profile slots, so the rails' outer faces are free. Both clear
  panels can come out. Nothing above the tunnel.
- **Frame:** 2020 aluminium profile. The airspeed mount is built for V-slot
  (`PROFILE = "vslot"`) and its key fits the groove, so treat the frame as V-slot.
  The slot sizes in `lib/vitamins/profile_2020.scad` are typical values, not measured.
- **Fixing to the frame:** M5 drop-in T-nuts plus M5 socket caps (`STOCK_TNUTS`, `STOCK_SCREWS`).
  A bolt must reach 3/4 through the T-nut but stop 0.3 mm above the channel floor:
  `tnut_reach_min()` / `tnut_reach_max()`.
- **Taken:** the upright between the inspection chamber and the exhaust chamber carries the
  airspeed display. The USB plug sticks out about 25 mm to the left of that upright, over
  the window frame.
- **Taken:** the underside of the inspection chamber's front bottom rail carries the balance
  electronics case: 90 mm along the rail, reaching 85 mm back under the chamber floor and
  63 mm down. Its USB-C cable comes out of the left side.
- **Taken (draft):** the top face of the inspection chamber's back top rail carries the LED
  light mount: 90 mm along the rail, wherever lines up with the model. The light sits above
  the roof and reaches up to about 140 mm above the rail at its 30° setting.

## Parts on the rig

| Part | Files | Status |
|---|---|---|
| Airspeed display: case (base + lid) on a holster on the 2020 upright | `parts/airspeed_case_*.scad`, `parts/airspeed_case/common.scad`, `assemblies/airspeed_case.scad`, `assemblies/airspeed_mount.scad` | printed-ok 2026-12-01 |
| Balance electronics: Core2 + PaHub + 2x Weight-I2C, under the front bottom rail | `parts/balance_case_*.scad`, `parts/balance_case/common.scad`, `assemblies/balance_case.scad` | printed-ok 2026-12-02 |
| Fan exhaust guard: 2 halves + hose clip on the ruck EM 250's outlet spigot | `parts/fan_grille_half.scad` (print 2), `parts/fan_grille/common.scad`, `assemblies/fan_grille.scad` | printed-ok 2026-12-04 |
| LED light: Neewer 176S on a tilting bracket on the back top rail | `parts/light_mount_base.scad`, `parts/light_mount_carrier.scad`, `parts/light_mount/common.scad`, `assemblies/light_mount.scad` | draft |

### Airspeed display

- **Contents:** Waveshare ESP32-C6-Touch-LCD-1.47 on a 30 × 70 perf board, plus an SDP810
  differential pressure sensor. Pitot tubes push onto the SDP810 barbs.
- **On the rig:** landscape. USB end on the left, over the upright; tubes come out to the
  right. Screen tipped up 15° (`TILT`).
- **Holding it:** the holster is fixed by one M5 bolt into a T-nut, and a key in the V-groove
  stops it turning. The case slides in from the right (tubes) end under two 2 mm lips to an
  end stop. Assembly order is in the `common.scad` header.
- **All PLA.** Because of that, the holster bolt needs re-tightening about a week after
  fitting (about 2026-12-08).

**Open items** (none blocks use):

1. **Firmware:** the display is now landscape, so the firmware has to rotate the screen.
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
- **Cables:** USB-C in through the left wall, always plugged in. Power button: poke through
  the 6 mm hole above the USB plug. Core2 Port A to the PaHub input inside the case: a 20 cm
  Grove cable. Load-cell wires come down from above onto the HT3.96 plugs, which stick out
  of the back through notches in the cover.
- **Assembly order and what holds each part:** header of `parts/balance_case/common.scad`.
- **All PLA,** no heat source nearby.

**Open items** (none blocks use):

1. **Rail bolts:** re-tighten about 2026-12-09 (PLA creeps).
2. **Not measured:** Core2 side-port positions (scaled off the drawing), PaHub output
   socket positions, Grove and HT3.96 plug sizes, USB-C overmold size. They fitted fine with
   these values. Measure them only if a fit goes wrong (`lib/vitamins/m5stack.scad`).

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
  9.85 m/s. Not built; its height depends on open item 1.

**Open items:**

1. **Measure:** outlet spigot end face to the nearest impeller blade. The design assumes at
   least 25 mm (the plain spigot); the cells need 25 mm from the guard's outer face, which is
   8 mm further out. Put the real value in `EM250_REACH_MIN`.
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

**Open items** (before printing):

1. **Buy:** one 1/4"-20 D-ring camera screw with a 3/8" (9.5 mm) thread.
2. **Measure the light:** depth at the bottom edge, the socket centre to the back face, and
   the socket's thread depth. They set the lip position and the plate thickness. Also which
   edge the power cable plugs into. Put the values in `lib/vitamins/neewer_176s.scad`.
3. **PETG fits are uncalibrated.** Here they set the carrier-to-cheek slide fit (the screws
   clamp it anyway), the light-to-lip gap and the screw clearance holes.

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
6. **Reusable code:**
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
