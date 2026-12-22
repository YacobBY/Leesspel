#!/usr/bin/env bash
# Zet het spel op GitHub Pages, onder /spel/, naast de proefpagina die er al staat (/proef/).
#   gereedschap/spel/zet-online.sh [exportmap]     zonder map: maakt eerst een verse gewone export
# De tak gh-pages heeft steeds een commit: de vorige uitgave wordt vervangen.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; WORTEL=$PWD
MAP="${1:-}"
if [ -z "$MAP" ]; then MAP=tmp/spel/online; gereedschap/spel/export.sh "$MAP"; fi
for f in index.html index.wasm index.pck sw.js; do [ -s "$MAP/$f" ] || { echo "geen export in $MAP ($f ontbreekt)" >&2; exit 1; }; done
VERSIE=$(git rev-parse --short HEAD); ADRES=$(git remote get-url origin)
SITE=$(mktemp -d "$WORTEL/tmp/site-XXXXXX"); trap 'rm -rf "$SITE"' EXIT
git clone -q --depth 1 -b gh-pages "$ADRES" "$SITE/oud"
mkdir "$SITE/nieuw"; cp -r "$SITE/oud/proef" "$SITE/nieuw/"; cp -r "$MAP" "$SITE/nieuw/spel"; touch "$SITE/nieuw/.nojekyll"
cat > "$SITE/nieuw/index.html" <<'H'
<!doctype html><html lang="nl"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Leesspel</title>
<style>body{font:20px/1.5 system-ui,sans-serif;background:#fff7ec;color:#4b3f52;max-width:30em;margin:2em auto;padding:0 1em}a{color:#7a4fa3}</style>
<h1>Leesspel</h1><p><a href="spel/">Speel "De wind is weg"</a></p><p><a href="proef/">De proefpagina voor het voorlezen</a></p>
<p><small>Broncode (GPL-3.0-or-later): <a href="https://github.com/YacobBY/Leesspel">github.com/YacobBY/Leesspel</a></small></p></html>
H
cd "$SITE/nieuw"; git init -q -b gh-pages; git add -A
git -c user.name="$(git -C "$WORTEL" config user.name)" -c user.email="$(git -C "$WORTEL" config user.email)" commit -q -m "Uitgave van $VERSIE"
git push -q -f "$ADRES" gh-pages
echo "online gezet: versie $VERSIE, $(du -sh spel | cut -f1) spel"
