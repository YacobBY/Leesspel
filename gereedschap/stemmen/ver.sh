#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Draait een script uit deze map op een andere machine (of hier), als losse eenheid die doorloopt als de lijn wegvalt.
#   ver.sh start <eenheid> <script.py> [args]     ver.sh haal <pad onder de werkmap> <map hier>     ver.sh breng <bestand hier> [pad onder de werkmap]
# STEMMEN_MACHINE (gewoonlijk gpu4090) moet een ssh-naam zijn; daar is ooit inrichten.sh gedraaid. Neem eerst een claim met cshare.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; M="${STEMMEN_MACHINE:-gpu4090}"; D="${STEMMEN_VER:-/home/pc/Documents/leesspel/stemmen}"
SLOT="${STEMMEN_SLOT:-/home/pc/Documents/TB_Stereovision_coil/z_bigfiles/sim/coil_line/gpu.lock}"
case "$1" in
  start) E="$2"; S="$3"; shift 3
    rsync -az --delete --exclude __pycache__ "$HIER/" "$M:$D/bron/"
    ssh "$M" "systemctl --user reset-failed $E 2>/dev/null; systemd-run --user --unit $E --collect -p RuntimeMaxSec=14400 -p MemoryMax=30G -p Nice=10 -p WorkingDirectory=$D/bron \
      -E STEMMEN_WERK=$D/werk -E STEMMEN_TINYASR=$D/werk/tinyasr -E NODE=/home/pc/installs/leesspel-bin/node -E PYTHONUNBUFFERED=1 -E TQDM_DISABLE=1 -E PYTORCH_ALLOC_CONF=expandable_segments:True -E PYTHONWARNINGS=ignore \
      -p StandardOutput=append:$D/log/$E.log -p StandardError=append:$D/log/$E.log flock -s $SLOT $D/werk/venv/bin/python $S $*" ;;
  haal) mkdir -p "$3"; rsync -azu "$M:$D/werk/$2" "$3" ;;
  breng) rsync -az "$2" "$M:$D/werk/${3:-}" ;;
esac
