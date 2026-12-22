#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt al het geluid van het spel in spel/geluid/. Zie LEESMIJ.md.

    maak.py                 alles (ongeveer 15 s)        maak.py plop bos titel     alleen deze
Daarna: keur.py (meet de gemaakte bestanden na) en luister.html (een mens luistert).
"""
import json, os, sys
from multiprocessing import Pool
import effecten, muziek, plekken, sfeer
from klank import *

HIER = os.path.dirname(os.path.abspath(__file__))
UIT = os.path.join(HIER, '../../spel/geluid')
# Wel een recept, niet in het spel: op de plekken klinkt geen muziek (de eigenaar), en regen valt er nog nergens.
THUIS = {'muziek/' + n for n in muziek.STUKKEN if n not in ('titel', 'feest')} | {'sfeer/regen'}

def werk():
    """(pad onder spel/geluid zonder .ogg, soort, uitleg, naam, deel)"""
    for naam, (soort, uitleg, keer, _) in effecten.LIJST.items():
        for i in range(keer): yield (naam if keer == 1 else '%s_%d' % (naam, i + 1), soort, uitleg, naam, i)
    for naam, (uitleg, *_) in sfeer.LIJST.items():
        if 'sfeer/' + naam not in THUIS: yield ('sfeer/' + naam, 'sfeer', uitleg, naam, 0)
    for naam, s in muziek.STUKKEN.items():
        if 'muziek/' + naam in THUIS: continue
        for deel in s['delen']: yield ('muziek/%s_%s' % (naam, deel), 'muziek', s['uitleg'], naam, deel)

def bak(w):
    """Hoe doffer het geluid, hoe lager de bemonstering: dat scheelt bytes en is niet te horen."""
    pad, soort, _, naam, deel = w
    x = muziek.maak(naam, deel) if soort == 'muziek' else sfeer.maak(naam) if soort == 'sfeer' else effecten.maak(naam, deel)
    boven = lambda f: 10 * np.log10(np.mean(filter_(x, 'high', f, 4) ** 2) / np.mean(x * x) + 1e-12)
    if soort == 'muziek': hz, q = 22050, 0
    elif soort == 'sfeer': hz, q = 12000 if boven(4500) < -35 else 16000, 0        # het dak ligt bij 7 kHz
    else: hz, q = 32000 if boven(10500) > -14 else 24000, 0
    if soort != 'sfeer': x = np.pad(x, n_(0.005))      # ruimte voor de inpakker, anders begint of eindigt een tik met een sprong
    schrijf(os.path.join(UIT, pad + '.ogg'), x, hz, q)
    return pad, len(x) / HZ

if __name__ == '__main__':
    fout = muziek.controleer()
    if fout: sys.exit('MUZIEK FOUT\n' + '\n'.join(fout))
    alles = list(werk()); namen = sys.argv[1:]
    doen = [w for w in alles if not namen or w[3] in namen]
    if not doen: sys.exit('ken ik niet: ' + ' '.join(namen))
    with Pool() as p: p.map(bak, doen, 1)
    # Wat het spel moet weten. Bestanden die niet meer in de lijst staan gaan weg.
    lijst = {'geluiden': {n: [s, k] for n, (s, _, k, _) in effecten.LIJST.items()},
        'luidheid': effecten.LUIDHEID, 'in_spel': plekken.IN_SPEL, 'los': plekken.LOS, 'eigen': plekken.EIGEN, 'plekken': plekken.PLEKKEN,
        'sfeer': {n: ronde for n, (_, ronde, *_) in sfeer.LIJST.items() if 'sfeer/' + n not in THUIS},
        'muziek': {n: {'duur': muziek.duur(n), 'delen': list(s['delen'])} for n, s in muziek.STUKKEN.items() if 'muziek/' + n not in THUIS}}
    with open(os.path.join(UIT, 'lijst.json'), 'w') as f: json.dump(lijst, f, indent=1, ensure_ascii=False)
    uitleg = {}
    for pad, soort, tekst, naam, _ in alles: uitleg.setdefault(('muziek/' if soort == 'muziek' else 'sfeer/' if soort == 'sfeer' else '') + naam, [soort, tekst, []])[2].append(pad)
    with open(os.path.join(HIER, 'lijst.js'), 'w') as f:
        f.write('// Gemaakt door maak.py, voor luister.html\nwindow.LIJST = %s;\n' % json.dumps({**lijst, 'geluid': uitleg}, indent=1, ensure_ascii=False))
    goed = {w[0] + '.ogg' for w in alles}
    for map_, _, bestanden in os.walk(UIT):
        for b in bestanden:
            p = os.path.relpath(os.path.join(map_, b), UIT)
            if p.removesuffix('.import').endswith('.ogg') and p.removesuffix('.import') not in goed: os.remove(os.path.join(UIT, p)); print('weg:', p)
    maat = {}
    for w in alles: k = w[0].split('/')[0] if '/' in w[0] else 'effecten'; maat[k] = maat.get(k, 0) + os.path.getsize(os.path.join(UIT, w[0] + '.ogg'))
    print('%d van %d gemaakt; ' % (len(doen), len(alles)) + ', '.join('%s %.0f kB' % (k, v / 1e3) for k, v in maat.items()) + '; samen %.2f MB' % (sum(maat.values()) / 1e6))
