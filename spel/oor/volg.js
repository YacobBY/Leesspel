// SPDX-License-Identifier: GPL-3.0-or-later
// Vergelijkt wat de herkenner hoorde met de zinnen op het scherm. Het spel kent de tekst al: het hoeft alleen te volgen hoe ver
// het kind is. Zonder browser te gebruiken, dus ook in node te toetsen.

/** "Mag ik wat water, alsjeblieft?" -> ["mag","ik","wat","water","alsjeblieft"] (losse woorden, zonder leestekens). */
export function woorden(tekst) {
  return tekst.toLowerCase().normalize('NFC').replace(/[’‘`´]/g, "'")
    .replace(/[^a-zà-ÿ0-9' ]+/g, ' ').split(' ').map((w) => w.replace(/^'+|'+$/g, '')).filter(Boolean);
}

/** De woorden zoals het spel ze telt: precies zin.split(' '), elk kaal ("zee-egel," -> "zeeegel"; een los streepje -> ""). */
export const plekken = (zin) => zin.split(' ').map((w) => woorden(w).join(''));

/** Hoeveel letters schelen a en b? */
function afstand(a, b) {
  let rij = Array.from({ length: b.length + 1 }, (_, j) => j);
  for (let i = 1; i <= a.length; i++) {
    const nu = [i];
    for (let j = 1; j <= b.length; j++) nu[j] = Math.min(rij[j] + 1, nu[j - 1] + 1, rij[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
    rij = nu;
  }
  return rij[b.length];
}

/** Lidwoorden en wat erop lijkt: een kind leest makkelijk het ene voor het andere. Dezelfde rij staat in tinyasr/verwacht.patch. */
export const LID = new Set(['de', 'het', 'een', 'die', 'dat', 'dit', 'deze']);
/** Wat de herkenner anders schrijft, maar wat hetzelfde woord is: een langzaam gelezen "een" wordt "één", een vlugge "het" wordt "'t". */
const ZELFDE = { één: 'een', eén: 'een', n: 'een', t: 'het', k: 'ik', m: 'hem', "z'n": 'zijn', zn: 'zijn', "m'n": 'mijn', mn: 'mijn' };
const zelfde = (w) => ZELFDE[w] ?? w;

const onthouden = new Map();                     // tien keer per seconde dezelfde woorden: niet elke keer opnieuw rekenen
/** Twee woorden tellen als hetzelfde bij een kleine afwijking: een letter vanaf vier letters, twee vanaf zeven. */
export function lijkt(a, b) {
  a = zelfde(a); b = zelfde(b);
  if (a === b) return true;
  const lang = Math.max(a.length, b.length), mag = lang >= 7 ? 2 : lang >= 4 && !LID.has(a) && !LID.has(b) ? 1 : 0;      // "een" is geen "eens"
  if (Math.abs(a.length - b.length) > mag || !mag) return false;
  const sleutel = a + ' ' + b;
  let ja = onthouden.get(sleutel);
  if (ja === undefined) {
    if (onthouden.size > 5000) onthouden.clear();
    onthouden.set(sleutel, ja = afstand(a, b) <= mag);
  }
  return ja;
}

/** Is `heel` de twee woorden aan elkaar ("buiten" + "spelen")? Het moet echt allebei zijn: "strand" lijkt ook op "strand" + "de", en zo kreeg een kind
 *  dat korte woord erachter vroeger cadeau. */
const aaneen = (een, twee, heel) => lijkt(een + twee, heel) && afstand(een + twee, heel) < Math.min(afstand(een, heel), afstand(twee, heel));

/** Zoveel ongelezen woorden mag een kind overslaan zonder dat we eraan twijfelen. */
const VER = 3;
/** Wie de rest van een zin en de punt overslaat begint met de volgende: dat telt als zoveel woorden extra. */
const PUNT = 3;
/** Een woord van zoveel letters is ook alleen genoeg bewijs dat het kind verderop leest. */
const LANG = 5;
/** Zoveel woorden voor het laatste woord van de tekst mag het kind altijd overslaan, ook over een punt heen: "Daag. Doei." is met "doei" uit. */
const EIND = 2;
/** Klonk een woord al bij een van de laatste zoveel gelezen woorden, dan zegt het kind dat nog eens. Is het het laatste woord van de zin, dan alleen
 *  als het er net voor stond: "Kaas, het is vast weer kaas!" is uit. */
const HERHAAL = 4, HERHAAL_EIND = 2;
/** Zoveel woorden achter elkaar na een sprong: dan is het kind daar echt. */
const REEKS = 4;

/**
 * Welke woorden van de zin zijn gehoord, in volgorde? De langste gemeenschappelijke rij, en bij gelijke stand de eerste plek. Een kind leest op
 * volgorde; een los woordje dat verderop nog eens staat ("het", "de") zegt niet dat het daar al is. Een woord verder dan VER ongelezen woorden, of
 * een woord dat het kind net al las, telt pas met steun: het woord erna klonk ook. Een lang woord heeft voor een sprong geen steun nodig.
 * Aan elkaar of los geschreven mag ook: "buiten spelen" telt voor "buitenspelen", en andersom.
 * @param {number} vanaf zoveel woorden van de zin waren er al gelezen voor dit geluid begon
 * @returns {{raak: boolean[], anders: boolean[], sprong: boolean[], bij: number[], aantal: number, totaal: number}} loopt gelijk met zin.split(' ').
 *   `anders` = daar klonk een ander lidwoord; `sprong` = het woord hoort bij een stukje na een sprong, korter dan REEKS;
 *   `bij[i]` = het nummer van het (laatste) gehoorde woord dat bij woord i hoorde, of -1
 */
export function volg(zin, gehoord, vanaf = 0) {
  const ruw = zin.split(' '), g = Array.isArray(gehoord) ? gehoord : woorden(gehoord);
  const z = [], plek = [], diep = [0];           // alleen de echte woorden: een los streepje leest niemand voor
  plekken(zin).forEach((w, i) => { if (w) { z.push(w); plek.push(i); diep.push(diep.at(-1) + 1 + (/[.!?…]\W*$/.test(ruw[i]) ? PUNT : 0)); } });
  const af = plek.filter((i) => i < vanaf).length;
  const past = [];                               // elke plek waar iets past: woord i tot en met i2 van de zin, j tot en met j2 van wat er klonk
  z.forEach((w, i) => g.forEach((h, j) => {
    if (lijkt(w, h)) past.push({ i, i2: i, j, j2: j, n: LID.has(w) ? 0.95 : 1, gok: zelfde(w) !== zelfde(h) });      // bij gelijke stand gaat "strand" voor "het"
    else if (w.length > 4 && j + 1 < g.length && aaneen(h, g[j + 1], w)) past.push({ i, i2: i, j, j2: j + 1, n: 1 });
    else if (h.length > 4 && i + 1 < z.length && aaneen(w, z[i + 1], h)) past.push({ i, i2: i + 1, j, j2: j, n: 2 });
  }));
  const steun = (k) => (k.steun ??= k.i2 > k.i || past.some((m) => m.i === k.i2 + 1 && m.j > k.j2 && m.j <= k.j2 + 2));
  const klopt = (i, j) => i >= 0 && j >= 0 && i < z.length && j < g.length && lijkt(z[i], g[j]);
  /** Hoeveel woorden achter elkaar passen er rond woord i van de zin en woord j van wat er klonk? */
  const rij = (i, j) => { let n = 1; for (let t = 1; klopt(i + t, j + t); t++) n++; for (let t = 1; klopt(i - t, j - t); t++) n++; return n; };
  /** Zei het kind dit woord net al? Klonk het precies, dan telt een woord dat er alleen op lijkt niet: "haar" na "daar" is geen herhaling. */
  const alGezegd = (p, k) => z.slice(Math.max(0, p + 1 - (k.i === z.length - 1 && p === k.i - 2 && k.j2 === g.length - 1 ? HERHAAL_EIND : HERHAAL)), p + 1)
    .some((w) => lijkt(w, z[k.i]) && (zelfde(g[k.j]) !== zelfde(z[k.i]) || zelfde(w) === zelfde(z[k.i])));
  /** Waar stond dit woord het eerst, met buren die beter passen (`even`: minstens zo goed)? Is het kind daar al voorbij, dan leest het dat stuk nog
   *  eens. Beginnen twee regels gelijk ("Ik heb een ..."), dan is het na een sprong dus pas bij de tweede als het verder leest dan de eerste ook past. */
  const eerder = (k, even) => {
    k.eerder ??= [1, 0].map((meer) => {
      const n = rij(k.i, k.j) + meer, i = z.findIndex((w, i) => i < k.i && w === z[k.i] && klopt(i, k.j) && rij(i, k.j) >= n);
      return i < 0 ? Infinity : i;
    });
    return k.eerder[+even];
  };
  const uit = (p, k) => k.i === z.length - 1 && k.j2 === g.length - 1 && k.i - p - 1 <= EIND && !LID.has(z[k.i]);
  /** Wat kost het om na woord p (-1 = het begin) bij k te komen? */
  const kost = (p, k) => {
    const over = diep[k.i] - diep[p + 1];
    if (over <= 0) return 0;
    if ((over > VER && z[k.i].length < LANG && !uit(p, k) || alGezegd(p, k)) && !steun(k) || p >= eerder(k, over > VER)) return Infinity;
    return 0.01 * over + (over > VER ? 0.5 : 0);
  };
  let top = null;                                // k.s = de stand tot en met k, k.van = het woord ervoor, k.na = het hoeveelste woord na een sprong
  for (const k of past) {
    const neem = (p, s, gat) => {                // liever dichtbij, ook in wat er klonk
      if (s + k.n <= k.s) return;
      const c = kost(Math.max(p ? p.i2 : -1, af - 1), k), t = s + k.n - c - 0.001 * gat;
      if (t > k.s + 1e-9) { k.s = t; k.van = p; k.na = c >= 0.5 || c > 0 && k.gok ? 1 : p?.na && p.na + 1; }
    };
    k.s = -Infinity;
    neem(null, 0, k.j);
    for (const p of past) { if (p.i >= k.i) break; if (p.i2 < k.i && p.j2 < k.j) neem(p, p.s, k.j - p.j2 - 1); }
    if (k.s > (top ? top.s + 1e-9 : 0)) top = k;
  }
  const bij = ruw.map(() => -1), anders = ruw.map(() => false), sprong = ruw.map(() => false), waar = z.map(() => -1);
  for (let k = top, reeks = 0; k; k = k.van) {
    reeks = Math.max(reeks, k.na || 0);
    for (let i = k.i; i <= k.i2; i++) { waar[i] = bij[plek[i]] = k.j2; sprong[plek[i]] = k.na > 0 && reeks < REEKS; }
    if (k.na === 1) reeks = 0;
  }
  // Klonk er naast een gehoorde buur een ander lidwoord dan er staat? Dan las het kind dat.
  const ander = (w, j) => LID.has(zelfde(g[j])) && !waar.includes(j) && !lijkt(g[j], w);
  z.forEach((w, i) => { if (waar[i] < 0 && LID.has(zelfde(w))) anders[plek[i]] = waar[i - 1] >= 0 && ander(w, waar[i - 1] + 1) || waar[i + 1] >= 0 && ander(w, waar[i + 1] - 1); });
  // een los streepje gaat mee met het woord ervoor (of erna, vooraan in de zin)
  const streep = (i) => !plek.includes(i);
  ruw.forEach((_, i) => { if (i > 0 && streep(i)) bij[i] = bij[i - 1]; });
  for (let i = ruw.length - 2; i >= 0; i--) if (streep(i) && bij[i] < 0) bij[i] = bij[i + 1];
  const raak = bij.map((j) => j >= 0);
  return { raak, anders, sprong, bij, aantal: raak.filter(Boolean).length, totaal: ruw.length };
}

/** Welk deel van de woorden is gehoord (0..1)? */
export const deel = (raak) => (raak.length ? raak.filter(Boolean).length / raak.length : 0);

/**
 * Goed genoeg gelezen, vergevend: 60 % van de woorden (tot vier woorden de helft), of het laatste woord en een derde.
 * Dezelfde drempels als spel/kern/leesregels.gd.
 */
export function genoeg(raak) {
  const n = raak.filter(Boolean).length, d = deel(raak) + 1e-3;
  return n > 0 && (d >= (raak.length <= 4 ? 0.5 : 0.6) || (raak.at(-1) && n >= 2 && d >= 0.34));
}

/** Zoveel meer dan de op een na beste zin moet de beste gehoord zijn. */
export const VOORSPRONG = 0.15;

/**
 * Welke van de zinnen is voorgelezen, op grond van de gekleurde woorden? -1 als het niet duidelijk is.
 * Duidelijk = minstens de helft van de woorden (en meer dan een los woord), en een voorsprong op de andere zinnen.
 * @param {boolean[][]} rijen per zin welke woorden kleuren
 */
export function kies(rijen) {
  const s = rijen.map(deel), [een, twee] = s.map((_, i) => i).sort((a, b) => s[b] - s[a]);
  const ruim = twee === undefined || s[een] - s[twee] >= VOORSPRONG - 1e-9;
  return s[een] >= 0.5 && rijen[een].filter(Boolean).length >= Math.min(2, rijen[een].length) && ruim ? een : -1;
}
