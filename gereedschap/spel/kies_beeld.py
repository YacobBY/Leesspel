#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De plaatjes van het blad `kies`: per aflevering 48 x 48 kunstpixels, uitgesneden uit beeld dat er al is en gehalveerd -> spel/beeld/kies.png en .json.
Voorlopig: tekent de kunstploeg eigen plaatjes, dan vervangen die de twee bestanden (zelfde namen: aflevering1 tot aflevering6)."""
import json, os
from PIL import Image
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../spel')
BRON = [('schermen/titel/beeld/dal.png', 10, 280), ('jaargetijden/herfst/station/achter.png', 170, 32), ('jaargetijden/winter/sneeuwtop/achter.png', 14, 62),
        ('plekken/sterrenwacht/achter.png', 124, 64), ('jaargetijden/lente/bijenwei/achter.png', 150, 42), ('plekken/strand/achter.png', 100, 60)]
uit = Image.new('RGBA', (48 * len(BRON), 48)); platen = {}
for i, (pad, x, y) in enumerate(BRON):
    if not os.path.exists(os.path.join(S, pad)): pad = pad.replace('jaargetijden/winter/', 'plekken/')
    b = Image.open(os.path.join(S, pad)).convert('RGB').crop((x, y, x + 96, y + 96)).resize((48, 48), Image.BOX)
    uit.paste(b.quantize(40).convert('RGBA'), (48 * i, 0)); platen['aflevering%d' % (i + 1)] = {'x': 48 * i, 'y': 0, 'b': 48, 'h': 48, 'dx': 0, 'dy': 0}

# aflevering 2: de grote hoorn van het perron, een op een
st = Image.open(os.path.join(S, 'jaargetijden/herfst/station/achter.png')).convert('RGBA')
for atlas, naam, x, z, y in [('plekken/station/dingen', 'klok#0', 12, 40, 36), ('beeld/dal', 'hoorn_gloeit#1', 12, 53, 26)]:
    q = json.load(open(os.path.join(S, atlas + '.json')))['platen'][naam]
    st.alpha_composite(Image.open(os.path.join(S, atlas + '.png')).convert('RGBA').crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])), (int((x - z) * 2 + 135 + q['dx']), int(x + z - 2 * y + 96 + q['dy'])))
uit.paste(st.crop((25, 72, 73, 120)), (48, 0))
uit.save(os.path.join(S, 'beeld/kies.png'), optimize=True)
open(os.path.join(S, 'beeld/kies.json'), 'w').write(json.dumps({'platen': platen}) + '\n')
