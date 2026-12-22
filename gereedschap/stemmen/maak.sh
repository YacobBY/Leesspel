#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt de stemmen die ontbreken of waarvan de tekst, de uitspraak of het anker veranderde, en zet ze in het spel.
#   maak.sh [aflevering1]           op deze machine (kaart met 12 GB vrij, eerst inrichten.sh)
#   maak.sh --ver [aflevering1]     op STEMMEN_MACHINE (een ssh-naam, zie ../instellingen.sh), hervatbaar; twee naast elkaar
#   maak.sh keur [--ver] [aflevering1]   keurt de bestanden zoals ze in het spel zitten
#   maak.sh lijst [aflevering1]     zegt alleen wat er nog moet
# Meer afleveringen in een keer mag (`maak.sh --ver aflevering2 aflevering5`); `alles` = elke aflevering die er is. Een woord dat in meer afleveringen staat wordt een keer gemaakt.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"; cd "$HIER"; . ../instellingen.sh; export PYTHONDONTWRITEBYTECODE=1 TQDM_DISABLE=1 PYTHONWARNINGS=ignore
WERK="${STEMMEN_WERK:-$WORTEL/tmp/stemmen/werk}"; mkdir -p "$WERK/uit"
VER=; WAT=maak; A=()
for a in "$@"; do case "$a" in --ver) VER=1 ;; keur|lijst) WAT=$a ;; alles) for d in "$WORTEL"/spel/verhaal/aflevering*/; do A+=("$(basename "$d")"); done ;; *) A+=("$a") ;; esac; done; [ ${#A[@]} -gt 0 ] || A=(aflevering1)
SLOT="${STEMMEN_SLOT:-}"; [ -e "$SLOT" ] || SLOT="$WERK/slot"
hier() { flock "$SLOT" "$WERK/venv/bin/python" "$@"; }
M="${STEMMEN_MACHINE:-}"; D="${STEMMEN_VER:-$HOME/leesspel-stemmen}"; [ -z "$VER" ] || [ -n "$M" ] || { echo "--ver: zet STEMMEN_MACHINE, zie gereedschap/instellingen.sh" >&2; exit 2; }
wacht() { for e in "$@"; do while true; do s="$(ssh -o ConnectTimeout=20 "$M" "systemctl --user is-active $e" 2>/dev/null || true)"; case "$s" in active|activating) sleep 15 ;; inactive|failed) break ;; *) sleep 60 ;; esac; done; done; }

rm -f "$WERK/te_doen.json"; for AFL in "${A[@]}"; do python3 regels.py "$AFL" $([ $WAT = lijst ] && echo --lijst) $([ "$AFL" = "${A[0]}" ] || echo --erbij); done
case $WAT in
  maak)
    if [ "$(python3 -c "import json;print(len(json.load(open('$WERK/te_doen.json'))))")" != 0 ]; then
      if [ -n "$VER" ]; then
        ./ver.sh breng "$WERK/te_doen.json"; ssh "$M" "rm -f $D/log/leesspel-stemmen.log $D/log/leesspel-stemmen-b.log"
        ./ver.sh start leesspel-stemmen maak.py --deel 0/2; ./ver.sh start leesspel-stemmen-b maak.py --deel 1/2
        wacht leesspel-stemmen leesspel-stemmen-b; ssh "$M" "grep -hE '^  |^deel|KLAAR|Error' $D/log/leesspel-stemmen.log $D/log/leesspel-stemmen-b.log" || true
        ./ver.sh haal uit/ "$WERK/uit/"
      else hier maak.py; fi
    fi
    FOUT=0; for AFL in "${A[@]}"; do python3 pak.py "$AFL" || FOUT=1; done; exit $FOUT ;;
  keur) for AFL in "${A[@]}"; do echo "== $AFL"; python3 regels.py "$AFL"
    S="$WORTEL/spel/verhaal/$AFL/stemmen"
    if [ -n "$VER" ]; then
      ssh "$M" "mkdir -p $D/werk/spel; rm -f $D/log/leesspel-stemmen.log"; rsync -a --delete --include='*/' --include='*.ogg' --exclude='*' "$S/" "$M:$D/werk/spel/"; ./ver.sh breng "$WERK/regels.json"
      ./ver.sh start leesspel-stemmen keur.py ../werk/spel ../werk/regels.json ../werk/keuring.json; wacht leesspel-stemmen
      ssh "$M" "grep -vE 'Warning|^ *warn|onnx' $D/log/leesspel-stemmen.log"; ./ver.sh haal keuring.json "$WERK/"
    else hier keur.py "$S" "$WERK/regels.json" "$WERK/keuring.json"; fi; done ;;
esac
