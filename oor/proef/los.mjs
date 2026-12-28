// SPDX-License-Identifier: GPL-3.0-or-later
// Losse proeven zonder browser: vergelijken, kiezen, wanneer een beurt af is, en het omrekenen van het tempo.
import assert from 'node:assert/strict';
import { woorden, volg, kies, genoeg } from '../volg.js';
import { Beurt, STILTE_S, DENK_S } from '../beurt.js';
import { Omreken } from '../omreken.js';

const HZ = 16000, STIL = new Float32Array(1600).map((_, i) => 0.0004 * Math.sin(i)), PRAAT = new Float32Array(1600).map((_, i) => 0.1 * Math.sin(i / 5));
const BORD = 'Vanavond is het grote feest! Kom met je vlieger naar het strand. De wind doet de rest.';
/** Wat er kleurt: een X per gehoord woord, een ~ waar een ander lidwoord klonk. */
const kleurt = (zin, gehoord, vanaf) => { const v = volg(zin, gehoord, vanaf); return v.raak.map((r, i) => (r ? 'X' : v.anders[i] ? '~' : '.')).join(''); };
/** Een beurt waarin elke halve tel een woord begint, met stem tot `praat`. */
const beurt = (zin, tekst, praat, o = {}) => {
  const b = new Beurt({ zinnen: [zin], ...o });
  while (b.tijd < praat - 1e-6) b.geluid(PRAAT);
  b.hoor([{ type: 'partial', open: tekst.split(' ').map((text, i) => ({ text, start: 0.5 * i, end: 0.5 * i + 0.3 })), tail: [] }]);
  return b;
};
const totReden = (b) => { let n = 0; while (!b.reden) { b.geluid(STIL); n++; } return [b.reden, n / 10]; };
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
  'volg: een los woordje dat verderop nog eens staat zegt niets'() {
    assert.equal(kleurt(BORD, 'vanavond is het vanavond is het'), 'XXX..............');
    assert.equal(kleurt(BORD, 'vanavond is het het grote feest'), 'XXXXX............');
    assert.equal(kleurt(BORD, 'de'), '.................');                        // de regel begint niet met "de"
    assert.equal(kleurt(BORD, 'vanavond is het grote feest de'), 'XXXXX............');
    assert.equal(kleurt('De wind doet de rest.', 'de de'), 'X....');              // stotteren
    assert.equal(kleurt('De wind doet de rest.', 'de wind doet de rest'), 'XXXXX');
  },
  'volg: een regel overslaan mag, met steun'() {
    assert.equal(kleurt(BORD, 'vanavond is het grote feest de wind'), 'XXXXX.......XX...');
    assert.equal(kleurt(BORD, 'de wind doet de rest'), '............XXXXX');
    assert.equal(kleurt(BORD, 'vanavond strand'), 'X..........X.....');           // een lang woord is steun genoeg
  },
  'volg: twee regels die gelijk beginnen'() {
    const z = 'Ik heb een hoed. Ik heb een steel.';
    assert.equal(kleurt(z, 'ik heb een ik heb een hoed'), 'XXXX....');             // regel 1 opnieuw
    assert.equal(kleurt(z, 'ik heb een hoed ik heb een'), 'XXXXXXX.');
    assert.equal(kleurt(z, 'ik heb een hoed ik heb een hoed'), 'XXXXXXX.');
    assert.equal(kleurt(z, 'ik heb een ik heb een steel'), 'XXX.XXXX');            // "hoed" niet verstaan: pas bij "steel" is het zeker
    assert.equal(kleurt(BORD, 'vanavond is het grote feest kom met vanavond is het grote'), 'XXXXXXX..........');
  },
  'volg: het laatste woord lijkt op een eerder woord'() {
    assert.equal(kleurt('Wat zit daar in je haar?', 'wat zit daar in haar'), 'XXXX.X');
    assert.equal(kleurt('Kaas, het is vast weer kaas!', 'kaas het is vast kaas'), 'XXXX.X');
    assert.equal(kleurt('Het is klaar. Daag. Doei.', 'het is klaar doei'), 'XXX.X');
    assert.equal(kleurt('Kaas, het is vast weer kaas!', 'kaas het is kaas het is'), 'XXX...');
  },
  'volg: verder gaan waar het kind was'() {
    assert.equal(kleurt('Ik wil heel graag een stuk koek.', 'koek'), '.......');
    assert.equal(kleurt('Ik wil heel graag een stuk koek.', 'koek', 6), '......X');
  },
  'volg: een ander lidwoord'() {
    assert.equal(kleurt('Kom bij de grote boot.', 'kom bij het grote boot'), 'XX~XX');
    assert.equal(kleurt('De wind doet de rest.', 'het wind doet het rest'), '~XX~X');
    assert.equal(kleurt('De wind doet de rest.', 'het wind de wind doet de rest'), 'XXXXX');       // verbeterd: dan telt het gewoon
    assert.equal(kleurt('De wind doet de rest.', 'wind doet rest'), '.XX.X');      // niets gehoord is geen ander lidwoord
    assert.equal(kleurt('Dat is een uil.', 'dat is één uil'), 'XXXX');
    assert.equal(kleurt('Is het koud?', "is 't koud"), 'XXX');
    assert.equal(kleurt('Het is niet eens koud.', 'het is een'), 'XX...');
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
    assert.deepEqual(duur('de hond rent'), ['stilte', DENK_S]);
    assert.deepEqual(duur('de hond naar het park'), ['stilte', 1]);
    assert.deepEqual(duur('de hond rent naar het park'), ['alles', 0.4]);
  },
  'volg: een woord dat twee keer op het bord staat hoort bij de eerste'() {
    const bord = 'Vanavond is het grote feest! Kom met je vlieger naar het strand. De wind doet de rest.', bij = (g) => volg(bord, g).raak.flatMap((r, i) => (r ? [i] : []));
    assert.deepEqual(bij('vanavond is het'), [0, 1, 2]); assert.deepEqual(bij('de wind'), [12, 13]);
    assert.deepEqual(bij('kom met je vlieger naar het strand'), [5, 6, 7, 8, 9, 10, 11]);           // een regel overslaan mag
  },
  'volg: een kort woord na een lang woord krijg je niet cadeau, een samengesteld woord telt wel'() {
    const raak = (z, g) => volg(z, g).raak;
    assert.deepEqual(raak('Wie wil er nu een vlieger de lucht in?', 'wie wil er nu een vlieger').slice(-3), [false, false, false]);
    assert.deepEqual(raak('Ik weet het woord al!', 'ik weet het woord'), [true, true, true, true, false]);
    assert.ok(raak('Wil jij buitenspelen?', 'wil jij buiten spelen').every(Boolean)); assert.ok(raak('Wil jij buiten spelen?', 'wil jij buitenspelen').every(Boolean));
  },
  'beurt: nadenken voor het laatste woord, of het eind onverstaanbaar gelezen'() {
    assert.deepEqual(totReden(beurt('De hond rent naar het park.', 'de hond rent naar het', 2.4)), ['stilte', DENK_S]);
    assert.deepEqual(totReden(beurt('De hond rent naar het park.', 'de hond rent naar het', 3.2)), ['stilte', STILTE_S]);
    assert.deepEqual(totReden(beurt('De hond rent naar het park.', 'uh', 1)), ['stilte', STILTE_S]);      // geen woord van ons
    assert.deepEqual(totReden(beurt('De hond rent naar het park.', 'de hond rent naar het', 2.4, { stilteS: 30, maxS: 60 })), ['stilte', 30]);
    const b = beurt('De hond rent naar het park.', 'de hond rent naar het', 2.4);
    for (let i = 0; i < 40; i++) assert.equal(b.geluid(STIL), null);
    b.geluid(PRAAT); b.hoor([{ type: 'commit', words: [{ text: 'De hond rent naar het park.', start: 0, end: 6.5 }] }]);
    assert.deepEqual(totReden(b), ['alles', 0.4]);
  },
  'beurt: een woord dat de herkenner in de stilte schrijft telt niet, tot er iets klinkt'() {
    const b = beurt('De hond rent naar het park.', 'de hond rent naar het', 2.4), zeg = (t) => b.hoor([{ type: 'partial', open: ['De', 'hond', 'rent', 'naar', 'het', 'park.'].map((text, i) => ({ text, start: i < 5 ? 0.5 * i : t, end: t })), tail: [] }]);
    for (let i = 0; i < 20; i++) b.geluid(STIL);
    zeg(3.4); assert.deepEqual([b.raak[0].at(-1), b.vol, b.doorgelezen(0)], [false, null, false]);
    for (let i = 0; i < 3; i++) b.geluid(PRAAT); zeg(4.4); assert.deepEqual(totReden(b), ['alles', 0.4]);
  },
  'beurt: een ander woord dan het laatste is ook doorlezen'() {
    const door = (t) => { const b = beurt('De hond rent naar het park.', t, 2.7); for (let i = 0; i < 7; i++) b.geluid(STIL); return b.doorgelezen(0); };
    assert.deepEqual([door('de hond rent naar het paard'), door('de hond rent naar het p')], [true, false]);
  },
  'beurt: twee keer hetzelfde woord maakt de zin niet af'() {
    const b = beurt('Doe jij de deur open, of doe ik de deur?', 'doe jij de deur', 2);
    assert.equal(b.raak[0].at(-1), false); assert.equal(b.vol, null);
  },
  'beurt: na een sprong kleurt een woord pas als het blijft staan of vastligt'() {
    const zeg = (b, type, t) => { const w = t.split(' ').map((text, i) => ({ text, start: i / 10, end: i / 10 })); b.hoor([type === 'commit' ? { type, words: w } : { type, open: w, tail: [] }]); }, n = (b) => b.raak[0].filter(Boolean).length;
    const b = new Beurt({ zinnen: [BORD] });
    b.geluid(PRAAT); zeg(b, 'partial', 'de wind'); assert.equal(n(b), 0);
    zeg(b, 'partial', 'vanavond'); for (let i = 0; i < 10; i++) b.geluid(PRAAT);
    assert.deepEqual([n(b), b.raak[0][0]], [1, true]);
    const c = new Beurt({ zinnen: [BORD] });
    c.geluid(PRAAT); zeg(c, 'partial', 'de wind'); for (let i = 0; i < 9; i++) c.geluid(PRAAT);
    assert.equal(n(c), 2);
    const d = new Beurt({ zinnen: [BORD] });
    d.geluid(PRAAT); zeg(d, 'commit', 'de wind'); assert.equal(n(d), 2);
  },
  'beurt: een lidwoord uit de eerste gok dat meteen weer weg is kleurt niet'() {
    const b = new Beurt({ zinnen: ['Kom bij de boot.'] }), zeg = (t) => b.hoor([{ type: 'partial', open: t.split(' ').map((text) => ({ text, start: 0, end: 0 })), tail: [] }]);
    b.geluid(PRAAT); zeg('kom bij de'); for (let i = 0; i < 3; i++) b.geluid(PRAAT);
    zeg('kom bij het boot'); for (let i = 0; i < 9; i++) b.geluid(PRAAT);
    assert.deepEqual([b.raak[0], b.anders[0]], [[true, true, false, true], [false, false, true, false]]);
  },
  'beurt: een ander lidwoord houdt de zin niet op, en kleurt niet'() {
    const b = beurt('De hond rent naar het park.', 'de hond rent naar de park', 3);
    assert.deepEqual(totReden(b), ['alles', 0.4]);
    const u = b.uitslag(), z = u.zinnen[0]; assert.equal(u.keuze, 0);
    assert.deepEqual([z.raak, z.anders], [[true, true, true, true, false, true], [false, false, false, false, true, false]]);
  },
  'beurt: een woord dat er even stond maakt de zin niet af, maar blijft wel gekleurd'() {
    const b = new Beurt({ zinnen: ['De hond rent hard.'] }), zeg = (t) => b.hoor([{ type: 'partial', open: t.split(' ').map((text) => ({ text, start: 0, end: 0 })), tail: [] }]);
    b.geluid(PRAAT); zeg('de hond rent hard'); zeg('de hond');          // het laatste woord stond er te kort: dat kleurt nog niet
    for (let i = 0; i < 9; i++) assert.equal(b.geluid(PRAAT), null);
    assert.deepEqual(b.stand().zinnen[0].raak, [true, true, true, false]);
  },
  'beurt: het laatste woord komt eraan voor het kleurt'() {
    const b = new Beurt({ zinnen: ['De hond rent hard.'] }), zeg = (t) => b.hoor([{ type: 'partial', open: t.split(' ').map((text) => ({ text, start: 0, end: 0 })), tail: [] }]);
    const z = () => { const s = b.stand().zinnen[0]; return [s.raak.map(Number).join(''), s.komt.map(Number).join('')]; };
    b.geluid(PRAAT); zeg('de hond rent');
    assert.deepEqual(z(), ['0110', '1000']);                             // een lidwoord wacht ook even
    zeg('de hond rent hard');
    assert.deepEqual(z(), ['0110', '1001']);                             // gehoord, nog niet gekleurd: het spel laat zien dat het eraan komt
    zeg('de hond rent'); assert.deepEqual(z(), ['0110', '1000']);        // het stond er maar even
    zeg('de hond rent hard'); for (let i = 0; i < 3; i++) b.geluid(PRAAT);
    assert.deepEqual(z(), ['0110', '1001']);
    b.geluid(PRAAT); assert.deepEqual(z(), ['0111', '1000']);            // na VAST_S kleurt het
    assert.deepEqual(b.uitslag().zinnen[0].komt, [false, false, false, false]);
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
