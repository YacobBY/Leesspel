#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Controleert het spel zoals het ECHT online staat, als een kind dat er voor het eerst komt. Een proef op deze pc ziet dat niet: gaat de service
// worker aan, krijgt de pagina de koppen die het oor nodig heeft, komt alles binnen, en start het spel daarna ook zonder internet?
//   node gereedschap/spel/online.js [adres] [--webkit|--firefox] [--foto MAP]        laatste regel: ONLINE GOED of ONLINE FOUT
//   node gereedschap/spel/online.js [adres] --verhaal aflevering2                   een later verhaal, kort: staan zijn pakketten er, is het te kiezen, komt het binnen, en staat de eerste zin er?
// De weg: Speel, "Ja, dat mag!" (als de browser de microfoon nog niet gaf), een dier, de film overslaan, en dan leest een opname (proefzin.flac, een computerstem) de naam van het verhaal
// voor. Het oor moet dat horen zonder dat er iemand op "Ik lees voor" tikt. In WebKit en Firefox kan Playwright geen geluid in de microfoon stoppen, of
// rekent het oor te traag: daar mag de microfoon niet, en moet het verhaal wachten; daarna gaat de proef met het nep-oor verder. Een adres op deze pc mag ook (serveer.js).
'use strict';
const fs = require('fs'), path = require('path');
const { start, wacht, naarVerhaal } = require('./besturing.js');
const argv = process.argv.slice(2), foto = argv.includes('--foto') ? argv[argv.indexOf('--foto') + 1] : null;
const verhaal = argv.includes('--verhaal') ? argv[argv.indexOf('--verhaal') + 1] : null;
const adres = argv.find((a) => !a.startsWith('--') && a !== foto && a !== verhaal) || 'https://yacobby.github.io/Leesspel/spel/';
const soort = argv.includes('--webkit') ? 'webkit' : argv.includes('--firefox') ? 'firefox' : 'chromium', stem = soort === 'chromium';

let fout = 0;
const proef = (naam, goed, bij = '') => { console.log((goed ? 'goed  ' : 'FOUT  ') + naam + (bij !== '' ? '  ' + bij : '')); if (!goed) fout++; };
/** Een later verhaal, zoals een kind het voor het eerst kiest; de naam leest het nep-oor. */
async function later() {
  const spel = await start({ url: adres, browser: soort, oor: 'nep' }), t = () => 'na ' + ((Date.now() - spel.t0) / 1000).toFixed(1) + ' s';
  if (foto) fs.mkdirSync(foto, { recursive: true });
  await spel.open(); await spel.begonnen(240000); proef('het spel staat er', true, t());
  const nodig = JSON.parse(fs.readFileSync(path.join(__dirname, '../../spel/pakketten.json'))).afleveringen[verhaal] || [];
  const mist = await spel.page.evaluate(async (namen) => {
    const { LOS, MATEN } = await import('./bestanden.js'), uit = [];
    for (const n of new Set([...namen.map((x) => x + '.pck.gz'), ...Object.keys(LOS)])) {
      if (!LOS[n]) { uit.push(n + ' staat niet in de lijst van de site'); continue; }
      const a = await fetch(`${n}?h=${LOS[n]}&x=${Date.now()}`, { method: 'HEAD', cache: 'no-store' }).catch(() => ({ status: 'geen antwoord' })), groot = +a.headers?.get('content-length');
      if (a.status !== 200) uit.push(`${n} (${a.status})`); else if (groot && groot !== MATEN[n]) uit.push(`${n} is ${groot} bytes, hoort ${MATEN[n]}`);
    }
    return uit;
  }, nodig);
  proef(mist.length ? 'ER ONTBREEKT EEN PAKKET' : 'alle pakketten staan er', !mist.length, mist.join(', ') || nodig.join(' '));
  const s = await naarVerhaal(spel, verhaal, { ms: mist.length ? 40000 : 240000 }).catch((e) => proef(`${verhaal} kiezen en ophalen`, false, e.message));
  if (s) {
    proef(`${verhaal} is gekozen en binnen`, true, `${s.plek}, ${t()}`);
    const z = await spel.tot((q) => q.scherm === 'wereld' && q.blad && q.tekst, 60000, 'de eerste zin').catch((e) => proef('de eerste zin', false, e.message));
    if (z) proef('de eerste zin staat er', true, `"${z.tekst}", ${t()}`);
  }
  if (foto) await spel.foto(path.join(foto, `${soort}-${verhaal}.jpg`));
  const mis = spel.fouten.filter((f) => !/^\s|^WARNING/.test(f)); proef('geen fouten op de pagina, en niets gaat naar buiten', !mis.filter((f) => !/HEAD/.test(f)).length, mis.slice(0, 3).join(' | '));
  await Promise.race([spel.sluit(), wacht(4000)]);
  console.log((fout ? 'ONLINE FOUT' : 'ONLINE GOED') + ` (${verhaal})`); process.exit(fout ? 1 : 0);
}
(async () => {
  if (verhaal) return later();
  const spel = await start({ url: adres, browser: soort, oor: 'echt', mond: stem, vraagt: true }), { page } = spel;
  if (foto) fs.mkdirSync(foto, { recursive: true });
  const kiek = (naam) => foto && spel.foto(path.join(foto, `${soort}-${naam}.jpg`)).catch(() => {});
  const t = () => ((Date.now() - spel.t0) / 1000).toFixed(1) + ' s';
  const koppen = () => page.evaluate(async () => { const g = await navigator.serviceWorker.getRegistration(); return { koppen: self.crossOriginIsolated, werker: !!g?.active, baas: !!navigator.serviceWorker.controller }; }).catch(() => ({}));
  /** Tikt op `knop` zodra die er staat; de eerste halve seconde van een blad telt een tik niet (dubbel tikken). */
  const kies = async (knop) => { await spel.tot((s) => s.knoppen?.[knop], 60000, `"${knop}" staat er`); await wacht(700); await kiek(knop); await spel.tik(knop); };

  await spel.open(); await spel.begonnen(240000);
  proef('het spel staat er', true, 'na ' + t());
  const s = await koppen();
  proef('de service worker is aan', s.werker && s.baas, JSON.stringify(s));
  proef('de pagina heeft de koppen voor het oor', s.koppen === true);

  await kies('speel');
  if ((await spel.tot((q) => ['luister', 'kiesdier'].includes(q.blad), 60000, 'luister of kiesdier')).blad === 'luister') {
    await kies('luister');
    const q = await spel.tot((x) => x.blad === 'kiesdier' || x.mic === 'nee', 60000, 'het antwoord op de vraag om de microfoon');
    if (q.blad === 'luister') {
      proef('zonder microfoon zegt Komma dat hij het kind niet hoort', !stem, q.tekst);
      await wacht(9000); const w = await spel.stand(); proef('en het verhaal wacht', w.blad === 'luister' && !w.knoppen.verder, `${w.blad} ${Object.keys(w.knoppen)}`); await kiek('wachtblad');
      const u = new URL(spel.adres); u.searchParams.set('oor', 'nep'); await page.goto(u.href, { waitUntil: 'commit' }); await spel.begonnen(240000); await kies('speel');
    }
  }
  await kies('dier_hond'); await kies('overslaan');
  const naam = await spel.tot((q) => q.blad === 'lezen' && ['luistert', 'klaar', 'tikken'].includes(q.fase) && (q.fase !== 'luistert' || q.oor.nu === 'luistert'), 240000, 'de naam van het verhaal');
  await kiek('naam');
  if (stem) {
    proef('bij de naam van het verhaal luistert het oor, zonder tik', naam.fase === 'luistert', `${naam.fase}, na ${t()}`);
    await wacht(300); if (naam.fase === 'luistert') await spel.spreek(path.join(__dirname, 'proefzin.flac'));
    await spel.tot((q) => q.fase === 'af' || q.blad !== 'lezen', 30000, 'er gebeurt iets met de zin').catch(() => {});
    const u = spel.regels.map((r) => r.r).filter((r) => /uitslag keuze/.test(r)).pop() || 'geen uitslag';
    proef(`"${naam.zinnen[0]}" is voorgelezen en verstaan`, /keuze=0/.test(u), u.replace('[proef] ', ''));
  } else { proef('bij de naam van het verhaal luistert het nep-oor', naam.fase === 'luistert', naam.fase); await spel.lees(1); }
  const m = await spel.tot((q) => q.scherm === 'wereld' && !q.wisselt, 30000, 'het verhaal begint');
  proef('en het verhaal begint', m.plek === 'markt', `${m.plek}, na ${t()}`);
  // Een pakket van een later verhaal: komt het heel binnen, met de goede inhoud, en blijft het op het toestel?
  const pak = await page.evaluate(async () => {
    const { LOS } = await import('./bestanden.js'), n = Object.keys(LOS || {}).find((x) => x.startsWith('p-dal'));
    if (!n) return null;
    const a = await fetch(n), b = (await a.arrayBuffer()).byteLength, ligt = (await (await caches.open('leesspel-bestanden')).keys()).some((k) => k.url.includes(n));
    return { naam: n, status: a.status, bytes: b, ligt };
  }).catch((e) => ({ status: 0, fout: String(e) }));
  if (pak) proef('een pakket van een later verhaal komt binnen en blijft liggen', pak.status === 200 && pak.ligt, JSON.stringify(pak));
  const mis = () => [...spel.fouten.filter((f) => !/^\s|^WARNING/.test(f)), ...spel.regels.map((r) => r.r).filter((r) => /andere inhoud/.test(r))];      // = het publiceren veranderde een bestand
  await wacht(2500);                                       // de browser schrijft de opslag niet meteen weg
  await spel.herlaad(); proef('na herladen staat er "Verder spelen"', !!(await spel.stand()).knoppen.verder); await kiek('verder');
  proef('geen fouten op de pagina, en niets gaat naar buiten', mis().length === 0, mis().slice(0, 3).join(' | '));

  if (soort !== 'webkit') {                                // Playwright kan WebKit niet zonder internet laten herladen
    if (stem) await spel.tot((q) => q.oor.nu === 'klaar', 180000, 'het oor is er');
    await wacht(3000); await spel.ctx.setOffline(true);
    const weer = await spel.herlaad().then(() => spel.stand(), () => null);
    proef('zonder internet start het ook, met het verhaal erin', !!weer?.knoppen.verder);
    proef('en nog steeds met de koppen', (await koppen()).koppen === true);
    if (stem) proef('en met het oor', (await spel.tot((q) => ['klaar', 'geen'].includes(q.oor.nu), 60000, 'het oor').catch(() => null))?.oor.nu === 'klaar');
  }
  await Promise.race([spel.sluit(), wacht(4000)]);
  console.log(fout ? 'ONLINE FOUT' : 'ONLINE GOED'); process.exit(fout ? 1 : 0);
})().catch((e) => { console.log('ONLINE FOUT ' + e.message.slice(0, 600)); process.exit(1); });
