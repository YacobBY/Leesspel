#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet de proefpagina op GitHub Pages: bouwt haar en pusht de uitkomst naar de tak gh-pages, onder /proef/. Wat er verder al
# staat (het spel onder /spel/, de voorpagina) blijft staan; dat is van gereedschap/spel/zet-online.sh.
#   proef/zet-op-pages.sh          --droog = alles klaarzetten, maar niet pushen
# Pages staat ingesteld op die tak. (Geen workflow: de inlog op de ontwikkelcomputer mag geen workflows pushen.)
set -euo pipefail
cd "$(dirname "$0")"
./bouw.sh
WORTEL=$(git rev-parse --show-toplevel); ADRES=$(git remote get-url origin); VERSIE=$(git rev-parse --short HEAD)
NAAM=$(git config user.name); POST=$(git config user.email)
mkdir -p "$WORTEL/tmp"; SITE=$(mktemp -d "$WORTEL/tmp/site-XXXXXX"); trap 'rm -rf "$SITE"' EXIT
git clone -q --depth 1 -b gh-pages "$ADRES" "$SITE"
rm -rf "$SITE/.git" "$SITE/proef"; mkdir "$SITE/proef"
cp -r index.html app.js werker.js sw.js opname-worklet.js lib modellen oor "$SITE/proef/"
rm -rf "$SITE/proef/lib/tinyasr" "$SITE"/proef/modellen/{nl-sv-*,silero*}      # van voor het oor; kan er hier nog staan
touch "$SITE/.nojekyll"
[ -f "$SITE/index.html" ] || printf '<!doctype html><html lang="nl"><meta charset="utf-8"><title>Leesspel</title><p><a href="proef/">Leesproef</a></p></html>' > "$SITE/index.html"
cd "$SITE"
git init -q -b gh-pages
echo "* -text" > .gitattributes          # git mag niets aan de bestanden veranderen: het spel controleert vingerafdrukken
git -c core.autocrlf=false add -A
git -c user.name="$NAAM" -c user.email="$POST" commit -q -m "Proefpagina van $VERSIE"
du -sh -- */
if [ "${1:-}" = --droog ]; then echo "droog: niets gepusht"; exit; fi
git push -q -f "$ADRES" gh-pages
echo "gepusht naar gh-pages"
