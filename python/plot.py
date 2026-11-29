#!/usr/bin/env python3
"""Draw the record plot: Hall ratio r versus log10(x), for the 79 known examples."""
import csv
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "figures" / "hall_record.png"

W, H = 1040, 660
L, R, T, B = 78, 34, 56, 66
PW, PH = W - L - R, H - T - B

XMAX = 46.0          # log10 of x
YMIN, YMAX = 1.0, 100.0   # r, log scale


def fx(lx):
    return L + lx / XMAX * PW


def fy(r):
    a = (math.log10(r) - math.log10(YMIN)) / (math.log10(YMAX) - math.log10(YMIN))
    return T + PH - a * PH


def font(sz, bold=False):
    for name in (("arialbd.ttf" if bold else "arial.ttf"), "segoeui.ttf", "DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(name, sz)
        except Exception:
            continue
    return ImageFont.load_default()


rows = []
with open(ROOT / "data" / "hall_good_examples.csv", newline="", encoding="utf-8") as f:
    for rec in csv.DictReader(f):
        if "not complete" in rec["range"]:
            continue
        rows.append((int(rec["x"]), float(rec["r"])))

img = Image.new("RGB", (W, H), "white")
d = ImageDraw.Draw(img)
f_tick, f_lab, f_title = font(14), font(15), font(19, True)

# grid
for lx in range(0, 47, 5):
    d.line([(fx(lx), T), (fx(lx), T + PH)], fill=(232, 232, 232))
for r in (1, 2, 5, 10, 20, 50, 100):
    d.line([(L, fy(r)), (L + PW, fy(r))], fill=(232, 232, 232))

# axes
d.line([(L, T), (L, T + PH)], fill=(80, 80, 80), width=2)
d.line([(L, T + PH), (L + PW, T + PH)], fill=(80, 80, 80), width=2)

for lx in range(0, 47, 5):
    d.text((fx(lx) - 12, T + PH + 8), f"1e{lx}", fill=(60, 60, 60), font=f_tick)
for r in (1, 2, 5, 10, 20, 50, 100):
    d.text((L - 44, fy(r) - 8), str(r), fill=(60, 60, 60), font=f_tick)

d.text((L + PW / 2 - 40, H - 30), "x  (log scale)", fill=(40, 40, 40), font=f_lab)
d.text((10, T - 34), "Hall ratio  r = sqrt(x) / |x³ - y²|   (log scale)", fill=(40, 40, 40), font=f_lab)

# model line r = ln x
pts = []
lx = 0.3
while lx <= 46:
    r = math.log(10**lx)
    if YMIN <= r <= YMAX:
        pts.append((fx(lx), fy(r)))
    lx += 0.05
for i in range(len(pts) - 1):
    if i % 2 == 0:
        d.line([pts[i], pts[i + 1]], fill=(150, 150, 150), width=2)

# the record line
d.line([(L, fy(46.6005)), (L + PW, fy(46.6005))], fill=(200, 40, 40), width=2)

# points
for x, r in rows:
    px, py = fx(math.log10(x)), fy(r)
    d.ellipse([px - 4, py - 4, px + 4, py + 4], fill=(30, 70, 160), outline="white")

# annotations
d.text((fx(26.5), fy(46.6005) - 24), "Elkies 1998/2000:  r = 46.600  (x = 5.85e15), never beaten",
       fill=(170, 30, 30), font=f_lab)
d.text((fx(16.5), fy(26) - 16), "model:  r_max ~ ln x", fill=(120, 120, 120), font=f_lab)
d.text((fx(0.9), fy(78)), "78 known good examples (complete below 1e45)", fill=(40, 40, 40), font=f_lab)
d.text((fx(0.9), fy(60)), "each dot is one x", fill=(90, 90, 90), font=f_lab)

img.save(OUT)
print("saved", OUT)
