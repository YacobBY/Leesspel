#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bouwt de proefpagina: bundelt de code en haalt op wat niet in git staat
# (de rekenkern van onnxruntime, vosk.js, het kleine Nederlandse Vosk-model, en het model van tinyasr via ../oor).
set -euo pipefail
cd "$(dirname "$0")"
[ -d node_modules ] || npm ci --ignore-scripts
npx esbuild src/proef.js --bundle --format=esm --outfile=app.js --target=es2022 --minify --sourcemap
npx esbuild src/werker.js --bundle --format=esm --outfile=werker.js --target=es2022 --minify --sourcemap
mkdir -p lib/ort modellen
cp node_modules/onnxruntime-web/dist/ort-wasm-simd-threaded.jsep.{mjs,wasm} lib/ort/
cp node_modules/vosk-browser/dist/vosk.js lib/
if [ ! -f modellen/vosk-model-small-nl-0.22.tar.gz ]; then
  tmp=$(mktemp -d)
  curl -sL -o "$tmp/m.zip" https://alphacephei.com/vosk/models/vosk-model-small-nl-0.22.zip
  unzip -q "$tmp/m.zip" -d "$tmp"
  mv "$tmp/vosk-model-small-nl-0.22" "$tmp/model"       # vosk-browser wil een map "model" in een tar.gz
  tar czf modellen/vosk-model-small-nl-0.22.tar.gz -C "$tmp" model
  rm -rf "$tmp"
fi
# tinyasr zit in het oor van het spel; dat zet zichzelf klaar, met vaste versie en controle
../oor/zet-klaar.sh oor
echo "klaar: node server.js  ->  http://localhost:8791/"
