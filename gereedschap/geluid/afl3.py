# SPDX-License-Identifier: GPL-3.0-or-later
"""Aflevering 3: wat pas met het pakket `afl3` meekomt (zie afl2.py, dat werkt net zo). De brul en de kudde zijn gemaakt van de roepjes van Krul en Wolle (opname/); de rest is uitgerekend."""
from functools import partial
from scipy.ndimage import map_coordinates
from klank import *
import effecten as F, muziek as M, sfeer as S
from effecten import bel_, druppel_, hout_, tikje
from plekken import p

PAK_ = 'afl3'
klank, laag, stuk = partial(F.klank, pak=PAK_), partial(S.laag, pak=PAK_), partial(M.stuk, pak=PAK_)

def korrel_(r, d, dicht, laag_=700, hoog_=3400):
    """Sneeuw onder iets zwaars: heel veel kleine kraakjes. dicht: hoeveel per seconde (een kromme over d, of een getal)."""
    uit = np.zeros(n_(d)); dicht = np.broadcast_to(dicht, n_(d)); t = 0.0
    while t < d - 0.02: leg(uit, tikje(r, r.uniform(0.003, 0.011), laag_, hoog_), t, r.uniform(0.1, 1) ** 1.5); t += r.exponential(1 / max(4, dicht[n_(t) - 1]))
    return uit
def roep_(groep, soort, nr, hz_, buig=(0, 0), duur=1.2):
    """Een echt roepje (dierentaal), op een andere toon."""
    import taal
    return taal.zing(taal.roepjes(groep)[soort][nr], hz_, buig, duur) * 4
def sneeuwplof(r, zwaar=1.0): return rij(0.4, (F.LIJST['plof'][3](r), 0, 0.7 * zwaar), (ruis(0.3, r, 250, 2600, -3) * omhul(0.3, 0.006, 0.34), 0, 1.0), (korrel_(r, 0.22, 90), 0.05, 0.5))

# ================================================================== de slee
def ijzers(r, d, laag_, hoog_, korrels, zing_):
    """Twee ijzers over sneeuw: geruis dat nooit stilstaat, kraakjes, en een zweem van een toon."""
    knoop = lambda a, b: np.interp(np.linspace(0, 1, n_(d)), np.linspace(0, 1, 7), r.uniform(a, b, 7))
    x = ruisglij(d, r, np.exp(knoop(np.log(laag_), np.log(hoog_))), 0.7) * knoop(0.75, 1) + 0.25 * ruis(d, r, 120, 500, -2) + korrels[1] * korrel_(r, d, korrels[0], 900, korrels[2])
    return x + zing_[1] * ruisglij(d, r, zing_[0] * knoop(0.97, 1.03), 0.05)
def ronde_(x, lap=0.35):
    """Begin en eind vloeien in elkaar als het spel er elke 0,8 s een start."""
    n = n_(lap); x[:n] *= np.sin(np.linspace(0, np.pi / 2, n)); x[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)); return x
@klank("slee_glij", "ver", "de slee glijdt over de sneeuw; start er elke 0,8 s een zolang hij glijdt", keer=2)
def _(r): return ronde_(ijzers(r, 1.15, 600, 1050, (70, 0.5, 2800), (820, 0.12)))
@klank("slee_rijp", "ver", "de slee glijdt over de rijp: droger en hoger; elke 0,8 s", keer=2)
def _(r): return ronde_(ijzers(r, 1.15, 1300, 2100, (130, 0.8, 4200), (1500, 0.2)))
@klank("slee_hang", "grap", "de slee hangt op het randje en wiebelt: kriek, krak, kriek")
def _(r):
    uit = np.zeros(n_(1.5))
    for t0, a, b, s in ((0, 300, 400, 0.9), (0.42, 390, 290, 0.8), (0.84, 310, 440, 1)):
        d, t, i = 0.3, 0.0, 0
        while t < d: leg(uit, hout_(np.interp(t, [0, d], [a, b]), 0.045, r), t0 + t, s * np.sin(np.pi * (t / d * 0.9 + 0.05)) * r.uniform(0.7, 1)); i += 1; t += np.interp(t, [0, d / 2, d], [0.03, 0.016, 0.034]) * r.uniform(0.85, 1.15)
    return uit
@klank("slee_hop", "grap", "hup, de slee springt van de bobbel en ploft zacht neer")
def _(r): return rij(0.95, (toon(glij(0.3, (0, 230), (0.55, 520), (1, 470)), (1, 0.4, 0.12)) * bol(0.3, 0.15, 0.5), 0, 0.5), (ruisglij(0.3, r, glij(0.3, 700, 1700), 0.6) * bol(0.3, 0.3, 0.5), 0, 0.5), (sneeuwplof(r), 0.4, 1.0), (hout_(300, 0.1, r), 0.41, 0.25))
@klank("slee_rem", "ding", "de slee schraapt en staat stil")
def _(r):
    d = 1.0; zakt = lijn(d, (0, 0.2), (0.12, 1), (0.6, 0.75), (1, 0)); return rij(1.2, (ruisglij(d, r, glij(d, (0, 1500), (0.3, 1750), (1, 520)), 0.55) * zakt, 0, 1.0), (korrel_(r, d, lijn(d, 160, 30), 700, 3000) * zakt ** 0.5, 0, 0.8), (sneeuwplof(r, 0.5), 0.88, 0.45))
def sleebel_(h, d=0.42): return staven(d, [(h, 1, d), (h * 1.505, 0.5, d * 0.6), (h * 2.03, 0.25, d * 0.35)], 0.002)
@klank("sleebel", "grap", "twee belletjes aan de slee, bij elke hop")
def _(r): a, b = 988, 1319; return galm(rij(0.75, (sleebel_(a), 0), (sleebel_(b), 0.15, 0.85), (sleebel_(a), 0.27, 0.3)), 0.12, 0.6)

# ================================================================== Krul brult, het ijs
def brul_(r):
    d = 2.0; vol_ = lijn(d, (0, 0.15), (0.14, 0.85), (0.4, 1), (0.7, 0.8), (1, 0)); uit = np.zeros(n_(2.2))
    leg(uit, roep_('leeuw', 'l', 3, 215, (-3, 1), 1.1), 0.0, 1.0); leg(uit, roep_('leeuw', 'l', 5, 250, (1, -5), 1.0), 0.72, 0.9); leg(uit, roep_('leeuw', 'l', 1, 150, (0, -3), 1.2), 0.5, 0.7)
    keel = stem(glij(d, (0, 150), (0.3, 235), (0.6, 215), (1, 120)), [(0, O), (0.3, A), (0.7, A), (1, U_)], schor=0.5, r=r, val=-6) * vol_; leg(uit, keel / (np.abs(keel).max() + 1e-9), 0.05, 0.32)
    return np.tanh(uit * 1.8)
@klank("brul", "dier", "Krul brult: vol, warm en vlakbij; hij zwelt aan, en is van 0,6 tot 1,6 s op zijn hardst")
def _(r): return galm(brul_(r), 0.22, 1.1, 3000)
@klank("brul_ver", "natuur", "dezelfde brul rolt de berg op, en komt twee keer terug")
def _(r):
    x = filter_(brul_(toeval('brul_0')), 'low', 1500, 1); uit = np.zeros(n_(2.9)); rol = F.LIJST['rommel'][3](r)
    for t, s, dof in ((0, 1, 1500), (0.85, 0.5, 1100), (1.5, 0.25, 850)): leg(uit, filter_(x, 'low', dof, 1), t, s)
    leg(uit, rol, 0.3, 0.8); return galm(filter_(uit, 'high', 170, 1), 0.5, 1.1, 1800)
@klank("ijs_kraak", "natuur", "het ijs barst, en springt op 0,75 s van het bord")
def _(r):
    uit = np.zeros(n_(1.9)); t = 0.0
    for i in range(16): h = r.uniform(900, 1900); leg(uit, staven(0.06, [(h, 1, 0.05), (h * 1.7, 0.6, 0.03)]) + rij(0.06, (tikje(r, 0.012, 600, 4000), 0, 1.2)), t, 0.25 + 0.6 * (t / 0.7) * r.uniform(0.6, 1)); t += r.uniform(0.02, 0.09) * (1.25 - t / 0.8)
    leg(uit, F.LIJST['knap'][3](r), 0.75, 1.2); leg(uit, hout_(260, 0.12, r), 0.75, 0.7)
    for i in range(15): h = r.uniform(1100, 2300); leg(uit, staven(0.22, [(h, 1, 0.2), (h * 1.53, 0.3, 0.1)], 0.002), 0.82 + 0.75 * r.beta(1.2, 2.2), 0.5 * r.uniform(0.2, 1))
    return galm(uit, 0.14, 0.6)
@klank("ijs_smelt", "natuur", "heet brood op het ijs: het sist, en dan drupt het")
def _(r):
    d = 2.0; uit = np.zeros(n_(3.2)); leg(uit, ruisglij(d, r, glij(d, (0, 2500), (0.2, 2100), (1, 1100)), 0.8) * lijn(d, (0, 0), (0.05, 1), (0.35, 0.6), (1, 0)) * np.interp(np.arange(n_(d)), np.linspace(0, n_(d), 40), r.uniform(0.65, 1, 40)), 0, 0.8); t = 0.55
    for i in range(12): leg(uit, druppel_(r.uniform(420, 900), r.uniform(0.07, 0.11), r.uniform(1.5, 2)), t, r.uniform(0.6, 1)); t += r.uniform(0.09, 0.2) * (1 + 0.12 * i)
    return galm(uit, 0.12, 0.5)

# ================================================================== wassen, de sneeuw naar buiten, kleine dingen
def bord_(r, h, d=0.16): return staven(d, [(h, 1, d), (h * 1.72, 0.5, d * 0.6), (h * 2.61, 0.25, d * 0.35)], 0.001) + rij(d, (tikje(r, 0.006, 600, 4000), 0, 0.5))
@klank("afwas", "grap", "Krul wast honderd borden: klotsen en rinkelen; op 2,55 s breekt er een")
def _(r):
    uit = np.zeros(n_(3.5))
    for i in range(6): d = 0.34; leg(uit, ruisglij(d, r, glij(d, 420, 980 if i % 2 else 760, 380), 0.55) * bol(d, 0.35, 0.5), 0.02 + 0.38 * i + r.uniform(0, 0.05), 0.95)
    for i in range(20): leg(uit, druppel_(r.uniform(350, 950), 0.06), r.uniform(0.05, 2.3), r.uniform(0.15, 0.5))
    for i in range(17): leg(uit, bord_(r, r.uniform(780, 1500)), 0.18 + 0.125 * i + r.uniform(-0.03, 0.03), r.uniform(0.25, 0.75))
    leg(uit, toon(glij(0.3, 900, 1250, 700), (1, 0.1)) * bol(0.3, 0.3, 0.3), 2.26, 0.14); leg(uit, bord_(r, 1050, 0.08), 2.55, 1.2); leg(uit, tikje(r, 0.04, 500, 4000), 2.55, 1.3)
    for i in range(13): leg(uit, bord_(r, r.uniform(1100, 2100), 0.09), 2.58 + 0.6 * r.beta(1, 2.4), r.uniform(0.2, 0.8))
    return uit
@klank("sneeuwkudde", "natuur", "twee deuren klappen open en de sneeuw stuift naar buiten, als een kudde schapen")
def _(r):
    d = 3.0; uit = np.zeros(n_(3.5)); leg(uit, F.LIJST['deur_dicht'][3](r), 0, 0.6); leg(uit, F.LIJST['deur_dicht'][3](r), 0.13, 0.45)
    leg(uit, ruisglij(d, r, glij(d, (0, 500), (0.3, 1200), (0.6, 1500), (1, 2200)), 0.65) * lijn(d, (0, 0), (0.12, 0.9), (0.5, 1), (1, 0)), 0.12, 0.8); leg(uit, korrel_(r, 2.4, 80), 0.2, 0.3)
    for i in range(26): leg(uit, ruis(0.07, r, 200, 1300, -3) * bol(0.07, 0.2, 0.6), 0.25 + 0.085 * i + r.uniform(-0.015, 0.015), 0.5 * r.uniform(0.4, 1))          # pootjes
    for t, s, nr, h, a in ((0.45, 'k', 1, 640, 0.9), (0.8, 'l', 3, 520, 0.9), (1.3, 'k', 2, 720, 0.8), (1.6, 'l', 4, 580, 0.75), (2.15, 'l', 6, 680, 0.5)): leg(uit, filter_(roep_('schaap', s, nr, h, (0.5, -1), 0.6), 'low', 2400, 1), t, a)
    return galm(filter_(uit, 'high', 260, 1), 0.25, 0.9)
@klank("ovenzucht", "grap", "de oven zucht een wolkje: hij is blij")
def _(r):
    d = 1.15; return rij(1.6, (ruisglij(d, r, glij(d, (0, 700), (0.25, 1300), (1, 520)), 0.6) * bol(d, 0.25, 0.6), 0, 1.0), (stem(glij(d, (0, 300), (0.3, 400), (1, 270)), [(0, U_), (0.35, O), (1, U_)], schor=0.05, r=r, val=-7) * bol(d, 0.25, 0.55), 0, 0.3), (F.LIJST['poef'][3](r), 1.02, 0.5), (staven(0.2, [(700, 1, 0.18), (1660, 0.4, 0.1)]), 1.06, 0.12))
@klank("mus_land", "dier", "een mus fladdert aan, landt op een hoofd en tjilpt")
def _(r): return rij(1.15, *[(ruis(0.05, r, 300, 2600, -2) * bol(0.05, 0.4, 0.5), 0.05 * i, 0.35 + 0.05 * i) for i in range(7)], (F.LIJST['plof'][3](r), 0.37, 0.4), (F.LIJST['tjilp'][3](r), 0.55, 0.55))
@klank("draak_lacht", "grap", "de draak lacht in zijn slaap, en er plopt een bloem uit zijn neus")
def _(r):
    uit = np.zeros(n_(1.7))
    for i in range(4): d = 0.17; leg(uit, stem(glij(d, 330 - 18 * i, 270 - 16 * i), [(0, (520, 1000, 2400)), (1, U_)], schor=0.12, r=r, val=-7) * bol(d, 0.2, 0.5), 0.21 * i, 0.9 - 0.13 * i)
    leg(uit, F.LIJST['snurk'][3](r)[:n_(0.6)] * bol(0.6, 0.1, 0.4), 0.85, 0.3); leg(uit, F.LIJST['plop'][3](r), 1.36, 0.8); return uit
def naald_(r, h): return rij(0.12, (hout_(h, 0.05, r), 0, 0.7), (staven(0.09, [(h * 2.6, 1, 0.05), (h * 4.1, 0.3, 0.03)], 0.001), 0.002, 0.25), (tikje(r, 0.005, 500, 2400), 0, 0.3))
@klank("haakt", "ding", "de machine van Dot haakt vlug een vlok: tik-tik-tik, elke steek een beetje hoger")
def _(r): return rij(1.5, *[(naald_(r, 420 * 1.045 ** i), 0.10 * i + r.uniform(-0.008, 0.008), 0.55 + 0.03 * i) for i in range(13)], (filter_(ruis(1.3, r, 250, 1200, -4), 'low', 1100, 1) * bol(1.3, 0.4, 0.5), 0, 0.10))
@klank("poollicht", "ver", "het licht danst boven de berg: hoog en zacht gezoem")
def _(r):
    d = 4.2; uit = np.zeros(n_(d)); t = np.arange(n_(d)) / HZ
    for h, op, piek in ((587, 0.0, 0.3), (880, 0.15, 0.45), (1175, 0.3, 0.6), (988, 0.45, 0.75), (1319, 0.5, 0.8)):
        zweef = np.sin(2 * np.pi * r.uniform(0.35, 0.7) * t + r.uniform(0, 6)); boog = lijn(d, (0, 0), (op, 0), (piek, 1), (1, 0)) ** 1.3
        uit += (toon(h * (1 + 0.002 * zweef), (1, 0.06)) + toon(h * 1.0035 * (1 - 0.002 * zweef), (1, 0.06), 1.0)) * boog * (0.75 + 0.25 * zweef) * (587 / h) ** 0.7
    return galm(uit + 0.12 * ruisglij(d, r, glij(d, 900, 1900, 1200), 0.35) * bol(d, 0.4, 0.5) * 4 * np.std(uit), 0.4, 1.4, 3000)

# ================================================================== binnen, met een pak sneeuw
@laag("binnensneeuw", "sneeuw in huis: alles is gedempt, en af en toe valt er een hoopje op hout", 8.0, 4.0)
def _(r, D):
    los = np.zeros(n_(D)); t = r.uniform(1.6, 2.4)
    while t < D - 2.4: leg(los, filter_(rij(0.35, (ruis(0.22, r, 200, 1500, -4) * omhul(0.22, 0.01, 0.26), 0), (hout_(r.uniform(190, 260), 0.1), 0.004, 0.12)), 'low', 1300, 1), t, r.uniform(0.18, 0.42)); t += r.uniform(2.2, 4.6)
    zacht = ruis(D, r, 240, 1000, -4) * S.traag(r, D, 0.7, 1, 2) * 0.9; x = S.strooi(zacht, r, 9, lambda: tikje(r, 0.012, 500, 1800), 0.015, 0.06)
    return x, los * np.std(x) * 30

@laag("haaktik", "de machine van Dot: tik, tik, tik, en dan een poefje de pijp in", 12.48, 5.0)
def _(r, D):
    los = np.zeros(n_(D))
    for i in range(16):
        t = 0.4 + 0.78 * i
        if i % 4 < 3: leg(los, galm(filter_(naald_(r, (430, 460, 410)[i % 4]), 'low', 1700, 1), 0.3, 0.3, 1500), t + r.uniform(-0.012, 0.012), 0.30 * r.uniform(0.8, 1))
        else: leg(los, filter_(F.LIJST['poef'][3](r), 'low', 1200, 1), t, 0.34)
    return S.kamer(r, D) * 0.5, los

# ================================================================== de muziek: op de lange slee, en in de ochtend
stuk('sleebellen', 'op de lange slee en in de ochtend: een lichte draf, met belletjes en een warme bas', 8, 144, M.ocarina, 'hop', M.gitaar, {
    'a': ('G | C | G | D | G | C | C/D | G', 'b4.3 g4.1 d5.2 b4.2 | e5.3 d5.1 c5.2 e5.2 | d5.2 g5.1 d5.1 b4.2 g4.2 | a4.3 b4.1 a4.4 | g4.2 b4.2 d5.2 g5.2 | e5.3 f#5.1 g5.2 e5.2 | c5.2 e5.2 d5.2 a4.2 | g4.6 r.2'),
    'b': ('C | G | D | G | C | G | A7 | D', 'e5.2 g5.2 e5.2 c5.2 | d5.3 b4.1 g4.4 | f#5.2 e5.1 d5.1 a4.2 d5.2 | b4.4 g4.4 | e5.2 g5.1 f#5.1 e5.2 c5.2 | d5.2 g5.2 b4.4 | c#5.3 b4.1 a4.2 c#5.2 | d5.6 a4.2'),
    'c': ('G | C | G | D | C | G | D | G', 'r.4 d5.4 | r.4 e5.4 | r.4 d5.4 | a4.8 | r.4 g4.4 | b4.4 d5.4 | d5.4 a4.4 | b4.8')},
    dubbel=(M.klokspel, 12, 0.2), slag=((0, 'r', .8), (2, 'r', .5), (4, 'r', .7), (6, 'r', .5), (7, 'r', .28)), deken_=0.04, rond=57, swing=0.1)

# ================================================================== wat je waar hoort
PLEKKEN = {'wagon': p("gras", "weide", ["vogel", "vogel", "blaadjes", "vleugels"]),
    'kas': p("steen", "binnen", ["druppel", "krak", "ritsel"], luw=True), 'markt_kamer': p("steen", "vuur", ["vogel", "knisper", "vleugels"]), 'drakentoren': p("steen", "wind", ["vogel", "steen", "vleugels"], windstil="weide"),
    'bakkerij_winter': p("steen", "vuur", ["druppel", "knisper", "druppel"], luw=True), 'zolder_helling': p("hout", "binnen", ["druppel", "krak", "vogel"], luw=True), 'vlokken': p("hout", "haaktik", ["knisper", "krak", "ritsel"], luw=True)}
# Buiten sneeuw: de laag die alles dempt. `binnensneeuw` geldt voor bakkerij, post en zolder zolang daar de sneeuwplaat hangt (die zijn luw: dat moet de motor zelf kiezen).
WEER = {'sneeuw': {'sfeer': 'sneeuw', 'los': ['poef', 'vogel']}, 'binnensneeuw': {'sfeer': 'binnensneeuw', 'los': ['poef', 'krak', 'druppel']}}
ZONDER_TREIN = {}
