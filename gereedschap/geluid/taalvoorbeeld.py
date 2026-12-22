#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt twee stukken om naar de dierentaal te luisteren zonder te spelen, uit de bestanden van het spel zelf.

    taalvoorbeeld.py [map]        -> dierentaal.ogg en .txt: elke figuur, een korte en een lange zin, in twee gevoelens
                                     dierentaal-gesprek.ogg en .txt: een stuk gesprek zoals in het spel (gewoonlijk in tmp/luister/)
"""
import json, os, sys
import plekken, taal
from klank import *

DOEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(taal.HIER, '../../tmp/luister'); SPEL = os.path.join(taal.HIER, '../../spel')
T = json.load(open(taal.UIT + '/taal.json')); B = open(taal.UIT + '/taal.bin', 'rb').read(); A = json.load(open(SPEL + '/verhaal/aflevering1/aflevering.json')); FIG = A['figuren']
WIE = {**{f: '%s (%s)' % (v['naam'], v['dier']) for f, v in FIG.items()}, **{'speler_' + v['id']: 'het kind is ' + v['naam'] for v in A['spelers']}}

def stuk(wie, gevoel, maat, nr=0):
    van, n = (r := T['stem'][wie][gevoel][maat])[nr % len(r)]; p = subprocess.run(['ffmpeg', '-v', 'error', '-i', '-', '-f', 'f32le', '-ac', '1', '-ar', str(HZ), '-'], input=B[:T['kop']] + B[van:van + n], capture_output=True); return np.frombuffer(p.stdout, '<f4').astype(float)

def bewaar(naam, delen, regels, kop, onder=None):
    x = np.zeros(max(n_(t) + len(y) for t, y in delen) + n_(1)); [leg(x, y, t) for t, y in delen]
    if onder is not None: x += onder[:len(x)] if len(onder) >= len(x) else np.pad(onder, (0, len(x) - len(onder)))
    schrijf('%s/%s.ogg' % (DOEL, naam), begrens(x, 0.8), 32000, 4); open('%s/%s.txt' % (DOEL, naam), 'w').write(kop + '\n\n' + '\n'.join(regels) + '\n'); print('%s: %.0f s' % (naam, len(x) / HZ))

def tijd(t): return '%d:%04.1f' % (t // 60, t % 60)

def allemaal():
    delen, regels, t = [], [], 0.5
    for f in T['stem']:
        S = T['stem'][f]; ander = 'sip' if 'sip' in S else 'vraag'; regels.append('%s  %s' % (tijd(t), WIE[f]))
        for g in ('blij', ander):
            for m in ('kort' if 'kort' in S[g] else 'middel', 'lang'): y = stuk(f, g, m); delen.append((t, y)); regels.append('   %s  %s, %s' % (tijd(t), {'blij': 'blij', 'sip': 'sip', 'vraag': 'een vraag'}[g], {'kort': 'kort', 'middel': 'korte zin', 'lang': 'lange zin'}[m])); t += len(y) / HZ + 0.45
        t += 0.9
    bewaar('dierentaal', delen, regels, 'Alle figuren na elkaar (gemaakt door gereedschap/geluid/taalvoorbeeld.py). Van elk vier zinnetjes: twee keer blij, twee keer sip (of een vraag).')

def zinnen():
    """zin-id -> (wie, gevoel, maat, nummer, tekst), op dezelfde manier geteld als Geluid._zoek"""
    uit, geteld = {}, {}
    def onthoud(i, wie, gevoel, tekst):
        if i in uit: return
        gevoel = gevoel or ('blij' if tekst.endswith('!') else 'neutraal'); gevoel = 'vraag' if tekst.endswith('?') and gevoel in ('neutraal', 'blij', 'denkt') else gevoel
        n = len(tekst.split()); maat = 'kort' if n <= 3 else 'middel' if n <= 7 else 'lang'; nr = geteld[wie, gevoel, maat] = geteld.get((wie, gevoel, maat), -1) + 1; uit[i] = (wie, gevoel, maat, nr, tekst)
    def zoek(x):
        if isinstance(x, dict):
            for k, v in x.items():
                for z in [v] if k == 'zin' else v if k == 'regels' and isinstance(v, list) else []:
                    if isinstance(z, list) and len(z) == 2 and all(isinstance(q, str) for q in z): onthoud(z[0], 'speler', '', z[1])
                zoek(v)
        elif isinstance(x, list):
            if len(x) >= 4 and isinstance(x[1], str) and x[1] in FIG and isinstance(x[3], str): onthoud(x[0], x[1], x[2], x[3])
            else: [zoek(v) for v in x]
    zoek(A); return uit

LEEN = {'boos': 'sip', 'lacht': 'blij', 'schrik': 'blij', 'denkt': 'vraag', 'vraag': 'neutraal', 'sip': 'neutraal', 'blij': 'neutraal'}
def zin(Z, i, speler='speler_vos'):
    wie, g, m, nr, tekst = Z[i]; wie = speler if wie == 'speler' else wie; S = T['stem'][wie]
    while g not in S: g = LEEN[g]
    return wie, stuk(wie, g, next(q for q in (m, 'middel', 'lang', 'kort') if q in S[g]), nr), tekst

# eerst Oma Dons en Komma op de markt, dan schipper Roest. * = het kind leest hardop, dan is alles stil; + = het kind tikt de zin aan
GESPREK = [('markt', ['a1_dons_welkom_1', 'a1_dons_welkom_2', '*a1_dons_welkom_k_bril', 'a1_dons_welkom_bril_1', 'a1_dons_welkom_bril_2', 'a1_dons_welkom_bril_3']),
    ('haven', ['a1_roest_hallo_1', 'a1_roest_hallo_2', 'a1_roest_hallo_3', 'a1_roest_hallo_4', '*a1_roest_hub_k_regel', 'a1_roest_hub_regel_1', 'a1_roest_hub_regel_2', 'a1_roest_hub_regel_4', '+a1_roest_hub_k_waarfles', 'a1_roest_hub_waarfles_1'])]
def gesprek():
    Z = zinnen(); delen, regels, t = [], [], 1.5; kraan = [(0.0, 1.0)]; goed = lees(taal.UIT + '/goed.ogg'); lagen = []
    for plek, ids in GESPREK:
        lagen.append((t, plek)); regels.append('%s  -- %s --' % (tijd(t), plek))
        for i in ids:
            hoe, i = (i[0], i[1:]) if i[0] in '*+' else ('', i); wie, y, tekst = zin(Z, i); woorden = len(tekst.split())
            if hoe == '*':
                kraan += [(t, 1.0), (t + 0.3, 0.0)]; regels.append('%s  (het kind leest: "%s" Alles is stil.)' % (tijd(t), tekst)); t += 0.45 + 0.5 * woorden; kraan += [(t, 0.0), (t + 1.0, 1.0)]; delen.append((t, goed)); t += 1.0; continue
            regels.append('%s  %s' % (tijd(t), '(het kind tikt "%s" aan: zijn vos geeft geluid)' % tekst if hoe else '%s: "%s"' % (FIG[wie]['naam'], tekst))); delen.append((t, y)); t += max(len(y) / HZ, 0.25 * woorden) + 0.6      # het kind leest de ballon zelf, en tikt dan
        t += 1.5
    n = n_(t + 1); onder = np.zeros(n); S = json.load(open(taal.UIT + '/lijst.json'))['sfeer']
    for (a, plek), e in zip(lagen, [a for a, _ in lagen[1:]] + [t]):
        naam = plekken.PLEKKEN[plek].get('windstil', plekken.PLEKKEN[plek]['sfeer']); x = np.zeros(n_(e - a + 1.5)); y = lees('%s/sfeer/%s.ogg' % (taal.UIT, naam))
        for k in range(int(len(x) / HZ / S[naam]) + 1): leg(x, y, k * S[naam] - 1.0)
        x[:n_(0.7)] *= np.linspace(0, 1, n_(0.7)); x[-n_(0.7):] *= np.linspace(1, 0, n_(0.7)); leg(onder, x, a - 1.2)
    praat = np.ones(n)
    for a, y in delen: praat[n_(a):n_(a) + len(y)] = 0.4
    bewaar('dierentaal-gesprek', delen, regels, 'Twee gesprekken zoals in het spel (gemaakt door gereedschap/geluid/taalvoorbeeld.py). Het kind leest hier vlot: in het spel wacht elke ballon op een tik.',
        onder * 10 ** (plekken.IN_SPEL['sfeer'] / 20) * uniform_filter1d(praat, n_(0.4)) * np.interp(np.arange(n) / HZ, *zip(*kraan)))

if __name__ == '__main__': os.makedirs(DOEL, exist_ok=True); allemaal(); gesprek()
