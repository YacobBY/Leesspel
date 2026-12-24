#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet het spel op GitHub Pages, onder /spel/, naast de proefpagina die er al staat (/proef/).
#   gereedschap/spel/zet-online.sh [exportmap]     zonder map: maakt eerst een verse gewone export
# Daarna opent online.js de echte site: als nieuw kind, en elk later verhaal een keer kort. De voorpagina maakt voorpagina.mjs.
# LEES_WEB=<adres> kijkt op een ander adres (om dit script zelf te proeven).
# De tak gh-pages heeft steeds een commit: de vorige uitgave wordt vervangen.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; WORTEL=$PWD
MAP="${1:-}"
if [ -z "$MAP" ]; then MAP=tmp/spel/online; gereedschap/spel/export.sh "$MAP"; fi
for f in index.html index.wasm index.pck sw.js; do [ -s "$MAP/$f" ] || { echo "geen export in $MAP ($f ontbreekt)" >&2; exit 1; }; done
VERSIE=$(git rev-parse --short HEAD); ADRES=$(git remote get-url origin); WEB=${LEES_WEB:-https://yacobby.github.io/Leesspel/spel}
SITE=$(mktemp -d "$WORTEL/tmp/site-XXXXXX"); trap 'rm -rf "$SITE"' EXIT
git clone -q --depth 1 -b gh-pages "$ADRES" "$SITE/oud"
mkdir "$SITE/nieuw"; cp -r "$SITE/oud/proef" "$SITE/nieuw/"; cp -r "$MAP" "$SITE/nieuw/spel"; touch "$SITE/nieuw/.nojekyll"
node gereedschap/spel/voorpagina.mjs > "$SITE/nieuw/index.html"
# Git mag niets aan de bestanden veranderen (regeleinden): de service worker controleert elk bestand op zijn vingerafdruk en weigert anders alles.
echo '* -text' > "$SITE/nieuw/.gitattributes"
cd "$SITE/nieuw"; git init -q -b gh-pages; git -c core.autocrlf=false add -A
git -c user.name="$(git -C "$WORTEL" config user.name)" -c user.email="$(git -C "$WORTEL" config user.email)" commit -q -m "Uitgave van $VERSIE"
git -c core.autocrlf=false clone -q . "$SITE/terug"; diff -rq spel "$SITE/terug/spel" || { echo "NIET online gezet: git veranderde deze bestanden" >&2; exit 1; }
git push -q -f "$ADRES" gh-pages
echo "online gezet: versie $VERSIE, $(du -sh spel | cut -f1) spel"
echo "wachten tot de site de nieuwe versie geeft, en dan de echte site proberen"
anders() { find spel -type f -printf '%P\n' | while read -r f; do curl -s "$WEB/$f?x=$RANDOM$RANDOM" | cmp -s - "spel/$f" || echo "$f"; done; }
for i in $(seq 1 30); do MIS=$(anders); [ -z "$MIS" ] && break; sleep 15; done
[ -z "$MIS" ] || { echo "ONLINE FOUT: de site geeft nog iets anders voor:" $MIS >&2; exit 1; }
cd "$WORTEL"; GOED=0
node gereedschap/spel/online.js "$WEB/" || GOED=1
for v in $(node -p "JSON.parse(fs.readFileSync('spel/verhaal/index.json')).afleveringen.filter((a) => a.af && a.nummer > 1).map((a) => a.id).join(' ')"); do node gereedschap/spel/online.js "$WEB/" --verhaal "$v" || GOED=1; done
exit $GOED
