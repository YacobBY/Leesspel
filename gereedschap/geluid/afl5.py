# SPDX-License-Identifier: GPL-3.0-or-later
"""Aflevering 5: wat pas met het pakket `afl5` meekomt (zie afl2.py, dat werkt net zo). In de drie noten van het koor zitten roepjes van echte kikkers (opname/); de rest is uitgerekend.

Alles van het koor staat in G: noot_l is de g, noot_m de b, noot_h de d. De muziek `koor` blijft op G en Em en speelt alleen g a b d e, dus elk van de 243 wijsjes past er op elk moment overheen.
"""
from functools import partial
from klank import *
import effecten as F, muziek as M, sfeer as S
from effecten import bel_, druppel_, hout_, tikje
from plekken import p

PAK_ = 'afl5'
klank, laag, stuk = partial(F.klank, pak=PAK_), partial(S.laag, pak=PAK_), partial(M.stuk, pak=PAK_)
G3, B3, D6 = 196.0, 246.94, 1174.66

def roep_(groep, soort, nr, hz_, buig=(0, 0), duur=1.2, rek=1):
    """Een echt roepje (dierentaal) op een andere toon; rek=2: eerst een octaaf lager."""
    import taal
    x, eigen = taal.roepjes(groep)[soort][nr]; x = signal.resample_poly(x, rek, 1) if rek > 1 else x; return taal.zing((x, eigen / rek), hz_, buig, duur) * 4
def ribbel(d, hz_, diep, r=None):
    """De ribbel van een kwaak: de sterkte klopt, steeds iets trager."""
    f = np.linspace(hz_ * 1.15, hz_ * 0.85, n_(d)); return 1 - diep * (0.5 + 0.5 * np.cos(2 * np.pi * np.cumsum(f) / HZ)) ** 1.5
def erop(x, y, s):
    """y even hard als x, maal s, eronder."""
    e = lambda q: np.sqrt(np.mean(q * q)) + 1e-9; uit = x.copy(); leg(uit, y * e(x) / e(y), 0, s); return uit

# ================================================================== het koor
@klank("noot_l", "dier", "Boem zingt zijn noot: een lage, ronde kwaak (g)")
def _(r):
    d = 0.46; x = stem(glij(d, (0, G3 * 0.86), (0.12, G3), (1, G3 * 0.995)), [(0, U_), (0.2, (430, 820, 2300)), (0.7, (400, 780, 2300)), (1, U_)], val=-6) * ribbel(d, 27, 0.55) * bol(d, 0.1, 0.35)
    return galm(erop(roep_('boem', 'l', 0, G3, (0, 0), d) * ribbel(d, 27, 0.5)[:n_(d)][:len(roep_('boem', 'l', 0, G3, (0, 0), d))], x, 0.75), 0.14, 0.5)
@klank("noot_m", "dier", "Hik zingt zijn noot: een korte kwaak die omhoog schiet en blijft hangen (b)")
def _(r):
    d = 0.36; x = stem(glij(d, (0, B3 * 0.62), (0.16, B3 * 1.02), (0.3, B3), (1, B3)), [(0, (380, 900, 2400)), (0.2, (500, 1150, 2600)), (1, (480, 1000, 2500))], val=-5) * ribbel(d, 36, 0.35) * bol(d, 0.06, 0.4)
    return galm(rij(0.42, (x, 0.02), (roep_('hik', 'l', 1, B3 * 4, (-3, 1), 0.3) * np.std(x) * 2.2, 0, 1.1)), 0.14, 0.5)
@klank("noot_h", "dier", "Piep zingt haar noot: een hoog, helder piepje (d)")
def _(r):
    d = 0.36; t = np.arange(n_(d)) / HZ; f = glij(d, (0, D6 * 0.9), (0.14, D6), (1, D6)) * (1 + 0.004 * np.sin(2 * np.pi * 7 * t))
    x = (toon(f, (1, 0.12, 0.05)) + 0.3 * toon(f / 2, (1, 0.25))) * bol(d, 0.12, 0.5); return galm(erop(x, roep_('piep', 'l', 1, D6, (1.0, -1.0), 0.3, 2), 0.22), 0.18, 0.6)
@klank("pff", "grap", "Piep laat lucht los en zakt een stap: pff, met een dun piepje dat omlaag gaat")
def _(r):
    d = 0.62; flap_ = 0.65 + 0.35 * np.sin(2 * np.pi * np.cumsum(np.linspace(34, 17, n_(d))) / HZ)
    return rij(0.7, (ruisglij(d, r, glij(d, (0, 2100), (0.3, 1700), (1, 650)), 0.55) * flap_ * bol(d, 0.06, 0.7), 0, 1.0), (toon(glij(d, (0, 1250), (0.2, 1150), (1, 430)), (1, 0.2, 0.06)) * flap_ * bol(d, 0.08, 0.7), 0, 0.28))
@klank("lelie_tik", "ding", "een lelie wipt om naar zijn volgende stand: een nat tikje op een blad")
def _(r): return rij(0.3, (toon(glij(0.09, 300, 190), (1, 0.4, 0.12)) * omhul(0.09, 0.002, 0.1), 0, 0.8), (ruis(0.05, r, 500, 2800, -2) * bol(0.05, 0.1, 0.7), 0, 0.5), (druppel_(560, 0.09, 1.7), 0.07, 0.55), (druppel_(840, 0.05, 1.5), 0.16, 0.18))

# ================================================================== de brief voor S
@klank("bus_boert", "grap", "de brievenbus schudt, boert en spuugt een natte brief uit; op 1,25 s ligt hij op de stoep")
def _(r):
    uit = np.zeros(n_(1.6)); blik = lambda h, d=0.12: staven(d, [(h, 1, d), (h * 2.31, 0.5, d * 0.5), (h * 3.6, 0.2, d * 0.3)])
    for i in range(6): leg(uit, blik(r.uniform(330, 420)) + rij(0.12, (tikje(r, 0.012, 400, 2500), 0, 0.5)), 0.07 * i, 0.22 + 0.05 * i)
    d = 0.62; t = np.arange(n_(d)) / HZ; b = stem(glij(d, (0, 95), (0.3, 142), (0.75, 120), (1, 82)), [(0, (380, 850, 2300)), (0.35, (680, 1150, 2400)), (1, (400, 820, 2300))], schor=0.5, r=r, val=-5) * (0.62 + 0.38 * np.sin(2 * np.pi * 27 * t)) * bol(d, 0.12, 0.35)
    leg(uit, b, 0.42, 1.0); leg(uit, filter_(b, 'band', [330, 520], 2), 0.43, 0.9)          # het buikje van blik zoemt mee
    leg(uit, blik(390, 0.2), 0.98, 0.45); leg(uit, ruisglij(0.24, r, glij(0.24, 1500, 700), 0.5) * bol(0.24, 0.3, 0.5), 0.98, 0.5)
    leg(uit, ruis(0.13, r, 250, 2400, -2) * omhul(0.13, 0.003, 0.14), 1.25, 1.1); leg(uit, toon(glij(0.1, 210, 110), (1, 0.3)) * omhul(0.1, 0.003), 1.25, 0.6); [leg(uit, druppel_(r.uniform(500, 900), 0.05), 1.3 + 0.05 * i, 0.3) for i in range(4)]
    return uit
@klank("gat_echo", "grap", "heel diep onder de grond zegt iemand een woord na; je verstaat het niet, en er tikt iets tegen een helm")
def _(r):
    uit = np.zeros(n_(1.7)); d = 0.34; w = stem(glij(d, (0, 235), (0.3, 275), (1, 190)), [(0, U_), (0.4, (430, 850, 2300)), (1, U_)], schor=0.2, r=r, val=-7) * bol(d, 0.2, 0.5); w = filter_(w, 'low', 1100, 1)
    for t, s, dof in ((0, 1, 1100), (0.36, 0.42, 800), (0.72, 0.17, 650)): leg(uit, filter_(w, 'low', dof, 1), t, s)
    for t, a, h in ((0.52, 1, 860), (0.64, 0.6, 845)): leg(uit, staven(0.14, [(h, 1, 0.12), (h * 2.31, 0.4, 0.05)]), t, a * 0.16)
    return galm(uit, 0.45, 1.1, 1700)

# ================================================================== de muts, de pot
@klank("wol_zoef", "grap", "Flap rent en de draad loopt uit: hij zoeft, en zoeft, en zoeft; op 2,6 s floept het laatste eind los")
def _(r):
    uit = np.zeros(n_(3.0))
    for i in range(3): d = 0.95; leg(uit, ruisglij(d, r, glij(d, (0, 520 + 90 * i), (0.55, 1500 + 200 * i), (1, 800 + 100 * i)), 0.5) * bol(d, 0.5, 0.5), 0.8 * i, 0.8 + 0.1 * i)
    t = 0.06
    while t < 2.5: h = 420 + 190 * t; leg(uit, toon(glij(0.03, h, h * 1.2), (1, 0.3)) * bol(0.03, 0.2, 0.6), t, 0.2 * r.uniform(0.6, 1)); t += 0.085 - 0.018 * t        # steek na steek
    leg(uit, F.LIJST['plop'][3](r), 2.6, 0.75); leg(uit, F.LIJST['plof'][3](r), 2.68, 0.3); return uit
@klank("pot_niest", "grap", "de theepot: ha... ha... en op 1,3 s tsjoe; het deksel rinkelt na en er valt iets zachts")
def _(r):
    uit = np.zeros(n_(2.5)); hol = lambda x: x + 0.7 * filter_(x, 'band', [360, 560], 2)
    for t, h, d, s in ((0, 250, 0.32, 0.5), (0.55, 300, 0.42, 0.7)): leg(uit, hol(stem(glij(d, h, h * 1.5), [(0, U_), (0.5, A), (1, A)], schor=0.6, r=r, val=-8) * bol(d, 0.4, 0.3)), t, s); leg(uit, ruisglij(d, r, glij(d, 700, 1500), 0.5) * bol(d, 0.5, 0.3), t, 0.25)
    leg(uit, ruis(0.34, r, 500, 3800, -2) * omhul(0.34, 0.006, 0.3), 1.3, 1.5); leg(uit, hol(stem(glij(0.3, 480, 230), [(0, I), (0.3, (400, 1200, 2500)), (1, U_)], schor=0.4, r=r) * omhul(0.3, 0.008, 0.36)), 1.31, 0.9); leg(uit, F.LIJST['poef'][3](r), 1.32, 0.6)
    for i in range(7): h = 1050 if i % 2 else 980; leg(uit, staven(0.12, [(h, 1, 0.11), (h * 1.72, 0.45, 0.07), (h * 2.6, 0.2, 0.04)], 0.001), 1.46 + 0.075 * i - 0.004 * i * i, 0.42 * 0.8 ** i)          # het deksel
    leg(uit, F.LIJST['plof'][3](r), 2.08, 0.55); return uit

# ================================================================== het regent
@klank("koord_klik", "ding", "Piep trekt aan het koord van de wereld: _1 is klik uit, _2 is klik aan", keer=2)
def _(r):
    aan = r.random() != toeval('koord_klik_0').random(); h = 560 if aan else 430
    tk = lambda h, s: staven(0.11, [(h, 1, 0.07), (h * 2.4, 0.6, 0.04), (h * 3.9, 0.25, 0.02)]) * s + rij(0.11, (tikje(r, 0.007, 900, 4500), 0, 1.1 * s))
    uit = rij(0.62, *[(staven(0.05, [(1900 + 90 * i, 1, 0.03)]), 0.028 * i, 0.07) for i in range(4)], (tk(h * 0.85, 0.5), 0.13), (tk(h, 1), 0.165), (toon(glij(0.08, h * 0.4, h * 0.3), (1, 0.4)) * omhul(0.08, 0.002), 0.165, 0.4))          # een kettinkje, en dan tik-tak
    return galm(rij(1.0, (uit, 0), (staven(0.7, [(784, 1, 0.6), (1175, 0.5, 0.45)], 0.05) if aan else np.zeros(9), 0.2, 0.1)), 0.12, 0.6)
@klank("eerste_drup", "natuur", "tik, een drup op het water; op 1,1 s nog een; vanaf 2 s alles tegelijk, en dan neemt de regen het over")
def _(r):
    d = 4.6; uit = np.zeros(n_(d)); een = lambda h: rij(0.6, (druppel_(h, 0.13, 1.8), 0), (druppel_(h * 1.5, 0.07, 1.4), 0.1, 0.3), (staven(0.5, [(h * 1.8, 1, 0.45)], 0.02), 0.08, 0.1))
    leg(uit, een(430), 0, 1.0); leg(uit, een(510), 1.1, 0.9); t = 1.85
    while t < 4.2: u = (t - 1.85) / 2.35; leg(uit, druppel_(r.uniform(380, 1150), r.uniform(0.04, 0.09), r.uniform(1.4, 1.9)), t, r.uniform(0.15, 0.7) * (1 - 0.75 * u)); t += r.exponential(0.11 * (1 - u) ** 2 + 0.016)
    leg(uit, ruis(2.6, r, 350, 4200, -4) * lijn(2.6, (0, 0), (0.45, 0.55), (0.65, 0.6), (1, 0)), 2.0, 0.5); return galm(uit, 0.25, 0.9, 2800)
@klank("raket_weg", "grap", "de raket op de plank sist, gaat, en wordt een streep licht tot bij de maan")
def _(r):
    uit = np.zeros(n_(4.3)); d = 0.95; leg(uit, ruisglij(d, r, glij(d, 900, 1700, 1300), 0.6) * lijn(d, (0, 0), (0.1, 0.5), (0.8, 0.8), (1, 0.3)) * (0.75 + 0.25 * np.sin(2 * np.pi * 21 * np.arange(n_(d)) / HZ)), 0, 0.7)
    leg(uit, F.LIJST['kurk'][3](r), 0.92, 0.9); d = 1.8; leg(uit, ruisglij(d, r, glij(d, (0, 420), (0.25, 900), (1, 2300)), 0.6) * lijn(d, (0, 0), (0.06, 1), (0.3, 0.6), (1, 0)), 0.97, 1.0)
    leg(uit, toon(glij(d, (0, 300), (0.4, 720), (1, 1250)), (1, 0.15)) * lijn(d, (0, 0), (0.1, 1), (0.4, 0.55), (1, 0)), 0.97, 0.16)
    for i in range(12): leg(uit, bel_((1175, 1319, 1568, 1760, 1976)[int(r.integers(5))], 0.4), 2.0 + 0.13 * i + r.uniform(0, 0.04), 0.13 * 0.86 ** i)
    leg(uit, bel_(1568, 1.0), 3.5, 0.11); return galm(uit, 0.3, 1.1, 3000)
@klank("sop_bruist", "grap", "de pan met sop schuimt over: het bruist, bobbelt en klotst op het pad")
def _(r):
    d = 2.5; uit = np.zeros(n_(2.9)); leg(uit, ruis(d, r, 900, 5200, -2) * lijn(d, (0, 0), (0.15, 0.7), (0.5, 1), (1, 0)) * (0.8 + 0.2 * np.interp(np.arange(n_(d)), np.linspace(0, n_(d), 60), r.uniform(-1, 1, 60))), 0, 0.4)
    for i in range(70): leg(uit, druppel_(r.uniform(320, 1500), r.uniform(0.03, 0.07), r.uniform(1.4, 2.2)), 2.4 * r.beta(1.6, 1.7), r.uniform(0.1, 0.6))
    leg(uit, F.LIJST['pot'][3](r), 0.95, 0.35); leg(uit, ruisglij(0.5, r, glij(0.5, 500, 1000, 420), 0.6) * bol(0.5, 0.3, 0.5), 1.15, 0.9)
    for i in range(6): leg(uit, F.LIJST['plop'][3](toeval('sop%d' % i)), 1.5 + 0.2 * i, 0.3 * 0.85 ** i)
    return uit

# ================================================================== het regent post
@klank("brief_land", "natuur", "een brief dwarrelt omlaag, klapt als een vogel zijn vleugels open en ligt", keer=2)
def _(r):
    uit = np.zeros(n_(1.35))
    for i in range(3): d = 0.24; leg(uit, ruisglij(d, r, glij(d, 700, r.uniform(1300, 1900), 650), 0.5) * bol(d, 0.5, 0.4), 0.21 * i + r.uniform(0, 0.03), 0.45 + 0.1 * i)
    for i in range(4): leg(uit, ruis(0.05, r, 350, 3000, -2) * bol(0.05, 0.35, 0.5), 0.66 + 0.07 * i, 0.8)
    leg(uit, ruis(0.1, r, 300, 2600, -2) * omhul(0.1, 0.003, 0.11), 0.97, 0.9); leg(uit, toon(glij(0.07, 230, 150)) * omhul(0.07, 0.003), 0.97, 0.3); return uit

# ================================================================== het begin in de bus, de wolk, de zee
def blik_(hz_, d=0.12): return staven(d, [(hz_, 1, d), (hz_ * 2.31, 0.5, d * 0.5), (hz_ * 3.6, 0.2, d * 0.3)])
@klank("klep_piept", "ding", "de gleuf van de brievenbus gaat een stukje open: blik piept, en op 0,55 s tikt het tegen de rand; er komt lucht binnen")
def _(r):
    uit = np.zeros(n_(1.3)); d = 0.5; h = glij(d, (0, 620), (0.35, 790), (0.7, 700), (1, 880)) * (1 + 0.02 * np.sin(2 * np.pi * 31 * np.arange(n_(d)) / HZ))
    leg(uit, filter_(toon(h, (1, 0.35, 0.3, 0.12)), 'low', 2400) * bol(d, 0.35, 0.3), 0, 0.42); leg(uit, ruisglij(d, r, glij(d, 700, 1500), 0.4) * bol(d, 0.4, 0.4), 0, 0.25)
    leg(uit, blik_(410, 0.18), 0.55, 0.8); leg(uit, blik_(395, 0.1), 0.67, 0.35); leg(uit, ruisglij(0.7, r, glij(0.7, 500, 1100, 600), 0.6) * bol(0.7, 0.35, 0.6), 0.45, 0.4); return galm(uit, 0.25, 0.5, 2200)
@klank("wolk_los", "natuur", "een wolk van duizend brieven komt los: hij zucht, alles ritselt, en hij stijgt; duurt 3 s")
def _(r):
    d = 3.0; uit = np.zeros(n_(3.3)); leg(uit, ruisglij(d, r, glij(d, (0, 260), (0.3, 520), (0.7, 900), (1, 1500)), 0.8) * lijn(d, (0, 0), (0.12, 0.5), (0.35, 1), (0.7, 0.6), (1, 0)), 0, 1.0)
    t = 0.2
    while t < 2.7: u = t / 2.7; leg(uit, ruis(0.05, r, 500 + 500 * u, 3000 + 1200 * u, -2) * bol(0.05, 0.3, 0.5), t, r.uniform(0.1, 0.5) * np.sin(np.pi * u) ** 0.7); t += r.exponential(0.028)
    for i, h in enumerate((392, 494, 587, 784, 988)): leg(uit, bel_(h, 1.1), 1.0 + 0.36 * i, 0.12)          # g b d g b: hoger en hoger
    leg(uit, toon(glij(0.5, 150, 95), (1, 0.3)) * bol(0.5, 0.15, 0.7), 0.05, 0.5); return galm(uit, 0.3, 1.0, 3000)
@klank("zee", "natuur", "de zee komt terug: een gerommel ver weg, en dan vier golven, elke dichterbij; de laatste, op 2,9 s, rolt tot aan je poten")
def _(r):
    d = 4.8; uit = np.zeros(n_(d)); leg(uit, ruisglij(d, r, glij(d, (0, 180), (0.6, 330), (1, 260)), 0.9) * lijn(d, (0, 0), (0.15, 0.6), (0.65, 1), (1, 0)), 0, 0.55)
    for i, (t, s) in enumerate(((0.4, 0.35), (1.2, 0.55), (2.05, 0.8), (2.9, 1.15))):
        g = 1.7 + 0.15 * i; leg(uit, ruisglij(g, r, glij(g, (0, 380), (0.35, 1000 + 150 * i), (0.5, 1300 + 200 * i), (1, 600)), 0.95) * lijn(g, (0, 0), (0.38, 1), (0.5, 0.7), (1, 0)), t, s)
        for _ in range(4 + 3 * i): leg(uit, druppel_(r.uniform(350, 1000), r.uniform(0.04, 0.08), 1.6), t + 0.6 + r.uniform(0, 0.7), 0.28 * s)
    return galm(uit, 0.16, 0.8, 3000)
@klank("koer", "dier", "de postduif: roekoe, roekoe, en ze is moe van het kijken")
def _(r):
    uit = np.zeros(n_(1.7))
    for t, d, h, h2, s in ((0, 0.2, 330, 390, 0.7), (0.24, 0.42, 400, 340, 1.0), (0.72, 0.13, 340, 360, 0.6), (0.92, 0.2, 330, 385, 0.7), (1.14, 0.44, 395, 325, 0.95)):
        leg(uit, stem(glij(d, h, h2), [(0, U_), (0.5, (360, 720, 2200)), (1, U_)], val=-12) * (0.7 + 0.3 * np.sin(2 * np.pi * 24 * np.arange(n_(d)) / HZ)) * bol(d, 0.25, 0.4), t, s)
    return galm(filter_(uit, 'low', 1500, 1), 0.15, 0.4)

# ================================================================== de lagen
@laag("kas", "een kas vol groen: het drupt op blad, er zoemt een bij, en ver weg klatert er iets", 8.2, 3.0)
def _(r, D):
    uit = 0.2 * ruis(D, r, 260, 1500, -4) * S.traag(r, D, 0.6, 1, 2); S.strooi(uit, r, 2.2, lambda: druppel_(r.uniform(420, 900), r.uniform(0.06, 0.1), 1.35), 0.04, 0.2)
    def zoem_():
        d = r.uniform(1.2, 2.6); h = r.uniform(180, 225); t = np.arange(n_(d)) / HZ; f = h * (1 + 0.02 * np.sin(2 * np.pi * 0.7 * t + r.uniform(0, 6))) * (1 + 0.012 * np.sin(2 * np.pi * 9 * t))
        return filter_(toon(f, [1 / k for k in range(1, 10)]), 'band', [250, 1100], 1) * bol(d, 0.45, 0.5)
    return S.strooi(uit, r, 0.3, zoem_, 0.03, 0.12)
@laag("papier_wind", "een plein vol brieven: een zuchtje wind, en overal ritselt er een", 8.2, 1.0)
def _(r, D):
    vlaag = S.traag(r, D, 0.0, 1, 1.7) ** 2; uit = 0.5 * ruisglij(D, r, np.exp(S.traag(r, D, np.log(320), np.log(600), 2.2)), 0.6) * S.traag(r, D, 0.4, 1, 2); t = 0.0
    while t < D - 0.2: d = r.uniform(0.03, 0.1); leg(uit, ruis(d, r, r.uniform(500, 1200), r.uniform(1900, 3400), -2) * bol(d, 0.35, 0.5), t, (0.08 + 0.5 * vlaag[n_(t)]) * r.uniform(0.2, 1)); t += r.exponential(0.05)
    return filter_(uit, "low", 3300, 6)          # doffer = kleiner, en een plein vol papier hoeft niet te sissen
@laag("dakregen", "regen op een dak van blik of glas: duizend kleine tikken, en jij zit droog", 8.2, 1.0)
def _(r, D):
    uit = 0.22 * ruis(D, r, 300, 2000, -4) * S.traag(r, D, 0.8, 1); tk = lambda: staven(0.05, [(h_, 1, 0.03), (h_ * 2.3, 0.3, 0.015)]) if (h_ := r.uniform(520, 1500)) else 0
    return filter_(S.strooi(S.strooi(uit, r, 60, tk, 0.01, 0.06), r, 40, lambda: tikje(r, 0.006, 700, 2800), 0.05, 0.22), "low", 3300, 6)

# ================================================================== de muziek: na het laatste woord van het rijm, onder het wijsje van het kind
M.BEGELEIDING['drup'] = [(0, 'bas', 4.5, .8), (1, 1, 1, .4), (2, 2, 1, .5), (4, 0, 1, .4), (5, 2, 1, .32)]
def drup(h, d, v, r): return rij(0.7, (M.pizz(h, d, v, r), 0), (staven(0.7, [(h, 1, 0.6), (h * 4, 0.1, 0.12)], 0.004), 0, 0.35 * v))
stuk('koor', 'onder het wijsje van het kind, na het rijm: getokkelde druppels en een zachte lage toon', 6, 112, drup, 'drup', M.pizz, {
    'a': ('G | G | Em | Em | G | Em | G | G', 'r.3 d5.1 r.2 | b4.1 r.2 g4.1 r.2 | r.3 e5.1 r.2 | b4.1 r.2 g4.1 r.2 | r.3 d5.1 e5.1 r.1 | g5.1 r.2 e5.1 r.2 | d5.1 r.1 b4.1 a4.1 r.2 | g4.1 r.5'),
    'b': ('Em | Em | G | G | Em | Em | G | G', 'r.3 g5.1 r.2 | e5.1 r.2 b4.1 r.2 | r.3 d5.1 r.2 | b4.1 r.2 d5.1 r.2 | r.3 e5.1 g5.1 r.1 | b5.1 r.2 g5.1 r.2 | a5.1 r.1 g5.1 d5.1 r.2 | b4.1 r.5')},
    deken_=0.20, rond=55)

# ================================================================== wat je waar hoort
# `als` = zolang dit waar is klinkt de plek zo, wat voor weer het ook is, en ook als hij luw is (geluid.gd, _bij_weer): in de bus en in de kas hoor je de regen op het dak.
NAT_ = ['en', 'rijm_goed', ['niet', 'dag_klaar']]
PLEKKEN = {'wagon': p("gras", "weide", ["vogel", "vogel", "blaadjes", "vleugels"]),
    'busbuik': p('blad', 'binnen', ['papier', 'krak', 'papier'], luw=True, eigen='brief_land', als=[NAT_, {'sfeer': 'dakregen', 'los': ['druppel', 'papier']}]),
    'markt_papier': p('steen', 'papier_wind', ['brief_land', 'papier', 'vogel', 'koer'], als=[['of', 'dag_klaar'], {'sfeer': 'markt', 'los': ['vogel', 'druppel', 'vogel', 'koer']}]),
    'putbodem': p('water', 'grot', ['druppel', 'druppel', 'plonsje'], luw=True),
    'kas_oerwoud': p('steen', 'kas', ['druppel', 'bij', 'druppel', 'vogel'], luw=True, als=[NAT_, {'sfeer': 'dakregen', 'los': ['druppel', 'druppel', 'plonsje']}]),
    'haven_leeg': p('zand', 'wind', ['meeuw', 'meeuw', 'touw'], als=[['of', 'kade_klaar', 'dag_klaar'], {'sfeer': 'zee', 'los': ['meeuw', 'golf', 'plonsje']}]),
    'wolk': p('sneeuw', 'wind', ['papier', 'vogel', 'papier'], als=[['en', 'wolk_klaar', ['niet', 'dag_klaar']], {'sfeer': 'regen', 'los': ['druppel', 'papier']}]),
    'moeras': p("water", "moeras", ["plonsje", "bubbel", "druppel"])}          # zonder `kikkerpraat`: het koor is zoek, en is het er weer, dan zingt het zelf
# Het weer `post`: de plek houdt haar eigen laag, maar er landen brieven. (De regen zit bij aflevering 2 en komt mee met het pakket van het dal.)
WEER = {'post': {'los': ['brief_land', 'papier', 'vogel']}}
ZONDER_TREIN = {}
