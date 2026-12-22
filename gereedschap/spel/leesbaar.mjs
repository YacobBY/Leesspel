#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt van aflevering.json een script dat je kunt LEZEN: wie zegt wat, welke kaartjes liggen er, wat gebeurt er dan. Voor schrijvers en keurders.
//   node gereedschap/spel/leesbaar.mjs [aflevering.json] [--deel gesprekken|dingen|leesdingen|hints|rest] [--wie bol]   -> tekst (Markdown) op het scherm
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const HIER = path.dirname(fileURLToPath(import.meta.url)), argv = process.argv.slice(2);
const opt = (n) => { const i = argv.indexOf('--' + n); return i < 0 ? '' : argv[i + 1]; };
const pad = argv.find((a, i) => a.endsWith('.json') && argv[i - 1]?.slice(0, 2) !== '--') || path.join(HIER, '../../spel/verhaal/aflevering1/aflevering.json');
const a = JSON.parse(fs.readFileSync(pad, 'utf8')), deel = opt('deel'), wie = opt('wie'), uit = [];
const zeg = (...r) => uit.push(...r), naam = (f) => a.figuren?.[f]?.naam || f;
let woorden = 0, kind = 0, dier = 0;
const tel = (t) => { woorden += t.split(/\s+/).length; return t; };

/** Een voorwaarde in gewone woorden. */
function als(v) {
  if (v == null) return '';
  if (typeof v === 'string') return v;
  const [wat, ...r] = v;
  switch (wat) {
    case 'niet': return `niet (${als(r[0])})`;
    case 'en': return r.map(als).join(' en ');
    case 'of': return `(${r.map(als).join(' of ')})`;
    case 'min': return `minstens ${r[0]} van (${r.slice(1).map(als).join(', ')})`;
    case 'heeft': return `${r[0]} in de tas`;
    case 'lot': return `${r[0]}=${r[1]}`;
    default: return v.map((x) => (Array.isArray(x) ? als(x) : x)).join(' ');
  }
}
const bij = (v) => (v == null ? '' : ` _[als ${als(v)}]_`);

/** Dierzinnen: een lijst Z, met varianten. */
function zinnen(lijst, in_ = '') {
  for (const z of lijst || []) {
    if (Array.isArray(z)) { dier++; zeg(`${in_}**${naam(z[1])}** (${z[2]}): ${tel(z[3])}`); } else if (z?.per) {
      for (const [w, l] of Object.entries(z)) if (w !== 'per') { zeg(`${in_}- ${w === 'anders' ? 'anders' : `${z.per} = ${w}`}:${l.length ? '' : ' (niets)'}`); zinnen(l, in_ + '  '); }
    }
  }
}
/** Gevolgen: praatjes voluit, de rest kort achter een pijl. */
function gevolgen(lijst, in_ = '') {
  const kort = [];
  for (const g of lijst || []) if (g[0] === 'zeg' || g[0] === 'kijk') zinnen(g.slice(1), in_); else kort.push(g.map((x) => (typeof x === 'object' ? JSON.stringify(x) : x)).join(' '));
  if (kort.length) zeg(`${in_}→ ${kort.join('; ')}`);
}
function gesprek(id, g) {
  zeg('', `## Gesprek \`${id}\` met ${naam(g.met)}`, `Begint bij: ${g.start.map((s) => `\`${s.naar}\`${s.eens ? ' (een keer)' : ''}${bij(s.als)}`).join(', ')}`);
  for (const r of g.geef || []) zeg(`Geef je ${r.met}${bij(r.als)}: \`${r.naar}\``);
  const rij = [...g.start.map((s) => s.naar), ...(g.geef || []).map((s) => s.naar)], gehad = new Set();
  const loop = () => { while (rij.length) { const k = rij.shift(); if (gehad.has(k) || !g.knopen[k]) continue; gehad.add(k); knoop(k, g.knopen[k]); } };
  const knoop = (k, d) => {
    zeg('', `### ${k}`); zinnen(d.zeg); gevolgen(d.dan);
    for (const c of d.kies || []) {
      kind++; zeg(`> **${tel(c.zin[1])}**${c.eens ? ' (een keer)' : ''}${c.sluit ? ' (sluit af)' : ''}${bij(c.als)}`);
      zinnen(c.zeg, '  '); gevolgen(c.dan, '  '); if (c.naar) { zeg(`  → ${c.naar}`); rij.push(c.naar); }
    }
    if (d.naar) { zeg(`→ ${d.naar}`); rij.push(d.naar); }
  };
  loop();
  for (const k of Object.keys(g.knopen)) if (!gehad.has(k)) { rij.push(k); loop(); }
}

const mag = (d) => !deel || deel === d;
if (!deel) zeg(`# ${a.titel} (${a.id})`, a.ondertitel || '', '', 'Figuren:', ...Object.entries(a.figuren).map(([, f]) => `- ${f.naam} (${f.dier}): ${f.aard || ''}`), '', `Lotingen: ${a.lotingen.map((l) => `${l.id} = ${l.uit.join(' / ')}${bij(l.als)}`).join('; ')}`);
if (mag('gesprekken')) for (const [id, g] of Object.entries(a.gesprekken)) if (!wie || g.met === wie || id === wie) gesprek(id, g);
if (mag('leesdingen') && !wie) for (const [id, l] of Object.entries(a.leesdingen)) {
  zeg('', `## Voorlezen \`${id}\`: ${l.titel} (${l.soort})`); zinnen(l.voor);
  for (const r of l.regels) { kind++; zeg(`> **${tel(r[1])}**`); }
  zinnen(l.na); gevolgen(l.dan);
}
if (mag('dingen') && !wie) {
  zeg('', '## Dingen om op te tikken');
  for (const [id, d] of Object.entries(a.dingen)) {
    zeg('', `**${id}** (${d.naam})`); zinnen(d.kijk, '  ');
    for (const r of d.doe || []) { zeg(`  - ${r.met ? `met ${r.met}` : 'tik'}${bij(r.als)}`); gevolgen(r.dan, '    '); }
  }
  for (const [id, v] of Object.entries(a.voorwerpen)) { zeg('', `**tas: ${id}** (${v.naam})`); zinnen(v.pak, '  '); zinnen(v.kijk, '  '); }
}
if (mag('hints') && !wie) { zeg('', '## Hints van het maatje'); for (const h of a.hints) { zeg('', `**${h.id}**${h.gebied ? ` (${h.gebied})` : ''}${bij(h.als)}`); zinnen(h.zeg, '  '); } }
if (mag('rest') && !wie) {
  zeg('', '## Vaste zinnen'); for (const [s, l] of Object.entries(a.vast)) { zeg(`- ${s}`); zinnen(l, '  '); }
  zeg('', '## Doelen'); for (const d of a.doelen) zeg(`- ${tel(d.tekst)}${bij(d.als)} (klaar: ${als(d.klaar)})`);
  zeg('', '## Sporen'); for (const s of a.sporen || []) zeg(`- ${s.id}: ${Object.entries(s.tekst).map(([w, t]) => `${w}: ${tel(t)}`).join(' / ')}`);
  zeg('', '## Einde'); for (const r of a.einde?.tekst || []) zeg(tel(r[1]));
  // Sleutels die dit script nog niet kent: laat ze zien, dan mist een keurder niets.
  const kent = new Set(['formaat', 'id', 'nummer', 'titel', 'ondertitel', 'figuren', 'spelers', 'wereld', 'lotingen', 'afgeleid', 'voorwerpen', 'liggen', 'wonen', 'dingen', 'toestanden', 'gesprekken', 'leesdingen', 'lied', 'hints', 'vast', 'doelen', 'sporen', 'verzamel', 'einde', 'later']);
  for (const k of Object.keys(a)) if (!kent.has(k)) zeg('', `## ${k}`, '```json', JSON.stringify(a[k], null, 1), '```');
}
console.log(uit.join('\n'));
console.error(`${kind} zinnen voor het kind, ${dier} dierzinnen, ${woorden} woorden`);
