# The web guide

The guide is live at https://bluesheep.github.io/wind-tunnel-guide/. This folder is its source.

Builds a plain HTML site into `out/site/`. Needs OpenSCAD and ImageMagick, no Python packages.

```bash
make site
```

```bash
python3 site/build.py --serve
```

The second one also previews it at http://localhost:8765.

## Answer a missing detail

1. Find its number (D1, D2...) in `gaps.json`.
2. Add an `"answer"` line, in HTML: `"answer": "The floor is 6 mm MDF."`
3. Run `make site`. The red box turns into that sentence and leaves the list.

Never renumber the details. People quote the numbers.

## Change something else

| To change | Edit |
|---|---|
| Words on a page | `pages/<page>.html` |
| A part's description, count or picture angle | `parts.json` |
| A part's size, weight, material or settings | Nothing: they come from the STL and the `.scad` header |
| Photos | `photos/` (strip the location data first: `magick in.jpg -auto-orient -strip out.jpg`) |
| Photos and prices still needed | `PHOTOS.md`, `PRICES.md` (not on the site; `PRICES.md` is git-ignored) |
| Page order and menu | `NAV` in `build.py` |

Page shortcodes: `{{part:id}}`, `{{gap:D1}}`, `{{fig:name|alt|caption}}`.

## Colours

Navy `#0b2b43` and gold `#e8a700` are from the Sterna Racing logo, on white. They are set at the
top of `assets/style.css`. On a guide page a gold block means "you are here", and red means
"detail needed". The highlight in the 3D pictures is `ACTIVE` in `scad/tunnel.scad`: it is a
little brighter than the logo's gold so that it matches once the picture is shaded.

## The 19 Fusion 360 parts

Their STLs are in `../parts/fusion/`, which has its own README. They have no `.scad` source, so the site
marks them "No drawing file". To hide their downloads, set `publish_original_stls` to `false` in `config.json`.

## What the build checks

It stops if a link, picture or anchor is broken, or if private text (a home folder path, an
email address, a private share link) would reach the site. Put your own names in
`private_words.txt`, one per line, and it checks for those too. Git ignores that file.

## Publish on GitHub Pages

Publish only the built site, from its own public repo (`wind-tunnel-guide`). Steps 1, 2 and 5 are done.

1. Create an empty public repo on GitHub, and clone it next to this one as `../wind-tunnel-guide`.
2. In that clone, set `git config user.email` to your GitHub noreply address.
3. Copy the site in: `rsync -a --delete --exclude .git out/site/ ../wind-tunnel-guide/`
4. Commit and push.
5. On GitHub: Settings, Pages, "Deploy from a branch", `main`, `/ (root)`.

To update it, run `make site` and repeat steps 3 and 4.
