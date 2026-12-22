#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet de bestanden in een .pck op volgorde (soort, dan naam). Godot legt ze neer in de volgorde van een tabel die elke keer anders valt als er bestanden bij komen;
dat scheelt tot 50 kB door gzip, en op het eerste bezoek is weinig over. De inhoud blijft gelijk:  orden.py index.pck"""
import os, struct, sys
pad = sys.argv[1]; b = open(pad, 'rb').read()
if b[:4] != b'GDPC' or struct.unpack('<I', b[4:8])[0] not in (3, 4): sys.exit('orden: dit formaat ken ik niet, %s blijft zoals het is' % pad)
basis, map_ = struct.unpack('<QQ', b[24:40]); p = map_; aantal = struct.unpack('<I', b[p:p + 4])[0]; p += 4; lijst = []
for _ in range(aantal):
    n = struct.unpack('<I', b[p:p + 4])[0]; naam = b[p + 4:p + 4 + n]; p += 4 + n
    plek, maat = struct.unpack('<QQ', b[p:p + 16]); lijst.append((naam, b[basis + plek:basis + plek + maat], b[p + 16:p + 36])); p += 36       # md5 en vlaggen
assert p == len(b), 'na de lijst staat nog iets'
def soort(q):
    t = q[0].rstrip(b'\0').decode(); return (os.path.splitext(t)[1], t)
lijst.sort(key=soort)
uit = bytearray(b[:basis]); regels = bytearray(struct.pack('<I', aantal))
for naam, inhoud, rest in lijst:
    uit += b'\0' * (-(len(uit) - basis) % 16)
    regels += struct.pack('<I', len(naam)) + naam + struct.pack('<QQ', len(uit) - basis, len(inhoud)) + rest; uit += inhoud
uit += b'\0' * (-len(uit) % 16); uit[32:40] = struct.pack('<Q', len(uit)); uit += regels
open(pad + '.nieuw', 'wb').write(uit); os.replace(pad + '.nieuw', pad)
