#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat leest het kind in een aflevering hardop? Per scherm dat er kan zijn: de zinnen die er samen staan, en wat er in de ballon staat.
  schermen.py aflevering2      toont ze.      from schermen import schermen, kindzinnen
Een scherm: {"waar", "soort": titel | kies | samen | een, "zinnen": [[id, tekst], ...], "ballon"}. Bij `samen` leest het kind alles achter elkaar.
De speelvormen (praatlijn, slee, slapers, koor, stenen) maken hun zinnen zelf; hier staat hetzelfde als in schermen/<vorm>/regels.gd, teksten().
Van de spelletjes die ook los te spelen zijn (er is een los.json) tellen alleen de woorden mee: spelzinnen()."""
import sys, os, re, glob, json, itertools
from tekst import WORTEL
VERHAAL = os.environ.get("STEMMEN_VERHAAL", WORTEL + "/spel/verhaal")            # hier staan de afleveringen; dal.json mag ergens anders staan zolang de motor nog niet is samengevoegd
DAL = os.environ.get("STEMMEN_DAL", VERHAAL + "/dal.json")
WIE = dict(soep="de soep", put="de put", kaas="de kaas", kar="de kar", gat="het gat", muis="de muis", hoed="de hoed")      # stenen/regels.gd
DOET = {k: k.replace("_", " ") for k in ("danst", "groeit", "slaapt", "zingt", "vliegt", "loopt_weg")}
def lees_dal(): return json.load(open(DAL)) if os.path.exists(DAL) else {}
def gevuld(t, W):
    """Een zin met een zelfgekozen naam erin ("{wagon} rijdt.") met elke waarde uit dal.json, zoals gereedschap/spel/invul.mjs: [(".trage_slak", "De Trage Slak rijdt."), ...]. Zonder naam: [("", zin)]."""
    uit = [({}, t)]; stukken = re.findall(r"(\{(\w+)(?:\.(\d))?(#)?\})", t)
    for alles, naam, deel, hek in dict.fromkeys(stukken):
        d = W[naam]; D = d.get("delen")
        if D and deel: w = list(D[int(deel) - 1].items())
        elif D: w = [("_".join(p), re.sub(r"\{(\d)\}", lambda m: D[int(m[1]) - 1][p[int(m[1]) - 1]], d.get("tekst", " ".join("{%d}" % (i + 1) for i in range(len(D)))))) for p in itertools.product(*D)]
        else: w = [(k, d.get("tekst", {}).get(k, k)) for k in d.get("uit", [])]
        uit = [(h | {alles: k}, z.replace(alles, k if hek else x)) for h, z in uit for k, x in w]
    return [("." + "+".join(h[s[0]] for s in stukken) if h else "", z) for h, z in uit]      # staat een naam er twee keer in, dan ook twee keer: ".lauw+lauw"
def varianten(t, W): return [z for _, z in gevuld(t, W)]
def _moet(v): return [] if v is None else [y for x in v[1:] for y in _moet(x)] if v[0] == "en" else [v]
def niet_samen(v, w):
    """Kunnen twee voorwaarden nooit tegelijk kloppen? (zoals toets_inhoud.mjs)"""
    niet = lambda a, b: a[0] == "niet" and a[1] == b
    return any(niet(a, b) or niet(b, a) or (a[0] == b[0] == "lot" and a[1] == b[1] and a[2:] != b[2:]) for a in _moet(v) for b in _moet(w))
def _zeg(l):
    """De laatste ballon van een lijst dierzinnen; bij {per: ...} de eerste keuze die er iets zegt."""
    for z in reversed(l or []):
        if isinstance(z, list): return z[3]
        if "tekst" in z: return z["tekst"]
        for k, v in z.items():
            if k != "per" and _zeg(v): return _zeg(v)
    return ""
def _kies(waar, kaarten, ballon):
    """De schermen van een knoop: hoogstens drie kaartjes, de sluitende onderaan (Aflevering.kaartjes). Elk kaartje komt minstens een keer voor, naast de kaartjes die erna aan de beurt zijn."""
    uit, gehad = [], set()
    for c in kaarten:
        if c["zin"][1] in gehad: continue
        n = kaarten.index(c); past = [c]
        for d in kaarten[n + 1:] + kaarten[:n]:
            if d["zin"][1] not in [p["zin"][1] for p in past] and not any(niet_samen(d.get("als"), p.get("als")) for p in past): past.append(d)
        dicht = [d for d in past if d.get("sluit")][:1]
        if c.get("sluit"): dicht = [c]
        rij = [d for d in past if not d.get("sluit")][:3 - len(dicht)] + dicht; gehad |= {d["zin"][1] for d in rij}
        uit.append(dict(waar=waar, soort="kies", zinnen=[d["zin"] for d in rij], ballon=ballon))
    return uit
BEGIN = ("intro/intro", "intro/plekje", "kiesdier/kiesdier", "luister/luister", "naam/naam")
def beginzinnen():
    """Wat het kind voor en na de film leest, van geen enkele aflevering: ook daar spelt een tik op een woord. Niet wat er voor grote mensen staat."""
    return [z for b in BEGIN for z in re.findall(r'"([A-Z][^"\n]*[.!?])"', open(f"{VERHAAL}/../schermen/{b}.gd").read()) if "grote mensen" not in z]
def _los(vorm): return f"{VERHAAL}/../schermen/{vorm}/los.json"
def is_los(vorm): return os.path.exists(_los(vorm))
def _teksten(x): return [x] if isinstance(x, str) else [t for y in (x.values() if isinstance(x, dict) else x if isinstance(x, list) else []) for t in _teksten(y)]
def spelzinnen(vorm, i, bij=()):
    """Elke zin die een los spelletje in de strook kan zetten, van de dieren en van het kind: wat er in regels.gd en zinnen.json tussen aanhalingstekens staat, de hints, en wat het verhaal meegeeft."""
    zin = lambda l: [t for t in l if re.match(r"[A-ZÀ-Ý].*[.!?]$", t)]; m = os.path.dirname(_los(vorm)); bron = open(m + "/regels.gd").read(); uit = _teksten(i) + _teksten(list(bij))
    if vorm == "letterbord":                                                         # alleen de borden die hier hangen
        borden = re.findall(r'^\t"(\w+)": (\{.*?\}),$', bron, re.M | re.S); vast = {b if isinstance(b, str) else b["id"] for b in i.get("borden", i.get("opgaven", []))}
        for n, blok in borden: bron = bron.replace(blok, "" if (n not in vast if vast else '"verhaal"' in blok) else blok)
    uit += re.findall(r'"((?:[^"\\]|\\.)*)"', re.sub(r"(?m)^\s*#.*$", "", bron))
    if os.path.exists(m + "/zinnen.json"): uit += _teksten(json.load(open(m + "/zinnen.json"))[i.get("loop", "slak")])
    for l in json.load(open(_los(vorm))):
        if l["in"].get("loop") == i.get("loop"): uit += _teksten(l["hints"])
    if vorm == "treinen": uit += ["Half kwart over voor uur komma één twee drie vier vijf zes zeven acht negen tien elf twaalf."]      # die plakt hij zelf aan elkaar
    return list(dict.fromkeys(zin(uit)))
def losse_spelletjes(): return [(l["vorm"], l["in"]) for f in sorted(glob.glob(_los("*"))) for l in json.load(open(f))]
def _spel(waar, vorm, i, leesdingen):
    S = lambda soort, z, ballon="", bij="": dict(waar=waar + bij, soort=soort, zinnen=z, ballon=ballon)
    if vorm == "praatlijn":
        z = [[q["id"], " ".join([q[s] if s != "staart" else " ".join(q[s]) for s in q.get("rij", i.get("rij", ["kop", "ding", "tal", "staart"])) if q.get(s)]) + "."] for q in i["zinnen"]]; k = i.get("kies", 1)
        return [S("kies" if k > 1 else "een", z[n:n + k] if n + k <= len(z) else (z + z)[n:n + k]) for n in range(0, len(z), k)]
    if vorm == "slee":
        paren = [("" if v is None else "." + v, p) for laag in i["borden"] for v, p in ([(None, laag)] if isinstance(laag, list) else laag.items())]
        return [S("kies", [b[1:] for b in p], _zeg(i.get("kies")), v) for v, p in paren] + ([S("samen", i["briefje"], "", ".briefje")] if i.get("briefje") else [])
    if vorm == "slapers":
        K = i["kaartjes"]
        if i.get("stuk"): rij = [(f".akte{n + 1}", a.get("kaartjes", list(a["bij"]))) for n, a in enumerate(i["akten"])]
        else:
            uit = {}
            for hier in itertools.product(*[s["pad"] + ([] if i.get("rond") else [None]) for s in i["slapers"]]):
                er = {k for h in hier if h for k in i["hinder"][h]["bij"]}; k = [q for q in K if q in er]
                if k: uit.setdefault(tuple(k), "." + "+".join(h or "bed" for h in hier))
            rij = [(v, k) for k, v in uit.items()]
        return [S("kies", [K[q] for q in k[:3]], _zeg(i.get("begin")), v) for v, k in rij]
    if vorm == "koor":
        z = lambda q: q if isinstance(q, list) else [q.get("id", ""), q["tekst"]]
        if i.get("deel") == "rijm": return [S("samen", leesdingen[i["leesding"]]["regels"])] if i.get("leesding") in leesdingen else [S("samen", [z(q) for q in i["regels"]])] if i.get("regels") else []
        return [S("kies", [z(k["zin"]) for k in i["kaartjes"]], i["vraag"]["zin"][3] if "vraag" in i else "")] if i.get("kaartjes") else []
    if vorm == "stenen":
        alles = ["put", "kaas", "danst", "groeit", "zingt", "kar", "vliegt", "gat", "loopt_weg", "muis", "slaapt", "soep", "hoed"]; la = i.get("la", []); la = alles if isinstance(la, str) else [q if isinstance(q, str) else q["id"] for q in la]
        z = i["legt"]["kring"] if "legt" in i else [[w, d] for w in la if w in WIE for d in la if d in DOET]
        return [S("een", [[f"a6_steen_{w}_{d}", f"{WIE[w][0].upper()}{WIE[w][1:]} {DOET[d]}."]], "", f".{w}+{d}") for w, d in z] + ([S("een", [i["letters"]["zin"]], "", ".letters")] if "letters" in i else [])
    if is_los(vorm): return []                                                       # spelzinnen()
    print(f"schermen.py: speelvorm {vorm} ken ik niet ({waar}); zijn zinnen tellen niet mee", file=sys.stderr); return []
def schermen(afl):
    a = json.load(open(f"{VERHAAL}/{afl}/aflevering.json")); uit = [dict(waar="titel", soort="titel", zinnen=[[f"a{a['nummer']}_titel", a["titel"]]], ballon="")]
    for g, G in a["gesprekken"].items():
        for n, k in G["knopen"].items():
            if not k.get("kies"): continue
            b = _zeg(k.get("zeg")) or next((_zeg(q.get("zeg")) for q in G["knopen"].values() if q.get("naar") == n and q.get("zeg")), "") or next((_zeg(c.get("zeg")) for q in G["knopen"].values() for c in q.get("kies", []) if c.get("naar") == n and c.get("zeg")), "")
            uit += _kies(f"{g}.{n}", k["kies"], b)
    for n, l in a["leesdingen"].items():
        uit.append(dict(waar="lees " + n, soort="samen", zinnen=l["regels"], ballon="" if l["soort"] == "lied" or l.get("laag") else _zeg(l.get("voor")) or "Wat staat daar? Lees jij het voor?"))
    for n, s in (a.get("spelen") or {}).items(): uit += _spel("spel " + n, s["vorm"], s["in"], a["leesdingen"])
    def bladzij(l): return [z for q in l for z in ([q] if isinstance(q, list) else bladzij([y for k, v in q.items() if k != "per" for y in v]))]
    if a["formaat"] > 1:                                                        # wat het kind in het plakboek voorleest
        uit += [dict(waar="plakboek", soort="een", zinnen=[z], ballon="") for b in lees_dal().get("bladen", []) if b["afl"] == a["id"] for z in bladzij(b["zinnen"])]
    return uit
def kindzinnen(afl):
    """Elke tekst een keer, met elke naam die erin kan staan."""
    W = lees_dal().get("waarden", {}); return list(dict.fromkeys(v for s in schermen(afl) for _, t in s["zinnen"] for v in varianten(t, W)))
if __name__ == "__main__":
    for s in schermen(sys.argv[1]): print(s["waar"], s["soort"], [z[1] for z in s["zinnen"]], "|", s["ballon"], sep="\t")
