#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""IJkt de ritmemaat op echte Nederlandse voorlezers en schrijft ritme.json (percentielen per soort pauze, tempo, rek).
  ritme_ijk.py <map met data>     cml/*.parquet (CML-TTS Dutch: luisterboeken met leestekens, CC BY 4.0) en fleurs/ (FLEURS nl_nl, CC BY 4.0)"""
import sys, io, glob, json, collections, numpy as np, pandas as pd, soundfile as sf, librosa
from ritme import *
data = sys.argv[1]; L = Lijn(); Q = []; rng = np.random.default_rng(1)
def doe(a, sr, tekst, bron, wie):
    a = a if a.ndim == 1 else a.mean(1); a = librosa.resample(a, orig_sr=sr, target_sr=16000) if sr != 16000 else a
    if len(a) > 16000 * 20 or re.search(r"\d{3}", tekst): return
    try: q = meet(L, a, tekst)
    except Exception as e: print("overgeslagen", repr(e)[:80]); return
    q.update(bron=bron, wie=str(wie), tekst=tekst); Q.append(q)
    if len(Q) % 100 == 0: print(len(Q), flush=True)
for p in sorted(glob.glob(data + "/cml/*.parquet")):
    d = pd.read_parquet(p); d = d[d.levenshtein > .9] if "levenshtein" in d else d; kol = next(c for c in ("text", "transcript", "sentence", "transcription") if c in d); wie = next((c for c in ("speaker_id", "client_id", "speaker") if c in d), None)
    for _, g in d.groupby(wie) if wie else [(0, d)]:
        for _, r in g.sample(min(len(g), 45), random_state=1).iterrows():
            a, sr = sf.read(io.BytesIO(r.audio["bytes"]), dtype="float32"); doe(a, sr, r[kol], "cml", r[wie] if wie else 0)
    print(p[-45:], len(Q), flush=True)
for r in list(open(data + "/fleurs/dev.tsv"))[::2]:
    c = r.rstrip("\n").split("\t"); p = glob.glob(f"{data}/fleurs/dev/**/{c[1]}", recursive=True)
    if p: a, sr = sf.read(p[0], dtype="float32"); doe(a, sr, c[2], "fleurs", c[-1])
json.dump(Q, open(WERK + "/ijk.json", "w"), ensure_ascii=False); z = np.array([q["zeker"] for q in Q]); print("zeker", np.percentile(z, [5, 25, 50, 75]))
Q = [q for q in Q if q["zeker"] > -.35]; uit = {}
def pc(x): return dict(n=len(x), **{f"p{k}": round(float(np.percentile(x, k)), 2) for k in (5, 10, 25, 50, 75, 90, 95)}) if len(x) else {}
# verwachte duur van een zinsdeel: kleinste kwadraten, met per lezer een eigen tempo
D = [(q["wie"], bouw(t), s) for q in Q if q["bron"] == "cml" for t, s in q["duren"] if lettergrepen(t) >= 3 and lettergrepen(t) / s < 12]; W = np.array([d[0] for d in D]); X = np.array([d[1] for d in D], float); Y = np.array([d[2] for d in D]); f = np.ones(len(Y)); g = 1 / np.sqrt(X[:, 0])
for _ in range(20):
    c = np.linalg.lstsq(X * g[:, None], Y / f * g, rcond=None)[0]
    for w in set(W): f[W == w] = np.median(Y[W == w] / (X[W == w] @ c))
    f /= np.median([f[W == w][0] for w in set(W)])
uit["duur"] = [round(float(x), 4) for x in c]; uit["lezers"] = {w: round(float(1 / f[W == w][0]), 2) for w in sorted(set(W))}      # hoeveel vlotter of trager dan de gewone voorlezer
for q in Q: q["vlot"] = GEWOON * sum(float(np.dot(bouw(t), c)) for t, _ in q["duren"]) / sum(s for _, s in q["duren"])
for b in ("cml", "fleurs"):
    q_ = [q for q in Q if q["bron"] == b]; u = uit[b] = dict(zinnen=len(q_), lezers=len({q["wie"] for q in q_})) | {k: pc([q[k] for q in q_ if q[k]]) for k in ("tempo", "lps", "vlot", "rek", "wissel")}
    for s in ("punt", "komma", "zinsdeel", "niets"):
        x = [p[2] for q in q_ for p in q["pauzes"] if p[1] == s]; u[s] = pc(x) | dict(met_pauze=round(float(np.mean(np.array(x) >= PAUZE)), 3) if x else 0)
json.dump(uit, open(HIER + "/ritme.json", "w"), indent=1)
for k, v in uit.items(): print(k, json.dumps(v) if not isinstance(v, dict) else "\n  " + "\n  ".join(f"{a} {b}" for a, b in v.items()))
