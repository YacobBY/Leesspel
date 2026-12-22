// SPDX-License-Identifier: GPL-3.0-or-later
// De ene service worker van het leesspel.  Hij doet drie dingen:
//  1. de twee koppen (COOP/COEP) op de pagina en op werkers, want GitHub Pages kan ze niet zetten en
//     tinyasr heeft SharedArrayBuffer nodig om met meer draden te rekenen;
//  2. de kleine bestanden bewaren, zodat het spel zonder internet start;
//  3. een nieuwe versie klaarzetten, die pas ingaat als de pagina 'wissel' zegt (waker.js).
// De grote bestanden (Godot, het spraakmodel) laat hij met rust: die beheert de pagina zelf.
// gereedschap/spel/export.sh vult de lijsten in.  Verander je één bestand, dan verandert dit bestand mee en
// ziet de browser een nieuwe versie.
const KLEIN = /*KLEIN*/{};
const GROOT = /*GROOT*/{};
const KAS = 'leesspel-bestanden';
const MAP = new URL(self.registration.scope).pathname;
const url = (naam, hash) => `${MAP}${naam}?h=${hash}`;

self.addEventListener('install', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS);
  await Promise.all(Object.entries(KLEIN).map(async ([naam, hash]) => {
    if (await kas.match(url(naam, hash))) return;
    const a = await fetch(url(naam, hash), { cache: 'no-store' });   // nooit een oude kopie uit de gewone cache
    if (!a.ok) throw new Error(`${naam}: ${a.status}`);
    await kas.put(url(naam, hash), a);
  }));
  if (!self.registration.active) await self.skipWaiting();          // de allereerste keer: meteen aan het werk
})()));

self.addEventListener('activate', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS);
  const houden = new Set(Object.entries({ ...KLEIN, ...GROOT }).map(([n, h]) => new URL(url(n, h), location.href).href));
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
