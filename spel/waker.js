// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van sw.js: de koppen, een nieuwe versie, en de twee grote bestanden van Godot.
import { GROOT, LOS, MATEN } from './bestanden.js';     // door gereedschap/spel/export.sh gemaakt: { 'index.wasm': '<hash>', ... }

const KAS = 'leesspel-bestanden';
/** Zo lang wacht het begin hoogstens op een nieuwe versie. Is die dan nog niet binnen, dan start de oude; de rest komt onder het spelen. Schiet het niet op (dan duurt
 *  het nog langer dan TRAAG_MS), dan wacht niemand voor niets en start de oude meteen. */
const NIEUW_MS = 9000, TRAAG_MS = 6000;
/** De laadbalk (web/shell.html): elke stap zegt tot waar hij loopt, hoe lang hij ongeveer duurt en hoe ver hij echt is. */
const balk = window.leesSchil?.laad;
const na = (ms) => new Promise((ok) => setTimeout(ok, ms));
const eens = (doel, wat) => new Promise((ok) => doel.addEventListener(wat, ok, { once: true }));

/** Herlaadt hooguit één keer per minuut per reden; anders zou een browser die niet wil eeuwig rondgaan. */
async function herlaad(reden) {
  if (Date.now() - (+sessionStorage.getItem('herladen-' + reden) || 0) < 60000) return;
  sessionStorage.setItem('herladen-' + reden, Date.now());
  console.log(`[proef] herlaad reden=${reden}`);
  balk?.bewaar();                            // na het herladen gaat hij verder waar hij was
  location.reload();
  await new Promise(() => {});               // hierna start er niets meer
}

/**
 * Vóór het spel begint: zorg dat de service worker de baas is (dan heeft de pagina de twee koppen en
 * mag tinyasr met meer draden rekenen) en neem een nieuwe versie nu in gebruik, niet midden in een verhaal. sw.js
 * meldt haar pas als ze helemaal binnen is.
 * Lukt het niet, dan gaat alles door: het oor rekent dan met één draad.
 */
export async function waker() {
  const sw = navigator.serviceWorker;
  if (!sw) return;
  let deel = 0;
  sw.addEventListener('message', (e) => { if (e.data?.soort === 'versie' && e.data.totaal > 0) balk?.deel(deel = Math.min(1, e.data.binnen / e.data.totaal)); });
  sw.startMessages?.();
  try {
    const had = !!sw.controller;
    balk?.stap(had ? 0.14 : 0.07, had ? 1.5 : 2.5);
    const reg = await sw.register('sw.js', { updateViaCache: 'none' });
    if (!had) {
      // geen baas maar wel een werkende: een harde verversing (shift+herladen) slaat hem over
      const baas = eens(sw, 'controllerchange');
      reg.active?.postMessage('claim');
      if (!sw.controller) await Promise.race([baas, na(8000)]);
      if (!self.crossOriginIsolated) await herlaad('koppen');
      return;
    }
    await Promise.race([reg.update().catch(() => {}), na(2500)]);   // zonder net meteen klaar
    const nieuw = reg.installing;
    if (nieuw) {
      console.log('[proef] nieuwe versie komt binnen');
      balk?.stap(0.66, 5, true);
      let af = false;
      nieuw.onstatechange = () => { af ||= nieuw.state !== 'installing'; };
      for (const t0 = performance.now(); !af && nieuw.state === 'installing';) {
        const t = performance.now() - t0;
        if (t > NIEUW_MS || t > 2000 && t * (1 - deel) / Math.max(deel, 0.001) > TRAAG_MS) break;
        await na(60);
      }
    }
    if (reg.waiting) {
      const wissel = eens(sw, 'controllerchange');
      reg.waiting.postMessage('wissel');
      await Promise.race([wissel, na(4000)]);
      await herlaad('versie');
    }
    if (!self.crossOriginIsolated) await herlaad('koppen');
  } catch (e) { console.warn('zonder service worker:', e); }
}

/** Alleen met de goede inhoud: vlak na een uitgave kan een server nog het oude bestand geven, en dat bleef anders voorgoed staan. */
async function bewaar(kas, url, antwoord, hash) {
  try {
    const som = new Uint8Array(await crypto.subtle.digest('SHA-256', await antwoord.clone().arrayBuffer()));
    if ([...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(hash)) await kas?.put(url, antwoord);
    else console.warn('niet bewaard, andere inhoud:', url);
  } catch { /* vol, of geen opslag: dan de volgende keer weer van het net */ }
}

/**
 * Godot haalt index.wasm en index.pck met fetch().  Die gaan niet door de service worker (Firefox breekt een
 * stroom door een service worker na 30 s af) maar hier uit de kas, of van het net onder een naam met de
 * hash erin.  Dezelfde hash = niet opnieuw ophalen, ook niet na een nieuwe versie van het spel.
 */
export function grootUitKas() {
  const echt = window.fetch.bind(window);
  let eerste = true;
  window.fetch = async (bron, opties) => {
    const naam = String(bron?.url || bron).split(/[?#]/)[0].split('/').pop();
    if (naam in LOS) return pakket(echt, naam);
    if (!(naam in GROOT)) return echt(bron, opties);
    const url = `${naam}?h=${GROOT[naam]}`;
    const kas = await caches.open(KAS).catch(() => null);
    const ligt = await kas?.match(url);
    console.log(`[proef] groot ${naam} ${ligt ? 'uit de kas' : 'van het net'}`);
    if (eerste) balk?.stap(ligt ? 0.5 : 0.86, ligt ? 1 : 20, true);
    if (eerste && !ligt) window.leesSchil?.lang?.();            // dit gaat even duren: iets te doen (letterwind.js)
    eerste = false;
    if (ligt) return ligt;
    const antwoord = await echt(url, { ...opties, cache: kas ? 'no-store' : 'default' });
    if (antwoord.ok) bewaar(kas, url, antwoord.clone(), GROOT[naam]);
    return antwoord;
  };
}

/** Zo lang mag er bij een pakket niets binnenkomen. */
const STIL_MS = 30000;

/** Godot ziet alleen een antwoord met een kop en een inhoud: anders denkt het dat er geen lijn is, en blijft het proberen. */
const mis = (status) => new Response('mis', { status, headers: { 'content-type': 'text/plain' } });

/** Een pakket (spel/pakketten.json): uit de kas, of van het net, met onderweg een bericht aan het spel hoeveel er is. Alleen de inhoud die bij deze versie
 *  hoort telt. Staat er op de server al iets anders, dan is dat antwoord 409, en wordt de nieuwe versie van het hele spel klaargezet. */
async function pakket(echt, naam) {
  const url = `${naam}?h=${LOS[naam]}`, kas = await caches.open(KAS).catch(() => null), ligt = await kas?.match(url), meld = (soort, b) => window.LeesBrug?.meld(soort, { naam, ...b });
  console.log(`[proef] pakket ${naam} ${ligt ? 'uit de kas' : 'van het net'}`);
  if (ligt) return ligt;
  const stop = new AbortController(); let klok = setTimeout(() => stop.abort(), STIL_MS);
  try {
    const a = await echt(url, { cache: kas ? 'no-store' : 'default', signal: stop.signal });
    if (!a.ok) return mis(a.status);
    const delen = []; let binnen = 0;
    for (const lezer = a.body.getReader(); ;) {
      const { done, value } = await lezer.read();
      if (done) break;
      delen.push(value); binnen += value.length;
      clearTimeout(klok); klok = setTimeout(() => stop.abort(), STIL_MS);
      meld('pakket', { binnen, totaal: MATEN[naam] });
    }
    const heel = new Blob(delen), geef = () => new Response(heel, { headers: { 'content-type': 'application/gzip' } });
    const som = new Uint8Array(await crypto.subtle.digest('SHA-256', await heel.arrayBuffer()));
    if (![...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(LOS[naam])) {
      console.warn('andere inhoud:', url);
      navigator.serviceWorker?.getRegistration().then((r) => r?.update()).catch(() => {});
      return mis(409);
    }
    // Past het niet in de opslag, dan werkt het nu gewoon, en moet het de volgende keer weer van het net.
    await (kas ? kas.put(url, geef()) : Promise.reject(new Error('geen opslag'))).catch(() => meld('pakket_vol', {}));
    return geef();
  } catch (e) {                                                                      // geen internet, of het viel stil: Komma zegt het al
    console.log(`[proef] geen lijn voor ${naam}: ${e?.message || e}`);
    return mis(503);
  } finally { clearTimeout(klok); }
}
