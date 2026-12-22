# SPDX-License-Identifier: GPL-3.0-or-later
"""De korte geluidjes. Een recept is een functie die een toeval krijgt en een rij teruggeeft:

    @klank("plop", "grap", "een bel die knapt")          -> spel/geluid/plop.ogg
    @klank("stap_gras", "stap", "een stap", keer=2)      -> stap_gras_1.ogg tot _3; het spel kiest er steeds een andere

Soort bepaalt hoe hard het wordt (LUIDHEID, in LUFS over de luidste 0,12 s). Een dierenstem is -20: alles hier blijft daaronder.
Niets is schel: in 2,5 tot 6 kHz, waar een oor het gevoeligst is, komt geen geluidje boven SCHERP (`tem`).
"""
from klank import *

LUIDHEID = {"knop": -30.0, "grap": -23.0, "dier": -23.0, "ding": -24.0, "natuur": -25.0, "stap": -31.0, "deun": -23.0, "ver": -29.0}
SCHERP = {False: -28.0, True: -30.5}          # LUFS in 2,5 tot 6 kHz; strenger voor een toon (True) dan voor geruis
LIJST = {}          # naam -> (soort, uitleg, keer, functie)

def klank(naam, soort, uitleg, keer=1, pak=None):
    def zet(f):
        assert naam not in LIJST, naam
        if pak: PAK["geluid/" + naam] = pak
        LIJST[naam] = (soort, uitleg, keer, f)
        return f
    return zet

def maak(naam, i=0):
    soort, _, keer, f = LIJST[naam]
    x = f(toeval("%s_%d" % (naam, i)))
    x = filter_(x, 'high', 45)
    a = np.abs(x); stil = np.nonzero(a > a.max() * 10 ** (-52 / 20))[0]
    x = x[max(0, stil[0] - n_(0.002)):stil[-1] + n_(0.004)]              # geen stilte ervoor of erna
    m = min(len(x), n_(0.012)); x[-m:] *= np.linspace(1, 0, m)
    m = min(len(x), n_(0.0015)); x[:m] *= np.linspace(0, 1, m)
    return tem(op_sterkte(x, LUIDHEID[soort], top=0.2 if soort == 'ver' else 0.45))      # een heel kort tikje blijft zo klein

def scherpte(x, toon_als=12):
    """(LUFS in 2,5 tot 6 kHz, is het daar een toon?)"""
    b = filter_(x, 'band', [2500, 6000], 4); f, p = signal.welch(b, HZ, nperseg=min(len(b), 4096)); m = (f > 2500) & (f < 6000)
    return luid_kort(b), bool(p[m].max() > toon_als * p[m].mean())

def te_schel(x):
    l, toon_ = scherpte(x, 8); return l - SCHERP[toon_] + 0.3             # iets strenger dan keur.py: het inpakken verandert nog wat

def tem(x):
    """Haalt het schelle deel terug tot SCHERP; is het geluid niets anders dan schel, dan wordt het in zijn geheel zachter."""
    for _ in range(6):
        te = te_schel(x)
        if te <= 0.3: break
        x = x - (1 - 10 ** (-min(te, 6) / 20)) * signal.sosfiltfilt(signal.butter(1, [2500, 6000], 'band', fs=HZ, output='sos'), x)
    return x * 10 ** (min(0, -te_schel(x)) / 20)

# kleine hulpjes
def bel_(hz, d, sterk=1.0): return staven(d, [(hz, sterk, d), (hz * 2.76, 0.35 * sterk, d * 0.45), (hz * 5.4, 0.12 * sterk, d * 0.2)])
def hout_(hz, d=0.12, r=None): return staven(d, [(hz, 1, d), (hz * 2.42, 0.5, d * 0.5), (hz * 4.1, 0.25, d * 0.3)]) + (rij(d, (ruis(0.012, r, 800, 6000) * omhul(0.012, 0.0005), 0, 0.9)) if r is not None else 0)
def tikje(r, d=0.01, laag=1500, hoog=9000): return ruis(d, r, laag, hoog) * omhul(d, 0.0004)
def druppel_(hz, d=0.09, stijg=1.9): return toon(glij(d, (0, hz), (0.25, hz * 1.05), (1, hz * stijg)), (1, 0.12)) * omhul(d, 0.003, d * 1.1)
def koper(f, d, zacht=0.08): return filter_(toon(f, [1 / k ** 0.9 for k in range(1, 14)]), 'low', 2600) * bol(d, zacht / d, 0.25)

# ================================================================== knoppen en papier
@klank("tik", "knop", "een knop")
def _(r): return hout_(880, 0.07, r)
@klank("terug", "knop", "terug: twee zachte tikken naar beneden")
def _(r): return rij(0.18, (hout_(740, 0.07, r), 0), (hout_(554, 0.09, r), 0.07))
@klank("kies", "knop", "een zin gekozen")
def _(r): return rij(0.3, (bel_(784, 0.2), 0), (bel_(1175, 0.24), 0.06))
@klank("woord", "knop", "een woord kleurt, heel zacht")
def _(r): return staven(0.12, [(1319, 1, 0.12), (2637, 0.2, 0.05)], 0.003)
@klank("goed", "knop", "een zin is gelezen: drie warme klokjes omhoog")
def _(r): return galm(rij(0.75, (bel_(523, 0.4), 0), (bel_(659, 0.4), 0.09), (bel_(784, 0.55), 0.18), (bel_(1047, 0.5, 0.4), 0.18)), 0.12)
@klank("hint", "knop", "het maatje heeft een idee")
def _(r): return galm(rij(0.6, (bel_(988, 0.35), 0), (bel_(1319, 0.5), 0.13)), 0.15)
@klank("blad", "knop", "een blad schuift in beeld")
def _(r): return ruisglij(0.16, r, glij(0.16, 1400, 3400), 0.6) * bol(0.16, 0.35, 0.6)
@klank("papier", "ding", "een briefje vouwt open")
def _(r):
    uit = np.zeros(n_(0.6))
    for i in range(26): leg(uit, ruis(0.03, r, 1200 + r.uniform(0, 1800), 9000) * omhul(0.03, 0.001), r.uniform(0, 0.52), r.uniform(0.15, 1) ** 2)
    return uit + 0.35 * ruisglij(0.6, r, glij(0.6, 2200, 4200, 2600), 0.7) * bol(0.6, 0.3, 0.5)
@klank("kaart", "ding", "de grote kaart gaat open")
def _(r):
    uit = np.zeros(n_(0.8))
    for t0 in (0.0, 0.2, 0.42):
        leg(uit, ruisglij(0.2, r, glij(0.2, 900, 2600), 0.8) * bol(0.2, 0.2, 0.7), t0, 1.0)
        for i in range(7): leg(uit, ruis(0.025, r, 900, 7000) * omhul(0.025, 0.001), t0 + r.uniform(0, 0.18), r.uniform(0.2, 0.7))
        leg(uit, toon(glij(0.06, 190, 110)) * omhul(0.06), t0 + 0.12, 0.35)
    return uit
@klank("pen", "ding", "krabbelen in het boekje")
def _(r):
    uit = np.zeros(n_(0.8)); t = 0.0
    while t < 0.7:
        d = r.uniform(0.05, 0.11); leg(uit, ruisglij(d, r, glij(d, r.uniform(1300, 1900), r.uniform(1900, 2900)), 0.6) * bol(d, 0.3, 0.4), t, r.uniform(0.5, 1)); t += d + r.uniform(0.005, 0.05)
    return uit
@klank("stempel", "ding", "een stempel op papier")
def _(r): return rij(0.35, (hout_(210, 0.12, r), 0.0, 0.5), (toon(glij(0.14, 150, 70), (1, 0.4)) * omhul(0.14, 0.002), 0.1, 1.3), (ruis(0.07, r, 300, 4000) * omhul(0.07, 0.001), 0.1, 1.2))
@klank("tas_open", "ding", "de tas gaat open: gespje en stof")
def _(r): return rij(0.4, (tikje(r), 0, 1.2), (staven(0.08, [(2600, 0.5, 0.05), (4100, 0.3, 0.03)]), 0.005, 0.5), (ruisglij(0.28, r, glij(0.28, 700, 1900), 0.7) * bol(0.28, 0.3, 0.6), 0.06, 1.0))
@klank("tas_dicht", "ding", "de tas gaat dicht")
def _(r): return rij(0.36, (ruisglij(0.22, r, glij(0.22, 1700, 600), 0.7) * bol(0.22, 0.4, 0.4), 0, 1.0), (tikje(r), 0.22, 1.5), (staven(0.08, [(2100, 0.5, 0.05), (3700, 0.3, 0.03)]), 0.225, 0.5))
@klank("tas_in", "ding", "iets valt in de tas")
def _(r): return rij(0.42, (ruisglij(0.16, r, glij(0.16, 900, 2200), 0.6) * bol(0.16, 0.6, 0.3), 0, 0.7), (toon(glij(0.12, 210, 120), (1, 0.3)) * omhul(0.12, 0.003), 0.17, 1.0), (ruis(0.08, r, 200, 2500) * omhul(0.08), 0.17, 0.8), (bel_(1568, 0.2, 0.16), 0.2))

@klank("kaartje", "ding", "het maatje schuift een kaartje toe")
def _(r): return rij(0.3, (ruisglij(0.2, r, glij(0.2, 1500, 4200, 2600), 0.5) * bol(0.2, 0.4, 0.4), 0, 0.8), (tikje(r, 0.012, 900, 6000), 0.19, 1.0), (hout_(640, 0.05, r), 0.19, 0.3))
@klank("molentje", "ding", "het windmolentje aan de tas draait")
def _(r):
    uit = np.zeros(n_(1.5)); t = 0.0; w = 0.075
    while t < 1.35: leg(uit, ruisglij(0.05, r, glij(0.05, 1700, 2800), 0.5) * bol(0.05, 0.3, 0.6) + rij(0.05, (hout_(1500, 0.03, r), 0, 0.12)), t, 1 - t / 1.7); t += w; w *= 1.055
    return uit
@klank("tinkel", "natuur", "een klokje; Geluid.wijsje speelt er een rijtje mee (dit is de c)")
def _(r): return bel_(1046.5, 0.6) + 0.5 * bel_(523.25, 0.6)

# ================================================================== klikgrapjes: tekenfilmgeluid
@klank("plop", "grap", "een bel die knapt")
def _(r): return toon(glij(0.11, (0, 230), (0.6, 620), (1, 900)), (1, 0.2)) * omhul(0.11, 0.004, 0.16)
@klank("kurk", "grap", "een kurk uit een fles")
def _(r): return rij(0.2, (toon(glij(0.05, 330, 520), (1, 0.3)) * bol(0.05, 0.5, 0.3), 0, 0.35), (toon(glij(0.12, 480, 760), (1, 0.4, 0.15)) * omhul(0.12, 0.001, 0.09), 0.055, 1.2), (tikje(r, 0.02, 600), 0.055, 0.8))
@klank("boing", "grap", "een springveer")
def _(r):
    d = 0.75; t = np.arange(n_(d)) / HZ
    f = 190 * (1 + 0.28 * np.exp(-3.2 * t) * np.sin(2 * np.pi * (9 + 9 * t) * t))
    return toon(f, (1, 0.6, 0.35, 0.2, 0.12)) * omhul(d, 0.004, 0.95)
@klank("stuiter", "grap", "een bal stuitert uit")
def _(r):
    uit = np.zeros(n_(1.2)); t, w = 0.0, 0.3
    for i in range(7): leg(uit, toon(glij(0.09, 330 + 25 * i, 150 + 15 * i), (1, 0.35, 0.1)) * omhul(0.09, 0.002), t, 0.82 ** i); t += w; w *= 0.74
    return uit
@klank("piep", "grap", "een speelgoedje dat piept")
def _(r): return rij(0.42, (toon(glij(0.12, 900, 1500, 1350), (1, 0.45, 0.3, 0.1)) * bol(0.12, 0.2, 0.3), 0), (toon(glij(0.2, 1300, 1050, 760), (1, 0.45, 0.3, 0.1)) * bol(0.2, 0.1, 0.5), 0.16, 0.8))
@klank("zwiep", "grap", "iets zwaait snel voorbij")
def _(r): return ruisglij(0.28, r, glij(0.28, 500, 2600, 900), 0.45) * bol(0.28, 0.5, 0.45)
@klank("zoef", "grap", "iets schiet weg")
def _(r): return ruisglij(0.42, r, glij(0.42, 3000, 1500, 420), 0.5) * bol(0.42, 0.12, 0.8) + 0.12 * toon(glij(0.42, 900, 260)) * bol(0.42, 0.1, 0.8)
@klank("poef", "grap", "een wolkje stof")
def _(r): return rij(0.42, (ruis(0.4, r, 120, 1500, -3) * omhul(0.4, 0.012, 0.5), 0, 1.0), (toon(glij(0.12, 170, 70)) * omhul(0.12, 0.004), 0, 0.5))
@klank("plof", "grap", "iets zachts valt neer")
def _(r): return rij(0.3, (toon(glij(0.22, 160, 62), (1, 0.3, 0.1)) * omhul(0.22, 0.003, 0.26), 0, 1.1), (ruis(0.14, r, 250, 2600) * omhul(0.14, 0.002), 0, 1.6))
@klank("bonk", "grap", "een bots tegen hout")
def _(r): return rij(0.3, (staven(0.3, [(185, 1, 0.3), (392, 0.7, 0.16), (735, 0.4, 0.09), (1240, 0.2, 0.05)]), 0), (tikje(r, 0.02, 300, 3000), 0, 0.8))
@klank("schuiffluit_op", "grap", "een schuiffluitje omhoog")
def _(r): d = 0.5; return toon(glij(d, (0, 480), (0.8, 1450), (1, 1500)) * (1 + 0.006 * np.sin(2 * np.pi * 7 * np.arange(n_(d)) / HZ)), (1, 0.15, 0.08)) * bol(d, 0.08, 0.15) + 0.05 * ruis(d, r, 1000, 5000) * bol(d)
@klank("schuiffluit_neer", "grap", "een schuiffluitje omlaag")
def _(r): d = 0.6; return toon(glij(d, (0, 1450), (0.15, 1400), (1, 420)) * (1 + 0.008 * np.sin(2 * np.pi * 6 * np.arange(n_(d)) / HZ)), (1, 0.15, 0.08)) * bol(d, 0.06, 0.2) + 0.05 * ruis(d, r, 1000, 5000) * bol(d)
@klank("toeter", "grap", "een fietstoeter")
def _(r):
    def t_(d): return filter_(toon(glij(d, 265, 300, 285), [1 / k ** 0.7 for k in range(1, 22)]), 'band', [380, 2300]) * bol(d, 0.08, 0.2)
    return rij(0.52, (t_(0.15), 0), (t_(0.27), 0.21))
@klank("ratel", "grap", "een houten ratel")
def _(r):
    uit = np.zeros(n_(0.62))
    for i in range(15): leg(uit, hout_(1150 + 90 * (i % 2), 0.05, r), 0.038 * i * (1 + 0.012 * i) * 0.92, r.uniform(0.6, 1))
    return uit
@klank("bubbel", "grap", "belletjes in het water")
def _(r):
    uit = np.zeros(n_(0.8))
    for i in range(9): leg(uit, druppel_(r.uniform(320, 850), r.uniform(0.05, 0.1)), 0.075 * i + r.uniform(0, 0.03), r.uniform(0.4, 1))
    return uit
@klank("tover", "grap", "glinsters: iets bijzonders gebeurt")
def _(r):
    uit = np.zeros(n_(1.3)); trap = [784, 880, 988, 1175, 1319, 1568, 1760, 1976, 2349]
    for i in range(16): leg(uit, bel_(trap[min(8, max(0, i // 2 + int(r.integers(-1, 2))))], 0.35), 0.05 * i + r.uniform(0, 0.012), 0.35 + 0.65 * r.random())
    return galm(uit, 0.3, 0.9)
@klank("ster", "grap", "een sterretje twinkelt")
def _(r): return galm(rij(0.5, (bel_(1568, 0.3), 0), (bel_(1976, 0.4), 0.07), (bel_(2349, 0.3, 0.5), 0.15)), 0.25)
@klank("trommel", "grap", "een klein roffeltje")
def _(r):
    uit = np.zeros(n_(0.7))
    for t0, s in ((0, .7), (.09, .5), (.18, .8), (.27, .5), (.36, 1.0)): leg(uit, toon(glij(0.2, 240, 150), (1, 0.3)) * omhul(0.2, 0.002, 0.22) + 0.6 * ruis(0.2, r, 250, 4500) * omhul(0.2, 0.001, 0.1), t0, s)
    return uit
@klank("tring", "grap", "een belletje op de toonbank")
def _(r): return staven(0.9, [(2093, 1, 0.9), (2093 * 2.7, 0.45, 0.5), (2093 * 4.6, 0.2, 0.25), (2105, 0.5, 0.8)]) + rij(0.9, (tikje(r), 0, 0.5))
@klank("rinkel", "grap", "sleutels of glaasjes rinkelen")
def _(r):
    uit = np.zeros(n_(0.7))
    for i in range(11): h = r.uniform(1500, 2900); leg(uit, staven(0.25, [(h, 1, 0.2), (h * 1.53, 0.35, 0.1)], 0.003), r.uniform(0, 0.42), r.uniform(0.25, 1))
    return uit

# ================================================================== deuren, huis en gereedschap
@klank("deur", "ding", "een deur gaat krakend open")
def _(r):
    d = 0.85; n = n_(d); t = np.arange(n) / HZ
    tempo = np.interp(t / d, [0, 0.3, 0.7, 1], [34, 62, 88, 46]) * (1 + 0.15 * uniform_filter1d(r.normal(size=n), 2000) / 0.03 * 0.3)
    puls = np.diff(np.floor(np.cumsum(tempo) / HZ), prepend=0) * r.uniform(0.5, 1, n)
    y = sum(filter_(puls, 'band', [f * 0.93, f * 1.07], 1) * g for f, g in ((410, 1), (930, 0.9), (1650, 0.6), (2700, 0.3)))
    y = y / np.abs(y).max() * bol(d, 0.15, 0.3)
    return rij(d + 0.1, (tikje(r, 0.02, 500, 4000), 0, 0.6), (y, 0.05, 1.0))
@klank("deur_dicht", "ding", "een deur valt dicht")
def _(r): return rij(0.4, (staven(0.35, [(105, 1.0, 0.3), (212, 0.8, 0.2), (430, 0.4, 0.1)]), 0.0, 1.0), (ruis(0.09, r, 150, 2200) * omhul(0.09, 0.001), 0, 1.3), (tikje(r, 0.012, 1500, 6000), 0.075, 0.7))
@klank("klop", "ding", "er klopt iemand")
def _(r): return rij(0.62, *[(staven(0.13, [(330, 1, 0.12), (610, 0.6, 0.07), (1100, 0.3, 0.04)]) + rij(0.13, (tikje(r, 0.01, 500, 3500), 0, 0.7)), t0, s) for t0, s in ((0, 0.8), (0.17, 1), (0.34, 0.9))])
@klank("slot", "ding", "een sleutel draait om")
def _(r): return rij(0.5, (staven(0.05, [(1900, 1, 0.03), (3300, 0.6, 0.02)]), 0, 0.5), (ruisglij(0.16, r, glij(0.16, 1800, 2800), 0.4) * bol(0.16, 0.3, 0.3), 0.04, 0.35), (staven(0.12, [(720, 1, 0.08), (1580, 0.8, 0.05), (2900, 0.5, 0.03)]), 0.24, 1.0), (tikje(r, 0.015, 900, 7000), 0.24, 1.0), (toon(glij(0.07, 200, 130)) * omhul(0.07), 0.245, 0.6))
@klank("krak", "ding", "een plank kraakt")
def _(r):
    uit = np.zeros(n_(0.35)); t = 0.0
    for i in range(13): leg(uit, hout_(r.uniform(420, 900), 0.05, r), t, r.uniform(0.3, 1)); t += r.uniform(0.006, 0.045) * (1 - i / 20)
    return uit
@klank("knap", "ding", "een takje breekt")
def _(r): return rij(0.2, (tikje(r, 0.03, 700, 8000), 0, 1.5), (hout_(1250, 0.06, r), 0, 0.8), (tikje(r, 0.02, 1000, 8000), 0.045, 0.7), (hout_(1650, 0.05, r), 0.045, 0.4))
@klank("knars", "ding", "iets roestigs draait")
def _(r):
    d = 0.7; f = glij(d, 620, 980, 760, 1120) * (1 + 0.02 * np.sin(2 * np.pi * 31 * np.arange(n_(d)) / HZ))
    return (toon(f, (1, 0.5, 0.45, 0.2, 0.15)) * (0.6 + 0.4 * np.sin(2 * np.pi * 23 * np.arange(n_(d)) / HZ)) + 0.5 * ruisglij(d, r, f * 2, 0.3)) * bol(d, 0.2, 0.3)
@klank("schuif", "ding", "iets zwaars schuift opzij")
def _(r): d = 0.7; return ruis(d, r, 90, 900, -3) * bol(d, 0.2, 0.25) * (0.75 + 0.25 * np.sign(np.sin(2 * np.pi * 26 * np.arange(n_(d)) / HZ + 2 * np.sin(np.arange(n_(d)) / HZ * 9)))) + 0.3 * ruis(d, r, 900, 3500) * bol(d, 0.3, 0.3)
@klank("hamer", "ding", "drie tikken met een hamer")
def _(r): return rij(0.85, *[(staven(0.14, [(980, 1, 0.09), (2250, 0.7, 0.07), (3900, 0.4, 0.05)]) * 0.6 + rij(0.14, (hout_(260, 0.12, r), 0, 0.9)), t0, s) for t0, s in ((0, 0.9), (0.26, 0.9), (0.52, 1))])
@klank("zaag", "ding", "zagen, heen en weer")
def _(r): return rij(1.0, *[(ruisglij(0.21, r, glij(0.21, a, b), 0.55) * (0.6 + 0.4 * np.sin(2 * np.pi * 75 * np.arange(n_(0.21)) / HZ)) * bol(0.21, 0.2, 0.3), 0.24 * i, s) for i, (a, b, s) in enumerate(((1500, 2300, 1), (2100, 1400, .7), (1500, 2300, 1), (2100, 1400, .7)))])
@klank("veeg", "ding", "een bezem veegt")
def _(r): return rij(0.85, (ruisglij(0.32, r, glij(0.32, 2400, 4200), 0.7) * bol(0.32, 0.3, 0.6), 0), (ruisglij(0.36, r, glij(0.36, 3600, 2100), 0.7) * bol(0.36, 0.3, 0.6), 0.42, 0.85))
@klank("zwengel", "ding", "een zwengel draait de takel op")
def _(r):
    uit = np.zeros(n_(1.25))
    for i in range(11): leg(uit, staven(0.07, [(640, 1, 0.05), (1480, 0.6, 0.035), (2700, 0.3, 0.02)]) + rij(0.07, (tikje(r, 0.008, 800, 5000), 0, 0.6)), 0.11 * i, 0.75 + 0.25 * (i % 3 == 0))
    d = 1.2; leg(uit, ruisglij(d, r, glij(d, 420, 610, 440, 640), 0.35) * bol(d, 0.2, 0.2) * (0.5 + 0.5 * np.sin(2 * np.pi * 2.6 * np.arange(n_(d)) / HZ) ** 2), 0, 0.45)
    return uit
@klank("raderen", "ding", "houten raderen in de molen")
def _(r):
    uit = np.zeros(n_(1.4))
    for i in range(8): leg(uit, staven(0.2, [(150 + 12 * (i % 2), 1, 0.16), (330, 0.7, 0.1), (720, 0.4, 0.05)]) + rij(0.2, (tikje(r, 0.02, 250, 2200), 0, 0.8)), 0.165 * i, 0.8 + 0.2 * (i % 2))
    return galm(uit, 0.2, 0.5)
@klank("wieken", "ding", "de wieken zoeven langs")
def _(r): return rij(2.0, *[(ruisglij(0.75, r, glij(0.75, 260, 620, 230), 0.6) * bol(0.75, 0.5, 0.5), 0.6 * i, s) for i, s in enumerate((1, .9, 1))])
@klank("ketting", "ding", "een ketting of anker")
def _(r):
    uit = np.zeros(n_(0.95))
    for i in range(17): h = r.uniform(1100, 2300); leg(uit, staven(0.12, [(h, 1, 0.08), (h * 1.71, 0.6, 0.05), (h * 2.9, 0.3, 0.03)]), 0.048 * i + r.uniform(0, 0.02), r.uniform(0.4, 1))
    return uit
@klank("emmer", "ding", "een blikken emmer")
def _(r): return rij(0.6, (staven(0.55, [(412, 1, 0.4), (733, 0.7, 0.3), (1190, 0.6, 0.25), (1874, 0.4, 0.16), (2710, 0.25, 0.1)]), 0), (tikje(r, 0.015, 400, 5000), 0, 0.7), (staven(0.2, [(1660, 0.3, 0.1), (2480, 0.2, 0.08)]), 0.13, 0.6))
@klank("pot", "ding", "een aardewerken pot")
def _(r): return rij(0.35, (staven(0.33, [(520, 1, 0.2), (1270, 0.6, 0.12), (2050, 0.35, 0.08)]), 0), (tikje(r, 0.008), 0, 0.5))
@klank("glas", "ding", "tik tegen een glas")
def _(r): return staven(0.8, [(1865, 1, 0.8), (4350, 0.4, 0.4), (7600, 0.15, 0.2), (1873, 0.5, 0.7)])
@klank("munt", "ding", "een muntje")
def _(r):
    uit = np.zeros(n_(0.6)); t, w = 0.0, 0.13
    for i in range(6): leg(uit, staven(0.3, [(2050, 1, 0.2), (3200, 0.45, 0.13), (5080, 0.12, 0.06)], 0.002), t, 0.75 ** i); t += w; w *= 0.68
    return uit
@klank("touw", "ding", "een touw dat rekt")
def _(r):
    uit = np.zeros(n_(0.6)); t = 0.0
    while t < 0.5: leg(uit, filter_(ruis(0.03, r, 300, 2200), 'band', [500, 1100], 1) * omhul(0.03, 0.002), t, r.uniform(0.3, 1)); t += r.uniform(0.012, 0.05)
    return uit
@klank("vlag", "ding", "een vlag of zeil klappert")
def _(r):
    uit = np.zeros(n_(0.9)); t = 0.0
    for i in range(8): d = r.uniform(0.07, 0.11); leg(uit, ruis(d, r, 140, 2000, -2) * omhul(d, 0.012), t, r.uniform(0.5, 1)); t += r.uniform(0.08, 0.13)
    return uit
@klank("ladder", "ding", "de ladder zakt en staat")
def _(r):
    uit = np.zeros(n_(1.0))
    for i in range(6): leg(uit, hout_(520 - 25 * i, 0.09, r), 0.09 * i, 0.55)
    leg(uit, staven(0.25, [(140, 1, 0.22), (300, 0.8, 0.13), (640, 0.4, 0.07)]), 0.6, 1.3); leg(uit, ruis(0.1, r, 150, 1800) * omhul(0.1), 0.6, 1.0)
    return uit
@klank("ovenbel", "ding", "de koek is klaar")
def _(r): return rij(1.0, *[(bel_(1760, 0.7), 0.0, 1), (tikje(r), 0, 0.4)])
@klank("hap", "ding", "een hap uit iets knapperigs")
def _(r):
    uit = np.zeros(n_(0.6))
    for t0 in (0, 0.27):
        for i in range(12): leg(uit, tikje(r, 0.02, 700, 6000), t0 + abs(r.normal(0, 0.05)), r.uniform(0.3, 1))
        leg(uit, toon(glij(0.08, 240, 130)) * omhul(0.08, 0.004), t0, 0.5)
    return uit
@klank("slurp", "ding", "iets opslurpen")
def _(r): d = 0.6; return (ruisglij(d, r, glij(d, 700, 1500, 2600), 0.25) * (0.6 + 0.4 * np.sin(2 * np.pi * 28 * np.arange(n_(d)) / HZ)) + 0.15 * toon(glij(d, 400, 900))) * bol(d, 0.2, 0.15)
@klank("gieter", "ding", "water uit een gieter")
def _(r):
    uit = 0.5 * ruis(1.3, r, 1500, 9000, -2) * bol(1.3, 0.15, 0.3)
    for i in range(45): leg(uit, druppel_(r.uniform(900, 2600), 0.035), r.uniform(0.05, 1.2), r.uniform(0.05, 0.3))
    return uit
@klank("stoom", "ding", "stoom sist")
def _(r): return ruis(0.6, r, 2500, 11000) * omhul(0.6, 0.03, 0.7)
@klank("vlieger", "ding", "een vlieger ruist omhoog")
def _(r): d = 1.1; return (ruisglij(d, r, glij(d, 500, 1500, 1000, 1900), 0.4) * (0.7 + 0.3 * np.sin(2 * np.pi * 13 * np.arange(n_(d)) / HZ)) + 0.1 * toon(glij(d, 600, 1200))) * bol(d, 0.3, 0.35)

@klank("klik", "ding", "een klikje van steen of schelp")
def _(r): return staven(0.09, [(1650, 1, 0.05), (3100, 0.5, 0.03)]) + rij(0.09, (tikje(r, 0.006), 0, 0.5))
@klank("noot", "ding", "een losse muzieknoot", keer=3)
def _(r): return galm(rij(0.5, (snaar((440, 554.4, 659.3)[int(r.integers(0, 3))], 0.5, r, 0.6), 0), (bel_(880, 0.3), 0, 0.15)), 0.2)
@klank("graaf", "ding", "een schep in de aarde")
def _(r):
    uit = np.zeros(n_(0.8)); leg(uit, ruisglij(0.22, r, glij(0.22, 900, 2100), 0.7) * bol(0.22, 0.15, 0.4), 0); leg(uit, hout_(520, 0.06, r), 0, 0.3); leg(uit, ruis(0.16, r, 120, 1300, -2) * omhul(0.16, 0.006), 0.42, 1.1)
    for i in range(14): leg(uit, tikje(r, 0.012, 400, 3500), 0.44 + abs(r.normal(0, 0.12)), r.uniform(0.1, 0.5))
    return uit
@klank("pruttel", "ding", "een motortje of een pan pruttelt")
def _(r):
    uit = np.zeros(n_(1.3)); t = 0.0
    while t < 1.2: leg(uit, toon(glij(0.07, 170, 95), (1, 0.6, 0.3)) * omhul(0.07, 0.003) + 0.5 * ruis(0.07, r, 200, 1800) * omhul(0.07, 0.003), t, r.uniform(0.7, 1)); t += 0.088 + r.uniform(-0.008, 0.012)
    return uit * bol(1.3, 0.1, 0.2)

# ================================================================== bellen, hoorns, voertuigen
@klank("bel", "ding", "een klein koperen belletje")
def _(r): return rij(0.95, (staven(0.8, [(1245, 1, 0.8), (1245 * 2.4, 0.6, 0.45), (1245 * 3.9, 0.3, 0.25), (1252, 0.4, 0.7)]), 0), (staven(0.6, [(1245, 1, 0.6), (1245 * 2.4, 0.6, 0.35), (1245 * 3.9, 0.3, 0.2)]), 0.2, 0.7))
@klank("winkelbel", "ding", "het belletje boven een winkeldeur")
def _(r):
    uit = np.zeros(n_(0.9))
    for i, h in enumerate((1568, 1976, 1568, 1760, 1976)): leg(uit, bel_(h, 0.4), 0.075 * i + r.uniform(0, 0.015), 0.9 ** i)
    return uit
@klank("klok", "ding", "een torenklok, een slag")
def _(r): return galm(staven(1.9, [(294, 0.7, 2.4), (588, 1, 1.8), (706, 0.6, 1.3), (882, 0.5, 1.1), (1176, 0.55, 0.9), (1770, 0.2, 0.5)], 0.003), 0.15, 0.8)
@klank("tiktak", "ding", "een klok tikt twee keer")
def _(r): return rij(0.95, *[(hout_(h, 0.05, r), t0, s) for t0, h, s in ((0, 1500, 1), (0.42, 1180, 0.9), (0.84, 1500, 1))])
@klank("scheepshoorn", "ding", "de hoorn van de boot, zacht")
def _(r): d = 1.3; return galm(koper(glij(d, (0, 104), (0.1, 110), (1, 109)), d, 0.12) + 0.8 * koper(glij(d, (0, 156), (0.1, 165), (1, 164)), d, 0.12), 0.2, 0.9)
@klank("treinfluit", "ding", "de fluit van het treintje")
def _(r):
    def f_(d): return sum(toon(glij(d, (0, h * 0.97), (0.15, h), (0.85, h), (1, h * 0.96)), (1, 0.3, 0.12)) for h in (587, 740, 880)) * bol(d, 0.12, 0.2) + 0.25 * ruis(d, r, 1200, 6000) * bol(d, 0.1, 0.2)
    return galm(rij(1.05, (f_(0.22), 0, 0.9), (f_(0.7), 0.3)), 0.18, 0.8)
@klank("tsjoek", "ding", "het treintje rijdt weg")
def _(r):
    uit = np.zeros(n_(1.6)); t = 0.0
    for i in range(7): leg(uit, ruis(0.18, r, 250, 3200, -2) * omhul(0.18, 0.01, 0.2), t, 1.0 if i % 2 == 0 else 0.7); t += 0.27 * 0.93 ** i
    return uit
@klank("karretje", "ding", "een karretje rolt over rails")
def _(r):
    uit = 0.4 * ruis(1.3, r, 110, 900, -2) * bol(1.3, 0.2, 0.35)
    for i in range(5):
        for dt in (0, 0.07): leg(uit, staven(0.09, [(480, 1, 0.06), (1230, 0.6, 0.04), (2100, 0.3, 0.03)]), 0.05 + 0.25 * i + dt, 0.35)
    return uit
@klank("draaiorgel", "ding", "een flard van de draaimolen")
def _(r):
    uit = np.zeros(n_(1.3))
    for i, m in enumerate((67, 71, 74, 79, 76, 74, 79)): h = 440 * 2 ** ((m - 69) / 12); d = 0.15 if i < 6 else 0.35; leg(uit, toon(np.full(n_(d), h), (1, 0.5, 0.4, 0.15, 0.2)) * bol(d, 0.08, 0.2), 0.15 * i, 0.8)
    return uit
@klank("lamp", "ding", "de lamp van de vuurtoren springt aan")
def _(r): d = 0.9; return rij(d, (tikje(r, 0.02, 600, 6000), 0, 1.0), (staven(0.1, [(900, 1, 0.05)]), 0, 0.5), (toon(glij(0.8, 110, 220, 220), (0.5, 1, 0.3, 0.4)) * bol(0.8, 0.3, 0.6), 0.06, 0.45), (bel_(1760, 0.5, 0.25), 0.3))

# ================================================================== dieren
@klank("kwak", "dier", "de eend", keer=2)
def _(r):
    def k(d, h): return filter_(stem(glij(d, h, h * 1.12, h * 0.85), [(0, (700, 1500, 2700)), (0.3, (950, 1750, 2800)), (1, (650, 1300, 2600))], schor=0.35, r=r, val=-4.0), 'high', 450) * bol(d, 0.08, 0.35)
    h = r.uniform(255, 300)
    return rij(0.5, (k(0.17, h), 0), (k(0.2, h * 0.93), 0.24, 0.85))
@klank("kwaak", "dier", "de kikker", keer=2)
def _(r):
    def k(d, h):
        t = np.arange(n_(d)) / HZ; puls = (0.5 + 0.5 * np.sin(2 * np.pi * r.uniform(38, 46) * t)) ** 2
        return stem(glij(d, h, h * 1.25, h * 1.1), [(0, (420, 900, 2300)), (0.5, (720, 1500, 2500)), (1, (500, 1100, 2300))], val=-6) * puls * bol(d, 0.15, 0.25)
    h = r.uniform(120, 145)
    return rij(0.62, (k(0.2, h), 0, 0.8), (k(0.3, h * 1.1), 0.27))
@klank("piepmuis", "dier", "een muis piept", keer=2)
def _(r):
    uit = np.zeros(n_(0.5)); t = 0.0
    for i in range(int(r.integers(2, 4))): d = r.uniform(0.06, 0.1); h = r.uniform(1450, 1800); leg(uit, toon(glij(d, h, h * 1.3, h * 1.1), (1, 0.18, 0.05)) * bol(d, 0.25, 0.4), t); t += d + 0.045
    return uit
@klank("woef", "dier", "de hond", keer=2)
def _(r):
    def w(d, h): return stem(glij(d, (0, h * 0.8), (0.25, h * 1.35), (1, h * 0.75)), [(0, U_), (0.25, (800, 1250, 2600)), (1, (450, 850, 2400))], schor=0.35, r=r, val=-6) * omhul(d, 0.012, 0.26)
    h = r.uniform(205, 245)
    return rij(0.55, (w(0.17, h), 0, 0.85), (w(0.22, h * 1.05), 0.24))
@klank("miauw", "dier", "de poes")
def _(r): d = 0.72; return stem(glij(d, (0, 480), (0.25, 690), (0.6, 640), (1, 430)), [(0, (330, 1900, 2900)), (0.25, (700, 1800, 2900)), (0.55, (900, 1350, 2800)), (1, (400, 850, 2600))], tril=0.012, val=-7) * bol(d, 0.18, 0.4)
@klank("spin", "dier", "de poes spint")
def _(r):
    d = 1.5; t = np.arange(n_(d)) / HZ; puls = (0.5 + 0.5 * np.sin(2 * np.pi * 25 * t)) ** 3
    return ruis(d, r, 110, 900, -3) * puls * (0.75 + 0.25 * np.cos(2 * np.pi * t / d * 2)) * bol(d, 0.12, 0.15)
@klank("kangoeroe", "dier", "de kangoeroe: zacht klakken met de tong, en een warm bromgeluidje", keer=2)
def _(r):
    def klak(h): return rij(0.09, (staven(0.09, [(h, 1, 0.07), (h * 2.3, 0.3, 0.03)], 0.002), 0), (ruisglij(0.05, r, glij(0.05, 2400, 1300), 0.5) * bol(0.05, 0.2, 0.6), 0, 0.5))
    h = r.uniform(620, 720); g = r.uniform(125, 145); n = int(r.integers(2, 4))
    brom = stem(glij(0.3, (0, g), (0.4, g * 1.3), (1, g * 0.9)), [(0, U_), (0.4, (480, 950, 2300)), (1, (350, 750, 2300))], schor=0.25, r=r, val=-9) * bol(0.3, 0.25, 0.5)
    return rij(0.85, *[(klak(h * (1 - 0.06 * i)), 0.12 * i, 0.8 + 0.1 * i) for i in range(n)], (brom, 0.12 * n + 0.04, 0.9))
@klank("hupplof", "dier", "een zwaar dier hupt: een veertje omhoog en dan een zachte plof", keer=2)
def _(r):
    h = r.uniform(0.94, 1.06)
    op = toon(glij(0.17, (0, 135 * h), (0.8, 270 * h), (1, 285 * h)), (1, 0.35, 0.12)) * bol(0.17, 0.12, 0.6)
    neer = toon(glij(0.24, 150 * h, 64), (1, 0.35, 0.15)) * omhul(0.24, 0.004, 0.28)
    return rij(0.62, (op, 0, 0.45), (neer, 0.28, 1.1), (ruis(0.15, r, 200, 1900, -2) * omhul(0.15, 0.003), 0.28, 1.3), (ruis(0.1, r, 300, 1500, -2) * bol(0.1, 0.3, 0.6), 0.42, 0.25))
@klank("gak", "dier", "de gans", keer=2)
def _(r):
    def k(d, h): return filter_(stem(np.where(np.linspace(0, 1, n_(d)) < 0.35, 1, 1.45) * glij(d, h, h * 1.05, h * 0.9), [(0, (600, 1250, 2500)), (0.35, (820, 1550, 2600)), (1, (650, 1350, 2500))], schor=0.25, r=r, val=-4), 'high', 350) * bol(d, 0.07, 0.3)
    h = r.uniform(250, 285)
    return rij(0.62, (k(0.22, h), 0), (k(0.26, h * 1.03), 0.29, 0.9))
@klank("snuif", "dier", "snuffelen (konijn, egel)")
def _(r): return rij(0.75, *[(ruisglij(0.1, r, glij(0.1, 1300, 2300), 0.5) * bol(0.1, 0.3, 0.5), t0, s) for t0, s in ((0, .7), (.15, .9), (.3, .7), (.52, 1))])
@klank("kef", "dier", "de vos")
def _(r): return rij(0.5, *[(stem(glij(0.13, 520, 760, 480), [(0, (500, 1500, 2700)), (0.4, (900, 1700, 2900)), (1, (600, 1300, 2600))], schor=0.4, r=r, val=-5) * bol(0.13, 0.1, 0.5), t0, s) for t0, s in ((0, .8), (.17, 1), (.34, .8))])
@klank("tjilp", "dier", "een jong vogeltje", keer=2)
def _(r):
    uit = np.zeros(n_(0.6)); t = 0.0; h = r.uniform(1950, 2350)
    for i in range(int(r.integers(2, 5))): d = r.uniform(0.05, 0.09); leg(uit, toon(glij(d, h * r.uniform(0.85, 1), h * r.uniform(1.15, 1.35), h * r.uniform(0.8, 1)), (1, 0.12)) * bol(d, 0.2, 0.5), t, r.uniform(0.7, 1)); t += d + r.uniform(0.03, 0.06)
    return uit
@klank("vogel", "ver", "een vogel fluit in de verte", keer=3)
def _(r):
    uit = np.zeros(n_(1.2)); t = 0.0; trap = [1568, 1760, 1976, 2349, 2637]
    for i in range(int(r.integers(4, 7))):
        d = r.uniform(0.07, 0.2); h = trap[int(r.integers(0, 5))]
        leg(uit, toon(glij(d, h, h * r.uniform(0.94, 1.12), h * r.uniform(0.9, 1.06)) * (1 + 0.02 * np.sin(2 * np.pi * 26 * np.arange(n_(d)) / HZ) * (r.random() < 0.4)), (1, 0.06)) * bol(d, 0.2, 0.4), t, r.uniform(0.6, 1)); t += d + r.uniform(0.02, 0.07)
    return galm(uit, 0.35, 0.9)
@klank("koekoek", "ver", "een koekoek in de verte")
def _(r): return galm(rij(1.0, (toon(glij(0.2, 690, 698, 680), (1, 0.08)) * bol(0.2, 0.15, 0.4), 0), (toon(glij(0.34, 560, 554, 545), (1, 0.08)) * bol(0.34, 0.1, 0.5), 0.32, 0.9)), 0.35, 0.9)
@klank("uil", "ver", "een uil in de nacht")
def _(r): return galm(rij(1.7, (toon(glij(0.35, 370, 392, 370), (1, 0.12, 0.05)) * bol(0.35, 0.25, 0.4), 0, 0.8), (toon(glij(0.1, 380, 385)) * bol(0.1, 0.3, 0.4), 0.62, 0.5), (toon(glij(0.8, 370, 400, 352) * (1 + 0.015 * np.sin(2 * np.pi * 7 * np.arange(n_(0.8)) / HZ)), (1, 0.12, 0.05)) * bol(0.8, 0.15, 0.6), 0.8)), 0.3, 1.0)
@klank("meeuw", "ver", "een meeuw boven zee", keer=2)
def _(r):
    uit = np.zeros(n_(1.3)); t = 0.0; h = r.uniform(900, 1080)
    for i in range(3): d = 0.32 - 0.05 * i; leg(uit, stem(glij(d, (0, h * 0.8), (0.2, h * 1.25), (1, h * 0.85)), [(0, (1100, 2100, 3300)), (1, (1300, 2400, 3300))], val=-5, breed=2.5) * bol(d, 0.12, 0.5), t, 1 - 0.15 * i); t += d + 0.07
    return galm(uit, 0.3, 0.9)
@klank("bij", "dier", "een bij zoemt voorbij")
def _(r):
    d = 1.0; t = np.arange(n_(d)) / HZ; f = glij(d, 205, 235, 222, 190) * (1 + 0.02 * np.sin(2 * np.pi * 11 * t))
    return filter_(toon(f, [1 / k ** 0.8 for k in range(1, 18)]), 'band', [230, 2600]) * bol(d, 0.4, 0.45) * (0.8 + 0.2 * np.sin(2 * np.pi * 17 * t))
@klank("krekel", "ver", "een krekel", keer=2)
def _(r):
    uit = np.zeros(n_(0.6)); h = r.uniform(2700, 3000)
    for t0, s in ((0, 1), (0.3, 0.9)):
        for i in range(3): leg(uit, toon(np.full(n_(0.03), h)) * bol(0.03, 0.45, 0.5), t0 + 0.042 * i, s)
    return filter_(galm(uit, 0.4, 0.7), 'low', 3200, 1)
@klank("giechel", "dier", "een dier giechelt", keer=2)
def _(r):
    uit = np.zeros(n_(0.95)); t = 0.0; h = r.uniform(520, 610)
    for i in range(6): d = 0.085; leg(uit, stem(glij(d, h * 1.12, h * 0.95), [(0, (380, 2100, 3000)), (1, (450, 1900, 2900))], schor=0.25, r=r, val=-8) * bol(d, 0.2, 0.5), t, 0.75 + 0.25 * (i % 2)); t += r.uniform(0.115, 0.14); h *= r.uniform(0.94, 1.03)
    return uit
@klank("lach", "dier", "een dier lacht hard")
def _(r):
    uit = np.zeros(n_(1.2)); h = 340
    for i in range(6): leg(uit, stem(glij(0.13, h * 1.2, h * 0.9), [(0, (700, 1300, 2700)), (1, (800, 1250, 2700))], schor=0.35, r=r, val=-7) * bol(0.13, 0.12, 0.55), 0.175 * i, 1 - 0.06 * i); h *= 0.955
    return uit
@klank("gaap", "dier", "een dier gaapt")
def _(r): d = 1.15; return stem(glij(d, (0, 300), (0.3, 430), (1, 190)), [(0, (380, 1000, 2500)), (0.35, (820, 1200, 2700)), (1, (380, 800, 2400))], schor=0.35, r=r, tril=0.01, val=-9) * bol(d, 0.3, 0.5)
@klank("snurk", "dier", "een dier snurkt")
def _(r):
    t = np.arange(n_(0.65)) / HZ
    a = ruis(0.65, r, 150, 1100, -3) * (0.5 + 0.5 * np.sin(2 * np.pi * 31 * t)) ** 2 * bol(0.65, 0.4, 0.2); b = toon(glij(0.6, 620, 940, 520), (1, 0.1)) * bol(0.6, 0.3, 0.5) * 0.22 + 0.4 * ruisglij(0.6, r, glij(0.6, 1500, 900), 0.5) * bol(0.6, 0.3, 0.5)
    return rij(1.6, (a, 0), (b, 0.85))
@klank("nies", "dier", "een dier niest")
def _(r): return rij(0.95, (stem(glij(0.32, 340, 520), [(0, (700, 1200, 2600)), (1, (850, 1300, 2700))], schor=0.5, r=r) * bol(0.32, 0.5, 0.15), 0, 0.55), (ruis(0.28, r, 1800, 9000) * omhul(0.28, 0.006, 0.28), 0.45, 1.4), (stem(glij(0.22, 560, 300), [(0, (350, 2000, 2900)), (1, (350, 800, 2400))], schor=0.4, r=r) * omhul(0.22, 0.006), 0.46, 0.8))
@klank("hik", "dier", "een dier heeft de hik")
def _(r): return rij(0.3, (stem(glij(0.09, 390, 760), [(0, I), (1, (450, 1900, 2800))], val=-8) * bol(0.09, 0.15, 0.1), 0), (tikje(r, 0.012, 400, 3000), 0.09, 0.6), (toon(glij(0.05, 260, 180)) * omhul(0.05), 0.09, 0.4))
@klank("zucht", "dier", "een diepe zucht")
def _(r): d = 1.0; return ruisglij(d, r, glij(d, 1300, 900, 480), 0.6) * bol(d, 0.2, 0.65) + 0.5 * stem(glij(d, 260, 170), [(0, A), (1, O)], schor=0.8, r=r, val=-12) * bol(d, 0.25, 0.6) * 0.3
@klank("oei", "dier", "een dier schrikt")
def _(r): d = 0.4; return stem(glij(d, (0, 420), (0.35, 700), (1, 520)), [(0, (380, 800, 2500)), (0.5, (420, 1000, 2600)), (1, (330, 2100, 2900))], tril=0.01, val=-8) * bol(d, 0.12, 0.35)
@klank("hee", "dier", "een vrolijk roepje")
def _(r): d = 0.36; return stem(glij(d, (0, 430), (0.5, 560), (1, 690)), [(0, (550, 1800, 2700)), (1, (420, 2150, 2900))], tril=0.008, schor=0.1, r=r, val=-8) * bol(d, 0.12, 0.3)
@klank("vleugels", "dier", "een vogel fladdert op")
def _(r): return rij(0.8, *[(ruis(0.06, r, 250, 3000, -2) * bol(0.06, 0.4, 0.5), 0.068 * i, 1 - 0.07 * i) for i in range(11)])
@klank("hoeven", "dier", "getrippel van pootjes")
def _(r): return rij(0.75, *[(hout_(r.uniform(600, 760), 0.05, r), 0.085 * i + r.uniform(0, 0.01), r.uniform(0.6, 1)) for i in range(8)])

@klank("kukeleku", "dier", "de haan kraait")
def _(r):
    def k(d, *h): return stem(glij(d, *h), [(0, (600, 1500, 2800)), (0.5, (900, 1700, 3000)), (1, (650, 1400, 2800))], schor=0.3, r=r, val=-4) * bol(d, 0.1, 0.2)
    return rij(1.55, (k(0.16, 480, 560), 0, 0.8), (k(0.13, 560, 600), 0.2, 0.8), (k(0.2, 640, 720), 0.37, 0.9), (k(0.85, (0, 720), (0.2, 860), (0.6, 800), (1, 470)), 0.62))
@klank("bee", "dier", "een schaap")
def _(r): d = 0.85; return stem(glij(d, 330, 360, 300) * (1 + 0.07 * np.sin(2 * np.pi * 9.5 * np.arange(n_(d)) / HZ)), [(0, (450, 1500, 2500)), (0.15, (650, 1750, 2600)), (1, (600, 1650, 2500))], schor=0.15, r=r, val=-5) * bol(d, 0.08, 0.3)
@klank("ia", "dier", "een ezel balkt")
def _(r):
    i_ = lambda d: stem(glij(d, 560, 690), [(0, I), (1, I)], schor=0.6, r=r, val=-5) * bol(d, 0.2, 0.2); a_ = lambda d: stem(glij(d, 270, 235), [(0, A), (1, (700, 1150, 2500))], schor=0.6, r=r, val=-4) * bol(d, 0.1, 0.3)
    return rij(1.5, (i_(0.26), 0, 0.6), (a_(0.4), 0.27), (i_(0.24), 0.76, 0.5), (a_(0.45), 1.0, 0.85))
@klank("specht", "dier", "een specht roffelt")
def _(r):
    uit = np.zeros(n_(0.7))
    for i in range(12): leg(uit, hout_(690, 0.07, r), 0.05 * i, 0.55 + 0.45 * np.sin(np.pi * (i + 1) / 13))
    return galm(uit, 0.2, 0.6)
@klank("knaag", "dier", "kleine tandjes knagen")
def _(r):
    uit = np.zeros(n_(0.7))
    for i in range(12): leg(uit, ruisglij(0.035, r, glij(0.035, 1800, 3000), 0.5) * bol(0.035, 0.3, 0.5) + rij(0.035, (hout_(1350, 0.03, r), 0, 0.3)), 0.052 * i + 0.09 * (i > 5), r.uniform(0.6, 1))
    return uit
@klank("boer", "dier", "een dier laat een boertje")
def _(r): d = 0.42; t = np.arange(n_(d)) / HZ; return stem(glij(d, 105, 135, 88), [(0, (400, 900, 2300)), (0.4, (680, 1150, 2400)), (1, (420, 850, 2300))], schor=0.6, r=r, val=-5) * (0.6 + 0.4 * np.sin(2 * np.pi * 29 * t)) * bol(d, 0.1, 0.3)
@klank("zingt", "dier", "iemand neuriet een wijsje")
def _(r):
    uit = np.zeros(n_(1.7)); t = 0.0
    for m, l in ((64, .24), (60, .14), (67, .36), (69, .24), (67, .5)): h = 440 * 2 ** ((m - 69) / 12); leg(uit, stem(np.full(n_(l + 0.05), h), [(0, U_), (1, (380, 850, 2400))], tril=0.012, val=-12) * bol(l + 0.05, 0.15, 0.3), t); t += l
    return galm(uit, 0.2, 0.7)


# ================================================================== water, wind, bos, steen
@klank("plons", "natuur", "iets valt in het water")
def _(r):
    uit = np.zeros(n_(0.75)); leg(uit, ruis(0.5, r, 350, 5500, -3) * omhul(0.5, 0.012, 0.42), 0.01, 1.0); leg(uit, toon(glij(0.12, 420, 130), (1, 0.2)) * omhul(0.12, 0.003), 0, 0.8)
    for i in range(9): leg(uit, druppel_(r.uniform(420, 1300), r.uniform(0.04, 0.08)), 0.12 + r.uniform(0, 0.5), r.uniform(0.1, 0.4))
    return uit
@klank("plonsje", "natuur", "een klein plonsje", keer=2)
def _(r): return rij(0.35, (toon(glij(0.07, 700, 260), (1, 0.1)) * omhul(0.07, 0.002), 0, 0.6), (ruis(0.14, r, 900, 7000) * omhul(0.14, 0.004), 0, 0.6), (druppel_(r.uniform(700, 1000)), 0.08, 0.7), (druppel_(r.uniform(900, 1500), 0.05), 0.19, 0.35))
@klank("druppel", "natuur", "een druppel", keer=2)
def _(r): return galm(druppel_(r.uniform(820, 1500), 0.08, 1.6), 0.3, 0.8)
@klank("golf", "natuur", "een golfje rolt uit")
def _(r): d = 1.8; return ruisglij(d, r, glij(d, 500, 1500, 2600, 1500), 0.9) * bol(d, 0.35, 0.6)
@klank("spetter", "natuur", "spetters", keer=2)
def _(r):
    uit = np.zeros(n_(0.45))
    for i in range(16): leg(uit, druppel_(r.uniform(900, 2800), 0.035) + 0.5 * rij(0.035, (tikje(r, 0.02, 1500), 0)), abs(r.normal(0, 0.15)), r.uniform(0.2, 1))
    return uit
@klank("roeispaan", "natuur", "een roeispaan trekt door het water")
def _(r):
    uit = np.zeros(n_(1.0)); leg(uit, ruisglij(0.6, r, glij(0.6, 500, 1300, 700), 0.7) * bol(0.6, 0.25, 0.6), 0.08); leg(uit, hout_(240, 0.1, r), 0, 0.5)
    for i in range(7): leg(uit, druppel_(r.uniform(500, 1200)), 0.55 + r.uniform(0, 0.35), r.uniform(0.15, 0.4))
    return uit
@klank("ritsel", "natuur", "iets beweegt in het riet", keer=2)
def _(r):
    uit = np.zeros(n_(0.6))
    for i in range(20): d = r.uniform(0.03, 0.08); leg(uit, ruisglij(d, r, glij(d, r.uniform(2200, 4500), r.uniform(3000, 6000)), 0.6) * bol(d, 0.3, 0.6), r.uniform(0, 0.5), r.uniform(0.2, 1))
    return uit
@klank("blaadjes", "natuur", "blaadjes dwarrelen neer")
def _(r):
    uit = np.zeros(n_(1.1))
    for i in range(26): d = r.uniform(0.03, 0.09); leg(uit, ruisglij(d, r, glij(d, r.uniform(2500, 5500), r.uniform(2000, 4500)), 0.5) * bol(d, 0.2, 0.7), 1.0 * r.beta(1.3, 2.2), r.uniform(0.1, 0.8))
    return uit
@klank("windvlaag", "natuur", "een windvlaag")
def _(r): d = 1.7; return (ruisglij(d, r, glij(d, 330, 780, 520, 300), 0.45) + 0.3 * ruisglij(d, r, glij(d, 900, 2000, 1200, 700), 0.6)) * bol(d, 0.4, 0.5)
@klank("rommel", "natuur", "het rommelt in de verte")
def _(r): d = 1.7; return filter_(ruis(d, r, 80, 750, -3), 'low', 900) * bol(d, 0.15, 0.7) * (0.7 + 0.3 * np.interp(np.linspace(0, 1, n_(d)), np.linspace(0, 1, 12), r.uniform(-1, 1, 12)))
@klank("steen", "natuur", "een kei rolt")
def _(r):
    uit = np.zeros(n_(0.8)); t, w = 0.0, 0.09
    for i in range(9): h = r.uniform(300, 520); leg(uit, staven(0.08, [(h, 1, 0.06), (h * 2.3, 0.7, 0.04), (h * 4.4, 0.4, 0.02)]) + rij(0.08, (tikje(r, 0.012, 300, 4000), 0, 0.8)), t, 0.9 ** i * r.uniform(0.6, 1)); t += w * r.uniform(0.8, 1.2)
    return uit
@klank("grind", "natuur", "zand of grind schuift")
def _(r):
    uit = 0.3 * ruis(0.7, r, 800, 6000) * bol(0.7, 0.2, 0.6)
    for i in range(50): leg(uit, tikje(r, 0.012, 900, 7000), 0.62 * r.beta(1.2, 2), r.uniform(0.1, 0.7))
    return uit
@klank("knisper", "ver", "een blok hout knettert", keer=2)
def _(r):
    uit = np.zeros(n_(0.35))
    for i in range(int(r.integers(3, 8))): leg(uit, tikje(r, r.uniform(0.006, 0.02), 600, 4000), 0.3 * r.random() ** 1.5, r.uniform(0.2, 1))
    return filter_(uit, 'low', 2200, 1)
@klank("kristal", "natuur", "een glinstersteen klinkt")
def _(r): return galm(staven(1.1, [(1319, 1, 1.0), (1319 * 1.5, 0.6, 0.9), (1319 * 2.98, 0.3, 0.5), (1319 * 4.2, 0.12, 0.3)], 0.006), 0.35, 1.0)
@klank("sneeuwbal", "natuur", "een sneeuwbal: pats")
def _(r): return rij(0.35, (ruisglij(0.14, r, glij(0.14, 1500, 800), 0.4) * bol(0.14, 0.6, 0.3), 0, 0.4), (ruis(0.14, r, 250, 3800, -2) * omhul(0.14, 0.002, 0.14), 0.14, 1.4), (toon(glij(0.08, 180, 90)) * omhul(0.08), 0.14, 0.6))

# ================================================================== iets eigens van een plek: af en toe, heel zacht (plekken.py)
@klank("buizenpost", "ver", "postkantoor: ergens in de muur schiet een brief door de buis, en ploft in een bak")
def _(r): d = 1.7; return galm(rij(2.3, (ruisglij(d, r, glij(d, (0, 420), (0.55, 1050), (1, 620)), 0.35) * bol(d, 0.55, 0.2), 0, 0.8), (toon(glij(0.12, 240, 130), (1, 0.4, 0.2)) * omhul(0.12, 0.004), 1.72, 0.9), (ruis(0.16, r, 400, 2400, -2) * omhul(0.16, 0.004), 1.72, 0.9), (LIJST["ritsel"][3](r), 1.8, 0.25)), 0.25, 0.6)
@klank("knikker", "ver", "zolder: een knikker rolt over de planken en komt tot rust")
def _(r):
    d = 2.6; uit = ruisglij(d, r, glij(d, 950, 760, 480), 0.5) * lijn(d, (0, 0.2), (0.08, 0.8), (0.6, 0.45), (1, 0)) * 0.6; t = 0.05; w = 0.16
    while t < 2.4: leg(uit, hout_(r.uniform(560, 700), 0.06, r), t, 0.55 * (1 - t / 2.9)); t += w * r.uniform(0.85, 1.15); w *= 1.17
    return galm(rij(3.0, (uit, 0), (hout_(420, 0.12, r), 2.62, 0.5)), 0.2, 0.5)
@klank("antwoord", "ver", "grot: een druppel valt, diep beneden valt er een terug, en iemand giechelt")
def _(r): return galm(rij(4.2, (druppel_(980, 0.09, 1.5), 0, 1.0), (druppel_(610, 0.12, 1.4), 1.15, 0.6), (filter_(LIJST["giechel"][3](r), 'low', 1300), 2.5, 0.13)), 1.1, 1.8, 2400)
@klank("verre_hoorn", "ver", "vuurtoren: een schip in de verte groet, en een ander groet terug")
def _(r):
    def h_(hz, d): return koper(glij(d, (0, hz * 0.96), (0.12, hz), (1, hz * 0.99)), d, 0.2) * bol(d, 0.25, 0.4)
    return filter_(galm(rij(4.4, (h_(233, 1.3), 0, 0.8), (h_(311, 0.9), 2.6, 0.42)), 0.7, 1.8, 1500), 'low', 1300, 1)
@klank("kikkerpraat", "ver", "moeras: een kikker vraagt iets, een andere denkt na en zegt ja, plons")
def _(r):
    k = LIJST["kwaak"][3]; hoger = signal.resample_poly(k(r), 4, 5)
    return galm(rij(3.6, (k(r), 0, 0.8), (hoger, 1.7, 0.6), (LIJST["plonsje"][3](r), 2.9, 0.5)), 0.4, 0.9)

# ================================================================== stappen
def stap_(r, d, laag, hoog, tik=None, korrel=0, helling=0.0, bas=0.4):
    uit = ruis(d, r, laag, hoog, helling) * bol(d, 0.15, 0.7)
    uit = rij(d + 0.02, (uit, 0, 0.6), (toon(glij(0.07, r.uniform(120, 150), 75)) * omhul(0.07, 0.004), 0, bas))
    for i in range(korrel): leg(uit, tikje(r, 0.01, laag, hoog), d * r.beta(1.5, 2), r.uniform(0.2, 0.9))
    if tik is not None: leg(uit, tik, 0)
    return uit
@klank("stap_gras", "stap", "stap op gras", keer=2)
def _(r): return stap_(r, 0.15, 700, 5500, korrel=7, helling=-2)
@klank("stap_hout", "stap", "stap op hout", keer=2)
def _(r): h = r.uniform(175, 215); return stap_(r, 0.05, 300, 2500, tik=staven(0.15, [(h, 1.1, 0.13), (h * 2.1, 0.6, 0.08), (h * 3.9, 0.3, 0.04)]))
@klank("stap_steen", "stap", "stap op steen", keer=2)
def _(r): h = r.uniform(900, 1150); return stap_(r, 0.045, 700, 6500, tik=staven(0.05, [(h, 0.4, 0.03), (h * 1.9, 0.3, 0.02)]), korrel=2)
@klank("stap_zand", "stap", "stap op zand", keer=2)
def _(r): return stap_(r, 0.2, 1300, 7500, korrel=12, helling=-1, bas=0.25)
@klank("stap_sneeuw", "stap", "stap in de sneeuw", keer=2)
def _(r):
    d = 0.22; x = stap_(r, d, 900, 4500, korrel=26, helling=-2, bas=0.3); m = len(x)
    return x * (0.65 + 0.35 * np.sin(2 * np.pi * r.uniform(48, 60) * np.arange(m) / HZ))
@klank("stap_water", "stap", "stap in een plas", keer=2)
def _(r): return stap_(r, 0.18, 600, 6000, tik=rij(0.2, (druppel_(r.uniform(420, 640), 0.07), 0.03, 0.6), (druppel_(r.uniform(700, 1100), 0.05), 0.11, 0.35)), helling=-2)
@klank("stap_blad", "stap", "stap op droge blaadjes", keer=2)
def _(r): return stap_(r, 0.18, 1800, 9000, korrel=20, bas=0.25)
