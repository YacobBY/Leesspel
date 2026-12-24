#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Ziet een verbouwing er op een telefoon en een staande tablet nog precies zo uit? Vergelijkt de foto's van maten.js punt voor punt.
  node maten.js --map EXPORT_VAN_EERST --uit tmp/x/oud --maten 360x780,390x844,768x1024 --vraag 'bevroren=1&rust=1'      nog een keer naar tmp/x/oud2, en een keer met de
  export van nu naar tmp/x/nu; dan:   gelijk.py tmp/x/oud tmp/x/oud2 [tmp/x/oud3 ...] tmp/x/nu [--vel MAP]
?bevroren=1 (Hoofd, alleen in een debug-export) zet de tijd stil en laat alles wat dobbelt steeds hetzelfde gooien; wat dan niet verder komt
(de film, het letterbord, de wolken) kan met bevroren=zacht: dan gooit het alleen steeds hetzelfde. Een export van voor 24 december 2026 kent dat niet: zet die
drie regels er dan eerst in. Wat tussen twee foto's van dezelfde oude export toch anders is beweegt vanzelf; dat, en wat er vlak omheen ligt, telt niet mee. Per foto een regel
als er daarbuiten iets anders is; met --vel ook een plaatje: eerst, nu, en rood wat er anders is. Laatste regel: GELIJK of ANDERS."""
import sys
from multiprocessing import Pool, cpu_count
from pathlib import Path
import numpy as np
from PIL import Image

argv = sys.argv[1:]
vel = Path(argv[argv.index("--vel") + 1]) if "--vel" in argv else None
if vel: argv = argv[: argv.index("--vel")]
*oud, nu = map(Path, argv)
if len(oud) < 2: sys.exit(__doc__)
lees = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(np.int16)
anders = lambda a, b: np.abs(a - b).max(axis=2) > 6


def ruim(m, n):
    """Het masker n punten breder aan alle kanten."""
    i = np.pad(m.astype(np.int32), ((n + 1, n), (n + 1, n))).cumsum(0).cumsum(1)
    k = 2 * n + 1
    return (i[k:, k:] - i[:-k, k:] - i[k:, :-k] + i[:-k, :-k]) > 0


def een(f):
    """None = gelijk, anders [soort, regel]."""
    if "FOUT" in f.name: return ["weg", f"{f}: ging eerst al fout"]
    if not (nu / f).exists(): return ["weg", f"{f}: is er nu niet"]
    a, b = lees(oud[0] / f), lees(nu / f)
    if a.shape != b.shape: return ["anders", f"{f}: een andere maat, {a.shape[:2]} werd {b.shape[:2]}"]
    d = anders(a, b)
    if d.sum() <= 30: return None
    beweegt = np.zeros(a.shape[:2], bool)
    for o in oud[1:]:
        if (o / f).exists(): beweegt |= anders(a, lees(o / f))
    los = d & ~ruim(beweegt, a.shape[1] // 40)
    if los.sum() <= 30: return None
    y, x = np.nonzero(los)
    if vel:
        rood = (b * 0.35).astype(np.uint8)
        rood[los] = (255, 40, 40)
        beeld = Image.fromarray(np.concatenate([a.astype(np.uint8), b.astype(np.uint8), rood], axis=1))
        (vel / f.parent).mkdir(parents=True, exist_ok=True)
        beeld.resize((round(beeld.width * 700 / beeld.height), 700)).save((vel / f).with_suffix(".jpg"), quality=85)
    return ["anders", f"{f}: {los.sum()} punten anders ({100 * los.mean():.2f} %), x {x.min()}-{x.max()} y {y.min()}-{y.max()} van {a.shape[1]}x{a.shape[0]}; vanzelf beweegt {100 * beweegt.mean():.1f} %"]


if __name__ == "__main__":
    fotos = sorted(p.relative_to(oud[0]) for p in oud[0].rglob("*.png") if ".klad" not in str(p))
    with Pool(min(12, cpu_count())) as p: uit = [u for u in p.imap(een, fotos, chunksize=4) if u]
    for _, regel in uit: print(regel)
    mis, weg = (sum(u[0] == s for u in uit) for s in ("anders", "weg"))
    print((f"ANDERS: {mis} van {len(fotos)} foto's" if mis else f"GELIJK: {len(fotos) - weg} foto's") + (f", {weg} niet vergeleken" if weg else ""))
    sys.exit(1 if mis else 0)
