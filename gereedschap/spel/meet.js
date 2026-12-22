#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// MEET het spel: laadtijd, beelden per seconde bij stilstaan, lopen en luisteren, tijd per plekwissel, geheugen, en hoe groot alles is.
//   gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/meet.js --map tmp/x/web         (in een gewone export alleen het laden: die laat zich niet van plek sturen)
//   node gereedschap/spel/meet.js --map tmp/x/web --cpu 4               een telefoon: de processor vier keer zo traag
//   node gereedschap/spel/meet.js --map tmp/x/web --oor echt --wav a.wav   met het echte oor erbij (tekenen en luisteren tegelijk)
// Opties:  --browser chromium|webkit (webkit = Safari; dan alleen --oor nep of geen)   --gl auto|soft|gpu   --toestel telefoon|...   --zichtbaar
//          --verhaal aflevering2 (haar plekken, in haar jaargetijde, met haar pakketten; gewoonlijk aflevering 1 vanaf het allereerste begin)
//          --rem 1100000 (een lijn van 9 Mbit/s)   --scherp 2 (minder pixels)   --wissels 30   --uit meting.json   --foto map   --keer 1
// Op de MacBook (echte grafische kaart, ARM):  gereedschap/spel/meet.js --mac [zelfde opties] zet deze map en de export daar neer, meet daar
//          en toont hier de uitkomst. Alleen wat veranderd is gaat over de lijn.
// De beeldtijd komt van requestAnimationFrame in de pagina: een browser zonder scherm loopt op hoogstens 60 per seconde. Grenzen: PLAN.md, keurmoment 6.
'use strict';
const fs = require('fs'), os = require('os'), path = require('path'), zlib = require('zlib');
const { execFileSync, spawnSync } = require('child_process');
const { start, wacht, uitPakket, naarVerhaal, opMac } = require('./besturing.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; }, vlag = (n) => argv.includes('--' + n);
const MB = 1024 * 1024;
class Gewoon extends Error {}

const lees = (f) => { try { return fs.readFileSync(f, 'utf8'); } catch { return ''; } };
/** Wat alle processen van deze browser samen echt gebruiken (gedeeld geheugen naar rato), in MB per soort. */
async function geheugen(spel) {
  let lijst;
  await spel.cdp?.send('HeapProfiler.collectGarbage').catch(() => {});
  if (spel.cdp) lijst = (await (await spel.browser.newBrowserCDPSession()).send('SystemInfo.getProcessInfo')).processInfo.map((p) => [p.id, p.type]);
  else if (process.platform === 'darwin') lijst = execFileSync('ps', ['-axo', 'pid=,command=']).toString().split('\n').filter((r) => /ms-playwright\/webkit/.test(r)).map((r) => [+r.trim().split(' ')[0], (r.match(/WebKit\.(\w+)/) || [, 'webkit'])[1]]);
  else return null;
  const uit = {};
  for (const [pid, soort] of lijst) {
    let kb = 0;
    if (process.platform === 'linux') kb = +(lees(`/proc/${pid}/smaps_rollup`).match(/^Pss:\s+(\d+)/m) || [])[1] || 0;
    else {
      const t = spawnSync('footprint', ['-p', String(pid), '-f', 'bytes'], { encoding: 'utf8' }).stdout || '', m = t.match(/Footprint:\s+(\d+)/i);
      kb = m ? +m[1] / 1024 : +(spawnSync('ps', ['-o', 'rss=', '-p', String(pid)], { encoding: 'utf8' }).stdout || 0);
    }
    uit[soort] = Math.round(((uit[soort] || 0) + kb / 1024) * 10) / 10;
  }
  uit.samen = Math.round(Object.values(uit).reduce((a, b) => a + b, 0));
  return uit;
}

/** Beeldtijden in de pagina, terwijl `intussen` loopt. */
async function beelden(spel, ms, intussen = null) {
  const belofte = spel.page.evaluate((duur) => new Promise((ok) => {
    const u = []; let vorige = 0; const t0 = performance.now();
    requestAnimationFrame(function k(t) { if (vorige) u.push(t - vorige); vorige = t; if (t - t0 < duur) requestAnimationFrame(k); else ok(u); });
  }), ms);
  let door = true;
  const werk = (async () => { while (door && intussen) await intussen(); })();
  const u = (await belofte).sort((a, b) => a - b);
  door = false; await werk;
  if (!u.length) return null;
  const s = await spel.stand(), som = u.reduce((a, b) => a + b, 0), een = (x) => Math.round(x * 10) / 10;
  return { fps: een(u.length / som * 1000), midden: een(u[u.length >> 1]), p95: een(u[Math.floor(u.length * 0.95)]), langst: een(u[u.length - 1]), godot_p95: s?.beeld_ms?.p95 ? een(s.beeld_ms.p95) : null };
}

function maten(map) {
  const alle = [];
  (function loop(m) { for (const n of fs.readdirSync(m)) { const p = path.join(m, n); if (fs.statSync(p).isDirectory()) loop(p); else alle.push([path.relative(map, p), fs.statSync(p).size]); } })(map);
  const mb = (f) => Math.round(alle.filter(([n]) => f.test(n)).reduce((a, [, b]) => a + b, 0) / MB * 100) / 100, gz = (n) => Math.round(zlib.gzipSync(fs.readFileSync(path.join(map, n)), { level: 6 }).length / MB * 100) / 100;
  return { 'index.pck': mb(/^index\.pck$/), 'andere pakketten': mb(/^(?!index).*\.pck(\.gz)?$/), 'index.wasm': mb(/^index\.wasm$/), 'index.wasm ingepakt': gz('index.wasm'), 'oor en model': mb(/(^oor\/|^lib\/|^modellen\/)/), alles: mb(/./) };
}

(async () => {
  if (vlag('mac')) return opMac('meet.js', argv);
  const map = path.resolve(opt('map', path.join(__dirname, '../../tmp/spel/debug'))), oor = opt('oor', 'nep'), browser = opt('browser', 'chromium'), foto = opt('foto'), verhaal = opt('verhaal', 'aflevering1');
  if (foto) fs.mkdirSync(foto, { recursive: true });
  const m = { machine: `${os.hostname()} ${os.cpus()[0].model} (${os.cpus().length})`, browser, cpu: +opt('cpu', 1), oor, verhaal, map, datum: new Date().toISOString().slice(0, 16), belasting: os.loadavg()[0].toFixed(1) };
  m.maten = maten(map);
  const gehaald = new Set(); let bytes = 0, beeld = 0;       // beeld = alles voor het eerste beeld: zonder het oor en zonder de pakketten, die komen daarna, en elk bestand een keer (sw.js haalt de kleine nog eens, voor zijn kast)
  const spel = await start({ map, oor, wav: opt('wav'), browser, toestel: opt('toestel'), gl: opt('gl'), cpu: +opt('cpu', 1), rem: +opt('rem', 0), gzip: true, kas: 600, zichtbaar: vlag('zichtbaar'), vraag: { stil: 1, ...(verhaal === 'aflevering1' ? { lot: 'dader:knol' } : { verhaal, klaar: 'aflevering1' }), ...(opt('scherp') ? { scherp: opt('scherp') } : {}) },
    serverlog: (r) => { bytes += r.bytes; if (!/\/oor\/|\.pck\.gz/.test(r.naam) && !gehaald.has(r.naam)) { gehaald.add(r.naam); beeld += r.bytes; } } });
  const { page } = spel, klok = async (f) => { const t = Date.now(); await f(); return Date.now() - t; };
  const kiek = (n) => foto && spel.foto(path.join(foto, n + '.png'));
  let reden = null;
  try {
    const leeg = await geheugen(spel);
    m.laden = { 'eerste keer tot titel ms': await klok(async () => { await spel.open(); await spel.begonnen(); }) };
    m.laden['eerste beeld miljoen bytes'] = Math.round(beeld / 1e4) / 100;
    if (oor !== 'geen') {
      m.laden['tot het oor klaar is ms'] = m.laden['eerste keer tot titel ms'] + await klok(() => spel.tot((s) => ['klaar', 'geen'].includes(s.oor.nu), 180000, 'het oor is klaar of mislukt'));
      const s = await spel.stand(); m.oorstand = { nu: s.oor.nu, draden: s.oor.draden, reden: s.oor.reden };
    }
    m.laden['eerste bezoek MB'] = Math.round(bytes / MB * 10) / 10;
    m.tekent = await page.evaluate(() => { const g = document.createElement('canvas').getContext('webgl2'), e = g?.getExtension('WEBGL_debug_renderer_info'); return g ? g.getParameter(e ? e.UNMASKED_RENDERER_WEBGL : g.RENDERER) : 'geen webgl2'; });
    m.geisoleerd = await page.evaluate(() => window.crossOriginIsolated);
    bytes = 0;
    await page.goto('about:blank');
    m.laden['tweede keer tot titel ms'] = await klok(async () => { await spel.open(); await spel.begonnen(); });
    m.laden['tweede bezoek MB'] = Math.round(bytes / MB * 10) / 10;
    if (oor !== 'geen') await spel.tot((s) => ['klaar', 'geen'].includes(s.oor.nu), 180000, 'het oor is klaar');
    await wacht(1500);
    m.geheugen = { 'lege browser': leeg, 'na de start': await geheugen(spel) };
    await kiek('titel');

    // van de titel naar de eerste plek, zoals een kind het doet
    const t0 = Date.now();
    let kiezen = 0;
    if (verhaal !== 'aflevering1') await naarVerhaal(spel, verhaal, { praat: oor === 'geen' ? 'hoe_tik' : 'hoe_lees', lees: async (s) => (s.fase === 'tikken' ? spel.tik('zin1') : oor === 'nep' ? spel.lees(1) : spel.terug()) });
    else {
    const eerst = (s) => s.blad === 'hoe' || s.blad === 'kiesdier' || ((s.scherm === 'wereld' || s.scherm === 'intro') && !s.wisselt);
    let s1 = await spel.tikTot('speel', eerst, 20000, 'hoe, kiesdier of de eerste plek');
    if (s1.blad === 'hoe') { m.laden['titel tot hoe ms'] = Date.now() - t0; await wacht(600); await kiek('hoe'); s1 = await spel.tikTot('hoe_lees', (s) => s.blad !== 'hoe' && eerst(s), 20000, 'kiesdier na hoe'); }
    if (s1.blad === 'kiesdier') { m.laden['titel tot kiesdier ms'] = Date.now() - t0; await wacht(600); await kiek('kiesdier'); kiezen = Date.now(); await spel.tikTot('dier_hond', (s) => s.scherm !== 'titel', 20000, 'na het dier'); }
    const s2 = await spel.tot((s) => (s.scherm === 'wereld' || s.scherm === 'intro') && !s.wisselt, 20000, 'de film of de eerste plek');
    if (s2.scherm === 'intro') {                                             // de film helemaal uitkijken, en dan de naam van het verhaal
      m.laden['tot de film ms'] = Date.now() - (kiezen || t0);
      await wacht(2000); await kiek('film'); m.geheugen['tijdens de film'] = await geheugen(spel);
      m['beeld ms film'] = await beelden(spel, 3000);
      for (const eind = Date.now() + 90000; Date.now() < eind;) { const s = await spel.stand(); if (s?.blad === 'lezen') break; if (s?.knoppen?.begin) await spel.tik('begin'); await wacht(200); }
      const s3 = await spel.tot((s) => s.blad === 'lezen' && ['luistert', 'klaar', 'tikken'].includes(s.fase), 20000, 'de naam van het verhaal');
      m.geheugen['na de film'] = await geheugen(spel); await kiek('naam');
      kiezen = Date.now();
      if (s3.fase === 'tikken') await spel.tik('zin1'); else if (oor === 'nep') { await spel.tot((s) => s.oor.nu === 'luistert', 8000, 'het oor luistert'); await spel.lees(1); } else await spel.terug();          // zonder opname van deze zin: de terugknop gaat door naar de markt
    }
    }
    await spel.tot((s) => s.scherm === 'wereld' && !s.wisselt, 20000, 'de eerste plek');
    m.laden['tot de eerste plek ms'] = Date.now() - (kiezen || t0);

    // wisselen: de wereld zelf, zonder het verhaal erbij (de debugknop `ga`)
    const pck = uitPakket(map, 'p-'), afl = JSON.parse(pck.get(`verhaal/${verhaal}/aflevering.json`)()).wereld, plekken = [...new Set([...afl.plekken, ...(afl.uitstapjes || [])])].sort();
    const ga = (plek) => page.evaluate((p) => new Promise((ok, mis) => {
      const t = performance.now(); window.LeesBrug.meld('ga', { naam: 'wereld', gegevens: { plek: p, dieren: [{ id: 'gast', plaat: 'kangoeroe@bakker' }] } });
      requestAnimationFrame(function k() { let s; try { s = window.LeesBrug.stand(); } catch { s = {}; } if (s.plek === p && !s.wisselt && !s.blad) ok(performance.now() - t); else if (performance.now() - t > 20000) mis(new Error(`plek ${p} komt niet; er staat ${s.scherm} ${s.plek || ''} ${s.blad || ''}${s.wisselt ? ', wisselt' : ''}`)); else requestAnimationFrame(k); });
    }), plek);
    // Eerst het verhaal echt uit, anders legt het midden in een wissel een gesprek over de plek. Op de titel is het gestopt.
    for (let i = 0; ; i++) {
      const s = await spel.stand();
      if (s?.scherm === 'titel' && !s.blad && !s.wisselt) break;
      if (i > 40) throw new Error(`het verhaal gaat niet dicht; er staat ${s?.scherm} ${s?.blad}`);
      if (s && !s.wisselt) await spel.meld('terug');
      await wacht(300);
    }
    // Een gewone export doet niets met `ga` (daar liep dit vroeger vast: "plek bakkerij komt niet"); een debug-export haalt er eerst een pakket met losse dieren bij op.
    await spel.meld('ga', { naam: 'wereld', gegevens: { plek: plekken.at(-1) } });
    if (!await spel.tot((s) => s.scherm === 'wereld' && !s.wisselt, 30000, 'de wereld').catch(() => null)) throw new Gewoon();
    const tijden = [], n = +opt('wissels', 30);
    for (let i = 0; i < n; i++) { tijden.push(await ga(plekken[i % plekken.length])); if (i === 2) { await wacht(500); m.geheugen['na drie plekken'] = await geheugen(spel); } await wacht(120); }
    const op = [...tijden].sort((a, b) => a - b);
    m['plekwissel ms'] = { aantal: n, midden: Math.round(op[n >> 1]), p95: Math.round(op[Math.floor(n * 0.95)]), langst: Math.round(op[n - 1]), 'langste plek': plekken[tijden.indexOf(op[n - 1]) % plekken.length] };
    await wacht(2500);
    m.geheugen[`na ${n} wissels`] = await geheugen(spel);

    await ga('markt'); await wacht(1200); await kiek('markt');
    const W = page.viewportSize().width, vloer = [[0.3, 0.92], [0.7, 0.92], [0.5, 0.8], [0.35, 1.0], [0.75, 1.05]]; let i = 0;
    m['beeld ms'] = { stilstaan: await beelden(spel, 3000), lopen: await beelden(spel, 6000, async () => { const [x, y] = vloer[i++ % 5]; await page.touchscreen.tap(x * W, y * W); await wacht(700); }) };
    // luisteren: het nep-oor leest steeds opnieuw; het echte oor hoort --wav
    if (oor !== 'geen' && m.oorstand.nu === 'klaar') {
      const open = async () => {
        if (!(await spel.stand()).blad) { await spel.meld('open', { naam: 'lezen', gegevens: { zinnen: ['Ik kom voor het grote feest.', 'Waarom is de molen zo stil?', 'Dag, ik kom zo terug.'], vraag: 'Wat wil jij weten?', wie: 'gans' } }); await spel.tot((s) => s.knoppen.lees || s.oor.nu === 'luistert', 15000, 'er mag gelezen worden'); }
        const s = await spel.stand();
        if (s.oor.nu !== 'luistert' && s.knoppen.lees) { await spel.tik('lees'); await wacht(700); if ((await spel.stand()).knoppen?.ja) await spel.tik('ja'); await spel.tot((q) => q.oor.nu === 'luistert' || !q.blad, 15000, 'het oor luistert'); }
      };
      await open(); await kiek('luisteren');
      m['beeld ms'].luisteren = await beelden(spel, oor === 'nep' ? 5000 : 8000, async () => { if (oor === 'nep') await spel.lees(2, 1).catch(() => {}); await wacht(200); await open().catch(() => {}); });
      m.geheugen['na het luisteren'] = await geheugen(spel);
    }
  } catch (e) { if (e instanceof Gewoon) m['plekken en beeldtijd'] = 'niet gemeten: dit is geen debug-export'; else reden = e.message.split('\n')[0]; await kiek('fout')?.catch(() => {}); }
  m.fouten = [...new Set(spel.fouten)].filter((f) => !/^\s|^WARNING/.test(f)); if (reden) m.fouten.push(reden);
  await Promise.race([spel.sluit(), wacht(4000)]);

  // naast de grenzen
  const g = m.geheugen || {}, eind = Object.entries(g).find(([k]) => /wissels$/.test(k))?.[1]?.samen, mem = Math.max(...Object.values(g).map((x) => x?.samen || 0)), grens = [];
  const zet = (naam, w, max, eenheid) => { if (w || w === 0) grens.push([w <= max ? 'goed' : 'TE VEEL', naam, `${w} ${eenheid}`, `hoogstens ${max}`]); };
  zet('plekwissel, p95', m['plekwissel ms']?.p95, 400, 'ms');
  zet('beeldtijd lopen, p95', m['beeld ms']?.lopen?.p95, 40, 'ms');
  zet('beeldtijd luisteren, p95', m['beeld ms']?.luisteren?.p95, 40, 'ms');
  zet(oor === 'echt' ? 'geheugen met oor' : 'geheugen zonder oor', mem, oor === 'echt' ? 1126 : 614, 'MB');
  if (eind) zet('groei door plekwissels', eind - g['na drie plekken'].samen, 30, 'MB');
  zet('eerste beeld, door gzip', m.laden?.['eerste beeld miljoen bytes'], 11.2, 'miljoen bytes'); zet('index.pck', m.maten['index.pck'], 12, 'MB'); zet('eerste bezoek', m.laden?.['eerste bezoek MB'], 60, 'MB');
  const { maten: _m, laden, geheugen: _g, 'beeld ms': b, 'plekwissel ms': p, ...kop } = m;
  console.log(kop); console.log('groot (MB)', m.maten); console.log('laden', laden); console.log('plekwissel (ms)', p); console.log('beeldtijd (ms)'); console.table(b); console.log('geheugen (MB)'); console.table(g);
  for (const r of grens) console.log(`${r[0].padEnd(8)} ${r[1].padEnd(28)} ${r[2].padEnd(12)} ${r[3]}`);
  if (opt('uit')) fs.writeFileSync(opt('uit'), JSON.stringify({ ...m, grenzen: grens }, null, 1));
  console.log(m.fouten.length ? `MEET FOUT: ${m.fouten[0]}` : `MEET KLAAR: ${grens.filter((r) => r[0] !== 'goed').length} grenzen overschreden${m['plekken en beeldtijd'] ? '; plekken en beeldtijd ' + m['plekken en beeldtijd'] : ''}`);
  process.exit(m.fouten.length ? 1 : 0);
})().catch((e) => { console.error(e); process.exit(2); });
