// SPDX-License-Identifier: GPL-3.0-or-later
// Bestuurt de webexport in een browser zonder scherm: starten, kijken wat er in beeld is, tikken, voorlezen. Gebruikt door speel.js,
// speler.js en meet.js.
//
// We lezen geen knopposities uit consoleregels (die verouderen), maar vragen het spel op het moment zelf wat er te zien is:
// LeesBrug.stand(), gemaakt door `stand()` in spel/hoofd.gd.
'use strict';
const fs = require('fs'), path = require('path'), zlib = require('zlib');
const { spawnSync } = require('child_process'), { createHash } = require('crypto');
const { serveer } = require('./serveer.js'), { PLAYWRIGHT } = require('../instellingen.js');

// breed, hoog, dpr. telefoon = het doel (360x780, dpr 3 zoals de S23); tabblad = dezelfde met de adresbalk van Chrome erbij; smal = het kleinste
// waar alles op moet passen; krap = kleiner dan we beloven. Liggend is het spel een opengeslagen boek: ipadliggend, ipadair, androidliggend, chromebook (met een vinger), laptop en pc
// (met een muis, zonder aanraakscherm). liggend = een telefoon op zijn kant: de kaart "Draai je telefoon"
const TOESTELLEN = { telefoon: [360, 780, 3], tabblad: [360, 660, 3], smal: [360, 640, 3], midden: [390, 844, 3], iphone: [390, 844, 3], krap: [320, 640, 2], pixel7: [412, 915, 2.625], tablet: [800, 1280, 1.5], ipad: [768, 1024, 2],
  liggend: [780, 360, 3], tabletstaand: [768, 1024, 1],
  ipadliggend: [1024, 768, 2], ipadair: [1180, 820, 2], androidliggend: [1280, 800, 1.5], chromebook: [1366, 768, 1], laptop: [1366, 768, 1], pc: [1920, 950, 1] };
const MUIS = ['laptop', 'pc'];
/** Een toestel uit de lijst, of een maat: 768x1024 of 768x1024@2 (dpr; anders 2 voor een tablet en 3 voor een telefoon). */
function toestelmaat(naam) {
  const m = /^(\d+)x(\d+)(?:@([\d.]+))?$/.exec(naam);
  return m ? [+m[1], +m[2], +(m[3] || (+m[1] < 560 ? 3 : 2))] : TOESTELLEN[naam];
}
const wacht = (ms) => new Promise((ok) => setTimeout(ok, ms));
for (const sein of ['SIGTERM', 'SIGINT', 'SIGHUP']) process.once(sein, () => process.exit(143));      // Playwright ruimt bij `exit` zijn browsers op

/** Hoe verschillend de punten van een schermfoto zijn: 0 = een egaal vlak. Leest een PNG zoals Playwright hem maakt (8 bits, niet verweven). */
function spreiding(png) {
  let p = 8, b = 0, h = 0, soort = 0; const delen = [];
  while (p < png.length) {
    const n = png.readUInt32BE(p), t = png.toString('latin1', p + 4, p + 8);
    if (t === 'IHDR') { b = png.readUInt32BE(p + 8); h = png.readUInt32BE(p + 12); soort = png[p + 17]; } else if (t === 'IDAT') delen.push(png.subarray(p + 8, p + 8 + n));
    p += n + 12;
  }
  const c = { 2: 3, 6: 4 }[soort], rij = b * c; if (!c) return 255;      // een ander soort PNG: dan weten we het niet
  const ruw = zlib.inflateSync(Buffer.concat(delen)); let boven = Buffer.alloc(rij), som = 0, kwadraat = 0, n = 0;
  for (let y = 0; y < h; y++) {
    const f = ruw[y * (rij + 1)], r = Buffer.from(ruw.subarray(y * (rij + 1) + 1, (y + 1) * (rij + 1)));
    for (let i = 0; i < rij; i++) {
      const l = i < c ? 0 : r[i - c], o = boven[i], lo = i < c ? 0 : boven[i - c], pl = Math.abs(o - lo), po = Math.abs(l - lo), plo = Math.abs(l + o - 2 * lo);
      r[i] += [0, l, o, (l + o) >> 1, pl <= po && pl <= plo ? l : po <= plo ? o : lo][f];
    }
    for (let x = 0; x < b; x += 5) { const g = (r[x * c] * 3 + r[x * c + 1] * 6 + r[x * c + 2]) / 10; som += g; kwadraat += g * g; n++; }
    boven = r;
  }
  return Math.sqrt(Math.max(0, kwadraat / n - (som / n) ** 2));
}

/** Wie tekent: `soft` = de processor (overal gelijk, traag), `gpu` = de grafische kaart, `auto` = de kaart als die er is. SPEEL_GL zet het voor alles. */
function tekenaar(gl) {
  const wil = gl || process.env.SPEEL_GL || 'auto', mac = process.platform === 'darwin';
  if (wil === 'soft' || (wil === 'auto' && !mac && !fs.existsSync('/dev/nvidia0'))) return ['--enable-unsafe-swiftshader', '--use-gl=angle', '--use-angle=swiftshader'];
  return mac ? ['--use-angle=metal', '--ignore-gpu-blocklist'] : ['--use-gl=angle', '--use-angle=vulkan', '--enable-features=Vulkan', '--ignore-gpu-blocklist'];
}

async function start(o = {}) {
  const map = o.map || path.join(__dirname, '../../tmp/spel/debug');
  const server = o.url ? null : await serveer({ map, koppen: o.koppen, gzip: o.gzip, rem: o.rem, kas: o.kas, log: o.serverlog });
  const url = o.url || server.url;
  const soort = require(PLAYWRIGHT)[o.browser || 'chromium'], chroom = (o.browser || 'chromium') === 'chromium';
  const args = chroom ? [...tekenaar(o.gl), '--use-fake-device-for-media-stream'] : [];
  if (chroom && o.mic !== false) args.push('--use-fake-ui-for-media-stream');
  if (chroom && o.mond) args.push('--autoplay-policy=no-user-gesture-required');
  // %noloop: anders begint de opname telkens opnieuw en wordt het nooit stil
  if (o.wav) args.push('--use-file-for-fake-audio-capture=' + path.resolve(o.wav) + '%noloop');
  const [b, h, dpr] = toestelmaat(o.toestel || 'telefoon'), muis = o.muis ?? MUIS.includes(o.toestel);
  const opties = { viewport: { width: b, height: h }, screen: { width: b, height: h }, deviceScaleFactor: o.dpr || dpr, hasTouch: !muis, ...(o.browser === 'firefox' ? {} : { isMobile: o.mobiel ?? !muis }),
    ...(muis || !chroom ? {} : { userAgent: 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/148.0.0.0 Mobile Safari/537.36' }),
    permissions: o.mic === false || o.vraagt || !chroom ? [] : ['microphone'], ...(o.sw === false ? { serviceWorkers: 'block' } : {}) };
  let browser = null, ctx;
  if (o.profiel) ctx = await soort.launchPersistentContext(o.profiel, { headless: !(o.zichtbaar || process.env.SPEEL_ZICHTBAAR), args, ...opties });
  else { browser = await soort.launch({ headless: !(o.zichtbaar || process.env.SPEEL_ZICHTBAAR), args }); ctx = await browser.newContext(opties); }
  if (o.mond) await ctx.addInitScript(nepMond);
  const page = ctx.pages()[0] || await ctx.newPage();
  const regels = [], fouten = [], t0 = Date.now(), eigen = new URL(url).origin;
  const noteer = (r) => { regels.push({ t: Date.now() - t0, r }); if (o.praat) console.log(`${((Date.now() - t0) / 1000).toFixed(2).padStart(6)}s ${r}`); };
  page.on('console', (m) => {
    const r = /^Failed to load/.test(m.text()) ? `${m.text()} ${m.location()?.url || ''}` : m.text();          // dan staat erbij welk bestand
    noteer(r); if (m.type() === 'error' && !(o.browser === 'webkit' && /glBlitFramebuffer: Read and write color/.test(r))) fouten.push(r);      // dat zegt alleen de WebKit van Linux, en het beeld klopt
  });
  page.on('pageerror', (e) => { noteer('PAGINAFOUT ' + e.message); fouten.push(e.message); });
  page.on('crash', () => fouten.push('de pagina is gecrasht'));
  // Het geluid en de tekst blijven op het toestel: elk verzoek naar buiten, en elk verzoek dat iets meestuurt, is een fout.
  ctx.on('request', (r) => {
    if (/^(data|blob):/.test(r.url())) return;
    if (new URL(r.url()).origin !== eigen) fouten.push('verzoek naar buiten: ' + r.url());
    else if (r.method() !== 'GET') fouten.push(`verzoek dat iets verstuurt: ${r.method()} ${r.url()}`);
  });
  const cdp = chroom ? await ctx.newCDPSession(page) : null;
  if (o.cpu > 1) await cdp.send('Emulation.setCPUThrottlingRate', { rate: o.cpu });
  // spelen door een zin aan te tikken staat uit (Oor.tikken_mag); zonder oor kan een proef niet anders, en in een debug-export mag het dan
  const vraag = new URLSearchParams({ ...(o.oor === 'geen' || o.tikken ? { tikken: 1 } : {}), ...(o.oor === 'nep' || o.oor === 'geen' ? { oor: o.oor } : {}), ...(o.vraag || {}) }).toString();
  const adres = url + (vraag ? '?' + vraag : '');

  const spel = {
    page, ctx, browser, server, url, adres, regels, fouten, t0, cdp, map,
    async open() { await page.goto(adres, { waitUntil: 'commit' }); },
    async herlaad() { await page.reload({ waitUntil: 'commit' }); await wacht(300); await spel.begonnen(); },
    /** Het spel staat er, en het wachtvel van de pagina is weg. */
    async begonnen(ms = 120000) {
      await spel.tot((s) => s.scherm && !s.wisselt, ms, 'het spel is begonnen');
      await page.waitForFunction(() => document.getElementById('wacht').hidden, null, { timeout: 20000 });
    },
    /** Wat er nu in beeld is, of null als Godot nog niet draait. */
    stand: () => page.evaluate(() => { try { const s = window.LeesBrug?.stand(); return s && s.scherm ? s : null; } catch { return null; } }).catch(() => null),
    /** Wacht tot `test(stand)` waar is. */
    async tot(test, ms = 90000, wat = String(test)) {
      const eind = Date.now() + ms;
      for (;;) {
        const s = await spel.stand();
        if (s && test(s)) return s;
        if (Date.now() > eind) throw new Error(`na ${ms} ms nog niet: ${wat}; stand=${JSON.stringify(s && { ...s, knoppen: Object.keys(s.knoppen || {}) })}`);
        await wacht(60);
      }
    },
    /** Een echte vingertik op iets wat er staat (of binnen 5 s komt te staan). Midden erop, of ernaast als daar een knop overheen ligt. */
    async tik(id) {
      let s = await spel.tot((t) => vlakVan(t, id), 5000, `"${id}" is te tikken`);
      for (let i = 0; i < 20; i++) {                                // schuift hij nog op zijn plaats? Zo snel tikt een kind niet
        const oud = String(vlakVan(s, id).map(Math.round));
        await wacht(40);
        const t = await spel.stand();
        if (!vlakVan(t, id)) { s = await spel.tot((q) => vlakVan(q, id), 5000, `"${id}" is te tikken`); continue; }
        s = t;
        if (String(vlakVan(t, id).map(Math.round)) === oud) break;
      }
      const [x, y] = raakpunt(s, id);
      await spel.tikOp(x, y);
    },
    /** Tik, en wacht tot `test(stand)` waar is; gebeurt er vier tellen niets en staat de knop er nog, dan tikt een kind nog eens (op een drukke machine gaat er wel eens een tik verloren). */
    async tikTot(id, test, ms = 20000, wat = String(test)) {
      for (const eind = Date.now() + ms; ;) {
        await spel.tik(id);
        const s = await spel.tot((q) => test(q), Math.min(4000, Math.max(1, eind - Date.now()))).catch(() => null);
        if (s) return s;
        if (Date.now() > eind || !(await spel.stand())?.knoppen?.[id]) return spel.tot(test, Math.max(1, eind - Date.now()), wat);
      }
    },
    tikOp: (x, y) => (muis ? page.mouse.click(x, y) : page.touchscreen.tap(x, y)),
    /** Een vinger die blijft liggen: op een woord geeft dat hulp. */
    async houd(id, ms = 900) {
      const s = await spel.tot((t) => vlakVan(t, id), 5000, `"${id}" is er`), [x, y] = raakpunt(s, id);
      if (muis) { await page.mouse.move(x, y); await page.mouse.down(); await wacht(ms); return page.mouse.up(); }
      await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] }); await wacht(ms);
      await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    },
    /** Een vinger die schuift, van [x, y] naar [x, y], in css-pixels. */
    async veeg([x0, y0], [x1, y1], stappen = 8) {
      const punt = (d) => [{ x: x0 + (x1 - x0) * d, y: y0 + (y1 - y0) * d }];
      if (o.browser === 'webkit' && !muis) {                      // Playwright kan daar geen vinger laten schuiven: dan stuurt de pagina zelf dezelfde aanraakberichten als een iPad
        const raak = (soort, q) => page.evaluate(([s, x, y]) => {
          const doel = document.querySelector('canvas'), t = { identifier: 1, target: doel, clientX: x, clientY: y, pageX: x, pageY: y }, op = s === 'touchend' ? [] : [t];
          doel.dispatchEvent(Object.assign(new Event(s, { bubbles: true, cancelable: true }), { touches: op, targetTouches: op, changedTouches: [t] }));      // `new Touch` mag daar niet
        }, [soort, q.x, q.y]);
        await raak('touchstart', punt(0)[0]);
        for (let i = 1; i <= stappen; i++) { await raak('touchmove', punt(i / stappen)[0]); await wacht(16); }
        return raak('touchend', punt(1)[0]);
      }
      if (!cdp || muis) {                                         // een laptop; en Firefox
        await page.mouse.move(x0, y0); await page.mouse.down();
        for (let i = 1; i <= stappen; i++) { const [q] = punt(i / stappen); await page.mouse.move(q.x, q.y); await wacht(16); }
        return page.mouse.up();
      }
      await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: punt(0) });
      for (let i = 1; i <= stappen; i++) { await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: punt(i / stappen) }); await wacht(16); }
      await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    },
    meld: (soort, g) => page.evaluate(([s, w]) => window.LeesBrug.meld(s, w), [soort, g]),
    /** De terugknop van de telefoon. */
    terug: () => page.evaluate(() => history.back()),
    /** De app even weg (een andere app, scherm uit) en weer terug. */
    weg: (ms = 500) => page.evaluate(async (duur) => {
      const zet = (v) => { Object.defineProperty(document, 'visibilityState', { configurable: true, get: () => v }); document.dispatchEvent(new Event('visibilitychange')); };
      zet('hidden'); await new Promise((ok) => setTimeout(ok, duur)); zet('visible');
    }, ms),
    /** Het toestel een kwartslag draaien, midden in wat er ook gebeurt; nog een keer draait het terug. Of naar een maat: draai([1366, 768]). Klaar als het spel anders ligt. */
    async draai(naar = null) {
      const { width: b, height: h } = page.viewportSize(), [nb, nh] = naar || [h, b];
      await page.setViewportSize({ width: nb, height: nh });
      await wacht(450);                                             // de pagina legt het spel meteen, en na 0,3 s nog eens (iOS weet de maat pas later)
      return spel.tot((s) => s.boek === undefined || s.boek === (nb >= nh * 1.25), 8000, `het spel ligt ${nb} x ${nh}`);
    },
    foto: (bestand) => page.screenshot({ path: bestand, ...(bestand.endsWith('.jpg') ? { type: 'jpeg', quality: 78 } : {}) }),
    /** Is het beeld een egaal vlak: een doek dat dicht bleef, een plek die niet tekent? De stand van het spel weet dat niet; daar gaat alles gewoon door. */
    leeg: async () => spreiding(await page.screenshot()) < 3,
    /** De server weg: zo ziet het spel eruit zonder internet. */
    async netWeg() { server.srv.closeAllConnections(); await new Promise((ok) => server.srv.close(ok)); },
    /** Voorlezen met het nep-oor. */
    lees: (welke = 1, deel = 1) => page.evaluate(([w, d]) => window.nepOor.lees(w, d), [welke, deel]),
    /** Het kind leest de ballon van het dier hardop mee (de laatste zin die het oor kreeg). */
    mee: (deel = 1) => page.evaluate((d) => window.nepOor.mee(d), deel),
    stil: () => page.evaluate(() => window.nepOor.stil()),
    /** Alsof het oor zin n helemaal hoorde; ook met het echte oor, als er geen opname van de zin is. */
    async alsGelezen(n = 1) {
      const s = await spel.tot((q) => q.oor.nu === 'luistert' && q.zinnen?.length, 15000, 'het oor luistert'), zinnen = (s.samen ? [s.zinnen.join(' ')] : s.zinnen).map((z, i) => ({ raak: z.split(' ').map(() => i === n - 1) }));
      await spel.meld('uitslag', { nr: s.oor.nr, keuze: n - 1, reden: 'alles', zinnen });
    },
    /** Mag de microfoon van het nep-oor vanaf nu ("ja"), of niet ("nee")? */
    mic: (w) => page.evaluate((x) => { window.nepOor.mic = x; }, w),
    /** Echt voorlezen: speelt een wav in de microfoon en wacht tot hij uit is (alleen met `mond: true`, en als er geluisterd wordt). */
    spreek: (bestand) => page.evaluate((b) => window.nepMond.spreek(b), fs.readFileSync(bestand).toString('base64')),
    async sluit() { await ctx.close().catch(() => {}); await browser?.close().catch(() => {}); server?.srv.closeAllConnections?.(); server?.srv.close(); },
  };
  return spel;
}

/** Welke knop op de titel brengt je bij verhaal `id`? hoe = 'verder' (waar het kind was; is het nieuw, dan begint het gewoon) of 'nieuw' (van voren af aan). Een
 *  uitgave van voor 24 december 2026 had nog geen kaartjes: daar staat `gekozen` niet in de stand, en liggen de verhalen op een blad achter de knop `kies`. */
function titelKnop(s, id, hoe = 'verder') {
  const k = s.knoppen || {}, eerste = (...n) => n.find((x) => k[x]);
  if (s.blad === 'kies') return s.vakje ? hoe : 'afl_' + id;
  if (s.gekozen === undefined) return eerste('kies', 'speel', 'verder');
  if (s.vakje) return hoe === 'nieuw' ? eerste('nieuw', 'nee_ja', 'nee') : eerste('rond', 'toch', 'nieuw');
  if (s.gekozen !== id) return 'afl_' + id;
  return eerste('speel', 'nogeens', hoe === 'nieuw' ? 'opnieuw' : 'verder');
}
/** Van de titel naar een verhaal, zoals een kind dat haast heeft: kiezen, ophalen, film of "vorige keer" overslaan, een dier, en de naam van
 *  het verhaal lezen. Geeft de stand zodra het kind in het dal staat; met `tot: 'naam'` al als de naam er ligt.
 *  wie = iets met stand() en tik(id);  hoe = zie titelKnop;  praat = hoe_lees of hoe_tik (een oude uitgave);  lees = leest de naam (gewoonlijk met het nep-oor; mag er getikt worden, dan een tik op de zin). */
async function naarVerhaal(wie, id, { hoe = 'verder', praat = 'hoe_tik', tot = 'dal', ms = 120000, lees = (q) => (q.fase === 'tikken' ? wie.tik('zin1') : wie.lees(1)) } = {}) {
  let was = '', s;
  for (const eind = Date.now() + ms; Date.now() < eind; await wacht(150)) {
    s = await wie.stand();
    if (!s || s.wisselt) continue;
    const k = s.knoppen || {}, luistert = s.fase === 'luistert' && s.oor?.nu === 'luistert';
    if (s.scherm === 'wereld') return s;
    const naam = s.blad === 'lezen' && (luistert || k.zin1 && s.fase === 'tikken' || k.lees);
    if (naam && tot === 'naam') return s;
    const knop = s.scherm === 'titel' && (!s.blad || s.blad === 'kies') ? titelKnop(s, id, hoe) : s.blad === 'hoe' ? praat : naam ? 'naam'
      : ['luister', 'dier_hond', 'overslaan', 'begin', 'nogeens', 'verder'].find((n) => k[n]);
    const nu = [s.scherm, s.blad, s.vakje, s.tekst, knop].join();
    if (nu !== was) { was = nu; await wacht(600); continue; }          // de eerste halve seconde van een blad telt een tik niet
    if (naam) { await lees(s); await wacht(1500); } else if (k[knop]) { await wie.tik(knop).catch(() => {}); was = ''; }
  }
  throw new Error(`${id} begint niet binnen ${ms / 1000} s; stand=${JSON.stringify(s && { ...s, knoppen: Object.keys(s.knoppen || {}) }).slice(0, 700)}`);
}

/** In de pagina: een microfoon waar wij zelf het geluid in stoppen, op het moment dat we willen. Er zit wat kamergeruis in. */
function nepMond() {
  let ctx, uit;
  navigator.mediaDevices.getUserMedia = async () => {
    ctx = new AudioContext(); uit = ctx.createMediaStreamDestination();
    const ruis = ctx.createBufferSource(), b = ctx.createBuffer(1, ctx.sampleRate * 2, ctx.sampleRate), d = b.getChannelData(0);
    for (let i = 0; i < d.length; i++) d[i] = (Math.random() - 0.5) * 0.0012;
    ruis.buffer = b; ruis.loop = true; ruis.connect(uit); ruis.start();
    return uit.stream;
  };
  window.nepMond = {
    async spreek(b64) {
      if (!ctx) throw new Error('de microfoon is nog niet open');
      const s = ctx.createBufferSource();
      s.buffer = await ctx.decodeAudioData(Uint8Array.from(atob(b64), (c) => c.charCodeAt(0)).buffer);
      s.connect(uit); s.start();
      await new Promise((ok) => { s.onended = ok; });
      return s.buffer.duration;
    },
  };
}

/** Een knop of ding, of een woord van een losse zin (Hoofd.stand(): `woorden`). Op een kaartje en in een gesprek zit een woord bij de knoppen. */
const vlakVan = (s, id) => s?.knoppen?.[id] || s?.woorden?.[id];

/** Waar tik je om `id` te raken? In de wereld liggen knoppen (zonder dubbele punt in de naam) over de dingen heen, en woorden: een tik daarop spelt het woord. */
/** De ballonnen in beeld, als hele vlakken: ook tussen de woorden en op de rand is het de ballon. */
function ballonnen(woorden) {
  const per = {}; for (const [n, [x, y, b, h]] of Object.entries(woorden)) (per[n.replace(/_\d+$/, '')] ||= []).push([x, y, x + b, y + h]);
  return Object.values(per).map((l) => { const [x0, y0, x1, y1] = [0, 1, 2, 3].map((i) => Math[i < 2 ? 'min' : 'max'](...l.map((r) => r[i]))); return [x0 - 14, y0 - 14, x1 - x0 + 28, y1 - y0 + 28]; });
}
function raakpunt(s, id) {
  const { knoppen, woorden = {} } = s; let [x, y, b, h] = vlakVan(s, id); const punten = [];
  if (woorden[id]) return [x + b / 2, y + h / 2];
  if (id.startsWith('uitgang:') && knoppen.molentje && !s.boek) { const g = knoppen.molentje[1] - 0.55 * knoppen.molentje[2]; if (y + h > g) h = Math.max(6, g - y); }                       // een uitgang naar voren loopt half onder de tas door: niet daar tikken (in het boek ligt de tas ernaast)
  if (/^zin\d$/.test(id)) return [x + b / 2, y + h - Math.min(6, h / 4)];          // op de rand: midden op een zin ligt een woord, en dat kan hulp geven
  const erover = [...(id.includes(':') ? Object.entries(knoppen).filter(([n]) => !n.includes(':')).map(([, r]) => r) : []), ...ballonnen(woorden)];
  for (const dy of [0, -0.25, 0.25, -0.4, 0.4]) for (const dx of [0, -0.25, 0.25, -0.4, 0.4]) punten.push([x + b * (0.5 + dx), y + h * (0.5 + dy)]);
  if (id.startsWith('uitgang:')) { for (let i = 1; i < 20; i++) for (let j = 1; j < 10; j++) punten.push([x + b * j / 10, y + h * i / 20]);                                  // een kind tikt op de pijl, niet op het bord ernaast; staat je eigen dier ervoor, dan telt de pijl
    const ding = Object.entries(knoppen).filter(([n]) => /^(ding|dier|voorwerp):(?!speler$|maatje$)/.test(n)).map(([, r]) => r), vrij = punten.find(([px, py]) => ![...erover, ...ding].some((r) => px > r[0] - 2 && px < r[0] + r[2] + 2 && py > r[1] - 2 && py < r[1] + r[3] + 2));
    if (vrij) return vrij;
    const over = ballonnen(woorden).find((r) => x + b / 2 > r[0] && x + b / 2 < r[0] + r[2] && r[1] < y + h && r[1] + r[3] > y);       // ligt de ballon op de hele uitgang (een lage tablet), dan staat de pijl er net boven
    if (over) return [x + b / 2, over[1] - 24];
  }
  return punten.find(([px, py]) => !erover.some((r) => px > r[0] - 2 && px < r[0] + r[2] + 2 && py > r[1] - 2 && py < r[1] + r[3] + 2)) || punten[0];
}

/** Klopt deze voorwaarde in het spel? Ook die van formaat 2 waar geen puzzel naar mag kijken; `s.weet` en `s.dal` staan in stand().verhaal. */
function waarIn(P, v, s) {
  if (!Array.isArray(v)) return P.waar(v, s);
  const w = s.weet || {}, [soort, a, b] = v, ook = (x) => waarIn(P, x, s);
  switch (soort) {
    case 'niet': return !ook(a);
    case 'en': return v.slice(1).every(ook);
    case 'of': return v.slice(1).some(ook);
    case 'min': return v.slice(2).filter(ook).length >= a;
    case 'was': return s.was ? s.was.has(a) : true;
    case 'dal': { const [n, deel] = a.split('.'), nu = s.dal?.[n] || ''; return v.length > 2 ? (deel ? nu.split('_')[deel - 1] : nu) === b : (w.gekozen || []).includes(n); }
    case 'klaar': return (w.klaar || []).includes(a);
    case 'kleed': return (w.heeft || []).includes(a);
    case 'draagt': return (w[a] || []).some((x) => x === b || x.split('/')[0] === b);
    case 'grapjes': return (w.grapjes || []).length >= a;
    case 'grapje': return (w.grapjes || []).includes(a);
    case 'lintjes': return (w.lintjes || 0) >= a;
    case 'hier': return s.plek === a;
    default: return P.waar(v, s);
  }
}

/** De gewone bestanden (JSON) uit index.pck: zo weet het gereedschap wat er ECHT in deze export zit, ook als iemand intussen verder werkt. Met `ook`
 *  (een begin van een naam, als 'p-') ook uit de losse pakketten ernaast. */
function uitPakket(map, ook = null) {
  if (ook !== null) return new Map([...uitPakket(map), ...fs.readdirSync(map).filter((n) => n.startsWith(ook) && n.endsWith('.pck.gz')).flatMap((n) => [...leesPakket(zlib.gunzipSync(fs.readFileSync(path.join(map, n))))])]);
  return leesPakket(fs.readFileSync(path.join(map, 'index.pck')));
}
/** Dezelfde bestanden (index.pck en de verhaalpakketten p-*) van een site, in een map die weer weggaat als dit script stopt: dan is er geen --map nodig. */
async function haalMap(url) {
  const klad = path.join(__dirname, '../../tmp/spel'); fs.mkdirSync(klad, { recursive: true });
  const map = fs.mkdtempSync(path.join(klad, 'site-')); process.on('exit', () => fs.rmSync(map, { recursive: true, force: true }));
  const haal = async (n) => { const a = await fetch(new URL(n, url)); if (!a.ok) throw new Error(`${new URL(n, url)} geeft ${a.status}`); return Buffer.from(await a.arrayBuffer()); };
  const lijst = String(await haal('bestanden.js?x=' + Date.now())), van = (naam) => JSON.parse(lijst.match(new RegExp(`${naam} = (\\{[\\s\\S]*?\\});`))?.[1] || '{}');
  await Promise.all(Object.entries({ ...van('GROOT'), ...van('LOS') }).filter(([n]) => /^(index\.pck$|p-)/.test(n)).map(async ([n, h]) => {
    const b = await haal(`${n}?h=${h}`);
    if (createHash('sha256').update(b).digest('hex').slice(0, 12) !== h) throw new Error(`${n} op ${url} is niet van dezelfde uitgave als bestanden.js`);
    fs.writeFileSync(path.join(map, n), b);
  }));
  return map;
}
function leesPakket(b) {
  const uit = new Map();
  let p = 4;
  const u32 = () => { p += 4; return b.readUInt32LE(p - 4); }, u64 = () => { p += 8; return Number(b.readBigUInt64LE(p - 8)); };
  if (b.toString('latin1', 0, 4) !== 'GDPC') throw new Error('index.pck is geen pakket van Godot');
  const versie = u32(); p += 16;                                   // versie van Godot en vlaggen
  const begin = u64(), lijst = versie >= 3 ? u64() : 0;
  p = lijst || p + 64;
  for (let n = u32(); n > 0; n--) {
    const l = u32(), naam = b.toString('utf8', p, p + l).replace(/\0+$/, '').replace(/^res:\/\//, ''); p += l;
    const waar = begin + u64(), groot = u64(); p += 20;               // md5 en vlaggen
    uit.set(naam, () => b.subarray(waar, waar + groot));
  }
  return uit;
}

/** Draai een script van deze map op een MacBook (MEET_MACHINE, zie ../instellingen.sh; echte grafische kaart, ARM), met dezelfde opties. Alleen wat veranderd is gaat over
 *  de lijn; paden naar bestanden gaan mee, en wat het script maakt (--uit, --foto) komt terug. Een proef tegelijk: het is de laptop van de eigenaar. */
function opMac(script, argv) {
  const mac = process.env.MEET_MACHINE, daar = process.env.MEET_MAP || 'leesspel-meet', heen = ['--wav', '--stemmen', '--tegen'], terug = ['--uit', '--foto'], rest = [], haal = [];
  if (!mac) { console.error('--mac: zet MEET_MACHINE, zie gereedschap/instellingen.sh'); process.exit(2); }
  const doe = (p, a) => { const r = spawnSync(p, a, { stdio: 'inherit' }); return r.status ?? 1; }, moet = (p, a) => { if (doe(p, a)) process.exit(1); };
  let map = path.join(__dirname, '../../tmp/spel/debug');
  moet('ssh', [mac, `rm -rf ${daar}/uit; mkdir -p ${daar}/web ${daar}/gereedschap/spel ${daar}/mee ${daar}/uit; true`]);
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i], w = argv[i + 1];
    if (a === '--mac') continue;
    if (a === '--map') { map = w; i++; } else if (heen.includes(a)) {
      const vol = path.resolve(w), m = fs.statSync(vol).isDirectory();
      moet('rsync', ['-rz', vol + (m ? '/' : ''), `${mac}:${daar}/mee/${path.basename(vol)}${m ? '/' : ''}`]);
      rest.push(a, `mee/${path.basename(vol)}`); i++;
    } else if (terug.includes(a)) { rest.push(a, `uit/${path.basename(w)}`); haal.push([`uit/${path.basename(w)}`, path.resolve(w)]); i++; } else rest.push(a);
  }
  moet('rsync', ['-rzc', '--delete', '--timeout=120', path.resolve(map) + '/', `${mac}:${daar}/web/`]);
  moet('rsync', ['-rz', ...fs.readdirSync(__dirname).filter((f) => /\.m?js$/.test(f)).map((f) => path.join(__dirname, f)), `${mac}:${daar}/gereedschap/spel/`]);
  moet('rsync', ['-z', path.join(__dirname, '../instellingen.js'), `${mac}:${daar}/gereedschap/`]);
  const uit = doe('ssh', [mac, `cd ${daar} && ${process.env.MEET_NODE ? `PATH=${process.env.MEET_NODE}:$PATH ` : ''}${process.env.MEET_PLAYWRIGHT ? `PLAYWRIGHT_PAD=${process.env.MEET_PLAYWRIGHT} ` : ''}node gereedschap/spel/${script} --map web ${rest.map((a) => `'${a}'`).join(' ')}`]);
  for (const [van, naar] of haal) { const m = !path.extname(naar); if (m) fs.mkdirSync(naar, { recursive: true }); doe('rsync', ['-rz', `${mac}:${daar}/${van}${m ? '/' : ''}`, naar + (m ? '/' : '')]); }
  process.exit(uit);
}
module.exports = { start, wacht, raakpunt, uitPakket, haalMap, naarVerhaal, titelKnop, waarIn, opMac, TOESTELLEN };
