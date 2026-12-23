#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De foto bij "En nu ..." van aflevering 3 (je wordt wakker in je bed, in de kas van Knol) -> spel/verhaal/aflevering3/nu.png, en het plaatje van het blad
`kies` (de oven als iglo) -> kies/aflevering3.png; draai daarna kies_beeld.py. Ook de vaste plakboekfoto (kunst/onderdelen/platen/aflevering3.png, daarna bak.sh plakboek_platen).
Opnieuw draaien als plekken/kas plekken/bakkerij_winter of plekken/markt_kamer opnieuw gebakken is."""
import json, os, random
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(H, '../../spel/')
def plaat(id, weg=(), los=(), jaar='', erbij=()):
    p = json.load(open(f'{B}plekken/{id}/plek.json')); m = f'{B}plekken/{id}/'; o = p['oorsprong']; L = []
    v = f'{B}jaargetijden/{jaar}/{id}/' if jaar else m
    im, at, pl = Image.open(v + 'achter.png').convert('RGBA'), Image.open(v + 'dingen.png').convert('RGBA'), json.load(open(m + 'dingen.json'))['platen']
    knip = lambda b, q: b.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h']))
    for d in p['dingen']:
        q = pl.get(d['beeld'][0])
        if d['id'] in weg or not q: continue
        L.append((-1 if d.get('ver') else d['x'] + d['z'] + d.get('d', 0) + o[1], knip(at, q), round((d['x'] - d['z']) * 2) + o[0] + q['dx'], round(d['x'] + d['z'] - 2 * d.get('y', 0)) + o[1] + q['dy']))
    for naam, x, z, y in erbij: L.append((x + z + o[1] + y, knip(at, pl[naam]), round((x - z) * 2) + o[0] + pl[naam]['dx'], round(x + z) + o[1] + pl[naam]['dy']))
    for naam, stand, x, y in los:
        d = json.load(open(f'{B}beeld/dieren/{naam}.json'))['platen']; q = d[[n for n in d if n.startswith(f'{naam}/{stand}')][0]]
        L.append((y, knip(Image.open(f'{B}beeld/dieren/{naam}.png').convert('RGBA'), q), x + q['dx'], y + q['dy']))
    uit = Image.new('RGBA', (470, 560)); uit.paste(im, (100, 100))
    for _, a, x, y in sorted(L, key=lambda t: t[0]): uit.alpha_composite(a, (max(0, x + 100), max(0, y + 100)))
    return uit
random.seed(4)
nu = plaat('kas', ['ijsbloem', 'tent'], [('wasbeer', 'rust', 62, 240)]).crop((135, 214, 335, 364)).convert('RGB'); px = nu.load()
for i in range(70):                                       # vlokken, zoals de motor ze laat vallen
    x, y = random.randrange(2, 197), random.randrange(2, 147)
    for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)) if i % 3 == 0 else ((0, 0), (0, 1)): px[x + dx, y + dy] = (255, 255, 255)
nu.quantize(128, dither=0).save(B + 'verhaal/aflevering3/nu.png', optimize=True)
plaat('bakkerij_winter', ['emmer', 'druppels']).crop((182, 196, 278, 292)).convert('RGB').save(H + '/kies/aflevering3.png', optimize=True)
plaat('markt_kamer', [], [('gans@dons', 'rust', 108, 225)], 'winter', [(n, 127.5, 94.5, i / 10) for i, n in enumerate(('lijf_rond', 'kop_oren', 'buik_zaadje', 'hoed_muts'))]).crop((132, 286, 332, 436)).convert('RGB').save(H + '/../kunst/onderdelen/platen/aflevering3.png', optimize=True)
