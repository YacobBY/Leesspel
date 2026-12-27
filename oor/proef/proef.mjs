#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De blijvende proef van het oor: het echte oor.js, in een echte Chromium, met opnames in de nepmicrofoon. Ongeveer drie en een halve minuut.
//   node oor/proef/proef.mjs                    alles
//   node oor/proef/proef.mjs pauze draden       alleen de proeven met een van deze woorden in hun naam
//   node oor/proef/proef.mjs --praat            met alle getallen
//   node oor/proef/proef.mjs --open [poort]     alleen de server, om zelf voor te lezen (http://localhost:8792/proef/proef.html?laad)
// Nodig: oor/haal-modellen.sh gedraaid, en Playwright met Chromium (PLAYWRIGHT_PAD als het niet op de standaardplek staat).
import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
import { PROEF, OOR, leesWav, stilte, plak, knip, mompel, schrijfWav, serveer, browser } from './hulp.mjs';

const argv = process.argv.slice(2), praat = argv.includes('--praat'), filter = argv.filter((a) => !a.startsWith('--') && !/^\d+$/.test(a));
if (argv.includes('--open')) {
  const { url } = await serveer({ koppen: true }, +argv.find((a) => /^\d+$/.test(a)) || 8792);
  console.log(url + '?laad');
  await new Promise(() => {});
}
execFileSync(path.join(OOR, 'haal-modellen.sh'), { stdio: 'inherit' });
if (!filter.length) execFileSync(process.execPath, [path.join(PROEF, 'los.mjs')], { stdio: 'inherit' });

// ------------------------------------------------------------------ de opnames (wav/BRONNEN.md) en de zinnen erbij
const HAARSPELD = 'Probeer het eens met een haarspeld.', TENT = 'We slapen in een groene tent.';
const OREN = ['Zeg nou gewoon wat er is gebeurd.', 'Vos, jij liegt een beetje.', 'Je oren worden helemaal rood.'];
const VOGELS = ['En hij was zelf nog wel zo stil.', 'Hoe heet dat klein en aardig ding.', 'Met die zeldzame vogels in het slot.'];
const VOOR = 1;                                  // zoveel s stilte voor het lezen begint
const haarspeld = leesWav('haarspeld'), oren = leesWav('oren');
const GELUID = {
  haarspeld: plak(stilte(VOOR), haarspeld), tent: plak(stilte(VOOR), leesWav('tent')), oren: plak(stilte(VOOR), oren), vogels: plak(stilte(VOOR), leesWav('vogels')),
  stilte: stilte(3), mompel: plak(stilte(VOOR), mompel(leesWav('tent')), mompel(haarspeld)),
  laat: plak(stilte(4.5), oren),
  half: plak(stilte(VOOR), knip(haarspeld, 0, 1.25)),                                   // "Probeer het eens"
  pauze: plak(stilte(VOOR), knip(oren, 0, 0.84), stilte(2.2), knip(oren, 0.84, 9)),     // "Je oren ... worden helemaal rood"
  denk: plak(stilte(VOOR), knip(oren, 0, 1.62), stilte(4), knip(oren, 1.62, 9)),        // "Je oren worden helemaal ... rood"
};
const EIND = { haarspeld: 2.22, tent: 2, oren: 1.99, vogels: 2.17, half: 1.23, pauze: 1.99 + 2.2, denk: 1.99 + 4 };     // einde van het laatste woord in de opname

// ------------------------------------------------------------------ de proeven
const map = fs.mkdtempSync(path.join(os.tmpdir(), 'oor-proef-')), pad = (n) => path.join(map, n + '.wav');
for (const [n, x] of Object.entries(GELUID)) schrijfWav(pad(n), plak(x, stilte(0.3)));
const met = await serveer({ koppen: true }), zonder = await serveer({ koppen: false });
const uitslagen = [];
let fout = 0;

const vol = (r) => r.zinnen.some((z) => z.aantal === z.totaal);
const eis = (ja, wat) => { if (!ja) throw new Error(wat); };
const nooitTerug = (r) => { eis(r.terug === 0, `${r.terug} woorden verloren hun kleur`); eis(!r.fouten.length, r.fouten.join('; ')); };

/** Open de pagina met deze opname in de microfoon, laad het oor, en doe `doe`. */
async function proef(naam, { wav, server = met, mag, apparaat, vooraf, geladen = true, magFout = false }, doe) {
  if (filter.length && !filter.some((f) => naam.includes(f))) return;
  const b = await browser({ wav: wav && pad(wav), mag, apparaat, profiel: path.join(map, 'profiel') });
  const t0 = Date.now();
  try {
    if (vooraf) await b.page.addInitScript(vooraf);
    await b.page.goto(server.url);
    await b.page.waitForFunction('window.staat', null, { timeout: 10000 });
    const oor = geladen ? await b.page.evaluate(() => Oor.laad()) : null;
    const beurt = (zinnen, o = {}) => b.page.evaluate(([z, o_]) => beurt(z, o_), [zinnen, o]);
    const r = await doe({ ...b, oor, beurt });
    if (!magFout) eis(!b.fouten.length, 'fouten in de console: ' + b.fouten.join(' | ').slice(0, 300));
    let regel = '';
    if (r?.zinnen) {
      const na = EIND[wav] && r.ms - 1000 * (VOOR + EIND[wav]);
      regel = `${r.zinnen.map((z) => `${z.aantal}/${z.totaal}`).join(' ')}  keuze ${r.keuze}  ${r.reden}${na ? `, ${(na / 1000).toFixed(1)} s na het laatste woord` : ''}`;
          } else if (typeof r === 'string') regel = r;
    console.log(`  goed  ${naam.padEnd(44)} ${regel}`);
    if (praat) console.log('        ' + JSON.stringify(r));
    uitslagen.push(r);
  } catch (e) {
    fout++;
    console.log(`  FOUT  ${naam}  (${((Date.now() - t0) / 1000).toFixed(0)} s)\n        ${String(e.message || e).split('\n').slice(0, 6).join('\n        ')}`);
    if (b.fouten.length) console.log('        console: ' + b.fouten.join(' | ').slice(0, 400));
  } finally { await b.ctx.close(); }
}
const gelezen = (r, i, min = 0.6) => { nooitTerug(r); eis(r.keuze === i, `keuze ${r.keuze} in plaats van ${i}; gehoord: ${r.gehoord}`); eis(r.zinnen[i].aantal / r.zinnen[i].totaal >= min, `maar ${r.zinnen[i].aantal} woorden; gehoord: ${r.gehoord}`);
  eis(['alles', 'stilte'].includes(r.reden), 'reden ' + r.reden); return r; };
const niets = (r, reden) => { nooitTerug(r); eis(r.keuze === -1, `koos ${r.keuze}; gehoord: ${r.gehoord}`); eis(!vol(r), 'een zin is helemaal vol; gehoord: ' + r.gehoord); if (reden) eis(r.reden === reden, 'reden ' + r.reden); return r; };

try {
  console.log('met draden (COOP/COEP)');
  await proef('goede zin', { wav: 'haarspeld' }, async ({ oor, beurt }) => { eis(oor.draden > 1, 'geen draden: ' + JSON.stringify(oor)); return gelezen(await beurt([HAARSPELD]), 0, 0.8); });
  await proef('drie keuzes', { wav: 'oren' }, async ({ beurt }) => gelezen(await beurt(OREN), 2, 0.8));
  await proef('drie keuzes, echte lezer', { wav: 'vogels' }, async ({ beurt }) => gelezen(await beurt(VOGELS), 2));
  await proef('andere zin', { wav: 'tent' }, async ({ beurt }) => niets(await beurt([HAARSPELD]), 'stilte'));
  await proef('andere zin, drie keuzes', { wav: 'tent' }, async ({ beurt }) => niets(await beurt(OREN), 'stilte'));
  await proef('stilte', { wav: 'stilte' }, async ({ beurt }) => { const r = niets(await beurt(OREN, { opties: { maxS: 5 } }), 'te lang'); eis(r.zinnen.every((z) => !z.aantal), 'er kleurde iets bij stilte'); return r; });
  await proef('gemompel', { wav: 'mompel' }, async ({ beurt }) => niets(await beurt(OREN, { opties: { maxS: 12 } })));
  await proef('half gelezen', { wav: 'half' }, async ({ beurt }) => {
    const r = await beurt([HAARSPELD]);
    nooitTerug(r); eis(r.reden === 'stilte', 'reden ' + r.reden); eis(r.zinnen[0].aantal >= 2 && r.zinnen[0].aantal <= 4, `${r.zinnen[0].aantal} woorden; gehoord: ${r.gehoord}`);
    eis(r.ms > 1000 * (VOOR + EIND.half + 2.5), 'brak te vroeg af'); return r;
  });
  await proef('nadenken midden in de zin (pauze 2,2 s)', { wav: 'pauze' }, async ({ beurt }) => gelezen(await beurt(OREN), 2, 0.8));
  await proef('nadenken voor het laatste woord (pauze 4 s)', { wav: 'denk' }, async ({ beurt }) => {
    const r = gelezen(await beurt(OREN), 2, 1); eis(r.kleur[2].at(-1) > 1000 * (VOOR + 1.62 + 4), `het laatste woord kleurde al na ${r.kleur[2].at(-1)} ms`); return r; });
  await proef('een ander lidwoord', { wav: 'haarspeld' }, async ({ beurt }) => {
    const r = gelezen(await beurt([HAARSPELD.replace(' een ', ' de ')]), 0, 0.8), z = r.zinnen[0]; eis(!z.raak[4] && z.anders[4], 'er klonk "een", maar "de" kleurde; gehoord: ' + r.gehoord); eis(r.reden === 'alles', 'reden ' + r.reden); return r; });
  await proef('knop Klaar', { wav: 'half' }, async ({ beurt }) => { const r = await beurt([HAARSPELD], { bij: { ms: 2600, doe: 'Oor.klaar()' } }); nooitTerug(r); eis(r.reden === 'knop', 'reden ' + r.reden); eis(r.zinnen[0].aantal >= 2, 'gehoord: ' + r.gehoord); return r; });
  await proef('stop geeft geen uitslag; daarna gewoon verder', { wav: 'stilte' }, ({ page }) => page.evaluate(async () => {
    await Oor.open();
    let n = 0;
    Oor.luister(['Ik wil koek.'], { opKlaar() { n++; } });
    await new Promise((ok) => setTimeout(ok, 500));
    Oor.stop(); Oor.klaar(); Oor.stop();
    const u = await beurt(['Ik wil koek.'], { opties: { maxS: 1 } });
    if (n) throw new Error('toch een uitslag');
    if (u.reden !== 'te lang') throw new Error('reden ' + u.reden);
    return 'ok';
  }));

  console.log('zonder draden (geen COOP/COEP)');
  await proef('een draad: goede zin', { wav: 'haarspeld', server: zonder }, async ({ oor, beurt }) => { eis(oor.draden === 1, 'draden ' + oor.draden); return gelezen(await beurt([HAARSPELD]), 0, 0.8); });
  await proef('een draad: drie keuzes', { wav: 'oren', server: zonder }, async ({ beurt }) => gelezen(await beurt(OREN), 2, 0.8));
  await proef('een draad: andere zin', { wav: 'tent', server: zonder }, async ({ beurt }) => niets(await beurt(OREN), 'stilte'));

  console.log('de microfoon');
  // Net als Firefox: een AudioContext op een ander tempo dan de microfoon wil de browser niet aansluiten.
  const EIGENWIJS = (hz) => `{ const Echt = AudioContext; window.AudioContext = class extends Echt { constructor(o = {}) { super(o.sampleRate ? o : { sampleRate: ${hz} }); this.vast = !!o.sampleRate; }
    createMediaStreamSource(s) { if (this.vast) throw new DOMException('ander tempo', 'NotSupportedError'); return super.createMediaStreamSource(s); } }; }`;
  for (const hz of [48000, 44100]) await proef(`microfoon alleen op ${hz} Hz: zelf omrekenen`, { wav: 'oren', vooraf: EIGENWIJS(hz) }, async ({ beurt }) => { const r = gelezen(await beurt(OREN), 2, 0.8); eis(r.tempo === hz, 'tempo ' + r.tempo); return r; });
  const weiger = ({ page }) => page.evaluate(() => Oor.open().then(() => 'open', (e) => `${e.soort} (${e.name})`));
  await proef('toestemming geweigerd', { mag: false, geladen: false }, async (b) => { const s = await weiger(b); eis(s.startsWith('geweigerd'), s); return s; });
  await proef('geen microfoon', { apparaat: false, geladen: false }, async (b) => { const s = await weiger(b); eis(s.startsWith('geen microfoon'), s); return s; });
  const LASTIG = (doe) => `{ const m = navigator.mediaDevices, g = m.getUserMedia.bind(m); window.keer = 0; m.getUserMedia = (w) => { keer++; ${doe}; return g(w); }; }`;
  const BEZET = (n) => LASTIG(`if (keer <= ${n}) return Promise.reject(new DOMException('bezet', 'NotReadableError'))`);
  await proef('een keer bezet: nog eens proberen', { wav: 'oren', vooraf: BEZET(1), geladen: false }, async (b) => { const s = await weiger(b); eis(s === 'open', s); return s; });
  await proef('bezet en het blijft bezet', { wav: 'oren', vooraf: BEZET(9), geladen: false }, async (b) => { const s = await weiger(b); eis(s.startsWith('bezet'), s); eis(await b.page.evaluate(() => keer) === 2, 'niet twee keer gevraagd'); return s; });
  await proef('een poging die hangt houdt de volgende niet op', { wav: 'oren', vooraf: LASTIG('if (keer === 1) return new Promise(() => {})'), geladen: false }, async ({ page }) => {
    const ms = await page.evaluate(async () => { Oor.open().catch(() => {}); await new Promise((ok) => { setTimeout(ok, 300); }); Oor.sluit(); const t = performance.now(); await Oor.open(); return Math.round(performance.now() - t); });
    eis(ms < 1500, `pas na ${ms} ms`); return `open na ${ms} ms`;
  });
  const HAAK = `{ const g = navigator.mediaDevices.getUserMedia.bind(navigator.mediaDevices); window.stromen = []; navigator.mediaDevices.getUserMedia = async (w) => { const s = await g(w); stromen.push(s); return s; };
    const Echt = AudioContext; window.contexten = []; window.AudioContext = class extends Echt { constructor(o) { super(o); contexten.push(this); } }; }`;
  await proef('naar de achtergrond en terug', { wav: 'oren', vooraf: HAAK }, async ({ page, beurt }) => {
    const wissel = (weg) => page.evaluate((w) => { Object.defineProperty(document, 'hidden', { configurable: true, value: w }); Object.defineProperty(document, 'visibilityState', { configurable: true, value: w ? 'hidden' : 'visible' }); document.dispatchEvent(new Event('visibilitychange')); }, weg);
    const bezig = beurt(OREN);
    await page.waitForTimeout(1600);
    await wissel(true);
    await page.waitForTimeout(4000);                         // langer dan de stilte die een beurt afbreekt
    eis(await page.evaluate(() => stromen.length === 1 && stromen[0].getTracks().every((t) => t.readyState === 'ended')), 'de microfoon bleef aan op de achtergrond');
    await wissel(false);                                     // de nepmicrofoon begint de opname nu opnieuw
    const r = gelezen(await bezig, 2, 0.8);
    eis(await page.evaluate(() => stromen.length) === 2, 'de microfoon ging niet opnieuw open'); return r;
  });
  await proef('AudioContext opgeschort', { wav: 'laat', vooraf: HAAK }, async ({ page, beurt }) => {
    const bezig = beurt(OREN);
    await page.waitForTimeout(700);
    await page.evaluate(() => contexten.at(-1).suspend());        // na twee tellen zonder geluid zet het oor hem weer aan
    return gelezen(await bezig, 2, 0.8);
  });
  await proef('snel openen, sluiten en weer openen', { wav: 'oren', vooraf: HAAK }, async ({ page, beurt }) => {
    const s = await page.evaluate(async () => {
      const a = Oor.open(); Oor.sluit();
      const b = Oor.open(), c = Oor.open();
      const r = await Promise.allSettled([a, b, c]);
      return r.map((x) => x.status).join() + ' ' + stromen.filter((x) => x.getTracks()[0].readyState === 'live').length;
    });
    eis(s === 'rejected,fulfilled,fulfilled 1', s);
    await page.evaluate(() => Oor.sluit());
    eis(await page.evaluate(() => stromen.every((x) => x.getTracks()[0].readyState === 'ended')), 'er bleef een microfoon aan');
    return gelezen(await beurt(OREN), 2, 0.8);
  });
  await proef('microfoon valt weg en komt niet terug', { wav: 'stilte', vooraf: HAAK }, async ({ page, beurt }) => {
    const bezig = beurt(OREN);
    await page.waitForTimeout(700);
    await page.evaluate(() => { navigator.mediaDevices.getUserMedia = async () => { throw new DOMException('weg', 'NotFoundError'); }; stromen[0].getTracks().forEach((t) => t.stop()); });
    const r = await bezig; eis(r.reden === 'fout', 'reden ' + r.reden); eis(r.ms < 8000, `pas na ${r.ms} ms`); return r;
  });

  console.log('laden');
  await proef('de tweede keer uit de opslag', { }, async ({ page }) => { await page.reload(); await page.waitForFunction('window.staat'); const r = await page.evaluate(() => Oor.laad()); eis(r.uitOpslag, 'haalde het opnieuw op'); return 'uit de opslag'; });
  await proef('beschadigd bestand, daarna lukt het', { geladen: false, magFout: true }, async ({ page }) => {
    const s = await serveer({ koppen: true, stuk: (n, d) => (n.includes('silero') ? Buffer.concat([d.subarray(0, 5000), Buffer.from('kapot'), d.subarray(5005)]) : d) });
    try {
      await page.goto(s.url); await page.waitForFunction('window.staat');
      const f = await page.evaluate(() => Oor.laad().then(() => 'geladen', (e) => e.message));
      eis(/beschadigd/.test(f), f);
      s.o.stuk = null;
      eis((await page.evaluate(() => Oor.laad())).draden > 0, 'laadt daarna niet'); return f;
    } finally { s.dicht(); }
  });

  console.log('snelheid (de CPU-rem van de browser remt alleen de pagina, niet de rekendraad; "rekendraad Nx" doen we daarom zelf)');
  const PAGINA = () => { const t = performance.now(); let x = 0; for (let i = 0; i < 3e7; i++) x += Math.sqrt(i); return performance.now() - t; };
  for (const [draden, server, remmen] of [['draden', met, [1, 4, 6]], ['een draad', zonder, [1, 4]]]) for (const rem of remmen) {
    await proef(`trager ${rem}x, ${draden}`, { wav: 'oren', server, geladen: false }, async ({ page, cdp, beurt }) => {
      const los = await page.evaluate(PAGINA);
      server.o.rem = rem;
      try {
        await page.reload(); await page.waitForFunction('window.staat');
        await page.evaluate(() => Oor.laad());
        await cdp.send('Emulation.setCPUThrottlingRate', { rate: rem });
        const pagina = await page.evaluate(PAGINA) / los, m = await page.evaluate(() => Oor.meet()), r = await beurt(OREN);
        gelezen(r, 2, 0.6);
        if (praat) console.log('        ' + JSON.stringify(r));
        // De tweede beurt: het oor weet nu wat de stroompas hier kost. Is dat te veel, dan begint het zonder (tinyasr-werker.js, STROOM_DUUR).
        await page.evaluate(() => Oor.sluit());
        const r2 = await beurt(OREN);
        gelezen(r2, 2, 0.6);
        if (praat) console.log('        ' + JSON.stringify(r2));
        eis(r.meting.stroom === true, 'de eerste beurt hoort met de stroompas te beginnen');
        // De meting hierboven geeft wat de stroompas na vier tellen kost; in een korte beurt is dat minder. Vandaar de ruime grenzen.
        if (m.stroomMsPerS > 1100) eis(r2.meting.stroom === false, `de stroompas kost ${m.stroomMsPerS} ms per s, en de tweede beurt begon er toch mee`);
        if (m.stroomMsPerS < 400) eis(r2.meting.stroom === true, `de stroompas kost maar ${m.stroomMsPerS} ms per s, en de tweede beurt begon zonder`);
        const na = (q) => `eerste kleur ${((q.kleur[2].find((k) => k !== null) - 1000 * (VOOR + 0.48)) / 1000).toFixed(1)} s na het eerste woord, uitslag ${((q.ms - 1000 * (VOOR + EIND.oren)) / 1000).toFixed(1)} s na het laatste (${q.zinnen[2].aantal}/5, ${q.reden})`;
        return `pagina ${pagina.toFixed(1)}x trager; stroompas ${m.stroomMsPerS}, volledige pas ${m.volMsPerS} ms per s; ${na(r)}; tweede beurt ${r2.meting.stroom ? 'met' : 'zonder'} stroompas: ${na(r2)}`;
      } finally { server.o.rem = 0; }
    });
  }
} finally {
  met.dicht(); zonder.dicht();
  fs.rmSync(map, { recursive: true, force: true });
}
console.log(fout ? `PROEF FOUT: ${fout} van ${fout + uitslagen.length}` : `PROEF GOED: ${uitslagen.length} proeven`);
process.exit(fout ? 1 : 0);
