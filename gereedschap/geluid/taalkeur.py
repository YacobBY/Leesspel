#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet de dierentaal na zoals het spel hem speelt: elk zinnetje uit taal.bin, met de kop ervoor.

    taalkeur.py [map voor de plaatjes]        laatste regel: DIERENTAAL GOED of DIERENTAAL FOUT; plaatjes in tmp/geluid/vel/taal_<figuur>.png

Even hard, niet te lang, geen klikken, niet schel, op een telefoon te horen; blij ligt hoger dan sip; langer als de zin langer is; en de vos en de hond zijn uit elkaar te
houden. Of een dier te herkennen is en of het mooi klinkt hoort alleen een mens. Of er geen woorden in zitten meet gereedschap/stemmen/taaloor.py.
"""
import json, os, subprocess, sys
from multiprocessing import Pool
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
import effecten, taal
from klank import *
from keur import spec

VEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(taal.HIER, '../../tmp/geluid/vel')
BRON = {n: (json.load(open('%s/%s.json' % (taal.UIT, n))), open('%s/%s.bin' % (taal.UIT, n), 'rb').read()) for n in ['taal'] + ['taal_' + p for p in dict.fromkeys(F['pak'] for F in taal.FIGUUR.values() if 'pak' in F)]}
for t, _ in BRON.values(): [t['stem'].pop(n) for f, n in taal.HEET.items() if f in t['stem'] and n in t['stem']]          # dezelfde zinnetjes onder een andere naam
T = {'stem': {f: G for t, _ in BRON.values() for f, G in t['stem'].items()}}
# wie niet op elkaar mogen lijken
PAREN = [('flap', 'roest'), ('speler_hond', 'speler_vos'), ('flap', 'speler_hond'), ('roest', 'speler_vos'), ('dommel', 'speler_poes'), ('knol', 'speler_konijn'),
    ('boem', 'beer'), ('boem', 'das'), ('boem', 'schildpad'),
    ('das', 'bol'), ('das', 'beer'), ('das', 'leeuw'), ('das', 'schildpad'),
    ('dot', 'schaap'),
    ('draak', 'das'), ('draak', 'roest'), ('draak', 'beer'),
    ('hik', 'boem'), ('hik', 'komma'), ('hik', 'speler_vos'), ('hik', 'roest'),
    ('konijn@schatzoeker', 'knol'), ('konijn@schatzoeker', 'speler_konijn'),
    ('mol', 'dommel'), ('mol', 'konijn@schatzoeker'),
    ('mol@lamp', 'mol@wakker'),
    ('mol@wakker', 'knol'), ('mol@wakker', 'dommel'), ('mol@wakker', 'konijn@schatzoeker'), ('mol@wakker', 'speler_poes'),
    ('piep', 'hik'), ('piep', 'komma'), ('piep', 'tjilp'),
    ('poes@imker', 'dommel'), ('poes@imker', 'poes@molenaar'),
    ('poes@molenaar', 'dommel'), ('poes@molenaar', 'speler_poes'),
    ('uil@sterrenkijker', 'dons'), ('uil@sterrenkijker', 'schildpad')]
fouten = []
def eis(ja, tekst):
    if not ja: fouten.append(tekst)

def kleur(x):
    """Hoe helder een geluid is: het zwaartepunt van 150 tot 5000 Hz."""
    f, p = signal.welch(x, HZ, nperseg=4096); m = (f > 150) & (f < 5000); return float(np.exp(np.sum(np.log(f[m]) * p[m]) / np.sum(p[m])))

def meet(w):
    fig, gevoel, maat, i, (van, n) = w
    t, B = next(b for b in BRON.values() if fig in b[0]['stem'])
    p = subprocess.run(['ffmpeg', '-v', 'error', '-i', '-', '-f', 'f32le', '-ac', '1', '-ar', str(HZ), '-'], input=B[:t['kop']] + B[van:van + n], capture_output=True)
    if p.returncode or p.stderr: return w, None, {}
    x = np.frombuffer(p.stdout, '<f4').astype(float); l = luid_kort(x); schel, hoog = effecten.scherpte(x)
    return w, x, dict(duur=len(x) / HZ, luid=l, piek=np.abs(x).max(), schel=schel - effecten.SCHERP[hoog], telefoon=luid_kort(filter_(x, 'high', 400, 4)) - l, toon=taal.toonhoogte(x[:len(x) - n_(0.37)] if taal.FIGUUR[fig].get('slot') == 'naald' else x, taal.FIGUUR[fig]['hz'] * 0.55, taal.FIGUUR[fig]['hz'] * taal.FIGUUR[fig].get('meet', 2.2)), kleur=kleur(x), rand=max(np.abs(x[:3]).max(), np.abs(x[-30:]).max()), klik=len(klikken(x)), begin=np.nonzero(np.abs(x) > np.abs(x).max() * 0.05)[0][0] / HZ)

if __name__ == '__main__':
    os.makedirs(VEL, exist_ok=True)
    werk = [(f, g, m, i, s) for f, G in T['stem'].items() for g, M in G.items() for m, L in M.items() for i, s in enumerate(L)]
    with Pool() as p: R = p.map(meet, werk, 4)
    for (f, g, m, i, _), x, q in R:
        n = '%s %s %s %d' % (f, g, m, i + 1); eis(x is not None, n + ': niet te lezen')
        if x is None: continue
        eis(q['duur'] <= 2.05, '%s: %.2f s' % (n, q['duur'])); eis(-7.5 < q['luid'] - taal.DOEL < 1.5, '%s: %.1f LUFS' % (n, q['luid'])); eis(q['piek'] < 0.9, '%s: piek %.2f' % (n, q['piek'])); eis(q['schel'] < 1.5, '%s: schel (%.1f)' % (n, q['schel']))
        eis(q['telefoon'] > -12, '%s: op een telefoon bijna niet te horen (%.0f dB)' % (n, q['telefoon'])); eis(q['rand'] < 0.03, n + ': begint of eindigt niet op nul'); eis(q['klik'] == 0, '%s: %d klikken' % (n, q['klik'])); eis(q['begin'] < 0.08, '%s: komt pas na %.2f s' % (n, q['begin']))
    kies = lambda f, g=None, m=None: [q for (F, G, M, _, _), x, q in R if F == f and g in (None, G) and m in (None, M) and q]
    midden = lambda L, k: float(np.mean([q[k] for q in L]))
    print('%d zinnetjes, %.2f MB; %.2f tot %.2f s; %.1f tot %.1f LUFS; hoogste piek %.2f; het schelst %+.1f dB onder de grens' % (len(R), sum(len(b) for _, b in BRON.values()) / 1e6, min(q['duur'] for *_, q in R), max(q['duur'] for *_, q in R), min(q['luid'] for *_, q in R), max(q['luid'] for *_, q in R), max(q['piek'] for *_, q in R), max(q['schel'] for *_, q in R)))
    print('%-14s %3s  %6s %6s %6s   %5s %5s %5s   %s' % ('figuur', 'n', 'sip', 'gewoon', 'blij', 'kort', 'mid', 'lang', 'op een telefoon'))
    for f in T['stem']:
        toon_ = {g: midden(kies(f, g), 'toon') for g in T['stem'][f]}; duur_ = {m: midden(kies(f, None, m), 'duur') for m in ('kort', 'middel', 'lang')}; toon_.setdefault('blij', float('nan'))
        print('%-14s %3d  %6s %6.0f %6.0f   %5.2f %5.2f %5.2f   %.1f dB' % (f, len(kies(f)), '%.0f' % toon_['sip'] if 'sip' in toon_ else '-', toon_['neutraal'], toon_['blij'], *duur_.values(), midden(kies(f), 'telefoon')))
        eis('blij' not in T['stem'][f] or toon_['blij'] > toon_['neutraal'], f + ': blij klinkt niet hoger dan gewoon'); eis('sip' not in toon_ or toon_['sip'] < toon_['blij'] * 0.93, f + ': sip klinkt niet lager dan blij'); eis(duur_['kort'] < duur_['middel'] < duur_['lang'], f + ': een langere zin duurt niet langer')
        L = [(w, x) for w, x, _ in R if w[0] == f]; k = 7; h = -(-len(L) // k); fig, ax = plt.subplots(h, k, figsize=(k * 2.4, h * 1.4), squeeze=False)
        for b, (w, x) in zip(ax.flat, L): spec(b, x, '%s %s %d' % (w[1], w[2], w[3] + 1), 7000)
        for b in ax.flat[len(L):]: b.axis('off')
        fig.tight_layout(pad=0.3); fig.savefig('%s/taal_%s.png' % (VEL, f), dpi=90); plt.close(fig)
    for a, b in PAREN:
        v, w = [abs(np.log2(midden(kies(a), k) / midden(kies(b), k))) * 12 for k in ('toon', 'kleur')]; print('  %s en %s: toon %.1f, kleur %.1f halve tonen uit elkaar' % (a, b, v, w)); eis(max(v, w) > 3, '%s en %s lijken te veel op elkaar' % (a, b))
    for f in fouten: print('FOUT', f)
    print('DIERENTAAL FOUT' if fouten else 'DIERENTAAL GOED'); sys.exit(bool(fouten))
