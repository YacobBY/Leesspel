# SPDX-License-Identifier: GPL-3.0-or-later
"""De sfeerlagen: het geluid van een plek, zacht en zonder dingen die opvallen (die zouden elke ronde terugkomen).
Losse vogels, druppels en meeuwen strooit het spel er zelf overheen, telkens anders (STROOI in spel/kern/geluid.gd).

Een laag duurt RONDE + LAP seconden. De eerste en laatste LAP seconden zwellen aan en af; het spel begint elke RONDE
seconden opnieuw, zodat eind en begin over elkaar liggen. Het geruis is op beide plekken anders, dus samen blijft het even
hard, ook als de volgende ronde een paar beelden te laat begint: een naad is er dan niet.
"""
from klank import *
import effecten as F

RONDE, LAP = 9.0, 1.5
DUUR = RONDE + LAP
LIJST = {}

def laag(naam, uitleg, luidheid=-24.0):
    def zet(f): LIJST[naam] = (uitleg, luidheid, f); return f
    return zet

def maak(naam):
    _, doel, f = LIJST[naam]
    x = f(toeval('sfeer_' + naam))[:n_(DUUR)]
    x = filter_(filter_(x, 'high', 90), 'low', 9000)
    x = begrens(x / (np.sqrt(np.mean(x * x)) + 1e-9) * 0.1, 0.45)
    x *= 10 ** ((doel - luid(x)) / 20)
    n = n_(LAP); boog = np.sin(np.linspace(0, np.pi / 2, n)); x[:n] *= boog; x[-n:] *= boog[::-1]
    return x

def traag(r, laag_, hoog_, per=1.2):
    """Een kromme die rustig heen en weer zwerft; ongeveer een nieuwe waarde per `per` seconden."""
    k = int(DUUR / per) + 3
    from scipy.interpolate import PchipInterpolator
    return PchipInterpolator(np.linspace(0, 1, k), r.uniform(laag_, hoog_, k))(np.linspace(0, 1, n_(DUUR)))

def strooi(uit, r, per_s, maakt, laag_=0.2, hoog_=1.0):
    t = r.exponential(1 / per_s)
    while t < DUUR: leg(uit, maakt(), t, r.uniform(laag_, hoog_)); t += r.exponential(1 / per_s)
    return uit

def geroezemoes(r, stemmen=14):
    """Stemmen in de verte: niemand zegt een woord."""
    uit = np.zeros(n_(DUUR)); mond = [A, E_, O, U_, (450, 1700, 2500), (620, 1100, 2500)]
    for _ in range(stemmen):
        h = r.uniform(140, 330); t = r.uniform(0, 1.5); s = r.uniform(0.4, 1)
        while t < DUUR:
            for _ in range(int(r.integers(2, 6))):
                d = r.uniform(0.12, 0.26); a, b = r.integers(0, 6, 2)
                leg(uit, stem(glij(d, h * r.uniform(0.9, 1.2), h * r.uniform(0.85, 1.1)), [(0, mond[a]), (1, mond[b])], val=-9) * bol(d, 0.3, 0.4), t, s); t += d * 0.95
            t += r.uniform(0.4, 2.2)
    return filter_(galm(uit, 0.8, 1.0, 2000, 0), 'low', 1300, 1)

@laag("bos", "wind door de bladeren")
def _(r): return ruis(DUUR, r, 500, 3800, -3) * traag(r, 0.45, 1) + 0.5 * ruis(DUUR, r, 1800, 6000, -2) * traag(r, 0.1, 1, 0.8) ** 2 + 0.35 * ruis(DUUR, r, 110, 500, -3)
@laag("water", "een vijver die kabbelt")
def _(r):
    uit = 0.55 * ruis(DUUR, r, 200, 1300, -4) * traag(r, 0.5, 1, 0.9)
    strooi(uit, r, 9, lambda: F.druppel_(r.uniform(320, 900), r.uniform(0.05, 0.11), 1.5), 0.03, 0.2)
    return strooi(uit, r, 2.2, lambda: ruisglij(0.45, r, glij(0.45, 500, 1100, 650), 0.5) * bol(0.45, 0.4, 0.5), 0.1, 0.5)
@laag("zee", "golven op het strand")
def _(r):
    uit = 0.5 * ruis(DUUR, r, 120, 700, -3)
    for t0, s in ((-2.2, .9), (1.4, 1), (5.2, .8), (8.2, 1)):
        d = 5.0; leg(uit, ruisglij(d, r, glij(d, (0, 420), (0.42, 1700), (0.55, 2400), (1, 1100)), 1.0) * lijn(d, (0, 0), (0.25, 0.25), (0.45, 1), (0.6, 0.7), (1, 0)) ** 1.3, t0, 1.5 * s)
    return uit
@laag("wind", "wind op een open plek")
def _(r): return ruisglij(DUUR, r, np.exp(traag(r, np.log(260), np.log(620))), 0.45) * traag(r, 0.4, 1) + 0.45 * ruisglij(DUUR, r, np.exp(traag(r, np.log(700), np.log(1500), 0.9)), 0.4) * traag(r, 0.1, 1, 0.9)
@laag("weide", "zoemende bloemen en een briesje")
def _(r):
    uit = 0.6 * ruis(DUUR, r, 300, 2600, -4) * traag(r, 0.5, 1); t = np.arange(n_(DUUR)) / HZ
    for h in (196, 233, 221): uit += 0.09 * filter_(toon(h * traag(r, 0.95, 1.06, 0.7), [1 / k for k in range(1, 12)]), 'band', [240, 1800], 1) * traag(r, 0, 1, 0.8) ** 2
    return uit + 0.015 * np.sin(2 * np.pi * 4300 * t) * (np.sin(2 * np.pi * 17 * t) > 0.2) * traag(r, 0, 1, 2)
@laag("binnen", "een haardvuur")
def _(r):
    uit = 0.9 * ruis(DUUR, r, 90, 480, -4) * traag(r, 0.6, 1, 0.35)
    strooi(uit, r, 11, lambda: tikje(r), 0.02, 0.3)
    return strooi(uit, r, 1.1, lambda: F.LIJST["knisper"][3](r), 0.15, 0.6)
def tikje(r): return F.tikje(r, r.uniform(0.003, 0.012), 700, 5500)
@laag("markt", "stemmen en gerommel op het plein")
def _(r):
    x = geroezemoes(r); uit = x / np.std(x) * 0.12 + 0.25 * ruis(DUUR, r, 150, 900, -4)
    ver = np.zeros(n_(DUUR)); strooi(ver, r, 1.6, lambda: F.hout_(r.uniform(300, 900), 0.09, r), 0.05, 0.3); strooi(ver, r, 0.5, lambda: staven(0.15, [(r.uniform(1500, 2600), 1, 0.1)]), 0.03, 0.12)
    return uit + galm(ver, 0.6, 0.9, 2500, 0)
@laag("grot", "een holle ruimte met druppels")
def _(r):
    uit = np.zeros(n_(DUUR)); strooi(uit, r, 5, lambda: F.druppel_(r.uniform(700, 1700), 0.07, 1.5), 0.05, 0.3)
    return 0.3 * galm(uit, 2.5, 2.4, 2200, 0) + 0.32 * ruisglij(DUUR, r, np.exp(traag(r, np.log(150), np.log(260))), 0.5)
@laag("nacht", "krekels", -26.0)
def _(r):
    t = np.arange(n_(DUUR)) / HZ; uit = 0.5 * ruis(DUUR, r, 150, 1200, -4) * traag(r, 0.6, 1)
    for h, tempo, s in ((3650, 2.1, 0.10), (4120, 1.7, 0.07), (3300, 2.6, 0.05)):
        a = np.clip(np.sin(2 * np.pi * 27 * t), 0, 1) * (np.mod(t * tempo + r.random(), 1) < 0.42)
        uit += s * np.sin(2 * np.pi * h * t) * uniform_filter1d(a, 90) * traag(r, 0.3, 1, 2)
    return uit
@laag("kermis", "de kermis in de verte: stemmen, een rad, een lach")
def _(r):
    x = geroezemoes(r, 10); uit = x / np.std(x) * 0.11 + 0.2 * ruis(DUUR, r, 150, 1000, -4); ver = np.zeros(n_(DUUR)); t = 0.0
    while t < DUUR: leg(ver, F.hout_(1050, 0.05, r), t, 0.16 * (0.5 + 0.5 * np.sin(t * 1.1))); t += 0.12 + 0.03 * np.sin(t * 0.9)
    strooi(ver, r, 0.4, lambda: F.LIJST["giechel"][3](r), 0.05, 0.16); strooi(ver, r, 0.35, lambda: F.bel_(1568, 0.5), 0.02, 0.06)
    return uit + filter_(galm(ver, 0.9, 1.1, 2200, 0), 'low', 2600, 1)
@laag("regen", "regen op de bladeren")
def _(r):
    uit = 0.6 * ruis(DUUR, r, 700, 6500, -3) * traag(r, 0.75, 1)
    strooi(uit, r, 45, lambda: F.tikje(r, 0.008, 900, 6000), 0.05, 0.35); return strooi(uit, r, 7, lambda: F.druppel_(r.uniform(900, 2000), 0.04), 0.03, 0.22)
@laag("molen", "in de molen: hout, wind en een as die draait")
def _(r):
    uit = 0.5 * ruis(DUUR, r, 100, 500, -4) * traag(r, 0.6, 1); t = 0.3; k = 0
    while t < DUUR:
        leg(uit, staven(0.25, [(118 + 9 * (k % 2), 1, 0.2), (262, 0.6, 0.12), (540, 0.3, 0.06)]), t, r.uniform(0.12, 0.2)); leg(uit, ruisglij(0.9, r, glij(0.9, 240, 520, 260), 0.5) * bol(0.9, 0.5, 0.5), t, 0.5); t += 0.92 + r.uniform(-0.03, 0.03); k += 1
    return uit
@laag("trein", "een stationnetje: stoom en stemmen")
def _(r):
    x = geroezemoes(r, 6); uit = x / np.std(x) * 0.07 + 0.3 * ruis(DUUR, r, 1500, 6000, -3) * traag(r, 0.05, 1, 1.4) ** 2 + 0.35 * ruis(DUUR, r, 100, 600, -4); t = 0.2
    while t < DUUR: leg(uit, ruis(0.3, r, 200, 1500, -3) * bol(0.3, 0.3, 0.6), t, 0.35); t += 0.78
    return uit
