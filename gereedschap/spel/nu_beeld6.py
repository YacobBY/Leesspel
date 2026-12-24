#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De beelden van aflevering 6 buiten het verhaal zelf. Opnieuw draaien als plekken/vliegers of plekken/molen_feest opnieuw gebakken is.
  spel/verhaal/aflevering6/nu.png               de foto bij "En nu ...": je bed hangt aan vijf vliegers boven het dal
  kies/aflevering6.png                          het plaatje op het blad met verhalen: Komma juicht in het vliegende bed; draai daarna kies_beeld.py
  kunst/onderdelen/platen/aflevering6.png       de vaste foto in het plakboek: het vliegerfeest bij de molen; daarna bak.sh plakboek_platen"""
import json, os, sys
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(H, '../../spel/')
lees = lambda q: json.load(open(B + q))
beeld = lambda q: Image.open(B + q).convert('RGBA')
knip = lambda b, q: b.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h']))
DRAAD = (143, 115, 153, 255)

M = 'plekken/vliegers/'
plek, platen, vel, lucht = lees(M + 'plek.json'), lees(M + 'dingen.json')['platen'], beeld(M + 'dingen.png'), beeld(M + 'achter.png')
ding = {d['id']: d for d in plek['dingen']}

def los(naam, id=None):
    """Een plaat van boven het dal en waar hij daar ligt."""
    q, d = platen[naam], ding[id or naam.split('#')[0]]
    return knip(vel, q), round((d['x'] - d['z']) * 2) + plek['oorsprong'][0] + q['dx'], round(d['x'] + d['z'] - 2 * d.get('y', 0)) + plek['oorsprong'][1] + q['dy']

def leg(op, b, x, y):
    groot = Image.new('RGBA', (op.width + 400, op.height + 400)); groot.alpha_composite(b, (x + 200, y + 200))
    op.alpha_composite(groot.crop((200, 200, 200 + op.width, 200 + op.height)))

# de vijf vliegers staan in een plaat; hier los van elkaar, zonder hun draad
alle = los('vlieger#0')[0]
def vlieger(x0, y0, x1, y1):
    b = alle.crop((x0, y0, x1, y1)); p = b.load()
    for y in range(b.height):
        for x in range(b.width):
            if p[x, y][3] and max(abs(p[x, y][i] - DRAAD[i]) for i in range(3)) < 14: p[x, y] = (0, 0, 0, 0)
    return b
VLIEGERS = {'vis': vlieger(0, 43, 45, 72), 'ruit': vlieger(57, 5, 95, 55), 'vogel': vlieger(98, 0, 149, 31), 'doos': vlieger(148, 23, 187, 62), 'ster': vlieger(207, 36, 243, 82)}

def bed(op, dx, dy, touw=True):
    """Het bed met het krasje, en zijn touwen aan de stok."""
    for n in ('bed#0', 'krasje#0') + (('touwen#0',) if touw else ()):
        b, x, y = los(n); leg(op, b, x + dx, y + dy)

def draad(op, van, naar, zak=5):
    d = ImageDraw.Draw(op); n = 16
    p = [(van[0] + (naar[0] - van[0]) * i / n, van[1] + (naar[1] - van[1]) * i / n + zak * 4 * (i / n) * (1 - i / n)) for i in range(n + 1)]
    d.line([(round(x), round(y)) for x, y in p], fill=DRAAD)

def nu():
    X, Y = 27, 46
    uit = lucht.crop((X, Y, X + 200, Y + 150))
    for n in ('vlakjes#0', 'toren#0', 'lijn#0'):
        b, x, y = los(n); leg(uit, b, x - X, y - Y)
    a, z = (106 - X, 86 - Y), (158 - X, 105 - Y)                                    # de twee rode knoppen van de stok
    for naam, x, y, uit_, in_, zak in (('vis', 2, 44, (40, 62), a, 3), ('ruit', 30, 2, (52, 42), (a[0] + 8, a[1] + 2), -2), ('vogel', 72, 0, (97, 28), (a[0] + 24, a[1] + 8), 0), ('doos', 124, 4, (134, 40), (z[0] - 12, z[1] - 5), 0), ('ster', 162, 36, (170, 66), z, 4)):
        draad(uit, uit_, in_, zak); leg(uit, VLIEGERS[naam], x, y)
    bed(uit, -X, -Y)
    b, x, y = los('mouw#0'); leg(uit, b, x - X, y - Y)
    return uit

def kies():
    """Van dichtbij, op 96 x 96: Komma juicht in het bed, een ster met een gezicht trekt eraan, en heel diep het koren."""
    X, Y = 85, 95
    uit = lucht.crop((X, Y - 22, X + 96, Y + 74))
    ster = (62, 20)
    for van, naar in (((14, 58), (30, -4)), ((40, 47), (30, -4)), ((46, 82), (ster[0] + 14, ster[1] + 10)), ((76, 66), (ster[0] + 14, ster[1] + 10))):
        d = ImageDraw.Draw(uit)
        for dx, k in ((1, (107, 84, 74, 255)), (0, (233, 211, 168, 255))): d.line([(van[0] + dx, van[1]), (naar[0] + dx, naar[1])], fill=k)
    bed(uit, -X, -Y, False)
    at = lees('beeld/dieren/muis@komma.json')['platen']['muis@komma/juich/0']
    leg(uit, knip(beeld('beeld/dieren/muis@komma.png'), at), 30 + at['dx'], 62 + at['dy'])
    leg(uit, VLIEGERS['ster'], ster[0] - 4, 1)
    return uit

def feest():
    """Het vliegerfeest bij de molen, in de avond. Jij, Komma en Stoer staan er niet op: die tekent spel/ui/bladzij.gd er zelf bij (voeten op 132, 166 en 101), met de lijn in de poot van Stoer.
    De maan en het bed zijn lager gehangen dan in het spel, zodat ze op de foto passen."""
    X, Y, m = 66, 88, 'plekken/molen_feest/'
    p, pl, at = lees(m + 'plek.json'), lees(m + 'dingen.json')['platen'], beeld(m + 'dingen.png')
    uit = beeld(m + 'avond.png').crop((X, Y, X + 200, Y + 150))
    tint = lambda b, t: Image.merge('RGBA', [k.point(lambda v, f=f: int(v * f)) for k, f in zip(b.split(), t + (1,))])
    niet = ('ladder', 'sok', 'koelte', 'bed_lijn', 'bed_lucht', 'maan', 'stoeltje_s', 'kleedje', 'slaapsteen', 'molshoop', 'beestjes', 'slingers', 'hooiwagen', 'vlieger_rechts', 'halmen_achter', 'teil', 'koor')
    def ding_op(d, naam, x=None, y=None):
        q = pl[naam]
        b = knip(at, q)
        if 'avond' not in naam and not naam.startswith(('bed', 'lampjes', 'wieken_aan')): b = tint(b, (.70, .73, .94))
        leg(uit, b, round((d['x'] - d['z']) * 2) + p['oorsprong'][0] + q['dx'] - X if x is None else x, round(d['x'] + d['z'] - 2 * d.get('y', 0)) + p['oorsprong'][1] + q['dy'] - Y if y is None else y)
    een = {d['id']: d for d in p['dingen']}
    ding_op(een['maan'], een['maan'].get('avond', 'maan#0'), 150, 3)
    for d in sorted(p['dingen'], key=lambda d: -1e3 if d.get('ver') else d['x'] + d['z'] + d.get('d', 0)):
        naam = {'wieken': 'wieken_aan#0', 'lampjes': 'lampjes_aan#0'}.get(d['id'], d.get('avond') or d['plaat'])
        if d['id'] not in niet and not d['id'].startswith('beestje') and naam in pl: ding_op(d, naam)
    ding_op(een['bed_lucht'], 'bed_lucht#0', 76, -14)
    d = ImageDraw.Draw(uit)                                          # de lijn: van het bed naar de poot van Stoer
    van, naar = (100, 79), (95, 124)
    for dy, k in ((1, (84, 74, 122, 255)), (0, (255, 250, 236, 255))):
        d.line([(round(van[0] + (naar[0] - van[0]) * i / 12), round(van[1] + (naar[1] - van[1]) * i / 12) + dy) for i in range(13)], fill=k)
    for wie, naam, x, y in (('beer', 'beer/slaapt/0', 60, 134), ('gans@dons', 'gans@dons/rust/0', 24, 141)):
        q = lees(f'beeld/dieren/{wie}.json')['platen'][naam]
        leg(uit, tint(knip(beeld(f'beeld/dieren/{wie}.png'), q), (.86, .87, .98)), x + q['dx'], y + q['dy'])
    return uit

if __name__ == '__main__':
    feest().convert('RGB').save(H + '/../kunst/onderdelen/platen/aflevering6.png', optimize=True)
    nu().convert('RGB').quantize(128, dither=0).save(B + 'verhaal/aflevering6/nu.png', optimize=True)
    kies().convert('RGB').save(H + '/kies/aflevering6.png', optimize=True)
