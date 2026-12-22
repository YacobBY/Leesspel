#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// PROEF op de service worker: een nieuwe versie van het spel, met en zonder goede lijn.
//   gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/versie.js --map tmp/x/web
// Maakt van de export een tweede versie (andere index.pck, andere index.html) en kijkt:
//   1. de lijn valt weg terwijl de nieuwe versie binnenkomt: het spel start gewoon, met de oude; ook daarna zonder internet
//   2. de lijn is er weer: de nieuwe versie komt, een keer herladen, en de oude bestanden zijn weg; ook die werkt zonder internet
//      en ook wat een oude versie bewaarde en deze niet meer kent (de ingesproken zinnen per plek) is dan van het toestel; van de kleren komt alleen
//      het pakket mee van een dier waar dit kind mee speelt
//   3. de server geeft onder de nieuwe naam nog het oude bestand: dat wordt niet bewaard
'use strict';
const fs = require('fs'), path = require('path'), { createHash } = require('crypto');
const { start, wacht } = require('./besturing.js');
const argv = process.argv.slice(2), i = argv.indexOf('--map');
const EEN = path.resolve(i < 0 ? path.join(__dirname, '../../tmp/spel/debug') : argv[i + 1]), TWEE = EEN + '-versie2';
const som = (f) => createHash('sha256').update(fs.readFileSync(f)).digest('hex').slice(0, 12);

fs.rmSync(TWEE, { recursive: true, force: true });
fs.cpSync(EEN, TWEE, { recursive: true });
const oud = som(path.join(EEN, 'index.pck')), pas = (f, van, naar) => { const p = path.join(TWEE, f), t = fs.readFileSync(p, 'utf8'); if (!t.includes(van)) throw new Error(`${f} kent ${van} niet`); fs.writeFileSync(p, t.replaceAll(van, naar)); };
fs.appendFileSync(path.join(TWEE, 'index.pck'), Buffer.alloc(16));
const nieuw = som(path.join(TWEE, 'index.pck'));
for (const f of ['bestanden.js', 'index.html']) {
  const was = som(path.join(TWEE, f));
  if (f === 'index.html') pas(f, '</body>', '<!-- versie 2 --></body>'); else pas(f, oud, nieuw);
  pas('sw.js', was, som(path.join(TWEE, f)));
}
pas('sw.js', oud, nieuw);

let mis = 0;
const zeg = (goed, wat) => { console.log(`${goed ? 'goed ' : 'FOUT '} ${wat}`); if (!goed) mis++; };
(async () => {
  const spel = await start({ map: EEN, oor: 'geen' }), { page, server } = spel;
  const kas = () => page.evaluate(async () => (await (await caches.open('leesspel-bestanden')).keys()).map((k) => k.url.split('/').pop())).then((l) => l.filter((u) => u.startsWith('index.pck')).map((u) => u.split('h=')[1]));
  const welke = () => page.evaluate(() => /versie 2/.test(document.documentElement.outerHTML) ? 2 : 1);
  const open = async (ms = 30000) => { await page.goto(spel.adres, { waitUntil: 'commit' }).catch(() => {}); return spel.begonnen(ms).then(() => true, () => false); };
  let stuk = false, vals = false, weg = false;                       // op de server zelf: ook wat de service worker vraagt gaat erlangs
  server.srv.grijp = (vraag, uit) => {
    if (weg || (stuk && /index\.pck/.test(vraag.url))) { uit.destroy(); return true; }
    if (vals && vraag.url.includes(nieuw)) { fs.createReadStream(path.join(EEN, 'index.pck')).pipe(uit); return true; }
    return false;
  };
  const zonderNet = (ja) => { weg = ja; server.srv.closeAllConnections(); };
  zeg(await open(), 'versie 1 start');
  for (let k = 0; k < 60 && !(await kas()).includes(oud); k++) await wacht(300);
  zeg((await kas()).includes(oud), 'en staat daarna in de kas');
  const OUD = 'stemmen-aflevering1-haven.pck.gz', heeft = (naam) => page.evaluate(async (n) => (await (await caches.open('leesspel-bestanden')).keys()).some((k) => k.url.includes(n)), naam);
  for (const naam of [OUD, 'kleren-hond.pck.gz']) await page.evaluate(async (n) => (await caches.open('leesspel-bestanden')).put(new URL(n + '?h=oud', location.href).href, new Response('oud')), naam);
  server.srv.map = TWEE;
  stuk = true;
  const t0 = Date.now();
  zeg(await open() && await welke() === 1, `de lijn valt weg bij de nieuwe versie: de oude start (${((Date.now() - t0) / 1000).toFixed(1)} s)`);
  zeg((await kas()).includes(oud), 'de oude staat nog heel in de kas');
  zonderNet(true);
  zeg(await open() && await welke() === 1, 'daarna zonder internet: de oude start');
  zonderNet(false);
  stuk = false; vals = true;
  zeg(await open() && await welke() === 1, 'de server geeft nog het oude bestand: de oude start');
  await wacht(1500);
  zeg(!(await kas()).includes(nieuw), 'en dat bestand is niet onder de nieuwe naam bewaard');
  vals = false;
  await open();
  for (let k = 0; k < 20 && !(await kas()).includes(nieuw); k++) await wacht(500);
  zeg(await open() && await welke() === 2, 'de lijn is er weer: de nieuwe versie start');
  await wacht(500);
  zeg(String(await kas()) === nieuw, `alleen de nieuwe staat nog in de kas (${await kas()})`);
  zeg(!await heeft(OUD) && await heeft('woorden-'), 'de oude stemmen zijn opgeruimd, de losse woorden staan er');
  zeg(!await heeft('h=oud') && await heeft('kleren-hond') && !await heeft('kleren-poes'), 'de kleren van zijn eigen dier zijn ververst, die van een ander blijven weg');
  zonderNet(true);
  zeg(await open() && await welke() === 2, 'en die start ook zonder internet');
  await Promise.race([spel.sluit(), wacht(3000)]);
  fs.rmSync(TWEE, { recursive: true, force: true });
  console.log(mis ? `VERSIE FOUT: ${mis}` : 'VERSIE GOED');
  process.exit(mis ? 1 : 0);
})().catch((e) => { console.error(e.message); process.exit(2); });
