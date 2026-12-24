#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle controles voor een uitgave, naast elkaar (hoogstens UITGAVE_TEGELIJK, gewoonlijk de helft van de kernen), met een regel per controle; binnen tien minuten klaar.
#   gereedschap/spel/export.sh tmp/x/web && gereedschap/spel/uitgave.sh tmp/x/web [controle ...]        laatste regel: UITGAVE GOED of UITGAVE FOUT
# Controles (zonder namen: allemaal): proeven, speler (elk verhaal dat af is: een run met voorlezen, een waarin de microfoon eerst niet mag: dan wacht het, en een met herladen, app weg en terug: dan gaat het verder en blijft het scherm niet leeg, en een op een tablet op zijn kant die onderweg vier keer rechtop en weer terug gaat), overstap (van wat nu online staat naar deze, elk verhaal dat daar staat), bewaren, geluid,
# versie, bezoek. Het echte werk doen de scripts zelf; hun uitvoer staat in tmp/spel/uitgave/<controle>.log. Wat niet lukt wordt aan het eind een keer alleen overgedaan: op een
# drukke machine is een proef op tijd soms te laat. Dat staat er dan bij. Daarna: zet-online.sh.
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
[ -s "${1:-}/index.pck" ] || { sed -n '3,8p' "$0"; exit 2; }
MAP="$(cd "$1" && pwd)"; shift; cd "$WORTEL"; WERK=tmp/spel/uitgave; rm -rf "$WERK"; mkdir -p "$WERK"; T0=$SECONDS; GRENS=${UITGAVE_TIJD:-590}
trap 'kill $(cat "$WERK"/*.pid 2>/dev/null) 2>/dev/null; rm -rf "$WERK/gh"' EXIT; trap 'exit 130' INT TERM
declare -A DOE
af() { node -p "JSON.parse(require('./gereedschap/spel/besturing.js').uitPakket('$1').get('verhaal/index.json')()).afleveringen.filter((a) => a.af).map((a) => a.id).join(' ')"; }
for v in $(af "$MAP"); do
  DOE[speler-$v]="node $HIER/speler.js --map $MAP --verhaal $v --runs loting2 --weinig --stil --uit $WERK/speler-$v"
  DOE[speler-$v-geenmic]="node $HIER/speler.js --map $MAP --verhaal $v --runs geenmic --weinig --stil --uit $WERK/speler-$v-geenmic"
  DOE[speler-$v-storen]="node $HIER/speler.js --map $MAP --verhaal $v --runs storen --weinig --stil --uit $WERK/speler-$v-storen"
  DOE[speler-$v-liggend]="node $HIER/speler.js --map $MAP --verhaal $v --runs draaien --weinig --stil --uit $WERK/speler-$v-liggend"      # liggend, met vier keer draaien
done
DOE[proeven]="env VER_TIJD=$GRENS LEES_TEST_TIJD=$GRENS $HIER/test.sh"
case " $* " in *" overstap"*|"  ")                                       # van elk verhaal dat nu online staat: halverwege in die uitgave, en uitgespeeld in deze
  git clone -q --depth 1 -b gh-pages "$(git remote get-url origin)" "$WERK/gh" || { echo "UITGAVE FOUT: wat nu online staat is niet op te halen" >&2; exit 1; }
  for v in $(af "$WERK/gh/spel"); do DOE[overstap-$v]="node $HIER/overstap.js --oud $WERK/gh/spel --map $MAP --verhaal $v --zinnen $([ "$v" = aflevering1 ] && echo 6 || echo 14)"; done;;
esac
DOE[bewaren]="node $HIER/bewaarproef.js --map $MAP"
DOE[geluid]="node $HIER/geluidproef.js --map $MAP"
DOE[versie]="node $HIER/versie.js --map $MAP"
DOE[bezoek]="node $HIER/bezoek.js --map $MAP --mbit 10 --cpu 4"
DOE[laden-balk]="node $HIER/laadproef.js --map $MAP --alleen eerste,niemand,terug,update"      # de laadbalk loopt door, ook bij een nieuwe versie
DOE[laden-letters]="node $HIER/laadproef.js --map $MAP --alleen oren,ophalen"      # en intussen vang je letters
# Draait een controle tot hoogstens de grens, en zegt hoe het ging.
een() {
  local n=$1 bij=${2:-} van=$SECONDS log="$WERK/$1.log" code=0
  timeout $((GRENS - SECONDS + T0)) ${DOE[$n]} > "$log" 2>&1 & echo $! > "$WERK/$n.pid"
  wait $! || code=$?; rm -f "$WERK/$n.pid"
  echo $code > "$WERK/$n.code"
  printf '%s %-28s %4d s  %s%s\n' "$([ $code = 0 ] && echo 'goed ' || echo 'FOUT ')" "$n" $((SECONDS - van)) "$([ $code != 124 ] || echo 'de tijd was om: ')$(grep -v '^(gedraaid op\|^$' "$log" | tail -1 | cut -c1-200)" "$bij"
}
fout() { for n in "${NAMEN[@]}"; do [ "$(cat "$WERK/$n.code" 2>/dev/null)" = 0 ] || echo "$n"; done; }
NAMEN=(); for n in $(printf '%s\n' "${!DOE[@]}" | sort); do [ $# = 0 ] && NAMEN+=("$n"); for w in "$@"; do case "$n" in "$w"|"$w"-*) NAMEN+=("$n");; esac; done; done
[ ${#NAMEN[@]} -gt 0 ] || { echo "welke controle is dat? $*" >&2; exit 2; }
TEGELIJK=${UITGAVE_TEGELIJK:-$(($(nproc) / 2))}; [ "$TEGELIJK" -ge 4 ] || TEGELIJK=4      # met zes verhalen zijn het er ruim twintig: allemaal tegelijk verdringen ze elkaar
for n in "${NAMEN[@]}"; do while [ "$(jobs -rp | wc -l)" -ge "$TEGELIJK" ]; do wait -n; done; een "$n" & done; wait
for n in $(fout); do [ $((SECONDS - T0)) -gt $((GRENS - 60)) ] || { cp "$WERK/$n.log" "$WERK/$n-eerst.log"; een "$n" '   (tweede keer, alleen)'; }; done
MIS=$(fout)
echo "in $((SECONDS - T0)) s"; [ -z "$MIS" ] && echo "UITGAVE GOED" || { echo "UITGAVE FOUT:" $MIS "(zie $WERK)"; exit 1; }
