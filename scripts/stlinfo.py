#!/usr/bin/env python3
"""Print size, volume and solid mass for STL files. No dependencies.

Usage: python3 scripts/stlinfo.py out/*.stl
       python3 scripts/stlinfo.py --mm3 file.stl     (volume in mm3 only, for scripts)
Flags a part whose lowest point is not on Z=0 (it is not modelled in print orientation).
"""
import struct
import sys
from pathlib import Path

DENSITY = 1.25  # g/cm3, PLA 1.24 / PETG 1.26


def triangles(path):
    data = Path(path).read_bytes()
    if len(data) >= 84:
        n = struct.unpack_from("<I", data, 80)[0]
        if 84 + 50 * n == len(data):  # binary STL
            for i in range(n):
                v = struct.unpack_from("<9f", data, 84 + 50 * i + 12)
                yield v[0:3], v[3:6], v[6:9]
            return
    pts = []  # ASCII STL
    for line in data.decode(errors="replace").splitlines():
        parts = line.split()
        if parts and parts[0] == "vertex":
            pts.append(tuple(float(p) for p in parts[1:4]))
            if len(pts) == 3:
                yield pts[0], pts[1], pts[2]
                pts = []


def volume_mm3(path):
    vol = 0.0
    for a, b, c in triangles(path):
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1])
                - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
    return abs(vol)


def info(path):
    lo = [float("inf")] * 3
    hi = [float("-inf")] * 3
    vol = 0.0
    count = 0
    for a, b, c in triangles(path):
        count += 1
        for p in (a, b, c):
            for k in range(3):
                lo[k] = min(lo[k], p[k])
                hi[k] = max(hi[k], p[k])
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1])
                - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
    if count == 0:
        return f"{path}: empty or unreadable"
    size = [hi[k] - lo[k] for k in range(3)]
    cm3 = abs(vol) / 1000.0
    flag = "" if abs(lo[2]) < 1e-3 else f"  WARNING: lowest Z is {lo[2]:.2f}, not 0"
    return (f"{Path(path).name}: {size[0]:.2f} x {size[1]:.2f} x {size[2]:.2f} mm, "
            f"{cm3:.1f} cm3, solid mass {cm3 * DENSITY:.0f} g, {count} triangles{flag}")


if __name__ == "__main__":
    if sys.argv[1:2] == ["--mm3"]:
        p = sys.argv[2] if len(sys.argv) > 2 else ""
        print(f"{volume_mm3(p):.3f}" if Path(p).is_file() and Path(p).stat().st_size else "0.000")
        sys.exit(0)
    files = [f for f in sys.argv[1:] if Path(f).is_file()]
    if not files:
        sys.exit("no STL files (run make first)")
    for f in files:
        print(info(f))
    print("Solid mass is 100% infill. Typical prints weigh 35-60% of it.")
