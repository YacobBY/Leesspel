// SPDX-License-Identifier: GPL-3.0-or-later
// De telefoon om het spel heen: terugknop, veegbalk en cameragat, het scherm aan houden, en de opslag laten staan.
// Naar ui/web.gd van het rekenspel.
import './brug.js';                        // die wacht even op de opslag (bewaar.js); zonder deze regel begint dit bestand te vroeg
import { velWeg } from './bewaar.js';
const meld = (soort, g) => window.LeesBrug.meld(soort, g);

// --- De terugknop. Een eigen stap in de geschiedenis ligt bovenop; "terug" haalt hem eraf en is dan een bericht aan het spel.
// Chrome slaat een stap over die er voor de eerste tik lag, dus pas bij een tik leggen.
const eigen = () => history.state?.leesspel === 'terug';
function legStap() {
  if (eigen()) return;
  try { history.replaceState({ leesspel: 'basis' }, ''); history.pushState({ leesspel: 'terug' }, ''); } catch { /* dan niet */ }
}
addEventListener('popstate', () => { if (!eigen()) { legStap(); if (!velWeg()) meld('terug'); } });

// --- Na de eerste tik: vraag de browser het verhaal en het spraakmodel niet weg te gooien.
let gevraagd = false;
function gebaar() {
  legStap();
  if (gevraagd) return;
  gevraagd = true;
  navigator.storage?.persist?.().then((ja) => console.log('[proef] opslag blijft=' + ja)).catch(() => {});
}
for (const wat of ['pointerup', 'keydown']) addEventListener(wat, gebaar, { capture: true, passive: true });

// --- Randen: links, boven, rechts, onder, in css-pixels; alleen wat er over de kolom van het spel heen valt.
const meter = document.createElement('div');
meter.style.cssText = 'position:fixed;visibility:hidden;pointer-events:none;padding:env(safe-area-inset-top,0) env(safe-area-inset-right,0) env(safe-area-inset-bottom,0) env(safe-area-inset-left,0)';
document.body.appendChild(meter);
let vorige = '';
function randen() {
  const { x, b, w } = window.leesSchil.kolom, c = getComputedStyle(meter);
  const [l, bo, r, o] = [c.paddingLeft, c.paddingTop, c.paddingRight, c.paddingBottom].map((v) => Math.round(parseFloat(v) || 0));
  const vier = [Math.max(0, l - x), bo, Math.max(0, r - (w - x - b)), o], maat = window.leesSchil.eenheden, nu = vier + '|' + b + '|' + maat;
  if (nu === vorige) return;
  vorige = nu;
  meld('randen', { vier, breed: b, maat });
}
addEventListener('resize', () => { randen(); setTimeout(randen, 350); });
randen();

// --- Het scherm blijft aan zolang er een zin te lezen is.
let slot = null, wil = false;
async function pak() {
  if (!wil || slot || document.visibilityState !== 'visible' || !navigator.wakeLock) return;
  try {
    const s = slot = await navigator.wakeLock.request('screen');
    s.addEventListener('release', () => { if (slot === s) slot = null; });
    if (!wil) s.release();
  } catch { slot = null; }
}
document.addEventListener('visibilitychange', pak);
window.leesToestel = { wakker(aan) { wil = !!aan; if (wil) pak(); else slot?.release?.(); } };

// --- Volledig scherm. De knop is van de pagina en niet van Godot: een browser staat het alleen toe vanuit de tik zelf (Safari is daar streng in).
// Een iPhone kan het niet; daar blijft de knop weg. Weer eruit kan ook met Escape, en op een tablet met een veeg of de terugknop.
const vol = document.getElementById('vol'), blad = document.documentElement, wilVol = blad.requestFullscreen || blad.webkitRequestFullscreen;
const isVol = () => !!(document.fullscreenElement || document.webkitFullscreenElement);
if (vol && wilVol && (document.fullscreenEnabled || document.webkitFullscreenEnabled)) {
  const toon = () => {
    vol.classList.toggle('aan', isVol());
    vol.title = isVol() ? 'Volledig scherm uit' : 'Volledig scherm';
    vol.setAttribute('aria-label', vol.title);
    window.leesSchil.leg(); setTimeout(window.leesSchil.leg, 300);            // niet elke browser meldt de nieuwe maat op tijd
  };
  vol.addEventListener('click', () => {
    const p = isVol() ? (document.exitFullscreen || document.webkitExitFullscreen).call(document) : wilVol.call(blad, { navigationUI: 'hide' });
    p?.catch?.((e) => console.log('[proef] volledig scherm gaat niet: ' + e.message));
    document.getElementById('canvas').focus({ preventScroll: true });
  });
  for (const wat of ['fullscreenchange', 'webkitfullscreenchange']) document.addEventListener(wat, toon);
  vol.hidden = false;
}

// --- ?meet=1: getallen in een hoek, om van een echte telefoon over te typen.
if (new URLSearchParams(location.search).get('meet') === '1') {
  const vak = document.createElement('pre');
  vak.style.cssText = 'position:fixed;left:4px;top:62px;margin:0;padding:4px 6px;z-index:9;font:11px/1.35 monospace;color:#fff;background:#4b3f52cc;pointer-events:none;white-space:pre';
  document.body.appendChild(vak);
  const MB = (n) => (n / 1048576).toFixed(0) + ' MB', s = (ms) => (ms / 1000).toFixed(1) + ' s';
  let geheugen = 'telt...', oorMs = 0;
  const weeg = async () => {
    try {
      if (crossOriginIsolated && performance.measureUserAgentSpecificMemory) geheugen = MB((await performance.measureUserAgentSpecificMemory()).bytes);
      else if (performance.memory) geheugen = MB(performance.memory.usedJSHeapSize) + ' (alleen js)';
    } catch { /* deze browser zegt het niet */ }
  };
  weeg(); setInterval(weeg, 15000);
  setInterval(() => {
    const L = window.leesSchil, c = document.getElementById('canvas');
    let t = null;
    try { t = window.LeesBrug.stand(); } catch { /* Godot draait nog niet */ }
    if (!oorMs && t?.oor?.nu === 'klaar') oorMs = performance.now();
    const m = L.meting, b = t?.beeld_ms;
    vak.textContent = [`titel    ${L.tijden.begonnen ? s(L.tijden.begonnen) : '...'}`,
      `oor      ${oorMs ? `${s(oorMs)}, ${t.oor.draden} draden` : t?.oor?.nu ?? '...'}`,
      `beeld    ${b?.p95 ? `${b.midden.toFixed(0)} ms, p95 ${b.p95.toFixed(0)}` : '...'}`,
      `zin      ${m ? `${(m.rekenMs / 1000 / m.audioS).toFixed(2)} x echt, slot ${m.slotMs?.toFixed(0) ?? '?'} ms` : 'nog geen'}`,
      `geheugen ${geheugen}`, `canvas   ${c.width} x ${c.height} op ${innerWidth} x ${innerHeight} @${devicePixelRatio.toFixed(2)}`].join('\n');
  }, 1000);
}
