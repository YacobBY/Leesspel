#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Laat de laadbalk zien hoe ver het is, en is er intussen iets te doen? In een browser met een lege opslag, op een trage lijn:
//   eerste      een eerste bezoek; het kind vangt letters in de wind (web/letterwind.js), en krijgt zijn woord af als het spel er al is
//   niemand     hetzelfde, en niemand speelt: dan wacht er ook niets op
//   terug       alles ligt er al
//   oren        Komma's oren (het spraakmodel) zijn nog niet wakker: op het speelplekje waaien ook letters, en is het oor er, dan mag het woord eerst af
//   ophalen     een later verhaal komt binnen terwijl het kind letters vangt, en begint dan
//   update      er staat een nieuwe versie; op een vlugge lijn komt die eerst binnen, op een trage begint de oude meteen
// In elk geval: de balk gaat nooit terug, staat nooit lang stil en springt niet van bijna leeg naar vol.
//   gereedschap/spel/export.sh tmp/x/web && node gereedschap/spel/laadproef.js --map tmp/x/web [--uit tmp/x/foto] [--alleen eerste,terug]
// Laatste regel: LADEN GOED of LADEN FOUT.
'use strict';
const fs = require('fs'), os = require('os'), path = require('path');
const { start, wacht } = require('./besturing.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; };
const map = path.resolve(opt('map', path.join(__dirname, '../../tmp/spel/gewoon'))), uit = opt('uit') && path.resolve(opt('uit')), alleen = (opt('alleen') || 'eerste,niemand,terug,oren,ophalen,update').split(',');
if (uit) fs.mkdirSync(uit, { recursive: true });
let mis = 0;
const zeg = (goed, wat, bij = '') => { if (!goed) mis++; console.log(`${goed ? 'goed ' : 'FOUT '} ${wat}${bij ? '  ' + bij : ''}`); };

/** Wat er op het wachtvel te zien is: hoe vol de balk is (0 tot 1), en het spelletje. null = het vel is weg. */
const kijk = (spel) => spel.page.evaluate(() => {
  const b = document.getElementById('balk'), w = document.getElementById('wacht');
  if (!w || !b && !w.hidden) return { p: null };
  if (w.hidden) return null;
  const v = b.parentElement.getBoundingClientRect(), r = b.getBoundingClientRect();
  return { p: Math.max(0, (r.right - v.left) / v.width), zin: document.getElementById('wachtzin').textContent, spel: window.leesSchil?.letterwind?.stand() ?? null, deur: w.classList.contains('rond') };
}).catch(() => ({ p: null }));

/** Volgt het laden tot het vel weg is. `doe(q, t)` mag intussen spelen. */
async function volg(spel, doe, hoogstens = 50) {
  const rij = [], t0 = Date.now();
  for (;;) {
    const t = (Date.now() - t0) / 1000, q = await kijk(spel);
    if (q === null) return { rij, s: t };
    if (q.p !== null) rij.push([t, q.p]);
    if (t > hoogstens) return { rij, s: t, vast: true };
    await doe?.(q, t);
    await wacht(60);
  }
}
/** Nooit terug, nooit lang stil, geen sprong. */
function keur(naam, { rij, s, vast }, stilMag = 2.6) {
  let terug = 0, stil = 0, sprong = 0, sinds = rij[0]?.[0] ?? 0, laatst = rij[0]?.[1] ?? 0;      // start Godot, dan staat de pagina soms een paar tellen stil, en deze meting ook: die tijd telt niet
  for (let i = 1; i < rij.length; i++) {
    const [t, p] = rij[i], [u, q] = rij[i - 1];
    if (t - u > 0.6) { sinds = t; laatst = p; }
    terug = Math.max(terug, q - p);
    if (p - laatst > 0.004) { stil = Math.max(stil, t - sinds); sinds = t; laatst = p; }
    if (t - u < 0.4) sprong = Math.max(sprong, p - q);
  }
  zeg(!vast && rij.length > 3, `${naam}: het spel staat er`, `na ${s.toFixed(1)} s, ${rij.length} metingen, begin ${(100 * (rij[0]?.[1] ?? 0)).toFixed(0)} %, eind ${(100 * (rij.at(-1)?.[1] ?? 0)).toFixed(0)} %`);
  zeg(terug < 0.02 && stil < stilMag && sprong < 0.35, `${naam}: de balk loopt door`, `terug ${(100 * terug).toFixed(0)} %, langst stil ${stil.toFixed(1)} s, grootste sprong ${(100 * sprong).toFixed(0)} %`);
}
const nieuw = (o) => start({ map, oor: 'nep', toestel: 'telefoon', dpr: 1, gzip: true, vraag: { proef: 1 }, ...o });
const ga = async (spel) => { await spel.page.goto('about:blank').catch(() => {}); await spel.page.goto(spel.adres, { waitUntil: 'commit' }); };
const klaar = (spel) => Promise.race([spel.sluit(), wacht(4000)]);

const DOE = {
  async eerste() {
    const spel = await nieuw({ rem: 900000 }); let begon = 0, woorden = 0, raak = 0, deur = 0, foto = 0;
    await ga(spel);
    const r = await volg(spel, async (q, t) => {
      if (q.deur) deur ||= t;
      const s = q.spel; if (!s) return;
      begon ||= t; woorden = s.gehad.length;
      const k = s.letters.find((l) => l.l === s.woord[s.nr] && l.x > 20 && l.x < 340);
      if (k) { await spel.page.touchscreen.tap(k.x, k.y); raak++; await wacht(330); }
      if (uit && woorden >= 1 && raak % 3 === 1 && foto < raak) { foto = raak; await spel.page.screenshot({ path: path.join(uit, `eerste-${raak}.png`) }); }
    });
    keur('eerste bezoek', r);
    zeg(begon > 0 && begon < 6, 'eerste bezoek: het spelletje komt', `na ${begon.toFixed(1)} s`);
    zeg(woorden >= 1 && raak >= 3, 'eerste bezoek: een woord is te vangen', `${raak} letters, ${woorden} woorden`);
    zeg(deur > 0, 'eerste bezoek: is het spel er, dan mag het woord eerst af', `de knop kwam na ${deur.toFixed(1)} s`);
    zeg(!spel.fouten.length, 'eerste bezoek: geen fouten', spel.fouten.slice(0, 2).join(' | ')); await klaar(spel);
  },
  async niemand() {
    const spel = await nieuw({ rem: 2500000 }); let deur = false; await ga(spel);
    const r = await volg(spel, async (q) => { deur ||= q.deur; });
    keur('niemand speelt', r); zeg(!deur, 'niemand speelt: er wacht ook niets'); await klaar(spel);
  },
  async terug() {
    const spel = await nieuw({ rem: 6000000 }); await ga(spel); await volg(spel); await wacht(2500); await ga(spel); let sp = false;
    const r = await volg(spel, async (q) => { sp ||= !!q.spel; });
    keur('alles ligt er al', r); zeg(!sp, 'alles ligt er al: geen spelletje dat meteen weer weg is'); await klaar(spel);
  },
  async oren() {
    const spel = await nieuw({ vraag: { proef: 1, traag: 21000 } }); await ga(spel); await spel.begonnen(40000);
    await spel.tik('speel'); for (const eind = Date.now() + 30000; Date.now() < eind;) {      // de microfoon mag, een dier, en de film slaan we over
      const s = await spel.stand(); if (s?.fase === 'plekje') break;
      for (const k of ['luister', 'dier_vos', 'overslaan']) if (s?.knoppen?.[k]) { await spel.tik(k).catch(() => {}); break; }
      await wacht(250);
    }
    const r = await vang(spel, 'plekje', path.join(uit || '', 'oren'), 26000);
    zeg(r.woorden >= 1 && r.mis < 4, 'Komma\'s oren: er waaien letters, en een woord is te vangen', `na ${r.begon.toFixed(1)} s, ${r.raak} letters, ${r.woorden} woorden, ${r.mis} keer mis`);
    const s = await spel.tot((q) => q.blad === 'lezen' || q.fase !== 'plekje' && q.scherm !== 'intro', 16000, 'na het speelplekje gaat het verder').catch((e) => zeg(false, 'Komma\'s oren', e.message.slice(0, 200)));
    zeg(!!s && !(await spel.page.$('.lw-los')), 'Komma\'s oren: daarna gaat het verhaal verder, zonder dat er iets blijft hangen'); zeg(!spel.fouten.length, 'Komma\'s oren: geen fouten', spel.fouten.slice(0, 2).join(' | ')); await klaar(spel);
  },
  async ophalen() {
    const spel = await nieuw({ vraag: { proef: 1 } }); await ga(spel); await spel.begonnen(40000); await wacht(2500); http(spel, 90000);
    await spel.tik('afl_aflevering3'); await wacht(700); await spel.tik('speel');
    for (const eind = Date.now() + 25000; Date.now() < eind;) { const s = await spel.stand(); if (s?.blad === 'ophalen') break; for (const k of ['luister', 'overslaan']) if (s?.knoppen?.[k]) { await spel.tik(k).catch(() => {}); break; } await wacht(250); }
    const r = await vang(spel, 'ophalen', path.join(uit || '', 'ophalen'), 30000, (s) => s?.blad === 'ophalen');
    zeg(r.woorden >= 1 && r.mis < 4, 'een later verhaal ophalen: een woord is te vangen', `na ${r.begon.toFixed(1)} s, ${r.raak} letters, ${r.woorden} woorden, ${r.mis} keer mis`);
    const s = await spel.tot((q) => q.blad !== 'ophalen', 25000, 'het verhaal is er').catch((e) => zeg(false, 'ophalen', e.message.slice(0, 200)));
    zeg(!!s && !(await spel.page.$('.lw-los')), 'een later verhaal ophalen: daarna begint het, zonder dat er iets blijft hangen'); zeg(!spel.fouten.length, 'ophalen: geen fouten', spel.fouten.slice(0, 2).join(' | ')); await klaar(spel);
  },
  async update() {
    const ander = fs.mkdtempSync(path.join(os.tmpdir(), 'laadproef-'));
    try {                                                            // dezelfde export met een ander icoon en een ander pakket van Godot: zo ziet een nieuwe versie eruit
      fs.cpSync(map, ander, { recursive: true });
      const { createHash } = require('crypto'), h = (n) => createHash('sha256').update(fs.readFileSync(path.join(ander, n))).digest('hex').slice(0, 12), was = h('index.pck');
      fs.appendFileSync(path.join(ander, 'index.pck'), Buffer.alloc(4)); const nu = h('index.pck');
      for (const n of ['sw.js', 'bestanden.js']) { const p = path.join(ander, n); fs.writeFileSync(p, fs.readFileSync(p, 'utf8').split(was).join(nu)); }
      const s = path.join(ander, 'sw.js'), oud = /"bestanden\.js": "([0-9a-f]{12})"/.exec(fs.readFileSync(s, 'utf8'))[1]; fs.writeFileSync(s, fs.readFileSync(s, 'utf8').replace(oud, h('bestanden.js')));
      for (const [naam, rem] of [['update, vlugge lijn', 3000000], ['update, trage lijn', 120000]]) {
        const spel = await nieuw({ rem: 6000000 }); await ga(spel); await volg(spel); await wacht(2500);
        const lees = http(spel, rem); spel.server.srv.map = ander; await ga(spel);
        const r = await volg(spel); keur(naam, r, 3);
        const vlug = rem > 1e6, gezien = spel.regels.some((x) => /herlaad reden=versie/.test(x.r));
        zeg(vlug === gezien && r.s < (vlug ? 16 : 9), `${naam}: ${vlug ? 'de nieuwe versie gaat meteen in' : 'de oude begint, zonder te wachten'}`, `${r.s.toFixed(1)} s`);
        lees(); await klaar(spel);
      }
    } finally { fs.rmSync(ander, { recursive: true, force: true }); }
  },
};
/** Vangt letters over het canvas heen, zolang `er(stand)` waar is. */
async function vang(spel, naam, foto, hoogstens, er = (s) => s?.fase === naam) {
  const t0 = Date.now(), r = { begon: 0, raak: 0, woorden: 0, mis: 0 }, was = new Set(); let vorig = '';
  while (Date.now() - t0 < hoogstens) {
    const s = await spel.page.evaluate(() => window.leesSchil?.letterwind?.stand() ?? null).catch(() => null);
    if (!s && (r.begon || !er(await spel.stand()))) { if (r.begon || Date.now() - t0 > 4000) break; }
    if (s) {
      r.begon ||= (Date.now() - t0) / 1000; if (!was.size) was.add(-s.gehad.length - 1); r.woorden = s.gehad.length + [...was][0] + 1;
      const k = s.letters.find((l) => l.l === s.woord[s.nr] && l.x > 24 && l.x < 336);
      if (k) {                                                  // elke tik op de goede letter hoort raak te zijn
        if (vorig === s.woord + s.nr) { r.mis++; r.raak--; } vorig = s.woord + s.nr;
        await spel.page.touchscreen.tap(k.x, k.y); r.raak++; await wacht(330); if (uit && r.raak % 3 === 2) await spel.page.screenshot({ path: `${foto}-${r.raak}.png` }).catch(() => {}); }
    }
    await wacht(60);
  }
  return r;
}
/** De lijn wordt trager: de server knijpt alles wat groter is dan 100 kB. */
function http(spel, rem) {
  const srv = spel.server.srv, oud = srv.grijp;
  srv.grijp = (vraag, uit_) => {
    const naam = vraag.url.split('?')[0].replace(/^\//, '') || 'index.html', p = path.join(srv.map || map, naam);
    if (!fs.existsSync(p) || fs.statSync(p).size < 100000 || !fs.statSync(p).isFile()) return false;
    const data = require('zlib').gzipSync(fs.readFileSync(p), { level: 1 }), soort = naam.endsWith('.wasm') ? 'application/wasm' : naam.endsWith('.js') ? 'text/javascript' : naam.endsWith('.html') ? 'text/html; charset=utf-8' : 'application/octet-stream';
    const gz = !naam.endsWith('.gz'), stuur = gz ? data : fs.readFileSync(p);
    uit_.writeHead(200, { 'Content-Type': soort, 'Cache-Control': 'no-cache', 'Content-Length': stuur.length, ...(gz && { 'Content-Encoding': 'gzip' }) });
    let i = 0; const t = setInterval(() => { if (uit_.destroyed || i >= stuur.length) { clearInterval(t); uit_.end(); return; } uit_.write(stuur.subarray(i, i + rem / 20)); i += rem / 20; }, 50);
    return true;
  };
  return () => { srv.grijp = oud; };
}

(async () => {
  await Promise.all(alleen.map((n) => DOE[n]().catch((e) => zeg(false, n, e.message.slice(0, 300)))));
  console.log(mis ? 'LADEN FOUT' : 'LADEN GOED'); process.exit(mis ? 1 : 0);
})();
