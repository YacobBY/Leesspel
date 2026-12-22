# SPDX-License-Identifier: GPL-3.0-or-later
"""De muziek. Eigen melodietjes, hier uitgeschreven en met eigen instrumenten uitgerekend.

Een stuk heeft delen van 8 maten: a en b met een wijsje, c een ademhaling (weinig noten). Het spel zet ze in wisselende
volgorde achter elkaar en houdt af en toe een pauze, dus niemand hoort tien minuten lang hetzelfde rondje. Elk deel eindigt
zo dat a, b en c er allemaal op kunnen volgen. Een bestand duurt het deel zelf plus UITLOOP: daarin klinken de laatste noten
na, onder het begin van het volgende deel.

Alles is familie van elkaar: het titelwijsje begint met een sprong omhoog en een zwaai terug (e c g e | a g e). Dat gebaar
zit in elk stuk, met per gebied een eigen toonsoort, maat en instrument.

Schrift: noot.lengte in achtsten, r = rust, | = maatstreep. Akkoorden per maat; twee akkoorden in een maat met een /.
"""
import re
from klank import *
import effecten as F

UITLOOP = 1.4
STUKKEN = {}

# ------------------------------------------------------------------ instrumenten: f(Hz, s, sterkte, toeval) -> rij

def gitaar(h, d, v, r): return snaar(h, min(1.6, d + 0.7), r, 0.45, 0.9955 if h < 400 else 0.993) * v
def harp(h, d, v, r): return snaar(h, 1.6, r, 0.75, 0.9965, 0.4) * v
def pizz(h, d, v, r): return filter_(snaar(h, 0.45, r, 0.9, 0.965, 0.3), 'low', 2200, 1) * v * 1.5
def bas(h, d, v, r):
    e = min(0.9, d + 0.15); return toon(np.full(n_(e), h), (1, 0.55, 0.28, 0.12, 0.05)) * omhul(e, 0.008, 1.3) * v
def marimba(h, d, v, r): return (staven(0.7, [(h, 1, 0.75), (h * 3.93, 0.22, 0.16), (h * 9.2, 0.05, 0.05)], 0.002) + rij(0.7, (F.tikje(r, 0.01, 300, 2500), 0, 0.12))) * v
def klokspel(h, d, v, r): return staven(0.9, [(h, 1, 0.9), (h * 2.76, 0.2, 0.35), (h * 5.4, 0.06, 0.12)], 0.002) * v
def vibrafoon(h, d, v, r):
    e = 1.5; t = np.arange(n_(e)) / HZ; return staven(e, [(h, 1, 1.9), (h * 4.0, 0.12, 0.6), (h * 2.0, 0.08, 1.0)], 0.004) * (0.86 + 0.14 * np.sin(2 * np.pi * 4.6 * t)) * v
def adem(h, d, v, r, boven, tril, lucht, op=0.045):
    e = d + 0.09; t = np.arange(n_(e)) / HZ; na = np.clip((t - 0.22) / 0.3, 0, 1)
    f = h * (1 + tril * na * np.sin(2 * np.pi * 5.2 * t + r.uniform(0, 6))) * (1 - 0.018 * np.exp(-t / 0.018))
    o = np.minimum(1, t / op); a = np.clip((e - t) / 0.09, 0, 1); s = np.sin(o * np.pi / 2) * np.sin(a * np.pi / 2) * (0.88 + 0.12 * np.exp(-t / 0.25))
    return (toon(f, boven) + lucht * ruisglij(e, r, np.full(n_(e), h * 2.0), 0.5) * (1 + 2.5 * np.exp(-t / 0.03))) * s * v
def ocarina(h, d, v, r): return adem(h, d, v, r, (1, 0.12, 0.09, 0.02), 0.006, 0.16)
def panfluit(h, d, v, r): return adem(h, d, v, r, (1, 0.05, 0.16, 0.02, 0.03), 0.005, 0.28, 0.03)
def klarinet(h, d, v, r): return adem(h, d, v * 0.8, r, (1, 0.04, 0.45, 0.04, 0.22, 0.03, 0.1, 0.02, 0.04), 0.004, 0.05, 0.04)
def accordeon(h, d, v, r):
    b = [1 / k ** 1.15 for k in range(1, 12)]; e = d + 0.07; x = toon(np.full(n_(e), h * 1.0022), b) + toon(np.full(n_(e), h * 0.9978), b, 0.6)
    return filter_(x, 'low', 3000, 1) * bol(e, min(0.4, 0.05 / e), min(0.5, 0.08 / e)) * 0.42 * v
def orgel(h, d, v, r):
    e = d * 0.92 + 0.04; x = toon(np.full(n_(e), h), (1, 0.42, 0.34, 0.12, 0.16, 0.04, 0.05)) + 0.35 * toon(np.full(n_(e), h * 2.003), (1, 0.2))
    return (x * 0.62 + 0.25 * rij(e, (ruisglij(0.03, r, np.full(n_(0.03), h * 3), 0.6), 0))) * bol(e, min(0.4, 0.018 / e), min(0.4, 0.04 / e)) * v
def deken(h, d, v, r):
    e = d + 0.25; x = toon(np.full(n_(e), h * 1.002), (1, 0.3, 0.14, 0.05)) + toon(np.full(n_(e), h * 0.998), (1, 0.3, 0.14, 0.05), 1.1)
    return x * 0.5 * bol(e, min(0.4, 0.22 / e), min(0.5, 0.3 / e)) * v
def schud(r, v): return ruis(0.07, r, 4200, 9500) * bol(0.07, 0.35, 0.6) * v
def blok(r, v, h=820): return F.hout_(h, 0.08, r) * v
def pauk(r, v): return toon(glij(0.16, 130, 78), (1, 0.35)) * omhul(0.16, 0.003, 0.22) * v
def sleebellen(r, v): return staven(0.2, [(h * r.uniform(0.985, 1.015), a, q) for h, a, q in ((1760, 1, 0.16), (2217, 0.7, 0.13), (2637, 0.45, 0.1), (3520, 0.18, 0.07))], 0.006) * 0.45 * v
def puf(r, v): return ruis(0.2, r, 220, 2400, -3) * omhul(0.2, 0.014, 0.24) * v                  # een zuchtje stoom

# ------------------------------------------------------------------ noten lezen

TREDE = {'c': 0, 'd': 2, 'e': 4, 'f': 5, 'g': 7, 'a': 9, 'b': 11}
SOORT = {'': (0, 4, 7), 'm': (0, 3, 7), '7': (0, 4, 7, 10), 'm7': (0, 3, 7, 10)}
def hz(m): return 440 * 2 ** ((m - 69) / 12)

def wijsje(tekst, maat):
    """[(maat, achtste, midi, lengte)]; elke maat moet precies vol zijn."""
    uit = []
    for i, stuk in enumerate(tekst.split('|')):
        t = 0.0
        for w in stuk.split():
            naam, lengte = w.split('.', 1); lengte = float(lengte)
            if naam != 'r':
                m = re.fullmatch(r'([a-g])([#b]?)(\d)', naam)
                uit.append((i, t, TREDE[m[1]] + {'#': 1, 'b': -1, '': 0}[m[2]] + 12 * (int(m[3]) + 1), lengte))
            t += lengte
        assert t == maat, 'maat %d telt %s achtsten: %s' % (i + 1, t, stuk)
    return uit

def akkoord(naam):
    m = re.fullmatch(r'([A-G])([#b]?)(m7|m|7|)', naam); g = (TREDE[m[1].lower()] + {'#': 1, 'b': -1, '': 0}[m[2]]) % 12
    return g, [(g + s) % 12 for s in SOORT[m[3]]]

def ligging(klassen, rond):
    """De drie of vier noten van een akkoord zo dicht mogelijk bij `rond`."""
    return sorted(min((k + 12 * o for o in range(11)), key=lambda m: abs(m - rond - 0.1)) for k in klassen)

# ------------------------------------------------------------------ begeleiding: [(achtste, wat, lengte, sterkte)]; wat: 'bas', 'kwint', nummer of 'alles'

BEGELEIDING = {
    'tokkel': [(0, 'bas', 3, 1), (0, 0, 2, .5), (1, 1, 2, .45), (2, 2, 2, .6), (3, 1, 2, .45), (4, 'kwint', 3, .8), (4, 0, 2, .5), (5, 1, 2, .45), (6, 2, 2, .6), (7, 1, 2, .4)],
    'wals': [(0, 'bas', 2, 1), (2, 'alles', 1.2, .5), (4, 'alles', 1.2, .42)],
    'zwaai': [(0, 'bas', 3, 1), (0, 0, 2, .5), (1, 1, 2, .45), (2, 2, 2, .5), (3, 3, 2, .6), (4, 2, 2, .45), (5, 1, 2, .45)],
    'hop': [(0, 'bas', 1.5, 1), (2, 'alles', 1, .5), (4, 'kwint', 1.5, .85), (6, 'alles', 1, .5)],
    'pluk': [(0, 'bas', 2, 1), (2, 1, 1, .55), (3, 2, 1, .45), (4, 'kwint', 2, .8), (6, 2, 1, .55), (7, 1, 1, .4)],
    'sluip': [(0, 'bas', 1, 1), (2, 'terts', 1, .75), (4, 'kwint', 1, .9), (6, 'terts', 1, .7), (3, 'alles', .5, .3), (7, 'alles', .5, .3)],
    'stil': [(0, 'bas', 5, .9), (0, 0, 3, .4), (2, 1, 3, .4), (4, 2, 3, .4)],
}

def stuk(naam, uitleg, maat, tempo, melodie, begeleiding, toon_, delen, dubbel=None, slag=None, deken_=0.0, rond=62, swing=0.0, gebied=None, pak=None):
    """tempo: kwartnoten per minuut. delen: {'a': (akkoorden, wijsje), ...}"""
    if pak: PAK['muziek/' + naam] = pak
    STUKKEN[naam] = dict(locals())

def duur(naam):
    """Hoe lang een deel duurt voor het volgende begint, in s; op 10 ms precies."""
    s = STUKKEN[naam]; return round(8 * s['maat'] * 30.0 / s['tempo'], 2)

def maak(naam, deel):
    s = STUKKEN[naam]; r = toeval('muziek_%s_%s' % (naam, deel)); D = duur(naam); achtste = D / (8 * s['maat'])
    akkoorden, tekst = s['delen'][deel]; akkoorden = [x.strip().split('/') for x in akkoorden.split('|')]
    assert len(akkoorden) == 8 and tekst.count('|') == 7, naam + deel
    def bij(m, t):
        if s['swing'] and t % 2 == 1: t += s['swing']
        return max(0, (m * s['maat'] + t) * achtste + r.normal(0, 0.0035) + 0.004)
    U = n_(D + UITLOOP); mel, beg, vuil = np.zeros(U), np.zeros(U), np.zeros(U)
    ademt = deel == 'c'
    for m, t, noot, l in wijsje(tekst, s['maat']):
        v = (1.0 if t == 0 else 0.86) * r.uniform(0.93, 1.03) * (0.8 if ademt else 1)
        leg(mel, s['melodie'](hz(noot), l * achtste * 0.96, v, r), bij(m, t))
        if s['dubbel'] and not ademt and t % 2 == 0: leg(mel, s['dubbel'][0](hz(noot + s['dubbel'][1]), l * achtste, v * s['dubbel'][2], r), bij(m, t))
    for m, delen_ in enumerate(akkoorden):
        for t, wat, l, v in BEGELEIDING[s['begeleiding']]:
            g, klassen = akkoord(delen_[min(len(delen_) - 1, int(t * len(delen_) / s['maat']))]); noten = ligging(klassen[:3], s['rond']); v *= r.uniform(0.9, 1.05)
            if ademt and wat not in ('bas', 0, 1, 2): continue
            laag_ = g + 36 if g > 4 else g + 48                               # grondtoon tussen f2 en e3
            if wat == 'bas': leg(beg, bas(hz(laag_), l * achtste, v * 0.75, r), bij(m, t))
            elif wat == 'kwint': leg(beg, bas(hz(laag_ + (7 if laag_ < 45 else -5)), l * achtste, v * 0.75, r), bij(m, t))
            elif wat == 'terts': leg(beg, bas(hz(laag_ + klassen_af(klassen, g)), l * achtste, v * 0.75, r), bij(m, t))
            elif wat == 'alles':
                for i, k in enumerate(noten): leg(beg, s['toon_'](hz(k), l * achtste, v * 0.55, r), bij(m, t) + 0.006 * i)
            else: leg(beg, s['toon_'](hz((noten + [noten[0] + 12])[wat]), l * achtste, v * 0.8, r), bij(m, t))
        if s['deken_']:
            for i, naam_ in enumerate(delen_):
                L = s['maat'] / len(delen_)
                for k in ligging(akkoord(naam_)[1][:3], s['rond']): leg(beg, deken(hz(k), L * achtste, s['deken_'] * (1.3 if ademt else 1), r), bij(m, i * L))
        if s['slag'] and not ademt:
            for t, wat, v in s['slag']: leg(vuil, {'s': schud, 'b': blok, 'p': pauk, 'f': puf, 'r': sleebellen}[wat](r, v * r.uniform(0.8, 1.1)), bij(m, t))
    e = lambda x: np.sqrt(np.mean(x * x)) + 1e-9
    x = mel / e(mel) * 1.0 + beg / e(beg) * (0.62 if not ademt else 0.9) + vuil * 0.9
    x = galm(x, 0.22, 0.9, 3800, 0); x = filter_(x, 'high', 70)
    m = n_(0.5); x[-m:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, m)); x[:n_(0.002)] *= np.linspace(0, 1, n_(0.002))
    return op_sterkte(x, -23.5 if ademt else -21.0, luid, 0.6)

def klassen_af(klassen, g): return (klassen[1] - g) % 12

# ------------------------------------------------------------------ de stukken

stuk('titel', 'het titelwijsje: ocarina, klokspel en gitaar', 8, 120, ocarina, 'tokkel', gitaar, {
    'a': ('C | Am | Dm | G | F | C/G | G | C', 'e5.3 c5.1 g5.2 e5.2 | a5.3 g5.1 e5.4 | f5.3 d5.1 a5.2 f5.2 | g5.6 r.2 | c6.3 b5.1 a5.2 g5.2 | e5.2 g5.2 d5.4 | f5.3 e5.1 d5.2 b4.2 | c5.6 r.2'),
    'b': ('Am | Em | F | C | Dm | Am | Dm | G', 'a4.2 c5.2 e5.4 | g5.3 e5.1 b4.4 | c5.2 f5.2 a5.4 | g5.6 e5.2 | f5.2 e5.2 d5.2 f5.2 | e5.3 d5.1 c5.4 | d5.2 a5.2 f5.2 a5.2 | g5.6 r.2')},
    dubbel=(klokspel, 12, 0.22), slag=((2, 's', .5), (6, 's', .5), (3, 's', .25), (7, 's', .25), (0, 'p', .5)), swing=0.12)

stuk('dorp', 'het dorp: een walsje op de accordeon', 6, 132, accordeon, 'wals', gitaar, {
    'a': ('G | Em | C | D | G | Em | Am/D | G', 'b4.2 g4.1 b4.1 d5.2 | e5.2 d5.1 b4.1 g4.2 | c5.2 a4.1 c5.1 e5.2 | d5.4 a4.2 | b4.2 g4.1 b4.1 d5.2 | g5.2 e5.1 d5.1 b4.2 | c5.2 b4.1 a4.2 f#4.1 | g4.6'),
    'b': ('C | G | Am | D | Em | C | D | D', 'e5.2 g5.2 e5.2 | d5.4 b4.2 | c5.2 e5.2 c5.2 | a4.4 f#4.2 | g4.2 b4.2 e5.2 | e5.2 c5.2 g4.2 | a4.2 b4.1 c5.1 d5.2 | d5.4 a4.2'),
    'c': ('G | C | G | D | Em | C | D | G', 'd5.6 | e5.6 | d5.4 b4.2 | a4.6 | r.6 | g4.2 c5.2 e5.2 | d5.4 a4.2 | b4.6')},
    slag=((2, 's', .28), (4, 's', .22)), rond=59)

stuk('water', 'vijver, haven en strand: marimba en harp', 6, 124, marimba, 'zwaai', harp, {
    'a': ('D | G | D | A | Bm | G | Em/A | D', 'f#5.3 d5.2 e5.1 | g5.3 b4.3 | a5.2 f#5.1 d5.3 | e5.6 | f#5.3 d5.2 f#5.1 | b5.3 g5.3 | g5.2 f#5.1 e5.2 c#5.1 | d5.6'),
    'b': ('G | D | Em | Bm | G | D | A | A', 'b5.2 a5.1 g5.3 | f#5.2 g5.1 a5.3 | g5.2 f#5.1 e5.3 | d5.6 | b4.2 d5.1 g5.3 | f#5.2 d5.1 a4.3 | c#5.2 d5.1 e5.3 | e5.6'),
    'c': ('Bm | G | D | A | Bm | G | A | D', 'r.3 d5.3 | b4.6 | r.3 f#5.3 | e5.6 | r.3 d5.3 | g5.3 b4.3 | c#5.3 e5.3 | d5.6')},
    deken_=0.10, rond=62)

stuk('bos', 'het bos: klarinet en getokkelde strijkers', 8, 132, klarinet, 'pluk', pizz, {
    'a': ('Am | F | C | G | Am | F | G | C', 'c5.3 a4.1 e5.4 | f5.2 e5.1 c5.1 a4.4 | g4.3 c5.1 e5.2 c5.2 | d5.3 b4.1 g4.4 | c5.3 a4.1 e5.4 | a5.2 g5.1 f5.1 c5.4 | d5.2 e5.1 d5.1 b4.2 g4.2 | c5.8'),
    'b': ('Dm | Am | F | C | Dm | Am | F | G', 'f5.2 d5.2 a4.4 | e5.2 c5.2 a4.4 | a4.2 c5.2 f5.2 a5.2 | g5.6 e5.2 | f5.3 e5.1 d5.4 | c5.3 b4.1 a4.4 | a4.2 c5.2 f5.2 c5.2 | d5.8'),
    'c': ('Am | Am | F | C | Dm | Am | F | G', 'r.4 e5.4 | r.4 c5.2 a4.2 | r.4 a4.4 | g4.8 | r.4 f5.4 | e5.4 c5.4 | a4.4 c5.4 | b4.8')},
    deken_=0.07, slag=((2, 'b', .10), (6, 'b', .10)), rond=60)

stuk('heuvels', 'molen, moestuin en bijenwei: panfluit en gitaar', 8, 132, panfluit, 'tokkel', gitaar, {
    'a': ('F | Bb | F | C | F | Dm | Bb/C | F', 'a4.2 f4.1 g4.1 a4.2 c5.2 | d5.3 c5.1 bb4.2 d5.2 | c5.3 a4.1 f4.4 | g4.6 c5.2 | a4.2 f4.1 g4.1 a4.2 c5.2 | f5.3 e5.1 d5.2 a4.2 | bb4.2 d5.2 c5.2 g4.2 | f4.8'),
    'b': ('Bb | F | Gm | C | Bb | Am | Gm | C', 'f5.4 d5.2 bb4.2 | c5.6 a4.2 | bb4.2 d5.2 g5.4 | e5.6 c5.2 | d5.3 f5.1 d5.4 | c5.3 e5.1 a4.4 | bb4.3 a4.1 g4.2 bb4.2 | c5.8'),
    'c': ('F | Bb | F | C | Dm | Bb | C | F', 'r.2 c5.2 a4.4 | r.2 d5.2 bb4.4 | r.2 c5.2 f5.4 | e5.8 | r.2 d5.2 a4.4 | r.2 f5.2 d5.4 | c5.4 g4.4 | a4.8')},
    slag=((2, 's', .4), (6, 's', .4), (0, 'p', .35), (5, 's', .2)), rond=58, swing=0.08)

stuk('onder', 'grot, tunnel en sneeuwtop: vibrafoon, stil en een beetje geheim', 6, 100, vibrafoon, 'stil', harp, {
    'a': ('Em | C | G | D | Em | Am | D | Em', 'b4.2 e5.2 g5.2 | e5.4 c5.2 | d5.2 b4.2 g4.2 | a4.6 | b4.2 e5.2 g5.2 | a5.4 e5.2 | f#5.2 d5.2 a4.2 | e5.6'),
    'b': ('C | G | Am | Em | C | G | D | D', 'g5.2 e5.2 c5.2 | d5.4 b4.2 | c5.2 e5.2 a5.2 | g5.6 | e5.2 c5.2 g4.2 | b4.2 d5.2 g5.2 | f#5.4 e5.2 | d5.6'),
    'c': ('Em | Em | C | G | Am | Em | D | Em', 'r.4 b5.2 | r.2 g5.4 | r.4 e5.2 | d5.6 | r.2 e5.4 | r.2 g5.4 | f#5.6 | e5.6')},
    deken_=0.16, rond=59)

stuk('reis', 'kermis, station en sterrenwacht: een draaiorgel', 8, 138, orgel, 'hop', accordeon, {
    'a': ('Bb | Gm | Eb | F | Bb | Gm | Cm/F | Bb', 'd5.2 bb4.1 c5.1 d5.2 f5.2 | g5.2 f5.1 d5.1 bb4.4 | eb5.2 g5.1 eb5.1 bb4.2 eb5.2 | c5.4 f4.4 | d5.2 bb4.1 c5.1 d5.2 f5.2 | bb5.2 a5.1 g5.1 d5.4 | eb5.2 c5.2 a4.2 c5.2 | bb4.8'),
    'b': ('Eb | Bb | F | Bb | Eb | Bb | C | F', 'g5.3 f5.1 eb5.4 | f5.3 d5.1 bb4.4 | a4.2 c5.2 f5.2 c5.2 | d5.6 f5.2 | g5.3 f5.1 eb5.2 g5.2 | f5.3 d5.1 bb4.4 | c5.2 e5.2 g5.2 e5.2 | f5.8'),
    'c': ('Bb | F | Gm | Eb | Bb | F | Eb/F | Bb', 'r.2 f5.2 d5.4 | r.2 c5.2 a4.4 | r.2 d5.2 bb4.4 | g4.8 | r.2 f5.2 d5.4 | r.2 c5.2 f5.4 | eb5.4 c5.4 | bb4.8')},
    slag=((0, 'p', .45), (4, 'p', .3), (2, 's', .45), (6, 's', .45)), rond=58)

stuk('speur', 'op zoek naar sporen: sluipen op een lage klarinet', 8, 132, klarinet, 'sluip', pizz, {
    'a': ('Dm | Dm | Gm | A | Dm | Bb | A | Dm', 'd4.1 r.1 f4.1 r.1 a4.2 g#4.1 a4.1 | f4.2 r.2 d4.2 r.2 | g4.1 r.1 bb4.1 r.1 d5.2 c#5.1 d5.1 | c#5.2 a4.2 e4.4 | d4.1 r.1 f4.1 r.1 a4.2 g#4.1 a4.1 | d5.2 bb4.2 f4.4 | e4.1 a4.1 c#5.2 a4.2 e4.2 | d4.4 r.4'),
    'b': ('Gm | Dm | Gm | Dm | Bb | F | A | A', 'bb4.2 g4.1 a4.1 bb4.4 | a4.2 f4.1 g4.1 a4.4 | bb4.1 r.1 d5.1 r.1 g4.4 | f4.1 r.1 a4.1 r.1 d4.4 | bb4.2 d5.2 f5.2 d5.2 | c5.2 a4.2 f4.4 | e4.2 a4.2 c#5.2 e5.2 | a4.4 r.4')},
    slag=((2, 'b', .22), (6, 'b', .22), (3, 's', .2), (7, 's', .2)), rond=60, swing=0.3)

stuk('feest', 'het vliegerfeest: het titelwijsje met iedereen erbij', 8, 144, ocarina, 'hop', accordeon, {
    'a': ('C | Am | Dm | G | F | C/G | G | C', 'e5.1 e5.1 c5.1 d5.1 g5.2 e5.2 | a5.2 a5.1 g5.1 e5.4 | f5.1 f5.1 d5.1 e5.1 a5.2 f5.2 | g5.3 a5.1 g5.4 | c6.2 b5.1 a5.1 f5.2 a5.2 | g5.2 e5.2 d5.2 b4.2 | f5.2 e5.1 d5.1 b4.2 d5.2 | c5.2 e5.1 g5.1 c6.4'),
    'b': ('F | C | Dm | Am | F | C | D | G', 'a5.2 f5.2 c5.2 f5.2 | g5.2 e5.2 c5.4 | f5.2 d5.2 a4.2 d5.2 | e5.2 c5.2 a4.4 | a5.3 g5.1 f5.2 a5.2 | g5.3 f5.1 e5.2 g5.2 | f#5.2 a5.2 d5.2 f#5.2 | g5.6 r.2')},
    dubbel=(klokspel, 12, 0.3), slag=((0, 'p', .7), (4, 'p', .5), (2, 's', .6), (6, 's', .6), (1, 's', .25), (3, 's', .3), (5, 's', .25), (7, 's', .3)), rond=60)

# ------------------------------------------------------------------ korte deuntjes: gewone geluidjes, soort "deun"

def _speel(tekst, tempo, *stemmen, d):
    uit = np.zeros(n_(d)); r = toeval(tekst); a = 30.0 / tempo
    for instrument, schuif_, v in stemmen:
        t = 0.0
        for w in tekst.split():
            namen, l = w.split('.', 1); l = float(l)
            for naam in namen.split('+'):
                if naam != 'r': leg(uit, instrument(hz(wijsje('%s.1' % naam, 1)[0][2] + schuif_), l * a, v, r), t)
            t += l * a
    return uit

@F.klank('vondst', 'deun', 'iets gevonden!')
def _(r): return galm(_speel('g4.1 c5.1 e5.1 g4+c5+g5.3', 190, (gitaar, 0, .8), (klokspel, 0, .3), d=1.3), 0.15, 0.6)
@F.klank('gelukt', 'deun', 'een puzzel is opgelost')
def _(r): return galm(_speel('e5.1 c5.1 g4+e5+g5.3', 170, (ocarina, 0, .6), (gitaar, 0, .7), (klokspel, 0, .15), d=1.4), 0.15, 0.6)
@F.klank('lint', 'deun', 'een lintje voor de verzameling')
def _(r): return galm(_speel('g5.1 a5.1 e5+c6.3', 200, (klokspel, 0, .8), (harp, 0, .7), d=1.3), 0.25, 0.8)
@F.klank('spoor', 'deun', 'een spoor voor in het boekje')
def _(r): return galm(_speel('d4.1 f4.1 a4.1 g#4.1 a4+d5.3', 180, (pizz, 0, .9), (klarinet, 0, .5), d=1.6), 0.2, 0.7)
@F.klank('wind_terug', 'deun', 'de wind wordt wakker')
def _(r):
    uit = np.zeros(n_(4.4)); d = 4.2
    leg(uit, ruisglij(d, r, glij(d, (0, 240), (0.45, 900), (0.6, 700), (0.75, 1000), (1, 350)), 0.5) * bol(d, 0.5, 0.45), 0, 1.4)
    for i, m in enumerate((48, 55, 60, 64, 67, 72, 76, 79, 84, 88, 91, 96)): leg(uit, harp(hz(m), 1, 0.5, r), 0.9 + 0.095 * i, 0.5)
    for i, m in enumerate((84, 91, 88, 96)): leg(uit, klokspel(hz(m), 1, 0.35, r), 2.15 + 0.16 * i, 0.4)
    return galm(uit, 0.25, 1.0)
@F.klank('einde', 'deun', 'het slot van het verhaal')
def _(r):
    uit = np.zeros(n_(6.6)); wijs = _speel('e5.3 c5.1 g5.2 e5.2 a5.3 g5.1 b5.2 d6.2 c6.8', 126, (ocarina, 0, .8), (klokspel, 12, .25), d=6.6); a = 30 / 126
    for i, naam in enumerate(('C', 'F', 'G', 'C')):
        t0 = (0, 8, 12, 16)[i] * a; g, k = akkoord(naam); leg(uit, bas(hz(g + 36 if g > 4 else g + 48), 0.8, .8, r), t0)
        for j, m in enumerate(ligging(k, 62) + [72]): leg(uit, gitaar(hz(m), 1.2, .5, r), t0 + (0.03 if i < 3 else 0.06) * j); leg(uit, deken(hz(m), (4 if i in (1, 2) else 8) * a, .16, r), t0)
    leg(uit, F.LIJST['tover'][3](r), 16 * a + 0.2, 0.12)
    return galm(uit + wijs, 0.25, 1.0)

def controleer():
    """Muziekleer als toets: elke noot op een zware tel hoort bij het akkoord, of is er de none (2) of de kleine septiem (10) van."""
    klacht = []
    for naam, s in STUKKEN.items():
        for deel, (ak, tekst) in s['delen'].items():
            ak = [x.strip().split('/') for x in ak.split('|')]
            for m, t, noot, l in wijsje(tekst, s['maat']):
                g, k = akkoord(ak[m][min(len(ak[m]) - 1, int(t * len(ak[m]) / s['maat']))])
                zwaar = t == 0 or (l >= 2 and t % (3 if naam == 'water' else 2) == 0)
                if zwaar and noot % 12 not in k + [(g + 2) % 12, (g + 10) % 12]: klacht.append('%s %s maat %d tel %s: noot %d hoort niet bij %s' % (naam, deel, m + 1, t, noot % 12, ak[m]))
    return klacht
