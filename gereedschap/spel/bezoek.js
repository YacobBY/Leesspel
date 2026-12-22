#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Een EERSTE BEZOEK zoals een kind het beleeft, op een trage lijn en een traag toestel: hoe lang tot er iets te zien is, tot het spel er staat, tot
// het oor wakker is, en wordt de eerste zin VOORGELEZEN (en niet getikt)?
//   gereedschap/spel/export.sh tmp/x/web && node gereedschap/spel/bezoek.js --map tmp/x/web --mbit 10 --cpu 4 --stemmen tmp/x/mond
//     --mbit 10     de lijn; alle grote bestanden delen hem, ook die van de service worker en het oor      --cpu 4   de processor zoveel keer trager
//     --over        slaat de film over: dan heeft het oor de minste tijd     --geenmic   de browser weigert de microfoon: dan gaat het verhaal door met tikken
//     --stemmen MAP     opnames van de kindzinnen, <zin-id>.wav, zoals bij speler.js. De naam van het verhaal is er altijd (proefzin.flac)
//     --ballonnen MAP   en van de dierzinnen: dan leest het kind bij de derde zin eerst de ballon hardop mee
//     --url https://... de echte site (de lijn wordt dan in de browser geknepen)      --uit MAP   foto's en bezoek.json
// Het kind kijkt drie tellen naar elke keus en leest een woord per seconde. Het leest de naam van het verhaal en de eerste zin voor; bij de tweede tikt het
// eerst op het kaartje (dat kiest niets) en leest dan; de derde gaat weer vanzelf.
// Laatste regel: BEZOEK GOED of BEZOEK FOUT, met de tijden.
'use strict';
const fs = require('fs'), path = require('path'), W = path.join(__dirname, '../..'), { start, wacht } = require('./besturing.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; }, vlag = (n) => argv.includes('--' + n);
const mbit = +opt('mbit', 10), cpu = +opt('cpu', 4), url = opt('url'), map = path.resolve(opt('map', path.join(W, 'tmp/spel/gewoon'))), STEM = opt('stemmen'), BALLON = opt('ballonnen'), uit = opt('uit') && path.resolve(opt('uit'));
const tikt = vlag('geenmic');
const afl = JSON.parse(fs.readFileSync(path.join(W, 'spel/verhaal/aflevering1/aflevering.json')));
const ids = new Map();                                       // tekst -> zin-id
(function loop(x) { if (Array.isArray(x)) { if (x.length >= 2 && x.length <= 5 && x.every((y) => typeof y === 'string')) ids.set(x[x.length >= 4 ? 3 : 1], x[0]); x.forEach(loop); } else if (x && typeof x === 'object') Object.values(x).forEach(loop); })(afl);
const opname = (m, tekst) => (tekst === afl.titel + '!' ? path.join(__dirname, 'proefzin.flac') : m && ['.wav', '.ogg'].map((e) => path.join(m, ids.get(tekst) + e)).find((f) => fs.existsSync(f)));

(async () => {
  if (uit) fs.mkdirSync(uit, { recursive: true });
  const spel = await start({ ...(url ? { url } : { map, gzip: true, kas: 600, rem: mbit * 125000 }), oor: 'echt', mond: !vlag('geenmic'), mic: !vlag('geenmic'), vraagt: true, cpu, vraag: { proef: 1, lot: 'dader:knol' } });
  if (url) { await spel.cdp.send('Network.enable'); await spel.cdp.send('Network.emulateNetworkConditions', { offline: false, latency: 40, downloadThroughput: mbit * 125000, uploadThroughput: mbit * 125000 }); }
  await spel.ctx.addInitScript(() => new PerformanceObserver((l) => l.getEntries().forEach((e) => e.name === 'first-contentful-paint' && console.log('[bezoek] beeld ' + Math.round(performance.timeOrigin + e.startTime)))).observe({ type: 'paint', buffered: true }));
  const t0 = Date.now(), t = () => +((Date.now() - t0) / 1000).toFixed(1), zeg = (...a) => console.log(String(t()).padStart(6) + 's', ...a);
  const m = { mbit, cpu, zinnen: [] };
  let vorig = '', nr = 0;
  const foto = (n) => uit && spel.foto(path.join(uit, `${String(++nr).padStart(2, '0')}-${n.replace(/\W+/g, '-')}.jpg`));
  const kijk = async () => {
    const s = await spel.stand(); if (!s) return null;
    if (!['laadt', 'uit'].includes(s.oor.nu) && m.oor === undefined) { m.oor = t(); zeg('HET OOR:', s.oor.nu, s.oor.reden || ''); }
    const kort = [s.scherm, s.blad, s.fase, s.beeld, s.oor.nu, s.kop, s.tekst].join(' | ');
    if (kort !== vorig) { zeg(kort); vorig = kort; }
    return s;
  };
  const tot = async (test, ms, wat) => { for (const eind = Date.now() + ms; ;) { const s = await kijk(); if (s && !s.wisselt && test(s)) return s; if (Date.now() > eind) throw new Error(`na ${ms / 1000} s nog niet: ${wat}`); await wacht(70); } };
  const beurt = (s) => ['slaapt', 'klaar', 'luistert', 'tikken'].includes(s.fase) && s.zinnen?.length;
  const lees = async (tekst, waar = STEM) => { const f = opname(waar, tekst); if (!f) throw new Error('geen opname van: ' + tekst); await spel.spreek(f); };
  await spel.open(); await spel.begonnen(240000); m.titel = t(); zeg('HET SPEL STAAT ER'); await foto('titel');
  m.beeld = +((spel.regels.map((r) => r.r.match(/\[bezoek\] beeld (\d+)/)).find(Boolean)?.[1] - t0) / 1000).toFixed(1);
  await wacht(1500); await spel.tik('speel');
  if ((await tot((s) => ['luister', 'kiesdier'].includes(s.blad), 20000, 'mag ik luisteren')).blad === 'luister') {      // niet als de browser de microfoon al gaf
    await wacht(3000); await foto('luister'); await spel.tik('luister');
    const s = await tot((q) => q.blad === 'kiesdier' || q.knoppen?.verder, 60000, 'het antwoord van de browser'); m.antwoord = s.tekst;
    if (s.blad === 'luister') { await wacht(3000); await foto('luister-nee'); await spel.tik('verder'); }
  }
  await tot((s) => s.blad === 'kiesdier', 20000, 'welk dier ben je'); await wacht(3000); await foto('kiesdier'); await spel.tik('dier_hond');
  await tot((s) => s.scherm === 'intro', 30000, 'de film'); m.film = t(); await wacht(1200); await foto('film');
  if (vlag('over')) await spel.tik('overslaan');
  let plek = null;
  await tot((s) => {
    if (s.fase === 'plekje' && plek === null) { plek = t(); zeg('HET PLEKJE, oor op', Math.round(100 * s.oor.voortgang) + '%'); foto('plekje')?.catch(() => {}); }
    if (s.fase === 'plekje' && s.knoppen?.begin && !m.begin) { m.begin = true; spel.tik('begin').catch(() => {}); }
    return s.blad === 'lezen';
  }, 150000, 'de naam van het verhaal');
  m.plekje = plek === null ? 0 : +(t() - plek).toFixed(1);

  /** Een beurt van het kind. hoe: "lees" | "tik" (tikt eerst op het kaartje) | "mee" (eerst de ballon, dan de zin). */
  const doe = async (hoe, wat) => {
    for (let i = 0; i < 30; i++) {                             // eerst uitlezen wat de dieren zeggen
      const s = await tot((q) => beurt(q) || q.knoppen?.verder, 40000, wat);
      if (beurt(s)) break;
      await wacht(1000 * Math.min(12, s.tekst.split(' ').length)); await spel.tik('verder').catch(() => {}); await wacht(250);
    }
    const s = await kijk(), r = { wat, zin: s.zinnen[0], fase: s.fase, op: t() }, oud = String(s.zinnen);
    m.zinnen.push(r);
    if (s.fase === 'slaapt') { await foto('slaapt'); await tot((q) => q.fase !== 'slaapt', 150000, 'het oor wordt wakker'); r.wachtte = +(t() - r.op).toFixed(1); }
    const q = await tot((x) => x.oor.nu === 'luistert' || x.fase === 'tikken' || x.fase === 'klaar', 15000, 'luisteren of tikken');
    r.begon = q.fase === 'luistert' ? 'luistert vanzelf' : q.fase; r.na = t();
    await foto(wat);
    if (q.fase === 'klaar') { await spel.tik('lees'); await tot((x) => x.oor.nu === 'luistert', 10000, 'na een tik op Lees voor'); }
    if (q.fase === 'tikken') {
      await wacht(2000); r.hoe = 'getikt';
      for (let i = 1; i <= (q.blad === 'leesding' ? q.zinnen.length : 1); i++) { await spel.tik('zin' + i); await wacht(900); }
    } else {
      await wacht(400);
      if (hoe === 'tik') {
        await spel.tik('woord1_1'); await wacht(600); await foto(wat + '-getikt');
        const x = await kijk(); r['een tik koos iets'] = x.fase !== 'luistert' || String(x.zinnen) !== oud || (x.pogingen || 0) > 0 ? 'JA' : 'nee';
        await tot((y) => y.oor.nu === 'luistert', 15000, 'het oor luistert weer'); await wacht(300);
      }
      if (hoe === 'mee' && q.tekst && opname(BALLON, q.tekst)) {
        await lees(q.tekst, BALLON); await wacht(700);
        const x = await kijk(); r.ballon = `${(x.mee || []).filter(Boolean).length} van ${(x.mee || []).length} woorden kleurden`; r['nog een keer?'] = (x.pogingen || 0) > 0 || x.tekst !== q.tekst ? 'JA' : 'nee';
        await foto(wat + '-mee'); await tot((y) => y.oor.nu === 'luistert', 15000, 'het oor luistert weer');
      }
      const n = Date.now(); for (const z of q.blad === 'leesding' ? q.zinnen : [q.zinnen[0]]) await lees(z);
      const e = await tot((x) => x.fase === 'af' || !x.blad || String(x.zinnen) !== oud || (x.pogingen || 0) > 0, 30000, 'er gebeurt iets met de zin');
      r.hoe = (e.pogingen || 0) > 0 && e.fase !== 'af' ? 'niet verstaan' : 'voorgelezen'; r['spreken en nakijken'] = +((Date.now() - n) / 1000).toFixed(1);
    }
    await tot((x) => !x.blad || !beurt(x) || String(x.zinnen) !== oud, 20000, 'de zin is klaar');
  };
  await doe('lees', 'de naam van het verhaal');
  if (STEM || tikt) { await doe('lees', 'eerste zin'); await doe(tikt ? 'lees' : 'tik', 'tweede zin'); await doe('mee', 'derde zin'); }
  m.fouten = [...new Set(spel.fouten)].filter((f) => !/^\s|^WARNING/.test(f)).slice(0, 4);
  const mis = [...m.fouten, ...m.zinnen.filter((z) => (tikt ? z.hoe !== 'getikt' : z.begon !== 'luistert vanzelf' || z.hoe !== 'voorgelezen' || z['nog een keer?'] === 'JA' || z['een tik koos iets'] === 'JA')).map((z) => `${z.wat}: ${z.begon}, ${z.hoe}`)];
  console.log(JSON.stringify(m, null, 1));
  if (uit) fs.writeFileSync(path.join(uit, 'bezoek.json'), JSON.stringify(m, null, 1));
  await Promise.race([spel.sluit(), wacht(3000)]);
  console.log(`${mbit} Mbit, processor ${cpu}x: iets te zien na ${m.beeld} s, de titel na ${m.titel} s, het oor na ${m.oor} s, ${m.plekje ? `${m.plekje} s in het plekje, ` : ''}de naam van het verhaal ${m.zinnen[0].hoe} op ${m.zinnen[0].na} s${m.zinnen[1] ? `, de eerste zin ${m.zinnen[1].hoe} op ${m.zinnen[1].na} s` : ''}`);
  console.log(mis.length ? 'BEZOEK FOUT: ' + mis.join('; ') : 'BEZOEK GOED'); process.exit(mis.length ? 1 : 0);
})().catch((e) => { console.log('BEZOEK FOUT: ' + e.message.slice(0, 500)); process.exit(1); });
