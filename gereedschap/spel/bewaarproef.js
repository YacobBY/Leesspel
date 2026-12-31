#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// PROEF op het bewaren: meer spellen naast elkaar, kopieren, weggooien, naar een bestand en terug, in een echte browser met echte tikken.
//   gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/bewaarproef.js --map tmp/x/web [--browser chromium|firefox|webkit] [--uit fotomap]
//   --oud MAP    ook de overgang van een echte oude versie (een export van voor de spellen): daar begint het kind, en dan komt de nieuwe
// Wat hij doet: een opslag van vroeger overnemen (ook uit de database die alle Godot-spellen op een adres delen), drie spellen maken, wisselen, een
// kopie maken en terugzetten, weggooien en terughalen, een vol toestel, twee ramen, alles naar een bestand (downloaden en delen), dat bestand op een
// leeg toestel erin, een oud raam dat nog doorspeelde, een kapot en een te groot bestand, en dat alles nog eens zonder internet. Zitten er meer verhalen
// in de export, dan ook: een spel met twee verhalen tegelijk, naar een bestand en op een ander toestel terug. Laatste regel: BEWAREN GOED of BEWAREN FOUT.
'use strict';
const fs = require('fs'), path = require('path');
const { start, wacht, raakpunt, uitPakket, naarVerhaal } = require('./besturing.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; };
const map = path.resolve(opt('map', path.join(__dirname, '../../tmp/spel/debug'))), browser = opt('browser', 'chromium'), uit = opt('uit') && path.resolve(opt('uit')), oud = opt('oud');
const klad = path.join(__dirname, '../../tmp/spel/bewaarproef-' + process.pid);
const ONS = '/userfs/godot/app_userdata/Leesspel';
const OUD = { versie: 2, plek: 'vijver', tas: ['koek'], vlaggen: { begin_klaar: true, 'was:markt': true, 'was:vijver': true, 'lot:dader': 'knol', 'lot:meel': 'ruil' },
  verhaal: { aflevering: 'aflevering1', speler: 'vos', zaad: 4294967295, begonnen: true, intro: true }, boek: { dagen: { '2026-12-01': { gelezen: 4 } } }, instellingen: { mic_gevraagd: true } };

const TWEE = JSON.parse(uitPakket(map).get('verhaal/index.json')()).afleveringen.find((a) => a.af && a.nummer > 1)?.id;      // een export met een verhaal kan ook
let mis = 0, nr = 0;
const zeg = (goed, wat, erbij = '') => { console.log(`${goed ? 'goed ' : 'FOUT '} ${wat}${goed ? '' : '   ' + erbij}`); if (!goed) mis++; return goed; };

/** Een raam met het spel erin. */
class Raam {
  constructor(page) { this.page = page; }
  stand() { return this.page.evaluate(() => { try { const s = window.LeesBrug?.stand(); return s && s.scherm ? s : null; } catch { return null; } }).catch(() => null); }
  async tot(test, ms = 20000, wat = String(test)) {
    for (const eind = Date.now() + ms; ;) {
      const s = await this.stand();
      if (s && !s.wisselt && test(s)) return s;
      if (Date.now() > eind) throw new Error(`nog niet: ${wat}; ${JSON.stringify(s && { ...s, knoppen: Object.keys(s.knoppen) }).slice(0, 700)}`);
      await wacht(60);
    }
  }
  async open(adres) { await this.page.goto(adres, { waitUntil: 'commit' }); await this.klaar(); }
  async klaar() { await this.tot((s) => s.scherm, 120000, 'het spel staat er'); await this.page.waitForFunction(() => document.getElementById('wacht').hidden, null, { timeout: 20000 }); }
  async herlaad() { await wacht(700); await this.page.reload({ waitUntil: 'commit' }); await wacht(300); await this.klaar(); }
  /** Een vinger op een knop; ligt hij verderop in een rol, dan schuift die eerst. */
  async tik(id) {
    for (let i = 0; i < 30; i++) {
      const s = await this.tot((q) => q.scherm), r = s.knoppen[id], hoog = this.page.viewportSize().height;
      if (r && r[3] > 40 && r[1] + r[3] < hoog - 2) {
        await wacht(120);
        const t = (await this.stand())?.knoppen[id];
        if (t && Math.abs(t[1] - r[1]) < 1) { const [x, y] = raakpunt({ knoppen: { [id]: t } }, id); await this.page.touchscreen.tap(x, y); await wacht(200); return; }
      } else if (i > 2) { const breed = this.page.viewportSize().width; await this.page.mouse.move(breed * (breed > hoog ? 0.72 : 0.5), hoog / 2); await this.page.mouse.wheel(0, 90); }
      await wacht(120);
    }
    throw new Error(`"${id}" is niet te tikken; wel: ${Object.keys((await this.stand())?.knoppen || {})}`);
  }
  async lees(n = 1) { await this.tot((s) => s.oor.nu === 'luistert', 8000, 'het oor luistert'); await this.page.evaluate((w) => window.nepOor.lees(w), n); }
  async terug() { await this.page.evaluate(() => history.back()); await wacht(300); }
  async typ(naam) { await this.tot((s) => s.blad === 'naam'); await wacht(500); for (const l of naam) await this.tik('letter_' + l); await this.tik('klaar'); }
  async foto(naam) { if (uit) { await wacht(400); await this.page.screenshot({ path: path.join(uit, `${browser}-${String(++nr).padStart(2, '0')}-${naam}.png`) }); } }
  /** Van een blad of de wereld naar de titel. */
  async titel() { for (let i = 0; i < 6; i++) { const s = await this.tot((q) => q.scherm); if (s.scherm === 'titel' && !s.blad) return s; await this.terug(); } throw new Error('de titel komt niet'); }
  /** Alle spellen. Zijn er meer, dan liggen ze achter je dier op de titel (anders kies je daar een ander dier), en altijd achter "Voor grote mensen". */
  async lijst() {
    if ((await this.titel()).knoppen.mijn_dier) { await this.tik('mijn_dier'); const s = await this.tot((q) => q.blad); if (s.blad === 'spellen') return s.spellen; await this.titel(); }
    await this.tik('ouder'); await this.tot((s) => s.blad === 'ouder'); await this.tik('spellen'); return (await this.tot((s) => s.blad === 'spellen')).spellen;
  }
  async speel(naam) { const r = (await this.lijst()).find((x) => x.naam === naam); await this.tik('spel_' + r.id); return this.tot((s) => s.scherm === 'wereld', 20000, naam + ' speelt'); }
  /** Een nieuw spel naast dit, tot aan het begin van het verhaal: met het rondje naast "Verder spelen" (en dan: bewaren), of bij de spellen. */
  async nieuw(naam, dier) {
    if ((await this.titel()).knoppen.opnieuw) { await this.tik('opnieuw'); await this.tot((s) => s.knoppen.ja); await this.foto('vraagje'); await this.tik('ja'); }
    else { await this.lijst(); await this.tik('nieuw_spel'); }
    await this.tot((s) => s.blad === 'naam'); await this.foto('naam-leeg');
    await this.typ(naam);
    await this.tot((s) => s.blad === 'kiesdier'); await wacht(600); await this.tik('dier_' + dier);
    await this.tot((s) => s.scherm !== 'titel');
    await this.titel();
  }
  /** Een ander verhaal in dit spel, tot het kind in het dal staat. */
  async verhaal(id) { await this.titel(); return naarVerhaal(this, id); }
}
/** Zo lag het er vroeger: het spel in de database die ook van het rekenspel is. */
const legOud = (tekst) => (async ([t, ons]) => {
  const db = await new Promise((ok, nee) => { const r = IDBFactory.prototype.open.call(indexedDB, '/userfs', 21); r.onupgradeneeded = () => r.result.createObjectStore('FILE_DATA').createIndex('timestamp', 'timestamp', { unique: false }); r.onsuccess = () => ok(r.result); r.onerror = () => nee(r.error); });
  const tx = db.transaction('FILE_DATA', 'readwrite'), k = tx.objectStore('FILE_DATA'), nu = new Date(1797000000000), m = { timestamp: nu, mode: 16877 }, b = (x) => ({ timestamp: nu, mode: 33206, contents: new TextEncoder().encode(x) });
  for (const p of ['/userfs/godot', '/userfs/godot/app_userdata', ons, '/userfs/godot/app_userdata/Rekenspel']) k.put(m, p);
  k.put(b(t), ons + '/spel.json'); k.put(b('sommen'), '/userfs/godot/app_userdata/Rekenspel/save.json');
  await new Promise((ok) => { tx.oncomplete = ok; }); db.close();
});
/** Wat er in een database ligt: pad -> tekst. */
const inKast = (page, naam) => page.evaluate(async (n) => {
  const db = await new Promise((ok, nee) => { const r = IDBFactory.prototype.open.call(indexedDB, n); r.onsuccess = () => ok(r.result); r.onerror = () => nee(r.error); });
  const k = db.transaction('FILE_DATA').objectStore('FILE_DATA'), af = (r) => new Promise((ok) => { r.onsuccess = () => ok(r.result); });
  const s = await af(k.getAllKeys()), w = await af(k.getAll()); db.close();
  return Object.fromEntries(s.map((p, i) => [p, w[i].contents ? new TextDecoder().decode(w[i].contents) : null]));
}, naam);
/** Het toestel is vol: elke schrijfbeurt van het spel wordt afgebroken, zoals de browser het dan ook doet. */
const maakVol = (page, ja) => page.evaluate((v) => {
  const P = IDBObjectStore.prototype; P.echt ??= P.put;
  P.put = v ? function (...a) { const r = this.echt(...a); this.transaction.abort(); return r; } : P.echt;
}, ja);

/** Het echte deelmenu van WebKit wacht op een mens. Geeft hoe het zonder ingreep was. */
const geenMenu = (page) => page.evaluate(() => {
  const was = { coarse: matchMedia('(pointer: coarse)').matches, deelt_json: !!navigator.canShare?.({ files: [new File(['{}'], 'a.json', { type: 'application/json' })] }), activering: 'userActivation' in navigator };
  Object.defineProperty(navigator, 'canShare', { configurable: true, value: () => false });
  return was;
});

const toestel = opt('toestel', browser === 'webkit' ? 'chromebook' : 'telefoon');          // de WebKit van een telefoon kent geen rolwiel, en daar schuift deze proef mee
const begin = (o = {}) => start({ map, browser, toestel, ...(browser === 'webkit' && { mobiel: false }), oor: 'nep', vraag: { proef: 1, rust: 1, stil: 1 }, ...o });

(async () => {
  fs.mkdirSync(klad, { recursive: true }); process.on('exit', () => fs.rmSync(klad, { recursive: true, force: true })); if (uit) fs.mkdirSync(uit, { recursive: true });
  let spel = await begin(), r = new Raam(spel.page), s, l;
  // ---- een opslag van vroeger
  await spel.page.goto(spel.url + 'icoon.svg');
  await spel.page.evaluate(`(${legOud().toString()})(${JSON.stringify([JSON.stringify(OUD), ONS])})`);
  await r.open(spel.adres);
  s = await r.stand();
  zeg(s.knoppen.verder && s.held === 'vos@speler' && s.dier === 'vos', 'het spel van vroeger is er, en Verder spelen staat klaar', JSON.stringify(s));
  await wacht(500);
  const eigen = await inKast(spel.page, '/userfs-leesspel'), gedeeld = await inKast(spel.page, '/userfs');
  zeg(eigen[ONS + '/spel.json'] === JSON.stringify(OUD) && eigen[ONS + '/spellen/eerste/spel.json'], 'het staat in zijn eigen map, en het oude bestand ligt er nog', Object.keys(eigen).join(' '));
  zeg(!Object.keys(eigen).some((p) => /Rekenspel/.test(p)) && gedeeld['/userfs/godot/app_userdata/Rekenspel/save.json'] === 'sommen', 'van het rekenspel blijft alles waar het was');
  await r.foto('titel-een');

  // ---- drie spellen, en wisselen
  await r.nieuw('sam', 'hond'); await r.nieuw('noor', 'poes');
  await r.foto('titel-meer');
  l = await r.lijst();
  zeg(l.map((x) => x.naam).join() === 'Noor,Sam,Vos' && l[0].nu, 'drie spellen naast elkaar', JSON.stringify(l)); await r.foto('spellen');
  s = await r.speel('Vos');
  zeg(s.plek === 'vijver' && s.speler?.plaat !== 'poes', 'een tik en Vos gaat verder bij de vijver'); await r.herlaad();
  zeg((await r.stand()).held === 'vos@speler', 'na herladen loopt Vos nog');

  // ---- een kopie, doorspelen, en de kopie terugzetten
  l = await r.lijst();
  const vos = l.find((x) => x.naam === 'Vos').id;
  await r.tik('meer_' + vos); await r.foto('een-spel'); await r.tik('kopie');
  s = await r.tot((q) => q.spellen?.length === 4 && /kopie/.test(q.tekst)); await r.foto('kopie');
  s = await r.speel('Vos');
  await r.tik(Object.keys(s.knoppen).find((k) => k.startsWith('uitgang:')));
  s = await r.tot((q) => q.plek !== 'vijver' && q.scherm === 'wereld', 30000, 'Vos loopt weg'); const verder = s.plek;
  await wacht(700);
  l = await r.lijst();
  const kopie = l.find((x) => x.kopie);
  await r.tik('spel_' + kopie.id);
  s = await r.tot((q) => q.spel === kopie.id); await r.foto('een-kopie'); await r.tik('verder_spel');
  s = await r.tot((q) => q.scherm === 'wereld');
  zeg(s.plek === 'vijver', `de kopie staat nog bij de vijver (Vos liep door naar ${verder})`);
  await r.herlaad(); s = await r.speel('Vos'); zeg(s.plek === verder, 'en Vos zelf is waar hij was, ook na herladen');

  // ---- weggooien, en terughalen
  l = await r.lijst();
  await r.tik('meer_' + kopie.id); await r.tik('weg_spel'); await r.foto('weg'); await wacht(800); await r.tik('weg_ja');
  s = await r.tot((q) => q.spellen?.length === 3); zeg(!s.spellen.some((x) => x.id === kopie.id), 'weggegooid');
  await r.titel(); await r.tik('ouder'); await r.tot((q) => q.blad === 'ouder'); await r.foto('ouder'); await r.tik('bak_' + kopie.id); await r.foto('ouder-bak');
  l = await r.lijst(); zeg(l.some((x) => x.id === kopie.id), 'en een groot mens haalde het terug');

  // ---- een vol toestel
  await maakVol(spel.page, true);
  await r.tik('meer_' + vos); await r.tik('kopie');
  s = await r.tot((q) => /past niet meer/.test(q.tekst || ''), 15000, 'het toestel is vol'); await r.foto('vol');
  zeg(s.spellen.length === 4, 'vol: de kopie is er niet, en alles van eerst wel', JSON.stringify(s.spellen));
  s = await r.speel('Sam').catch(() => null) || await r.stand();
  await r.titel(); await maakVol(spel.page, false);
  await r.tik('ouder'); await r.tik('grote_letters'); await wacht(900);
  const na = await inKast(spel.page, '/userfs-leesspel'), stuk = Object.entries(na).filter(([p, t]) => p.endsWith('.json') && (() => { try { JSON.parse(t); return false; } catch { return true; } })());
  zeg(Object.values(na).some((t) => t?.includes('"grote_letters":true')) && !stuk.length, 'er is weer plaats: alles staat er heel', String(stuk));
  await r.herlaad(); l = await r.lijst(); zeg(l.length === 4, 'na herladen vier spellen', JSON.stringify(l));

  // ---- twee ramen
  const twee = new Raam(await spel.ctx.newPage());
  await twee.open(spel.adres);
  zeg(await spel.page.evaluate(() => !document.getElementById('melding').hidden && document.getElementById('meldzin').textContent) === 'Je speelt nu in een ander raam.', 'een tweede raam: het eerste gaat slapen');
  if (uit) await spel.page.screenshot({ path: path.join(uit, `${browser}-raam.png`) });
  await twee.lijst(); await twee.tik('nieuw_spel'); await twee.typ('bo'); await twee.tot((q) => q.blad === 'kiesdier'); await wacht(800);
  await spel.page.evaluate(() => window.LeesBrug.meld('ga', { naam: 'titel' })); await wacht(500);
  await spel.page.bringToFront().catch(() => {});      // een echte Firefox klikt niet in een raam dat achter ligt
  await spel.page.locator('#melding button').click(); await wacht(500); await r.klaar();
  l = await r.lijst(); zeg(l.some((x) => x.naam === 'Bo') && l.length === 5, 'terug in het eerste raam: wat het tweede maakte is er', JSON.stringify(l));
  await twee.page.close();

  // ---- naar een bestand
  const bestand = path.join(klad, 'spellen.json');
  await r.titel(); await r.tik('ouder'); await r.tik('naar_bestand'); await r.tot((q) => q.blad === 'bestand'); await r.foto('naar-bestand');
  console.log('      deze browser zelf:', JSON.stringify(await geenMenu(spel.page)));
  const [dl] = await Promise.all([spel.page.waitForEvent('download', { timeout: 15000 }), r.tik('alles')]);
  await dl.saveAs(bestand); await wacht(400); await r.foto('gedownload');
  const inhoud = JSON.parse(fs.readFileSync(bestand, 'utf8'));
  zeg(/^leesspel-\d{4}-\d\d-\d\d\.json$/.test(dl.suggestedFilename()) && inhoud.spellen.length === 4, `gedownload: ${dl.suggestedFilename()}, ${inhoud.spellen.length} spellen, ${(fs.statSync(bestand).size / 1024).toFixed(1)} kB`);
  // ---- een spel vanaf zijn eigen blad: Mijn spellen, de drie puntjes. Daar zoekt een groot mens het het eerst.
  const los = path.join(klad, 'een-spel.json');
  l = await r.lijst(); await r.tik('meer_' + vos);
  const [dl1] = await Promise.all([spel.page.waitForEvent('download', { timeout: 15000 }), r.tik('in_bestand')]);
  await dl1.saveAs(los); s = await r.tot((q) => /downloads/.test(q.tekst || ''), 8000, 'het blad zegt waar het bestand is'); await r.foto('een-spel-in-bestand');
  const alleen = JSON.parse(fs.readFileSync(los, 'utf8'));
  zeg(/^leesspel-\d{4}-\d\d-\d\d\.json$/.test(dl1.suggestedFilename()) && alleen.soort === 'leesspel' && alleen.spellen.length === 1 && s.spellen.length === l.length, `een spel vanaf zijn eigen blad: ${dl1.suggestedFilename()}, ${alleen.spellen.length} spel, en er is niets veranderd`);
  await r.titel(); await r.tik('ouder'); await r.tik('naar_bestand'); await r.tot((q) => q.blad === 'bestand');
  const deel = (hoe) => spel.page.evaluate((h) => {
    window.gedeeld = null; const m = window.matchMedia; window.matchMedia = (q) => (/coarse/.test(q) ? { matches: true } : m.call(window, q));
    Object.defineProperty(navigator, 'canShare', { configurable: true, value: () => true });
    Object.defineProperty(navigator, 'share', { configurable: true, value: async ({ files }) => { if (h) throw new DOMException('nee', h); window.gedeeld = [files[0].name, (await files[0].text()).length, navigator.userActivation?.isActive]; } });
  }, hoe);
  await deel(''); await r.tik('alles'); await wacht(400);
  const g = await spel.page.evaluate(() => window.gedeeld); zeg(g?.[1] > 1000 && g[2] !== false, `delen via het menu van het toestel, binnen dezelfde tik: ${g}`);
  await deel('AbortError'); let kwam = false; spel.page.once('download', () => { kwam = true; }); await r.tik('alles'); await wacht(1000); zeg(!kwam, 'toch niet gedeeld: dan gebeurt er niets');
  spel.page.removeAllListeners('download');
  await deel('NotAllowedError'); const [dl2] = await Promise.all([spel.page.waitForEvent('download', { timeout: 15000 }), r.tik('alles')]); zeg(!!dl2, 'mag delen niet (Chrome met .json): dan downloaden');

  // ---- zonder internet
  for (let i = 0; i < 100 && !await spel.page.evaluate(async () => { const k = (await (await caches.open('leesspel-bestanden')).keys()).map((q) => q.url).join(); return /index\.pck/.test(k) && /index\.wasm/.test(k) && !!navigator.serviceWorker.controller; }); i++) await wacht(300);
  await spel.netWeg(); await r.herlaad();
  l = await r.lijst(); zeg(l.length === 5, 'zonder internet: alle spellen zijn er');
  await r.tik('spel_' + vos); s = await r.tot((q) => q.scherm === 'wereld'); zeg(s.plek === verder, 'en er is in te spelen');
  await r.titel(); await r.tik('ouder'); await r.tik('naar_bestand'); await r.tot((q) => q.blad === 'bestand'); await geenMenu(spel.page);
  const [dl3] = await Promise.all([spel.page.waitForEvent('download', { timeout: 15000 }), r.tik('alles')]); zeg(!!dl3, 'ook het bestand maken lukt');
  const fouten = spel.fouten.filter((f) => !/Failed to load|net::|Failed to save IDB|NetworkError|Could not connect|Load failed|fetch|service ?worker/i.test(f));
  await Promise.race([spel.sluit(), wacht(4000)]);

  // ---- een leeg toestel
  spel = await begin(); r = new Raam(spel.page);
  await r.open(spel.adres);
  zeg(!(await r.stand()).knoppen.verder, 'een ander toestel, helemaal leeg');
  const kies = async (wat) => {
    await r.titel(); await r.tik('ouder');
    const [fc] = await Promise.all([spel.page.waitForEvent('filechooser', { timeout: 15000 }).catch(async () => { throw new Error('geen kiezer; ' + await spel.page.evaluate(() => document.getElementById('bestandvel')?.outerHTML)); }), r.tik('uit_bestand')]);
    await fc.setFiles(wat); return r.tot((q) => q.blad === 'bestand', 20000, 'het blad met het bestand');
  };
  const maakt = (naam, tekst) => ({ name: naam, mimeType: 'application/json', buffer: Buffer.isBuffer(tekst) ? tekst : Buffer.from(tekst) });
  const heel = fs.readFileSync(bestand, 'utf8');
  for (const [naam, b, verwacht] of [['half.json', heel.slice(0, heel.length / 2), /geen bestand van het Leesspel/], ['foto.png', Buffer.from([137, 80, 78, 71, 0, 1, 2, 255]), /geen bestand van het Leesspel/], ['leeg.json', '', /geen bestand/], ['groot.json', Buffer.alloc(33 << 20, 32), /te groot/]]) {
    s = await kies(maakt(naam, b)); zeg(verwacht.test(s.tekst) && !Object.keys(s.knoppen).some((k) => /erbij/.test(k)), `${naam}: een rustige zin, en er verandert niets`, s.tekst);
  }
  await r.foto('raar-bestand');
  await r.titel(); await r.tik('ouder');                              // een browser die niet weet of de tik nog telt: dan staat er een knop van de pagina
  await spel.page.evaluate(() => { Object.defineProperty(navigator, 'userActivation', { configurable: true, value: undefined }); window.LeesBrug.stuur('{"soort":"uit_bestand"}'); });
  await spel.page.locator('#bestandvel button').first().waitFor({ timeout: 5000 }); if (uit) await spel.page.screenshot({ path: path.join(uit, `${browser}-kies.png`) });
  const [fk] = await Promise.all([spel.page.waitForEvent('filechooser', { timeout: 15000 }), spel.page.locator('#bestandvel button').first().click()]);
  await fk.setFiles(maakt('half.json', '{')); s = await r.tot((q) => q.blad === 'bestand'); zeg(/geen bestand/.test(s.tekst), 'kiezen met de knop van de pagina zelf');
  await spel.page.evaluate(() => { delete navigator.userActivation; });
  s = await kies(bestand); await r.foto('uit-bestand');
  zeg(/zitten 4 spellen/.test(s.tekst), 'het bestand laat zien wat erin zit', s.tekst);
  await spel.netWeg();
  await r.tik('erbij_alles'); s = await r.tot((q) => /Klaar/.test(q.tekst)); await r.foto('erbij');
  await wacht(300); s = await kies(bestand); await r.tik('erbij_alles'); await r.tot((q) => /staat er al/i.test(q.tekst));
  s = await r.speel('Vos'); zeg(s.plek === verder && s.tas?.includes?.('koek') !== false, 'binnen, zonder internet: Vos gaat verder waar hij was');
  l = await r.lijst(); zeg(l.length === 4, 'elk spel een keer, ook na twee keer hetzelfde bestand', JSON.stringify(l)); await r.foto('spellen-ander-toestel');
  const kast = await inKast(spel.page, '/userfs-leesspel'); zeg(Object.keys(kast).filter((p) => /spellen\/\w+\/spel\.json$/.test(p)).length >= 4, 'en het staat echt in de opslag');
  // ---- een raam met een oude versie, op hetzelfde toestel, speelt nog door
  await spel.page.evaluate(`(${legOud().toString()})(${JSON.stringify([JSON.stringify({ ...OUD, plek: 'haven' }), ONS])})`);
  await r.titel(); await r.herlaad(); l = await r.lijst(); zeg(l.length === 5 && l.some((x) => /^Vos \d$/.test(x.naam)), 'wat een oud raam nog opschreef komt erbij', JSON.stringify(l));
  await r.herlaad(); l = await r.lijst(); zeg(l.length === 5, 'een keer');
  // ---- een dubbele tik gooit niets weg, ook de bak niet
  const weg = l.find((x) => !x.nu).id, snel = async (id, n) => { const [x, y] = raakpunt(await r.stand(), id); for (let i = 0; i < n; i++) { await spel.page.touchscreen.tap(x, y); await wacht(150); } };
  await r.tik('meer_' + weg); await wacht(300); await snel('weg_spel', 5); zeg((await r.stand()).spellen.length === 5, 'vijf snelle tikken op "Gooi weg" gooien niets weg');
  await wacht(900); await r.tik('weg_ja'); await r.tot((q) => q.spellen?.length === 4);
  await r.titel(); await r.tik('ouder'); await r.tik('bak_leeg'); await wacht(100); const [x9, y9] = raakpunt(await r.stand(), 'bak_leeg_ja'); await spel.page.touchscreen.tap(x9, y9); await wacht(600);
  zeg((await r.stand()).knoppen['bak_' + weg] !== undefined, 'en een dubbele tik op de bak ook niet');
  await Promise.race([spel.sluit(), wacht(4000)]);

  // ---- een spel met twee verhalen tegelijk: allebei mee in het bestand, en op een ander toestel gaan ze allebei verder waar ze waren
  if (TWEE) {
    const hoe = (q) => JSON.stringify([q.verhaal?.aflevering, q.plek, [...(q.verhaal?.vlaggen || [])].sort(), [...(q.verhaal?.tas || [])].sort(), q.verhaal?.dal]);
    spel = await begin(); r = new Raam(spel.page);
    await spel.page.goto(spel.url + 'icoon.svg'); await spel.page.evaluate(`(${legOud().toString()})(${JSON.stringify([JSON.stringify(OUD), ONS])})`);
    await r.open(spel.adres); await r.tik('verder'); const was = hoe(await r.tot((q) => q.scherm === 'wereld' && q.verhaal, 30000, 'het eerste verhaal'));
    s = await r.verhaal(TWEE); const eerst = s.plek;
    for (let i = 0; i < 120 && !s.verhaal?.vlaggen.length && s.plek === eerst; i++) { if (s.fase === 'luistert') await r.lees(1).catch(() => {}); const k = ['verder', ...Object.keys(s.knoppen).filter((n) => n.startsWith('uitgang:'))].find((n) => s.knoppen[n]); if (k) await r.tik(k).catch(() => {}); await wacht(300); s = await r.tot((q) => q.verhaal && !q.wisselt); }      // een stukje spelen, tot er iets te onthouden valt: een vlag, of een andere plek
    const daar = s.plek;
    await wacht(1500); await r.herlaad();
    await r.tik('verder'); s = await r.tot((q) => q.scherm === 'wereld' && q.verhaal, 30000, 'het tweede verhaal gaat verder'); await wacht(1200);
    const een = hoe(await r.verhaal('aflevering1')), twee = hoe(await r.verhaal(TWEE)); await r.foto('tweede-verhaal');
    zeg(een === was && JSON.parse(twee)[0] === TWEE && JSON.parse(twee)[1] === daar && (daar !== eerst || JSON.parse(twee)[2].length > 0), 'twee verhalen in een spel: heen en weer, en het eerste staat waar het stond', `${een} hoort ${was}; ${twee}`);
    const b2 = path.join(klad, 'twee.json');
    await wacht(700); await r.titel(); await r.tik('ouder'); await r.tik('naar_bestand'); await r.tot((q) => q.blad === 'bestand'); await geenMenu(spel.page);
    const [d2] = await Promise.all([spel.page.waitForEvent('download', { timeout: 15000 }), r.tik('zet_eerste')]); await d2.saveAs(b2);
    fouten.push(...spel.fouten.filter((f) => !/Failed to load|net::/.test(f))); await Promise.race([spel.sluit(), wacht(4000)]);
    spel = await begin(); r = new Raam(spel.page); await r.open(spel.adres);
    await kies(b2); await r.tik('erbij_1'); await r.tot((q) => /Klaar/.test(q.tekst));
    l = await r.lijst(); await r.tik('spel_' + l[0].id); s = await r.tot((q) => q.scherm === 'wereld' && !q.wisselt || q.blad === 'ophalen' && q.knoppen.nogeens, 60000, 'het teruggezette spel speelt');
    zeg(l.length === 1 && hoe(s) === twee, 'teruggezet op een ander toestel: het tweede verhaal gaat verder waar het was', `${l.length} ${hoe(s)} hoort ${twee}`);
    s = await r.verhaal('aflevering1'); zeg(hoe(s) === een, 'en het eerste verhaal ook', `${hoe(s)} hoort ${een}`);
    await r.herlaad(); s = await r.verhaal(TWEE); zeg(hoe(s) === twee, 'en na herladen het tweede weer', hoe(s)); await r.foto('tweede-teruggezet');
    fouten.push(...spel.fouten.filter((f) => !/Failed to load|net::/.test(f))); await Promise.race([spel.sluit(), wacht(4000)]);
  }

  // ---- van een echte oude versie naar deze
  if (oud) {
    spel = await start({ map: path.resolve(oud), browser, toestel, oor: 'geen', vraag: { rust: 1, stil: 1 } }); r = new Raam(spel.page);
    await r.open(spel.adres); await r.tik('speel'); await r.tot((q) => q.blad === 'kiesdier'); await wacht(600); await r.tik('dier_konijn');
    await r.tot((q) => q.scherm !== 'titel'); await wacht(1200);
    spel.server.srv.map = map;
    for (let i = 0; i < 6 && !await spel.page.evaluate(() => fetch('bewaar.js').then((a) => a.ok && document.documentElement.outerHTML.length > 0 && !!IDBFactory && indexedDB.hasOwnProperty('open')).catch(() => false)); i++) { await r.herlaad(); await wacht(1500); }
    s = await r.stand(); zeg(s.knoppen.verder && s.held === 'konijn@speler', 'een echte oude versie: na de nieuwe versie gaat Konijn verder', JSON.stringify(s));
    zeg((await inKast(spel.page, '/userfs-leesspel'))[ONS + '/spellen/eerste/spel.json']?.includes('konijn'), 'in zijn eigen map');
    await Promise.race([spel.sluit(), wacht(4000)]);
  }
  zeg(!fouten.length, 'geen fouten in de console', fouten.slice(0, 3).join(' | '));
  console.log(mis ? `BEWAREN FOUT: ${mis}` : 'BEWAREN GOED (' + browser + ')');
  process.exit(mis ? 1 : 0);
})().catch((e) => { console.error(e.stack.slice(0, 1500)); console.log('BEWAREN FOUT: ' + e.message.split('\n')[0].slice(0, 300)); process.exit(2); });
