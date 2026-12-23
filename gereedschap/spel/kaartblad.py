#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Waar op de herfstkaart blad zit, voor de kleur van de herfst (schermen/kaart/kaart.gd):  gereedschap/spel/kaartblad.py
Leest spel/jaargetijden/herfst/kaart/kaart.png, maakt spel/jaargetijden/blad/kaart/kaart.png. Opnieuw draaien als de kaart opnieuw gebakken is.
En voor elke kaart van een verhaal (gereedschap/kunst/onderdelen/kaarten.gd): als die met de herfst begint: beeld/kaart_afl<nr>.png -> beeld/kaart_afl<nr>.blad.png; van de plekken tellen daar alleen die met `blad`.
Blad = een kleur uit de rijen van gereedschap/kunst/kern/jaargetijde.gd (GOUD ORANJE ROOD GEELGROEN), in een vlek van minstens VLEK pixels."""
import glob
import json
import os
import numpy as np
from PIL import Image
S = os.path.realpath(os.path.join(os.path.dirname(__file__), '../../spel')) + '/'
RIJ = '''fff0b4 fbde8c f4c76c e3aa58 c38a50 9c6c4c 7a5548 ffe2a0 fbc67c f0a666 db855a bc6a55 985553 77474e ffcfa6 f6ab84 e6866c cb665a a75154 844450 693b4b
f0eda6 dfdd8c c8ca7a aeb56e 909e68 738561 5b6d5b'''.split()
VLEK = 45
beeld = lambda f: np.array(Image.open(S + f).convert('RGBA')).astype(int)

def blad(h, telt, naar):
    m = np.zeros(h.shape[:2], bool)
    for c in RIJ: m |= np.abs(h[..., :3] - [int(c[i:i + 2], 16) for i in (0, 2, 4)]).max(-1) <= 1
    m &= telt & (h[..., 3] > 127)
    uit = np.zeros(h.shape, np.uint8); gehad = ~m
    for y, x in zip(*np.nonzero(m)):                          # vlek voor vlek; losse streepjes zijn een lijn van iets anders
        if gehad[y, x]: continue
        rij, i = [(y, x)], 0; gehad[y, x] = True
        while i < len(rij):
            a, b = rij[i]; i += 1
            for p in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                if 0 <= p[0] < m.shape[0] and 0 <= p[1] < m.shape[1] and not gehad[p]: gehad[p] = True; rij.append(p)
        if len(rij) >= VLEK: uit[tuple(np.array(rij).T)] = 255
    os.makedirs(os.path.dirname(S + naar), exist_ok=True)
    Image.fromarray(uit).save(S + naar, optimize=True)
    print('kaartblad:', naar, int((uit[..., 3] > 0).sum()), 'pixels')

h = beeld('jaargetijden/herfst/kaart/kaart.png')
blad(h, (h[..., :3] != beeld('beeld/kaart.png')[..., :3]).any(-1), 'jaargetijden/blad/kaart/kaart.png')
for f in sorted(glob.glob(S + 'beeld/kaart_afl*.json')):
    k, naam = json.load(open(f)), os.path.basename(f)[:-5]
    if k['jaren'][0] != 'herfst': continue
    h = beeld(f'beeld/{naam}.png'); telt = np.zeros(h.shape[:2], bool)
    for id_, p in k['platen'].items():
        if id_ == 'dal' or k['plekken'].get(id_[5:], {}).get('blad'): telt[p['y']:p['y'] + p['h'], p['x']:p['x'] + p['b']] = True
    blad(h, telt, f'beeld/{naam}.blad.png')
