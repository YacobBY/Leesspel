#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Keurt de bestanden zoals ze in het spel zitten (dus na het inpakken), los van wat maak.py ervan vond.
  keur.py <map met stemmen> <regels.json> <uitkomst.json> [--proef 60]      --proef: alleen zoveel zinnen, op goed geluk gekozen
Ontbrekend, onleesbaar, vorm, volume, lange stilte, afgekapt, ritme, woorden (Whisper en tinyasr), en apart elke naam: hoe vaak gezegd, hoe vaak zo verstaan."""
import sys, os, json, re, subprocess, collections, queue, concurrent.futures, numpy as np
from stem import *; from ritme import *; import letters
NAMEN = "Komma Dons Bol Flap Roest Soes Knol Tjilp Brom Wolle Schildje Ebbe Vries Krul Tinus Rem Kluit Dot Tuur Stoer Boem Hik Piep Lauw Sis Smeul Klaverdal Vliegers slaapsteen windlied".split()
LOS = ("woord", "letter"); mp, regels, uit = sys.argv[1:4]; R = json.load(open(regels)); M = Meter(); K, mist = [], []; naam = {n: collections.Counter() for n in NAMEN}
def lees(p, los):
    w = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ar", str(SR), "-ac", "1", "-"], capture_output=True, check=True).stdout, "<f4"); a = naar16(w)
    return w, np.concatenate([np.zeros(4800, np.float32), a, np.zeros(8000, np.float32)]) if los else a
if "--proef" in sys.argv: Z = [r for r in R if r["soort"] not in LOS and not r["geen"]]; R = [Z[i] for i in np.random.default_rng().permutation(len(Z))[:int(sys.argv[sys.argv.index("--proef") + 1])]]
OREN = queue.Queue(); N = max(1, min(10, (os.cpu_count() or 4) - 6)); [OREN.put(M.tiny if not i else TinyAsr()) for i in range(N)]      # tinyasr doet er seconden over per zin: een paar naast elkaar
def tiny_(r):
    p = f"{mp}/{r['id']}.ogg"
    if not os.path.exists(p): return
    a = lees(p, r["soort"] in LOS)[1]; o = OREN.get()
    try: return o.versta(a)
    finally: OREN.put(o)
KLINK = letters.Klinkers(mp + "/woord"); KIES = letters.Kiezer(M) if any(r["soort"] == "letter" for r in R) else None
pool = concurrent.futures.ThreadPoolExecutor(N); T = {r["id"]: pool.submit(tiny_, r) for r in R}
for r in R:
    p = f"{mp}/{r['id']}.ogg"
    if not os.path.exists(p):
        if not r["geen"]: mist.append(r["id"])
        continue
    vorm = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_name,sample_rate,channels", "-of", "csv=p=0", p], capture_output=True, text=True).stdout.strip()
    los = r["soort"] in LOS; w, a = lees(p, los)
    t, wd, zeker = M.versta(a); y = T[r['id']].result(); d = sterkte(w); aan = np.flatnonzero(d > -42); q = dict(id=r["id"], wie=r["wie"], soort=r["soort"], tekst=r["tekst"], fout=fouten(r["tekst"], t, los), gehoord=t, tiny=fouten(r["tekst"], y, los), tiny_gehoord=y, lufs=round(luidheid(w), 1), piek=round(float(20 * np.log10(np.abs(w).max())), 1),
        gat=round(float(np.diff(aan).max() * .01), 2) if len(aan) > 1 else 0, voor=round(float(aan[0] * .01), 2), na=round(float(len(w) / SR - (aan[-1] + 1) * .01), 2), slot=round(float(d[-6:].max()), 1), duur=round(len(w) / SR, 2), vorm=vorm)
    q["mis"] = [x for x, k in (("vorm", vorm != "vorbis,24000,1"), ("volume", abs(q["lufs"] - LUFS) > (3 if los else 1.5)), ("stilte", q["gat"] > .75 or q["voor"] > (.08 if not los else .3) or q["na"] > .4), ("afgekapt", q["na"] < .05)) if k]
    if not los: z = meet(M.lijn, a, r["tekst"]); q["ritme"], m = oordeel(z, FIGUREN[r["wie"]]["snel"]); q["vlot"], q["tempo"] = z["vlot"], z["tempo"]; q["mis"] += m
    if r["soort"] == "letter":                                                          # een letternaam schrijft geen luisteraar vast op: hij kiest uit de 27 namen (letters.py)
        w16 = naar16(w); z = KIES(w16); l = r["letter"]; best = {n: max(z[n], key=z[n].get) for n in z}
        q |= dict(fout=int(best["whisper"] != l), tiny=int(KIES.tiny(w16)[0] != l), gehoord=best["whisper"], klanken=best["klanken"], kans=[round(z[n][l], 2) for n in ("whisper", "klanken")], hoogte=round(letters.hoogte(w16)))
        q["klinker"] = KLINK(l, w16)
        if q["fout"]: q["mis"].append("klinkt als " + q["gehoord"])
        if q["klinker"] and next(iter(q["klinker"])) != letters.KLINKER[l]: q["mis"].append("de klinker is meer " + next(iter(q["klinker"])))
        if q["voor"] > .05: q["mis"].append("stilte vooraan")
    K.append(q)
    for n in NAMEN if not los else []:
        a_, b_ = [len(re.findall(rf"\b{n.lower()}\b", norm(x))) for x in (r["tekst"], t)]; c_ = len(re.findall(rf"\b{n.lower()}\b", norm(y)))
        if a_: naam[n]["gezegd"] += a_; naam[n]["Whisper"] += min(a_, b_); naam[n]["tinyasr"] += min(a_, c_)
        if a_ and b_ < a_: naam[n]["W: " + " ".join(v for u, v in verschil(r["tekst"], t))] += 1
    if len(K) % 100 == 0: print(len(K), flush=True)
json.dump(dict(mist=mist, namen=naam, regels=K), open(uit, "w"), ensure_ascii=False, indent=0)
print(f"{len(K)} bestanden, {len(mist)} ontbreken {mist[:8]}")
for s in dict.fromkeys(q["soort"] for q in K):
    k = [q for q in K if q["soort"] == s]; n = sum(len(norm(q["tekst"]).split()) for q in k)
    print(f"{s:6} {len(k)} bestanden, {n} woorden; anders verstaan: Whisper {sum(q['fout'] for q in k)} ({100 * sum(q['fout'] for q in k) / n:.1f} %) in {sum(q['fout'] > 0 for q in k)}, tinyasr {sum(q['tiny'] for q in k)} ({100 * sum(q['tiny'] for q in k) / n:.1f} %) in {sum(q['tiny'] > 0 for q in k)}; LUFS {min(q['lufs'] for q in k)} tot {max(q['lufs'] for q in k)}; langste stilte {max(q['gat'] for q in k)} s")
for f in dict.fromkeys(q["wie"] for q in K if "vlot" in q):
    k = [q for q in K if q["wie"] == f and "vlot" in q]; v = np.array([q["vlot"] for q in k]); print(f"  ritme {f:9} {len(k):4} zinnen, vlot {v.mean():.2f} ({np.percentile(v, 5):.1f} tot {np.percentile(v, 95):.1f}), {sum(q['ritme'] > .4 for q in k)} buiten het ritme")
for n, c in naam.items(): print(f"  {n:10} {dict(c)}")
for q in K:
    if q["id"].startswith("letter/"): print(f"LETTER {q['id'][7:]:2} {q['tekst']:10} Whisper kiest {q['gehoord']:2} {q['kans'][0]:.2f}, klanken {q['klanken']:2} {q['kans'][1]:.2f}, tinyasr schrijft {q['tiny_gehoord']!r}, klinker {' '.join(f'{k} {v:.0f}' for k, v in list(q['klinker'].items())[:2]) or '-'}; {q['duur']} s, stil vooraan {q['voor']} en erna {q['na']}, {q['lufs']} LUFS, {q['hoogte']} Hz")
for q in K:
    if q["mis"]: print("MIS", q["id"], q["mis"], {x: q[x] for x in ("lufs", "piek", "gat", "voor", "na", "duur", "vlot", "ritme") if x in q})
for q in K:
    if q["fout"]: print(f"ANDERS {q['id']} | {q['tekst']} | W: {q['gehoord']} | T: {q['tiny_gehoord']}")
