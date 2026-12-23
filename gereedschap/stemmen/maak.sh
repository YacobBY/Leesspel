#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt de stemmen die ontbreken of waarvan de tekst, de uitspraak of het anker veranderde, en zet ze in het spel.
#   maak.sh [aflevering1]           op deze machine (kaart met 12 GB vrij, eerst inrichten.sh)
#   maak.sh --ver [aflevering1]     op STEMMEN_MACHINE (een ssh-naam, zie ../instellingen.sh); twee naast elkaar
#   maak.sh keur [--ver] [--proef 60] [aflevering1]   keurt de bestanden zoals ze in het spel zitten; --proef: zoveel zinnen per aflevering, op goed geluk gekozen
#   maak.sh lijst [aflevering1]     zegt alleen wat er nog moet
# Meer afleveringen in een keer mag (`maak.sh --ver aflevering2 aflevering5`); `alles` = elke aflevering die er is. Wat in meer afleveringen staat wordt een keer gemaakt.
# Het gaat in stukken van STEMMEN_STUK regels (40; met --ver twee keer zoveel), ongeveer tien minuten. Na elk stuk staat wat klaar is in het spel en is de kaart even vrij; STEMMEN_TUSSEN is een
# commando dat voor elk stuk draait en mag wachten. Gestopt? Hetzelfde commando gaat verder.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"; cd "$HIER"; . ../instellingen.sh; export PYTHONDONTWRITEBYTECODE=1 TQDM_DISABLE=1 PYTHONWARNINGS=ignore
WERK="${STEMMEN_WERK:-$WORTEL/tmp/stemmen/werk}"; mkdir -p "$WERK/uit"
VER=; WAT=maak; A=(); PROEF=(); STUK="${STEMMEN_STUK:-40}"
while [ $# -gt 0 ]; do a="$1"; shift; case "$a" in --ver) VER=1 ;; --proef) PROEF=(--proef "$1"); shift ;; keur|lijst) WAT=$a ;; alles) for d in "$WORTEL"/spel/verhaal/aflevering*/; do A+=("$(basename "$d")"); done ;; *) A+=("$a") ;; esac; done; [ ${#A[@]} -gt 0 ] || A=(aflevering1)
SLOT="${STEMMEN_SLOT:-}"; [ -e "$SLOT" ] || SLOT="$WERK/slot"
hier() { flock "$SLOT" "$WERK/venv/bin/python" "$@"; }
M="${STEMMEN_MACHINE:-}"; D="${STEMMEN_VER:-$HOME/leesspel-stemmen}"; [ -z "$VER" ] || [ -n "$M" ] || { echo "--ver: zet STEMMEN_MACHINE, zie gereedschap/instellingen.sh" >&2; exit 2; }
wacht() { for e in "$@"; do while true; do s="$(ssh -o ConnectTimeout=20 "$M" "systemctl --user is-active $e" 2>/dev/null || true)"; case "$s" in active|activating) sleep 15 ;; inactive|failed) break ;; *) sleep 60 ;; esac; done; done; }

lijst() { rm -f "$WERK/te_doen.json"; for AFL in "${A[@]}"; do python3 regels.py "$AFL" --erbij "$@"; done; }
over() { python3 -c "import json;print(len(json.load(open('$WERK/te_doen.json'))))"; }
stuk() {
  if [ -z "$VER" ]; then hier maak.py --stuk "$STUK"; return; fi
  ./ver.sh breng "$WERK/te_doen.json"; rsync -a --include='*.ogg' --exclude='*' "$WORTEL/spel/verhaal/aflevering1/stemmen/woord/" "$M:$D/werk/rijm/"      # rijmwoorden voor de letternamen
  ssh "$M" "rm -f $D/log/leesspel-stemmen.log $D/log/leesspel-stemmen-b.log"
  ./ver.sh start leesspel-stemmen maak.py --deel 0/2 --stuk "$STUK"; ./ver.sh start leesspel-stemmen-b maak.py --deel 1/2 --stuk "$STUK"
  wacht leesspel-stemmen leesspel-stemmen-b; ssh "$M" "grep -hE '^  |^deel|zinnen in|Error' $D/log/leesspel-stemmen.log $D/log/leesspel-stemmen-b.log" || true
  ./ver.sh haal uit/ "$WERK/uit/"
}
case $WAT in
  lijst) lijst --lijst ;;
  maak) lijst; N="$(over)"
    while [ "$N" != 0 ]; do
      echo "== nog $N, $(date +%H:%M)"; ${STEMMEN_TUSSEN:-true}; stuk
      for AFL in "${A[@]}"; do python3 pak.py "$AFL" || true; done; lijst; V=$N; N="$(over)"; [ "$N" -lt "$V" ] || { echo "er kwam niets bij: kijk in het log" >&2; exit 1; }; sleep 5
    done
    for AFL in "${A[@]}"; do python3 pak.py "$AFL"; done ;;
  keur) for AFL in "${A[@]}"; do echo "== $AFL"; python3 regels.py "$AFL"
    S="$WORTEL/spel/verhaal/$AFL/stemmen"
    if [ -n "$VER" ]; then
      ssh "$M" "mkdir -p $D/werk/spel; rm -f $D/log/leesspel-stemmen.log"; rsync -a --delete --include='*/' --include='*.ogg' --exclude='*' "$S/" "$M:$D/werk/spel/"; ./ver.sh breng "$WERK/regels.json"
      ./ver.sh start leesspel-stemmen keur.py ../werk/spel ../werk/regels.json ../werk/keuring.json "${PROEF[@]}"; wacht leesspel-stemmen
      ssh "$M" "grep -vE 'Warning|^ *warn|onnx' $D/log/leesspel-stemmen.log"; ./ver.sh haal keuring.json "$WERK/"
    else hier keur.py "$S" "$WERK/regels.json" "$WERK/keuring.json" "${PROEF[@]}"; fi; done ;;
esac
