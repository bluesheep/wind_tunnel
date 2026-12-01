# Wind tunnel: rig notes

Read this before designing a part that mounts on the tunnel or works next to one that does.
Update it when a part is finished or something about the rig is learned.

## The rig

- **Layout, seen from the front:** inspection chamber (with a window) on the left, white
  exhaust chamber on the right.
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

## Parts on the rig

| Part | Files | Status |
|---|---|---|
| Airspeed display: case (base + lid) on a holster on the 2020 upright | `parts/airspeed_case_*.scad`, `parts/airspeed_case/common.scad`, `assemblies/airspeed_case.scad`, `assemblies/airspeed_mount.scad` | printed-ok 2026-12-01 |
| Balance electronics: Core2 + PaHub + 2x Weight-I2C, under the front bottom rail | `parts/balance_case_*.scad`, `parts/balance_case/common.scad`, `assemblies/balance_case.scad` | draft, not printed |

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

**Open items:**

1. **Not measured:** Core2 side-port positions (scaled off the drawing, about ±0.5 mm),
   PaHub output socket positions, Grove and HT3.96 plug sizes, USB-C overmold size. If the
   USB plug or the power hole is off, measure the Core2 and fix `CORE2_LEFT` in
   `lib/vitamins/m5stack.scad`.
2. **Space under the chamber:** assumed clear for 85 mm back and 63 mm down below the rail.
   Check before printing.
3. **Rail bolts:** re-tighten about a week after fitting (PLA creeps).

## Lessons for the next part

1. **Left and right:** in the mount assembly frame, +X is on the viewer's left. Render a
   front view and check it before calling a layout done:
   `openscad -q --backend=Manifold --render --projection=ortho --camera=0,0,0,70,0,200,0 --viewall --autocenter -o out/front.png assemblies/<project>.scad`
2. **Retention:** for anything that holds another part, write down what stops it moving in
   each direction (±X, ±Y, ±Z and turning). Gravity and friction do not count.
3. **Light parts:** one bolt plus a key in the V-groove is enough for parts under about 50 g.
4. **Clash checks:** sweep along the real insertion path (`sweep_x`, `sweep_down`), then
   break a gap on purpose (`-D MT_GAP=-0.2`) to prove the check catches it.
5. **Tilted walls:** a wall leaning over a part that drops straight out is an undercut, even
   at 15°. The clash sweep catches it; fix it with a vertical face on the moving part.
6. **Reusable code:**
   - 2020 profile and T-nut: `lib/vitamins/profile_2020.scad`
   - Socket screw: `lib/vitamins/fasteners.scad`
   - Horizontal hole: `screw_hole_horiz()`
   - Elephant's-foot relief: `foot_relief()`
   - Placement matrices: `m_tr()` / `m_rx()` with `m_apply()`
   - Profile mount pattern (key, bolt, placement matrix): the Mount section of
     `parts/airspeed_case/common.scad`. Move it into `lib/` when a second part needs it
     (AGENTS.md rule 4).
