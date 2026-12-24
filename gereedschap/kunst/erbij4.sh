#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt wat er in en na aflevering 4 bij bestaande plekken bij komt (sterrenwacht en wagon; op de markt, de haven en het kasteel alleen wat blijft: de lange nacht speelt op eigen plekken) (erbij4/<plek>.gd) naar twee atlassen in spel/beeld: afl4 (alleen nu, winter) en dal4 (blijft, vier jaargetijden).
#   erbij4.sh <plek ...|alles>   bakt die plekken, maakt de atlassen, keurt, en maakt tmp/keur/aflevering4/<plek>.png
#   erbij4.sh vel <plek> [stand] alleen het kijkvel
#   erbij4.sh pak                alleen de atlassen en erbij4/erbij.json opnieuw
# ERBIJ_SNEL=ja: alleen de winter (dal4 krijgt dan geen andere jaargetijden).  Uitleg staat boven in erbij4/_bouw.gd en in erbij/_bouw.gd.
# Bouwt voort op erbij/ (aflevering 2); de kijkvellen en de keuring nemen mee wat uit aflevering 2 tot 3 blijft staan.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
[ $# -ge 1 ] || { sed -n '3,8p' "$0"; exit 2; }
SPEL="$WORTEL/spel"; KLAD="$WORTEL/tmp/kunst/erbij4"; VEL="$WORTEL/tmp/keur/aflevering4"; mkdir -p "$KLAD/los" "$KLAD/uit" "$VEL" "$WORTEL/spel/beeld"
export HIER WORTEL SPEL KLAD VEL
draai() {   # draai <script> <argumenten ...>
	local w s=0; w="$(mktemp -d "$KLAD/werk-XXXXXX")"
	XDG_DATA_HOME="$w" XDG_CONFIG_HOME="$w" XDG_CACHE_HOME="$w" timeout -k 5 "${BAK_TIJD:-170}" "${GODOT:-godot}" --headless --path "$HIER" --script "res://erbij4/$1.gd" -- "${@:2}" >"$w/log" 2>&1 || s=$?
	grep -h '^MELDING' "$w/log" | sort -u || true
	if [ $s -ne 0 ] || grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$w/log" || ! grep -q '^KLAAR' "$w/log"; then echo "FOUT: $*" >&2; grep -vE '^(Godot|KLAAR|MELDING|$)' "$w/log" | head -20 >&2; rm -rf "$w"; return 1; fi
	rm -rf "$w"
}
export -f draai
alle() { find "$HIER/erbij4" -name '[!_]*.gd' -printf '%f\n' | sed 's/\.gd$//' | grep -vxE 'bak|vel' | sort; }
pak() {
	exec 9>"$KLAD/slot"; flock 9
	draai bak pak "$KLAD/los" "$KLAD/uit"
	for f in dal4.png dal4.json dal4_herfst.png dal4_winter.png dal4_lente.png afl4.png afl4.json; do
		cmp -s "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f" || { cp "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f.nieuw"; mv "$WORTEL/spel/beeld/$f.nieuw" "$WORTEL/spel/beeld/$f"; }
	done
	node "$HIER/erbij4/keur.mjs" json "$KLAD/uit" "$SPEL" "$HIER/erbij4/erbij.json"
	exec 9>&-
}
case "$1" in
	pak) pak; exit ;;
	vel) draai vel "$2" "$KLAD/uit" "$VEL/$2${3:+-$3}.png" ${3:+"$3"}; echo "bekijk: $VEL/$2${3:+-$3}.png"; exit ;;
esac
[ "$1" != alles ] || set -- $(alle)
printf '%s\n' "$@" | xargs -P 8 -I{} bash -c 'draai bak plek {} "$KLAD/los"'
pak
for p in "$@"; do draai vel "$p" "$KLAD/uit" "$VEL/$p.png" & done; wait
printf '%s\n' "$@" | xargs -P 6 -I{} bash -c 'uit="$(node "$HIER/erbij4/keur.mjs" plek {} "$KLAD/uit" "$SPEL" "$KLAD" "$HIER" "$VEL")"; s=$?; echo "$uit"; exit $s' 
