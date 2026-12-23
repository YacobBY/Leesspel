# SPDX-License-Identifier: GPL-3.0-or-later
"""De losse spelletjes: wat met het pakket `spelletjes` meekomt. Alleen de race maakt nieuw geluid; de stemmen van Haast, Vlug en Draf staan in FIGUUR in taal.py."""
from functools import partial
from klank import *
import effecten as F
from effecten import hout_

PAK_ = 'spelletjes'
klank = partial(F.klank, pak=PAK_)

@klank("hinnik", "dier", "het paard hinnikt van plezier: hoog, trillend, en dan omlaag")
def _(r):
    d = 0.95; t = np.arange(n_(d)) / HZ
    tril = 1 + 0.075 * np.sin(2 * np.pi * np.cumsum(np.interp(t, [0, 0.12, d], [6, 13, 9])) / HZ) * np.interp(t, [0, 0.12, d], [0.2, 1, 0.8])
    f = glij(d, (0, 620), (0.12, 1080), (0.35, 980), (0.75, 660), (1, 430)) * tril
    roep = stem(f, [(0, (650, 1500, 2600)), (0.4, (800, 1700, 2800)), (1, (520, 1200, 2400))], schor=0.35, r=r, val=-6) * (0.62 + 0.38 * np.sin(2 * np.pi * 11.5 * t)) * bol(d, 0.12, 0.35)
    snuif = ruis(0.22, r, 260, 2600, -3) * bol(0.22, 0.2, 0.6) * (0.6 + 0.4 * np.sin(2 * np.pi * 24 * np.arange(n_(0.22)) / HZ))
    return galm(rij(1.3, (roep, 0), (snuif, 0.98, 0.3)), 0.12, 0.5)

@klank("juich", "grap", "een klein publiek van vogels en kikkers juicht")
def _(r):
    uit = np.zeros(n_(1.7))
    for naam, keer, hard in (("kwaak", 7, 0.5), ("tjilp", 9, 0.42), ("vogel", 4, 0.38)):
        for _ in range(keer): leg(uit, F.LIJST[naam][3](r), 0.9 * r.beta(1.3, 1.6), hard * r.uniform(0.6, 1.1))
    for _ in range(26): leg(uit, hout_(r.uniform(700, 1150), 0.04, r), 0.15 + 1.1 * r.beta(1.4, 1.5), r.uniform(0.15, 0.4))          # pootjes die klappen
    hoera = sum(stem(glij(0.8, h, h * 1.35, h * 1.2), [(0, (450, 900, 2300)), (1, (750, 1250, 2500))], schor=0.3, r=r, val=-7) for h in (330, 415, 495)) * bol(0.8, 0.3, 0.5)
    leg(uit, hoera, 0.1, 0.16)
    return galm(uit, 0.25, 0.9)

PLEKKEN, WEER, ZONDER_TREIN = {}, {}, {}
