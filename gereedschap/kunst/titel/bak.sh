#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt het beeld van de titel en van het slotfeest:   gereedschap/kunst/titel/bak.sh
#   -> spel/schermen/titel/beeld/   dal.png (lucht en dal), heuvel.png (de heuvel vooraan), dingen.png + .json (wat beweegt)
#   -> spel/schermen/einde/beeld/   feest.png + .json (soep, nest en taart op het strand)
# Los van ../bak.sh, want dit is geen plek waar je kunt lopen. TITEL_UIT=<map> schrijft ergens anders heen.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../../.." && pwd)"
mkdir -p "$WORTEL/tmp/kunst"; WERK="$(mktemp -d "$WORTEL/tmp/kunst/titel-XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
mkdir -p "$WERK/uit/titel" "$WERK/uit/einde"
export XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" XDG_CACHE_HOME="$WERK"
timeout -k 5 120 "${GODOT:-godot}" --headless --path "$HIER/.." --script res://titel/bak.gd -- "$WERK/uit" > "$WERK/log" 2>&1 || true
if grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then grep -v '^$' "$WERK/log" | head -40 >&2; echo "titel: FOUT, niets overschreven" >&2; exit 1; fi
grep -E '^(MELDING|KLAAR)' "$WERK/log"
for d in titel einde; do
	DOEL="${TITEL_UIT:-$WORTEL/spel/schermen}/$d/beeld"; mkdir -p "$DOEL"
	for f in "$WERK/uit/$d"/*; do cmp -s "$f" "$DOEL/$(basename "$f")" || { cp "$f" "$DOEL/.nieuw" && mv -f "$DOEL/.nieuw" "$DOEL/$(basename "$f")"; }; done
	ls -s --block-size=1K "$DOEL" | grep -v import | tr '\n' ' '; echo
done
