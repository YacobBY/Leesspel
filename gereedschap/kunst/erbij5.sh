#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt wat er in aflevering 5 bij bestaande plekken komt (het moeras en jouw wagon; op de markt en de moestuin alleen wat blijft: het verhaal speelt verder op eigen plekken) (erbij5/<plek>.gd) naar spel/beeld/{afl5,dal5*}.png + .json en erbij5/erbij5.json. Uitleg staat boven in erbij5/_bouw.gd.
#   erbij5.sh <plek ...|alles>       bakt, maakt de vellen, keurt, en maakt tmp/keur/aflevering5/<plek>.png
#   erbij5.sh vel <plek> [stand]     alleen het kijkvel
#   erbij5.sh pak                    alleen de vellen en erbij5.json opnieuw
#   erbij5.sh bloesem <plek ...|alles>   waar bloesem zit, voor jouw kleur in de lente: spel/jaargetijden/blad_lente/<plek>/{achter,voor,dingen}.png
# ERBIJ_SNEL=ja: alleen de lente (snel kijken).
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
KUNST="$HIER"
KLAD="$WORTEL/tmp/kunst/erbij5"; VEL="$WORTEL/tmp/keur/aflevering5"; mkdir -p "$KLAD/los" "$KLAD/uit" "$VEL"
[ $# -ge 1 ] || { sed -n '3,8p' "$0"; exit 2; }
export HIER WORTEL KUNST KLAD VEL
draai() {   # draai <script> <argumenten ...>
	local w s=0; w="$(mktemp -d "$KLAD/werk-XXXXXX")"
	XDG_DATA_HOME="$w" XDG_CONFIG_HOME="$w" XDG_CACHE_HOME="$w" timeout -k 5 "${BAK_TIJD:-200}" "${GODOT:-godot}" --headless --path "$KUNST" --script "res://erbij5/$1.gd" -- "${@:2}" >"$w/log" 2>&1 || s=$?
	grep -h '^MELDING' "$w/log" | sort -u || true
	if [ $s -ne 0 ] || grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$w/log" || ! grep -q '^KLAAR' "$w/log"; then echo "FOUT: $*" >&2; grep -vE '^(Godot|KLAAR|MELDING|$)' "$w/log" | head -20 >&2; rm -rf "$w"; return 1; fi
	rm -rf "$w"
}
zet() { cmp -s "$1" "$2" || { mkdir -p "$(dirname "$2")"; cp "$1" "$2.$$.nieuw"; mv "$2.$$.nieuw" "$2"; }; }
export -f draai zet
PLEKKEN="markt moestuin moeras wagon"          # markt en moestuin: alleen wat na het verhaal blijft; het verhaal zelf speelt op eigen platen
alle() { printf "%s\n" $PLEKKEN; }
pak() {
	exec 9>"$KLAD/slot"; flock 9
	draai bak pak5 "$KLAD/los" "$KLAD/uit"
	# De envelop op het hoofd van Oma Dons (dracht brief_kop) is het beeldje van de brief die valt.
	python3 -c 'import json, sys; p = sys.argv[1]; d = json.load(open(p)); d["platen"]["dracht/brief_kop"] = {**d["platen"]["brief_valt#0"], "dx": -13, "dy": -17}; open(p, "w").write("{\n \"platen\":{\n" + ",\n".join("  %s:%s" % (json.dumps(k), json.dumps(v, separators=(",", ":"))) for k, v in sorted(d["platen"].items())) + "\n }\n}\n")' "$KLAD/uit/afl5.json"
	for f in dal5.png dal5.json dal5_herfst.png dal5_winter.png dal5_lente.png afl5.png afl5.json; do zet "$KLAD/uit/$f" "$WORTEL/spel/beeld/$f"; done
	node "$HIER/erbij5/keur.mjs" json "$KLAD/uit" "$HIER/erbij5/erbij5.json"
	exec 9>&-
}
bloesem() {     # twee keer bakken: gewoon, en in een kopie met andere bloesemkleuren; het verschil is het masker
	local p="$1" u="$KLAD/bloesem/$1" d f; rm -rf "$u"; mkdir -p "$u/a" "$u/b" "$u/uit"
	draai bak jaar5 "$p" "$u/a" && KUNST="$KLAD/bloesem/_kunst" draai bak jaar5 "$p" "$u/b" && draai bak verschil5 "$u/a" "$u/b" "$u/uit" achter voor dingen || return 1
	d="$WORTEL/spel/jaargetijden/blad_lente/$p"
	for f in achter voor dingen; do if [ -f "$u/uit/$f.png" ]; then zet "$u/uit/$f.png" "$d/$f.png"; else rm -f "$d/$f.png"; fi; done
	echo "$p: $(ls "$d" 2>/dev/null | tr '\n' ' ')"
}
export -f bloesem
case "$1" in
	pak) pak; exit ;;
	vel) draai vel "$2" "$KLAD/uit" "$VEL/$2${3:+-$3}.png" ${3:+"$3"}; echo "bekijk: $VEL/$2${3:+-$3}.png"; exit ;;
	bloesem) shift; [ "$1" != alles ] || set -- $(ls "$KUNST/plekken")
		rm -rf "$KLAD/bloesem"; mkdir -p "$KLAD/bloesem/_kunst"; cp -rL "$KUNST/." "$KLAD/bloesem/_kunst/"
		node "$HIER/erbij5/keur.mjs" bloesem "$KLAD/bloesem/_kunst"
		printf '%s\n' "$@" | xargs -P 8 -I{} bash -c 'bloesem {}'; rm -rf "$KLAD/bloesem"; exit ;;
esac
[ "$1" != alles ] || set -- $(alle)
printf '%s\n' "$@" | xargs -P 8 -I{} bash -c 'draai bak plek5 {} "$KLAD/los"'
pak
for p in "$@"; do "$0" vel "$p" & done; wait
fout=0; for p in "$@"; do node "$HIER/erbij5/keur.mjs" plek "$p" "$KLAD" "$KUNST" || fout=1; done; exit $fout
