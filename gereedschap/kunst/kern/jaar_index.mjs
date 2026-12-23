// SPDX-License-Identifier: GPL-3.0-or-later
// Werkt spel/jaargetijden/uit.json en index.json bij voor een plek. Aangeroepen door bak.sh, achter een slot:  node jaar_index.mjs <map> <plek> <weg.json> <zomer.json>
//   uit.json     {"winter": {"vijver": ["vlinder", ...]}}      dingen (en hun grapjes) die er dan niet zijn
//   index.json   {"winter": {"vijver": ["achter", "dingen"]}}   welke plaatjes er zijn; al het andere is gelijk aan de zomer
//   zomer.json   {"vijver": "3f2a..."}   vingerafdruk van de rechthoeken in de zomeratlas waar dit op past (alleen voor keur.sh)
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync, renameSync, existsSync, readdirSync } from 'node:fs';
const [map, plek, weg, zomer] = process.argv.slice(2);
const JAREN = ['herfst', 'winter', 'lente'];
const lees = (f) => (existsSync(f) ? JSON.parse(readFileSync(f, 'utf8')) : {});
const schrijf = (f, d) => {
  const t = '{\n' + JAREN.map((j) => ` "${j}":{\n` + Object.keys(d[j] ?? {}).sort().map((k) => `  ${JSON.stringify(k)}:${JSON.stringify(d[j][k])}`).join(',\n') + '\n }').join(',\n') + '\n}\n';
  writeFileSync(`${f}.${process.pid}`, t);
  renameSync(`${f}.${process.pid}`, f);
};
// --van <map>: gebakken op een andere machine; neem over wat haar lijstjes over deze plek zeggen
const daar = weg === '--van' ? lees(`${zomer}/uit.json`) : null;
const uit = lees(`${map}/uit.json`), nu = daar ? Object.fromEntries(JAREN.map((j) => [j, daar[j]?.[plek]])) : lees(weg), index = {};
for (const j of JAREN) {
  uit[j] ??= {};
  delete uit[j][plek];
  if (nu[j]?.length) uit[j][plek] = nu[j];
  index[j] = {};
  const platen = (m) => readdirSync(m).filter((f) => f.endsWith('.png')).map((f) => f.slice(0, -4)).sort();
  if (existsSync(`${map}/${j}`)) for (const p of readdirSync(`${map}/${j}`)) index[j][p] = platen(`${map}/${j}/${p}`);
  if (existsSync(`${map}/titel/${j}`)) index[j].titel = platen(`${map}/titel/${j}`);                    // ligt apart: dat zit in het eerste pakket
}
schrijf(`${map}/uit.json`, uit);
schrijf(`${map}/index.json`, index);
const af = lees(`${map}/zomer.json`);
af[plek] = daar ? lees(`${zomer}/zomer.json`)[plek] : createHash('sha1').update(JSON.stringify(lees(zomer).platen ?? {})).digest('hex').slice(0, 12);
writeFileSync(`${map}/zomer.json.${process.pid}`, '{\n' + Object.keys(af).sort().map((k) => ` ${JSON.stringify(k)}: ${JSON.stringify(af[k])}`).join(',\n') + '\n}\n');
renameSync(`${map}/zomer.json.${process.pid}`, `${map}/zomer.json`);
