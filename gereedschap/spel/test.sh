#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# De proeven, zonder scherm:   gereedschap/spel/test.sh [deel van een bestandsnaam]
# Zonder filter keurt het ook de verhalen (verhaal.sh). Faalt ook op elke ERROR-regel van de motor die niet is aangekondigd. Mag naast andere runs draaien.
set -uo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
if "$WORTEL/gereedschap/spel/ver.sh" kan; then exec "$WORTEL/gereedschap/spel/ver.sh" test.sh "$@"; fi      # deze pc vol? dan op een andere machine
PROJ="${LEES_PROJ:-$WORTEL/spel}"; KLAD="$WORTEL/tmp/spel"; mkdir -p "$KLAD"
GODOT="${GODOT:-godot}"
WERK="$(mktemp -d "$KLAD/test-XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
verhaal=0; FILTER="${1:-}"
if [ -n "$FILTER" ]; then "$WORTEL/gereedschap/spel/verhaal.sh" --index       # een fout in de tekst houdt een andere proef niet op
else "$WORTEL/gereedschap/spel/verhaal.sh" || verhaal=1; fi
# De import (nieuwe platen, nieuwe class_name) mag maar een keer tegelijk; de proeven zelf wel.
exec 9>"$KLAD/slot"
flock 9
for keer in 1 2 3; do XDG_DATA_HOME="$WERK/data" XDG_CONFIG_HOME="$WERK/config" timeout --foreground 300 "$GODOT" --headless --import --path "$PROJ" > "$WERK/import.log" 2>&1 && break; done      # Godot valt hier soms om, en dan rekenen de proeven met oude platen
flock -s 9
# Elk bestand met proeven in een eigen Godot met een eigen user:// (anders delen ze een opslag), een paar naast elkaar.
# Een bestand dat alle verhalen langsgaat (`_verhalen()`) gaat per verhaal: <bestand>:<verhaal>.
een() {
  local w="$WERK/$1" code=0 script=res://tests/run_tests.gd; mkdir -p "$w"
  case "$1" in *:*) script="$HIER/proef_per_verhaal.gd" ;; esac
  LEES_TEST_FILTER="$1" XDG_DATA_HOME="$w/data" XDG_CONFIG_HOME="$w/config" timeout --foreground "${LEES_TEST_TIJD:-900}" "$GODOT" --headless --path "$PROJ" --script "$script" -- "${1%%:*}" "${1#*:}" > "$w.log" 2>&1 || code=$?
  [ $code -ne 124 ] || echo "FOUT  $1: niet klaar in ${LEES_TEST_TIJD:-900} s" >> "$w.log"
  motor=$(grep -E '^(USER )?(SCRIPT )?ERROR:' "$w.log" | grep -vc 'at exit'); verwacht=$(sed -n 's/^verwachte motorfouten: \([0-9]*\)$/\1/p' "$w.log" | tail -1)      # letters in het thema blijven tot het eind; dat is geen fout
  if [ "$motor" -gt "${verwacht:-0}" ]; then echo "FOUT: $1: $motor motorfouten, ${verwacht:-0} aangekondigd" >> "$w.log"; code=1; fi
  [ $code -eq 0 ] || touch "$WERK/mis"; rm -rf "$w"
}
export -f een; export WERK PROJ GODOT HIER="$WORTEL/gereedschap/spel"
VERHALEN=$(cd "$PROJ/verhaal" && ls -d */aflevering.json | cut -d/ -f1)
(cd "$PROJ/tests"; NAMEN=$(ls test_*.gd | grep -F -- "$FILTER"); ELK=$(grep -l '^func _verhalen() -> Array.String' $NAMEN /dev/null)      # wat lang duurt eerst
  for n in $ELK; do printf "$n:%s\n" $VERHALEN; done; grep -L '^func _verhalen() -> Array.String' $NAMEN /dev/null | grep -v /dev/null) | xargs -P "${LEES_TEST_NAAST:-8}" -I{} bash -c 'een {}'
code=0; [ ! -e "$WERK/mis" ] || code=1
for f in "$WERK"/test_*.log; do grep -vE '^(Godot Engine|----|verwachte motorfouten|[0-9]+ goed,|$)' "$f"; done
cat "$WERK"/test_*.log 2>/dev/null | awk '/^[0-9]+ goed, [0-9]+ fout/ {g += $1; f += $3; n++} END {printf "----\n%d goed, %d fout, in %d bestanden\n", g, f, n; exit !n}' || code=1
if [ "$code" -eq 0 ] && [ "$verhaal" -ne 0 ]; then echo "PROEVEN GOED, maar VERHAAL FOUT (zie boven)"; exit 1; fi
if [ "$code" -ne 0 ]; then grep -E -A3 '(SCRIPT )?ERROR:|Parse Error' "$WERK/import.log" | head -30; echo "PROEVEN FOUT"; else echo "PROEVEN GOED"; fi
exit "$code"
