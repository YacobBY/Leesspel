#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt spel/letters/Leesletter-*.ttf: Andika van SIL, met alleen onze tekens en een kleinere regelhoogte.

  python3 gereedschap/spel/letters.py <map met Andika-Regular.ttf en Andika-Bold.ttf>

Bron: https://github.com/google/fonts/tree/main/ofl/andika (OFL 1.1). "Andika" en "SIL" zijn voorbehouden namen,
dus de ingekorte versie heet anders. De licentie staat in spel/letters/OFL-Leesletter.txt.
Tekst met een teken dat hier niet in zit, blijft in het spel onzichtbaar; tests/test_stijl.gd kijkt dat na."""
import os
import sys
from fontTools import subset
from fontTools.ttLib import TTFont

TEKENS = (
    "".join(chr(c) for c in range(0x20, 0x7F))
    + "áàäâéèëêíìïîóòöôúùüûçñÁÀÄÂÉÈËÊÍÌÏÎÓÒÖÔÚÙÜÛÇÑĳĲ"
    + "‘’‚“”„–—…·•€°×÷½\u00a0"
)
REGELHOOGTE = 1.4      # Andika zelf rekent 1,61
BOVEN = 0.72           # deel van de regel boven de grondlijn

bron = sys.argv[1]
uit = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../spel/letters")
for soort in ("Regular", "Bold"):
    f = TTFont(os.path.join(bron, "Andika-%s.ttf" % soort))
    mist = [t for t in TEKENS if ord(t) not in f.getBestCmap()]
    if mist:
        sys.exit("Andika mist: %s" % mist)
    o = subset.Options()
    o.layout_features = ["kern", "mark", "mkmk", "ccmp", "locl"]
    o.name_IDs = ["*"]
    o.notdef_outline = True
    s = subset.Subsetter(o)
    s.populate(text=TEKENS)
    s.subset(f)
    em = f["head"].unitsPerEm
    boven, onder = round(em * REGELHOOGTE * BOVEN), round(em * REGELHOOGTE * (1 - BOVEN))
    h, os2 = f["hhea"], f["OS/2"]
    h.ascent, h.descent, h.lineGap = boven, -onder, 0
    os2.sTypoAscender, os2.sTypoDescender, os2.sTypoLineGap = boven, -onder, 0
    os2.usWinAscent, os2.usWinDescent = boven, onder
    n = f["name"]
    for wat in {r.nameID for r in n.names} - {0, 2, 13, 14}:      # auteursrecht en licentie blijven staan
        n.removeNames(nameID=wat)
    for wat, tekst in ((1, "Leesletter"), (3, "Leesletter-%s-1" % soort), (4, "Leesletter %s" % soort),
                       (5, "Version 1.0"), (6, "Leesletter-%s" % soort)):
        n.setName(tekst, wat, 3, 1, 0x409)
    doel = os.path.normpath(os.path.join(uit, "Leesletter-%s.ttf" % soort))
    f.save(doel)
    print(doel, os.path.getsize(doel), "B")
