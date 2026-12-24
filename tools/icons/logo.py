"""Draws the add-on's picture for its project page after the house recipe (programmierung.md B4): a map pin in
#191919 on white with an armchair cut out, the brand spectrum through its lower part.

python tools/icons/logo.py    writes assets/logo.png
"""
import os

from PIL import Image, ImageDraw

S = 8  # drawn five times larger, then reduced
N = 256 * S
SIZE = 400  # what CurseForge asks for
ASSETS = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "assets")


def r(*v):
    return [x * S for x in v]


def pin_with_armchair(d):
    """The way to the decor. 255 is ink, 0 is cut out."""
    d.ellipse(r(38, 14, 218, 194), fill=255)
    d.polygon(r(52, 152, 204, 152, 128, 246), fill=255)
    d.rounded_rectangle(r(96, 58, 160, 118), radius=16 * S, fill=0)   # back
    d.rounded_rectangle(r(78, 92, 102, 142), radius=11 * S, fill=0)   # arms
    d.rounded_rectangle(r(154, 92, 178, 142), radius=11 * S, fill=0)
    d.rectangle(r(90, 114, 166, 142), fill=0)                         # seat
    d.rectangle(r(88, 140, 100, 154), fill=0)                         # feet
    d.rectangle(r(156, 140, 168, 154), fill=0)
    d.rectangle(r(100, 112, 156, 118), fill=255)                      # edge of the seat


mask = Image.new("L", (N, N), 0)
pin_with_armchair(ImageDraw.Draw(mask))
left, top, right, bottom = mask.getbbox()
spectrum = Image.open(os.path.join(ASSETS, "expectrum-1191724.png")).convert("RGBA")
spectrum = spectrum.resize((right - left, int((bottom - top) * 1.5)))
ink = Image.new("RGBA", (N, N), "#191919")
ink.alpha_composite(spectrum, (left, top - int((bottom - top) * 0.08)))
logo = Image.new("RGBA", (N, N), "white")
logo.paste(ink, (0, 0), mask)
logo.convert("RGB").resize((SIZE, SIZE), Image.LANCZOS).save(os.path.join(ASSETS, "logo.png"))
