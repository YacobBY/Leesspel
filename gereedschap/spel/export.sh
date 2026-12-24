#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# De webexport.
#   gereedschap/spel/export.sh debug [map]    -> tmp/spel/debug    hiermee speel en test je: fouten in GDScript staan in de console
#   gereedschap/spel/export.sh [map]          -> tmp/spel/gewoon   voor het kind; deze zwijgt over fouten. Alleen afleveringen met `"af": true` gaan mee
#   gereedschap/spel/export.sh alles [map]    -> tmp/spel/alles    dezelfde, met wat nog niet af is erbij (te spelen met ?proef=1&verhaal=<id>)
# Werk je met meer tegelijk, geef dan een eigen map. LEES_PROJ=<map> neemt een kopie van spel/ (ook bij test.sh).
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORTEL="$(cd "$HIER/../.." && pwd)"
if "$WORTEL/gereedschap/spel/ver.sh" kan; then exec "$WORTEL/gereedschap/spel/ver.sh" export.sh "$@"; fi      # deze pc vol? dan op een andere machine
PROJ="${LEES_PROJ:-$WORTEL/spel}"; KLAD="$WORTEL/tmp/spel"; mkdir -p "$KLAD"
SOORT=release; NAAM=gewoon; AF=--af
case "${1:-}" in debug) SOORT=debug; NAAM=debug; AF=; shift;; alles) NAAM=alles; AF=; shift;; esac
DOEL="${1:-$KLAD/$NAAM}"; mkdir -p "$DOEL"; DOEL="$(cd "$DOEL" && pwd)"
GODOT="${GODOT:-godot}"
WERK="$(mktemp -d "$KLAD/export-XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
UIT="$WERK/uit"; mkdir -p "$UIT"
export XDG_CONFIG_HOME="$WERK/config"                     # wel de instellingen, NIET XDG_DATA_HOME: daar staan de sjablonen
poort() { if grep -qE '^(USER )?(SCRIPT )?ERROR:' "$1"; then grep -E -A4 '^(USER )?(SCRIPT )?ERROR:' "$1" | head -40; echo "EXPORT FOUT: de motor logde fouten"; exit 1; fi; }

# Een fout in een verhaal houdt alleen de export voor het kind tegen.
if [ "$SOORT" = release ]; then "$HIER/verhaal.sh" $AF; else "$HIER/verhaal.sh" || echo "LET OP: het verhaal is niet goed, de debug-export gaat door"; fi

node "$HIER/toets_pakketten.mjs" --spel "$PROJ" --schrijf $AF || [ "$SOORT" = debug ]      # wat niet in index.pck hoort: spel/pakketten.json

exec 9>"$KLAD/slot"; flock 9                              # nooit tegelijk met een import of de proeven
timeout 300 "$GODOT" --headless --import --path "$PROJ" > "$WERK/import.log" 2>&1 || { tail -20 "$WERK/import.log"; exit 1; }
poort "$WERK/import.log"
# De eigen, kleine Godot (gereedschap/godot/LEESMIJ.md), als die er is; anders de gewone sjablonen. LEES_SJABLOON=gewoon dwingt de gewone af.
SJABLONEN="${LEES_SJABLOON:-$WORTEL/gereedschap/godot/sjabloon}"; ZIP="web_nothreads_$SOORT.zip"
VERSIE="$("$GODOT" --version | grep -oE '^[0-9.]+\.[a-z]+[0-9]*' || true)"
if [ -s "$SJABLONEN/$ZIP" ] && [ "$(cat "$SJABLONEN/versie.txt" 2>/dev/null)" = "$VERSIE" ]; then
  mkdir -p "$WERK/data/godot/export_templates/$VERSIE"; cp "$SJABLONEN/$ZIP" "$WERK/data/godot/export_templates/$VERSIE/"
  SJABLOON=(env "XDG_DATA_HOME=$WERK/data"); echo "sjabloon: eigen Godot ($SJABLONEN)"
  if grep -rnwFf "$WORTEL/gereedschap/godot/weg.txt" "$PROJ" --include=*.gd --include=*.tscn --include=*.tres --exclude-dir=tests --exclude-dir=.godot | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#' | sed 's/#.*//' | grep -wFf "$WORTEL/gereedschap/godot/weg.txt"; then
    echo "EXPORT FOUT: deze klassen zitten niet in onze eigen Godot; zie gereedschap/godot/LEESMIJ.md"; exit 1; fi
  if grep -rnE '\bImage\.create\(' "$PROJ" --include=*.gd --exclude-dir=tests --exclude-dir=.godot; then echo "EXPORT FOUT: Image.create zit niet in onze eigen Godot; neem Image.create_empty"; exit 1; fi
else SJABLOON=(); echo "sjabloon: gewone Godot"; fi
rm -rf "$PROJ/.godot/exported"                            # een scherm waarvan het script een vorige keer niet compileerde blijft daar zonder script liggen, ook als het nu goed is
timeout 300 "${SJABLOON[@]}" "$GODOT" --headless --path "$PROJ" --export-$SOORT Web "$UIT/index.html" > "$WERK/export.log" 2>&1 || { tail -20 "$WERK/export.log"; exit 1; }
poort "$WERK/export.log"
python3 "$HIER/orden.py" "$UIT/index.pck"                 # op volgorde, scripts zonder commentaar, platen op volle kracht ingepakt: 0,9 MB minder door gzip
# De pakketten naast het spel. Ze veranderen zelden: zolang de inhoud gelijk is komt een pakket uit tmp/spel/pakketten.
KAS="$KLAD/pakketten"; mkdir -p "$KAS" "$WERK/pak"; declare -A MERK; NIEUW=()
for n in $(node "$HIER/toets_pakketten.mjs" --spel "$PROJ" --lijsten "$WERK/pak" $AF); do
  L="$WERK/pak/$n.lijst"; MERK[$n]="$KAS/$n-$( (cat "$L" "$HIER/pakket.gd"; ! grep -q '\.gd$' "$L" || cat "$HIER/kaal.py"; cd "$PROJ"; sed 'p;s/$/.import/' "$L" | tr '\n' '\0' | xargs -0 cat 2>/dev/null || true) | sha256sum | cut -c1-16).pck.gz"
  [ -s "${MERK[$n]}" ] || NIEUW+=("$n")
done
if [ ${#NIEUW[@]} -gt 0 ]; then (cd "$WERK/pak"; cat "${NIEUW[@]/%/.lijst}") | python3 "$HIER/kaal.py" "$PROJ" "$WERK/pak/scripts"; timeout 600 "$GODOT" --headless --path "$PROJ" --script "$HIER/pakket.gd" -- "$WERK/pak" "${NIEUW[@]}" > "$WERK/pak.log" 2>&1 || { cat "$WERK/pak.log"; echo "EXPORT FOUT: een pakket"; exit 1; }; grep PAKKET "$WERK/pak.log"; fi
for n in ${NIEUW[@]+"${NIEUW[@]}"}; do rm -f "${KAS:?}/${n:?}"-????????????????.pck.gz; mv "$WERK/pak/$n.pck.gz" "${MERK[$n]}"; done
for n in "${!MERK[@]}"; do cp "${MERK[$n]}" "$UIT/$n.pck.gz"; done
exec 9>&-
grep -q 'leesspel-schil' "$UIT/index.html" || { echo "EXPORT FOUT: index.html is niet de eigen schil"; exit 1; }
rm -f "$UIT"/index.{png,apple-touch-icon.png,icon.png}

# hoeveel verhalen er op het beginscherm staan: dan ligt de heuvel van het wachtvel waar die van het spel komt
sed -i "s#/\*VERHALEN\*/[0-9]*#$(grep -c '"af": true' "$PROJ/verhaal/index.json")#" "$UIT/index.html"
# wat naast Godot staat
cp "$PROJ"/web/{waker,brug,bewaar,toestel,letterwind,nep-oor}.js "$PROJ/web/manifest.json" "$PROJ"/web/icoon-*.png "$UIT/"
cp "$PROJ/icoon.svg" "$UIT/icoon.svg"
cp "$PROJ/letters/Leesletter-Regular.ttf" "$UIT/Leesletter.ttf"; cp "$PROJ/letters/Nunito-Bold.ttf" "$UIT/Knopletter.ttf"
mkdir -p "$UIT/licenties"; cp "$PROJ"/letters/OFL-*.txt "$UIT/licenties/"; cp "$WORTEL/LICENSE" "$UIT/licenties/GPL-3.0.txt"
cp "$WORTEL/gereedschap/godot/LICENTIE-Godot.txt" "$UIT/licenties/Godot-MIT.txt"
cp "$WORTEL/gereedschap/geluid/opname/HERKOMST.md" "$UIT/licenties/Dierengeluiden.txt"      # wie de dieren opnam: CC BY vraagt om hun namen
"$WORTEL/oor/zet-klaar.sh" "$UIT/oor"                      # het luisteren: tinyasr en het model
python3 - "$UIT" "$PROJ/web/sw.js" <<'PY'
import hashlib, json, os, sys
uit, sw = sys.argv[1:]
def h(n): return hashlib.sha256(open(os.path.join(uit, n), 'rb').read()).hexdigest()[:12]
groot = {n: h(n) for n in ['index.wasm', 'index.pck']}                              # moet altijd
los = {n: h(n) for n in sorted(os.listdir(uit)) if n.endswith('.pck.gz')}            # pas als iemand erom vraagt
maten = {n: os.path.getsize(os.path.join(uit, n)) for n in los}
open(os.path.join(uit, 'bestanden.js'), 'w').write('// Gemaakt door gereedschap/spel/export.sh\nexport const GROOT = %s;\nexport const LOS = %s;\nexport const MATEN = %s;\n' % tuple(map(json.dumps, (groot, los, maten))))
klein = {}
for map_, _, namen in os.walk(uit):
    for n in namen:
        p = os.path.relpath(os.path.join(map_, n), uit).replace(os.sep, '/')
        # groter dan 0,4 MB (rekenkern, model) bewaart het oor zelf: een service worker haalt zoiets niet betrouwbaar op
        if p not in groot and p not in los and os.path.getsize(os.path.join(uit, p)) < 400000: klein[p] = h(p)
klein = dict(sorted(klein.items()))
bron = open(sw).read()
alles = {n: os.path.getsize(os.path.join(uit, n)) for n in [*klein, *groot, *los]}      # voor de laadbalk bij een nieuwe versie
for naam, lijst in (('KLEIN', klein), ('GROOT', groot), ('LOS', los), ('MATEN', alles)):
    assert bron.count('/*%s*/{}' % naam) == 1
    bron = bron.replace('/*%s*/{}' % naam, json.dumps(lijst, indent=1))
open(os.path.join(uit, 'sw.js'), 'w').write(bron)
print('klein: %d bestanden, %.2f MB' % (len(klein), sum(os.path.getsize(os.path.join(uit, n)) for n in klein) / 1e6))
PY
rsync -a --delete "$UIT/" "$DOEL/"
python3 - "$DOEL" <<'PY'
import gzip, os, re, sys                                   # wat een kind de eerste keer ophaalt voor het eerste beeld, door gzip
m = sys.argv[1]; g = lambda n: len(gzip.compress(open(os.path.join(m, n), 'rb').read(), 6))
eerst = {n: g(n) for n in ['index.wasm', 'index.pck']}
stem = [os.path.getsize(os.path.join(m, n)) for n in os.listdir(m) if n.startswith('stem-')]
if stem: print('de gewone stem: %d pakketten, samen %.1f miljoen bytes; komt alleen als iemand hem aanzet' % (len(stem), sum(stem) / 1e6))
eerst['de rest'] = sum(g(n) for n in re.findall(r'^ "([^"]+)"', open(os.path.join(m, 'sw.js')).read().split('const GROOT')[0], re.M) if not n.startswith(('licenties/', 'icoon-')))
print('eerste beeld: %.2f miljoen bytes door gzip (%s); de grens is 11,2' % (sum(eerst.values()) / 1e6, ', '.join('%s %.2f' % (k, v / 1e6) for k, v in eerst.items())))
if sum(eerst.values()) > 11.2e6: print('LET OP: het eerste bezoek is te groot. Zie spel/pakketten.json: wat hoort daar nog in?')
PY
echo "EXPORT GOED: $DOEL ($SOORT)"
