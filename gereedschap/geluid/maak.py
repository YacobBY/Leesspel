#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt al het geluid van het spel in spel/geluid/. Zie LEESMIJ.md.

    maak.py                 alles (ongeveer 15 s)        maak.py plop bos titel     alleen deze        maak.py afl2     alleen dat pakket
Daarna: keur.py (meet de gemaakte bestanden na) en luister.html (een mens luistert).
"""
import json, os, sys
from multiprocessing import Pool
import effecten, muziek, plekken, sfeer, dal, afl2, afl3, afl4, afl5, afl6, spelletjes
from klank import *

HIER = os.path.dirname(os.path.abspath(__file__))
UIT = os.path.join(HIER, '../../spel/geluid')
PAKKETTEN = {m.PAK_: m for m in (dal, afl2, afl3, afl4, afl5, afl6, spelletjes)}           # wat pas met een latere aflevering meekomt: geluid_<pakket>.json naast lijst.json
# Wel een recept, niet in het spel: op de plekken klinkt geen muziek (de eigenaar).
THUIS = {'muziek/' + n for n in muziek.STUKKEN if n not in ('titel', 'feest') and 'muziek/' + n not in PAK}

def werk():
    """(pad onder spel/geluid zonder .ogg, soort, uitleg, naam, deel)"""
    for naam, (soort, uitleg, keer, _) in effecten.LIJST.items():
        for i in range(keer): yield (naam if keer == 1 else '%s_%d' % (naam, i + 1), soort, uitleg, naam, i)
    for naam, (uitleg, *_) in sfeer.LIJST.items():
        if 'sfeer/' + naam not in THUIS: yield ('sfeer/' + naam, 'sfeer', uitleg, naam, 0)
    for naam, s in muziek.STUKKEN.items():
        if 'muziek/' + naam in THUIS: continue
        for deel in s['delen']: yield ('muziek/%s_%s' % (naam, deel), 'muziek', s['uitleg'], naam, deel)

def pakket(w):
    """In welk pakket dit zit; None = het eerste, dat iedereen heeft."""
    return PAK.get('%s/%s' % (w[1] if w[1] in ('sfeer', 'muziek') else 'geluid', w[3]))

def lijst_van(pak):
    """Wat er in een pakket zit, zoals lijst.json het opschrijft."""
    in_ = lambda soort, n: PAK.get(soort + '/' + n) == pak and soort + '/' + n not in THUIS
    return {'geluiden': {n: [s, k] for n, (s, _, k, _) in effecten.LIJST.items() if in_('geluid', n)}, 'sfeer': {n: ronde for n, (_, ronde, *_) in sfeer.LIJST.items() if in_('sfeer', n)},
        'muziek': {n: {'duur': muziek.duur(n), 'delen': list(s['delen'])} for n, s in muziek.STUKKEN.items() if in_('muziek', n)}}

def leg_neer(pad, inhoud):
    with open(pad + '.half', 'w') as f: f.write(inhoud)
    os.replace(pad + '.half', pad)

def bak(w):
    """Hoe doffer het geluid, hoe lager de bemonstering: dat scheelt bytes en is niet te horen."""
    pad, soort, _, naam, deel = w
    x = muziek.maak(naam, deel) if soort == 'muziek' else sfeer.maak(naam) if soort == 'sfeer' else effecten.maak(naam, deel)
    boven = lambda f: 10 * np.log10(np.mean(filter_(x, 'high', f, 4) ** 2) / np.mean(x * x) + 1e-12)
    if soort == 'muziek': hz, q = 22050, 0
    elif soort == 'sfeer': hz, q = 12000 if boven(4500) < -35 else 16000, 0        # het dak ligt bij 7 kHz
    else: hz, q = 32000 if boven(10500) > -14 else 24000, 0
    if pakket(w): hz = min(hz, 16000 if soort in ('sfeer', 'muziek') else 24000)      # wat nog opgehaald moet worden is liever klein; -q -1 maakt het juist groter
    if soort != 'sfeer': x = np.pad(x, n_(0.005))      # ruimte voor de inpakker, anders begint of eindigt een tik met een sprong
    schrijf(os.path.join(UIT, pad + '.ogg'), x, hz, q)
    return pad, len(x) / HZ

if __name__ == '__main__':
    fout = muziek.controleer()
    if fout: sys.exit('MUZIEK FOUT\n' + '\n'.join(fout))
    alles = list(werk()); namen = sys.argv[1:]
    doen = [w for w in alles if not namen or w[3] in namen or pakket(w) in namen]
    if not doen: sys.exit('ken ik niet: ' + ' '.join(namen))
    with Pool() as p: p.map(bak, doen, 1)
    # Wat het spel moet weten. Bestanden die niet meer in de lijst staan gaan weg.
    L = lijst_van(None); lijst = {'geluiden': L['geluiden'], 'luidheid': effecten.LUIDHEID, 'in_spel': plekken.IN_SPEL, 'los': plekken.LOS, 'eigen': plekken.EIGEN, 'plekken': plekken.PLEKKEN,
        'sfeer': L['sfeer'], 'muziek': L['muziek']}
    leg_neer(os.path.join(UIT, 'lijst.json'), json.dumps(lijst, indent=1, ensure_ascii=False))
    for pak, m in PAKKETTEN.items():
        E = {**lijst_van(pak), 'plekken': m.PLEKKEN, 'weer': m.WEER, 'zonder_trein': m.ZONDER_TREIN, 'bestanden': [w[0] + '.ogg' for w in alles if pakket(w) == pak]}
        leg_neer(os.path.join(UIT, 'geluid_%s.json' % pak), json.dumps(E, indent=1, ensure_ascii=False))
        lijst['plekken'] = {**lijst['plekken'], **m.PLEKKEN}; [lijst[k].update(E[k]) for k in ('geluiden', 'sfeer', 'muziek')]          # de luisterpagina laat alles horen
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
    for w in alles: k = pakket(w) or (w[0].split('/')[0] if '/' in w[0] else 'effecten'); maat[k] = maat.get(k, 0) + os.path.getsize(os.path.join(UIT, w[0] + '.ogg'))
    print('%d van %d gemaakt; ' % (len(doen), len(alles)) + ', '.join('%s %.0f kB' % (k, v / 1e3) for k, v in maat.items()) + '; samen %.2f MB' % (sum(maat.values()) / 1e6))
