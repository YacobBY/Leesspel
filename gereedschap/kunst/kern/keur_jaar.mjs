// SPDX-License-Identifier: GPL-3.0-or-later
// Keurt de jaargetijden van een plek, de titel of de kaart. Aangeroepen door keur.sh jaar:
//   node keur_jaar.mjs <spel/plekken/<id> | titel | kaart> <spel/jaargetijden> <spel>
// Zelfde maat en dezelfde rechthoeken als de zomer, geen gaten in de achtergrond, geen plaat die ongemerkt leeg is, geen sneeuw die in een
// grapje knippert, uit.json klopt, en alles klein genoeg.
import { createHash } from 'node:crypto';
import { readFileSync, existsSync, readdirSync, statSync } from 'node:fs';
import { inflateSync } from 'node:zlib';

const [plekmap, jaren, spel] = process.argv.slice(2);
const id = plekmap.split('/').pop(), JAREN = ['herfst', 'winter', 'lente'];
/** Per plaatje: waar het van de zomer staat, en of er geen doorzichtige pixel in mag zitten. */
const VAST = {
  titel: { dal: ['schermen/titel/beeld/dal', 1], heuvel: ['schermen/titel/beeld/heuvel'], dingen: ['schermen/titel/beeld/dingen'], film: ['schermen/intro/beeld/film'], nacht: ['schermen/intro/beeld/nacht', 1] },
  kaart: { kaart: ['beeld/kaart'] },
};
const MAG = Object.fromEntries(Object.entries(VAST[id] ?? { achter: ['achter', 1], avond: ['avond', 1], voor: ['voor'], dingen: ['dingen'] })
  .map(([n, [f, dicht]]) => [n, { zomer: `${VAST[id] ? spel : plekmap}/${f}.png`, dicht }]));
const fouten = [], letOp = [];

/** Een png van bak.gd: 8 bits met een palet, zonder filter. kleur(x, y) = 0xrrggbb, of -1 als het doorzichtig is. */
function png(pad) {
  const d = readFileSync(pad), idat = [];
  let b = 0, h = 0, alfa = Buffer.alloc(0), pal = alfa;
  for (let i = 8; i < d.length;) {
    const n = d.readUInt32BE(i), t = d.toString('latin1', i + 4, i + 8), k = d.subarray(i + 8, i + 8 + n);
    if (t === 'IHDR') { b = k.readUInt32BE(0); h = k.readUInt32BE(4); }
    if (t === 'PLTE') pal = k;
    if (t === 'tRNS') alfa = k;
    if (t === 'IDAT') idat.push(k);
    i += n + 12;
  }
  const r = inflateSync(Buffer.concat(idat));
  return { b, h, kleur: (x, y) => { const p = r[y * (b + 1) + 1 + x]; return p < alfa.length && alfa[p] <= 127 ? -1 : pal.readUIntBE(p * 3, 3); } };
}
const lees = (f) => (existsSync(f) ? JSON.parse(readFileSync(f, 'utf8')) : {});
const plek = { dingen: [], grapjes: [], verstop: [], ...(VAST[id] ? {} : lees(`${plekmap}/plek.json`)) };
const platen = lees(id === 'kaart' ? `${spel}/beeld/kaart.json` : MAG.dingen.zomer.replace('.png', '.json')).platen ?? {};
const uit = lees(`${jaren}/uit.json`), index = lees(`${jaren}/index.json`), groep = (n) => n.split('#')[0];
const vlekken = (r, f) => { let n = 0; for (let y = 0; y < r.h; y++) for (let x = 0; x < r.b; x++) if (f(r.x + x, r.y + y, x, y)) n++; return n; };
const SNEEUW = new Set([0xFFFFFF, 0xF4F8FC, 0xE5EEF7, 0xF5F9FC, 0xE8F0F8, 0xFEFEFE, 0xF7F7F7]);

const af = createHash('sha1').update(JSON.stringify(platen)).digest('hex').slice(0, 12);
if (lees(`${jaren}/zomer.json`)[id] !== af) fouten.push(`de zomer is opnieuw gebakken: de rechthoeken kloppen niet meer (bak.sh jaar ${id})`);

/** Knippert er sneeuw? Waar het ding in de zomer hetzelfde bleef als in het eerste beeldje, moet het dat nu ook doen. */
function knippert(z, p, n, r, r0) {
  let sneeuw = 0, weg = 0;
  vlekken(r0, (x, y, px, py) => {
    const c = p.kleur(x, y), zk = z.kleur(x, y);
    if (c < 0 || c === zk || !SNEEUW.has(c)) return false;
    sneeuw++;
    const qx = r.x + px + r0.dx - r.dx, qy = r.y + py + r0.dy - r.dy;
    if (qx >= r.x && qy >= r.y && qx < r.x + r.b && qy < r.y + r.h && z.kleur(qx, qy) === zk && p.kleur(qx, qy) !== c) weg++;
    return false;
  });
  if (weg > 24 && weg > sneeuw * 0.12) letOp.push(`winter: ${n} verliest ${weg} van de ${sneeuw} pixels sneeuw waar het ding stilstaat; dat knippert`);
}

const kb = {};
for (const j of JAREN) {
  const waar = (p) => (p === 'titel' ? `${jaren}/titel/${j}` : `${jaren}/${j}/${p}`), map = waar(id), hier = existsSync(map) ? readdirSync(map).filter((f) => f.endsWith('.png')) : [];
  kb[j] = hier.reduce((n, f) => n + statSync(`${map}/${f}`).size, 0) / 1024;
  const weg = uit[j]?.[id] ?? [];
  for (const w of weg) if (!plek.dingen.some((d) => d.id === w)) fouten.push(`${j}: uit.json noemt "${w}", dat ding is er niet`);
  if (String((index[j]?.[id] ?? []).map((f) => `${f}.png`)) !== String([...hier].sort())) fouten.push(`${j}: index.json loopt achter (bak.sh jaar ${id})`);
  const over = plek.grapjes.filter((g) => !weg.includes(g.ding));
  if (plek.grapjes.length > 3 && over.length < 4) letOp.push(`${j}: er blijven maar ${over.length} grapjes over`);
  for (const v of plek.verstop) if (weg.includes(v.achter)) letOp.push(`${j}: verstopplek ${v.id} ligt achter "${v.achter}", dat is er dan niet`);
  for (const f of hier) {
    const naam = f.slice(0, -4), mag = MAG[naam];
    if (!mag || !existsSync(mag.zomer)) { fouten.push(`${j}/${f}: dat plaatje heeft de zomer niet`); continue; }
    const z = png(mag.zomer), p = png(`${map}/${f}`);
    if (z.b !== p.b || z.h !== p.h) { fouten.push(`${j}/${f}: ${p.b} x ${p.h}, de zomer is ${z.b} x ${z.h} (bak.sh jaar ${id})`); continue; }
    if (mag.dicht) {
      const gat = vlekken({ x: 0, y: 0, b: p.b, h: p.h }, (x, y) => p.kleur(x, y) < 0);
      if (gat) fouten.push(`${j}/${f}: ${gat} doorzichtige pixels`);
    }
    if (naam !== 'dingen') continue;
    const vol = (q, r) => vlekken(r, (x, y) => q.kleur(x, y) >= 0), leeg = new Set();
    const dicht = new Set(plek.dingen.filter((d) => weg.includes(d.id)).flatMap((d) => d.beeld.map(groep)));
    for (const [n, r] of Object.entries(platen)) {
      if (dicht.has(groep(n))) continue;
      if (vol(z, r) > 6 && vol(p, r) === 0) leeg.add(groep(n));
      const r0 = platen[`${groep(n)}#0`];
      if (j === 'winter' && r0 && r0 !== r && !n.includes('@')) knippert(z, p, n, r, r0);
    }
    for (const n of leeg) if (n !== 'water_beweegt') letOp.push(`${j}: plaat ${n} is nu leeg; is dat de bedoeling? (zet het ding anders in REGELS.uit)`);
  }
  if (kb[j] > 150) fouten.push(`${j}: ${kb[j].toFixed(0)} kB; het mag hoogstens 150 kB zijn`);
  const maat = (p) => readdirSync(waar(p)).filter((f) => f.endsWith('.png')).reduce((m, f) => m + statSync(`${waar(p)}/${f}`).size, 0);
  const alles = Object.keys(index[j] ?? {}).reduce((n, p) => n + maat(p), 0) / 1048576;
  if (alles > 3) fouten.push(`${j}: alle plekken samen ${alles.toFixed(2)} MB; het mag hoogstens 3 MB zijn`);
}
for (const t of fouten) console.log(`  FOUT    ${t}`);
for (const t of letOp) console.log(`  let op  ${t}`);
console.log(`jaar ${id}: ${fouten.length ? `${fouten.length} fout(en)` : 'GOED'}, ${letOp.length} let op; ${JAREN.map((j) => `${j} ${kb[j].toFixed(0)} kB`).join(', ')}`);
process.exit(fouten.length ? 1 : 0);
