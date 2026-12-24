#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Rekent ALLE lotingen van een aflevering door en bewijst dat het einde altijd bereikbaar is en dat niemand kan vastlopen.
//   node toets_puzzels.js [aflevering.json] [--alles]  alle lotingen; uitgang 1 bij een fout
//   ... --alles --deel 3/8                             alleen het derde achtste deel: zo reken je met acht processen naast elkaar
//   node toets_puzzels.js [aflevering.json] --pad "dader=knol,meel=ruil,fles=toren,bos=korf,plek_gieter=haven,plek_emmer=markt,plek_bloemen=bosrand"
//                                                      de kortste oplossing van een loting, als JSON: {lot, zetten: [{zet, vlaggen, tas, gesprek}]}
//                                                      met na elke zet de stand die de automatische speler moet zien
// Als module:  import { lotingen, oplossing, toets } from './toets_puzzels.js'   (toets_puzzels.mjs geeft hetzelfde door)
//
// Het model is dezelfde logica als de verhaalmotor (PLAN.md hoofdstuk 6), zonder beeld en zonder tekst:
//  - een toestand = vlaggen + tas + (in een gesprek: welk gesprek en welke knoop). Waar de speler staat telt niet mee:
//    lopen is altijd terug te doen, dus een plek telt als "bereikbaar" of niet (dichte uitgangen meegerekend).
//  - een zet = iets oprapen, op een ding tikken, een voorwerp op een ding of een dier gebruiken, een dier aanspreken,
//    een voorwerp in de tas bekijken, een kindzin kiezen, of een gesprek verlaten (dat mag altijd).
//  - AFBREKEN (sinds ronde 2). Een zet kan ook halverwege ophouden: de knop `weg` of terug tijdens de ballonnen, een leesblad
//    dat dichtgaat voor het uit is, de app die sluit. De regel van de regie (kern/verhaal.gd): een lijst gevolgen valt in
//    stukken, een stuk eindigt na een `lees` of een `gesprek`. Aan het begin van een stuk gebeuren ALLE toestandsgevolgen
//    (zet, wis, geef, neem) van dat stuk in een keer, voor de eerste ballon. Houdt het daarna op, dan vervallen de volgende
//    stukken en is het gesprek dicht. Een leesding dat niet uitgelezen is geeft zijn eigen `dan` niet. Elke plek waar het
//    kan ophouden is hier een eigen zet met " [afgebroken]" achter de naam; ook die toestanden mogen niet vastlopen.
//    De motor heeft daarnaast een eigen vangnet (de vlag half:<gesprek>); dat zit NIET in dit model: de JSON moet zonder
//    dat vangnet al veilig zijn.
//  - vastlopen = een toestand die je kunt bereiken en van waaruit het einde niet meer te halen is.
//  - om het aantal toestanden klein te houden tellen alleen vlaggen mee die iets VERANDEREN aan wat er kan (zie `ontleed`):
//    een keuze die alleen tekst geeft of een vlag zet waar geen puzzel naar kijkt, is geen zet. Een beginknoop met
//    `eens` (de begroeting) kan hier elke keer, naast de gewone regel: een zet met " [begroeting]" achter de naam, die niet in
//    `pad` voorkomt (`voluit` zet hem erin). Zo een knoop mag geen gevolgen hebben. Een keuze met `eens` mag
//    alleen tekst en toestandsgevolgen hebben (geen `naar`, geen lees, gesprek of ga): dan kan `eens` nooit iets blokkeren
//    en hoeft het model `vroeg:` niet bij te houden. `toets()` keurt een aflevering af die zich daar niet aan houdt.
//  - FORMAAT 2 (tmp/plan/seizoen/MOTOR.md 3 en 15.2). `als` in een lijst gevolgen wordt platgeslagen zoals de stand is voor de lijst begint. `speel` is als
//    `lees`: het kind kan er weg, en anders gebeurt `uit` van de eerste uitkomst (de uitkomsten mogen voor een puzzel niet verschillen). `rust` is alleen
//    een plek waar het kan ophouden. Een dalwaarde waar een puzzel naar kijkt is een extra loting: ["dal", "baan", "ballon"] rekent alle waarden van
//    dal.baan door, onder de naam "dal.baan"; hoogstens twee, en nooit een die het kind in deze aflevering kiest. De andere nieuwe voorwaarden (klaar, draagt,
//    kleed, grapjes, lintjes, hier) mogen nergens staan waar een puzzel van afhangt, en na_lezen, beloning en per_regel mogen niets doen dat ertoe doet.
//    Doet een `aankomst` iets, dan is dat een zet: "kom wagon" = loop daarheen, en het gebeurt.
//  - de regel van hoogstens drie kaartjes zit niet in het model: met de pijl `meer` is elk kaartje dat klopt te bereiken.
import fs from 'node:fs';
import { leesDal, waarden } from './invul.mjs';

export function waar(v, s) {
  if (v === null || v === undefined || v === true) return true;
  if (typeof v === 'string') return s.v.has(v);
  const [soort, ...r] = v;
  switch (soort) {
    case 'niet': return !waar(r[0], s);
    case 'en': return r.every((x) => waar(x, s));
    case 'of': return r.some((x) => waar(x, s));
    case 'min': return r.slice(1).filter((x) => waar(x, s)).length >= r[0];
    case 'heeft': return s.t.has(r[0]);
    case 'lot': return s.lot[r[0]] === r[1];
    case 'dal': if (r.length > 1 && s.lot['dal.' + r[0]] !== undefined) return s.lot['dal.' + r[0]] === r[1];
    default: throw new Error('deze voorwaarde mag niet in iets waar een puzzel van afhangt: ' + JSON.stringify(v));
  }
}

// Alle lotingen: het volledige product. Een loting met `als` doet alleen mee als die voorwaarde klopt (anders '').
export function lotingen(afl, dal = leesDal()) {
  let alle = [{}];
  for (const n of ontleed(afl).dalnamen) alle = alle.flatMap((lot) => (waarden(dal, n) || []).map((w) => ({ ...lot, ['dal.' + n]: w })));
  for (const l of afl.lotingen) {
    const nieuw = [];
    for (const lot of alle) {
      if (l.als && !waar(l.als, { v: new Set(), t: new Set(), lot })) nieuw.push({ ...lot, [l.id]: '' });
      else for (const w of l.uit) nieuw.push({ ...lot, [l.id]: w });
    }
    alle = nieuw;
  }
  return alle;
}

function vlaggenIn(v, uit) {
  if (typeof v === 'string') uit.add(v);
  else if (Array.isArray(v)) for (const x of v.slice(1)) if (typeof x === 'string' && ['niet', 'en', 'of', 'min'].includes(v[0]) || Array.isArray(x)) vlaggenIn(x, uit);
}

// Welke vlaggen tellen mee, en welke regels en keuzes doen iets? Een vast punt: een regel "doet iets" als hij een voorwerp
// geeft of neemt, een gesprek of leesding met gevolgen start, naar een andere knoop gaat, of een vlag zet die meetelt; de
// voorwaarden van zulke regels tellen dan zelf ook mee.
export function ontleed(afl) {
  const belang = new Set(), dalnamen = new Set(), lotnamen = new Set(), twee = afl.formaat === 2;
  let groei = true;
  const dalIn = (v) => { if (!Array.isArray(v)) return; if (v[0] === 'dal') dalnamen.add(v[1]); else if (v[0] === 'lot') lotnamen.add(v[1]); else v.slice(1).forEach(dalIn); };
  const neem = (v) => { const voor = belang.size; if (v !== null && v !== undefined) { vlaggenIn(v, belang); dalIn(v); } if (belang.size > voor) groei = true; };
  const doet = (gevolgen) => (gevolgen || []).some((g) => ['geef', 'neem', 'gesprek'].includes(g[0]) || (['zet', 'wis'].includes(g[0]) && belang.has(g[1]))
    || (g[0] === 'lees' && doet(afl.leesdingen[g[1]].dan)) || (g[0] === 'als' && (doet(g[2]) || doet(g[3]))) || (g[0] === 'speel' && Object.values(afl.spelen[g[1]].uit || {}).some(doet)));
  const alsen = [];                                         // elke `als` in een lijst gevolgen: doet hij iets, dan telt zijn voorwaarde mee
  if (twee) (function zoek(x) { if (Array.isArray(x)) { if (x[0] === 'als' && Array.isArray(x[2])) alsen.push(x); x.forEach(zoek); } else if (x && typeof x === 'object') Object.values(x).forEach(zoek); })(afl);
  const keuzeDoet = (c) => doet(c.dan) || (c.naar && c.naar !== 'einde');
  // Een tik die alleen een praatje begint dat zelf niets doet (je bezoek dat slaapt, het bord met een letter te weinig) is geen zet, net als een dier dat alleen vertelt. Een kring van gesprekken houdt hier op.
  const bezig = new Set(), praatDoet = (id) => { if (bezig.has(id)) return false; bezig.add(id); const g = afl.gesprekken[id], r = gesprekDoet(g) || (twee && brengt(g)); bezig.delete(id); return r; };
  // Brengt een gesprek je ergens waar bij het binnenkomen iets gebeurt dat telt (de rij plekken na de regen), dan doet het zelf ook iets.
  const brengt = (g) => (afl.aankomst || []).some((r) => doet((r.dan || []).filter((q) => q[0] !== 'gesprek' || praatDoet(q[1]))) && [r.plek ?? []].flat().some((plek) => JSON.stringify(g).includes(`["ga","${plek}"`)));
  const echt = (l) => (twee ? doet((l || []).filter((g) => g[0] !== 'gesprek' || praatDoet(g[1]))) : doet(l));       // ook een aankomst die alleen een praatje begint (Boem die optreedt) is geen zet
  const dingDoet = (d) => (d.doe || []).some((r) => (twee ? doet((r.dan || []).filter((g) => g[0] !== 'gesprek' || praatDoet(g[1]))) : doet(r.dan)));
  // Een voorwerp aan een dier geven telt alleen mee als het gesprek vanaf die knoop ergens iets doet: een brief bij de goede of bij de verkeerde buur is allebei alleen een praatje.
  const vanafDoet = (g, naar, gehad = new Set()) => {
    const k = g.knopen[naar];
    if (!k || gehad.has(naar)) return false;
    gehad.add(naar);
    return doet(k.dan) || (k.kies || []).some((c) => doet(c.dan) || vanafDoet(g, c.naar, gehad)) || vanafDoet(g, k.naar, gehad);
  };
  // Wat pas na het einde klopt kan niets meer blokkeren.
  const naEinde = (v) => typeof afl.einde.als === 'string' && (v === afl.einde.als || (Array.isArray(v) && v[0] === 'en' && v.slice(1).some(naEinde)));
  neem(afl.einde.als);
  for (const l of afl.liggen) neem(l.als);
  if (!twee) for (const w of afl.wonen) if (w.gesprek) neem(w.als);
  for (const d of afl.wereld.dicht || []) neem(d.tenzij);
  for (const [id, g] of Object.entries(afl.gesprekken)) for (const s of g.start) {
    if (s.eens && (g.knopen[s.naar].dan || []).length) throw new Error(`${id}.${s.naar}: een beginknoop met eens mag geen gevolgen hebben`);
  }
  // Een gesprek "doet iets" als een van zijn knopen of keuzes dat doet. Alleen dan telt mee in welke knoop het begint
  // (de voorwaarden van `start` en `geef`). Een gesprek dat alleen vertelt, en vlaggen zet waar verder niets naar kijkt,
  // valt zo helemaal uit het model: het kan niets blokkeren.
  const gesprekDoet = (g) => Object.values(g.knopen).some((k) => doet(k.dan) || (k.kies || []).some((c) => doet(c.dan)));
  // Formaat 2: een bewoner telt alleen mee als een gesprek met hem iets doet; dan al zijn regels, want een eerdere kan een latere afdekken.
  const praters = () => new Set(afl.wonen.filter((w) => w.gesprek && gesprekDoet(afl.gesprekken[w.gesprek])).map((w) => w.figuur));
  while (groei) {
    groei = false;
    if (twee) { for (const r of afl.aankomst || []) if (echt(r.dan)) neem(r.als); const p = praters(); for (const w of afl.wonen) if (p.has(w.figuur) && !naEinde(w.als)) neem(w.als); for (const g of alsen) if (doet([g])) neem(g[1]); }
    for (const d of Object.values(afl.dingen)) if (dingDoet(d)) for (const r of d.doe) neem(r.als);   // een eerdere regel kan een latere afdekken
    for (const g of Object.values(afl.gesprekken)) {
      if (!gesprekDoet(g)) continue;
      for (const s of g.start) if (!s.eens) neem(s.als);
      for (const v of new Set((g.geef || []).map((x) => x.met))) { const rij = g.geef.filter((x) => x.met === v); if (rij.some((x) => vanafDoet(g, x.naar))) for (const x of rij) neem(x.als); }
      for (const k of Object.values(g.knopen)) for (const c of k.kies || []) if (keuzeDoet(c)) neem(c.als);
    }
  }
  return { belang, lotnamen, doet, echt, vanafDoet, naEinde, keuzeDoet, dingDoet, gesprekDoet, dalnamen: twee ? [...dalnamen] : [], praters: twee ? praters() : null };
}

const TOESTAND = new Set(['zet', 'wis', 'geef', 'neem', 'dal', 'kleed', 'staart']);      // TOESTAND in kern/aflevering.gd; de laatste drie zijn geen puzzel
const BREEKT = new Set(['lees', 'gesprek', 'speel', 'rust']);                              // hier wacht de lijst op het kind
const AF = ' [afgebroken]', GROET = ' [begroeting]';

function maakSpel(afl, lot) {
  const { belang, doet, keuzeDoet, gesprekDoet, naEinde, praters, ...rest } = ontleed(afl);
  const eens = (f) => { const wist = new Map(); return (x) => { if (!wist.has(x)) wist.set(x, f(x)); return wist.get(x); }; };      // deze antwoorden hangen niet van de stand af: een keer uitrekenen
  const echt = eens(rest.echt), dingDoet = eens(rest.dingDoet), helpt = eens((g) => new Set((g.geef || []).filter((x) => rest.vanafDoet(g, x.naar)).map((x) => x.met)));
  const open = new Set([...afl.wereld.plekken, ...afl.wereld.uitstapjes]);
  const sleutel = (s) => [...s.v].sort().join(',') + '|' + [...s.t].sort().join(',') + '|' + (s.c ? s.c.join('.') : '');
  const kopie = (s) => ({ v: new Set(s.v), t: new Set(s.t), c: s.c ? [...s.c] : null, lot });
  const dicht_ = (s) => { const n = kopie(s); n.c = null; return n; };          // hier houdt het op: het gesprek is dicht

  function bereikbaar(s) {
    const uit = new Set([afl.wereld.start.plek]), rij = [afl.wereld.start.plek];
    const dicht = (a, b) => (afl.wereld.dicht || []).some((d) => ((d.van === a && d.naar === b) || (!d.weg && d.van === b && d.naar === a)) && !waar(d.tenzij, s));      // `weg`: de plek zelf verdwijnt; wie er begon komt er nog wel uit
    while (rij.length) {
      const p = rij.pop();
      for (const [a, b] of afl.wereld.wegen) for (const [x, y] of [[a, b], [b, a]]) {
        if (x === p && open.has(y) && !uit.has(y) && !dicht(x, y)) { uit.add(y); rij.push(y); }
      }
    }
    return uit;
  }

  function doe1(g, s) {
    switch (g[0]) {
      case 'zet': if (belang.has(g[1])) s.v.add(g[1]); break;
      case 'wis': s.v.delete(g[1]); break;
      case 'geef': s.t.add(g[1]); break;
      case 'neem': s.t.delete(g[1]); break;
      case 'dal': case 'kleed': case 'staart': break;
      default: throw new Error('geen toestandsgevolg: ' + g[0]);
    }
  }
  // Elke `als` door het goede rijtje vervangen, zoals de stand NU is. Doet hij niets voor een puzzel, dan maakt het niet uit welk: dan telt alleen of het kind er weg kan.
  function plat(l, s) {
    return (l || []).flatMap((g) => (g[0] !== 'als' ? [g] : doet([g]) ? plat(waar(g[1], s) ? g[2] : g[3], s) : JSON.stringify(g).match(/\["(lees|speel|rust)"/) ? [['rust']] : [['wacht', 0]]));
  }
  // Voert een lijst gevolgen uit op s (verandert s), precies zoals de regie (kern/verhaal.gd): de lijst valt in stukken, een
  // stuk eindigt na een `lees` of `gesprek`. Aan het begin van een stuk gebeuren alle toestandsgevolgen van dat stuk in een
  // keer; daarna komt wat het kind ziet. Daar kan het ophouden: die toestand komt in `af`, en de volgende stukken vervallen.
  // Geeft true als een `gesprek` in de lijst het gesprek overnam.
  function voerUit(gevolgen, s, af) {
    const l = plat(gevolgen, s);
    for (let i = 0; i < l.length; i++) {
      if (i === 0 || BREEKT.has(l[i - 1][0])) {
        for (let j = i; j < l.length && !BREEKT.has(l[j][0]); j++) if (TOESTAND.has(l[j][0])) doe1(l[j], s);
        if (l.slice(i).some((g) => !TOESTAND.has(g[0]))) af.push(dicht_(s));       // weg, terug of de app dicht, ergens in dit stuk
      }
      const g = l[i];
      if (g[0] === 'lees') { af.push(dicht_(s)); if (voerUit(afl.leesdingen[g[1]].dan, s, af)) return true; }
      else if (g[0] === 'speel') { af.push(dicht_(s)); if (voerUit(Object.values(afl.spelen[g[1]].uit || {})[0], s, af)) return true; }
      else if (g[0] === 'gesprek') { begin(g[1], g[2], s, af); return true; }
      else if (g[0] === 'ga' && afl.formaat === 2) {                              // wat daar bij het binnenkomen gebeurt, gebeurt nu meteen
        const nu = (afl.aankomst || []).map((r, i) => [r, 'gekomen_' + i]).filter(([r, vlag]) => ['*', g[1]].some((p) => [r.plek ?? '*'].flat().includes(p)) && echt(r.dan) && !s.v.has(vlag) && waar(r.als, s));
        for (const [r, vlag] of nu) { af.push(dicht_(s)); if (r.eens) s.v.add(vlag); if (voerUit(r.dan, s, af) && s.c) return true; }
      }
      // zeg, kijk, hint, geluid, grapje, wacht, waai, beeld: geen logica
    }
    return false;
  }

  function begin(id, knoop, s, af) {
    const g = afl.gesprekken[id];
    if (!g) throw new Error('gesprek bestaat niet: ' + id);
    const k = knoop || (g.start.find((x) => !x.eens && waar(x.als, s)) || {}).naar;
    if (!k) { s.c = null; return; }
    ga(id, k, s, af, 0);
  }
  // Ga een knoop binnen: de gevolgen (toestand eerst, dan de ballonnen en de rest), en door naar de volgende zolang er
  // niets te kiezen valt.
  function ga(id, knoop, s, af, diep) {
    if (diep > 30) throw new Error(`gesprek ${id} draait in een kring bij ${knoop}`);
    if (knoop === 'einde') { s.c = null; return; }
    const k = afl.gesprekken[id].knopen[knoop];
    if (!k) throw new Error(`knoop bestaat niet: ${id}.${knoop}`);
    s.c = [id, knoop];
    if ((k.zeg || []).length && !(k.dan || []).length) af.push(dicht_(s));
    if (voerUit(k.dan, s, af)) return;                       // een gevolg nam het gesprek over
    if (k.kies && k.kies.length) return;
    ga(id, k.naar || 'einde', s, af, diep + 1);
  }
  function kies(id, knoop, c, s, af) {
    if ((c.zeg || []).length && !(c.dan || []).length) af.push(dicht_(s));
    if (voerUit(c.dan, s, af)) return;
    if (c.naar) ga(id, c.naar, s, af, 0);
  }

  // Alle zetten vanuit s: [naam, toestand]. Een zet die kan ophouden geeft ook `naam [afgebroken]`, een per plek waar dat kan.
  function zetten(s) {
    const uit = [];
    const doe = (naam, f) => {
      const n = kopie(s), af = [];
      f(n, af);
      uit.push([naam, n]);
      const gezien = new Set([sleutel(n)]);
      for (const a of af) { const k = sleutel(a); if (!gezien.has(k)) { gezien.add(k); uit.push([naam + AF, a]); } }
    };
    if (s.c) {
      const [id, knoop] = s.c;
      const k = afl.gesprekken[id].knopen[knoop];
      for (const c of k.kies || []) {
        if (!keuzeDoet(c) || !waar(c.als, s)) continue;
        doe(`kies ${id}.${knoop}.${c.id}`, (n, af) => kies(id, knoop, c, n, af));
      }
      doe(`weg ${id}`, (n) => { n.c = null; });
      return uit;
    }
    const plekken = bereikbaar(s);
    for (const l of afl.liggen) {
      const plek = typeof l.plek === 'string' ? l.plek : lot[l.plek.lot];
      if (!waar(l.als, s) || !plekken.has(plek) || s.v.has('opgeraapt_' + l.voorwerp)) continue;
      doe(`pak ${l.voorwerp}@${plek}`, (n) => { n.v.add('opgeraapt_' + l.voorwerp); n.t.add(l.voorwerp); });
    }
    for (const [sl, d] of Object.entries(afl.dingen)) {
      if (!plekken.has(sl.split('/')[0]) || !dingDoet(d)) continue;
      const tik = (d.doe || []).find((r) => !r.met && waar(r.als, s));
      if (tik) doe(`tik ${sl}`, (n, af) => voerUit(tik.dan, n, af));
      for (const v of s.t) {
        const r = (d.doe || []).find((x) => x.met === v && waar(x.als, s));
        if (r) doe(`gebruik ${v} op ${sl}`, (n, af) => voerUit(r.dan, n, af));
      }
    }
    const gezien = new Set();
    for (const w of afl.wonen) {
      if (gezien.has(w.figuur) || (praters && !praters.has(w.figuur)) || naEinde(w.als) || !waar(w.als, s)) continue;
      gezien.add(w.figuur);
      if (!w.gesprek || !plekken.has(w.plek) || !gesprekDoet(afl.gesprekken[w.gesprek])) continue;
      doe(`praat ${w.figuur}@${w.plek}`, (n, af) => begin(w.gesprek, null, n, af));
      // de eerste keer gaat een begroeting (`eens`) voor: dan kom je ergens anders uit, met misschien al iets in de tas
      // (staat er een gewone regel voor die al klopt, dan wint die: wie het gevraagde bij zich heeft wordt meteen begrepen)
      for (const r of afl.gesprekken[w.gesprek].start) { if (!waar(r.als, s)) continue; if (!r.eens) break; doe(`praat ${w.figuur}@${w.plek}${GROET}`, (n, af) => ga(w.gesprek, r.naar, n, af, 0)); }
      for (const v of s.t) {
        if (!helpt(afl.gesprekken[w.gesprek]).has(v)) continue;
        const r = afl.gesprekken[w.gesprek].geef.find((x) => x.met === v && waar(x.als, s));
        if (r) doe(`geef ${v} aan ${w.figuur}@${w.plek}`, (n, af) => ga(w.gesprek, r.naar, n, af, 0));
      }
    }
    for (const d of afl.wereld.dicht || []) {
      if (plekken.has(d.van) && !waar(d.tenzij, s)) doe(`uitgang ${d.van}>${d.naar}`, (n, af) => voerUit(d.dan, n, af));
    }
    (afl.aankomst || []).forEach((r, i) => {
      const plek = [r.plek ?? '*'].flat().find((p) => p === '*' || plekken.has(p)), vlag = 'gekomen_' + i;
      if (!plek || !echt(r.dan) || s.v.has(vlag) || !waar(r.als, s)) return;
      doe(`kom ${plek === '*' ? afl.wereld.start.plek : plek}`, (n, af) => { if (r.eens) n.v.add(vlag); voerUit(r.dan, n, af); });
    });
    for (const v of s.t) if (afl.voorwerpen[v].doe) doe(`bekijk ${v}`, (n, af) => voerUit(afl.voorwerpen[v].doe, n, af));
    return uit;
  }

  // Het begin: `wereld.start.dan`. Ook dat kan ophouden (de app sluit in het eerste gesprek); die toestanden doen mee.
  function start() {
    const s = { v: new Set(), t: new Set(), c: null, lot }, af = [];
    voerUit(afl.wereld.start.dan, s, af);
    return [s, ...af];
  }
  return { sleutel, zetten, start, klaar: (s) => waar(afl.einde.als, s) };
}

// Doorzoekt een loting helemaal. Geeft { stappen, toestanden, kortste, pad, vast: [sleutels], gebruikt: Set(zetnamen) }.
// `pad` en `stappen` zijn de kortste weg ZONDER afbreken (die kan de automatische speler nadoen); `vast` telt alles mee.
export function oplossing(afl, lot) {
  const spel = maakSpel(afl, lot);
  const [s0, ...ook] = spel.start(), k0 = spel.sleutel(s0);
  const gezien = new Set([k0]), kinderen = new Map(), heel = new Map(), doel = new Set(), gebruikt = new Set();
  let rij = [[k0, s0]];
  for (const s of ook) { const k = spel.sleutel(s); if (!gezien.has(k)) { gezien.add(k); rij.push([k, s]); } }
  while (rij.length) {
    const volgende = [];
    for (const [k, s] of rij) {
      if (spel.klaar(s)) { doel.add(k); kinderen.set(k, []); continue; }
      const kids = [], gewoon = [];
      for (const [naam, n] of spel.zetten(s)) {
        const kn = spel.sleutel(n);
        if (kn === k) continue;
        kids.push(kn);
        if (!naam.includes(' [')) { gebruikt.add(naam.replace(/@.*/, '')); gewoon.push([naam, kn]); }
        if (!gezien.has(kn)) { gezien.add(kn); volgende.push([kn, n]); }
      }
      kinderen.set(k, kids);
      heel.set(k, gewoon);
    }
    rij = volgende;
  }
  // van welke toestanden is het einde te halen? Achteruit vanaf de doelen.
  const ouders = new Map();
  for (const [k, kids] of kinderen) for (const c of kids) { if (!ouders.has(c)) ouders.set(c, []); ouders.get(c).push(k); }
  const haalbaar = new Set(doel), stapel = [...doel];
  while (stapel.length) for (const o of ouders.get(stapel.pop()) || []) if (!haalbaar.has(o)) { haalbaar.add(o); stapel.push(o); }
  const vast = [...gezien].filter((k) => !haalbaar.has(k));
  // de kortste weg met alleen hele zetten
  const van = new Map([[k0, null]]);
  let eerste = null;
  for (let laag = [k0]; laag.length && !eerste;) {
    const volgende = [];
    for (const k of laag) {
      if (doel.has(k)) { eerste = k; break; }
      for (const [naam, kn] of heel.get(k) || []) if (!van.has(kn)) { van.set(kn, [k, naam]); volgende.push(kn); }
    }
    laag = volgende;
  }
  const pad = [];
  for (let k = eerste; k && van.get(k); k = van.get(k)[0]) pad.unshift(van.get(k)[1]);
  // dezelfde weg nog eens, met na elke zet de stand: alleen de vlaggen waar een puzzel naar kijkt, niet alle vlaggen van het spel
  const stappen = [];
  let nu = s0;
  for (const zet of pad) {
    nu = spel.zetten(nu).find(([naam]) => naam === zet)[1];
    stappen.push({ zet, vlaggen: [...nu.v].filter((v) => !/^(opgeraapt|gekomen)_/.test(v)).sort(), tas: [...nu.t].sort(), gesprek: nu.c ? nu.c.join('.') : '' });
  }
  return { stappen, toestanden: gezien.size, kortste: eerste ? pad.length : -1, pad, vast, gebruikt };
}

// De weg `pad` zoals hij in het spel echt gaat: wie een dier voor het eerst aanspreekt wordt begroet, en komt dan soms niet meteen
// uit waar `pad` op rekent. Dan eerst het goede kaartje, of nog een keer aanspreken. Zelfde vorm als `stappen`.
export function voluit(afl, lot, pad) {
  const spel = maakSpel(afl, lot), gegroet = new Set(), uit = [];
  let [nu] = spel.start();
  const stap = (zet, n) => {
    nu = n;
    uit.push({ zet, vlaggen: [...n.v].filter((v) => !/^(opgeraapt|gekomen)_/.test(v)).sort(), tas: [...n.t].sort(), gesprek: n.c ? n.c.join('.') : '' });
  };
  for (const zet of pad) {
    const kan = new Map(spel.zetten(nu)), doel = kan.get(zet);
    const groet = zet.startsWith('praat ') && !gegroet.has(zet.replace(/@.*/, '')) ? kan.get(zet + GROET) : null;
    if (groet) {
      gegroet.add(zet.replace(/@.*/, ''));
      stap(zet, groet);
      if (spel.sleutel(groet) === spel.sleutel(doel)) continue;
      const kaart = spel.zetten(nu).find(([naam, n]) => naam.startsWith('kies ') && spel.sleutel(n) === spel.sleutel(doel));
      if (kaart) { stap(...kaart); continue; }
      const weg = spel.zetten(nu).find(([naam]) => naam.startsWith('weg '));
      if (weg) stap(...weg);
    }
    stap(zet, new Map(spel.zetten(nu)).get(zet));
  }
  return uit;
}

// Regels waar het model op steunt; een aflevering die ze breekt, wordt afgekeurd.
export function vormfouten(afl, dal = leesDal()) {
  const uit = [], o = ontleed(afl);
  if (o.dalnamen.length > 2) uit.push(`een puzzel kijkt naar meer dan twee dalwaarden: ${o.dalnamen.join(', ')}`);
  for (const n of o.dalnamen) if (!waarden(dal, n)) uit.push(`dal ${n} staat niet in dal.json`); else if (dal.waarden[n.split('.')[0]].van >= afl.nummer) uit.push(`dal ${n} wordt in deze aflevering (of later) gekozen: daar mag geen puzzel naar kijken`);
  JSON.stringify(afl, (k, v) => { if (Array.isArray(v) && Array.isArray(v[0])) for (const g of v) if (g?.[0] === 'dal' && o.dalnamen.some((n) => n.split('.')[0] === String(g[1]).split('.')[0])) uit.push(`["dal", "${g[1]}", "${g[2]}"]: dat verandert hier, en een puzzel kijkt ernaar`); return v; });
  // de uitkomsten van een speelvorm doen voor een puzzel precies hetzelfde
  const kern = (l) => JSON.stringify((l || []).filter((g) => o.doet([g])));
  for (const [n, s] of Object.entries(afl.spelen || {})) if (new Set(Object.values(s.uit || {}).map(kern)).size > 1) uit.push(`spel ${n}: de uitkomsten ${Object.keys(s.uit).join(' en ')} doen voor een puzzel niet hetzelfde`);
  // wat er zo tussendoor gebeurt mag nooit iets doen waar een puzzel naar kijkt
  for (const [wat, l] of [['na_lezen', afl.na_lezen], ['beloning', afl.beloning && [afl.beloning]]]) for (const r of l || []) if (o.doet(r.dan)) uit.push(`${wat} ${r.plek || ''}: doet iets waar een puzzel naar kijkt`);
  for (const [n, l] of Object.entries(afl.leesdingen)) for (const r of l.per_regel || []) if (o.doet(r)) uit.push(`leesding ${n}: per_regel doet iets waar een puzzel naar kijkt`);
  const regie = (l) => (l || []).flatMap((g) => (g[0] === 'als' ? [...regie(g[2]), ...regie(g[3])] : BREEKT.has(g[0]) || ['ga', 'blad'].includes(g[0]) || (afl.formaat !== 2 && !TOESTAND.has(g[0]) && !['zeg', 'kijk', 'geluid', 'grapje', 'wacht', 'waai', 'beeld', 'hint'].includes(g[0])) ? [g] : []));
  for (const [id, g] of Object.entries(afl.gesprekken)) for (const [kn, k] of Object.entries(g.knopen)) for (const c of k.kies || []) {
    if (c.eens && (c.naar || regie(c.dan).length)) uit.push(`${id}.${kn}.${c.id}: een keuze met eens mag geen naar en geen lees, gesprek of ga hebben`);
  }
  return uit;
}

// Plekken waar je altijd kunt komen, wat er ook gebeurd is: bereikbaar zonder een enkele uitgang die dicht kan zijn.
function altijdOpen(afl) {
  const open = new Set([...afl.wereld.plekken, ...afl.wereld.uitstapjes]), uit = new Set([afl.wereld.start.plek]), rij = [afl.wereld.start.plek];
  const kanDicht = (a, b) => (afl.wereld.dicht || []).some((d) => (d.van === a && d.naar === b) || (!d.weg && d.van === b && d.naar === a));
  while (rij.length) {
    const p = rij.pop();
    for (const [a, b] of afl.wereld.wegen) for (const [x, y] of [[a, b], [b, a]]) if (x === p && open.has(y) && !uit.has(y) && !kanDicht(x, y)) { uit.add(y); rij.push(y); }
  }
  return uit;
}

// `alles`: reken elke loting apart door. Anders: lotingen die alleen verschillen in WAAR een los voorwerp ligt, terwijl al die
// plekken altijd open zijn, hebben dezelfde puzzel; daarvan rekenen we er een door. Net zo voor een loting die in geen voorwaarde staat waar een puzzel van
// afhangt: die bepaalt alleen wat iemand zegt of wat je ziet.
export function toets(afl, { stil = false, alles = false, deel = null } = {}) {
  const alle = lotingen(afl).filter((_, i) => !deel || i % deel[1] === deel[0] - 1), fouten = vormfouten(afl), gebruikt = new Set(), vrij = altijdOpen(afl), gedaan = new Map();
  const alleenPlek = new Set(afl.liggen.filter((l) => typeof l.plek !== 'string').map((l) => l.plek.lot));
  const telt = ontleed(afl).lotnamen;
  for (const l of afl.lotingen) for (const w of l.uit) if (alleenPlek.has(l.id) && !afl.wereld.plekken.includes(w) && !afl.wereld.uitstapjes.includes(w)) fouten.push(`loting ${l.id}: plek ${w} doet niet mee`);
  let toestanden = 0, min = Infinity, max = 0, langste = null, gerekend = 0;
  for (const lot of alle) {
    const naam = Object.entries(lot).filter(([, w]) => w).map(([k, w]) => `${k}=${w}`).join(',');
    const soort = alles ? naam : Object.entries(lot).map(([k, w]) => (w && !telt.has(k) && !k.startsWith('dal.') && (!alleenPlek.has(k) || vrij.has(w)) ? `${k}=*` : `${k}=${w}`)).join(',');
    let r = gedaan.get(soort);
    if (!r) {
      try { r = oplossing(afl, lot); } catch (e) { fouten.push(`${naam}: ${e.message}`); continue; }
      gedaan.set(soort, r);
      gerekend++;
      toestanden += r.toestanden;
      for (const g of r.gebruikt) gebruikt.add(g);
    }
    if (r.kortste < 0) fouten.push(`${naam}: het einde is niet bereikbaar`);
    else { min = Math.min(min, r.kortste); if (r.kortste > max) { max = r.kortste; langste = naam; } }
    if (r.vast.length) fouten.push(`${naam}: ${r.vast.length} toestanden lopen vast, bv. ${r.vast[0]}`);
  }
  // inhoud die in geen enkele loting iets doet, is een fout in de gegevens
  const dood = [], o = ontleed(afl);
  for (const [sl, d] of Object.entries(afl.dingen)) (d.doe || []).forEach((r) => {
    const n = r.met ? `gebruik ${r.met} op ${sl}` : `tik ${sl}`;
    const praat = (g) => { const k = g[2] && afl.gesprekken[g[1]].knopen[g[2]]; return k ? !o.doet(k.dan) && !(k.kies || []).some(o.keuzeDoet) : !o.gesprekDoet(afl.gesprekken[g[1]]); };
    const praatje = (r.dan || []).every((g) => g[0] === 'ga' || g[0] === 'gesprek' && praat(g));      // na het slot: een tik op de stoel is een tik op wie erop zit; en `ga` alleen brengt je er: het raam van de trein
    if (!gebruikt.has(n) && o.dingDoet({ doe: [r] }) && !praatje) dood.push(n);
  });
  for (const [id, g] of Object.entries(afl.gesprekken)) for (const [kn, k] of Object.entries(g.knopen)) for (const c of k.kies || []) {
    if (!gebruikt.has(`kies ${id}.${kn}.${c.id}`) && o.keuzeDoet(c) && o.gesprekDoet(g)) dood.push(`kies ${id}.${kn}.${c.id}`);
  }
  for (const l of afl.liggen) if (![...gebruikt].some((g) => g === `pak ${l.voorwerp}`)) dood.push(`pak ${l.voorwerp}`);
  if (deel) dood.length = 0;                             // een deel ziet niet alles; dat keurt de gewone keer
  if (!stil) {
    console.log(`${alle.length} lotingen; ${gerekend} verschillende puzzels doorgerekend, ${toestanden} toestanden` + (alles ? '' : ' (de rest verschilt alleen in een altijd open plek, of in wat iemand zegt; --alles rekent ze alle door)'));
    console.log(`kortste weg naar het einde: ${min} tot ${max} zetten (langste: ${langste})`);
    for (const d of dood) console.log('NOOIT GEBRUIKT: ' + d);
    for (const f of fouten.slice(0, 20)) console.log('FOUT: ' + f);
    console.log(fouten.length || dood.length ? `NIET GOED: ${fouten.length} fouten, ${dood.length} dode stukken` : 'GOED: elke loting is uit te spelen en niemand kan vastlopen, ook niet door af te breken');
  }
  return { lotingen: alle.length, gerekend, toestanden, min, max, fouten, dood };
}

if (process.argv[1] && import.meta.url === new URL(`file://${process.argv[1]}`).href) {
  const args = process.argv.slice(2), i = args.indexOf('--pad');
  const wens = i >= 0 ? args.splice(i, 2)[1] : null;
  const j = args.indexOf('--deel'), deel = j >= 0 ? args.splice(j, 2)[1].split('/').map(Number) : null;
  const afl = JSON.parse(fs.readFileSync(args.find((a) => !a.startsWith('--')) || new URL('../../spel/verhaal/aflevering1/aflevering.json', import.meta.url), 'utf8'));
  if (wens !== null) {
    const wil = Object.fromEntries(wens.split(',').filter(Boolean).map((p) => p.split('=')));
    const lot = lotingen(afl).find((l) => Object.entries(wil).every(([k, w]) => l[k] === w));
    if (!lot) { console.error('zo een loting bestaat niet'); process.exit(2); }
    const r = oplossing(afl, lot);
    console.log(JSON.stringify({ lot, zetten: r.stappen }, null, 1));
    process.exit(r.kortste < 0 || r.vast.length ? 1 : 0);
  }
  const r = toets(afl, { alles: args.includes('--alles'), deel });
  process.exit(r.fouten.length || r.dood.length ? 1 : 0);
}
