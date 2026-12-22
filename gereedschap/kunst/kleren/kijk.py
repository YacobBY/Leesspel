# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet de rijen van `kleren.sh kijk` onder elkaar: kijk.py <map> <uit.png> <dieren> <stukken> <schaal> <kolommen>"""
import sys
from PIL import Image, ImageDraw
van, uit, D, S, sch, kol = sys.argv[1:]
sch, kol = int(sch), int(kol)
rij = [(d, s) for s in S.split(',') for d in D.split(',')]
ims = [Image.open(f'{van}/{d}-{s}.png').convert('RGB') for d, s in rij]
w, h = ims[0].width * sch, ims[0].height * sch
n = -(-len(ims) // kol)
vel = Image.new('RGB', (w * kol, h * n))
tek = ImageDraw.Draw(vel)
for i, im in enumerate(ims):
    x, y = i // n * w, i % n * h
    vel.paste(im.resize((w, h), 0), (x, y))
    tek.text((x + 3, y + 2), ' '.join(rij[i]), fill=(74, 63, 71))
vel.save(uit)
print('bekijk:', uit, vel.size)
