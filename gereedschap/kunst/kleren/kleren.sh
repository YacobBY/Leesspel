#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# De kleren: bakken naar spel/beeld en ernaar kijken. Wat er is staat in lijst.gd, hoe het eruitziet in stukken.gd. Zie LEESMIJ.md.
#   kleren.sh bak [stuk ...]      bakt alles, of alleen deze stukken (de blote dieren alleen bij alles, of met BLOOT=ja)
#   kleren.sh kijk <uit.png> <kleur> <dier,...> <houding/richting,...> <stuk[+stuk],...> [schaal] [kolommen]     bakt niets, laat alleen zien
# Alles: 10 minuten rekenen op 1 draad, dus met 28 tegelijk een halve minuut. KLEREN_OP=<ssh-naam> draait het op een andere machine met godot, rsync en xargs;
# KLEREN_TEGELIJK is hoeveel er naast elkaar mogen (hier 6, daar 28).
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; KUNST="$(dirname "$HIER")"; WORTEL="$(cd "$KUNST/../.." && pwd)"
[ $# -ge 1 ] || { sed -n '3,8p' "$0"; exit 2; }
WAT="$1"; shift
mkdir -p "$WORTEL/tmp/kunst"; WERK="$(mktemp -d "$WORTEL/tmp/kunst/kleren-XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
OP="${KLEREN_OP:-}"; N="${KLEREN_TEGELIJK:-$([ -n "$OP" ] && echo 28 || echo 6)}"; VER=Documents/leesspel-kleren
G='XDG_DATA_HOME=$W/xdg XDG_CONFIG_HOME=$W/xdg XDG_CACHE_HOME=$W/xdg timeout 600 godot --headless --path $K --script res://kleren/bak.gd --'
# taken: een per regel, op de standaardinvoer
draai() {
	if [ -n "$OP" ]; then ssh -o BatchMode=yes "$OP" "cd $VER && export W=\$PWD/werk K=\$PWD/kunst && nice -n 5 xargs -P $N -d '\n' -I{} sh -c '$G {} >>\$W/log.\$\$ 2>&1 || echo \"FOUT {}\" >>\$W/log.fout'"
	else W="$WERK" K="$KUNST" nice -n 5 xargs -P "$N" -d '\n' -I{} sh -c "$G {} >>\$W/log.\$\$ 2>&1 || echo 'FOUT {}' >>\$W/log.fout"; fi
}
keur() {
	[ -z "$OP" ] || rsync -a "$OP:$VER/werk/" "$WERK/"
	cat "$WERK"/log.* 2>/dev/null | grep -E '^MELDING' | grep -vE 'namen, ' || true
	if grep -qE 'SCRIPT ERROR|^ERROR|Parse Error|^FOUT' "$WERK"/log.* 2>/dev/null; then cat "$WERK"/log.* | grep -E -A3 'SCRIPT ERROR|^ERROR|Parse Error|^FOUT' | sort | uniq -c | sort -rn > "$WERK/fout"; head -30 "$WERK/fout" >&2; echo "kleren: FOUT, er is niets veranderd" >&2; exit 1; fi
}
UIT="$WERK/uit"; mkdir -p "$UIT/kleren"; HEB="$WORTEL/spel/beeld/kleren"        # wat er al gebakken is: de blote dieren en de kast
if [ -n "$OP" ]; then
	UIT="\$W/uit"; ssh -o BatchMode=yes "$OP" "mkdir -p $VER && rm -rf $VER/werk && mkdir -p $VER/werk/uit/kleren"
	rsync -az --delete --exclude /kunst/lijst --exclude /kunst/plekken "$KUNST" "$OP:$VER/"
	[ ! -d "$HEB/bloot" ] || rsync -az --exclude='*.import' "$HEB/bloot" "$HEB"/kast.{png,json} "$OP:$VER/werk/uit/kleren/"
elif [ -d "$HEB/bloot" ]; then cp -r "$HEB/bloot" "$HEB"/kast.{png,json} "$UIT/kleren/"; fi
case "$WAT" in
bak)
	ALLE="$(python3 - "$HIER/lijst.gd" <<'PY'
import re, sys
for r in open(sys.argv[1]):
    m = re.match(r'\t"(\w+)": \{"naam"', r)
    if m: print(m[1], 'hond poes konijn vos muis portret kast' if '"voor"' not in r else ('hond poes konijn vos kast' if '"speler"' in r else 'muis portret kast'))
PY
)"
	if [ $# -eq 0 ] || [ "${BLOOT:-}" = ja ]; then for d in muis hond poes konijn vos portret; do echo "bloot $d $UIT"; done | draai; keur; fi
	echo "$ALLE" | while read -r s dieren; do
		if [ $# -gt 0 ] && [[ " $* " != *" $s "* ]]; then continue; fi
		for d in $dieren; do echo "stuk $s $d $UIT"; done
	done | sort -k3 | draai
	keur
	echo "samen $UIT" | draai; keur;
	mkdir -p "$WORTEL/spel/beeld/kleren"
	find "$WERK/uit" -name '*.verf' -delete; find "$WERK/uit/kleren" -mindepth 2 -name 'kast.*' -delete
	(cd "$WERK/uit" && find . -type f -printf '%P\n') | while read -r f; do
		mkdir -p "$WORTEL/spel/beeld/$(dirname "$f")"
		case "$f" in *.png) [ -f "$WORTEL/spel/beeld/$f.import" ] || printf '[remap]\n\nimporter="image"\ntype="Image"\n' > "$WORTEL/spel/beeld/$f.import" ;; *.import) continue ;; esac      # als gewoon plaatje: het spel verft en stapelt ze zelf
		cmp -s "$WERK/uit/$f" "$WORTEL/spel/beeld/$f" || { cp "$WERK/uit/$f" "$WORTEL/spel/beeld/$f.$$.nieuw" && mv -f "$WORTEL/spel/beeld/$f.$$.nieuw" "$WORTEL/spel/beeld/$f"; }
	done
	echo "kleren: $(find "$WORTEL/spel/beeld/kleren" -name '*.png' | wc -l) vellen, $(cat $(find "$WORTEL/spel/beeld/kleren" -name '*.png') | wc -c) B beeld en $(cat $(find "$WORTEL/spel/beeld/kleren" -name '*.json') | wc -c) B json" ;;
kijk)
	for s in ${5//,/ }; do for d in ${3//,/ }; do echo "kijk $d ${UIT%/uit}/$d-$s.png $2 $4 $s"; done; done | draai
	keur
	python3 "$HIER/kijk.py" "$WERK" "$1" "$3" "$5" "${6:-2}" "${7:-1}" ;;
*) echo "kleren.sh: $WAT?" >&2; exit 2 ;;
esac
