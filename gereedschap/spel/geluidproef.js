#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Blijft het geluid doen wat het moet? De automatische speler speelt met het geluid uit; deze proef luistert mee aan de uitgang van de browser. Na elke stap een tik op iets dat klinkt.
//   node gereedschap/spel/geluidproef.js --map tmp/x/web [--browser firefox|webkit]         laatste regel: GELUID GOED of GELUID FOUT
// Stappen: de microfoon een paar keer open en dicht, de pagina steeds even weg (ook met de microfoon open, ook twee keer achter elkaar), en een browser die het geluid zelf stillegt.
'use strict';
const { start, wacht } = require('./besturing.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; };

/** In de pagina, voor alles: een meter vlak voor de luidspreker van elke AudioContext (niet die van de microfoon, 16 kHz). */
function meter() {
  const w = window.geluidmeter = { top: 0 }, bij = new WeakMap(), oud = AudioNode.prototype.connect;
  AudioNode.prototype.connect = function (naar, ...rest) {
    if (naar instanceof AudioDestinationNode && this.context.sampleRate !== 16000) {
      let a = bij.get(this.context);
      if (!a) {
        bij.set(this.context, a = this.context.createAnalyser());
        const golf = new Float32Array(a.fftSize = 2048);
        setInterval(() => { a.getFloatTimeDomainData(golf); for (const x of golf) w.top = Math.max(w.top, Math.abs(x)); }, 40);
      }
      oud.call(this, a);
    }
    return oud.call(this, naar, ...rest);
  };
}

(async () => {
  const browser = opt('browser', 'chromium'), spel = await start({ map: opt('map'), browser, oor: 'echt', mond: browser === 'webkit', vraag: { proef: 1, rust: 1 } }), p = spel.page;
  await p.addInitScript(meter);
  await spel.open(); await spel.begonnen();
  let fout = 0;
  const klinkt = async (naam) => {
    const k = Object.keys((await spel.stand()).knoppen), id = ['schaap1', 'schaap2', 'eend1', 'molen', 'dorp'].find((x) => k.includes(x));
    if (!id) throw new Error('niets op de titel dat klinkt: ' + k);
    await p.evaluate(() => { window.geluidmeter.top = 0; });
    await spel.tik(id); await wacht(1200);
    const m = await p.evaluate(() => ({ top: +window.geluidmeter.top.toFixed(3), alle: window.leesSchil.audio.map((c) => `${c.state}@${c.sampleRate}`).join(' ') }));
    if (m.top <= 0.003) fout++;
    console.log((m.top > 0.003 ? 'klinkt  ' : 'STIL    ') + naam.padEnd(32), m.top, m.alle);
  };
  const mic = (doe) => p.evaluate(async (d) => { const { Oor } = await import('./oor/oor.js'); try { await Oor[d](); return ''; } catch (e) { return e.name; } }, doe);
  await klinkt('begin');
  for (let i = 1; i <= 3; i++) {
    const r = await mic('open'); if (r) console.log('        (geen microfoon hier: ' + r + ')');
    await wacht(400); await klinkt('microfoon open ' + i); await mic('sluit'); await wacht(300); await klinkt('microfoon dicht ' + i);
  }
  for (let i = 1; i <= 2; i++) { await spel.weg(600); await wacht(300); await klinkt('even weg ' + i); }
  await mic('open'); await spel.weg(600); await wacht(400); await klinkt('weg met de microfoon open'); await mic('sluit');
  await p.evaluate(() => { for (const v of ['hidden', 'hidden', 'visible']) { Object.defineProperty(document, 'visibilityState', { configurable: true, get: () => v }); document.dispatchEvent(new Event('visibilitychange')); } });
  await wacht(400); await klinkt('twee keer weg, een keer terug');
  await p.evaluate(() => window.leesSchil.audio[0].suspend()); await wacht(200); await klinkt('de browser legde het stil');
  await spel.sluit();
  console.log(fout ? `GELUID FOUT: ${fout} keer stil` : 'GELUID GOED'); process.exit(fout ? 1 : 0);
})().catch((e) => { console.log('GELUID FOUT', e.message); process.exit(1); });
