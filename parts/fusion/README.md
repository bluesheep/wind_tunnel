# Parts drawn in Fusion 360

19 parts of the tunnel that were designed before this repo existed. The project adopted them on 2026-12-21.

- **Source:** the owner's own designs, drawn in Fusion 360. The Fusion files are being added one at a time (see Notes).
- **Licence:** CC0 1.0 (the owner, 2026-12-21).
- **These STLs are the master copy here.** They are the one exception to "never commit STL files".

## Rules

1. Don't edit an STL. Change the design in Fusion 360 and export it again, or redraw the part in `parts/`.
2. When a part is redrawn as a `.scad`, delete its STL from this folder in the same commit.
3. Don't move or re-centre an STL. The site's drawings (`site/scad/`) place each one by the coordinates it was
   exported with. That also means 11 of them don't sit on Z = 0, so lay them flat in the slicer.
4. If the Fusion file is exported too, put it next to its STL with the same name.

## Notes

- `exhaust_chamber.f3z`, the owner's "Fan Chamber" design, is kept out of this repo (git-ignored). It also holds the bodies for `safety_grille` and
  `pitot_holder`, and a linked 3D model of a Pitot tube that somebody else drew (source not recorded).
  **Don't publish it:** that model isn't ours to license, and the file contains a home folder path.
- The two hose holes in the exhaust chamber's roof were drilled by hand, so the STL doesn't have them.
- `ramp_back_right` is the owner's "Ramp Back 1". `ramp_back_left` is "Ramp Back 2", turned over so it sits flat
  on the bed. Its shape is unchanged.
- `pitot_holder` is the post inside `exhaust_chamber` on its own. The tunnel doesn't need it.
