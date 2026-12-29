#!/usr/bin/env python3
"""Build the wind tunnel guide into out/site/. Needs OpenSCAD and ImageMagick, no Python packages.

    python3 site/build.py           pictures (only what changed), pages, downloads, checks
    python3 site/build.py --serve   the same, then preview at http://localhost:8765

Everything typed by hand is in site/: pages/*.html, parts.json, gaps.json, photos/, assets/.
Sizes, weights, materials, print settings and status come from the STLs and the part headers.
How to edit it: site/README.md
"""
import hashlib
import html
import json
import re
import shutil
import struct
import subprocess
import sys
import zipfile
from concurrent.futures import ThreadPoolExecutor
from html.parser import HTMLParser
from pathlib import Path

SITE = Path(__file__).resolve().parent
ROOT = SITE.parent
FUSION = ROOT / "parts" / "fusion"   # the parts drawn in Fusion 360, STL only
OUT = ROOT / "out"
WORK = OUT / "site-build"
WWW = OUT / "site"

sys.path.insert(0, str(ROOT / "scripts"))
from stlinfo import DENSITY, triangles  # noqa: E402

CFG = json.loads((SITE / "config.json").read_text())
PARTS = json.loads((SITE / "parts.json").read_text())
GAPS = json.loads((SITE / "gaps.json").read_text())
PART = {p["id"]: p for p in PARTS}
GAP = {g["id"]: g for g in GAPS}

# Pages in reading order: (file, name in the menu, stage to colour in the small drawing)
NAV = [
    ("Get ready", [("start", "Before you start", ""), ("shopping", "Shopping list", "")]),
    ("Build the tunnel", [
        ("test-section", "Test section", "test"),
        ("contraction", "Contraction", "contraction"),
        ("inlet", "Inlet box", "inlet"),
        ("exhaust-fan", "Exhaust and fan", "exhaust"),
    ]),
    ("Add the instruments", [
        ("airspeed", "Airspeed display", "airspeed"),
        ("balance", "Force balance", "balance"),
        ("smoke", "Smoke", "smoke"),
        ("light", "Light and camera", "light"),
    ]),
    ("Run it", [("labels", "Labels", ""), ("first-run", "First run", "")]),
    ("Look things up", [("parts", "All the parts", ""), ("details", "Details needed", "")]),
]
ORDER = [p for _, pages in NAV for p in pages]
NAMES = {f: n for f, n, _ in ORDER}

# Text that must never reach the published site.
PRIVATE = re.compile(
    r"/Users/|claude\.ai/share|[\w.+-]+@[\w-]+\.(?:me|co|com|org|net|uk|io)\b",
    re.I)
# Your own names and account names, one per line, in a file that git ignores.
_words = Path(__file__).parent / "private_words.txt"
if _words.exists():
    _w = [re.escape(l.strip()) for l in _words.read_text().splitlines() if l.strip()]
    if _w:
        PRIVATE = re.compile(PRIVATE.pattern + r"|\b(?:" + "|".join(_w) + r")\b", re.I)
REDACT = [(re.compile(r", shared at\s*\n?//\s*https://claude\.ai/share/\S+\)"), ")"),
          (re.compile(r"https://claude\.ai/share/[\w-]+"), "(private link)")]


def fail(msg):
    sys.exit(f"site: {msg}")


def run(cmd):
    r = subprocess.run([str(c) for c in cmd], cwd=ROOT, capture_output=True, text=True)
    noise = [l for l in (r.stdout + r.stderr).splitlines() if re.search(r"\b(WARNING|ERROR)\b", l)]
    if r.returncode or noise:
        fail(f"{' '.join(map(str, cmd))}\n" + "\n".join(noise or [r.stderr[-2000:]]))


def newer(target, sources):
    """True if target is missing or older than any source."""
    if not target.exists():
        return True
    t = target.stat().st_mtime
    return any(s.stat().st_mtime > t for s in sources)


SCAD_SRC = [p for d in ("lib", "parts", "assemblies") for p in (ROOT / d).rglob("*.scad")]


# ---- 1. STLs ---------------------------------------------------------------------------------
def build_stls():
    run(["make", "-j6", "all"])
    jobs = []
    for p in PARTS:
        for s in p.get("sets", []):
            t = OUT / f"{p['id']}-{s}.stl"
            src = ROOT / "parts" / f"{p['id']}.scad"
            if newer(t, SCAD_SRC + [src.with_suffix(".json")]):
                jobs.append(["make", "variant", f"PART={p['id']}", f"SET={s}"])
    WORK.mkdir(parents=True, exist_ok=True)
    for k in (SITE / "scad").glob("kit_*.scad"):
        t = WORK / f"{k.stem}.stl"
        if newer(t, SCAD_SRC + [k]):
            jobs.append(["openscad", "-q", "--backend=Manifold", "--export-format", "binstl", "-o", t, k])
    pool(run, jobs)


def pool(fn, jobs):
    with ThreadPoolExecutor(5) as ex:
        list(ex.map(fn, jobs))


def stl_path(part, variant=None):
    if part["kind"] == "original":
        return FUSION / f"{part['id']}.stl"
    return OUT / (f"{part['id']}-{variant}.stl" if variant else f"{part['id']}.stl")


# ---- 2. Pictures -----------------------------------------------------------------------------
def shot(name, scad, cam, defs=(), proj="p", size=(1600, 1100), extra=()):
    return dict(name=name, scad=ROOT / scad, cam=cam, defs=list(defs), proj=proj, size=size,
                extra=[Path(e) for e in extra])


def shots():
    orig = list(FUSION.glob("*.stl"))
    kits = list(WORK.glob("kit_*.stl"))
    out = [shot(f"rig-{h}", "site/scad/tunnel.scad", (72, 0, 18), [f'HL="{h}"'], size=(2400, 1200),
                extra=orig + kits)
           for h in ("all", "inlet", "contraction", "frame", "panels", "exhaust", "fan", "airspeed",
                     "balance", "smoke", "light")]
    a = "assemblies/"
    sec = 'MODE="section"'
    out += [
        shot("contraction-apart", "site/scad/contraction.scad", (68, 0, -28), extra=orig),
        shot("mesh-cartridge", "site/scad/cartridge.scad", (60, 0, -50), extra=orig),
        shot("pitot-post", "site/scad/pitot.scad", (80, 0, 65), extra=orig),
        shot("airspeed-apart", a + "airspeed_case.scad", (62, 0, 35), ["EXPLODE=45"]),
        shot("airspeed-inside", a + "airspeed_case.scad", (90, 0, 0), [sec], "o"),
        shot("airspeed-fitted", a + "airspeed_mount.scad", (70, 0, 200)),
        shot("balance-apart", a + "balance_case.scad", (65, 0, 150), ["EXPLODE=60"]),
        shot("balance-front", a + "balance_case.scad", (90, 0, 0), ['MODE="front"'], "o"),
        shot("balance-inside", a + "balance_case.scad", (90, 0, -90), [sec], "o"),
        shot("guard-apart", a + "fan_grille.scad", (60, 0, 40), ["EXPLODE=60"]),
        shot("light-fitted", a + "light_mount.scad", (65, 0, 30)),
        shot("light-side", a + "light_mount.scad", (90, 0, 90), ['MODE="side"'], "o"),
        shot("clip-fitted", a + "panel_clip.scad", (50, 0, 30)),
        shot("clip-inside", a + "panel_clip.scad", (90, 0, 90), [sec], "o"),
        shot("rake-apart", a + "smoke_rake.scad", (75, 0, 60), ["EXPLODE=25", "NOZ_BORE=4"]),
        shot("rake-inside", a + "smoke_rake.scad", (90, 0, 90), [sec, "NOZ_BORE=4"], "o"),
        shot("splice-apart", a + "splice_box.scad", (60, 0, 30), ["EXPLODE=30"]),
    ]
    for p in PARTS:
        stl = stl_path(p, p.get("sets", [None])[0])
        out.append(shot(f"part-{p['id']}", "site/scad/part.scad", p.get("camera", (60, 0, 30)),
                        [f'FILE="{stl}"'], size=(1100, 820), extra=[stl]))
    return out


def render(s):
    raw, web = WORK / "png" / f"{s['name']}.png", WWW / "img" / f"{s['name']}.webp"
    cam = ",".join(map(str, (0, 0, 0, *s["cam"], 0)))
    key = hashlib.sha1(repr((s["cam"], s["defs"], s["proj"], s["size"])).encode()).hexdigest()
    keyf = raw.with_suffix(".key")
    src = [s["scad"], *s["extra"]] + (SCAD_SRC if s["scad"].parent.name == "assemblies" else [])
    if newer(raw, src) or not keyf.exists() or keyf.read_text() != key:
        cmd = ["openscad", "--backend=Manifold", "--render", f"--camera={cam}", "--viewall",
               "--autocenter", f"--projection={s['proj']}", f"--imgsize={s['size'][0]},{s['size'][1]}",
               "--colorscheme=Tomorrow"]
        for d in s["defs"]:
            cmd += ["-D", d]
        run(cmd + ["-o", raw, s["scad"]])
        keyf.write_text(key)
    if newer(web, [raw]):   # the background colour becomes see-through, the margin goes
        run(["magick", raw, "-transparent", "#f8f8f8", "-trim", "+repage", "-quality", "88", web])


def pictures():
    (WORK / "png").mkdir(parents=True, exist_ok=True)
    (WWW / "img").mkdir(parents=True, exist_ok=True)
    todo = shots()
    pool(render, todo)
    keep = {f"{s['name']}.webp" for s in todo}
    for f in (SITE / "photos").glob("*.jpg"):
        t = WWW / "img" / f"{f.stem}.webp"
        keep.add(t.name)
        if newer(t, [f]):
            run(["magick", f, "-strip", "-resize", "1500x1500>", "-quality", "80", t])
    social = WWW / "img" / "social.png"
    keep.add(social.name)
    if newer(social, [WORK / "png" / "rig-all.png"]):
        run(["magick", WORK / "png" / "rig-all.png", "-trim", "+repage", "-resize", "1120x560",
             "-background", "#ffffff", "-gravity", "center", "-extent", "1200x630", social])
    for f in (WWW / "img").iterdir():
        if f.name not in keep:
            f.unlink()


def img_size(name):
    r = subprocess.run(["magick", "identify", "-format", "%w %h", str(WWW / "img" / name)],
                       capture_output=True, text=True)
    if r.returncode:
        fail(f"no picture called {name}")
    return r.stdout.split()


# ---- 3. Part facts ----------------------------------------------------------------------------
def header(part):
    """The PART/PURPOSE/MATERIAL... block at the top of a repo part, as a dict."""
    f = ROOT / "parts" / f"{part['id']}.scad"
    if not f.exists():
        f = ROOT / "calibration" / f"{part['id']}.scad"
    d, key = {}, None
    for line in f.read_text().splitlines():
        if not line.startswith("//"):
            break
        m = re.match(r"// ([A-Z]+): +(.*)", line)
        if m:
            key = m[1]
            d[key] = m[2]
        elif key and line.startswith("//    "):
            d[key] += " " + line[2:].strip()
        else:
            key = None
    return d


def clean(text, stop=r"[(.;—]"):
    return re.split(stop, text)[0].strip()


def facts(part):
    lo, hi, vol, tris = [1e9] * 3, [-1e9] * 3, 0.0, []
    path = stl_path(part, part.get("sets", [None])[0])
    for a, b, c in triangles(path):
        tris.append((a, b, c))
        for v in (a, b, c):
            for k in range(3):
                lo[k], hi[k] = min(lo[k], v[k]), max(hi[k], v[k])
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    size = " × ".join(f"{hi[k] - lo[k]:.0f}" for k in range(3))
    grams = abs(vol) / 1000 * DENSITY
    f = {"size": f"{size} mm", "mass": f"{grams:.0f} g" if grams >= 1 else "under 1 g", "tris": tris}
    if part["kind"] == "original":
        f |= {"material": part.get("material", "Not recorded"), "status": part["status"],
              "settings": part.get("settings", ""), "supports": part.get("supports", ""),
              "hardware": part.get("hardware", "")}
    else:
        h = header(part)
        st = h["STATUS"]
        if re.match(r"(v\d+ )?printed-ok", st):
            state = "Printed and fitted"
        elif "printed-ok" in st:   # "draft v2: ... v1 printed-ok ..."
            state = "Version 1 is printed and fitted. This newer version isn't printed yet"
        else:
            state = "Drawn, not printed yet"
        f |= {"material": clean(h["MATERIAL"], r" —|: "),
              "settings": re.sub(r"(\d)mm", r"\1 mm", clean(h["PROFILE"], r" @")) + ", " + clean(h["INFILL"], r" ?[(]"),
              "supports": clean(h.get("SUPPORTS", "None")),
              "hardware": part.get("hardware", ""),
              "status": part.get("status") or state}
        if f["material"].startswith("Print once"):
            f["material"] = "Every material you use"
    f["settings"] = f["settings"].replace("Solid", "solid")
    f["ok"] = f["status"].startswith(("Printed and fitted", "On the rig"))
    return f


def write_binstl(tris, dest):
    with open(dest, "wb") as fh:
        fh.write(b"wind tunnel guide".ljust(80, b"\0") + struct.pack("<I", len(tris)))
        for t in tris:
            fh.write(struct.pack("<12fH", 0, 0, 0, *t[0], *t[1], *t[2], 0))


def downloads():
    """STL files a visitor can download, and part facts."""
    d = WWW / "stl"
    d.mkdir(parents=True, exist_ok=True)
    keep = set()
    for p in PARTS:
        p["facts"] = facts(p)
        p["files"] = []
        if p["kind"] == "original" and not CFG["publish_original_stls"]:
            continue
        for v in p.get("sets", [None]):
            name = f"{p['id']}{'-' + v if v else ''}.stl"
            if p["kind"] == "original":
                write_binstl(p["facts"]["tris"], d / name)
            else:
                shutil.copy2(stl_path(p, v), d / name)
            keep.add(name)
            p["files"].append((name, v))
    for f in d.iterdir():
        if f.name not in keep:
            f.unlink()
    for p in PARTS:
        del p["facts"]["tris"]


def redact(text):
    for rx, sub in REDACT:
        text = rx.sub(sub, text)
    return text


def zip_files(dest, files):
    dest.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(dest, "w", zipfile.ZIP_DEFLATED) as z:
        for f, arc in files:
            text = redact(f.read_text())
            if (m := PRIVATE.search(text)):
                fail(f"private text {m[0]!r} in {f.relative_to(ROOT)}, which goes into {dest.name}")
            info = zipfile.ZipInfo(arc, (2026, 1, 1, 0, 0, 0))
            info.external_attr = (0o755 if f.suffix == ".sh" else 0o644) << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, text)


def zips():
    src = [p for d in ("lib", "parts", "assemblies", "calibration") for p in sorted((ROOT / d).rglob("*"))
           if p.suffix in (".scad", ".json")]
    src += [ROOT / "Makefile", ROOT / "scripts" / "stlinfo.py"]
    zip_files(WWW / "download" / "openscad-source.zip", [(f, str(f.relative_to(ROOT))) for f in src])
    for fw in ("airspeed", "balance"):
        base = ROOT / "firmware" / fw
        zip_files(WWW / "download" / f"{fw}-firmware.zip",
                  [(f, str(f.relative_to(base.parent))) for f in sorted(base.rglob("*"))
                   if f.is_file() and f.suffix in (".py", ".sh", ".md")])


# ---- 4. The tunnel drawing ----------------------------------------------------------------------
def profile():
    rows = [tuple(map(float, r.split(",")[:2]))
            for r in (SITE / "scad" / "contraction_profile.csv").read_text().split() if r[0].isdigit()]
    return rows


def streamlines(prof):
    """Eleven lines of air, evenly spread at the inlet and squeezed together by the contraction."""
    out = []
    for k in range(-5, 6):
        y0 = k * 44
        pts = [(-820, y0), (-770, y0)] + [(x, y0 * h / 250) for x, h in prof[::3]] + [
            (500, y0 * 0.4), (622, y0 * 0.49), (875, y0 * 0.49)]
        out.append("M" + " ".join(f"{x:.0f},{y:.1f}" for x, y in pts))
    return " ".join(out)


def tunnel_svg(big, stage=""):
    """Side section of the tunnel, 1 unit = 1 mm, air left to right, y down."""
    prof = [(x - 420, h) for x, h in profile()][::1 if big else 6]
    if prof[-1][0] != 0:
        prof.append((0, 100.0))
    top = " ".join(f"{x:.0f},{-h:.1f}" for x, h in prof)
    bot = " ".join(f"{x:.0f},{h:.1f}" for x, h in reversed(prof))
    zones = {
        "inlet": ("inlet", "Inlet box: flow straightener and mesh screen",
                  '<path d="M-770-250H-420V250H-770Z"/>'),
        "contraction": ("contraction", "Contraction", f'<path d="M{top} {bot}Z"/>'),
        "test": ("test-section", "Test section", '<path d="M0-100H500V100H0Z"/>'),
        "exhaust": ("exhaust-fan", "Exhaust chamber and fan",
                    '<path d="M500-100L622-124V124L500 100Z"/><path d="M622-122H845V122H622Z"/>'),
    }
    s = []
    if big:
        s.append('<path class="legs" d="M-770 250v40M-420 250v40M8 120l-4 170M50 120v170M492 120l4 170M450 120v170'
                 'M675 136L660 290M785 136L800 290M660 136H800"/>')
    for key, (page, label, shape) in zones.items():
        on = " on" if key == stage else ""
        if big:
            s.append(f'<a class="zone" href="{page}.html" aria-label="{label}">{shape}</a>')
        else:
            s.append(f'<g class="zone{on}">{shape}</g>')
    if big:
        s.append(f'<path class="stream" d="{streamlines(prof)}"/>')
        s.append('<path class="comb" d="' + "".join(f"M-735 {y}h40" for y in range(-240, 241, 16)) + '"/>')
        s.append('<path class="mesh" d="M-578-250V250"/>')
        s.append('<path class="grille" d="M501-100V100"/>')
        s.append('<path class="hub" d="M684-52h92v104h-92z"/><path class="blade" d="M706-118l16 0 0 236-16 0z"/>')
        s.append('<path class="guard" d="M838-124V124M845-124V124"/>')
        s.append('<path class="ring" d="M641-130h14v260h-14zM804-130h14v260h-14z"/>')
        s.append('<path class="walls" d="M-770-250H-420M-770 250H-420M0-100H500L622-124M0 100H500L622 124'
                 f'M622-122H845M622 122H845M{top}M{bot}"/>')
        s.append('<path class="frame" d="M0-120H500V-100H0ZM0 100H500V120H0Z"/>')
        s.append('<path class="kit" d="M205 120h90v62h-78zM465-22h80v40h-80zM212-196l72-38 14 28-72 38z"/>')
        marks = [("1", -715, -286), ("2", -578, -286), ("3", -240, -262), ("4", 110, -146),
                 ("5", 560, -156), ("6", 730, -156)]
        for n, x, y in marks:
            s.append(f'<g class="mark"><circle cx="{x}" cy="{y}" r="21"/><text x="{x}" y="{y + 9}">{n}</text></g>')
        box = "-810 -315 1720 605"   # ends at the feet: the page's black floor starts there
    else:
        extra = {"airspeed": "M460-26h90v46h-90z", "balance": "M200 122h100v72h-86z",
                 "light": "M195-206l84-44 18 36-84 44z", "smoke": "M-500 250v-120h70v12h-52v108z"}
        for k, d in extra.items():
            s.append(f'<path class="kit{" on" if k == stage else ""}" d="{d}"/>')
        box = "-790 -270 1680 540"
    cls = "tunnel big" if big else "tunnel small"
    role = 'role="group" aria-label="Side section of the wind tunnel. Air flows from left to right."' if big else 'aria-hidden="true"'
    return f'<svg class="{cls}" viewBox="{box}" {role}>{"".join(s)}</svg>'


# ---- 5. Pages -------------------------------------------------------------------------------------
def tag(material):
    return f'<span class="mat">{html.escape(material)}</span>'


def fig(name, alt, caption="", cls=""):
    f = f"{name}.webp"
    w, h = img_size(f)
    cap = f"<figcaption>{caption}</figcaption>" if caption else ""
    return (f'<figure class="{cls or "fig"}"><img src="img/{f}" width="{w}" height="{h}" alt="{html.escape(alt)}" '
            f'loading="lazy">{cap}</figure>')


def part_card(pid, short=False):
    p = PART.get(pid) or fail(f"no part {pid!r} in parts.json")
    f = p["facts"]
    w, h = img_size(f"part-{pid}.webp")
    pic = (f'<img src="img/part-{pid}.webp" width="{w}" height="{h}" loading="lazy" '
           f'alt="{html.escape(p["name"])}, 3D-printed part">')
    if p["files"]:
        first = p["files"][0][0]
        pic += f'<button type="button" class="spin" data-stl="stl/{first}">Turn it in 3D</button>'
        links = [f'<a href="stl/{n}" download>{"Download STL" if not v else v.replace("mm", " mm")}</a>' for n, v in p["files"]]
        get = ("Download STL: " if p["files"][0][1] else "") + ", ".join(links)
        if p["kind"] == "original":
            get += ' <span class="only">No drawing file</span>'
    else:
        get = '<a class="held" href="details.html#D1">Download held back: see detail D1</a>'
    rows = [("Print", f'{p["qty"]}'), ("Material", tag(f["material"])), ("Size", f["size"]),
            ("Weight if solid", f["mass"])]
    if f["settings"]:
        rows.append(("Settings", f["settings"]))
    if p.get("orient"):
        rows.append(("On the bed", p["orient"]))
    if f["supports"]:
        rows.append(("Supports", f["supports"]))
    if f["hardware"]:
        rows.append(("Hardware", f["hardware"]))
    dl = "".join(f"<dt>{k}</dt><dd>{v}</dd>" for k, v in rows)
    note = f'<p>{p["blurb"]}</p>' if p.get("blurb") else ""
    state = "ok" if f["ok"] else "todo"
    where = "" if not short or not p.get("page") else f' <a href="{p["page"]}.html">{NAMES[p["page"]]}</a>'
    return (f'<article class="part" id="part-{pid}"><div class="pic">{pic}</div><div class="about">'
            f'<h3>{p["name"]}</h3><p class="state {state}">{f["status"]}{where}</p>{note}<dl>{dl}</dl>'
            f'<p class="get">{get}</p></div></article>')


USED = {}


def gap_box(gid, page):
    g = GAP.get(gid) or fail(f"no gap {gid!r} in gaps.json")
    if g.get("answer"):
        return f'<p id="{gid}">{g["answer"]}</p>'
    return (f'<aside class="gap" id="{gid}"><p class="q"><a href="details.html#{gid}">{gid}</a> '
            f'<strong>Detail needed:</strong> {g["ask"]}</p><p>{g["until"]}</p></aside>')


def open_gaps():
    return [g for g in GAPS if not g.get("answer")]


def gap_list():
    out = []
    for level, title, intro in (
            ("blocks", "Needed before someone else could build it",
             "Without these a reader gets stuck."),
            ("better", "Would make the guide better",
             "The build works without these, but the reader has to guess or measure.")):
        rows = [g for g in open_gaps() if g["level"] == level]
        if not rows:
            continue
        out.append(f'<h2>{title}</h2><p>{intro}</p><ol class="asks">')
        for g in rows:
            page = USED.get(g["id"])
            where = (f'<a href="{page}.html#{g["id"]}">See it on {NAMES[page]}</a>'
                     if page and page != "details" else "")
            ident = "" if page == "details" else f' id="{g["id"]}"'
            out.append(f'<li{ident}><span class="num">{g["id"]}</span><div><p><strong>{g["ask"]}</strong></p>'
                       f'<p>{g["until"]} {where}</p></div></li>')
        out.append("</ol>")
    return "".join(out)


def parts_index():
    out = []
    for key, title in (("tunnel", "The tunnel"), ("instruments", "Instruments and add-ons"),
                       ("prep", "Printer check"), ("other", "From the same workshop")):
        ps = [p for p in PARTS if p["group"] == key]
        if key == "other":
            out.append(f'<h2 id="{key}">{title}</h2><p>Not part of the wind tunnel: a splashproof box for joining two LED '
                       'strip cables outdoors. The lid clamps two flexible TPU grommets round the cables, and '
                       'the screws go in from underneath so their holes stay dry.</p>'
                       + fig("splice-apart", "Splice box with its lid lifted, showing the cable connector inside",
                             "Lid, grommets, cable connector and base."))
        else:
            out.append(f'<h2 id="{key}">{title}</h2>')
        out += [part_card(p["id"], short=True) for p in ps]
    return "".join(out)


def shortcode(m, page):
    kind, _, rest = m[1].strip().partition(":")
    a = [x.strip() for x in rest.split("|")]
    if kind == "fig":
        return fig(*a)
    if kind == "part":
        return part_card(*a)
    if kind == "gap":
        return gap_box(a[0], page)
    if kind == "tunnel":
        return tunnel_svg(True)
    if kind == "gapcount":
        return str(len(open_gaps()))
    if kind == "partcount":
        return str(sum(p["group"] in ("tunnel", "instruments") for p in PARTS))
    if kind == "gaplist":
        return gap_list()
    if kind == "partslist":
        return parts_index()
    if kind == "profile":
        return html.escape(json.dumps([[x - 420, h] for x, h in profile()][::4] + [[0, 100]]))
    fail(f"{page}: unknown shortcode {m[0]}")


def menu(page):
    stage = next((s for f, _, s in ORDER if f == page), "")
    n = len(open_gaps())
    li = []
    for title, pages in NAV:
        items = "".join(
            f'<li><a href="{f}.html"{" aria-current=page" if f == page else ""}>{name}'
            f'{f"<span class=count>{n}</span>" if f == "details" and n else ""}</a></li>'
            for f, name, _ in pages)
        li.append(f"<section><h2>{title}</h2><ul>{items}</ul></section>")
    return (f'<nav class="menu" aria-label="Guide">{tunnel_svg(False, stage)}'
            f'<details open><summary>Contents</summary>{"".join(li)}</details></nav>')


def page_top(meta, body):
    """Black header: the page's stage picture if it opens with one, otherwise lines of air."""
    m = re.match(r'\s*(<figure class="stagepic">.*?</figure>)', body, re.S)
    if m:
        pic, body = m[1].replace(' loading="lazy"', ""), body[m.end():]
    else:
        prof = [(x - 420, h) for x, h in profile()] + [(0, 100.0)]
        pic = f'<svg class="air" viewBox="-820 -230 1500 460" aria-hidden="true"><path d="{streamlines(prof)}"/></svg>'
    kind = "" if m else " plain"
    return (f'<header class="top{kind}"><div><a class="home" href="index.html">{CFG["title"]}</a>'
            f'<h1>{meta["title"].strip()}</h1><p class="lead">{meta["lead"].strip()}</p></div>{pic}</header>'), body


def next_link(page):
    names = [f for f, _, _ in ORDER]
    i = names.index(page)
    out = []
    if i:
        out.append(f'<a rel="prev" href="{names[i - 1]}.html">Back: {NAMES[names[i - 1]]}</a>')
    if i + 1 < len(names):
        out.append(f'<a rel="next" href="{names[i + 1]}.html">Next: {NAMES[names[i + 1]]}</a>')
    return f'<nav class="turn" aria-label="Next and previous page">{"".join(out)}</nav>'


def build_pages():
    wrap = (SITE / "pages" / "_page.html").read_text()
    srcs = [f for f in sorted((SITE / "pages").glob("*.html")) if f.name != "_page.html"]
    want = {"index", "404"} | set(NAMES)
    if {f.stem for f in srcs} != want:
        fail(f"pages do not match the menu: {sorted({f.stem for f in srcs} ^ want)}")
    for f in srcs:   # find every gap first: the details page links to where each one is
        for gid in re.findall(r"\{\{gap:(\w+)\}\}", f.read_text()):
            if gid in USED:
                fail(f"gap {gid} is used twice: {USED[gid]} and {f.stem}")
            USED[gid] = f.stem
    for f in srcs:
        head, _, body = f.read_text().partition("\n---\n")
        meta = dict(l.split(":", 1) for l in head.splitlines() if ":" in l)
        page = f.stem
        body = re.sub(r"\{\{(.+?)\}\}", lambda m: shortcode(m, page), body, flags=re.S)
        inner = page in NAMES
        top = ""
        if inner:
            top, body = page_top(meta, body)
            body = f'{menu(page)}<main id="main">{body}{next_link(page)}</main>'
        elif page == "index":   # the drawing runs full width, the menu starts under it
            top, _, body = body.partition("<!-- menu -->")
            body = f'{menu(page)}<main id="main">{body}</main>'
        else:
            body = f'<main id="main">{body}</main>'
        title = CFG["title"] if page == "index" else f'{meta["title"].strip()} | {CFG["title"]}'
        ver = hashlib.sha1(b"".join((SITE / "assets" / a).read_bytes()
                                    for a in ("style.css", "site.js", "viewer.js"))).hexdigest()[:8]
        out = wrap
        for k, v in {"TITLE": title, "DESC": html.escape(meta["lead"].strip()), "CLASS": "guide" if inner else page_class(page),
                     "TOP": top, "BODY": body, "FOOT": CFG["footer"], "VER": ver}.items():
            out = out.replace(f"[[{k}]]", v)
        (WWW / f"{page}.html").write_text(out)
    if (unused := set(GAP) - set(USED)):
        fail(f"gaps not used on any page: {sorted(unused)}")


def page_class(page):
    return "guide front" if page == "index" else "lost"


# ---- 6. Checks --------------------------------------------------------------------------------------
class Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids, self.refs, self.noalt, self.h, self.dup = set(), [], [], [], []

    def handle_starttag(self, t, attrs):
        a = dict(attrs)
        if "id" in a:
            if a["id"] in self.ids:
                self.dup.append(a["id"])
            self.ids.add(a["id"])
        self.refs += [a[k] for k in ("href", "src", "data-stl") if a.get(k)]
        if t == "img" and not a.get("alt"):
            self.noalt.append(a.get("src"))
        if t == "h1":
            self.h.append(t)


def check():
    pages, bad = {}, []
    for f in WWW.glob("*.html"):
        p = Links()
        text = f.read_text()
        p.feed(text)
        pages[f.name] = p
        if (m := PRIVATE.search(text)):
            bad.append(f"{f.name}: private text {m[0]!r}")
        if re.search(r"\{\{|\[\[[A-Z]", text):
            bad.append(f"{f.name}: a shortcode was left behind")
        bad += [f"{f.name}: picture without alt text {s}" for s in p.noalt]
        bad += [f"{f.name}: id {i} used twice" for i in p.dup]
        if len(p.h) != 1:
            bad.append(f"{f.name}: {len(p.h)} h1 headings")
    used = set()
    for name, p in pages.items():
        for r in p.refs:
            if re.match(r"[a-z]+:", r):
                continue
            path, _, frag = r.partition("#")
            path = path.split("?")[0] or name
            used.add(path)
            if not (WWW / path).is_file():
                bad.append(f"{name}: broken link {r}")
            elif frag and path in pages and frag not in pages[path].ids:
                bad.append(f"{name}: no #{frag} in {path}")
    for f in WWW.rglob("*"):
        if f.is_file() and f.suffix in (".js", ".css", ".json", ".txt") and PRIVATE.search(f.read_text()):
            bad.append(f"{f.name}: private text")
        if f.suffix in (".webp", ".stl", ".zip") and str(f.relative_to(WWW)) not in used:
            bad.append(f"nothing links to {f.relative_to(WWW)}")
    if bad:
        fail("checks failed\n  " + "\n  ".join(bad))
    size = sum(f.stat().st_size for f in WWW.rglob("*") if f.is_file()) / 1e6
    ext = sorted({r for p in pages.values() for r in p.refs if r.startswith("http")})
    (WORK / "external-links.txt").write_text("\n".join(ext) + "\n")
    print(f"site: {len(pages)} pages, {len(open_gaps())} details needed, {size:.1f} MB in {WWW.relative_to(ROOT)}. "
          "Links, pictures and private text checked.")


def main():
    for tool in ("openscad", "magick", "make"):
        if not shutil.which(tool):
            fail(f"needs {tool} on the PATH")
    WWW.mkdir(parents=True, exist_ok=True)
    build_stls()
    pictures()
    downloads()
    zips()
    (WWW / "assets").mkdir(exist_ok=True)
    for f in (SITE / "assets").iterdir():
        shutil.copy2(f, WWW / "assets" / f.name)
    build_pages()
    (WWW / ".nojekyll").write_text("")   # GitHub Pages: serve the files as they are
    check()
    if "--serve" in sys.argv:
        import functools
        import http.server
        h = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(WWW))
        print("site: http://localhost:8765 (Ctrl-C to stop)")
        http.server.ThreadingHTTPServer(("127.0.0.1", 8765), h).serve_forever()


if __name__ == "__main__":
    main()
