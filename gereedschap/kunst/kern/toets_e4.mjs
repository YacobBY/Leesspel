// SPDX-License-Identifier: GPL-3.0-or-later
// Herkomst: tmp/plan/toets_e4.js (verkenning lezen van dit project); kopie zodat keur.sh op zichzelf staat.
// Toetst of een zin past bij AVI E4 en zegt waarom niet. ES-module zonder afhankelijkheden; werkt in Node en in de browser.
//   node toets_e4.js "De vos rent weg."            een zin (rol kind)
//   node toets_e4.js --dier "..."                  een zin die het dier zegt
//   node toets_e4.js --bestand zinnen.txt          een zin per regel; regels met # tellen niet mee
//   node toets_e4.js --test                        de eigen tests
// `fout` = mag niet mee. `let op` = mag, maar kijk er nog eens naar.
// Bron van de woordregels: Cito, Wetenschappelijke verantwoording LVS-toetsen AVI (2018), tabel 3.1.
// De grenzen voor zinslengte en tekens zijn eigen keuzes; zie verkenning-lezen.md.

export const GRENS = {
  kind: { minWoorden: 3, maxWoorden: 10, maxTekens: 50, maxRegels: 2, maxKommas: 1 },
  dier: { minWoorden: 1, maxWoorden: 12, maxTekens: 75, maxRegels: 3, maxKommas: 2 },
  maxLettergrepen: 4,   // vier mag, maar "enkele": dat geeft een let op
  maxLang: 1,           // hoogstens zoveel woorden van drie of meer lettergrepen in een zin
  maxLetters: 12,
  // Over een heel verhaal, gemeten aan de drie leeskaarten E4 van Cito.
  tekst: { letters: 4.1, lettergrepen: 1.32, lang: 5.5 },
};

// Woorden die de regels breken maar er toch bij horen.
const LEENWOORD = new Set(['race', 'races', 'cool', 'crossen', 'crossfiets']);         // "hoogfrequente leenwoorden zoals race"
const ACCENT_MAG = new Set(['één', 'eén', 'hé', 'hè']);
const KLINKERS_MAG = new Set(['zoals', 'zoiets', 'zoeen']);
const UITZONDERING = { race: 1, races: 1, museum: 3, computer: 3, baby: 2, cake: 1, jungle: 2, geëindigd: 3 };
const VOEGWOORD = new Set(['omdat', 'terwijl', 'zodat', 'totdat', 'voordat', 'nadat', 'zodra', 'als', 'toen', 'want']);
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

// Regels voor een los woord: [soort, uitleg] per overtreding.
export function toetsWoord(woord) {
  const w = kaal(woord), uit = [], n = lettergrepen(w), fout = (t) => uit.push(['fout', `"${w}": ${t}`]), letOp = (t) => uit.push(['let op', `"${w}": ${t}`]);
  if (/\d/.test(w)) { fout('schrijf het getal uit'); return uit; }
  if (LEENWOORD.has(w)) { letOp('leenwoord; hoogstens een enkele keer'); return uit; }
  if (/\p{Lu}{2}/u.test(woord)) fout('geen hoofdletterwoorden of afkortingen');
  if (/^'|'/.test(w)) fout("woord met 's, 't of een komma boven (pas vanaf M5)");
  if (/x/.test(w)) fout('letter x (pas vanaf M5)');
  if (/q/.test(w)) fout('letter q');
  if (/y/.test(w)) fout('letter y (pas vanaf M5)');
  if (/c(?!h)/.test(w)) fout('c die klinkt als k of s (pas vanaf M5)');
  if (/^ch/.test(w)) fout('ch aan het begin (pas vanaf E5)');
  if (/isch/.test(w) && /isch(e|er|st|ste)?$/.test(w)) fout('eindigt op -isch (pas vanaf E5)');
  if ((/age(s)?$/.test(w) && n >= 3) || /^horloge/.test(w)) fout('ge die klinkt als zje (pas vanaf E5)');
  if (/eau/.test(w)) fout('eau (pas vanaf E5)');
  else if (/[áéíóúàèêç]/.test(w) && !ACCENT_MAG.has(w)) fout('accent (pas vanaf E5)');
  if (/[ëïöü]/.test(w)) fout('trema (pas vanaf M6)');
  if (/(eaal|iaal|ieel|ueel|uele|iële|iale)$/.test(w)) fout('uitgang als -ieel of -iaal (pas vanaf M6)');
  if (/i[aou]|e[ao]|[ou]a|uo|eum$/.test(w.replace(/^(be|ge)(?=[aeiou])/, '').replace(/(aa|oo|oe)i/g, '$1j')) && !/eau/.test(w) && !KLINKERS_MAG.has(w)) fout('klinkers die botsen, zoals in piano (pas vanaf E5)');
  if (n >= 3 && /([aou]|ee|[^t]ie|[^e]i)$/.test(w)) fout('lang woord dat eindigt op een open lettergreep (pas vanaf M5)');
  if (/^sh|sh$|^ph|phone/.test(w)) fout('Engelse of Griekse spelling');
  if (n > GRENS.maxLettergrepen) fout(`${n} lettergrepen (hoogstens ${GRENS.maxLettergrepen})`);
  else if (n === GRENS.maxLettergrepen) letOp('vier lettergrepen; hoogstens een enkele keer');
  if (w.length > GRENS.maxLetters) fout(`${w.length} letters (hoogstens ${GRENS.maxLetters})`);
  if (/tie$/.test(w)) letOp('eindigt op -tie; hoogstens een enkele keer');
  if (/[^aeiouyáéèëïöü'-]{4,}/.test(w.replace(/sch/g, 's').replace(/ch/g, 'g').replace(/ng/g, 'n'))) letOp('vier medeklinkers na elkaar');
  if (DEFTIG.has(w)) letOp('schrijftaal; kies een gewoon woord');
  return uit;
}

// Beoordeelt een zin voor een rol: 'kind' (leest voor) of 'dier' (praat terug).
export function toetsZin(zin, rol = 'kind') {
  const g = GRENS[rol], fouten = [], letOp = [], stukken = zin.split(' ');
  if (stukken.some((s) => !/[\p{L}\d]/u.test(s))) fouten.push('dubbele spatie of los leesteken: het meekleuren telt per spatie');
  const woorden = stukken.filter((s) => /[\p{L}\d]/u.test(s));
  if (woorden.length > g.maxWoorden) fouten.push(`${woorden.length} woorden (hoogstens ${g.maxWoorden})`);
  if (woorden.length < g.minWoorden) letOp.push(`${woorden.length} woorden: erg weinig om te horen`);
  if (zin.length > g.maxTekens) fouten.push(`${zin.length} tekens (hoogstens ${g.maxTekens}, anders meer dan ${g.maxRegels} regels)`);
  if (!/^["“‘']?\p{Lu}/u.test(zin)) fouten.push('begint niet met een hoofdletter');
  if (!/[.!?…]["”’']?$/.test(zin)) fouten.push('eindigt niet op een punt, vraagteken of uitroepteken');
  if (/[.!?…]["”’']? \p{Lu}/u.test(zin)) (rol === 'kind' ? fouten : letOp).push('dit zijn twee zinnen; toets ze los');
  if (/[;()\[\]–—/&%*_]/.test(zin)) fouten.push('leesteken dat een kind niet kan voorlezen');
  if (/[!?]{2}/.test(zin)) fouten.push('meer dan een vraagteken of uitroepteken achter elkaar');
  const kommas = (zin.match(/,/g) || []).length;
  if (kommas > g.maxKommas) letOp.push(`${kommas} komma's`);
  for (const w of woorden) for (const [soort, t] of toetsWoord(w)) (soort === 'fout' ? fouten : letOp).push(t);
  const lang = woorden.filter((w) => lettergrepen(w) >= 3).map(kaal);
  if (lang.length > GRENS.maxLang + 1) fouten.push(`${lang.length} woorden van drie of meer lettergrepen: ${lang.join(', ')}`);
  else if (lang.length > GRENS.maxLang) letOp.push(`${lang.length} woorden van drie of meer lettergrepen: ${lang.join(', ')}`);
  if (woorden.filter((w) => VOEGWOORD.has(kaal(w))).length > 1) letOp.push('twee bijzinnen; knip de zin');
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
export function toetsTekst(zinnen) {
  const w = zinnen.flatMap((z) => z.split(/\s+/)).map(kaal).filter(Boolean), n = w.length, gem = (f) => w.reduce((s, x) => s + f(x), 0) / n;
  const letters = gem((x) => x.replace(/[^\p{L}\d]/gu, '').length), lgr = gem(lettergrepen), lang = 100 * gem((x) => (lettergrepen(x) >= 3 ? 1 : 0));
  const uit = { woorden: n, woordenPerZin: n / zinnen.length, letters, lettergrepen: lgr, langProcent: lang, opmerkingen: [] };
  const t = GRENS.tekst;
  if (letters > t.letters) uit.opmerkingen.push(`gemiddeld ${letters.toFixed(2)} letters per woord (E4: tot ${t.letters})`);
  if (lgr > t.lettergrepen) uit.opmerkingen.push(`gemiddeld ${lgr.toFixed(2)} lettergrepen per woord (E4: tot ${t.lettergrepen})`);
  if (lang > t.lang) uit.opmerkingen.push(`${lang.toFixed(1)} % woorden van drie of meer lettergrepen (E4: tot ${t.lang})`);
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

function draaiTests() {
  let mis = 0, n = 0;
  const klopt = (goed, naam) => { n++; if (!goed) { mis++; console.log('MIS  ' + naam); } };
  for (const p of LETTERGREEPTOETS.split(', ')) { const [w, a] = p.split(' '); klopt(lettergrepen(w) === +a, `${w}: ${lettergrepen(w)}, verwacht ${a}`); }
  for (const [zin, rol, goed, uitleg] of ZINTOETS) {
    const r = toetsZin(zin, rol), alles = [...r.fouten, ...r.letOp].join(' | ');
    klopt(r.goed === goed && (!uitleg || alles.includes(uitleg)) && (uitleg || !goed || !alles), `${zin} [${rol}] -> ${r.goed ? 'goed' : 'fout'}: ${alles || '-'}`);
  }
  klopt(toetsRonde(['Waar stond de taart?', 'Ik zag een hond.', 'Kom, we gaan zoeken.']).goed, 'goede ronde');
  klopt(!toetsRonde(['Ik ga naar het bos.', 'Ik zag een hond.']).goed, 'ronde met hetzelfde begin');
  klopt(!toetsRonde(['Ga je naar het bos?', 'We gaan naar het bos.', 'Hoe heet jij?']).goed, 'ronde met te veel dezelfde woorden');
  console.log(`${n - mis} van ${n} goed`);
  return mis;
}

async function opdracht(args) {
  const { readFileSync } = await import('node:fs');
  const neem = (naam) => { const i = args.indexOf(naam); return i < 0 ? null : args.splice(i, 2)[1]; };
  const bestand = neem('--bestand');
  const rol = args.includes('--dier') ? 'dier' : 'kind';
  if (args.includes('--test')) return draaiTests() ? 1 : 0;
  const zinnen = bestand ? readFileSync(bestand, 'utf8').split('\n').map((r) => r.replace(/\r$/, '')).filter((r) => r.trim() && !r.startsWith('#')) : args.filter((a) => !a.startsWith('--'));
  if (!zinnen.length) { console.log('Geef een zin, --bestand <pad> of --test.'); return 2; }
  let mis = 0;
  for (const z of zinnen) {
    const r = toetsZin(z, rol);
    if (!r.goed) mis++;
    console.log(`${r.goed ? 'goed' : 'FOUT'}  ${z}`);
    for (const f of r.fouten) console.log('        fout:   ' + f);
    for (const l of r.letOp) console.log('        let op: ' + l);
  }
  const t = toetsTekst(zinnen);
  console.log(`\n${zinnen.length - mis} van ${zinnen.length} zinnen goed; ${t.woorden} woorden, ${t.woordenPerZin.toFixed(1)} per zin, ${t.letters.toFixed(2)} letters en ${t.lettergrepen.toFixed(2)} lettergrepen per woord, ${t.langProcent.toFixed(1)} % lang`);
  if (t.woorden >= 100) for (const o of t.opmerkingen) console.log('let op (hele tekst): ' + o);
  return mis ? 1 : 0;
}

if (typeof process !== 'undefined' && process.argv?.[1] && import.meta.url === new URL(`file://${process.argv[1]}`).href) process.exitCode = await opdracht(process.argv.slice(2));
