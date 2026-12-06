"""Generates the app icons (a blue rounded square with a note-and-pencil mark).

Usage: python3 tool/make_icons.py   (needs Pillow)
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

ACCENT = (47, 123, 246, 255)
WHITE = (255, 255, 255, 255)
SS = 4  # supersampling factor


def mark(size: int, maskable: bool) -> Image.Image:
    s = size * SS
    img = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if maskable:
        d.rectangle([0, 0, s, s], fill=ACCENT)  # full bleed; the OS crops it
        scale = 0.72  # keep the glyph inside the maskable safe zone
    else:
        d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.22), fill=ACCENT)
        scale = 1.0

    def p(x: float, y: float) -> tuple[float, float]:
        """Maps unit-square coordinates to pixels, centred and scaled."""
        return (s / 2 + (x - 0.5) * s * scale, s / 2 + (y - 0.5) * s * scale)

    # Text lines.
    line_h = 0.055
    for y, x2 in ((0.34, 0.60), (0.47, 0.60), (0.60, 0.44)):
        (ax, ay), (bx, by) = p(0.23, y - line_h / 2), p(x2, y + line_h / 2)
        d.rounded_rectangle([ax, ay, bx, by], radius=(by - ay) / 2, fill=WHITE)

    # Pencil, drawn along its axis then rotated 45 degrees.
    angle = math.radians(-45)
    cx, cy = 0.64, 0.64
    half_w, body, tip = 0.055, 0.20, 0.10

    def rot(x: float, y: float) -> tuple[float, float]:
        return p(cx + x * math.cos(angle) - y * math.sin(angle), cy + x * math.sin(angle) + y * math.cos(angle))

    body_pts = [rot(-body, -half_w), rot(body, -half_w), rot(body, half_w), rot(-body, half_w)]
    tip_pts = [rot(body, -half_w), rot(body + tip, 0), rot(body, half_w)]
    d.polygon(body_pts, fill=WHITE)
    d.polygon(tip_pts, fill=WHITE)
    # Separator between pencil body and tip, and the eraser end.
    sep = [rot(body - 0.012, -half_w), rot(body + 0.012, -half_w), rot(body + 0.012, half_w), rot(body - 0.012, half_w)]
    d.polygon(sep, fill=ACCENT)
    cut = [rot(-body + 0.045, -half_w), rot(-body + 0.065, -half_w), rot(-body + 0.065, half_w), rot(-body + 0.045, half_w)]
    d.polygon(cut, fill=ACCENT)

    return img.resize((size, size), Image.LANCZOS)


root = Path(__file__).resolve().parent.parent / 'web'
mark(192, False).save(root / 'icons' / 'Icon-192.png')
mark(512, False).save(root / 'icons' / 'Icon-512.png')
mark(192, True).save(root / 'icons' / 'Icon-maskable-192.png')
mark(512, True).save(root / 'icons' / 'Icon-maskable-512.png')
mark(64, False).save(root / 'favicon.png')
print('icons written to', root)
