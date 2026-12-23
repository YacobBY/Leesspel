#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Waar op de herfstkaart blad zit, voor de kleur van de herfst (schermen/kaart/kaart.gd):  gereedschap/spel/kaartblad.py [kaart_afl2]
Leest spel/jaargetijden/herfst/kaart/kaart.png, maakt spel/jaargetijden/blad/kaart/kaart.png. Opnieuw draaien als de kaart opnieuw gebakken is.
Met de naam van de kaart van een aflevering: beeld/<naam>.png (die is altijd herfst) -> beeld/<naam>.blad.png.
Blad = een kleur uit de rijen van gereedschap/kunst/kern/jaargetijde.gd (GOUD ORANJE ROOD GEELGROEN), in een vlek van minstens VLEK pixels."""
import os
import sys
import numpy as np
from PIL import Image
S = os.path.realpath(os.path.join(os.path.dirname(__file__), '../../spel')) + '/'
RIJ = '''fff0b4 fbde8c f4c76c e3aa58 c38a50 9c6c4c 7a5548 ffe2a0 fbc67c f0a666 db855a bc6a55 985553 77474e ffcfa6 f6ab84 e6866c cb665a a75154 844450 693b4b
f0eda6 dfdd8c c8ca7a aeb56e 909e68 738561 5b6d5b'''.split()
VLEK = 45
EIGEN = sys.argv[1] if len(sys.argv) > 1 else ''
h, z = (np.array(Image.open(S + f).convert('RGBA')).astype(int) for f in ((f'beeld/{EIGEN}.png',) * 2 if EIGEN else ('jaargetijden/herfst/kaart/kaart.png', 'beeld/kaart.png')))
m = np.zeros(h.shape[:2], bool)
for c in RIJ: m |= np.abs(h[..., :3] - [int(c[i:i + 2], 16) for i in (0, 2, 4)]).max(-1) <= 1
m &= ((h[..., :3] != z[..., :3]).any(-1) | bool(EIGEN)) & (h[..., 3] > 127)
uit = np.zeros(h.shape, np.uint8); gehad = ~m
for y, x in zip(*np.nonzero(m)):                              # vlek voor vlek; losse streepjes zijn een lijn van iets anders
    if gehad[y, x]: continue
    rij, i = [(y, x)], 0; gehad[y, x] = True
    while i < len(rij):
        a, b = rij[i]; i += 1
        for p in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
            if 0 <= p[0] < m.shape[0] and 0 <= p[1] < m.shape[1] and not gehad[p]: gehad[p] = True; rij.append(p)
    if len(rij) >= VLEK: uit[tuple(np.array(rij).T)] = 255
os.makedirs(S + 'jaargetijden/blad/kaart', exist_ok=True)
Image.fromarray(uit).save(S + (f'beeld/{EIGEN}.blad.png' if EIGEN else 'jaargetijden/blad/kaart/kaart.png'), optimize=True)
print('kaartblad:', int((uit[..., 3] > 0).sum()), 'pixels')
