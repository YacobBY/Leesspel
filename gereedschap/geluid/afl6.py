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

# ================================================================== boven het dal, de viersprong en de beek
@klank("vliegers_klapperen", "natuur", "vijf vliegers boven je bed: een vlaag, vijf doeken die klapperen, elk op zijn eigen toon, en de touwen die kraken")
def _(r):
    D = 3.0; uit = np.zeros(n_(D)); leg(uit, ruisglij(2.9, r, glij(2.9, (0, 380), (0.3, 760), (0.7, 560), (1, 340)), 0.6) * lijn(2.9, (0, 0), (0.3, 1), (0.7, 0.7), (1, 0)), 0, 0.5)
    for k in range(5):
        h = (420, 560, 700, 900, 1150)[k]; t = 0.15 + 0.17 * k; stap = r.uniform(0.075, 0.11)
        while t < 2.5: leg(uit, ruisglij(0.06, r, glij(0.06, h, h * 1.6), 0.7) * bol(0.06, 0.3, 0.5), t, (0.35 + 0.35 * np.sin(1.9 * t + k)) * (1 - 0.3 * t / 2.5)); t += stap * r.uniform(0.85, 1.3)
    for t0 in (0.4, 1.25, 2.1): leg(uit, F.LIJST["touw"][3](r), t0, 0.22)
    return galm(uit, 0.12, 0.6)
@klank("lijn_glijdt", "grap", "langs een lijn omlaag: een zoem die zakt, steeds sneller, met de ringen die tikken")
def _(r):
    d = 1.5; f = glij(d, (0, 760), (0.25, 690), (1, 300)); uit = np.zeros(n_(d + 0.1)); t = np.arange(n_(d)) / HZ
    leg(uit, ruisglij(d, r, f * 2.4, 0.4) * lijn(d, (0, 0), (0.1, 0.7), (0.8, 1), (1, 0)), 0, 0.8); leg(uit, toon(f * (1 + 0.012 * np.sin(2 * np.pi * 21 * t)), (1, 0.3, 0.12)) * lijn(d, (0, 0), (0.12, 0.6), (0.85, 0.9), (1, 0)), 0, 0.4)
    x, stap = 0.05, 0.12
    while x < 1.42: leg(uit, tikje(r, 0.006, 900, 4000), x, 0.45); x += stap; stap *= 0.93
    return galm(uit, 0.12, 0.5)
@klank("paal_draait", "ding", "honderd houten pijlen draaien: de paal kreunt, en dan klapperen ze een voor een de andere kant op")
def _(r):
    D = 1.9; uit = np.zeros(n_(D)); d = 1.2
    leg(uit, filter_(toon(glij(d, (0, 88), (0.4, 132), (1, 96)) * (1 + 0.05 * np.sin(2 * np.pi * 11 * np.arange(n_(d)) / HZ)), [1 / k for k in range(1, 12)]), 'band', [180, 1200], 1) * bol(d, 0.35, 0.5), 0, 0.5)
    for i in range(46): t = 0.12 + 1.45 * r.beta(1.6, 2.2); leg(uit, hout_(r.uniform(340, 980), 0.06, r), t, r.uniform(0.15, 0.6))
    leg(uit, hout_(240, 0.16, r), 1.28, 0.9); leg(uit, hout_(205, 0.2, r), 1.42, 0.7); return galm(uit, 0.16, 0.5)
@klank("steen_nat", "stap", "een sprong op een steen in het water: tok, en een kringetje", keer=2)
def _(r): h = r.uniform(430, 520); return rij(0.4, (steen_(r, h, 0.09), 0, 0.9), (toon(glij(0.09, 190, 110), (1, 0.3)) * omhul(0.09, 0.002), 0, 0.5), (druppel_(r.uniform(620, 900), 0.07, 1.5), 0.07, 0.4), (druppel_(r.uniform(900, 1250), 0.05, 1.5), 0.15, 0.2))
@klank("plons_groot", "grap", "een heel dier in de beek: een klap, een muur van water die weer neerkomt, en dan stil")
def _(r):
    D = 2.2; uit = np.zeros(n_(D)); leg(uit, toon(glij(0.3, 210, 60), (1, 0.4)) * omhul(0.3, 0.004), 0, 1.2); leg(uit, ruis(0.9, r, 260, 4200, -2) * omhul(0.9, 0.012, 0.5), 0, 1.3)
    for _ in range(46): t = 0.25 + 1.4 * r.beta(1.5, 2.6); leg(uit, druppel_(r.uniform(380, 1300), r.uniform(0.04, 0.09), 1.6), t, r.uniform(0.1, 0.5) * (1 - 0.4 * t))
    leg(uit, ruisglij(0.8, r, glij(0.8, 900, 420), 0.8) * bol(0.8, 0.2, 0.7), 0.45, 0.5); return galm(uit, 0.14, 0.6)
@klank("blub", "grap", "even is er niemand: vier luchtbellen, elk een beetje hoger")
def _(r): return rij(1.15, *[(toon(glij(0.12, (0, h), (0.5, h * 1.5), (1, h * 2.1)), (1, 0.15)) * bol(0.12, 0.25, 0.4), t, s) for h, t, s in ((170, 0, 0.7), (205, 0.26, 0.8), (250, 0.46, 0.9), (320, 0.8, 1.0))])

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
@klank("zak_bolt", "ding", "de zak bolt op: jute die kraakt en ritselt, steeds voller, en hij houdt zijn adem in")
def _(r):
    d = 1.15; uit = np.zeros(n_(d + 0.1)); op_ = lijn(d, (0, 0.05), (0.8, 1), (0.95, 0.9), (1, 0)); leg(uit, ruisglij(d, r, glij(d, 300, 1100), 0.9) * op_, 0, 0.7)
    for i in range(30): u = (i / 30) ** 0.8; leg(uit, ruis(0.04, r, 400, 2600 + 900 * u, -2) * bol(0.04, 0.3, 0.5), u * 1.02, 0.15 + 0.5 * u * r.random())
    leg(uit, toon(glij(d, 90, 210), (1, 0.4, 0.2)) * op_, 0, 0.35); return uit
@klank("lijn_zoemt", "ding", "een vliegerlijn staat strak: hij zoemt in je poot, en de vlieger trekt er twee keer aan")
def _(r):
    D = 2.0; uit = np.zeros(n_(D)); t = np.arange(n_(1.9)) / HZ; f = glij(1.9, (0, 196), (0.12, 220), (0.45, 210), (0.55, 233), (1, 220))
    leg(uit, filter_(toon(f * (1 + 0.006 * np.sin(2 * np.pi * 6 * t)), [1 / k for k in range(1, 9)]), 'low', 1400, 1) * lijn(1.9, (0, 0), (0.05, 1), (0.42, 0.5), (0.5, 0.9), (1, 0)), 0, 0.5)
    for t0 in (0.0, 0.9): leg(uit, snaar(220, 0.6, r, 0.5), t0, 0.6); leg(uit, F.LIJST["touw"][3](r), t0 + 0.02, 0.3)
    leg(uit, ruisglij(1.8, r, glij(1.8, 420, 800, 460), 0.6) * bol(1.8, 0.4, 0.5), 0.1, 0.35); return galm(uit, 0.12, 0.6)
@klank("steen_klikt", "ding", "het stuk schuift in de slaapsteen: steen over steen, klik, en de steen zingt heel zacht zijn eigen toon")
def _(r):
    uit = np.zeros(n_(2.6)); d = 0.75; leg(uit, ruis(d, r, 180, 1500, -3) * lijn(d, (0, 0), (0.2, 0.8), (0.85, 1), (1, 0)) * (0.7 + 0.3 * r.random(n_(d))), 0, 0.8)
    leg(uit, steen_(r, 330, 0.14), 0.76, 1.3); leg(uit, toon(glij(0.14, 170, 80), (1, 0.4)) * omhul(0.14, 0.002), 0.76, 0.9)
    for i, h in enumerate((294, 440, 587, 880)): leg(uit, staven(1.6, [(h, 1, 1.5), (h * 2.0, 0.2, 0.8)], 0.05), 0.92 + 0.11 * i, 0.2)
    return galm(uit, 0.32, 1.3, 2600)
@klank("koren_ruist", "natuur", "een bed landt in het koren: de halmen buigen, het zucht, en de veren geven nog een keer na")
def _(r):
    D = 2.4; uit = np.zeros(n_(D)); leg(uit, ruisglij(1.7, r, glij(1.7, (0, 900), (0.3, 1500), (1, 600)), 0.9) * lijn(1.7, (0, 0), (0.22, 1), (0.5, 0.5), (1, 0)), 0, 0.9)
    for i in range(60): t = 0.05 + 1.5 * r.beta(1.4, 2.6); leg(uit, tikje(r, r.uniform(0.004, 0.012), 900, 3600), t, r.uniform(0.08, 0.35))
    leg(uit, toon(glij(0.4, 130, 70), (1, 0.4)) * omhul(0.4, 0.02), 0.32, 0.6); leg(uit, F.LIJST["krak"][3](r), 0.95, 0.18); return galm(uit, 0.14, 0.7)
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

@laag("hoog", "hoog in de lucht: wind om je oren, en vijf doeken die af en toe klapperen", 17.0, 1.0)
def _(r, D):
    uit = ruisglij(D, r, np.exp(S.traag(r, D, np.log(380), np.log(820), 2.4)), 0.6) * S.traag(r, D, 0.45, 1, 2.2)
    def klapper_():
        k = int(r.integers(3, 8)); x = np.zeros(n_(0.9)); h = r.uniform(420, 1000)
        for i in range(k): leg(x, ruisglij(0.06, r, glij(0.06, h, h * 1.5), 0.7) * bol(0.06, 0.3, 0.5), i * r.uniform(0.07, 0.11), 1 - 0.1 * i)
        return x
    return S.strooi(uit, r, 0.45, klapper_, 0.08, 0.28)

# ================================================================== wat je waar hoort
# Tot de woorden thuis zijn is de markt stiller dan ooit: geen stem, alleen wat lucht en een blad dat ritselt; daarna klinkt hij weer zoals altijd (`als`). Op het lege perron
# hoor je de grote klok (dezelfde laag als in het postkantoor), tot de trein van vier uur er is.
THUIS_ = 'woorden_thuis'
PLEKKEN = {'vliegers': p("hout", "hoog", ["vogel", "vlag", "vogel", "tjilp"]),
    'markt_wit': p("steen", "weide", ["ritsel", "vogel", "ritsel"], als=[THUIS_, {'sfeer': 'markt', 'los': ["vogel", "vogel", "vleugels"]}]),
    'viersprong': p("zand", "wind", ["vogel", "krekel", "vogel", "krak"]),
    'beek': p("gras", "beek", ["vogel", "kwaak", "plonsje", "koekoek"]),
    'station_tijd': p("steen", "klok", ["vogel", "stoom", "vogel"], als=['dal_las', {'sfeer': 'trein', 'los': ["vogel", "stoom"]}]),
    'molen_feest': p("gras", "wind", ["vogel", "wieken", "krekel"], als=[['en', 'feest_klaar', ['niet', 'ochtend']], {'sfeer': 'nacht', 'los': ["krekel", "uil", "krekel"]}]),      # na het feest: krekels, en geen zuchtje wind
    'hol': p("zand", "hol", ["krak", "ritsel", "vogel"], luw=True), 'wagon': p("gras", "weide", ["vogel", "vogel", "tjilp", "blaadjes"])}
WEER, ZONDER_TREIN = {}, {}
