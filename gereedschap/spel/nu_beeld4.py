#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De beelden van aflevering 4 buiten het verhaal zelf. Opnieuw draaien na bak.sh kijkrond, en als plekken/molen_deken of plekken/ruine_toneel opnieuw gebakken is.
  kies/aflevering4.png                          het plaatje op het blad met verhalen: de zon wacht op zijn bankje, zoals door de kijker van Tuur; draai daarna kies_beeld.py
  spel/verhaal/aflevering4/nu.png               de foto bij "En nu ...": de molen slaapt, met zijn muts op. Niet de zon en niet het bed op de mijnkar: die ontdekt het kind zelf
  kunst/onderdelen/platen/aflevering4.png       de vaste foto in het plakboek: het kasteel in de nacht, met het sterrenbeeld; daarna bak.sh plakboek_platen"""
import json, os
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(H, '../../spel/')
lees = lambda q: json.load(open(B + q))
beeld = lambda q: Image.open(B + q).convert('RGBA')
knip = lambda b, q: b.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h']))

def zon():
    """Het ronde beeld met de lucht doorgetrokken tot een vierkant van 96: dezelfde banen, met sterren in de hoeken."""
    rij = [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in 'fff3c4 ffdfa0 f8bc94 d595ae 9a7db4 665fa0 454c88 343f76 2a3466'.split()]
    uit = Image.new('RGBA', (96, 96)); p = uit.load()
    for y in range(96):
        for x in range(96):
            r = ((x + .5 - 46) ** 2 + (y + .5 - 44) ** 2) ** .5 / 8.4 + (.22 if (x + y) % 2 else 0) - 1.2
            p[x, y] = rij[max(0, min(8, int(r)))] + (255,)
            if y > 87 + (x // 7) % 2: p[x, y] = (124, 116, 180, 255) if y > 89 else (142, 132, 192, 255)      # de rand van wolk loopt door
    for x, y, s in ((6, 7, 1), (17, 3, 0), (3, 20, 0), (89, 6, 1), (78, 3, 0), (93, 19, 0), (70, 6, 0), (28, 6, 0)):
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)) if s else ((0, 0),): p[x + dx, y + dy] = (255, 246, 216, 255) if (dx, dy) == (0, 0) else (246, 214, 140, 255)
    q = lees('beeld/kijkrond.json')['platen']['zon_wacht#0']
    uit.alpha_composite(knip(beeld('beeld/kijkrond.png'), q), (48 + q['dx'], 48 + q['dy']))
    return uit

zon().convert('RGB').save(H + '/kies/aflevering4.png', optimize=True)

def plaat(id, nacht=False, weg=(), beeld_van={}, tint=None):
    """Een plek met alles wat er staat, zoals in nu_beeld3.py. nacht: avond.png, en losse dingen zonder eigen avondbeeld krijgen `tint`."""
    p, m = lees(f'plekken/{id}/plek.json'), f'plekken/{id}/'
    o, im, at, pl = p['oorsprong'], beeld(m + ('avond.png' if nacht else 'achter.png')), beeld(m + 'dingen.png'), lees(m + 'dingen.json')['platen']
    lijst = []
    for d in p['dingen']:
        if d['id'] in weg: continue
        naam = beeld_van.get(d['id'], d['beeld'][0]); avond = d.get('avond') if nacht and d['id'] not in beeld_van else None
        q = pl.get(avond or naam) or pl.get(naam + '#0')
        if not q: continue
        b = knip(at, q)
        if nacht and not avond and tint: b = Image.merge('RGBA', [k.point(lambda v, f=f: int(v * f)) for k, f in zip(b.split(), tint + (1,))])
        lijst.append((-1 if d.get('ver') else d['x'] + d['z'] + d.get('d', 0), b, round((d['x'] - d['z']) * 2) + o[0] + q['dx'], round(d['x'] + d['z'] - 2 * d.get('y', 0)) + o[1] + q['dy']))
    uit = Image.new('RGBA', (im.width + 200, im.height + 200)); uit.paste(im, (100, 100))
    for _, b, x, y in sorted(lijst, key=lambda t: t[0]): uit.alpha_composite(b, (max(0, x + 100), max(0, y + 100)))
    return uit.crop((100, 100, 100 + im.width, 100 + im.height))

plaat('molen_deken', True, ('wieken_dag', 'muts_dag', 'hoopje', 'sporen', 'vuurvlieg'), tint=(.80, .84, .98)).crop((14, 4, 214, 154)).convert('RGB').quantize(128, dither=0).save(B + 'verhaal/aflevering4/nu.png', optimize=True)

foto = plaat('ruine_toneel', True, ('vuurvlieg', 'sporen'), tint=(.80, .84, .98))
ster = lees('beeld/kijkrond.json')['platen']['klein/sok']; foto.alpha_composite(knip(beeld('beeld/kijkrond.png'), ster), (166, 6))
foto.crop((70, 0, 270, 150)).convert('RGB').save(H + '/../kunst/onderdelen/platen/aflevering4.png', optimize=True)
