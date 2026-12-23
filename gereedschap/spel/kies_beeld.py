#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De kleine plaatjes voor het scherm `vorige` en van "En nu ..." (de grote foto's van het beginscherm: gereedschap/kunst/bak.sh kies_groot): per aflevering 48 x 48 kunstpixels, uitgesneden uit beeld dat er al is en gehalveerd -> spel/beeld/kies.png en .json.
Ligt er een eigen plaatje in kies/aflevering<nr>.png (vierkant, 48 of 96, liefst 1 op 1 uit het spel), dan gaat dat voor."""
import json, os
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); S = os.path.join(H, '../../spel')
BRON = [('schermen/titel/beeld/dal.png', 10, 280), ('jaargetijden/herfst/station/achter.png', 170, 32), ('jaargetijden/winter/sneeuwtop/achter.png', 14, 62),
        ('plekken/sterrenwacht/achter.png', 124, 64), ('jaargetijden/lente/bijenwei/achter.png', 150, 42), ('plekken/strand/achter.png', 100, 60)]
beelden = []
for i, (pad, x, y) in enumerate(BRON):
    eigen = os.path.join(H, 'kies/aflevering%d.png' % (i + 1))
    if os.path.exists(eigen): beelden.append(Image.open(eigen).convert('RGB').quantize(48, dither=0).convert('RGBA')); continue
    if not os.path.exists(os.path.join(S, pad)): pad = pad.replace('jaargetijden/winter/', 'plekken/')
    beelden.append(Image.open(os.path.join(S, pad)).convert('RGB').crop((x, y, x + 96, y + 96)).resize((48, 48), Image.BOX).quantize(40).convert('RGBA'))
uit = Image.new('RGBA', (sum(b.width for b in beelden), max(b.height for b in beelden))); platen = {}; links = 0
for i, b in enumerate(beelden):
    uit.paste(b, (links, 0)); platen['aflevering%d' % (i + 1)] = {'x': links, 'y': 0, 'b': b.width, 'h': b.height, 'dx': 0, 'dy': 0}; links += b.width
uit.save(os.path.join(S, 'beeld/kies.png'), optimize=True)
open(os.path.join(S, 'beeld/kies.json'), 'w').write(json.dumps({'platen': platen}) + '\n')
