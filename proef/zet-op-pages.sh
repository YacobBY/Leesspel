#!/usr/bin/env bash
# Zet de proefpagina op GitHub Pages: bouwt haar en pusht de uitkomst naar de tak gh-pages,
# onder /proef/.  Pages staat ingesteld op die tak.  (Geen workflow: de inlog op de
# ontwikkelcomputer mag geen workflows pushen.)
set -euo pipefail
cd "$(dirname "$0")"
./bouw.sh
site=$(mktemp -d)
mkdir -p "$site/proef"
cp -r index.html app.js werker.js tinyasr-werker.js sw.js opname-worklet.js lib modellen "$site/proef/"
touch "$site/.nojekyll"
printf '<!doctype html><html lang="nl"><meta charset="utf-8"><title>Leesspel</title><p><a href="proef/">Leesproef</a></p></html>' > "$site/index.html"
versie=$(git rev-parse --short HEAD)
cd "$site"
git init -q -b gh-pages
git add -A
git -c user.name="$(git -C "$OLDPWD" config user.name)" -c user.email="$(git -C "$OLDPWD" config user.email)" \
  commit -q -m "Proefpagina van $versie"
git push -q -f "$(git -C "$OLDPWD" remote get-url origin)" gh-pages
rm -rf "$site"
echo "gepusht naar gh-pages"
