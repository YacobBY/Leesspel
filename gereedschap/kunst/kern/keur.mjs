// SPDX-License-Identifier: GPL-3.0-or-later
// Keurt een gebakken plek. Aangeroepen door keur.sh:  node keur.mjs <map van de plek> <map van de bron> <spel/plekken> [<bedekt.txt van kijkvel.gd>]
import { readFileSync, existsSync, readdirSync, statSync } from 'node:fs';
import { toetsZin } from './toets_e4.mjs';

const [map, bron, plekken, zicht] = process.argv.slice(2);
const fouten = [], letOp = [];
const fout = (t) => fouten.push(t), let_ = (t) => letOp.push(t);
const j = JSON.parse(readFileSync(`${map}/plek.json`, 'utf8'));
const platen = existsSync(`${map}/dingen.json`) ? JSON.parse(readFileSync(`${map}/dingen.json`, 'utf8')).platen : {};
const [B, H] = j.maat;
const EIGEN = j.eigen_zit ?? [];      // staplekken waar een figuur IN iets zit (een hoed, een boot aan tafel): die mogen bedekt zijn en dicht bij elkaar (erbij/_bouw.gd)

// --- vorm van plek.json
const GELUID = ['bos', 'water', 'wind', 'binnen', 'markt', 'zee', 'grot', 'kermis', 'nacht', 'weide', 'molen', 'trein', 'hol'];
for (const [k, t] of Object.entries({ id: 'string', naam: 'string', gebied: 'string', binnen: 'boolean', geluid: 'string' })) if (typeof j[k] !== t || j[k] === '') fout(`${k} ontbreekt of is geen ${t}`);
if (![270, 405, 540].includes(B) || H !== 360) fout(`maat ${B} x ${H}: breed mag 270, 405 of 540 zijn, hoog 360`);
if (!GELUID.includes(j.geluid)) let_(`geluid "${j.geluid}" staat niet in de lijst: ${GELUID.join(' ')}`);
if (j.vloer.length < 3) fout('vloer heeft geen veelhoek');

// --- vloer: waar kan een dier staan?
const px = (x, z, y = 0) => [j.oorsprong[0] + (x - z) * 2, j.oorsprong[1] + x + z - y * 2];
const inVloer = (x, z) => {
  let in_ = false;
  for (let i = 0, k = j.vloer.length - 1; i < j.vloer.length; k = i++) {
    const [ax, az] = j.vloer[i], [bx, bz] = j.vloer[k];
    if ((az > z) !== (bz > z) && x < ((bx - ax) * (z - az)) / (bz - az) + ax) in_ = !in_;
  }
  return in_;
};
const RUIM = 3; // zoveel voxels houdt het midden van een dier afstand tot iets dat er staat
const vrij = (x, z, r = RUIM) => inVloer(x, z) && !j.blok.some(([a, b, c, d]) => x > a - r && x < c + r && z > b - r && z < d + r);
const namen = Object.keys(j.staan);
if (namen.length < 3) fout('minder dan drie staplekken');
if (!j.staan.speler) fout('staplek "speler" ontbreekt');
for (const n of namen) {
  const [x, z, r] = j.staan[n];
  if (EIGEN.includes(n)) continue;
  if (!vrij(x, z)) fout(`staplek ${n} (${x}, ${z}) ligt ${inVloer(x, z) ? 'tegen een voorwerp (paars op het vel)' : 'buiten de vloer'}`);
  if (![0, 1, 2, 3].includes(r)) fout(`staplek ${n}: richting moet 0..3 zijn`);
  const [sx, sy] = px(x, z);
  if (sx < 26 || sx > B - 26 || sy < 44 || sy > H - 10) let_(`staplek ${n}: een dier valt daar deels buiten beeld`);
}
const BIJ_DIER = 27, BIJ_MAATJE = 20; // anderhalf dier (een dier is op het scherm 50 px = 18 voxels breed); een maatje is kleiner
const rij = Object.entries(j.staan).filter(([n]) => !EIGEN.includes(n));
for (let a = 0; a < rij.length; a++) for (let b = a + 1; b < rij.length; b++) {
  const d = Math.hypot(rij[a][1][0] - rij[b][1][0], rij[a][1][1] - rij[b][1][1]);
  const nodig = [rij[a][0], rij[b][0]].includes('maatje') ? BIJ_MAATJE : BIJ_DIER;
  if (Math.round(d) < nodig) fout(`staplekken ${rij[a][0]} en ${rij[b][0]} liggen ${d.toFixed(0)} voxels uit elkaar; het moeten er minstens ${nodig} zijn (anderhalf dier), dan staan ze niet tegen elkaar aan`);
}
// --- zicht: staat er niets voor? (gemeten door kijkvel.gd met een hond, of een muis op "maatje")
const BEDEKT = 0.15;
if (zicht && existsSync(zicht)) for (const r of readFileSync(zicht, 'utf8').trim().split('\n')) {
  const [wat, n, deel, door] = r.split(' ');
  if (wat === 'bedekt' && +deel > BEDEKT && !EIGEN.includes(n)) fout(`staplek ${n}: ${Math.round(deel * 100)} % van een dier zit achter ${door}; hoogstens ${BEDEKT * 100} % (verschuif de staplek of het ding)`);
  if (wat === 'buiten' && +deel > 0.1) let_(`staplek ${n}: ${Math.round(deel * 100)} % van een dier valt buiten beeld`);
}
// --- lopen: een vlek die zich vanaf de speler uitbreidt
const gezien = new Set();
if (j.staan.speler) {
  const begin = j.staan.speler.slice(0, 2).map(Math.round), rand = [begin];
  gezien.add(begin.join());
  while (rand.length) {
    const [x, z] = rand.pop();
    for (const [dx, dz] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const n = [x + dx, z + dz];
      if (gezien.has(n.join()) || !vrij(...n)) continue;
      gezien.add(n.join());
      rand.push(n);
    }
  }
}
const bereikt = (x, z, ruim = 2) => { for (let a = -ruim; a <= ruim; a++) for (let b = -ruim; b <= ruim; b++) if (gezien.has([Math.round(x) + a, Math.round(z) + b].join())) return true; return false; };
for (const n of namen) if (!EIGEN.includes(n) && !bereikt(...j.staan[n])) fout(`staplek ${n} is niet te belopen vanaf de speler`);

// --- uitgangen
if (!j.uitgangen.length) fout('geen uitgangen');
const inBeeld = ([x, y, b, h]) => x >= 0 && y >= 0 && x + b <= B && y + h <= H;
for (const u of j.uitgangen) {
  if (!u.id || !Array.isArray(u.vlak) || !Array.isArray(u.loop)) { fout(`uitgang ${u.id}: id, vlak of loop ontbreekt`); continue; }
  if (!inBeeld(u.vlak)) fout(`uitgang ${u.id}: vlak ligt buiten beeld`);
  if (Math.min(u.vlak[2], u.vlak[3]) < 33) fout(`uitgang ${u.id}: vlak ${u.vlak[2]} x ${u.vlak[3]} is kleiner dan 33 px (44 css px)`);
  if (!['links', 'rechts', 'achter', 'voor', 'deur'].includes(u.richting)) fout(`uitgang ${u.id}: richting "${u.richting}"`);
  if (!bereikt(...u.loop)) fout(`uitgang ${u.id}: looppunt (${u.loop}) is niet te bereiken`);
  if (u.naar && !existsSync(`${plekken}/${u.naar}/plek.json`)) let_(`uitgang ${u.id} gaat naar "${u.naar}", die plek is er (nog) niet`);
}

// --- dingen en platen
const ids = new Set();
for (const d of j.dingen) {
  if (ids.has(d.id)) fout(`ding ${d.id} staat er twee keer in`);
  ids.add(d.id);
  for (const b of d.beeld) if (!platen[b]) fout(`ding ${d.id}: plaat ${b} bestaat niet`);
}
if (!j.dingen.some((d) => d.lus)) fout('niets beweegt vanzelf: zet minstens een ding neer met een lus');

// --- grapjes
const DEELTJES = ['ster', 'blad', 'druppel', 'stof', 'hart', 'noot', 'kruimel', 'sneeuw'];
const STAP = ['beeld', 'hop', 'schud', 'schuif', 'deeltjes', 'geluid', 'wacht', 'weg', 'terug'];
// 5 tot 8 is het doel. Tot 10 mag: wat eruitziet alsof je erop kunt tikken, moet iets doen (de appels en het schilderij in de bakkerij).
if (j.grapjes.length < 5 || j.grapjes.length > (j.erbij ? 18 : 10)) fout(`${j.grapjes.length} grapjes; het moeten er 5 tot 10 zijn`);
const gids = new Set();
for (const g of j.grapjes) {
  if (gids.has(g.id)) fout(`grapje ${g.id} staat er twee keer in`);
  gids.add(g.id);
  let v = g.vlak;
  if (g.ding) {
    const d = j.dingen.find((q) => q.id === g.ding);
    if (!d) { fout(`grapje ${g.id}: ding ${g.ding} bestaat niet`); continue; }
    const p = platen[d.beeld[0]], [x, y] = px(d.x, d.z, d.y);
    v = g.vlak ?? [x + p.dx, y + p.dy, p.b, p.h];
  } else if (!v) { fout(`grapje ${g.id}: geef een ding of een vlak`); continue; }
  const zx = Math.min(B, v[0] + v[2]) - Math.max(0, v[0]), zy = Math.min(H, v[1] + v[3]) - Math.max(0, v[1]);
  if (zx < 12 || zy < 8) fout(`grapje ${g.id}: tikvlak is bijna niet in beeld`);
  else if (Math.max(zx, zy) < 24) let_(`grapje ${g.id}: klein (${zx | 0} x ${zy | 0} px); het spel moet het tikvlak ruimer maken`);
  if (!Array.isArray(g.doet) || !g.doet.length) fout(`grapje ${g.id}: doet niets`);
  if (g.derde && (!Array.isArray(g.derde) || !g.derde.length)) fout(`grapje ${g.id}: "derde" is leeg`);
  if (g.derde_zin && !g.derde) fout(`grapje ${g.id}: "derde_zin" zonder "derde" is nooit te zien`);
  for (const deel of ['doet', 'derde']) for (const s of g[deel] || []) {
    const wie = `grapje ${g.id}${deel === 'derde' ? ' (derde)' : ''}`;
    if (!Object.keys(s).some((q) => STAP.includes(q))) fout(`${wie}: onbekende stap ${JSON.stringify(s)}`);
    if (s.beeld && !platen[s.beeld]) fout(`${wie}: plaat ${s.beeld} bestaat niet`);
    if (s.beeld && !(s.ms > 0)) fout(`${wie}: beeld ${s.beeld} zonder ms`);
    if (s.beeld && !g.ding) fout(`${wie}: beeld ${s.beeld} zonder ding om het op te laten zien`);
    if (s.deeltjes && !DEELTJES.includes(s.deeltjes)) fout(`${wie}: deeltjes "${s.deeltjes}"`);
  }
  if (!g.geluid) let_(`grapje ${g.id} heeft geen geluid`);
  for (const zin of [g.zin, g.derde_zin]) if (zin) {
    for (const los of zin.split(/(?<=[.!?])\s+/)) {
      const t = toetsZin(los, 'dier');
      for (const q of t.fouten) fout(`zin "${los}": ${q}`);
      for (const q of t.letOp) let_(`zin "${los}": ${q}`);
    }
  }
}

// --- verstopplekken
if (j.verstop.length < 4) fout(`${j.verstop.length} verstopplekken; het moeten er minstens 4 zijn`);
for (const s of j.verstop) {
  const [x, y] = px(s.x, s.z, s.y || 0);
  if (x < 14 || x > B - 14 || y < 14 || y > H - 8) fout(`verstopplek ${s.id} ligt buiten beeld of tegen de rand`);
  if (s.achter && !ids.has(s.achter)) fout(`verstopplek ${s.id}: ding ${s.achter} bestaat niet`);
  if (!bereikt(s.x, s.z, 14)) let_(`verstopplek ${s.id} ligt ver van waar een dier kan komen`);
}

// --- omvang en vast resultaat
const kb = readdirSync(map).filter((f) => /\.(png|json)$/.test(f)).reduce((n, f) => n + statSync(`${map}/${f}`).size, 0) / 1024;
if (kb > 150 && !j.erbij) fout(`${kb.toFixed(0)} kB; het mag hoogstens 150 kB zijn`);
for (const f of readdirSync(bron).filter((q) => q.endsWith('.gd'))) {
  const t = readFileSync(`${bron}/${f}`, 'utf8');
  if (/\b(randf|randi|randomize|Time\.|RandomNumberGenerator)/.test(t)) fout(`${f}: gebruik Ruis in plaats van randf() of Time; elke keer bakken moet hetzelfde geven`);
  if (/^class_name/m.test(t)) fout(`${f}: geen class_name in een plek`);
}

for (const t of fouten) console.log(`  FOUT    ${t}`);
for (const t of letOp) console.log(`  let op  ${t}`);
console.log(`${j.id}: ${fouten.length ? `${fouten.length} fout(en)` : 'GOED'}, ${letOp.length} let op; ${kb.toFixed(0)} kB, ${j.dingen.length} dingen, ${j.grapjes.length} grapjes (${j.grapjes.filter((g) => g.derde).length} met een verrassing), ${j.verstop.length} verstopplekken`);
process.exit(fouten.length ? 1 : 0);
