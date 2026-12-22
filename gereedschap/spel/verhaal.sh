#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt spel/verhaal/index.json uit de mappen en keurt elke aflevering (tekst, samenhang, oplosbaarheid).
#   gereedschap/spel/verhaal.sh            keuren; test.sh en export.sh roepen dit aan
#   gereedschap/spel/verhaal.sh --index    alleen de lijst bakken
#   gereedschap/spel/verhaal.sh --streng   ook fout als beeld of een plek nog iets mist (voor een vrijgave); anders is dat een melding
# Het doorrekenen van de puzzels duurt ~20 s; is er niets veranderd sinds de laatste goede keer, dan slaat het dat over.
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEL="$(cd "$HIER/../../spel" && pwd)"; GOED="$HIER/../../tmp/spel/verhaal-goed"; mkdir -p "$GOED"
python3 - "$SPEL/verhaal" <<'PY' || exit 1
import json, os, sys
map_ = sys.argv[1]; uit = []
for m in sorted(os.listdir(map_)):
    p = os.path.join(map_, m, 'aflevering.json')
    if not os.path.exists(p): continue
    try: d = json.load(open(p, encoding='utf-8'))
    except ValueError as e: sys.exit('FOUT: %s is geen goede JSON: %s' % (p, e))
    if d.get('id') != m: sys.exit('FOUT: %s heeft id %r; dat moet de naam van de map zijn' % (p, d.get('id')))
    uit.append({k: d[k] for k in ('id', 'nummer', 'titel')})
tekst = json.dumps({'afleveringen': sorted(uit, key=lambda a: a['nummer'])}, ensure_ascii=False, indent=1) + '\n'
doel = os.path.join(map_, 'index.json')
if not os.path.exists(doel) or open(doel, encoding='utf-8').read() != tekst:
    nieuw = '%s.%d' % (doel, os.getpid())
    open(nieuw, 'w', encoding='utf-8').write(tekst)
    os.replace(nieuw, doel)
PY
[ "${1:-}" = --index ] && exit 0
exec 8>"$GOED/slot"; flock 8                               # met zijn zevenen tegelijk rekent er een
mis=0
node "$HIER/toets_e4.mjs" --test | tail -1 || mis=1
for A in "$SPEL"/verhaal/*/aflevering.json; do
  naam="$(basename "$(dirname "$A")")"
  uitslag="$(node "$HIER/toets_inhoud.mjs" "$A")" || { echo "$uitslag" | grep -E 'FOUT|GOED' | head -30; mis=1; }
  open="$(node "$HIER/toets_inhoud.mjs" "$A" --plekken "$SPEL/plekken" --beeld "$SPEL/beeld")" ||
    if [ "${1:-}" = --streng ]; then echo "$open" | grep FOUT; mis=1
    else echo "$naam: nog te maken aan plekken en beeld: $(echo "$open" | grep -c '^FOUT') (gereedschap/spel/verhaal.sh --streng noemt ze)"; fi
  merk="$GOED/$(cat "$A" "$HIER/toets_puzzels.js" | sha256sum | cut -c1-16)"
  if [ ! -e "$merk" ]; then
    if node "$HIER/toets_puzzels.js" "$A" > "$merk.nieuw"; then tail -1 "$merk.nieuw"; mv "$merk.nieuw" "$merk"
    else cat "$merk.nieuw"; rm -f "$merk.nieuw"; mis=1; fi
  fi
done
[ "$mis" = 0 ] && echo "VERHAAL GOED" || echo "VERHAAL FOUT"
exit "$mis"
