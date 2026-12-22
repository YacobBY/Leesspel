#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Tekent het icoon (een open boek met een pootje erboven, 32 x 32 pixels) naar spel/icoon.svg en spel/web/icoon-*.png."""
import os
from PIL import Image, ImageDraw
SPEL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../spel")
INKT, PAPIER, SCHADUW, PAARS, DONKER, ROZE, REGEL = "#4b3f52", "#fffaf0", "#e8dccb", "#cbb9e6", "#b19fcb", "#b3245f", "#a99bb5"


def boek(d, x, y):
    for k in (0, 1):                                  # twee bladzijden, links en rechts gespiegeld
        def r(a, b, c, e, kleur):
            if k:
                a, c = 23 - c, 23 - a
            d.rectangle((x + a, y + b, x + c, y + e), fill=kleur)
        r(0, 2, 11, 15, INKT)
        r(2, 1, 10, 1, INKT)
        r(1, 3, 11, 13, PAPIER)
        r(2, 2, 10, 2, PAPIER)
        r(10, 3, 11, 13, SCHADUW)
        r(1, 14, 10, 14, SCHADUW)
        for i, lang in ((5, 6), (8, 6), (11, 4)):
            d.rectangle((x + 3 + 11 * k, y + i, x + 2 + lang + 11 * k, y + i), fill=REGEL)
    d.rectangle((x + 11, y + 2, x + 12, y + 15), fill=INKT)


def poot(d, x, y):
    for a, b in ((0, 2), (3, 0), (6, 0), (9, 2)):
        d.rectangle((x + a, y + b, x + a + 1, y + b + 2), fill=ROZE)
    d.rectangle((x + 3, y + 5, x + 7, y + 5), fill=ROZE)
    d.rectangle((x + 2, y + 6, x + 8, y + 8), fill=ROZE)


def teken(rond):
    im = Image.new("RGBA", (32, 32), PAARS if rond else (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if not rond:
        for i, in_ in enumerate((4, 2, 1, 1)):
            d.rectangle((in_, i, 31 - in_, 31 - i), fill=DONKER)
        d.rectangle((0, 4, 31, 27), fill=DONKER)
        for i, in_ in enumerate((4, 2, 1, 1)):
            d.rectangle((in_, i, 31 - in_, 29 - i), fill=PAARS)
        d.rectangle((0, 4, 31, 25), fill=PAARS)
    poot(d, 10, 2 if not rond else 4)
    boek(d, 4, 12)
    return im


gewoon = teken(False)
for m in (128, 192, 512):
    gewoon.resize((m, m), Image.NEAREST).save(f"{SPEL}/web/icoon-{m}.png", optimize=True)
teken(True).resize((512, 512), Image.NEAREST).save(f"{SPEL}/web/icoon-rond-512.png", optimize=True)
uit = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="128" height="128" shape-rendering="crispEdges">']
for y in range(32):
    x = 0
    while x < 32:
        p, b = gewoon.getpixel((x, y)), x
        while x < 32 and gewoon.getpixel((x, y)) == p:
            x += 1
        if p[3]:
            uit.append('<rect x="%d" y="%d" width="%d" height="1" fill="#%02x%02x%02x"/>' % (b, y, x - b, *p[:3]))
open(f"{SPEL}/icoon.svg", "w").write("".join(uit) + "</svg>\n")
