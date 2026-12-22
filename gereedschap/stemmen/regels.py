#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Welke regels een stem nodig hebben, en welke daarvan nog gemaakt moeten worden.
  regels.py [aflevering1]          schrijft WERK/regels.json (alles) en telt; --lijst toont wat ontbreekt of veranderde
De lijst komt uit toets_inhoud.mjs --lijst. Soorten: dier = wat een figuur zegt; grap = de zin van een klikgrapje op een plek, door Komma;
kind = de zinnen die het kind leest, door Komma, voor een getikt kaartje;
code = vaste zinnen die nog alleen in LeesRonde.VAST staan, door Komma; woord = elk woord uit de kindzinnen los, door Komma, voor het voorzeggen."""
import sys, os, re, json, subprocess, hashlib
from tekst import *
AFL = next((a for a in sys.argv[1:] if not a.startswith("-")), "aflevering1"); SPEL = f"{WORTEL}/spel/verhaal/{AFL}"; STEMMEN = SPEL + "/stemmen"
GEMAAKT = f"{HIER}/gemaakt/{AFL}.json"; MAATJE = "komma"; EERST = "komma dons bol roest knol flap dommel tjilp".split(); VERSIE = "1"          # hoog VERSIE op als alles opnieuw moet
def kaal(w): return "".join(c for c in w.lower() if c.upper() != c.lower())         # hetzelfde als Voorzeg.kaal() in het spel
def ankerkenmerk(f): return hashlib.sha256(open(f"{HIER}/ankers/{f}.flac", "rb").read()).hexdigest()[:12]
def alle():
    bron = json.load(open(SPEL + "/aflevering.json")); uit = {}
    def doe(id, wie, tekst, soort):
        if id not in uit: uit[id] = dict(id=id, wie=wie, tekst=tekst, soort=soort)
    kind = [c["zin"] for g in bron["gesprekken"].values() for k in g["knopen"].values() for c in k.get("kies", [])] + [r for l in bron["leesdingen"].values() for r in l["regels"]]
    kind += [[r["id"], r["tekst"]] for r in bron.get("lied", [])]
    for i, t in kind: doe(i, MAATJE, t, "kind")
    p = subprocess.run([os.environ.get("NODE", "node"), WORTEL + "/gereedschap/spel/toets_inhoud.mjs", SPEL + "/aflevering.json", "--plekken", WORTEL + "/spel/plekken", "--lijst"], capture_output=True, text=True)
    for r in p.stdout.splitlines():
        if r.count("\t") == 2: i, w, t = r.split("\t"); doe(i, bron["figuren"][w]["stem"], t, "dier" if i.startswith(f"a{bron['nummer']}_") else "grap")
    if not any(r["soort"] == "dier" for r in uit.values()): sys.exit("toets_inhoud.mjs --lijst gaf geen zinnen: " + p.stderr[-400:])
    code = open(WORTEL + "/spel/schermen/lezen/ronde.gd").read(); blok = re.search(r"const VAST := \{(.*?)\n\}", code, re.S)
    for soort, rij in re.findall(r'"(\w+)": \[(\[.*?\])\],?\n', blok[1] + "\n") if blok else []:
        if soort not in bron["vast"]:
            for n, t in enumerate(re.findall(r'"([^"]*)"\]', rij), 1): doe(f"a{bron['nummer']}_vast_{soort}_{n}", MAATJE, t, "code")
    for _, t in kind:
        for w in t.split(" "):
            if kaal(w): doe("woord/" + kaal(w), MAATJE, kaal(w), "woord")
    for r in list(uit.values()):                                                # geen anker = geen stem: die figuur praat met tekst alleen
        if not os.path.exists(f"{HIER}/ankers/{r['wie']}.flac"): del uit[r["id"]]
    ank = {f: ankerkenmerk(f) for f in {r["wie"] for r in uit.values()}}
    for r in uit.values(): r["k"] = kenmerk(VERSIE, r["soort"] == "woord", r["wie"], ank[r["wie"]], spreek(r["tekst"]), *([FIGUREN[r["wie"]]["ankertempo"]] if "ankertempo" in FIGUREN[r["wie"]] and r["soort"] != "woord" else []))
    return list(uit.values())
def te_doen(regels):
    G = json.load(open(GEMAAKT)) if os.path.exists(GEMAAKT) else {}
    return [r for r in regels if (g := G.get(r["id"], {})).get("k") != r["k"] or r["soort"] != "woord" and g.get("ritme") is None or not (g.get("geen") or os.path.exists(f"{STEMMEN}/{r['id']}.ogg"))]
if __name__ == "__main__":
    R = alle(); T = sorted(te_doen(R), key=lambda r: (("dier", "code", "kind", "grap", "woord").index(r["soort"]), EERST.index(r["wie"]) if r["wie"] in EERST else 99)); os.makedirs(WERK, exist_ok=True); json.dump(R, open(WERK + "/regels.json", "w"), ensure_ascii=False, indent=0)
    json.dump(T, open(WERK + "/te_doen.json", "w"), ensure_ascii=False, indent=0)
    tel = lambda l, x: ", ".join(f"{k} {sum(r[x] == k for r in l)}" for k in dict.fromkeys(r[x] for r in l))
    print(f"{len(R)} regels ({tel(R, 'soort')}); te maken: {len(T)}" + (f" ({tel(T, 'soort')})" if T else ""))
    if "--lijst" in sys.argv: print("\n".join(f"{r['id']}\t{r['wie']}\t{r['tekst']}" for r in T))
