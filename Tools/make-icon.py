#!/usr/bin/env python3
"""Builds the AMS Seedboard app icon: a flat calm blue tile with the white hand-drawn "seed with branches"
(AMS-Icons AppMark.seedSprout). One thin 0.65 stroke on the 24-point grid, round ends, symbol ~70 % of the tile.
iPhone picture: RGB, no transparency, square corners. Mac pictures: rounded tile with a little room around it.

Writes App/Resources/Assets.xcassets/AppIcon.appiconset (icon-1024.png + Mac sizes + Contents.json).
Run:  python3 Tools/make-icon.py        (needs Pillow)
"""
import json, math, os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TILE_COLOUR = (0x4A, 0x8C, 0xEE)
WHITE = (255, 255, 255)
STROKE = 0.65
SHARE = 1.13


def bez(p0, c1, c2, p1, n=40):
    pts = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        pts.append((u**3 * p0[0] + 3 * u * u * t * c1[0] + 3 * u * t * t * c2[0] + t**3 * p1[0],
                    u**3 * p0[1] + 3 * u * u * t * c1[1] + 3 * u * t * t * c2[1] + t**3 * p1[1]))
    return pts


def ellipse(cx, cy, rx, ry, n=64):
    import math
    return [(cx + rx * math.cos(2 * math.pi * i / n), cy + ry * math.sin(2 * math.pi * i / n)) for i in range(n + 1)]


# AMS-Icons seedSprout (24 grid): seed, three branches, three end dots.
# Every branch starts exactly ON the seed's outline and ends exactly ON its end circle's outline.
SEED = (7.4, 12, 2.8, 4)          # cx, cy, rx, ry
R = 1.7
DOTS = [(17.7, 6.5), (17.3, 12), (17.7, 17.5)]


def on_seed(deg):
    cx, cy, rx, ry = SEED
    a = math.radians(deg)
    return (cx + rx * math.cos(a), cy + ry * math.sin(a))


def on_dot(c, deg):
    a = math.radians(deg)
    return (c[0] + R * math.cos(a), c[1] + R * math.sin(a))


def branch(deg, dot, dot_deg, c1, c2):
    p0 = on_seed(deg)
    p1 = on_dot(dot, dot_deg)
    return bez(p0, (p0[0] + c1[0], p0[1] + c1[1]), (p1[0] + c2[0], p1[1] + c2[1]), p1)


LINES = [
    ellipse(*SEED),
    branch(0, DOTS[1], 180, (2.2, 0), (-1.5, 0)),            # middle: straight line
    branch(-28, DOTS[0], 180, (2.0, -2.6), (-2.8, 0)),       # top
    branch(28, DOTS[2], 180, (2.0, 2.6), (-2.8, 0)),         # bottom
] + [ellipse(c[0], c[1], R, R) for c in DOTS]


def draw_glyph(d, size, share, stroke):
    k = size * share / 24.0
    o = size / 2 - 12 * k
    w = max(1, round(stroke * k))
    for i, pts in enumerate(LINES):
        xy = [(o + x * k, o + y * k) for x, y in pts]
        d.line(xy, fill=WHITE, width=w, joint="curve")
        ends = [xy[0]] if (i == 0 or i >= 4) else []   # closed shapes: one dot hides the seam; branches end flat, exactly on the outlines
        for x, y in ends:
            d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=WHITE)


def phone_icon(ss=4):
    s = 1024 * ss
    img = Image.new("RGB", (s, s), TILE_COLOUR)
    draw_glyph(ImageDraw.Draw(img), s, SHARE, STROKE)
    return img.resize((1024, 1024), Image.LANCZOS)


def mac_icon(px, ss=4):
    stroke = STROKE if px > 64 else 1.1
    s = 1024 * ss
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    m = 100 * ss
    d.rounded_rectangle([m, m, s - m, s - m], radius=185 * ss, fill=TILE_COLOUR + (255,))
    draw_glyph(d, s, 0.85 * SHARE, stroke)
    return img.resize((px, px), Image.LANCZOS)


if __name__ == "__main__":
    folder = os.path.join(ROOT, "App", "Resources", "Assets.xcassets", "AppIcon.appiconset")
    os.makedirs(folder, exist_ok=True)
    phone_icon().save(os.path.join(folder, "icon-1024.png"))
    images = [{"filename": "icon-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}]
    for base in (16, 32, 128, 256, 512):
        for scale in (1, 2):
            name = f"mac-{base}.png" if scale == 1 else f"mac-{base}@2x.png"
            mac_icon(base * scale).save(os.path.join(folder, name))
            images.append({"filename": name, "idiom": "mac", "scale": f"{scale}x", "size": f"{base}x{base}"})
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump({"images": images, "info": {"author": "xcode", "version": 1}}, f, indent=1)
    print("icon written; iPhone picture mode:", Image.open(os.path.join(folder, "icon-1024.png")).mode)
