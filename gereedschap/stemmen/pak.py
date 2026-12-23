#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet wat maak.py maakte in het spel: Ogg Vorbis 24 kHz mono, en gemaakt/<aflevering>.json (kenmerk en meting per regel).
  pak.py [aflevering1] [--kwaliteit 0]     haalt ook opnames weg die niet meer nodig zijn
Een zin die niet goed genoeg is krijgt geen bestand (`geen` in gemaakt/): dan praat de figuur daar dierentaal. Komt er met herkans.py een betere, dan komt die er alsnog in."""
import sys, os, json, glob, shutil, subprocess
import regels as R; from tekst import *
KW = sys.argv[sys.argv.index("--kwaliteit") + 1] if "--kwaliteit" in sys.argv else "0"
HOUD = ("k", "wie", "tekst", "soort", "duur", "fout", "gehoord", "tiny1", "tiny", "tiny_gehoord", "mis", "mos", "eigen", "tempo", "vlot", "ritme", "ritmemis", "poging")
def goed(u):
    """Een los woord en een letternaam zijn al gekeurd. Een zin: elk woord verstaan (hoort Whisper er een anders en tinyasr niet, dan schrijft Whisper het alleen anders op), niets afgekapt, en hoogstens een kleinigheid in het ritme."""
    if u["soort"] in ("woord", "letter"): return not u.get("geen")
    fout, tiny = fouten(u["tekst"], u["gehoord"]), fouten(u["tekst"], u["tiny_gehoord"])                    # opnieuw geteld: in uitspraak.json kan er een schrijfwijze bij zijn
    return fout <= (0 if tiny else 1) and not u["mis"] and (not u["ritmemis"] or u["ritme"] <= .6)
alle = R.alle(); G = R.gemaakt(); E = R.elders(); nieuw, mist = {}, []; [os.makedirs(f"{R.STEMMEN}/{m}", exist_ok=True) for m in {os.path.dirname(r["id"]) for r in alle}]
wissel = []
for r in alle:
    i, k = r["id"], r["k"]; bron = f"{WERK}/uit/{r['bron']}"; doel = f"{R.STEMMEN}/{i}.ogg"; g = G.get(i, {}); er = g.get("k") == k and (g.get("geen") or os.path.exists(doel))
    u = json.load(open(bron + ".json")) if os.path.exists(bron + ".json") else {}; u = u if u.get("k") == k else None
    if u and goed(u) and not (er and not g.get("geen") and g.get("q") == KW and os.path.getmtime(bron + ".flac") <= os.path.getmtime(doel)):
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", bron + ".flac", "-ar", "24000", "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", KW, "-f", "ogg", doel + ".half"], check=True); wissel.append(doel)
        nieuw[i] = {x: u[x] for x in HOUD if x in u} | {"q": KW}
    elif er: nieuw[i] = g
    elif k in E:                                                                       # dezelfde zin zit al in een andere aflevering
        nieuw[i], p = E[k]
        if p: shutil.copy(p, doel + ".half"); wissel.append(doel)
    elif u: nieuw[i] = {x: u[x] for x in HOUD if x in u} | {"geen": True, "duur": 0}
    else: mist.append(i)
houd = {f"{R.STEMMEN}/{i}.ogg" for i, g in nieuw.items() if not g.get("geen")}; weg = [p for p in glob.glob(R.STEMMEN + "/**/*.ogg", recursive=True) if p not in houd and p not in wissel]
for p in weg:
    os.remove(p)
    if os.path.exists(p + ".import"): os.remove(p + ".import")
def schrijf(pad, tekst):
    open(pad + ".half", "w").write(tekst); os.replace(pad + ".half", pad)
for p in wissel: os.replace(p + ".half", p)               # alles eerst klaar, dan in een keer verwisselen: wie het spel nu bouwt treft nooit een half brok
os.makedirs(os.path.dirname(R.GEMAAKT), exist_ok=True); rij = ",\n".join(f"{json.dumps(i)}: {json.dumps(g, ensure_ascii=False)}" for i, g in nieuw.items()); schrijf(R.GEMAAKT, "{\n" + rij + "\n}\n")
print(f"{R.AFL}: {len(wissel)} nieuw ingepakt, {len(weg)} oude weg, {len(nieuw)} van {len(alle)} klaar, {len(mist)} ontbreken" + (": " + ", ".join(mist[:8]) if mist else ""))
for s in ("dier", "kind", "grap", "letter", "woord"):
    p = [f"{R.STEMMEN}/{i}.ogg" for i, g in nieuw.items() if g["soort"] == s and not g.get("geen")]; geen = [g["tekst"] for g in nieuw.values() if g["soort"] == s and g.get("geen")]
    if p or geen: print(f"  {s:6} {len(p):4} bestanden {sum(map(os.path.getsize, p)) / 1e6:6.2f} MB" + (f"; {len(geen)} zonder opname (niet goed genoeg): " + " | ".join(geen) if geen else ""))
sys.exit(1 if mist else 0)
