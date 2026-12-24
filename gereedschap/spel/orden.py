#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt index.pck kleiner voor wat er over de lijn gaat, zonder dat het spel er iets van merkt:   orden.py index.pck
  volgorde   de bestanden bij elkaar per soort en dan van klein naar groot. Godot legt ze neer in de volgorde van een tabel, en die valt elke keer anders. Gzip kijkt 32 kB
             terug: korte geluiden met dezelfde tabellen vooraan horen dus naast elkaar
  scripts    zonder commentaar (kaal.py). Ze gaan als tekst mee (script_export_mode=0 in export_presets.cfg): de tokens van Godot zijn al ingepakt, en wegen door gzip het dubbele
  platen     Godot pakt een plaat in met weinig moeite (WebP zonder verlies, op kwart kracht). Hier op volle kracht: 16 % kleiner. Elke plaat wordt weer uitgepakt en vergeleken; is er
             een beeldpunt anders, dan blijft de oude. Zonder Pillow blijven ze zoals ze zijn"""
import concurrent.futures, hashlib, io, os, struct, sys
from kaal import kaal
try: from PIL import Image
except ImportError: Image = None

KOP = 56                                                     # van een .ctex: 36 bytes, dan soort, maat, aantal kleinere platen, kleurvorm en de lengte van de WebP
def plaat(b):
    """Een .ctex met een WebP erin, zo klein als het kan."""
    if b[:4] != b'GST2' or struct.unpack('<I', b[36:40])[0] != 2 or struct.unpack('<I', b[44:48])[0] != 0: return b      # iets anders dan een losse WebP
    n = struct.unpack('<I', b[52:56])[0]; oud = b[KOP:KOP + n]
    if oud[12:16] != b'VP8L' or KOP + n != len(b): return b
    beeld = Image.open(io.BytesIO(oud)); beeld.load(); w = io.BytesIO()
    beeld.save(w, 'WEBP', lossless=True, quality=100, method=4, exact=True); nieuw = w.getvalue()
    zelfde = Image.open(io.BytesIO(nieuw))
    if len(nieuw) >= n or nieuw[12:16] != b'VP8L' or (zelfde.mode, zelfde.size, zelfde.tobytes()) != (beeld.mode, beeld.size, beeld.tobytes()): return b
    return b[:52] + struct.pack('<I', len(nieuw)) + nieuw

def orden(pad):
    b = open(pad, 'rb').read()
    if b[:4] != b'GDPC' or struct.unpack('<I', b[4:8])[0] not in (3, 4): sys.exit('orden: dit formaat ken ik niet, %s blijft zoals het is' % pad)
    basis, map_ = struct.unpack('<QQ', b[24:40]); p = map_; aantal = struct.unpack('<I', b[p:p + 4])[0]; p += 4; lijst = []
    for _ in range(aantal):
        n = struct.unpack('<I', b[p:p + 4])[0]; naam = b[p + 4:p + 4 + n]; p += 4 + n
        plek, maat = struct.unpack('<QQ', b[p:p + 16]); lijst.append((naam, b[basis + plek:basis + plek + maat], b[p + 32:p + 36])); p += 36       # na de md5 de vlaggen
    assert p == len(b), 'na de lijst staat nog iets'
    soort = lambda naam: os.path.splitext(naam.rstrip(b'\0').decode())[1]
    platen = [i for i, q in enumerate(lijst) if soort(q[0]) == '.ctex'] if Image else []
    with concurrent.futures.ThreadPoolExecutor() as dr: klein = dict(zip(platen, dr.map(lambda i: plaat(lijst[i][1]), platen)))
    was = [len(q[1]) for q in lijst]
    lijst = [(naam, klein.get(i, inhoud) if soort(naam) != '.gd' else kaal(inhoud.decode()).encode(), vlag) for i, (naam, inhoud, vlag) in enumerate(lijst)]
    print('orden: %d bestanden, scripts %d kB minder, %s' % (aantal, sum(a - len(q[1]) for a, q in zip(was, lijst) if soort(q[0]) == '.gd') // 1000,
          '%d platen %d kB minder' % (len(platen), sum(was[i] - len(lijst[i][1]) for i in platen) // 1000) if Image else 'LET OP: Pillow is er niet, de platen blijven groot (0,5 MB)'))
    lijst.sort(key=lambda q: (soort(q[0]), len(q[1]), q[0]))
    uit = bytearray(b[:basis]); regels = bytearray(struct.pack('<I', aantal))
    for naam, inhoud, vlag in lijst:
        uit += b'\0' * (-(len(uit) - basis) % 16)
        regels += struct.pack('<I', len(naam)) + naam + struct.pack('<QQ', len(uit) - basis, len(inhoud)) + hashlib.md5(inhoud).digest() + vlag; uit += inhoud
    uit += b'\0' * (-len(uit) % 16); uit[32:40] = struct.pack('<Q', len(uit)); uit += regels
    open(pad + '.nieuw', 'wb').write(uit); os.replace(pad + '.nieuw', pad)

if __name__ == '__main__': orden(sys.argv[1])
