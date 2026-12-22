#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet foto's van speel.js naast elkaar om ze in een keer te bekijken:  vel.py uit.png foto1.png foto2.png ..."""
import sys
from PIL import Image
beelden = [Image.open(f).convert("RGB") for f in sys.argv[2:]]
beelden = [b.resize((480, b.height * 480 // b.width), Image.LANCZOS) for b in beelden]
vel = Image.new("RGB", (490 * len(beelden) - 10, max(b.height for b in beelden)), "#333")
for i, b in enumerate(beelden):
    vel.paste(b, (490 * i, 0))
vel.save(sys.argv[1])
