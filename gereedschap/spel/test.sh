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
export XDG_DATA_HOME="$WERK/data" XDG_CONFIG_HOME="$WERK/config"        # eigen user://, anders delen runs een opslag
verhaal=0
if [ $# -gt 0 ]; then export LEES_TEST_FILTER="$1"; "$WORTEL/gereedschap/spel/verhaal.sh" --index       # een fout in de tekst houdt een andere proef niet op
else "$WORTEL/gereedschap/spel/verhaal.sh" || verhaal=1; fi
# De import (nieuwe platen, nieuwe class_name) mag maar een keer tegelijk; de proeven zelf wel.
exec 9>"$KLAD/slot"
flock 9
timeout 300 "$GODOT" --headless --import --path "$PROJ" > "$WERK/import.log" 2>&1
flock -s 9
timeout "${LEES_TEST_TIJD:-600}" "$GODOT" --headless --path "$PROJ" --script res://tests/run_tests.gd > "$WERK/test.log" 2>&1; code=$?
cat "$WERK/test.log"
motor=$(grep -E '^(USER )?(SCRIPT )?ERROR:' "$WERK/test.log" | grep -vc 'at exit')      # letters in het thema blijven tot het eind; dat is geen fout
verwacht=$(sed -n 's/^verwachte motorfouten: \([0-9]*\)$/\1/p' "$WERK/test.log" | tail -1)
if [ "$motor" -gt "${verwacht:-0}" ]; then echo "FOUT: $motor motorfouten, ${verwacht:-0} aangekondigd"; code=1; fi
if [ "$code" -eq 0 ] && [ "$verhaal" -ne 0 ]; then echo "PROEVEN GOED, maar VERHAAL FOUT (zie boven)"; exit 1; fi
if [ "$code" -ne 0 ]; then grep -E -A3 '(SCRIPT )?ERROR:|Parse Error' "$WERK/import.log" | head -30; echo "PROEVEN FOUT"; else echo "PROEVEN GOED"; fi
exit "$code"
