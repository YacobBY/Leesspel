// SPDX-License-Identifier: GPL-3.0-or-later
// Vergelijkt wat de herkenner hoorde met de zin die er stond.
// Het spel kent de tekst al: het hoeft alleen te volgen hoe ver het kind is.

/** "Mag ik een glas water, alsjeblieft?" -> ["mag","ik","een","glas","water","alsjeblieft"] */
export function woorden(tekst) {
  return tekst.toLowerCase().normalize('NFC')
    .replace(/[^a-zà-ÿ0-9' ]+/g, ' ').replace(/\s+/g, ' ').trim().split(' ').filter(Boolean);
}

function afstand(a, b) {
  const d = Array.from({ length: a.length + 1 }, (_, i) => [i]);
  for (let j = 1; j <= b.length; j++) d[0][j] = j;
  for (let i = 1; i <= a.length; i++)
    for (let j = 1; j <= b.length; j++)
      d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
  return d[a.length][b.length];
}

/** Twee woorden tellen als hetzelfde bij een kleine afwijking ("varkens" / "vakers"). */
export function lijkt(a, b) {
  if (a === b) return true;
  const lang = Math.max(a.length, b.length);
  if (lang < 4) return false;
  return afstand(a, b) <= (lang >= 7 ? 2 : 1);
}

/**
 * Welke woorden van de zin zijn gehoord, in volgorde (langste gemeenschappelijke rij).
 * @returns {{raak: boolean[], aantal: number, totaal: number}}
 */
export function volg(zin, gehoord) {
  const z = woorden(zin), g = woorden(gehoord);
  const t = Array.from({ length: z.length + 1 }, () => new Array(g.length + 1).fill(0));
  for (let i = z.length - 1; i >= 0; i--)
    for (let j = g.length - 1; j >= 0; j--)
      t[i][j] = lijkt(z[i], g[j]) ? t[i + 1][j + 1] + 1 : Math.max(t[i + 1][j], t[i][j + 1]);
  const raak = new Array(z.length).fill(false);
  let i = 0, j = 0;
  while (i < z.length && j < g.length) {
    if (lijkt(z[i], g[j]) && t[i][j] === t[i + 1][j + 1] + 1) { raak[i] = true; i++; j++; }
    else if (t[i + 1][j] >= t[i][j + 1]) i++;
    else j++;
  }
  return { raak, aantal: t[0][0], totaal: z.length };
}

/**
 * Welke van de zinnen is voorgelezen?  -1 als het niet duidelijk is.
 * Duidelijk = minstens de helft van de woorden van de beste zin gehoord, en
 * duidelijk meer dan van de op een na beste.
 */
export function kies(zinnen, gehoord) {
  const scores = zinnen.map((z) => { const v = volg(z, gehoord); return v.aantal / v.totaal; });
  const volgorde = scores.map((s, i) => [s, i]).sort((a, b) => b[0] - a[0]);
  const [beste, tweede] = volgorde;
  const keuze = beste[0] >= 0.5 && beste[0] - (tweede ? tweede[0] : 0) >= 0.25 ? beste[1] : -1;
  return { keuze, scores };
}
