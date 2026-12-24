#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt wat er in aflevering 6 op een plek bij komt (erbij6/<plek>.gd: de tunnel, het hol, jouw wagon, de vracht op de viersprong en bij de beek, en wat er op de markt blijft) naar twee atlassen in spel/beeld: afl6 (alleen nu, zomer) en dal6 (blijft, vier jaargetijden).
#   erbij6.sh <plek ...|alles>   bakt die plekken, maakt de atlassen, keurt, en maakt tmp/keur/aflevering6/<plek>.png
#   erbij6.sh vel <plek> [stand] alleen het kijkvel
#   erbij6.sh pak                alleen de atlassen en erbij6/erbij.json opnieuw
# ERBIJ_SNEL=ja: alleen de zomer (dal6 krijgt dan geen andere jaargetijden).  Uitleg staat boven in erbij6/_bouw.gd en in erbij/_bouw.gd.
# Bouwt voort op erbij/ (aflevering 2); de kijkvellen en de keuring nemen mee wat uit aflevering 2 tot 5 blijft staan.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
[ $# -ge 1 ] || { sed -n '3,8p' "$0"; exit 2; }
SPEL="$WORTEL/spel"; KLAD="$WORTEL/tmp/kunst/erbij6"; VEL="$WORTEL/tmp/keur/aflevering6"; mkdir -p "$KLAD/los" "$KLAD/uit" "$VEL" "$WORTEL/spel/beeld"
export HIER WORTEL SPEL KLAD VEL
draai() {   # draai <script> <argumenten ...>
	local w s=0; w="$(mktemp -d "$KLAD/werk-XXXXXX")"
	XDG_DATA_HOME="$w" XDG_CONFIG_HOME="$w" XDG_CACHE_HOME="$w" timeout -k 5 "${BAK_TIJD:-170}" "${GODOT:-godot}" --headless --path "$HIER" --script "res://erbij6/$1.gd" -- "${@:2}" >"$w/log" 2>&1 || s=$?
	grep -h '^MELDING' "$w/log" | sort -u || true
	if [ $s -ne 0 ] || grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$w/log" || ! grep -q '^KLAAR' "$w/log"; then echo "FOUT: $*" >&2; grep -vE '^(Godot|KLAAR|MELDING|$)' "$w/log" | head -20 >&2; rm -rf "$w"; return 1; fi
	rm -rf "$w"
}
export -f draai
PLEKKEN="tunnel hol wagon markt viersprong beek"      # markt: alleen wat na het verhaal blijft; viersprong en beek: de vracht van wie daar staat; de rest van het verhaal speelt op eigen platen
alle() { for p in $PLEKKEN; do [ ! -f "$HIER/plekken/$p/plek.gd" ] || echo "$p"; done; }
pak() {
	exec 9>"$KLAD/slot"; flock 9
	draai bak pak "$KLAD/los" "$KLAD/uit"
	for f in dal6.png dal6.json dal6_herfst.png dal6_winter.png dal6_lente.png afl6.png afl6.json; do
		cmp -s "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f" || { cp "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f.nieuw"; mv "$WORTEL/spel/beeld/$f.nieuw" "$WORTEL/spel/beeld/$f"; }
	done
	node "$HIER/erbij6/keur.mjs" json "$KLAD/uit" "$SPEL" "$HIER/erbij6/erbij.json"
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
fout=0; for p in "$@"; do node "$HIER/erbij6/keur.mjs" plek "$p" "$KLAD/uit" "$SPEL" "$KLAD" "$HIER" "$VEL" || fout=1; done; exit $fout
