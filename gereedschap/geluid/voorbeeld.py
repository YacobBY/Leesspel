#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Korte voorbeelden van hoe een plek klinkt: de laag met een los geluidje erover, in de verhouding van het spel.

    voorbeeld.py <map> [dB]                       zes plekken, 8 s elk; dB = zoveel harder dan in het spel (gewoon 10: zo zacht als in het spel hoor je op een bureau weinig)
    voorbeeld.py <map> 0 stem.ogg [stem2.ogg]     hoe een dierenstem erboven klinkt, op de sterkte van het spel; de laag zakt onder de stem
"""
import sys
import effecten, plekken, sfeer
from klank import *
import os; G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../spel/geluid/')
ZES = {"bos": ("bosrand", "vogel_2", 3.0), "water": ("vijver", "kwaak_1", 3.6), "grot": ("grot", "druppel_1", 3.0), "markt": ("markt", "vogel_1", 3.4), "bakkerij": ("bakkerij", "knisper_1", 3.0), "nacht": ("sterrenwacht", "uil", 3.0)}

def laag(plek, d):
    n = plekken.PLEKKEN[plek]["sfeer"]; x = lees(G + 'sfeer/%s.ogg' % n); uit = np.zeros(n_(d + 4)); t = 0.0
    while t < d + 2: leg(uit, x, t); t += sfeer.LIJST[n][1]
    return uit[n_(1.5):n_(1.5 + d)] * 10 ** (plekken.IN_SPEL["sfeer"] / 20)

def los(bestand, lufs):
    naam = bestand.rstrip('0123456789').rstrip('_'); return lees(G + bestand + '.ogg') * 10 ** ((lufs - effecten.LUIDHEID[effecten.LIJST[naam][0]]) / 20)

def rand(x, op=0.5, af=0.8):
    x[:n_(op)] *= np.linspace(0, 1, n_(op)); x[-n_(af):] *= np.linspace(1, 0, n_(af)); return x

if __name__ == '__main__':
    doel = sys.argv[1]; erbij = float(sys.argv[2]) if len(sys.argv) > 2 else 10.0
    if len(sys.argv) > 3:
        uit = []
        for i, s in enumerate(sys.argv[3:]):
            st = lees(s); d = len(st) / HZ + 4.0; plek = ("vijver", "markt", "bosrand", "bakkerij")[i % 4]; t = np.arange(n_(d)) / HZ
            onder = np.interp(t, [0, 2.0, 2.35, 2.0 + len(st) / HZ, 3.0 + len(st) / HZ], [1, 1, 0.4, 0.4, 1]); x = laag(plek, d) * onder; leg(x, st, 2.0); uit.append(rand(x))
        schrijf(os.path.join(doel, 'met_stem.ogg'), np.concatenate(uit) * 10 ** (erbij / 20), 32000, 5)
    else:
        for naam, (plek, l, bij) in ZES.items():
            x = laag(plek, 8.0); leg(x, los(l, np.mean(plekken.LOS)), bij); x = rand(x) * 10 ** (erbij / 20); schrijf(os.path.join(doel, naam + '.ogg'), x, 32000, 5); print('%-9s %.1f LUFS, piek %.2f' % (naam, luid(x), np.abs(x).max()))
