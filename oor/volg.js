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

const onthouden = new Map();                     // tien keer per seconde dezelfde woorden: niet elke keer opnieuw rekenen
/** Twee woorden tellen als hetzelfde bij een kleine afwijking: een letter vanaf vier letters, twee vanaf zeven. */
export function lijkt(a, b) {
  if (a === b) return true;
  const lang = Math.max(a.length, b.length), mag = lang >= 7 ? 2 : lang >= 4 ? 1 : 0;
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

/**
 * Welke woorden van de zin zijn gehoord, in volgorde (de langste gemeenschappelijke rij)? Aan elkaar of los geschreven mag ook:
 * "buiten spelen" telt voor "buitenspelen", en andersom.
 * @returns {{raak: boolean[], bij: number[], aantal: number, totaal: number}} `raak` loopt gelijk met zin.split(' ');
 *   `bij[i]` = het nummer van het (laatste) gehoorde woord dat bij woord i hoorde, of -1
 */
export function volg(zin, gehoord) {
  const z = plekken(zin), g = Array.isArray(gehoord) ? gehoord : woorden(gehoord);
  const t = Array.from({ length: z.length + 2 }, () => new Array(g.length + 3).fill(0));
  const stap = (i, j) => {
    let beste = Math.max(t[i + 1][j], t[i][j + 1]), soort = 0;
    const kan = (n, s, ja) => { if (n > beste && ja()) { beste = n; soort = s; } };
    // Ook bij gelijke stand: staat een woord twee keer in de tekst, dan is het kind bij de eerste en niet al halverwege het bord.
    if (t[i + 1][j + 1] + 1 >= beste && z[i] !== '' && lijkt(z[i], g[j])) { beste = t[i + 1][j + 1] + 1; soort = 1; }
    if (j + 1 < g.length && z[i].length > 4) kan(t[i + 1][j + 2] + 1, 2, () => aaneen(g[j], g[j + 1], z[i]));
    if (i + 1 < z.length && g[j].length > 4 && z[i] && z[i + 1]) kan(t[i + 2][j + 1] + 2, 3, () => aaneen(z[i], z[i + 1], g[j]));
    return [beste, soort];
  };
  for (let i = z.length - 1; i >= 0; i--) for (let j = g.length - 1; j >= 0; j--) t[i][j] = stap(i, j)[0];
  const bij = z.map(() => -1);
  for (let i = 0, j = 0; i < z.length && j < g.length;) {
    const [, soort] = stap(i, j);
    if (soort === 1) bij[i++] = j++;
    else if (soort === 2) { bij[i++] = j + 1; j += 2; }
    else if (soort === 3) { bij[i] = bij[i + 1] = j++; i += 2; }
    else if (t[i + 1][j] >= t[i][j + 1]) i++; else j++;
  }
  // een los streepje leest niemand voor: het gaat mee met het woord ervoor (of erna, vooraan in de zin)
  z.forEach((w, i) => { if (!w && i > 0) bij[i] = bij[i - 1]; });
  for (let i = z.length - 2; i >= 0; i--) if (!z[i] && bij[i] < 0) bij[i] = bij[i + 1];
  const raak = bij.map((j) => j >= 0);
  return { raak, bij, aantal: raak.filter(Boolean).length, totaal: z.length };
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
