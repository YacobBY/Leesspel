#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// PROEF op de service worker: een nieuwe versie van het spel, met en zonder goede lijn.
//   gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/versie.js --map tmp/x/web
// Maakt van de export een tweede versie (andere index.pck, andere index.html) en kijkt:
//   1. de lijn valt weg terwijl de nieuwe versie binnenkomt: het spel start gewoon, met de oude; ook daarna zonder internet
//   2. de lijn is er weer: de nieuwe versie komt, een keer herladen, en de oude bestanden zijn weg; ook die werkt zonder internet
//      en ook wat een oude versie bewaarde en deze niet meer kent (de ingesproken zinnen per plek) is dan van het toestel; van de kleren komt alleen
//      het pakket mee van een dier waar dit kind mee speelt
//   3. pakketten (spel/pakketten.json), met de proefaflevering, of in een gewone export met het tweede verhaal: de lijn valt halverwege weg en het lukt toch; daarna werkt het verhaal zonder internet;
//      zonder internet blijft een verhaal dat er niet ligt dicht; staat er op de server al een nieuwer pakket, dan wordt het niet gebruikt
//   4. de server geeft onder de nieuwe naam nog het oude bestand: dat wordt niet bewaard
'use strict';
const fs = require('fs'), path = require('path'), zlib = require('zlib'), { createHash } = require('crypto');
const { start, wacht, uitPakket, naarVerhaal } = require('./besturing.js');
const argv = process.argv.slice(2), i = argv.indexOf('--map');
const EEN = path.resolve(i < 0 ? path.join(__dirname, '../../tmp/spel/debug') : argv[i + 1]), TWEE = EEN + '-versie2';
const er = JSON.parse(uitPakket(EEN).get('verhaal/index.json')()).afleveringen, LATER = fs.existsSync(path.join(EEN, 'p-proef2.pck.gz')) ? 'proef2' : er.find((a) => a.af && a.nummer > 1)?.id;
if (!LATER) { console.log('VERSIE FOUT: in deze export zit geen later verhaal'); process.exit(2); }
const som = (f) => createHash('sha256').update(fs.readFileSync(f)).digest('hex').slice(0, 12);

fs.rmSync(TWEE, { recursive: true, force: true });
fs.cpSync(EEN, TWEE, { recursive: true });
const oud = som(path.join(EEN, 'index.pck')), pas = (f, van, naar) => { const p = path.join(TWEE, f), t = fs.readFileSync(p, 'utf8'); if (!t.includes(van)) throw new Error(`${f} kent ${van} niet`); fs.writeFileSync(p, t.replaceAll(van, naar)); };
fs.appendFileSync(path.join(TWEE, 'index.pck'), Buffer.alloc(16));
const PAK = 'p-dal.pck.gz', oudPak = som(path.join(EEN, PAK));
fs.writeFileSync(path.join(TWEE, PAK), zlib.gzipSync(zlib.gunzipSync(fs.readFileSync(path.join(EEN, PAK))), { level: 3 }));      // dezelfde inhoud, een andere vingerafdruk
const nieuwPak = som(path.join(TWEE, PAK));
const nieuw = som(path.join(TWEE, 'index.pck'));
for (const f of ['bestanden.js', 'index.html']) {
  const was = som(path.join(TWEE, f));
  if (f === 'index.html') pas(f, '</body>', '<!-- versie 2 --></body>'); else { pas(f, oud, nieuw); pas(f, oudPak, nieuwPak); }
  pas('sw.js', was, som(path.join(TWEE, f)));
}
pas('sw.js', oud, nieuw); pas('sw.js', oudPak, nieuwPak);

let mis = 0, laatste = () => '';
const zeg = (goed, wat) => { console.log(`${goed ? 'goed ' : 'FOUT '} ${wat}`); if (!goed) mis++; };
(async () => {
  const spel = await start({ map: EEN, oor: 'nep', vraag: { proef: 1, verhaal: LATER } }), { page, server } = spel; laatste = () => spel.regels.slice(-8).map((r) => r.r).join('\n');
  const kas = () => page.evaluate(async () => (await (await caches.open('leesspel-bestanden')).keys()).map((k) => k.url.split('/').pop())).then((l) => l.filter((u) => u.startsWith('index.pck')).map((u) => u.split('h=')[1]));
  const welke = () => page.evaluate(() => /versie 2/.test(document.documentElement.outerHTML) ? 2 : 1);
  const open = async (ms = 30000) => { await page.goto(spel.adres, { waitUntil: 'commit' }).catch(() => {}); return spel.begonnen(ms).then(() => true, () => false); };
  let stuk = false, vals = false, weg = false, ander = false, half = 0;                       // op de server zelf: ook wat de service worker vraagt gaat erlangs
  server.srv.grijp = (vraag, uit) => {
    if (weg || (stuk && /index\.pck/.test(vraag.url))) { uit.destroy(); return true; }
    if (ander && vraag.url.includes(PAK)) { fs.createReadStream(path.join(TWEE, PAK)).pipe(uit); return true; }
    if (half > 0 && vraag.url.includes(PAK)) { half--; const heel = fs.readFileSync(path.join(EEN, PAK)); uit.writeHead(200, { 'content-length': heel.length }); uit.write(heel.subarray(0, heel.length >> 1)); setTimeout(() => uit.destroy(), 200); return true; }
    if (vals && vraag.url.includes(nieuw)) { fs.createReadStream(path.join(EEN, 'index.pck')).pipe(uit); return true; }
    return false;
  };
  const zonderNet = (ja) => { weg = ja; server.srv.closeAllConnections(); };
  zeg(await open(), 'versie 1 start');
  for (let k = 0; k < 60 && !(await kas()).includes(oud); k++) await wacht(300);
  zeg((await kas()).includes(oud), 'en staat daarna in de kas');

  // ---- een verhaal dat nog opgehaald moet worden
  const teken = (wil) => spel.tot((s) => s.verhalen?.[LATER] === wil, 8000, `het teken ${wil} bij ${LATER}`).then(() => true, (e) => console.log(e.message));
  zeg(await teken('wolk'), 'een verhaal dat hier nog niet ligt heeft een wolkje');
  zonderNet(true); await spel.ctx.setOffline(true);
  zeg(await teken('geen'), 'en zonder internet een grijs wolkje');
  if ((await spel.stand()).gekozen !== LATER) await spel.tik('afl_' + LATER);
  await wacht(600); await spel.tik('speel'); await wacht(300);
  zeg((await spel.stand()).tekst === 'Zonder internet kan ik dit verhaal niet halen.' && (await spel.stand()).scherm === 'titel', 'zonder internet blijft het dicht, met een rustige zin');
  zonderNet(false); await spel.ctx.setOffline(false);
  zeg(await teken('wolk'), 'is er weer internet, dan is het wolkje weer wit');
  half = 2;
  await wacht(400);
  const inSpel = await naarVerhaal(spel, LATER, { ms: 90000 }).then(() => true, (e) => console.log(e.message));
  zeg(inSpel && half === 0, 'de lijn valt twee keer halverwege weg: het verhaal komt toch binnen, en begint');
  await wacht(2500); zonderNet(true);                              // de opslag van de browser schrijft niet meteen
  zeg(await open(), 'daarna zonder internet: het spel start');
  await spel.tot((s) => s.knoppen.verder, 15000, 'Verder spelen'); await wacht(1500); await spel.tik('verder');
  zeg(await spel.tot((s) => s.scherm === 'wereld', 30000, 'het verhaal gaat verder').then(() => true, (e) => console.log(e.message)), 'en het verhaal uit het pakket gaat verder, zonder internet');
  zonderNet(false);
  // de server heeft al een andere inhoud, de pagina is nog van de oude versie
  await open(); await wacht(1000);
  zeg(await page.evaluate(async (n) => { for (const k of await (await caches.open('leesspel-bestanden')).keys()) if (k.url.includes(n)) await (await caches.open('leesspel-bestanden')).delete(k); return (await fetch(n)).status; }, PAK) === 200, 'het pakket komt opnieuw van het net');
  await page.evaluate(async (n) => { const kas = await caches.open('leesspel-bestanden'); for (const k of await kas.keys()) if (k.url.includes(n)) await kas.delete(k); }, PAK);
  server.srv.map = TWEE;
  zeg(await page.evaluate(async (n) => (await fetch(n)).status, PAK) === 409 && !await page.evaluate(async (n) => (await (await caches.open('leesspel-bestanden')).keys()).some((k) => k.url.includes(n)), PAK), 'heeft de server al een nieuwer pakket, dan wordt het niet gebruikt en niet bewaard');
  server.srv.map = EEN;
  await page.evaluate(async (n) => (await fetch(n)).status, PAK);
  // en hetzelfde door het spel zelf: het moet het antwoord 409 zien, en dan doet "Nog een keer" de pagina opnieuw open
  const vergeet = () => page.evaluate(async (n) => { const kas = await caches.open('leesspel-bestanden'); for (const k of await kas.keys()) if (k.url.includes(n)) await kas.delete(k); }, PAK);
  await vergeet(); ander = true; await open(); await spel.tik('verder');
  zeg(await spel.tot((s) => s.knoppen.nogeens, 9000, 'Nog een keer').then(() => true, (e) => console.log(e.message)) && (!spel.regels.some((r) => /^\[proef\] pakket \S+ (open|niet)/.test(r.r)) || spel.regels.some((r) => r.r.includes(`${PAK.split('.')[0]} niet gelukt (409)`))), 'het spel zelf ziet dat er iets nieuwers staat, en zegt het meteen');
  ander = false; const n0 = spel.regels.length; await spel.tik('nogeens');
  for (let k = 0; k < 60 && !spel.regels.slice(n0).some((r) => /spel staat/.test(r.r)); k++) await wacht(300);
  await wacht(1500); await spel.tik('verder').catch(() => {});
  zeg(await spel.tot((s) => s.scherm === 'wereld', 30000, 'na het herladen verder').then(() => true, (e) => console.log(e.message)), '"Nog een keer" doet de pagina opnieuw open, en dan gaat het verhaal verder');
  await wacht(500);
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
  zeg(await heeft(`${PAK}?h=${nieuwPak}`) && !await heeft(oudPak), 'het pakket dat hier al lag is mee vernieuwd');
  zeg(!await heeft('h=oud') && await heeft('kleren-hond') && !await heeft('kleren-poes'), 'de kleren van zijn eigen dier zijn ververst, die van een ander blijven weg');
  zonderNet(true);
  zeg(await open() && await welke() === 2, 'en die start ook zonder internet');
  await Promise.race([spel.sluit(), wacht(3000)]);
  fs.rmSync(TWEE, { recursive: true, force: true });
  console.log(mis ? `VERSIE FOUT: ${mis}` : 'VERSIE GOED');
  process.exit(mis ? 1 : 0);
})().catch((e) => { console.error(e.message, laatste()); process.exit(2); });
