#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet de gemaakte Ogg-bestanden na, zoals ze in het spel klinken (dus na het inpakken), en tekent ze.

    keur.py [map voor de plaatjes]        laatste regel: GELUID GOED of GELUID FOUT; plaatjes in tmp/geluid/vel/

Meten zegt: geen klikken, geen gaten, even hard, niet te schel. Of het MOOI is, zegt alleen een mens: luister.html.
"""
import os, sys
from multiprocessing import Pool
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
import effecten, muziek, sfeer
from klank import *

HIER = os.path.dirname(os.path.abspath(__file__)); G = os.path.join(HIER, '../../spel/geluid')
VEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HIER, '../../tmp/geluid/vel')
db = lambda v: 20 * np.log10(np.abs(v) + 1e-9)
fouten = []
def eis(ja, tekst):
    if not ja: fouten.append(tekst)

def spec(ax, x, titel, fmax=10000):
    f, t, s = signal.spectrogram(x, HZ, 'hann', 1024, 768); s = 10 * np.log10(s + 1e-12); m = f <= fmax
    ax.imshow(s[m], origin='lower', aspect='auto', extent=(0, len(x) / HZ, 0, fmax / 1000), vmin=s.max() - 65, vmax=s.max(), cmap='magma')
    a = ax.twinx(); k = max(1, len(x) // 800); e = np.abs(x[:len(x) // k * k]).reshape(-1, k).max(1); a.plot(np.linspace(0, len(x) / HZ, len(e)), e, 'c', lw=0.6); a.set_ylim(0, 2.5); a.axis('off')
    ax.set_title(titel, fontsize=7, pad=2); ax.tick_params(labelsize=5, length=2)

def klikken(x):
    """Sprongen in de golf die er niet horen: een enkele tel waar de golf veel harder knikt dan vlak ervoor en erna."""
    d = np.abs(np.diff(x, 3)); om = uniform_filter1d(d, 441)
    return np.nonzero((d > 14 * om) & (d > 0.02))[0] / HZ

def achter_elkaar(delen, ronde, r, los=0.02):
    """Zoals het spel het doet: elke ronde een nieuwe start, tot 20 ms te laat."""
    uit = np.zeros(n_(ronde * len(delen) + 3)); t = 0.0; naden = []
    for x in delen: naden.append(t); leg(uit, x, t); t += ronde + r.uniform(0, los)
    return uit, naden[1:]

def lees_(p): return p, lees(os.path.join(G, p + '.ogg'))

if __name__ == '__main__':
    os.makedirs(VEL, exist_ok=True); r = toeval('keur')
    namen = [n if s[2] == 1 else '%s_%d' % (n, i + 1) for n, s in effecten.LIJST.items() for i in range(s[2])]
    namen += ['sfeer/' + n for n in sfeer.LIJST] + ['muziek/%s_%s' % (n, d) for n, s in muziek.STUKKEN.items() for d in s['delen']]
    with Pool() as p: X = dict(p.map(lees_, namen))
    print('bestanden: %d, samen %.2f MB' % (len(X), sum(os.path.getsize(os.path.join(G, n + '.ogg')) for n in X) / 1e6))
    eis(sum(os.path.getsize(os.path.join(G, n + '.ogg')) for n in X) < 2.5e6, 'samen meer dan 2,5 MB')
    for n, x in X.items():
        eis(np.abs(x).max() < 0.95, '%s: piek %.2f' % (n, np.abs(x).max())); eis(abs(x.mean()) < 0.003, n + ': niet rond nul')
        eis(abs(x[:2]).max() < 0.11 * np.abs(x).max() and abs(x[-20:]).max() < 0.02, n + ': begint of eindigt niet op nul')
    # ---- korte geluiden
    rij_ = []
    for n, (soort, _, keer, _) in effecten.LIJST.items():
        for i in range(keer):
            p = n if keer == 1 else '%s_%d' % (n, i + 1); x = X[p]; l = luid_kort(x); mist = l - effecten.LUIDHEID[soort]
            telefoon = luid_kort(filter_(x, 'high', 400, 4)) - l                    # wat een telefoonluidspreker ervan overlaat
            schel = 10 * np.log10(np.mean(filter_(x, 'band', [2800, 5200]) ** 2) / np.mean(x * x) + 1e-9); rij_.append((p, soort, mist, telefoon, schel, len(x) / HZ))
            eis(abs(mist) < 2, '%s: %.1f LUFS, bedoeld %.0f' % (p, l, effecten.LUIDHEID[soort])); eis(telefoon > -10, '%s: op een telefoon bijna niet te horen (%.0f dB)' % (p, telefoon))
            voor = np.nonzero(np.abs(x) > np.abs(x).max() * 0.05)[0][0] / HZ; eis(voor < 0.5, '%s: komt pas na %.2f s' % (p, voor))
    a = np.array([q[2] for q in rij_]); print('korte geluiden: %d; verschil met de bedoelde luidheid %.1f tot %.1f dB; lengte %.2f tot %.2f s' % (len(rij_), a.min(), a.max(), min(q[5] for q in rij_), max(q[5] for q in rij_)))
    print('  zwakst op een telefoon:', ', '.join('%s %.0f dB' % (q[0], q[3]) for q in sorted(rij_, key=lambda q: q[3])[:6]))
    print('  meeste kracht bij 3-5 kHz (schel?):', ', '.join('%s %.0f dB' % (q[0], q[4]) for q in sorted(rij_, key=lambda q: -q[4])[:8]))
    for soort in effecten.LUIDHEID:
        groep = [q[0] for q in rij_ if q[1] == soort]; k = 8; h = -(-len(groep) // k)
        fig, ax = plt.subplots(h, k, figsize=(k * 2, h * 1.35), squeeze=False)
        for b, n in zip(ax.flat, groep): spec(b, X[n], n)
        for b in ax.flat[len(groep):]: b.axis('off')
        fig.tight_layout(pad=0.3); fig.savefig('%s/effect_%s.png' % (VEL, soort), dpi=110); plt.close(fig)
    # ---- sfeer
    fig, ax = plt.subplots(len(sfeer.LIJST), 1, figsize=(13, 1.35 * len(sfeer.LIJST)))
    for b, n in zip(ax, sfeer.LIJST):
        x, naden = achter_elkaar([X['sfeer/' + n]] * 5, sfeer.RONDE, r); x = x[:n_(sfeer.RONDE * 5)]; v = luid_verloop(x, 0.4, 0.05); t = np.arange(len(v)) * 0.05 + 0.2
        bij = lambda s, e: np.concatenate([v[(t > d + s) & (t < d + e)] for d in naden])
        naad, midden = np.mean(bij(0.2, 1.3)), np.mean(v[(t > 3)]); knik = klikken(x); kl = [k for k in knik if min(abs(k - d) for d in naden) < 1.6]
        doel = sfeer.LIJST[n][1]; print('sfeer %-7s %.1f LUFS; bij de naad %+.1f dB; zachtste %.1f, hardste %.1f; knikken bij de naad: %d' % (n, luid(x), naad - midden, v[(t > 2)].min(), v[t > 2].max(), len(kl)))
        eis(abs(luid(x) - doel) < 1.5, 'sfeer %s: %.1f LUFS' % (n, luid(x))); eis(abs(naad - midden) < 3.0, 'sfeer %s: naad %.1f dB' % (n, naad - midden))
        spec(b, x, 'sfeer/%s, vijf ronden; naden bij %s' % (n, ' '.join('%.1f' % d for d in naden)))
        for d in naden: b.axvline(d, color='w', lw=0.5, ls=':')
    fig.tight_layout(pad=0.4); fig.savefig(VEL + '/sfeer.png', dpi=100); plt.close(fig)
    # ---- muziek
    fig, ax = plt.subplots(len(muziek.STUKKEN), 1, figsize=(15, 1.7 * len(muziek.STUKKEN))); L = {}
    for b, (n, s) in zip(ax, muziek.STUKKEN.items()):
        D = muziek.duur(n); delen = [X['muziek/%s_%s' % (n, d)] for d in s['delen']]; x, naden = achter_elkaar(delen + delen[:1], D, r); v = luid_verloop(x, 0.4, 0.05); t = np.arange(len(v)) * 0.05 + 0.2
        L[n] = luid(delen[0]); tel = luid(filter_(delen[0], 'high', 400, 4)) - L[n]; gat = min(v[(t > d - 0.5) & (t < d + 1)].min() for d in naden)
        print('muziek %-7s %s LUFS; ronde %.2f s; op een telefoon %.1f dB; stilste halve tel bij een naad %.1f; piek %.2f' % (n, ' '.join('%.1f' % luid(q) for q in delen), D, tel, gat, np.abs(x).max()))
        eis(gat > -42, 'muziek %s: gat bij de naad (%.0f)' % (n, gat)); eis(np.abs(x).max() < 0.95, 'muziek %s: te hard bij de overgang' % n)
        spec(b, x, 'muziek/%s: %s' % (n, ' '.join([*s['delen'], 'a'])), 6000)
        for d in naden: b.axvline(d, color='w', lw=0.6, ls=':')
    eis(max(L.values()) - min(L.values()) < 1.5, 'muziekstukken niet even hard'); fig.tight_layout(pad=0.4); fig.savefig(VEL + '/muziek.png', dpi=100)
    for f in fouten: print('FOUT', f)
    print('plaatjes: ' + os.path.relpath(VEL)); print('GELUID FOUT' if fouten else 'GELUID GOED'); sys.exit(bool(fouten))
