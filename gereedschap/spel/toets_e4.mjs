// SPDX-License-Identifier: GPL-3.0-or-later
// Toetst of een zin past bij het leesniveau van een verhaal en zegt waarom niet. ES-module zonder afhankelijkheden; werkt in Node en in de browser.
//   node toets_e4.mjs "De vos rent weg."            een zin (rol kind)
//   node toets_e4.mjs --dier "..."                  een zin die het dier zegt
//   node toets_e4.mjs --niveau M5 "..."             voor een verhaal van groep 5: B5, M5 of E5. Zonder --niveau is het E4
//   node toets_e4.mjs --bestand zinnen.txt          een zin per regel; regels met # tellen niet mee
//   node toets_e4.mjs --test                        de eigen tests
// `fout` = mag niet mee. `let op` = mag, maar kijk er nog eens naar.
// De niveaus: E4 = eind groep 4 (aflevering 1 tot en met 3, en alles wat meer verhalen gebruiken) - B5 = begin groep 5, onze eigen stap tussen E4 en M5 - M5 = midden groep 5 - E5 = eind groep 5.
// Bron van de woordregels: Cito, Wetenschappelijke verantwoording LVS-toetsen AVI (2018), tabel 3.1. De gemiddelden: tabel 3.2, geijkt op de leeskaarten zelf (tmp/plan/niveau/klad/ijk.mjs).
// De grenzen voor zinslengte en tekens zijn eigen keuzes: wat er in beeld past (SCHRIJVEN.md, "Groep 5") en wat het oor aankan; zie ook verkenning-lezen.md.
// Wat bij een lager niveau goed is, is dat bij elk hoger niveau ook: een vaste zin van E4 mag overal staan.

export const NIVEAUS = ['E4', 'B5', 'M5', 'E5'];
const RANG = { E4: 0, B5: 1, M5: 2, E5: 3, M6: 4 };

export const GRENZEN = {
  E4: {
    kind: { minWoorden: 3, maxWoorden: 10, maxTekens: 50, maxRegels: 2, maxKommas: 1 },
    dier: { minWoorden: 1, maxWoorden: 12, maxTekens: 75, maxRegels: 3, maxKommas: 2 },
    maxLettergrepen: 4, veelLettergrepen: 4,   // vier mag, maar "enkele": dat geeft een let op
    maxLang: 1, teLang: 3,                     // hoogstens zoveel woorden van drie of meer lettergrepen in een zin (let op), en vanaf zoveel is het fout
    maxLetters: 12, bijzinnen: 1,
    // Over een heel verhaal, gemeten aan de drie leeskaarten E4 van Cito: [van, tot]; null = daar letten we niet op.
    tekst: { letters: [null, 4.1], lettergrepen: [null, 1.32], lang: [null, 5.5] },
  },
  // `vakTekens`: wat Komma onder in beeld zegt (kijken, een hint) staat in een smaller vak; tot zoveel tekens dekt het hoogstens vier regels van de wereld af.
  // `tweeRegels`: tot zoveel tekens past een kaartje op twee regels (drie kaartjes: hoogstens een langer).
  // `maxZin`: zoveel woorden mag een zin in een ballon hebben die langer is dan een zin (de ballon als geheel: maxWoorden). Een kind leest hem hardop, in een adem of met een pauze.
  // `tekst` geldt voor wat het kind leest. Wat de dieren zeggen begint lager (`dier`): dat zijn praatzinnen, met schrik, grappen en geheimen die kort blijven, en een leeskaart is een verhaaltje.
  //   `echteZin`: zoveel woorden heeft een zin van een dier gemiddeld minstens. Losse brokken ("Mijn kijker zit vast. Hij kijkt omlaag.") lezen als groep 4, ook als de ballon lang is.
  // `soorten`: hoeveel woorden met een moeilijkheid van M5 (y, x, c als k of s, 's, een lang woord op een open lettergreep) en van E5 (cadeau, garage, logisch, piano) er in een zin mogen: [gewoon, hoogstens].
  B5: {
    kind: { minWoorden: 4, maxWoorden: 11, maxTekens: 62, maxRegels: 3, maxKommas: 1 },
    dier: { minWoorden: 1, maxWoorden: 14, maxTekens: 78, maxRegels: 3, maxKommas: 2, maxZin: 13, vakTekens: 74 },
    maxLettergrepen: 4, veelLettergrepen: 5, maxLang: 2, teLang: 3, maxLetters: 13, bijzinnen: 1, tweeRegels: 46, soorten: { M5: [1, 1] },
    tekst: { letters: [3.9, 4.22], lettergrepen: [1.25, 1.4], lang: [3.5, 8], nieuw: [1, 4], woordenPerZin: { kind: [6, 9], dier: [7, 10.5] }, dier: { letters: 3.85, lettergrepen: 1.22, lang: 3, nieuw: 0.8, echteZin: 5 } },
  },
  M5: {
    kind: { minWoorden: 4, maxWoorden: 12, maxTekens: 74, maxRegels: 3, maxKommas: 2 },
    dier: { minWoorden: 1, maxWoorden: 17, maxTekens: 96, maxRegels: 4, maxKommas: 2, maxZin: 14, vakTekens: 82 },
    maxLettergrepen: 5, veelLettergrepen: 5, maxLang: 2, teLang: 4, maxLetters: 14, bijzinnen: 1, tweeRegels: 50, soorten: { M5: [2, 2] },
    tekst: { letters: [4.1, 4.33], lettergrepen: [1.33, 1.47], lang: [6.5, 10], nieuw: [2, 9], woordenPerZin: { kind: [6.5, 10], dier: [8, 12] }, dier: { letters: 4.0, lettergrepen: 1.3, lang: 5.5, nieuw: 1.5, echteZin: 5.6 } },
  },
  E5: {
    kind: { minWoorden: 4, maxWoorden: 14, maxTekens: 82, maxRegels: 3, maxKommas: 2 },
    dier: { minWoorden: 1, maxWoorden: 20, maxTekens: 108, maxRegels: 4, maxKommas: 3, maxZin: 16, vakTekens: 88 },
    maxLettergrepen: 6, veelLettergrepen: 5, maxLang: 3, teLang: 5, maxLetters: 15, bijzinnen: 2, tweeRegels: 52, soorten: { M5: [2, 3], E5: [1, 2] },
    tekst: { letters: [4.2, 4.42], lettergrepen: [1.38, 1.52], lang: [8, 11.5], nieuw: [2.5, 9], woordenPerZin: { kind: [7.5, 12], dier: [9, 13] }, dier: { letters: 4.1, lettergrepen: 1.34, lang: 7, nieuw: 2, echteZin: 6.3 } },
  },
};
export const GRENS = GRENZEN.E4;
/** De grenzen van een niveau; een niveau dat niet bestaat is een fout in het script, geen reden om stil E4 te nemen. */
export function grenzen(niveau = 'E4') { const g = GRENZEN[niveau]; if (!g) throw new Error(`niveau "${niveau}" bestaat niet; wel: ${NIVEAUS.join(', ')}`); return g; }
/** Het niveau van een verhaal (aflevering.json); staat er niets, dan E4. */
export const niveauVan = (afl) => afl?.niveau ?? 'E4';

// Woorden die de regels breken maar er toch bij horen.
const LEENWOORD = new Set(['race', 'races', 'cool', 'crossen', 'crossfiets']);         // "hoogfrequente leenwoorden zoals race"
/** Officieel van E5, maar zo gewoon dat ze op M5 een enkele keer mogen; op de leeskaarten van M5 staat er ook af en toe zo een. */
const GEWOON_E5 = new Set(['oké', 'team', 'teams', 'piano', 'radio', 'video', 'kampioen', 'station', 'stations', 'bibliotheek']);
const ACCENT_MAG = new Set(['één', 'eén', 'hé', 'hè']);
const KLINKERS_MAG = new Set(['zoals', 'zoiets', 'zoeen']);
const UITZONDERING = { race: 1, races: 1, museum: 3, computer: 3, baby: 2, cake: 1, jungle: 2, geëindigd: 3 };
/** ch als sj en g als zj binnen in een woord: dat ziet geen regel, dus een lijst. E4 kent hem niet; B5 en M5 noemen hem (let op), op E5 telt hij als een soort van E5. */
const CH_SJ = /machine|parachut|brochure|douche|recherche|niche|broche|chauff|champ|lunch|punch|coach/, G_ZJ = /^(giraf|manege|college$|genie$|genant|energie|regie$|regisseur|loge(e|er|ren|ert)?$|gelogeerd|ingenieur|gelei$|beige|asperge|passagier|budget)/;
const VOEGWOORD = new Set(['omdat', 'terwijl', 'zodat', 'totdat', 'voordat', 'nadat', 'zodra', 'als', 'toen', 'want']);
const VOEGWOORD5 = new Set([...VOEGWOORD, 'doordat', 'alsof', 'hoewel', 'zolang']);
const DEFTIG = new Set(['indien', 'tenzij', 'mits', 'echter', 'hoewel', 'reeds', 'thans', 'doch', 'derhalve', 'aldus']);

const KERN = /aai|ooi|oei|eeuw|ieuw|eau|aa|ee|oo|uu|oe|ie|eu|ui|ij|ei|ou|au|ai|oi|[aeiouyáéíóúàèêëïöü]/g;

// Haalt leestekens van de rand; de komma boven in 's en 't blijft staan.
export function kaal(woord) {
  const w = woord.toLowerCase().replace(/[’‘]/g, "'");
  return w.replace(/^[^\p{L}\d']+|[^\p{L}\d]+$/gu, '').replace(/^'(?![snt]$)/, '');
}

// Telt lettergrepen door klinkergroepen te tellen.
export function lettergrepen(woord) {
  const w = kaal(woord);
  if (UITZONDERING[w]) return UITZONDERING[w];
  // Een y voor een klinker klinkt als j; na be- en ge- begint een nieuwe lettergreep (ge-eist, be-antwoord).
  const u = w.replace(/y(?=[aeiou])/g, 'j').replace(/^(be|ge)(?=ee|ei|ij|oe|aa|oo|ie|i|ui|uu)/, '$1-');
  return Math.max(1, (u.match(KERN) || []).length);
}

// Regels voor een los woord: [soort, uitleg] per overtreding. soort = 'fout' of 'let op', en vanaf B5 ook 'M5' of 'E5': dat mag, maar toetsZin telt hoeveel er in een zin staan.
export function toetsWoord(woord, niveau = 'E4') {
  const g = grenzen(niveau), r = RANG[niveau], groep5 = r > 0;
  const w = kaal(woord), uit = [], n = lettergrepen(w), fout = (t) => uit.push(['fout', `"${w}": ${t}`]), letOp = (t) => uit.push(['let op', `"${w}": ${t}`]);
  /** Een moeilijkheid die er vanaf niveau `van` bij hoort. B5 mag wat M5 mag, alleen minder vaak. */
  const vanaf = (van, t) => { if (r >= RANG[van] || van === 'M5' && groep5) uit.push([van, `"${w}": ${t}`]); else if (van === 'E5' && niveau === 'M5' && GEWOON_E5.has(w)) uit.push(['M5', `"${w}": ${t}`], ['let op', `"${w}": hoort bij E5, maar is heel gewoon; hoogstens een enkele keer`]); else fout(`${t} (pas vanaf ${van})`); };
  if (/\d/.test(w)) { fout('schrijf het getal uit'); return uit; }
  if (!groep5 && LEENWOORD.has(w)) { letOp('leenwoord; hoogstens een enkele keer'); return uit; }
  if (/\p{Lu}{2}/u.test(woord) && !(groep5 && /^IJ(?!\p{Lu})/u.test(woord))) fout('geen hoofdletterwoorden of afkortingen');
  if (/^'|'/.test(w)) { if (!groep5) fout("woord met 's, 't of een komma boven (pas vanaf M5)"); else if (/^'s$|\p{L}'s$|^zo'n$/u.test(w)) vanaf('M5', "woord met 's"); else fout("'t, z'n of m'n: schrijf het hele woord"); }
  if (/x/.test(w)) vanaf('M5', 'letter x');
  if (/q/.test(w)) fout('letter q');
  if (/y/.test(w)) vanaf('M5', 'letter y');
  if (/c(?!h)/.test(w)) vanaf('M5', 'c die klinkt als k of s');
  if (/^ch/.test(w)) vanaf('E5', 'ch aan het begin');
  if (/isch/.test(w) && /isch(e|er|st|ste)?$/.test(w)) vanaf('E5', 'eindigt op -isch');
  if ((/age(s)?$/.test(w) && n >= 3) || /^horloge/.test(w)) vanaf('E5', 'ge die klinkt als zje');
  if (groep5) for (const [re, t] of [[CH_SJ, 'ch die klinkt als sj'], [G_ZJ, 'g die klinkt als zj']]) if (re.test(w) && !/^ch/.test(w)) { if (r >= RANG.E5) vanaf('E5', t); else letOp(`${t}: dat komt eigenlijk pas bij E5`); }
  if (/eau/.test(w)) vanaf('E5', 'eau');
  else if (/[áéíóúàèêç]/.test(w) && !ACCENT_MAG.has(w)) { if (groep5 && /[áíóúàç]/.test(w)) fout('accent dat niet bij é, è of ê hoort (pas vanaf M6)'); else vanaf('E5', 'accent'); }
  if (/[ëïöü]/.test(w)) fout('trema (pas vanaf M6)');
  if (/(eaal|iaal|ieel|ueel|uele|iële|iale)$/.test(w)) fout('uitgang als -ieel of -iaal (pas vanaf M6)');
  if (/i[aou]|e[ao]|[ou]a|uo|eum$/.test(w.replace(/^(be|ge)(?=[aeiou])/, '').replace(/(aa|oo|oe)i/g, '$1j')) && !/eau/.test(w) && !KLINKERS_MAG.has(w)) vanaf('E5', 'klinkers die botsen, zoals in piano');
  if (n >= 3 && /([aou]|ee|[^t]ie|[^e]i)$/.test(w)) vanaf('M5', 'lang woord dat eindigt op een open lettergreep');
  if (/^sh|sh$|^ph|phone/.test(w)) fout('Engelse of Griekse spelling');
  if (n > g.maxLettergrepen) fout(`${n} lettergrepen (hoogstens ${g.maxLettergrepen})`);
  else if (n >= g.veelLettergrepen) letOp(`${['', '', '', '', 'vier', 'vijf', 'zes'][n]} lettergrepen; hoogstens een enkele keer`);
  if (w.length > g.maxLetters) fout(`${w.length} letters (hoogstens ${g.maxLetters})`);
  if (!groep5 && /tie$/.test(w)) letOp('eindigt op -tie; hoogstens een enkele keer');
  if (niveau === 'B5' && (/x|y/.test(w) || /^[^c].*c(?!h)/.test(w))) letOp('hoort eigenlijk bij M5; begin groep 5 kent paraplu, foto\'s, cent en cola, dus dit een enkele keer');
  if (r < RANG.M5 && /[^aeiouyáéèëïöü'-]{4,}/.test(w.replace(/sch/g, 's').replace(/ch/g, 'g').replace(/ng/g, 'n'))) letOp('vier medeklinkers na elkaar');
  if (DEFTIG.has(w) || groep5 && w === 'aangezien') letOp('schrijftaal; kies een gewoon woord');
  return uit;
}

/** De echte zinnen in een ballon: "Leeg! De trein is weg." zijn er twee. Een beletselteken halverwege ("uilen sla… zzz.") knipt niet. */
export const echteZinnen = (t) => t.split(/(?<=[.!?…]["”’']?) (?=["“‘']?\p{Lu}|['’]s \p{Lu})/u);
const telWoorden = (t) => t.split(' ').filter((s) => /[\p{L}\d]/u.test(s)).length;
/** Zoveel bijzinnen heeft een zin. "Zo groot als een molen" is er geen. */
const bijzinnen5 = (z) => { const w = z.split(' ').map(kaal); return w.filter((x, i) => VOEGWOORD5.has(x) && !(x === 'als' && w.slice(0, i).some((y) => y === 'zo' || y === 'even' || y === 'net'))).length; };

// Beoordeelt een zin voor een rol: 'kind' (leest voor) of 'dier' (praat terug), op het niveau van zijn verhaal.
export function toetsZin(zin, rol = 'kind', niveau = 'E4') {
  const alg = grenzen(niveau), g = alg[rol], fouten = [], letOp = [], stukken = zin.split(' ');
  if (stukken.some((s) => !/[\p{L}\d]/u.test(s))) fouten.push('dubbele spatie of los leesteken: het meekleuren telt per spatie');
  const woorden = stukken.filter((s) => /[\p{L}\d]/u.test(s));
  if (woorden.length > g.maxWoorden) fouten.push(`${woorden.length} woorden (hoogstens ${g.maxWoorden})`);
  if (g.maxZin) for (const z of echteZinnen(zin)) if (telWoorden(z) > g.maxZin) fouten.push(`een zin van ${telWoorden(z)} woorden (in een ballon hoogstens ${g.maxZin} per zin)`);
  if (woorden.length < g.minWoorden) letOp.push(`${woorden.length} woorden: erg weinig om te horen`);
  if (zin.length > g.maxTekens) fouten.push(`${zin.length} tekens (hoogstens ${g.maxTekens}, anders meer dan ${g.maxRegels} regels)`);
  if (!/^["“‘']?\p{Lu}/u.test(zin) && !(niveau !== 'E4' && /^['’]s \p{Lu}/u.test(zin))) fouten.push('begint niet met een hoofdletter');
  if (!/[.!?…]["”’']?$/.test(zin)) fouten.push('eindigt niet op een punt, vraagteken of uitroepteken');
  if (/[.!?…]["”’']? \p{Lu}/u.test(zin)) (rol === 'kind' ? fouten : letOp).push('dit zijn twee zinnen; toets ze los');
  if (/[;()\[\]–—/&%*_]/.test(zin)) fouten.push('leesteken dat een kind niet kan voorlezen');
  if (/[!?]{2}/.test(zin)) fouten.push('meer dan een vraagteken of uitroepteken achter elkaar');
  const kommas = (zin.match(/,/g) || []).length;
  if (kommas > g.maxKommas) letOp.push(`${kommas} komma's`);
  const soorten = { M5: new Set(), E5: new Set() };
  for (const w of woorden) for (const [soort, t] of toetsWoord(w, niveau)) if (soorten[soort]) soorten[soort].add(kaal(w)); else (soort === 'fout' ? fouten : letOp).push(t);
  for (const w of soorten.E5) soorten.M5.delete(w);                    // "chocola" is een moeilijk woord, geen twee
  for (const [soort, [gewoon, hoogst]] of Object.entries(alg.soorten || {})) {
    const l = [...soorten[soort]]; if (l.length > gewoon) (l.length > hoogst ? fouten : letOp).push(`${l.length} woorden met een moeilijkheid van ${soort} in een zin (hoogstens ${hoogst}): ${l.join(', ')}`);
  }
  const lang = woorden.filter((w) => lettergrepen(w) >= 3).map(kaal);
  if (lang.length >= alg.teLang) fouten.push(`${lang.length} woorden van drie of meer lettergrepen: ${lang.join(', ')}`);
  else if (lang.length > alg.maxLang) letOp.push(`${lang.length} woorden van drie of meer lettergrepen: ${lang.join(', ')}`);
  if ((niveau === 'E4' ? woorden.filter((w) => VOEGWOORD.has(kaal(w))).length : Math.max(...echteZinnen(zin).map(bijzinnen5))) > alg.bijzinnen) letOp.push(alg.bijzinnen === 1 ? 'twee bijzinnen; knip de zin' : 'drie bijzinnen; knip de zin');
  if (/\b(wordt?|worden|werd|werden)\b.*\b(ge|be|ver|ont)\p{L}+(d|t|en)\b/iu.test(zin)) letOp.push('lijdende vorm; zeg wie het doet');
  return { goed: fouten.length === 0, fouten, letOp, woorden: woorden.length, tekens: zin.length };
}

// Beoordeelt twee of drie zinnen waaruit het kind kiest: het oor moet ze uit elkaar kunnen houden.
export function toetsRonde(zinnen) {
  const fouten = [], w = zinnen.map((z) => z.split(' ').map(kaal));
  if (zinnen.length < 2 || zinnen.length > 3) fouten.push('een ronde heeft twee of drie zinnen');
  for (let i = 0; i < w.length; i++) for (let j = i + 1; j < w.length; j++) {
    if (w[i][0] === w[j][0]) fouten.push(`zin ${i + 1} en ${j + 1} beginnen allebei met "${w[i][0]}"`);
    const samen = w[i].filter((x) => w[j].includes(x)).length;
    if (samen > Math.min(w[i].length, w[j].length) / 2) fouten.push(`zin ${i + 1} en ${j + 1} lijken te veel op elkaar (${samen} dezelfde woorden)`);
  }
  return { goed: fouten.length === 0, fouten };
}

// Gemiddelden over een heel stuk tekst (minstens zo'n honderd woorden, anders zegt het niets).
// Letters per woord is het deel van de CILT dat zonder woordenlijst te meten is; op de kaarten van Cito scheidt het E4 van M5.
// In groep 5 is er ook een ondergrens: een verhaal dat te makkelijk is groeit niet mee. Dat is altijd een opmerking, nooit een fout. `rol` = wiens zinnen het zijn, voor de lengte van een zin.
export function toetsTekst(zinnen, niveau = 'E4', rol = 'kind') {
  const w = zinnen.flatMap((z) => z.split(/\s+/)).map(kaal).filter(Boolean), n = w.length, gem = (f) => w.reduce((s, x) => s + f(x), 0) / n;
  const letters = gem((x) => x.replace(/[^\p{L}\d]/gu, '').length), lgr = gem(lettergrepen), lang = 100 * gem((x) => (lettergrepen(x) >= 3 ? 1 : 0));
  const nieuw = 100 * gem((x) => (toetsWoord(x, 'E5').some(([s]) => s === 'M5' || s === 'E5') ? 1 : 0));
  const uit = { woorden: n, woordenPerZin: n / zinnen.length, letters, lettergrepen: lgr, langProcent: lang, nieuwProcent: nieuw, opmerkingen: [] };
  const basis = grenzen(niveau).tekst, d = rol === 'dier' && basis.dier, t = d ? { ...basis, ...Object.fromEntries(['letters', 'lettergrepen', 'lang', 'nieuw'].map((k) => [k, [d[k], basis[k][1]]])) } : basis;
  uit.woordenPerEchteZin = n / zinnen.flatMap(echteZinnen).length;
  const kijk = (waarde, tekst, van, tot, los = '') => {
    if (tot !== null && waarde > tot) uit.opmerkingen.push(van === null ? `${tekst} (${niveau}: tot ${tot})` : `te moeilijk: ${tekst} (${niveau}: ${van} tot ${tot}${los})`);
    else if (van !== null && waarde < van) uit.opmerkingen.push(`te makkelijk: ${tekst} (${niveau}: ${van} tot ${tot}${los})`);
  };
  kijk(letters, `gemiddeld ${letters.toFixed(2)} letters per woord`, ...t.letters);
  kijk(lgr, `gemiddeld ${lgr.toFixed(2)} lettergrepen per woord`, ...t.lettergrepen);
  kijk(lang, `${lang.toFixed(1)} % woorden van drie of meer lettergrepen`, ...t.lang);
  if (t.nieuw) kijk(nieuw, `${nieuw.toFixed(1)} % woorden met een moeilijkheid van M5 of E5`, ...t.nieuw);
  if (t.woordenPerZin) kijk(uit.woordenPerZin, `gemiddeld ${uit.woordenPerZin.toFixed(1)} woorden per ${rol === 'dier' ? 'ballon' : 'zin'}`, ...t.woordenPerZin[rol]);
  if (d && uit.woordenPerEchteZin < d.echteZin) uit.opmerkingen.push(`te makkelijk: losse brokken, gemiddeld ${uit.woordenPerEchteZin.toFixed(1)} woorden per zin in een ballon (${niveau}: vanaf ${d.echteZin}); maak van twee stukjes een zin`);
  return uit;
}

// ---- vanaf hier alleen voor de opdrachtregel ----

const LETTERGREEPTOETS = 'hond 1, kangoeroe 3, konijn 2, waggelt 2, struik 1, sneeuwen 2, nieuwe 2, draaien 2, ooievaar 3, eieren 3, vakantie 3, geëindigd 3, beantwoord 3, geopend 3, theater 3, museum 3, radio 3, januari 4, bijen 2, vijand 2, blauwe 2, zoals 2, zoiets 2, iemand 2, achteruit 3, bovenbenen 4, stevige 3, race 1, moeilijk 2, uien 2, piano 3, geweest 2, yoghurt 2, hoi 1, koeien 2, overal 3, geeist 2, geur 1, gele 2, beest 1, beer 1, gans 1, onbelangrijk 4';

// [zin, rol, goed, stuk van de uitleg]
const ZINTOETS = [
  ['De vos rent snel naar het bos.', 'kind', true],
  ['Heb jij mijn schoen gezien?', 'kind', true],
  ['We gaan op vakantie naar het strand.', 'kind', true, '-tie'],
  ['Het is geen race, hoor!', 'kind', true, 'leenwoord'],
  ['Eén ding weet ik zeker.', 'kind', true],
  ['De grote grijze gans loopt elke dag heel langzaam om het meer.', 'kind', false, '12 woorden'],
  ['De grote grijze gans loopt elke dag heel langzaam om het meer.', 'dier', true],
  ['de vos rent weg.', 'kind', false, 'hoofdletter'],
  ['De vos rent weg', 'kind', false, 'eindigt niet'],
  ['De vos rent – heel snel.', 'kind', false, 'los leesteken'],
  ['De vos  rent heel snel.', 'kind', false, 'dubbele spatie'],
  ['Wacht even. Ik kom eraan.', 'kind', false, 'twee zinnen'],
  ['Er zijn 3 eieren weg.', 'kind', false, 'getal'],
  ['Het circus is in de stad.', 'kind', false, 'c die klinkt'],
  ['Ik zag een heks in het bos.', 'kind', true],
  ['Dat is een extra koek.', 'kind', false, 'letter x'],
  ['De baby slaapt nog steeds.', 'kind', false, 'letter y'],
  ["Ik zag de foto's van de poes.", 'kind', false, 'komma boven'],
  ["'s Avonds is het stil hier.", 'kind', false, 'komma boven'],
  ['Mijn horloge ligt in de sloot.', 'kind', false, 'zje'],
  ['De auto staat in de garage.', 'kind', false, 'zje'],
  ['Dat is een lage tak.', 'kind', true],
  ['Een cadeau voor de gans!', 'kind', false, 'eau'],
  ['De zeeën zijn diep en blauw.', 'kind', false, 'trema'],
  ['Dat klinkt heel logisch, konijn.', 'kind', false, '-isch'],
  ['Er staat een piano in de tuin.', 'kind', false, 'botsen'],
  ['Mijn paraplu is nat van de regen.', 'kind', false, 'open lettergreep'],
  ['Ik koop chips voor de hond.', 'kind', false, 'ch aan het begin'],
  ['Wil jij de slinger ophangen?', 'kind', true],
  ['Hoor ik daar een draaiorgel?', 'kind', true],
  ['Een onvoorstelbare taart!', 'kind', false, 'lettergrepen'],
  ['Mijn schildpaddenhuisje is weg.', 'kind', false, 'letters'],
  ['De herfst komt er weer aan.', 'kind', true, 'medeklinkers'],
  ['De koek werd door de vos gepakt.', 'kind', true, 'lijdende'],
  ['Ga jij WEG uit mijn tuin?', 'kind', false, 'hoofdletterwoorden'],
  ['Wat is dat nou??', 'kind', false, 'vraagteken'],
  ['Nee hoor!', 'kind', true, 'erg weinig'],
  ['Gisteren kwamen allerlei beestjes samen.', 'kind', true, 'drie of meer'],
  ['Gisteren wandelden allerlei kinderen vrolijke rondjes.', 'kind', false, 'drie of meer'],
];

// [zin, rol, vanaf welk niveau hij goed is ('' = nergens), stuk van de uitleg op het niveau eronder]
const NIVEAUTOETS = [
  ['De vos rent snel naar het bos.', 'kind', 'E4'],
  ['Hoor je de politie ook aankomen?', 'kind', 'E4'],
  ['De baby van de bakker slaapt nog steeds.', 'kind', 'B5', 'letter y'],
  ['Wie heeft de taxi naar het circus gebeld?', 'kind', 'M5', '2 woorden met een moeilijkheid van M5'],
  ["'s Avonds kijken we samen naar de foto's.", 'kind', 'M5', '2 woorden met een moeilijkheid van M5'],
  ["Er hangen drie foto's boven zijn bed.", 'kind', 'B5', 'komma boven'],
  ['Mijn paraplu waait elke keer weer dicht.', 'kind', 'B5', 'open lettergreep'],
  ['Straks speelt er iemand op de piano.', 'kind', 'M5', 'botsen'],
  ['In het theater was het vanavond doodstil.', 'kind', 'E5', 'botsen'],
  ['Zij gaf hem een cadeau met een strik erom.', 'kind', 'E5', 'eau'],
  ['Dat klinkt eigenlijk best logisch, konijn.', 'kind', 'E5', '-isch'],
  ['De fiets staat al jaren in de garage.', 'kind', 'E5', 'zje'],
  ['De chef van het café zoekt een kok.', 'kind', 'E5', 'ch aan het begin'],
  ['Alle cadeaus uit de garage waren logisch verpakt.', 'kind', '', '3 woorden met een moeilijkheid van E5'],
  ['De zeeën zijn vandaag diep en donkerblauw.', 'kind', '', 'trema'],
  ['Hij dronk speciale thee uit het museum.', 'kind', '', '-ieel'],
  ["Wat zit er in 't gat achter de molen?", 'kind', '', 'schrijf het hele woord'],
  ['Zullen wij samen het spoor volgen tot aan de oude molen?', 'kind', 'B5', '11 woorden'],
  ['Weet jij waarom de bakker vandaag zo vroeg naar huis is gegaan?', 'kind', 'M5', '12 woorden'],
  ['Weet jij misschien waarom de bakker vandaag zo vroeg naar huis is gegaan?', 'kind', 'E5', '13 woorden'],
  ['Weet jij nog wie er bij de brug stond toen het zo hard waaide?', 'kind', 'E5', '14 woorden'],
  ['De voorzitter vertelde een ongelooflijk verhaal over de postzak.', 'dier', 'M5', 'drie of meer lettergrepen'],
  ['De postbode heeft de hele ochtend tevergeefs aan de deur van het kasteel geklopt en gebeld.', 'dier', 'E5', '16 woorden'],
  ['Wacht even! De postbode heeft de hele ochtend tevergeefs aan de deur van het kasteel geklopt.', 'dier', 'M5', '16 woorden'],
  ['De postbode heeft de hele ochtend geduldig aan de deur geklopt en ook nog gebeld.', 'dier', 'E5', 'een zin van 15 woorden'],
  ['De postbode heeft de hele ochtend geduldig aan de deur geklopt en gebeld.', 'dier', 'B5', '13 woorden'],
  ['Applaudisseren mag pas als het gordijn helemaal dicht is.', 'kind', 'M5', 'vijf lettergrepen'],
];

function draaiTests() {
  let mis = 0, n = 0;
  const klopt = (goed, naam) => { n++; if (!goed) { mis++; console.log('MIS  ' + naam); } };
  for (const p of LETTERGREEPTOETS.split(', ')) { const [w, a] = p.split(' '); klopt(lettergrepen(w) === +a, `${w}: ${lettergrepen(w)}, verwacht ${a}`); }
  for (const [zin, rol, goed, uitleg] of ZINTOETS) {
    const r = toetsZin(zin, rol), alles = [...r.fouten, ...r.letOp].join(' | ');
    klopt(r.goed === goed && (!uitleg || alles.includes(uitleg)) && (uitleg || !goed || !alles), `${zin} [${rol}] -> ${r.goed ? 'goed' : 'fout'}: ${alles || '-'}`);
    if (goed) for (const v of NIVEAUS) klopt(toetsZin(zin, rol, v).goed, `${zin} [${rol}] is goed op E4, dus ook op ${v}`);
  }
  for (const [zin, rol, vanaf, uitleg] of NIVEAUTOETS) {
    const r = NIVEAUS.map((v) => toetsZin(zin, rol, v)), i = vanaf ? NIVEAUS.indexOf(vanaf) : NIVEAUS.length;
    NIVEAUS.forEach((v, k) => klopt(r[k].goed === k >= i, `${zin} [${rol}, ${v}] -> ${r[k].goed ? 'goed' : 'fout'}: ${r[k].fouten.join(' | ') || '-'}`));
    const al = r.slice(0, i).flatMap((x) => [...x.fouten, ...x.letOp]).join(' | '); if (uitleg) klopt(al.includes(uitleg) || r[i]?.letOp.join().includes(uitleg), `${zin} -> ${al || '-'}, verwacht: ${uitleg}`);
  }
  for (const [k, l] of [['maxWoorden', 'kind'], ['maxTekens', 'kind'], ['maxWoorden', 'dier'], ['maxTekens', 'dier']]) klopt(NIVEAUS.every((v, i) => !i || GRENZEN[v][l][k] > GRENZEN[NIVEAUS[i - 1]][l][k]), `${l} ${k} loopt op met het niveau`);
  const kort = Array(30).fill('De kat zit op de mat en ik zie hem.'), lang = Array(30).fill('Verschillende bezoekers bewonderden gezamenlijk het prachtige middeleeuwse kasteel.');
  klopt(!toetsTekst(kort).opmerkingen.length && toetsTekst(kort, 'M5').opmerkingen.every((o) => o.startsWith('te makkelijk')) && toetsTekst(kort, 'M5').opmerkingen.length >= 4, 'een te makkelijke tekst: op E4 niets, op M5 een let op');
  klopt(['E4', 'M5', 'E5'].every((v) => toetsTekst(lang, v).opmerkingen.length >= 3 && !toetsTekst(lang, v).opmerkingen.some((o) => /te makkelijk.*letters/.test(o))), 'een te moeilijke tekst: overal een let op');
  // wat de dieren zeggen: losse brokken vallen op, ook in een ballon die lang genoeg is; een vergelijking is geen bijzin, en twee zinnen met elk een bijzin mag
  const brok = toetsTekst(Array(20).fill('Mijn kijker zit vast. Hij kijkt omlaag. Er mist iets.'), 'B5', 'dier').opmerkingen, heel = toetsTekst(Array(20).fill('Mijn kijker zit vast en kijkt alleen omlaag. Er mist iets.'), 'B5', 'dier').opmerkingen;
  klopt(brok.some((o) => /losse brokken/.test(o)) && !heel.some((o) => /losse brokken/.test(o)), 'losse brokken geven een let op');
  klopt(!toetsZin('Zo groot als een molen, want hij groeit nog. Hij stopt als het donker is.', 'dier', 'M5').letOp.some((o) => /bijzin/.test(o)) && toetsZin('Hij stopt als het donker is, omdat hij dan slaapt.', 'dier', 'M5').letOp.some((o) => /bijzin/.test(o)), 'bijzinnen tellen per zin');
  klopt(['De baby slaapt nog steeds.', 'Dat is een heel vreemd recept.'].every((z) => toetsZin(z, 'kind', 'B5').letOp.some((o) => /bij M5/.test(o)) && !toetsZin(z, 'kind', 'M5').letOp.length) && !toetsZin('De cactus staat in een cirkel.'.replace('cirkel', 'kring'), 'kind', 'B5').letOp.length, 'x, y en c in het midden: op B5 een let op');
  for (const v of NIVEAUS.slice(1)) for (const k of ['letters', 'lettergrepen', 'lang', 'nieuw']) { const b = GRENZEN[v].tekst; klopt(b.dier[k] <= b[k][0] && b[k][0] < b[k][1], `${v} ${k}: de dieren beginnen niet hoger dan het kind`); }
  let weg = false; try { toetsZin('Hoi.', 'kind', 'M9'); } catch { weg = true; } klopt(weg, 'een niveau dat niet bestaat is een fout');
  klopt(toetsRonde(['Waar stond de taart?', 'Ik zag een hond.', 'Kom, we gaan zoeken.']).goed, 'goede ronde');
  klopt(!toetsRonde(['Ik ga naar het bos.', 'Ik zag een hond.']).goed, 'ronde met hetzelfde begin');
  klopt(!toetsRonde(['Ga je naar het bos?', 'We gaan naar het bos.', 'Hoe heet jij?']).goed, 'ronde met te veel dezelfde woorden');
  console.log(`${n - mis} van ${n} goed`);
  return mis;
}

async function opdracht(args) {
  const { readFileSync } = await import('node:fs');
  const neem = (naam) => { const i = args.indexOf(naam); return i < 0 ? null : args.splice(i, 2)[1]; };
  const bestand = neem('--bestand'), niveau = neem('--niveau') ?? 'E4';
  const rol = args.includes('--dier') ? 'dier' : 'kind';
  if (args.includes('--test')) return draaiTests() ? 1 : 0;
  if (!NIVEAUS.includes(niveau)) { console.log(`--niveau ${niveau} bestaat niet; wel: ${NIVEAUS.join(', ')}`); return 2; }
  const zinnen = bestand ? readFileSync(bestand, 'utf8').split('\n').map((r) => r.replace(/\r$/, '')).filter((r) => r.trim() && !r.startsWith('#')) : args.filter((a) => !a.startsWith('--'));
  if (!zinnen.length) { console.log('Geef een zin, --bestand <pad> of --test.'); return 2; }
  let mis = 0;
  for (const z of zinnen) {
    const r = toetsZin(z, rol, niveau);
    if (!r.goed) mis++;
    console.log(`${r.goed ? 'goed' : 'FOUT'}  ${z}`);
    for (const f of r.fouten) console.log('        fout:   ' + f);
    for (const l of r.letOp) console.log('        let op: ' + l);
  }
  const t = toetsTekst(zinnen, niveau, rol);
  console.log(`\n${niveau}: ${zinnen.length - mis} van ${zinnen.length} zinnen goed; ${t.woorden} woorden, ${t.woordenPerZin.toFixed(1)} per ${rol === 'dier' ? `ballon en ${t.woordenPerEchteZin.toFixed(1)} per zin` : 'zin'}, ${t.nieuwProcent.toFixed(1)} % van een nieuwe soort, ${t.letters.toFixed(2)} letters en ${t.lettergrepen.toFixed(2)} lettergrepen per woord, ${t.langProcent.toFixed(1)} % lang`);
  if (t.woorden >= 100) for (const o of t.opmerkingen) console.log('let op (hele tekst): ' + o);
  return mis ? 1 : 0;
}

if (typeof process !== 'undefined' && process.argv?.[1] && import.meta.url === new URL(`file://${process.argv[1]}`).href) process.exitCode = await opdracht(process.argv.slice(2));
