#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet wat maak.py maakte in het spel: Ogg Vorbis 24 kHz mono, en gemaakt/<aflevering>.json (kenmerk en meting per woord).
  pak.py [aflevering1] [--kwaliteit 0]     haalt ook opnames weg die niet meer nodig zijn"""
import sys, os, json, glob, subprocess
import regels as R; from tekst import *
KW = sys.argv[sys.argv.index("--kwaliteit") + 1] if "--kwaliteit" in sys.argv else "0"
HOUD = ("k", "wie", "tekst", "soort", "duur", "fout", "gehoord", "tiny1", "tiny", "tiny_gehoord", "mis", "mos", "eigen", "poging")
alle = R.alle(); G = json.load(open(R.GEMAAKT)) if os.path.exists(R.GEMAAKT) else {}; nieuw, mist = {}, []; os.makedirs(R.STEMMEN + "/woord", exist_ok=True)
wissel = []
for r in alle:
    bron = f"{WERK}/uit/{r['id']}"; doel = f"{R.STEMMEN}/{r['id']}.ogg"; g = G.get(r["id"])
    if g and g["k"] == r["k"] and (g.get("geen") or g.get("q") == KW and os.path.exists(doel) and not (os.path.exists(bron + ".flac") and os.path.getmtime(bron + ".flac") > os.path.getmtime(doel))): nieuw[r["id"]] = g; continue
    u = json.load(open(bron + ".json")) if os.path.exists(bron + ".json") else None
    if not u or u["k"] != r["k"]:
        if g and g["k"] == r["k"] and os.path.exists(doel): nieuw[r["id"]] = g
        else: mist.append(r["id"])
        continue
    if u.get("geen"): nieuw[r["id"]] = {k: u[k] for k in ("k", "wie", "tekst", "soort", "geen")} | {"duur": 0}; continue      # een los woord dat niet goed te verstaan is: liever geen stem dan een verkeerd woord
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", bron + ".flac", "-ar", "24000", "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", KW, "-f", "ogg", doel + ".half"], check=True); wissel.append(doel)
    nieuw[r["id"]] = {k: u.get(k) for k in HOUD} | {"q": KW}
houd = {f"{R.STEMMEN}/{i}.ogg" for i, g in nieuw.items() if not g.get("geen")}; weg = [p for p in glob.glob(R.STEMMEN + "/**/*.ogg", recursive=True) if p not in houd]
for p in weg:
    os.remove(p)
    if os.path.exists(p + ".import"): os.remove(p + ".import")
def schrijf(pad, tekst):
    open(pad + ".half", "w").write(tekst); os.replace(pad + ".half", pad)
for p in wissel: os.replace(p + ".half", p)               # alles eerst klaar, dan in een keer verwisselen: wie het spel nu bouwt treft nooit een half brok
os.makedirs(os.path.dirname(R.GEMAAKT), exist_ok=True); rij = ",\n".join(f"{json.dumps(i)}: {json.dumps(g, ensure_ascii=False)}" for i, g in nieuw.items()); schrijf(R.GEMAAKT, "{\n" + rij + "\n}\n")
print(f"{len(wissel)} nieuw ingepakt, {len(weg)} oude weg, {len(nieuw)} van {len(alle)} klaar, {len(mist)} ontbreken" + (": " + ", ".join(mist[:12]) if mist else ""))
geen = [g["tekst"] for g in nieuw.values() if g.get("geen")]
if geen: print("  zonder opname (niet goed te verstaan):", " ".join(geen))
print(f"  samen {sum(map(os.path.getsize, houd)) / 1e6:.2f} MB")
sys.exit(1 if mist else 0)
