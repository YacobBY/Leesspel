#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet in een map wat de browser van het oor nodig heeft:  oor/zet-klaar.sh <doelmap>
# Haalt zo nodig eerst het model op. Gebruikt door proef/bouw.sh en gereedschap/spel/export.sh.
set -euo pipefail
DOEL="${1:?geef een doelmap}"; mkdir -p "$DOEL"; DOEL="$(cd "$DOEL" && pwd)"
cd "$(dirname "${BASH_SOURCE[0]}")"
./haal-modellen.sh
rm -rf "$DOEL/lib" "$DOEL/modellen"; mkdir -p "$DOEL/lib" "$DOEL/modellen"
cp oor.js beurt.js volg.js microfoon.js omreken.js bestanden.js opname-worklet.js tinyasr-werker.js "$DOEL/"
cp lib/*.wasm "$DOEL/lib/"
cp modellen/{nl-sv-no-da-is-af.tzf.gz,silero_vad.onnx.gz} "$DOEL/modellen/"
cp tinyasr/BRON.txt "$DOEL/BRON.txt"             # de GPL vraagt dat de bron erbij staat
