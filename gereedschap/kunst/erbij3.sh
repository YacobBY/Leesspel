#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt wat er in aflevering 3 bij de plekken komt (erbij3/<plek>.gd) naar spel/beeld/{afl3,dal3}*.png en erbij3/erbij3.json. De plekken met
# sneeuw binnen (kas, bakkerij_winter, zolder_helling) zijn eigen plekken, met alles in plekken/<id>. Uitleg staat boven in erbij3/_bouw.gd en erbij/_bouw.gd.
#   erbij3.sh <plek ...|alles>       bakt, maakt de vellen, keurt, en maakt tmp/keur/aflevering3/<plek>.png
#   erbij3.sh vel <plek> [stand]     alleen het kijkvel
#   erbij3.sh pak                    alleen de vellen en erbij3.json opnieuw
# ERBIJ_SNEL=ja: niet elk jaargetijde (snel kijken).
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
KLAD="$WORTEL/tmp/kunst/erbij3"; VEL="$WORTEL/tmp/keur/aflevering3"; mkdir -p "$KLAD/los" "$KLAD/uit" "$VEL"
[ $# -ge 1 ] || { sed -n '3,9p' "$0"; exit 2; }
export HIER WORTEL KLAD VEL
draai() {   # draai <script> <argumenten ...>
	local w s=0; w="$(mktemp -d "$KLAD/werk-XXXXXX")"
	XDG_DATA_HOME="$w" XDG_CONFIG_HOME="$w" XDG_CACHE_HOME="$w" timeout -k 5 "${BAK_TIJD:-200}" "${GODOT:-godot}" --headless --path "$HIER" --script "res://erbij3/$1.gd" -- "${@:2}" >"$w/log" 2>&1 || s=$?
	grep -h '^MELDING' "$w/log" | sort -u || true
	if [ $s -ne 0 ] || grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$w/log" || ! grep -q '^KLAAR' "$w/log"; then echo "FOUT: $*" >&2; grep -vE '^(Godot|KLAAR|MELDING|$)' "$w/log" | head -20 >&2; rm -rf "$w"; return 1; fi
	rm -rf "$w"
}
export -f draai
zet() { cmp -s "$1" "$2" || { mkdir -p "$(dirname "$2")"; cp "$1" "$2.$$.nieuw"; mv "$2.$$.nieuw" "$2"; }; }
export -f zet
alle() { find "$HIER/$1" -maxdepth 1 -name '[!_]*.gd' -printf '%f\n' | sed 's/\.gd$//' | grep -vxE 'bak|vel' | sort; }
pak() {
	exec 9>"$KLAD/slot"; flock 9
	draai bak pak3 "$KLAD/los" "$KLAD/uit"
	for f in dal3.png dal3.json dal3_herfst.png dal3_winter.png dal3_lente.png afl3.png afl3.json afl3_winter.png; do zet "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f"; done
	node "$HIER/erbij3/keur.mjs" json "$KLAD/uit" "$HIER/erbij3/erbij3.json"
	exec 9>&-
}
case "$1" in
	pak) pak; exit ;;
	vel) draai vel "$2" "$KLAD/uit" "$VEL/$2${3:+-$3}.png" ${3:+"$3"}; echo "bekijk: $VEL/$2${3:+-$3}.png"; exit ;;
esac
[ "$1" != alles ] || set -- $(alle erbij3)
printf '%s\n' "$@" | xargs -P 8 -I{} bash -c 'draai bak plek3 {} "$KLAD/los"'
pak
for p in "$@"; do "$0" vel "$p" & done; wait
fout=0; for p in "$@"; do node "$HIER/erbij3/keur.mjs" plek "$p" "$KLAD" "$HIER" || fout=1; done; exit $fout
