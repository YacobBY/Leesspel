#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Haalt op wat de andere machine al klaar heeft en zet het in het spel, terwijl maak.py daar nog doorgaat. Mag zo vaak als je wilt.
#   brok.sh [aflevering1]
# Eerst de metingen, dan het geluid: een meting wordt pas geschreven als haar geluid heel is, dus zo hoort er nooit een half bestand bij.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; . "$HIER/../instellingen.sh"; WERK="${STEMMEN_WERK:-$HIER/../../tmp/stemmen/werk}"; M="${STEMMEN_MACHINE:?een ssh-naam, zie gereedschap/instellingen.sh}"; D="${STEMMEN_VER:-$HOME/leesspel-stemmen}"
rsync -azu --include='*/' --include='*.json' --exclude='*' "$M:$D/werk/uit/" "$WERK/uit/"
rsync -azu --include='*/' --include='*.flac' --exclude='*' "$M:$D/werk/uit/" "$WERK/uit/"
cd "$HIER"; PYTHONDONTWRITEBYTECODE=1 python3 pak.py "${1:-aflevering1}" || true      # 1 = er ontbreekt nog wat
