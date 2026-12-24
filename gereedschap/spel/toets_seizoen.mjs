#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Keurt wat over afleveringen heen gaat: spel/verhaal/dal.json zelf, en of elke keuze later nog ergens terugkomt.
//   node gereedschap/spel/toets_seizoen.mjs [spel/verhaal]     alleen fouten (uitgang 1) en meldingen
//   ... --tabel                                                per dalwaarde: waar gekozen, en wat er in welke aflevering door verandert
// FOUT: dal.json klopt niet (vorm, tekst op AVI E4, een bladzij met een naam die er nog niet is), of twee afleveringen kiezen dezelfde waarde.
// let op: een keuze zonder zin van iemand anders in een latere aflevering, een waarde die later maar bij een van de keuzes iets doet, een kledingstuk dat nergens te krijgen
// is maar waar wel iemand iets van vindt, of een aflevering die makkelijker is dan de vorige (`niveau`). Afleveringen die er nog niet zijn tellen niet mee.
// De teksten van dal.json zijn van alle verhalen, ook van aflevering 1 tot en met 3: die worden altijd op E4 gekeurd, welk niveau een aflevering ook heeft.
import fs from 'node:fs';
import path from 'node:path';
import { toetsZin, niveauVan, NIVEAUS } from './toets_e4.mjs';
import { varianten, waarden, namenIn } from './invul.mjs';

const args = process.argv.slice(2), tabel = args.includes('--tabel'), MAP = args.find((a) => !a.startsWith('--')) || new URL('../../spel/verhaal', import.meta.url).pathname;
const dal = JSON.parse(fs.readFileSync(path.join(MAP, 'dal.json'), 'utf8')), fouten = [], letop = [];
const fout = (t) => fouten.push(t);
const afl = fs.readdirSync(MAP).map((m) => path.join(MAP, m, 'aflevering.json')).filter((f) => fs.existsSync(f)).map((f) => JSON.parse(fs.readFileSync(f, 'utf8'))).filter((a) => !a.proef).sort((a, b) => a.nummer - b.nummer);
const nummerVan = (id) => afl.find((a) => a.id === id)?.nummer ?? (+/\d+$/.exec(id)?.[0] || 99);

// ---- dal.json zelf
if (Object.keys(dal.waarden).length !== 27) fout(`dal.json: ${Object.keys(dal.waarden).length} waarden, SEIZOEN telt er 27`);
for (const [n, d] of Object.entries(dal.waarden)) {
  if (!/^[a-z0-9]+$/.test(n)) fout(`dal ${n}: een naam is a-z en 0-9`);
  if (!(d.van >= 1 && d.van <= 6)) fout(`dal ${n}: van ${d.van}`);
  if ([d.uit, d.delen, d.vorm].filter((x) => x).length !== 1) fout(`dal ${n}: precies een van uit, delen en vorm`);
  if (d.gewoon === '' ? !['dader', 'lid'].includes(n) : !(d.vorm ? /^[lmh]{5}$/.test(d.gewoon) : (d.uit || waarden(dal, n)).includes(d.gewoon))) fout(`dal ${n}: gewoon "${d.gewoon}" kan niet`);
  for (const w of d.delen?.flatMap((x) => Object.keys(x)) || []) if (/[_.]/.test(w)) fout(`dal ${n}: deel ${w} heeft een streepje of punt`);
  if (d.uit) for (const w of Object.keys(d.tekst || {})) if (!d.uit.includes(w)) fout(`dal ${n}: tekst voor ${w}, die waarde is er niet`);
}
const ids = new Set();
function zin(id, t, rol, tot) {
  if (ids.has(id)) fout(`dal.json: dubbel zin-id ${id}`); ids.add(id);
  for (const n of namenIn(t)) if (!dal.waarden[n]) fout(`${id}: {${n}} staat niet in dal.json`); else if (dal.waarden[n].van > tot) fout(`${id}: {${n}} is er pas na aflevering ${dal.waarden[n].van}`);
  for (const v of varianten(t, dal)) { const r = toetsZin(v.tekst, rol); if (!r.goed) fout(`${id} "${v.tekst}": ${r.fouten.join('; ')}`); }
}
function zinnen(l, waar, rol, tot) {
  for (const z of l) if (Array.isArray(z)) zin(z[0], z.at(rol === 'kind' ? 1 : 3), rol, tot); else {
    const n = String(z.per).replace(/^dal\./, ''), kan = waarden(dal, n);
    if (!kan) { fout(`${waar}: per ${z.per}`); continue; }
    for (const w of kan) if (!z[w] && !z.anders) fout(`${waar}: per ${z.per} mist ${w || '"niets gekozen": zet er "anders" bij'}`);
    for (const [k, y] of Object.entries(z)) if (k !== 'per') { if (k !== 'anders' && !kan.includes(k)) fout(`${waar}: per ${z.per} kent ${k} niet`); zinnen(y, waar, rol, tot); }
  }
}
for (const b of dal.bladen) zinnen(b.zinnen, `bladzij ${b.afl}`, 'kind', nummerVan(b.afl));
if (dal.laatste) zinnen(dal.laatste.zinnen, 'laatste bladzij', 'kind', nummerVan(dal.laatste.afl));
for (const r of dal.regels) zin(r.id, r.tekst, 'dier', 0);
for (const s of dal.stenen) s.regels.forEach((t, i) => zin(`${s.id}_${i + 1}`, i < s.regels.length - 1 ? t : `${t} ${s.woord}.`, 'kind', 0));
for (const [w, [id, t]] of Object.entries(dal.letters?.zinnen || {})) { zin(id, t, 'dier', 0); const er = dal.letters.van.map((x) => x.letters).join(''); if ([...w].some((c) => [...w].filter((x) => x === c).length > [...er].filter((x) => x === c).length)) fout(`letters: ${w} is niet te leggen met ${er}`); }
for (const [f, l] of Object.entries(dal.kleedpraat || {})) for (const r of l) zinnen(r.zeg, `kleedpraat ${f}`, 'dier', 0);
// Wat blijft geldt in elke latere aflevering: een vlag van de aflevering waarin het kwam bestaat daar niet, en `van` zegt vanaf wanneer.
const vlaggen = (v) => (typeof v === 'string' ? [v] : !Array.isArray(v) ? [] : ['niet', 'en', 'of', 'min'].includes(v[0]) ? v.slice(1).flatMap(vlaggen) : []);
const blijft = [...Object.entries(dal.erbij || {}).flatMap(([p, e]) => ['dingen', 'grapjes', 'uitgangen'].flatMap((k) => (e[k] || []).map((x) => [`erbij ${p}/${x.id}`, x]))), ...(dal.toestanden || []).map((t) => [`toestand ${t.ding}`, t]),
  ...Object.entries(dal.kleedpraat || {}).flatMap(([f, l]) => l.map((r) => [`kleedpraat ${f}`, r]))];
for (const [wat, x] of blijft) {
  for (const v of vlaggen(x.als)) fout(`dal.json, ${wat}: vlag ${v} is van een aflevering; zet het daar in \`json wereld erbij\`, en hier met "van"`);
  if (!(x.van >= 2 && x.van <= 6) || x.tot < x.van) fout(`dal.json, ${wat}: van ${x.van}${x.tot ? ` tot ${x.tot}` : ''}`);
}

// ---- waar komt elke keuze vandaan, en waar komt hij terug?
const gekozen = {}, terug = {};                            // naam -> [aflevering]; naam -> {nummer: [{soort, wie, waarden}]}
const bij = (n, a, x) => { const k = n.split('.')[0]; ((terug[k] ??= {})[a.nummer] ??= []).push(x); };
const alleDal = (v, f) => { if (Array.isArray(v)) { if (v[0] === 'dal' && typeof v[1] === 'string') f(v[1], v[2]); else v.forEach((x) => alleDal(x, f)); } };
for (const a of afl) {
  (function loop(x, wie, waar) {
    if (typeof x === 'string') { for (const n of namenIn(x)) bij(n, a, { soort: 'naam', wie }); return; }
    if (Array.isArray(x)) {
      if (Array.isArray(x[0])) for (const g of x) if (g?.[0] === 'dal') (gekozen[g[1].split('.')[0]] ??= new Set()).add(a.nummer);
      if (x[0] === 'wijsje') bij('wijsje', a, { soort: 'naam', wie: x[1] });                     // het wijsje van het kind klinkt: dat is wat ervan terugkomt
      const zinnetje = x.length >= 4 && a.figuren[x[1]] && typeof x[3] === 'string';
      if (x[0] === 'als') alleDal([x[1]], (n, w) => bij(n, a, { soort: 'zin', wie, w }));
      x.forEach((y) => loop(y, zinnetje ? x[1] : wie, waar)); return;
    }
    if (!x || typeof x !== 'object') return;
    if (typeof x.per === 'string' && x.per.startsWith('dal.')) for (const [k, l] of Object.entries(x)) if (k !== 'per') bij(x.per.slice(4), a, { soort: 'zin', wie: l?.[0]?.[1] || '', w: k });
    if (x.als !== undefined) alleDal([x.als], (n, w) => bij(n, a, { soort: x.dan?.some?.((g) => ['zeg', 'lees', 'kijk'].includes(g[0])) ? 'zin' : waar, wie: x.figuur || wie, w }));
    if (x.kleur?.startsWith?.('dal.')) bij(x.kleur.slice(4), a, { soort: 'tijd' });
    for (const [k, y] of Object.entries(x)) if (k !== 'als') loop(y, wie, { wonen: 'bewoner', erbij: 'ding', toestanden: 'ding', dracht: 'dracht', gesprekken: 'zin', kleedpraat: 'zin', gesprekjes: 'zin', aankomst: 'aankomst' }[k] || waar);
  })(a, '', 'ding');
  for (const s of Object.values(a.spelen || {})) for (const n of s.geeft || []) (gekozen[n.split('.')[0]] ??= new Set()).add(a.nummer);
}
for (const [p, e] of [...Object.entries(dal.erbij || {}), ...(dal.toestanden || []).map((t) => [t.ding, t])]) JSON.stringify(e, (k, v) => { if (typeof v === 'string') for (const n of namenIn(v)) ((terug[n] ??= {}).dal ??= []).push({ soort: `ding op ${p}` }); if (Array.isArray(v) && v[0] === 'dal') ((terug[v[1].split('.')[0]] ??= {}).dal ??= []).push({ soort: `ding op ${p}`, w: v[2] }); return v; });
const er = new Set(afl.map((a) => a.nummer));
for (const [n, d] of Object.entries(dal.waarden)) {
  const waar = [...(gekozen[n] || [])], later = Object.entries(terug[n] || {}).filter(([k]) => +k > d.van);
  if (n !== 'dader' && n !== 'lid') {
    for (const w of waar) if (w !== d.van) fout(`dal ${n}: gekozen in aflevering ${w}, dal.json zegt ${d.van}`);
    if (er.has(d.van) && !waar.length) letop.push(`dal ${n}: aflevering ${d.van} is er, maar daar valt niets te kiezen`);
  }
  if (afl.some((a) => a.nummer > d.van)) {
    if (!later.some(([, l]) => l.some((x) => ['zin', 'naam'].includes(x.soort)))) letop.push(`dal ${n}: niemand zegt er later nog iets over`);
    const w = new Set(later.flatMap(([, l]) => l.map((x) => x.w)).filter((x) => x));
    if (d.uit?.length > 1 && w.size === 1 && !w.has('anders') && !later.some(([, l]) => l.some((x) => x.soort === 'naam'))) letop.push(`dal ${n}: later gebeurt er alleen iets bij "${[...w][0]}"`);
  }
}
// het jaar groeit mee met het kind: een latere aflevering is nooit makkelijker
for (const [i, a] of afl.entries()) if (!NIVEAUS.includes(niveauVan(a))) fout(`${a.id}: niveau ${a.niveau} bestaat niet`); else if (i && NIVEAUS.indexOf(niveauVan(a)) < NIVEAUS.indexOf(niveauVan(afl[i - 1]))) letop.push(`${a.id} is ${niveauVan(a)} en de aflevering ervoor ${niveauVan(afl[i - 1])}: het jaar hoort mee te groeien`);
const krijg = new Set(['halsdoek', 'reistas', 'knapzak']), genoemd = new Map();
for (const a of afl) (function loop(x) { if (Array.isArray(x)) { if (Array.isArray(x[0])) for (const g of x) if (g?.[0] === 'kleed') krijg.add(g[1].split('/')[0]); if (x[0] === 'draagt') genoemd.set(x[2].split('/')[0], a.id); x.forEach(loop); } else if (x && typeof x === 'object') Object.values(x).forEach(loop); })(a);
for (const [s, a] of genoemd) if (!krijg.has(s)) letop.push(`kleren: ${a} zegt iets over ${s}, maar dat is nergens te krijgen`);

if (tabel) for (const [n, d] of Object.entries(dal.waarden)) {
  console.log(`${n.padEnd(8)} gekozen in ${[...(gekozen[n] || [])].join(', ') || '-'} (van ${d.van}); gewoon ${d.gewoon || 'niemand'}`);
  for (const [k, l] of Object.entries(terug[n] || {})) { const s = {}; for (const x of l) { const h = [x.soort, x.wie && `van ${x.wie}`].filter((y) => y).join(' '); s[h] = (s[h] || new Set()).add(x.w || ''); } console.log(`   ${k === 'dal' ? 'altijd' : `afl. ${k}`}: ${Object.entries(s).map(([h, w]) => { const l2 = [...w].filter((y) => y); return h + (l2.length ? ` (${l2.join('/')})` : ''); }).join('; ')}`); }
}
if (tabel) console.log(`niveau   ${afl.map((a) => `${a.nummer} ${niveauVan(a)}`).join(', ')}`);
for (const l of letop) console.log('let op: ' + l);
for (const f of fouten) console.log('FOUT: ' + f);
console.log(fouten.length ? `NIET GOED: ${fouten.length} fouten` : `GOED: het dal klopt over ${afl.length} ${afl.length === 1 ? 'aflevering' : 'afleveringen'}; ${letop.length} keer let op`);
process.exit(fouten.length ? 1 : 0);
