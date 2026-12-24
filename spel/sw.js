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
const KLEIN = {
 "Knopletter.ttf": "8019a6e3198a",
 "Leesletter.ttf": "e554147252aa",
 "bestanden.js": "3e7f106401b5",
 "bewaar.js": "f7b4137b57ef",
 "brug.js": "7040078bda22",
 "icoon-128.png": "0334713f388b",
 "icoon-192.png": "f939680bc527",
 "icoon-512.png": "cb03852e931f",
 "icoon-komma.png": "2086f3747465",
 "icoon-rond-512.png": "0b706f3144d4",
 "icoon.svg": "55e569e2b07b",
 "index.audio.position.worklet.js": "be33985bc716",
 "index.audio.worklet.js": "5b476a9c9ce6",
 "index.html": "ac46c054ae18",
 "index.js": "9a877f4a2f7f",
 "letterwind.js": "0414dfc4ff33",
 "licenties/Dierengeluiden.txt": "1e091b5e36dd",
 "licenties/GPL-3.0.txt": "3972dc9744f6",
 "licenties/Godot-MIT.txt": "b0435e3b3e4e",
 "licenties/OFL-Leesletter.txt": "854a86b0716d",
 "licenties/OFL-Nunito.txt": "580df76c95a1",
 "manifest.json": "afcb4b4338b1",
 "nep-oor.js": "0d4cb99f25d0",
 "oor/BRON.txt": "1b27d011cde9",
 "oor/bestanden.js": "e272e34a335e",
 "oor/beurt.js": "0cc610046e4d",
 "oor/microfoon.js": "c43aa297da28",
 "oor/omreken.js": "b9c954ca08ec",
 "oor/oor.js": "056d17a4830f",
 "oor/opname-worklet.js": "f7accc5ae498",
 "oor/tinyasr-werker.js": "cde54b756c28",
 "oor/volg.js": "885c45085ce8",
 "toestel.js": "3d118f0f5565",
 "waker.js": "6d00ba481e1f"
};
const GROOT = {
 "index.wasm": "8aaa40f5e568",
 "index.pck": "97175f790642"
};
const LOS = {
 "kleren-hond.pck.gz": "cafec7660ff8",
 "kleren-konijn.pck.gz": "121864e5bfd5",
 "kleren-muis.pck.gz": "7554faee6339",
 "kleren-poes.pck.gz": "7c03725c22b8",
 "kleren-vos.pck.gz": "11879bf691fa",
 "p-afl2.pck.gz": "c3970c231a05",
 "p-afl3.pck.gz": "567c7e5b1dba",
 "p-afl4.pck.gz": "8a3efd8fd0ee",
 "p-afl5.pck.gz": "521a1fbbc2c4",
 "p-afl6.pck.gz": "2a29593d922d",
 "p-dal.pck.gz": "82e981b85709",
 "p-herfst.pck.gz": "82be8fed606e",
 "p-lente.pck.gz": "e98c4fb8e771",
 "p-spelletjes.pck.gz": "5ed9a72e1d70",
 "p-winter.pck.gz": "78a3a01573de",
 "stem-aflevering1-bakkerij.pck.gz": "89a698553b60",
 "stem-aflevering1-begin.pck.gz": "e134a9a0eafb",
 "stem-aflevering1-bijenwei.pck.gz": "9cd68a1e199a",
 "stem-aflevering1-boomhut.pck.gz": "d5757d950d81",
 "stem-aflevering1-bosrand.pck.gz": "23a863f3a619",
 "stem-aflevering1-grot.pck.gz": "6a509c73d05a",
 "stem-aflevering1-haven.pck.gz": "e9ce33b0a07c",
 "stem-aflevering1-holleboom.pck.gz": "783c96476db1",
 "stem-aflevering1-kermis.pck.gz": "83256fa495fa",
 "stem-aflevering1-moestuin.pck.gz": "2d105d47b2fc",
 "stem-aflevering1-molen.pck.gz": "c8a0928d58e2",
 "stem-aflevering1-molenbinnen.pck.gz": "b06d5b8dbe40",
 "stem-aflevering1-onderweg.pck.gz": "a0de6335beaa",
 "stem-aflevering1-openplek.pck.gz": "38a4746d9232",
 "stem-aflevering1-post.pck.gz": "a62489986ced",
 "stem-aflevering1-strand.pck.gz": "eb680b606a82",
 "stem-aflevering1-vijver.pck.gz": "2af30b22a45c",
 "stem-aflevering1-vuurtoren.pck.gz": "24dafe3d87b7",
 "stem-aflevering1-zolder.pck.gz": "a1383e97afb7",
 "stem-aflevering2-begin.pck.gz": "105e0c30c488",
 "stem-aflevering2-boomhut.pck.gz": "2a0ec25f03eb",
 "stem-aflevering2-boomhut_lijn.pck.gz": "b58dd7a39328",
 "stem-aflevering2-haven_kade.pck.gz": "abea51f197a3",
 "stem-aflevering2-loc.pck.gz": "0f6460e8b24c",
 "stem-aflevering2-markt_tafel.pck.gz": "cdf56579fb8f",
 "stem-aflevering2-onderweg.pck.gz": "ba0fbd451f7b",
 "stem-aflevering2-station.pck.gz": "beeb3e3b221d",
 "stem-aflevering2-tent.pck.gz": "d0e3ff64e6ea",
 "stem-aflevering2-wagon.pck.gz": "f50b0f724ac6",
 "stem-aflevering3-bakkerij_winter.pck.gz": "a276c544373e",
 "stem-aflevering3-begin.pck.gz": "494b7fdd6bfd",
 "stem-aflevering3-drakentoren.pck.gz": "7bc6486a238a",
 "stem-aflevering3-holleboom.pck.gz": "a491748c8a2d",
 "stem-aflevering3-markt_kamer.pck.gz": "72e97cc741e5",
 "stem-aflevering3-molenbinnen.pck.gz": "c1f339c7c219",
 "stem-aflevering3-onderweg.pck.gz": "5b3e866ef7f5",
 "stem-aflevering3-ruine.pck.gz": "06b5672a8bd8",
 "stem-aflevering3-sneeuwtop.pck.gz": "f13d94b7b0d7",
 "stem-aflevering3-vlokken.pck.gz": "e5d2bd041385",
 "stem-aflevering3-wagon.pck.gz": "0668ac582ebc",
 "stem-aflevering3-zolder_helling.pck.gz": "53287a410901",
 "stem-aflevering4-begin.pck.gz": "dafe4395584e",
 "stem-aflevering4-koepel.pck.gz": "123492931984",
 "stem-aflevering4-markt_zaal.pck.gz": "1174d6490e24",
 "stem-aflevering4-molen_deken.pck.gz": "c4eee4311043",
 "stem-aflevering4-onderweg.pck.gz": "7b284123937a",
 "stem-aflevering4-ruine_toneel.pck.gz": "6a38fa18ef73",
 "stem-aflevering4-sporenveld.pck.gz": "28fde847fa87",
 "stem-aflevering4-sterrenwacht.pck.gz": "8813b4333bb3",
 "stem-aflevering4-wagon.pck.gz": "cbdf2de2dedd",
 "stem-aflevering4-zonhalte.pck.gz": "21f6b79b7045",
 "stem-aflevering5-begin.pck.gz": "02252c426690",
 "stem-aflevering5-haven_leeg.pck.gz": "70678465dc29",
 "stem-aflevering5-kas_oerwoud.pck.gz": "4e97355af916",
 "stem-aflevering5-markt_papier.pck.gz": "93375c4610e2",
 "stem-aflevering5-moeras.pck.gz": "dc7970fa3c10",
 "stem-aflevering5-onderweg.pck.gz": "8fd32f183340",
 "stem-aflevering5-putbodem.pck.gz": "2d3dcc02a934",
 "stem-aflevering5-wagon.pck.gz": "4e654ba836e4",
 "stem-aflevering5-wolk.pck.gz": "eafda82cf11f",
 "stem-aflevering6-beek.pck.gz": "5483428ce7eb",
 "stem-aflevering6-begin.pck.gz": "d8ccbe933aea",
 "stem-aflevering6-hol.pck.gz": "95fdfebd8750",
 "stem-aflevering6-markt_wit.pck.gz": "c9f0dbc61c1a",
 "stem-aflevering6-molen_feest.pck.gz": "870fc1af34db",
 "stem-aflevering6-onderweg.pck.gz": "97d2ba12f2fa",
 "stem-aflevering6-station_tijd.pck.gz": "9b8ac36359c2",
 "stem-aflevering6-tunnel.pck.gz": "d4e9b966f7dc",
 "stem-aflevering6-viersprong.pck.gz": "1fc5e916c616",
 "stem-aflevering6-wagon.pck.gz": "2e4850112642",
 "stem-hallo.pck.gz": "31238496d69a",
 "taal.pck.gz": "419eedac5655",
 "woorden-aflevering1.pck.gz": "7ee9cb255bdf"
};                                               // de pakketten (spel/pakketten.json): pas als het spel erom vraagt
const MATEN = {
 "Knopletter.ttf": 35496,
 "Leesletter.ttf": 33420,
 "bestanden.js": 8016,
 "bewaar.js": 10456,
 "brug.js": 12239,
 "icoon-128.png": 614,
 "icoon-192.png": 790,
 "icoon-512.png": 2220,
 "icoon-komma.png": 1158,
 "icoon-rond-512.png": 2077,
 "icoon.svg": 10702,
 "index.audio.position.worklet.js": 2973,
 "index.audio.worklet.js": 7298,
 "index.html": 43260,
 "index.js": 250923,
 "letterwind.js": 9962,
 "licenties/Dierengeluiden.txt": 17953,
 "licenties/GPL-3.0.txt": 35149,
 "licenties/Godot-MIT.txt": 1149,
 "licenties/OFL-Leesletter.txt": 4412,
 "licenties/OFL-Nunito.txt": 4385,
 "manifest.json": 566,
 "nep-oor.js": 3176,
 "oor/BRON.txt": 2170,
 "oor/bestanden.js": 1279,
 "oor/beurt.js": 10658,
 "oor/microfoon.js": 6577,
 "oor/omreken.js": 2432,
 "oor/oor.js": 7415,
 "oor/opname-worklet.js": 950,
 "oor/tinyasr-werker.js": 17611,
 "oor/volg.js": 10686,
 "toestel.js": 6073,
 "waker.js": 7850,
 "index.wasm": 18239908,
 "index.pck": 7653120,
 "kleren-hond.pck.gz": 842966,
 "kleren-konijn.pck.gz": 910410,
 "kleren-muis.pck.gz": 1133789,
 "kleren-poes.pck.gz": 872513,
 "kleren-vos.pck.gz": 908034,
 "p-afl2.pck.gz": 1686123,
 "p-afl3.pck.gz": 2041839,
 "p-afl4.pck.gz": 2440043,
 "p-afl5.pck.gz": 3463274,
 "p-afl6.pck.gz": 4165308,
 "p-dal.pck.gz": 2131550,
 "p-herfst.pck.gz": 1639304,
 "p-lente.pck.gz": 1535031,
 "p-spelletjes.pck.gz": 571495,
 "p-winter.pck.gz": 1902402,
 "stem-aflevering1-bakkerij.pck.gz": 808269,
 "stem-aflevering1-begin.pck.gz": 983177,
 "stem-aflevering1-bijenwei.pck.gz": 164999,
 "stem-aflevering1-boomhut.pck.gz": 236604,
 "stem-aflevering1-bosrand.pck.gz": 35068,
 "stem-aflevering1-grot.pck.gz": 404158,
 "stem-aflevering1-haven.pck.gz": 488718,
 "stem-aflevering1-holleboom.pck.gz": 343585,
 "stem-aflevering1-kermis.pck.gz": 342954,
 "stem-aflevering1-moestuin.pck.gz": 651178,
 "stem-aflevering1-molen.pck.gz": 170255,
 "stem-aflevering1-molenbinnen.pck.gz": 155199,
 "stem-aflevering1-onderweg.pck.gz": 2218892,
 "stem-aflevering1-openplek.pck.gz": 43171,
 "stem-aflevering1-post.pck.gz": 336195,
 "stem-aflevering1-strand.pck.gz": 613510,
 "stem-aflevering1-vijver.pck.gz": 15237,
 "stem-aflevering1-vuurtoren.pck.gz": 607798,
 "stem-aflevering1-zolder.pck.gz": 323064,
 "stem-aflevering2-begin.pck.gz": 676083,
 "stem-aflevering2-boomhut.pck.gz": 219173,
 "stem-aflevering2-boomhut_lijn.pck.gz": 483634,
 "stem-aflevering2-haven_kade.pck.gz": 577659,
 "stem-aflevering2-loc.pck.gz": 308629,
 "stem-aflevering2-markt_tafel.pck.gz": 1206621,
 "stem-aflevering2-onderweg.pck.gz": 1637109,
 "stem-aflevering2-station.pck.gz": 947351,
 "stem-aflevering2-tent.pck.gz": 514577,
 "stem-aflevering2-wagon.pck.gz": 947501,
 "stem-aflevering3-bakkerij_winter.pck.gz": 585544,
 "stem-aflevering3-begin.pck.gz": 642384,
 "stem-aflevering3-drakentoren.pck.gz": 217485,
 "stem-aflevering3-holleboom.pck.gz": 60085,
 "stem-aflevering3-markt_kamer.pck.gz": 606046,
 "stem-aflevering3-molenbinnen.pck.gz": 14577,
 "stem-aflevering3-onderweg.pck.gz": 2506278,
 "stem-aflevering3-ruine.pck.gz": 746794,
 "stem-aflevering3-sneeuwtop.pck.gz": 1312424,
 "stem-aflevering3-vlokken.pck.gz": 201260,
 "stem-aflevering3-wagon.pck.gz": 395463,
 "stem-aflevering3-zolder_helling.pck.gz": 240458,
 "stem-aflevering4-begin.pck.gz": 918597,
 "stem-aflevering4-koepel.pck.gz": 316506,
 "stem-aflevering4-markt_zaal.pck.gz": 1513507,
 "stem-aflevering4-molen_deken.pck.gz": 538894,
 "stem-aflevering4-onderweg.pck.gz": 2678444,
 "stem-aflevering4-ruine_toneel.pck.gz": 946742,
 "stem-aflevering4-sporenveld.pck.gz": 920534,
 "stem-aflevering4-sterrenwacht.pck.gz": 261174,
 "stem-aflevering4-wagon.pck.gz": 420950,
 "stem-aflevering4-zonhalte.pck.gz": 103402,
 "stem-aflevering5-begin.pck.gz": 705976,
 "stem-aflevering5-haven_leeg.pck.gz": 709377,
 "stem-aflevering5-kas_oerwoud.pck.gz": 534825,
 "stem-aflevering5-markt_papier.pck.gz": 1175515,
 "stem-aflevering5-moeras.pck.gz": 661049,
 "stem-aflevering5-onderweg.pck.gz": 5289839,
 "stem-aflevering5-putbodem.pck.gz": 106561,
 "stem-aflevering5-wagon.pck.gz": 323352,
 "stem-aflevering5-wolk.pck.gz": 478357,
 "stem-aflevering6-beek.pck.gz": 139234,
 "stem-aflevering6-begin.pck.gz": 887764,
 "stem-aflevering6-hol.pck.gz": 1072074,
 "stem-aflevering6-markt_wit.pck.gz": 2289660,
 "stem-aflevering6-molen_feest.pck.gz": 1120107,
 "stem-aflevering6-onderweg.pck.gz": 6059039,
 "stem-aflevering6-station_tijd.pck.gz": 380320,
 "stem-aflevering6-tunnel.pck.gz": 540537,
 "stem-aflevering6-viersprong.pck.gz": 259634,
 "stem-aflevering6-wagon.pck.gz": 327998,
 "stem-hallo.pck.gz": 15126,
 "taal.pck.gz": 1289173,
 "woorden-aflevering1.pck.gz": 2822937
};                                           // bytes per bestand, uitgepakt zoals fetch() ze geeft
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
