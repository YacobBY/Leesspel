#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Draait bak.sh of keur.sh op een andere machine als deze pc vol zit.  Gaat vanzelf: bak.sh en keur.sh roepen dit aan.
#   ver.sh kan                    uitgang 0 als er een andere machine is en deze pc drukker is dan KUNST_DRUK (12)
#   ver.sh <bak.sh|keur.sh> ...   zet de bron over, draait daar, haalt de uitkomst terug
# De machines staan in tmp/ver-machines (niet in git), een regel per machine: <ssh-naam> <map> <pad naar godot en node>
# Lukt het daar niet, dan draait alles gewoon hier.  KUNST_HIER=ja zet uitwijken uit.
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../.." && pwd)"
LIJST="$WORTEL/tmp/ver-machines"
[ "${1:-}" ] || { sed -n '3,8p' "$0"; exit 2; }
# De rustigste machine uit de lijst, gerekend per kern; niets als deze pc zelf het rustigst is of er geen antwoordt.
kies() {
  { sort -u "$LIJST" | grep -v '^#' | while read -r N M B; do
      ( D="$(ssh -o BatchMode=yes -o ConnectTimeout=4 -o ControlMaster=auto -o ControlPath="$HOME/.ssh/lees-%C" -o ControlPersist=120 "$N" 'echo $(cut -d" " -f1 /proc/loadavg) $(nproc)' 2>/dev/null < /dev/null)"
        [ -z "$D" ] || awk -v r="$N $M $B" '{print $1 / $2, r}' <<< "$D" ) &
    done; wait; } | sort -g | head -1 | awk -v h="$(awk -v n="$(nproc)" '{print $1 / n}' /proc/loadavg)" '$1 < h {sub(/^[^ ]+ /, ""); print}'
}
if [ "$1" = kan ]; then
	[ -z "${KUNST_HIER:-}" ] && [ -z "${BAK_UIT:-}" ] && [ -s "$LIJST" ] || exit 1
	[ ! -f "$WORTEL/tmp/ver-uit" ] || [ -n "$(find "$WORTEL/tmp/ver-uit" -mmin +5 2>/dev/null)" ] || exit 1   # net weggevallen: 5 minuten niet proberen
	awk -v d="${KUNST_DRUK:-12}" '{exit !($1 > d)}' /proc/loadavg && [ -n "$(kies)" ]; exit
fi
WAT="$1"; shift
read -r NAAM MAP BIN < <(kies; shuf -n 1 "$LIJST")
SSH="ssh -o BatchMode=yes -o ConnectTimeout=8 -o ControlMaster=auto -o ControlPath=$HOME/.ssh/lees-%C -o ControlPersist=120"
over() { rsync -az --timeout=40 -e "$SSH" "$@"; }
[ "${1:-}" != jaar ] || case "${2:-}" in ""|sjabloon) KUNST_HIER=ja exec "$HIER/$WAT" "$@" ;; esac
case "${1:-}" in alles|index|lijst|sjabloon|"") KUNST_HIER=ja exec "$HIER/$WAT" "$@" ;; esac
case "${2:-}" in _*) KUNST_HIER=ja exec "$HIER/$WAT" "$@" ;; esac       # het sjabloon van een dier
over --delete --exclude /kunst/lijst/ "$HIER" "$NAAM:$MAP/gereedschap/" \
	&& over -u --exclude "*.import" "$WORTEL/spel/plekken" "$WORTEL/spel/beeld" "$NAAM:$MAP/spel/" \
	&& { [ "$1" != kaarten ] || over -R "$WORTEL/./spel/verhaal/"aflevering*/aflevering.json "$NAAM:$MAP/"; } \
	&& { [ "$1" != jaar ] || over --delete "$WORTEL/spel/jaargetijden" "$NAAM:$MAP/spel/" && over -R "$WORTEL/spel/./schermen/titel/beeld" "$WORTEL/spel/./schermen/intro/beeld" "$NAAM:$MAP/spel/"; } \
	|| { touch "$WORTEL/tmp/ver-uit"; echo "ver.sh: $NAAM antwoordt niet, dus op deze pc" >&2; KUNST_HIER=ja exec "$HIER/$WAT" "$@"; }
VAN=$(date +%s)
TIJD=240; [ "$1" != jaar ] || TIJD=600; [ "$1" != dieren ] || TIJD=1600
timeout "$TIJD" $SSH "$NAAM" "mkdir -p $MAP/tmp && cd $MAP && PATH=$BIN:\$PATH KUNST_HIER=ja nice -n 5 gereedschap/kunst/$WAT $*" | sed "s#/home/[^/]*/$MAP#$WORTEL#g"
CODE=${PIPESTATUS[0]}
if [ "$CODE" -ge 124 ]; then touch "$WORTEL/tmp/ver-uit"; echo "ver.sh: $NAAM viel weg ($CODE), dus op deze pc" >&2; KUNST_HIER=ja exec "$HIER/$WAT" "$@"; fi
mkdir -p "$WORTEL/tmp/keur"
if [ "$1" = jaar ]; then
	if [ "$2" = alles ]; then over --exclude "*.import" "$NAAM:$MAP/spel/jaargetijden/" "$WORTEL/spel/jaargetijden/"
	else                                                     # alleen deze plek; de lijstjes werkt jaar_index hier bij, naast die van anderen
		for J in herfst winter lente; do
			N="$J/$2"; [ "$2" != titel ] || N="titel/$J"
			rm -f "$WORTEL/spel/jaargetijden/$N/"*.png; mkdir -p "$WORTEL/spel/jaargetijden/$N"
			over --exclude "*.import" "$NAAM:$MAP/spel/jaargetijden/$N/" "$WORTEL/spel/jaargetijden/$N/"
		done
		over "$NAAM:$MAP/spel/jaargetijden/"{uit,zomer}.json "$WORTEL/tmp/kunst/" && flock "$WORTEL/tmp/kunst/jaar.slot" node "$HIER/kern/jaar_index.mjs" "$WORTEL/spel/jaargetijden" "$2" --van "$WORTEL/tmp/kunst"
	fi
	[ "$WAT" != keur.sh ] || { mkdir -p "$WORTEL/tmp/keur/jaargetijden"; F=("--include=$2.png" "--include=$2-*.png" "--exclude=*"); [ "$2" != alles ] || F=(); over "${F[@]}" "$NAAM:$MAP/tmp/keur/jaargetijden/" "$WORTEL/tmp/keur/jaargetijden/"; }
elif [ "$1" = dier ] || [ "$1" = portret ]; then           # alleen de vellen van dit dier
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
