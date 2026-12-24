// SPDX-License-Identifier: GPL-3.0-or-later
// De proefpagina: meet of spraakherkenning op dit toestel goed genoeg is voor het leesspel.
// Geen spel.  Er wordt niets opgenomen of verstuurd; alleen getallen blijven staan.
import { ZINNEN, RONDES } from './zinnen.js';
import { woorden, volg, kies } from './vergelijk.js';
import { HERKENNERS } from './herkenners.js';
import { openMicrofoon, stilteWacht } from './microfoon.js';

const $ = (s) => document.querySelector(s);
const el = (tag, cls, tekst) => { const e = document.createElement(tag); if (cls) e.className = cls; if (tekst != null) e.textContent = tekst; return e; };
const mb = (b) => (b / 1e6).toFixed(b < 1e8 ? 1 : 0).replace('.', ',') + ' MB';
const sec = (ms) => (ms / 1000).toFixed(1).replace('.', ',') + ' s';
const BEWAAR = 'leesproef-uitslag-1';
// Voor de eigen test van de pagina: ?test=<zin> zet een andere eerste zin neer.
const testZin = new URLSearchParams(location.search).get('test');
if (testZin) { ZINNEN[0] = testZin; RONDES[0][1] = testZin; }

const uitslag = JSON.parse(localStorage.getItem(BEWAAR) || 'null') || { toestel: {}, herkenners: {} };
const bewaar = () => localStorage.setItem(BEWAAR, JSON.stringify(uitslag));

let herkenner = null;      // de geladen herkenner
let huidig = null;         // zijn blok in de uitslag
let mic = null;
let bezig = false;

// ------------------------------------------------------------------ het toestel
async function meetToestel() {
  const t = {
    browser: navigator.userAgent,
    geheugenGB: navigator.deviceMemory ?? null,
    kernen: navigator.hardwareConcurrency ?? null,
    scherm: `${screen.width}x${screen.height} @${devicePixelRatio}`,
    draden: self.crossOriginIsolated === true,
    webgpu: false,
  };
  try {
    const a = navigator.gpu && await navigator.gpu.requestAdapter();
    if (a) {
      t.webgpu = true;
      const i = a.info || {};
      t.gpu = [i.vendor, i.architecture, i.device, i.description].filter(Boolean).join(' ') || 'onbekend';
      t.gpuF16 = a.features.has('shader-f16');
      t.gpuMaxBufferMB = Math.round(a.limits.maxBufferSize / 1e6);
    }
  } catch (e) { t.webgpuFout = String(e); }
  try {
    const s = await navigator.storage.estimate();
    t.opslagVrijGB = +((s.quota - s.usage) / 1e9).toFixed(1);
  } catch {}
  uitslag.toestel = t; bewaar();
  const rij = (k, v, goed) => { const li = el('li'); li.append(el('span', '', k), el('b', goed === false ? 'min' : '', v)); return li; };
  $('#toestel').replaceChildren(
    rij('Grafische chip (WebGPU)', t.webgpu ? `ja: ${t.gpu}` : 'nee', t.webgpu),
    rij('Halve getallen op de chip (f16)', t.gpuF16 ? 'ja' : 'nee', !!t.gpuF16),
    rij('Geheugen volgens de browser', t.geheugenGB ? `${t.geheugenGB} GB of meer` : 'onbekend'),
    rij('Processorkernen', String(t.kernen ?? 'onbekend')),
    rij('Meerdere draden', t.draden ? 'ja' : 'nee', t.draden),
    rij('Vrije opslag', t.opslagVrijGB != null ? `${t.opslagVrijGB} GB` : 'onbekend'),
  );
}

async function meetGeheugen() {
  try {
    if (performance.measureUserAgentSpecificMemory) {
      const r = await Promise.race([performance.measureUserAgentSpecificMemory(), new Promise((ok) => setTimeout(() => ok(null), 15000))]);
      if (r) return Math.round(r.bytes / 1e6);
    }
  } catch {}
  return performance.memory ? Math.round(performance.memory.usedJSHeapSize / 1e6) : null;
}

// ------------------------------------------------------------------ een herkenner laden
function tekenHerkenners() {
  const lijst = $('#herkenners');
  lijst.replaceChildren();
  for (const h of HERKENNERS) {
    const kaart = el('div', 'kaart');
    const kan = !h.gpu || uitslag.toestel.webgpu;
    const knop = el('button', 'knop', kan ? 'Laad' : 'Kan niet');
    knop.disabled = !kan || bezig;
    knop.id = 'laad-' + h.id;
    const kop = el('div', 'kaartkop');
    kop.append(el('b', '', h.naam), el('span', 'maat', h.maat));
    const stand = el('div', 'stand', uitslag.herkenners[h.id]?.fout ? 'Lukte eerder niet: ' + uitslag.herkenners[h.id].fout : h.uitleg);
    stand.id = 'stand-' + h.id;
    kaart.append(kop, stand, knop);
    if (herkenner && huidig?.id === h.id) kaart.classList.add('actief');
    knop.onclick = () => laad(h, stand);
    lijst.append(kaart);
  }
}

/** tinyasr zet zijn snelle meeloop-pas uit als die langer dan 0,55 s per seconde geluid kost; daarna kleurt het in grotere stappen. */
function losTekst(los) {
  if (!los) return '';
  const { stroomMsPerS: s, volMsPerS: v, draden } = los;
  return ` Los gemeten: per seconde geluid ${s} ms voor het meelopen en ${v} ms voor het overlezen, met ${draden === 1 ? 'één draad' : draden + ' draden'}. ` +
    (s <= 400 ? 'Dat is ruim snel genoeg.' : s <= 550 ? 'Dat gaat net.' : 'Dat is te traag om steeds mee te lopen: de woorden kleuren dan in grotere stappen.');
}

async function laad(h, stand) {
  if (bezig) return;
  bezig = true; tekenHerkenners();
  stand = $('#stand-' + h.id);
  stand.textContent = 'Bezig met laden…';
  const blok = { id: h.id, naam: h.naam, zinnen: [], keuzes: [] };
  const t0 = performance.now();
  let bytes = 0;
  try {
    const geladen = await h.laad((per, tekst) => {
      if (tekst) { stand.textContent = tekst; return; }
      const v = Object.values(per);
      const binnen = v.reduce((s, p) => s + p.loaded, 0), totaal = v.reduce((s, p) => s + p.total, 0);
      bytes = Math.max(bytes, totaal);
      stand.textContent = `Downloaden: ${mb(binnen)} van ${mb(totaal)}`;
    });
    blok.downloadMB = Math.round(bytes / 1e6);
    blok.laadS = +((geladen.laadMs ?? performance.now() - t0) / 1000).toFixed(1);
    blok.geheugenMB = await meetGeheugen();
    if (geladen.snelheid) blok.snelheid = geladen.snelheid;
    if (geladen.los) blok.los = geladen.los;
    if (geladen.draden) blok.draden = geladen.draden;
    // Een andere microfoon voor een andere herkenner: laat de vorige los.
    herkenner?.oor?.sluit(); mic?.sluit(); mic = null;
    herkenner = geladen; huidig = blok;
    uitslag.herkenners[h.id] = blok; bewaar();
    bezig = false; tekenHerkenners();
    const sn = blok.snelheid;
    $('#stand-' + h.id).textContent = `Geladen in ${sec(blok.laadS * 1000)} (${bytes ? mb(bytes) : 'uit de opslag'}).` + losTekst(blok.los) + (sn
      ? ` Rekent ${sec(sn.rekenMs)} over ${sn.audioS} s geluid: ${sn.live ? 'snel genoeg om mee te kleuren.' : 'te traag om mee te kleuren, dus pas na de zin.'}`
      : '');
    $('#lezen').hidden = false;
    zinNr = 0; rondeNr = 0; toonZin(); toonRonde(); tekenUitslag();
    $('#lezen').scrollIntoView({ behavior: 'smooth' });
  } catch (e) {
    console.error(e);
    uitslag.herkenners[h.id] = { id: h.id, naam: h.naam, fout: String(e.message || e).slice(0, 300), laadS: +((performance.now() - t0) / 1000).toFixed(1) };
    bewaar();
    bezig = false; tekenHerkenners(); tekenUitslag();
  }
}

// ------------------------------------------------------------------ één keer voorlezen
/**
 * Luistert tot het kind klaar is.  `zinnen` zijn de zinnen op het scherm (één of drie);
 * `opTussen(raak)` komt bij elke tussenstand: per zin welke woorden gehoord zijn.  Geeft de metingen terug, met `raak` en `keuze`.
 */
async function luister(zinnen, opTussen, stopKnop) {
  if (herkenner.oor) return luisterOor(herkenner.oor, zinnen, opTussen, stopKnop);
  if (!mic) mic = await openMicrofoon();
  await mic.wek();
  const woordenlijst = zinnen.flatMap(woorden);
  const wacht = stilteWacht();
  let laatste = '', tussenstanden = 0, stop = null;
  const gestopt = new Promise((ok) => { stop = ok; });
  const sessie = herkenner.begin({
    woorden: woordenlijst,
    opTekst: (tekst) => {
      laatste = tekst; tussenstanden++;
      opTussen(zinnen.map((z) => volg(z, tekst).raak));
      // Alles gehoord?  Dan hoeft het kind niet op de stilte te wachten.
      if (zinnen.some((z) => { const v = volg(z, tekst); return v.aantal === v.totaal; })) stop('alles');
    },
  });
  const t0 = performance.now();
  let monsters = 0;
  mic.luister((stuk) => {
    monsters += stuk.length;
    sessie.voed(stuk);
    if (wacht.voed(stuk) === 'klaar') stop(monsters >= 16000 * 20 ? 'te lang' : 'stilte');
  });
  stopKnop.onclick = () => stop('knop');
  const reden = await gestopt;
  mic.luister(null);
  const tStop = performance.now();
  const { tekst, passen } = await sessie.einde();
  const tKlaar = performance.now();
  const bij = passen.map((p) => p.rekenMs / (p.audioS * 1000));
  return {
    raak: zinnen.map((z) => volg(z, tekst).raak), raakLive: zinnen.map((z) => volg(z, laatste).raak), ...kies(zinnen, tekst),
    gehoord: tekst, live: laatste, tussenstanden, reden,
    geluidS: +(monsters / 16000).toFixed(2),
    luisterS: +((tStop - t0) / 1000).toFixed(2),   // hoort gelijk te zijn aan geluidS; anders viel er geluid weg
    wachtS: +((tKlaar - tStop) / 1000).toFixed(2),
    totaalS: +((tKlaar - t0) / 1000).toFixed(2),
    // rekentijd gedeeld door de lengte van het geluid; onder de 1 houdt het model het bij
    bijhouden: bij.length ? +(bij.reduce((a, b) => a + b, 0) / bij.length).toFixed(2) : null,
  };
}

/** Hetzelfde met het oor van het spel, dat alles zelf doet. */
async function luisterOor(oor, zinnen, opTussen, stopKnop) {
  await oor.open();
  const t0 = performance.now();
  let live = zinnen.map((z) => z.split(' ').map(() => false)), gehoord = '', tussenstanden = 0;
  const u = await new Promise((ok) => {
    stopKnop.onclick = () => oor.klaar();
    oor.luister(zinnen, {
      opTussen(s) {
        if (s.gehoord === gehoord) return;       // hij meldt zich ook zonder nieuws, tien keer per seconde
        gehoord = s.gehoord; tussenstanden++;
        live = s.zinnen.map((z) => z.raak);
        opTussen(live);
      },
      opKlaar: ok,
    });
  });
  const tKlaar = performance.now();
  if (u.reden === 'fout') throw new Error('de microfoon of de herkenner viel weg');
  const m = u.meting || {}, wachtMs = m.slotMs || 0;
  return {
    raak: u.zinnen.map((z) => z.raak), raakLive: live, keuze: u.keuze, scores: u.zinnen.map((z) => z.aantal / z.totaal),
    gehoord: u.gehoord, live: gehoord, tussenstanden, reden: u.reden,
    geluidS: +(m.audioS || 0).toFixed(2),
    luisterS: +((tKlaar - t0 - wachtMs) / 1000).toFixed(2), wachtS: +(wachtMs / 1000).toFixed(2), totaalS: +((tKlaar - t0) / 1000).toFixed(2),
    bijhouden: m.audioS ? +(m.rekenMs / 1000 / m.audioS).toFixed(2) : null,
  };
}

function zinInWoorden(doel, zin) {
  doel.replaceChildren(...zin.split(' ').flatMap((w, i) => [i ? ' ' : '', el('span', 'w', w)]));
}
function kleur(doel, raak) {
  [...doel.querySelectorAll('.w')].forEach((s, i) => s.classList.toggle('raak', !!raak[i]));
}

const tel = (raak) => raak.filter(Boolean).length;

// ------------------------------------------------------------------ deel A: zinnen lezen
let zinNr = 0;
function toonZin() {
  const klaar = zinNr >= ZINNEN.length;
  $('#zin-teller').textContent = klaar ? 'Alle zinnen zijn gelezen.' : `Zin ${zinNr + 1} van ${ZINNEN.length}`;
  $('#zin').hidden = klaar; $('#zin-knoppen').hidden = klaar;
  if (klaar) return;
  zinInWoorden($('#zin'), ZINNEN[zinNr]);
  $('#zin-gehoord').textContent = '';
  $('#zin-start').hidden = false; $('#zin-stop').hidden = true; $('#zin-verder').hidden = true;
}

async function leesZin() {
  if (bezig) return;
  bezig = true;
  const zin = ZINNEN[zinNr];
  $('#zin-start').hidden = true; $('#zin-stop').hidden = false; $('#zin-verder').hidden = true;
  $('#zin-gehoord').textContent = 'Ik luister…';
  kleur($('#zin'), []);
  try {
    const { raak, raakLive, keuze, scores, ...m } = await luister([zin], (r) => kleur($('#zin'), r[0]), $('#zin-stop'));
    $('#zin-stop').hidden = true;
    const aantal = tel(raak[0]), totaal = raak[0].length;
    kleur($('#zin'), raak[0]);
    $('#zin-gehoord').textContent = `Gehoord: “${m.gehoord || '…'}”  (${aantal} van ${totaal} woorden, na ${sec(m.wachtS * 1000)})`;
    const rij = { nr: zinNr + 1, zin, ...m, aantal, totaal, liveAantal: tel(raakLive[0]) };
    const i = huidig.zinnen.findIndex((z) => z.nr === rij.nr);
    if (i >= 0) huidig.zinnen[i] = rij; else huidig.zinnen.push(rij);
    bewaar(); tekenUitslag();
  } catch (e) {
    console.error(e);
    $('#zin-gehoord').textContent = 'Dat lukte niet: ' + (e.message || e);
    $('#zin-stop').hidden = true;
  }
  $('#zin-start').hidden = false; $('#zin-start').textContent = 'Nog een keer'; $('#zin-verder').hidden = false;
  bezig = false;
}

// ------------------------------------------------------------------ deel B: kiezen door te lezen
let rondeNr = 0, wachtOpAntwoord = null;
function toonRonde() {
  const klaar = rondeNr >= RONDES.length;
  $('#ronde-teller').textContent = klaar ? 'Alle rondes zijn gedaan.' : `Ronde ${rondeNr + 1} van ${RONDES.length}: lees één van de drie zinnen voor`;
  $('#ronde').hidden = klaar; $('#ronde-knoppen').hidden = klaar;
  if (klaar) return;
  const doel = $('#ronde');
  doel.replaceChildren(...RONDES[rondeNr].map((z, i) => { const k = el('button', 'keus'); k.dataset.i = i; zinInWoorden(k, z); k.disabled = true; return k; }));
  $('#ronde-gehoord').textContent = '';
  $('#ronde-start').hidden = false; $('#ronde-stop').hidden = true;
}

async function leesRonde() {
  if (bezig) return;
  bezig = true;
  const zinnen = RONDES[rondeNr], knoppen = [...$('#ronde').children];
  $('#ronde-start').hidden = true; $('#ronde-stop').hidden = false;
  $('#ronde-gehoord').textContent = 'Ik luister…';
  knoppen.forEach((k) => { k.className = 'keus'; kleur(k, []); k.disabled = true; });
  const tussen = (raak) => raak.forEach((r, i) => kleur(knoppen[i], r));
  try {
    const { raak, raakLive, keuze, scores, ...m } = await luister(zinnen, tussen, $('#ronde-stop'));
    $('#ronde-stop').hidden = true;
    tussen(raak);
    knoppen.forEach((kn, i) => kn.classList.toggle('gekozen', i === keuze));
    $('#ronde-gehoord').textContent = `Gehoord: “${m.gehoord || '…'}”. ` +
      (keuze >= 0 ? `Ik denk zin ${keuze + 1}.` : 'Ik weet niet welke zin het was.') + ' Tik de zin aan die je echt voorlas.';
    knoppen.forEach((kn) => { kn.disabled = false; });
    const echt = await new Promise((ok) => { wachtOpAntwoord = ok; knoppen.forEach((kn) => { kn.onclick = () => ok(+kn.dataset.i); }); });
    wachtOpAntwoord = null;
    const rij = { ronde: rondeNr + 1, ...m, keuze, echt, goed: keuze === echt, scores: scores.map((s) => +s.toFixed(2)) };
    const i = huidig.keuzes.findIndex((r) => r.ronde === rij.ronde);
    if (i >= 0) huidig.keuzes[i] = rij; else huidig.keuzes.push(rij);
    bewaar(); tekenUitslag();
    rondeNr++; toonRonde();
  } catch (e) {
    console.error(e);
    $('#ronde-gehoord').textContent = 'Dat lukte niet: ' + (e.message || e);
    $('#ronde-stop').hidden = true; $('#ronde-start').hidden = false;
  }
  bezig = false;
}

// ------------------------------------------------------------------ de uitslag
const gem = (a) => (a.length ? a.reduce((x, y) => x + y, 0) / a.length : null);
function samenvatting(b) {
  if (b.fout) return { naam: b.naam, fout: b.fout };
  const z = b.zinnen, k = b.keuzes;
  const bij = z.map((r) => r.bijhouden).filter((x) => x != null);
  return {
    naam: b.naam, download: b.downloadMB + ' MB', laden: sec(b.laadS * 1000),
    geheugen: b.geheugenMB != null ? b.geheugenMB + ' MB' : '?',
    zinnen: z.length,
    woorden: z.length ? `${z.reduce((s, r) => s + r.aantal, 0)} van ${z.reduce((s, r) => s + r.totaal, 0)}` : '-',
    heleZinnen: z.length ? `${z.filter((r) => r.aantal === r.totaal).length} van ${z.length}` : '-',
    liveWoorden: z.length ? `${z.reduce((s, r) => s + r.liveAantal, 0)} van ${z.reduce((s, r) => s + r.totaal, 0)}` : '-',
    snelheid: b.snelheid ? `${sec(b.snelheid.rekenMs)} voor ${b.snelheid.audioS} s` : '-',
    losStroom: b.los ? `${b.los.stroomMsPerS} ms` : '-', losVol: b.los ? `${b.los.volMsPerS} ms` : '-', draden: b.draden ?? '-',
    wachten: z.length ? sec(gem(z.map((r) => r.wachtS)) * 1000) : '-',
    bijhouden: bij.length ? gem(bij).toFixed(2).replace('.', ',') : '-',
    keuzes: k.length ? `${k.filter((r) => r.goed).length} van ${k.length}` : '-',
  };
}

function tekenUitslag() {
  const blokken = Object.values(uitslag.herkenners);
  $('#uitslag-blok').hidden = !blokken.length;
  const regels = [
    ['download', 'Download'], ['laden', 'Laden'], ['geheugen', 'Geheugen na laden'], ['snelheid', 'Rekensnelheid'],
    ['losStroom', 'Los: meelopen, per seconde geluid'], ['losVol', 'Los: overlezen, per seconde geluid'], ['draden', 'Draden'], ['zinnen', 'Zinnen gelezen'],
    ['woorden', 'Woorden gevolgd'], ['heleZinnen', 'Hele zinnen gevolgd'], ['liveWoorden', 'Woorden al tijdens het lezen'],
    ['wachten', 'Wachten na de zin'], ['bijhouden', 'Rekentijd per seconde geluid, tijdens het lezen'], ['keuzes', 'Keuzes goed'],
  ];
  const s = blokken.map(samenvatting);
  const tabel = el('table');
  const kop = el('tr'); kop.append(el('th', '', ''), ...s.map((b) => el('th', '', b.naam)));
  tabel.append(kop);
  for (const [sleutel, naam] of regels) {
    const tr = el('tr'); tr.append(el('td', '', naam), ...s.map((b) => el('td', '', b.fout ? (sleutel === 'download' ? 'lukte niet' : '') : String(b[sleutel]))));
    tabel.append(tr);
  }
  $('#uitslag').replaceChildren(tabel);
  $('#uitslag-tekst').value = JSON.stringify(uitslag);
}

// ------------------------------------------------------------------ start
$('#zin-start').onclick = leesZin;
$('#zin-verder').onclick = () => { zinNr++; $('#zin-start').textContent = 'Lees voor'; toonZin(); };
$('#ronde-start').onclick = leesRonde;
$('#kopieer').onclick = async () => {
  const t = $('#uitslag-tekst'); t.hidden = false; t.select();
  try { await navigator.clipboard.writeText(t.value); $('#kopieer').textContent = 'Gekopieerd'; } catch { document.execCommand('copy'); }
};
$('#wis').onclick = () => { if (confirm('Alle metingen op dit toestel wissen?')) { localStorage.removeItem(BEWAAR); location.reload(); } };
window.addEventListener('error', (e) => { $('#fout').textContent = 'Fout: ' + e.message; });
window.addEventListener('unhandledrejection', (e) => { $('#fout').textContent = 'Fout: ' + (e.reason?.message || e.reason); });

meetToestel().then(() => { tekenHerkenners(); tekenUitslag(); });
