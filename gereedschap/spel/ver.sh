#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Draait de proeven of een export op een andere machine als deze pc druk is, zoals gereedschap/kunst/ver.sh dat voor het bakken doet. Gaat vanzelf: test.sh en export.sh roepen dit aan.
#   ver.sh kan                     uitgang 0 als deze pc drukker is dan SPEL_DRUK (8) en een andere machine per kern rustiger is
#   ver.sh test.sh [filter]        zet de werkmap over, draait daar, geeft uitvoer en uitgang door
#   ver.sh export.sh [debug|alles] [map] ... en zet de export hier neer
#   ver.sh doe <opdracht ...>      een eigen opdracht in de overgezette map; de map tmp/terug daar komt hier terug in tmp/terug
# De machines staan in tmp/ver-machines (niet in git): <ssh-naam> <map> <pad naar godot en node>; de rustigste wint, voor doe altijd de eerste. Lukt het niet, dan draait alles gewoon hier. SPEL_HIER=ja zet uitwijken uit.
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"; . "$WORTEL/gereedschap/instellingen.sh"; LIJST="$WORTEL/tmp/ver-machines"; UIT="$WORTEL/tmp/ver-spel-uit"
# De rustigste machine uit de lijst, gerekend per kern; niets als deze pc zelf het rustigst is of er geen antwoordt.
kies() {
  { sort -u "$LIJST" | grep -v '^#' | while read -r N M B; do
      ( D="$(ssh -o BatchMode=yes -o ConnectTimeout=4 -o ControlMaster=auto -o ControlPath="$HOME/.ssh/lees-%C" -o ControlPersist=120 "$N" 'echo $(cut -d" " -f1 /proc/loadavg) $(nproc)' 2>/dev/null < /dev/null)"
        [ -z "$D" ] || awk -v r="$N $M $B" '{print $1 / $2, r}' <<< "$D" ) &
    done; wait; } | sort -g | head -1 | awk -v h="$(awk -v n="$(nproc)" '{print $1 / n}' /proc/loadavg)" '$1 < h {sub(/^[^ ]+ /, ""); print}'
}
if [ "${1:-}" = kan ]; then
  [ -z "${SPEL_HIER:-}${LEES_PROJ:-}${LEES_SJABLOON:-}" ] && [ -s "$LIJST" ] || exit 1
  [ ! -f "$UIT" ] || [ -n "$(find "$UIT" -mmin +5 2>/dev/null)" ] || exit 1               # net weggevallen: 5 minuten niet proberen
  read -r DRUK _ < /proc/loadavg; awk -v h="$DRUK" -v d="${SPEL_DRUK:-8}" 'BEGIN {exit !(h > d)}' || exit 1
  K="$(kies)"; [ -n "$K" ] || exit 1
  echo "$K" > "$WORTEL/tmp/ver-keus-$PPID"; exit 0                                              # test.sh en export.sh gaan met hetzelfde nummer (exec) verder in ver.sh
fi
[ "${1:-}" ] || { sed -n '3,9p' "$0"; exit 2; }
WAT="$1"; shift
KEUS="$WORTEL/tmp/ver-keus-$$"; [ "$WAT" != doe ] && [ -s "$KEUS" ] || KEUS="$LIJST"         # doe wil soms een browser: die staat op de eerste machine
read -r NAAM MAP BIN < "$KEUS"; MAP="$MAP-spel"; rm -f "$WORTEL/tmp/ver-keus-$$"
SSH="ssh -o BatchMode=yes -o ConnectTimeout=6 -o ControlMaster=auto -o ControlPath=$HOME/.ssh/lees-%C -o ControlPersist=120"
hier() { touch "$UIT"; echo "ver.sh: $NAAM $1, dus op deze pc" >&2; [ "$WAT" = doe ] && exit 1; SPEL_HIER=ja exec "$HIER/$WAT" "$@"; }
VAN=$(date +%s)
$SSH "$NAAM" "mkdir -p $MAP/spel $MAP/tmp" 2>/dev/null || { touch "$UIT"; echo "ver.sh: $NAAM antwoordt niet, dus op deze pc" >&2; [ "$WAT" = doe ] && exit 1; SPEL_HIER=ja exec "$HIER/$WAT" "$@"; }
$SSH "$NAAM" "[ -d $MAP/spel/.godot ]" || rsync -a --timeout=60 -e "$SSH" "$WORTEL/spel/.godot" "$NAAM:$MAP/spel/"      # de eerste keer: het geheugen van de editor mee
rsync -a --delete --timeout=60 -e "$SSH" --exclude=/.git --exclude=/tmp --exclude=/spel/.godot --exclude=node_modules "$WORTEL/" "$NAAM:$MAP/" || { touch "$UIT"; [ "$WAT" = doe ] && exit 1; SPEL_HIER=ja exec "$HIER/$WAT" "$@"; }
ARGS=(); DOEL=""
if [ "$WAT" = export.sh ]; then
  NAAMDOEL=gewoon
  case "${1:-}" in debug|alles) ARGS+=("$1"); NAAMDOEL="$1"; shift;; esac
  DOEL="${1:-$WORTEL/tmp/spel/$NAAMDOEL}"; mkdir -p "$DOEL"; DOEL="$(cd "$DOEL" && pwd)"; VER="tmp/uit-$(date +%s)-$$"; ARGS+=("$VER"); OPDRACHT="gereedschap/spel/export.sh"
elif [ "$WAT" = doe ]; then OPDRACHT="$1"; shift; ARGS=("$@")
else OPDRACHT="gereedschap/spel/$WAT"; ARGS=("$@"); fi
REST=""; for a in ${ARGS[@]+"${ARGS[@]}"}; do REST+=" $(printf %q "$a")"; done
timeout --foreground "${VER_TIJD:-560}" $SSH "$NAAM" "cd $MAP && export PATH=$BIN:\$PATH SPEL_HIER=ja PLAYWRIGHT_PAD=${VER_PLAYWRIGHT:-\$HOME/.cache/leesspel/playwright} && nice -n 5 $OPDRACHT$REST" | sed "s#/home/[^/ ]*/$MAP#$WORTEL#g"
CODE=${PIPESTATUS[0]}
if [ "$CODE" -eq 255 ]; then touch "$UIT"; echo "ver.sh: $NAAM viel weg, dus op deze pc" >&2; [ "$WAT" = doe ] && exit 1; if [ "$WAT" = export.sh ]; then set -- $([ "$NAAMDOEL" = gewoon ] || echo "$NAAMDOEL") "$DOEL"; fi; SPEL_HIER=ja exec "$HIER/$WAT" "$@"; fi
if [ -n "$DOEL" ]; then [ "$CODE" -ne 0 ] || rsync -a --delete --timeout=60 -e "$SSH" "$NAAM:$MAP/$VER/" "$DOEL/"; $SSH "$NAAM" "rm -rf $MAP/$VER"; [ "$CODE" -ne 0 ] || echo "de export staat in $DOEL"; fi
if [ "$WAT" = doe ]; then mkdir -p "$WORTEL/tmp/terug"; rsync -a --timeout=60 -e "$SSH" "$NAAM:$MAP/tmp/terug/" "$WORTEL/tmp/terug/" 2>/dev/null; fi
echo "(gedraaid op $NAAM in $(( $(date +%s) - VAN )) s)"
exit "$CODE"
