#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Dierentaal: zinnetjes die je hoort maar niet verstaat, uit echte dieropnames (opname/, gemaakt door knip.py).

    taal.py                    alles -> spel/geluid/taal.bin en taal.json (en taal_<pakket>)        taal.py komma dons     alleen deze opnieuw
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
# meet: taalkeur.py zoekt de toon tot zoveel keer hz; vol: boventonen erbij, anders is een lage stem op een telefoon niet te horen; weinig: lange roepen, dus minder achter elkaar; eigen: elk roepje blijft zoveel halve tonen bij zijn eigen toon; spin_onder: van het gespin blijft over wat hoger is (Hz)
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
    # Vanaf hier alleen in een later pakket (pak). `dal`: wie in meer dan een latere aflevering praat; dat pakket gaat altijd voor dat van de aflevering open.
    # Kluit, snel geknaag met een tik van zijn tanden; Dot, de zus van Wolle: lager, trager en vlakker, en na elke zin tikken haar naalden; de molenaar: korte rollende roepjes boven zijn gespin, en af en toe een nies van het meel
    'konijn@schatzoeker': dict(groep='konijn', hz=585, k=0.13, l=0.21, tempo=1.6, wijd=1.1, onder=300, dof=5000, knaag=0.9, slot='tand', pak='dal'),
    'dot':       dict(groep='schaap', hz=265, k=0.24, l=0.62, tempo=0.88, wijd=0.75, onder=130, dof=2000, vol=1.6, weinig=True, eigen=10, meet=1.5, slot='naald', pak='dal'),
    'poes@molenaar': dict(groep='poes', hz=680, k=0.17, l=0.38, tempo=1.0, wijd=1.0, onder=260, dof=4200, brom=0.22, weinig=True, eigen=7, spin=0.18, spin_onder=280, slot='nies', pak='dal'),
    # Tuur, een traag oehoe dat in een gaap eindigt; de draak, zacht gesis met een kuchje erachteraan; het kleintje, gesnuffel en een tikje tegen zijn helm; en Boem van het koor, laag, rond en traag
    'uil@sterrenkijker': dict(groep='uil', hz=430, k=0.20, l=0.62, tempo=0.75, wijd=0.8, onder=200, dof=2600, weinig=True, vol=2.5, slot='gaap', ruim=1.4, pak='dal'),
    'draak':     dict(groep='gekko', hz=205, k=0.17, l=0.42, tempo=0.9, wijd=1.4, onder=170, dof=4200, weinig=True, vol=1.5, sis=0.5, slot='kuch', ruim=1.15, pak='dal'),
    'mol':       dict(groep='mol', hz=500, k=0.08, l=0.36, tempo=0.85, wijd=0.7, onder=300, dof=4200, eigen=4, slot='helm', ruim=1.3, pak='dal'),
    'boem':      dict(groep='boem', hz=132, k=0.24, l=0.60, tempo=0.75, wijd=1.1, onder=90, dof=2000, vol=3, weinig=True, eigen=6, kwaak=0.6, ruim=1.2, pak='dal'),
    # aflevering 2: Rem, laag gebrom met een pufje stoom erachteraan
    'das':       dict(groep='das', hz=225, k=0.17, l=0.50, tempo=0.95, wijd=0.7, onder=120, dof=2800, vol=1.8, brom=0.25, slot='puf', pak='afl2'),
    # aflevering 5: Hik, kort en omhoog, als een hik; Piep, hoog en helder; en de imker: zacht gespin met een bij erdoor
    'hik':       dict(groep='hik', hz=720, k=0.16, l=0.34, tempo=1.25, wijd=1.0, onder=300, dof=4200, octaaf=2, schiet=5, stotter=0.3, pak='afl5'),
    'piep':      dict(groep='piep', hz=2370, k=0.16, l=0.34, tempo=1.05, wijd=0.36, onder=800, dof=4500, pak='afl5'),
    'poes@imker': dict(groep='poes', hz=430, k=0.24, l=0.62, tempo=0.72, wijd=0.8, onder=150, dof=2600, brom=0.1, weinig=True, eigen=6, spin=0.33, slot='zoem', ruim=1.2, pak='afl5'),
    # aflevering 6: Stoer wakker, dezelfde stem als het slapende kleintje maar vlot en stellig; en Stoer onder de lampenkap: gedempt en lager
    'mol@wakker': dict(groep='mol', hz=585, k=0.09, l=0.33, tempo=1.1, wijd=1.25, onder=280, dof=4200, eigen=10, slot='helm', ruim=1.2, pak='afl6'),
    'mol@lamp':  dict(groep='mol', hz=465, k=0.08, l=0.33, tempo=0.95, wijd=0.8, onder=260, dof=1300, eigen=5, slot='helm', ruim=1.2, pak='afl6'),
    # de losse spelletjes: Haast, een hoog zuigend piepje dat eindeloos duurt; Vlug, lager en nog trager; Draf, een vos die trilt als een hinnik, en na elke zin blaast hij door zijn neus
    'haast':     dict(groep='muis', hz=1010, k=0.20, l=0.42, tempo=0.62, wijd=1.35, onder=380, dof=3200, ruim=1.3, pak='spelletjes'),
    'vlug':      dict(groep='kitten', hz=430, k=0.22, l=0.52, tempo=0.72, wijd=0.7, onder=150, dof=1900, weinig=True, eigen=9, ruim=1.4, pak='spelletjes'),
    'draf':      dict(groep='vos', hz=610, k=0.16, l=0.62, tempo=1.05, wijd=1.5, onder=200, dof=3400, brom=0.5, slot='puf', ruim=1.1, pak='spelletjes'),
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
AANTAL['konijn@schatzoeker'] = {'neutraal': (1, 2, 2), 'blij': (1, 2, 1), 'vraag': (0, 1, 0), 'sip': (0, 1, 0), 'schrik': (0, 1, 0)}
AANTAL['dot'] = {'neutraal': (1, 2, 3), 'blij': (0, 1, 1), 'vraag': (0, 1, 0), 'sip': (0, 1, 0), 'schrik': (0, 1, 0)}
AANTAL['poes@molenaar'] = {'neutraal': (1, 2, 2), 'blij': (0, 1, 1), 'vraag': (0, 1, 0), 'schrik': (0, 1, 0)}
AANTAL['uil@sterrenkijker'] = {'neutraal': (1, 3, 3), 'blij': (1, 1, 1), 'sip': (0, 1, 1), 'slaap': (0, 1, 1)}
AANTAL['draak'] = {'neutraal': (1, 3, 2), 'blij': (1, 1, 1), 'vraag': (0, 1, 0), 'sip': (0, 1, 1), 'schrik': (0, 1, 0)}
AANTAL['mol'] = {'slaap': (2, 3, 2)}                 # hij slaapt de hele tijd
AANTAL['boem'] = {'neutraal': (1, 3, 2), 'blij': (1, 1, 1), 'vraag': (0, 1, 0), 'sip': (0, 1, 0), 'denkt': (0, 1, 0)}
AANTAL['das'] = {'neutraal': (1, 3, 3), 'blij': (1, 1, 1), 'vraag': (0, 1, 0), 'sip': (0, 1, 0), 'schrik': (0, 1, 0), 'denkt': (0, 1, 0), 'lacht': (0, 1, 0)}
AANTAL['hik'] = {'neutraal': (1, 2, 2), 'blij': (1, 2, 1), 'vraag': (0, 1, 1), 'sip': (0, 1, 0), 'denkt': (0, 1, 0), 'lacht': (0, 1, 0)}
AANTAL['piep'] = {'neutraal': (1, 2, 2), 'blij': (1, 2, 1), 'vraag': (0, 1, 0), 'sip': (0, 1, 0), 'schrik': (0, 1, 0)}
AANTAL['poes@imker'] = {'neutraal': (1, 2, 2), 'blij': (0, 1, 1), 'sip': (0, 1, 0)}
AANTAL['mol@wakker'] = {'neutraal': (3, 4, 4), 'blij': (2, 2, 2), 'vraag': (0, 1, 1), 'sip': (1, 2, 1), 'schrik': (1, 1, 0), 'denkt': (0, 1, 1), 'lacht': (0, 1, 0)}
AANTAL['mol@lamp'] = {'neutraal': (4, 1, 2), 'schrik': (1, 1, 0)}          # hij zegt bijna altijd een woord
AANTAL['haast'] = {'neutraal': (1, 2, 3), 'blij': (1, 1, 3)}
AANTAL['vlug'] = {'neutraal': (1, 1, 2), 'blij': (0, 1, 2)}
AANTAL['draf'] = {'neutraal': (1, 2, 3), 'blij': (1, 2, 3)}
# andere namen voor dezelfde figuur, in `dier` van het pakket
OOK = {'dal': {'kluit': 'konijn@schatzoeker', 'schaap@dot': 'dot', 'molenaar': 'poes@molenaar', 'uil': 'uil@sterrenkijker', 'tuur': 'uil@sterrenkijker', 'kleintje': 'mol', 'kikker': 'boem'}, 'afl2': {'rem': 'das'}, 'afl5': {'imker': 'poes@imker'},
       'spelletjes': {'das': 'beer', 'buur': 'knol', 'mier': 'schildpad', 'beestje': 'speler_poes', 'slaper': 'dommel', 'strandgast': 'roest'}}      # Rem heeft zijn eigen stem zodra aflevering 2 open is
HEET = {'mol@wakker': 'mol'}          # onder die naam zoekt het spel hem in zijn pakket; dat gaat voor op de slapende mol van `dal`
for f in FIGUUR:
    if f.startswith('speler_'): AANTAL[f] = {'neutraal': (1, 2, 2), 'blij': (1, 2, 2), 'vraag': (0, 1, 1), 'schrik': (1, 0, 0)}

# Een zinnetje waarin Whisper of tinyasr een woord hoorde (gereedschap/stemmen/taaloor.py) wordt opnieuw gegooid: naam -> de hoeveelste worp.
OPNIEUW = {'bol_blij_middel_2': 2, 'dommel_blij_lang_1': 2, 'dommel_sip_lang_2': 2, 'dommel_vraag_middel_1': 2, 'flap_blij_kort_1': 3, 'flap_blij_lang_1': 3, 'flap_neutraal_kort_1': 2, 'flap_neutraal_lang_1': 6, 'flap_neutraal_lang_2': 2, 'flap_neutraal_middel_1': 3, 'flap_sip_lang_1': 2, 'flap_sip_lang_2': 2, 'flap_vraag_middel_1': 6, 'leeuw_sip_lang_2': 2, 'leeuw_sip_middel_1': 2, 'schildpad_neutraal_lang_3': 4, 'schildpad_sip_lang_1': 2, 'schildpad_sip_middel_1': 2, 'schildpad_vraag_middel_1': 2, 'speler_hond_neutraal_lang_2': 2, 'speler_hond_neutraal_middel_1': 2, 'bol_blij_kort_1': 2, 'bol_blij_lang_1': 2, 'flap_schrik_lang_1': 2, 'pinguin_neutraal_kort_1': 2, 'schildpad_neutraal_middel_2': 2, 'wasbeer_lacht_middel_1': 3,
    'das_blij_kort_1': 5, 'das_blij_lang_1': 2, 'das_blij_middel_1': 4, 'das_sip_middel_1': 3, 'das_lacht_middel_1': 2, 'das_neutraal_kort_1': 4, 'das_neutraal_lang_1': 2, 'das_neutraal_lang_3': 3, 'das_neutraal_middel_2': 5, 'das_schrik_middel_1': 5,
    # bij deze twee koos CLAP uit acht worpen: wat het meest een schaap of een poes is, en het minst een kikker of een monster
    'dot_neutraal_kort_1': 7, 'dot_neutraal_lang_2': 3, 'dot_schrik_middel_1': 3, 'dot_sip_middel_1': 7, 'dot_vraag_middel_1': 5, 'poes@molenaar_blij_lang_1': 5, 'poes@molenaar_blij_middel_1': 3, 'poes@molenaar_neutraal_kort_1': 7, 'poes@molenaar_neutraal_lang_2': 4, 'poes@molenaar_neutraal_middel_1': 3, 'poes@molenaar_schrik_middel_1': 3, 'poes@molenaar_vraag_middel_1': 2,
    'draak_blij_lang_1': 2, 'draak_blij_middel_1': 2, 'draak_neutraal_lang_2': 2, 'draak_sip_lang_1': 2,
    'piep_blij_middel_1': 5, 'piep_blij_middel_2': 3, 'piep_schrik_middel_1': 3, 'hik_blij_middel_2': 3, 'hik_neutraal_middel_2': 3, 'boem_vraag_middel_1': 3, 'poes@imker_neutraal_lang_1': 2, 'poes@imker_neutraal_lang_2': 5, 'poes@imker_neutraal_middel_1': 3, 'poes@imker_neutraal_middel_2': 4, 'poes@imker_sip_middel_1': 3}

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
    """Een roepje op een toon (Hz), met een buiging in halve tonen (begin, eind, of meer punten), hoogstens duur s."""
    x, eigen = roep; st = np.clip(12 * np.log2(hz / eigen), -11, 9); n = int(len(x) / 2 / 2 ** ((st - 4) / 12)) + 10
    stap = 2 ** ((st + np.interp(np.arange(n) / HZ, np.linspace(0, min(duur, len(x) / 2 / HZ / 2 ** (st / 12)), len(buig)), buig)) / 12); plek = (np.cumsum(stap) - stap[0]) * 2; plek = plek[plek < len(x) - 2]
    y = map_coordinates(x, [plek], order=3, mode='constant')
    if len(y) > n_(duur): y = y[:n_(duur)].copy(); m = n_(min(0.09, duur * 0.45)); y[-m:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, m))
    return y / (np.sqrt(uniform_filter1d(y * y, n_(0.05)).max()) + 1e-9) * 0.2

def knaag(x, st, r, F):
    """Onder een kort roepje: een paar happen van scherpe tandjes, even hoog of laag als de melodie."""
    G = roepjes('knager')['k']; uit = np.zeros(len(x) + n_(0.05)); leg(uit, x, 0, 0.3); t = 0.0
    while t < len(x) / HZ: g, eigen = G[int(r.integers(len(G)))]; y = zing((g, eigen), eigen * 2 ** ((st * 0.6 - 3) / 12), (0, 0), 0.075); leg(uit, y, t, F['knaag'] * r.uniform(0.7, 1)); t += r.uniform(0.062, 0.078)
    return uit

def sis(x, r, F):
    """Over een roepje: de adem van een blazende kat, laag en zacht, zolang het roepje duurt."""
    g, _ = roepjes('sis')['l'][int(r.integers(4))]; d = len(x) / HZ + 0.10; y = zing((g, 1000), 1000 * 2 ** (r.uniform(-6, -4) / 12), (-1.5, 1.0, -2.5), d)
    y = filter_(filter_(y, 'low', 3600, 1), 'high', 1000); y = y[:n_(d)] * bol(min(d, len(y) / HZ), 0.3, 0.5)[:len(y)]; uit = np.zeros(max(len(y), n_(d))); leg(uit, y, 0, F['sis']); leg(uit, x, 0.05, 0.75); return uit

def slot(soort, r, maat='middel', F=None, st=0.0):
    """Wat er na elke zin komt: het pufje van Rem, de tanden van Kluit, de naalden van Dot, de nies van de molenaar, de gaap van Tuur, het kuchje van de draak, het tikje tegen de helm, de bij van de imker."""
    if soort == 'gaap':
        d = 0.42 if maat == 'kort' else 0.72; g = roepjes('uil')['l'][-1 - int(r.integers(2))]; y = zing(g, F['hz'], (-3, 3, 4, 0, -5, -9), d); d = len(y) / HZ
        return 0.7 * y * bol(d, 0.35, 0.5) + 0.09 * ruisglij(d, r, glij(d, (0, 700), (0.35, 1500), (1, 500)), 0.6)[:len(y)] * bol(d, 0.4, 0.5)
    if soort == 'zoem':                  # een bij vliegt langs
        g = roepjes('zoem')['l'][int(r.integers(4))]; d = 0.3 if maat == 'kort' else 0.5; y = zing(g, 178, (2, 3, 0, -2.5), d); return 0.5 * filter_(y, 'low', 2600, 1) * bol(len(y) / HZ, 0.35, 0.5)[:len(y)]
    if soort == 'kuch':
        G = roepjes('kuch')['k']; g = G[int(r.integers(len(G)))]; y = zing(g, g[1] * 2 ** ((5 + st) / 12), (1, -2), 0.10); return rij(0.34, (y, 0.05, 0.7), (y, 0.19, 0.5), (ruis(0.09, r, 500, 3000, -2) * omhul(0.09, 0.004, 0.1), 0.05, 0.25))
    if soort == 'helm': return rij(0.3, *[(staven(0.12, [(h, 1, 0.10), (h * 2.31, 0.45, 0.05), (h * 3.87, 0.15, 0.03)]), t, a * 0.3) for t, a, h in ((0.05, 1, 860), (0.17, 0.6, 845))])
    if soort == 'naald': tik = lambda h: staven(0.07, [(h, 1, 0.06), (h * 2.3, 0.35, 0.03)]) + rij(0.07, (effecten.hout_(h * 0.55, 0.06, r), 0, 0.5)); return rij(0.36, (tik(1180), 0.03, 0.07), (tik(1390), 0.13, 0.055), (tik(1180), 0.27, 0.065))
    if soort == 'nies': return rij(0.52, (ruisglij(0.13, r, glij(0.13, 900, 1700), 0.5) * bol(0.13, 0.6, 0.2), 0.02, 0.22), (ruis(0.2, r, 700, 4200, -1) * omhul(0.2, 0.004, 0.2), 0.2, 0.8), (stem(glij(0.24, 560, 300), [(0, (350, 1700, 2700)), (1, U_)], schor=0.5, r=r) * omhul(0.24, 0.006), 0.21, 0.5))
    if soort == 'puf': return ruis(0.24, r, 420, 3400, -2) * omhul(0.24, 0.016, 0.26) * 0.42
    G = roepjes('tand')['k']; tik = zing((G[0][0], G[0][1]), G[0][1] * 0.8, (0, 0), 0.05); return rij(0.16, (tik, 0, 1.1), (effecten.hout_(1050, 0.05, r), 0, 0.12), (tik, 0.075, 0.7))

def gespin(d, r, F):
    """Een echte spinnende kat, iets sneller afgespeeld, onder de hele zin door."""
    G = roepjes('spin')['l']; x = G[int(r.integers(len(G)))][0]; plek = np.arange(int(len(x) / 2.6)) * 2.6; y = map_coordinates(x, [plek], order=3); lap = n_(0.12); uit = np.zeros(n_(d) + len(y)); y[:lap] *= np.sin(np.linspace(0, np.pi / 2, lap)); y[-lap:] *= np.cos(np.linspace(0, np.pi / 2, lap)); t = 0
    while t < n_(d): uit[t:t + len(y)] += y; t += len(y) - lap
    uit = filter_(uit[:n_(d)], 'high', F.get('spin_onder', 160)); uit = np.tanh(uit / (np.std(uit) * 2.2)); return uit / (np.sqrt(np.mean(uit * uit)) + 1e-9) * 0.2 * F['spin'] * bol(d, 0.12, 0.25)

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
    elif gevoel == 'slaap':              # laag en ver uit elkaar, en alles zakt weg: snuffel, snuffel, pfoe
        P = {1: ['l'], 3: ['k', 'l'], 5: ['l', 'k', 'l']}[n] if F.get('weinig') else {1: ['k', 'l'], 3: ['k', 'k', 'l'], 5: ['k', 'k', 'l', 'k', 'k', 'l']}[n]
        for i, s in enumerate(P): u = i / max(1, len(P) - 1); Z.append([s, -1.6 - 1.8 * u + wip(0.6), (0.6, -2.2) if s == 'l' else (0, 0), 0.9 - 0.25 * u if s == 'l' else 0.6, r.uniform(0.09, 0.13) if s == 'k' else r.uniform(0.16, 0.24), 1.2])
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
    F = FIGUUR[fig]; naam = '%s_%s_%s_%d' % (fig, gevoel, maat, i + 1); r = toeval('%s %d' % (naam, OPNIEUW.get(naam, 1))); n, s = MATEN[maat]; s *= F.get('ruim', 1); R = roepjes(F['groep']); Z = melodie(gevoel, n, r, F)
    if maat == 'lang' and i % 2 == 0 and gevoel in ('neutraal', 'blij', 'vraag') and not F.get('weinig'):          # een zin met een komma erin: eerst een aanloopje dat omhoog blijft hangen
        A = melodie('neutraal', 3, r, F); A[-1][2:] = [(-0.4, 1.4), A[-1][3], 0.13, 1]; Z = A + Z
    rek = 1 / F['tempo']; vorige = {}; keus = []
    for z in Z:                          # nooit twee keer hetzelfde roepje achter elkaar; sip kiest uit de lagere, blij uit de hogere
        L = R[z[0]]; d = len(L) // 3; van, tot = (0, len(L) - d) if gevoel == 'sip' else (d, len(L)) if gevoel == 'blij' else (0, len(L)); kan = [j for j in range(van, tot) if j != vorige.get(z[0])] or [van]
        j = vorige[z[0]] = kan[int(r.integers(len(kan)))]; keus.append((L[j], r.uniform(0.9, 1.1)))
    for _ in range(4):                   # past het niet in de tijd, dan alles wat vlotter
        uit = np.zeros(n_(6)); t = 0.0
        for (soort, st, b, a, stil, lang), (roep, wat) in zip(Z, keus):
            if 'octaaf' in F: roep = (signal.resample_poly(roep[0], F['octaaf'], 1), roep[1] / F['octaaf'])
            if F.get('schiet') and soort == 'l' and gevoel != 'sip': b = (b[0], b[0], b[1] + F['schiet'])          # Hik: het eind schiet omhoog
            hz = (roep[1] * 2 ** (np.clip(12 * np.log2(F['hz'] / roep[1]), -F['eigen'], F['eigen']) / 12) if 'eigen' in F else F['hz']) * 2 ** (st * F['wijd'] / 12)          # eigen: elk roepje blijft dicht bij zijn eigen toon
            y = zing(roep, hz, [q * F['wijd'] for q in b], F[soort] * lang * wat * rek ** 0.7)
            if 'brom' in F: y = y * (1 - F['brom'] * (0.5 + 0.5 * np.sin(2 * np.pi * np.cumsum(np.repeat(r.uniform(19, 31, len(y) // 2000 + 1), 2000)[:len(y)]) / HZ)) ** 2)          # de grom van een das: nooit twee keer even snel
            if 'kwaak' in F: tt = np.arange(len(y)) / HZ; y = y * (1 - F['kwaak'] * (0.5 + 0.5 * np.cos(2 * np.pi * np.cumsum(np.interp(tt, [0, tt[-1]], [34, 24]) * r.uniform(0.95, 1.05)) / HZ)) ** 1.5)          # de ribbel van een kwaak
            if 'knaag' in F and soort == 'k': y = knaag(y, st, r, F)
            if 'sis' in F: y = sis(y, r, F)
            leg(uit, y, t, a); t += len(y) / HZ + stil * rek
        if 'spin' in F: t += 0.18; leg(uit, gespin(t, r, F), 0)
        if 'slot' in F and (F['slot'] != 'nies' or gevoel == 'schrik' or maat == 'lang' and i % 2 == 0): y = slot(F['slot'], r, maat, F, float(np.clip(Z[-1][1], -4, 4))); leg(uit, y, t); t += len(y) / HZ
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
        if w not in klaar and any(FIGUUR[w[0]].get('pak') == FIGUUR[n[0]].get('pak') for n in nieuw): pad = '%s/%s_%s_%s_%d.ogg' % (los, *w[:3], w[3] + 1); klaar[w] = (open(pad, 'rb').read(), len(lees(pad)) / HZ)
    for pak in dict.fromkeys(FIGUUR[w[0]].get('pak') for w in nieuw):          # het eerste pakket (None) in taal.bin, de rest in taal_<pakket>.bin
        deze = [w for w in werk if FIGUUR[w[0]].get('pak') == pak]; kop = paginas(klaar[deze[0]][0])[0]; uit = bytearray(kop); stem = {}
        for w in deze:
            k, b = paginas(klaar[w][0]); assert k == kop, w
            stem.setdefault(w[0], {}).setdefault(w[1], {}).setdefault(w[2], []).append([len(uit), len(b)]); uit += b
        if pak == FIGUUR['mol']['pak']: stem['mol']['neutraal'] = stem['mol']['slaap']          # welk gevoel de ballon ook heeft: hij slaapt
        for f, n in HEET.items():
            if f in stem: stem[n] = stem[f]
        dier = {}
        for f in filter(FIGUUR.get, stem):
            if FIGUUR[f]['groep'] not in dier and (not pak or FIGUUR[f]['groep'] == f): dier[FIGUUR[f]['groep']] = f          # een konijn zonder naam blijft klinken als Knol
        dier.update({'puppy': 'speler_hond', 'kitten': 'speler_poes'} if not pak else OOK.get(pak, {})); naam = 'taal' + ('_' + pak if pak else '')
        for soort, inhoud in (('.bin', bytes(uit)), ('.json', json.dumps({'kop': len(kop), 'stem': stem, 'dier': dier}, separators=(',', ':')).encode())):
            open(os.path.join(UIT, naam + soort + '.half'), 'wb').write(inhoud); os.replace(os.path.join(UIT, naam + soort + '.half'), os.path.join(UIT, naam + soort))
        d = [klaar[w][1] for w in deze]; print('%d zinnetjes van %d figuren, %.2f tot %.2f s, samen %.0f s; %s.bin %.0f kB' % (len(deze), len(stem), min(d), max(d), sum(d), naam, len(uit) / 1e3))
    for b in os.listdir(UIT):            # een pakket waar niemand meer in praat
        if b.startswith('taal_') and b[5:].split('.')[0] not in {F.get('pak') for F in FIGUUR.values()}: os.remove(os.path.join(UIT, b)); print('weg:', b)
