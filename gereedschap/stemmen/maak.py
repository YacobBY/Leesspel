#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Spreekt de regels uit WERK/te_doen.json in: meer pogingen per regel, elke poging afgewerkt en terug verstaan, de beste blijft.
  maak.py [--deel 0/2] [--stuk 60]      met --deel kunnen er twee naast elkaar; --stuk: stop na zoveel regels, dan mag een ander op de kaart. Wat al klaar is (WERK/uit/<bron>.json met
                                        hetzelfde kenmerk) wordt overgeslagen, dus hetzelfde commando gaat verder waar het was
Een poging is schoon als Whisper large-v3 elk woord terug hoort, het geluid niet midden in een klank stopt, er geen los geluid voor of na zit,
de stem op zijn anker lijkt en het ritme klopt (ritme.py: pauzes, vlotheid). Uit minstens drie schone pogingen wint de natuurlijkste met het beste ritme.
Het model doet ook het ritme van het ankerfragment na; daarom krijgt het dat zonder lange stiltes, en als dat nodig is iets vlotter of rustiger (`ankertempo`). Pas daarna luistert tinyasr, het oor van het spel, dat
de zin niet kent. Zijn eerste oordeel (tiny1) is de eerlijke meting; hoort het iets anders, dan mag een andere schone poging het beter doen."""
import sys, os, re, json, time, subprocess, numpy as np, soundfile as sf
from stem import *; from ritme import *; import letters as L
UIT = WERK + "/uit"; MIN, MAX = 3, 12; MIN_LOS, MAX_LOS = 2, 14
RONDES = 24                                             # zo vaak komt elke letternaam langs voor er gekozen wordt: een lettergreep van een halve tel komt zelden meteen goed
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
    uit = {k: r[k] for k in ("id", "bron", "wie", "tekst", "soort", "k")} | erbij | {k: beste.get(k) for k in ("fout", "mis", "ritmemis", "gehoord", "tiny", "tiny_gehoord", "zeker", "mos", "eigen", "tempo", "vlot", "ritme", "ingekort", "duur")} | {"poging": beste["p"] + 1}
    pad = f"{UIT}/{r['bron']}"; os.makedirs(os.path.dirname(pad), exist_ok=True); sf.write(pad + ".flac", beste["w"], SR, subtype="PCM_16")
    json.dump(uit, open(pad + ".half", "w"), ensure_ascii=False); os.replace(pad + ".half", pad + ".json"); return uit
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
    return bewaar(r, beste, pogingen=len(P), eerste=eerste, tiny1=schoon[0]["tiny"])
def maak_woorden(S, M, T, anker, E):
    """Losse woorden in rijtjes van vier ("Wind. Kaas. Bij. Huis."), daarna geknipt op de stiltes. Een woord dat helemaal alleen staat zegt het model minder vast, en
    dan weet ook de luisteraar de taal niet (hij hoort "B" of "bay" voor bij). Een woord is klaar als het twee keer goed verstaan is; de natuurlijkste blijft."""
    K = {r["id"]: [] for r in T}; hoor = {}; op = {r["id"]: r for r in T}; af = set(); keer = {i: 0 for i in K}
    def sluit(i):
        af.add(i); k = K[i]; b = max(k, key=lambda q: (q["tiny"] == 0, q["punt"])); u = bewaar(op[i], b, pogingen=keer[i], eerste=None, tiny1=b["tiny"])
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
            hoor |= {i: t for i in rij}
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
            r = op[i]; print(f"  {i} niet gelukt na {keer[i]} keer; als laatste gehoord: {hoor.get(i)}", flush=True)
            json.dump({k: r[k] for k in ("id", "bron", "wie", "tekst", "soort", "k")} | dict(geen=True, pogingen=keer[i]), open(f"{UIT}/{r['bron']}.json", "w"), ensure_ascii=False)
def maak_letters(S, M, T, anker, E):
    """De namen van de letters, twee tegelijk, elk na een woord met die klank ("Deur. Dee. Soep. See."): zonder dat woord leest het model ze op zijn Engels. Elke naam komt RONDES keer langs, een zwakke twee keer zo vaak. Dan kiezen: Whisper moet uit
    alle namen en een paar lastige woorden deze nemen, en de klinker moet die van de rijmwoorden zijn; daarna telt hoe zeker hij en de letterluisteraar zijn, tinyasr, hoe natuurlijk het klinkt, en of hij even lang en even hoog is als de rest: achter elkaar
    moet het een rustige rij zijn."""
    K = L.Kiezer(M); V = L.Klinkers(); op = {r["letter"]: r for r in T}; P = {l: [] for l in op}; hoofd = lambda z: z[0].upper() + z[1:] + "."
    def zwak(l): return not P[l] or max((L.punt(l, q, .48, 247) for q in P[l] if not q["fout"]), default=0) < 4
    for ronde in range(2 * RONDES):
        mee = [l for l in op if ronde < RONDES or zwak(l)]                                         # wie dan nog zwak staat krijgt nog een keer zoveel kansen
        if not mee: break
        rest = [str(l) for l in np.random.default_rng(ronde).permutation(mee)]; rest += ["b" if rest[-1] != "b" else "k"] * (len(rest) % 2)
        for n in range(0, len(rest), 2):
            rij = [(l, L.LEES[l][ronde % len(L.LEES[l])]) for l in rest[n:n + 2]]; w = S.zeg(" ".join(hoofd(L.VOOR[l][ronde // 2 % 2]) + " " + hoofd(z) for l, z in rij), anker, FIGUREN["komma"]["anker"], 5000 + ronde * 100 + n)
            d = sterkte(w); aan = np.flatnonzero(d > -38); gaten = sorted(sorted(((y - x, x, y) for x, y in zip(aan[:-1], aan[1:]) if y - x > 11), reverse=True)[:3], key=lambda g: g[1])
            if len(gaten) < 3: continue
            for (l, z), x, y in zip(rij, (gaten[0][2], gaten[2][2]), (gaten[1][1], aan[-1])):
                if l not in P: continue
                k, _, kapot = knip(w[max(0, int((x * .01 - .05) * SR)):int((y * .01 + .16) * SR)], voor=.02, na=.10); k = volume(k); a = naar16(k); duur = len(k) / SR
                kapot = kapot or duur - (np.flatnonzero(sterkte(k) > -42)[-1] + 1) * .01 < .05        # keur.py kijkt hier ook naar: sterft de klank uit binnen het bestand?
                if kapot or not (.8 < duur < 1.5 if l == "y" else .28 < duur < .75): continue
                q = K(a); W, C = q["whisper"], q["klanken"]; kl = V(l, a); best = lambda X: max(X, key=X.get)
                P[l].append(dict(p=ronde, w=k, a=a, zo=z, duur=round(duur, 2), hoogte=round(L.hoogte(a)), mos=round(M.natuurlijk(L.stil(a)), 2), whisper=round(W[l], 3), klanken=round(C[l], 3), lijkt=[max((b for b in X if b != l), key=X.get) for X in (W, C)],
                    klinker=kl, fout=int(best(W) != l or bool(kl) and next(iter(kl)) != L.KLINKER[l]), klank=int(best(C) != l), eigen=round(float(M.afdruk(a) @ E), 3) if duur > .5 else None, mis=[]))
        print(f"  letters: ronde {ronde + 1}; goed gekozen: " + " ".join(f"{l}:{sum(not q['fout'] for q in P[l])}/{len(P[l])}" for l in sorted(P)), flush=True)
    schoon = [q for l, k in P.items() if l != "y" for q in k if not q["fout"]]; dm, hm = np.median([q["duur"] for q in schoon]), np.median([q["hoogte"] for q in schoon]); print(f"  letters: midden {dm:.2f} s, {hm:.0f} Hz", flush=True)
    for l, k in P.items():
        if not k: print(f"  letter {l}: geen enkele poging bruikbaar", flush=True); continue
        for q in k: q["punt"] = L.punt(l, q, dm, hm)
        k.sort(key=lambda q: (q["fout"], -q["punt"])); os.makedirs(f"{UIT}/letter/keus", exist_ok=True)
        for q in k[:6]:                                                                            # tinyasr doet er lang over: alleen wie nog mee doet
            t, q["tiny_gehoord"] = K.tiny(q["a"]); q["tiny"] = int(t != l); q["punt"] = L.punt(l, q, dm, hm)
        k[:6] = sorted(k[:6], key=lambda q: (q["fout"], -q["punt"])); b = k[0]
        for n, q in enumerate(k): sf.write(f"{UIT}/letter/keus/{l}_{n}.flac", q["w"], SR, subtype="PCM_16")      # alle pogingen blijven liggen, de beste is 0: wie luistert kan een andere kiezen
        json.dump([{x: y for x, y in q.items() if x not in ("w", "a")} for q in k], open(f"{UIT}/letter/keus/{l}.json", "w"), ensure_ascii=False, indent=0)
        gehoord = f"Whisper {b['whisper']} (dan {b['lijkt'][0]}), klanken {b['klanken']} ({'dan ' if not b['klank'] else 'liever '}{b['lijkt'][1]})" + (f", klinker {b['klinker']}" if b["klinker"] else "")
        print(f"  letter {l:2} {b['zo']:10} fout {b['fout']} {gehoord}, tinyasr {b['tiny_gehoord']!r}, {b['duur']} s, {b['hoogte']} Hz, mos {b['mos']}; goed gekozen {sum(not q['fout'] for q in k)} van {len(k)}, ook in klank {sum(not q['fout'] and not q['klank'] for q in k)}", flush=True)
        if b["fout"]: json.dump({x: op[l][x] for x in ("id", "bron", "wie", "tekst", "soort", "k")} | dict(geen=True, pogingen=len(k), gehoord=gehoord), open(f"{UIT}/{op[l]['bron']}.json", "w"), ensure_ascii=False)
        else: bewaar(op[l], b | dict(gehoord=gehoord), pogingen=len(k), eerste=None, tiny1=b["tiny"])
def _stom(t):
    """De n achteraan zegt niemand, en een dubbele medeklinker klinkt als een: zette, zetten; landde, lande."""
    return klank(re.sub(r"(?<=[^aeiou\W])en\b", "e", norm(t)))
def _raak(woorden, gehoord):
    """Per woord van het rijtje het hoeveelste gehoorde woord het is, op volgorde; None = niet gehoord."""
    h = norm(gehoord).split(); uit = []; v = 0
    for w in woorden:
        j = next((j for j in range(v, len(h)) if any(not verschil(w, " ".join(h[j:j + m])) or _stom(w) == _stom(" ".join(h[j:j + m])) for m in (1, 2))), None); uit.append(j)
        if j is not None: v = j + 1
    return uit
if __name__ == "__main__":
    optie = lambda naam, anders: sys.argv[sys.argv.index(naam) + 1] if naam in sys.argv else anders
    i, n = map(int, optie("--deel", "0/1").split("/")); T = json.load(open(WERK + "/te_doen.json"))
    def klaar(r):
        p = f"{UIT}/{r['bron']}.json"; return os.path.exists(p) and json.load(open(p))["k"] == r["k"]
    T = [r for r in T if not klaar(r)]; T = [r for r in T if r["soort"] == "letter" and i == 0] + [r for r in T if r["soort"] != "letter"][i::n]; print(f"deel {i}/{n}: nog {len(T)} regels", flush=True)      # de letters bij elkaar: ze worden op elkaar afgestemd
    N = [r for r in T if r["soort"] == "letter"]; T = [r for r in T if r["soort"] != "letter"]; T = T[:int(optie("--stuk", len(T)))]
    if T or N:
        S, M = Spreker(), Meter(); ank = {}; t0 = time.time(); os.makedirs(WERK + "/ankerwav", exist_ok=True)
        def anker(f):
            if f not in ank:
                w, sr = sf.read(f"{HIER}/ankers/{f}.flac", dtype="float32"); assert sr == SR; p = f"{WERK}/ankerwav/{f}_{i}"; sf.write(p + ".wav", w, SR); E = M.afdruk(naar16(w))
                w, weg = strak(w, SR, meet(M.lijn, naar16(w), FIGUREN[f]["anker"]), uitloop=False); x = FIGUREN[f].get("ankertempo", 1); sf.write(p + "_vol.wav", w, SR)
                subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", p + "_vol.wav", "-af", f"atempo={x}", "-ar", str(SR), p + "_strak.wav"], check=True); ank[f] = (p, E)
            return ank[f]
        W = [r for r in T if r["soort"] == "woord"]; T = [r for r in T if r["soort"] != "woord"]
        for r in T:
            u = maak(S, M, r, anker(r["wie"])[0] + "_strak.wav", anker(r["wie"])[1])
            if u["fout"] or u["mis"] or u["tiny"] or u["ritmemis"]: print(f"  {u['id']:30} fout {u['fout']} tiny {u['tiny']} {','.join(u['mis'] + u['ritmemis'])} | {u['tekst']} | W: {u['gehoord']} | T: {u['tiny_gehoord']}", flush=True)
        if T: print(f"{len(T)} zinnen in {time.time() - t0:.0f} s", flush=True)
        if N: maak_letters(S, M, N, anker("komma")[0] + ".wav", anker("komma")[1])
        if W: maak_woorden(S, M, W, anker("komma")[0] + ".wav", anker("komma")[1])      # losse woorden: juist wel met stiltes
    print("DEEL KLAAR", flush=True)
