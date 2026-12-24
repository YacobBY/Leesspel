#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet de gemaakte Ogg-bestanden na, zoals ze in het spel klinken (dus na het inpakken), en tekent ze.

    keur.py [map voor de plaatjes]        laatste regel: GELUID GOED of GELUID FOUT; plaatjes in tmp/geluid/vel/

Meten zegt: geen klikken, geen gaten, even hard, niet te schel. En de regels voor een plek: er is geen muziek, de laag blijft ver onder
een dierenstem, er zit geen ritme, geen toon en geen uitschieter in, en losse geluidjes komen er nauwelijks boven. Of het MOOI is, en
of je hoort wat het moet zijn, zegt alleen een mens: luister.html.
"""
import os, sys
from multiprocessing import Pool
from scipy.ndimage import median_filter
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
import effecten, muziek, plekken, sfeer, maak
from klank import *

HIER = os.path.dirname(os.path.abspath(__file__)); G = os.path.join(HIER, '../../spel/geluid')
VEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HIER, '../../tmp/geluid/vel')
STEM = -20.0                    # LUFS van een pratend dier (taal.DOEL) en van een los woord (gereedschap/stemmen/stem.py)
TIKT = {'klok'}                 # de enige laag met een ritme: de eigenaar vroeg om een tikkende klok
db = lambda v: 20 * np.log10(np.abs(v) + 1e-9)
fouten = []
def eis(ja, tekst):
    if not ja: fouten.append(tekst)

def spec(ax, x, titel, fmax=10000):
    f, t, s = signal.spectrogram(x, HZ, 'hann', 1024, 768); s = 10 * np.log10(s + 1e-12); m = f <= fmax
    ax.imshow(s[m], origin='lower', aspect='auto', extent=(0, len(x) / HZ, 0, fmax / 1000), vmin=s.max() - 65, vmax=s.max(), cmap='magma')
    a = ax.twinx(); k = max(1, len(x) // 800); e = np.abs(x[:len(x) // k * k]).reshape(-1, k).max(1); a.plot(np.linspace(0, len(x) / HZ, len(e)), e, 'c', lw=0.6); a.set_ylim(0, 2.5); a.axis('off')
    ax.set_title(titel, fontsize=7, pad=2); ax.tick_params(labelsize=5, length=2)

def achter_elkaar(delen, ronde, r, los=0.02):
    """Zoals het spel het doet: elke ronde een nieuwe start, tot 20 ms te laat."""
    uit = np.zeros(n_(ronde * len(delen) + 3)); t = 0.0; naden = []
    for x in delen: naden.append(t); leg(uit, x, t); t += ronde + r.uniform(0, los)
    return uit, naden[1:]

def ritme(x):
    """Steekt een vaste tel uit boven het toeval? In standaardafwijkingen, en de tijd ertussen. Kijkt naar de inzetten in vijf banden.
    Ter vergelijking: de tikkende klok haalt 7,5; de oude trein die elke 0,78 s pufte 4,8; geruis 2,5 tot 3,5."""
    h = 441; d = 0
    for a, b in ((150, 400), (400, 800), (800, 1600), (1600, 3200), (3200, 7000)):
        k = np.sqrt(uniform_filter1d(filter_(x, 'band', [a, b]) ** 2, h))[::h]; k = np.log(k / k.mean() + 0.05); d = d + np.maximum(0, k[3:] - k[:-3])
    d = uniform_filter1d(d, 3); d = d - uniform_filter1d(d, 200); a = signal.correlate(d, d, 'full')[len(d) - 1:]; som = a[25:260] + a[50:520:2] + a[75:780:3]
    return (som.max() - som.mean()) / som.std(), (25 + int(np.argmax(som))) / 100

def fluit(x):
    """Hoeveel dB steekt de sterkste toon boven zijn buren uit? De oude krekels: 18,6."""
    f, p = signal.welch(x, HZ, nperseg=16384); m = (f > 150) & (f < 8000); p = 10 * np.log10(p[m] + 1e-15); q = p - median_filter(p, 61); return q.max(), f[m][int(np.argmax(q))]

def lees_(p): return p, lees(os.path.join(G, p + '.ogg'))

if __name__ == '__main__':
    os.makedirs(VEL, exist_ok=True); r = toeval('keur')
    namen = [n if s[2] == 1 else '%s_%d' % (n, i + 1) for n, s in effecten.LIJST.items() for i in range(s[2])]
    LAGEN = [n for n in sfeer.LIJST if 'sfeer/' + n not in maak.THUIS]; MUZIEK = {n: s for n, s in muziek.STUKKEN.items() if 'muziek/' + n not in maak.THUIS}
    eerst = lambda soort, L: {n for n in L if soort + '/' + n not in PAK}                    # wat in het eerste pakket zit
    PLEKKEN = [*plekken.PLEKKEN.items(), *(q for m in maak.PAKKETTEN.values() for q in m.PLEKKEN.items())]
    namen += ['sfeer/' + n for n in LAGEN] + ['muziek/%s_%s' % (n, d) for n, s in MUZIEK.items() for d in s['delen']]
    with Pool() as p: X = dict(p.map(lees_, namen))
    maat = {None: 0, **{p: 0 for p in maak.PAKKETTEN}}
    for w in maak.werk(): maat[maak.pakket(w)] += os.path.getsize(os.path.join(G, w[0] + '.ogg'))
    print('bestanden: %d, eerste pakket %.2f MB' % (len(X), maat.pop(None) / 1e6), *['%s %.0f kB' % (p, v / 1e3) for p, v in maat.items()], sep=', ')
    eis(sum(os.path.getsize(os.path.join(G, w[0] + '.ogg')) for w in maak.werk() if not maak.pakket(w)) < 2.2e6, 'samen meer dan 2,2 MB')
    for p, v in maat.items(): mag = 540e3 if p == 'afl6' else 400e3; eis(v + sum(os.path.getsize(q) for q in ['%s/taal_%s.bin' % (G, p)] if os.path.exists(q)) < mag, '%s: meer dan %d kB met de dierentaal erbij' % (p, mag / 1e3))      # aflevering 6 is het slot, met zes nieuwe plekken
    for n, x in X.items():
        eis(np.abs(x).max() < 0.95, '%s: piek %.2f' % (n, np.abs(x).max())); eis(abs(x.mean()) < 0.003, n + ': niet rond nul')
        eis(abs(x[:2]).max() < 0.11 * np.abs(x).max() and abs(x[-20:]).max() < 0.02, n + ': begint of eindigt niet op nul')
    # ---- korte geluiden
    rij_ = []
    for n, (soort, _, keer, _) in effecten.LIJST.items():
        for i in range(keer):
            p = n if keer == 1 else '%s_%d' % (n, i + 1); x = X[p]; l = luid_kort(x); mist = l - effecten.LUIDHEID[soort]
            telefoon = luid_kort(filter_(x, 'high', 400, 4)) - l                    # wat een telefoonluidspreker ervan overlaat
            schel, toon_ = effecten.scherpte(x); rij_.append((p, soort, mist, telefoon, schel - effecten.SCHERP[toon_], len(x) / HZ))
            eis(-9 < mist < 1.5, '%s: %.1f LUFS, bedoeld %.0f' % (p, l, effecten.LUIDHEID[soort])); eis(telefoon > -10, '%s: op een telefoon bijna niet te horen (%.0f dB)' % (p, telefoon))
            eis(schel < effecten.SCHERP[toon_] + 1, '%s: schel, %.1f LUFS tussen 2,5 en 6 kHz' % (p, schel)); eis(l < STEM - 2, '%s: niet zachter dan een stem' % p)
            voor = np.nonzero(np.abs(x) > np.abs(x).max() * 0.05)[0][0] / HZ; eis(voor < 0.5, '%s: komt pas na %.2f s' % (p, voor))
    a = np.array([q[2] for q in rij_]); print('korte geluiden: %d; verschil met de bedoelde luidheid %.1f tot %.1f dB; lengte %.2f tot %.2f s' % (len(rij_), a.min(), a.max(), min(q[5] for q in rij_), max(q[5] for q in rij_)))
    print('  zwakst op een telefoon:', ', '.join('%s %.0f dB' % (q[0], q[3]) for q in sorted(rij_, key=lambda q: q[3])[:6]))
    print('  het dichtst bij de grens voor schel:', ', '.join('%s %.1f dB' % (q[0], q[4]) for q in sorted(rij_, key=lambda q: -q[4])[:8]))
    print('  zachter gemaakt omdat het anders schel is:', ', '.join('%s %.0f dB' % (q[0], q[2]) for q in sorted(rij_, key=lambda q: q[2]) if q[2] < -1.5))
    for soort in effecten.LUIDHEID:
        groep = [q[0] for q in rij_ if q[1] == soort]; k = 8; h = -(-len(groep) // k)
        fig, ax = plt.subplots(h, k, figsize=(k * 2, h * 1.35), squeeze=False)
        for b, n in zip(ax.flat, groep): spec(b, X[n], n)
        for b in ax.flat[len(groep):]: b.axis('off')
        fig.tight_layout(pad=0.3); fig.savefig('%s/effect_%s.png' % (VEL, soort), dpi=110); plt.close(fig)
    # ---- sfeer
    fig, ax = plt.subplots(len(LAGEN), 1, figsize=(13, 1.35 * len(LAGEN))); IN = {}
    for b, n in zip(ax, LAGEN):
        _, ronde, _, doel = sfeer.LIJST[n]; x, naden = achter_elkaar([X['sfeer/' + n]] * 4, ronde, r); x = x[:n_(ronde * 4)]; v = luid_verloop(x, 0.4, 0.05); t = np.arange(len(v)) * 0.05 + 0.2
        # bij een naad liggen twee rondes over elkaar; even hard als wanneer het geruis daar gewoon doorliep (gemiddeld, want de laag zelf leeft)
        bij = lambda s_, e: np.mean(10 ** (np.concatenate([v[(t > d + s_) & (t < d + e)] for d in naden]) / 10))
        naad = 10 * np.log10(bij(0.2, 1.3) / (0.5 * bij(-1.4, -0.1) + 0.5 * bij(1.6, 2.9))); knik = klikken(x); kl = [k for k in knik if min(abs(k - d) for d in naden) < 1.6]
        L = luid(x); IN[n] = L + plekken.IN_SPEL['sfeer']; top = max(luid_kort(x[i:i + HZ * 5]) for i in range(0, len(x), HZ * 5)) - L; tel, elke = ritme(x[:n_(45)]); f, hz = fluit(x); hoog = luid(filter_(x, 'band', [2500, 6000], 4)) - L; telefoon = luid(filter_(x, 'high', 400, 4)) - L
        print('sfeer %-7s in het spel %.0f LUFS; op een telefoon %.1f; naad %+.1f; zachtste %.1f, hardste %+.1f, uitschieter %+.1f; ritme %.1f (%.2f s); toon %.0f dB (%.0f Hz); hoog %.0f' % (n, IN[n], telefoon, naad, v[t > 2].min() - L, v[t > 2].max() - L, top, tel, elke, f, hz, hoog))
        eis(abs(L - doel) < 1.5, 'sfeer %s: %.1f LUFS' % (n, L)); eis(abs(naad) < 4.5 and not kl, 'sfeer %s: naad %.1f dB, knikken %s' % (n, naad, kl)); eis(telefoon > -6, 'sfeer %s: op een telefoon niet te horen' % n)
        eis(IN[n] <= STEM - 15, 'sfeer %s: maar %.0f dB onder een stem' % (n, STEM - IN[n])); eis(v[t > 2].max() - L < 7 and top < 10, 'sfeer %s: springt eruit (%.1f, %.1f dB)' % (n, v[t > 2].max() - L, top))
        eis(tel < 4.3 or n in TIKT, 'sfeer %s: een ritme van %.2f s' % (n, elke)); eis(f < 13, 'sfeer %s: een toon van %.0f Hz' % (n, hz)); eis(hoog < -5, 'sfeer %s: schel' % n)
        spec(b, x, 'sfeer/%s, vier ronden; naden bij %s' % (n, ' '.join('%.1f' % d for d in naden)), 8000)
        for d in naden: b.axvline(d, color='w', lw=0.5, ls=':')
    fig.tight_layout(pad=0.4); fig.savefig(VEL + '/sfeer.png', dpi=80); plt.close(fig)
    # ---- wat waar klinkt
    eis(max(plekken.LOS + [plekken.EIGEN]) <= STEM - 12, 'losse geluidjes te dicht bij een stem')
    for id_, p in PLEKKEN:
        for n in p['los'] + p.get('los_stil', []) + [p[k] for k in ('eigen',) if k in p]: eis(effecten.LIJST[n][0] != 'deun', '%s: %s is muziek' % (id_, n))
        for n in p['los'] + p.get('los_stil', []) + [p[k] for k in ('eigen',) if k in p]:
            for q in [X[m] for m in X if m == n or (m.startswith(n + '_') and m[len(n) + 1:].isdigit())]:
                top = np.abs(q).max() * 10 ** (((plekken.EIGEN if n == p.get('eigen') else max(plekken.LOS)) - effecten.LUIDHEID[effecten.LIJST[n][0]]) / 20); eis(top < 0.17, '%s: %s is een harde tik (piek %.2f in het spel)' % (id_, n, top))
        for k in ('sfeer', 'windstil'): eis(k not in p or p[k] in LAGEN, '%s: laag %s is er niet' % (id_, p.get(k)))
        # het hardste losse geluidje mag maar weinig boven de zachtste laag van die plek uitkomen
        eis(plekken.EIGEN - min(IN[p[k]] for k in ('sfeer', 'windstil') if k in p) < 14, '%s: een los geluidje springt eruit' % id_)
    eis(3 <= sum('eigen' in p for p in plekken.PLEKKEN.values()) <= 5, 'drie tot vijf plekken krijgen iets eigens'); eis(eerst('muziek', MUZIEK) == {'titel', 'feest'}, 'muziek alleen op de titel en bij het slotfeest')
    eis(eerst('sfeer', LAGEN) == {p[k] for p in plekken.PLEKKEN.values() for k in ('sfeer', 'windstil') if k in p}, 'een laag die nergens klinkt')
    for pak, m in maak.PAKKETTEN.items():
        E = maak.lijst_van(pak); eis(len(E['muziek']) <= 1, pak + ': hoogstens een stuk muziek'); eis(all(w.get('sfeer') in (None, *LAGEN) and all(n in effecten.LIJST for n in w['los']) for w in m.WEER.values()) and all(l in LAGEN for l in m.ZONDER_TREIN.values()), pak + ': weer noemt iets dat er niet is')
        waar = [*m.WEER.values(), *m.PLEKKEN.values(), *(q['nacht'] for q in m.PLEKKEN.values() if 'nacht' in q), *(q['als'][1] for q in m.PLEKKEN.values() if 'als' in q)]; eis(set(E['sfeer']) <= {w.get('sfeer') for w in waar}, pak + ': een laag die nergens klinkt')
        vraagt = {'sfeer/' + w['sfeer'] for w in waar if 'sfeer' in w} | {'geluid/' + n for w in waar for n in w['los']} | {'sfeer/' + l for l in m.ZONDER_TREIN.values()}
        for n in vraagt: eis(PAK.get(n) in (None, 'dal', pak), '%s: %s zit in %s, en dat hoeft niet open te zijn' % (pak, n, PAK.get(n)))
    # ---- muziek
    for n in ('vondst', 'gelukt', 'lint', 'spoor'): eis(len(X[n]) / HZ < 2.2, '%s: %.1f s is geen heel kort deuntje' % (n, len(X[n]) / HZ))
    fig, ax = plt.subplots(len(MUZIEK), 1, figsize=(15, 1.7 * len(MUZIEK))); L = {}
    for b, (n, s) in zip(ax, MUZIEK.items()):
        D = muziek.duur(n); delen = [X['muziek/%s_%s' % (n, d)] for d in s['delen']]; x, naden = achter_elkaar(delen + delen[:1], D, r); v = luid_verloop(x, 0.4, 0.05); t = np.arange(len(v)) * 0.05 + 0.2
        L[n] = luid(delen[0]); tel = luid(filter_(delen[0], 'high', 400, 4)) - L[n]; gat = min(v[(t > d - 0.5) & (t < d + 1)].min() for d in naden)
        print('muziek %-7s %s LUFS; ronde %.2f s; op een telefoon %.1f dB; stilste halve tel bij een naad %.1f; piek %.2f' % (n, ' '.join('%.1f' % luid(q) for q in delen), D, tel, gat, np.abs(x).max()))
        eis(gat > -42, 'muziek %s: gat bij de naad (%.0f)' % (n, gat)); eis(np.abs(x).max() < 0.95, 'muziek %s: te hard bij de overgang' % n)
        spec(b, x, 'muziek/%s: %s' % (n, ' '.join([*s['delen'], 'a'])), 6000)
        for d in naden: b.axvline(d, color='w', lw=0.6, ls=':')
    eis(max(L.values()) - min(L.values()) < 1.5, 'muziekstukken niet even hard'); eis(max(L.values()) + plekken.IN_SPEL['muziek'] < STEM - 10, 'muziek te hard'); fig.tight_layout(pad=0.4); fig.savefig(VEL + '/muziek.png', dpi=100)
    for f in fouten: print('FOUT', f)
    print('plaatjes: ' + os.path.relpath(VEL)); print('GELUID FOUT' if fouten else 'GELUID GOED'); sys.exit(bool(fouten))
