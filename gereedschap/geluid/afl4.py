# SPDX-License-Identifier: GPL-3.0-or-later
"""Aflevering 4: wat pas met het pakket `afl4` meekomt. Zie afl2.py voor hoe een pakket werkt. De stemmen (Tuur, de draak, het kleintje) staan in FIGUUR in taal.py met pak='afl4'."""
from functools import partial
from klank import *
import effecten as F, muziek as M
from effecten import bel_, druppel_, hout_, tikje

PAK_ = 'afl4'
klank, stuk = partial(F.klank, pak=PAK_), partial(M.stuk, pak=PAK_)

def sneeuw_(r, d, sterk=1.0):
    """Iets schuift door poedersneeuw: dof geruis met korrels."""
    uit = ruisglij(d, r, glij(d, 700, 1500, 800), 0.6) * bol(d, 0.3, 0.55)
    for _ in range(int(d * 90)): leg(uit, tikje(r, r.uniform(0.004, 0.012), 700, 3800), r.uniform(0, d * 0.85), r.uniform(0.1, 0.5))
    return uit * sterk
def koper_(d, hz, na=1.0): return staven(d, [(hz, 1, d * na), (hz * 1.52, 0.55, d * 0.8 * na), (hz * 2.71, 0.4, d * 0.5 * na), (hz * 4.13, 0.18, d * 0.25 * na)])

# ================================================================== de slapers
@klank("neurie", "ver", "een slaper neuriet voor een hindernis: drie lage tonen; na 2,4 s weer, zolang hij wacht", keer=2)
def _(r):
    uit = np.zeros(n_(2.1)); h = r.uniform(255, 275)
    for (t, d, st), a in zip(((0, 0.42, 0), (0.5, 0.42, 4), (1.0, 0.85, -3)), (0.8, 1, 0.9)):
        f = glij(d, (0, h * 2 ** ((st - 0.7) / 12)), (0.2, h * 2 ** (st / 12)), (0.75, h * 2 ** (st / 12)), (1, h * 2 ** ((st - 0.8) / 12)))
        leg(uit, stem(f, [(0, (300, 900, 2200)), (0.5, (340, 1000, 2200)), (1, (290, 850, 2200))], tril=0.008, hz=4.6, schor=0.12, r=r, val=-10) * bol(d, 0.22, 0.4), t, a)
    return galm(uit, 0.18, 0.6)
@klank("sloef", "stap", "twee sloffen schuiven door de sneeuw", keer=2)
def _(r): return rij(0.95, (sneeuw_(r, 0.32), 0, 0.9), (ruis(0.09, r, 200, 1300, -2) * omhul(0.09, 0.008), 0.25, 0.5), (sneeuw_(r, 0.36), 0.46, 1), (ruis(0.09, r, 200, 1300, -2) * omhul(0.09, 0.008), 0.75, 0.5))
@klank("graaf_weg", "dier", "het kleintje zakt in de grond: graven, steeds dieper, en dan is hij weg")
def _(r):
    uit = np.zeros(n_(2.0)); t = 0.0
    for i in range(11):                  # twee poten om de beurt, en elke hap klinkt dieper
        u = i / 10; d = 0.11; x = ruisglij(d, r, glij(d, 1500 - 750 * u, 800 - 380 * u), 0.7) * bol(d, 0.2, 0.6) + 0.6 * ruis(d, r, 130, 900, -2) * omhul(d, 0.006); leg(uit, x, t, (1 - 0.55 * u) * (1 if i % 2 else 0.8)); [leg(uit, tikje(r, r.uniform(0.006, 0.014), 400, 3200 - 1500 * u), t + r.uniform(0.03, 0.13), r.uniform(0.3, 0.9) * (1 - 0.5 * u)) for _ in range(5)]; t += 0.115 + 0.035 * u
    leg(uit, F.LIJST["plof"][3](r), t + 0.02, 0.55); leg(uit, toon(glij(0.1, 420, 250), (1, 0.15)) * omhul(0.1, 0.004, 0.14), t + 0.05, 0.4)
    for _ in range(12): leg(uit, tikje(r, 0.01, 400, 2800), t + 0.08 + 0.35 * r.beta(1.2, 2.5), r.uniform(0.08, 0.3))
    return uit
@klank("berg_snurk", "ver", "heel in de verte snurkt de berg terug")
def _(r):
    x = signal.resample_poly(F.LIJST["snurk"][3](r), 17, 10); x = filter_(x, 'low', 1100, 1)          # dezelfde snurk, van iets heel groots
    return galm(rij(3.6, (x, 0), (filter_(x, 'low', 600, 1), 0.42, 0.4)), 0.4, 1.4)

# ================================================================== de kijker
@klank("wiel_val", "ding", "het tandwiel valt uit de armen van Brom: kloink, en het wiebelt uit")
def _(r):
    uit = rij(1.35, (koper_(0.8, 392), 0), (tikje(r, 0.015, 400, 3500), 0, 0.8), (hout_(200, 0.2, r), 0, 0.7)); t, w = 0.24, 0.17
    for i in range(7): leg(uit, koper_(0.22, 392 * (1.02 if i % 2 else 1.07), 0.7), t, 0.42 * 0.8 ** i); leg(uit, hout_(230, 0.08, r), t, 0.3 * 0.8 ** i); t += w; w *= 0.82
    return uit
@klank("kijker_draai", "ding", "de grote kijker draait: hij kraakt, de tandjes tikken, en op 2,15 s klikt hij vast")
def _(r):
    d = 2.0; uit = np.zeros(n_(2.6)); f = glij(d, (0, 210), (0.3, 300), (0.6, 270), (1, 390)) * (1 + 0.015 * np.sin(2 * np.pi * 17 * np.arange(n_(d)) / HZ))
    leg(uit, filter_(toon(f, (1, 0.6, 0.5, 0.3, 0.2)), 'low', 1800, 1) * (0.55 + 0.45 * np.sin(2 * np.pi * 13 * np.arange(n_(d)) / HZ)) * bol(d, 0.2, 0.25), 0, 0.28); t, w = 0.05, 0.2
    while t < 1.95: leg(uit, koper_(0.07, r.uniform(700, 760), 0.8), t, 0.38); leg(uit, tikje(r, 0.006, 700, 3500), t, 0.35); t += w; w = max(0.085, w * 0.92)
    leg(uit, ruis(d, r, 120, 700, -3) * bol(d, 0.3, 0.3), 0, 0.3); leg(uit, koper_(0.35, 523), 2.15, 0.8); leg(uit, hout_(260, 0.12, r), 2.15, 0.8); leg(uit, tikje(r, 0.012, 400, 4000), 2.15, 0.7)
    return galm(uit, 0.14, 0.6)
@klank("ster_schuif", "natuur", "de sterren schuifelen op hun plek: belletjes die verschuiven, en stil staan")
def _(r):
    uit = np.zeros(n_(2.4)); trap = (698, 784, 880, 1047, 1175, 1397)
    for i in range(13):
        t = 1.5 * (i / 12) ** 1.15; h = trap[int(r.integers(6))]; d = 0.5; van = 2 ** (r.choice([-2, 2]) / 12); leg(uit, toon(h * glij(d, (0, van), (0.3, 1), (1, 1)), (1, 0.05, 0.10)) * omhul(d, 0.012, 0.6), t, 0.3 + 0.35 * r.random())
        leg(uit, ruisglij(0.08, r, glij(0.08, 1500, 2300), 0.4) * bol(0.08, 0.4, 0.5), t, 0.10)
    for h in (698, 1047, 1397): leg(uit, bel_(h, 0.8), 1.72, 0.32)
    return galm(uit, 0.32, 1.1)

# ================================================================== het slot: vier regels, drie klopjes, en de zon stapt binnen
def _gloed(i, h):
    @klank("gloed_%d" % i, "natuur", "regel %d van het zonrijm is gelezen: een warme toon%s" % (i, ", weer een trede hoger" if i > 1 else ""))
    def _(r):
        d = 1.7; e = bol(d, 0.22, 0.6); x = sum(toon(np.full(n_(d), h * s), (1, 0.4, 0.18, 0.06)) for s in (0.998, 1.0025)) * 0.5 + 0.35 * toon(np.full(n_(d), h * 1.5), (1, 0.2)) * bol(d, 0.4, 0.5) + 0.3 * toon(np.full(n_(d), h / 2), (0.6, 1, 0.4))
        return galm(x * e + 0.10 * ruisglij(d, r, glij(d, h * 2, h * 3), 0.5) * e, 0.22, 1.0)
for i_, h_ in enumerate((262, 294, 349, 392), 1): _gloed(i_, h_)                      # c d f g; zon_binnen lost het op in f
@klank("klop_lucht", "ding", "er klopt iemand op de lucht: drie doffe kloppen op iets groots en hols")
def _(r):
    def k(s): return s * (staven(0.8, [(92, 0.9, 0.8), (184, 1, 0.55), (291, 0.9, 0.42), (437, 0.85, 0.3), (660, 0.5, 0.18)], 0.003) + rij(0.8, (ruis(0.06, r, 200, 1300, -2) * omhul(0.06, 0.003), 0, 0.7)))
    return galm(rij(2.2, (k(0.85), 0), (k(0.95), 0.55), (k(1), 1.1)), 0.42, 1.5, 1600)
@klank("zon_binnen", "natuur", "de zon stapt binnen: een akkoord gaat open van laag naar hoog, en dan de eerste vogels")
def _(r):
    uit = np.zeros(n_(4.6))
    for i, h in enumerate((175, 262, 349, 440, 523, 698, 880)):
        t = 0.2 * i; d = 3.9 - t; e = lijn(d, (0, 0), (0.22, 0.75), (0.5, 1), (1, 0)) ** 1.3; leg(uit, sum(toon(np.full(n_(d), h * s), (1, 0.42, 0.22, 0.09, 0.04)) for s in (0.9975, 1.0025)) * 0.5 * e, t, 0.62 * (440 / max(h, 260)) ** 0.35); leg(uit, bel_(h * 2 if h < 500 else h, 0.9), t + 0.35, 0.10)
    d = 3.2; leg(uit, ruisglij(d, r, glij(d, 400, 1500, 900), 0.7) * bol(d, 0.5, 0.45), 0.2, 0.16)
    for t, n in ((2.15, 'tjilp'), (2.9, 'vogel'), (3.65, 'tjilp')): leg(uit, F.LIJST[n][3](r), t, 0.17)
    return galm(uit, 0.25, 1.2)

# ================================================================== de draak
@klank("blaas_bloem", "grap", "de draak blaast: een zucht warme lucht, en er gaat een bloem van licht open")
def _(r):
    d = 0.8; uit = rij(1.6, (ruisglij(d, r, glij(d, (0, 500), (0.4, 1250), (1, 700)), 0.55) * bol(d, 0.35, 0.4), 0, 0.8), (toon(glij(0.12, 330, 560), (1, 0.2)) * omhul(0.12, 0.01, 0.16), 0.62, 0.45))
    for i, h in enumerate((523, 659, 784, 1047)): leg(uit, bel_(h, 0.6), 0.68 + 0.06 * i, 0.32)
    return galm(uit, 0.22, 0.8)

# ================================================================== de muziek: het slaaplied van de lange nacht
def speeldoos(h, d, v, r):
    """Een stalen tandje dat van een pin springt; het kastje van hout bromt een tikje mee."""
    return (staven(1.9, [(h, 1, 1.7), (h * 2.003, 0.16, 0.9), (h * 6.27, 0.045, 0.12)], 0.002) + rij(1.9, (hout_(330, 0.05, r), 0, 0.05))) * v
def kam(h, d, v, r): return staven(1.6, [(h, 1, 1.4), (h * 2.003, 0.2, 0.7), (h * 6.27, 0.03, 0.1)], 0.003) * v * 0.8
M.BEGELEIDING['wieg'] = [(0, 'bas', 5, .8), (0, 0, 3, .4), (2, 1, 2, .34), (4, 2, 2, .3)]
stuk('slaaplied', 'de nacht van drie dagen: een trage speeldoos in drie tellen, met een lage brom eronder', 6, 84, speeldoos, 'wieg', kam, {
    'a': ('F | Dm | Bb | C | F | Am | Gm/C | F', 'a5.3 f5.1 c5.2 | d5.4 a5.2 | bb5.3 a5.1 f5.2 | g5.6 | a5.3 f5.1 c5.2 | e5.4 c5.2 | d5.2 f5.2 e5.2 | f5.6'),
    'b': ('Bb | F | Gm | Dm | Bb | F | Gm | C', 'f5.2 d5.2 bb5.2 | a5.4 c5.2 | d5.2 bb4.2 g5.2 | f5.6 | d5.3 e5.1 f5.2 | a5.2 g5.2 c5.2 | bb5.4 g5.2 | g5.6'),
    'c': ('Dm | Bb | F | C | Dm | Bb | C | F', 'r.2 a5.4 | r.2 f5.4 | c5.6 | r.2 e5.4 | r.2 d5.4 | f5.4 bb5.2 | g5.6 | f5.6')},
    deken_=0.6, rond=52)

# ================================================================== wat je waar hoort
PLEKKEN = {}
# `nacht` is hier een soort weer: buiten geen dagvogels en geen krekels, alleen sneeuw die alles dempt. Af en toe een uil, en ergens snurkt er een.
WEER = {'nacht': {'sfeer': 'sneeuw', 'los': ['uil', 'snurk', 'uil', 'krak']}}
ZONDER_TREIN = {}
