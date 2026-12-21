#!/usr/bin/env bash
# Bakt en keurt een plek en maakt een kijkvel. Mag met tientallen tegelijk draaien.
#   keur.sh <plek>       fouten en waarschuwingen, en tmp/keur/<plek>.png (vel) en <plek>-telefoon.png (toneel op ware grootte)
#   keur.sh sjabloon     hetzelfde voor het sjabloon
#   keur.sh alles        alle plekken (KEUR_TEGELIJK=8)
# KEUR_BAK=nee slaat het bakken over.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORTEL="$(cd "$HIER/../.." && pwd)"
[ $# -ge 1 ] || { sed -n '2,6p' "$0"; exit 2; }
WAT="$1"
if "$HIER/ver.sh" kan 2>/dev/null; then exec "$HIER/ver.sh" keur.sh "$@"; fi   # deze pc vol: op een andere machine
if [ "$WAT" = alles ]; then
	find "$HIER/plekken" -mindepth 2 -maxdepth 2 -name plek.gd -printf '%h\n' | sed 's#.*/##' | sort | xargs -P "${KEUR_TEGELIJK:-8}" -n 1 "$0"
	exit
fi
[ "${KEUR_BAK:-ja}" = nee ] || "$HIER/bak.sh" "$WAT"
if [ "$WAT" = sjabloon ]; then MAP="$WORTEL/tmp/kunst/sjabloon"; BRON="$HIER/sjabloon"; else MAP="$WORTEL/spel/plekken/$WAT"; BRON="$HIER/plekken/$WAT"; fi
VEL="$WORTEL/tmp/keur"
mkdir -p "$VEL" "$WORTEL/tmp/kunst"
WERK="$(mktemp -d "$WORTEL/tmp/kunst/keur-$WAT-XXXXXX")"
trap 'rm -rf "$WERK"' EXIT
export XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" XDG_CACHE_HOME="$WERK"
goed=0
timeout -k 5 60 "${GODOT:-godot}" --headless --path "$HIER" --script res://kern/kijkvel.gd -- "$MAP" "$WERK/$WAT.png" >"$WERK/log" 2>&1 || true
if grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then echo "$WAT: het kijkvel is mislukt" >&2; grep -v '^$' "$WERK/log" | head -20 >&2; goed=1; fi
node "$HIER/kern/keur.mjs" "$MAP" "$BRON" "$WORTEL/spel/plekken" "$WERK/$WAT.txt" || goed=1
for f in "$WAT.png" "$WAT-telefoon.png"; do if [ -f "$WERK/$f" ]; then mv -f "$WERK/$f" "$VEL/$f"; echo "bekijk: $VEL/$f"; fi; done
exit $goed
