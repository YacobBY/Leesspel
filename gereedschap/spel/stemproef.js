#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Doet de keus "Dierentaal of gewone stem" wat hij belooft? Speelt een debug-export in de browser en kijkt wat er opgehaald wordt en wat er klinkt.
//   node gereedschap/spel/stemproef.js --map tmp/x/web [--uit FOTOMAP]         laatste regel: STEM GOED of STEM FOUT
// Eerst met dierentaal: er komt geen opname van het net. Dan midden in een gesprek de gewone stem: meteen te horen, en de volgende zin ook. Dan herladen zonder internet, en weer uit: alles weg.
'use strict';
const fs = require('fs'), path = require('path');
const { start, wacht } = require('./besturing.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; }, uit = opt('uit');

(async () => {
  let fout = 0, net = [];
  const zeg = (goed, wat, meer = '') => { if (!goed) fout++; console.log(`${goed ? 'goed ' : 'FOUT '} ${wat}${meer !== '' ? '   ' + meer : ''}`); };
  const spel = await start({ map: opt('map'), oor: 'geen', toestel: opt('toestel', 'smal'), vraag: { proef: 1 } }), p = spel.page;
  if (uit) fs.mkdirSync(uit, { recursive: true });
  const foto = (n) => (uit ? spel.foto(path.join(uit, n + '.png')) : null);
  p.on('request', (r) => { if (r.url().includes('/stem-')) net.push(r.url().split('/').pop().split('?')[0].replace('.pck.gz', '')); });
  const kas = () => p.evaluate(async () => (await (await caches.open('leesspel-bestanden')).keys()).map((k) => k.url.split('/').pop().split('?')[0]).filter((n) => n.startsWith('stem-')).length);
  const gezegd = () => spel.regels.map((x) => x.r).filter((r) => r.includes('[proef] stem ')).map((r) => r.split('[proef] stem ')[1].trim());
  const alle = fs.readdirSync(opt('map')).filter((n) => n.startsWith('stem-aflevering1-') || n === 'stem-hallo.pck.gz').length;
  const ouder = async (knop) => {
    await spel.meld('open', { naam: 'ouder', gegevens: {} }); await spel.tot((s) => s.blad === 'ouder' && !s.wisselt, 8000, 'het blad voor grote mensen');
    const { width: b, height: h } = p.viewportSize();
    for (let i = 0; i < 30; i++) {                                 // schuiven tot de knoppen bovenaan staan
      const y = (await spel.stand()).knoppen[knop]?.[1]; if (y < h * 0.45) break;
      await spel.veeg([b / 2, h * 0.7], [b / 2, h * (y ? 0.58 : 0.5)], 30); await wacht(900);
    }
    await foto('voor-' + knop); await spel.tik(knop); await wacht(1500); await foto('na-' + knop);
    await spel.tik('dicht'); await spel.tot((s) => ['gesprek', 'leesding'].includes(s.blad), 5000, 'terug in het gesprek');      // of bij het feestbord, dat Dons laat lezen
  };
  const naarDons = async () => {
    await spel.tik('verder'); await spel.tot((s) => s.scherm === 'wereld' && !s.wisselt && !s.blad && !s.verhaal.bezig, 30000, 'de markt');
    await spel.meld('doe', { gevolgen: [['gesprek', 'dons']] }); await spel.tot((s) => s.blad === 'gesprek', 8000, 'een gesprek met Oma Dons');
  };
  /** Tikt tot er `n` nieuwe zinnen gezegd zijn. */
  const verder = async (n) => {
    const van = gezegd().length;
    for (let i = 0; i < 60 && gezegd().length < van + n; i++) { const s = await spel.stand(), k = ['verder', 'zin1'].find((x) => s?.knoppen?.[x]); if (k && !s.wisselt) await spel.tik(k).catch(() => {}); await wacht(700); }
    return gezegd().slice(van);
  };
  try {
    await spel.open(); await spel.begonnen();
    const u = new URL(spel.adres);
    u.searchParams.set('opslag', Buffer.from(JSON.stringify({ versie: 3, plek: 'markt', tas: [], vlaggen: {}, boek: { speler: 'hond' }, verhaal: { aflevering: 'aflevering1', speler: 'hond', zaad: 5, begonnen: true, intro: true }, instellingen: { mic_gevraagd: true, liever_tikken: true } })).toString('base64url'));
    await p.goto(u.href, { waitUntil: 'commit' }); await spel.begonnen();
    u.searchParams.delete('opslag'); await p.evaluate((a) => history.replaceState(history.state, '', a), u.href);
    await naarDons();
    await wacht(3000);
    zeg(!net.length && !await kas(), 'met dierentaal komt er geen opname van het net', net.join(' '));
    await ouder('praat_stem');
    zeg(net[0] === 'stem-hallo' || net.includes('stem-hallo'), 'de gewone stem laat zich meteen horen', net.slice(0, 4).join(' '));
    const na = await verder(3);
    zeg(na.length >= 3 && na.some((r) => r.endsWith('opname')), 'en de volgende zinnen klinken ook zo', na.join(', '));
    for (let i = 0; i < 60 && await kas() < alle; i++) await wacht(500);
    zeg(await kas() === alle, 'alles van dit verhaal ligt op het toestel', `${await kas()} van ${alle}: ${net.join(' ')}`);
    await spel.netWeg(); await p.reload({ waitUntil: 'commit' }); await spel.begonnen();
    await naarDons();
    const los = await verder(3);
    zeg(los.some((r) => r.endsWith('opname')), 'zonder internet praten ze nog steeds', los.join(', '));
    await ouder('praat_dier'); await wacht(500);
    zeg(await kas() === 0, 'terug naar dierentaal: de opnames zijn van het toestel');
    const van = gezegd().length; for (let i = 0; i < 4; i++) { const s = await spel.stand(), k = ['verder', 'zin1'].find((x) => s?.knoppen?.[x]); if (k) await spel.tik(k).catch(() => {}); await wacht(700); }
    zeg(gezegd().length === van, 'en niemand praat meer met een gewone stem');
  } catch (e) { fout++; console.log('FOUT  ' + e.message.split('\n')[0]); await foto('fout'); }
  const fouten = spel.fouten.filter((f) => !/ERR_|Failed to (load|fetch)/.test(f)); if (fouten.length) zeg(false, 'consolefouten', fouten.slice(0, 3).join(' | '));
  await Promise.race([spel.sluit(), wacht(4000)]);
  console.log(fout ? `STEM FOUT: ${fout}` : 'STEM GOED'); process.exit(fout ? 1 : 0);
})();
