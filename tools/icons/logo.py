"""Draws the add-on's picture for its project page: a map pin in #191919 on white with an armchair cut out, the
brand spectrum through its lower part. The spectrum is picture 1191724 by GLopezR on Pixabay, of 2016 (CC0).

python tools/icons/logo.py    writes assets/logo.png
"""
import math
import os

from PIL import Image, ImageDraw

S = 4  # drawn five times larger on a grid of 512, then reduced
N = 512 * S
SIZE = 400  # what CurseForge asks for
ASSETS = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "assets")


def r(*v):
    return [x * S for x in v]


def pin(d):
    """The way to the decor: a round head, a rounded tip and sides that touch both. 255 is ink."""
    head, big, tip, small = 200, 176, 470, 16   # height and radius of either
    c = (big - small) / (tip - head)
    s = math.sqrt(1 - c * c)
    d.ellipse(r(256 - big, head - big, 256 + big, head + big), 255)
    d.ellipse(r(256 - small, tip - small, 256 + small, tip + small), 255)
    d.polygon(r(256 - big * s, head + big * c, 256 + big * s, head + big * c,
                256 + small * s, tip + small * c, 256 - small * s, tip + small * c), 255)


def armchair(d):
    """The decor, cut out of the pin (0), with a gap of ink between its parts."""
    k = 2.08

    def part(left, top, right, bottom, radius, fill):
        d.rounded_rectangle(r(152 + left * k, 112 + top * k, 152 + right * k, 112 + bottom * k), radius * k * S, fill)

    part(14, 0, 86, 62, 22, 0)                        # back
    for left in (0, 76):                              # arms
        part(left - 4, 30, left + 28, 92, 16, 255)
        part(left, 34, left + 24, 88, 12, 0)
    part(24, 48, 76, 92, 0, 255)                      # seat
    part(28, 52, 72, 88, 8, 0)


mask = Image.new("L", (N, N), 0)
draw = ImageDraw.Draw(mask)
pin(draw)
armchair(draw)
left, top, right, bottom = mask.getbbox()
spectrum = Image.open(os.path.join(ASSETS, "expectrum-1191724.png")).convert("RGBA")
spectrum = spectrum.resize((right - left, int((bottom - top) * 1.5)))
ink = Image.new("RGBA", (N, N), "#191919")
ink.alpha_composite(spectrum, (left, top - int((bottom - top) * 0.08)))
logo = Image.new("RGBA", (N, N), "white")
logo.paste(ink, (0, 0), mask)
logo.convert("RGB").resize((SIZE, SIZE), Image.LANCZOS).save(os.path.join(ASSETS, "logo.png"))
