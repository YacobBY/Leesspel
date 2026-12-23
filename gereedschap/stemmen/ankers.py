#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zoekt per figuur een ankerstem: het geluidsfragment dat alle zinnen van die figuur daarna nadoen.
  ankers.py zoek [figuur ...] [--zaden 8]    ontwerpt stemmen uit de omschrijvingen in figuren.json, meet ze, laat de beste acht vijf echte
                                             zinnen zeggen, meet die ook, en houdt er vijf over (WERK/ankers/<figuur>/)
  ankers.py klank [figuur ...] [--top 4]     hoe Nederlands klinkt de stem? De beste vier zeggen rijtjes losse woorden met lastige klanken (ij, ui, eu, g, sch);
                                             in een rijtje kan de luisteraar niets raden uit de zin
  ankers.py ritme [figuur ...]               hoe loopt de stem? Meet het ritme van die vijf zinnen (ritme.py); telt mee bij het kiezen
  ankers.py rust <figuur ...>                het gekozen anker (ankers/<figuur>.flac) dat door zijn punten heen praat krijgt daar 0,38 s rust; de zinnen nemen dat over
  ankers.py kies                             kiest over alle figuren heen: goed op zichzelf en goed uit elkaar te houden (WERK/ankers/keuze.json)
Een deel dat al gemeten is wordt overgeslagen, dus een afgebroken zoektocht gaat gewoon verder."""
import sys, os, json, itertools, zlib, numpy as np, soundfile as sf
from stem import *
UIT = WERK + "/ankers"
def buiten(x, lo, hi): return max(0.0, lo - x, x - hi)
def lees(p): return json.load(open(p)) if os.path.exists(p) else {}
def schrijf(p, d):
    json.dump(d, open(p + ".half", "w"), ensure_ascii=False, indent=1); os.replace(p + ".half", p)
def meet(M, w, tekst):
    a = naar16(w); t, wd, zeker = M.versta(a); hz, leeft = toonhoogte(a); d = sterkte(w); aan = np.flatnonzero(d > -40)
    gat = float(np.diff(aan).max() * .01) if len(aan) > 1 else 0; spraak = max(.2, (aan[-1] - aan[0]) * .01) if len(aan) > 1 else .2
    return a, dict(fout=fouten(tekst, t), gehoord=t, zeker=round(zeker, 3), mos=round(M.natuurlijk(a), 2), hz=round(hz), leeft=round(leeft, 2), tempo=round(lettergrepen(tekst) / spraak, 2), gat=round(gat, 2), duur=round(len(w) / SR, 2))
def zoek(wie, zaden):
    proef = json.load(open(HIER + "/proefzinnen.json")); S, M = Spreker(), Meter()
    for f in wie:
        F = FIGUREN[f]; mp = f"{UIT}/{f}"; os.makedirs(mp, exist_ok=True); R = lees(mp + "/ronde1.json")
        for i, stijl in enumerate(F["stijlen"]):
            for z in range(zaden):
                nr = f"{i}{z:02}"; k = kenmerk(stijl, F["anker"], z)
                if R.get(nr, {}).get("k") == k: continue
                w = S.ontwerp(stijl, F["anker"], 1000 + z); a, r = meet(M, w, F["anker"]); r.update(k=k, nl=round(M.nederlands(a), 3)); sf.write(f"{mp}/{nr}.wav", w, SR); R[nr] = r; schrijf(mp + "/ronde1.json", R)
        def punt1(r): return r["mos"] + .12 * min(r["leeft"], 4) - 1.0 * r["fout"] - .02 * buiten(r["hz"], *F["toonhoogte"]) - .8 * buiten(r["tempo"], *F["tempo"]) - 2 * max(0, .95 - r["nl"]) - max(0, r["gat"] - .9)
        best = sorted(R, key=lambda n: -punt1(R[n])); keus = []
        for n in best:                                   # niet acht keer bijna dezelfde stem
            e = M.afdruk(naar16(sf.read(f"{mp}/{n}.wav", dtype="float32")[0])); R[n]["punt1"] = round(punt1(R[n]), 2)
            if all(e @ q < .86 for _, q in keus): keus.append((n, e))
            if len(keus) == 8: break
        P = lees(mp + "/ronde2.json")
        for n, e in keus:
            if P.get(n, {}).get("k") == R[n]["k"] + kenmerk(*proef[f]): continue
            rij, af = [], [e]
            for j, t in enumerate(proef[f]):
                w = S.zeg(spreek(t), f"{mp}/{n}.wav", F["anker"], 7 + j); a, r = meet(M, w, t); q = M.afdruk(a); af.append(q)
                r.update(tekst=t, eigen=round(float(q @ e), 3), tiny=fouten(t, M.tiny.versta(a))); sf.write(f"{mp}/{n}_p{j}.wav", w, SR); rij.append(r)
            g = lambda x: float(np.mean([r[x] for r in rij])); wd = sum(len(norm(r["tekst"]).split()) for r in rij)
            P[n] = dict(k=R[n]["k"] + kenmerk(*proef[f]), rij=rij, afdruk=[round(float(x), 5) for x in np.mean(af[1:], 0)], anker=R[n], woorden=wd, fout=sum(r["fout"] for r in rij), tiny=sum(r["tiny"] for r in rij), mos=round(g("mos"), 2), eigen=round(g("eigen"), 3),
                        hz=round(float(np.median([r["hz"] for r in rij]))), leeft=round(g("leeft"), 2), tempo=round(g("tempo"), 2)); schrijf(mp + "/ronde2.json", P)
        for n, _ in keus:
            p = P[n]; p["punt"] = round(p["mos"] + .4 * p["anker"]["mos"] + .8 * p["eigen"] + .12 * min(p["leeft"], 4) - .3 * p["fout"] - .1 * p["tiny"] - .02 * buiten(p["hz"], *F["toonhoogte"]) - .8 * buiten(p["tempo"], *F["tempo"]) - .5 * p["anker"]["fout"], 2)
        P = {n: P[n] for n in sorted([n for n, _ in keus], key=lambda n: -P[n]["punt"])}; schrijf(mp + "/ronde2.json", P)
        print(f"== {f}: {len(R)} stemmen, {sum(r['fout'] == 0 for r in R.values())} zonder fout", flush=True)
        for n, p in P.items(): print(f"   {n} punt {p['punt']:.2f} mos {p['mos']:.2f} (anker {p['anker']['mos']:.2f}) fout {p['fout']} tiny {p['tiny']}/{p['woorden']} eigen {p['eigen']:.2f} {p['hz']} Hz leeft {p['leeft']:.1f} tempo {p['tempo']:.1f}", flush=True)
RIJTJES = ["bij, huis, deur, weg, meel", "mij, kuiken, neus, goed, schip", "tijd, uil, vuur, dag, boot", "klein, muis, sleutel, gieter, zee", "wijs, duin, reus, schaap, boom", "kijk, buiten, keuken, vliegt, uur"]
def klank_(wie, top=4):
    S, M = Spreker(), Meter()
    for f in wie:
        p2 = f"{UIT}/{f}/ronde2.json"; P = lees(p2)
        for n in list(P)[:top]:
            k = kenmerk(P[n]["k"], *RIJTJES)
            if P[n].get("klank", {}).get("k") == k: continue
            W = T = N = 0; mis = []
            for j, r in enumerate(RIJTJES):
                t = r[0].upper() + r[1:] + "."; a = naar16(S.zeg(t, f"{UIT}/{f}/{n}.wav", FIGUREN[f]["anker"], 90 + j)); v = verschil(t, M.versta(a)[0], True); W += sum(len(x.split()) or 1 for x, _ in v); T += fouten(t, M.tiny.versta(a), True); N += len(t.split()); mis += v
            P[n]["klank"] = dict(k=k, W=W, T=T, N=N, mis=mis); schrijf(p2, P)
            print(f"{f:7} {n} klank: Whisper mist {W}/{N}, tinyasr {T}/{N} | " + ", ".join(f"{x}>{y}" for x, y in mis[:14]), flush=True)
def ritme_(wie):
    from ritme import Lijn, meet as maat, oordeel
    L = Lijn(); proef = json.load(open(HIER + "/proefzinnen.json"))
    for f in wie:
        p2 = f"{UIT}/{f}/ronde2.json"; P = lees(p2)
        for n in P:
            if "klank" not in P[n]: continue
            q = [maat(L, naar16(sf.read(f"{UIT}/{f}/{n}_p{j}.wav", dtype="float32")[0]), t) for j, t in enumerate(proef[f])]; o = [oordeel(x, FIGUREN[f]["snel"]) for x in q]
            P[n]["ritme"] = round(float(np.mean([x[0] for x in o])), 2); P[n]["vlot"] = round(float(np.mean([x["vlot"] for x in q])), 2); print(f, n, "strafpunten", P[n]["ritme"], "vlot", P[n]["vlot"], "; ".join(m for x in o for m in x[1])[:200], flush=True)
        schrijf(p2, P)
def rust_(wie, tot=.38):
    from ritme import Lijn, meet as maat
    L = Lijn()
    for f in wie:
        p = f"{HIER}/ankers/{f}.flac"; w, _ = sf.read(p, dtype="float32"); q = maat(L, naar16(w), FIGUREN[f]["anker"]); n, r = int(.005 * SR), int(.012 * SR); uit, v = [], 0
        d = np.mean(w[:len(w) // n * n].reshape(-1, n) ** 2, 1); ruis = np.sqrt(np.median(np.sort(d)[:20])); toe = np.random.default_rng(1)
        for soort, plek, duur in q["knipplekken"]:
            if soort != "punt" or duur > tot - .05: continue
            a = int(plek * SR) // n; m = (a + int(np.argmin(d[a:a + max(6, int(duur * SR) // n)]))) * n; x = w[v:m].copy(); x[-r:] *= np.linspace(1, 0, r); x[:r] *= np.linspace(0, 1, r) if v else 1
            uit += [x, ruis * toe.normal(0, 1, int((tot - duur) * SR)).astype("f4")]; v = m
        if not v: print(f, "heeft al rust"); continue
        x = w[v:].copy(); x[:r] *= np.linspace(0, 1, r); sf.write(p, np.concatenate([*uit, x]), SR, subtype="PCM_16"); print(f, "rust na", len(uit) // 2, "punten")
def kies():
    P = {f: lees(f"{UIT}/{f}/ronde2.json") for f in FIGUREN}; P = {f: p for f, p in P.items() if p}; F = list(P)
    for f in F:                                         # wie de lastige klanken niet goed zegt zakt
        for p in P[f].values(): p["punt"] = round(p["punt"] - (3 * p["klank"]["W"] + 1.5 * p["klank"]["T"]) / p["klank"]["N"] - .3 * min(3, p.get("ritme", 0)), 2) if "klank" in p else -9.0
        P[f] = dict(sorted(P[f].items(), key=lambda x: -x[1]["punt"]))
    top = {f: [n for n in P[f] if P[f][n]["punt"] > -5][:5] for f in F}; vijf = dict(top)
    def paar(a, b): return -1.6 * max(0, float(E[a] @ E[b]) - .35) - .25 * max(0, 1 - abs(12 * np.log2(P[a[0]][a[1]]["hz"] / P[b[0]][b[1]]["hz"])) / 3)
    K = lees(UIT + "/keuze.json")
    for f in F:                                         # wie al een anker heeft in ankers/ is gekozen en ligt vast
        if f in K and os.path.exists(f"{HIER}/ankers/{f}.flac"): top[f] = [K[f]["nr"]]
    E = {(f, n): (lambda v: v / np.linalg.norm(v))(np.array(P[f][n]["afdruk"])) for f in F for n in top[f]}
    T = {(a, b): paar(a, b) for a in E for b in E if a[0] != b[0]}; beste = (-1e9, None); goed = lambda f, n: P[f][n]["punt"] * (2 if f == "komma" else 1)
    for z in range(40):                                 # alle combinaties zijn er te veel: begin ergens, geef om de beurt elke figuur de stem die het beste bij de rest past, tot er niets meer verandert
        c = {f: str(np.random.default_rng(z).choice(top[f])) for f in F}; v = None
        while v != c:
            v = dict(c)
            for f in F: c[f] = max(top[f], key=lambda n: goed(f, n) + sum(T[(f, n), (o, c[o])] for o in F if o != f))
        x = list(c.items()); s = sum(goed(f, n) for f, n in x) + sum(T[a, b] for a, b in itertools.combinations(x, 2))
        if s > beste[0]: beste = (s, x)
    for f, n in beste[1]:
        ander = {o: round(float(E[f, n] @ E[o, m]), 2) for o, m in beste[1] if o != f}; op = max(ander, key=ander.get)
        K[f] = dict(nr=n, drie=[n] + [m for m in vijf[f] if m != n][:2], lijkt_op=op, lijkt=ander[op]); p = P[f][n]
        print(f"{f:9} {n} punt {p['punt']:.2f} klank {p['klank']['W']}+{p['klank']['T']}/{p['klank']['N']} {p['hz']} Hz mos {p['mos']:.2f} tempo {p['tempo']:.1f} eigen {p['eigen']:.2f} lijkt het meest op {op} ({ander[op]:.2f})")
    schrijf(UIT + "/keuze.json", K)
if __name__ == "__main__":
    a = sys.argv[1:]; zaden = int(a[a.index("--zaden") + 1]) if "--zaden" in a else 8; wie = [x for x in a[1:] if x in FIGUREN] or list(FIGUREN)
    if a[:1] == ["zoek"]: zoek(wie, zaden)
    elif a[:1] == ["klank"]: klank_(wie, int(a[a.index("--top") + 1]) if "--top" in a else 4)
    elif a[:1] == ["ritme"]: ritme_(wie)
    elif a[:1] == ["rust"]: rust_(wie)
    else: kies()
