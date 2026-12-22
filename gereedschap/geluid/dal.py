# SPDX-License-Identifier: GPL-3.0-or-later
"""Het pakket `dal`: geluid dat meer dan een latere aflevering nodig heeft. Het gaat altijd voor dat van de aflevering open (spel/pakketten.json: p-dal). De recepten blijven staan waar ze
gemaakt zijn; hier staat alleen wat er verhuist. De stemmen (Kluit, Dot, de molenaar, Tuur, de draak, het kleintje, Boem) hebben pak='dal' in FIGUUR in taal.py."""
from klank import PAK
import afl2
from plekken import p

PAK_ = 'dal'
for naam in ('sfeer/regen', 'geluid/lampjes'): PAK[naam] = PAK_          # de regen valt in 2 en 5; de lampjes gaan aan in 2 en 3

PLEKKEN = {'wagon': p("gras", "weide", ["vogel", "vogel", "blaadjes", "vleugels"])}
# Wat het weer met een plek doet die niet luw is: een andere laag, en andere losse geluidjes. Is de trein weg, dan zucht er op `station` ook geen locomotief meer.
WEER = {'regen': {'sfeer': 'regen', 'los': ['druppel', 'druppel', 'plonsje']}}
ZONDER_TREIN = {'station': 'weide'}
