// SPDX-License-Identifier: GPL-3.0-or-later
// Klein oor: tinyasr achter de vaste aansluiting (window.Oor in de afspraken). TIJDELIJK: zodra oor/oor.js bestaat neemt
// export.sh die, en kan dit bestand weg. Gebruikt ongewijzigd uit proef/: tinyasr-werker.js, opname-worklet.js,
// src/microfoon.js, src/vergelijk.js (alleen `woorden`).
//
// Vergevend: het spel kent de zin al, dus een woord telt ook als het maar ongeveer zo klonk. Gemeten op 320 zinnen van kinderen
// (tmp/kinderen, dezelfde zinnen als waarop ik koos): 78 % van de woorden kleurt (gelijke letters met een kleine afwijking: 70 %),
// 82 % goede keuzes uit drie (was 77 %), geen verkeerde. Leest het kind een heel andere zin, dan kleurt 9 % (was 5 %).
import { openMicrofoon } from './microfoon.js';
import { woorden } from './vergelijk.js';
import { TINYASR } from './bestanden.js';      // de versie staat in het adres: een nieuw model komt anders nooit binnen

// ------------------------------------------------------------------ vergelijken

/** Hoe een woord ongeveer klinkt: wat een kind of de herkenner door elkaar haalt wordt gelijk. */
const klank = (w) => w.normalize('NFD').replace(/[\u0300-\u036f']/g, '')
  .replace(/sch/g, 'sg').replace(/ch/g, 'g').replace(/ph/g, 'f').replace(/th/g, 't').replace(/ck|c|q/g, 'k').replace(/x/g, 'ks')
  .replace(/ij|y|ei/g, 'ei').replace(/ou/g, 'au').replace(/z/g, 's').replace(/v/g, 'f').replace(/w(?=r)/g, 'f')
  .replace(/dt?$/, 't').replace(/b$/, 'p').replace(/(.)\1+/g, '$1');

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
function lijkt(a, b) {
  if (a === b) return true;
  const sleutel = a + ' ' + b;
  let ja = onthouden.get(sleutel);
  if (ja === undefined) {
    const x = klank(a), y = klank(b), lang = Math.max(x.length, y.length);
    ja = x === y || (lang === 3 ? x[0] === y[0] && afstand(x, y) <= 1 : lang > 3 && afstand(x, y) <= Math.floor(lang * 0.4));
    if (onthouden.size > 5000) onthouden.clear();
    onthouden.set(sleutel, ja);
  }
  return ja;
}

/** Welke woorden van de zin zijn gehoord, in volgorde. `raak` loopt gelijk met zin.split(' '). Aan elkaar of los geschreven mag ook. */
export function volg(zin, gehoord) {
  const z = zin.split(' ').map((w) => woorden(w).join('')), g = woorden(gehoord);
  const t = Array.from({ length: z.length + 2 }, () => new Array(g.length + 3).fill(0));
  const stap = (i, j) => {
    let beste = Math.max(t[i + 1][j], t[i][j + 1]), soort = 0;
    const kan = (n, s, ja) => { if (n > beste && ja()) { beste = n; soort = s; } };
    kan(t[i + 1][j + 1] + 1, 1, () => lijkt(z[i], g[j]));
    if (j + 1 < g.length && z[i].length > 4) kan(t[i + 1][j + 2] + 1, 2, () => lijkt(z[i], g[j] + g[j + 1]));
    if (i + 1 < z.length && g[j].length > 4) kan(t[i + 2][j + 1] + 2, 3, () => lijkt(z[i] + z[i + 1], g[j]));
    return [beste, soort];
  };
  for (let i = z.length - 1; i >= 0; i--) for (let j = g.length - 1; j >= 0; j--) t[i][j] = stap(i, j)[0];
  const raak = z.map(() => false);
  for (let i = 0, j = 0; i < z.length && j < g.length;) {
    const [, soort] = stap(i, j);
    if (soort) raak[i] = true;
    if (soort === 1) { i++; j++; } else if (soort === 2) { i++; j += 2; } else if (soort === 3) { raak[i + 1] = true; i += 2; j++; }
    else if (t[i + 1][j] >= t[i][j + 1]) i++; else j++;
  }
  z.forEach((w, i) => { if (!w && raak[i - 1]) raak[i] = true; });       // een los streepje leest niemand voor
  return raak;
}

const deel = (raak) => raak.filter(Boolean).length / raak.length;
/** Dezelfde drempels als spel/kern/leesregels.gd. */
function genoeg(raak) {
  const d = deel(raak) + 0.001;
  return d >= (raak.length <= 4 ? 0.5 : 0.6) || (raak.at(-1) && raak.filter(Boolean).length >= 2 && d >= 0.34);
}
export function kies(rijen) {
  const s = rijen.map(deel), [een, twee] = s.map((_, i) => i).sort((a, b) => s[b] - s[a]);
  return genoeg(rijen[een]) && (twee === undefined || s[een] - s[twee] >= 0.15) ? een : -1;
}

// ------------------------------------------------------------------ de rekendraad

let werker = null, laden = null, beurt = null, teller = 0;

function laad({ voortgang } = {}) {
  return laden ??= new Promise((ok, mis) => {
    let vanNet = false;
    const stuk = (fout) => {                     // ook midden in een beurt: de volgende keer laden begint opnieuw, uit de opslag
      werker?.terminate(); werker = laden = null;
      mis(new Error(fout)); rond('fout');
    };
    werker = new Worker(new URL('tinyasr-werker.js', location.href));
    werker.onerror = (e) => { e.preventDefault(); stuk(e.message || 'de rekendraad start niet'); };
    werker.onmessage = ({ data: m }) => {
      if (m.soort === 'voortgang') {
        vanNet = true;
        const per = Object.values(m.per);
        voortgang?.(per.reduce((s, p) => s + p.loaded, 0), Math.max(41e6, per.reduce((s, p) => s + p.total, 0)));
      } else if (m.soort === 'geladen') ok({ draden: m.draden, uitOpslag: !vanNet });
      else if (m.soort === 'fout') stuk(m.fout);
      else if (beurt && m.nr === beurt.nr) hoor(m);
    };
    werker.postMessage({ soort: 'laad', lib: new URL(`lib/tinyasr/${TINYASR}/`, location.href).href,
      modellen: new URL(`modellen/${TINYASR}/`, location.href).href, model: 'nl-sv-no-da-is-af.tzf' });
  });
}

// ------------------------------------------------------------------ de microfoon

let mic = null;                                  // een belofte: twee keer snel achter elkaar openen geeft een microfoon
async function open() {
  const mijn = mic ??= openMicrofoon();
  try { await (await mijn).wek(); }
  catch (e) { if (mic === mijn) mic = null; throw e; }
}
function sluit() {
  mic?.then((m) => m.sluit()).catch(() => {});
  mic = null;
}
const stuur = (m, fn) => m?.then((echt) => echt.luister(fn)).catch(() => {});

// ------------------------------------------------------------------ een beurt

const HZ = 16000;

function stand() {
  const b = beurt;
  return { nr: b.nr, zinnen: b.raak.map((raak) => ({ raak: [...raak], aantal: raak.filter(Boolean).length, totaal: raak.length })),
    praat: b.praat, sterkte: b.sterkte, gehoord: b.tekst };
}

/** Een stukje geluid van 0,1 s. */
function stukje(b, pcm) {
  if (beurt !== b || b.reden) return;
  b.dood = 0;
  const kracht = Math.sqrt(pcm.reduce((s, x) => s + x * x, 0) / pcm.length);
  // De ruis van de kamer is het zachtste van de laatste tijd; hij kruipt omhoog, zodat een kind dat meteen begint de drempel niet bederft.
  b.ruis = Math.min(b.ruis * 1.02, kracht);
  const luid = kracht > Math.max(0.002, b.ruis * 3.5);
  b.sterkte = Math.min(1, 4 * kracht);
  b.stil = luid ? 0 : b.stil + pcm.length / HZ;
  b.tijd += pcm.length / HZ;
  b.sprak ||= luid;
  b.praat = b.sprak && b.stil < 0.35;
  werker?.postMessage({ soort: 'geluid', nr: b.nr, pcm });
  b.opTussen?.(stand());                         // tien keer per seconde, ook zonder nieuw woord: hier danst de meter op
  if (beurt !== b) return;
  if (b.tijd > b.maxS) einde('te lang');
  else if (b.sprak && b.stil > b.stilteS) einde('stilte');
}

function hoor(m) {
  const b = beurt;
  for (const g of m.gebeurd) {
    if (g.type === 'commit') { b.vast.push(...g.words); b.los = []; }
    else if (g.type === 'replace') { b.vast = [...g.words]; b.los = []; }
    else if (g.type === 'partial') b.los = [...(g.open || []), ...(g.tail || [])];
  }
  b.tekst = [...b.vast, ...b.los].map((w) => w.text ?? w).join(' ').replace(/\s+/g, ' ').trim();
  b.zinnen.forEach((z, i) => volg(z, b.tekst).forEach((r, j) => { if (r) b.raak[i][j] = true; }));       // nooit terug
  if (m.soort === 'klaar') { b.meting = { rekenMs: m.rekenMs, audioS: m.audioS, slotMs: performance.now() - b.afMs }; rond(b.reden); return; }
  if (b.reden) return;
  b.opTussen?.(stand());
  if (beurt === b && b.raak.some((r, i) => r.every(Boolean) && b.raak.every((a, k) => k === i || deel(a) <= 0.5))) einde('alles');
}

function einde(reden) {
  if (!beurt || beurt.reden) return;
  beurt.reden = reden;
  beurt.afMs = performance.now();
  stuur(mic, null);
  werker?.postMessage({ soort: 'einde', nr: beurt.nr });
}

function rond(reden) {
  if (!beurt) return;
  const b = beurt, keuze = kies(b.raak);
  const uitslag = { ...stand(), praat: false, keuze, zeker: keuze < 0 ? 0 : deel(b.raak[keuze]), reden, meting: b.meting };
  weg();
  b.opKlaar?.(uitslag);
}

function weg() {
  if (!beurt) return;
  clearInterval(beurt.wacht);
  stuur(mic, null);
  beurt = null;
}

export const Oor = {
  laad,
  open,
  luister(zinnen, { opTussen, opKlaar, stilteS = 2, maxS = 20 } = {}) {
    if (!werker || !mic) throw new Error('eerst laden en de microfoon openen');
    weg();
    const b = beurt = { nr: ++teller, zinnen, opTussen, opKlaar, stilteS, maxS, raak: zinnen.map((z) => z.split(' ').map(() => false)),
      vast: [], los: [], tekst: '', praat: false, sprak: false, sterkte: 0, ruis: 1, stil: 0, tijd: 0, reden: null, dood: 0 };
    werker.postMessage({ soort: 'begin', taal: 'nl', verwacht: [...new Set(woorden(zinnen.join(' ')))].join(' ') });
    stuur(mic, (pcm) => stukje(b, pcm));
    // Komt er helemaal geen geluid meer binnen (een telefoontje, een losse microfoon), dan is de microfoon weg.
    b.wacht = setInterval(() => {
      if (document.visibilityState === 'hidden' || b.reden || ++b.dood < 5) return;
      sluit(); rond('fout');
    }, 1000);
    return b.nr;
  },
  klaar() { einde('knop'); },
  stop: weg,
  sluit,
};
