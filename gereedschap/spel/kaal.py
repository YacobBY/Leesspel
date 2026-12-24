#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt het commentaar uit GDScript: een kwart van wat een script door gzip weegt. Elke regel houdt zijn nummer, dus een fout in de console wijst nog naar de goede.
orden.py doet het in index.pck. Voor de pakketten (export.sh):  kaal.py <spel> <map> < lijst     zet van elk .gd uit de lijst een kale kopie in de map"""
import os, re, sys

# Eerst de teksten: daar mag een # in staan. Wat dan nog met # begint is commentaar, tot het eind van de regel.
DEEL = re.compile(r'''("""(?:\\.|[^\\])*?"""|\'\'\'(?:\\.|[^\\])*?\'\'\'|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')|[ \t]*#[^\n]*''', re.S)
def kaal(tekst): return DEEL.sub(lambda m: m.group(1) or '', tekst)

if __name__ == '__main__':
    spel, doel = sys.argv[1:]
    for f in sys.stdin.read().split('\n'):
        if not f.endswith('.gd'): continue
        os.makedirs(os.path.dirname(os.path.join(doel, f)), exist_ok=True)
        open(os.path.join(doel, f), 'w', encoding='utf-8').write(kaal(open(os.path.join(spel, f), encoding='utf-8').read()))
