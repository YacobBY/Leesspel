// SPDX-License-Identifier: GPL-3.0-or-later
// De ene service worker van het leesspel.  Hij doet drie dingen:
//  1. de twee koppen (COOP/COEP) op de pagina en op werkers, want GitHub Pages kan ze niet zetten en
//     tinyasr heeft SharedArrayBuffer nodig om met meer draden te rekenen;
//  2. de kleine bestanden bewaren, zodat het spel zonder internet start;
//  3. een nieuwe versie klaarzetten, helemaal: ook de grote bestanden. Pas als alles er is gaat hij in, bij het openen van
//     het spel ('wissel' van waker.js, of vanzelf als er geen pagina meer openstaat). Valt de lijn intussen weg, dan blijft
//     de oude versie werken, ook zonder internet; wat al binnen was wordt de volgende keer niet opnieuw opgehaald.
// De allereerste keer haalt de pagina de grote bestanden zelf (waker.js), met de voortgang in beeld. Het spraakmodel is van het oor.
// Van een nieuwe versie komen ook de pakketten mee die al op dit toestel lagen: half oud en half nieuw bestaat niet.
// gereedschap/spel/export.sh vult de lijsten in.  Verander je één bestand, dan verandert dit bestand mee en
// ziet de browser een nieuwe versie.
const KLEIN = /*KLEIN*/{};
const GROOT = /*GROOT*/{};
const LOS = /*LOS*/{};                                               // de pakketten (spel/pakketten.json): pas als het spel erom vraagt
const MATEN = /*MATEN*/{};                                           // bytes per bestand, uitgepakt zoals fetch() ze geeft
const KAS = 'leesspel-bestanden';
const MAP = new URL(self.registration.scope).pathname;
const url = (naam, hash) => `${MAP}${naam}?h=${hash}`;

/** Wat er bij het installeren binnenkomt, voor de laadbalk van de pagina (waker.js). */
let binnen = 0, teGaan = 0, gemeld = 0;
function tel(n) {
  binnen += n;
  if (Date.now() - gemeld < 120 && binnen < teGaan) return;
  gemeld = Date.now();
  self.clients.matchAll({ includeUncontrolled: true, type: 'window' }).then((l) => l.forEach((c) => c.postMessage({ soort: 'versie', binnen, totaal: teGaan }))).catch(() => {});
}
const geteld = (a) => (self.TransformStream && a.body
  ? new Response(a.body.pipeThrough(new TransformStream({ transform(stuk, door) { tel(stuk.length); door.enqueue(stuk); } })), a) : a);

/** Haalt een bestand op en bewaart het, als het er nog niet is. Alleen met de goede inhoud: vlak na een uitgave geeft een
 *  server soms nog even het oude bestand, en dat zou hier voorgoed onder de nieuwe naam blijven staan. */
async function haal(kas, naam, hash) {
  if (await kas.match(url(naam, hash))) return;
  let a = await fetch(url(naam, hash), { cache: 'no-store' });       // nooit een oude kopie uit de gewone cache
  if (!a.ok) throw new Error(`${naam}: ${a.status}`);
  a = geteld(a);
  const som = new Uint8Array(await crypto.subtle.digest('SHA-256', await a.clone().arrayBuffer()));
  if (![...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(hash)) throw new Error(`${naam}: andere inhoud`);
  await kas.put(url(naam, hash), a);
}

self.addEventListener('install', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS), eerste = !self.registration.active, heb = (await kas.keys()).map((k) => k.url), lag = (n) => heb.some((u) => u.includes('/' + n + '?'));
  const moet = { ...KLEIN, ...(eerste ? {} : { ...GROOT, ...Object.fromEntries(Object.entries(LOS).filter(([n]) => lag(n))) }) };
  for (const [n, h] of Object.entries(moet)) if (!heb.some((u) => u.endsWith(`/${n}?h=${h}`))) teGaan += MATEN[n] || 0;
  await Promise.all(Object.entries(KLEIN).map(([naam, hash]) => haal(kas, naam, hash)));
  if (eerste) await self.skipWaiting();                              // de allereerste keer: meteen aan het werk
  else {
    for (const [naam, hash] of Object.entries(GROOT)) await haal(kas, naam, hash);
    for (const [naam, hash] of Object.entries(LOS)) if (lag(naam)) await haal(kas, naam, hash);      // alleen wat dit toestel al eens ophaalde
  }
})()));

self.addEventListener('activate', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS);
  const houden = new Set(Object.entries({ ...KLEIN, ...GROOT, ...LOS }).map(([n, h]) => new URL(url(n, h), location.href).href));
  await Promise.all((await kas.keys()).filter((k) => !houden.has(k.url)).map((k) => kas.delete(k)));
  await self.clients.claim();
})()));

self.addEventListener('message', (e) => {
  if (e.data === 'wissel') self.skipWaiting();
  if (e.data === 'claim') e.waitUntil(self.clients.claim());
});

function metKoppen(a) {
  const koppen = new Headers(a.headers);
  koppen.set('Cross-Origin-Opener-Policy', 'same-origin');
  koppen.set('Cross-Origin-Embedder-Policy', 'require-corp');
  return new Response(a.body, { status: a.status, statusText: a.statusText, headers: koppen });
}

self.addEventListener('fetch', (e) => {
  const v = e.request, u = new URL(v.url);
  if (v.method !== 'GET' || u.origin !== location.origin || !u.pathname.startsWith(MAP)) return;
  const naam = u.pathname.slice(MAP.length) || 'index.html';
  if (!(naam in KLEIN)) return;                                      // groot of onbekend: rechtstreeks van het net
  e.respondWith((async () => {
    const ligt = await (await caches.open(KAS)).match(url(naam, KLEIN[naam]));
    return metKoppen(ligt || await fetch(v));
  })());
});
