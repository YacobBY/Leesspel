#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Controleert het spel zoals het ECHT online staat, als een kind dat er voor het eerst komt: gaat de service worker aan, krijgt de pagina de
// koppen die het oor nodig heeft, luistert het oor, en start het spel daarna ook zonder internet? Een proef op deze pc ziet dit niet.
//   node gereedschap/spel/online.js [adres] [--webkit|--firefox]        laatste regel: ONLINE GOED of ONLINE FOUT
'use strict';
const fs = require('fs'), os = require('os'), path = require('path');
const PLAYWRIGHT = process.env.PLAYWRIGHT_PAD || ['/home/pc/work/ergomouse/node_modules/playwright', path.join(os.homedir(), 'Documents/leesspel/gereedschap/node_modules/playwright')]
  .find((p) => fs.existsSync(p)) || 'playwright';
const adres = process.argv.slice(2).find((a) => !a.startsWith('--')) || 'https://yacobby.github.io/Leesspel/spel/';
const webkit = process.argv.includes('--webkit'), soort = webkit ? 'webkit' : process.argv.includes('--firefox') ? 'firefox' : 'chromium';

(async () => {
  const browser = await require(PLAYWRIGHT)[soort].launch();
  const context = await browser.newContext({ viewport: { width: 360, height: 740 }, hasTouch: true });
  const p = await context.newPage(), regels = [];
  p.on('console', (m) => regels.push(m.text())); p.on('pageerror', (e) => regels.push('FOUT ' + e.message));
  let fout = 0;
  const proef = (naam, goed, bij = '') => { console.log((goed ? 'goed  ' : 'FOUT  ') + naam + (bij ? '  ' + bij : '')); if (!goed) fout++; };
  const gestart = async () => { const n = regels.length; for (let i = 0; i < 120; i++) { if (regels.slice(n > 0 ? gestart.van : 0).some((r) => r.includes('godot gestart'))) return true; await p.waitForTimeout(500); } return false; };
  gestart.van = 0;
  const stand = () => p.evaluate(async () => { const g = await navigator.serviceWorker.getRegistration(); return { koppen: self.crossOriginIsolated, werker: !!(g && g.active), baas: !!navigator.serviceWorker.controller }; });

  await p.goto(adres);
  proef('het spel start', await gestart());
  const s = await stand();
  proef('de service worker is aan', s.werker && s.baas, JSON.stringify(s));
  proef('de pagina heeft de koppen voor het oor', s.koppen);
  if (!webkit) {                                       // Playwright kan WebKit niet zonder internet laten herladen
    await p.waitForTimeout(3000); await context.setOffline(true); gestart.van = regels.length;
    await p.reload().catch((e) => regels.push('FOUT ' + e.message));
    proef('het start ook zonder internet', await gestart());
    proef('zonder internet nog steeds de koppen', (await stand().catch(() => ({}))).koppen === true);
  }
  const mis = regels.filter((r) => r.startsWith('FOUT') || /SCRIPT ERROR|andere inhoud/.test(r));
  proef('geen fouten op de pagina', mis.length === 0, mis.slice(0, 3).join(' | '));
  await browser.close();
  console.log(fout ? 'ONLINE FOUT' : 'ONLINE GOED'); process.exit(fout ? 1 : 0);
})().catch((e) => { console.log('ONLINE FOUT ' + e.message); process.exit(1); });
