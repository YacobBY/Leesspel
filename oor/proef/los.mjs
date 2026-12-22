// SPDX-License-Identifier: GPL-3.0-or-later
// Losse proeven zonder browser: vergelijken, kiezen, wanneer een beurt af is, en het omrekenen van het tempo.
import assert from 'node:assert/strict';
import { woorden, volg, kies, genoeg } from '../volg.js';
import { Beurt, STILTE_S } from '../beurt.js';
import { Omreken } from '../omreken.js';

const HZ = 16000, STIL = new Float32Array(1600).map((_, i) => 0.0004 * Math.sin(i)), PRAAT = new Float32Array(1600).map((_, i) => 0.1 * Math.sin(i / 5));
const proeven = {
  'woorden'() {
    assert.deepEqual(woorden("Mag ik ’t glas, alsjeblieft?"), ['mag', 'ik', 't', 'glas', 'alsjeblieft']);
  },
  'volg: raak loopt gelijk met zin.split'() {
    assert.deepEqual(volg('De hond rent snel.', 'de hond rent').raak, [true, true, true, false]);
    assert.deepEqual(volg('De zee-egel - en de vis.', 'de zee egel en de vis').raak, [true, true, true, true, true, true]);
    assert.deepEqual(volg('We gaan buitenspelen.', 'we gaan buiten spelen').raak, [true, true, true]);
    assert.deepEqual(volg('Kom mee naar huis.', 'kom meenaar huis').raak, [true, true, true, true]);
    assert.deepEqual(volg('Wij zien de bakker.', 'de bakker').raak, [false, false, true, true]);
    assert.deepEqual(volg('Ik wil koek.', '').raak, [false, false, false]);
  },
  'kies'() {
    const r = (s) => [...s].map((c) => c === '1');
    assert.equal(kies([r('1111'), r('0000')]), 0);
    assert.equal(kies([r('1100'), r('1100')]), -1);               // even ver: niet te zeggen
    assert.equal(kies([r('10'), r('0000')]), -1);                 // een los woord is geen zin
    assert.equal(kies([r('1')]), 0);
    assert.equal(kies([r('110000')]), -1);
    assert.equal(genoeg(r('0011')), true); assert.equal(genoeg(r('0000')), false);
  },
  ...Object.fromEntries([[8000], [22050], [44100], [48000], [96000]].map(([van]) => [`omreken ${van}`, () => {
    const toon = (hz, tempo, s) => new Float32Array(tempo * s).map((_, i) => Math.sin(2 * Math.PI * hz * i / tempo));
    const door = (x) => { const o = new Omreken(van), uit = []; for (let i = 0; i < x.length; i += van / 10) uit.push(...o.voed(x.subarray(i, i + van / 10))); return uit; };
    const kracht = (x) => Math.sqrt(x.slice(2000, -2000).reduce((s, v) => s + v * v, 0) / (x.length - 4000));
    const uit = door(toon(1000, van, 3));
    assert.ok(Math.abs(uit.length - 3 * HZ) < 60, `lengte ${uit.length}`);
    const fout = kracht(uit.map((v, i) => v - Math.sin(2 * Math.PI * 1000 * i / HZ)));
    assert.ok(fout < 0.005, `een toon van 1 kHz blijft gelijk (fout ${fout.toFixed(4)})`);
    if (van > 22000) assert.ok(kracht(door(toon(10000, van, 3))) < 0.003, 'een toon van 10 kHz mag niet omklappen');
  }])),
  'beurt: stil terwijl de zin niet af is duurt lang, en kort als hij af is'() {
    const duur = (tekst) => {
      const b = new Beurt({ zinnen: ['De hond rent naar het park.'] });
      for (let i = 0; i < 10; i++) b.geluid(PRAAT);
      b.hoor([{ type: 'partial', open: tekst.split(' ').map((text, i) => ({ text, start: i / 10, end: (i + 1) / 10 })), tail: [] }]);
      let n = 0;
      while (!b.reden) { b.geluid(STIL); n++; }
      return [b.reden, n / 10];
    };
    assert.deepEqual(duur('de hond rent'), ['stilte', STILTE_S]);
    assert.deepEqual(duur('de hond naar het park'), ['stilte', 1]);
    assert.deepEqual(duur('de hond rent naar het park'), ['alles', 0.3]);
  },
  'volg: een woord dat twee keer op het bord staat hoort bij de eerste'() {
    const bord = 'Vanavond is het grote feest! Kom met je vlieger naar het strand. De wind doet de rest.', bij = (g) => volg(bord, g).raak.flatMap((r, i) => (r ? [i] : []));
    assert.deepEqual(bij('vanavond is het'), [0, 1, 2]); assert.deepEqual(bij('de'), [12]);
    assert.deepEqual(bij('kom met je vlieger naar het strand'), [5, 6, 7, 8, 9, 10, 11]);           // een regel overslaan mag
  },
  'volg: een kort woord na een lang woord krijg je niet cadeau, een samengesteld woord telt wel'() {
    const raak = (z, g) => volg(z, g).raak;
    assert.deepEqual(raak('Wie wil er nu een vlieger de lucht in?', 'wie wil er nu een vlieger').slice(-3), [false, false, false]);
    assert.deepEqual(raak('Ik weet het woord al!', 'ik weet het woord'), [true, true, true, true, false]);
    assert.ok(raak('Wil jij buitenspelen?', 'wil jij buiten spelen').every(Boolean)); assert.ok(raak('Wil jij buiten spelen?', 'wil jij buitenspelen').every(Boolean));
  },
  'beurt: een woord dat er even stond maakt de zin niet af, maar blijft wel gekleurd'() {
    const b = new Beurt({ zinnen: ['De hond rent.'] }), zeg = (t) => b.hoor([{ type: 'partial', open: t.split(' ').map((text) => ({ text, start: 0, end: 0 })), tail: [] }]);
    b.geluid(PRAAT); zeg('de hond rent'); zeg('de hond');
    for (let i = 0; i < 9; i++) assert.equal(b.geluid(PRAAT), null);
    assert.deepEqual(b.stand().zinnen[0].raak, [true, true, true]);
  },
  'beurt: drie zinnen die bijna gelijk zijn'() {
    const b = new Beurt({ zinnen: ['Ik ga naar huis.', 'Ik ga naar huis met jou.'] });
    b.geluid(PRAAT);
    b.hoor([{ type: 'partial', open: 'ik ga naar huis'.split(' ').map((text) => ({ text, start: 0, end: 0.1 })), tail: [] }]);
    let n = 0;
    while (!b.reden) { b.geluid(STIL); n++; }
    assert.equal(b.reden, 'stilte'); assert.equal(b.uitslag().keuze, 0); assert.ok(n >= 10);
  },
  'beurt: niets zeggen, en een ruizige kamer na een stille start'() {
    const b = new Beurt({ zinnen: ['Ik wil koek.'], maxS: 5 }), ruis = new Float32Array(1600).map((_, i) => 0.0042 * Math.sin(i));
    b.geluid(new Float32Array(1600));                              // sommige telefoons beginnen met nullen
    while (!b.reden) b.geluid(STIL);
    assert.equal(b.reden, 'te lang'); assert.equal(b.uitslag().keuze, -1);
    const c = new Beurt({ zinnen: ['Ik wil koek.'], maxS: 20 });
    c.geluid(new Float32Array(1600));
    for (let i = 0; i < 40; i++) c.geluid(ruis);
    assert.equal(c.stand().praat, false, 'geruis is na een paar tellen geen praten meer');
  },
};
let fout = 0;
for (const [naam, f] of Object.entries(proeven)) {
  try { f(); console.log('  goed  ' + naam); } catch (e) { fout++; console.log('  FOUT  ' + naam + '\n        ' + e.message.split('\n').slice(0, 6).join('\n        ')); }
}
console.log(fout ? `LOS: ${fout} fout` : `LOS GOED: ${Object.keys(proeven).length} proeven`);
process.exitCode = fout ? 1 : 0;
