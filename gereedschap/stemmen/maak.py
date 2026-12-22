#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Spreekt de regels uit WERK/te_doen.json in: meer pogingen per regel, elke poging afgewerkt en terug verstaan, de beste blijft.
  maak.py [--deel 0/2]      met --deel kunnen er twee naast elkaar; wat al klaar is (WERK/uit/<id>.json met hetzelfde kenmerk) wordt overgeslagen
Een poging is schoon als Whisper large-v3 elk woord terug hoort, het geluid niet midden in een klank stopt, er geen los geluid voor of na zit,
de stem op zijn anker lijkt en het ritme klopt (ritme.py: pauzes, vlotheid). Uit minstens drie schone pogingen wint de natuurlijkste met het beste ritme.
Het model doet ook het ritme van het ankerfragment na; daarom krijgt het dat zonder lange stiltes, en als dat nodig is iets vlotter of rustiger (`ankertempo`). Pas daarna luistert tinyasr, het oor van het spel, dat
de zin niet kent. Zijn eerste oordeel (tiny1) is de eerlijke meting; hoort het iets anders, dan mag een andere schone poging het beter doen."""
import sys, os, json, time, subprocess, numpy as np, soundfile as sf
from stem import *; from ritme import *
UIT = WERK + "/uit"; MIN, MAX = 3, 12; MIN_LOS, MAX_LOS = 2, 14
LIJKT = .55                                             # stemafdruk tegen het anker; daaronder klinkt het als iemand anders
def ritme(M, w, tekst, f):
    """Meet het ritme van een ruwe opname en maakt hem strak: geen aanloop, geen te lange pauzes. -> (geluid, meting, strafpunten van de ruwe opname)"""
    q = meet(M.lijn, naar16(w), tekst); ruw, _ = oordeel(q, FIGUREN[f]["snel"]); w, weg = strak(w, SR, q); w = volume(w); q = meet(M.lijn, naar16(w), tekst); q["straf"], q["mis"] = oordeel(q, FIGUREN[f]["snel"]); q["weg"] = weg; return w, q, ruw
def poging(S, M, r, p, anker, E):
    f = r["wie"]; ruw = S.zeg(spreek(r["tekst"]), anker, FIGUREN[f]["anker"], 7 + p); _, _, kapot = knip(ruw); w, z, straf = ritme(M, ruw, r["tekst"], f); duur = len(w) / SR; a = naar16(w)
    t, wd, zeker = M.versta(a); q = dict(p=p, w=w, a=a, gehoord=t, wd=wd, z=z, zeker=round(zeker, 2), duur=round(duur, 2), fout=fouten(r["tekst"], t), mos=round(M.natuurlijk(a), 2), eigen=round(float(M.afdruk(a) @ E), 3), tempo=z["tempo"], vlot=z["vlot"], ritme=z["straf"], ingekort=z["weg"])
    q["mis"] = [n for n, k in (("afgekapt", kapot), ("los geluid na", wd and duur - wd[-1][2] > .75), ("los geluid voor", wd and wd[0][1] > .6), ("andere stem", duur > 1 and q["eigen"] < LIJKT)) if k]; q["ritmemis"] = z["mis"]
    q["punt"] = q["mos"] + 1.2 * q["eigen"] - 1.2 * q["ritme"] - .25 * min(3, straf); return q                 # wat van zichzelf al goed loopt gaat voor wat ingekort moest worden
def bewaar(r, beste, **erbij):
    uit = {k: r[k] for k in ("id", "wie", "tekst", "soort", "k")} | erbij | {k: beste.get(k) for k in ("fout", "mis", "ritmemis", "gehoord", "tiny", "tiny_gehoord", "zeker", "mos", "eigen", "tempo", "vlot", "ritme", "ingekort", "duur")} | {"poging": beste["p"] + 1}
    pad = f"{UIT}/{r['id']}"; os.makedirs(os.path.dirname(pad), exist_ok=True); sf.write(pad + ".flac", beste["w"], SR, subtype="PCM_16")
    json.dump(uit, open(pad + ".half", "w"), ensure_ascii=False); os.replace(pad + ".half", pad + ".json"); return uit
def tijden(tekst, z, duur):
    """Woordtijden uit dezelfde meting als het ritme: die kent de tekst, dus elk woord heeft een plek."""
    W = z["woorden"]; return woordtijden(tekst, [[w, max(0, b - .04), min(e + .06, W[i + 1][1] - .04 if i + 1 < len(W) else duur)] for i, (w, b, e) in enumerate(W)], duur)
def herstel(M, r):
    """Een opname van voor de ritmeregel: loopt hij goed (na het strak zetten), dan blijft hij; anders None en wordt de zin opnieuw ingesproken."""
    pad = f"{UIT}/{r['id']}"; u = json.load(open(pad + ".json"))
    if u["fout"] or [x for x in u["mis"] if x != "tempo"]: return None
    w, z, _ = ritme(M, sf.read(pad + ".flac", dtype="float32")[0], r["tekst"], r["wie"])
    if z["mis"] or z["straf"] > .45: return None
    a = naar16(w); t, _, _ = M.versta(a)
    if fouten(r["tekst"], t): return None
    return bewaar(r, u | dict(w=w, p=u["poging"] - 1, gehoord=t, duur=round(len(w) / SR, 2), tempo=z["tempo"], vlot=z["vlot"], ritme=z["straf"], ingekort=z["weg"], ritmemis=[], mis=[]), pogingen=u["pogingen"], eerste=u["eerste"], tiny1=u["tiny1"], tijden=tijden(r["tekst"], z, len(w) / SR))
def maak(S, M, r, anker, E):
    P = []; goed = lambda q: not q["fout"] and not q["mis"]
    for p in range(MAX):
        P.append(poging(S, M, r, p, anker, E))
        if sum(goed(x) and not x["ritmemis"] for x in P) >= MIN: break
    eerste = P[0]["fout"]; P.sort(key=lambda q: (q["fout"] + 2 * len(q["mis"]), len(q["ritmemis"]), -q["punt"])); schoon = [q for q in P if goed(q) and len(q["ritmemis"]) == len(P[0]["ritmemis"])] or P[:1]
    for q in schoon:
        q["tiny_gehoord"] = M.tiny.versta(q["a"]); q["tiny"] = fouten(r["tekst"], q["tiny_gehoord"])
        if q["tiny"] == 0: break
    beste = min(schoon, key=lambda q: (q.get("tiny", 99), -q["punt"]))
    return bewaar(r, beste, pogingen=len(P), eerste=eerste, tiny1=schoon[0]["tiny"], tijden=tijden(r["tekst"], beste["z"], beste["duur"]))
def maak_woorden(S, M, T, anker, E):
    """Losse woorden in rijtjes van vier ("Wind. Kaas. Bij. Huis."), daarna geknipt op de stiltes. Een woord dat helemaal alleen staat zegt het model minder vast, en
    dan weet ook de luisteraar de taal niet (hij hoort "B" of "bay" voor bij). Een woord is klaar als het twee keer goed verstaan is; de natuurlijkste blijft."""
    K = {r["id"]: [] for r in T}; op = {r["id"]: r for r in T}; af = set(); keer = {i: 0 for i in K}
    def sluit(i):
        af.add(i); k = K[i]; b = max(k, key=lambda q: (q["tiny"] == 0, q["punt"])); u = bewaar(op[i], b, pogingen=keer[i], eerste=None, tiny1=b["tiny"], tijden=[[0, round(1000 * b["duur"])]])
        if (len(af) - len(hulp)) % 25 == 0: print(f"  {len(af) - len(hulp)}/{len(T)} woorden", flush=True)
    hulp = {"hulp/" + w: T[0] | dict(tekst=w) for w in ("huis", "kaas", "wind", "fles")}; op |= hulp; af |= set(hulp); keer |= dict.fromkeys(hulp, 0)       # duidelijke buren voor wie lastig is
    for ronde in range(MAX_LOS):
        rest = sorted(i for i in K if i not in af); np.random.default_rng(ronde).shuffle(rest)
        if not rest: break
        stap = 4 if ronde < 6 else 1                                                              # wat dan nog niet lukt krijgt een rijtje met alleen duidelijke buren
        for n in range(0, len(rest), stap):
            rij = rest[n:n + stap]; rij += [str(x) for x in np.random.default_rng(n + ronde).permutation(list(hulp))][:4 - len(rij)]; p = 1 + ronde % 2; rij = rij if stap > 1 else rij[1:1 + p] + rij[:1] + rij[1 + p:]
            los = lambda i: UITSPRAAK["los"].get(op[i]["tekst"], op[i]["tekst"]) if ronde % 2 else op[i]["tekst"]
            tekst = " ".join(spreek(los(i))[0].upper() + spreek(los(i))[1:] + "." for i in rij); w = S.zeg(tekst, anker, FIGUREN[op[rij[0]]["wie"]]["anker"], 40 + ronde * 100 + n % 97)
            for i in rij: keer[i] += 1
            d = sterkte(w); aan = np.flatnonzero(d > -38); gaten = sorted(sorted(((y - x, x, y) for x, y in zip(aan[:-1], aan[1:]) if y - x > 11), reverse=True)[:len(rij) - 1], key=lambda g: g[1])
            if len(gaten) < len(rij) - 1: continue
            t, wd, _ = M.versta(naar16(w)); y = M.tiny.versta(naar16(w)); begin = [aan[0]] + [g[2] for g in gaten]; eind = [g[1] for g in gaten] + [aan[-1]]
            goed = lambda gehoord: _raak([op[i]["tekst"] for i in rij], gehoord)
            midden = [(b + e) / 2 for h, b, e in wd for _ in norm(h).split()]                      # de tijd van elk gehoord woord: ligt het wel in het stuk dat we knippen?
            for i, x, z, gw, gt in zip(rij, begin, eind, goed(t), goed(y)):
                if i in af or gw is None or gw >= len(midden) or not x * .01 - .15 < midden[gw] < z * .01 + .15: continue
                k, _, _ = knip(w[max(0, int((x * .01 - .07) * SR)):int((z * .01 + .16) * SR)]); k = volume(k); a = naar16(k); duur = len(k) / SR
                if not .24 < duur < .5 + .32 * lettergrepen(op[i]["tekst"]): continue
                stil = np.concatenate([np.zeros(4800, np.float32), a, np.zeros(8000, np.float32)]); mos = M.natuurlijk(stil)
                K[i].append(dict(p=ronde, w=k, fout=0, mis=[], gehoord=t, tiny=int(gt is None), tiny_gehoord=y, mos=round(mos, 2), duur=round(duur, 2), eigen=round(float(M.afdruk(a) @ E), 3) if duur > .5 else None, punt=mos))
                if len(K[i]) >= MIN_LOS: sluit(i)
    for i in K:
        if i not in af and K[i]: sluit(i)
    for i in K:
        if i not in af:
            r = op[i]; print(f"  {i} niet gelukt na {keer[i]} keer", flush=True)
            json.dump({k: r[k] for k in ("id", "wie", "tekst", "soort", "k")} | dict(geen=True, pogingen=keer[i]), open(f"{UIT}/{i}.json", "w"), ensure_ascii=False)
def _raak(woorden, gehoord):
    """Per woord van het rijtje het hoeveelste gehoorde woord het is, op volgorde; None = niet gehoord."""
    h = norm(gehoord).split(); uit = []; v = 0
    for w in woorden:
        j = next((j for j in range(v, len(h)) if any(not verschil(w, " ".join(h[j:j + m])) for m in (1, 2))), None); uit.append(j)
        if j is not None: v = j + 1
    return uit
if __name__ == "__main__":
    i, n = map(int, (sys.argv[sys.argv.index("--deel") + 1] if "--deel" in sys.argv else "0/1").split("/")); T = json.load(open(WERK + "/te_doen.json"))
    def oud(r):
        p = f"{UIT}/{r['id']}.json"; u = json.load(open(p)) if os.path.exists(p) else None; return u if u and u["k"] == r["k"] else None
    def klaar(r):
        u = oud(r); return u and (r["soort"] == "woord" or u.get("ritme") is not None)
    T = [r for r in T if not klaar(r)][i::n]; print(f"deel {i}/{n}: {len(T)} regels", flush=True)
    if T:
        S, M = Spreker(), Meter(); ank = {}; her = 0; t0 = time.time(); os.makedirs(WERK + "/ankerwav", exist_ok=True)
        def anker(f):
            if f not in ank:
                w, sr = sf.read(f"{HIER}/ankers/{f}.flac", dtype="float32"); assert sr == SR; p = f"{WERK}/ankerwav/{f}_{i}"; sf.write(p + ".wav", w, SR); E = M.afdruk(naar16(w))
                w, weg = strak(w, SR, meet(M.lijn, naar16(w), FIGUREN[f]["anker"]), uitloop=False); x = FIGUREN[f].get("ankertempo", 1); sf.write(p + "_vol.wav", w, SR)
                subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", p + "_vol.wav", "-af", f"atempo={x}", "-ar", str(SR), p + "_strak.wav"], check=True); ank[f] = (p, E); print(f"  anker {f}: {weg} s stilte eruit, tempo x{x}", flush=True)
            return ank[f]
        W = [r for r in T if r["soort"] == "woord"]; T = [r for r in T if r["soort"] != "woord"]
        for m, r in enumerate(T, 1):
            u = oud(r) and herstel(M, r); her += bool(u); u = u or maak(S, M, r, anker(r["wie"])[0] + "_strak.wav", anker(r["wie"])[1])
            if u["fout"] or u["mis"] or u["tiny"] or u["ritmemis"]: print(f"  {u['id']:30} fout {u['fout']} tiny {u['tiny']} {','.join(u['mis'] + u['ritmemis'])} | {u['tekst']} | W: {u['gehoord']} | T: {u['tiny_gehoord']}", flush=True)
            if m % 25 == 0 or m == len(T): print(f"{m}/{len(T)} na {time.time() - t0:.0f} s, {her} oude opnames konden blijven", flush=True)
        for f in dict.fromkeys(r["wie"] for r in W): maak_woorden(S, M, [r for r in W if r["wie"] == f], anker(f)[0] + ".wav", anker(f)[1])      # losse woorden: juist wel met stiltes
    print("DEEL KLAAR", flush=True)
