# SPDX-License-Identifier: GPL-3.0-or-later
"""Overzichten uit wat er gebakken is (spel/beeld/kleren), zoals het spel ze stapelt:  python3 overzicht.py [uitmap]
<dier>.png = elk stuk in rust, lopend, juichend en van achteren op 3x; portret.png = Komma; kast.png = de plaatjes; kleuren.png; mooi.png = combinaties"""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw
HIER = os.path.dirname(os.path.abspath(__file__))
BEELD = os.path.join(HIER, '../../../spel/beeld/')
UIT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HIER, '../../../tmp/keur/kleren')
os.makedirs(UIT, exist_ok=True)
LIJST = json.load(open(BEELD + 'kleren.json'))
GRAS, INKT, PLAT = (207, 224, 184), (74, 63, 71), ('cape', 'deken', 'stippenschild')
kas = {}

def vel(stuk, wie, kleur=''):
    sl = (stuk, wie, kleur)
    if sl not in kas:
        pad = f'{BEELD}kleren/{stuk}/{wie}'
        im = np.array(Image.open(pad + '.png').convert('RGBA'))
        if kleur and kleur != LIJST[stuk]['kleuren'][0]:
            uit = im.copy()
            for a, b in json.load(open(f'{BEELD}kleren/{stuk}/verf.json'))[kleur].items():
                a, b = (tuple(int(q[i:i + 2], 16) for i in (0, 2, 4)) for q in (a, b))
                uit[(im == a + (255,)).all(axis=2)] = b + (255,)
            im = uit
        kas[sl] = (Image.fromarray(im), json.load(open(pad + '.json')))
    return kas[sl]

def leg(doek, stuk, wie, houding, r, voet, kleur=''):
    im, j = vel(stuk, wie, kleur)
    q = j['platen'][j['ook'].get(houding, houding)][r]
    if q:
        x, y, b, h = j['vlak'][q[0]]
        t = Image.new('RGBA', doek.size)
        t.paste(im.crop((x, y, x + b, y + h)), (voet[0] + q[1], voet[1] + q[2]))
        doek.alpha_composite(t)

def dier(wie, aan, houding, r, maat=(76, 92), voet=(38, 78)):
    doek = Image.new('RGBA', maat)
    leg(doek, 'bloot', wie, houding, r, voet)
    aan = [(a.split('/') + [''])[:2] for a in aan]
    rug = next((a for a, _ in aan if LIJST[a]['soort'] == 'rug'), '')
    volgorde = ['rug', 'hals', 'gezicht', 'hoofd'] if r in (0, 3) else (['gezicht', 'hoofd', 'rug', 'hals'] if rug in PLAT else ['gezicht', 'hoofd', 'hals', 'rug'])
    for a, k in sorted(aan, key=lambda q: volgorde.index(LIJST[q[0]]['soort'])): leg(doek, a, wie, houding, r, voet, k)
    return doek

def bord(cellen, kol, schaal, naam, vul=GRAS):
    """cellen = [(tekst, plaatje)]"""
    w, h = cellen[0][1].width * schaal, cellen[0][1].height * schaal
    n = -(-len(cellen) // kol)
    W = Image.new('RGB', (w * kol, h * n), vul)
    t = ImageDraw.Draw(W)
    for i, (tekst, im) in enumerate(cellen):
        x, y = i % kol * w, i // kol * h
        W.paste(im.resize((w, h), 0), (x, y), im.resize((w, h), 0))
        t.text((x + 4, y + 3), tekst, fill=INKT)
    W.save(f'{UIT}/{naam}.png')
    print(f'{UIT}/{naam}.png', W.size)

NAAM = {'hond': 'speler', 'poes': 'speler', 'konijn': 'speler', 'vos': 'speler', 'muis': 'komma'}
for wie, dr in NAAM.items():
    rijen = []
    for s in (s for s in LIJST if dr in LIJST[s]['voor']):
        rij = Image.new('RGBA', (76 * 4, 92))
        for i, (h, r) in enumerate((('rust', 0), ('loopA', 3), ('juichA', 0), ('rust', 1))): rij.paste(dier(wie, [s], h, r), (i * 76, 0))
        rijen.append((s, rij))
    bord(rijen, 3, 3, wie)

def portret(aan, gevoel, m):
    doek = Image.new('RGBA', (88, 97))
    leg(doek, 'bloot', 'portret', gevoel, m, (0, 0))
    for s in ('rug', 'hals', 'gezicht', 'hoofd'):
        for a in aan:
            a, k = (a.split('/') + [''])[:2]
            if LIJST[a]['soort'] == s: leg(doek, a, 'portret', gevoel, m, (0, 0), k)
    return doek
G = ('neutraal', 'blij', 'sip', 'schrik', 'denkt', 'boos', 'lacht')
bord([(s, portret([s], G[i % 7], i % 3)) for i, s in enumerate(s for s in LIJST if 'komma' in LIJST[s]['voor'] and LIJST[s]['soort'] != 'rug')], 8, 2, 'portret')

def icoon(s, k=''):
    q = json.load(open(BEELD + 'kleren/kast.json'))['platen'][s]
    im = np.array(Image.open(BEELD + 'kleren/kast.png').convert('RGBA'))[q['y']:q['y'] + 32, q['x']:q['x'] + 32]
    uit = im.copy()
    if k and k != LIJST[s]['kleuren'][0]:
        for a, b in json.load(open(f'{BEELD}kleren/{s}/verf.json'))[k].items():
            a, b = (tuple(int(q[i:i + 2], 16) for i in (0, 2, 4)) for q in (a, b))
            uit[(im == a + (255,)).all(axis=2)] = b + (255,)
    d = Image.new('RGBA', (40, 40)); d.paste(Image.fromarray(uit), (4, 7))
    return d
bord([(f'{s}/{k}', icoon(s, k)) for s in LIJST for k in LIJST[s]['kleuren']], 15, 3, 'kast', (255, 250, 240))
wie = list(NAAM)
bord([(f'{s}/{k}', dier(wie[i % 4] if 'speler' in LIJST[s]['voor'] else 'muis', [f'{s}/{k}'], 'rust', 0)) for i, s in enumerate(LIJST) for k in LIJST[s]['kleuren']], 12, 2, 'kleuren')

MOOI = [('hond', ['piraat', 'ooglapje', 'sjaal/rood', 'cape/blauw']), ('poes', ['toverhoed', 'bril', 'cape/paars', 'medaille']), ('konijn', ['krans/roze', 'slinger/geel', 'vlindervleugels/roze']), ('vos', ['wolmuts/blauw', 'sjaal/blauw', 'rugzak/rood']), ('muis', ['kroon', 'cape/rood', 'belletje/blauw']),
    ('hond', ['mijnhelm', 'halsdoek/geel', 'rugzak/blauw']), ('poes', ['strohoed/groen', 'zonnebril', 'kralen', 'reistas/blauw']), ('konijn', ['hogehoed/paars', 'snor', 'vlinderdas/geel', 'cape/paars']), ('vos', ['feesthoed/blauw', 'rodeneus', 'kraag/roze', 'opwinder']), ('muis', ['toverhoed/groen', 'bril/rood', 'sjaal/groen', 'knapzak/rood']),
    ('hond', ['vergiet', 'wenkbrauwen', 'das/rood', 'raket']), ('poes', ['oorwarmers/roze', 'sjaal/paars', 'deken/blauw']), ('konijn', ['duikbril', 'halsdoek/roze', 'stippenschild']), ('vos', ['herfstkrans', 'stervlek', 'halsdoek/groen', 'vlieger']), ('muis', ['theemuts', 'snor/grijs', 'vlinderdas/geel', 'raket/blauw'])]
cel = []
for w, aan in MOOI:
    rij = Image.new('RGBA', (76 * 4, 92))
    for i, (h, r) in enumerate((('rust', 0), ('blijA', 3), ('juichB', 0), ('loopA', 1))): rij.paste(dier(w, aan, h, r), (i * 76, 0))
    cel.append((' '.join([w] + aan), rij))
bord(cel, 2, 3, 'mooi')
