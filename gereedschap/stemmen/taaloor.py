#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Is de dierentaal echt niet te verstaan? Laat Whisper en tinyasr naar elk zinnetje luisteren, in het Nederlands, zoals ze ook naar stemmen luisteren.
  taaloor.py <map met .ogg> <uitkomst.json>        de map komt van gereedschap/geluid/taal.py --los
Whisper verzint bij stilte en geluid graag een zin die er niet is ("Ondertiteling door ..."). Daarom telt alleen wat hij hoort als hij er zelf in gelooft: hij denkt
dat er gepraat wordt (geen_spraak onder 0,6) en is zeker van zijn woorden (zeker boven -1)."""
import sys, os, json, glob, queue, subprocess, concurrent.futures, numpy as np
from stem import *
mp, uit = sys.argv[1:3]; M = Meter(); K = []; N = max(1, min(10, (os.cpu_count() or 4) - 6)); OREN = queue.Queue(); [OREN.put(TinyAsr()) for _ in range(N)]
def tiny_(a):
    o = OREN.get()
    try: return o.versta(a)
    finally: OREN.put(o)
pool = concurrent.futures.ThreadPoolExecutor(N)
for p in sorted(glob.glob(mp + "/*.ogg")):
    a = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ar", "16000", "-ac", "1", "-"], capture_output=True, check=True).stdout, "<f4"); a = np.concatenate([np.zeros(4800, np.float32), a, np.zeros(8000, np.float32)])
    seg = list(M.w.transcribe(a, language="nl", beam_size=5, condition_on_previous_text=False)[0])
    K.append(dict(naam=p.split("/")[-1][:-4], whisper=" ".join(s.text.strip() for s in seg), geen_spraak=round(float(np.mean([s.no_speech_prob for s in seg])), 2) if seg else 1.0, zeker=round(float(np.mean([s.avg_logprob for s in seg])), 2) if seg else -9.0, tinyasr=pool.submit(tiny_, a)))
for k in K: k["tinyasr"] = k["tinyasr"].result()
json.dump(K, open(uit, "w"), ensure_ascii=False, indent=0)
echt = [k for k in K if k["whisper"] and k["geen_spraak"] < .6 and k["zeker"] > -1]; tiny = [k for k in K if k["tinyasr"].strip()]
print(f"{len(K)} zinnetjes; Whisper schrijft iets op bij {sum(bool(k['whisper']) for k in K)}, en gelooft dat zelf bij {len(echt)}; tinyasr hoort iets bij {len(tiny)}")
for k in {k["naam"]: k for k in echt + tiny}.values(): print(f"  {k['naam']:32} Whisper: {k['whisper']!r} ({k['geen_spraak']}, {k['zeker']})   tinyasr: {k['tinyasr']!r}")
