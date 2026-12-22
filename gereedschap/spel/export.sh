#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# De webexport.
#   gereedschap/spel/export.sh debug [map]    -> tmp/spel/debug    hiermee speel en test je: fouten in GDScript staan in de console
#   gereedschap/spel/export.sh [map]          -> tmp/spel/gewoon   voor het kind; deze zwijgt over fouten
# Werk je met meer tegelijk, geef dan een eigen map. LEES_PROJ=<map> neemt een kopie van spel/ (ook bij test.sh).
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORTEL="$(cd "$HIER/../.." && pwd)"
if "$WORTEL/gereedschap/spel/ver.sh" kan; then exec "$WORTEL/gereedschap/spel/ver.sh" export.sh "$@"; fi      # deze pc vol? dan op een andere machine
PROJ="${LEES_PROJ:-$WORTEL/spel}"; KLAD="$WORTEL/tmp/spel"; mkdir -p "$KLAD"
SOORT=release; NAAM=gewoon
if [ "${1:-}" = debug ]; then SOORT=debug; NAAM=debug; shift; fi
DOEL="${1:-$KLAD/$NAAM}"; mkdir -p "$DOEL"; DOEL="$(cd "$DOEL" && pwd)"
GODOT="${GODOT:-godot}"
WERK="$(mktemp -d "$KLAD/export-XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
UIT="$WERK/uit"; mkdir -p "$UIT"
export XDG_CONFIG_HOME="$WERK/config"                     # wel de instellingen, NIET XDG_DATA_HOME: daar staan de sjablonen
poort() { if grep -qE '^(USER )?(SCRIPT )?ERROR:' "$1"; then grep -E -A4 '^(USER )?(SCRIPT )?ERROR:' "$1" | head -40; echo "EXPORT FOUT: de motor logde fouten"; exit 1; fi; }

# Een fout in een verhaal houdt alleen de export voor het kind tegen.
if [ "$SOORT" = release ]; then "$HIER/verhaal.sh"; else "$HIER/verhaal.sh" || echo "LET OP: het verhaal is niet goed, de debug-export gaat door"; fi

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
else SJABLOON=(); echo "sjabloon: gewone Godot"; fi
timeout 300 "${SJABLOON[@]}" "$GODOT" --headless --path "$PROJ" --export-$SOORT Web "$UIT/index.html" > "$WERK/export.log" 2>&1 || { tail -20 "$WERK/export.log"; exit 1; }
poort "$WERK/export.log"
for m in "$PROJ"/verhaal/*/stemmen; do          # de losse woorden (hulp bij een woord) zijn een los pakket, dat het spel na de start ophaalt
  [ -d "$m" ] || continue; n="$(basename "$(dirname "$m")")"
  timeout 300 "$GODOT" --headless --path "$PROJ" --script "$WORTEL/gereedschap/stemmen/pakket.gd" -- "$n" "$UIT/woorden-$n.pck.gz" | grep PAKKET
done
for d in hond poes konijn vos muis; do           # de kleren ook: een kind haalt alleen die van zijn eigen dier en van Komma, en pas als ze iets anders dragen
  timeout 300 "$GODOT" --headless --path "$PROJ" --script "$WORTEL/gereedschap/kunst/kleren/pakket.gd" -- "$d" "$UIT/kleren-$d.pck.gz" | grep PAKKET
done
exec 9>&-
grep -q 'leesspel-schil' "$UIT/index.html" || { echo "EXPORT FOUT: index.html is niet de eigen schil"; exit 1; }
rm -f "$UIT"/index.{png,apple-touch-icon.png,icon.png}

# wat naast Godot staat
cp "$PROJ"/web/{waker,brug,bewaar,toestel,nep-oor}.js "$PROJ/web/manifest.json" "$PROJ"/web/icoon-*.png "$UIT/"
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
groot = {n: h(n) for n in ['index.wasm', 'index.pck'] + sorted(n for n in os.listdir(uit) if n.startswith(('woorden-', 'kleren-')))}
open(os.path.join(uit, 'bestanden.js'), 'w').write(
    '// Gemaakt door gereedschap/spel/export.sh\nexport const GROOT = %s;\n' % json.dumps(groot))
klein = {}
for map_, _, namen in os.walk(uit):
    for n in namen:
        p = os.path.relpath(os.path.join(map_, n), uit).replace(os.sep, '/')
        # groter dan 0,4 MB (rekenkern, model) bewaart het oor zelf: een service worker haalt zoiets niet betrouwbaar op
        if p not in groot and os.path.getsize(os.path.join(uit, p)) < 400000: klein[p] = h(p)
klein = dict(sorted(klein.items()))
bron = open(sw).read()
for naam, lijst in (('KLEIN', klein), ('GROOT', groot)):
    assert bron.count('/*%s*/{}' % naam) == 1
    bron = bron.replace('/*%s*/{}' % naam, json.dumps(lijst, indent=1))
open(os.path.join(uit, 'sw.js'), 'w').write(bron)
print('klein: %d bestanden, %.2f MB' % (len(klein), sum(os.path.getsize(os.path.join(uit, n)) for n in klein) / 1e6))
PY
rsync -a --delete "$UIT/" "$DOEL/"
for f in index.wasm index.pck; do echo "$f $(stat -c%s "$DOEL/$f") B, ingepakt $(gzip -6 -c "$DOEL/$f" | wc -c) B"; done
echo "EXPORT GOED: $DOEL ($SOORT)"
