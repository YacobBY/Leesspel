#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt spel/verhaal/index.json uit de mappen en keurt elke aflevering (tekst, samenhang, oplosbaarheid).
#   gereedschap/spel/verhaal.sh            keuren; test.sh en export.sh roepen dit aan
#   gereedschap/spel/verhaal.sh --index    alleen de lijst bakken
#   gereedschap/spel/verhaal.sh --af       alleen wat af is (`"af": true`); de export voor het kind wacht niet op een verhaal in de maak
#   gereedschap/spel/verhaal.sh --streng   ook fout als beeld of een plek nog iets mist (voor een vrijgave); anders is dat een melding
# Elk verhaal wordt gekeurd op zijn eigen niveau (`niveau: M5` in het script; niets = E4). Is een verhaal van groep 5 als geheel te makkelijk of te moeilijk, dan staat dat er als `let op`; het is geen fout.
# Het doorrekenen van de puzzels duurt anderhalve minuut, met alle verhalen naast elkaar; is er niets veranderd sinds de laatste goede keer, dan slaat het dat over.
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEL="$(cd "$HIER/../../spel" && pwd)"; GOED="$HIER/../../tmp/spel/verhaal-goed"; mkdir -p "$GOED"
python3 - "$SPEL/verhaal" <<'PY' || exit 1
import json, os, sys
map_ = sys.argv[1]; uit = []
# Het jaargetijde van het dal op het beginscherm als dit verhaal gekozen is ("nacht": het is er dan ook nacht); wat hier niet staat is zomer. `nazomer` is er alleen voor de titel (gereedschap/kunst/titel/nazomer.gd).
JAAR = {'aflevering2': {'jaar': 'herfst'}, 'aflevering3': {'jaar': 'winter'}, 'aflevering4': {'jaar': 'winter', 'nacht': True}, 'aflevering5': {'jaar': 'lente'}, 'aflevering6': {'jaar': 'nazomer'}, 'proef2': {'jaar': 'herfst'}}
for m in sorted(os.listdir(map_)):
    p = os.path.join(map_, m, 'aflevering.json')
    if not os.path.exists(p): continue
    try: d = json.load(open(p, encoding='utf-8'))
    except ValueError as e: sys.exit('FOUT: %s is geen goede JSON: %s' % (p, e))
    if d.get('id') != m: sys.exit('FOUT: %s heeft id %r; dat moet de naam van de map zijn' % (p, d.get('id')))
    d = {**d, **JAAR.get(m, {})}
    uit.append({k: d[k] for k in ('id', 'nummer', 'jaar', 'nacht', 'titel', 'motor', 'af') if k in d})      # zonder "af": true staat een aflevering niet tussen de verhalen, en niet in de gewone export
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
seizoen="$(node "$HIER/toets_seizoen.mjs" "$SPEL/verhaal")" || { echo "$seizoen" | grep FOUT | head -30; [ "${1:-}" = --af ] || mis=1; }      # dal.json, en wat er over afleveringen heen moet kloppen
losse="$(node "$HIER/toets_spelletjes.mjs")" || { echo "$losse" | grep FOUT | head -30; mis=1; }      # schermen/<vorm>/los.json, en hoeveel spelletjes er in een verhaal zitten
# Een verhaal; de uitvoer komt in de goede volgorde te staan, want ze lopen naast elkaar (het doorrekenen van de puzzels van alle zes kost na elkaar bijna vier minuten).
keur() {
  local A="$1" hoe="$2" mis=0 naam T uitslag open merk
  naam="$(basename "$(dirname "$A")")"; T="$(dirname "$A")/$naam.txt"
  [ ! -e "$T" ] || node "$HIER/schrijf.mjs" --keur "$T" | grep -q 'de json is bij' || { echo "FOUT: $naam: aflevering.json loopt achter op $naam.txt (node gereedschap/spel/schrijf.mjs $T)"; mis=1; }
  uitslag="$(node "$HIER/toets_inhoud.mjs" "$A")" || { echo "$uitslag" | grep -E 'FOUT|GOED' | head -30; mis=1; }
  echo "$uitslag" | grep '^let op: .*over het hele verhaal' | sed "s/^/$naam: /"
  open="$(node "$HIER/toets_inhoud.mjs" "$A" --plekken "$SPEL/plekken" --beeld "$SPEL/beeld")" ||
    if [ "$hoe" = --streng ]; then echo "$open" | grep FOUT; mis=1
    else echo "$naam: nog te maken aan plekken en beeld: $(echo "$open" | grep -c '^FOUT') (gereedschap/spel/verhaal.sh --streng noemt ze)"; fi
  merk="$GOED/$(cat "$A" "$HIER/toets_puzzels.js" $(grep -q '"formaat": 2' "$A" && echo "$HIER/invul.mjs $SPEL/verhaal/dal.json") | sha256sum | cut -c1-16)"
  if [ ! -e "$merk" ]; then
    if node "$HIER/toets_puzzels.js" "$A" > "$merk.nieuw"; then tail -1 "$merk.nieuw"; mv "$merk.nieuw" "$merk"
    else cat "$merk.nieuw"; rm -f "$merk.nieuw"; mis=1; fi
  fi
  return $mis
}
WERK="$(mktemp -d "$GOED/werk-XXXXXX")"; trap 'rm -rf "$WERK"' EXIT; declare -A LOOPT
for A in "$SPEL"/verhaal/*/aflevering.json; do
  [ "${1:-}" != --af ] || grep -q '^ "af": true' "$A" || continue
  naam="$(basename "$(dirname "$A")")"
  while [ "$(jobs -rp | wc -l)" -ge "${VERHAAL_TEGELIJK:-6}" ]; do sleep 0.2; done
  keur "$A" "${1:-}" > "$WERK/$naam" 2>&1 & LOOPT[$naam]=$!
done
for naam in $(printf '%s\n' "${!LOOPT[@]}" | sort); do wait "${LOOPT[$naam]}" || mis=1; cat "$WERK/$naam"; done
merk="$GOED/toetsen-$(cat "$HIER"/{toets_inhoud.mjs,toets_puzzels.js,toets_e4.mjs,invul.mjs,toets_proef.mjs,toets_pakketten.mjs,schrijf.mjs,schrijf_proef.mjs,SCHRIJVEN.md} "$SPEL"/{pakketten.json,verhaal/dal.json,verhaal/proef2/aflevering.json} | sha256sum | cut -c1-16)"
[ -e "$merk" ] || { node "$HIER/toets_proef.mjs" && node "$HIER/schrijf_proef.mjs" | tail -3 && touch "$merk" || mis=1; }                                # keuren de toetsen zelf nog wat ze moeten keuren?
[ "$mis" = 0 ] && echo "VERHAAL GOED" || echo "VERHAAL FOUT"
exit "$mis"
