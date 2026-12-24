// SPDX-License-Identifier: GPL-3.0-or-later
// Zet op elk antwoord de twee koppen waarmee de browser met meerdere draden mag rekenen
// (cross-origin isolation).  Nodig op GitHub Pages, dat zelf geen koppen kan zetten.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (e) => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', (e) => {
  const vraag = e.request;
  if (vraag.cache === 'only-if-cached' && vraag.mode !== 'same-origin') return;
  e.respondWith(fetch(vraag).then((antwoord) => {
    if (antwoord.status === 0) return antwoord;
    const koppen = new Headers(antwoord.headers);
    koppen.set('Cross-Origin-Opener-Policy', 'same-origin');
    koppen.set('Cross-Origin-Embedder-Policy', 'credentialless');
    return new Response(antwoord.body, { status: antwoord.status, statusText: antwoord.statusText, headers: koppen });
  }));
});
