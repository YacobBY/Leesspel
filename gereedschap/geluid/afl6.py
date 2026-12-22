# SPDX-License-Identifier: GPL-3.0-or-later
"""Aflevering 6: wat pas met het pakket `afl6` meekomt (zie afl2.py, dat werkt net zo). Alles hier is uitgerekend. De muziek is `feest`, uit het eerste pakket: er komt geen stuk bij."""
from functools import partial
from klank import *
import effecten as F, sfeer as S
from effecten import bel_, druppel_, hout_, tikje
from plekken import p

PAK_ = 'afl6'
klank, laag = partial(F.klank, pak=PAK_), partial(S.laag, pak=PAK_)

def helm_(hz=860, d=0.12): return staven(d, [(hz, 1, d * 0.85), (hz * 2.31, 0.45, d * 0.45), (hz * 3.87, 0.15, d * 0.25)], 0.004)          # hetzelfde blik als achter elke zin van Stoer (taal.py)
def steen_(r, hz, d=0.07): return staven(d, [(hz, 1, d * 0.8), (hz * 1.53, 0.7, d * 0.55), (hz * 2.27, 0.35, d * 0.35)]) + rij(d, (tikje(r, 0.008, 500, 4000), 0, 0.8))
def aarde_(r, d, korrels):
    uit = np.zeros(n_(d))
    for _ in range(korrels): leg(uit, tikje(r, r.uniform(0.004, 0.012), 400, 2600), d * r.beta(1.2, 2.4), r.uniform(0.1, 0.7))
    return uit
def vel_(r):
    """Een woord dat wegvliegt: een velletje papier dat twee, drie keer slaat."""
    k = int(r.integers(2, 5)); uit = np.zeros(n_(0.4)); stap = r.uniform(0.045, 0.075); h = r.uniform(700, 1700)
    for i in range(k): leg(uit, ruisglij(0.05, r, glij(0.05, h, h * 1.5), 0.6) * bol(0.05, 0.42, 0.55), i * stap, 1 - 0.2 * i)
    return uit
TRAP = (392, 440, 523, 587, 659, 784, 880, 1047, 1175, 1319, 1568, 1760)          # vijf tonen per octaaf: alles past bij alles, en bij het feest

# ================================================================== de woordstenen
@klank("st_leg", "ding", "de poot van Stoer legt een steen: een zachte plof, en een tikje van zijn helm")
def _(r): return rij(0.62, (F.LIJST["plof"][3](r), 0, 0.45), (steen_(r, 610, 0.08), 0.008, 0.55), (steen_(r, 540, 0.05), 0.075, 0.18), (helm_(), 0.36, 0.32))
@klank("st_letter", "knop", "een lettersteen klikt op zijn plaats; st_letter_1 tot _5, elk een toon hoger", keer=5)
def _(r): i = LETTER[r.bit_generator.state['state']['state']]; h = TRAP[2 + i]; return rij(0.42, (steen_(r, 700, 0.05), 0, 0.55), (staven(0.38, [(h, 1, 0.36), (h * 3.93, 0.16, 0.08)], 0.002), 0.012, 0.8))
@klank("lampje", "knop", "een lampje aan het snoer; lampje_1 tot _12, elk een toon hoger", keer=12)
def _(r): i = LETTER[r.bit_generator.state['state']['state']]; h = TRAP[i]; return galm(rij(0.55, (tikje(r, 0.007, 700, 3500), 0, 0.45), (staven(0.5, [(h, 1, 0.48), (h * 2.0, 0.22, 0.25), (h * 2.76, 0.1, 0.12)], 0.004), 0.01, 0.8)), 0.15, 0.5)
LETTER = {toeval('%s_%d' % (n, i)).bit_generator.state['state']['state']: i for n, k in (('st_letter', 5), ('lampje', 12)) for i in range(k)}          # een recept krijgt alleen zijn toeval; daaraan is te zien de hoeveelste het is

# ================================================================== Stoer
@klank("helm_tik", "ding", "Stoer tikt op zijn helm: tik tik, en er dwarrelt wat aarde af", keer=2)
def _(r): return rij(0.75, (helm_(860, 0.14), 0, 0.8), (tikje(r, 0.008, 500, 3500), 0.004, 0.35), (helm_(845, 0.14), 0.14, 0.6), (aarde_(r, 0.4, 9), 0.2, 0.2), (ruis(0.3, r, 300, 1800, -3) * bol(0.3, 0.2, 0.7), 0.17, 0.16))
@klank("kap_valt", "ding", "de lampenkap glijdt van hem af, ploft in elkaar, en de rand draait nog een keer rond")
def _(r):
    uit = np.zeros(n_(2.0)); leg(uit, ruisglij(0.62, r, glij(0.62, (0, 900), (0.4, 1500), (1, 520)), 0.7) * lijn(0.62, (0, 0), (0.2, 0.6), (0.85, 1), (1, 0)), 0, 0.8)
    for i in range(16): leg(uit, tikje(r, r.uniform(0.004, 0.01), 900, 3500), 0.08 + 0.5 * r.random(), r.uniform(0.08, 0.3))          # de franje
    leg(uit, F.LIJST["plof"][3](r), 0.6, 0.75); t, w = 0.68, 0.17
    while w > 0.03: leg(uit, hout_(330 * r.uniform(0.96, 1.05), 0.06, r), t, 0.6 * (w / 0.17) ** 0.7); t += w; w *= 0.80
    return uit
@klank("sleutel_past", "ding", "het slot gaat na jaren open: het stroeft, klik, en de deksel zucht omhoog")
def _(r):
    uit = np.zeros(n_(2.5)); leg(uit, F.LIJST["slot"][3](r)[:n_(0.2)], 0, 0.8); t = 0.3
    for i in range(6): leg(uit, staven(0.05, [(r.uniform(560, 760), 1, 0.04), (r.uniform(1300, 1700), 0.5, 0.02)]) + rij(0.05, (tikje(r, 0.008, 600, 3500), 0, 0.7)), t, 0.2 + 0.03 * i); t += r.uniform(0.035, 0.075)
    leg(uit, staven(0.22, [(415, 1, 0.2), (1010, 0.6, 0.1), (1720, 0.3, 0.05)]), 0.92, 1.15); leg(uit, hout_(230, 0.14, r), 0.925, 0.9); t = 1.15
    for i in range(14): leg(uit, hout_(np.interp(i, [0, 13], [260, 470]), 0.06, r), t, 0.42 * np.sin(np.pi * (i + 1) / 15)); t += r.uniform(0.028, 0.06)
    d = 0.9; leg(uit, ruisglij(d, r, glij(d, 500, 950, 600), 0.6) * bol(d, 0.35, 0.6), 1.25, 0.3)
    for i, h in enumerate((392, 523, 659)): leg(uit, staven(0.75, [(h, 1, 0.8), (h * 2.76, 0.12, 0.25)], 0.01), 1.5 + 0.13 * i, 0.22)
    return galm(uit, 0.14, 0.7)

# ================================================================== de tunnel, de markt en de molen
@klank("lichtjes", "grap", "overal in het donker gaan lichtjes aan: gewemel van kleine klokjes, en de lantaarn van de kikker")
def _(r):
    uit = np.zeros(n_(2.6))
    for i in range(34): t = 2.0 * r.beta(1.5, 1.9); leg(uit, bel_(TRAP[int(r.integers(3, 12))], 0.34), t, r.uniform(0.15, 0.6) * (1 - 0.2 * t))
    for t0 in (0.35, 0.95, 1.4): d = 0.5; h = r.uniform(200, 235); leg(uit, filter_(toon(glij(d, h, h * 1.12, h), [1 / k for k in range(1, 9)]), 'band', [300, 1300], 1) * bol(d, 0.45, 0.5), t0, 0.1)          # een vuurvliegje zoemt langs
    leg(uit, F.LIJST["klik"][3](r), 1.7, 0.7); leg(uit, staven(0.7, [(523, 1, 0.7), (784, 0.5, 0.6), (1047, 0.25, 0.4)], 0.02), 1.72, 0.55)
    return galm(uit, 0.35, 1.2, 3000)
@klank("zwerm", "natuur", "de zak springt open en alle woorden vliegen uit, over de daken naar huis: papier en vleugels, vijf tellen")
def _(r):
    D = 5.2; uit = np.zeros(n_(D)); leg(uit, F.LIJST["poef"][3](r), 0, 0.9); leg(uit, F.LIJST["plof"][3](r), 0, 0.6); leg(uit, ruis(0.16, r, 500, 3200, -2) * omhul(0.16, 0.004, 0.18), 0.03, 0.8)
    d = 4.9; vol_ = lijn(d, (0, 0.25), (0.14, 1), (0.42, 0.85), (0.75, 0.35), (1, 0)); leg(uit, ruisglij(d, r, glij(d, (0, 420), (0.25, 1100), (0.6, 1500), (1, 900)), 0.7) * vol_, 0.05, 0.5)
    for _ in range(200): t = 4.6 * r.beta(1.45, 2.7); leg(uit, vel_(r), 0.05 + t, r.uniform(0.15, 0.65) * (1 - 0.6 * t / 4.6))
    for t0, s in ((0.12, 1.1), (0.6, 1.2), (1.2, 1.0), (1.85, 0.75), (2.5, 0.5), (3.2, 0.3)): leg(uit, F.LIJST["vleugels"][3](r), t0, s)
    for i in range(20): t = 0.25 + 3.9 * (i / 19) ** 1.15; leg(uit, staven(0.5, [(TRAP[min(11, 2 + int(i * 0.42 + r.uniform(0, 2)))], 1, 0.5)], 0.004), t, 0.09 * (1 - 0.4 * i / 19))          # steentjes die weer woorden worden
    return galm(uit, 0.2, 0.9)
@klank("wind_ligt", "natuur", "de wind gaat liggen: een lange vlaag die uitademt, de wieken kraken en staan stil, en ver weg zakt een vlieger in het koren")
def _(r):
    D = 6.0; uit = np.zeros(n_(D)); d = 5.0; adem = lijn(d, (0, 0.15), (0.10, 1), (0.28, 0.55), (0.40, 0.75), (0.58, 0.33), (0.68, 0.38), (1, 0)); hoogte = glij(d, (0, 350), (0.10, 900), (0.28, 520), (0.40, 720), (0.58, 430), (0.68, 470), (1, 260))
    leg(uit, ruisglij(d, r, hoogte, 0.6) * adem, 0, 0.9); leg(uit, ruis(d, r, 250, 2600, -3) * adem ** 1.5, 0, 0.35)
    for t0, s in ((0.9, 0.2), (2.2, 0.15), (3.6, 0.1)):
        for i in range(8): leg(uit, hout_(np.interp(i, [0, 7], [330, 250]) * r.uniform(0.97, 1.03), 0.07, r), t0 + 0.045 * i * (1 + 0.1 * t0) + r.uniform(0, 0.012), s * np.sin(np.pi * (i + 1) / 9))
    leg(uit, hout_(205, 0.2, r), 3.95, 0.2); leg(uit, filter_(ruis(0.7, r, 400, 2600, -3) * bol(0.7, 0.3, 0.6), 'low', 1800, 1), 4.55, 0.13)
    return galm(uit, 0.2, 1.2, 2400)

# ================================================================== onder de markt
@laag("hol", "een kleine ronde kamer van aarde: bijna stil, een drup, en heel ver boven je de markt", 17.0, 4.0)
def _(r, D):
    markt = filter_(S.geroezemoes(r, D, 9), 'low', 750, 1); drup = np.zeros(n_(D)); t = r.uniform(3.0, 5.0)
    while t < D - 2.5: leg(drup, druppel_(r.uniform(430, 780), 0.1, 1.35), t, r.uniform(0.35, 0.7)); t += r.uniform(4.0, 7.0)
    return 0.7 * ruis(D, r, 210, 950, -4) * S.traag(r, D, 0.75, 1, 2.2) + 0.9 * markt, 0.32 * galm(drup, 0.8, 0.9, 1800, 0)

# ================================================================== wat je waar hoort
PLEKKEN = {'hol': p("zand", "hol", ["krak", "ritsel", "vogel"], luw=True), 'wagon': p("gras", "weide", ["vogel", "vogel", "tjilp", "blaadjes"])}
WEER, ZONDER_TREIN = {}, {}
