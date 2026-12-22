#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Haalt het Nederlandse model van tinyasr en de stemdetectie op, op een vaste versie en met controle, naar oor/modellen/
# (40 MB, niet in git). Staan ze er al goed, dan gebeurt er niets.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"; mkdir -p modellen
VAN=https://raw.githubusercontent.com/dkaraush/tinyasr/27a9038d667b49350b529dfcadb45c210f98be75/models
haal() {
  goed() { echo "$2  $1" | sha256sum -c --status 2>/dev/null; }
  goed "modellen/$1" "$2" && return
  echo "ophalen: $1"
  curl -fL --retry 3 --no-progress-meter -o "modellen/$1.deel" "$VAN/$1"
  goed "modellen/$1.deel" "$2" || { rm -f "modellen/$1.deel"; echo "FOUT: $1 heeft niet de verwachte inhoud" >&2; exit 1; }
  mv "modellen/$1.deel" "modellen/$1"
}
haal nl-sv-no-da-is-af.tzf.gz f3953e13b986071c11fc333ae6d9ca973fc0a67e9364fb5203e4ac7082e8d234
haal silero_vad.onnx.gz 4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13
