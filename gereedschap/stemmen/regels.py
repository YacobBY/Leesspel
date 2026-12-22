#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Welke losse woorden een opname nodig hebben (de hulp bij een moeilijk woord), en welke daarvan nog gemaakt moeten worden.
  regels.py [aflevering1]          schrijft WERK/regels.json (alles) en telt; --lijst toont wat ontbreekt of veranderde
Elk woord uit de zinnen die het kind leest, los ingesproken door Komma. De dieren zelf praten in dierentaal (gereedschap/geluid/taal.py) en staan hier dus niet bij."""
import sys, os, json, hashlib
from tekst import *
AFL = next((a for a in sys.argv[1:] if not a.startswith("-")), "aflevering1"); SPEL = f"{WORTEL}/spel/verhaal/{AFL}"; STEMMEN = SPEL + "/stemmen"
GEMAAKT = f"{HIER}/gemaakt/{AFL}.json"; MAATJE = "komma"; VERSIE = "1"          # hoog VERSIE op als alles opnieuw moet
def kaal(w): return "".join(c for c in w.lower() if c.upper() != c.lower())         # hetzelfde als Voorzeg.kaal() in het spel
def ankerkenmerk(f): return hashlib.sha256(open(f"{HIER}/ankers/{f}.flac", "rb").read()).hexdigest()[:12]
BALLON = 0          # zet op 5 om ook woorden van vijf letters of meer uit de ballonnen van de dieren te maken (ongeveer 600 woorden, 3 MB)
def zinnen(x, figuren):
    """-> (wat het kind leest, wat de dieren zeggen)"""
    kind, dier = [], []
    if isinstance(x, dict):
        for k, v in x.items():
            for z in [v] if k == "zin" else v if k == "regels" and isinstance(v, list) else []:
                if isinstance(z, list) and len(z) == 2 and all(isinstance(q, str) for q in z): kind.append(z[1])
            a, b = zinnen(v, figuren); kind += a; dier += b
    elif isinstance(x, list):
        if len(x) >= 4 and isinstance(x[1], str) and x[1] in figuren and isinstance(x[3], str): dier.append(x[3])
        else:
            for v in x: a, b = zinnen(v, figuren); kind += a; dier += b
    return kind, dier
def alle():
    bron = json.load(open(SPEL + "/aflevering.json")); kind, dier = zinnen(bron, bron["figuren"]); kind += [r["tekst"] for r in bron.get("lied", [])]; ank = ankerkenmerk(MAATJE)
    if not kind: sys.exit("geen kindzinnen gevonden in " + SPEL)
    woorden = [kaal(w) for t in kind for w in t.split(" ")] + ([w for t in dier for w in map(kaal, t.split(" ")) if len(w) >= BALLON] if BALLON else [])
    return [dict(id="woord/" + w, wie=MAATJE, tekst=w, soort="woord", k=kenmerk(VERSIE, True, MAATJE, ank, spreek(w))) for w in dict.fromkeys(woorden) if w]
def te_doen(regels):
    G = json.load(open(GEMAAKT)) if os.path.exists(GEMAAKT) else {}
    return [r for r in regels if (g := G.get(r["id"], {})).get("k") != r["k"] or not (g.get("geen") or os.path.exists(f"{STEMMEN}/{r['id']}.ogg"))]
if __name__ == "__main__":
    R = alle(); T = te_doen(R); os.makedirs(WERK, exist_ok=True); json.dump(R, open(WERK + "/regels.json", "w"), ensure_ascii=False, indent=0)
    json.dump(T, open(WERK + "/te_doen.json", "w"), ensure_ascii=False, indent=0)
    print(f"{len(R)} woorden; te maken: {len(T)}")
    if "--lijst" in sys.argv: print("\n".join(f"{r['id']}\t{r['wie']}\t{r['tekst']}" for r in T))
