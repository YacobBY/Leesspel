#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt spel/tests/paden/<n>.json: van een paar lotingen de kortste oplossing, zet voor zet, voor de proef van de motor.
//   node gereedschap/spel/paden.mjs            opnieuw maken na elke wijziging in aflevering.json
//   node gereedschap/spel/paden.mjs --keur     alleen kijken of ze nog kloppen (uitgang 1 als ze oud zijn)
// Aflevering 1 heet <n>.json; elk verhaal van formaat 2 (ook proef2) krijgt <id>_<n>.json. Een dalwaarde waar een puzzel naar kijkt staat als "dal.dader" in `lot`.
// Vorm: {"aflevering", "lot": {naam: waarde}, "zetten": [{"zet", "vlaggen", "tas", "gesprek"}]}. De namen van de zetten staan in
// toets_puzzels.js; vlaggen, tas en gesprek ("bol.hub", of "") zijn de stand NA de zet. In `vlaggen` staan alleen de vlaggen waar
// een puzzel naar kijkt: het spel zelf mag er meer hebben.
import fs from 'node:fs';
import { lotingen, oplossing, voluit } from './toets_puzzels.js';

const wortel = new URL('../../spel/', import.meta.url), doel = new URL('tests/paden/', wortel);
const verhalen = ['aflevering1', ...fs.readdirSync(new URL('verhaal/', wortel)).filter((m) => m !== 'aflevering1' && fs.existsSync(new URL(`verhaal/${m}/aflevering.json`, wortel))).sort()];
let oud = 0;
for (const verhaal of verhalen) {
const afl = JSON.parse(fs.readFileSync(new URL(`verhaal/${verhaal}/aflevering.json`, wortel), 'utf8'));
// Kies acht lotingen (minder kan niet: de zwengel en de gieter hebben elk vier plekken) die samen elke waarde van elke loting raken: steeds de loting die het meeste nieuws brengt.
const alle = lotingen(afl), gekozen = [], gezien = new Set();
const paren = (lot) => { const p = Object.entries(lot).filter(([k, w]) => w || k.startsWith('dal.')).map(([k, w]) => `${k}=${w}`); return [...p, ...p.flatMap((a, i) => p.slice(i + 1).map((b) => `${a}+${b}`))]; };
const waarde = (lot) => paren(lot).reduce((n, p) => n + (gezien.has(p) ? 0 : p.includes('+') ? 1 : 100), 0);
while (gekozen.length < Math.min(8, alle.length)) {
  const lot = alle.reduce((a, b) => (waarde(b) > waarde(a) ? b : a));
  if (!waarde(lot)) break;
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
const naam = (i) => new URL(`${verhaal === 'aflevering1' ? '' : verhaal + '_'}${i + 1}.json`, doel);
if (process.argv.includes('--keur')) {
  oud += nieuw.filter((t, i) => !fs.existsSync(naam(i)) || fs.readFileSync(naam(i), 'utf8') !== t).length;
  continue;
}
fs.mkdirSync(doel, { recursive: true });
nieuw.forEach((t, i) => fs.writeFileSync(naam(i), t));
console.log(nieuw.map((t, i) => `${verhaal} ${i + 1}: ${JSON.parse(t).zetten.length} zetten, ${Object.values(gekozen[i]).filter(Boolean).join(' ')}`).join('\n'));
}
if (process.argv.includes('--keur')) { console.log(oud ? `${oud} paden zijn oud: draai node gereedschap/spel/paden.mjs` : 'de paden kloppen met het verhaal'); process.exit(oud ? 1 : 0); }
