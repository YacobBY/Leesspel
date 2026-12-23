# SPDX-License-Identifier: GPL-3.0-or-later
"""Aflevering 2: wat pas met het pakket `afl2` meekomt. De recepten werken zoals in effecten.py, sfeer.py en muziek.py; met pak=PAK komen ze niet in lijst.json maar in
geluid_afl2.json, en de dierentaal (FIGUUR in taal.py met pak='afl2') in taal_afl2.json en .bin. Wat ook een andere aflevering nodig heeft staat in dal.py.
"""
from functools import partial
from klank import *
import effecten as F, muziek as M, sfeer as S
from effecten import bel_, druppel_, hout_, koper, tikje
from plekken import p

PAK_ = 'afl2'
klank, laag, stuk = partial(F.klank, pak=PAK_), partial(S.laag, pak=PAK_), partial(M.stuk, pak=PAK_)

def blad_(r, laag_=1500, hoog_=4200, d=None):
    """Een blad dat ritselt."""
    d = d or r.uniform(0.03, 0.1); return ruisglij(d, r, glij(d, r.uniform(laag_, hoog_), r.uniform(laag_, hoog_)), 0.55) * bol(d, 0.25, 0.65)
def blik_(d=0.2, hz=560): return staven(d, [(hz, 1, d), (hz * 2.31, 0.6, d * 0.6), (hz * 3.87, 0.28, d * 0.35)])

# ================================================================== de praatlijn
@klank("lijn_bobbel", "grap", "de zin bobbelt door de draad; speel hem om de 0,45 s zolang de bobbel loopt", keer=2)
def _(r):
    uit = np.zeros(n_(0.5))
    for i in range(4): h = r.uniform(250, 380); leg(uit, toon(glij(0.1, (0, h), (0.4, h * 1.1), (1, h * 1.7)), (1, 0.35, 0.12)) * omhul(0.1, 0.006, 0.13), 0.112 * i + r.uniform(0, 0.02), r.uniform(0.6, 1))
    return uit
@klank("lijn_aan", "ding", "een blikken tik: de zin komt aan in het blikje")
def _(r): return rij(0.36, (blik_(0.22), 0), (tikje(r, 0.012, 500, 4000), 0, 0.6), (blik_(0.16, 640), 0.12, 0.4), (druppel_(420, 0.08, 1.5), 0.05, 0.35))

# ================================================================== de grote hoorn
def kras(r, d):
    uit = np.zeros(n_(d))
    for _ in range(int(d * 60)): leg(uit, tikje(r, r.uniform(0.003, 0.01), 500, 3500), r.uniform(0, d - 0.01), r.uniform(0.1, 0.8))
    return uit
@klank("hoorn_hapert", "ding", "de zieke hoorn: hij roept, er valt een gat, en hij weet het niet meer")
def _(r):
    h_ = lambda d, *hz: koper(glij(d, *hz), d, 0.03)
    return galm(rij(1.75, (h_(0.24, 294, 300), 0), (h_(0.2, 370, 366), 0.3, 0.9), (kras(r, 0.34), 0.52, 0.28), (h_(0.1, 330, 322), 0.88, 0.6), (kras(r, 0.12), 0.98, 0.2), (h_(0.42, (0, 247), (0.5, 262), (1, 330)), 1.14, 0.75)), 0.16, 0.7)
@klank("hoorn_zucht", "ding", "de grote hoorn zakt met een zucht recht")
def _(r):
    d = 1.15; rek = np.zeros(n_(0.4)); t = 0.0
    for i in range(9): leg(rek, blik_(0.07, r.uniform(330, 460)), t, 0.4 + 0.5 * r.random()); t += r.uniform(0.025, 0.055)
    zucht = koper(glij(d, (0, 392), (0.15, 400), (0.8, 220), (1, 208)), d, 0.1) * lijn(d, (0, 0.5), (0.25, 1), (1, 0.25)) + 0.9 * ruisglij(d, r, glij(d, 1500, 1000, 450), 0.6) * bol(d, 0.2, 0.6)
    return galm(rij(1.7, (rek, 0, 0.45), (zucht, 0.24), (blik_(0.3, 262), 1.38, 0.55), (hout_(210, 0.16, r), 1.38, 0.6)), 0.15, 0.7)
@klank("steen_in_hoorn", "ding", "de steen valt op zijn plaats, en het koper zingt even mee")
def _(r):
    d = 1.3; gloei = sum(toon(np.full(n_(d), h), (1, 0.25, 0.1)) * a for h, a in ((262, 1), (392, 0.7), (523, 0.5))) * bol(d, 0.4, 0.55)
    return galm(rij(1.6, (staven(0.09, [(720, 1, 0.07), (1650, 0.5, 0.04)]), 0, 0.7), (tikje(r, 0.012, 400, 4000), 0, 0.6), (blik_(0.5, 262), 0.11, 0.9), (gloei, 0.18, 0.3)), 0.2, 0.9)
@klank("kleurgolf", "natuur", "een golf van kleur rolt over het perron: blad dat meegaat, en klokjes omhoog")
def _(r):
    d = 2.5; uit = np.zeros(n_(2.9)); golf = lijn(d, (0, 0.05), (0.35, 0.8), (0.55, 1), (1, 0)); leg(uit, ruisglij(d, r, glij(d, (0, 380), (0.5, 1150), (1, 480)), 0.6) * golf, 0, 0.9)
    for _ in range(46): leg(uit, blad_(r), d * r.beta(2.6, 2.4), r.uniform(0.1, 0.55))
    for i, h in enumerate((262, 330, 392, 440, 523, 659, 784, 880, 1047)): leg(uit, bel_(h, 0.75), 0.35 + 0.17 * i + r.uniform(0, 0.02), 0.34 * (1 - 0.04 * i))
    return galm(uit, 0.25, 1.0)

# ================================================================== de boom, de trein en de wagon
@klank("boom_til", "ding", "Ebbe tilt de boom op en zet hem rechtop: kraak, geritsel, plof")
def _(r):
    uit = np.zeros(n_(2.3)); t = 0.0
    for i in range(15): leg(uit, hout_(r.uniform(230, 470), 0.07, r), t, r.uniform(0.35, 1)); t += r.uniform(0.012, 0.075)
    for _ in range(60): leg(uit, blad_(r), 0.15 + 1.45 * r.beta(1.6, 1.4), r.uniform(0.15, 0.7))
    leg(uit, F.LIJST["plof"][3](r), 1.62, 1.1); leg(uit, hout_(190, 0.2, r), 1.62, 0.6)
    for _ in range(14): leg(uit, blad_(r), 1.7 + 0.5 * r.beta(1.1, 2.4), r.uniform(0.1, 0.45))
    return uit
@klank("rem_los", "ding", "Rem laat na drie jaar de rem los: een klak, en alle lucht eruit")
def _(r):
    d = 0.95; return galm(rij(1.3, (staven(0.16, [(310, 1, 0.14), (745, 0.6, 0.08), (1410, 0.3, 0.05)]), 0), (tikje(r, 0.02, 300, 3000), 0, 0.8), (ruisglij(d, r, glij(d, (0, 2300), (0.2, 1900), (1, 700)), 0.8) * lijn(d, (0, 0), (0.05, 1), (0.4, 0.5), (1, 0)), 0.1, 0.8), (hout_(240, 0.12, r), 1.02, 0.4)), 0.1, 0.5)
@klank("wagon_rolt", "ding", "de laatste wagon rolt het zijspoor op, steeds trager, en tikt tegen het stootblok")
def _(r):
    d = 2.9; uit = np.zeros(n_(3.9)); leg(uit, ruis(d, r, 100, 800, -2) * lijn(d, (0, 0), (0.12, 1), (0.6, 0.7), (1, 0.1)), 0, 0.42); t, w = 0.1, 0.3
    while t < 2.75:
        for dt in (0, 0.075): leg(uit, staven(0.09, [(430, 1, 0.06), (1100, 0.55, 0.04), (1900, 0.25, 0.03)]), t + dt, 0.34 * (1 - t / 4.2))
        t += w; w *= 1.17
    leg(uit, F.LIJST["bonk"][3](r), 2.95, 0.7); leg(uit, blik_(0.25, 330), 2.95, 0.35); leg(uit, hout_(230, 0.1, r), 3.17, 0.25)
    return galm(rij(4.0, (uit, 0), (ruis(0.5, r, 500, 3000, -3) * omhul(0.5, 0.05, 0.6), 3.3, 0.22)), 0.12, 0.6)

# ================================================================== de kermis, de wagon, het weer
@klank("lampjes", "grap", "duizend lampjes gaan aan, de een na de ander")
def _(r):
    uit = np.zeros(n_(2.0)); trap = (523, 587, 659, 784, 880, 1047, 1175, 1319)
    leg(uit, F.LIJST["klik"][3](r), 0, 0.9)
    for i in range(30): u = (i / 29) ** 0.75; leg(uit, bel_(trap[min(7, int(u * 6 + r.uniform(0, 2)))], 0.3), 0.08 + 1.25 * u + r.uniform(0, 0.02), 0.25 + 0.45 * r.random()); leg(uit, tikje(r, 0.006, 700, 4000), 0.08 + 1.25 * u, 0.3 * r.random())
    d = 1.5; leg(uit, toon(np.full(n_(d), 131.0), (0.4, 1, 0.5, 0.3)) * bol(d, 0.4, 0.5), 0.4, 0.14)
    return galm(uit, 0.22, 0.8)
@klank("kwast", "ding", "Tinus verft een naam op de wagon: drie streken")
def _(r): return rij(1.15, *[(ruisglij(d, r, glij(d, a, b), 0.6) * bol(d, 0.25, 0.5) * (0.8 + 0.2 * np.sin(2 * np.pi * 47 * np.arange(n_(d)) / HZ)), t0, s) for t0, d, a, b, s in ((0, 0.26, 1100, 2100, 0.9), (0.34, 0.22, 2000, 1200, 0.7), (0.66, 0.42, 1000, 2300, 1))])
@klank("bladvlaag", "natuur", "een vlaag tilt een hoop blad op en legt hem weer neer")
def _(r):
    d = 2.0; uit = np.zeros(n_(2.3)); leg(uit, ruisglij(d, r, glij(d, (0, 320), (0.4, 720), (1, 300)), 0.5) * bol(d, 0.4, 0.55), 0, 0.8)
    for _ in range(70): leg(uit, blad_(r, 1100, 3600), 0.1 + 1.95 * r.beta(2.2, 2.2), r.uniform(0.1, 0.6))
    return uit

# ================================================================== de lagen
@laag("herfst", "wind door kale takken, en blad dat over de grond schuift", 9.0)
def _(r, D):
    vlaag = S.traag(r, D, 0.0, 1, 2.4) ** 1.5; uit = 0.75 * ruisglij(D, r, np.exp(S.traag(r, D, np.log(420), np.log(780), 2.0)), 0.8) * (0.2 + 0.9 * vlaag) + 0.25 * ruis(D, r, 350, 2200, -4); t = 0.0
    while t < D - 0.2: leg(uit, blad_(r, 1000, 2700), t, (0.05 + 0.6 * vlaag[n_(t)]) * r.uniform(0.2, 1)); t += r.exponential(0.045)
    return uit

# ================================================================== de muziek: aan tafel, en in de ochtend
def stoomfluit(h, d, v, r): return M.adem(h, d, v, r, (1, 0.2, 0.11, 0.03), 0.004, 0.2, 0.05)
stuk('stoomwals', 'aan tafel en in de ochtend: een rustige wals op een puffend treintje', 6, 104, stoomfluit, 'wals', M.accordeon, {
    'a': ('F | Dm | Gm | C | F | Bb | Gm/C | F', 'a4.2 f4.1 a4.1 c5.2 | d5.3 c5.1 a4.2 | bb4.2 g4.1 bb4.1 d5.2 | c5.4 g4.2 | a4.2 c5.1 a4.1 f5.2 | d5.3 c5.1 bb4.2 | g4.2 bb4.1 e4.2 g4.1 | f4.6'),
    'b': ('Bb | F | Gm | Dm | Bb | F | G7 | C', 'd5.3 f5.1 d5.2 | c5.4 a4.2 | bb4.2 d5.1 c5.1 bb4.2 | a4.4 f4.2 | d5.3 g5.1 f5.2 | f5.2 c5.2 a4.2 | b4.2 d5.2 g4.2 | c5.6'),
    'c': ('F | Gm | F | C | Dm | Bb | C | F', 'r.2 c5.4 | d5.6 | r.2 a4.4 | g4.6 | r.2 f4.2 a4.2 | bb4.4 d5.2 | c5.3 e4.3 | f4.6')},
    dubbel=(M.klokspel, 12, 0.13), slag=((0, 'f', .8), (2, 'f', .38), (4, 'f', .38)), deken_=0.06, rond=58)

# ================================================================== wat je waar hoort (naast plekken.py)
PLEKKEN = {'wagon': p("gras", "weide", ["vogel", "vogel", "bladvlaag", "vleugels"]),
           # de plekken na de storm: er is alleen hier een heg, een loc, een tent, en deze markt, haven en boomhut
           'heg': p("gras", "wind", ["vogel", "vogel", "bladvlaag", "vleugels"]), 'loc': p("hout", "trein", ["stoom", "krak"], luw=True), 'tent': p("gras", "kermis", ["vogel", "giechel", "bladvlaag"], luw=True),
           'markt_tafel': p("steen", "markt", ["vogel", "bladvlaag", "vleugels"]), 'haven_kade': p("hout", "zee", ["meeuw", "touw", "krak"]),
           'boomhut_lijn': p("hout", "bos", ["vogel", "tjilp", "krak", "blaadjes"])}
# De regen, en `station` zonder trein, staan in dal.py.
WEER = {'blad': {'sfeer': 'herfst', 'los': ['bladvlaag', 'vogel', 'blaadjes', 'windvlaag']}}
ZONDER_TREIN = {}
