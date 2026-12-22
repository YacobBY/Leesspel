#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet het plaatje van het wachtvel (wacht.gd) in spel/web/shell.html:   wachtvel.py wacht.png shell.html
Klein en zonder verlies (webp), en in de pagina zelf: het staat er al voor er iets anders binnen is."""
import base64
import io
import os
import re
import sys
from PIL import Image

png, pagina = sys.argv[1:]
b = io.BytesIO()
Image.open(png).convert("RGBA").save(b, format="WEBP", lossless=True, quality=100, method=6)
oud = open(pagina, encoding="utf-8").read()
nieuw, n = re.subn(r"--vel: url\([^)]*\)", "--vel: url(data:image/webp;base64,%s)" % base64.b64encode(b.getvalue()).decode(), oud)
assert n == 1, "in shell.html hoort een keer --vel: url(...) te staan"
if nieuw != oud:
    open(pagina + ".nieuw", "w", encoding="utf-8").write(nieuw)
    os.replace(pagina + ".nieuw", pagina)
print("wachtvel: %d B beeld, pagina %d B" % (len(b.getvalue()), len(nieuw.encode())))
