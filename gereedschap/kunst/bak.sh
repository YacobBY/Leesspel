#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt beeld. Mag met tientallen tegelijk draaien: elk proces werkt in een eigen map en schrijft niets in dit project.
#   bak.sh <plek>            bakt plekken/<plek>/ naar spel/plekken/<plek>/ en werkt spel/plekken/index.json bij
#   bak.sh dier <id>         bakt kern/dieren/<id>.gd naar spel/beeld/dieren/<id>.png + .json (alleen dat dier)
#   bak.sh portret <id>      bakt kern/dieren/<id>_portret.gd naar spel/beeld/portretten/<id>.png + .json
#   bak.sh <onderdeel>       bakt onderdelen/<onderdeel>.gd naar spel/beeld/ (bv. dieren, gemeen)
#   bak.sh sjabloon          proef: bakt het sjabloon naar tmp/kunst/sjabloon/ (niet in het spel)
#   bak.sh jaar <plek>       herfst, winter en lente van een plek -> spel/jaargetijden/<jaargetijde>/<plek>/ (alleen wat van de zomer verschilt)
#   bak.sh jaar alles        van alle plekken, de titel en de kaart
#   bak.sh jaar sjabloon     proef: naar tmp/kunst/jaargetijden/ (niet in het spel)
#   bak.sh alles             alles naast elkaar (BAK_TEGELIJK=8)
#   bak.sh index | lijst     alleen de index | LIJST.md en lijst/*.png van alle gedeelde texturen en voorwerpen
# BAK_UIT=<map> schrijft ergens anders heen. BAK_TIJD=60 is de tijdslimiet in seconden (dieren: 1500).
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORTEL="$(cd "$HIER/../.." && pwd)"
PLEKKEN="$WORTEL/spel/plekken"
KLAD="$WORTEL/tmp/kunst"
GODOT="${GODOT:-godot}"
[ $# -ge 1 ] || { sed -n '3,14p' "$0"; exit 2; }
WAT="$1"
if "$HIER/ver.sh" kan 2>/dev/null; then exec "$HIER/ver.sh" bak.sh "$@"; fi   # deze pc vol: op een andere machine
mkdir -p "$KLAD" "$PLEKKEN" "$WORTEL/spel/beeld"

index() {
	exec 9>"$KLAD/index.slot"
	flock 9
	node "$HIER/kern/index.mjs" "$PLEKKEN"
	exec 9>&-
}
JAREN="$WORTEL/spel/jaargetijden"

if [ "$WAT" = index ]; then index; exit; fi
if [ "$WAT" = alles ]; then
	{ find "$HIER/plekken" -mindepth 2 -maxdepth 2 -name plek.gd -printf '%h\n' | sed 's#.*/##'
	  find "$HIER/kern/dieren" -name '[!_]*.gd' -printf '%f\n' | sed -E 's#^(.*)_portret\.gd$#portret \1#; t; s#^(.*)\.gd$#dier \1#'
	  find "$HIER/onderdelen" -name '*.gd' ! -name lijst.gd -printf '%f\n' | sed 's#\.gd$##'; } \
		| sort | xargs -P "${BAK_TEGELIJK:-8}" -L 1 "$0"
	exit
fi

if [ "$WAT" = jaar ] && [ "${2:-}" = alles ]; then
	{ find "$HIER/plekken" -mindepth 2 -maxdepth 2 -name plek.gd -printf '%h\n' | sed 's#.*/##'; echo titel; echo kaart; } | sort | xargs -P "${BAK_TEGELIJK:-8}" -n 1 "$0" jaar
	exit
fi

WERK="$(mktemp -d "$KLAD/werk-$WAT-XXXXXX")"
trap 'rm -rf "$WERK"' EXIT
mkdir -p "$WERK/uit" "$WERK/xdg"
export XDG_DATA_HOME="$WERK/xdg" XDG_CONFIG_HOME="$WERK/xdg" XDG_CACHE_HOME="$WERK/xdg"

ID=""
if [ "$WAT" = dier ] || [ "$WAT" = portret ]; then
	ID="${2:-}"; BRON="$HIER/kern/dieren/$ID.gd"; [ "$WAT" = dier ] || BRON="$HIER/kern/dieren/${ID}_portret.gd"
	if [ -z "$ID" ] || [ ! -f "$BRON" ]; then echo "bak.sh: geen ${BRON#"$HIER"/}" >&2; exit 2; fi
	DOEL="$WORTEL/spel/beeld"; TIJD="${BAK_TIJD:-120}"
	if [[ "$ID" = _* ]]; then DOEL="$KLAD/beeld"; fi          # het sjabloon komt niet in het spel
elif [ "$WAT" = jaar ]; then
	ID="${2:-}"; DOEL="$JAREN"; TIJD="${BAK_TIJD:-180}"
	if [ "$ID" = sjabloon ]; then DOEL="$KLAD/jaargetijden"
	elif [ ! -f "$HIER/plekken/$ID/plek.gd" ] && [[ "$ID" != titel && "$ID" != kaart ]]; then echo "bak.sh jaar <plek|titel|kaart|alles>" >&2; exit 2; fi
elif [ -f "$HIER/onderdelen/$WAT.gd" ]; then
	DOEL="$WORTEL/spel/beeld"; TIJD="${BAK_TIJD:-300}"
	if [ "$WAT" = lijst ]; then DOEL="$HIER"; fi
	if [ "$WAT" = dieren ]; then TIJD="${BAK_TIJD:-1500}"; fi          # de gladde dieren kosten samen ongeveer 8 minuten
elif [ "$WAT" = sjabloon ]; then DOEL="$KLAD/sjabloon"; TIJD="${BAK_TIJD:-60}"
elif [ -f "$HIER/plekken/$WAT/plek.gd" ]; then DOEL="$PLEKKEN/$WAT"; TIJD="${BAK_TIJD:-60}"
else echo "bak.sh: onbekend onderdeel '$WAT' (geen plekken/$WAT/plek.gd en geen onderdelen/$WAT.gd)" >&2; exit 2; fi
DOEL="${BAK_UIT:-$DOEL}"

status=0
timeout -k 5 "$TIJD" "$GODOT" --headless --path "$HIER" --script res://kern/bak.gd -- "$WAT" "$WERK/uit" "$ID" >"$WERK/log" 2>&1 || status=$?
grep -E '^(MELDING|KLAAR|kleuren)' "$WERK/log" | sed "s/^/$WAT: /" || true
if [ $status -ne 0 ] || grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then
	echo "$WAT: FOUT (code $status; 124 = te lang bezig). Er is niets overschreven." >&2
	grep -vE '^(Godot Engine|KLAAR|MELDING|$)' "$WERK/log" | head -40 >&2
	exit 1
fi
mkdir -p "$DOEL"
if [ "$WAT" = jaar ]; then                                      # uit/<jaargetijde>/x.png -> <jaargetijde>/<plek>/x.png; de titel zit in het eerste pakket en ligt daarom apart: titel/<jaargetijde>/x.png
	mkdir "$WERK/om"; mv "$WERK/uit/uit.json" "$WERK/weg.json"; mv "$WERK/uit/zomer.json" "$WERK/zomer.json"
	for j in herfst winter lente; do
		N="$j/$ID"; [ "$ID" != titel ] || N="titel/$j"
		mkdir -p "$(dirname "$WERK/om/$N")"; mv "$WERK/uit/$j" "$WERK/om/$N"
		for f in "$DOEL/$N"/*.png; do if [ -f "$f" ] && [ ! -f "$WERK/om/$N/$(basename "$f")" ]; then rm -f "$f" "$f.import"; fi; done
	done
	rmdir "$WERK/uit"; mv "$WERK/om" "$WERK/uit"
fi
# elk bestand in een keer op zijn plaats, zodat een lezer nooit een half bestand ziet
(cd "$WERK/uit" && find . -type f -printf '%P\n') | while read -r f; do
	mkdir -p "$DOEL/$(dirname "$f")"
	cmp -s "$WERK/uit/$f" "$DOEL/$f" && continue
	cp "$WERK/uit/$f" "$DOEL/$f.$$.nieuw" && mv -f "$DOEL/$f.$$.nieuw" "$DOEL/$f"
done
if [ "$DOEL" = "$PLEKKEN/$WAT" ]; then
	for f in voor.png avond.png dingen.png dingen.json; do
		if [ ! -f "$WERK/uit/$f" ]; then rm -f "$DOEL/$f" "$DOEL/$f.import"; fi
	done
	index
fi
if [ "$WAT" = jaar ]; then
	exec 9>"$KLAD/jaar.slot"; flock 9
	node "$HIER/kern/jaar_index.mjs" "$DOEL" "$ID" "$WERK/weg.json" "$WERK/zomer.json"
	exec 9>&-
fi
echo "$WAT${ID:+ $ID}: $(cd "$WERK/uit" && find . -type f -printf '%f %kkB  ')-> ${DOEL#"$WORTEL"/}"
