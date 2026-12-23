#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt de luisterpagina tmp/stemmen/kies.html: per figuur de beste drie stemmen met dezelfde echte zinnen, om er een te kiezen.
  kies.py            leest WERK/ankers/ (van ankers.py) en, als het spel al stemmen heeft, zet er een gesprekje met alle stemmen boven"""
import os, json, html, subprocess, glob
from tekst import *
A = WERK + "/ankers"; UIT = WORTEL + "/tmp/stemmen/kies"; os.makedirs(UIT, exist_ok=True); K = json.load(open(A + "/keuze.json")); e = html.escape
AFL = {v["stem"].split("@")[0]: v for p in sorted(glob.glob(WORTEL + "/spel/verhaal/aflevering*/aflevering.json"), reverse=True) for v in json.load(open(p))["figuren"].values() if "{" not in v["naam"]}; G = f"{HIER}/gemaakt/aflevering1.json"; G = json.load(open(G)) if os.path.exists(G) else {}
WIE = {"komma": "het maatje, een kleine muis: deftig, stellig, dol op kaas", "dons": "oude gans, de oma van het dal: warm en vergeetachtig", "bol": "de bakker, een kangoeroe: zucht diep, alles is eten", "flap": "hond en postbode: snel, blij, afgeleid door stokken",
 "roest": "vos en schipper: sterke verhalen", "dommel": "poes van de vuurtoren (heet nu Soes): slaperig en droog", "knol": "konijn, tuinder: zenuwachtig, telt alles", "tjilp": "klein vogeltje, baas van de bende"}
STIL = "silenceremove=start_periods=1:start_threshold=-46dB:start_silence=0.03"      # geen aanloop: het model begint vaak met een halve seconde niets
def klank(bron, naam):
    doel = f"{UIT}/{naam}.ogg"
    if not os.path.exists(doel) or os.path.getmtime(doel) < os.path.getmtime(bron): subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", bron, "-af", STIL + ",areverse," + STIL + ",areverse,loudnorm=I=-20:TP=-2", "-ar", "24000", "-ac", "1", "-c:a", "libvorbis", "-q:a", "2", doel], check=True)
    return f'<audio controls preload=none src="kies/{naam}.ogg"></audio>'
h = ['''<!doctype html><html lang=nl><meta charset=utf-8><meta name=viewport content="width=device-width"><title>Kies de stemmen</title><style>
body{font:17px/1.45 system-ui,sans-serif;margin:0 auto;max-width:1150px;padding:16px 16px 150px;background:#fff7ec;color:#3b3230}h2{margin:36px 0 2px}.drie{display:grid;grid-template-columns:repeat(auto-fit,minmax(310px,1fr));gap:12px}
.k{background:#fff;border:2px solid #e3d3bd;border-radius:10px;padding:10px 12px}.k:has(input:checked){border-color:#3f8f6b;background:#f1fbf5}.k label{font-weight:700;display:block;cursor:pointer;padding:6px 0}audio{width:100%;height:34px}p{margin:8px 0 2px}small{color:#7a6a60}
input[type=text]{width:100%;box-sizing:border-box;font:inherit;padding:6px 8px;margin-top:8px;border:1px solid #cbb89f;border-radius:6px}#onder{position:fixed;left:0;right:0;bottom:0;background:#fff;border-top:2px solid #e3d3bd;padding:10px 16px}#uit{width:100%;box-sizing:border-box;font:14px monospace;height:54px}button{font:inherit;padding:6px 14px}</style>
<h1>Kies de stemmen</h1><p>Per figuur drie stemmen. Elke stem zegt dezelfde zinnen uit het verhaal. Stem A is waarmee het spel nu is ingesproken. Kies je een andere, dan wordt alleen die figuur opnieuw gemaakt (een paar minuten).</p><p>Let op: klinkt het echt Nederlands, past het bij het dier, en kun je er een uur naar luisteren? Dat laatste telt vooral voor Komma. De getallen zijn door modellen gemeten. De fragmenten hieronder hebben nog het oude ritme; de zinnen in het spel krijgen het nieuwe.</p>''']
if G:
    h.append("<h2>Zo klinkt het nu in het spel</h2><p>Uit elk gesprek een paar zinnen, met de stem A.</p><div class=drie>")
    for f in K:
        z = [i for i, g in G.items() if g["wie"] == f and g["soort"] == "dier" and 5 <= len(g["tekst"].split()) <= 12]; z = z[:: max(1, len(z) // 4)][:4]
        h.append(f'<div class=k><b>{e(AFL[f]["naam"])}</b>' + "".join(f'<p>{e(G[i]["tekst"])}</p><audio controls preload=none src="../../spel/verhaal/aflevering1/stemmen/{i}.ogg"></audio>' for i in z) + "</div>")
    h.append("</div>")
for f, k in K.items():
    P = json.load(open(f"{A}/{f}/ronde2.json")); h.append(f'<h2>{e(AFL[f]["naam"])}</h2><small>{e(WIE.get(f, AFL[f]["aard"]))}</small><div class=drie>')
    for i, n in enumerate(k["drie"]):
        p = P[n]; h.append(f'<div class=k><label><input type=radio name={f} value={n}{" checked" if not i else ""}> Stem {"ABC"[i]}</label><small>{p["hz"]} Hz, {p["tempo"]:.1f} lettergrepen per seconde, natuurlijkheid {p["mos"]:.1f} van 5, Whisper verstond {p["woorden"] - p["fout"]} van {p["woorden"]} woorden</small>')
        h += [f'<p>{e(r["tekst"])}</p>{klank(f"{A}/{f}/{n}_p{j}.wav", f"{f}_{n}_p{j}")}' for j, r in enumerate(p["rij"])]; h.append(f'<p><small>Het voorbeeld waar de stem uit komt:</small></p>{klank(f"{A}/{f}/{n}.wav", f"{f}_{n}")}</div>')
    h.append(f'</div><input type=text data-f={f} placeholder="Opmerking over {e(AFL[f]["naam"])} (mag leeg)">')
h.append('''<div id=onder><textarea id=uit readonly></textarea><button onclick="uit.select();navigator.clipboard?.writeText(uit.value)">Kopieer mijn keuze</button></div><script>
const uit=document.getElementById('uit');function werk(){uit.value='Stemmen: '+[...document.querySelectorAll('input[type=radio]:checked')].map(r=>{const t=document.querySelector(`input[data-f=${r.name}]`).value.trim();return r.name+'='+r.value+(t?' ('+t+')':'')}).join(', ')}
document.addEventListener('input',werk);werk();document.addEventListener('play',ev=>{for(const a of document.querySelectorAll('audio'))if(a!==ev.target)a.pause()},true)</script></html>''')
open(WORTEL + "/tmp/stemmen/kies.html", "w").write("\n".join(h)); oud = {os.path.basename(p) for p in glob.glob(UIT + "/*.ogg")}; nu = {f'{f}_{n}{s}.ogg' for f, k in K.items() for n in k["drie"] for s in ["", "_p0", "_p1", "_p2", "_p3", "_p4"]}
for p in oud - nu: os.remove(f"{UIT}/{p}")
print("tmp/stemmen/kies.html", len(nu), "geluiden")
