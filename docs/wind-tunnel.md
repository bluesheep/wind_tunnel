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

## Parts on the rig

| Part | Files | Status |
|---|---|---|
| Airspeed display: case (base + lid) on a holster on the 2020 upright | `parts/airspeed_case_*.scad`, `parts/airspeed_case/common.scad`, `assemblies/airspeed_case.scad`, `assemblies/airspeed_mount.scad` | printed-ok 2026-12-01 |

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

## Lessons for the next part

1. **Left and right:** in the mount assembly frame, +X is on the viewer's left. Render a
   front view and check it before calling a layout done:
   `openscad -q --backend=Manifold --render --projection=ortho --camera=0,0,0,70,0,200,0 --viewall --autocenter -o out/front.png assemblies/<project>.scad`
2. **Retention:** for anything that holds another part, write down what stops it moving in
   each direction (±X, ±Y, ±Z and turning). Gravity and friction do not count.
3. **Light parts:** one bolt plus a key in the V-groove is enough for parts under about 50 g.
4. **Clash checks:** sweep along the real insertion path (`sweep_x`, `sweep_down`), then
   break a gap on purpose (`-D MT_GAP=-0.2`) to prove the check catches it.
5. **Reusable code:**
   - 2020 profile and T-nut: `lib/vitamins/profile_2020.scad`
   - Socket screw: `lib/vitamins/fasteners.scad`
   - Horizontal hole: `screw_hole_horiz()`
   - Elephant's-foot relief: `foot_relief()`
   - Placement matrices: `m_tr()` / `m_rx()` with `m_apply()`
   - Profile mount pattern (key, bolt, placement matrix): the Mount section of
     `parts/airspeed_case/common.scad`. Move it into `lib/` when a second part needs it
     (AGENTS.md rule 4).
