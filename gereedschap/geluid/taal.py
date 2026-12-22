#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Dierentaal: zinnetjes die je hoort maar niet verstaat, uit echte dieropnames (opname/, gemaakt door knip.py).

    taal.py                    alles -> spel/geluid/taal.bin en taal.json        taal.py komma dons     alleen deze opnieuw
    taal.py --los <map>        ook elk zinnetje als los .ogg-bestand, om te beluisteren of te meten (taalkeur.py)

Hoe een zinnetje ontstaat: een paar roepjes van hetzelfde dier achter elkaar, in het ritme en de melodie van een zin. Het gevoel kiest de melodie
(blij = hoog en vlot, omhoog aan het eind; sip = laag en traag, elk roepje zakt; een vraag gaat omhoog), het karakter van de figuur doet de rest.
Een roepje krijgt zijn toon door het sneller of trager af te spelen, met een buiging erin. Er komt dus geen kunststem aan te pas: het blijft een echt dier.
"""
import json, os, sys
from multiprocessing import Pool
from scipy.ndimage import map_coordinates
from klank import *
import effecten, knip

HIER = os.path.dirname(os.path.abspath(__file__)); UIT = os.path.join(HIER, '../../spel/geluid')
DOEL = -20.0                             # LUFS over de luidste 0,12 s: zo hard als het hardste andere geluid mag zijn, en een dier praat dus nooit boven alles uit
OGG = 24000                              # alle zinnetjes in dezelfde vorm, dan hebben ze dezelfde kop en die staat maar een keer in taal.bin
LANGST = 1.95                            # s
MATEN = {'kort': (1, 0.55), 'middel': (3, 1.1), 'lang': (5, 1.65)}       # hoeveel roepjes ongeveer, en hoeveel seconden

# groep: van welk dier in opname/; hz: de toon waar hij omheen praat; k, l: hoe lang een kort en een lang roepje; wijd: hoe groot de melodie; dof: demp boven (Hz);
# vol: boventonen erbij, anders is een lage stem op een telefoon niet te horen; weinig: lange roepen, dus minder achter elkaar; eigen: elk roepje blijft zoveel halve tonen bij zijn eigen toon
FIGUUR = {
    'komma':     dict(groep='muis', hz=1720, k=0.12, l=0.25, tempo=1.05, wijd=0.8, onder=600, dof=5000),
    'dons':      dict(groep='gans', hz=640, k=0.22, l=0.60, tempo=0.95, wijd=0.8, onder=250, weinig=True, eigen=3),
    'bol':       dict(groep='kangoeroe', hz=300, k=0.11, l=0.62, tempo=0.85, wijd=0.8, onder=140, dof=2800, vol=3),
    'flap':      dict(groep='hond', hz=480, k=0.17, l=0.36, tempo=1.2, wijd=1.1, onder=160, dof=3600),
    'roest':     dict(groep='vos', hz=980, k=0.14, l=0.46, tempo=0.95, wijd=1.0, onder=300),
    'dommel':    dict(groep='poes', hz=520, k=0.24, l=0.75, tempo=0.8, wijd=0.8, onder=200, dof=4500, weinig=True, eigen=4),
    'knol':      dict(groep='konijn', hz=760, k=0.15, l=0.24, tempo=1.3, wijd=1.1, onder=300, stotter=0.5),
    'tjilp':     dict(groep='vogel', hz=1700, k=0.13, l=0.30, tempo=1.15, wijd=0.9, onder=650, dubbel=True, dof=2500),
    'beer':      dict(groep='beer', hz=320, k=0.30, l=0.85, tempo=0.8, wijd=0.8, onder=100, dof=2600, weinig=True, vol=2),
    'schaap':    dict(groep='schaap', hz=330, k=0.28, l=0.72, tempo=1.1, wijd=0.8, onder=150, dof=2800, weinig=True, eigen=4),
    'schildpad': dict(groep='schildpad', hz=255, k=0.26, l=0.80, tempo=0.65, wijd=1.0, onder=80, dof=2000, weinig=True, vol=2.5),
    'olifant':   dict(groep='olifant', hz=520, k=0.24, l=0.85, tempo=0.85, wijd=0.8, onder=150, dof=3400, weinig=True),
    'pinguin':   dict(groep='pinguin', hz=500, k=0.20, l=0.9, tempo=0.85, wijd=0.9, onder=200, dof=6000, weinig=True, eigen=3),
    'leeuw':     dict(groep='leeuw', hz=265, k=0.28, l=0.80, tempo=0.85, wijd=1.2, onder=110, dof=2800, weinig=True, vol=3),
    'wasbeer':   dict(groep='wasbeer', hz=1300, k=0.15, l=0.34, tempo=1.2, wijd=0.9, onder=300, dof=6000),
    'speler_hond':   dict(groep='puppy', hz=900, k=0.15, l=0.40, tempo=1.1, wijd=1.1, onder=300, dof=5000),
    'speler_poes':   dict(groep='kitten', hz=740, k=0.22, l=0.60, tempo=1.0, wijd=1.0, onder=300, dof=3000, weinig=True, eigen=7),
    'speler_konijn': dict(groep='konijn', hz=1000, k=0.14, l=0.25, tempo=1.05, wijd=1.2, onder=350),
    'speler_vos':    dict(groep='vos', hz=1260, k=0.13, l=0.42, tempo=1.1, wijd=1.1, onder=400),
}
# hoeveel verschillende zinnetjes (kort, middel, lang) per gevoel. Zegt een figuur iets vaak, dan heeft hij er meer. Wat er niet is leent het spel (LEEN in geluid.gd).
GEWOON = {'neutraal': (1, 2, 3), 'blij': (1, 2, 2), 'vraag': (0, 1, 1), 'sip': (0, 1, 2), 'schrik': (0, 1, 1)}
AANTAL = {f: dict(GEWOON) for f in FIGUUR}
AANTAL['komma'] = {'neutraal': (2, 5, 6), 'blij': (1, 3, 4), 'vraag': (1, 2, 3), 'denkt': (1, 2, 2), 'sip': (1, 1, 2), 'schrik': (1, 1, 2)}
for f in ('roest', 'beer', 'schaap', 'schildpad', 'leeuw', 'wasbeer', 'tjilp'): AANTAL[f]['lacht'] = (0, 1, 0)
for f in ('schildpad', 'wasbeer'): AANTAL[f]['denkt'] = (0, 0, 1)
for f in FIGUUR:
    if f.startswith('speler_'): AANTAL[f] = {'neutraal': (1, 2, 2), 'blij': (1, 2, 2), 'vraag': (0, 1, 1), 'schrik': (1, 0, 0)}

# Een zinnetje waarin Whisper of tinyasr een woord hoorde (gereedschap/stemmen/taaloor.py) wordt opnieuw gegooid: naam -> de hoeveelste worp.
OPNIEUW = {'bol_blij_middel_2': 2, 'dommel_blij_lang_1': 2, 'dommel_sip_lang_2': 2, 'dommel_vraag_middel_1': 2, 'flap_blij_kort_1': 3, 'flap_blij_lang_1': 3, 'flap_neutraal_kort_1': 2, 'flap_neutraal_lang_1': 6, 'flap_neutraal_lang_2': 2, 'flap_neutraal_middel_1': 3, 'flap_sip_lang_1': 2, 'flap_sip_lang_2': 2, 'flap_vraag_middel_1': 6, 'leeuw_sip_lang_2': 2, 'leeuw_sip_middel_1': 2, 'schildpad_neutraal_lang_3': 4, 'schildpad_sip_lang_1': 2, 'schildpad_sip_middel_1': 2, 'schildpad_vraag_middel_1': 2, 'speler_hond_neutraal_lang_2': 2, 'speler_hond_neutraal_middel_1': 2, 'bol_blij_kort_1': 2, 'bol_blij_lang_1': 2, 'flap_schrik_lang_1': 2, 'pinguin_neutraal_kort_1': 2, 'schildpad_neutraal_middel_2': 2, 'wasbeer_lacht_middel_1': 3}

# ------------------------------------------------------------------ de roepjes

def toonhoogte(x, laag, hoog):
    """De toon van een roepje: het midden over de hardste stukjes, in Hz."""
    y = signal.resample_poly(x, 1, 2); hz = HZ // 2; w = int(max(0.02, 3.2 / laag) * hz); y = np.pad(y, (w // 2, w // 2)); venster = np.hanning(w); f, s = [], []
    eigen = np.fft.irfft(np.abs(np.fft.rfft(venster, 4 * w)) ** 2)[:w]; eigen /= eigen[0]
    for i in range(0, len(y) - w, hz // 200):
        b = y[i:i + w] * venster; a = np.fft.irfft(np.abs(np.fft.rfft(b, 4 * w)) ** 2)[:w]; sterk = a[0]; a = a / (a[0] + 1e-15) / np.maximum(eigen, 0.1); van, tot = int(hz / hoog), min(w - 2, int(hz / laag)); k = van + int(np.argmax(a[van:tot + 1])); top = a[k]
        k = next((z for z in range(van, k) if a[z] > 0.9 * top and a[z] > a[z - 1] and a[z] >= a[z + 1]), k)           # de kortste herhaling die bijna even goed past: niet een octaaf te laag
        if top > 0.45: f.append(np.log(hz / k)); s.append(np.sqrt(sterk))
    return float(np.exp(np.average(f, weights=s))) if len(f) > 3 else (laag * hoog) ** 0.5

_roep = {}
def roepjes(groep):
    if groep not in _roep:
        uit = {'k': [], 'l': []}; nr = {}
        for r in knip.STUKKEN.split('\n'):
            d = r.split()
            if not d or d[0] != groep: continue
            nr[d[1]] = nr.get(d[1], 0) + 1; x = lees('%s/%s_%s%d.flac' % (knip.UIT, groep, d[1], nr[d[1]])); uit[d[1]].append((signal.resample_poly(x, 2, 1), toonhoogte(x, float(d[5]), float(d[6]))))
        _roep[groep] = {s: sorted(l, key=lambda q: q[1]) for s, l in uit.items()}         # van laag naar hoog
    return _roep[groep]

def zing(roep, hz, buig, duur):
    """Een roepje op een toon (Hz), met een buiging in halve tonen (begin, eind), hoogstens duur s."""
    x, eigen = roep; st = np.clip(12 * np.log2(hz / eigen), -11, 9); n = int(len(x) / 2 / 2 ** ((st - 4) / 12)) + 10
    stap = 2 ** ((st + np.interp(np.arange(n) / HZ, [0, min(duur, len(x) / 2 / HZ / 2 ** (st / 12))], buig)) / 12); plek = (np.cumsum(stap) - stap[0]) * 2; plek = plek[plek < len(x) - 2]
    y = map_coordinates(x, [plek], order=3, mode='constant')
    if len(y) > n_(duur): y = y[:n_(duur)].copy(); m = n_(min(0.09, duur * 0.45)); y[-m:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, m))
    return y / (np.sqrt(uniform_filter1d(y * y, n_(0.05)).max()) + 1e-9) * 0.2

# ------------------------------------------------------------------ de melodie

def melodie(gevoel, n, r, F):
    """[soort, halve tonen vanaf de eigen toon, buiging, sterkte, stilte erna, rekken]"""
    wip = lambda a: r.uniform(-a, a); Z = []
    if gevoel in ('neutraal', 'vraag'):
        P = {1: ['l'], 3: [['k', 'k', 'l'], ['l', 'k', 'l'], ['k', 'l', 'k']], 5: [['k', 'l', 'k', 'k', 'l'], ['k', 'k', 'l', 'k', 'l'], ['l', 'k', 'k', 'l', 'k'], ['l', 'k', 'l', 'k', 'l']]}[n]; P = P if n == 1 else P[int(r.integers(len(P)))]
        if F.get('weinig'): P = {1: ['l'], 3: [['k', 'l'], ['l', 'k']], 5: [['l', 'k', 'l'], ['l', 'l'], ['k', 'l', 'l']]}[n]; P = P if n == 1 else P[int(r.integers(len(P)))]
        if gevoel == 'vraag': P = P[:-1] + ['l']
        for i, s in enumerate(P):
            u = i / max(1, len(P) - 1); eind = i == len(P) - 1; st = 1.4 - 2.8 * u + wip(1.4); b = (0.4, -1.3 if eind else wip(1.0))
            if eind and gevoel == 'vraag': st, b = 0.8 + wip(0.4), (-1.5, 4.0)
            Z.append([s, st, b, 1 - 0.18 * u, r.uniform(0.03, 0.06) if s == 'k' else r.uniform(0.05, 0.1), 1.25 if eind else 1])
    elif gevoel == 'blij':
        P = {1: ['k', 'l'], 3: ['k', 'k', 'l'], 5: ['k', 'k', 'l', 'k', 'l']}[n] if r.random() < 0.6 else {1: ['l'], 3: ['l', 'k', 'l'], 5: ['l', 'k', 'k', 'k', 'l']}[n]; om = r.random() < 0.5
        if F.get('weinig'): P = {1: ['l'], 3: ['k', 'l'], 5: ['l', 'k', 'l']}[n]
        for i, s in enumerate(P): u = i / max(1, len(P) - 1); Z.append([s, 1.8 + (2.4 if (i % 2 == 0) == om else 0) + 1.4 * u + wip(0.7), (-1.2, 2.2 if i == len(P) - 1 else 1.0), 0.9 + 0.1 * u, r.uniform(0.02, 0.045), 0.95])
    elif gevoel == 'sip':
        P = {1: ['l'], 3: ['l', 'l'], 5: ['l', 'k', 'l']}[n]
        for i, s in enumerate(P): u = i / max(1, len(P) - 1); Z.append([s, -0.8 - 2.6 * u + wip(0.5), (1.2, -2.8), 0.85 - 0.2 * u, r.uniform(0.12, 0.2), 1.3])
    elif gevoel == 'schrik':
        Z = [['l', 4.5 + wip(0.6), (-3.0, 2.0), 1, 0.14, 0.8]] + [['k', 2.6 + wip(0.8) - 0.8 * i, (0, -0.6), 0.45, 0.05, 0.9] for i in range({1: 0, 3: 2, 5: 3}[n])]
    elif gevoel == 'denkt':
        Z = [['k', -1 + wip(0.5), (0, 0), 0.6, 0.12, 1]] * (n > 1) + [['k', -0.4 + wip(0.3), (0, 0.4), 0.6, 0.15, 1]] * (n > 3) + [['l', -0.6 + wip(0.4), (-1.4, 3.0), 0.9, 0, 1.6]]
    elif gevoel == 'lacht':
        m = {1: 3, 3: 5, 5: 7}[n]; Z = [['k', 4.2 - 3.8 * i / (m - 1) + wip(0.4), (0.9, -0.9), 1 - 0.4 * i / (m - 1), 0.045, 0.85] for i in range(m)]
    if F.get('dubbel') and gevoel in ('neutraal', 'blij', 'vraag') and n > 1: Z = [q for z in Z[-max(2, len(Z) // 2 + 1):] for q in ([z[0], z[1] - 0.3, (0, 0.6), z[3] * 0.9, 0.03, 0.8], z)]       # Tjilp zegt alles twee keer
    if F.get('stotter') and gevoel != 'lacht': Z = [q for z in Z for q in ([[z[0], z[1], z[2], z[3] * 0.7, 0.03, 0.6]] if z[0] == 'k' and r.random() < F['stotter'] else []) + [z]]                    # Knol is zenuwachtig
    return Z

def zinnetje(fig, gevoel, maat, i):
    F = FIGUUR[fig]; naam = '%s_%s_%s_%d' % (fig, gevoel, maat, i + 1); r = toeval('%s %d' % (naam, OPNIEUW.get(naam, 1))); n, s = MATEN[maat]; R = roepjes(F['groep']); Z = melodie(gevoel, n, r, F)
    if maat == 'lang' and i % 2 == 0 and gevoel in ('neutraal', 'blij', 'vraag') and not F.get('weinig'):          # een zin met een komma erin: eerst een aanloopje dat omhoog blijft hangen
        A = melodie('neutraal', 3, r, F); A[-1][2:] = [(-0.4, 1.4), A[-1][3], 0.13, 1]; Z = A + Z
    rek = 1 / F['tempo']; vorige = {}; keus = []
    for z in Z:                          # nooit twee keer hetzelfde roepje achter elkaar; sip kiest uit de lagere, blij uit de hogere
        L = R[z[0]]; d = len(L) // 3; van, tot = (0, len(L) - d) if gevoel == 'sip' else (d, len(L)) if gevoel == 'blij' else (0, len(L)); kan = [j for j in range(van, tot) if j != vorige.get(z[0])] or [van]
        j = vorige[z[0]] = kan[int(r.integers(len(kan)))]; keus.append((L[j], r.uniform(0.9, 1.1)))
    for _ in range(4):                   # past het niet in de tijd, dan alles wat vlotter
        uit = np.zeros(n_(6)); t = 0.0
        for (soort, st, b, a, stil, lang), (roep, wat) in zip(Z, keus):
            hz = (roep[1] * 2 ** (np.clip(12 * np.log2(F['hz'] / roep[1]), -F['eigen'], F['eigen']) / 12) if 'eigen' in F else F['hz']) * 2 ** (st * F['wijd'] / 12)          # eigen: elk roepje blijft dicht bij zijn eigen toon
            y = zing(roep, hz, [q * F['wijd'] for q in b], F[soort] * lang * wat * rek ** 0.7); leg(uit, y, t, a); t += len(y) / HZ + stil * rek
        if t < min(LANGST, s * 1.18): break
        rek *= max(0.6, min(LANGST, s * 1.1) / t)
    x = uit[:n_(t + 0.05)]
    if 'vol' in F: x = np.tanh(x * F['vol'] / 0.3) * 0.3 / F['vol']
    if 'dof' in F: x = filter_(x, 'low', F['dof'], 2)
    x = filter_(galm(x, 0.10, 0.32, 3000, 0.12), 'high', F['onder']); a = np.abs(x); hoor = np.nonzero(a > a.max() * 10 ** (-46 / 20))[0]
    voor = np.nonzero(a > a.max() * 10 ** (-32 / 20))[0][0]      # het begin is meteen te horen
    x = x[max(0, voor - n_(0.006)):min(hoor[-1] + n_(0.015), n_(2.0))]; m = n_(0.02); x[-m:] *= np.linspace(1, 0, m); m = n_(0.005); x[:m] *= np.linspace(0, 1, m)
    return np.pad(effecten.tem(op_sterkte(x, DOEL, top=0.6)), n_(0.004))

# ------------------------------------------------------------------ het bestand voor het spel

def paginas(b):
    """Een Ogg-bestand in (kop, klank): de eerste twee bladzijden zijn voor alle zinnetjes gelijk."""
    p = 0
    for _ in range(2): n = b[p + 26]; p += 27 + n + sum(b[p + 27:p + 27 + n])
    return b[:p], b[p:]

def bak(w):
    fig, gevoel, maat, i, map_ = w; x = zinnetje(fig, gevoel, maat, i); pad = '%s/%s_%s_%s_%d.ogg' % (map_, fig, gevoel, maat, i + 1); schrijf(pad, x, OGG, 0); return w, open(pad, 'rb').read(), len(x) / HZ

if __name__ == '__main__':
    a = sys.argv[1:]; los = a[a.index('--los') + 1] if '--los' in a else os.path.join(HIER, '../../tmp/geluid/taal'); wil = [q for q in a if q in FIGUUR]; os.makedirs(los, exist_ok=True)
    werk = [(f, g, m, i, los) for f in FIGUUR for g, n in AANTAL[f].items() for m, k in zip(MATEN, n) for i in range(k)]
    nieuw = [w for w in werk if not wil or w[0] in wil]
    with Pool() as p: klaar = {w: (b, d) for w, b, d in p.map(bak, nieuw, 2)}
    for w in werk:
        if w not in klaar: pad = '%s/%s_%s_%s_%d.ogg' % (los, *w[:3], w[3] + 1); klaar[w] = (open(pad, 'rb').read(), len(lees(pad)) / HZ)
    kop = paginas(klaar[werk[0]][0])[0]; uit = bytearray(kop); stem = {}
    for w in werk:
        k, b = paginas(klaar[w][0]); assert k == kop, w
        stem.setdefault(w[0], {}).setdefault(w[1], {}).setdefault(w[2], []).append([len(uit), len(b)]); uit += b
    dier = {}
    for f in FIGUUR: dier.setdefault(FIGUUR[f]['groep'], f)
    dier.update({'puppy': 'speler_hond', 'kitten': 'speler_poes'})
    for naam, inhoud in (('taal.bin', bytes(uit)), ('taal.json', json.dumps({'kop': len(kop), 'stem': stem, 'dier': dier}, separators=(',', ':')).encode())):
        open(os.path.join(UIT, naam + '.half'), 'wb').write(inhoud); os.replace(os.path.join(UIT, naam + '.half'), os.path.join(UIT, naam))
    d = [klaar[w][1] for w in werk]; print('%d zinnetjes van %d figuren, %.2f tot %.2f s, samen %.0f s; taal.bin %.2f MB' % (len(werk), len(FIGUUR), min(d), max(d), sum(d), len(uit) / 1e6))
