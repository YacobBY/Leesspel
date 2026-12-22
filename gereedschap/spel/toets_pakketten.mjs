#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Keurt spel/pakketten.json: zit alles wat een aflevering noemt in het eerste pakket of in een van haar eigen pakketten, en zit niets dubbel?
//   node toets_pakketten.mjs [--spel MAP]             laatste regel: PAKKETTEN GOED of PAKKETTEN FOUT. export.sh en verhaal.sh kunnen hem draaien; hij duurt een tel
//   node toets_pakketten.mjs --schrijf                zet wat in een pakket hoort in exclude_filter van export_presets.cfg (dat doet export.sh)
//   node toets_pakketten.mjs --lijst p-afl2           de bestanden van een pakket, een per regel (daar maakt pakket.gd het van)
//   node toets_pakketten.mjs --namen                  de pakketten waar iets in zit
//   ... --af                                          alleen wat afleveringen met `"af": true` nodig hebben (de export voor het kind)
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const args = process.argv.slice(2), opt = (n) => { const i = args.indexOf(n); return i < 0 ? null : args[i + 1]; };
const SPEL = path.resolve(opt('--spel') || fileURLToPath(new URL('../../spel', import.meta.url)));
const lees = (f) => JSON.parse(fs.readFileSync(path.join(SPEL, f), 'utf8')), is = (f) => fs.existsSync(path.join(SPEL, f));
/** Wat in geen enkel pakket komt, ook niet in het eerste. */
const NOOIT = ['tests/*', 'web/*', '*.md', 'jaargetijden/index.json', 'jaargetijden/zomer.json', 'verhaal/proef2/tests/*'];

const L = lees('pakketten.json'), alles = fs.readdirSync(SPEL, { recursive: true }).map((f) => f.split(path.sep).join('/')).filter((f) => !f.startsWith('.godot') && !/\.(import|uid)$|^verhaal\/.*\.txt$/.test(f) && fs.statSync(path.join(SPEL, f)).isFile());
const vorm = (p) => new RegExp('^' + p.split('*').map((s) => s.replace(/[.+?^${}()|[\]\\]/g, '\\$&')).join('.*') + '$', 'i');      // zoals String.matchn van Godot
const open = (p) => { const m = p.match(/^(.*?)\{([^}]*)\}(.*)$/); return m ? m[2].split(',').flatMap((k) => open(m[1] + k + m[3])) : [p]; };
/** Een lijst van het geluid staat voor zichzelf en voor wat erin staat; is hij er nog niet, dan voor niets. */
const uit = (p) => { if (!p.startsWith('lijst:')) return [p]; const f = p.slice(6); return is(f) ? [f, ...(lees(f).bestanden || []).map((b) => path.posix.join(path.posix.dirname(f), b))] : []; };
const patronen = Object.fromEntries(Object.entries(L.pakketten).map(([n, l]) => [n, l.flatMap(uit).flatMap(open)]));
const inhoud = Object.fromEntries(Object.entries(patronen).map(([n, l]) => { const v = l.map(vorm); return [n, alles.filter((f) => v.some((r) => r.test(f)))]; }));

if (args.includes('--lijst')) { console.log((inhoud[opt('--lijst')] || []).join('\n')); process.exit(0); }
/** Hoort dit pakket bij een aflevering, dan alleen als die af is; `kaal` is voor een proef. */
const af = (id) => is(`verhaal/${id}/aflevering.json`) && lees(`verhaal/${id}/aflevering.json`).af === true, ALLEEN_AF = args.includes('--af');
const mee = (n) => { const van = Object.keys(L.afleveringen).filter((a) => L.afleveringen[a].includes(n)); return !ALLEEN_AF || (van.length ? van.some(af) : n !== 'kaal'); };
if (args.includes('--namen')) { console.log(Object.keys(inhoud).filter((n) => inhoud[n].length && mee(n)).join('\n')); process.exit(0); }

const fouten = [], letOp = [], fout = (t) => fouten.push(t);
const CFG = path.join(SPEL, 'export_presets.cfg'), cfg = fs.readFileSync(CFG, 'utf8');
const nieuw = cfg.replace(/^include_filter=.*$/m, 'include_filter="*.json,geluid/*.bin"').replace(/^exclude_filter=.*$/m, () => `exclude_filter="${[...NOOIT, ...Object.values(patronen).flat()].join(',')}"`);
if (args.includes('--schrijf')) { if (nieuw !== cfg) { fs.writeFileSync(CFG + '.half', nieuw); fs.renameSync(CFG + '.half', CFG); console.log('export_presets.cfg bijgewerkt'); } }
else if (nieuw !== cfg) letOp.push('exclude_filter in export_presets.cfg is van een oudere lijst; export.sh werkt hem bij');

const waar = new Map();
for (const [n, l] of Object.entries(inhoud)) for (const f of l) {
  if (waar.has(f)) fout(`${f} zit in ${waar.get(f)} en in ${n}`); else waar.set(f, n);
  if (/\.(gd|tscn|gdshader|tres)$/.test(f)) fout(`${f}: code hoort in het eerste pakket, niet in ${n}`);
}
const nooit = NOOIT.map(vorm), eerste = new Set(alles.filter((f) => !waar.has(f) && !nooit.some((r) => r.test(f))));

/** De eigen vellen van een speelvorm. */
const VORM = { praatlijn: ['lijn'], slee: ['slee', 'slee_dal', 'slee_helling', 'slee_lucht'], slapers: ['slaap'], koor: ['koor', 'kikkers'], stenen: ['stenen'] };
const G = lees('geluid/lijst.json');
/** Alle bestanden die een aflevering nodig heeft, met waarom. */
function nodig(afl, geluid) {
  const n = new Map(), bij = (f, w) => { if (!n.has(f)) n.set(f, w); };
  const klank = (naam, w) => { if (!naam) return; if (geluid.geluiden[naam]) { const k = geluid.geluiden[naam][1]; for (let i = 1; i <= k; i++) bij(`geluid/${naam}${k > 1 ? '_' + i : ''}.ogg`, w); } };
  const plekken = new Set([afl.wereld.start.plek, ...afl.wereld.plekken, ...(afl.wereld.uitstapjes || []), ...(afl.wereld.bekend || [])]);
  for (const p of plekken) {
    bij(`plekken/${p}/plek.json`, `plek ${p}`);
    if (is(`plekken/${p}`)) for (const f of fs.readdirSync(path.join(SPEL, 'plekken', p))) if (/\.(png|json)$/.test(f)) bij(`plekken/${p}/${f}`, `plek ${p}`);
    const q = geluid.plekken[p];
    if (q) { for (const s of [q.sfeer, q.windstil]) if (s) bij(`geluid/sfeer/${s}.ogg`, `sfeer van ${p}`); for (const s of [...(q.los || []), ...(q.los_stil || []), q.eigen]) klank(s, `geluid van ${p}`); }
  }
  for (const [f, q] of [...Object.entries(afl.figuren), ...afl.spelers.map((s) => [s.id, s])]) for (const [soort, plaat] of [['dieren', q.plaat], ['portretten', q.portret || q.plaat]]) if (plaat && !plaat.includes('/')) {      // met een / erin is het portret een ding (markt/hoopje)
    const eigen = `beeld/${soort}/${plaat}`;
    if (is(eigen + '.json')) for (const e of ['.json', '.png']) bij(eigen + e, `figuur ${f}`); else if (!is(`beeld/${soort}.json`) || !Object.keys(lees(`beeld/${soort}.json`).platen).some((k) => k.startsWith(plaat + '/'))) bij(eigen + '.png', `figuur ${f}`);
  }
  for (const w of afl.wonen) if (w.slaapt) bij('beeld/slaap.png', `${w.figuur} slaapt`);
  for (const [s, q] of Object.entries(afl.spelen || {})) for (const v of VORM[q.vorm] || []) bij(`beeld/${v}.png`, `spel ${s}`);
  for (const t of afl.wereld.tijd || []) if (t.jaar && t.jaar !== 'zomer') bij(`jaargetijden/${t.jaar}/`, `jaargetijde ${t.jaar}`);
  for (const [p, q] of [...Object.entries(afl.wereld.erbij || {}), ...(afl.formaat > 1 ? Object.entries(lees('verhaal/dal.json').erbij || {}) : [])]) for (const d of q.dingen || []) if (d.atlas) for (const e of ['.json', '.png']) bij(`beeld/${d.atlas}${e}`, `${d.id} op ${p}`);
  (function loop(x) {
    if (Array.isArray(x)) {
      if (x[0] === 'geluid' && typeof x[1] === 'string') klank(x[1], 'een gevolg');
      if (x[0] === 'muziek' && typeof x[1] === 'string' && x[1] && x[1] !== 'vanzelf') { const m = geluid.muziek[x[1]]; if (m) for (const d of m.delen) bij(`geluid/muziek/${x[1]}_${d}.ogg`, 'muziek'); else fout(`${afl.id}: muziek ${x[1]} bestaat niet`); }
      x.forEach(loop);
    } else if (x && typeof x === 'object') Object.values(x).forEach(loop);
  }(afl));
  return n;
}

const gebruikt = new Set();
for (const map of fs.readdirSync(path.join(SPEL, 'verhaal'))) {
  if (!is(`verhaal/${map}/aflevering.json`) || ALLEEN_AF && !af(map)) continue;
  const mijn = L.afleveringen[map] || [], afl = lees(`verhaal/${map}/aflevering.json`), geluid = structuredClone(G);
  if (!L.afleveringen[map] && !eerste.has(`verhaal/${map}/aflevering.json`)) fout(`${map}: staat niet onder "afleveringen", en zijn verhaal zit in ${waar.get(`verhaal/${map}/aflevering.json`)}`);
  for (const n of mijn) {
    if (!inhoud[n]) { fout(`${map}: pakket ${n} bestaat niet`); continue; }
    if (!inhoud[n].length) fout(`${map}: pakket ${n} is leeg`);
    const erbij = `geluid/geluid_${n.replace(/^p-/, '')}.json`;
    if (is(erbij)) for (const [k, w] of Object.entries(lees(erbij))) if (geluid[k] && typeof w === 'object') Object.assign(geluid[k], w);
  }
  const heeft = (f) => (f.endsWith('/') ? [...waar].some(([g, n]) => g.startsWith(f) && mijn.includes(n)) : eerste.has(f) || mijn.includes(waar.get(f)));
  for (const [f, w] of nodig(afl, geluid)) {
    if (!heeft(f)) fout(`${map}: ${f} (${w}) ${waar.has(f) ? `zit in ${waar.get(f)}` : 'is er niet'}; haar pakketten: ${mijn.join(', ') || 'geen'}`);
    if (!mijn.length) gebruikt.add(f); else if (/^beeld\/\w+\.png$/.test(f) && !/\/(gemeen|leven|leesding)\.png$/.test(f) && eerste.has(f)) letOp.push(`${f} zit in het eerste pakket, en alleen ${map} gebruikt hem: zet hem in pakketten.json`);
  }
}
// Zwaar beeld en geluid in het eerste pakket dat alleen een latere aflevering nodig heeft: dat maakt het eerste bezoek groter voor niets.
const VAST = /^geluid\/(sfeer\/(nacht|weide|bos|wind)|muziek\/(titel|feest)_.)\.ogg$|^beeld\/portretten\/muis@bloot/;
const over = [...eerste].filter((f) => /^(plekken\/\w+\/.*\.png|beeld\/(dieren|portretten)\/.*\.png|geluid\/(sfeer|muziek)\/.*\.ogg)$/.test(f) && !gebruikt.has(f) && !VAST.test(f));
if (over.length) letOp.push(`in het eerste pakket, maar aflevering 1 gebruikt het niet: ${over.join(', ')}`);

for (const t of letOp) console.log('LET OP  ' + t);
for (const t of fouten.slice(0, 30)) console.log('FOUT  ' + t);
console.log(fouten.length ? `PAKKETTEN FOUT: ${fouten.length}` : `PAKKETTEN GOED: ${Object.entries(inhoud).filter(([, l]) => l.length).map(([n, l]) => `${n} ${l.length}`).join(', ')}`);
process.exit(fouten.length ? 1 : 0);
