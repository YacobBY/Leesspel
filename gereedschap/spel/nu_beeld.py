#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De foto bij "En nu ..." (schermen/vorige): waar een aflevering begint te spelen, 200 x 150 kunstpixels -> spel/verhaal/aflevering2/nu.png.
Zet op de herfstplaat van het perron neer wat er staat, met de platen van het spel zelf, en geeft het blad de doffe kleur van het begin (zoals avond.gdshader)."""
import json, os, re
from PIL import Image
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../spel')
KNIP = (6, 54)
WEG = ['ballonnen_twee', 'losse_ballon', 'sleep', 'spoor_leeg', 'dop', 'schaap', 'rad']
gd = open(os.path.join(S, 'schermen/wereld/avondlicht.gd')).read()
RIJ = [tuple(int(k[i:i + 2], 16) for i in (0, 2, 4)) for k in re.findall(r'"([0-9a-f]{6})"', re.search(r'"dof": \[([^\]]*)\]', gd).group(1))]
_vel = {}
def vel(json_pad, png, masker):
    if json_pad not in _vel:
        b = Image.open(os.path.join(S, png)).convert('RGBA'); m = os.path.join(S, masker)
        if os.path.exists(m):
            m = Image.open(m).convert('RGBA'); p, q = b.load(), m.load()
            for y in range(b.height):
                for x in range(b.width):
                    if q[x, y][3] > 127 and p[x, y][3] > 2:
                        r, g, bl, a = p[x, y]; t = (0.90 - (0.30 * r + 0.59 * g + 0.11 * bl) / 255) / 0.54 * 6
                        p[x, y] = RIJ[max(0, min(6, int(t + 0.5)))] + (a,)
        _vel[json_pad] = (json.load(open(os.path.join(S, json_pad)))['platen'] if json_pad else None, b)
    return _vel[json_pad]
_, grond = vel('', 'jaargetijden/herfst/station/achter.png', 'jaargetijden/blad/station/achter.png')
grond = grond.copy()
plek = json.load(open(os.path.join(S, 'plekken/station/plek.json')))
afl = json.load(open(os.path.join(S, 'verhaal/aflevering2/aflevering.json')))
nieuw = {t['ding'][8:]: t['beeld'] for t in reversed(afl['toestanden']) if t['ding'].startswith('station/') and t.get('als') is None and t['beeld']}
bij = [d for d in afl['wereld']['erbij']['station']['dingen'] if 'als' not in d]
dal = [d for d in json.load(open(os.path.join(S, 'verhaal/dal.json')))['erbij']['station']['dingen']]
dingen = [d for d in plek['dingen'] if d['id'] not in [b['id'] for b in bij]] + bij + dal
nieuw['hoorn'] = 'hoorn_scheef'; nieuw['boom'] = 'boom_ligt'; nieuw['boom_voor'] = 'boom_voor'; nieuw['rem'] = 'rem'
def neer(platen, bron, naam, x, z, y):
    q = platen.get(naam) or platen.get(naam + '#0')
    if not q: return
    px = round((x - z) * 2) + 135 + q['dx']; py = round(x + z - 2 * y) + 96 + q['dy']
    stuk = bron.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])); laag = Image.new('RGBA', grond.size); laag.paste(stuk, (px, py)); grond.alpha_composite(laag)
VEL = {'': ('plekken/station/dingen.json', 'jaargetijden/herfst/station/dingen.png', 'jaargetijden/blad/station/dingen.png'), 'afl2': ('beeld/afl2.json', 'beeld/afl2.png', 'jaargetijden/blad/afl2.png'), 'dal': ('beeld/dal.json', 'beeld/dal_herfst.png', 'jaargetijden/blad/dal.png')}
lijst = [(d['x'] + d['z'] + d.get('d', 0), d) for d in dingen if d['id'] not in WEG]
lijst.append((159, {'id': 'tinus', 'x': 95, 'z': 64}))
for _, d in sorted(lijst, key=lambda r: r[0]):
    if d['id'] == 'tinus':
        w = json.load(open(os.path.join(S, 'beeld/dieren/wasbeer.json')))['platen']; neer(w, Image.open(os.path.join(S, 'beeld/dieren/wasbeer.png')).convert('RGBA'), 'wasbeer/sip/3', d['x'], d['z'], 0); continue
    p, b = vel(*VEL[d.get('atlas', '')]); neer(p, b, nieuw.get(d['id'], d.get('plaat', d['beeld'][0])), d['x'], d['z'], d.get('y', 0))
grond.crop((*KNIP, KNIP[0] + 200, KNIP[1] + 150)).convert('RGB').quantize(220).save(os.path.join(S, 'verhaal/aflevering2/nu.png'), optimize=True)
print('verhaal/aflevering2/nu.png', os.path.getsize(os.path.join(S, 'verhaal/aflevering2/nu.png')))
