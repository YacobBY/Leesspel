#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt spel/tests/paden/<n>.json: van een paar lotingen de kortste oplossing, zet voor zet, voor de proef van de motor.
//   node gereedschap/spel/paden.mjs            opnieuw maken na elke wijziging in aflevering.json
//   node gereedschap/spel/paden.mjs --keur     alleen kijken of ze nog kloppen (uitgang 1 als ze oud zijn)
// Vorm: {"aflevering", "lot": {naam: waarde}, "zetten": [{"zet", "vlaggen", "tas", "gesprek"}]}. De namen van de zetten staan in
// toets_puzzels.js; vlaggen, tas en gesprek ("bol.hub", of "") zijn de stand NA de zet. In `vlaggen` staan alleen de vlaggen waar
// een puzzel naar kijkt: het spel zelf mag er meer hebben.
import fs from 'node:fs';
import { lotingen, oplossing, voluit } from './toets_puzzels.js';

const wortel = new URL('../../spel/', import.meta.url), doel = new URL('tests/paden/', wortel);
const afl = JSON.parse(fs.readFileSync(new URL('verhaal/aflevering1/aflevering.json', wortel), 'utf8'));
// Kies acht lotingen (minder kan niet: de zwengel en de gieter hebben elk vier plekken) die samen elke waarde van elke loting raken: steeds de loting die het meeste nieuws brengt.
const alle = lotingen(afl), gekozen = [], gezien = new Set();
const paren = (lot) => { const p = Object.entries(lot).filter(([, w]) => w).map(([k, w]) => `${k}=${w}`); return [...p, ...p.flatMap((a, i) => p.slice(i + 1).map((b) => `${a}+${b}`))]; };
const waarde = (lot) => paren(lot).reduce((n, p) => n + (gezien.has(p) ? 0 : p.includes('+') ? 1 : 100), 0);
while (gekozen.length < 8) {
  const lot = alle.reduce((a, b) => (waarde(b) > waarde(a) ? b : a));
  gekozen.push(lot);
  for (const p of paren(lot)) gezien.add(p);
}
const mist = afl.lotingen.flatMap((l) => l.uit.map((w) => `${l.id}=${w}`)).filter((p) => !gezien.has(p));
if (mist.length) { console.error('acht lotingen raken niet alles: ' + mist.join(', ')); process.exit(1); }
const nieuw = gekozen.map((lot) => {
  const r = oplossing(afl, lot);
  if (r.kortste < 0 || r.vast.length) { console.error('deze loting is niet uit te spelen; draai toets_puzzels.js'); process.exit(1); }
  return JSON.stringify({ aflevering: afl.id, lot, zetten: voluit(afl, lot, r.pad) }, null, 1) + '\n';
});
const naam = (i) => new URL(`${i + 1}.json`, doel);
if (process.argv.includes('--keur')) {
  const oud = nieuw.filter((t, i) => !fs.existsSync(naam(i)) || fs.readFileSync(naam(i), 'utf8') !== t).length;
  console.log(oud ? `${oud} paden zijn oud: draai node gereedschap/spel/paden.mjs` : 'de paden kloppen met het verhaal');
  process.exit(oud ? 1 : 0);
}
fs.mkdirSync(doel, { recursive: true });
nieuw.forEach((t, i) => fs.writeFileSync(naam(i), t));
console.log(nieuw.map((t, i) => `${i + 1}.json: ${JSON.parse(t).zetten.length} zetten, ${Object.values(gekozen[i]).filter(Boolean).join(' ')}`).join('\n'));
