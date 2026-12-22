#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meer pogingen voor de paar zinnen die keur.py niet goed vindt, als je wilt ook met een andere schrijfwijze voor het model (de tekst in beeld blijft).
  herkans.py <lijst.json> [pogingen per schrijfwijze: 8]      lijst.json: [["zin-id", ["schrijfwijze", ...]], ...]; een lege rij = zoals maak.py hem las
Hier telt tinyasr even zwaar als Whisper. Alleen als de nieuwe beter is dan wat er lag (of even goed verstaan en duidelijk natuurlijker), komt hij in WERK/uit/; pak.py ziet dat vanzelf."""
import sys, os, json, shutil
import maak as mk; from maak import *
lijst = json.load(open(sys.argv[1])); N = int(sys.argv[2]) if len(sys.argv) > 2 else 8; R = {r["id"]: r for r in json.load(open(WERK + "/regels.json"))}; S, M = Spreker(), Meter(); ank = {}; UIT = mk.UIT; os.makedirs(WERK + "/ankerwav", exist_ok=True)
def anker(f):
    if f not in ank:
        w, _ = sf.read(f"{HIER}/ankers/{f}.flac", dtype="float32"); p = f"{WERK}/ankerwav/{f}_her"; E = M.afdruk(naar16(w)); w, _ = strak(w, SR, meet(M.lijn, naar16(w), FIGUREN[f]["anker"]), uitloop=False); sf.write(p + "_vol.wav", w, SR)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", p + "_vol.wav", "-af", f"atempo={FIGUREN[f].get('ankertempo', 1)}", "-ar", str(SR), p + ".wav"], check=True); ank[f] = (p + ".wav", E)
    return ank[f]
def erg(q): return q["fout"] + q["tiny"] + 2 * len(q["mis"]) + len(q["ritmemis"])
def oud(r):
    """Wat er ligt, met dezelfde maat gemeten."""
    p = f"{UIT}/{r['id']}"
    if not os.path.exists(p + ".json"): return None
    u = json.load(open(p + ".json"))
    if u["k"] != r["k"]: return None
    w = sf.read(p + ".flac", dtype="float32")[0]; a = naar16(w); z = meet(M.lijn, a, r["tekst"]); u["fout"] = fouten(r["tekst"], M.versta(a)[0]); u["tiny"] = fouten(r["tekst"], M.tiny.versta(a)); u["ritmemis"] = oordeel(z, FIGUREN[r["wie"]]["snel"])[1]; return u
for i, vormen in lijst:
    if i not in R: print(i, "bestaat niet meer"); continue
    r = R[i]; P = []; echt = mk.spreek
    for t in vormen or [echt(r["tekst"])]:
        mk.spreek = lambda _: t
        for p in range(20, 20 + N): q = poging(S, M, r, p, *anker(r["wie"])); q["tiny_gehoord"] = M.tiny.versta(q["a"]); q["tiny"] = fouten(r["tekst"], q["tiny_gehoord"]); q["vorm"] = t; P.append(q)
    mk.spreek = echt; b = min(P, key=lambda q: (erg(q), -q["punt"])); u = oud(r); beter = u is None or erg(b) < erg(u) or erg(b) == erg(u) and b["mos"] > u["mos"] + .4
    print("BETER" if beter else "blijft", i, "|", r["tekst"], "|", b["vorm"], "|", u and erg(u), "->", erg(b), b["mis"], b["ritmemis"], "mos", b["mos"], "| W:", b["gehoord"], "| T:", b["tiny_gehoord"], "|", {t: sum(q["vorm"] == t and not erg(q) for q in P) for t in vormen}, flush=True)
    if beter: bewaar(r, b, pogingen=len(P), eerste=None, tiny1=b["tiny"], tijden=tijden(r["tekst"], b["z"], b["duur"]))
print("KLAAR", flush=True)
