#!/usr/bin/env bash
# Bouwt de proefpagina: bundelt de code en haalt op wat niet in git staat
# (de rekenkern van onnxruntime, vosk.js en het kleine Nederlandse Vosk-model).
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
# tinyasr (GPL-3.0-or-later): de rekenkern en het model voor Nederlands, op een vaste versie
TINY=https://raw.githubusercontent.com/dkaraush/tinyasr/27a9038d667b49350b529dfcadb45c210f98be75
mkdir -p lib/tinyasr
for f in tinyasr tinyasr-relaxed tinyasr-mt tinyasr-mt-relaxed; do
  [ -f lib/tinyasr/$f.wasm ] || curl -sfL -o lib/tinyasr/$f.wasm "$TINY/web/$f.wasm"
done
for f in nl-sv-no-da-is-af.tzf.gz silero_vad.onnx.gz; do
  [ -f modellen/$f ] || curl -sfL -o modellen/$f "$TINY/models/$f"
done
echo "klaar: node server.js  ->  http://localhost:8791/"
