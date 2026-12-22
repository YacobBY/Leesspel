#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Keurt het wachtvel van de pagina zonder het spel erbij:   node gereedschap/kunst/titel/wachtvel_proef.js [--pagina spel/web/shell.html] [--uit tmp/spel/wachtvel]
// Hoogstens 20 kB meer dan de kale pagina, niets van een ander adres, de vaste id's, en op elke maat blijft de zin in beeld. Maakt foto's bij 10, 50 en
// 90 % op een telefoon, een lage telefoon, een tablet en met weinig beweging: bekijk die.
'use strict';
const fs = require('fs'), path = require('path');
const WORTEL = path.join(__dirname, '../../..');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; };
const PLAYWRIGHT = process.env.PLAYWRIGHT_PAD || [(process.env.HOME + '/.cache/leesspel/playwright'), path.join(require('os').homedir(), 'Documents/leesspel/gereedschap/node_modules/playwright')].find((p) => fs.existsSync(p)) || 'playwright';
const KAAL = 9580;                       // B: de pagina voor het wachtvel bewoog
const pagina = path.resolve(opt('pagina', path.join(WORTEL, 'spel/web/shell.html'))), uit = path.resolve(opt('uit', path.join(WORTEL, 'tmp/spel/wachtvel')));

(async () => {
  const fouten = [], bron = fs.readFileSync(pagina, 'utf8');
  const waar = (v, wat) => { if (!v) fouten.push(wat); };
  waar(Buffer.byteLength(bron) - KAAL <= 20000, `te groot: ${Buffer.byteLength(bron) - KAAL} B erbij`);
  waar(!/(https?:)?\/\/[a-z0-9-]+\.[a-z]/i.test(bron.replace(/base64,[^)]*/g, '')), 'een adres van buiten');
  waar(bron.includes('leesspel-schil'), 'het merk leesspel-schil');
  for (const id of ['wacht', 'balk', 'wachtzin', 'melding', 'draai', 'canvas']) waar(bron.split(`id="${id}"`).length === 2, `id ${id} staat er niet een keer`);
  // de pagina met een nep-motor die net doet of er steeds meer binnenkomt
  const html = bron.replace('$GODOT_HEAD_INCLUDE', '').replace('$GODOT_PROJECT_NAME', 'Leesspel').replace('<script src="$GODOT_URL"></script>', '')
    .replace(/<script type="module">[\s\S]*<\/script>/, "<script>window.ver = (v) => { document.getElementById('balk').style.width = Math.max(4, 100 * v) + '%'; document.getElementById('wacht').style.setProperty('--v', v); };</script>");
  fs.mkdirSync(uit, { recursive: true });
  const browser = await require(PLAYWRIGHT).chromium.launch();
  const LETTERS = { 'Leesletter.ttf': 'Leesletter-Regular.ttf', 'Knopletter.ttf': 'Nunito-Bold.ttf' };
  for (const [naam, b, h, dpr, extra] of [['telefoon', 360, 780, 3, {}], ['laag', 360, 640, 3, {}], ['pixel7', 412, 915, 2.625, {}], ['tablet', 800, 1280, 1.5, {}], ['stil', 360, 780, 2, { reducedMotion: 'reduce' }]]) {
    const ctx = await browser.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: dpr, ...extra }), page = await ctx.newPage();
    page.on('pageerror', (e) => fouten.push(`${naam}: ${e.message}`));
    await page.route('**/*', (r) => {
      const n = new URL(r.request().url()).pathname.slice(1);
      if (n === '') return r.fulfill({ contentType: 'text/html', body: html });
      if (LETTERS[n]) return r.fulfill({ contentType: 'font/ttf', body: fs.readFileSync(path.join(WORTEL, 'spel/letters', LETTERS[n])) });
      const f = path.join(WORTEL, 'spel/web', n); return fs.existsSync(f) ? r.fulfill({ body: fs.readFileSync(f) }) : r.fulfill({ status: 404, body: '' });
    });
    await page.goto('http://wachtvel.test/');
    for (const v of [10, 50, 90]) {
      await page.evaluate((x) => window.ver(x / 100), v); await page.waitForTimeout(1500);
      await page.screenshot({ path: path.join(uit, `${naam}-${v}.png`) });
    }
    const vak = await page.evaluate(() => { const r = (q) => { const x = document.querySelector(q).getBoundingClientRect(); return [x.left, x.top, x.right, x.bottom]; }; return { zin: r('#wachtzin'), bord: r('.bord'), vlieger: r('.vlieger s'), b: innerWidth, h: innerHeight }; });
    waar(vak.bord[0] >= 0 && vak.bord[2] <= vak.b && vak.bord[3] <= vak.h, `${naam}: het bordje past niet: ${vak.bord}`);
    waar(vak.zin[0] >= vak.bord[0] && vak.zin[2] <= vak.bord[2], `${naam}: de zin past niet: ${vak.zin}`);
    waar(vak.vlieger[1] > 0 && vak.vlieger[3] < vak.bord[1], `${naam}: de vlieger is uit beeld: ${vak.vlieger}`);
    await ctx.close();
  }
  await browser.close();
  console.log(fouten.length ? 'WACHTVEL FOUT: ' + fouten.join('; ') : `WACHTVEL GOED: ${Buffer.byteLength(bron) - KAAL} B erbij, foto's in ${path.relative(process.cwd(), uit)}`);
  process.exit(fouten.length ? 1 : 0);
})();
