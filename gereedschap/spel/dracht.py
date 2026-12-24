#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat bewoners op kunnen hebben, en waar hun kop zit:   gereedschap/spel/dracht.py      (een minuut)
Maakt spel/beeld/dal_dracht.png en dal_dracht.json, in het pakket p-dal (schermen/wereld/dracht.gd leest ze):
  platen  "<stuk>/groot|klein/<kijkrichting>": de hoeden zijn die uit de kleerkast (hond = groot, muis = klein), de bontmuts is los gebouwd, de rest staat hieronder getekend
  kop     "<dier of dier@pak>": {"<houding>": [x0, y0, x1, y1, x2, y2, x3, y3]}  net boven de ogen, vanaf het voetpunt, per kijkrichting
KOP is met de hand gemeten op de houding rust; in elke andere houding zoekt dit hetzelfde stukje kop op. Een nieuw dier: zet het in KOP. Heeft zijn vel een anker `kop`, dan telt dat.
Is er van een houding geen beeld van achteren, dan laat het spel daar `rust` zien, en staat hier ook de kop van rust."""
import json, os, subprocess, tempfile
import numpy as np
from PIL import Image
W = os.path.realpath(os.path.join(os.path.dirname(__file__), '../..')); B = W + '/spel/beeld/'
# soort: (x, y) van voren naar rechts gekeken, (x, y) op de rug gezien
KOP = {'gans': ((7, -41), (4, -42)), 'kangoeroe': ((5, -42), (3, -46)), 'hond': ((13, -23), (12, -35)), 'vos': ((13, -23), (8, -31)), 'poes': ((14, -22), (11, -36)), 'konijn': ((13, -22), (4, -30)),
       'vogel': ((0, -21), (3, -27)), 'beer': ((4, -42), (0, -44)), 'schaap': ((17, -24), (15, -42)), 'schildpad': ((21, -22), (17, -42)), 'olifant': ((9, -33), (8, -43)), 'pinguin': ((3, -31), (2, -32)),
       'leeuw': ((7, -38), (3, -50)), 'wasbeer': ((4, -36), (1, -41)), 'das': ((1, -30), (1, -32)), 'uil': ((3, -26), (3, -32)),
       'draak': ((6, -26), (5, -30)), 'mol': ((0, -25), (0, -27))}
# waar zoeken niet lukt, want de kop kantelt of zakt te ver: van voren naar rechts gekeken
HAND = {('kangoeroe@bakker', 'hap1'): (19, -24), ('kangoeroe@bakker', 'hap2'): (23, -17), **{('kangoeroe@bakker', h): (14, -5) for h in ('slaapt', 'slaaptA', 'slaaptB', 'lig')}, **{('wasbeer', h): (14, -12) for h in ('slaapt', 'slaaptA', 'slaaptB')}}
NIET = ('speler', 'komma')                                    # die dragen wat in de kast hangt
HOED = {'pet': 'rood', 'kroon': '', 'feesthoed': '', 'vergiet': '', 'theemuts': '', 'bloempot': ''}
BONT = {'slaapmuts': 'blauw', 'wolmuts': 'paars'}              # de bontmuts, los van een dier getekend (gereedschap/kunst/kleren/muts_los.gd); de slapers van aflevering 4 dragen de blauwe
BONT_OP = {'groot': ((-4, -4), (0, -4)), 'klein': ((-2, -4), (0, -4))}     # het midden van de rand vanaf het punt kop: van voren naar rechts gekeken, op de rug gezien
KOP_KLEER = {'hond': ((13, -23), (12, -35)), 'muis': ((2, -21), (1, -26))}
K = {'R': '4a3f47', 'P': 'fffdf6', 'r': 'd65f57', 'd': 'b44a50', 'l': 'f3a49a', 'b': '5a7cc2', 'B': '486081', 'h': '8bafe3', 'g': '6fa35c', 'G': '4b7a4d', 'y': 'f9cb62'}
# getekend; het voetpunt is middenonder. (mus en eend komen uit leven.png)
TEKEN = {
 'tulp': ['....RRR......', '...RrlrR.....', '..RrrlrrR....', '..RrrrrrR....', '..RdrrrdR....', '...RdrdR.....', '....RgR......', '....RgR.RR...', '....RgRRgR...', '....RggggR...', '.....RgGR....', '.....RgR.....'],
 'broek': ['......RRRRRRRRRRRR......', '.....RBBBBByyBBBBBR.....', '....RhbbbbbbbbbbbbbR....', '...RhbbbbbbbbbbbbbbBR...', '..RhbbbbbbbbbbbbbbbbBR..', '..RhbbbbbbbbbbbbbbbbBR..', '.RhbbbbbRRRRRRRRbbbbbBR.', '.RhbbbbR........RbbbbBR.', '.RhbbbBR........RhbbbBR.', '.RhbbbBR........RhbbbBR.', '.RhhhhhR........RhhhhhR.', '..RRRRR..........RRRRR..'],
 'kleed': ['.......RRRRRRRRR.......', '.....RRPPrrPPrrPRR.....', '....RPPrrPPrrPPrrPR....', '...RrrPPrrPPrrPPrrPR...', '..RrrPPrrPPrrPPrrPPrR..', '..RPPrrPPrrPPrrPPrrPR..', '.RPPrrPRRRRRRRRRrPPrrR.', '.RrrPPR.........RrrPPR.', '.RrrPPR.........RrrPPR.', '.RPPrrR.........RPPrrR.', '.RPPrrR.........RPPrrR.', '..RrPR...........RrPR..', '...RR.............RR...']}
ONDER = {'tulp': 0, 'broek': 5, 'kleed': 6}                   # zoveel rijen hangen onder de rand

lees = lambda f: json.load(open(f))
def vel(f): return Image.open(f).convert('RGBA')
def knip(v, x, y, b, h): return v.crop((x, y, x + b, y + h))

def hoeden():
    uit = {}
    for id, kleur in HOED.items():
        for maat, dier in (('groot', 'hond'), ('klein', 'muis')):
            j, v = lees(f'{B}kleren/{id}/{dier}.json'), np.array(vel(f'{B}kleren/{id}/{dier}.png'))
            if kleur:
                a = v.copy()
                for van, naar in lees(f'{B}kleren/{id}/verf.json')[kleur].items():
                    raak = (v[..., :3] == [int(van[i:i + 2], 16) for i in (0, 2, 4)]).all(-1)
                    a[raak, :3] = [int(naar[i:i + 2], 16) for i in (0, 2, 4)]
                v = a
            for k in range(4):
                q = j['platen']['rust'][k]
                if not isinstance(q, list): continue
                x, y = KOP_KLEER[dier][1 if k in (1, 2) else 0]
                if k in (2, 3): x = -x
                uit[f'{id}/{maat}/{k}'] = (knip(Image.fromarray(v), *j['vlak'][q[0]]), q[1] - x, q[2] - y)
    with tempfile.TemporaryDirectory() as map_:
        omg = {**os.environ, **{f'XDG_{n}_HOME': map_ for n in ('DATA', 'CONFIG', 'CACHE')}}
        subprocess.run(['godot', '--headless', '--path', W + '/gereedschap/kunst', '--script', 'res://kleren/muts_los.gd', '--', map_], check=True, stdout=subprocess.DEVNULL, env=omg)
        plek = lees(map_ + '/muts_los.json')
        for id, kleur in BONT.items():
            for maat in BONT_OP:
                for k in range(4):
                    n = f'{kleur}_{maat}_{k}'; x, y = BONT_OP[maat][1 if k in (1, 2) else 0]
                    uit[f'{id}/{maat}/{k}'] = (vel(f'{map_}/{n}.png'), int(plek[n][0]) + (x if k < 2 else -x), int(plek[n][1]) + y)
    for id, rijen in TEKEN.items():
        im = Image.new('RGBA', (len(rijen[0]), len(rijen)))
        for y, r in enumerate(rijen):
            for x, c in enumerate(r):
                if c in K: im.putpixel((x, y), tuple(int(K[c][i:i + 2], 16) for i in (0, 2, 4)) + (255,))
        for k in range(4): uit[f'{id}/groot/{k}'] = (im, -im.width // 2, ONDER[id] - im.height + 2)
    lj, lv = lees(B + 'leven.json')['platen'], vel(B + 'leven.png')
    for id, naam in (('mus', 'mus/rust'), ('eend', 'eend/rust')):
        for k, m in ((0, 0), (1, 0), (2, 3), (3, 3)):
            q = lj[f'{naam}/{m}']
            uit[f'{id}/groot/{k}'] = (knip(lv, q['x'], q['y'], q['b'], q['h']), q['dx'], q['dy'] + 2)
    return uit

def zoek(doel, vak, bij, ver):
    """Waar ligt het stukje `vak` (alfa telt mee) in `doel` het best? Zoekt rond `bij`."""
    vh, vb = vak.shape[:2]; weeg = vak[..., 3:] / 255.0; best = (1e18, bij)
    for y in range(max(0, bij[1] - ver), min(doel.shape[0] - vh, bij[1] + ver) + 1):
        for x in range(max(0, bij[0] - ver), min(doel.shape[1] - vb, bij[0] + ver) + 1):
            s = (np.abs(doel[y:y + vh, x:x + vb, :] - vak) * np.maximum(weeg, .25)).sum() + 40 * (abs(x - bij[0]) + abs(y - bij[1]))
            if s < best[0]: best = (s, (x, y))
    return best[1]

def koppen():
    uit = {}
    bestanden = [(f'{B}dieren/{f}', vel(f'{B}dieren/{f[:-5]}.png')) for f in sorted(os.listdir(B + 'dieren')) if f.endswith('.json')] + [(B + 'dieren.json', vel(B + 'dieren.png'))]
    M = 70                                                    # een plaat van 140 bij 140 met het voetpunt op (70, 110)
    for f, v in bestanden:
        pl = lees(f)['platen']; anker = lees(f).get('anker') or {}; wie = {}
        for n in pl:
            if n.count('/') == 2: wie.setdefault(n.split('/')[0], {}).setdefault(n.split('/')[1], {})[int(n.split('/')[2])] = pl[n]
        for w, hs in wie.items():
            if w.split('@')[0] not in KOP or w.split('@')[-1] in NIET or 'rust' not in hs or w in uit: continue
            def plaat(h, k):
                q = hs.get(h, {}).get(k)
                if q is None: return None
                im = Image.new('RGBA', (2 * M, 2 * M)); im.paste(knip(v, q['x'], q['y'], q['b'], q['h']), (M + q['dx'], 110 + q['dy']))
                return np.array(im).astype(float)
            voor, achter = KOP[w.split('@')[0]]; r = {}
            vak = {}; punt = {}
            for k in range(4):
                a = plaat('rust', k)
                if a is None: continue
                x, y = voor if k in (0, 3) else achter
                if k in (0, 1): px, py = M + x, 110 + y
                else:                                         # het spiegelbeeld, en dan precies
                    x0, y0 = M - x - 12, 110 + y - 4
                    px, py = zoek(a, vak[3 - k][:, ::-1], (x0, y0), 5); px += 12; py += 4
                punt[k] = (px - M, py - 110); vak[k] = a[py - 4:py + 13, px - 12:px + 12]
            for h in hs:
                rij = []
                for k in range(4):
                    a = plaat(h, k); hand = HAND.get((w, h)); kop = anker.get(f'{w}/{h}', {}).get('kop')
                    if kop: rij += [round(q) for q in kop[k]]; continue
                    if a is None or k not in vak: rij += punt[k]; continue
                    if hand and k in (0, 3): rij += [hand[0] * (1 if k == 0 else -1), hand[1]]; continue
                    x, y = zoek(a, vak[k], (M + punt[k][0] - 12, 110 + punt[k][1] - 4), 24); rij += [x + 12 - M, y + 4 - 110]
                r[h] = rij
            uit[w] = r
    return uit

def maak():
    platen = hoeden(); kop = koppen()
    rij, x, y, hoog, breed, pos = [], 0, 0, 0, 200, {}
    for n in sorted(platen, key=lambda n: -platen[n][0].height):
        im = platen[n][0]
        if x + im.width > breed: x, y, hoog = 0, y + hoog + 1, 0
        pos[n] = (x, y); x += im.width + 1; hoog = max(hoog, im.height)
    v = Image.new('RGBA', (breed, y + hoog))
    for n, p in pos.items(): v.paste(platen[n][0], p)
    v.save(B + 'dal_dracht.png', optimize=True)
    kort = lambda o: json.dumps(o, separators=(',', ':'))
    with open(B + 'dal_dracht.json', 'w') as f:
        f.write('{"platen":{\n' + ',\n'.join(f'{kort(n)}:' + kort({'x': pos[n][0], 'y': pos[n][1], 'b': im.width, 'h': im.height, 'dx': dx, 'dy': dy}) for n, (im, dx, dy) in sorted(platen.items())) + '},\n"kop":{\n'
                + ',\n'.join(f'{kort(w)}:{kort(r)}' for w, r in sorted(kop.items())) + '}}\n')
    print(f'dracht: {len(platen)} platen, {len(kop)} dieren, {os.path.getsize(B + "dal_dracht.png") + os.path.getsize(B + "dal_dracht.json")} bytes')

if __name__ == '__main__': maak()
