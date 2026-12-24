#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Keurt spel/pakketten.json: zit alles wat een aflevering noemt in het eerste pakket of in een van haar eigen pakketten, en zit niets dubbel?
// De code van een speelvorm zit in het pakket onder "vormen": wijst er niets naar code die er dan nog niet is?
//   node toets_pakketten.mjs [--spel MAP]             laatste regel: PAKKETTEN GOED of PAKKETTEN FOUT. export.sh en verhaal.sh kunnen hem draaien; hij duurt een tel
//   node toets_pakketten.mjs --schrijf                zet wat in een pakket hoort in exclude_filter van export_presets.cfg (dat doet export.sh)
//   node toets_pakketten.mjs --lijst p-afl2           de bestanden van een pakket, een per regel (daar maakt pakket.gd het van)
//   node toets_pakketten.mjs --lijsten MAP            hetzelfde voor elk pakket waar iets in zit, als MAP/<pakket>.lijst; zegt hoe ze heten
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
const patronen = Object.fromEntries(Object.entries(L.pakketten).map(([n, l]) => [n, l.flatMap(uit).flatMap(open)])), fouten = [], letOp = [], fout = (t) => fouten.push(t);

// ---- De speelvormen: alles onder schermen/<vorm>/ gaat naar het pakket van die vorm, op los.json na: daaruit weet het eerste pakket welke losse spelletjes er zijn.
const VORMEN = L.vormen || {}, vanVorm = (v) => alles.filter((f) => f.startsWith(`schermen/${v}/`) && !f.endsWith('/los.json'));
/** De eigen vellen van een speelvorm: beeld/<vorm>*.png, en wat er onder `beeld` staat. */
const VEL = {};
for (const [v, q] of Object.entries(VORMEN)) {
  if (!patronen[q.pakket]) { fout(`vormen: ${v} wil in ${q.pakket}, en dat pakket is er niet`); continue; }
  const mijn = vanVorm(v); VEL[v] = [...alles.map((f) => new RegExp(`^beeld/(${v}\\w*)\\.png$`).exec(f)?.[1]).filter((f) => f), ...(q.beeld || [])];
  if (!mijn.length) letOp.push(`vormen: ${v} heeft nog geen code in schermen/${v}/`);
  patronen[q.pakket].push(...(is(`schermen/${v}/los.json`) ? mijn : [`schermen/${v}/*`]));
}
const STEM = /^verhaal\/([^/]+)\/stemmen\/([^/]+)\.ogg$/;
const inhoud = Object.fromEntries(Object.entries(patronen).map(([n, l]) => { const v = l.map(vorm); return [n, alles.filter((f) => !STEM.test(f) && v.some((r) => r.test(f)))]; }));

// ---- De gewone stem: verhaal/<id>/stemmen/<zin-id>[.<gekozen naam>].ogg. Een pakket per plek, en alleen kern/stemmen.gd haalt ze op, als de schakelaar aan staat:
//   stem-<id>-begin      het begin, wie er op de eerste plek woont, de vaste zinnen        stem-<id>-<plek>   wat daar gezegd wordt
//   stem-<id>-onderweg   wat bij geen plek hoort, of bij meer dan een                       stem-hallo         een zin om te laten horen hoe het klinkt
// Een opname gaat alleen mee als haar tekst (gereedschap/stemmen/gemaakt/<id>.json) nog die van het verhaal is, en als die zin er maar een heeft.
/** zin-id -> {tekst: Set, plek: Set} */
function gezegd(afl) {
  const uit = new Map(), start = afl.wereld.start.plek, dal = afl.formaat > 1 ? lees('verhaal/dal.json') : {};
  const bij = (id, tekst, plek) => { if (!uit.has(id)) uit.set(id, { tekst: new Set(), plek: new Set() }); uit.get(id).tekst.add(tekst); uit.get(id).plek.add(plek === start ? 'begin' : plek); };
  const loop = (x, plek) => {
    if (Array.isArray(x)) {
      if (x.length >= 4 && afl.figuren[x[1]] && typeof x[3] === 'string') bij(x[0], x[3], plek);
      else if (x.length === 2 && x.every((q) => typeof q === 'string')) bij(x[0], x[1], plek);
      else for (const y of x) loop(y, plek);
    } else if (x && typeof x === 'object') for (const y of Object.values(x)) loop(y, typeof x.plek === 'string' ? x.plek : plek);
  };
  const waar = (g) => {                                                  // iemand met een vast adres hoort daar, ook als hij later nog ergens anders komt
    const w = afl.wonen.filter((q) => q.gesprek === g), vast = new Set(w.filter((q) => !q.als).map((q) => q.plek)), p = vast.size ? vast : new Set(w.map((q) => q.plek));
    return p.size === 1 ? [...p][0] : 'onderweg';
  };
  const eerst = new Set((afl.wereld.start.dan || []).filter((d) => d[0] === 'gesprek').map((d) => d[1]));
  const { gesprekken, dingen, spelen = {}, vast, wereld, ...rest } = afl;
  for (const [g, q] of Object.entries(gesprekken)) loop(q, eerst.has(g) ? 'begin' : waar(g));
  for (const [d, q] of Object.entries(dingen)) loop(q, d.includes('/') ? d.split('/')[0] : 'onderweg');
  for (const q of Object.values(spelen)) loop(q, [q.in?.plek, q.in?.achter].find((p) => is(`plekken/${p}/plek.json`)) || 'onderweg');
  loop(vast, 'begin'); loop(rest, 'onderweg'); loop(wereld, 'onderweg');      // in `wereld` staat wat er bij een dichte weg gezegd wordt
  const nu = (x) => !(x.van > afl.nummer) && !(x.tot < afl.nummer);
  for (const p of new Set([start, ...wereld.plekken, ...(wereld.uitstapjes || []), ...(wereld.bekend || [])])) {
    const plek = is(`plekken/${p}/plek.json`) ? lees(`plekken/${p}/plek.json`) : {}, g = [...(plek.grapjes || []), ...[dal.erbij, wereld.erbij].flatMap((e) => (e?.[p]?.grapjes || []).filter(nu))];
    for (const [veld, staart] of [['zin', ''], ['derde_zin', '_derde']]) for (const id of new Set(g.map((q) => q.id))) {
      let t = new Set(); for (const q of [...g.filter((k) => k.id === id), wereld.grapjes?.[`${p}/${id}`]]) if (q?.[veld] !== undefined) t = new Set([...(q.als ? t : []), q[veld]]);
      for (const x of t) if (x) bij(`${p}_${id}${staart}`, x, p);
    }
  }
  return uit;
}
for (const id of new Set(alles.map((f) => f.match(STEM)?.[1]).filter(Boolean))) {
  const afl = lees(`verhaal/${id}/aflevering.json`), overal = JSON.stringify(afl), zinnen = gezegd(afl), kaart = fileURLToPath(new URL(`../stemmen/gemaakt/${id}.json`, import.meta.url)), gemaakt = fs.existsSync(kaart) ? JSON.parse(fs.readFileSync(kaart, 'utf8')) : {}, niet = [];
  for (const f of alles) {
    const m = f.match(STEM); if (m?.[1] !== id) continue;
    const z = zinnen.get(m[2].split('.')[0]), t = z?.tekst.size === 1 ? [...z.tekst][0] : null;
    const past = t !== null && t.includes('{') === m[2].includes('.') && new RegExp('^' + t.split(/\{[^}]*\}/).map((s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('.+') + '$').test(gemaakt[m[2]]?.tekst ?? '');
    if (past) (inhoud[`stem-${id}-${z.plek.size === 1 ? [...z.plek][0] : z.plek.has('begin') ? 'begin' : 'onderweg'}`] ||= []).push(f); else niet.push(m[2]);
    if (!z && gemaakt[m[2]] && overal.includes(JSON.stringify(m[2])) && overal.includes(JSON.stringify(gemaakt[m[2]].tekst))) fout(`${id}: ${m[2]} staat in het verhaal en is ingesproken, maar gezegd() vindt hem niet: dan klinkt hij nooit`);
  }
  if (niet.length) console.error(`LET OP  ${id}: ${niet.length} opnames gaan niet mee (de zin is er niet meer, zegt iets anders, of zegt niet altijd hetzelfde): ${niet.slice(0, 8).join(' ')}${niet.length > 8 ? ' ...' : ''}`);
}
for (const id of fs.readdirSync(path.join(SPEL, 'verhaal')).filter((v) => v !== 'aflevering1' && is(`verhaal/${v}/stemmen/woord`))) {      // de woorden van aflevering 1 zijn er altijd: die haalt gereedschap/stemmen/pak.py bij een later verhaal weg
  const dubbel = fs.readdirSync(path.join(SPEL, `verhaal/${id}/stemmen/woord`)).filter((f) => f.endsWith('.ogg') && is(`verhaal/aflevering1/stemmen/woord/${f}`));
  if (dubbel.length) letOp.push(`${id}: ${dubbel.length} losse woorden zitten ook al in aflevering 1 (${(dubbel.reduce((a, f) => a + fs.statSync(path.join(SPEL, `verhaal/${id}/stemmen/woord/${f}`)).size, 0) / 1e6).toFixed(2)} MB te veel); pak.py ruimt ze op`);
}
const HALLO = 'verhaal/aflevering1/stemmen/a1_begin_a_2.ogg'; if (is(HALLO)) inhoud['stem-hallo'] = [HALLO];

if (args.includes('--lijst')) { console.log((inhoud[opt('--lijst')] || []).join('\n')); process.exit(0); }
/** Hoort dit pakket bij een aflevering, dan alleen als die af is; `kaal` is voor een proef. */
const af = (id) => is(`verhaal/${id}/aflevering.json`) && lees(`verhaal/${id}/aflevering.json`).af === true, ALLEEN_AF = args.includes('--af');
const mee = (n) => { const van = [...Object.keys(L.afleveringen).filter((a) => L.afleveringen[a].includes(n)), ...(n.match(/^stem-(.+)-/)?.slice(1) || [])]; return !ALLEEN_AF || (van.length ? van.some(af) : n !== 'kaal'); };
if (args.includes('--lijsten')) { for (const [n, l] of Object.entries(inhoud)) if (l.length && mee(n)) { fs.writeFileSync(path.join(opt('--lijsten'), n + '.lijst'), l.join('\n') + '\n'); console.log(n); } process.exit(0); }

const CFG = path.join(SPEL, 'export_presets.cfg'), cfg = fs.readFileSync(CFG, 'utf8');
const nieuw = cfg.replace(/^include_filter=.*$/m, 'include_filter="*.json,geluid/*.bin"').replace(/^exclude_filter=.*$/m, () => `exclude_filter="${[...NOOIT, ...Object.values(patronen).flat()].join(',')}"`);
if (args.includes('--schrijf')) { if (nieuw !== cfg) { fs.writeFileSync(CFG + '.half', nieuw); fs.renameSync(CFG + '.half', CFG); console.log('export_presets.cfg bijgewerkt'); } }
else if (nieuw !== cfg) letOp.push('exclude_filter in export_presets.cfg is van een oudere lijst; export.sh werkt hem bij');

/** De losse spelletjes (kern/oefening.gd): hun beeld en code zitten in p-spelletjes. Dat haalt het spel zelf op als iemand er een wil spelen, dus ook aflevering 1 mag het noemen. */
const LOS = 'p-spelletjes', waar = new Map();
for (const [n, l] of Object.entries(inhoud)) for (const f of l) if (n !== 'stem-hallo' && waar.has(f)) fout(`${f} zit in ${waar.get(f)} en in ${n}`); else waar.set(f, n);
const nooit = NOOIT.map(vorm), eerste = new Set(alles.filter((f) => !waar.has(f) && !nooit.some((r) => r.test(f))));

// ---- Code in een pakket. Die is er pas als het pakket open is, dus wat er eerder is mag er niet naar wijzen: Godot leest zo'n script dan niet in, en in een gewone export blijft dat stil.
const CODE = /\.(gd|tscn|gdshader|tres)$/, tekst = (f) => fs.readFileSync(path.join(SPEL, f), 'utf8');
/** Een script zonder commentaar, en als `woorden` waar is ook zonder teksten: dan blijven alleen namen over. */
const kaal = (s, woorden) => s.replace(/("""[\s\S]*?"""|"(?:\\[\s\S]|[^"\\])*"|'(?:\\[\s\S]|[^'\\])*')|#[^\n]*/g, (_, t) => (t && !woorden ? t : ''));
/** Welke pakketten zijn er zeker als er iets uit `n` draait? De losse spelletjes gaan ook open zonder verhaal; `kaal` (voor een proef) haalt hoofd.gd samen met de losse spelletjes op. */
const naast = (n) => { const van = Object.values(L.afleveringen).filter((l) => l.includes(n)); return n === LOS || !van.length ? [n, ...(n === 'kaal' ? [LOS] : [])] : van.reduce((a, l) => a.filter((p) => l.includes(p))); };
const klassen = new Map();                                                                             // naam -> bestand, van elk script in een pakket
for (const [f, n] of waar) if (CODE.test(f)) {
  const v = f.match(/^schermen\/(\w+)\//)?.[1], k = f.endsWith('.gd') && /^class_name\s+(\w+)/m.exec(kaal(tekst(f), true))?.[1];
  if (VORMEN[v]?.pakket !== n) fout(`${f}: code hoort in het eerste pakket, niet in ${n}; is het een speelvorm, zet hem dan onder "vormen"`);
  if (k) { klassen.set(k, f); fout(`${f} zit in ${n} en heeft een class_name (${k}): die kent het spel dan nergens, ook niet als het pakket open is. Haal hem weg, en gebruik preload binnen het pakket`); }
}
for (const f of alles) if (CODE.test(f) && !nooit.some((r) => r.test(f))) {
  const n = waar.get(f), bron = f.endsWith('.gd') ? kaal(tekst(f)) : tekst(f), er = n ? naast(n) : [], hier = n || 'het eerste pakket';
  const paden = new Set([...bron.matchAll(/res:\/\/([\w@./-]+)/g)].map((m) => m[1])), wijst = new Set([...paden].filter((g) => CODE.test(g)));
  for (const g of paden) {                                                                             // een half pad ("res://schermen/slee/%s.gd") of gegevens uit de map van een vorm: dat moet er ook al zijn
    const q = VORMEN[g.match(/^schermen\/(\w+)\//)?.[1]]?.pakket;
    if (q && !CODE.test(g) && !g.endsWith('/los.json') && q !== n && !er.includes(q)) fout(`${f} zit in ${hier} en wijst naar ${g}, dat in ${q} zit: dan is het er nog niet`);
  }
  if (klassen.size && f.endsWith('.gd')) for (const w of new Set(kaal(bron, true).match(/\b[A-Z]\w+/g))) if (klassen.has(w)) wijst.add(klassen.get(w));
  for (const g of wijst) if (!is(g)) fout(`${f} wijst naar ${g}, en dat is er niet`); else if (g !== f && waar.has(g) && waar.get(g) !== n && !er.includes(waar.get(g))) fout(`${f} zit in ${hier} en wijst naar ${g}, dat in ${waar.get(g)} zit: dan is het er nog niet`);
  const v = f.match(/^schermen\/(\w+)\/\1\.gd$/)?.[1];
  if (v && !VORMEN[v] && /^extends\s+Speelvorm\b/m.test(bron)) fout(`${v} is een speelvorm en staat niet onder "vormen" in pakketten.json: zo maakt hij het eerste bezoek groter`);
}
for (const v of fs.readdirSync(path.join(SPEL, 'schermen'))) if (is(`schermen/${v}/los.json`)) {
  if (VORMEN[v]?.pakket !== LOS) fout(`${v}: een los spelletje, en zijn code zit niet in ${LOS}`);
  if (!VEL[v]?.some((b) => waar.get(`beeld/${b}.png`) === LOS)) fout(`${v}: er zit geen beeld van in ${LOS}`);
}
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
  for (const [s, q] of Object.entries(afl.spelen || {})) { for (const v of VEL[q.vorm] || []) bij(`beeld/${v}.png`, `spel ${s}`); for (const f of vanVorm(q.vorm)) bij(f, `spel ${s}, een ${q.vorm}`); }
  for (const t of afl.wereld.tijd || []) if (t.jaar && !['zomer', 'binnensneeuw'].includes(t.jaar)) bij(`jaargetijden/${t.jaar}/`, `jaargetijde ${t.jaar}`);      // binnensneeuw heeft geen eigen platen: dat is de gewone plaat van een plek waar het binnen sneeuwt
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
  const heeft = (f) => (f.endsWith('/') ? [...waar].some(([g, n]) => g.startsWith(f) && mijn.includes(n)) : eerste.has(f) || waar.get(f) === LOS || mijn.includes(waar.get(f)));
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
console.log(fouten.length ? `PAKKETTEN FOUT: ${fouten.length}` : `PAKKETTEN GOED: ${Object.entries(inhoud).filter(([n, l]) => l.length && !n.startsWith('stem-')).map(([n, l]) => `${n} ${l.length}`).join(', ')}; ${[...waar.values()].filter((n) => n.startsWith('stem-')).length} zinnen met een gewone stem`);
process.exit(fouten.length ? 1 : 0);
