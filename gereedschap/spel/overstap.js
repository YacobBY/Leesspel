#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// PROEF: een kind is halverwege een verhaal in de uitgave die nu online staat, en dan komt deze. Speelt in de oude een stuk, zet dan op dezelfde
// plek de nieuwe neer, en speelt daarin hetzelfde verhaal uit. Ook: is de opslag van het toestel opgeruimd, en start het daarna zonder internet?
//   git clone --depth 1 -b gh-pages <adres van de repo> tmp/x/gh
//   node gereedschap/spel/overstap.js --oud tmp/x/gh/spel --map tmp/x/web
// Opties: --verhaal aflevering2 (een ander verhaal dan het eerste; verhuisde het naar andere plekken, `wereld.verhuisd`, dan hoort het kind op de nieuwe te staan)
//         --zinnen 6 (zoveel zinnen in de oude; 0 = nog geen verhaal)   --lot dader:bol,meel:ruil   --mic (op dit toestel mocht de microfoon nog nooit: Komma vraagt het dan)
//         --tikte (het kind koos daar "Ik tik": in deze is het een keer weer voorlezen)   --uit FOTOMAP   --stil
// Laatste regel: OVERSTAP GOED of OVERSTAP FOUT. versie.js proeft een lijn die wegvalt tijdens het ophalen van een nieuwe versie.
'use strict';
const fs = require('fs'), path = require('path');
const { start, wacht } = require('./besturing.js'), { Speler, gegevens, puzzels } = require('./speler.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; }, vlag = (n) => argv.includes('--' + n);
const OUD = path.resolve(opt('oud', '')), NIEUW = path.resolve(opt('map', path.join(__dirname, '../../tmp/spel/gewoon'))), uit = opt('uit') && path.resolve(opt('uit')), zinnen = +opt('zinnen', 6), verhaal = opt('verhaal', 'aflevering1');
let mis = 0;
const zeg = (goed, wat, bij = '') => { console.log(`${goed ? 'goed ' : 'FOUT '} ${wat}${bij === '' ? '' : '  ' + bij}`); if (!goed) mis++; };

(async () => {
  if (uit) fs.mkdirSync(uit, { recursive: true });
  const P = await puzzels(), was = gegevens(OUD, false, verhaal), nu = gegevens(NIEUW, false, verhaal), wil = Object.fromEntries(opt('lot', verhaal === 'aflevering1' ? 'dader:bol' : '').split(',').filter((p) => p).map((p) => p.split(':')));
  const lot = P.lotingen(was.afl).find((l) => Object.entries(wil).every(([k, w]) => l[k] === w));
  // een loting kan ook gaan over wat er in een eerder verhaal gebeurde ("dal.dader" in 6): dat vraag je met `dal`, zoals speler.js
  const gekozen = (dal) => Object.entries(lot).filter(([k, w]) => w && k.startsWith('dal.') === dal).map(([k, w]) => `${dal ? k.slice(4) : k}:${w}`).join(',');
  let log = [];
  const spel = await start({ map: OUD, oor: 'nep', gzip: true, kas: 600, serverlog: (r) => log.push(r),
    vraag: { proef: 1, stil: 1, rust: 1, lot: gekozen(false), ...(gekozen(true) && { dal: gekozen(true) }), ...(verhaal === 'aflevering1' ? {} : { verhaal, klaar: 'aflevering1' }), ...(vlag('mic') ? { mic: 'ja' } : {}) } }), { page, server } = spel;
  /** Welke uitgave draait hier? De lijst met grote bestanden komt uit de opslag van de versie die aan de beurt is. */
  const lijst = (map) => fs.readFileSync(path.join(map, 'bestanden.js'), 'utf8');
  const welke = async () => { const t = await page.evaluate(async () => (await fetch('bestanden.js')).text()); return t === lijst(NIEUW) ? 'nieuw' : t === lijst(OUD) ? 'oud' : '?'; };
  const kas = () => page.evaluate(async () => (await (await caches.open('leesspel-bestanden')).keys()).map((k) => k.url.split('/').pop().split('?')[0]).sort());
  const foto = (n) => uit && spel.foto(path.join(uit, n + '.jpg'));
  const speel = async (g, run, lot_) => {
    const sp = new Speler({ spel, afl: g.afl, P, lot: lot_, plekken: g.plekken, run: { oor: 'nep', tikken: vlag('tikte') && run.naam === 'oud', nr: 0, traag: 1, ...run }, uit: null, gezien: new Set() });
    sp.maat = [360, 780]; sp.gezet = true;
    return sp.speel();
  };
  await spel.open(); await spel.begonnen();
  zeg(await welke() === 'oud', 'de uitgave die nu online staat start');
  if (zinnen) {
    const u = await speel(was, { naam: 'oud', hoever: zinnen }, lot);
    zeg(u.uitkomst === 'goed', `daar ${u.geteld.zinnen} zinnen gespeeld`, u.reden);
  }
  const voor = (await spel.stand()).verhaal, daar = (await spel.stand()).plek, om = nu.afl.wereld.verhuisd || {}, plek = nu.afl.wereld.plekken.includes(daar) ? daar : om[daar] ?? om['*'] ?? daar;
  if (zinnen) for (const l of nu.afl.lotingen) if (voor.lot[l.id] && !l.uit.includes(voor.lot[l.id]) && l.uit.includes(om[voor.lot[l.id]])) voor.lot[l.id] = om[voor.lot[l.id]];
  await foto('oud'); await wacht(2500);                     // de opslag van de browser, en de grote bestanden
  server.srv.map = NIEUW; log = [];
  const adres = new URL(spel.adres); adres.searchParams.delete('lot');      // de gekozen loting hoorde bij de oude; de nieuwe kan andere waarden hebben
  let keer = 0;
  do { keer++; await page.goto(adres.href, { waitUntil: 'commit' }); await spel.begonnen(); } while (await welke() !== 'nieuw' && keer < 4 && !await wacht(4000));
  zeg(await welke() === 'nieuw', `de nieuwe uitgave is er na ${keer} keer openen`, `${(log.reduce((a, r) => a + r.bytes, 0) / 1048576).toFixed(1)} MB opgehaald`);
  await foto('nieuw-titel');
  const t = await spel.stand();
  if (!zinnen) zeg(!!t.knoppen.speel && !t.knoppen.verder, 'nog geen verhaal: Speel');
  else {
    zeg(!!t.knoppen.verder, 'het halve verhaal is er nog: Verder spelen');
    await spel.tik('verder');
    let luister = 0, s = await spel.tot((q) => q.scherm === 'wereld' && !q.wisselt || q.scherm === 'intro' || q.blad && q.blad !== 'ophalen', 60000, 'het verhaal gaat verder');
    if (s.blad === 'luister') { await wacht(600); await spel.tik('luister'); s = await spel.tot((q) => q.scherm === 'wereld' && !q.wisselt, 20000, 'de microfoon mag, het verhaal gaat verder'); luister = 1; }
    zeg(s.scherm === 'wereld', 'zonder film', `${s.scherm} ${s.blad}`);
    const kwijt = [...voor.vlaggen.filter((x) => !s.verhaal.vlaggen.includes(x)), ...voor.tas.filter((x) => !s.verhaal.tas.includes(x))], anders = Object.keys(voor.lot).filter((k) => voor.lot[k] !== s.verhaal.lot[k]);
    zeg(!kwijt.length && !anders.length && (s.plek === plek || s.plek === nu.afl.wereld.start.plek), `met dezelfde vlaggen, spullen en loting, ${plek === daar ? 'op dezelfde plek' : `van ${daar} naar ${s.plek}`}`, [...kwijt, ...anders, s.plek === plek ? '' : `${s.plek}, was ${plek}`].filter(Boolean).join(' '));
    const nieuwe = Object.keys(s.verhaal.lot).filter((k) => !(k in voor.lot) && s.verhaal.lot[k]);
    if (nieuwe.length) console.log('      loting die er in de oude nog niet was: ' + nieuwe.map((k) => `${k}=${s.verhaal.lot[k]}`));
    await foto('nieuw-verder');
    const u = await speel(nu, { naam: 'nieuw' }, s.verhaal.lot);
    zeg(u.uitkomst === 'goed', `en daarin uitgespeeld, nog ${u.geteld.zinnen} zinnen`, u.reden);
    for (const m of u.meldingen) console.log(`      ${m.ernst}: ${m.tekst}`);
    if (vlag('mic')) zeg(luister === (vlag('tikte') ? 1 : 0), 'Komma vroeg alleen of hij mag luisteren als dat nog niet mocht');
    await foto('nieuw-einde');
  }
  const k = await kas(), hoort = [...Object.keys(JSON.parse(lijst(NIEUW).match(/GROOT = (\{[\s\S]*?\});/)[1])).filter((n) => !n.startsWith('kleren-'))];
  zeg(!k.some((n) => n.startsWith('stemmen-')) && hoort.every((n) => k.includes(n)), 'de oude bestanden zijn van het toestel, de nieuwe staan er', hoort.filter((n) => !k.includes(n)).join(' '));
  await wacht(1500); await spel.netWeg();
  await page.goto(adres.href, { waitUntil: 'commit' }).catch(() => {});
  zeg(await spel.begonnen(40000).then(() => true, () => false) && await welke() === 'nieuw', 'zonder internet start de nieuwe uitgave ook');
  const f = [...new Set(spel.fouten)].filter((x) => !/^\s|^WARNING|ERR_CONNECTION_REFUSED/.test(x));
  zeg(!f.length, 'geen fouten in de console', f.slice(0, 3).join(' | '));
  await Promise.race([spel.sluit(), wacht(3000)]);
  console.log(mis ? `OVERSTAP FOUT: ${mis}` : 'OVERSTAP GOED'); process.exit(mis ? 1 : 0);
})().catch((e) => { console.log('OVERSTAP FOUT: ' + e.stack.slice(0, 900)); process.exit(2); });
