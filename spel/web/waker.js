// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van sw.js: de koppen, een nieuwe versie, en de twee grote bestanden van Godot.
import { GROOT } from './bestanden.js';     // door gereedschap/spel/export.sh gemaakt: { 'index.wasm': '<hash>', ... }

const KAS = 'leesspel-bestanden';
const na = (ms) => new Promise((ok) => setTimeout(ok, ms));
const eens = (doel, wat) => new Promise((ok) => doel.addEventListener(wat, ok, { once: true }));

/** Herlaadt hooguit één keer per minuut per reden; anders zou een browser die niet wil eeuwig rondgaan. */
async function herlaad(reden) {
  if (Date.now() - (+sessionStorage.getItem('herladen-' + reden) || 0) < 60000) return;
  sessionStorage.setItem('herladen-' + reden, Date.now());
  console.log(`[proef] herlaad reden=${reden}`);
  location.reload();
  await new Promise(() => {});               // hierna start er niets meer
}

/**
 * Vóór het spel begint: zorg dat de service worker de baas is (dan heeft de pagina de twee koppen en
 * mag tinyasr met meer draden rekenen) en neem een nieuwe versie nu in gebruik, niet midden in een verhaal.
 * Lukt het niet, dan gaat alles door: het oor rekent dan met één draad.
 */
export async function waker() {
  const sw = navigator.serviceWorker;
  if (!sw) return;
  try {
    const had = !!sw.controller;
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
    if (nieuw) await Promise.race([new Promise((ok) => { nieuw.onstatechange = () => { if (nieuw.state !== 'installing') ok(); }; }), na(8000)]);
    if (reg.waiting) {
      const wissel = eens(sw, 'controllerchange');
      reg.waiting.postMessage('wissel');
      await Promise.race([wissel, na(4000)]);
      await herlaad('versie');
    }
    if (!self.crossOriginIsolated) await herlaad('koppen');
  } catch (e) { console.warn('zonder service worker:', e); }
}

/**
 * Godot haalt index.wasm en index.pck met fetch().  Die gaan niet door de service worker (Firefox breekt een
 * stroom door een service worker na 30 s af) maar hier uit de kas, of van het net onder een naam met de
 * hash erin.  Dezelfde hash = niet opnieuw ophalen, ook niet na een nieuwe versie van het spel.
 */
export function grootUitKas() {
  const echt = window.fetch.bind(window);
  window.fetch = async (bron, opties) => {
    const naam = String(bron?.url || bron).split(/[?#]/)[0].split('/').pop();
    if (!(naam in GROOT)) return echt(bron, opties);
    const url = `${naam}?h=${GROOT[naam]}`;
    const kas = await caches.open(KAS).catch(() => null);
    const ligt = await kas?.match(url);
    console.log(`[proef] groot ${naam} ${ligt ? 'uit de kas' : 'van het net'}`);
    if (ligt) return ligt;
    const antwoord = await echt(url, { ...opties, cache: kas ? 'no-store' : 'default' });
    if (antwoord.ok) kas?.put(url, antwoord.clone()).catch(() => {});
    return antwoord;
  };
}
