#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Keurt de losse spelletjes (spel/schermen/<vorm>/los.json, zie kern/oefening.gd) en waar ze in de verhalen zitten. verhaal.sh draait hem.
//   node toets_spelletjes.mjs                  FOUT: een regel in los.json klopt niet, een zin is geen AVI E4, een cadeau dat al ergens anders vandaan komt, meer dan twee
//                                              spelletjes in een aflevering, of een spelletje waar een doel of hint naar vraagt
//   node toets_spelletjes.mjs --zinnen lijst   ook elke zin die een vorm kan zeggen: regels `spel <tab> kind|dier <tab> tekst`, uit teksten(). test_spelletjes.gd doet dat
// Een los spelletje is van alle verhalen en blijft dus E4, ook in een aflevering van groep 5. Wat een aflevering er zelf bij zegt (`in`) keurt toets_inhoud.mjs op haar eigen niveau.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { toetsZin } from './toets_e4.mjs';

const SPEL = fileURLToPath(new URL('../../spel', import.meta.url)), lees = (f) => JSON.parse(fs.readFileSync(path.join(SPEL, f), 'utf8')), is = (f) => fs.existsSync(path.join(SPEL, f));
const fouten = [], fout = (t) => fouten.push(t);
const VERBODEN = [[/varken|knor|\bspek\b|\bham\b|worst/i, 'geen varkens in dit spel'], [/\b(fout|probeer|helaas|mislukt|verkeerd)\b/i, 'het spel zegt nooit dat er iets fout ging']];
function zin(waar, rol, tekst) {
  const r = toetsZin(tekst, rol); if (!r.goed) fout(`${waar} "${tekst}": ${r.fouten.join('; ')}`);
  for (const [re, waarom] of VERBODEN) if (re.test(tekst)) fout(`${waar} "${tekst}": ${waarom}`);
}
const verhalen = fs.readdirSync(path.join(SPEL, 'verhaal')).filter((m) => is(`verhaal/${m}/aflevering.json`)).map((m) => lees(`verhaal/${m}/aflevering.json`)).filter((a) => !a.proef);
const kleren = lees('beeld/kleren.json'), gekregen = new Map(), ids = new Set(), vormen = new Set(), zinnen = new Map();
for (const a of verhalen) for (const m of JSON.stringify(a).matchAll(/\["kleed","([a-z_]+)/g)) gekregen.set(m[1], a.id);
const dierzin = (waar, z) => {
  if (!Array.isArray(z) || z.length !== 4 || !/^sp_[a-z0-9_]+$/.test(z[0])) return fout(`${waar}: een zin is ["sp_...", wie, gevoel, tekst], geen ${JSON.stringify(z)}`);
  if (zinnen.has(z[0]) && zinnen.get(z[0]) !== z[3]) fout(`${waar}: ${z[0]} is er twee keer`); zinnen.set(z[0], z[3]);
  return zin(waar, 'dier', z[3]);
};
for (const vorm of fs.readdirSync(path.join(SPEL, 'schermen'))) {
  if (!is(`schermen/${vorm}/los.json`)) continue;
  vormen.add(vorm);
  for (const s of lees(`schermen/${vorm}/los.json`)) {
    const w = `${vorm}/los.json, ${s.id}`;
    for (const k of ['id', 'vorm', 'naam', 'regel', 'kop', 'in', 'hints', 'cadeau']) if (s[k] === undefined) fout(`${w}: ${k} ontbreekt`);
    if (s.vorm !== vorm) fout(`${w}: de vorm heet ${vorm}, niet ${s.vorm}`);
    if (ids.has(s.id)) fout(`${w}: dat id is er al`); ids.add(s.id);
    if (s.na && !verhalen.some((a) => a.id === s.na)) fout(`${w}: na ${s.na} bestaat niet`);
    zin(w, 'kind', s.regel);
    if (s.hints?.length !== 3) fout(`${w}: drie hints`); for (const z of s.hints || []) dierzin(w, z);
    for (const k of ['begin', 'weer', 'slot']) for (const z of s.in?.[k] || []) dierzin(w, z);
    const stuk = s.cadeau?.kleed; if (!kleren[stuk]) fout(`${w}: cadeau ${stuk} staat niet in beeld/kleren.json`); else if (gekregen.has(stuk)) fout(`${w}: ${stuk} krijgt het kind al in ${gekregen.get(stuk)}`); else gekregen.set(stuk, s.id);
    dierzin(w, s.cadeau?.zeg);
  }
}
for (const a of verhalen) {
  const hier = Object.entries(a.spelen || {}), groot = new Set(hier.map(([, s]) => s.vorm)), erbij = hier.filter(([, s]) => vormen.has(s.vorm));
  if (erbij.length && groot.size > 2) fout(`${a.id}: ${[...groot].join(', ')}; hoogstens twee spelletjes in een verhaal, de eigen speelvorm telt mee`);
  // geen puzzel, doel of hint mag vragen naar een vlag die alleen na een spelletje komt
  const na = new Set(); (function zoek(x) { if (!Array.isArray(x)) { if (x && typeof x === 'object') Object.values(x).forEach(zoek); return; } const i = x.findIndex((g) => Array.isArray(g) && g[0] === 'speel' && vormen.has(a.spelen?.[g[1]]?.vorm)); if (i >= 0 && a.formaat === 1) for (const g of x.slice(i)) if (g[0] === 'zet') na.add(g[1]); x.forEach(zoek); }(a.gesprekken));
  for (const [k, l] of [['doelen', a.doelen], ['hints', a.hints], ['sporen', a.sporen]]) for (const v of na) if (JSON.stringify(l || []).includes(`"${v}"`)) fout(`${a.id}: ${k} vraagt naar ${v}, en dat komt van een spelletje`);
}
const i = process.argv.indexOf('--zinnen');
if (i > 0) for (const r of fs.readFileSync(process.argv[i + 1], 'utf8').split('\n').filter((x) => x)) { const [spel, rol, tekst] = r.split('\t'); if (!['kind', 'dier'].includes(rol)) fout(`${spel}: teksten() geeft rol ${rol}`); else zin(spel, rol, tekst); }
for (const t of [...new Set(fouten)]) console.log('FOUT  ' + t);
console.log(fouten.length ? `SPELLETJES FOUT: ${fouten.length}` : `SPELLETJES GOED: ${[...ids].join(', ')}`);
process.exit(fouten.length ? 1 : 0);
