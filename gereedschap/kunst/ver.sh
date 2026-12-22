#!/usr/bin/env bash
# Draait bak.sh of keur.sh op een andere machine als deze pc vol zit.  Gaat vanzelf: bak.sh en keur.sh roepen dit aan.
#   ver.sh kan                    uitgang 0 als er een andere machine is en deze pc drukker is dan KUNST_DRUK (12)
#   ver.sh <bak.sh|keur.sh> ...   zet de bron over, draait daar, haalt de uitkomst terug
# De machines staan in tmp/ver-machines (niet in git), een regel per machine: <ssh-naam> <map> <pad naar godot en node>
# Lukt het daar niet, dan draait alles gewoon hier.  KUNST_HIER=ja zet uitwijken uit.
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
LIJST="$WORTEL/tmp/ver-machines"
[ "${1:-}" ] || { sed -n '2,7p' "$0"; exit 2; }
if [ "$1" = kan ]; then
	[ -z "${KUNST_HIER:-}" ] && [ -z "${BAK_UIT:-}" ] && [ -s "$LIJST" ] || exit 1
	[ ! -f "$WORTEL/tmp/ver-uit" ] || [ -n "$(find "$WORTEL/tmp/ver-uit" -mmin +5 2>/dev/null)" ] || exit 1   # net weggevallen: 5 minuten niet proberen
	awk -v d="${KUNST_DRUK:-12}" '{exit !($1 > d)}' /proc/loadavg; exit
fi
WAT="$1"; shift
read -r NAAM MAP BIN < <(shuf -n 1 "$LIJST")
SSH="ssh -o BatchMode=yes -o ConnectTimeout=8 -o ControlMaster=auto -o ControlPath=$HOME/.ssh/lees-%C -o ControlPersist=120"
over() { rsync -az --timeout=40 -e "$SSH" "$@"; }
case "${1:-}" in alles|index|lijst|sjabloon|"") KUNST_HIER=ja exec "$HIER/$WAT" "$@" ;; esac
case "${2:-}" in _*) KUNST_HIER=ja exec "$HIER/$WAT" "$@" ;; esac       # het sjabloon van een dier
over --delete --exclude /kunst/lijst/ "$HIER" "$NAAM:$MAP/gereedschap/" \
	&& over -u --exclude "*.import" "$WORTEL/spel/plekken" "$WORTEL/spel/beeld" "$NAAM:$MAP/spel/" \
	|| { touch "$WORTEL/tmp/ver-uit"; echo "ver.sh: $NAAM antwoordt niet, dus op deze pc" >&2; KUNST_HIER=ja exec "$HIER/$WAT" "$@"; }
VAN=$(date +%s)
TIJD=240; [ "$1" != dieren ] || TIJD=1600
timeout "$TIJD" $SSH "$NAAM" "mkdir -p $MAP/tmp && cd $MAP && PATH=$BIN:\$PATH KUNST_HIER=ja nice -n 5 gereedschap/kunst/$WAT $*" | sed "s#/home/[^/]*/$MAP#$WORTEL#g"
CODE=${PIPESTATUS[0]}
if [ "$CODE" -ge 124 ]; then touch "$WORTEL/tmp/ver-uit"; echo "ver.sh: $NAAM viel weg ($CODE), dus op deze pc" >&2; KUNST_HIER=ja exec "$HIER/$WAT" "$@"; fi
mkdir -p "$WORTEL/tmp/keur"
if [ "$1" = dier ] || [ "$1" = portret ]; then           # alleen de vellen van dit dier
	for M in dieren portretten; do
		mkdir -p "$WORTEL/spel/beeld/$M"
		over --include="$2.png" --include="$2.json" --exclude='*' "$NAAM:$MAP/spel/beeld/$M/" "$WORTEL/spel/beeld/$M/" 2>/dev/null
	done
	[ "$WAT" != keur.sh ] || over --include="dier-$2.png" --exclude='*' "$NAAM:$MAP/tmp/keur/" "$WORTEL/tmp/keur/"
elif [ -d "$HIER/plekken/$1" ]; then
	over --exclude "*.import" "$NAAM:$MAP/spel/plekken/$1" "$WORTEL/spel/plekken/" 2>/dev/null
	[ "$WAT" != keur.sh ] || over --include="$1.png" --include="$1-telefoon.png" --exclude='*' "$NAAM:$MAP/tmp/keur/" "$WORTEL/tmp/keur/"
	KUNST_HIER=ja "$HIER/bak.sh" index
else
	over --include="$1*" --exclude='*' "$NAAM:$MAP/spel/beeld/" "$WORTEL/spel/beeld/"
fi
echo "(gedraaid op $NAAM in $(( $(date +%s) - VAN )) s)"
exit "$CODE"
