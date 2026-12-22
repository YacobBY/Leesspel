#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Leest een aflevering na op tekst en samenhang (niet op oplosbaarheid: dat doet toets_puzzels.js).
//   node toets_inhoud.mjs [aflevering.json] [--plekken ../../spel/plekken] [--beeld ../../spel/beeld] [--stemmen <map>] [--lijst]
//   --lijst: per regel `zin-id <tab> stem <tab> tekst`, voor de stemmenmaker: alle dierzinnen, alle kindzinnen (stem van het
//   maatje: hulp op een woord en de zin bij tikken) en met --plekken ook de zinnen van de klikgrapjes (id <plek>_<grapje>, en
//   <plek>_<grapje>_derde voor de verrassing bij elke derde tik). Die zinnen gaan met --plekken ook langs de E4-toets.
// Fout (uitgang 1): een zin die niet door toets_e4.mjs komt, twee keuzes in een knoop die het oor niet uit elkaar houdt, een
// dubbel zin-id, een verwijzing naar iets dat niet bestaat. Met --plekken ook: plek, ding, staplek en uitgang bestaan in het
// gebakken beeld. Met --beeld: de platen van figuren, spelers, portretten en voorwerpen staan in de gedeelde atlassen. Met --stemmen: welke dierzinnen nog geen geluidsbestand hebben (een melding, geen fout).
import fs from 'node:fs';
import { toetsZin, toetsRonde, toetsTekst } from './toets_e4.mjs';

// Kunnen twee voorwaarden nooit tegelijk kloppen? Kijkt naar wat er in elk geval moet gelden: twee waarden van een loting, of een vlag en juist niet die vlag.
const moet = (v) => (Array.isArray(v) && v[0] === 'en' ? v.slice(1).flatMap(moet) : v == null ? [] : [v]);
function nietSamen(v, w) {
  const zelfde = (a, b) => JSON.stringify(a) === JSON.stringify(b), niet = (a, b) => Array.isArray(a) && a[0] === 'niet' && zelfde(a[1], b);
  return moet(v).some((a) => moet(w).some((b) => niet(a, b) || niet(b, a) || (a[0] === 'lot' && b[0] === 'lot' && a[1] === b[1] && a[2] !== b[2])));
}

const args = process.argv.slice(2);
const neem = (n) => { const i = args.indexOf(n); return i < 0 ? null : args.splice(i, 2)[1]; };
const plekmap = neem('--plekken'), stemmap = neem('--stemmen'), beeldmap = neem('--beeld'), lijst = args.includes('--lijst');
const SOORTEN = ['bord', 'brief', 'steen', 'koek', 'vlag', 'lied', 'korf'];       // beeld/leesding.png heeft ze voor een, twee en drie regels
const GEVOLGEN = ['zet', 'wis', 'geef', 'neem', 'zeg', 'kijk', 'gesprek', 'lees', 'ga', 'hint', 'geluid', 'grapje', 'wacht', 'waai', 'beeld'];
const afl = JSON.parse(fs.readFileSync(args.find((a) => !a.startsWith('--')) || new URL('../../spel/verhaal/aflevering1/aflevering.json', import.meta.url), 'utf8'));
const fouten = [], letOp = [], dier = [], kind = [], kijk = [], hint = [], ids = new Map();
const fout = (t) => fouten.push(t);
const alle = new Set(afl.wereld.wegen.flat()), mee = new Set([...afl.wereld.plekken, ...afl.wereld.uitstapjes]);

function id(i, tekst) { if (ids.has(i) && ids.get(i) !== tekst) fout(`dubbel zin-id ${i}`); ids.set(i, tekst); if (!/^[a-z0-9_]+$/.test(i)) fout(`zin-id met vreemde tekens: ${i}`); }
// een lijst dierzinnen; {per: naam, waarde: [...]} telt elke variant
function dz(l, bak, waar) {
  for (const z of l || []) {
    if (Array.isArray(z)) {
      const [i, wie, gevoel, tekst] = z;
      id(i, tekst);
      if (!afl.figuren[wie]) fout(`${i}: figuur ${wie} bestaat niet`);
      if (!['neutraal', 'blij', 'sip', 'schrik', 'denkt', 'lacht'].includes(gevoel)) fout(`${i}: gevoel ${gevoel} bestaat niet`);
      const r = toetsZin(tekst, 'dier');
      if (!r.goed) fout(`${i} "${tekst}": ${r.fouten.join('; ')}`);
      for (const o of r.letOp) if (!o.startsWith('dit zijn twee zinnen')) letOp.push(`${i} "${tekst}": ${o}`);   // een ballon mag twee korte zinnen hebben
      if (!bak.some((z) => z.id === i)) bak.push({ id: i, wie, tekst });
    } else {
      const bron = z.per;
      const waarden = bron === 'speler' ? afl.spelers.map((x) => x.id) : (afl.lotingen.find((x) => x.id === bron) || {}).uit || (afl.afgeleid[bron] || []).map((x) => x[0]);
      if (!waarden.length) fout(`${waar}: per "${bron}" is geen loting en geen afgeleide waarde`);
      for (const w of waarden) if (!z[w] && !z.anders) fout(`${waar}: per ${bron} mist de waarde ${w}`);
      for (const [k, v] of Object.entries(z)) if (k !== 'per') { if (k !== 'anders' && !waarden.includes(k)) fout(`${waar}: per ${bron} kent ${k} niet`); dz(v, bak, waar); }
    }
  }
}
function kz(i, tekst) {
  id(i, tekst);
  const r = toetsZin(tekst, 'kind');
  if (!r.goed) fout(`${i} "${tekst}": ${r.fouten.join('; ')}`);
  for (const o of r.letOp) letOp.push(`${i} "${tekst}": ${o}`);
  kind.push({ id: i, tekst });
}
const gevolgen = (l, waar) => {
  for (const g of l || []) {
    if (g[0] === 'zeg' || g[0] === 'kijk') dz(g.slice(1), kijk, waar);
    if (g[0] === 'lees' && !afl.leesdingen[g[1]]) fout(`${waar}: leesding ${g[1]} bestaat niet`);
    if (g[0] === 'gesprek' && !afl.gesprekken[g[1]]) fout(`${waar}: gesprek ${g[1]} bestaat niet`);
    if (['geef', 'neem'].includes(g[0]) && !afl.voorwerpen[g[1]]) fout(`${waar}: voorwerp ${g[1]} bestaat niet`);
    if (!GEVOLGEN.includes(g[0])) fout(`${waar}: onbekend gevolg ${g[0]}`);
    if (g[0] === 'ga' && !mee.has(g[1])) fout(`${waar}: ga naar ${g[1]}, die plek doet niet mee`);
  }
};

for (const [gid, g] of Object.entries(afl.gesprekken)) {
  if (!afl.figuren[g.met]) fout(`gesprek ${gid}: figuur ${g.met} bestaat niet`);
  for (const s of g.start) if (!g.knopen[s.naar]) fout(`gesprek ${gid}: beginknoop ${s.naar} bestaat niet`);
  if (g.start[g.start.length - 1].als) fout(`gesprek ${gid}: de laatste beginregel moet altijd kloppen`);
  for (const r of g.geef || []) { if (!g.knopen[r.naar]) fout(`gesprek ${gid}: geef naar ${r.naar}`); if (!afl.voorwerpen[r.met]) fout(`gesprek ${gid}: geef met ${r.met}`); }
  for (const s of g.start) if (s.eens && (g.knopen[s.naar]?.dan || []).length) fout(`gesprek ${gid}: de beginknoop ${s.naar} heeft eens en mag dus geen gevolgen hebben`);
  for (const [kn, k] of Object.entries(g.knopen)) {
    const waar = `${gid}.${kn}`;
    dz(k.zeg, dier, waar);
    gevolgen(k.dan, waar);
    if (k.naar && k.naar !== 'einde' && !g.knopen[k.naar]) fout(`${waar}: naar ${k.naar} bestaat niet`);
    if (!k.kies && !k.naar) fout(`${waar}: geen keuzes en geen naar`);
    const teksten = new Map();
    for (const c of k.kies || []) {
      kz(c.zin[0], c.zin[1]);
      dz(c.zeg, dier, waar);
      gevolgen(c.dan, waar);
      if (c.naar && c.naar !== 'einde' && !g.knopen[c.naar]) fout(`${waar}.${c.id}: naar ${c.naar} bestaat niet`);
      if (c.eens && (c.naar || (c.dan || []).some((x) => ['lees', 'gesprek', 'ga', 'geef', 'neem'].includes(x[0])))) fout(`${waar}.${c.id}: een keuze met eens geeft alleen tekst (geen naar, lees, gesprek, ga, geef of neem)`);
      teksten.set(c.zin[1], (teksten.get(c.zin[1]) || []).concat(c.id));
    }
    // Elke twee keuzes van een knoop kunnen samen in beeld staan, behalve twee met dezelfde tekst (varianten per loting) en twee waarvan de voorwaarden botsen.
    const uniek = [...teksten.keys()], alsVan = (t) => k.kies.filter((c) => c.zin[1] === t).map((c) => c.als);
    for (let i = 0; i < uniek.length; i++) for (let j = i + 1; j < uniek.length; j++) {
      if (alsVan(uniek[i]).every((v) => alsVan(uniek[j]).every((w) => nietSamen(v, w)))) continue;
      const r = toetsRonde([uniek[i], uniek[j]]);
      if (!r.goed) fout(`${waar}: "${uniek[i]}" en "${uniek[j]}": ${r.fouten.map((f) => f.replace(/zin \d en \d /, '')).join('; ')}`);
    }
    if ((k.kies || []).length > 1 && !(k.kies || []).some((c) => c.sluit) && !(k.kies || []).some((c) => c.naar)) fout(`${waar}: geen keuze die het gesprek verder brengt of sluit`);
  }
}
for (const [lid, l] of Object.entries(afl.leesdingen)) {
  for (const [i, t] of l.regels) kz(i, t);
  dz(l.voor, kijk, lid); dz(l.na, kijk, lid); gevolgen(l.dan, lid);
}
for (const [sl, d] of Object.entries(afl.dingen)) {
  dz(d.kijk, kijk, sl);
  for (const r of d.doe || []) { gevolgen(r.dan, sl); if (r.met && !afl.voorwerpen[r.met]) fout(`${sl}: voorwerp ${r.met} bestaat niet`); }
  if (!d.kijk && !(d.doe || []).some((r) => !r.met && !r.als)) fout(`${sl}: een tik doet soms niets (geen kijk en geen regel zonder voorwaarde)`);
}
for (const [v, d] of Object.entries(afl.voorwerpen)) { dz(d.kijk, kijk, v); dz(d.pak, kijk, v); gevolgen(d.doe, v); if (!d.kijk && !d.doe) fout(`voorwerp ${v}: geen kijk en geen doe`); }
for (const h of afl.hints) { dz(h.zeg, hint, 'hint ' + h.id); if (h.zeg.length !== 3) fout(`hint ${h.id}: drie treden`); }
if (afl.hints[afl.hints.length - 1].als) fout('de laatste hint moet altijd kloppen');
for (const [n, l] of Object.entries(afl.vast)) dz(l, kijk, 'vast ' + n);
const los = [];
for (const d of afl.doelen) los.push(d.tekst);
for (const s of afl.sporen) los.push(...Object.values(s.tekst));
for (const f of Object.values(afl.figuren)) if (f.gesprek && !afl.gesprekken[f.gesprek]) fout(`figuur ${f.naam}: gesprek ${f.gesprek} bestaat niet`);
if (!Object.values(afl.figuren).some((f) => f.volgt && f.gesprek)) fout('geen maatje: een figuur met volgt en gesprek');
const leesregels = new Map(Object.values(afl.leesdingen).flatMap((l) => l.regels.map(([i, t]) => [i, t])));
for (const r of afl.lied || []) if (leesregels.get(r.id) !== r.tekst) fout(`lied: regel ${r.id} staat zo op geen enkel leesding`);
for (const [i, t] of afl.einde.tekst) { id(i, t); los.push(t); }
for (const t of los) { const r = toetsZin(t, 'kind'); if (!r.goed) fout(`"${t}": ${r.fouten.join('; ')}`); }
// de wereld
for (const p of mee) if (!alle.has(p)) fout(`plek ${p} hangt nergens aan vast`);
for (const sl of Object.keys(afl.dingen)) if (!mee.has(sl.split('/')[0])) fout(`ding ${sl}: de plek doet niet mee`);
for (const w of afl.wonen) { if (!afl.figuren[w.figuur]) fout(`wonen: ${w.figuur}`); if (!mee.has(w.plek)) fout(`wonen: plek ${w.plek}`); if (w.gesprek && !afl.gesprekken[w.gesprek]) fout(`wonen: gesprek ${w.gesprek}`); }
for (const t of afl.toestanden) if (!mee.has(t.ding.split('/')[0])) fout(`toestand ${t.ding}: de plek doet niet mee`);
for (const [i, l] of Object.entries(afl.leesdingen)) if (!SOORTEN.includes(l.soort)) fout(`leesding ${i}: soort ${l.soort} bestaat niet`); else if (l.regels.length > 3) fout(`leesding ${i}: hoogstens drie regels`);

if (plekmap) {
  for (const p of mee) {
    const f = `${plekmap}/${p}/plek.json`;
    if (!fs.existsSync(f)) { letOp.push(`plek ${p} is nog niet gebakken`); continue; }
    const j = JSON.parse(fs.readFileSync(f, 'utf8')), dingIds = new Set((j.dingen || []).map((d) => d.id)), buren = new Set((j.uitgangen || []).map((u) => u.naar));
    for (const [a, b] of afl.wereld.wegen) for (const [x, y] of [[a, b], [b, a]]) if (x === p && !buren.has(y)) fout(`plek ${p}: geen uitgang naar ${y}`);
    for (const sl of Object.keys(afl.dingen)) if (sl.startsWith(p + '/') && !dingIds.has(sl.split('/')[1])) fout(`plek ${p}: ding ${sl.split('/')[1]} ontbreekt in plek.json`);
    for (const t of afl.toestanden) if (t.ding.startsWith(p + '/') && !dingIds.has(t.ding.split('/')[1])) fout(`plek ${p}: ding ${t.ding.split('/')[1]} (toestand) ontbreekt`);
    for (const w of afl.wonen) if (w.plek === p && !(j.staan || {})[w.staplek] && w.x === undefined) fout(`plek ${p}: staplek ${w.staplek} ontbreekt`);
    for (const s of ['speler', 'maatje']) if (!(j.staan || {})[s]) fout(`plek ${p}: staplek ${s} ontbreekt`);
    if ((j.verstop || []).length < 4) fout(`plek ${p}: minder dan vier verstopplekken`);
  }
}
if (plekmap) {
  // de toestanden: een plaat <beeld>, of bij een lusje <beeld>#0
  for (const t of afl.toestanden) {
    const [p, d] = t.ding.split('/'), f = `${plekmap}/${p}/dingen.json`;
    if (!fs.existsSync(f)) continue;
    const platen = JSON.parse(fs.readFileSync(f, 'utf8')).platen || {};
    if (!platen[t.beeld] && !platen[t.beeld + '#0']) fout(`plek ${p}: ding ${d} mist de plaat ${t.beeld}${t.lus ? '#0' : ''}`);
  }
}
if (beeldmap) {
  const kaart = `${beeldmap}/kaart.json`;
  if (fs.existsSync(kaart)) { const k = JSON.parse(fs.readFileSync(kaart, 'utf8')).plekken; for (const p of alle) if (!k[p]) fout(`kaart.json: ${p} heeft geen plaats`); }
  const atlas = (n) => (fs.existsSync(`${beeldmap}/${n}.json`) ? JSON.parse(fs.readFileSync(`${beeldmap}/${n}.json`, 'utf8')).platen || {} : null);
  const eigen = (map, naam) => [naam.split('/')[0], naam.split(/[@/]/)[0]].some((wie) => (atlas(`${map}/${wie}`) || {})[naam]);      // elk dier in een pak heeft een eigen vel
  const dieren = atlas('dieren'), portretten = {}, gemeen = atlas('gemeen');
  if (!dieren) letOp.push('beeld/dieren.json is er nog niet');
  else for (const f of [...Object.values(afl.figuren), ...afl.spelers]) if (!dieren[`${f.plaat}/rust/0`] && !eigen('dieren', `${f.plaat}/rust/0`)) fout(`dieren.json mist ${f.plaat}/rust/0`);
  for (const f of Object.values(afl.figuren)) for (const g of ['neutraal', 'blij', 'sip', 'schrik']) if (!portretten[`${f.portret}/${g}/0`] && !eigen('portretten', `${f.portret}/${g}/0`)) fout(`portretten.json mist ${f.portret}/${g}/0`);
  if (!gemeen) letOp.push('beeld/gemeen.json is er nog niet');
  else {
    for (const v of [...Object.entries(afl.voorwerpen).map(([id, d]) => d.plaat || id), 'lint']) for (const n of [v, 'tas/' + v]) if (!gemeen[n]) fout(`gemeen.json mist ${n}`);
    for (const s of afl.sporen) for (const n of Object.values(s.plaat || {})) if (!gemeen[n]) fout(`gemeen.json mist ${n}`);
  }
}
const maatje = (Object.entries(afl.figuren).find(([, f]) => f.volgt) || ['komma'])[0], grap = [];
if (plekmap) for (const p of mee) {
  const f = `${plekmap}/${p}/plek.json`;
  if (!fs.existsSync(f)) continue;
  const j = JSON.parse(fs.readFileSync(f, 'utf8'));
  for (const g of j.grapjes || []) {
    for (const [veld, staart] of [['zin', ''], ['derde_zin', '_derde']]) if (g[veld]) {
      const i = `${p}_${g.id}${staart}`;
      grap.push({ id: i, wie: maatje, tekst: g[veld] });
      id(i, g[veld]);
      const r = toetsZin(g[veld], 'dier');
      if (!r.goed) fout(`${i} "${g[veld]}": ${r.fouten.join('; ')}`);
    }
  }
}
// de eigenaar wil geen varkens in het spel, en het maatje zegt nooit dat iets fout ging
const VERBODEN = [[/varken|knor|\bspek\b|\bham\b|worst/i, 'geen varkens in dit spel'], [/\b(fout|probeer|helaas|mislukt)\b/i, 'het spel zegt nooit dat er iets fout ging']];
const zinnen = [...dier, ...kijk, ...hint, ...kind, ...grap, ...los.map((tekst) => ({ id: 'los', tekst }))];
for (const z of zinnen) for (const [re, waarom] of VERBODEN) if (re.test(z.tekst)) fout(`${z.id} "${z.tekst}": ${waarom}`);
for (const f of [...Object.values(afl.figuren), ...afl.spelers]) if (/varken/.test(f.dier + f.plaat)) fout(`${f.naam}: geen varkens in dit spel`);
if (stemmap) {
  const mis = [...dier, ...kijk, ...hint].filter((z) => !['ogg', 'mp3', 'wav'].some((e) => fs.existsSync(`${stemmap}/${z.id}.${e}`)));
  console.log(`stemmen: ${dier.length + kijk.length + hint.length - mis.length} van ${dier.length + kijk.length + hint.length} dierzinnen hebben geluid`);
  if (mis.length) console.log('  nog niet: ' + mis.slice(0, 8).map((z) => z.id).join(', ') + (mis.length > 8 ? ' ...' : ''));
}
if (lijst) for (const z of [...dier, ...kijk, ...hint, ...kind.map((k) => ({ ...k, wie: maatje })), ...grap]) console.log(`${z.id}\t${z.wie}\t${z.tekst}`);

const tk = toetsTekst(kind.map((z) => z.tekst)), td = toetsTekst([...dier, ...kijk, ...hint].map((z) => z.tekst));
const perFiguur = {};
for (const z of [...dier, ...kijk, ...hint]) perFiguur[z.wie] = (perFiguur[z.wie] || 0) + 1;
if (!lijst) {
  if (plekmap) console.log(`zinnen bij klikgrapjes: ${grap.length} (stem ${maatje}, id <plek>_<grapje>)`);
  console.log(`kindzinnen: ${kind.length} (${Object.values(afl.gesprekken).reduce((n, g) => n + Object.values(g.knopen).reduce((m, k) => m + (k.kies || []).length, 0), 0)} in gesprekken, ${Object.values(afl.leesdingen).reduce((n, l) => n + l.regels.length, 0)} op leesdingen)`);
  console.log(`  ${tk.woorden} woorden, ${tk.woordenPerZin.toFixed(1)} per zin, ${tk.letters.toFixed(2)} letters en ${tk.lettergrepen.toFixed(2)} lettergrepen per woord, ${tk.langProcent.toFixed(1)} % lang ${tk.opmerkingen.join('; ')}`);
  console.log(`dierzinnen: ${dier.length} in gesprekken, ${kijk.length} kijk- en reactiezinnen, ${hint.length} hintzinnen`);
  console.log(`  ${td.woorden} woorden, ${td.woordenPerZin.toFixed(1)} per zin, ${td.letters.toFixed(2)} letters en ${td.lettergrepen.toFixed(2)} lettergrepen per woord, ${td.langProcent.toFixed(1)} % lang ${td.opmerkingen.join('; ')}`);
  console.log('  per figuur: ' + Object.entries(perFiguur).map(([k, n]) => `${k} ${n}`).join(', '));
  for (const l of letOp) console.log('let op: ' + l);
  for (const f of fouten) console.log('FOUT: ' + f);
  console.log(fouten.length ? `NIET GOED: ${fouten.length} fouten` : 'GOED: alle tekst is AVI E4 en alles verwijst naar iets dat bestaat');
}
process.exit(fouten.length ? 1 : 0);
