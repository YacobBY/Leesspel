# SPDX-License-Identifier: GPL-3.0-or-later
"""Hoe goed loopt een zin? Meet waar er gepauzeerd wordt, hoe lang, en hoe vlot elk zinsdeel gaat, en legt dat naast echte Nederlandse voorlezers.
Een luisteraar met letters (wav2vec2 CTC, Apache-2.0) legt de bekende tekst op het geluid; de stiltes komen uit het geluid zelf. IJk: ritme.json, gemaakt door
ritme_ijk.py uit luisterboeken en voorgelezen zinnen. Een grens tussen twee woorden is een punt (. ! ? ...), een komma (, ; :), een zinsdeel (voor een voegwoord,
voorzetsel of betrekkelijk woord) of niets."""
import os, re, glob, json, threading, numpy as np
from tekst import *
MODEL = "jonatasgrosman/wav2vec2-large-xlsr-53-dutch"; ST = .01
IJK = json.load(open(HIER + "/ritme.json")) if os.path.exists(HIER + "/ritme.json") else None
ZINSDEEL = set("en maar want of dus dat die toen als om omdat zodat terwijl zoals dan met voor van in op aan bij door uit over onder naar tot zonder tegen achter tussen na om wie wat waar hoe".split())
GEWOON = 4.5                                            # zoveel lettergrepen per seconde haalt die gewone voorlezer in onze korte zinnen, zonder de pauzes
PAUZE = .10                                             # korter is geen pauze: zo lang duurt ook de stille tik van een k, p of t
def soort_grens(woord, volgende):
    t = re.sub(r"[\"'’”)\]]+$", "", woord)
    if re.search(r"[.!?…]$", t): return "punt"
    if re.search(r"[,;:]$", t) or volgende in ("-", "–", "—"): return "komma"
    return "zinsdeel" if norm(volgende) in ZINSDEEL else "niets"
def bouw(t):
    """Waar een zinsdeel tijd aan kost: lettergrepen, medeklinkers, lange klanken, en een keer het uitklinken aan het eind."""
    s = "".join(norm(t).split()); m = re.sub(r"([^aeiou])\1", r"\1", s.replace("ch", "g").replace("ng", "n").replace("sj", "s"))
    return [lettergrepen(t), len(re.findall(r"[^aeiouyëïéè]", m)), len(re.findall(r"aai|ooi|oei|eeu|ieu|aa|ee|oo|uu|ie|oe|eu|ui|ei|ij|ou|au", s)), 1]
def verwacht(t):
    """Hoe lang een gewone voorlezer over dit zinsdeel doet, in seconden (gepast op luisterboeken door ritme_ijk.py)."""
    return float(np.dot(bouw(t), IJK["duur"])) if IJK else lettergrepen(t) / GEWOON
class Lijn:
    """Legt een bekende tekst op het geluid: per woord [begin, eind] in seconden."""
    def __init__(s, apparaat=None):
        import torch; from transformers import Wav2Vec2ForCTC
        s.torch = torch; s.ap = apparaat or ("cuda" if torch.cuda.is_available() else "cpu"); p = glob.glob(f"{os.environ.get('HF_HOME', WERK + '/hf')}/hub/models--{MODEL.replace('/', '--')}/snapshots/*")[0]
        s.m = Wav2Vec2ForCTC.from_pretrained(p, dtype=torch.float16 if s.ap == "cuda" else torch.float32).eval().to(s.ap); s.v = json.load(open(p + "/vocab.json"))
    def __call__(s, a16, tekst):
        x = np.asarray(a16, np.float32); x = (x - x.mean()) / (x.std() + 1e-7); echt = len(x); x = np.pad(x, (0, -echt % 32000))       # vaste maten: dat scheelt veel op een AMD-kaart
        with s.torch.no_grad(): e = s.m(s.torch.tensor(x)[None].to(s.ap, s.m.dtype)).logits[0].float().log_softmax(-1).cpu().numpy()[:max(1, echt // 320)]
        W = [re.sub(r"[^a-zéëïóöü]", "", _letters(w)) for w in tekst.split()]; doel, van = [], []
        for i, w in enumerate(W):
            if w and doel: doel.append(s.v["|"]); van.append(-1)
            for c in w: doel.append(s.v[c]); van.append(i)
        T, L = len(e), len(doel); n = 2 * L + 1                                        # Viterbi over leeg, letter, leeg, letter, ...
        st = np.zeros(n, int); st[1::2] = doel; E = e[:, st]; D = np.full(n, -1e9); D[:2] = E[0, :2]; B = np.zeros((T, n), np.int8)
        spring = np.zeros(n, bool); spring[3::2] = [doel[k] != doel[k - 1] for k in range(1, L)]
        for t in range(1, T):
            a = np.stack([D, np.concatenate([[-1e9], D[:-1]]), np.where(spring, np.concatenate([[-1e9, -1e9], D[:-2]]), -1e9)]); B[t] = a.argmax(0); D = a.max(0) + E[t]
        k = n - 1 if D[n - 1] >= D[n - 2] else n - 2; punt = float(D[k] / T); pad = []
        for t in range(T - 1, -1, -1): pad.append(k); k -= int(B[t, k])
        pad = pad[::-1]; h = .02; uit = [None] * len(W)
        for t, k in enumerate(pad):
            if k % 2 and van[k // 2] >= 0:
                i = van[k // 2]; uit[i] = [uit[i][0] if uit[i] else t * h, (t + 1) * h]
        return uit, punt
_TW = "nul een twee drie vier vijf zes zeven acht negen tien elf twaalf dertien veertien vijftien zestien zeventien achttien negentien twintig".split()
def _letters(w):
    w = w.lower().replace("è", "e").replace("ê", "e").replace("á", "a").replace("à", "a").replace("ü", "ü"); m = re.sub(r"\D", "", w); return _TW[int(m)] if m and int(m) <= 20 else w
def sterkte(w, sr=48000, stap=.01):
    """Sterkte per 10 ms in dB onder de luidste 10 ms."""
    n = int(stap * sr); k = len(w) // n; r = np.sqrt(np.mean(np.asarray(w[:k * n], np.float64).reshape(k, n) ** 2, 1) + 1e-12); return 20 * np.log10(r / r.max())
def omhullende(a16):
    """dB per 10 ms (venster 20 ms) onder het gewone spraakniveau."""
    a = np.asarray(a16, np.float64); k = len(a) // 160; e = np.convolve(a[:k * 160] ** 2, np.ones(320) / 320, "same")[80::160][:k]; d = 10 * np.log10(e + 1e-12); return d - np.percentile(d, 90)
def meet(lijn, a16, tekst, drempel=-27.0):
    """-> dict, tijden in seconden. tempo = lettergrepen per seconde met de pauzes mee, lps = zonder de pauzes, vlot = zonder de pauzes en omgerekend naar een
    gewone zin: "geen meel, geen taart" kost elke lezer meer tijd per lettergreep dan "wapperen niet". 4,5 is dus zo vlot als de gewone voorlezer."""
    w = tekst.split(); tijd, zeker = lijn(a16, tekst); i_ = [i for i, t in enumerate(tijd) if t]; w = [w[i] for i in i_]; t = [tijd[i] for i in i_]
    d = omhullende(a16); stil = d < drempel; aan = np.flatnonzero(~stil); begin, eind = aan[0] * ST, (aan[-1] + 1) * ST; begin = max(begin, t[0][0] - .25); eind = min(eind, t[-1][1] + .45)
    P = []
    for i in range(len(w) - 1):                                                           # de langste stilte rond de grens, van de laatste letter tot de eerste van het volgende woord
        a, b = int(max(t[i][0] + .04, t[i][1] - .05) / ST), int(np.ceil((t[i + 1][0] + .06) / ST)); r = beste = 0; plek = a
        for j in range(a, min(b + 1, len(stil))):
            r = r + 1 if stil[j] else 0
            if r > beste: beste, plek = r, j - r + 1
        P.append(dict(na=i, soort=soort_grens(w[i], w[i + 1]), duur=round(beste * ST, 2), begin=plek * ST))
    lg = [lettergrepen(x) for x in w]; deel, v = [], 0; b0 = begin                         # zinsdelen: van pauze tot pauze, of van leesteken tot leesteken
    for i, p in enumerate(P):
        if p["duur"] >= PAUZE or p["soort"] in ("punt", "komma"):
            e0 = p["begin"] if p["duur"] else (t[i][1] + t[i + 1][0]) / 2; deel.append([v, i + 1, b0, e0]); v = i + 1; b0 = e0 + p["duur"]
    deel.append([v, len(w), b0, eind]); D = [dict(tekst=" ".join(w[a:b]), lg=sum(lg[a:b]), duur=max(.05, y - x)) for a, b, x, y in deel]; spraak = sum(x["duur"] for x in D); n = sum(lg)
    for x in D: x["snel"] = round(GEWOON * verwacht(x["tekst"]) / x["duur"], 2)
    vlot = GEWOON * sum(verwacht(x["tekst"]) for x in D) / spraak
    kan = [x for x in D if x["lg"] >= 4]; a, b, x, y = deel[-1]; e = y - max(x, t[-1][0] - .04); rek = None; rest = [z for z in D[:-1]]
    voor_lg, voor_d = n - lg[-1], spraak - e
    if voor_lg >= 4 and voor_d > 0: rek = round((e / lg[-1]) / (voor_d / voor_lg), 2)      # laatste woord: tijd per lettergreep tegen de rest van de zin
    return dict(tempo=round(n / max(.05, eind - begin), 2), lps=round(n / spraak, 2), vlot=round(vlot, 2), lg=n, begin=round(begin, 2), eind=round(eind, 2), pauzes=[[w[p["na"]], p["soort"], p["duur"]] for p in P], delen=[[x["tekst"], x["snel"]] for x in D], duren=[[x["tekst"], round(x["duur"], 3)] for x in D],
        wissel=round(max(x["snel"] for x in kan) / min(x["snel"] for x in kan), 2) if len(kan) > 1 else None, rek=rek, zeker=round(zeker, 2), woorden=[[w[i], round(t[i][0], 2), round(t[i][1], 2)] for i in range(len(w))], knipplekken=[[p["soort"], p["begin"], p["duur"]] for p in P])
# Hoeveel pauze er mag, in seconden (onder- en bovengrens), en tot waar strak() een langere pauze inkort. De ijk staat in ritme.json en LEESMIJ.md.
MAG = dict(punt=(.20, .47), komma=(.0, .28), zinsdeel=(.0, .17), niets=(.0, .12), grap=(.42, .62)); DOEL = dict(punt=.40, komma=.20, zinsdeel=.12, niets=.08, grap=.55); REK, WISSEL = 2.4, 1.75
GRAP = ("bijna", "meestal", "grapje")                   # het laatste zinnetje dat de zin ervoor onderuit haalt: daar mag de verteller even wachten
def soorten(q):
    """Per grens de soort, met "grap" voor de laatste punt als er een grap achter zit."""
    s = [p[1] for p in q["pauzes"]]; i = max([k for k, x in enumerate(s) if x == "punt"], default=None)
    if i is not None and norm(" ".join(x[0] for x in q["woorden"][i + 1:])) in GRAP: s[i] = "grap"
    return s
def oordeel(q, snel):
    """(strafpunten, [wat er mis is]). `snel` = [van, tot] lettergrepen per seconde zonder de pauzes: het karakter van de figuur. 0 = zoals een goede voorlezer."""
    s, mis = 0.0, []
    for (w, _, d), soort in zip(q["pauzes"], soorten(q)):
        lo, hi = MAG[soort]; s += 5 * max(0, d - hi) + 3 * max(0, lo - d)
        if d > hi + .04: mis.append(f"pauze {d:.2f} na {w}")
        elif soort in ("punt", "grap") and d < .15: mis.append(f"geen pauze na {w}")
    lo, hi = snel; n = q["lg"]; ruim = .4 if n >= 8 else .8 if n >= 5 else 1.6                            # een kort zinnetje zegt weinig over het tempo
    v = q["vlot"]; x = max(lo - v, v - hi, 0); s += .8 * x * min(1, n / 8)
    if x > ruim: mis.append(f"{'traag' if v < lo else 'gejaagd'} {v:.1f}")
    for t, v in q["delen"]:
        k = lettergrepen(t); x = max(lo - .8 - v, v - hi - 1.4, 0)
        if k >= 4: s += .5 * x
        if k >= 5 and x > .4: mis.append(f"zinsdeel {v:.1f}: {t}")
    if q["wissel"] and q["wissel"] > WISSEL: s += .8 * (q["wissel"] - WISSEL); mis += ["wisselt van snelheid"] if q["wissel"] > WISSEL + .35 else []
    if q["rek"] and q["rek"] > REK: s += .6 * (q["rek"] - REK); mis += [f"laatste woord gerekt {q['rek']}"] if q["rek"] > REK + .6 else []
    return round(s, 2), mis
def strak(w, sr, q, doel=DOEL, voor=.03, na=.12, uitloop=True):
    """Haalt de aanloop en het naklinken weg en kort te lange pauzes in, in het stilste stuk van de pauze. Aan de spraak zelf verandert niets. -> (geluid, ingekorte seconden)"""
    w = np.asarray(w, np.float64); n = int(.005 * sr); k = len(w) // n; d = 10 * np.log10(np.mean(w[:k * n].reshape(k, n) ** 2, 1) + 1e-12); d -= np.percentile(d, 90)
    a = int(q["begin"] / .005); laagst = max(0, a - 24)
    while a > laagst and d[min(a, k - 1) - 1] > -40: a -= 1                                          # een zachte h, v of z aan het begin blijft heel
    b = min(k - 1, int(q["eind"] / .005)); hoogst = min(k - 1, b + 50)
    while b < hoogst and d[b] > -44: b += 1
    a, b = max(0, int(a * n - voor * sr)), min(len(w), int(b * n + na * sr)); uit, p, weg = [], a, 0.0
    S = soorten(q)
    for (_, plek, duur), soort in zip(q["knipplekken"], S):
        te = duur - (.30 if soort == "punt" and "grap" in S else doel[soort])                      # voor de grap langer dan ervoor, anders is het geen grap
        if soort == "grap" and .15 < duur < .48:                                                    # de verteller wacht net iets te kort: de ruis van de opname zelf erbij, midden in de stilte
            x, y = int((plek + .03) / .005), min(k, int((plek + duur - .03) / .005)); i = x + int(np.argmin(d[x:y])); uit += [w[p:i * n], np.resize(np.concatenate([w[x * n:y * n][::-1], w[x * n:y * n]]), int((.50 - duur) * sr))]; p = i * n
        if te < .03: continue
        x, y = int((plek + .03) / .005), int((plek + duur - .03) / .005); m = int(te / .005); y = min(y, k)
        if y - x <= m: continue
        som = np.convolve(10 ** (d[x:y] / 10), np.ones(m), "valid"); r = som <= som.min() * 1.3 + 1e-9; i = x + int(np.flatnonzero(r)[len(np.flatnonzero(r)) // 2]); uit.append(w[p:i * n]); p = (i + m) * n; weg += m * .005
    uit.append(w[p:b]); uit = [x for x in uit if len(x)] or [w[a:b]]                                # liggen twee knippen vlak na elkaar, dan blijft er niets tussen over
    for i, x in enumerate(uit):
        x = uit[i] = np.array(x); f = min(int(.006 * sr), len(x))
        if i: x[:f] *= np.linspace(0, 1, f)
        if i < len(uit) - 1: x[-f:] *= np.linspace(1, 0, f)
    uit = np.concatenate(uit); f = int(.01 * sr); uit[:f] *= np.linspace(0, 1, f); uit[-3 * f:] *= np.linspace(1, 0, 3 * f)
    if not uitloop: return uit, round(weg, 2)                                                       # het ankerfragment: daar praat het model op door
    tekort = na - (len(uit) / sr - (np.flatnonzero(sterkte(uit, sr) > -42)[-1] + 1) * .01)                  # soms houdt het model meteen na de laatste klank op: toch een gewone uitloop
    return np.concatenate([uit, np.zeros(max(0, int(tekort * sr)))]), round(weg, 2)
