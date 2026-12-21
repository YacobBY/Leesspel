// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt spel/plekken/index.json uit de mappen. Aangeroepen door bak.sh, achter een slot.
import { readdirSync, readFileSync, writeFileSync, renameSync, existsSync } from 'node:fs';
const map = process.argv[2];
const plekken = {};
for (const id of readdirSync(map).sort()) {
  const pad = `${map}/${id}/plek.json`;
  if (!existsSync(pad)) continue;
  const p = JSON.parse(readFileSync(pad, 'utf8'));
  plekken[id] = { naam: p.naam, gebied: p.gebied, binnen: p.binnen, maat: p.maat, uitgangen: p.uitgangen.map((u) => u.naar).filter(Boolean),
    avond: existsSync(`${map}/${id}/avond.png`), voor: existsSync(`${map}/${id}/voor.png`), dingen: existsSync(`${map}/${id}/dingen.png`) };
}
const uit = '{"plekken":{\n' + Object.entries(plekken).map(([k, v]) => ` ${JSON.stringify(k)}:${JSON.stringify(v)}`).join(',\n') + '\n}}\n';
writeFileSync(`${map}/index.json.${process.pid}`, uit);
renameSync(`${map}/index.json.${process.pid}`, `${map}/index.json`);
