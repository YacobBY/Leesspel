#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De beelden van aflevering 5 buiten het verhaal zelf. Opnieuw draaien als plekken/busbuik, de portretten van de kikkers of erbij5 opnieuw gebakken is.
  spel/verhaal/aflevering5/nu.png               de foto bij "En nu ...": je bed staat in de buik van de brievenbus, met een postzegel erop
  kies/aflevering5.png                          het plaatje op het blad met verhalen: Boem zingt en het regent brieven; draai daarna kies_beeld.py
De vaste foto in het plakboek (kunst/onderdelen/platen/aflevering5.png) is het koor in het moeras: die plek bleef zoals hij was."""
import json, os
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(H, '../../spel/')
lees = lambda q: json.load(open(B + q))
beeld = lambda q: Image.open(B + q).convert('RGBA')
knip = lambda b, q: b.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h']))

def plaat(id, weg=()):
    """Een plek met alles wat er staat bij het begin, zoals in nu_beeld3.py."""
    p, m = lees(f'plekken/{id}/plek.json'), f'plekken/{id}/'
    o, im, at, pl = p['oorsprong'], beeld(m + 'achter.png'), beeld(m + 'dingen.png'), lees(m + 'dingen.json')['platen']
    lijst = []
    for d in p['dingen']:
        q = pl.get(d['beeld'][0])
        if d['id'] in weg or not q: continue
        lijst.append((-1 if d.get('ver') else d['x'] + d['z'] + d.get('d', 0), knip(at, q), round((d['x'] - d['z']) * 2) + o[0] + q['dx'], round(d['x'] + d['z'] - 2 * d.get('y', 0)) + o[1] + q['dy']))
    uit = Image.new('RGBA', (im.width + 200, im.height + 200)); uit.paste(im, (100, 100))
    for _, b, x, y in sorted(lijst, key=lambda t: t[0]): uit.alpha_composite(b, (max(0, x + 100), max(0, y + 100)))
    return uit.crop((100, 100, 100 + im.width, 100 + im.height))

bus = plaat('busbuik', ('bedplek', 'gleuf', 'gleuflucht', 'gleuflicht_regen'))
X, Y = 18, 100
bus.crop((X, Y, X + 200, Y + 150)).convert('RGB').quantize(128, dither=0).save(B + 'verhaal/aflevering5/nu.png', optimize=True)

def zing():
    """Boem met zijn mond open, midden in een bui van brieven, op 96 x 96."""
    rij = [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in 'e8f6fb cdebf8 b0def4 93cfef 79bfe8'.split()]
    uit = Image.new('RGBA', (96, 96)); p = uit.load()
    for y in range(96):
        for x in range(96):
            r = ((x + .5 - 48) ** 2 + ((y + .5 - 52) * 1.1) ** 2) ** .5 / 14.5 + (.3 if (x + y) % 2 else 0)
            p[x, y] = rij[max(0, min(4, int(r)))] + (255,)
            if y > 84 + ((x - 48) / 48) ** 2 * 7 - (1 if x // 5 % 2 else 0): p[x, y] = (132, 185, 116, 255) if y > 87 + ((x - 48) / 48) ** 2 * 7 else (163, 206, 126, 255)
    a, v = lees('beeld/afl5.json')['platen'], beeld('beeld/afl5.png')
    brief = [knip(v, a[f'brief_valt#{k}']) for k in range(2)]
    def leg(k, x, y, om=False):
        b = brief[k].transpose(Image.FLIP_LEFT_RIGHT) if om else brief[k]
        q = Image.new('RGBA', (96 + 80, 96 + 80)); q.alpha_composite(b, (x + 40 - b.width // 2, y + 40 - b.height // 2)); uit.alpha_composite(q.crop((40, 40, 136, 136)))
    for w in ((0, 13, 13), (1, 81, 9, True), (0, 89, 38, True), (1, 7, 40), (0, 87, 68), (1, 8, 72, True)): leg(*w)
    q = lees('beeld/portretten/boem.json')['platen']['boem/blij/2']
    uit.alpha_composite(knip(beeld('beeld/portretten/boem.png'), q), (48 + q['dx'], 95 + q['dy']))
    leg(0, 47, 13)
    return uit

zing().convert('RGB').save(H + '/kies/aflevering5.png', optimize=True)
