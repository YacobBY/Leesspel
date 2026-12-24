#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt wat er in een aflevering bij bestaande plekken bij komt (erbij/<plek>.gd) naar twee atlassen in spel/beeld: dal (blijft) en afl2.
#   erbij.sh <plek ...|alles>    bakt die plekken, maakt de atlassen, keurt, en maakt tmp/keur/aflevering2/<plek>.png
#   erbij.sh vel <plek> [stand]  alleen het kijkvel
#   erbij.sh masker <plek ...|alles>   waar blad zit, voor de kleur van de herfst: spel/jaargetijden/blad/<plek>/{achter,voor,dingen}.png
#   erbij.sh pak                 alleen de atlassen en erbij.json opnieuw
# ERBIJ_SNEL=ja: alleen de herfst en geen blad-masker, om snel te kijken (15 s).  Uitleg staat boven in erbij/_bouw.gd.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
KLAD="$WORTEL/tmp/kunst/erbij"; VEL="$WORTEL/tmp/keur/aflevering2"; mkdir -p "$KLAD/los" "$KLAD/uit" "$VEL"
[ $# -ge 1 ] || { sed -n '3,8p' "$0"; exit 2; }
draai() {   # draai <script> <argumenten ...>
	local w s=0; w="$(mktemp -d "$KLAD/werk-XXXXXX")"
	XDG_DATA_HOME="$w" XDG_CONFIG_HOME="$w" XDG_CACHE_HOME="$w" timeout -k 5 "${BAK_TIJD:-170}" "${GODOT:-godot}" --headless --path "$HIER" --script "res://erbij/$1.gd" -- "${@:2}" >"$w/log" 2>&1 || s=$?
	grep -h '^MELDING' "$w/log" | sort -u || true
	if [ $s -ne 0 ] || grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$w/log" || ! grep -q '^KLAAR' "$w/log"; then echo "FOUT: $*" >&2; grep -vE '^(Godot|KLAAR|MELDING|$)' "$w/log" | head -20 >&2; rm -rf "$w"; return 1; fi
	rm -rf "$w"
}
alle() { find "$HIER/erbij" -name '[!_]*.gd' -printf '%f\n' | sed 's/\.gd$//' | grep -vxE 'bak|vel|kleur' | sort; }
pak() {
	exec 9>"$KLAD/slot"; flock 9
	draai bak pak "$KLAD/los" "$KLAD/uit"
	for f in dal.png dal.json dal_herfst.png dal_winter.png dal_lente.png afl2.png afl2.json; do
		cmp -s "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f" || { cp "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f.nieuw"; mv "$WORTEL/spel/beeld/$f.nieuw" "$WORTEL/spel/beeld/$f"; }
	done
	mkdir -p "$WORTEL/spel/jaargetijden/blad"; cp "$KLAD/uit/blad/"* "$WORTEL/spel/jaargetijden/blad/"
	node "$HIER/erbij/keur.mjs" json "$KLAD/uit" "$WORTEL/spel" "$HIER/erbij/erbij.json"
	exec 9>&-
}
case "$1" in
	pak) pak; exit ;;
	vel) draai vel "$2" "$KLAD/uit" "$VEL/$2${3:+-$3}.png" ${3:+"$3"}; echo "bekijk: $VEL/$2${3:+-$3}.png"; exit ;;
	masker) shift; [ "$1" != alles ] || set -- $(ls "$HIER/plekken")
		export -f draai; export HIER KLAD WORTEL
		printf '%s\n' "$@" | xargs -P 8 -I{} bash -c 'mkdir -p "$WORTEL/spel/jaargetijden/blad/{}" && rm -f "$WORTEL/spel/jaargetijden/blad/{}/"* && draai bak masker {} "$WORTEL/spel/jaargetijden/blad/{}"'; exit ;;
esac
[ "$1" != alles ] || set -- $(alle)
export -f draai; export HIER KLAD WORTEL
printf '%s\n' "$@" | xargs -P 8 -I{} bash -c 'draai bak plek {} "$KLAD/los"'
pak
for p in "$@"; do "$0" vel "$p" & done; wait
fout=0; for p in "$@"; do node "$HIER/erbij/keur.mjs" plek "$p" "$KLAD/uit" "$WORTEL/spel" "$KLAD" "$HIER" || fout=1; done; exit $fout
