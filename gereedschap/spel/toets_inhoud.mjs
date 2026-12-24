#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Leest een aflevering na op tekst en samenhang (niet op oplosbaarheid: dat doet toets_puzzels.js).
//   node toets_inhoud.mjs [aflevering.json] [--plekken ../../spel/plekken] [--beeld ../../spel/beeld] [--lijst]
//   --lijst: per regel `zin-id <tab> wie <tab> tekst`, om na te lezen: alle dierzinnen, alle kindzinnen en met --plekken ook de zinnen van de klikgrapjes (id <plek>_<grapje>, en
//   <plek>_<grapje>_derde voor de verrassing bij elke derde tik). Die zinnen gaan met --plekken ook langs de E4-toets.
// Fout (uitgang 1): een zin die niet door toets_e4.mjs komt, twee keuzes in een knoop die het oor niet uit elkaar houdt, een
// dubbel zin-id, een verwijzing naar iets dat niet bestaat. Met --plekken ook: plek, ding, staplek en uitgang bestaan in het
// gebakken beeld (of in `erbij`). Met --beeld: de platen van figuren, spelers, portretten en voorwerpen staan in de gedeelde atlassen. Een melding, geen fout: wie heeft nog geen dierentaal (gereedschap/geluid/taal.py)?
import fs from 'node:fs';
// Het niveau staat in het verhaal zelf (`niveau: M5`, SCHRIJVEN.md "Groep 5"); staat er niets, dan is het E4. Wat meer verhalen gebruiken blijft E4: de vaste zinnen (`vast`), en de klikgrapjes uit plek.json als er ook een verhaal van groep 4 komt.
// Formaat 2 (tmp/plan/seizoen/MOTOR.md 3): zinnen met een zelfgekozen naam gaan met ALLE waarden langs de toets; dalwaarden, kleren, speelvormen en de rest worden nagekeken.
import path from 'node:path';
import { toetsZin, toetsRonde, toetsTekst, kaal, niveauVan, grenzen, NIVEAUS } from './toets_e4.mjs';
import { GEVOEL, SOORTEN as ALLE_SOORTEN, BLADEREN } from './schrijf.mjs';
import { leesDal, varianten, waarden, namenIn, vul, drachtstukken } from './invul.mjs';

// Kunnen twee voorwaarden nooit tegelijk kloppen? Kijkt naar wat er in elk geval moet gelden: twee waarden van een loting, of een vlag en juist niet die vlag.
const moet = (v) => (Array.isArray(v) && v[0] === 'en' ? v.slice(1).flatMap(moet) : v == null ? [] : [v]);
function nietSamen(v, w) {
  const zelfde = (a, b) => JSON.stringify(a) === JSON.stringify(b), niet = (a, b) => Array.isArray(a) && a[0] === 'niet' && zelfde(a[1], b);
  return moet(v).some((a) => moet(w).some((b) => niet(a, b) || niet(b, a) || (a[0] === 'lot' && b[0] === 'lot' && a[1] === b[1] && a[2] !== b[2])));
}

const args = process.argv.slice(2);
const neem = (n) => { const i = args.indexOf(n); return i < 0 ? null : args.splice(i, 2)[1]; };
const plekmap = neem('--plekken'), beeldmap = neem('--beeld'), lijst = args.includes('--lijst');
const bestand = args.find((a) => !a.startsWith('--')) || new URL('../../spel/verhaal/aflevering1/aflevering.json', import.meta.url).pathname;
const afl = JSON.parse(fs.readFileSync(bestand, 'utf8')), dal = leesDal(bestand), twee = afl.formaat === 2, SPEL = new URL('../../spel/', import.meta.url).pathname;
const SOORTEN = twee ? ALLE_SOORTEN : ['bord', 'brief', 'steen', 'koek', 'vlag', 'lied', 'korf'];       // beeld/leesding.png heeft ze voor een, twee en drie regels
const GEVOLGEN = ['zet', 'wis', 'geef', 'neem', 'zeg', 'kijk', 'gesprek', 'lees', 'ga', 'hint', 'geluid', 'grapje', 'wacht', 'waai', 'beeld', 'dal'];
const GEVOLGEN2 = ['kleed', 'staart', 'als', 'speel', 'blad', 'toon', 'doe', 'loop', 'opdracht', 'draag', 'weer', 'licht', 'doek', 'muziek', 'wijsje', 'foto', 'rust'];
const NAMEN2 = ['dal', 'klaar', 'draagt', 'kleed', 'grapjes', 'grapje', 'lintjes', 'hier'];
const SLEUTELS2 = ['motor', 'aankomst', 'na_lezen', 'dracht', 'spelen', 'gesprekjes', 'kleedpraat', 'beloning', 'begin', 'proef'], WERELD2 = ['bekend', 'tijd', 'erbij', 'vol', 'grapjes', 'thuis', 'verhuisd', 'vlok'];
const JSON_ = (f) => (fs.existsSync(f) ? JSON.parse(fs.readFileSync(f, 'utf8')) : null), KLEREN = JSON_(`${SPEL}beeld/kleren.json`) || {};
/** De losse spelletjes: een map met een los.json (kern/oefening.gd). Alleen die mogen ook in formaat 1; de rest van `spelen` is van formaat 2. Ook `wereld.erbij` mag: de slakken die erbij horen. */
const los_ = (v) => fs.existsSync(`${SPEL}schermen/${v}/los.json`) || ['letterbord', 'wolken', 'mutsen', 'stokken', 'treinen', 'race'].includes(v);
const fouten = [], letOp = [], dier = [], kind = [], kijk = [], hint = [], ids = new Map();
const fout = (t) => fouten.push(t);
const niveau = NIVEAUS.includes(niveauVan(afl)) ? niveauVan(afl) : (fout(`niveau ${afl.niveau} bestaat niet; wel: ${NIVEAUS.join(', ')}`), 'E4'), groep5 = niveau !== 'E4';
if (afl.niveau !== undefined && !twee) fout('niveau is van formaat 2');
/** Op welk niveau de zinnen van nu gekeurd worden: dat van het verhaal, of E4 bij wat alle verhalen delen. */
let keurOp = niveau;
const alle = new Set(afl.wereld.wegen.flat()), mee = new Set([...afl.wereld.plekken, ...afl.wereld.uitstapjes]);

const LICHT = ['dag', 'avond', 'nacht', 'poollicht', 'gloed_1', 'gloed_2', 'gloed_3', 'gloed_4'], WEER = ['', 'motregen', 'regen', 'sneeuw', 'grijs', 'mist', 'blad', 'bui_ver', 'buien', 'sneeuw_stil', 'post'], STAPPEN = ['beeld', 'hop', 'schud', 'beef', 'zonder', 'met', 'zit', 'stoet', 'schuif', 'deeltjes', 'geluid', 'wacht', 'weg', 'terug', 'dwarrel', 'mee', 'lampje', 'dichtbij', 'vloei', 'stijgt', 'onthul', 'val', 'emmer', 'krijgt', 'slikt', 'noot', 'boog', 'drijft', 'landt', 'op', 'bij', 'zweeft', 'valt', 'vult'], getoond = [];

function id(i, tekst) { if (ids.has(i) && ids.get(i) !== tekst) fout(`dubbel zin-id ${i}`); ids.set(i, tekst); if (!/^[a-z0-9_]+$/.test(i)) fout(`zin-id met vreemde tekens: ${i}`); }
/** Elke vorm van een zin: met alle waarden van de namen erin. */
function vormen(i, tekst) {
  for (const n of namenIn(tekst)) if (!dal.waarden[n]) fout(`${i}: {${n}} staat niet in dal.json`); else if (dal.waarden[n].van > afl.nummer) fout(`${i}: {${n}} wordt pas in aflevering ${dal.waarden[n].van} gekozen`);
  const uit = varianten(tekst, dal).map((v) => v.tekst);
  if (uit.some((t) => /[{}]/.test(t))) fout(`${i} "${tekst}": hier blijft een accolade staan`);
  return uit;
}
function keur(i, tekst, rol) {
  const letop = new Set();
  for (const t of vormen(i, tekst)) { const r = toetsZin(t, rol, keurOp); if (!r.goed) fout(`${i} "${t}": ${r.fouten.join('; ')}`); for (const o of r.letOp) letop.add(o); }
  return [...letop];
}
/** Een figuur zonder kop: hij praat vanuit een ding, "haven/laars". */
const inDing = (f) => (f?.portret?.includes('/') ? f.portret : null);
const dalnaam = (naam, waar) => { const d = dal.waarden[String(naam).split('.')[0]]; if (!d || !waarden(dal, String(naam))) fout(`${waar}: dal ${naam} staat niet in dal.json`); else if (d.van > afl.nummer) fout(`${waar}: dal ${naam} wordt pas in aflevering ${d.van} gekozen`); else return d; return null; };
const dalwaarde = (naam, w, waar) => { const d = dalnaam(naam, waar); if (d && !(d.vorm === 'noten' ? /^[lmh]{5}$/.test(w) : waarden(dal, naam).includes(w) && w !== '')) fout(`${waar}: dal ${naam} kent de waarde ${w} niet`); };
const stuk = (s, waar) => { if (!KLEREN[String(s).split('/')[0]]) (twee && afl.proef ? fout : (t) => letOp.push(t))(`${waar}: kledingstuk ${s} staat niet in beeld/kleren.json`); };
const DRACHT = drachtstukken(`${SPEL}beeld`), draagbaar = (s, waar) => { for (const x of String(s).split('+')) if (x && !DRACHT.has(x)) fout(`${waar}: ${x} kan een bewoner niet dragen; wel: ${[...DRACHT].sort().join(', ')}`); };
// Klinkt het? Wat in het eerste pakket zit, wat blijft (`dal`) en wat bij deze aflevering hoort; OOK in kern/geluid.gd geeft een bestaand geluid nog een naam.
const KLANK = { geluiden: {}, muziek: {} }; for (const f of ['lijst', 'geluid_dal', `geluid_afl${afl.nummer}`]) for (const k of ['geluiden', 'muziek']) Object.assign(KLANK[k], (JSON_(`${SPEL}geluid/${f}.json`) || {})[k]);
const OOK = new Set([...(/const OOK := \{([^}]*)\}/.exec(fs.readFileSync(`${SPEL}kern/geluid.gd`, 'utf8'))?.[1] || '').matchAll(/"(\w+)":/g)].map((m) => m[1]));
const klinkt = (n, waar) => { if (n && !KLANK.geluiden[n] && !KLANK.geluiden[String(n).replace(/_?\d+$/, '')] && !OOK.has(n)) fout(`${waar}: geluid ${n} bestaat niet`); };
const plekOk = (p, waar) => { for (const x of [p].flat()) if (x !== undefined && x !== '*' && !mee.has(x)) fout(`${waar}: plek ${x} doet niet mee`); };
/** Een voorwaarde: kent de motor hem, en bestaat wat hij noemt? */
function vw(v, waar) {
  if (v == null || typeof v === 'string') return;
  if (!Array.isArray(v)) { fout(`${waar}: geen voorwaarde: ${JSON.stringify(v)}`); return; }
  const [k, a, b] = v;
  if (['niet', 'en', 'of'].includes(k)) { v.slice(1).forEach((x) => vw(x, waar)); return; }
  if (k === 'min') { v.slice(2).forEach((x) => vw(x, waar)); return; }
  if (NAMEN2.includes(k) && !twee) fout(`${waar}: voorwaarde ${k} is van formaat 2`);
  if (k === 'heeft') { if (!afl.voorwerpen[a]) fout(`${waar}: voorwerp ${a} bestaat niet`); } else if (k === 'lot') { if (!(afl.lotingen.find((l) => l.id === a)?.uit || []).includes(b)) fout(`${waar}: loting ${a} kent ${b} niet`); } else if (k === 'dal') { if (v.length > 2) dalwaarde(a, b, waar); else dalnaam(a, waar); } else if (k === 'draagt') { if (['speler', 'komma'].includes(a)) stuk(b, waar); else if (!afl.figuren[a]) fout(`${waar}: draagt: figuur ${a} bestaat niet`); else draagbaar(b, waar); } else if (k === 'kleed') stuk(a, waar);
  else if (k === 'klaar') { if (!/^aflevering[1-9]$/.test(a)) fout(`${waar}: klaar ${a}`); } else if (k === 'hier') plekOk(a, waar); else if (!['was', 'grapjes', 'grapje', 'lintjes'].includes(k)) fout(`${waar}: onbekende voorwaarde ${k}`);
}
let inVak = false;                                        // staat wat er nu gekeurd wordt in het tekstvak van het maatje?
const vak = (f) => { const was = inVak; inVak = true; f(); inVak = was; };
// een lijst dierzinnen; {per: naam, waarde: [...]} telt elke variant
function dz(l, bak, waar) {
  for (const z of l || []) {
    if (Array.isArray(z)) {
      const [i, wie, gevoel, tekst] = z;
      id(i, tekst);
      if (!afl.figuren[wie]) fout(`${i}: figuur ${wie} bestaat niet`);
      if (!GEVOEL.includes(gevoel) || (!twee && gevoel === 'slaap')) fout(`${i}: gevoel ${gevoel} bestaat niet`);
      for (const o of keur(i, tekst, 'dier')) if (!o.startsWith('dit zijn twee zinnen')) letOp.push(`${i} "${tekst}": ${o}`);   // een ballon mag twee korte zinnen hebben
      if (groep5 && inVak && vormen(i, tekst).some((t) => t.length > grenzen(niveau).dier.vakTekens)) letOp.push(`${i} "${tekst}": staat onder in beeld, in het smalle vak; daar is ${grenzen(niveau).dier.vakTekens} tekens (vier regels) genoeg`);
      if (!bak.some((z) => z.id === i)) bak.push({ id: i, wie, tekst });
    } else if (z.zeg && !z.per) dz(z.zeg, bak, waar);                 // een rij met een voorwaarde of een steenzin ervoor: {"zin", "zeg"}
    else {
      const bron = z.per;
      const isDal = String(bron).startsWith('dal.'), opties = isDal ? (dalnaam(bron.slice(4), waar) ? waarden(dal, bron.slice(4)) : []) : bron === 'speler' ? afl.spelers.map((x) => x.id) : bron === 'hoe' ? ['lees', 'tik'] : (afl.lotingen.find((x) => x.id === bron) || {}).uit || (afl.afgeleid[bron] || []).map((x) => x[0]);
      if (!opties.length) fout(`${waar}: per "${bron}" is geen loting en geen afgeleide waarde`);
      for (const w of opties) if (!z[w] && !z.anders) fout(`${waar}: per ${bron} mist de waarde ${w || '"niets gekozen" (zet er "anders" bij)'}`);
      for (const [k, v] of Object.entries(z)) if (k !== 'per') { if (k !== 'anders' && !opties.includes(k)) fout(`${waar}: per ${bron} kent ${k} niet`); dz(v, bak, waar); }
    }
  }
}
function kz(i, tekst) {
  id(i, tekst);
  if (namenIn(tekst).length > 1) fout(`${i} "${tekst}": hoogstens een naam per kindzin`);
  for (const o of keur(i, tekst, 'kind')) letOp.push(`${i} "${tekst}": ${o}`);
  kind.push({ id: i, tekst });
}
const gevolgen = (l, waar, mag = null) => {
  for (const g of l || []) {
    if (g[0] === 'als') { if (!twee) fout(`${waar}: "als" is van formaat 2`); vw(g[1], waar); gevolgen(g[2], waar, mag); gevolgen(g[3], waar, mag); if (g.length < 3 || !Array.isArray(g[2])) fout(`${waar}: ["als", V, G[], G[]]`); continue; }
    if (mag && !mag.includes(g[0])) fout(`${waar}: gevolg ${g[0]} mag hier niet; wel: ${mag.join(', ')}`);
    if (g[0] === 'dal') dalwaarde(g[1], g[2], waar);
    if (g[0] === 'kleed') { stuk(g[1], waar); if (g[2] && !['aan', 'komma'].includes(g[2])) fout(`${waar}: ["kleed", stuk, "aan" of "komma"]`); }
    if (g[0] === 'speel' && !afl.spelen?.[g[1]]) fout(`${waar}: spel ${g[1]} bestaat niet`);
    if (['doe', 'loop', 'opdracht', 'draag'].includes(g[0]) && !afl.figuren[g[1]] && !['speler', 'maatje', ...(['opdracht', 'loop'].includes(g[0]) ? ['*'] : [])].includes(g[1])) fout(`${waar}: ${g[0]}: figuur ${g[1]} bestaat niet`);
    if (g[0] === 'geluid') klinkt(g[1], waar);
    if (g[0] === 'muziek' && g[1] && g[1] !== 'vanzelf' && !KLANK.muziek[g[1]]) fout(`${waar}: muziek ${g[1]} bestaat niet`);
    if (g[0] === 'toon' && Array.isArray(g[2])) for (const s of g[2]) if (s.geluid) klinkt(s.geluid, waar);
    if (g[0] === 'draag') draagbaar(g[2], waar);
    if (g[0] === 'opdracht' && !['spring', 'buk', 'om', 'buig', 'zit', 'val', 'rol', 'tol', 'plons', 'plons_samen'].includes(g[2])) fout(`${waar}: opdracht ${g[2]}`);
    if (g[0] === 'weer' && !WEER.includes(g[1])) fout(`${waar}: weer ${g[1]}`);
    if (g[0] === 'licht' && !LICHT.includes(g[1])) fout(`${waar}: licht ${g[1]}`);
    if (g[0] === 'doek' && !['wit', 'nacht', 'donker', 'dicht', 'gleuf', 'open', 'bios', 'tas'].includes(g[1])) fout(`${waar}: doek ${g[1]}; wel: wit, nacht, donker, dicht, gleuf, open, bios, tas`);
    if (g[0] === 'blad' && !['kleerkast', 'plakboek', 'spelletjes'].includes(g[1])) fout(`${waar}: blad ${g[1]}`);
    if (g[0] === 'foto' && g[2] && !['lucht', 'samen'].includes(g[2])) { if (String(g[2]).includes('/')) { const [plek, dingen] = String(g[2]).split('/'); for (const d of dingen.split('+')) getoond.push([`${plek}/${d}`, waar, []]); } else fout(`${waar}: ["foto", nr, "lucht"], samen, of plek/ding`); }
    if (g[0] === 'wijsje' && !['put', 'trein', 'kikker', 'blad'].includes(g[1])) fout(`${waar}: wijsje ${g[1]}`);
    if (g[0] === 'toon') { if (!Array.isArray(g[2]) || g[2].some((x) => !Object.keys(x).some((k) => STAPPEN.includes(k)))) fout(`${waar}: toon ${g[1]}: stappen zijn ${STAPPEN.join(', ')}`); for (const x of Array.isArray(g[2]) ? g[2] : []) if (Math.abs(x.schud || 0) > 8 || Math.abs(x.hop || 0) > 40) fout(`${waar}: toon ${g[1]}: schud en hop zijn in kunstpixels (schud 2, hop 4), geen tijd`); getoond.push([g[1], waar, Array.isArray(g[2]) ? g[2] : []]); }
    if (g[0] === 'zeg') dz(g.slice(1), kijk, waar); else if (g[0] === 'kijk') vak(() => dz(g.slice(1), kijk, waar));
    if (g[0] === 'lees' && !afl.leesdingen[g[1]]) fout(`${waar}: leesding ${g[1]} bestaat niet`);
    if (g[0] === 'gesprek' && !afl.gesprekken[g[1]]) fout(`${waar}: gesprek ${g[1]} bestaat niet`);
    if (['geef', 'neem'].includes(g[0]) && !afl.voorwerpen[g[1]]) fout(`${waar}: voorwerp ${g[1]} bestaat niet`);
    if (GEVOLGEN2.includes(g[0]) ? !twee && g[0] !== 'speel' : !GEVOLGEN.includes(g[0])) fout(`${waar}: onbekend gevolg ${g[0]}`);
    if (g[0] === 'ga' && !mee.has(g[1])) fout(`${waar}: ga naar ${g[1]}, die plek doet niet mee`);
  }
};

/** Drie kaartjes onder elkaar op de kleinste telefoon: is er meer dan een langer dan twee regels, dan is het dier dat iets vroeg niet meer te zien. */
function lange(kies, waar) {
  const twee_ = grenzen(niveau).tweeRegels, l = kies.filter((c) => varianten(c.zin[1], dal).some((v) => v.tekst.length > twee_));
  const samen = (a, b) => a.zin[1] !== b.zin[1] && !nietSamen(a.als, b.als);
  for (let i = 0; i < l.length; i++) for (let j = i + 1; j < l.length; j++) if (samen(l[i], l[j]) && kies.some((c) => c !== l[i] && c !== l[j] && samen(c, l[i]) && samen(c, l[j]))) { letOp.push(`${waar}: "${l[i].zin[1]}" en "${l[j].zin[1]}" kunnen met een derde kaartje samen liggen; maak er een korter dan ${twee_} tekens (twee regels), anders is het dier niet te zien`); return; }
}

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
      vw(c.als, waar);
      if (c.echo) {                                       // hij hoort alleen het eind: zijn ballon is het laatste woord van de kindzin
        const laatste = kaal(c.zin[1].split(' ').at(-1)), zegt = [...(c.zeg || []), ...(c.dan || []).filter((d) => d[0] === 'zeg').flatMap((d) => d.slice(1))].filter((z) => Array.isArray(z) && z[1] === g.met).map((z) => z[3]);
        if (!zegt.some((t) => kaal(t) === laatste)) fout(`${waar}.${c.id}: echo: ${g.met} hoort hier "${laatste}." te zeggen`);
      }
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
      // met een zelfgekozen naam erin: met elke naam uit elkaar te houden
      if (r.goed && namenIn(uniek[i] + uniek[j]).length) for (const v of varianten(`${uniek[i]}\n${uniek[j]}`, dal)) { const q = toetsRonde(v.tekst.split('\n')); if (!q.goed) fout(`${waar}: "${v.tekst.replace('\n', '" en "')}": ${q.fouten.join('; ')}`); }
    }
    if (groep5) lange(k.kies || [], waar);
    if ((k.kies || []).length > 1 && !(k.kies || []).some((c) => c.sluit) && !(k.kies || []).some((c) => c.naar)) fout(`${waar}: geen keuze die het gesprek verder brengt of sluit`);
  }
}
for (const [lid, l] of Object.entries(afl.leesdingen)) {
  for (const [i, t] of l.regels) kz(i, t);
  dz(l.voor, kijk, lid); dz(l.na, kijk, lid); gevolgen(l.dan, lid);
  if (l.per_regel) {
    if (l.per_regel.length !== l.regels.length) fout(`leesding ${lid}: per_regel heeft ${l.per_regel.length} rijtjes bij ${l.regels.length} regels`);
    for (const r of l.per_regel) gevolgen(r, lid, ['geluid', 'waai', 'weer', 'licht', 'toon', 'doe', 'wijsje', 'beeld', 'als']);
  }
  if (l.steen && l.steen !== 'laatste') fout(`leesding ${lid}: steen is "laatste"`);
  if (l.leeg && l.leeg !== 'eerste') fout(`leesding ${lid}: leeg is "eerste"`);
  if (l.ijs && l.ijs !== 'laatste') fout(`leesding ${lid}: ijs is "laatste"`);
  const n = l.nadert && typeof l.nadert === 'object' ? l.nadert : { figuur: l.nadert };
  if (l.nadert && !afl.figuren[n.figuur]) fout(`leesding ${lid}: figuur ${n.figuur}`);
  if (n.zin) dz([n.zin], kijk, lid);
  if (n.stappen && !(n.van >= 0 && n.van < n.tot && n.tot <= n.stappen)) fout(`leesding ${lid}: nadert: van ${n.van} tot ${n.tot} past niet in ${n.stappen} stappen`);
  if (groep5 && l.soort !== 'steenrij' && (l.laag || !BLADEREN.includes(l.soort))) for (const [i, t] of l.regels) if (vormen(i, t).some((x) => x.length > grenzen(niveau).tweeRegels)) letOp.push(`${i} "${t}": op ${l.laag ? 'een laag blad' : `de soort ${l.soort}`} bladert het spel niet; houd een regel onder ${grenzen(niveau).tweeRegels} tekens (twee regels)`);
  if (l.soort === 'steenrij') for (const [, t] of l.regels) if (t.split(' ').length !== 3) fout(`leesding ${lid}: "${t}": op een steenrij staan drie woorden per regel`);
}
for (const [sl, d] of Object.entries(afl.dingen)) {
  vak(() => dz(d.kijk, kijk, sl));
  for (const r of d.doe || []) { gevolgen(r.dan, sl); if (r.met && !afl.voorwerpen[r.met]) fout(`${sl}: voorwerp ${r.met} bestaat niet`); }
  if (!d.kijk && !(d.doe || []).some((r) => !r.met && !r.als)) fout(`${sl}: een tik doet soms niets (geen kijk en geen regel zonder voorwaarde)`);
}
for (const [v, d] of Object.entries(afl.voorwerpen)) { vak(() => { dz(d.kijk, kijk, v); dz(d.pak, kijk, v); }); gevolgen(d.doe, v); if (!d.kijk && !d.doe) fout(`voorwerp ${v}: geen kijk en geen doe`); }
for (const h of afl.hints) { vak(() => dz(h.zeg, hint, 'hint ' + h.id)); if (h.zeg.length !== 3) fout(`hint ${h.id}: drie treden`); }
if (afl.hints[afl.hints.length - 1].als) fout('de laatste hint moet altijd kloppen');
const vast = groep5 ? [] : kijk;                          // in groep 5 tellen de vaste zinnen niet mee voor het gemiddelde: die zijn van E4
keurOp = 'E4'; for (const [n, l] of Object.entries(afl.vast)) dz(l, vast, 'vast ' + n); keurOp = niveau;
const los = [];
for (const d of afl.doelen) los.push(d.tekst);
for (const s of afl.sporen) los.push(...Object.values(s.tekst));
for (const f of Object.values(afl.figuren)) if (f.gesprek && !afl.gesprekken[f.gesprek]) fout(`figuur ${f.naam}: gesprek ${f.gesprek} bestaat niet`);
if (!Object.values(afl.figuren).some((f) => f.volgt && f.gesprek)) fout('geen maatje: een figuur met volgt en gesprek');
const leesregels = new Map(Object.values(afl.leesdingen).flatMap((l) => l.regels.map(([i, t]) => [i, t])));
for (const r of afl.lied || []) if (leesregels.get(r.id) !== r.tekst) fout(`lied: regel ${r.id} staat zo op geen enkel leesding`);
for (const [i, t] of afl.einde.tekst) { id(i, t); los.push(t); }
for (const t of los) keur('los', t, 'kind');
// de wereld
for (const p of mee) if (!alle.has(p)) fout(`plek ${p} hangt nergens aan vast`);
for (const sl of Object.keys(afl.dingen)) if (!mee.has(sl.split('/')[0])) fout(`ding ${sl}: de plek doet niet mee`);
for (const w of afl.wonen) { for (const f of [w.figuur].flat()) if (!afl.figuren[f]) fout(`wonen: ${f}`); if (Array.isArray(w.figuur) && (!twee || w.gesprek)) fout(`wonen: ${w.figuur}: om de beurt kan alleen in formaat 2, en zonder gesprek`); if (!mee.has(w.plek)) fout(`wonen: plek ${w.plek}`); if (w.gesprek && !afl.gesprekken[w.gesprek]) fout(`wonen: gesprek ${w.gesprek}`); }
for (const t of afl.toestanden) if (!mee.has(t.ding.split('/')[0])) fout(`toestand ${t.ding}: de plek doet niet mee`);
for (const [i, l] of Object.entries(afl.leesdingen)) if (!SOORTEN.includes(l.soort)) fout(`leesding ${i}: soort ${l.soort} bestaat niet`); else if (groep5 && BLADEREN.includes(l.soort) && !l.laag) { if (l.regels.length > 8) fout(`leesding ${i}: hoogstens acht regels (het spel verdeelt ze zelf over bladen)`); } else if (l.regels.length > (l.soort === 'rijm4' ? 4 : 3)) fout(`leesding ${i}: hoogstens drie regels; vier kan met de soort rijm4`);

// ---- formaat 2
const OP_NAAM = ['knopen', 'gesprekken', 'leesdingen', 'voorwerpen', 'figuren', 'dingen', 'spelen'];                        // daar zijn de sleutels eigen namen: een knoop, of een waarde bij `per`, mag `vol` heten
(function voorwaarden(x, waar, in_ = '') {               // elke `als`, `tenzij` en zo, waar hij ook staat; in `in` van een spel alleen `mits`: de rest is van de speelvorm zelf
  if (Array.isArray(x)) x.forEach((y) => voorwaarden(y, waar, in_)); else if (x && typeof x === 'object') for (const [k, y] of Object.entries(x)) if (!OP_NAAM.includes(in_) && !('per' in x) && (['als', 'tenzij', 'vol', 'rammelt', 'zolang', 'avond'].includes(k) || (k === 'klaar' && Array.isArray(y)))) vw(y, waar); else if (k === 'in' && x.vorm) mitsIn(y, `${waar}/in`); else voorwaarden(y, waar.split('/').length > 3 ? waar : `${waar}/${k}`, k);
})({ ...afl, gesprekken: afl.gesprekken, later: null }, afl.id);
function mitsIn(x, waar) { if (x && typeof x === 'object') for (const [k, y] of Object.entries(x)) if (k === 'mits') vw(y, waar); else mitsIn(y, waar); }
for (const [n, l] of Object.entries(afl.afgeleid || {})) for (const r of l) vw(r[1], `afgeleid ${n}`);
if (!twee) { for (const k of SLEUTELS2) if (k !== 'spelen' && afl[k] !== undefined) fout(`sleutel ${k} is van formaat 2`); for (const k of WERELD2) if (k !== 'erbij' && afl.wereld[k] !== undefined) fout(`wereld.${k} is van formaat 2`); }
for (const [n, s] of Object.entries(afl.spelen || {})) {
  if (!twee && !los_(s.vorm)) fout(`spel ${n}: een speelvorm die ${s.vorm} heet is van formaat 2`);
  if (!fs.existsSync(`${SPEL}schermen/${s.vorm}/${s.vorm}.gd`)) letOp.push(`spel ${n}: de vorm ${s.vorm} is er nog niet`);
  if (!s.vrij && !Object.keys(s.uit || {}).length) fout(`spel ${n}: geen uitkomsten`);
  if (s.vrij && Object.values(s.uit || {}).some((l) => l.length)) fout(`spel ${n}: een vrij spel heeft geen gevolgen`);
  for (const [u, l] of Object.entries(s.uit || {})) gevolgen(l, `spel ${n} ${u}`);
  for (const d of s.geeft || []) dalnaam(d, `spel ${n}`);
  dz(s.hints, hint, `spel ${n}`); if (s.hints && s.hints.length < 2) fout(`spel ${n}: twee of drie hints`);
  // wat er in `in` gezegd en gelezen wordt keurt de vorm zelf (teksten()); hier alleen of er geen onbekende naam in staat
  JSON.stringify(s.in || {}, (k, v) => { if (typeof v === 'string' && v.includes('{')) vormen(`spel ${n}`, v); return v; });
  // in groep 5 ook of een zin daar niet boven het niveau uitkomt: [id, wie, gevoel, tekst] zegt een dier, [id, tekst] leest het kind
  const keurIn = (i, t) => { for (const v of vormen(i, t)) for (const f of toetsZin(v, 'kind', niveau).fouten) (f.startsWith('dit zijn twee zinnen') ? letOp : fouten).push(`${i} "${v}": ${f}`); if (vormen(i, t).some((v) => v.length > grenzen(niveau).tweeRegels)) letOp.push(`${i} "${t}": meer dan twee regels (${grenzen(niveau).tweeRegels} tekens) dekt in een spel het toneel af`); };      // op een vel van een spel mogen er twee korte op een regel
  if (groep5) (function in_(x) { if (Array.isArray(x)) { const t = x.at(-1); if (x.length === 4 && afl.figuren[x[1]] && typeof t === 'string') keur(`spel ${n} ${x[0]}`, t, 'dier'); else if (x.length === 2 && x.every((y) => typeof y === 'string') && /^\p{Lu}.*[.!?]$/u.test(t)) keurIn(`spel ${n} ${x[0]}`, t); else x.forEach(in_); } else if (x && typeof x === 'object') Object.values(x).forEach(in_); })(s.in || {});
}
if (twee) {
  const W = afl.wereld, KEUS = { jaar: ['zomer', 'herfst', 'winter', 'lente', 'binnensneeuw'], weer: WEER, licht: LICHT, wind: ['ja', 'nee'] };
  if (!(afl.motor <= 2)) fout(`motor: 2 hoort hier, geen ${afl.motor}`);
  for (const p of W.bekend || []) if (!alle.has(p)) fout(`wereld.bekend: ${p} hangt nergens aan vast`);
  if (W.thuis && !(mee.has(W.thuis) && (W.dicht || []).every((d) => d.naar !== W.thuis || d.tenzij && d.dan?.[0]?.[0] === 'zeg'))) fout(`wereld.thuis: ${W.thuis} moet in plekken staan, en een regel in dicht begint met een zin die zegt waarom je er nog niet heen kunt`);
  for (const [oud, nu] of Object.entries(W.verhuisd || {})) if (mee.has(oud) || !mee.has(nu) && !afl.lotingen.some((l) => l.uit.includes(nu))) fout(`wereld.verhuisd: ${oud} naar ${nu} klopt niet`);
  if (W.verhuisd && !W.verhuisd['*']) fout('wereld.verhuisd: zet erbij waar je anders uitkomt ("*")');
  if (W.vlok && !(W.vlok.als && /^\w+$/.test(String(W.vlok.beeld).replace(/\{[\w.#]+\}/g, 'x')))) fout('wereld.vlok: {"als": vlag, "beeld": plaat in beeld/dal3, met {naam.1#} erin}');
  for (const t of W.tijd || []) {
    plekOk(t.plek, 'wereld.tijd');
    for (const [k, w] of Object.entries(KEUS)) if (t[k] !== undefined && !w.includes(t[k])) fout(`wereld.tijd: ${k} ${t[k]}; wel: ${w.map((x) => x || '""').join(', ')}`);
    if (t.kleur && t.kleur !== 'dof' && t.kleur !== '') { if (t.kleur.startsWith('dal.')) dalnaam(t.kleur.slice(4), 'wereld.tijd'); else if (!waarden(dal, 'kleur').includes(t.kleur)) fout(`wereld.tijd: kleur ${t.kleur}`); }
  }
  if (W.tijd?.length && (W.tijd.at(-1).als || W.tijd.at(-1).plek)) fout('wereld.tijd: de laatste regel moet altijd en overal kloppen');
  for (const p of Object.keys(W.erbij || {})) plekOk(p, 'wereld.erbij');
  for (const r of afl.aankomst || []) { plekOk(r.plek, 'aankomst'); gevolgen(r.dan, `aankomst ${r.plek ?? ''}`); }
  for (const r of afl.na_lezen || []) { plekOk(r.plek, 'na_lezen'); gevolgen(r.dan, `na_lezen ${r.plek ?? ''}`, ['toon', 'geluid', 'doe', 'als']); }
  for (const g of Object.values(W.grapjes || {})) vw(g.uit, 'wereld.grapjes');
  for (const r of afl.dracht || []) {
    if (/\["draagt","(?!speler"|komma")/.test(JSON.stringify(r.als ?? ''))) fout(`dracht ${r.figuur}: kijkt naar wat een bewoner draagt`);
    plekOk(r.plek, 'dracht'); if (r.figuur !== '*' && !afl.figuren[r.figuur]) fout(`dracht: figuur ${r.figuur}`);
    draagbaar(r.stuk, `dracht ${r.figuur}`);
  }
  const praatjes = new Set();
  for (const g of afl.gesprekjes || []) {
    const waar = `gesprekje ${g.id}`; plekOk(g.plek, waar); dz(g.zeg, dier, waar);
    if (praatjes.has(g.id)) fout(`${waar} is er twee keer`); praatjes.add(g.id);
    if (g.wie?.length !== 2 || g.wie[0] === g.wie[1] || g.wie.some((f) => !afl.figuren[f])) { fout(`${waar}: twee figuren`); continue; }
    const [a, b] = g.wie.map((f) => (inDing(afl.figuren[f])?.startsWith(g.plek + '/') ? [{ staplek: null }] : afl.wonen.filter((w) => w.plek === g.plek && [w.figuur].flat().includes(f))));
    if (!a.some((v) => b.some((w) => v.staplek !== w.staplek && !nietSamen(v.als, w.als) && !nietSamen(v.als, g.als) && !nietSamen(w.als, g.als)))) fout(`${waar}: ${g.wie.join(' en ')} staan nooit samen op ${g.plek}`);
  }
  for (const [f, l] of Object.entries(afl.kleedpraat || {})) { if (!afl.figuren[f]) fout(`kleedpraat: figuur ${f}`); for (const r of l) { dz(r.zeg, dier, `kleedpraat ${f}`); if (r.soort && !['hoofd', 'gezicht', 'hals', 'rug'].includes(r.soort)) fout(`kleedpraat ${f}: soort ${r.soort}`); if (!r.soort && !r.als) fout(`kleedpraat ${f}: een regel zonder als of soort`); } }
  if (afl.beloning) { gevolgen(afl.beloning.dan, 'beloning'); if (!(afl.beloning.lintjes <= afl.verzamel.length)) fout(`beloning: ${afl.beloning.lintjes} lintjes, er liggen er ${afl.verzamel.length}`); }
  if (afl.begin) { dz(afl.begin.zinnen, kijk, 'begin'); if (!['film', 'vorige', undefined].includes(afl.begin.scherm)) fout(`begin.scherm ${afl.begin.scherm}`); }
  if (![undefined, 'blad', 'feest'].includes(afl.einde.vorm)) fout(`einde.vorm ${afl.einde.vorm}`);
  if (!afl.proef && !dal.bladen?.some((b) => b.afl === afl.id)) letOp.push('dal.json heeft nog geen bladzij voor deze aflevering');
  // Meer dan twee dieren tegelijk op een plek, zonder `vol`? Drie regels van drie figuren die elkaar niet zichtbaar uitsluiten: kijk er even naar.
  if (!W.vol) for (const p of mee) {
    const w = afl.wonen.filter((x) => x.plek === p), los3 = (a, b) => JSON.stringify(a.figuur) !== JSON.stringify(b.figuur) && a.staplek !== b.staplek && !nietSamen(a.als, b.als);
    const drie = w.flatMap((a, i) => w.slice(i + 1).flatMap((b, j) => w.slice(i + j + 2).filter((c) => los3(a, b) && los3(b, c) && los3(a, c)).map((c) => [a, b, c].map((x) => x.figuur).join(', '))))[0];
    if (drie) letOp.push(`plek ${p}: kunnen ${drie} hier tegelijk staan? Dan hoort er wereld.vol bij`);
  }
}
/** Een plek met alles wat er in dal.json (alleen wat er in deze aflevering is: `van` en `tot`) en `erbij` bij kan staan. */
const nuEr = (x) => !(x?.van > afl.nummer) && !(x?.tot < afl.nummer), dalNu = (l) => (twee ? (l || []).filter(nuEr) : []);
const plekMet = (p) => {
  const j = JSON_(`${plekmap}/${p}/plek.json`) || ((afl.wereld.erbij || {})[p] || (dal.erbij || {})[p] ? {} : null); if (!j) return null;
  for (const e of twee ? [dal.erbij?.[p], afl.wereld.erbij?.[p]] : []) if (e) { for (const k of ['dingen', 'grapjes', 'uitgangen', 'verstop']) j[k] = [...(j[k] || []), ...(e[k] || []).filter(nuEr)]; j.staan = { ...j.staan, ...Object.fromEntries(Object.entries(e.staan || {}).filter(([, x]) => nuEr(x))) }; }
  return j;
};
const vel = (() => { const al = {}; return (f) => (al[f] ??= JSON_(f)?.platen || {}); })();
/** Staat dit beeld in een vel waar de wereld kijkt? Dat van het ding zelf, dan die van wat er op deze plek bij komt, `dal`, `dal3` tot en met nu, en `afl<nummer>`. Een naam mag ook die van een reeks zijn. */
function heeftBeeld(j, p, d, beeld) {
  const eigen = d.atlas ? `${beeldmap}/${d.atlas}.json` : `${plekmap}/${p}/dingen.json`, bij = [...j.dingen, ...(j.grapjes || [])].map((x) => x.atlas).filter((x) => x);
  return [eigen, ...(twee ? [...bij, 'dal', 'dal3', 'dal4', 'dal5', 'dal6', `afl${afl.nummer}`].filter((n) => !(+/^dal(\d)$/.exec(n)?.[1] > afl.nummer)).map((n) => `${beeldmap}/${n}.json`) : [])].some((f) => ['', '#0', '0', '~0', '_0', '.0'].some((r) => vel(f)[beeld + r]));
}

if (plekmap) {
  for (const p of mee) {
    const j = plekMet(p);
    if (!j) { letOp.push(`plek ${p} is nog niet gebakken`); continue; }
    for (const [g, w] of Object.entries(afl.wereld.grapjes || {})) if (g.startsWith(p + '/')) { const o = (j.grapjes || []).find((x) => p + '/' + x.id === g); if (!o) fout(`wereld.grapjes: ${g} bestaat niet`); }
    for (const [d, waar] of getoond) if (d.startsWith(p + '/') && !(j.dingen || []).some((x) => `${p}/${x.id}` === d)) fout(`${waar}: toon ${d}: dat ding is er niet`);
    const dingIds = new Set((j.dingen || []).map((d) => d.id)), buren = new Set((j.uitgangen || []).map((u) => u.naar));
    for (const [a, b] of afl.wereld.wegen) for (const [x, y] of [[a, b], [b, a]]) if (x === p && !buren.has(y) && y !== afl.wereld.thuis) fout(`plek ${p}: geen uitgang naar ${y}`);          // thuis staat op de kaart
    for (const sl of Object.keys(afl.dingen)) if (sl.startsWith(p + '/') && !dingIds.has(sl.split('/')[1])) fout(`plek ${p}: ding ${sl.split('/')[1]} ontbreekt in plek.json`);
    for (const t of afl.toestanden) if (t.ding.startsWith(p + '/') && !dingIds.has(t.ding.split('/')[1])) fout(`plek ${p}: ding ${t.ding.split('/')[1]} (toestand) ontbreekt`);
    for (const f of Object.values(afl.figuren)) if (inDing(f)?.startsWith(p + '/') && !dingIds.has(f.portret.split('/')[1])) fout(`plek ${p}: ding ${f.portret.split('/')[1]} (portret van ${f.naam}) ontbreekt`);
    for (const w of afl.wonen) if (w.plek === p && !(j.staan || {})[w.staplek] && w.x === undefined) fout(`plek ${p}: staplek ${w.staplek} ontbreekt`);
    for (const s of ['speler', 'maatje']) if (!(j.staan || {})[s]) fout(`plek ${p}: staplek ${s} ontbreekt`);
    if ((j.verstop || []).length < 4) fout(`plek ${p}: minder dan vier verstopplekken`);
    const over = (j.verstop || []).map((v) => v.id), kwijt = (afl.wereld.erbij?.[p]?.weg || []);
    for (const x of kwijt) if (!dingIds.has(x) && !over.includes(x) && !(j.weg || []).includes(x) && !(j.uitgangen || []).some((u) => u.id === x)) fout(`plek ${p}: weg ${x}: dat is er niet`);
    if (over.filter((x) => !kwijt.includes(x)).length < 2) fout(`plek ${p}: met wat er weg is blijven er minder dan twee verstopplekken over`);
    for (const l of afl.liggen) if (l.bij?.[p] && (!over.includes(l.bij[p]) || kwijt.includes(l.bij[p]))) fout(`lig ${l.voorwerp}: verstopplek ${p}/${l.bij[p]} is er niet`);
  }
}
if (plekmap && beeldmap) {
  for (const [t, waar, stappen] of getoond) if (!t.includes('/')) for (const s of stappen) for (const b of s.beeld || s.vloei || s.stijgt || s.drijft ? vormen(waar, s.beeld || s.vloei || s.stijgt || s.drijft) : []) if (![...mee].some((p) => { const j = plekMet(p); return (j?.dingen || []).some((d) => d.id === t && heeftBeeld(j, p, d, b)); })) fout(`${waar}: toon ${t}: de plaat ${b} is er nergens`);
  // elke plaat van wat er bij komt, en van elke toestand; "" = het is er dan niet
  for (const p of mee) {
    const j = plekMet(p); if (!j) continue;
    const mist = (d, beeld, waar) => { for (const v of beeld.includes('{') ? vormen(`${p}/${d.id}`, beeld) : [beeld]) if (v && !heeftBeeld(j, p, d, v)) fout(`plek ${p}: ding ${d.id} mist de plaat ${v}${waar}`); };
    for (const d of j.dingen || []) { if (d.atlas) for (const b of [...d.beeld, d.avond]) if (b) mist(d, b, ` (${d.atlas})`); }
    for (const g of j.grapjes || []) { for (const s of [g, ...(g.doet || []), ...(g.derde || [])]) if (s.geluid) klinkt(s.geluid, `plek ${p}: grapje ${g.id}`); const d = j.dingen.filter((x) => x.id === g.ding); if (g.ding && !d.length) fout(`plek ${p}: grapje ${g.id}: ding ${g.ding} is er niet`); else if (g.ding) for (const st of [...(g.doet || []), ...(g.derde || [])]) if (st.beeld && !d.some((x) => heeftBeeld(j, p, x, vul(st.beeld, dal)))) fout(`plek ${p}: grapje ${g.id} mist de plaat ${st.beeld}`); }
    for (const [t, waar, stappen] of getoond) if (t.startsWith(p + '/')) for (const s of stappen) for (const b of s.beeld || s.vloei || s.stijgt || s.drijft ? vormen(waar, s.beeld || s.vloei || s.stijgt || s.drijft) : []) if (!j.dingen.some((d) => d.id === t.split('/')[1] && heeftBeeld(j, p, d, b))) fout(`${waar}: toon ${t}: de plaat ${b} is er niet`);
    for (const t of [...afl.toestanden, ...dalNu(dal.toestanden)]) if (t.ding.startsWith(p + '/')) for (const d of (j.dingen || []).filter((x) => x.id === t.ding.split('/')[1])) mist(d, t.beeld, ' (toestand)');
  }
}
if (beeldmap) {
  const eigen_ = `kaart_afl${afl.nummer}`, heeft = fs.existsSync(`${beeldmap}/${eigen_}.json`), naam_ = heeft ? eigen_ : 'kaart', kaart = `${beeldmap}/${naam_}.json`;      // een verhaal met eigen plekken heeft een eigen kaart (gereedschap/kunst/onderdelen/kaarten.gd)
  if (fs.existsSync(kaart)) {
    const k = JSON.parse(fs.readFileSync(kaart, 'utf8')).plekken, bak = heeft ? '; bak hem opnieuw: gereedschap/kunst/bak.sh kaarten' : '';
    for (const p of heeft ? mee : alle) if (!k[p]) fout(`${naam_}.json: ${p} heeft geen plaats${bak}`);
    if (heeft) for (const p of Object.keys(k)) if (!mee.has(p)) fout(`${naam_}.json: ${p} doet niet mee in dit verhaal${bak}`);
  }
  const atlas = (n) => (fs.existsSync(`${beeldmap}/${n}.json`) ? JSON.parse(fs.readFileSync(`${beeldmap}/${n}.json`, 'utf8')).platen || {} : null);
  const eigen = (map, naam) => [naam.split('/')[0], naam.split(/[@/]/)[0]].some((wie) => (atlas(`${map}/${wie}`) || {})[naam]);      // elk dier in een pak heeft een eigen vel
  const dieren = atlas('dieren'), portretten = {}, gemeen = atlas('gemeen');
  if (!dieren) letOp.push('beeld/dieren.json is er nog niet');
  else for (const f of [...Object.values(afl.figuren), ...afl.spelers].filter((x) => x.plaat)) if (!dieren[`${f.plaat}/rust/0`] && !eigen('dieren', `${f.plaat}/rust/0`)) fout(`dieren.json mist ${f.plaat}/rust/0`);
  for (const f of Object.values(afl.figuren).filter((x) => !inDing(x))) for (const g of ['neutraal', 'blij', 'sip', 'schrik']) if (!portretten[`${f.portret}/${g}/0`] && !eigen('portretten', `${f.portret}/${g}/0`)) fout(`portretten.json mist ${f.portret}/${g}/0`);
  for (const w of afl.wonen) for (const f of [w.figuur].flat()) {                             // hoe iemand daar zit, ligt of slaapt
    if (w.slaapt && !(atlas('slaap') || {})[w.slaapt]) fout(`wonen: ${f} op ${w.plek} droomt van ${w.slaapt}, en die plaat staat niet in slaap.json`);
    const n = `${afl.figuren[f]?.plaat}/${w.houding}/0`; if (w.houding && !(dieren || {})[n] && !eigen('dieren', n) && !eigen('dieren', n.replace('/0', 'A/0'))) fout(`wonen: ${f} op ${w.plek} kent de houding ${w.houding} niet`);
  }
  if (!gemeen) letOp.push('beeld/gemeen.json is er nog niet');
  else {
    for (const v of [...Object.entries(afl.voorwerpen).map(([id, d]) => d.plaat || id), 'lint']) for (const n of [v, 'tas/' + v]) if (!gemeen[n]) fout(`gemeen.json mist ${n}`);
    for (const s of afl.sporen) for (const n of Object.values(s.plaat || {})) if (!gemeen[n]) fout(`gemeen.json mist ${n}`);
  }
}
/** Op welk niveau de klikzinnen van een plek mogen staan: dat van het makkelijkste verhaal dat er komt. Een plek waar alleen aflevering 4 komt mag dus B5 zijn. */
function laagsteOp(p) {
  const map = bestand.replace(/[^/]*$/, '') + '../', uit = [niveau];
  for (const v of plekmap && fs.existsSync(map) ? fs.readdirSync(map) : []) {
    const a = JSON_(`${map}${v}/aflevering.json`);
    if (a && a.id !== afl.id && [...(a.wereld?.plekken || []), ...(a.wereld?.uitstapjes || [])].includes(p)) uit.push(niveauVan(a));
  }
  return uit.sort((a, b) => NIVEAUS.indexOf(a) - NIVEAUS.indexOf(b))[0];
}
const maatje = (Object.entries(afl.figuren).find(([, f]) => f.volgt) || ['komma'])[0], grap = [];
if (plekmap) for (const p of mee) {
  const f = `${plekmap}/${p}/plek.json`;
  if (!fs.existsSync(f)) continue;
  const j = plekMet(p), hier_ = laagsteOp(p);
  for (const g_ of j.grapjes || []) {
    const g = { ...g_, ...afl.wereld.grapjes?.[`${p}/${g_.id}`] };
    for (const [veld, staart] of [['zin', ''], ['derde_zin', '_derde']]) if (g[veld]) {
      let i = `${p}_${g.id}${staart}`; for (let n = 2; ids.has(i) && ids.get(i) !== g[veld]; n++) i = `${p}_${g.id}${staart}_${n}`;      // twee grapjes met een id: het eerste dat klopt
      grap.push({ id: i, wie: maatje, tekst: g[veld] });
      id(i, g[veld]);
      keurOp = afl.wereld.grapjes?.[`${p}/${g_.id}`]?.[veld] || afl.wereld.erbij?.[p]?.grapjes?.includes(g_) ? niveau : hier_;      // wat al op de plek hing is van alle verhalen die daar komen
      keur(i, g[veld], 'dier'); keurOp = niveau;
    }
  }
}
// de eigenaar wil geen varkens in het spel, en het maatje zegt nooit dat iets fout ging
const VERBODEN = [[/varken|knor|\bspek\b|\bham\b|worst/i, 'geen varkens in dit spel'], [/\b(fout|probeer|helaas|mislukt)\b/i, 'het spel zegt nooit dat er iets fout ging']];
const zinnen = [...dier, ...kijk, ...(groep5 ? vast : []), ...hint, ...kind, ...grap, ...los.map((tekst) => ({ id: 'los', tekst }))];
for (const z of zinnen) for (const [re, waarom] of VERBODEN) if (re.test(z.tekst)) fout(`${z.id} "${z.tekst}": ${waarom}`);
for (const f of [...Object.values(afl.figuren), ...afl.spelers]) if (/varken/.test(f.dier + f.plaat)) fout(`${f.naam}: geen varkens in dit spel`);
const taal = { stem: {}, dier: {} };                      // ook die van de pakketten: taal_afl2.json
for (const f of fs.readdirSync(`${SPEL}geluid`)) if (/^taal.*\.json$/.test(f)) for (const k of ['stem', 'dier']) Object.assign(taal[k], JSON_(`${SPEL}geluid/${f}`)[k]);
for (const [f, wie] of [...Object.entries(afl.figuren), ...afl.spelers.map((v) => ['speler_' + v.id, v])]) if (!taal.stem[f] && !taal.dier[wie.dier]) letOp.push(`${wie.naam} heeft nog geen dierentaal`);
if (lijst) for (const z of [...dier, ...kijk, ...(groep5 ? vast : []), ...hint, ...kind.map((k) => ({ ...k, wie: maatje })), ...grap]) console.log(`${z.id}\t${z.wie}\t${vul(z.tekst, dal)}`);

const tk = toetsTekst(kind.map((z) => z.tekst), niveau, 'kind'), td = toetsTekst([...dier, ...kijk, ...hint].map((z) => z.tekst), niveau, 'dier');
if (groep5) for (const [wie, t] of [['wat het kind leest', tk], ['wat de dieren zeggen', td]]) if (t.woorden >= 100) for (const o of t.opmerkingen) letOp.push(`${wie}, over het hele verhaal: ${o}`);
const perFiguur = {};
for (const z of [...dier, ...kijk, ...hint]) perFiguur[z.wie] = (perFiguur[z.wie] || 0) + 1;
if (!lijst) {
  if (plekmap) console.log(`zinnen bij klikgrapjes: ${grap.length}`);
  console.log(`kindzinnen: ${kind.length} (${Object.values(afl.gesprekken).reduce((n, g) => n + Object.values(g.knopen).reduce((m, k) => m + (k.kies || []).length, 0), 0)} in gesprekken, ${Object.values(afl.leesdingen).reduce((n, l) => n + l.regels.length, 0)} op leesdingen)`);
  console.log(`  ${tk.woorden} woorden, ${tk.woordenPerZin.toFixed(1)} per zin, ${tk.letters.toFixed(2)} letters en ${tk.lettergrepen.toFixed(2)} lettergrepen per woord, ${tk.langProcent.toFixed(1)} % lang ${tk.opmerkingen.join('; ')}`);
  console.log(`dierzinnen: ${dier.length} in gesprekken, ${kijk.length} kijk- en reactiezinnen, ${hint.length} hintzinnen`);
  console.log(`  ${td.woorden} woorden, ${td.woordenPerZin.toFixed(1)} per ${groep5 ? `ballon, ${td.woordenPerEchteZin.toFixed(1)} per echte zin` : 'zin'}, ${td.letters.toFixed(2)} letters en ${td.lettergrepen.toFixed(2)} lettergrepen per woord, ${td.langProcent.toFixed(1)} % lang ${td.opmerkingen.join('; ')}`);
  console.log('  per figuur: ' + Object.entries(perFiguur).map(([k, n]) => `${k} ${n}`).join(', '));
  for (const l of letOp) console.log('let op: ' + l);
  for (const f of fouten) console.log('FOUT: ' + f);
  console.log(fouten.length ? `NIET GOED: ${fouten.length} fouten` : `GOED: alle tekst is AVI ${niveau} en alles verwijst naar iets dat bestaat`);
}
process.exit(fouten.length ? 1 : 0);
