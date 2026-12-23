#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De foto bij "En nu ..." (schermen/vorige): waar aflevering 2 begint te spelen, 200 x 150 kunstpixels -> spel/verhaal/aflevering2/nu.png.
Zet op de plaat van de heg neer wat er staat, met de platen van het spel zelf en Soes in haar hoed, en geeft het blad de doffe kleur van het begin (zoals avond.gdshader)."""
import json, os, re
from PIL import Image
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../spel')
PLEK, KNIP = 'heg', (38, 64)
gd = open(os.path.join(S, 'schermen/wereld/avondlicht.gd')).read()
RIJ = [tuple(int(k[i:i + 2], 16) for i in (0, 2, 4)) for k in re.findall(r'"([0-9a-f]{6})"', re.search(r'"dof": \[([^\]]*)\]', gd).group(1))]
def vel(naam):
    b = Image.open(os.path.join(S, 'plekken', PLEK, naam)).convert('RGBA'); m = os.path.join(S, 'jaargetijden/blad', PLEK, naam)
    if os.path.exists(m):
        m = Image.open(m).convert('RGBA'); p, q = b.load(), m.load()
        for y in range(b.height):
            for x in range(b.width):
                if q[x, y][3] > 127 and p[x, y][3] > 2:
                    r, g, bl, a = p[x, y]; t = (0.90 - (0.30 * r + 0.59 * g + 0.11 * bl) / 255) / 0.54 * 6
                    p[x, y] = RIJ[max(0, min(6, int(t + 0.5)))] + (a,)
    return b
lees = lambda f: json.load(open(os.path.join(S, f)))
grond, dingen = vel('achter.png'), vel('dingen.png')
plek, platen = lees(f'plekken/{PLEK}/plek.json'), lees(f'plekken/{PLEK}/dingen.json')['platen']
poes, poes_vel = lees('beeld/dieren/poes@dommel.json')['platen'], Image.open(os.path.join(S, 'beeld/dieren/poes@dommel.png')).convert('RGBA')
def neer(lijst, bron, naam, x, z, y):
    q = lijst.get(naam) or lijst[naam + '#0']
    px, py = round((x - z) * 2) + plek['oorsprong'][0] + q['dx'], round(x + z - 2 * y) + plek['oorsprong'][1] + q['dy']
    laag = Image.new('RGBA', grond.size); laag.paste(bron.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])), (px, py)); grond.alpha_composite(laag)
hx, hz, hk, hy = plek['staan']['hoed'][:4]
rij = [(-1e4 if d.get('ver') else d['x'] + d['z'] + d.get('d', 0), i, d) for i, d in enumerate(plek['dingen'])]
hoed = [r[0] for r in rij if r[2]['id'].startswith('grote_hoed')]
for _, _, d in sorted(rij + [(sum(hoed) / len(hoed), -1, None)], key=lambda r: r[:2]):
    if d is None: neer(poes, poes_vel, f'poes@dommel/lig/{hk}', hx, hz, hy)
    elif d['id'] not in ('rad', 'waai'): neer(platen, dingen, d['plaat'], d['x'], d['z'], d.get('y', 0))
uit = os.path.join(S, 'verhaal/aflevering2/nu.png')
grond.crop((*KNIP, KNIP[0] + 200, KNIP[1] + 150)).convert('RGB').quantize(220).save(uit, optimize=True)
print('verhaal/aflevering2/nu.png', os.path.getsize(uit))
