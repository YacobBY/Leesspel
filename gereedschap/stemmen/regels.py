#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Welke losse woorden een opname nodig hebben (de hulp bij een moeilijk woord), en welke daarvan nog gemaakt moeten worden.
  regels.py [aflevering1]          schrijft WERK/regels.json (alles) en telt; --lijst toont wat ontbreekt of veranderde; --erbij = te_doen.json aanvullen (meer afleveringen in een keer)
Elk woord uit de zinnen die het kind leest (schermen.py), los ingesproken door Komma. De dieren zelf praten in dierentaal (gereedschap/geluid/taal.py) en staan hier dus niet bij.
Een latere aflevering krijgt alles wat niet in aflevering 1 zit: het spel zoekt in haar eigen map en dan in die van aflevering 1, nergens anders."""
import sys, os, json, hashlib, re
from tekst import *; from schermen import kindzinnen
AFL = next((a for a in sys.argv[1:] if not a.startswith("-")), "aflevering1"); SPEL = f"{WORTEL}/spel/verhaal/{AFL}"; STEMMEN = SPEL + "/stemmen"
GEMAAKT = f"{HIER}/gemaakt/{AFL}.json"; MAATJE = "komma"; VERSIE = "1"          # hoog VERSIE op als alles opnieuw moet
def kaal(w): return "".join(c for c in w.lower() if c.upper() != c.lower())         # hetzelfde als Voorzeg.kaal() in het spel
def ankerkenmerk(f): return hashlib.sha256(open(f"{HIER}/ankers/{f}.flac", "rb").read()).hexdigest()[:12]
BALLON = 1          # woorden van zoveel letters of meer uit de ballonnen van de dieren doen ook mee: het kind leest die zelf en mag elk woord vasthouden (0 = niet)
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
def woorden_van(afl):
    """Elk woord dat het kind in deze aflevering leest, kaal en een keer."""
    b = json.load(open(f"{WORTEL}/spel/verhaal/{afl}/aflevering.json")); t, dier = zinnen(b, b["figuren"]); t += [r["tekst"] for r in b.get("lied", [])]
    if b["formaat"] > 1: t = kindzinnen(afl)                                     # ook wat de speelvormen zelf maken, de titel en het plakboek
    return dict.fromkeys(kaal(w) for z in t for w in z.split(" ")), dier
def alle():
    kind, dier = woorden_van(AFL)
    if AFL != "aflevering1": kind = [w for w in kind if w not in woorden_van("aflevering1")[0]]
    ank = ankerkenmerk(MAATJE)
    if not kind: sys.exit("geen kindzinnen gevonden in " + SPEL)
    woorden = list(kind) + ([w for t in dier for w in map(kaal, t.split(" ")) if len(w) >= BALLON] if BALLON else [])
    return [dict(id="woord/" + w, wie=MAATJE, tekst=w, soort="woord", k=kenmerk(VERSIE, True, MAATJE, ank, spreek(w))) for w in dict.fromkeys(woorden) if w]
def te_doen(regels):
    G = json.load(open(GEMAAKT)) if os.path.exists(GEMAAKT) else {}
    return [r for r in regels if (g := G.get(r["id"], {})).get("k") != r["k"] or not (g.get("geen") or os.path.exists(f"{STEMMEN}/{r['id']}.ogg"))]
if __name__ == "__main__":
    R = alle(); T = te_doen(R); os.makedirs(WERK, exist_ok=True); json.dump(R, open(WERK + "/regels.json", "w"), ensure_ascii=False, indent=0)
    oud = json.load(open(WERK + "/te_doen.json")) if "--erbij" in sys.argv else []
    json.dump(oud + [r for r in T if r["id"] not in {q["id"] for q in oud}], open(WERK + "/te_doen.json", "w"), ensure_ascii=False, indent=0)
    print(f"{AFL}: {len(R)} woorden; te maken: {len(T)}")
    if "--lijst" in sys.argv: print("\n".join(f"{r['id']}\t{r['wie']}\t{r['tekst']}" for r in T))
