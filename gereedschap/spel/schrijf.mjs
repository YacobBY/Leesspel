#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De verhaaltaal: van een leesbaar script naar aflevering.json, en terug. De taal staat uitgelegd in SCHRIJVEN.md, het proefje in schrijf_proef.mjs.
//   node gereedschap/spel/schrijf.mjs spel/verhaal/aflevering2/aflevering2.txt     maakt aflevering.json in dezelfde map
//   node gereedschap/spel/schrijf.mjs --keur <txt>                                 alleen kijken: fouten, en "let op" met regelnummer (ook te moeilijke zinnen)
//   node gereedschap/spel/schrijf.mjs --terug <json> [uit.txt]                     maakt het script uit een json (zonder uit.txt: <id>.txt ernaast, nooit over een bestaand heen)
//   --uit <json>: ergens anders heen.   --dal: zet de bladzij ook in ../dal.json.   --toch: ook als de json na het script nog met de hand is veranderd
// Drie stappen: regels -> boom op inspringen -> JSON zonder zin-id's; dan krijgt elke zin zijn id (toewijzen), en worden alle namen nagekeken (keurNamen).
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { toetsZin, NIVEAUS, niveauVan } from './toets_e4.mjs';
import { varianten, drachtstukken } from './invul.mjs';

const HIER = path.dirname(fileURLToPath(import.meta.url)), SPEL = path.join(HIER, '../../spel');
export const GEVOEL = ['neutraal', 'blij', 'sip', 'schrik', 'denkt', 'lacht', 'slaap'];
/** Leesdingen met een eigen plaat: in groep 5 mogen die meer dan drie regels hebben, en dan bladert het spel (BLADEREN in schermen/leesding/leesding.gd). */
export const BLADEREN = ['bord', 'brief', 'brief_nat', 'steen', 'vlag', 'korf', 'pot', 'koek', 'hoorn'];
export const SOORTEN = ['bord', 'brief', 'steen', 'koek', 'vlag', 'lied', 'korf', 'donker', 'rug', 'hoorn', 'rijm4', 'pot', 'brief_nat', 'steenrij', 'zak', 'maan', 'kijker'];     // zoals in schermen/leesding/leesbord.gd
const gelijk = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const orde = (x) => (Array.isArray(x) ? x.map(orde) : x && typeof x === 'object' ? Object.fromEntries(Object.keys(x).sort().map((k) => [k, orde(x[k])])) : x);
const zelfde = (a, b) => gelijk(orde(a), orde(b));                       // de volgorde van sleutels telt niet
const tekstVan = (z) => z[z.length === 2 ? 1 : 3];                        // [id, tekst] of [id, wie, gevoel, tekst, plaatje?]
const lees = (f) => { try { return JSON.parse(fs.readFileSync(f, 'utf8')); } catch { return null; } };

// ------------------------------------------------------------------ de taal: welke kopregel hoort bij welke sleutel, en wat mag eronder
// Velden: w woord, n getal, b ja of nee, t tekst (`naam: ...`), l lijstje, V voorwaarde, Z dierzinnen, G gevolgen; `w@gesprek` = een naam die moet bestaan.
// bak = sleutel in de json; map = {id: ...}, anders een lijst; pos = wat er op de kopregel achter elkaar staat; z en g = waar losse dierzinnen en gevolgen heen gaan.
const KOP = {
  figuur: { bak: 'figuren', map: 1, tekst: 'naam', v: { dier: 'w', vacht: 'w', pak: 'w', acc: 'w', plaat: 'w', portret: 'w', stem: 'w', toon: 'n', volgt: 'b', ver: 'l', gesprek: 'w@gesprek', aard: 't' } },
  speler: { bak: 'spelers', pos: ['id'], tekst: 'naam', v: { dier: 'w', vacht: 'w', pak: 'w', acc: 'w', plaat: 'w' } },
  loting: { bak: 'lotingen', pos: ['id'], tekst: 'uit', lijst: 1, v: { als: 'V' } },
  voorwerp: { bak: 'voorwerpen', map: 1, tekst: 'naam', z: 'kijk', g: 'doe', v: { plaat: 'w', pak: 'Z', rammelt: 'V', zolang: 'V' } },
  lig: { bak: 'liggen', pos: ['voorwerp@voorwerp', 'plek@ligplek'], v: { als: 'V' } },
  woont: { bak: 'wonen', pos: ['figuur@figuur', 'plek@staplek'], v: { x: 'n', z: 'n', kijkt: 'n', gesprek: 'w@gesprek', als: 'V', slaapt: 'w', houding: 'w' } },
  ding: { bak: 'dingen', map: 1, tekst: 'naam', z: 'kijk', v: {} },
  toestand: { bak: 'toestanden', pos: ['ding@ding', 'beeld'], v: { lus: 'b', als: 'V' } },
  gesprek: { bak: 'gesprekken', map: 1, v: { dier: 'w@figuur', licht: 'b', helder: 'l', opzij: 'b', zien: 'l', bios: 'b' } },
  leesding: { bak: 'leesdingen', map: 1, pos: ['soort@soort'], tekst: 'titel', g: 'dan', v: { voor: 'Z', na: 'Z', steen: 'w', ijs: 'w', laag: 'b', meteen: 'b', leeg: 'w', nadert: 'w@figuur', blijft: 'n' } },
  hint: { bak: 'hints', pos: ['id'], z: 'zeg', v: { als: 'V', gebied: 'w', dringend: 'b', hier: 'V' } },
  doel: { bak: 'doelen', pos: ['id'], tekst: 'tekst', v: { als: 'V', klaar: 'V' } },
  spoor: { bak: 'sporen', pos: ['id'], v: { als: 'V', per: 'w' } },
  einde: { bak: 'einde', een: 1, v: { als: 'V', vorm: 'w' } },
  aankomst: { bak: 'aankomst', pos: ['plek@plek'], g: 'dan', v: { als: 'V', eens: 'b' } },
  nalezen: { bak: 'na_lezen', pos: ['plek@plek'], g: 'dan', v: { als: 'V' } },
  dracht: { bak: 'dracht', pos: ['figuur@figuur'], v: { plek: 'w@plek', als: 'V', stuk: 'w@dracht' } },
  praatje: { bak: 'gesprekjes', pos: ['id'], z: 'zeg', v: { plek: 'w@plek', wie: 'l@figuur', als: 'V' } },
  kleedpraat: { bak: 'kleedpraat', rij: 1, z: 'zeg', v: { als: 'V', soort: 'w' } },
  spel: { bak: 'spelen', map: 1, pos: ['vorm'], v: { geeft: 'l@dal', hints: 'Z', vrij: 'b', draagt: 'w@leesvlag' } },
  beloning: { bak: 'beloning', een: 1, g: 'dan', v: { lintjes: 'n' } },
  begin: { bak: 'begin', een: 1, z: 'zinnen', v: { scherm: 'w' } },
};
const KNOOP = { z: 'zeg', g: 'dan', v: { naar: 'w@knoop', heel: 'b' } };
const KAART = { z: 'zeg', g: 'dan', v: { als: 'V', eens: 'b', voorop: 'b', sluit: 'b', echo: 'b', naar: 'w@knoop' } };
const START = { v: { als: 'V', eens: 'b', naar: 'w@knoop' } };
const TIK = { g: 'dan', v: { met: 'w@voorwerp', als: 'V' } };
const LOS = { formaat: 'n', id: 't', nummer: 'n', titel: 't', ondertitel: 't', motor: 'n', niveau: 'v', af: 'j' };
const BOVEN = [...Object.keys(LOS), ...Object.values(KOP).map((k) => k.bak), 'wereld', 'afgeleid', 'lied', 'vast', 'verzamel', 'later', 'proef'];
const KOPPEN = [...Object.keys(KOP), 'afgeleid', 'vast', 'lied', 'lintjes', 'grapje', 'bladzij', 'kort', 'json'];

// Gevolgen: wat er achter het woord hoort. ? = mag weg.
const GEVOLG = {
  zet: ['vlag'], wis: ['vlag'], geef: ['voorwerp'], neem: ['voorwerp'], gesprek: ['gesprek', 'knoop?'], lees: ['leesding'], ga: ['plek', 'w?', 'w?'], hint: [], geluid: ['w'], grapje: ['w'],
  wacht: ['n'], waai: ['n'], beeld: ['w'], dal: ['dal', 'waarde'], kleed: ['stuk', 'w?'], staart: ['w'], speel: ['spel'], blad: ['w', 'j?'], toon: ['toonding', 'stappen'], doe: ['wie', 'w', 'n', 'w?'], doek: ['w'],
  loop: ['ieder', 'wj', 'w?'], opdracht: ['ieder', 'w'], draag: ['wie', 'dracht', 'vlag?'], weer: ['w', 'n?'], licht: ['w'], muziek: ['w'], wijsje: ['w'], foto: ['n', 'w?'], rust: [],
};
const BLOKKEN = ['zeg', 'kijk', 'als', 'anders'];                       // gevolgen met regels eronder
const STAP = { beeld: ['beeld', 'ms'], geluid: ['geluid'], deeltjes: ['deeltjes', 'aantal'], wacht: ['wacht'], hop: ['hop'], schud: ['schud'], beef: ['beef'], zonder: ['zonder'], met: ['met'], zit: ['zit'], schuif: ['schuif', 'ms'], weg: ['weg'], terug: ['terug'], dwarrel: ['dwarrel'], mee: ['mee'], lampje: ['lampje'], dichtbij: ['dichtbij', 'wacht'],
  vloei: ['vloei', 'ms'], onthul: ['onthul', 'ms'], val: ['val', 'ms'], emmer: ['emmer'], krijgt: ['krijgt', 'ms'], slikt: ['slikt', 'ms'], stijgt: ['stijgt'], noot: ['noot', 'ms'], boog: ['boog'], drijft: ['drijft', 'ms'], landt: ['landt'], op: ['op'], bij: ['bij'], zweeft: ['zweeft', 'ms'], valt: ['valt'], vult: ['vult'] };
// Voorwaarden met een woord ervoor.
const WOORD = { heeft: ['voorwerp'], lot: ['lot', 'lotwaarde'], was: ['plek'], dal: ['dal', 'waarde?'], klaar: ['w'], draagt: ['w', 'stuk'], kleed: ['stuk'], grapjes: ['n'], grapje: ['w'], lintjes: ['n'], hier: ['plek'] };

// ------------------------------------------------------------------ kleine hulpjes
class Fout extends Error {}
const mis = (t) => { throw new Fout(t); };
function lijkt(woord, lijst) {                                             // "bedoel je ...?"
  const af = (a, b) => {                                                    // hoeveel letters anders; twee letters verwisseld telt als een
    const d = [...Array(a.length + 1)].map((_, i) => [i, ...Array(b.length).fill(0)]); for (let j = 1; j <= b.length; j++) d[0][j] = j;
    for (let i = 1; i <= a.length; i++) for (let j = 1; j <= b.length; j++) {
      d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (a[i - 1] !== b[j - 1]));
      if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) d[i][j] = Math.min(d[i][j], d[i - 2][j - 2] + 1);
    }
    return d[a.length][b.length];
  };
  const best = [...lijst].map((l) => [af(String(woord), l), l]).sort((a, b) => a[0] - b[0])[0];
  return best && best[0] <= Math.max(1, Math.floor(String(woord).length / 3)) ? ` (bedoel je "${best[1]}"?)` : '';
}
/** Knipt op een teken, behalve binnen "..." , (...) , [...] en {...}. */
function knip(t, teken) {
  const uit = ['']; let diep = 0, tussen = false;
  for (let i = 0; i < t.length; i++) {
    const c = t[i];
    if (tussen) { if (c === '\\') { uit[uit.length - 1] += c + (t[++i] ?? ''); continue; } if (c === '"') tussen = false; } else if (c === '"') tussen = true; else if ('([{'.includes(c)) diep++; else if (')]}'.includes(c)) diep--;
    if (!tussen && !diep && (teken === ' ' ? /\s/.test(c) : c === teken)) uit.push(''); else uit[uit.length - 1] += c;
  }
  if (tussen) mis('er mist een aanhalingsteken');
  if (diep) mis(`er mist een haakje in "${t}"`);
  return uit.map((x) => x.trim()).filter((x) => x);
}
const stukjes = (t) => knip(t, ';').flatMap((p) => { const m = /^(.*?)(?:^|\s)->\s*(\S+)$/.exec(p); return m && !p.includes('"') ? [m[1].trim(), 'naar ' + m[2]].filter((x) => x) : [p]; });
const json = (t) => { try { return JSON.parse(t); } catch (e) { return mis(`dit is geen goede JSON: ${e.message}`); } };
const woordUit = (t) => (t[0] === '"' ? json(t) : t);
const getal = (t) => (/^-?\d+(\.\d+)?$/.test(t) ? Number(t) : mis(`hier hoort een getal, geen "${t}"`));
const alsWoord = (s) => (/^[^\s;|"()[\]{},]([^\s;|"]*[^\s;|",])?$/.test(s) && s !== '->' ? s : JSON.stringify(s));   // een los woord, anders tussen "..."

/** JSON in zo weinig regels als leesbaar is. */
function netjes(v, breed = 170, in_ = '') {
  const kort = (x) => (Array.isArray(x) ? `[${x.map(kort).join(', ')}]` : x && typeof x === 'object' ? `{${Object.entries(x).map(([k, y]) => `${JSON.stringify(k)}: ${kort(y)}`).join(', ')}}` : JSON.stringify(x));
  const een = kort(v);
  if (een.length + in_.length <= breed || !v || typeof v !== 'object') return een;
  const dieper = in_ + '  ';
  if (!Array.isArray(v)) return `{\n${Object.entries(v).map(([k, y]) => `${dieper}${JSON.stringify(k)}: ${netjes(y, breed, dieper)}`).join(',\n')}\n${in_}}`;
  const regels = [''];
  for (const x of v.map((y) => netjes(y, breed, dieper))) {
    const l = regels[regels.length - 1];
    if (l && (l.includes('\n') || x.includes('\n') || l.length + x.length + dieper.length + 2 > breed)) regels.push(x); else regels[regels.length - 1] = l ? `${l}, ${x}` : x;
  }
  return `[\n${regels.map((r) => dieper + r).join(',\n')}\n${in_}]`;
}

// ------------------------------------------------------------------ voorwaarden en gevolgen, heen
/** `meld(soort, naam, bij)` onthoudt elke naam die ergens moet bestaan; `kort` = {naam: V}. */
function leesV(t, meld = () => {}, kort = {}) {
  t = t.trim();
  if (t[0] === '[') { const v = json(t); return namenInV(v, meld), v; }
  if (t === 'altijd') return null;
  const w = t.match(/"(?:[^"\\]|\\.)*"|[(),]|[^\s(),]+/g) || mis('hier hoort een voorwaarde');
  let i = 0;
  const eind = () => i >= w.length || ['en', 'of', ')', ','].includes(w[i]);
  const neem = (wat) => (eind() ? mis(`na "${w[i - 1]}" mist ${wat} in de voorwaarde "${t}"`) : woordUit(w[i++]));
  const haak = (h) => (w[i++] === h ? 0 : mis(`er mist een "${h}" in de voorwaarde "${t}"`));
  function rij() {
    const eerst = een();
    if (w[i] !== 'en' && w[i] !== 'of') return eerst;
    const k = w[i], uit = [k, eerst];
    while (w[i] === k) { i++; uit.push(een()); }
    if (w[i] === 'en' || w[i] === 'of') mis(`"en" en "of" door elkaar in "${t}": zet haakjes`);
    return uit;
  }
  function een() {
    const k = w[i++];
    if (k === undefined || k === ')' || k === ',' || k === 'en' || k === 'of') mis(`er mist iets in de voorwaarde "${t}"`);
    if (k === '(') { const v = rij(); haak(')'); return v; }
    if (k === 'niet') return ['niet', een()];
    if (k === 'min') { const n = getal(String(neem('een getal'))), uit = ['min', n]; if (w[i] === 'van') i++; haak('('); do uit.push(rij()); while (w[i] === ',' && ++i); haak(')'); return uit; }
    if (WOORD[k]) {
      const uit = [k];
      for (const s of WOORD[k]) if (!s.endsWith('?') || !eind()) { const x = neem(s === 'n' ? 'een getal' : 'een naam'); uit.push(s === 'n' ? getal(x) : x); }
      namenInV(uit, meld);
      return uit;
    }
    if (kort[k] !== undefined) return kort[k];
    const v = woordUit(k);
    if (!/^[\w:./-]+$/.test(v)) mis(`"${v}" is geen vlag`);
    if (!eind()) mis(`"${v} ${w[i]}": dat snap ik niet. Een voorwaarde is een vlag, of begint met ${Object.keys(WOORD).join(', ')}, niet, min${lijkt(v, Object.keys(WOORD))}`);
    meld('leesvlag', v);
    return v;
  }
  const v = rij();
  if (i < w.length) mis(`er staat iets te veel in de voorwaarde "${t}": "${w.slice(i).join(' ')}"`);
  return v;
}
function namenInV(v, meld) {
  if (typeof v === 'string') return v[0] === '!' ? 0 : meld('leesvlag', v);      // "!kort" is een merk van de praatlijn, geen vlag
  if (!Array.isArray(v)) return 0;
  if (WOORD[v[0]]) WOORD[v[0]].forEach((s, i) => { const k = s.replace('?', ''); if (v[i + 1] !== undefined && !['w', 'n'].includes(k)) meld(v[0] === 'draagt' && !['speler', 'komma'].includes(v[1]) ? 'dracht' : k, v[i + 1], v[1]); });
  else for (const x of v.slice(v[0] === 'min' ? 2 : 1)) namenInV(x, meld);
  return 0;
}
function leesStap(t) {
  if (t[0] === '{') return json(t);
  const [k, ...r] = knip(t, ' '), v = STAP[k] || mis(`stap "${k}" ken ik niet${lijkt(k, Object.keys(STAP))}; wel: ${Object.keys(STAP).join(', ')}`);
  if (['weg', 'terug', 'mee', 'dwarrel', 'vult'].includes(k)) return r.length ? mis(`achter "${k}" hoort niets`) : { [k]: true };
  if (k === 'zit') return r.length === 1 ? { zit: woordUit(r[0]) } : r.length === 5 ? { zit: woordUit(r[0]), x: getal(r[1]), y: getal(r[2]), houding: woordUit(r[3]), kijkt: getal(r[4]) } : mis('achter "zit" hoort: speler of maatje, x, y, houding, kant (0 tot 3); of alleen de naam: hij stapt eraf');
  if (k === 'stijgt') return r.length === 3 || r.length === 4 ? { stijgt: woordUit(r[0]), hoog: getal(r[1]), ms: getal(r[2]), ...(r[3] ? { wie: woordUit(r[3]) } : {}) } : mis('achter "stijgt" hoort: het beeld dat boven hangt, hoeveel kunstpixels hoger, ms, en wie erop ligt (mag weg)');
  if (k === 'op' || k === 'bij') return r.length === 1 || r.length === 3 ? { [k]: woordUit(r[0]), ...(r[1] ? { x: getal(r[1]), y: getal(r[2]) } : {}) } : mis('achter "op" hoort: het dier op wiens kop het ligt, en hoeveel kunstpixels opzij en omlaag (mag weg)');
  if (k === 'landt') return r.length === 3 ? { landt: woordUit(r[0]), van: woordUit(r[1]), ms: getal(r[2]) } : mis('achter "landt" hoort: S, r, t, o, e of woorden, het ding waar het vandaan komt, en ms');
  if (k === 'boog') {                                       // boog speler overkant 400 16 juich 0 los   |   boog speler 104 247 260 12
    const uit = { boog: woordUit(r.shift() ?? mis('achter "boog" hoort wie er springt')) };
    if (/^-?\d/.test(r[0] || '')) { uit.x = getal(r.shift()); uit.y = getal(r.shift() ?? ''); } else uit.naar = woordUit(r.shift() ?? mis('achter "boog" hoort waarheen: een staplek, of x en y'));
    uit.ms = getal(r.shift() ?? ''); uit.hoog = getal(r.shift() ?? '');
    for (const w of r) { if (w === 'los') uit.los = true; else if (/^\d$/.test(w)) uit.kijkt = +w; else uit.houding = woordUit(w); }
    return uit;
  }
  if (k === 'onthul' && !['links', 'rechts'].includes(r[0])) mis('achter "onthul" hoort links of rechts: daar begint het');
  if (k === 'noot' && !['l', 'm', 'h', 'plop'].includes(r[0])) mis('achter "noot" hoort l, m, h of plop');
  if (k === 'emmer' && !/^(in|uit)(\+(boem|hik))?$/.test(r[0] || '')) mis('achter "emmer" hoort in of uit, en wie er ook in zit: in+hik');
  const uit = { [k]: k === 'schuif' ? [getal(r.shift() ?? ''), getal(r.shift() ?? '')] : ['beeld', 'geluid', 'deeltjes', 'zonder', 'met', 'vloei', 'onthul', 'emmer', 'krijgt', 'slikt', 'noot', 'drijft', 'zweeft', 'valt'].includes(k) ? woordUit(r.shift() ?? mis(`achter "${k}" mist een naam`)) : getal(r.shift() ?? '') };
  if (r.length && v[1]) uit[v[1]] = getal(r.shift());
  return r.length ? mis(`te veel achter stap "${k}"`) : uit;
}
function leesG(t, meld = () => {}) {
  if (t[0] === '[') { const g = json(t); namenInG(g, meld); return g; }
  const m = /^(\S+)\s*(.*)$/s.exec(t), k = m[1], vorm = GEVOLG[k];
  if (!vorm) mis(BLOKKEN.includes(k) ? `onder "${k}" horen ingesprongen regels` : `gevolg "${k}" ken ik niet${lijkt(k, Object.keys(GEVOLG))}`);
  const g = [k];
  if (k === 'toon') { const n = /^([^\s:]+)(?::\s*|\s+|$)(.*)$/s.exec(m[2]) || mis('achter "toon" hoort een ding'); g.push(n[1], n[2][0] === '[' ? json(n[2]) : knip(n[2], ',').map(leesStap)); } else {
    const r = knip(m[2], ' ');
    for (const s of vorm) {
      const x = r.shift();
      if (x === undefined) { if (s.endsWith('?')) break; mis(`achter "${k}" mist iets: ${k} ${vorm.map((y) => `<${{ w: 'naam', n: 'getal', wj: 'staplek of [x, z]', j: 'json' }[y.replace('?', '')] || y.replace('?', '')}>`).join(' ')}`); }
      g.push(s[0] === 'n' ? getal(x) : '[{'.includes(x[0]) ? json(x) : woordUit(x));
    }
    if (r.length) mis(`te veel achter "${k}": "${r.join(' ')}". Tussen twee gevolgen hoort ;`);
  }
  namenInG(g, meld);
  return g;
}
function namenInG(g, meld) {
  if (g[0] === 'als') { namenInV(g[1], meld); for (const l of g.slice(2)) for (const x of l || []) namenInG(x, meld); return; }
  (GEVOLG[g[0]] || []).forEach((s, i) => { const k = s.replace('?', ''); if (g[i + 1] !== undefined && !['w', 'n', 'j', 'wj', 'stappen'].includes(k)) meld(k === 'vlag' ? (g[0] === 'zet' ? 'zetvlag' : 'leesvlag') : k, g[i + 1], g[1]); });
}

// ------------------------------------------------------------------ van script naar json
/** Regels -> boom: {nr, t, kids}. Onder `json x` blijven de regels zoals ze zijn. */
function boom(tekst, fout) {
  const top = { in_: -1, kids: [] }, stapel = [top]; let rauw = null;
  tekst.replace(/^\uFEFF/, '').split(/\r?\n/).forEach((r, i) => {
    const nr = i + 1, in_ = r.search(/\S/);
    if (in_ < 0) { rauw?.rauw.push([nr, '']); return; }
    if (rauw && in_ > rauw.in_) { rauw.rauw.push([nr, r]); return; }
    rauw = null;
    if (r[in_] === '#') return;
    if (/^\s*\t/.test(r)) fout(nr, 'een tab vooraan: spring in met spaties');
    while (stapel.length > 1 && stapel[stapel.length - 1].in_ >= in_) stapel.pop();
    const ouder = stapel[stapel.length - 1], n = { nr, in_, t: r.replace(/\s+#\s.*$/, '').trim(), kids: [] };
    if (ouder.kids.length && ouder.kids[0].in_ !== in_) fout(nr, `deze regel springt anders in dan regel ${ouder.kids[0].nr}, waar hij bij hoort`);
    ouder.kids.push(n); stapel.push(n);
    if (/^json(\s+[^\s[{"]+)+$/.test(n.t) && !/\s(true|false|null|-?[\d.]+)$/.test(n.t)) { n.rauw = []; rauw = n; }
  });
  return top.kids;
}

/** Het hele script. Terug: {json, fouten: [[nr, tekst]], letop, bladzij}. `oud` = de json van de vorige keer (voor vaste zin-id's), `dal` = dal.json. */
export function schrijf(tekst, { oud = null, dal = null, kleren = null, plekken = null, platen = null, dracht = null } = {}) {
  const fouten = [], letop = [], a = {}, namen = [], pers = [], kinderzin = [], nrVan = new WeakMap(), lied = [], sporen = [], kort = {}, bladzij = [];
  const fout = (nr, t) => fouten.push([nr, t]);
  let nu = 0, gesprekNu = '';
  const meld = (soort, naam, bij) => namen.push({ nr: nu, soort, naam, bij: soort === 'knoop' ? bij ?? gesprekNu : bij });
  const probeer = (n, f) => { const oudNr = nu; nu = n.nr ?? n; try { return f(); } catch (e) { if (!(e instanceof Fout)) throw e; fout(nu, e.message); return undefined; } finally { nu = oudNr; } };
  const V = (t) => leesV(t, meld, kort);
  const leeg = (n) => { if (n.kids.length) fout(n.kids[0].nr, `onder "${n.t.slice(0, 40)}" hoort niets ingesprongen`); };

  // ---- zinnen
  const DIER = /^([a-z]\w*)(?: ([a-z]+))?(?: \[([a-z0-9_]*)\])?:(?: (.*))?$/;
  const isDier = (t) => { const m = DIER.exec(t); return m && !GEVOLG[m[1]] ? m : null; };
  function dierzin(m, n) {
    leeg(n);
    meld('figuur', m[1]);
    if (m[2] && !GEVOEL.includes(m[2])) fout(n.nr, `gevoel "${m[2]}" ken ik niet${lijkt(m[2], GEVOEL)}; wel: ${GEVOEL.join(', ')}`);
    const [t, plaat, ...meer] = (m[4] || '').split(/\s*\|\s*/), z = [m[3] || null, m[1], m[2] || 'neutraal', t.trim()];
    if (plaat !== undefined) { if (meer.length || !/^\S+$/.test(plaat)) fout(n.nr, 'achter de | van een dierzin hoort een plaatje, zoals tas/meel'); else { z.push(plaat); meld('plaat', plaat); } }
    if (!z[3]) fout(n.nr, `${m[1]} zegt niets: er mist een zin na de dubbele punt`);
    nrVan.set(z, n.nr);
    return z;
  }
  function kindzin(t, nr) {
    const m = /^(?:\[([a-z0-9_]*)\] )?(.*)$/.exec(t), z = [m[1] || null, m[2].trim()];
    if (!z[1]) mis('er mist een zin');
    if (z[1][0] === '[') mis('tussen [ ] hoort een zin-id: alleen a-z, 0-9 en _');
    nrVan.set(z, nr);
    return z;
  }
  /** Zet een regel in een lijst zinnen: een zin, of `? naam waarde` met zinnen eronder. */
  function inLijst(lijst, n, zin, wat) {
    if (n.t[0] !== '?') { lijst.push(zin(n)); return; }
    const m = /^\?(?:\s+(\S+)(?:\s+(\S+))?)?$/.exec(n.t) || mis('zo een variant is: ? naam waarde   of: ? anders');
    let [, naam, w] = m, l = lijst[lijst.length - 1];
    if (!naam) { leeg(n); if (l) dicht.add(l); return; }                    // een kale ? : wat volgt is een nieuwe variant
    if (l && (Array.isArray(l) || dicht.has(l))) l = null;
    if (naam === 'anders' && !w) { if (!l || l.anders) mis('"? anders" hoort onder een andere variant'); w = 'anders'; } else {
      if (!w) mis(`welke waarde van "${naam}"? Schrijf: ? ${naam} waarde`);
      if (!l || l.per !== naam || l[w] || l.anders) { l = { per: naam }; lijst.push(l); pers.push({ nr: n.nr, naam, l }); }
    }
    l[w] = [];
    for (const k of n.kids) probeer(k, () => (isDier(k.t) || k.t[0] === '?' || k.t[0] === '-' ? inLijst(l[w], k, zin, wat) : mis(`hier hoort ${wat}, geen "${k.t}"`)));
  }
  const dicht = new Set();
  const Z = (n) => { const m = isDier(n.t) || mis(`hier hoort een dierzin (naam gevoel: zin), geen "${n.t}"`); return dierzin(m, n); };
  const zinnen = (n) => { const l = []; for (const k of n.kids) probeer(k, () => inLijst(l, k, Z, 'een dierzin')); return l; };

  // ---- gevolgen
  /** Zet een regel in een lijst gevolgen. Dierzinnen na elkaar worden een `zeg`. */
  function gevolgregel(lijst, n) {
    const laatste = lijst[lijst.length - 1];
    if (isDier(n.t) || n.t[0] === '?') {
      if (!laatste || laatste[0] !== 'zeg' || dicht.has(laatste)) lijst.push(['zeg']);
      const g = lijst[lijst.length - 1], l = g.slice(1); inLijst(l, n, Z, 'een dierzin'); g.splice(1, g.length, ...l);
    } else if (n.t === 'zeg' || n.t === 'kijk') {
      if (!n.kids.length) mis(`onder "${n.t}" horen dierzinnen`);
      const g = [n.t, ...zinnen(n)]; lijst.push(g);
    } else if (/^als\s/.test(n.t)) {
      if (!n.kids.length) mis('onder "als ..." horen de gevolgen, ingesprongen');
      lijst.push(['als', V(n.t.slice(4)), gevolgen(n)]);
    } else if (n.t === 'anders') {
      if (!laatste || laatste[0] !== 'als' || laatste.length > 3) mis('"anders" hoort onder een "als ..." met gevolgen');
      laatste.push(gevolgen(n));
    } else { leeg(n); for (const p of stukjes(n.t)) lijst.push(leesG(p, meld)); }
  }
  const gevolgen = (n) => { const l = []; for (const k of n.kids) probeer(k, () => gevolgregel(l, k)); return l; };

  // ---- een blok: eigenschappen, zinnen en gevolgen onder een kopregel
  function waarde(type, r, k) {
    const [soort, ref] = type.split('@');
    let x;
    if (soort === 'n') x = getal(r); else if (soort === 'b') x = r === '' || r === 'ja' ? true : r === 'nee' ? false : mis(`achter "${k}" hoort niets, of "nee"`);
    else if (r === '') mis(`achter "${k}" mist iets`);
    else if (soort === 'V') x = V(r); else if (soort === 'l') x = knip(r, ',').map(woordUit); else if (soort === 'j') x = json(r); else x = woordUit(r);
    if (ref) for (const y of [x].flat()) if (y !== '') meld(ref, y);
    return x;
  }
  function eigenschap(obj, T, p) {
    const m = /^(\S+)\s*(.*)$/s.exec(p), k = m[1];
    if (!T.v[k] || 'ZGt'.includes(T.v[k])) return false;
    if (obj[k] !== undefined) mis(`"${k}" staat er al`);
    obj[k] = waarde(T.v[k], m[2], k);
    return true;
  }
  const mogelijk = (T) => [...Object.keys(T.v).map((k) => (k === 'naar' ? '-> knoop' : k)), ...(T.z ? ['een dierzin'] : []), ...(T.g ? ['een gevolg'] : []), ...(T.ook || [])].join(', ');
  function lijf(obj, T, achter, kids, extra = () => false) {
    let gev = null, kaarten = false;
    const stuk = (p) => {
      if (eigenschap(obj, T, p)) return;
      const k = p.split(/\s/)[0];
      if (T.g && (GEVOLG[k] || p[0] === '[')) { (gev ??= obj[T.g] = []).push(leesG(p, meld)); return; }
      mis(`"${k}" ken ik hier niet${lijkt(k, [...Object.keys(T.v), ...(T.g ? Object.keys(GEVOLG) : [])])}. Hier mag: ${mogelijk(T)}`);
    };
    for (const p of achter ? stukjes(achter) : []) probeer(nu, () => stuk(p));
    for (const n of kids) probeer(n, () => {
      const j = /^json (\S+)(?:\s+(.*))?$/.exec(n.t), tk = /^(\w+): (.*)$/.exec(n.t);
      if (j) { obj[j[1]] = n.rauw ? blok(n) : verrijk(json(j[2])); return; }
      if (extra(n)) { kaarten ||= n.t[0] === '>'; return; }
      if (tk && T.v[tk[1]] === 't') { leeg(n); obj[tk[1]] = tk[2]; return; }
      if (T.v[n.t] === 'Z') { if (obj[n.t]) mis(`"${n.t}" staat er al`); obj[n.t] = zinnen(n); return; }
      const zin = isDier(n.t) || n.t[0] === '?';
      if (kaarten && (zin || GEVOLG[n.t.split(/\s/)[0]])) mis('dit staat onder de kaartjes maar hoort er niet bij: spring verder in, of zet het boven de kaartjes');
      if (T.g && (gev || !T.z) && (zin || /^(zeg|kijk|anders)$/.test(n.t))) { gevolgregel(gev ??= obj[T.g] = [], n); return; }
      if (T.g && ((/^als\s/.test(n.t) && n.kids.length) || /^(zeg|kijk)$/.test(n.t))) { gevolgregel(gev ??= obj[T.g] = [], n); return; }
      if (T.z && zin) { inLijst(obj[T.z] ??= [], n, Z, 'een dierzin'); return; }
      if (zin) mis(tk && !isFiguur(tk[1]) ? `"${tk[1]}:" ken ik hier niet${lijkt(tk[1], Object.keys(T.v))}. Hier mag: ${mogelijk(T)}` : `hier kan geen dierzin staan. Hier mag: ${mogelijk(T)}`);
      leeg(n);
      for (const p of stukjes(n.t)) stuk(p);
    });
    return obj;
  }

  // ---- json in het script
  function blok(n) {
    if (!n.rauw) mis('hier hoort JSON');
    const r = n.rauw.map((x) => x[1]).join('\n');
    try { return verrijk(JSON.parse(r)); } catch (e) {
      if (e instanceof Fout) throw e;
      const m = /position (\d+)/.exec(e.message), i = m ? r.slice(0, +m[1]).split('\n').length - 1 : n.rauw.length - 1;
      fout(n.rauw[Math.min(Math.max(i, 0), n.rauw.length - 1)]?.[0] ?? n.nr, `geen goede JSON onder "${n.t}": ${e.message.split(' (line')[0]}`);
      return {};
    }
  }
  /** In JSON mag een voorwaarde, een lijst gevolgen, een dierzin ("bol sip: Ach!") en een kindzin ("> Dag!") ook gewoon in de verhaaltaal staan. */
  function verrijk(x, k = '') {
    if (typeof x === 'string') {
      if (['als', 'tenzij', 'vol', 'rammelt', 'zolang', 'avond', 'mits'].includes(k)) return V(x);
      if (k === 'dan') return knip(x, ';').map((g) => leesG(g, meld));
      if (x.startsWith('> ')) return kindzin(x.slice(2), nu);
      const m = isDier(x);
      return m && isFiguur(m[1]) && m[4] ? dierzin(m, { nr: nu, kids: [] }) : x;
    }
    if (Array.isArray(x)) {
      if (['als', 'tenzij', 'vol', 'rammelt', 'zolang', 'mits'].includes(k)) { namenInV(x, meld); return x; }
      if (!k && GEVOLG[x[0]] && x.length > 1 && !Array.isArray(x[1])) namenInG(x, (s, ...r) => ['zetvlag', 'leesvlag', 'gesprek', 'leesding', 'spel'].includes(s) && meld(s, ...r));
      return x.map((y) => verrijk(y));
    }
    if (k === 'grapjes' && x) for (const g of Object.values(x)) if (typeof g?.uit === 'string') g.uit = V(g.uit);
    return x && typeof x === 'object' ? Object.fromEntries(Object.entries(x).map(([q, y]) => [q, q === 'avond' && x.beeld ? y : verrijk(y, q)])) : x;      // bij een ding in `erbij` is `avond` zijn avondplaat
  }

  // ---- wat elke kopregel bijzonder heeft
  const EXTRA = {
    ding: (o) => (n) => {
      const m = /^(tik|met)(?:\s+(.*))?$/.exec(n.t); if (!m) return false;
      const regel = lijf({}, TIK, m[1] === 'met' ? `met ${m[2] || mis('met welk voorwerp?')}` .replace(/^met (\S+)\s+(?=als\s)/, 'met $1; ') : m[2], n.kids);
      if (!regel.dan) fout(n.nr, `onder "${n.t}" horen gevolgen of dierzinnen`);
      (o.doe ??= []).push(regel);
      return true;
    },
    gesprek: (o, id) => (n) => {
      let m;
      if (n.t === 'start' || /^start\s/.test(n.t)) { leeg(n); (o.start ??= []).push(lijf({}, START, n.t.slice(5).trim(), [])); return true; }
      if ((m = /^met\s+(.*)$/.exec(n.t))) {
        leeg(n);
        const [wat, ...r] = stukjes(m[1]), rest = lijf({}, START, r.join('; '), []);
        for (const w of knip(wat, ',')) { meld('voorwerp', w); (o.geef ??= []).push({ met: w, ...rest }); }
        return true;
      }
      if (!(m = /^knoop\s+(\S+)(?:\s*\|\s*(.*))?$/.exec(n.t))) return false;
      if (o.knopen?.[m[1]]) mis(`knoop "${m[1]}" is er al in gesprek ${id}`);
      const k = (o.knopen ??= {})[m[1]] = {}, nrs = (knoopNr[id] ??= {});
      nrs[m[1]] = n.nr;
      lijf(k, KNOOP, m[2], n.kids, (c) => {
        if (c.t[0] !== '>') return false;
        const h = /^>\s*(?:\[([^\]]*)\]\s*)?([^|]*?)(?:\s*\|\s*(.*))?$/.exec(c.t) || mis('een kaartje is: > zin   of: > zin | wat erbij hoort'), wie = (h[1] || '').split(/\s+/).filter((x) => x);
        const kaart = { id: wie[0] || null, zin: kindzin(h[2], c.nr) };
        if (wie.length > 2 || wie.some((x) => !/^[a-z0-9_]+$/.test(x))) mis(`"[${h[1]}]": tussen haken hoort een kort id (a-z, 0-9, _)`);
        if (wie[1]) kaart.zin[0] = wie[1];
        if (wie[0] && (k.kies || []).some((x) => x.id === wie[0])) fout(c.nr, `kaartje [${wie[0]}] is er al in deze knoop`);
        (k.kies ??= []).push(kaart);
        lijf(kaart, KAART, h[3], c.kids);
        return true;
      });
      if (!k.kies && !k.naar) fout(n.nr, `knoop "${m[1]}" loopt dood: er zijn geen kaartjes en geen "-> knoop"`);
      return true;
    },
    leesding: (o) => (n) => {
      if (n.t[0] !== '-' || n.t[1] === '>') return false;
      const l = (o.regels ??= []); l.push(kindzin(n.t.slice(1).trim(), n.nr));
      if (n.kids.length || o.per_regel) { o.per_regel ??= []; while (o.per_regel.length < l.length - 1) o.per_regel.push([]); o.per_regel.push(gevolgen(n)); }
      return true;
    },
    einde: (o) => (n) => n.t[0] === '-' && n.t[1] !== '>' && !!(o.tekst ??= []).push(kindzin(n.t.slice(1).trim(), n.nr)),
    spoor: (o) => (n) => {
      const m = /^(\S+)(?: (\S+))?: (.*)$/.exec(n.t); if (!m) return false;
      if (m[2]) (o.plaat ??= {})[m[1]] = m[2];
      if (!o.tekst) sporen.push([o, nu]);
      (o.tekst ??= {})[m[1]] = m[3]; kinderzin.push([n.nr, m[3]]);
      return true;
    },
    spel: (o) => (n) => { const m = /^uit\s+(\S+)$/.exec(n.t); if (m) (o.uit ??= {})[m[1]] = gevolgen(n); return !!m; },
  };
  KOP.ding.ook = ['tik', 'met <voorwerp>']; KOP.gesprek.ook = ['start', 'met <voorwerp>', 'knoop']; KNOOP.ook = ['> kaartje']; KOP.leesding.ook = ['- regel']; KOP.einde.ook = ['- zin']; KOP.spoor.ook = ['waarde plaat: zin']; KOP.spel.ook = ['uit <uitkomst>', 'json in'];
  const MOET = { gesprek: { start: '"start -> knoop"', knopen: '"knoop ..."' }, leesding: { regels: 'een regel met - ervoor' }, hint: { zeg: 'een dierzin' }, doel: { klaar: '"klaar <voorwaarde>"' }, spoor: { als: '"als <voorwaarde>"', per: '"per <loting>"', tekst: '"waarde plaat: zin"' }, einde: { als: '"als <voorwaarde>"', tekst: 'een regel met - ervoor' }, aankomst: { dan: 'een gevolg' }, nalezen: { dan: 'een gevolg' }, dracht: { stuk: '"stuk <kledingstuk>"' }, praatje: { plek: '"plek <plek>"', wie: '"wie <figuur>, <figuur>"', zeg: 'een dierzin' }, kleedpraat: { zeg: 'een dierzin' }, spel: { uit: '"uit <uitkomst>"' } };
  for (const T of Object.values(KOP)) (T.ook ??= []).includes('json <sleutel>') || T.ook.push('json <sleutel>');

  // ---- de kopregels
  const top = boom(tekst, fout), knoopNr = {}, kopNr = {};
  const figuren = new Set(top.map((n) => /^figuur (\w+)/.exec(n.t)?.[1]).filter((x) => x));
  const isFiguur = (f) => figuren.has(f) || !!a.figuren?.[f];
  for (const n of top) { const m = /^kort (\w+): (.*)$/.exec(n.t); if (m) probeer(n, () => { if (kort[m[1]] !== undefined || WOORD[m[1]]) mis(`"${m[1]}" bestaat al`); kort[m[1]] = V(m[2]); }); }
  for (const n of top) probeer(n, () => {
    const m = /^([\w]+)(:?)(?:\s+(.*))?$/s.exec(n.t) || mis(`dit snap ik niet: "${n.t}". Een blok begint met ${KOPPEN.join(', ')}`), k = m[1], rest = m[3] || '';
    if (m[2] && LOS[k]) { leeg(n); if (a[k] !== undefined) mis(`"${k}" staat er al`); a[k] = LOS[k] === 'n' ? getal(rest) : LOS[k] === 'j' ? rest === 'ja' || mis(`${k}: ja (is ze nog niet af, laat de regel dan weg)`) : LOS[k] === 'v' ? (NIVEAUS.includes(rest) ? rest : mis(`niveau "${rest}" ken ik niet${lijkt(rest, NIVEAUS)}; wel: ${NIVEAUS.join(', ')} (geen regel = E4)`)) : rest || mis(`achter "${k}:" mist iets`); return; }
    if (k === 'kort') return;
    if (k === 'json') {
      const j = /^(\w+)(?:\s+([^\s[{"]+))?(?:\s+(.*))?$/.exec(rest) || mis('schrijf: json <sleutel>, met de JSON eronder');
      if (!BOVEN.includes(j[1])) mis(`sleutel "${j[1]}" ken ik niet${lijkt(j[1], BOVEN)}`);
      const v = n.rauw ? blok(n) : verrijk(json(j[3] ?? j[2]));
      if (n.rauw && j[2]) (a[j[1]] ??= {})[j[2]] = v; else if (a[j[1]] !== undefined) mis(`"${j[1]}" staat er al`); else a[j[1]] = v;
      return;
    }
    if (k === 'afgeleid') {                                                  // afgeleid wind: ja als wind_terug; nee
      const h = /^(\S+): (.*)$/.exec(rest) || mis('schrijf: afgeleid naam: waarde als voorwaarde; waarde'); leeg(n);
      (a.afgeleid ??= {})[h[1]] = knip(h[2], ';').map((p) => { const q = /^(\S+)(?:\s+als\s+(.*))?$/.exec(p) || mis(`"${p}": schrijf waarde als voorwaarde`); return [q[1], q[2] ? V(q[2]) : null]; });
      return;
    }
    if (k === 'vast') { if (!/^\w+$/.test(rest)) mis('schrijf: vast naam, met de zinnen eronder'); if (a.vast?.[rest]) mis(`vast ${rest} is er al`); (a.vast ??= {})[rest] = zinnen(n); return; }
    if (k === 'lied') { a.lied = []; for (const r of n.kids) probeer(r, () => { const h = /^(\w+): (\S+) (\d+)$/.exec(r.t) || mis('schrijf: vlag: leesding regelnummer'); const o = { vlag: h[1], id: null, tekst: null }; meld('leesvlag', h[1]); meld('leesding', h[2]); a.lied.push(o); lied.push([o, h[2], +h[3], r.nr]); }); return; }
    if (k === 'lintjes') { leeg(n); for (const p of knip(rest.replace(/^:/, ''), ',')) { const [plek, id] = p.split(/\s+/); meld('plek', plek); (a.verzamel ??= []).push({ id: id || 'lint_' + plek, plek }); } return; }
    if (k === 'grapje') {                                                    // een klikgrapje met een andere zin
      const h = /^(\S+\/\S+): (.*)$/.exec(rest) || mis('schrijf: grapje plek/id: zin'), o = { zin: h[2] };
      for (const r of n.kids) probeer(r, () => { const d = /^(derde:|als|uit) (.*)$/.exec(r.t) || mis('onder een grapje mag: derde: zin, als <voorwaarde>, uit <voorwaarde>'); if (d[1] === 'derde:') o.derde_zin = d[2]; else o[d[1]] = V(d[2]); });
      ((a.wereld ?? mis('zet "json wereld" boven de grapjes')).grapjes ??= {})[h[1]] = o; meld('plek', h[1].split('/')[0]); return;
    }
    if (k === 'bladzij') { for (const r of n.kids) probeer(r, () => inLijst(bladzij, r, (q) => (q.t[0] === '-' ? kindzin(q.t.slice(1).trim(), q.nr) : mis('op een bladzij staan alleen regels met - ervoor')), 'een regel met - ervoor')); return; }
    if (isFiguur(k) && m[2]) mis('deze dierzin staat helemaal links: spring in onder het blok waar hij bij hoort');
    const T = KOP[k] || mis(`"${k}" ken ik niet${lijkt(k, [...KOPPEN, ...Object.keys(LOS)])}. Een blok begint met ${KOPPEN.join(', ')}`);
    if (m[2]) mis(`na "${k}" hoort een naam, geen dubbele punt`);
    const i = rest.search(/(^|\s)\|(\s|$)/), voor = i < 0 ? rest : rest.slice(0, i).trim(), achter = i < 0 ? '' : rest.slice(i).trim().slice(1);
    const h = T.tekst ? /^(.*?):(?:\s+(.*))?$/s.exec(voor) : null;
    if (T.tekst && !h?.[2]) mis(`schrijf: ${k} naam: ${T.tekst === 'uit' ? 'waarde, waarde' : T.tekst}`);
    const w = knip(h ? h[1] : voor, ' '), id = T.map || T.rij ? w.shift() ?? mis(`"${k}" heeft een naam nodig`) : '';
    if (T.map && !/^[\w/]+$/.test(id)) mis(`"${id}" kan geen naam zijn: alleen a-z, 0-9, _ (en bij een ding: plek/ding)`);
    const obj = {};
    for (const p of T.pos || []) {
      const [veld, ref] = p.split('@'); let x = w.shift();
      if (x === undefined) mis(`na "${k}${id && ' ' + id}" mist: ${veld}`);
      if (ref === 'ligplek') { if (x === 'lot') { x = { lot: w.shift() ?? mis('welke loting?') }; meld('lot', x.lot); } else meld('plek', x); } else if (ref === 'staplek') { const [q, s] = x.split('/'); meld('plek', q); x = q; if (s) { obj.plek = q; obj.staplek = s; meld('staplek', s, q); } } else if (/^(figuur|plek)$/.test(ref) && /[,*]/.test(x)) { if (x !== '*') { x = x.split(','); for (const y of x) meld(ref, y); } } else if (ref) meld(ref, x);
      obj[veld] = ref ? x : woordUit(x);
    }
    if (w.length) mis(`te veel op deze regel: "${w.join(' ')}"${T.v[w[0]] ? '. Zet een | voor wat erbij hoort' : ''}`);
    if (h) { obj[T.tekst] = T.lijst ? knip(h[2], ',') : h[2]; if (k === 'doel') kinderzin.push([n.nr, h[2]]); }
    if (k === 'ding') meld('ding', id);
    if (k === 'gesprek') { gesprekNu = id; knoopNr[id] = {}; }
    lijf(obj, T, achter, n.kids, EXTRA[k]?.(obj, id));
    if (k === 'gesprek') {                                                   // `met` staat vooraan in de json; zonder "dier ..." is het gesprek met de figuur van die naam
      const { dier = id, ...rest_ } = obj; meld('figuur', dier); for (const q in obj) delete obj[q]; Object.assign(obj, { met: dier }, rest_);
    }
    for (const [q, wat] of Object.entries(MOET[k] || {})) if (obj[q] === undefined && !(q === 'uit' && obj.vrij)) fout(n.nr, `${k}${id && ' ' + id} mist nog ${wat}`);
    if (obj.x !== undefined) namen.splice(0, namen.length, ...namen.filter((q) => !(q.soort === 'staplek' && q.nr === n.nr)));   // een eigen plaats: geen staplek nodig
    if (T.map) { if (a[T.bak]?.[id]) mis(`${k} "${id}" is er al (regel ${kopNr[k + id] ?? '?'})`); (a[T.bak] ??= {})[id] = obj; kopNr[k + id] = n.nr; } else if (T.rij) { meld('figuur', id); ((a[T.bak] ??= {})[id] ??= []).push(obj); } else if (T.een) { if (a[T.bak]) mis(`"${k}" is er al`); a[T.bak] = obj; } else {
      if (obj.id && k !== 'loting' && (a[T.bak] || []).some((x) => x.id === obj.id)) mis(`${k} "${obj.id}" is er al`);
      (a[T.bak] ??= []).push(obj);
    }
  });
  for (const k of ['id', 'nummer', 'titel', 'formaat']) if (a[k] === undefined) fout(1, `bovenaan mist "${k}: ..."`);

  toewijzen(a, { oud: oud?.id === a.id ? oud : null, fout, nrVan });
  for (const [o, l, r, nr] of lied) { const z = a.leesdingen?.[l]?.regels?.[r - 1]; if (z) { o.id = z[0]; o.tekst = z[1]; } else if (a.leesdingen?.[l]) fout(nr, `leesding ${l} heeft geen regel ${r}`); }
  for (const [o, nr] of sporen) {
    const w = (a.lotingen || []).find((l) => l.id === o.per)?.uit || a.afgeleid?.[o.per]?.map((x) => x[0]);
    if (!w) fout(nr, `spoor ${o.id}: "per ${o.per}" is geen loting en geen afgeleid`); else for (const x of w) if (!o.tekst[x]) fout(nr, `spoor ${o.id}: er mist een zin voor "${x}"`);
  }
  if (bladzij.length) nummer(bladzij, `b${a.nummer}`, fout, nrVan);
  keurNamen(a, { namen, pers, fout, letop, dal, kleren, plekken, platen, dracht, bladzij });
  const vaste = new Set(zinnenVan({ vast: a.vast }).map((z) => z.arr));
  for (const { arr } of zinnenVan(a)) if (nrVan.has(arr)) keurZin(nrVan.get(arr), tekstVan(arr), arr.length === 2 ? 'kind' : 'dier', vaste.has(arr) ? 'E4' : undefined);      // de vaste zinnen zijn van alle verhalen
  for (const [nr, t] of kinderzin) keurZin(nr, t, 'kind');
  function keurZin(nr, t, rol, niveau = niveauVan(a)) { for (const v of t.includes('{') ? (dal ? varianten(t, dal) : []) : [{ tekst: t }]) { const r = toetsZin(v.tekst, rol, niveau); if (!r.goed) letop.push([nr, `"${v.tekst}": ${r.fouten.join('; ')}`]); } }
  const rij = (l) => { const gezien = new Set(); return l.sort((x, y) => x[0] - y[0]).filter((x) => !gezien.has(x.join()) && gezien.add(x.join())); };
  return { json: a, fouten: rij(fouten), letop: rij(letop), bladzij };
}

// ------------------------------------------------------------------ zin-id's
/** Alle zinnen met een id, op volgorde, met hun plek ("dons_welkom"). arr = [id, wie, gevoel, tekst] of [id, tekst]. */
function zinnenVan(a) {
  const uit = [], gezien = new Set();
  const geef = (arr, plek, soort = '') => { if (Array.isArray(arr) && !gezien.has(arr)) { gezien.add(arr); uit.push({ arr, plek, soort }); } };
  const zs = (l, p) => { for (const z of l || []) if (Array.isArray(z)) geef(z, p); else if (z?.per) for (const [k, x] of Object.entries(z)) if (k !== 'per') zs(x, `${p}_${k}`); };
  const gs = (l, p) => { for (const g of l || []) if (g[0] === 'zeg' || g[0] === 'kijk') zs(g.slice(1), p); else if (g[0] === 'als') { gs(g[2], p); gs(g[3], p); } };
  for (const [v, d] of Object.entries(a.voorwerpen || {})) { zs(d.kijk, `ding_${v}`); zs(d.pak, `pak_${v}`); gs(d.doe, `ding_${v}`); }
  for (const [s, d] of Object.entries(a.dingen || {})) { const p = `ding_${s.replace('/', '_')}`; zs(d.kijk, `${p}_kijk`); (d.doe || []).forEach((r, i) => gs(r.dan, `${p}_doe${i + 1}`)); }
  for (const [g, G] of Object.entries(a.gesprekken || {})) for (const [k, K] of Object.entries(G.knopen || {})) {
    zs(K.zeg, `${g}_${k}`); gs(K.dan, `${g}_${k}`);
    for (const c of K.kies || []) { geef(c.zin, `${g}_${k}_k_${c.id}`, 'kaart'); zs(c.zeg, `${g}_${k}_${c.id}`); gs(c.dan, `${g}_${k}_${c.id}`); }
  }
  for (const [l, d] of Object.entries(a.leesdingen || {})) { for (const r of d.regels || []) geef(r, `lees_${l}`); zs(d.voor, `lees_${l}_voor`); zs(d.na, `lees_${l}_na`); gs(d.dan, `lees_${l}_dan`); for (const g of d.per_regel || []) gs(g, `lees_${l}_dan`); }
  for (const h of a.hints || []) zs(h.zeg, `hint_${h.id}`);
  for (const [n, l] of Object.entries(a.vast || {})) zs(l, `vast_${n}`);
  for (const r of a.einde?.tekst || []) geef(r, 'einde');
  for (const r of a.aankomst || []) gs(r.dan, `aankomst_${r.plek}`);
  for (const r of a.na_lezen || []) gs(r.dan, `nalezen_${r.plek}`);
  for (const r of a.gesprekjes || []) zs(r.zeg, `praatje_${r.id}`);
  for (const [f, l] of Object.entries(a.kleedpraat || {})) for (const r of l) zs(r.zeg, `kleed_${f}`);
  for (const [s, d] of Object.entries(a.spelen || {})) { zs(d.hints, `spel_${s}_hint`); for (const [u, l] of Object.entries(d.uit || {})) gs(l, `spel_${s}_${u}`); losse(d.in, `spel_${s}`, 'spel'); }
  gs(a.beloning?.dan, 'beloning'); zs(a.begin?.zinnen, 'vooraf');
  losse(a, '', 'los');                                                     // en wat er nog in JSON-blokken staat
  function losse(x, p, soort) {
    if (Array.isArray(x)) {
      if ((x.length === 4 || x.length === 5) && GEVOEL.includes(x[2]) && typeof x[3] === 'string' && (x[0] === null || typeof x[0] === 'string')) geef(x, p, soort);
      else if (x.length === 2 && typeof x[1] === 'string' && (x[0] === null || /^[ab]\d+_/.test(x[0]))) geef(x, p, soort); else for (const y of x) losse(y, p, soort);
    } else if (x && typeof x === 'object') for (const [k, y] of Object.entries(x)) if (soort === 'spel') losse(y, p, soort); else if (!(p === '' && k === 'lied')) losse(y, p ? `${p}_${k}` : k, soort);
  }
  return uit;
}
/** Een kort id voor een kaartje: het langste woord van de zin. */
function kaartId(zin, bezet) {
  const w = zin.toLowerCase().normalize('NFD').replace(/[^a-z0-9 ]/g, '').split(/\s+/).sort((x, y) => y.length - x.length)[0] || 'kaart';
  let id = w; for (let i = 2; bezet.has(id); i++) id = w + i;
  return id;
}
/** Geeft elke zin zonder id er een. Eerst wat vast staat, dan wat de zin de vorige keer had (zelfde tekst, liefst zelfde plek), dan een vrij nummer op zijn plek. */
function toewijzen(a, { oud = null, fout = () => {}, nrVan = new WeakMap() } = {}) {
  for (const [g, G] of Object.entries(a.gesprekken || {})) for (const [k, K] of Object.entries(G.knopen || {})) {
    const vast = new Set((K.kies || []).map((c) => c.id).filter((x) => x)), was = [...(oud?.gesprekken?.[g]?.knopen?.[k]?.kies || [])];
    for (const c of K.kies || []) if (!c.id) { const i = was.findIndex((w) => w.zin[1] === c.zin[1] && !vast.has(w.id)); if (i >= 0) { c.id = was[i].id; vast.add(c.id); } }
    for (const c of K.kies || []) if (!c.id) { c.id = kaartId(c.zin[1], vast); vast.add(c.id); }
  }
  const items = zinnenVan(a), voor = `a${a.nummer}_`, bezet = new Map(), inhoud = (z) => (z.length === 2 ? '' : z[1] + '|') + tekstVan(z);
  for (const { arr } of items) if (arr[0]) {
    if (bezet.has(arr[0]) && bezet.get(arr[0]) !== tekstVan(arr)) fout(nrVan.get(arr) ?? 1, `zin-id ${arr[0]} wordt al gebruikt voor een andere zin: "${bezet.get(arr[0])}"`);
    bezet.set(arr[0], tekstVan(arr));
  }
  if (oud) {
    const vrij = new Map(), plekken = new Map();
    const bij = (m, s, z) => (m.get(s) || m.set(s, []).get(s)).push(z);
    for (const { arr, plek } of zinnenVan(oud)) { bij(vrij, inhoud(arr), arr[0]); bij(plekken, `${plek}|${inhoud(arr)}`, arr[0]); }
    for (const [m, sleutel] of [[plekken, (i) => `${i.plek}|${inhoud(i.arr)}`], [vrij, (i) => inhoud(i.arr)]])
      for (const i of items) if (!i.arr[0]) { const id = (m.get(sleutel(i)) || []).find((x) => x && !bezet.has(x)); if (id) { i.arr[0] = id; bezet.set(id, tekstVan(i.arr)); } }
  }
  const tel = {};
  for (const { arr, plek, soort } of items) {
    const p = voor + plek.toLowerCase().replace(/[^a-z0-9_]/g, '_'), n = (tel[p] = (tel[p] || 0) + 1);
    if (arr[0]) continue;
    let id = soort === 'kaart' ? p : `${p}_${n}`; for (let i = n + 1; bezet.has(id); i++) id = `${p}_${i}`;
    arr[0] = id; bezet.set(id, tekstVan(arr));
  }
}
/** De regels van een bladzij: b2_1, b2_omroeper_1 ... */
function nummer(l, p, fout, nrVan) { let n = 0; for (const z of l) if (Array.isArray(z)) z[0] ??= `${p}_${++n}`; else for (const k in z) if (k !== 'per') nummer(z[k], `${p}_${k}`, fout, nrVan); }

// ------------------------------------------------------------------ bestaat elke naam?
function keurNamen(a, { namen, pers, fout, letop, dal, kleren, plekken, platen, dracht, bladzij }) {
  const W = a.wereld, ds = dal?.waarden, sleutels = (o) => Object.keys(o || {});
  const plek = W && new Set([...(W.plekken || []), ...(W.uitstapjes || []), ...(W.wegen || []).flat(), ...sleutels(W.erbij)]);
  const gezet = new Set((a.lied || []).map(() => '')), gelezen = new Set(namen.filter((n) => n.soort === 'leesvlag').map((n) => n.naam));
  (function zoek(x) {
    if (Array.isArray(x)) { if (x[0] === 'zet' && typeof x[1] === 'string') gezet.add(x[1]); x.forEach(zoek); } else if (x && typeof x === 'object') { if (typeof x.zet === 'string') gezet.add(x.zet); Object.values(x).forEach(zoek); }
  })(a);
  const dalWaarden = (naam) => { const [n, deel] = naam.split('.'), d = ds?.[n]; if (!d) return null; if (deel) return sleutels(d.delen?.[deel - 1]); return d.uit || (d.delen ? d.delen.map(sleutels).reduce((x, y) => x.flatMap((p) => y.map((q) => `${p}_${q}`))) : null); };
  const loting = (naam) => (a.lotingen || []).find((l) => l.id === naam);
  const uit = { figuur: () => [...sleutels(a.figuren), '*'], wie: () => [...sleutels(a.figuren), 'speler', 'maatje'], ieder: () => [...sleutels(a.figuren), 'speler', 'maatje', '*'], voorwerp: () => sleutels(a.voorwerpen), gesprek: () => sleutels(a.gesprekken), leesding: () => sleutels(a.leesdingen), spel: () => sleutels(a.spelen), lot: () => (a.lotingen || []).map((l) => l.id), soort: () => SOORTEN, plaat: () => platen && sleutels(platen), plek: () => plek && [...plek], dal: () => ds && sleutels(ds) };
  const heet = { wie: 'figuur', ieder: 'figuur', lot: 'loting', dal: 'dalwaarde', soort: 'soort leesding', leesvlag: 'vlag' };
  let zonderDal = 0;
  for (const { nr, soort, naam, bij } of namen) {
    let kan = uit[soort]?.();
    if (soort === 'leesvlag') { if (!String(naam).includes(':') && !gezet.has(naam)) fout(nr, `vlag "${naam}" wordt nergens gezet${lijkt(naam, gezet)}`); continue; }
    if (soort === 'dal' && !ds) { zonderDal ||= nr; continue; }
    if (soort === 'dal') kan = [...kan, ...kan.flatMap((n) => (ds[n].delen || []).map((_, i) => `${n}.${i + 1}`))];
    if (soort === 'lotwaarde') { const l = loting(bij); if (l && !l.uit.includes(naam)) fout(nr, `loting ${bij} heeft geen waarde "${naam}"${lijkt(naam, l.uit)}; wel: ${l.uit.join(', ')}`); continue; }
    if (soort === 'waarde') { const w = dalWaarden(bij); if (w && !w.includes(naam)) fout(nr, `dal ${bij} heeft geen waarde "${naam}"${lijkt(naam, w)}; wel: ${w.slice(0, 12).join(', ')}`); continue; }
    if (soort === 'knoop') { const g = a.gesprekken?.[bij]; if (g && naam !== 'einde' && !g.knopen?.[naam]) fout(nr, `knoop "${naam}" is er niet in gesprek ${bij}${lijkt(naam, sleutels(g.knopen))}`); continue; }
    if (soort === 'dracht') { for (const s of String(naam).split('+')) if (dracht && s && !dracht.has(s)) letop.push([nr, `"${s}" kan een bewoner nog niet op hebben${lijkt(s, dracht)}`]); continue; }
    if (soort === 'stuk') { if (kleren && naam && !kleren[String(naam).split('/')[0]]) letop.push([nr, `kledingstuk "${naam}" staat nog niet in beeld/kleren.json${lijkt(naam, sleutels(kleren))}`]); continue; }
    if (soort === 'toonding' && !String(naam).includes('/')) continue;          // een ding op de plek waar je bent
    if (['ding', 'toonding', 'staplek'].includes(soort)) {
      const [p, d] = soort === 'staplek' ? [bij, naam] : String(naam).split('/'), pl = plekken?.(p), extra = W?.erbij?.[p] || {}, blijvend = dal?.erbij?.[p] || {};
      if (soort !== 'staplek' && !d) { fout(nr, `"${naam}": een ding schrijf je als plek/ding`); continue; }
      if (soort !== 'staplek' && plek && !plek.has(p)) { fout(nr, `plek "${p}" ken ik niet${lijkt(p, plek)}`); continue; }
      const er = soort !== 'staplek' ? [pl, extra, blijvend].flatMap((x) => (x?.dingen || []).map((y) => y.id)) : [pl, extra, blijvend].flatMap((x) => sleutels(x?.staan));
      if (pl && !er.includes(d)) letop.push([nr, `op ${p} staat nog geen ${soort.replace('toon', '')} "${d}"${lijkt(d, er)}`]);
      continue;
    }
    if (soort === 'plaat') { if (kan && !kan.includes(naam)) letop.push([nr, `plaatje "${naam}" staat nog niet in beeld/gemeen.json${lijkt(naam, kan)}`]); continue; }
    if (kan && !kan.includes(naam)) fout(nr, `${heet[soort] || soort} "${naam}" ken ik niet${lijkt(naam, kan)}${kan.length < 13 ? `; wel: ${kan.join(', ')}` : ''}`);
  }
  if (zonderDal) letop.push([zonderDal, 'spel/verhaal/dal.json is er nog niet: de namen achter "dal" zijn niet nagekeken']);
  for (const { nr, naam, l } of pers) {
    const isDal = naam.startsWith('dal.'), w = naam === 'speler' ? (a.spelers || []).map((s) => s.id) : naam === 'hoe' ? ['lees', 'tik'] : isDal ? dalWaarden(naam.slice(4)) : loting(naam)?.uit || a.afgeleid?.[naam]?.map((x) => x[0]);
    if (!w) { if (!isDal) fout(nr, `? ${naam}: dat is geen loting en geen afgeleid${lijkt(naam, [...uit.lot(), ...sleutels(a.afgeleid), 'speler'])}`); else if (ds) fout(nr, `? ${naam}: die dalwaarde ken ik niet${lijkt(naam.slice(4), sleutels(ds))}`); continue; }
    for (const k in l) if (k !== 'per' && k !== 'anders' && !w.includes(k)) fout(nr, `? ${naam} heeft geen waarde "${k}"${lijkt(k, w)}; wel: ${w.join(', ')}`);
    const mist = l.anders ? [] : w.filter((x) => !l[x]); if (mist.length) fout(nr, `? ${naam}: er mist ${mist.map((x) => `"? ${naam} ${x}"`).join(' en ')} (of "? anders")`);
  }
  if (ds) for (const m of new Set(JSON.stringify([a, bladzij]).match(/\{\w+(\.\d+)?#?\}/g))) { const n = m.slice(1, -1).replace('#', '').split('.')[0]; if (!ds[n]) fout(1, `${m} in een zin: die dalwaarde ken ik niet${lijkt(n, sleutels(ds))}`); }
  for (const { nr, soort, naam } of namen) if (soort === 'zetvlag' && !gelezen.has(naam)) letop.push([nr, `vlag "${naam}" wordt gezet, maar nergens gebruikt`]);
}

// ------------------------------------------------------------------ van json naar script
function zegV(v) {
  if (v === null) return 'altijd';
  const naam = (x) => (typeof x === 'number' ? String(x) : /^[^\s(),"[\]]+$/.test(x) ? x : JSON.stringify(x));
  const een = (x) => (Array.isArray(x) && (x[0] === 'en' || x[0] === 'of') ? `(${rij(x)})` : rij(x));
  const rij = (x) => { if (typeof x === 'string') return x; const [k, ...r] = x; return k === 'en' || k === 'of' ? r.map(een).join(` ${k} `) : k === 'niet' ? `niet ${een(r[0])}` : k === 'min' ? `min ${r[0]} van (${r.slice(1).map(rij).join(', ')})` : [k, ...r.map(naam)].join(' '); };
  try { const t = rij(v); if (gelijk(leesV(t), v)) return t; } catch { /* dan maar als JSON */ }
  return JSON.stringify(v);
}
function zegG(g) {
  const stap = (s) => { const t = Object.values(s).flat().map((x) => (x === true ? '' : String(x))).filter((x) => x).join(' '), u = `${Object.keys(s)[0]} ${t}`.trim(); try { return gelijk(leesStap(u), s) ? u : JSON.stringify(s); } catch { return JSON.stringify(s); } };
  const w = (x) => (typeof x === 'number' ? String(x) : typeof x === 'string' ? alsWoord(x) : JSON.stringify(x));
  try { const t = g[0] === 'toon' ? `toon ${g[1]}: ${g[2].map(stap).join(', ')}` : g.map(w).join(' '); if (gelijk(leesG(t), g)) return t; } catch { /* dan maar als JSON */ }
  return JSON.stringify(g);
}

/** Het script van een json. Wat er niet in past, komt er als JSON-blok in; de uitkomst is altijd heen en terug nagerekend. */
export function terug(a, { bladzij = null } = {}) {
  // Welke zin heeft een ander id dan het gereedschap zou kiezen? Die krijgt het erbij in het script.
  const hoort = (alles) => {
    const echt = zinnenVan(a), kaarten = (x) => Object.values(x.gesprekken || {}).flatMap((g) => Object.values(g.knopen || {}).flatMap((k) => k.kies || [])), ek = kaarten(a);
    const z = new Set(), c = new Set();
    if (alles) { echt.forEach((_, i) => z.add(i)); ek.forEach((_, i) => c.add(i)); } else {
      echt.forEach((e, i) => e.soort === 'los' && z.add(i));
      for (let meer = true; meer;) {
        meer = false;
        const b = structuredClone(a), bi = zinnenVan(b), bk = kaarten(b);
        bi.forEach((e, i) => { if (!z.has(i)) e.arr[0] = null; }); bk.forEach((k, i) => { if (!c.has(i)) k.id = null; });
        toewijzen(b);
        bk.forEach((k, i) => { if (k.id !== ek[i].id) { c.add(i); meer = true; } });
        if (!meer) bi.forEach((e, i) => { if (e.arr[0] !== echt[i].arr[0]) { z.add(i); meer = true; } });
      }
    }
    return [new Set([...z].map((i) => echt[i].arr)), new Set([...c].map((i) => ek[i]))];
  };
  const rauw = new Set();
  for (let poging = 0; ; poging++) {
    const [zVast, cVast] = hoort(poging > 30), t = maak(a, rauw, zVast, cVast, bladzij), { json: b } = schrijf(t);
    if (zelfde(a, b)) return { tekst: t, precies: gelijk(a, b), rauw: [...rauw] };
    if (poging > 60) throw new Error('deze json krijg ik niet heen en terug: ' + [...rauw].join(', '));
    const kapot = [];
    for (const k in a) if (!zelfde(a[k], b[k])) { if (KOP[k] || !Object.values(KOP).some((K) => K.bak === k && K.map)) kapot.push(k); else for (const q in a[k]) if (!zelfde(a[k][q], b[k]?.[q])) kapot.push(`${k} ${q}`); }
    const nieuw = kapot.filter((k) => !rauw.has(k));
    if (nieuw.length) nieuw.forEach((k) => rauw.add(k)); else poging = Math.max(poging, 30);
  }
}

function maak(a, rauw, zVast, cVast, bladzij) {
  const uit = [], sp = (d) => '  '.repeat(d), zeg = (d, t) => uit.push(sp(d) + t);
  const jsonblok = (d, kop, v) => { const een = `json ${kop} ${JSON.stringify(v)}`; if (!kop.includes(' ') && een.length < 60 && (typeof v !== 'object' || v === null || d)) zeg(d, een); else { zeg(d, `json ${kop}`); for (const r of netjes(v, 170, sp(d + 1)).split('\n')) uit.push(r.startsWith(sp(d + 1)) ? r : sp(d + 1) + r); } };
  const dier = (z) => { const [id, wie, gevoel, t, plaat] = z; return `${wie}${gevoel === 'neutraal' ? '' : ' ' + gevoel}${zVast.has(z) ? ` [${id}]` : ''}: ${t}${plaat ? ` | ${plaat}` : ''}`; };
  const kind = (z) => `${zVast.has(z) ? `[${z[0]}] ` : ''}${z[1]}`;
  const zinnen = (d, l, een = dier) => l.forEach((z, i) => {
    if (Array.isArray(z)) return zeg(d, een(z));
    if (l[i - 1]?.per === z.per) zeg(d, '?');
    for (const k in z) if (k !== 'per') { zeg(d, k === 'anders' ? '? anders' : `? ${z.per} ${k}`); zinnen(d + 1, z[k], een); }
    return 0;
  });
  const gevolgen = (d, l, bloot) => {                                       // bloot: hier zouden losse dierzinnen bij `zeg` horen
    let rij = [];
    const klaar = () => { if (rij.length) zeg(d, rij.join('; ')); rij = []; };
    l.forEach((g, i) => {
      if (g[0] === 'zeg' && !(bloot && i === 0) && l[i - 1]?.[0] !== 'zeg') { klaar(); zinnen(d, g.slice(1)); } else if (g[0] === 'zeg' || g[0] === 'kijk') { klaar(); zeg(d, g[0]); zinnen(d + 1, g.slice(1)); } else if (g[0] === 'als') {
        klaar(); zeg(d, `als ${zegV(g[1])}`); gevolgen(d + 1, g[2]); if (g[3]) { zeg(d, 'anders'); gevolgen(d + 1, g[3]); }
      } else { rij.push(zegG(g)); if (rij.join('; ').length > 100) klaar(); }
    });
    klaar();
  };
  const eigen = (type, k, v) => {
    const s = type[0];
    if (k === 'naar' && typeof v === 'string') return `-> ${v}`;
    if (s === 'n' && typeof v === 'number') return `${k} ${v}`;
    if (s === 'b' && typeof v === 'boolean') return v ? k : `${k} nee`;
    if (s === 'V') return `${k} ${zegV(v)}`;
    if (s === 'l' && Array.isArray(v) && v.length) return `${k} ${v.map(alsWoord).join(', ')}`;
    if (s === 'w' && typeof v === 'string') return `${k} ${/^[^;|"\s][^;|"]*$/.test(v) && !/->|\s$/.test(v) ? v : JSON.stringify(v)}`;
    return null;
  };
  /** Kopregel met alles wat erachter past, dan de rest eronder. `speciaal` = {sleutel: functie die het zelf schrijft}. */
  function blok(d, kop, o, T, klaar = [], speciaal = {}) {
    const achter = [], onder = []; let vol = false;
    const ks = Object.keys(o).filter((k) => !klaar.includes(k)), g = ks.indexOf(T.g), z = ks.indexOf(T.z);
    if (z >= 0 && g >= 0 && z > g) { ks.splice(z, 1); ks.splice(g, 0, T.z); }
    for (const k of ks) {
      const e = !speciaal[k] && T.v[k] && !'ZGt'.includes(T.v[k]) ? eigen(T.v[k], k, o[k]) : null;
      if (e && !vol && [kop, ...achter, e].join('; ').length < 175) { achter.push(e); continue; }
      vol = vol || !(T.v[k] === 't');
      onder.push(() => {
        if (speciaal[k]) speciaal[k](o[k]); else if (e) zeg(d + 1, e); else if (T.v[k] === 't') zeg(d + 1, `${k}: ${o[k]}`);
        else if (Array.isArray(o[k]) && o[k].length && k === T.z) zinnen(d + 1, o[k]); else if (Array.isArray(o[k]) && o[k].length && k === T.g) gevolgen(d + 1, o[k], !!T.z);
        else if (Array.isArray(o[k]) && o[k].length && T.v[k] === 'Z') { zeg(d + 1, k); zinnen(d + 2, o[k]); } else jsonblok(d + 1, k, o[k]);
      });
    }
    const a2 = achter.length ? (/^(tik|met|start)$/.test(kop.split(' ')[0]) ? (kop.startsWith('met') ? '; ' : ' ') : ' | ') + achter.join('; ') : '';
    zeg(d, (kop + a2).replace(/; -> /g, ' -> ')); onder.forEach((f) => f());
  }
  const SPECIAAL = {
    ding: () => ({ doe: (l) => { for (const r of l) if (r.met) blok(1, `met ${r.met}`, r, TIK, ['met']); else blok(1, 'tik', r, TIK); } }),
    gesprek: () => ({
      start: (l) => l.forEach((s) => blok(1, 'start', s, START)),
      geef: (l) => { for (let i = 0; i < l.length;) { const rest = ({ met, ...r }) => JSON.stringify(r); let j = i + 1; while (j < l.length && rest(l[j]) === rest(l[i])) j++; blok(1, `met ${l.slice(i, j).map((x) => x.met).join(', ')}`, l[i], START, ['met']); i = j; } },
      knopen: (ks) => { for (const [k, K] of Object.entries(ks)) blok(1, `knoop ${k}`, K, KNOOP, [], { kies: (l) => { for (const c of l) { const id = [cVast.has(c) || zVast.has(c.zin) ? c.id : '', zVast.has(c.zin) ? c.zin[0] : ''].filter((x) => x).join(' '); blok(2, `> ${id ? `[${id}] ` : ''}${c.zin[1]}`, c, KAART, ['id', 'zin']); } } }); },
    }),
    leesding: (o) => ({ regels: (l) => l.forEach((r, i) => { zeg(1, `- ${kind(r)}`); if (o.per_regel?.[i]) gevolgen(2, o.per_regel[i]); }), ...(o.per_regel ? { per_regel: () => {} } : {}) }),
    einde: () => ({ tekst: (l) => l.forEach((r) => zeg(1, `- ${kind(r)}`)) }),
    spoor: (o) => ({ plaat: () => {}, tekst: (t) => { for (const k in t) zeg(1, `${k}${o.plaat?.[k] ? ' ' + o.plaat[k] : ''}: ${t[k]}`); } }),
    spel: (o) => ({ uit: (u) => { for (const k in u) { zeg(1, `uit ${k}`); gevolgen(2, u[k]); } }, in: (v) => jsonblok(1, 'in', (function kortom(x) { return !Array.isArray(x) && (!x || typeof x !== 'object') ? x : Array.isArray(x) ? (zinIn.has(x) && !zVast.has(x) ? (x.length > 2 ? dier(x) : `> ${x[1]}`) : x.map(kortom)) : Object.fromEntries(Object.entries(x).map(([k, y]) => [k, kortom(y)])); })(v)) }),
  };
  const zinIn = new Set(zinnenVan(a).map((z) => z.arr));
  const element = (soort, T, id, o) => {
    const w = T.map || T.rij ? [id] : [], klaar = [];
    for (const p of T.pos || []) { const [veld, ref] = p.split('@'); let x = o[veld]; klaar.push(veld); if (ref === 'ligplek' && x?.lot) x = `lot ${x.lot}`; if (ref === 'staplek' && o.staplek) { x += '/' + o.staplek; klaar.push('staplek'); } w.push(x === '' ? '""' : x); }
    let kop = [soort, ...w].join(' ');
    if (T.tekst) { kop += `: ${T.lijst ? o[T.tekst].join(', ') : o[T.tekst]}`; klaar.push(T.tekst); }
    if (soort === 'gesprek') { if (o.met !== id) kop += ` | dier ${o.met}`; klaar.push('met'); }
    blok(0, kop, o, T, klaar, SPECIAAL[soort]?.(o) || {});
    if (['voorwerp', 'ding', 'gesprek', 'leesding', 'hint', 'spoor', 'spel', 'aankomst', 'praatje', 'figuur'].includes(soort)) uit.push('');
  };
  uit.push('# De verhaaltaal staat uitgelegd in gereedschap/spel/SCHRIJVEN.md. Na elke verandering: node gereedschap/spel/schrijf.mjs <dit bestand>');
  for (const [k, v] of Object.entries(a)) {
    if (LOS[k]) { zeg(0, `${k}: ${LOS[k] === 'j' ? 'ja' : v}`); continue; }
    if (uit[uit.length - 1] !== '') uit.push('');
    const [soort, T] = Object.entries(KOP).find(([, K]) => K.bak === k) || [];
    if (rauw.has(k) || (!T && !['afgeleid', 'vast', 'lied', 'verzamel', 'wereld'].includes(k))) jsonblok(0, k, v);
    else if (k === 'wereld') {
      const { grapjes, ...rest } = v, los = grapjes && Object.keys(v).at(-1) === 'grapjes'; jsonblok(0, k, los ? rest : v);
      if (los) { uit.push(''); for (const [g, o] of Object.entries(grapjes)) { zeg(0, `grapje ${g}: ${o.zin}`); if (o.derde_zin) zeg(1, `derde: ${o.derde_zin}`); for (const k of ['als', 'uit']) if (o[k]) zeg(1, `${k} ${zegV(o[k])}`); } }
    } else if (k === 'afgeleid') for (const [n, l] of Object.entries(v)) zeg(0, `afgeleid ${n}: ${l.map(([w, x]) => (x === null ? w : `${w} als ${zegV(x)}`)).join('; ')}`);
    else if (k === 'vast') for (const [n, l] of Object.entries(v)) { zeg(0, `vast ${n}`); zinnen(1, l); } else if (k === 'verzamel') zeg(0, `lintjes ${v.map((l) => l.plek + (l.id === 'lint_' + l.plek ? '' : ' ' + l.id)).join(', ')}`);
    else if (k === 'lied') { zeg(0, k); for (const r of v) for (const [l, d] of Object.entries(a.leesdingen || {})) { const i = d.regels.findIndex((q) => q[0] === r.id); if (i >= 0) { zeg(1, `${r.vlag}: ${l} ${i + 1}`); break; } } } else if (T.map) for (const [id, o] of Object.entries(v)) if (rauw.has(`${k} ${id}`)) jsonblok(0, `${k} ${id}`, o); else element(soort, T, id, o);
    else if (T.rij) for (const [id, l] of Object.entries(v)) for (const o of l) element(soort, T, id, o); else if (T.een) element(soort, T, '', v); else for (const o of v) element(soort, T, '', o);
  }
  if (bladzij?.length) { if (uit[uit.length - 1] !== '') uit.push(''); zeg(0, 'bladzij'); zinnen(1, bladzij, (z) => `- [${z[0]}] ${z[1]}`); }
  return uit.join('\n').replace(/\n+$/, '') + '\n';
}

// ------------------------------------------------------------------ de opdracht
const schoon = (f, t) => { const n = `${f}.${process.pid}`; fs.writeFileSync(n, t); fs.renameSync(n, f); };
const plekken = (() => { const al = {}; return (p) => (al[p] ??= lees(path.join(SPEL, 'plekken', p, 'plek.json')) || false); })();
function hoofd(argv) {
  const vlag = (n) => { const i = argv.indexOf(n); return i >= 0 && !!argv.splice(i, 1); }, ui = argv.indexOf('--uit'), doel = ui >= 0 ? argv.splice(ui, 2)[1] : '';
  const keur = vlag('--keur'), om = vlag('--terug'), toch = vlag('--toch'), metDal = vlag('--dal'), bron = argv[0], vreemd = argv.find((x) => x.startsWith('--'));
  if (!bron || vreemd) { console.error(`${vreemd ? `${vreemd} ken ik niet. ` : ''}node schrijf.mjs [--keur] <script.txt> [--uit json] [--dal] [--toch]   of   node schrijf.mjs --terug <aflevering.json> [uit.txt]`); return 2; }
  const map = path.dirname(bron), dalpad = path.join(map, '../dal.json'), dal = lees(dalpad);
  if (om) {
    const a = JSON.parse(fs.readFileSync(bron, 'utf8')), naar = argv[1] || path.join(map, `${a.id}.txt`);
    if (fs.existsSync(naar) && !toch) { console.error(`${naar} bestaat al. Geef een andere naam, of --toch`); return 1; }
    const r = terug(a, { bladzij: dal?.bladen?.find((b) => b.afl === a.id)?.zinnen });
    schoon(naar, r.tekst);
    console.log(`${naar}: ${r.tekst.split('\n').length} regels, ${Math.round(r.tekst.length / 1024)} kB. Heen en terug: ${r.precies ? 'precies dezelfde JSON' : 'dezelfde JSON, een paar sleutels in een andere volgorde'}${r.rauw.length ? `. Als JSON gelaten: ${r.rauw.join(', ')}` : ''}`);
    return 0;
  }
  const json_ = doel || path.join(map, 'aflevering.json'), oud = lees(json_);
  const r = schrijf(fs.readFileSync(bron, 'utf8'), { oud, dal, kleren: lees(path.join(SPEL, 'beeld/kleren.json')), plekken, platen: { ...lees(path.join(SPEL, 'beeld/gemeen.json'))?.platen, ...lees(path.join(SPEL, `beeld/${path.basename(bron, '.txt').replace('aflevering', 'afl')}.json`))?.platen }, dracht: drachtstukken(path.join(SPEL, 'beeld')) });
  const naam = path.relative(process.cwd(), bron);
  if (oud && r.json.id && oud.id !== r.json.id) r.fouten.unshift([1, `${json_} is van "${oud.id}", dit script van "${r.json.id}"`]);
  if (keur) for (const [nr, t] of r.letop) console.log(`${naam}:${nr}: let op: ${t}`);
  for (const [nr, t] of r.fouten) console.error(`${naam}:${nr}: FOUT: ${t}`);
  if (r.fouten.length) { console.error(`NIET GOED: ${r.fouten.length} ${r.fouten.length === 1 ? 'fout' : 'fouten'}, er is niets geschreven`); return 1; }
  const tekst = JSON.stringify(r.json, null, 1) + '\n', anders = !fs.existsSync(json_) || fs.readFileSync(json_, 'utf8') !== tekst, z = zinnenVan(r.json);
  const wat = `${Object.keys(r.json.gesprekken || {}).length} gesprekken, ${z.filter((x) => x.soort === 'kaart').length} kaartjes, ${z.filter((x) => x.arr.length > 2).length} dierzinnen, ${Object.keys(r.json.leesdingen || {}).length} leesdingen`;
  const blad = dal?.bladen?.find((b) => b.afl === r.json.id), bladAnders = r.bladzij.length > 0 && !(blad && gelijk(blad.zinnen, r.bladzij));
  if (keur) { console.log(`GOED: ${wat}; ${r.letop.length} keer let op; de json ${anders ? 'loopt achter' : 'is bij'}`); return 0; }
  if (anders && oud && !toch && fs.statSync(json_).mtimeMs > fs.statSync(bron).mtimeMs) { console.error(`${json_} is na het script nog veranderd en zegt iets anders. Zet die verandering in het script (kijk met --terug ${json_} <kladbestand>), of gooi haar weg met --toch`); return 1; }
  if (anders) schoon(json_, tekst);
  if (bladAnders && metDal && dal) { dal.bladen = [...(dal.bladen || []).filter((b) => b.afl !== r.json.id), { afl: r.json.id, zinnen: r.bladzij }].sort((x, y) => (x.afl < y.afl ? -1 : 1)); schoon(dalpad, netjes(dal, 200) + '\n'); }
  console.log(`${json_}: ${anders ? 'gemaakt' : 'was al goed'}; ${wat}${r.letop.length ? `; ${r.letop.length} keer let op (zie --keur)` : ''}${bladAnders ? (metDal && dal ? '; de bladzij staat in dal.json' : '; de bladzij staat nog niet zo in dal.json (--dal)') : ''}`);
  return 0;
}
if (process.argv[1] && fs.realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)) process.exitCode = hoofd(process.argv.slice(2));
