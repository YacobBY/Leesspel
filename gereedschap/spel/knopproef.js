#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De knop "volledig scherm" op tablet, laptop en telefoon: staat hij er, zit hij op een vrije plek, en werkt hij heen en terug?
//   node gereedschap/spel/knopproef.js chromium|firefox|webkit <exportmap> [fotomap]        KOP=1 = met venster (Firefox: onder xvfb-run)
'use strict';
const fs = require('fs'), os = require('os'), path = require('path');
const pw = require(process.env.PLAYWRIGHT_PAD || [(process.env.HOME + '/.cache/leesspel/playwright'), path.join(os.homedir(), 'Documents/leesspel/gereedschap/node_modules/playwright')].find((p) => fs.existsSync(p)) || 'playwright');
const { serveer } = require('./serveer.js');
const MATEN = { ipad_staand: [820, 1180, 2, true], ipad_liggend: [1180, 820, 2, true], tab_android: [800, 1280, 1.5, true], macbook: [1440, 900, 2, false], macbook_venster: [1200, 700, 2, false], telefoon: [360, 780, 3, true] };
(async () => {
  const soort = process.argv[2] || 'chromium', map = process.argv[3], uit = process.argv[4], s = await serveer({ map, koppen: true });
  const b = await pw[soort].launch({ headless: process.env.KOP ? false : true });
  const een = async ([naam, [w, h, dpr, vinger]]) => {
    const c = await b.newContext({ viewport: { width: w, height: h }, deviceScaleFactor: dpr, hasTouch: vinger }), p = await c.newPage();
    await p.goto(s.url + '?oor=nep'); await p.waitForFunction(() => document.getElementById('wacht')?.hidden, null, { timeout: 60000 });
    const zicht = await p.locator('#vol').isVisible();
    if (uit) await p.screenshot({ path: `${uit}/${soort}-${naam}.png`, scale: 'css' });
    let r = '';
    if (zicht) {
      const v = await p.evaluate(() => { const k = document.getElementById('vol').getBoundingClientRect(), g = document.getElementById('canvas').getBoundingClientRect(); return { knop: [k.x, k.y, k.width, k.height].map(Math.round), vrij: k.x >= g.right || k.right <= g.x }; });
      await (vinger ? p.locator('#vol').tap() : p.locator('#vol').click()); await p.waitForTimeout(700);
      const aan = await p.evaluate(() => [!!(document.fullscreenElement || document.webkitFullscreenElement), document.getElementById('vol').title, innerWidth, innerHeight]);
      await (vinger ? p.locator('#vol').tap() : p.locator('#vol').click()); await p.waitForTimeout(500);
      const af = await p.evaluate(() => !!(document.fullscreenElement || document.webkitFullscreenElement));
      r = JSON.stringify({ ...v, aan, weer_uit: !af });
    }
    console.log(naam.padEnd(16), zicht ? 'knop zichtbaar' : 'geen knop', r); await c.close();
  };
  if (soort === 'chromium') await Promise.all(Object.entries(MATEN).map(een)); else for (const m of Object.entries(MATEN)) await een(m);      // Firefox: alleen het actieve venster mag vol
  await b.close(); s.srv.closeAllConnections(); s.srv.close(); process.exit(0);
})().catch((e) => { console.log('FOUT', e.message.slice(0, 500)); process.exit(1); });
