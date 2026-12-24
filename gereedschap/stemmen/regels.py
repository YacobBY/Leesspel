#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat er in een aflevering een opname nodig heeft, en wat daarvan nog gemaakt moet worden.
  regels.py [aflevering1]          schrijft WERK/regels.json (alles) en telt; --lijst toont wat ontbreekt of veranderde; --erbij = te_doen.json aanvullen (meer afleveringen in een keer)
Soorten: dier = wat een figuur zegt, met zijn eigen stem; kind = de kaartjes die het kind leest, grap = de zin van een klikgrapje, woord = elk woord dat het kind leest, ook in de ballonnen, los (de hulp bij
een moeilijk woord), alle drie door Komma. letter = de naam van een letter (tekst.py), voor het spellen; ook door Komma, alleen bij aflevering 1. Een woord van een letter ("Het is een k.") is die letternaam. Geen anker in ankers/ = geen stem: die figuur praat dierentaal.
Zinnen zoekt het spel alleen in de map van de aflevering zelf, dus die is compleet. Een woord zoekt het ook in die van aflevering 1: een latere aflevering krijgt alleen haar nieuwe woorden.
De teksten komen uit STEMMEN_VERHAAL (een map als spel/verhaal, met het spel eromheen; gewoonlijk die van hier)."""
import sys, os, json, hashlib, re, glob, subprocess
from tekst import *; from schermen import beginzinnen, kindzinnen, schermen, gevuld, varianten, lees_dal, spelzinnen, is_los, losse_spelletjes, VERHAAL
AFL = next((a for a in sys.argv[1:] if not a.startswith("-")), "aflevering1"); STEMMEN = f"{WORTEL}/spel/verhaal/{AFL}/stemmen"
GEMAAKT = f"{HIER}/gemaakt/{AFL}.json"; MAATJE = "komma"; VERSIE = "1"          # hoog VERSIE op als alles opnieuw moet
WAARDEN = 9         # zoveel opnames mag een zin met een zelfgekozen naam erin kosten ("{wagon} vertrekt nooit."); meer: dierentaal
BALLON = 1          # woorden van zoveel letters of meer uit de ballonnen van de dieren doen ook mee: het kind leest die zelf en mag elk woord vasthouden (0 = niet)
GRAP = 1            # 1 = ook de woorden uit de klikgrapjes: een tik op een woord in de ballon van het maatje spelt het (zonder opname zegt de stem van het toestel het)
LOS = 0             # 1 = ook de woorden van de spelletjes zoals ze buiten het verhaal te spelen zijn (alle borden, wolken en treinen), bij aflevering 1
def kaal(w): return "".join(c for c in w.lower() if c.upper() != c.lower())         # hetzelfde als Voorzeg.kaal() in het spel
def opnamen(zin):
    """De naam van de opname van elk woord, hetzelfde als Voorzeg.heel_woord(): foto's -> foto_s, zo'n -> zo_n, en 's hoort bij het woord erna: s_avonds."""
    W = zin.replace("’", "'").split(" "); uit = []
    for i, w in enumerate(W):
        if kaal(w) == "s" and "'s" in w.lower(): uit.append("s_" + kaal(W[i + 1]) if i + 1 < len(W) else "s")
        else: uit.append("_".join(filter(None, map(kaal, w.split("'")))))
    return uit
def hardop(naam): return "'s " + naam[2:] if naam.startswith("s_") else naam.replace("_", "'")       # en terug: wat er te zeggen is
def ankerkenmerk(f): return hashlib.sha256(open(f"{HIER}/ankers/{f}.flac", "rb").read()).hexdigest()[:12]
def lees(afl): return json.load(open(f"{VERHAAL}/{afl}/aflevering.json"))
def zinnen(x, figuren):
    """-> (wat het kind leest: [[id, tekst], ...], wat de dieren zeggen: [[id, wie, gevoel, tekst], ...])"""
    kind, dier = [], []
    if isinstance(x, dict):
        for k, v in x.items():
            for z in [v] if k == "zin" else v if k == "regels" and isinstance(v, list) else []:
                if isinstance(z, list) and len(z) == 2 and all(isinstance(q, str) for q in z): kind.append(z)
            a, b = zinnen(v, figuren); kind += a; dier += b
    elif isinstance(x, list):
        if len(x) >= 4 and isinstance(x[1], str) and x[1] in figuren and isinstance(x[3], str) and re.match(r"[a-z]\d+_", x[0]): dier.append(x)
        else:
            for v in x: a, b = zinnen(v, figuren); kind += a; dier += b
    return kind, dier
def van_een_ding(x):
    """Wat een ding zegt (de slee: "de vis", "het rek"): er staat geen figuur bij, dus het krijgt geen stem, maar de woorden in de ballon zijn wel aan te tikken."""
    if isinstance(x, dict): return [z for v in x.values() for z in van_een_ding(v)]
    if not isinstance(x, list): return []
    return [x[3]] if len(x) >= 4 and x[1] == "" and all(isinstance(q, str) for q in x[:4]) and re.match(r"[a-z]\d+_", x[0]) else [z for v in x for z in van_een_ding(v)]
def woorden_van(afl):
    """Elk woord dat het kind in deze aflevering leest, kaal en een keer."""
    b = lees(afl); kind, dier = zinnen(b, b["figuren"]); t = [z[1] for z in kind] + [r["tekst"] for r in b.get("lied", [])]
    if b["formaat"] > 1: t = kindzinnen(afl)                                     # ook wat de speelvormen zelf maken, de titel en het plakboek
    t += [z for s in (b.get("spelen") or {}).values() if is_los(s["vorm"]) for z in spelzinnen(s["vorm"], s["in"], s.get("hints", []))]
    if afl == "aflevering1": t += beginzinnen()                                   # de film, en de vragen eromheen
    if LOS and afl == "aflevering1": t += [z for vorm, i in losse_spelletjes() for z in spelzinnen(vorm, i)]
    if GRAP: t += [v for _, z in grapjes(b) for v in varianten(z, lees_dal().get("waarden", {}))]
    t += van_een_ding(b.get("spelen"))
    W = lees_dal().get("waarden", {}); return dict.fromkeys(w for z in t for w in opnamen(z)), [v for z in dier for v in varianten(z[3], W)]
def grapjes(b):
    """[(id, tekst)] van de klikgrapjes. Zegt een grapje onder een voorwaarde iets anders, dan weet het spel aan het id niet welke zin het is: geen stem."""
    p = subprocess.run([os.environ.get("NODE", "node"), f"{VERHAAL}/../../gereedschap/spel/toets_inhoud.mjs", f"{VERHAAL}/{b['id']}/aflevering.json", "--plekken", f"{VERHAAL}/../plekken", "--lijst"], capture_output=True, text=True)
    rij = [r.split("\t") for r in p.stdout.splitlines() if r.count("\t") == 2]; rij = [(i, t) for i, _, t in rij if not re.match(r"[a-z]\d+_", i)]
    if not rij: sys.exit("toets_inhoud.mjs --lijst gaf geen grapjes: " + p.stderr[-400:])
    twee = {re.sub(r"_\d$", "", i) for i, _ in rij if re.search(r"_\d$", i)} | {g.replace("/", "_") + e for g, v in b["wereld"].get("grapjes", {}).items() if "als" in v for k, e in (("zin", ""), ("derde_zin", "_derde")) if k in v}
    return [(i, t) for i, t in rij if re.sub(r"_\d$", "", i) not in twee]
def alle():
    b = lees(AFL); W = lees_dal().get("waarden", {}); uit = {}; _, dier = zinnen({k: v for k, v in b.items() if k != "later"}, b["figuren"]); kind, _ = zinnen(b["gesprekken"], b["figuren"])
    vol = json.dumps(b); kind += [z for s in schermen(AFL) if s["soort"] in ("kies", "een") or s["soort"] == "samen" and len(s["zinnen"]) == 1 for z in s["zinnen"] if json.dumps(list(z)) in vol]      # niet: een tekst met meer regels (die leest het kind),
                                                                                       # en wat een speelvorm of het plakboek zelf maakt (toets_pakketten.mjs kent die tekst niet en laat zo'n opname thuis)
    def doe(i, wie, tekst, soort):
        V = gevuld(tekst, W); wie = wie.split("@")[0]                                 # mol@lamp is de mol met een kap op
        if len(V) > WAARDEN or not os.path.exists(f"{HIER}/ankers/{wie}.flac") or "zzz" in tekst.lower(): return       # snurken kan de luisteraar niet nakijken
        for w, t in V: uit.setdefault(i + w, dict(id=i + w, wie=wie, tekst=t, soort=soort))
    for i, w, _, t, *_ in dier: doe(i, b["figuren"][w]["stem"], t, "dier")
    for i, t in kind: doe(i, MAATJE, t, "kind")
    for i, t in grapjes(b): doe(i, MAATJE, t, "grap")
    if AFL == "aflevering1":                                                       # de namen van een teken, bij de letters
        for n, t in TEKENS.items(): doe("letter/" + n, MAATJE, t, "kind")
    ank = {f: ankerkenmerk(f) for f in {r["wie"] for r in uit.values()} | {MAATJE}}
    for r in uit.values(): r["k"] = kenmerk(VERSIE, False, r["wie"], ank[r["wie"]], spreek(r["tekst"]), *([FIGUREN[r["wie"]]["ankertempo"]] if "ankertempo" in FIGUREN[r["wie"]] else [])); r["bron"] = "zin/" + r["k"]      # dezelfde zin in twee afleveringen: een opname
    def woorden(afl): kind, dier = woorden_van(afl); return dict.fromkeys(list(kind) + [w for t in dier for w in opnamen(t) if BALLON and len(w) >= BALLON])
    al = woorden("aflevering1") if AFL != "aflevering1" else {}
    def letter(i, l): return dict(id=i, wie=MAATJE, tekst=LETTERS[l], soort="letter", letter=l, k=kenmerk(VERSIE, "letter", MAATJE, ank[MAATJE], LETTERS[l]), bron="letter/" + l)
    def woord(w): return letter("woord/" + w, w) if w in LETTERS and len(w) == 1 else dict(id="woord/" + w, wie=MAATJE, tekst=hardop(w), soort="woord", k=kenmerk(VERSIE, True, MAATJE, ank[MAATJE], spreek(hardop(w))), bron="woord/" + w)
    return list(uit.values()) + ([letter("letter/" + l, l) for l in LETTERS] if AFL == "aflevering1" else []) + [woord(w) for w in woorden(AFL) if w and w not in al]
def gemaakt(): return json.load(open(GEMAAKT)) if os.path.exists(GEMAAKT) else {}
def elders():
    """{kenmerk: (regel, bestand of None)}: wat al in een andere aflevering zit, of daar niet lukte."""
    uit = {}
    for f in sorted(glob.glob(HIER + "/gemaakt/*.json")):
        for i, g in json.load(open(f)).items():
            p = f"{WORTEL}/spel/verhaal/{os.path.basename(f)[:-5]}/stemmen/{i}.ogg"
            if f != GEMAAKT and g["soort"] != "woord" and (g.get("geen") or os.path.exists(p)): uit[g["k"]] = (g, None if g.get("geen") else p)
    return uit
def te_doen(regels):
    G, E = gemaakt(), elders()
    return [r for r in regels if r["k"] not in E and ((g := G.get(r["id"], {})).get("k") != r["k"] or not (g.get("geen") or os.path.exists(f"{STEMMEN}/{r['id']}.ogg")))]
if __name__ == "__main__":
    R = alle(); T = te_doen(R); G = gemaakt(); os.makedirs(WERK, exist_ok=True); json.dump([r | dict(geen=bool(G.get(r["id"], {}).get("geen"))) for r in R], open(WERK + "/regels.json", "w"), ensure_ascii=False, indent=0)
    oud = json.load(open(WERK + "/te_doen.json")) if "--erbij" in sys.argv and os.path.exists(WERK + "/te_doen.json") else []; gehad = {q["bron"] for q in oud}
    oud += [r for r in {r["bron"]: r for r in T}.values() if r["bron"] not in gehad]; oud.sort(key=lambda r: ("dier", "kind", "grap", "letter", "woord").index(r["soort"]))      # wat de dieren zeggen eerst
    json.dump(oud, open(WERK + "/te_doen.json", "w"), ensure_ascii=False, indent=0)
    tel = lambda l: ", ".join(f"{k} {sum(r['soort'] == k for r in l)}" for k in dict.fromkeys(r["soort"] for r in l))
    print(f"{AFL}: {len(R)} regels ({tel(R)}); te maken: {len(T)}" + (f" ({tel(T)})" if T else ""))
    if "--lijst" in sys.argv: print("\n".join(f"{r['id']}\t{r['wie']}\t{r['tekst']}" for r in T))
