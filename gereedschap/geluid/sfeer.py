# SPDX-License-Identifier: GPL-3.0-or-later
"""De sfeerlagen: het geluid van een plek, zacht en zonder iets dat opvalt: geen toon, geen ritme, niets schels (keur.py meet dat).
Losse vogels, druppels en meeuwen strooit het spel er zelf overheen, telkens anders (plekken.py).

Een laag duurt `ronde` + LAP seconden. De eerste en laatste LAP seconden zwellen aan en af; het spel begint elke `ronde`
seconden opnieuw, zodat eind en begin over elkaar liggen. Het geruis is op beide plekken anders, dus samen blijft het even
hard, ook als de volgende ronde een paar beelden te laat begint: een naad is er dan niet. Hoe meer er te herkennen valt, hoe
langer de ronde. Tikken die precies een keer moeten klinken (de klok) geeft een laag apart terug: die zwellen niet mee.
"""
from klank import *
from scipy.interpolate import PchipInterpolator
import effecten as F

LAP = 1.5
LUID = -24.0
LIJST = {}          # naam -> (uitleg, ronde in s, functie van toeval en duur, LUFS)

def laag(naam, uitleg, ronde=9.0, zachter=0.0, pak=None):
    if pak: PAK["sfeer/" + naam] = pak
    def zet(f): LIJST[naam] = (uitleg, ronde, f, LUID - zachter); return f
    return zet

def maak(naam):
    _, ronde, f, doel = LIJST[naam]; D = ronde + LAP
    x = f(toeval('sfeer_' + naam), D); x, los = x if isinstance(x, tuple) else (x, None)
    dak = lambda y: filter_(filter_(filter_(y[:n_(D)], 'high', 120), 'low', 3200, 1), 'low', 7000)      # het hoog is er wel, maar ver weg
    x = dak(x); schaal = 0.1 / (np.sqrt(np.mean(x * x)) + 1e-9); x = begrens(x * schaal, 0.4)
    n = n_(LAP); boog = np.sin(np.linspace(0, np.pi / 2, n)); hel = x.copy(); hel[:n] *= boog; hel[-n:] *= boog[::-1]
    if los is not None: los = dak(los) * schaal; x = x + los; hel = hel + los
    return hel * 10 ** ((doel - luid(x)) / 20)

def traag(r, D, laag_, hoog_, per=1.6):
    """Een kromme die rustig heen en weer zwerft; ongeveer een nieuwe waarde per `per` seconden."""
    k = int(D / per) + 3
    return PchipInterpolator(np.linspace(0, 1, k), r.uniform(laag_, hoog_, k))(np.linspace(0, 1, n_(D)))

def strooi(uit, r, per_s, maakt, laag_=0.2, hoog_=1.0):
    D = len(uit) / HZ; t = r.exponential(1 / per_s)
    while t < D: leg(uit, maakt(), t, r.uniform(laag_, hoog_)); t += r.exponential(1 / per_s)
    return uit

def geroezemoes(r, D, stemmen):
    """Stemmen in de verte: niemand zegt een woord."""
    uit = np.zeros(n_(D)); mond = [A, E_, O, U_, (450, 1700, 2500), (620, 1100, 2500)]
    for _ in range(stemmen):
        h = r.uniform(140, 300); t = r.uniform(0, 2.5); s = r.uniform(0.4, 1)
        while t < D:
            for _ in range(int(r.integers(2, 7))):
                d = r.uniform(0.12, 0.28); a, b = r.integers(0, 6, 2)
                leg(uit, stem(glij(d, h * r.uniform(0.92, 1.15), h * r.uniform(0.88, 1.08)), [(0, mond[a]), (1, mond[b])], val=-9) * bol(d, 0.35, 0.45), t, s); t += d * 0.95
            t += r.uniform(0.5, 2.8)
    uit = filter_(galm(uit, 1.4, 1.2, 1800, 0), 'low', 1200, 1)
    return uit / np.std(uit) * 0.1

def krekels(r, D, hoeveel=4):
    """Ver weg, elk op zijn eigen tijd; geen vast patroon."""
    uit = np.zeros(n_(D))
    for _ in range(hoeveel):
        h = r.uniform(2350, 3000); t = r.uniform(0, 1.5); s = r.uniform(0.3, 1)
        while t < D:
            for i in range(int(r.integers(2, 6))): leg(uit, toon(np.full(n_(0.03), h * r.uniform(0.985, 1.015))) * bol(0.03, 0.45, 0.5), t, s * r.uniform(0.5, 1)); t += r.uniform(0.038, 0.05)
            t += r.uniform(0.6, 3.2)
    return galm(uit, 0.5, 0.6, 3500, 0)

def kamer(r, D): return ruis(D, r, 220, 900, -4) * traag(r, D, 0.7, 1, 2)

# Het laatste getal bij @laag: zoveel dB zachter dan de andere. Waar bijna niets gebeurt hoeft er alleen maar lucht te zijn.
@laag("bos", "blaadjes die zacht bewegen", 13.0)
def _(r, D):
    uit = 0.4 * ruis(D, r, 350, 2400, -4) * traag(r, D, 0.5, 1); vlaag = traag(r, D, 0.0, 1, 1.5) ** 2; t = 0.0
    while t < D - 0.2:
        d = r.uniform(0.04, 0.16); h = r.uniform(1100, 2900); leg(uit, ruisglij(d, r, glij(d, h, h * r.uniform(0.7, 1.4)), 0.7) * bol(d, 0.4, 0.55), t, (0.12 + 0.6 * vlaag[n_(t)]) * r.uniform(0.3, 1)); t += r.exponential(0.035)
    return uit
@laag("beek", "een beekje in het bos", 13.0)
def _(r, D):
    uit = 0.22 * ruis(D, r, 350, 1900, -3) * traag(r, D, 0.7, 1, 0.9)
    strooi(uit, r, 26, lambda: F.druppel_(r.uniform(380, 1300), r.uniform(0.03, 0.09), 1.35), 0.02, 0.2)
    return strooi(uit, r, 3, lambda: ruisglij(0.4, r, glij(0.4, 500, 900, 600), 0.5) * bol(0.4, 0.4, 0.5), 0.1, 0.4)
@laag("water", "water dat kabbelt", 15.0)
def _(r, D):
    uit = 0.13 * ruis(D, r, 250, 1100, -4) * traag(r, D, 0.6, 1, 1.3)
    strooi(uit, r, 1.5, lambda: ruisglij(0.8, r, glij(0.8, 380, r.uniform(650, 900), 460), 0.5) * bol(0.8, 0.45, 0.5), 0.12, 0.6)
    return strooi(uit, r, 4, lambda: F.druppel_(r.uniform(320, 820), r.uniform(0.05, 0.11), 1.4), 0.03, 0.16)
def golven(r, D):
    uit = 0.4 * ruis(D, r, 220, 1000, -3) * traag(r, D, 0.8, 1, 2.5)
    for t0, s in ((-3.4, .7), (0.6, .95), (7.0, .75), (12.6, .7)):                 # de laatste is de eerste van de volgende ronde
        d = 8.0; leg(uit, ruisglij(d, r, glij(d, (0, 380), (0.45, 1050), (0.58, 1350), (1, 650)), 1.0) * lijn(d, (0, 0), (0.3, 0.35), (0.5, 1), (0.65, 0.65), (1, 0)), t0, 0.85 * s)
    return uit
@laag("zee", "de zee, een eind weg", 16.0)
def _(r, D): return golven(r, D)
@laag("zee_ver", "de zee van binnen gehoord, achter glas", 16.0, 3.0)
def _(r, D): return filter_(golven(r, D), 'low', 800, 2)
@laag("wind", "wind in de verte", 13.0, 1.0)
def _(r, D): return ruisglij(D, r, np.exp(traag(r, D, np.log(330), np.log(640), 2.2)), 0.6) * traag(r, D, 0.4, 1, 2) + 0.25 * ruis(D, r, 600, 2400, -4) * traag(r, D, 0.1, 1, 1.5)
@laag("weide", "gras en verre velden", 11.0, 4.0)
def _(r, D): return 0.6 * ruis(D, r, 300, 1900, -4) * traag(r, D, 0.5, 1, 1.4) + 0.2 * ruis(D, r, 1200, 3600, -3) * traag(r, D, 0.0, 1) ** 2
@laag("bijen", "gras, en af en toe een bij van bloem naar bloem", 15.0, 2.0)
def _(r, D):
    uit = 0.3 * ruis(D, r, 300, 1900, -4) * traag(r, D, 0.6, 1, 2)
    def zoem():
        d = r.uniform(0.8, 2.4); h = r.uniform(185, 235); t = np.arange(n_(d)) / HZ
        f = h * np.exp(uniform_filter1d(r.normal(size=n_(d)), 4000) * 2.0) * (1 + 0.015 * np.sin(2 * np.pi * 9 * t))
        return filter_(toon(f, [1 / k for k in range(1, 12)]), 'band', [250, 1300], 1) * bol(d, 0.45, 0.5)
    return strooi(uit, r, 0.55, zoem, 0.06, 0.22)
@laag("binnen", "een stille houten kamer; buiten gaat het leven door", 11.0, 5.0)
def _(r, D): return strooi(kamer(r, D), r, 0.35, lambda: filter_(F.LIJST["krak"][3](r), 'low', 900, 1), 0.1, 0.3)
@laag("vuur", "een vuurtje in de oven", 15.0, 1.0)
def _(r, D):
    knap = np.zeros(n_(D)); strooi(knap, r, 9, lambda: F.tikje(r, r.uniform(0.004, 0.016), 450, 2600), 0.05, 0.5); strooi(knap, r, 0.5, lambda: F.LIJST["knisper"][3](r), 0.3, 0.8)
    return 0.4 * ruis(D, r, 160, 800, -4) * traag(r, D, 0.6, 1, 0.5) + filter_(knap, 'low', 2400, 1)
@laag("klok", "een klok aan de muur, zacht en langzaam", 12.0, 3.0)
def _(r, D):
    los = np.zeros(n_(D))
    for i in range(12): leg(los, galm(filter_(F.hout_((620, 520)[i % 2], 0.07, r), 'low', 1500, 1), 0.5, 0.4, 1500), 0.75 + i, 0.42 * r.uniform(0.85, 1))
    return 0.3 * kamer(r, D), los
@laag("markt", "geroezemoes op het plein, een eind weg", 17.0)
def _(r, D): return geroezemoes(r, D, 14) + 0.12 * ruis(D, r, 200, 1100, -4)
@laag("grot", "een holle ruimte, en hier en daar een druppel", 17.0, 2.0)
def _(r, D):
    drup = np.zeros(n_(D)); strooi(drup, r, 0.5, lambda: F.druppel_(r.uniform(520, 1150), 0.09, 1.35), 0.2, 0.7)
    return 0.5 * galm(drup, 1.6, 2.4, 1800, 0) + 0.25 * ruisglij(D, r, np.exp(traag(r, D, np.log(280), np.log(480), 2.5)), 0.7) * traag(r, D, 0.7, 1, 2.5)
@laag("nacht", "de nacht, met krekels in de verte", 14.0, 3.0)
def _(r, D): return 0.7 * ruis(D, r, 220, 1300, -4) * traag(r, D, 0.6, 1, 2) + 0.17 * krekels(r, D)
@laag("moeras", "stil water, een luchtbel, een krekel heel ver", 16.0, 2.0)
def _(r, D):
    uit = 0.4 * ruis(D, r, 220, 1100, -4) * traag(r, D, 0.6, 1, 2) + 0.06 * krekels(r, D, 2)
    strooi(uit, r, 0.5, lambda: ruisglij(1.0, r, glij(1.0, 350, 600, 400), 0.5) * bol(1.0, 0.45, 0.5), 0.1, 0.35)
    return strooi(uit, r, 1.1, lambda: F.druppel_(r.uniform(280, 480), r.uniform(0.09, 0.16), 1.5), 0.06, 0.28)
@laag("kermis", "stemmen op de kermis, een eind weg", 16.0)
def _(r, D):
    ver = np.zeros(n_(D)); strooi(ver, r, 0.5, lambda: F.hout_(r.uniform(300, 700), 0.09, r), 0.1, 0.35); strooi(ver, r, 0.2, lambda: F.LIJST["giechel"][3](r), 0.1, 0.25)
    return geroezemoes(r, D, 11) + 0.12 * ruis(D, r, 200, 1100, -4) + 0.35 * filter_(galm(ver, 1.2, 1.2, 1600, 0), 'low', 1200, 1)
@laag("trein", "een klein station: stemmen, en een locomotief die zucht", 15.0, 1.0)
def _(r, D):
    uit = 0.6 * geroezemoes(r, D, 5) + 0.16 * ruis(D, r, 200, 1100, -4)
    for t0, s in ((2.5, 0.32), (10.4, 0.2)): leg(uit, ruis(3.4, r, 500, 2800, -4) * bol(3.4, 0.35, 0.6), t0, s)
    return uit
@laag("molen", "in de molen: de wieken gaan langs, het hout leeft", 16.0, 2.0)
def _(r, D):
    uit = 0.2 * kamer(r, D); t = -0.8
    while t < D: d = r.uniform(1.7, 2.3); leg(uit, ruisglij(d, r, glij(d, 300, r.uniform(480, 620), 320), 0.6) * bol(d, 0.5, 0.5), t, r.uniform(0.25, 0.5)); t += r.uniform(1.7, 2.9)
    return strooi(uit, r, 0.4, lambda: filter_(F.LIJST["krak"][3](r), 'low', 1300, 1), 0.06, 0.22)
@laag("sneeuw", "sneeuw dempt alles", 9.0, 6.0)
def _(r, D): return ruis(D, r, 280, 1200, -4) * traag(r, D, 0.6, 1, 2)
@laag("regen", "regen op de bladeren", 9.0)
def _(r, D): return strooi(0.4 * ruis(D, r, 500, 3000, -3) * traag(r, D, 0.8, 1), r, 40, lambda: F.tikje(r, 0.008, 700, 3000), 0.05, 0.4)
