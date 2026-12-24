#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt en keurt een plek en maakt een kijkvel. Mag met tientallen tegelijk draaien.
#   keur.sh <plek>       fouten en waarschuwingen, en tmp/keur/<plek>.png (vel) en <plek>-telefoon.png (toneel op ware grootte)
#   keur.sh dier <hond|poes|konijn|gans|vos|muis>[@rol] [houding ...]    snel kijken (rond 15 s): tmp/keur/dier-<id>.png (portretten, telefoonmaat, 1x),
#                        -3x-<n>.png (alle houdingen, vier richtingen) en -rollen.png (in alle kostuums). Het spel blijft zoals het is.
#   keur.sh dier <id>    bakt een nieuw dier en zijn portret, en maakt tmp/keur/dier-<id>.png
#   keur.sh jaar <plek|alles>   herfst, winter en lente: tmp/keur/jaargetijden/<plek>.png (vier naast elkaar op telefoonmaat), -avond.png en -klein.png
#   keur.sh sjabloon     hetzelfde voor het sjabloon
#   keur.sh alles        alle plekken (KEUR_TEGELIJK=8)
# KEUR_BAK=nee slaat het bakken over.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORTEL="$(cd "$HIER/../.." && pwd)"
[ $# -ge 1 ] || { sed -n '3,12p' "$0"; exit 2; }
WAT="$1"
if [ "$WAT" = dier ] && ls "$HIER/kern/gast/" | grep -qx "$(echo "${2:-}" | sed 's/@.*//').gd"; then export KUNST_HIER=ja; fi      # dat duurt maar even
if "$HIER/ver.sh" kan 2>/dev/null; then exec "$HIER/ver.sh" keur.sh "$@"; fi   # deze pc vol: op een andere machine
if [ "$WAT" = alles ]; then
	find "$HIER/plekken" -mindepth 2 -maxdepth 2 -name plek.gd -printf '%h\n' | sed 's#.*/##' | sort | xargs -P "${KEUR_TEGELIJK:-8}" -n 1 "$0"
	exit
fi
if [ "$WAT" = jaar ]; then
	ID="${2:-}"; VEL="$WORTEL/tmp/keur/jaargetijden"; mkdir -p "$VEL" "$WORTEL/tmp/kunst"
	if [ "$ID" = alles ]; then
		{ find "$HIER/plekken" -mindepth 2 -maxdepth 2 -name plek.gd -printf '%h\n' | sed 's#.*/##'; echo titel; echo kaart; } | sort | xargs -P "${KEUR_TEGELIJK:-8}" -n 1 "$0" jaar || FOUT=1
		XDG_DATA_HOME="$WORTEL/tmp/kunst" timeout 90 "${GODOT:-godot}" --headless --path "$HIER" --script res://kern/jaarvel.gd -- alles "$VEL" "$VEL/alles.png" >/dev/null 2>&1 || true
		echo "bekijk: $VEL/alles.png"
		exit "${FOUT:-0}"
	fi
	JAREN="$WORTEL/spel/jaargetijden"; W="$WORTEL/spel/plekken/$ID"
	if [ "$ID" = titel ] || [ "$ID" = kaart ]; then W="$ID"; fi
	if [ "$ID" = sjabloon ]; then JAREN="$WORTEL/tmp/kunst/jaargetijden"; W="$WORTEL/tmp/kunst/sjabloon"; "$HIER/bak.sh" sjabloon; fi
	[ "${KEUR_BAK:-ja}" = nee ] || "$HIER/bak.sh" jaar "$ID"
	WERK="$(mktemp -d "$WORTEL/tmp/kunst/keur-jaar-XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
	export XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" XDG_CACHE_HOME="$WERK"
	timeout -k 5 90 "${GODOT:-godot}" --headless --path "$HIER" --script res://kern/jaarvel.gd -- "$W" "$JAREN" "$WERK/$ID.png" "$WORTEL/spel" >"$WERK/log" 2>&1 || true
	if grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then echo "jaar $ID: het kijkvel is mislukt" >&2; grep -v '^$' "$WERK/log" | head -20 >&2; exit 1; fi
	for f in "$WERK"/*.png; do mv -f "$f" "$VEL/"; done; echo "bekijk: $VEL/$ID.png"
	node "$HIER/kern/keur_jaar.mjs" "$W" "$JAREN" "$WORTEL/spel"
	exit
fi
if [ "$WAT" = dier ]; then
	ID="${2:-}"; [ -n "$ID" ] || { echo "keur.sh dier <id>" >&2; exit 2; }
	if [ -f "$HIER/kern/gast/${ID%@*}.gd" ]; then                # hond poes konijn gans vos muis: alleen kijken, het spel blijft zoals het is
		shift 2
		mkdir -p "$WORTEL/tmp/keur" "$WORTEL/tmp/kunst"
		WERK="$(mktemp -d "$WORTEL/tmp/kunst/gast-${ID%@*}-XXXXXX")"
		trap 'rm -rf "$WERK"' EXIT
		export XDG_DATA_HOME="$WERK/xdg" XDG_CONFIG_HOME="$WERK/xdg" XDG_CACHE_HOME="$WERK/xdg"
		N="${KEUR_TEGELIJK:-6}"; P=()
		G=(timeout -k 5 120 "${GODOT:-godot}" --headless --path "$HIER" --script res://kern/gast_vel.gd --)
		for ((i = 0; i < N; i++)); do "${G[@]}" bak "$ID" $i "$N" "$WERK" "$@" >"$WERK/log$i" 2>&1 & P+=($!); done
		for p in "${P[@]}"; do wait "$p" || true; done
		rm -f "$WORTEL/tmp/keur/dier-$ID"{,-rollen,-3x-?}.png
		if ! grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK"/log?; then "${G[@]}" vel "$ID" "$WERK" "$WORTEL/spel/beeld" "$WORTEL/tmp/keur/dier-$ID" "$@" >"$WERK/logvel" 2>&1 || true; fi
		grep -h '^MELDING' "$WERK"/log? | sort -u || true
		if grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK"/log* || ! grep -q '^KLAAR' "$WERK/logvel"; then echo "$ID: FOUT" >&2; grep -hvE '^(Godot Engine|KLAAR|MELDING|$)' "$WERK"/log* | head -30 >&2; exit 1; fi
		ls "$WORTEL/tmp/keur/dier-$ID"{,-3x-?,-rollen}.png 2>/dev/null | sed "s/^/bekijk: /" || true
		exit 0
	fi
	BEELD="$WORTEL/spel/beeld"; if [[ "$ID" = _* ]]; then BEELD="$WORTEL/tmp/kunst/beeld"; fi
	mkdir -p "$WORTEL/tmp/keur" "$WORTEL/tmp/kunst"
	if [ "${KEUR_BAK:-ja}" != nee ]; then
		"$HIER/bak.sh" dier "$ID" & A=$!
		"$HIER/bak.sh" portret "$ID" & B=$!
		goed=0; wait $A || goed=1; wait $B || goed=1; [ $goed = 0 ] || exit 1
	fi
	WERK="$(mktemp -d "$WORTEL/tmp/kunst/keur-$ID-XXXXXX")"
	trap 'rm -rf "$WERK"' EXIT
	export XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" XDG_CACHE_HOME="$WERK"
	timeout -k 5 90 "${GODOT:-godot}" --headless --path "$HIER" --script res://kern/dier_vel.gd -- "$ID" "$WERK/vel.png" "$BEELD" "$WORTEL/spel/plekken" >"$WERK/log" 2>&1 || true
	if grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then echo "$ID: het kijkvel is mislukt" >&2; grep -v '^$' "$WERK/log" | head -20 >&2; exit 1; fi
	mv -f "$WERK/vel.png" "$WORTEL/tmp/keur/dier-$ID.png"
	echo "bekijk: $WORTEL/tmp/keur/dier-$ID.png"
	exit 0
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
