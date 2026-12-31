#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De AUTOMATISCHE SPELER: speelt een hele aflevering uit in een browser zonder scherm, met echte vingertikken; de zinnen leest hij voor met het nep-oor. Hij maakt van
// alles wat hij voor het eerst ziet een foto, en meldt waar hij bleef steken en wat hem opviel.
//   gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/speler.js --map tmp/x/web --uit tmp/x/speler
// Een gewone export kan ook (hij speelt met ?proef=1), maar die zwijgt over fouten in GDScript.
//
// Hij kent het verhaal uit aflevering.json (die in de export zit). Voor elke stap leest hij de stand van het spel, vraagt toets_puzzels.mjs om de kortste weg naar
// het einde VANAF DAAR, en doet de eerste zet. Zo kan hij afdwalen, iets anders lezen of herladen en toch verder. Na elke zet moet de weg
// korter zijn; is hij dat niet, dan deed het spel iets anders dan het script denkt en dat komt in het verslag.
//
//   --lot dader:knol,meel:ruil   een loting (wat je weglaat kiest hij zelf). Zonder --lot en --runs: de eerste
//   --runs zes | alles | a,b     zes = lotingen die samen elke dader en elke variant raken; alles = die zes en de bijzondere runs hieronder;
//                                of namen: loting1..6, geenmic (de microfoon mag niet: het verhaal moet blijven wachten tot hij wel mag, ook midden in het verhaal), doof (het oor verstaat eerst 30 %), storen (herladen, app weg,
//                                terugknop), draaien (het toestel gaat op zijn kant en weer terug: bij het rondlopen, bij een ballon, bij het voorlezen en in een spelletje), liggend (een iPad op zijn kant), laptop (met een muis), spelletjes (speelt onderweg elk los spelletje dat er in dit verhaal ligt; de andere runs lopen eraan voorbij, behalve --grondig), breek (stopt waar het het meest kwaad kan), smal (360 x 640), tablet, ipad (768 x 1024: laag en breed), zwerf (tikt eerst een tijd zomaar wat). `--runs lijst` toont ze.
//                                tikken (niet in `alles`, alleen met een debug-export): met de schakelaar Oor.tikken_mag aan, en een groot mens zette tikken aan
//   --grondig                    ook alle andere kaartjes, borden, grapjes, plekken, lintjes, de hints en het boekje
//   --storen "herlaad@lezen:3,weg@lezen:5,terug@lezen=bol.koek,stop@verder=roest.hub"   wat@wanneer: wat = herlaad, weg (de app), terug, stop (de knop
//                                weg), draai (het toestel een kwartslag, en na zes beurten weer terug); wanneer = lezen, verder, wereld of speel (in een spelletje), de zoveelste keer, of als deze knoop of tekst er staat
//      --zwerf 40 (zoveel willekeurige tikken) --zaad 5
//   --oor echt --stemmen MAP     het echte oor, met opnames <zin-id>.wav van de kindzinnen in de microfoon; telt hoe vaak de goede zin gekozen wordt
//                                (een zin met een zelfgekozen naam, of uit een speelvorm: de tekst zelf, de_stille_sok_rijdt_voorop.wav)
//   --ballonnen MAP              ... en leest ook wat het dier zegt hardop mee, met opnames <zin-id>.wav of .ogg van de dierzinnen: eerst de ballon,
//                                dan (--adem S seconden later, standaard 0,6) zijn eigen kaartje. Dat mag nooit een "nog een keer?" opleveren
//   --mee                        hetzelfde met het nep-oor
//   --film                       kijkt de film uit in plaats van hem over te slaan, en tikt onderweg op van alles
//   --tegen WAV                  ... en leest eerst twee keer iets heel anders voor: er mag dan niets gekozen worden en het verhaal gaat toch door
//   --verhaal proef2             een andere aflevering; ook uit de pakketten p-*. Hij begint op het blad met de verhalen
//   --keus 1|2|3|dobbel          liggen er kaartjes die voor het verhaal op hetzelfde neerkomen (een dalkeuze), neem dan die. Standaard dobbel per run
//   --dal kleur:roze,lid:ja      het dal van tevoren; --klaar aflevering1 = die zijn al uit (standaard alle eerdere). --klaar niets = niets gespeeld
//   --omweg                      in elke speelvorm eerst twee keer iets dat niet helpt
//   --seizoen aflevering1,proef2 deze achter elkaar in een browser, zoals een kind; kijkt of het dal alles onthoudt
//                                Extra runs bij aflevering 2 en verder: omweg, speelweg (weg, terug en herladen midden in een speelvorm), leeg, vol, opnieuw (nog eens, met `blijft`)
//   --hoever 10                  stop na zoveel gelezen zinnen
//   --oor nep|geen   --doof      --toestel telefoon|smal|tablet|...   --gl auto|soft|gpu   --echt (met overgangen en wachttijden)
//   --map EXPORT --uit MAP --verhaal aflevering2 --aflevering BESTAND --geenfoto --weinig (alleen foto's van plekken, titel, einde en fouten) --stil     --mooi (met --echt: wacht met elke foto tot de zin er helemaal staat)     --traag 3 (drie keer zo lang wachten voor hij opgeeft)
//   --mac                        op de MacBook spelen (echte grafische kaart en een vrije processor; goed voor --oor echt)
//   --browser firefox|webkit     in een andere browser (nodig: Playwright met die browser)
//   --url https://...            speelt op die site, en haalt het verhaal daar ook op; met --map komt dat uit een export (dezelfde versie)
//   --droog                      zonder browser, tegen een nagemaakt spel (droogspel.js): toetst de speler zelf, een paar seconden
// Uitkomst: <uit>/index.html (alle foto's op volgorde), <uit>/verslag.json, en als laatste regel SPELER GOED of SPELER FOUT.
'use strict';
const fs = require('fs'), path = require('path');
const { start, wacht, uitPakket, haalMap, waarIn, opMac, titelKnop } = require('./besturing.js');
const WORTEL = path.join(__dirname, '../..');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; }, vlag = (n) => argv.includes('--' + n);

class Vast extends Error {}
const LOS = ['letterbord', 'wolken', 'mutsen', 'stokken', 'treinen', 'race'];      // de losse spelletjes
const min = (a, b) => (a < b ? a : b);
const kort = (t, n = 70) => (String(t).length > n ? String(t).slice(0, n - 1) + '…' : String(t));

class Speler {
  /** `spel` komt uit besturing.js (of droogspel.js); `P` is toets_puzzels.mjs. */
  constructor({ spel, afl, P, lot, plekken, run, uit, gezien, dal, I }) {
    Object.assign(this, { spel, afl, P, lot, plekken, run, uit, gezien, dal, I });
    this.nieuw = afl.formaat > 1;
    this.opgeraapt = new Set(); this.geweest = new Set(); this.gedaan = new Set(); this.tel = {}; this.keer = {}; this.gekeurd = new Set(); this.wegen = new Map();
    this.verslag = []; this.meldingen = []; this.spoor = []; this.fotoNr = 0; this.tijd = 0; this.lezen = { zinnen: 0, woorden: 0, dier: 0, dierwoorden: 0, tikken: 0, reizen: 0 };
    this.storingen = (run.storen || '').split(',').filter(Boolean).map((s) => { const [, wat, bij, n, waar] = s.match(/^(\w+)@(\w+)(?::(\d+)|=(.+))?$/) || []; if (!wat) throw new Error(`--storen begrijpt '${s}' niet`); return { wat, bij, n: +n || 1, waar }; });
    this.zwerf = run.zwerf || 0;
    this.manier = run.oor === 'geen' || run.tikken ? 'tik' : 'lees';      // zo hoort het te gaan: voorlezen, of tikken (alleen met ?tikken=1)
    let z = (run.zaad || 1) >>> 0;                                   // een eigen dobbelsteen: dezelfde run speelt altijd hetzelfde
    this.dobbel = () => { z = (z + 0x6d2b79f5) >>> 0; let t = Math.imul(z ^ (z >>> 15), 1 | z); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  }

  // ---------------------------------------------------------------- opschrijven

  async noteer(soort, tekst, s, sleutel = null) {
    const r = { nr: this.verslag.length + 1, soort, tekst, plek: s?.plek || '', s: +((Date.now() - this.t0) / 1000).toFixed(1) };
    if (sleutel && !this.gezien.has(sleutel) && this.uit && (!vlag('weinig') || /^(plek|einde|fout|vast|titel|rond|hint)/.test(sleutel))) {
      this.gezien.add(sleutel);
      r.foto = `${this.run.naam}-${String(++this.fotoNr).padStart(3, '0')}-${sleutel.replace(/[^\w-]+/g, '_').slice(0, 40)}.jpg`;
      if (vlag('mooi')) { for (const eind = Date.now() + 7000; Date.now() < eind && (await this.spel.stand())?.praat;) await wacht(60); await wacht(soort === 'luistert' ? 50 : 450); }
      await this.spel.foto(path.join(this.uit, r.foto));
    }
    this.verslag.push(r);
    this.spoor.push(`${soort}: ${kort(tekst)}`); if (this.spoor.length > 14) this.spoor.shift();
    if (!vlag('stil')) console.log(`  ${String(r.nr).padStart(3)} ${soort.padEnd(8)} ${kort(tekst, 110)}${r.foto ? '  [' + r.foto + ']' : ''}`);
  }
  /** ernst: "fout" of "let op". Hetzelfde maar een keer. */
  async meld(ernst, tekst, s) {
    if (this.meldingen.some((m) => m.tekst === tekst)) return;
    this.meldingen.push({ ernst, tekst });
    await this.noteer(ernst === 'fout' ? 'FOUT' : 'LET OP', tekst, s, ernst === 'fout' ? `fout-${this.run.naam}-${this.meldingen.length}` : null);
  }

  // ---------------------------------------------------------------- kijken

  /** Een tekst uit het verhaal zoals hij in beeld staat: met de namen die het kind koos. */
  tekst(t, s) { return this.I && t.includes('{') ? this.I.vul(t, this.dal, s.verhaal?.dal || {}) : t; }
  /** Klopt een voorwaarde nu? */
  klopt(v, s) { const w = s.verhaal; return waarIn(this.P, v, { v: new Set(w.vlaggen), t: new Set(w.tas), lot: this.lot, dal: w.dal, weet: w.weet, plek: s.plek }); }
  /** Een kaart die voor de puzzel hetzelfde doet als een andere. */
  zelfde(a, b) { const kern = (c) => JSON.stringify([c.naar || '', c.als || null, (c.dan || []).filter((g) => ['zet', 'wis', 'geef', 'neem', 'gesprek', 'lees', 'speel', 'rust', 'ga'].includes(g[0]))]); return kern(a) === kern(b); }

  /** Wie is er aan de beurt? null = het spel is nog bezig. */
  beurt(s) {
    if (!s || s.wisselt) return null;
    const k = s.knoppen || {}, heeft = (n) => n in k;
    const leest = () => ['klaar', 'luistert', 'tikken'].includes(s.fase) && s.zinnen?.length && (heeft('lees') || heeft('klaar') || s.fase === 'luistert' && s.oor?.nu === 'luistert' || Object.keys(k).some((n) => /^zin\d$/.test(n)));
    if (s.blad && s.spel) {                                            // een speelvorm: hij zegt zelf wat de volgende stap is
      const z = s.spel.zet || {};
      return z.lees ? (leest() ? 'speel' : null) : z.tik ? (heeft(z.tik) ? 'speel' : null) : z.sleep ? (z.sleep.every(heeft) ? 'speel' : null) : null;
    }
    if (s.blad === 'cadeau' && s.aan) return null;                      // aangetrokken: nog even kijken
    if (['kies', 'blijft', 'rust', 'cadeau'].includes(s.blad)) return s.blad;
    if (s.blad === 'kiesdier') return 'dier';
    if (s.blad === 'hoe') return heeft('hoe_lees') && /\?$/.test(s.tekst) ? 'hoe' : null;       // alleen nog in een oude uitgave (overstap.js)
    if (s.blad === 'luister') return !s.mic || s.mic === 'nee' || heeft('verder') ? 'luister' : null;
    if (['boekje', 'kaart', 'ouder', 'kleerkast', 'spellen', 'naam', 'bestand', 'spelletjes'].includes(s.blad)) return 'blad';
    if (s.blad) {
      if (leest()) return 'lezen';
      return heeft('verder') ? 'verder' : null;
    }
    if (s.scherm === 'uit') return 'einde';
    if (s.scherm === 'vorige') return heeft('verder') ? 'vorige' : null;
    if (s.scherm === 'einde' || s.scherm === 'titel') return s.scherm;
    if (s.scherm === 'intro') return s.fase !== 'titel' ? 'intro' : null;            // daarna komt het blad met de naam van het verhaal
    if (s.scherm === 'wereld') return s.loopt || s.verhaal?.bezig || s.verhaal?.gesprek ? null : 'wereld';
    return null;
  }
  async wachtBeurt(ms = 20000, wat = 'er is iemand aan de beurt') {
    const eind = Date.now() + ms * this.run.traag;
    let vorige = null, sinds = 0;
    for (;;) {
      const s = await this.spel.stand(), b = this.beurt(s), nu = Date.now();
      if (b !== vorige) { vorige = b; sinds = nu; }
      // in de wereld kan de regie nog iets van plan zijn: even zeker weten
      if (b && nu - sinds >= (b === 'wereld' ? (s.verhaal?.bezig === false ? 60 : 300) : 0) * (this.spel.droog ? 0 : 1)) {
        for (const v of s.tas || s.verhaal?.tas || []) this.opgeraapt.add(v);
        if (s.scherm === 'wereld') this.geweest.add(s.plek);
        await this.keur(s);
        return s;
      }
      if (nu > eind) throw new Vast(`na ${Math.round(ms / 1000)} s nog niet: ${wat}`);
      await wacht(this.spel.droog ? 0 : 50);
    }
  }
  /** Wat er aan het spel moet veranderen voor we zeggen dat een tik iets deed. */
  merk(s) {
    const v = s.verhaal || {}, { knoppen, beeld_ms, oor, speler, loopt, grapjes, gloei, praat, tijd, ...r } = s;
    return JSON.stringify([r, v, Object.keys(knoppen || {}).filter((k) => !/^(schuif|woord)/.test(k)).sort()]);
  }
  async totAnders(voor, ms, wat) {
    const eind = Date.now() + ms * this.run.traag;
    for (;;) {
      const s = await this.spel.stand();
      if (s && this.merk(s) !== voor) return true;
      if (Date.now() > eind) { if (wat) throw new Vast(`na ${Math.round(ms / 1000)} s veranderde er niets na: ${wat}`); return false; }
      await wacht(this.spel.droog ? 0 : 50);
    }
  }

  /** Dingen die een kinderhand of -oog tegenkomt: te kleine tikvlakken, en dingen die op elkaar liggen. */
  async keur(s) {
    // nooit zeggen dat er iets fout ging, en geen varkens in dit dal (eigenaar)
    const raar = [s.tekst, s.kop, ...(s.zinnen || [])].join(' ').match(/\b(fout|helaas|mislukt|varken\w*|biggetje|knor\w*|spek|worst)\b/i);
    if (raar) await this.meld('fout', `het woord "${raar[0]}" staat in beeld: ${kort(s.tekst || s.kop)}`, s);
    const gat = [s.tekst, s.kop, s.titel, s.naam, ...(s.zinnen || []), ...(s.bladzij?.zinnen || [])].join(' ');
    if (gat.includes('{')) await this.meld('fout', `er staat een { in beeld: ${kort(gat)}`, s);
    if (this.spel.droog) return;
    const [b, h] = this.maat, k = Object.entries(s.knoppen).filter(([n]) => !/^(woord|schuif|pen_|kras_)/.test(n));
    // de randen van het toneel (op een tablet smaller dan het scherm): wat daar half achter steekt is niet te klein, daar schuif je naartoe
    const w = k.filter(([n]) => n.includes(':')).map(([, r]) => r), links = Math.max(0, Math.min(...w.map((r) => r[0]))), rechts = Math.min(b, Math.max(...w.map((r) => r[0] + r[2])));
    const waar = s.blad || (s.scherm === 'wereld' ? s.plek : s.scherm), sier = !s.blad && s.scherm !== 'wereld';       // op de titel, in de film en in het slotbeeld is van alles aan te tikken voor de lol
    for (const [n, r] of k) {
      if (sier && !/^(verder|speel|nieuw|ouder|nogeens|titel|overslaan|door|begin)$/.test(n)) continue;
      const klein = (q) => q && min(q[2], q[3]) < 43.4 && !(n.includes(':') && (q[0] < links + 3 || q[1] < 3 || q[0] + q[2] > rechts - 3 || q[1] + q[3] > h - 3)), sl = `${waar} ${n}`;
      if (!klein(r) || this.gekeurd.has(sl)) continue;
      this.gekeurd.add(sl);
      await wacht(350);                                              // net opgebouwd, of nog in beweging?
      if (klein((await this.spel.stand())?.knoppen?.[n])) await this.meld('let op', `klein tikvlak: ${waar} ${n} is ${r[2].toFixed(0)} x ${r[3].toFixed(0)}`, s);
    }
    const mid = ([x, y, br, ho]) => [x + br / 2, y + ho / 2], sterk = k.filter(([n]) => /^(dier|voorwerp|uitgang):/.test(n) && !/:(speler|maatje)$/.test(n) || this.afl.dingen[`${s.plek}/${n.slice(5)}`]);
    for (let i = 0; i < sterk.length; i++) for (let j = i + 1; j < sterk.length; j++) {
      const [p, q] = [mid(sterk[i][1]), mid(sterk[j][1])];
      if (Math.hypot(p[0] - q[0], p[1] - q[1]) < 26) await this.meld('let op', `liggen bijna op elkaar: ${waar} ${sterk[i][0]} en ${sterk[j][0]}`, s);
    }
  }

  // ---------------------------------------------------------------- denken

  /** De kortste weg naar het einde vanaf hier: een lijst zetten zoals toets_puzzels.mjs ze noemt. */
  weg(s) {
    const v = s.verhaal, [g, k] = (v.gesprek || '').split('.'), kwam = v.weet?.kwam || [];
    this.belang ||= this.P.ontleed(this.afl).belang;
    const dan = [...v.vlaggen.filter((x) => this.belang.has(x)).sort().map((x) => ['zet', x]), ...v.tas.map((x) => ['geef', x]), ...(k && s.blad ? [['gesprek', g, k]] : [])];
    const sleutel = JSON.stringify([s.plek, dan, [...this.opgeraapt], kwam]);
    if (this.wegen.has(sleutel)) return this.wegen.get(sleutel);
    // staan we precies waar de vorige zet ons moest brengen? Dan is de rest van die weg nog steeds de kortste
    const w = this.vorige?.pad, t = w?.staten[0], gelijk = (a, b) => String([...a].sort()) === String([...b].sort());
    if (t && gelijk([...t.v].filter((x) => !/^(opgeraapt|gekomen)_/.test(x)), v.vlaggen.filter((x) => this.belang.has(x))) && gelijk(t.t, v.tas) && (t.c ? t.c.join('.') : '') === (s.blad ? v.gesprek : '')) {
      this.wegen.set(sleutel, w.length > 1 ? metStap(w.slice(1), w.staten.slice(1)) : []);
      return this.wegen.get(sleutel);
    }
    const afl = { ...this.afl, wereld: { ...this.afl.wereld, start: { plek: s.plek || this.afl.wereld.start.plek, dan } }, liggen: this.afl.liggen.filter((l) => !this.opgeraapt.has(l.voorwerp)),
      ...(this.afl.aankomst && { aankomst: this.afl.aankomst.filter((r, i) => !(r.eens && kwam.includes(String(r.id ?? i)))) }) };
    this.wegen.set(sleutel, kortsteWeg(this.P, afl, this.lot));
    return this.wegen.get(sleutel);
  }
  /** Bracht de vorige zet ons dichterbij? */
  async nagaan(s, pad) {
    if (!pad) throw new Vast('volgens het script is het einde vanaf hier niet meer te halen');
    const v = this.vorige;
    this.vorige = null;
    if (!v) return;
    const tas = (l) => String([...l].sort()), mist = (v.stap?.vlaggen || []).filter((x) => !/^(opgeraapt|gekomen)_/.test(x) && !s.verhaal.vlaggen.includes(x));
    // bracht de zet je ergens waar meteen iets gebeurt (een aankomst, in het script een eigen zet "kom wagon"), dan is dat al gedaan
    const daarna = String(v.pad?.[1]?.zet ?? v.pad?.[1] ?? '').startsWith('kom ') ? v.pad.staten?.slice(1, 4) || [] : [];      // en het gesprek dat dan begint
    const andereTas = v.stap && tas(v.stap.tas) !== tas(s.verhaal.tas) && !daarna.some((t) => tas(t.t) === tas(s.verhaal.tas));
    // een begroeting (`eens`) kent het script niet; zij gaat soms voor op wat je kwam doen
    if (v.groet) { if (mist.length || andereTas || pad.length >= v.lengte) await this.meld('let op', `de begroeting ${v.groet} gaat voor op wat "${v.zet}" hier moest doen; het kind moet het nog eens vragen`, s); return; }
    if (pad.length < v.lengte) {
      if (mist.length) await this.meld('fout', `na "${v.zet}" ontbreekt: ${mist}`, s);
      if (andereTas) await this.meld('fout', `na "${v.zet}" hoort in de tas ${tas(v.stap.tas) || 'niets'}, maar er zit ${tas(s.verhaal.tas) || 'niets'}`, s);
      if (v.stap && !this.run.grondig && s.blad && !daarna && v.stap.gesprek !== s.verhaal.gesprek) await this.meld('fout', `na "${v.zet}" hoort het gesprek ${v.stap.gesprek || 'uit'} te zijn, het is ${s.verhaal.gesprek || 'uit'}`, s);
    }
    if (pad.length >= v.lengte) {
      this.keer[v.zet] = (this.keer[v.zet] || 0) + 1;
      if (this.keer[v.zet] >= 3) throw new Vast(`"${v.zet}" is drie keer gedaan en het verhaal kwam niet verder`);
      await this.meld('fout', `"${v.zet}" deed niet wat het script verwacht (nog ${pad.length} zetten, het waren er ${v.lengte})`, s);
    }
  }
  uitgangen(plek) { return this.plekken[plek]?.uitgangen || []; }
  dicht(van, naar, s) {
    return (this.afl.wereld.dicht || []).some((d) => ((d.van === van && d.naar === naar) || (d.van === naar && d.naar === van)) && !this.klopt(d.tenzij, s));
  }
  /** De kortste route te voet: [plek, plek, ...] zonder de plek waar we zijn; null als hij er niet is. */
  route(van, naar, s) {
    const doet = new Set([...this.afl.wereld.plekken, ...this.afl.wereld.uitstapjes]), terug = new Map([[van, null]]), rij = [van];
    while (rij.length) {
      const p = rij.shift();
      if (p === naar) { const uit = []; for (let q = p; q !== van; q = terug.get(q)) uit.unshift(q); return uit; }
      for (const [a, b] of this.afl.wereld.wegen) for (const [x, y] of [[a, b], [b, a]]) if (x === p && doet.has(y) && !terug.has(y) && !this.dicht(x, y, s)) { terug.set(y, x); rij.push(y); }
    }
    return null;
  }

  // ---------------------------------------------------------------- doen

  async tik(id) { this.lezen.tikken++; await this.spel.tik(id); }
  /** Zorg dat iets in de wereld in beeld is; schuift een brede plek opzij. */
  async inBeeld(id) {
    for (const kant of ['', 'rechts', 'rechts', 'links', 'links', 'links']) {
      const s = await this.spel.stand();
      if (s.knoppen[id]) return true;
      if (kant && s.knoppen['schuif:' + kant]) { await this.tik('schuif:' + kant); await wacht(500); }
    }
    return !!(await this.spel.stand()).knoppen[id];
  }
  /** Tik op iets in de wereld en wacht tot er iets gebeurt. */
  async raak(id, wat, ms = 9000) {
    if (!await this.inBeeld(id)) { const s = await this.spel.stand(); throw new Vast(`${wat}: "${id}" is niet te tikken op ${s.plek}; wel: ${Object.keys(s.knoppen).join(' ')}`); }
    const voor = this.merk(await this.spel.stand());
    const s0 = await this.spel.stand();
    await this.tik(id);
    if (await this.totAnders(voor, ms / 3)) {
      if (vlag('echt')) for (let rust = 0, i = 0; i < 90 && rust < 15; i++) {      // op gewone snelheid loopt je dier er eerst heen, en de tik haalt ook een klikzin weg die er nog hing
        await wacht(100);
        const q = await this.spel.stand();
        if (q?.blad) break;
        rust = q && !q.loopt && !q.verhaal?.bezig ? rust + 1 : 0;
      }
      const t = await this.spel.stand(), erbij = (t.verhaal?.vlaggen || []).length + (t.verhaal?.tas || []).length !== (s0.verhaal?.vlaggen || []).length + (s0.verhaal?.tas || []).length;
      const weg = (s0.ligt || []).find((x) => x.startsWith('lint_') && !(t.ligt || []).includes(x) && id !== 'voorwerp:' + x);
      if (weg && t.plek === s0.plek && !t.blad && !erbij) { await this.meld('let op', `een tik op ${id} (${t.plek}) raapte het lintje op dat ervoor ligt`, t), this.omweg = true; }
      return;
    }
    if (!(await this.spel.stand()).knoppen[id]) return this.totAnders(voor, ms, wat);
    await this.tik(id);                                             // een tweede tik onderweg: je bent er meteen
    await this.totAnders(voor, ms, wat);
  }
  async loopNaar(plek) {
    let er = false;                                                 // we waren er, daar gebeurde meteen iets, en het verhaal bracht ons verder: ook goed
    for (let i = 0, n = 0; i < 12 && n < 150; n++) {
      const s = await this.wachtBeurt();
      if (this.beurt(s) === 'einde') return false;                    // wat daar gebeurde bracht ons tot het slot
      if (this.beurt(s) !== 'wereld') { er = er || n > 0 && s.plek === plek; await this.doeBeurt(s); continue; }
      if (s.plek === plek || er) return true;
      i++;
      const r = this.route(s.plek, plek, s);
      if (!r) throw new Vast(`er is geen weg van ${s.plek} naar ${plek}`);
      if (r.length > 1 && this.geweest.has(plek) && s.knoppen.kaart) { await this.metKaart(plek); continue; }
      await this.stapNaar(r[0], s);
    }
    throw new Vast(`${plek} is niet te bereiken`);
  }
  async stapNaar(naar, s) {
    const u = this.uitgangen(s.plek).find((x) => x.naar === naar);
    if (!u) throw new Vast(`${s.plek} heeft geen uitgang naar ${naar}`);
    this.lezen.reizen++;
    await this.raak('uitgang:' + u.id, `van ${s.plek} naar ${naar}`);
    const t = await this.wachtBeurt(15000, `aankomst op ${naar}`);
    if (t.plek !== naar && this.beurt(t) === 'wereld') await this.meld('fout', `uitgang ${u.id} van ${s.plek} bracht ons naar ${t.plek}, niet naar ${naar}`, t);
  }
  async metKaart(plek) {
    this.lezen.reizen++;
    await this.raak('kaart', 'de kaart openen');
    const s = await this.wachtBeurt();
    if (s.blad !== 'kaart') return;
    await this.noteer('kaart', Object.keys(s.knoppen).filter((k) => k.startsWith('plek_')).length + ' plekken te tikken', s, `kaart-${this.geweest.size}`);
    if (!s.knoppen['plek_' + plek]) { await this.meld('fout', `we waren al op ${plek}, maar de kaart laat ons er niet heen`, s); this.geweest.delete(plek); await this.tik('dicht'); return; }
    await this.tik('plek_' + plek);
    await this.spel.tot((t) => t.scherm === 'wereld' && t.blad !== 'kaart' && !t.wisselt && t.plek === plek, 12000 * this.run.traag, `met de kaart naar ${plek}`).catch((e) => { throw new Vast(e.message); });
  }
  async uitTas(voorwerp) {
    const s = await this.spel.stand();
    if (!s.knoppen['tas_' + voorwerp]) throw new Vast(`"${voorwerp}" zit in de tas, maar er is geen knop tas_${voorwerp}; wel: ${Object.keys(s.knoppen).filter((k) => !k.includes(':')).join(' ')}`);
    for (let i = 0; i < 4 && !this.spel.droog; i++) {                // ligt het vakje buiten beeld (een volle tas op een smalle telefoon), dan eerst op het pijltje, zoals een kind
      const { knoppen: k } = await this.spel.stand(), vak = k['tas_' + voorwerp], ernaast = k.molentje || k.kijk;
      if (!vak || !ernaast || Math.abs(vak[1] - ernaast[1]) > 30) break;
      const rechts = vak[0] + vak[2] > ernaast[0], links = vak[0] < 0;
      if (!rechts && !links) break;
      await this.spel.tikOp(rechts ? ernaast[0] - 4 : 6, vak[1] + vak[3] / 2);
      await wacht(400);
    }
    for (let i = 0; i < 2; i++) {                                    // had hij het al in de hand, dan legde deze tik het weg: nog eens
      await this.tik('tas_' + voorwerp);
      await wacht(this.spel.droog ? 0 : 150);
      if ((await this.spel.stand()).knoppen.kijk) break;
    }
    await this.noteer('in hand', voorwerp, await this.spel.stand(), `hand-${voorwerp}`);
  }

  /** Voer een zet uit het script uit. */
  async zet(z, s) {
    let m;
    await this.noteer('ZET', z, s);
    if ((m = z.match(/^pak (\w+)@(\w+)$/))) {
      if (!await this.ga(m[2], s)) return false;
      await this.raak('voorwerp:' + m[1], z);
      await this.spel.tot((t) => (t.verhaal.tas || []).includes(m[1]), 8000 * this.run.traag, `${m[1]} zit in de tas`).catch((e) => { throw new Vast(e.message); });
    } else if ((m = z.match(/^tik (\w+)\/(\w+)$/))) { if (!await this.ga(m[1], s)) return false; await this.raak('ding:' + m[2], z); }
    else if ((m = z.match(/^gebruik (\w+) op (\w+)\/(\w+)$/))) { if (!await this.ga(m[2], s)) return false; await this.uitTas(m[1]); await this.raak('ding:' + m[3], z); }
    else if ((m = z.match(/^geef (\w+) aan (\w+)@(\w+)$/))) { if (!await this.ga(m[3], s)) return false; await this.uitTas(m[1]); await this.raak('dier:' + m[2], z); }
    else if ((m = z.match(/^praat (\w+)@(\w+)$/))) { if (!await this.ga(m[2], s)) return false; await this.raak('dier:' + m[1], z); }
    else if ((m = z.match(/^uitgang (\w+)>(\w+)$/))) { if (!await this.ga(m[1], s)) return false; await this.raak('uitgang:' + this.uitgangen(m[1]).find((u) => u.naar === m[2])?.id, z); }
    else if ((m = z.match(/^bekijk (\w+)$/))) {      // een brief die nog niet gelezen is (de fles) gaat bij de eerste tik in de tas al open
      const s0 = await this.spel.stand();
      if (!s0.knoppen['tas_' + m[1]]) throw new Vast(`"${m[1]}" zit niet in de tas`);
      if (this.afl.voorwerpen[m[1]].doe?.[0]?.[0] === 'lees') await this.raak('tas_' + m[1], z);
      else { await this.uitTas(m[1]); await this.raak('kijk', z); }
    } else if ((m = z.match(/^kom (\w+)$/))) { if (s.plek === m[1]) await this.stapNaar(this.uitgangen(s.plek).find((u) => this.route(s.plek, u.naar, s))?.naar, s); await this.loopNaar(m[1]);
    } else throw new Vast(`de zet "${z}" past hier niet`);
    return true;
  }
  /** Naar de plek van een zet; false als we er nog niet (rustig) staan, of als er bij de aankomst iets gebeurde (Dons begint zelf): dan eerst opnieuw kijken. */
  async ga(plek, s) {
    if (s.plek === plek) return true;
    await this.loopNaar(plek);
    const t = await this.spel.stand(), wat = (x) => String([...x.verhaal.tas, ...x.verhaal.vlaggen.filter((v) => this.belang?.has(v))].sort());
    return t.plek === plek && this.beurt(t) === 'wereld' && wat(t) === wat(s);
  }

  /** Lees een zin voor, zo vaak als nodig. */
  async leesVoor(n, s) {
    const bord = s.blad === 'leesding' || !!s.samen, pogingen = s.pogingen || 0;
    const zin = bord ? s.zinnen.join(' / ') : s.zinnen[n - 1];
    const oor = this.run.oor !== 'geen' && s.fase !== 'tikken';
    await this.noteer(oor ? 'leest' : 'tikt', (s.zinnen.length > 1 && !bord ? `${n} van ${s.zinnen.length}: ` : '') + zin, s, `${bord ? 'bord' : 'kaart'}-${s.zinnen.join('-')}${pogingen ? '-poging' + pogingen : ''}${oor ? '' : '-tik'}`);
    if (!pogingen) { this.lezen.zinnen += bord ? s.zinnen.length : 1; this.lezen.woorden += zin.split(/[\s/]+/).length; }
    if (!oor) {
      if (this.echt && pogingen) this.echt['met een tik']++;
      const id = bord ? Object.keys(s.knoppen).find((k) => /^zin\d$/.test(k)) : 'zin' + n;
      if (!s.knoppen[id]) throw new Vast(`er mag getikt worden, maar ${id} is er niet`);
      const voor = this.merk(s);
      await this.tik(id);
      if (s.per_woord) {                                             // een tik per woord, tot de zin uit is
        for (let i = 0; i < 40; i++) {
          await this.totAnders(voor, 2500);
          const q = await this.spel.stand(), hier = Object.keys(q.knoppen).find((k) => (bord ? /^zin\d$/ : new RegExp(`^zin${n}$`)).test(k));
          if (!hier || !q.per_woord || String(q.zinnen) !== String(s.zinnen) || q.fase !== 'tikken') return;
          const al = JSON.stringify(q.raak);
          await this.tik(hier);
          for (const eind = Date.now() + 2500; Date.now() < eind;) { const t = await this.spel.stand(); if (!t || JSON.stringify(t.raak) !== al || t.fase !== 'tikken') break; await wacht(30); }
        }
        throw new Vast(`na veertig tikken is de zin nog niet uit: ${kort(zin)}`);
      }
      if (await this.totAnders(voor, 2500)) return;
      await this.meld('let op', `een tik op ${id} in ${s.blad} ging verloren: ${kort(zin)}`, s);
      await this.tik(id);
      return this.totAnders(voor, 8000, `tik op ${id}`);
    }
    if (s.knoppen.lees) {
      await this.tik('lees');
      const voor = this.merk(s);
      if (!await this.totAnders(voor, 2500)) { await this.meld('let op', `een tik op "Ik lees voor" ging verloren: ${kort(zin)}`, s); await this.tik('lees'); }
    }
    const t = await this.spel.tot((q) => q.oor.nu === 'luistert' || q.fase === 'tikken' || !q.blad || q.blad === 'luister', (this.run.oor === 'echt' ? 20000 : 8000) * this.run.traag, 'het oor luistert').catch((e) => { throw new Vast(e.message); });
    if (t.oor.nu !== 'luistert') { if (!pogingen) { this.lezen.zinnen -= bord ? s.zinnen.length : 1; this.lezen.woorden -= zin.split(/[\s/]+/).length; } return; }      // eerst nog een vraag; zo telt de zin niet dubbel
    if (this.uit && !bord) await this.noteer('luistert', t.kop || '', t, `luistert-${s.zinnen.length}`);
    if (this.run.oor === 'echt') return this.spreekVoor(n, s, pogingen);
    if (this.run.mee && !pogingen && t.mee?.length > 1 && t.mee.includes(false)) await this.leesMee(t);
    for (let i = 0; i < 4; i++) {
      const voor = this.merk(await this.spel.stand()), al = this.meegelezen();
      try { await this.spel.lees(bord ? 1 : n, this.run.doof && pogingen < 2 && i < 2 ? 0.3 : 1); } catch (e) { if (!/luistert niet/.test(e.message)) throw e; }
      if (this.meegelezen() === al) await this.totAnders(voor, (this.afl.niveau || 'E4') === 'E4' ? 8000 : 12000, 'voorlezen');      // in groep 5 mag een kind langer nadenken (ronde.gd, DENK_MEEST)
      // tot de ronde om is, of een nieuwe poging begint
      const anders = (q) => !q.blad || q.fase !== 'luistert' || (q.pogingen || 0) > pogingen || String(q.zinnen) !== String(t.zinnen) || q.spel?.beurten !== t.spel?.beurten;      // in een speelvorm kunnen dezelfde zinnen meteen weer klaarliggen
      await this.spel.tot((q) => anders(q) || this.meegelezen() > al, 9000 * this.run.traag, 'de ronde is om na het voorlezen').catch((e) => { throw new Vast(e.message); });
      if (this.meegelezen() === al) return;
      // het klonk te kort om een zin te zijn: het spel luistert door, en het kind leest zijn zin nog eens
      await this.noteer('nog eens', 'het spel luistert gewoon door', t);
      if (anders(await this.spel.tot((q) => anders(q) || q.oor.nu === 'luistert', 8000 * this.run.traag, 'het oor luistert weer').catch((e) => { throw new Vast(e.message); }))) return;
    }
  }

  /** Zo vaak zei het spel dat een beurt over de ballon ging. */
  meegelezen() { return this.spel.regels.filter((x) => /\] meegelezen/.test(x.r)).length; }
  /** Het kind leest eerst de ballon hardop. Daarna moet het spel nog gewoon luisteren, zonder dat er iets geteld is. */
  async leesMee(s) {
    this.lezen.mee = (this.lezen.mee || 0) + 1;
    const al = this.meegelezen();
    try { await this.spel.mee(1); } catch (e) { if (!/luistert niet/.test(e.message)) throw e; return; }
    const t = await this.spel.tot((q) => !q.blad || q.fase !== 'luistert' || (q.pogingen || 0) > (s.pogingen || 0) || (this.meegelezen() > al && q.oor.nu === 'luistert'), 8000 * this.run.traag, 'het oor luistert weer na het meelezen').catch((e) => { throw new Vast(e.message); });
    if ((t.pogingen || 0) > (s.pogingen || 0) || t.tekst !== s.tekst) await this.meld('fout', `de ballon hardop gelezen, en dat telde als een poging: "${kort(t.tekst)}"`, t);
    else if (t.fase !== 'luistert') await this.meld('fout', `de ballon hardop gelezen, en het luisteren hield op (${t.fase})`, t);
    if (!(t.mee || [true]).every(Boolean)) await this.meld('let op', `de ballon kleurde niet helemaal mee: ${kort(s.tekst)}`, t);
  }

  /** Met het echte oor: een opname van precies deze zin in de microfoon (--stemmen map met <zin-id>.wav), en kijken of het spel hem kiest. */
  async spreekVoor(n, s, pogingen) {
    const bord = s.blad === 'leesding' || !!s.samen, zinnen = bord ? s.zinnen : [s.zinnen[n - 1]], e = (this.echt ||= { rondes: 0, 'in een keer': 0, 'tweede keer': 0, opnieuw: 0, vanzelf: 0, 'met een tik': 0, verkeerd: 0, 'zonder opname': 0 });
    if (!pogingen) e.rondes++;
    const wavs = this.run.tegen && pogingen < 2 ? [this.run.tegen] : zinnen.map((z) => [this.zinId(z), z.toLowerCase().normalize('NFD').replace(/[^a-z ]/g, '').replace(/ +/g, '_')].map((q) => path.join(this.run.stemmen, q + '.wav')).find((f, i) => i || fs.existsSync(f)));
    if (wavs.some((w) => !fs.existsSync(w))) { e['zonder opname']++; await this.meld('let op', `geen opname van: ${zinnen.join(' / ')}`, s); const q = await this.spel.stand(); return this.tik(q.knoppen.klaar ? 'klaar' : 'lees'); }
    // wat het spel zelf meldt over de uitslag van het oor; zo missen we niets als de kaartjes meteen weer weg zijn
    let vanaf = this.spel.regels.length;
    // na `[proef] meegelezen` komt de uitslag van een beurt over de ballon; dat is er geen, het spel luistert door
    const uitslag = () => { const r = this.spel.regels.slice(vanaf).map((x) => x.r).filter((x) => /uitslag keuze|\] meegelezen/.test(x)); return r.filter((x, i) => !/meegelezen/.test(x) && !/meegelezen/.test(r[i - 1] || '')).map((x) => x.match(/uitslag keuze=(-?\d+) reden=(.*) raak=(.*)/)).find(Boolean); };
    const ballon = !pogingen && this.run.ballonnen && (s.mee || []).length && this.ballonWav(s.tekst);
    if (ballon) {
      e['ballon mee'] = (e['ballon mee'] || 0) + 1;
      await wacht(250); await this.spel.spreek(ballon); await wacht(1000 * this.run.adem);
      const q = await this.spel.stand(), k = q.mee || [];
      e['ballonwoorden gekleurd'] = [k.filter(Boolean).length + (e['ballonwoorden gekleurd']?.[0] || 0), k.length + (e['ballonwoorden gekleurd']?.[1] || 0)];
      if ((q.pogingen || 0) > 0 || q.blad && String(q.zinnen) === String(s.zinnen) && q.tekst !== s.tekst) { e['ballon telde'] = (e['ballon telde'] || 0) + 1; await this.meld('fout', `de ballon hardop gelezen, en dat telde als een poging: ${kort(s.tekst)}`, q); }
      if (!q.blad || String(q.zinnen) !== String(s.zinnen) || q.fase === 'af') { e['ballon koos'] = (e['ballon koos'] || 0) + 1; this.vorige = null; await this.meld('fout', `alleen de ballon gelezen, en er werd een kaartje gekozen: ${kort(s.tekst)}`, q); return; }
      if (q.oor.nu !== 'luistert') await this.meld('let op', `na het meelezen luistert het oor niet (${q.fase}, ${q.oor.nu})`, q);
    }
    if (ballon) vanaf = this.spel.regels.length;
    const t0 = Date.now(), eind = t0 + 60000 * this.run.traag;
    if (!ballon) await wacht(250);
    let sprak = 0;
    for (let keer = 0; !uitslag() && Date.now() < eind; keer++) {
      // Klonk het te kort om een zin te zijn, dan luistert het spel gewoon door, zonder iets te vragen. Het kind leest hem dan nog eens.
      if (keer) { e['nog eens gelezen'] = (e['nog eens gelezen'] || 0) + 1; await this.spel.tot((x) => x.oor.nu === 'luistert' || !x.blad, 8000 * this.run.traag, 'het oor luistert weer').catch((x) => { throw new Vast(x.message); }); }
      const al = this.meegelezen();
      for (const w of wavs) { if (uitslag()) break; await this.spel.spreek(w); await wacht(300); }
      sprak = Date.now();
      while (!uitslag() && Date.now() < eind && Date.now() - sprak < (this.meegelezen() > al ? 7000 : 14000)) await wacht(40);
    }
    const u = uitslag(), na = Math.max(0, Date.now() - sprak) / 1000;
    if (!u) throw new Vast('het echte oor gaf na een minuut nog geen uitslag');
    const q = await this.spel.tot((x) => !x.blad || (x.pogingen || 0) > pogingen || x.fase === 'af' || x.fase === 'spreekt' || String(x.zinnen) !== String(s.zinnen) || String(x.spel?.beurten) !== String(s.spel?.beurten) || String(x.spel?.waar) !== String(s.spel?.waar), 8000 * this.run.traag, 'er gebeurt iets met de uitslag').catch((e) => { throw new Vast(e.message); });
    const door = String(q.spel?.beurten) !== String(s.spel?.beurten) || !((q.pogingen || 0) > pogingen && q.fase !== 'af' && q.fase !== 'spreekt' && String(q.zinnen) === String(s.zinnen)), keuze = +u[1], zijn = /** het oor geeft bij een regel uit meer zinnen de keuze */ bord ? 0 : n - 1;
    this.echteTijd = [...(this.echteTijd || []), na];
    const vreemd = this.run.tegen && pogingen < 2;
    if (!door) e.opnieuw++;
    else if (vreemd && keuze >= 0) { e.verkeerd++; this.vorige = null; await this.meld('fout', `iets heel anders voorgelezen, en toch werd gekozen: ${bord ? 'het hele bord' : s.zinnen[keuze]} (gekleurd ${u[3]})`, s); }
    else if (keuze >= 0 && keuze !== zijn) { e.verkeerd++; await this.meld('fout', `voorgelezen "${zinnen[0]}", gekozen "${s.zinnen[keuze]}"`, s); }
    else e[keuze < 0 ? 'vanzelf' : pogingen ? 'tweede keer' : 'in een keer']++;
    await this.noteer('gehoord', `keuze ${keuze + 1 || 'geen'}, ${u[2]}, gekleurd ${u[3]}, ${na.toFixed(1)} s na het laatste woord${door ? '' : ': nog een keer'}`, s);
    // de ronde helemaal laten aflopen
    if (door) await this.spel.tot((x) => x.fase !== 'af' || !x.blad || !!x.spel, 8000 * this.run.traag, 'de ronde is om').catch((x) => { throw new Vast(x.message); });
  }
  /** De opname van wat het dier zegt, of null. */
  ballonWav(tekst) {
    if (!this.dierIds) { this.dierIds = new Map(); (function loop(x, m) { if (Array.isArray(x) && x.length >= 4 && x.slice(0, 4).every((y) => typeof y === 'string')) m.set(x[3], x[0]); else if (x && typeof x === 'object') Object.values(x).forEach((y) => loop(y, m)); })(this.afl, this.dierIds); }
    const id = this.dierIds.get(tekst);
    return id ? ['.wav', '.ogg'].map((e) => path.join(this.run.ballonnen, id + e)).find((f) => fs.existsSync(f)) || null : null;
  }
  zinId(tekst) {
    if (tekst === this.afl.titel + '!') return this.afl.id.replace('aflevering', 'a') + '_titel';
    if (!this.ids) { this.ids = new Map(); const f = (z) => this.ids.set(z[1], z[0]); for (const g of Object.values(this.afl.gesprekken)) for (const k of Object.values(g.knopen)) for (const c of k.kies || []) f(c.zin); for (const d of Object.values(this.afl.leesdingen)) d.regels.forEach(f); }
    return this.ids.get(tekst);
  }

  /** Welke van de zinnen? Kijkt in het script welke de weg naar het einde is; bij grondig eerst alles wat nog niet gelezen is. */
  async kies(s) {
    const [g, k] = (s.verhaal?.gesprek || '').split('.'), knoop = this.afl.gesprekken[g]?.knopen[k];
    if (!knoop) { if (s.zinnen.length > 1) await this.meld('let op', `kaartjes zonder bekend gesprek (${s.verhaal?.gesprek || 'leeg'}): ${s.zinnen.join(' | ')}`, s); return 1; }
    const keuzes = s.zinnen.map((t) => knoop.kies?.find((c) => this.tekst(c.zin[1], s) === t && this.klopt(c.als, s)) || knoop.kies?.find((c) => this.tekst(c.zin[1], s) === t));
    if (keuzes.includes(undefined)) await this.meld('fout', `een kaartje dat niet bij ${g}.${k} hoort: ${s.zinnen[keuzes.indexOf(undefined)]}`, s);
    const ids = keuzes.map((c) => c?.id), horen = s.verhaal.kaartjes || [];
    if (JSON.stringify(horen) !== JSON.stringify(ids)) await this.meld('fout', `stand().verhaal.kaartjes [${horen}] is niet wat er ligt [${ids}] in ${g}.${k}`, s);
    for (const c of keuzes) if (c && !this.klopt(c.als, s)) await this.meld('fout', `kaartje ${g}.${k}.${c.id} ligt er, maar zijn voorwaarde klopt niet`, s);
    const nr = (i) => i + 1, al = (c) => this.gedaan.has(`${g}.${k}.${c.id}`);
    const kiesNr = (i) => { this.gedaan.add(`${g}.${k}.${ids[i]}`); return nr(i); };
    if (this.run.zwerf && this.zwerf > 0) return kiesNr(Math.floor(this.dobbel() * ids.length));
    const pad = this.weg(s); await this.nagaan(s, pad);
    const doel = pad[0]?.match(/^kies (\w+)\.(\w+)\.(\w+)$/)?.[3];
    if (this.run.grondig) { const i = keuzes.findIndex((c) => c && !al(c) && !c.sluit && c.id !== doel && c.naar !== 'einde'); if (i >= 0) return kiesNr(i); }
    if (this.run.spelletjes && knoop.kies.some((c) => this.isSpel(c) && !al(c))) {
      let i = keuzes.findIndex((c) => this.isSpel(c) && !al(c)); if (i < 0) i = keuzes.findIndex((c) => c && !al(c) && !c.sluit && c.id !== doel && !c.naar);      // eerst wat ervoor ligt
      if (i >= 0) return kiesNr(i);
      if (s.knoppen.meer) return 'meer';
    }
    if (doel) {
      let i = ids.indexOf(doel);
      if (i >= 0 && this.nieuw) {                                      // een keuze voor het dal: welke maakt voor het verhaal niet uit
        const ook = keuzes.map((c, j) => j).filter((j) => keuzes[j] && this.zelfde(keuzes[j], keuzes[i])), wil = this.run.keus || 'dobbel';
        i = ook[wil === 'dobbel' ? Math.floor(this.dobbel() * ook.length) : (Math.max(1, +wil) - 1) % ook.length];
      }
      if (i >= 0) { this.vorige = { zet: pad[0], lengte: pad.length, stap: pad.stap, pad }; return kiesNr(i); }
      if (s.knoppen.meer) return 'meer';
      const j = keuzes.findIndex((c) => c && !al(c) && !c.sluit);
      if (j >= 0) return kiesNr(j);
      throw new Vast(`het kaartje "${doel}" komt niet boven in ${g}.${k}; er liggen: ${ids}`);
    }
    // een keuze die blijft (de baan van Ebbe) maakt hij ook als het einde er niet op wacht: anders speelt niemand haar
    const dal = keuzes.map((c, j) => j).filter((j) => keuzes[j] && !al(keuzes[j]) && (keuzes[j].dan || []).some((q) => q[0] === 'dal'));
    if (this.nieuw && dal.length) { this.maakt = g; const wil = this.run.keus || 'dobbel'; return kiesNr(dal[wil === 'dobbel' ? Math.floor(this.dobbel() * dal.length) : (Math.max(1, +wil) - 1) % dal.length]); }
    if (this.maakt === g && keuzes[0]) { this.maakt = ''; return kiesNr(0); }
    // klaar hier: zeg gedag als dat kan, en ga anders weg
    const i = keuzes.findIndex((c) => c?.sluit); if (i >= 0) return kiesNr(i);
    const j = keuzes.findIndex((c) => c?.naar === 'einde'); if (j >= 0) return kiesNr(j);
    return s.knoppen.weg ? 0 : 1;
  }

  /** Is dit een kaartje voor een los spelletje (kern/oefening.gd)? */
  isSpel(c) { return !!c?.dan?.some((g) => g[0] === 'speel' && LOS.includes(this.afl.spelen[g[1]].vorm)); }
  /** Naar wie nog een spelletje heeft dat nu mag, of het ding waar zo een gesprek mee begint (een bord), en daar op tikken. */
  naarSpel(s) {
    const borden = Object.entries(this.afl.dingen).flatMap(([d, x]) => (x.doe || []).flatMap((r) => (r.dan || []).filter((g) => g[0] === 'gesprek').map((g) => ({ gesprek: g[1], als: r.als, plek: d.split('/')[0], knop: 'ding:' + d.split('/')[1] }))));
    for (const w of [...this.afl.wonen.map((w) => ({ ...w, knop: 'dier:' + [w.figuur].flat()[0] })), ...borden]) {
      const g = this.afl.gesprekken[w.gesprek], open = Object.entries(g?.knopen || {}).some(([k, x]) => (x.kies || []).some((c) => this.isSpel(c) && !this.gedaan.has(`${w.gesprek}.${k}.${c.id}`)));
      if (!open || !this.klopt(w.als, s) || (this.keer['spel ' + w.gesprek] || 0) > 8) continue;
      if (s.plek === w.plek && s.knoppen[w.knop]) { this.keer['spel ' + w.gesprek] = (this.keer['spel ' + w.gesprek] || 0) + 1; return ['praat', () => this.probeer(w.knop)]; }
      if (s.plek !== w.plek && this.route(s.plek, w.plek, s) && !this.dicht(s.plek, w.plek, s)) return ['uitstapje', () => this.loopNaar(w.plek)];
    }
    return null;
  }

  /** Wat een nieuwsgierig kind op deze plek nog doet. null = niets meer. */
  extra(s, pad) {
    const spel = this.run.spelletjes && this.naarSpel(s); if (spel) return spel;
    if (!this.run.grondig) return null;
    const p = s.plek, eens = (sl) => { if (this.gedaan.has(sl)) return false; this.gedaan.add(sl); return true; };
    const k = Object.keys(s.knoppen);
    if (k.includes('voorwerp:lint_' + p) && eens('lint ' + p)) return ['lint', async () => { await this.raak('voorwerp:lint_' + p, 'het lintje pakken'); }];
    for (const d of k.filter((x) => x.startsWith('dier:') && !/:(speler)$/.test(x))) if (eens(`praat ${d}@${p}`)) return ['praat', () => this.probeer(d)];
    for (const d of k.filter((x) => x.startsWith('ding:'))) if (eens(`${d}@${p}`)) return ['tik', () => this.probeer(d)];
    const n = this.geweest.size;
    if (k.includes('maatje') && n >= 2 && n <= 4 && eens('hint ' + n)) return ['hint', async () => { await this.tik('maatje'); await wacht(300); const t = await this.spel.stand(); await this.noteer('hint', t.verhaal?.paneel?.paneel || t.paneel || '', t, `hint-${n}`); }];
    if (k.includes('boekje') && n % 6 === 2 && eens('boekje ' + n)) return ['boekje', () => this.bladerBoekje()];
    // uitstapjes hiernaast, en voor het slot alles waar we nog niet waren
    const nogniet = [...this.afl.wereld.plekken, ...this.afl.wereld.uitstapjes].filter((q) => !this.geweest.has(q) && this.route(p, q, s));
    const naast = nogniet.find((q) => this.route(p, q, s).length === 1 && !this.dicht(p, q, s) && (this.afl.wereld.uitstapjes.includes(q) || (this.nieuw && !JSON.stringify(pad).includes(q)))) || (pad.length <= 1 ? nogniet[0] : null);      // ook een plek die het verhaal niet nodig heeft: de hut van Dot
    if (naast) return ['uitstapje', () => this.loopNaar(naast)];
    return null;
  }
  /** Tik op iets zonder te eisen dat er iets verandert (een grapje, een kijkzin in het paneel). */
  async probeer(id) {
    const voor = this.merk(await this.spel.stand());
    await this.tik(id);
    // een grapje zonder verhaal erbij hoeft niets te veranderen
    if (await this.totAnders(voor, id.startsWith('ding:') && !this.afl.dingen[`${(await this.spel.stand()).plek}/${id.slice(5)}`] ? 300 : vlag('echt') ? 4000 : 1200)) return;      // op gewone snelheid loopt je dier er eerst heen
    if (id.startsWith('dier:') && this.afl.wonen.some((w) => [w.figuur].flat().includes(id.slice(5)) && !w.gesprek)) return;      // die is alleen blij je te zien
    if (!id.startsWith('ding:')) await this.meld('let op', `een tik op ${id} deed niets (${(await this.spel.stand()).plek})`, await this.spel.stand());
  }
  async bladerBoekje() {
    await this.raak('boekje', 'het boekje openen');
    const er = Object.keys((await this.wachtBeurt()).knoppen).filter((n) => n.startsWith('tab_')).map((n) => n.slice(4));
    for (const t of this.nieuw ? er : ['lied', 'sporen', 'watnu', 'lintjes']) {
      const s = await this.spel.stand();
      if (!s.knoppen['tab_' + t]) { await this.meld('fout', `het boekje heeft geen tab_${t}`, s); continue; }
      await this.tik('tab_' + t); await wacht(this.spel.droog ? 0 : 200);
      await this.noteer('boekje', t, await this.spel.stand(), `boekje-${t}-${this.geweest.size}`);
    }
    await this.tik('dicht');
  }

  /** Het toestel een kwartslag. Er mag niets door weggaan of veranderen, behalve waar het ligt; en alles wat te tikken was is dat weer, binnen het scherm. */
  async draai(b, s) {
    await this.noteer('STOORT', `draai tijdens ${b}`, s);
    if (this.spel.droog) return;
    await this.spel.draai();
    this.maat = [this.spel.page.viewportSize().width, this.spel.page.viewportSize().height]; this.gekeurd.clear();
    const t = await this.wachtBeurt(20000, `na het draaien (tijdens ${b}) is het kind weer aan de beurt`), wat = (q) => JSON.stringify([q.scherm, q.blad, q.plek, q.tekst, q.zinnen, q.fase === 'tikken', q.verhaal?.vlaggen, q.verhaal?.tas, q.verhaal?.gesprek, q.spel?.deel]);
    await this.noteer('gedraaid', `${this.maat.join(' x ')} tijdens ${b}`, t, `rond-gedraaid-${b}-${this.maat[0] > this.maat[1]}-${t.spel?.vorm || t.blad}`);
    if (wat(t) !== wat(s)) await this.meld('fout', `na het draaien tijdens ${b} is er iets anders: ${kort(wat(s), 200)} werd ${kort(wat(t), 200)}`, t);
    const echte = (q) => Object.keys(q.knoppen).filter((n) => !/^(woord|schuif|uitgang:|pen_|kras_)/.test(n)), kwijt = echte(s).filter((n) => !t.knoppen[n]);
    if (kwijt.length && b !== 'speel') await this.meld(kwijt.some((n) => !n.includes(':')) ? 'fout' : 'let op', `na het draaien tijdens ${b} (${s.blad || s.plek}) is niet meer te tikken: ${kwijt}`, t);
    if (await this.spel.leeg()) await this.meld('fout', `na het draaien tijdens ${b} is het scherm een egaal vlak`, t);
  }
  async stoor(b, s) {
    this.tel[b] = (this.tel[b] || 0) + 1;
    const hier = `${s.verhaal?.gesprek || ''} ${s.tekst || ''} ${(s.zinnen || []).join(' ')}`, i = this.storingen.findIndex((x) => x.bij === b && (x.waar ? hier.includes(x.waar) : x.n <= this.tel[b]) && !(x.wat === 'draai' && this.gedraaid));
    if (this.gedraaid && --this.gedraaid === 0) { await this.draai(b, s); return true; }
    if (i < 0) return false;
    const { wat } = this.storingen.splice(i, 1)[0];
    if (wat === 'draai') { this.gedraaid = 6; await this.draai(b, s); return true; }
    await this.noteer('STOORT', `${wat} tijdens ${b}`, s);
    this.vorige = null;
    const v = s.verhaal;
    if (wat === 'stop') { await this.tik(['stoppen', 'weg', 'dicht'].find((n) => s.knoppen[n])); await wacht(this.spel.droog ? 0 : 400); }
    else if (wat === 'terug') { await this.spel.terug(); await wacht(this.spel.droog ? 0 : 400); }
    else if (wat === 'weg') {
      if (b === 'lezen' && s.knoppen.lees) { await this.tik('lees'); await wacht(this.spel.droog ? 0 : 400); }
      await this.spel.weg(); await wacht(this.spel.droog ? 0 : 300);
    } else if (wat === 'herlaad') {
      await wacht(this.spel.droog ? 0 : 1200);                       // de browser schrijft de opslag niet meteen weg
      await this.spel.herlaad();
      const t = await this.wachtBeurt(60000, 'het spel is terug na herladen');
      if (this.beurt(t) !== 'titel' || !t.knoppen.verder) throw new Vast('na herladen is er geen "Verder spelen" op de titel');
      await this.noteer('titel', 'na herladen', t, 'titel-verder');
      await this.tik('verder');
      const na = await this.wachtBeurt(20000, 'het verhaal gaat verder na herladen');
      const kwijt = [...v.vlaggen.filter((x) => !na.verhaal.vlaggen.includes(x)), ...v.tas.filter((x) => !na.verhaal.tas.includes(x))];
      if (kwijt.length) await this.meld('fout', `na herladen kwijt: ${kwijt}`, na);
      if (na.plek !== s.plek && s.plek && na.plek) await this.meld('fout', `na herladen op ${na.plek} in plaats van ${s.plek}`, na);
      if (!this.spel.droog) { let leeg = true; for (let k = 0; k < 10 && (leeg = await this.spel.leeg()); k++) await wacht(500); if (leeg) await this.meld('fout', 'na herladen blijft het scherm een egaal vlak, terwijl het spel erachter doorgaat', na); }
    } else throw new Error('onbekende storing: ' + wat);
    return true;
  }
  /** Een groot mens zet "Liever tikken dan voorlezen" aan: helemaal onderaan in "Voor grote mensen". */
  async zetTikken() {
    this.gezet = true;
    if (this.spel.droog) return;
    await this.tik('ouder');
    let s = await this.spel.tot((q) => q.blad === 'ouder', 8000, 'Voor grote mensen');
    if (s.knoppen.liever_tikken) await this.meld('fout', 'de schakelaar voor tikken staat meteen in beeld', s);
    const [b, h] = this.maat;
    for (let i = 0; i < 40 && !(s.knoppen.liever_tikken && s.knoppen.liever_tikken[1] + s.knoppen.liever_tikken[3] < h - 4); i++) { await this.spel.veeg([b / 2, h * 0.8], [b / 2, h * 0.35]); await wacht(150); s = await this.spel.stand(); }
    await wacht(600); await this.tik('liever_tikken'); await wacht(200);
    await this.noteer('ouder', 'liever tikken aan', await this.spel.stand(), 'ouder-tikken');
    await this.tik('dicht'); await this.spel.tot((q) => !q.blad, 8000, 'terug op de titel');
  }
  /** Er kan niet geluisterd worden: het verhaal wacht, en gaat pas verder als de microfoon mag. De ene keer probeert het spel dat zelf, de andere keer met de knop. */
  async wachtblad(s) {
    this.wachtte = (this.wachtte || 0) + 1; this.vorige = null;
    await this.noteer('wacht', s.tekst, s, 'wachtblad-' + this.wachtte);
    if (s.knoppen.verder || Object.keys(s.knoppen).some((n) => /^zin\d$/.test(n))) await this.meld('fout', `op het wachtblad is er een weg om door te gaan: ${Object.keys(s.knoppen)}`, s);
    await wacht(this.spel.droog ? 0 : 9000);
    if ((await this.spel.stand()).blad !== 'luister') await this.meld('fout', 'zonder microfoon ging het verhaal toch door', s);
    if (!this.run.geenmic) throw new Vast('het spel hoort het kind niet, en dat had hier wel gemoeten');
    await this.spel.mic('ja');
    if (this.wachtte % 2 === 0) await this.tik('luister').catch(() => {});      // misschien was het spel de knop voor
    await this.spel.tot((q) => q.blad !== 'luister', 20000 * this.run.traag, 'de microfoon mag weer, en het verhaal gaat verder').catch((e) => { throw new Vast(e.message); });
  }
  /** Tik op een woord en wacht tot het gespeld is. Er mag niets door veranderen, behalve dat het woord er groot staat. */
  async spelWoord(id, s) {
    await this.tik(id);
    const t = await this.spel.tot((q) => q.voorzeg, 3000 * this.run.traag, `na een tik op ${id} wordt het woord gespeld`).catch((e) => { throw new Vast(e.message); });
    await this.noteer('spelt', `${t.voorzeg.woord} (${t.voorzeg.letter})`, t, 'spelt-' + id.replace(/_.*/, ''));
    const u = await this.spel.tot((q) => !q.voorzeg && (q.fase !== 'luistert' || q.oor.nu === 'luistert'), 20000 * this.run.traag, 'het woord is uit').catch((e) => { throw new Vast(e.message); });
    if (String(u.zinnen) !== String(s.zinnen) || u.tekst !== s.tekst || u.pogingen !== s.pogingen || u.fase !== s.fase) await this.meld('fout', `een tik op een woord (${t.voorzeg.woord}) koos iets, telde of ging verder (${s.fase} -> ${u.fase})`, u);
  }
  /** Een willekeurige tik, zoals een kind dat zomaar wat doet. */
  async zwerfStap(b, s) {
    this.zwerf--;
    this.vorige = null;
    const k = Object.keys(s.knoppen).filter((n) => !['menu', 'titel', 'wis', 'liever_tikken'].includes(n)), id = k[Math.floor(this.dobbel() * k.length)];
    if (!id) return;
    if (this.dobbel() < 0.06) { await this.noteer('zwerft', 'terugknop', s); await this.spel.terug(); }
    else { await this.noteer('zwerft', id, s); await this.spel.tik(id).catch(() => {}); }
    await wacht(this.spel.droog ? 0 : 120 + this.dobbel() * 400);
  }

  async doeBeurt(s) {
    const b = this.beurt(s);
    if (b && b !== 'titel' && await this.stoor(b, s)) return;
    if (b === 'speel') return this.speelStap(s, this.merk(s));
    if (this.zwerf > 0 && !['titel', 'luister', 'dier', 'intro', 'einde', 'lezen', 'vorige', 'kies', 'blijft', 'rust'].includes(b)) return this.zwerfStap(b, s);
    const voor = this.merk(s), kring = JSON.stringify([b, s.plek, s.tekst, s.zinnen, s.regel, s.verhaal]);
    if (!this.run.zwerf && (this.keer[kring] = (this.keer[kring] || 0) + 1) > (b === 'wereld' ? 80 : 12)) throw new Vast(`hij draait in een kring: ${b} ${kort(s.tekst || s.zinnen || '')}`);
    switch (b) {
      case 'titel': {
        const id = titelKnop(s, this.afl.id, this.begonnen || !this.tweede && s.knoppen.verder ? 'verder' : 'nieuw');      // een verhaal dat al loopt gaat verder, tenzij deze run nog eens begint
        if (!s.knoppen[id]) throw new Vast('geen knop om te beginnen; wel: ' + Object.keys(s.knoppen));
        if (this.run.tikken && !this.gezet) await this.zetTikken();
        await this.noteer('titel', id, s, s.vakje ? 'titel-vakje' : /^afl_/.test(id) ? 'titel' : 'titel-' + id);
        if (id === 'nee_ja' && !this.spel.droog) await wacht(800);                 // een dubbele tik telt daar niet
        await this.tik(id);
        return this.totAnders(voor, 15000, 'beginnen');
      }
      case 'kies': {                                                  // het blad met alle verhalen van een oude uitgave (overstap.js); loopt dit verhaal al, dan komt er een vraagje
        const id = s.knoppen.nieuw ? (this.begonnen ? 'verder' : 'nieuw') : 'afl_' + this.afl.id;
        await this.noteer('kiest', id, s, 'kies-' + id);
        if (!s.knoppen[id]) throw new Vast(`${id} staat niet op het blad met verhalen; wel: ${Object.keys(s.knoppen)}`);
        await this.tik(id);
        return this.totAnders(voor, 60000, 'een verhaal kiezen');
      }
      case 'vorige': await this.noteer('vorige', s.tekst, s, `vorige-${s.tekst}`); await wacht(this.spel.droog || !vlag('echt') ? 0 : 300); await this.tik('verder'); return this.totAnders(voor, 8000, 'de vorige bladzij');
      case 'blijft': { const id = 'blijft_' + (this.run.blijft || 'nieuw'); await this.noteer('blijft', id, s, 'blijft'); await this.tik(id); return this.totAnders(voor, 8000, id); }
      case 'rust': await this.noteer('rust', 'nog even door', s, 'rust'); await this.tik('verder_lezen'); return this.totAnders(voor, 8000, 'verder lezen');
      case 'cadeau': {                                                // na een los spelletje, een keer
        const id = this.dobbel() < 0.5 ? 'trek_aan' : 'straks';
        await this.noteer('cadeau', `${s.kleed}: ${s.tekst} -> ${id}`, s, 'cadeau-' + s.kleed); await this.tik(id); return this.totAnders(voor, 8000, 'het cadeau');
      }
      case 'dier': {
        const alle = Object.keys(s.knoppen).filter((n) => n.startsWith('dier_')), id = alle[(this.run.nr || 0) % (alle.length || 1)] || 'dicht';
        await this.noteer('dier', id, s, 'kiesdier'); await wacht(this.spel.droog ? 0 : 500);      // de eerste halve seconde telt een tik niet (dubbel tikken)
        await this.tik(id);
        return this.totAnders(voor, 15000, 'een dier kiezen');
      }
      case 'hoe': await wacht(500); await this.tik('hoe_' + this.manier); return this.totAnders(voor, 15000, 'kiezen hoe je speelt');
      case 'luister': {                                               // mag het niet, dan is dit het wachtblad (mag er getikt worden: dan staat er `verder`)
        if (s.mic === 'nee' && !s.knoppen.verder) return this.wachtblad(s);
        const id = s.knoppen.verder ? 'verder' : 'luister';
        await this.noteer('luister', `${s.tekst} -> ${id}`, s, 'luister-' + id); await wacht(this.spel.droog ? 0 : 500);
        await this.tik(id);
        return this.totAnders(voor, 15000, 'mag ik luisteren');
      }
      case 'intro': {
        await this.noteer('film', `${s.fase} ${s.beeld || ''}: ${s.tekst || ''}`, s, `film-${s.fase}-${s.beeld}`);
        if (s.fase === 'plekje' && s.knoppen.begin) await this.tik('begin');
        else if ((!this.run.film || this.spel.droog) && s.knoppen.overslaan) {      // met ?rust=1 kan de film al uit zijn voor de vinger er is
          if ((await this.spel.stand())?.knoppen?.overslaan) await this.tik('overslaan').catch(async (e) => { if ((await this.spel.stand())?.fase === 'film') throw e; });
        }
        else if (this.run.film && this.dobbel() < 0.5) { const k = Object.keys(s.knoppen).filter((n) => n !== 'overslaan'), id = k[Math.floor(this.dobbel() * k.length)]; if (id) await this.spel.tik(id).catch(() => {}); await wacht(400); return; }
        return this.totAnders(voor, 40000, 'de film');
      }
      case 'blad': await this.noteer('blad', s.blad, s, 'blad-' + s.blad); await this.tik('dicht'); return this.totAnders(voor, 8000, s.blad + ' sluiten');
      case 'verder':
        await this.noteer('zegt', `${s.wie}: ${s.tekst}`, s, `zegt-${s.wie}-${s.tekst}`);
        if (this.run.grondig && !this.spel.droog && !this.speldeBallon && s.knoppen.woord0_1 && this.lezen.zinnen > 1) { this.speldeBallon = true; await this.spelWoord('woord0_1', s); }
        { // hoort deze zin bij een begroeting (`eens`)? De regie noemt dan vaak al de knoop erna
          const G = this.afl.gesprekken[(s.verhaal?.gesprek || '').split('.')[0]], e = G?.start.find((x) => x.eens && this.tekst(JSON.stringify(G.knopen[x.naar].zeg || []), s).includes(JSON.stringify(s.tekst)));
          if (this.vorige && e) this.vorige.groet = `${s.verhaal.gesprek.split('.')[0]}.${e.naar}`;
        }
        this.lezen.dier++; this.lezen.dierwoorden += String(s.tekst).split(' ').length;
        if (vlag('echt')) await wacht(300);                          // een dubbele tik slaat geen zin over: te snel tikken telt niet
        await this.tik('verder');
        return this.totAnders(voor, 8000, 'Verder');
      case 'lezen': {
        if (this.run.geenmic && !this.micWeg && this.lezen.zinnen >= 4) { this.micWeg = true; await this.spel.mic('nee'); }      // midden in het verhaal houdt de microfoon ermee op, vanaf de volgende beurt
        if (this.manier === 'tik' ? s.fase !== 'tikken' : s.fase === 'tikken' && !s.pogingen) await this.meld('fout', `dit gaat met ${this.manier === 'tik' ? 'tikken' : 'voorlezen'}, en toch is de ronde ${s.fase}`, s);
        if (this.manier === 'lees' && this.run.grondig && !this.spel.droog && !this.speldeKaart && s.fase === 'luistert' && s.knoppen.woord1_1) { this.speldeKaart = true; await this.spelWoord('woord1_1', s); }
        // een nieuwe poging in dezelfde ronde: gewoon dezelfde zin nog eens
        const n = s.blad === 'leesding' || (s.zinnen.length === 1 && !s.verhaal?.gesprek) ? 1 : s.pogingen && this.keus?.zinnen === String(s.zinnen) ? this.keus.n : await this.kies(s);
        this.keus = { n, zinnen: String(s.zinnen) };
        if (n === 'meer') { this.keus = null; await this.noteer('meer', 'andere kaartjes', s); await this.tik('meer'); return this.totAnders(voor, 8000, 'meer kaartjes'); }
        if (n) return this.leesVoor(n, s);
        await this.noteer('weg', 'weggaan', s); await this.tik('weg');
        return this.totAnders(voor, 8000, 'weggaan');
      }
      case 'wereld': {
        const dieren = Object.keys(s.knoppen).filter((k) => k.startsWith('dier:')), ligt = (s.ligt || []).filter((x) => !x.startsWith('lint_'));
        if (this.vorigePlek !== s.plek) {
          this.vorigePlek = s.plek;
          await this.noteer('plek', `${s.plek}: ${dieren.join(' ')} ${ligt.length ? 'ligt: ' + ligt : ''}`, s, `plek-${s.plek}-${dieren.sort()}-${ligt}-${s.avond ? 'avond' : ''}`);
          // hoogstens twee dieren naast de speler en het maatje; alleen het feest mag vol zijn
          const gasten = dieren.filter((d) => !/:(speler|maatje|komma)$/.test(d));
          if (gasten.length > 2 && !s.verhaal.vlaggen.includes('wind_terug') && !(this.afl.wereld.vol && this.klopt(this.afl.wereld.vol, s))) await this.meld('let op', `${gasten.length} dieren tegelijk op ${s.plek}: ${gasten}`, s);
        }
        const pad = this.weg(s); await this.nagaan(s, pad);
        if (!pad.length) throw new Vast('het script zegt dat het verhaal uit is, maar het slotscherm komt niet');
        const e = this.extra(s, pad);
        if (e) { await this.noteer('extra', e[0], s); return e[1](); }
        this.omweg = false;
        const klaar = await this.zet(pad[0], s) && !this.omweg;
        this.vorige = klaar ? { zet: pad[0], lengte: pad.length, stap: pad.stap, pad } : null;
        return;
      }
    }
  }

  /** Een stap in een speelvorm. De vorm rekent zelf uit wat de volgende stap is; de speler kent geen enkele vorm. */
  async speelStap(s, voor) {
    const sp = s.spel, praat = sp.zet.tik === 'verder';
    let z = sp.zet;
    if (!praat && (this.run.omweg || 0) > (this.omwegen?.[sp.id] || 0) && sp.omweg && Object.keys(sp.omweg).length) { z = sp.omweg; (this.omwegen ||= {})[sp.id] = (this.omwegen[sp.id] || 0) + 1; }
    const nu = JSON.stringify([sp, s.tekst, s.zinnen, s.raak, s.pogingen, (z.sleep || []).map((n) => s.knoppen[n])]);      // waar de pen heen moet hoort erbij: een heel woord schrijven is meer dan twaalf halen
    this.zelfdeSpel = nu === this.vorigSpel ? (this.zelfdeSpel || 0) + 1 : 0; this.vorigSpel = nu;
    if (this.zelfdeSpel >= 12) throw new Vast(`de speelvorm ${sp.vorm} (${sp.id}) blijft hangen op ${JSON.stringify(z)} in "${sp.deel}"`);
    await this.noteer('speelt', `${sp.vorm} ${sp.deel}: ${JSON.stringify(z)}${s.tekst ? '  ' + kort(s.tekst, 50) : ''}`, s, `spel-${sp.id}-${sp.deel}-${praat ? kort(s.tekst, 20) : JSON.stringify(z)}`);
    if (z.lees) return this.leesVoor(z.lees, s);
    if (z.sleep) {
      const [a, b] = z.sleep.map((n) => s.knoppen[n]), mid = ([x, y, br, ho]) => [x + br / 2, y + ho / 2];
      if (!a || !b) throw new Vast(`${sp.vorm} wil van ${z.sleep[0]} naar ${z.sleep[1]} slepen, maar die zijn er niet`);
      this.lezen.tikken++; await this.spel.veeg(mid(a), mid(b));
    } else {
      if (praat) { this.lezen.dier++; this.lezen.dierwoorden += String(s.tekst || '').split(' ').length; if (vlag('echt')) await wacht(300); }
      await this.tik(z.tik);
    }
    return this.totAnders(voor, 6000);
  }

  async speel() {
    this.t0 = Date.now();
    let uitkomst = 'goed', reden = '';
    try {
      const grens = Date.now() + (this.run.minuten || 25) * 60000;
      let begonnen = false;
      for (;;) {
        const s = await this.wachtBeurt(vlag('echt') ? 60000 : 30000);          // op gewone snelheid duurt een groot moment met een klikzin erin wel eens een halve minuut
        const b = this.beurt(s);
        if (b === 'einde' && this.run.opnieuw && !this.tweede) {        // het hele verhaal nog een keer, met andere keuzes
          this.tweede = true; begonnen = this.begonnen = false; this.eersteDal = s.verhaal?.dal;
          this.opgeraapt.clear(); this.geweest.clear(); this.gedaan.clear(); this.vorige = null; this.wegen.clear(); this.keer = {}; this.run.keus = '1';
          await this.noteer('EINDE', 'en nu nog een keer', s, 'einde-een'); await this.tik('titel'); continue;
        }
        if (b === 'einde') { await this.keurBladzij(s); await this.noteer('EINDE', Object.keys(s.knoppen).join(' '), s, `einde-${this.lot.dader || ''}`); await this.naHetEinde(s); for (const x of this.storingen) if (x.bij !== 'einde') await this.meld('let op', `kwam niet aan storen toe: ${x.wat}@${x.bij} ${x.waar || x.n}`, s); if (this.run.geenmic && (this.wachtte || 0) < 2) await this.meld('fout', `het wachtblad kwam ${this.wachtte || 0} keer, en het hoort twee keer`, s); break; }
        if (begonnen && b === 'titel') await this.noteer('titel', 'onderweg terug op de titel', s);
        if (!['titel', 'hoe', 'luister', 'dier', 'kies', 'vorige'].includes(b) && !begonnen && (!this.nieuw || s.scherm === 'wereld')) { begonnen = this.begonnen = true; await this.keurLoting(s); }
        if (this.run.hoever && this.lezen.zinnen >= this.run.hoever) { await this.noteer('GENOEG', `${this.lezen.zinnen} zinnen gelezen`, s); break; }
        if (Date.now() > grens) throw new Vast('de tijd is om');
        await this.doeBeurt(s);
      }
    } catch (e) {
      uitkomst = 'fout';
      const s = await this.spel.stand();
      reden = e instanceof Vast ? e.message : e.stack;
      this.vast = { reden: e.message, spoor: [...this.spoor], stand: s && { ...s, knoppen: Object.keys(s.knoppen || {}) } };
      await this.noteer('VAST', e.message, s, `vast-${this.run.naam}`).catch(() => {});
    }
    // Godot meldt een fout in een paar regels; de regels met spaties ervoor zeggen waar. Een WARNING is geen fout: vaak een plaat die nog komt
    const console_ = [];
    for (const f of this.spel.fouten || []) if (/^\s/.test(f) && console_.length) { if (console_.at(-1).length < 400) console_[console_.length - 1] += f.replace(/^\s+(GDScript backtrace.*)?/, ' ').replace(/^ $/, ''); } else console_.push(f);
    for (const f of new Map(console_.map((x) => [x.split(' at: ')[0], x])).values()) this.meldingen.push({ ernst: /^(USER )?(SCRIPT )?WARNING/.test(f) ? 'let op' : 'fout', tekst: 'console: ' + kort(f, 400) });
    if (uitkomst === 'goed' && this.meldingen.some((m) => m.ernst === 'fout')) { uitkomst = 'fout'; reden = this.meldingen.find((m) => m.ernst === 'fout').tekst; }
    const l = this.lezen;
    // een kind eind groep 4: 55 woorden per minuut voorlezen, 4 s om te kiezen; wat een dier zegt leest het zelf, een woord per tel; 3 s per tik in de wereld, 5 s per reis
    const minuten = Math.round(l.woorden / 55 + l.zinnen * 4 / 60 + l.dierwoorden / 60 + (l.tikken - l.dier) * 3 / 60 + l.reizen * 5 / 60);
    return { naam: this.run.naam, uitkomst, reden, lot: this.lot, run: this.run, seconden: Math.round((Date.now() - this.t0) / 1000), geteld: { ...l, plekken: this.geweest.size, 'minuten voor een kind': minuten },
      ...(this.echt && { echt: { ...this.echt, 's na het laatste woord (midden)': this.echteTijd?.sort((a, b) => a - b)[this.echteTijd.length >> 1] } }), meldingen: this.meldingen, vast: this.vast, verslag: this.verslag };
  }
  /** Het slotscherm: verder rondlopen (grondig), of de pagina herladen en het feest terugvinden op de titel. */
  async naHetEinde(s) {
    if (this.storingen.some((x) => x.bij === 'einde')) {
      await wacht(this.spel.droog ? 0 : 1200); await this.spel.herlaad();
      const t = await this.wachtBeurt(60000, 'de titel na het einde');
      await this.noteer('titel', `na het einde: ${['verder', 'speel', 'nogeens', 'kies'].filter((k) => t.knoppen[k])}, ${t.gekozen}`, t, 'titel-na-einde');
      if (this.beurt(t) !== 'titel' || !['speel', 'nogeens', 'kies'].some((n) => t.knoppen[n])) await this.meld('fout', 'na het einde en herladen is er geen nieuw verhaal te beginnen', t);
    } else if (this.run.grondig && s.knoppen.rond) {
      await wacht(this.spel.droog ? 0 : 800); await this.tik('rond');      // een vakje dat net openging neemt nog geen tik aan
      const t = await this.spel.tot((q) => q.scherm === 'wereld' && !q.wisselt, 15000, 'verder rondlopen na het einde').catch((e) => { throw new Vast(e.message); });
      await this.noteer('rond', t.plek, t, 'rond-na-einde');
      const u = this.uitgangen(t.plek).find((x) => !this.nieuw || this.route(t.plek, x.naar, t));
      await this.stapNaar(u.naar, t);
      await this.noteer('rond', u.naar, await this.spel.stand(), 'rond-na-einde-2');
    }
  }
  /** De bladzij aan het eind noemt wat het kind koos. */
  async keurBladzij(s) {
    if (!s.bladzij?.zinnen || !this.I) return;
    const blad = (this.dal.bladen || []).find((x) => x.afl === this.afl.id), hoort = [];
    const loop = (l) => { for (const z of l) if (Array.isArray(z)) hoort.push(this.I.vul(z[1], this.dal, s.verhaal?.dal || {})); else { const [naam, deel] = z.per.replace('dal.', '').split('.'), w = s.verhaal?.dal?.[naam]; loop(z[deel ? w?.split('_')[deel - 1] : w] || z.anders || []); } };
    loop(blad?.zinnen || []);
    if (JSON.stringify(hoort) !== JSON.stringify(s.bladzij.zinnen)) await this.meld('fout', `op de bladzij staat ${JSON.stringify(s.bladzij.zinnen)}, en het dal zegt ${JSON.stringify(hoort)}`, s);
    if (JSON.stringify(this.afl).includes('["foto",') && !s.bladzij.foto && !this.spel.droog) await this.meld('let op', 'er is een foto gemaakt, maar op de bladzij staat hij niet', s);
  }
  async keurLoting(s) {
    if (!s.verhaal) throw new Vast('stand().verhaal ontbreekt: ?proef=1 werkt hier niet');
    const is = (k) => (k.startsWith('dal.') ? s.verhaal.dal?.[k.slice(4)] : s.verhaal.lot[k]);
    const over = Object.entries(this.lot).filter(([k, w]) => w && is(k) !== w);
    if (over.length) throw new Vast(`het spel lootte iets anders dan gevraagd: ${over.map(([k]) => `${k}=${is(k)}`)}`);
  }
}

const metStap = (pad, staten) => Object.assign(pad, { staten, stap: { vlaggen: [...staten[0].v], tas: [...staten[0].t], gesprek: staten[0].c ? staten[0].c.join('.') : '' } });
/** De kortste weg met de regels van toets_puzzels.mjs, zonder afbreken en zonder de rest door te rekenen: lijst van zetten, met `stap` = hoe
    het er na de eerste zet bij staat. null = er is geen weg. Zolang er een kaartje ligt dat verder helpt loopt hij niet weg uit een gesprek (zo ziet hij het hele slot, en niet
    de kortste weg eromheen); alleen als dat nergens heen gaat mag het wel. */
function kortsteWeg(P, afl, lot, blijf = true) {
  const spel = P.maakSpel(afl, lot), s0 = [spel.start()].flat()[0], k0 = spel.sleutel(s0), van = new Map([[k0, null]]), toestand = new Map([[k0, s0]]);
  for (let rij = [k0]; rij.length;) {
    const volgende = [];
    for (const k of rij) {
      const s = toestand.get(k);
      if (spel.klaar(s)) {
        const pad = [], staten = [];
        for (let q = k; van.get(q); q = van.get(q)[0]) { pad.unshift(van.get(q)[1]); staten.unshift(toestand.get(q)); }
        return pad.length ? metStap(pad, staten) : pad;
      }
      const zetten = spel.zetten(s), kan = blijf && zetten.some(([naam]) => naam.startsWith('kies ') && !naam.endsWith('[afgebroken]'));
      for (const [naam, n] of zetten) {
        const kn = spel.sleutel(n);
        if (naam.endsWith('[afgebroken]') || van.has(kn) || (kan && naam.startsWith('weg '))) continue;
        van.set(kn, [k, naam]); toestand.set(kn, n); volgende.push(kn);
      }
    }
    rij = volgende;
  }
  return blijf ? kortsteWeg(P, afl, lot, false) : null;
}
/** toets_puzzels.mjs met zijn spelregels erbij; die geeft hij zelf niet naar buiten. */
async function puzzels() {
  // het echte script is het grootste van de twee: het andere verwijst alleen door
  const f = ['toets_puzzels.mjs', 'toets_puzzels.js'].map((n) => path.join(__dirname, n)).filter((n) => fs.existsSync(n)).sort((a, b) => fs.statSync(b).size - fs.statSync(a).size)[0], P = await import(f);
  if (P.maakSpel) return P;
  return import('data:text/javascript;base64,' + Buffer.from(fs.readFileSync(f, 'utf8').replace(/from '\.\//g, "from '" + require('url').pathToFileURL(path.dirname(f)).href + '/') + '\nexport { maakSpel };').toString('base64'));
}

// -------------------------------------------------------------------- welke runs

/** Zes lotingen die samen elke waarde van elke loting raken, en zo veel mogelijk paren van wat het verhaal echt anders maakt. */
function kiesLotingen(alle, n) {
  const gehad = new Map(), uit = [], altijd = Object.keys(alle[0]).filter((k) => alle.every((l) => l[k]));
  const delen = (l) => { const w = Object.entries(l).filter(([, v]) => v), hoofd = w.filter(([k]) => altijd.includes(k)).map(([k, v]) => k + v);
    return [...hoofd.map((x) => [x, 20]), ...hoofd.flatMap((x, i) => hoofd.slice(i + 1).map((y) => [x + y, 9])), ...w.filter(([k]) => !altijd.includes(k)).map(([k, v]) => [k + v, 3])]; };
  while (uit.length < n && uit.length < alle.length) {
    const punten = (l) => delen(l).reduce((t, [d, w]) => t + w / (1 + 4 * (gehad.get(d) || 0)), 0);
    const beste = alle.filter((l) => !uit.includes(l)).reduce((a, b) => (punten(b) > punten(a) + 1e-9 ? b : a));
    for (const [d] of delen(beste)) gehad.set(d, (gehad.get(d) || 0) + 1);
    uit.push(beste);
  }
  return uit;
}
function maakRuns(lotingen, afl = {}) {
  const zes = kiesLotingen(lotingen, 6), r = zes.map((lot, i) => ({ naam: 'loting' + (i + 1), lot }));
  r[0].grondig = true; r[0].film = true; r[1 % r.length].mee = true;            // een kijkt de film uit, een leest alles mee wat de dieren zeggen
  if (afl.formaat > 1) for (const [i, x] of r.entries()) x.keus = i < 3 ? String(i + 1) : 'dobbel';
  const breek = afl.formaat > 1 ? 'terug@lezen:4,stop@verder:9,herlaad@verder:14,stop@lezen:9,herlaad@verder:22,stop@verder:30,herlaad@einde'
    : 'terug@lezen=bol.koek,stop@verder=roest.hub,herlaad@verder=Echt meel,stop@lezen=wekken.a,herlaad@verder=wekken.b,stop@verder=Daar is de wind weer,herlaad@einde';
  const alleen2 = afl.formaat > 1 ? [{ naam: 'omweg', lot: zes[0], omweg: 2, keus: '2' }, { naam: 'speelweg', lot: zes[1 % zes.length], storen: 'stop@speel:2,terug@speel:4,herlaad@speel:6' + (JSON.stringify(afl).includes('["rust"]') ? ',stop@rust:1' : '') },
    { naam: 'leeg', lot: zes[2 % zes.length], leeg: true }, { naam: 'vol', lot: zes[3 % zes.length], vol: true, keus: '3' }, { naam: 'opnieuw', lot: zes[0], opnieuw: true, keus: '2' }] : [];
  if (Object.values(afl.spelen || {}).some((s) => LOS.includes(s.vorm))) alleen2.push({ naam: 'spelletjes', lot: zes[3 % zes.length], spelletjes: true });
  while (zes.length < 6) zes.push(zes[zes.length % r.length]);
  return [...r, ...alleen2, { naam: 'tikken', lot: zes[1], tikken: true }, { naam: 'geenmic', lot: zes[4], geenmic: true }, { naam: 'doof', lot: zes[2], doof: true },
    { naam: 'storen', lot: zes[3], storen: 'herlaad@verder:2,herlaad@wereld:4,weg@lezen:3,terug@lezen:5,herlaad@lezen:8,weg@wereld:9,terug@verder:20' },
    { naam: 'breek', lot: zes[1], storen: breek },
    { naam: 'draaien', lot: zes[3], storen: 'draai@wereld:3,draai@verder:6,draai@lezen:6,draai@speel:3', toestel: 'ipadliggend' }, { naam: 'liggend', lot: zes[0], toestel: 'ipadliggend' }, { naam: 'laptop', lot: zes[5], toestel: 'laptop' },
    { naam: 'smal', lot: zes[4], toestel: 'smal' }, { naam: 'tablet', lot: zes[5], toestel: 'tablet' }, { naam: 'ipad', lot: zes[2], toestel: '768x1024' }, { naam: 'zwerf', lot: zes[2], zwerf: 60, zaad: 7 }];
}

/** De aflevering en de plekken: uit de export die we spelen, of (droog, of met --aflevering) uit de werkmap. */
function gegevens(map, droog, verhaal = opt('verhaal', 'aflevering1')) {
  const pck = droog ? null : uitPakket(map, 'p-'), id = verhaal, plekken = {}, map_ = path.join(WORTEL, 'spel/plekken');
  if (pck) for (const [n, f] of pck) { const m = n.match(/^plekken\/(\w+)\/plek\.json$/); if (m) plekken[m[1]] = JSON.parse(f()); }
  else for (const p of fs.readdirSync(map_)) if (fs.existsSync(path.join(map_, p, 'plek.json'))) plekken[p] = JSON.parse(fs.readFileSync(path.join(map_, p, 'plek.json')));
  const los = opt('aflevering') || path.join(WORTEL, 'spel/verhaal', id, 'aflevering.json');
  const afl = JSON.parse(pck && !opt('aflevering') ? pck.get(`verhaal/${id}/aflevering.json`)() : fs.readFileSync(los)), dalpad = path.join(WORTEL, 'spel/verhaal/dal.json');
  const dal = pck?.has('verhaal/dal.json') ? JSON.parse(pck.get('verhaal/dal.json')()) : fs.existsSync(dalpad) ? JSON.parse(fs.readFileSync(dalpad)) : { waarden: {} };
  // wat er later bij een plek kwam (Platen.leg_erbij): hier tellen alleen de uitgangen
  if (afl.formaat > 1) for (const bron of [dal.erbij || {}, afl.wereld.erbij || {}]) for (const [p, stuk] of Object.entries(bron)) if (plekken[p] && stuk.uitgangen) plekken[p] = { ...plekken[p], uitgangen: [...plekken[p].uitgangen, ...stuk.uitgangen] };
  return { plekken, afl, dal };
}

const net = (t) => String(t).replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
function bladzijde(uitslagen) {
  return `<!doctype html><meta charset="utf-8"><title>De automatische speler</title><style>body{font:15px/1.4 sans-serif;margin:16px;background:#f6efe2;color:#40324a}
.r{display:flex;flex-wrap:wrap;gap:10px}figure{margin:0;width:200px;font-size:12px}img{width:200px;display:block;border:1px solid #8b7a94}.f{color:#a01c1c}pre{white-space:pre-wrap}</style>
<h1>De automatische speler</h1>` + uitslagen.map((u) => `<h2 class="${u.uitkomst === 'goed' ? '' : 'f'}">${net(u.naam)}: ${u.uitkomst} ${net(u.reden)}</h2>
<p>${net(JSON.stringify(u.lot))}<br>${net(JSON.stringify(u.geteld))}, gespeeld in ${u.seconden} s</p><ul>${u.meldingen.map((m) => `<li class="${m.ernst === 'fout' ? 'f' : ''}">${m.ernst}: ${net(m.tekst)}</li>`).join('')}</ul>
${u.vast ? `<pre class="f">${net(u.vast.spoor.join('\n'))}\n${net(JSON.stringify(u.vast.stand))}</pre>` : ''}
<div class="r">${u.verslag.filter((v) => v.foto).map((v) => `<figure><a href="${v.foto}"><img loading="lazy" src="${v.foto}"></a>${v.nr}. ${net(v.soort)}: ${net(v.tekst)}</figure>`).join('')}</div>`).join('');
}

/** De rest van het seizoen in dezelfde browser: na elk slot het blad met de verhalen, en dan de volgende. Wat het kind koos moet blijven staan. */
async function hetSeizoen({ u, sp, seizoen, spel, P, I, run, uit, gezien, map, maat, uitslagen }) {
  let koos = {};
  for (const id of seizoen.slice(1)) {
    if (u.uitkomst !== 'goed') return u;
    uitslagen.push(u);
    console.log(`== ${sp.afl.id}: ${u.uitkomst.toUpperCase()} ${JSON.stringify(u.geteld)}`);
    let s = await spel.stand();
    if (s.knoppen.titel) await spel.tik('titel');
    s = await spel.tot((q) => q.scherm === 'titel' && !q.wisselt, 20000, 'terug op de titel');
    const g = gegevens(map, false, id), lot = kiesLotingen(P.lotingen(g.afl, g.dal), 1)[0];
    sp = new Speler({ spel, ...g, P, lot: {}, run: { ...run, naam: id, lot: {} }, uit, gezien, I });
    sp.maat = maat; sp.keurLoting = async (q) => {                       // het spel loot zelf; de speler neemt dat over
      sp.lot = { ...Object.fromEntries(Object.keys(lot).map((k) => [k, k.startsWith('dal.') ? q.verhaal.dal[k.slice(4)] || '' : q.verhaal.lot[k] || ''])) };
      const nu = q.verhaal.dal;
      for (const [n, w] of Object.entries(koos)) if (nu[n] !== w) await sp.meld('fout', `in ${id} is dal.${n} "${nu[n]}", en het kind koos "${w}"`, q);
    };
    u = await sp.speel();
    s = await spel.stand();
    koos = { ...koos, ...Object.fromEntries(Object.entries(s?.verhaal?.dal || {}).filter(([n]) => (s.verhaal.weet?.gekozen || []).includes(n))) };
  }
  return u;
}

async function hoofd() {
  if (vlag('mac')) return opMac('speler.js', argv);
  const keuslijst = opt('runs') === 'lijst', P = await puzzels();
  const seizoen = opt('seizoen')?.split(',');
  const map = opt('url') && !opt('map') ? await haalMap(opt('url')) : path.resolve(opt('map', path.join(WORTEL, 'tmp/spel/debug'))), droog = vlag('droog'), { afl, plekken, dal } = gegevens(map, droog || keuslijst, seizoen ? seizoen[0] : undefined), I = await import('./invul.mjs');
  const alle = P.lotingen(afl, dal), vast = maakRuns(alle, afl), keus = opt('runs', '');
  let runs;
  if (keus === 'lijst') { for (const r of vast) console.log(r.naam.padEnd(9), JSON.stringify({ ...r, naam: undefined })); return 0; }
  if (keus) runs = keus.split(',').flatMap((n) => (n === 'alles' ? vast.filter((r) => !r.tikken) : n === 'zes' ? vast.slice(0, 6) : vast.find((r) => r.naam === n) || (() => { throw new Error('onbekende run: ' + n); })()));
  else {
    const wil = Object.fromEntries((opt('lot', '')).split(',').filter(Boolean).map((p) => p.split(/[:=]/)));
    const lot = alle.find((l) => Object.entries(wil).every(([k, w]) => l[k] === w));
    if (!lot) throw new Error('zo een loting bestaat niet');
    runs = [{ naam: opt('naam', 'run'), lot }];
  }
  const eigen = { ...(vlag('grondig') && { grondig: true }), ...(vlag('doof') && { doof: true }), ...(opt('storen') && { storen: opt('storen') }), ...(opt('zwerf') && { zwerf: +opt('zwerf') }),
    ...(opt('zaad') && { zaad: +opt('zaad') }), ...(opt('oor') && { oor: opt('oor') }), ...(opt('stemmen') && { stemmen: path.resolve(opt('stemmen')) }), ...(opt('ballonnen') && { ballonnen: path.resolve(opt('ballonnen')) }), adem: +opt('adem', 0.6), ...(vlag('mee') && { mee: true }), ...(vlag('film') && { film: true }), ...(opt('tegen') && { tegen: path.resolve(opt('tegen')) }), ...(opt('hoever') && { hoever: +opt('hoever') }), ...(opt('toestel') && { toestel: opt('toestel') }), ...(opt('keus') && { keus: opt('keus') }), ...(vlag('omweg') && { omweg: 2 }), ...(seizoen && { seizoen: true, keus: opt('keus', 'dobbel') }) };
  const uit = droog || vlag('geenfoto') ? null : path.resolve(opt('uit', path.join(WORTEL, 'tmp/spel/speler/laatste')));
  if (uit) { fs.rmSync(uit, { recursive: true, force: true }); fs.mkdirSync(uit, { recursive: true }); }
  const uitslagen = [], gezien = new Set();
  for (const [nr, r] of runs.entries()) {
    const run = { oor: 'nep', toestel: 'telefoon', nr, ...r, ...eigen, traag: +opt('traag', 1) };
    const lot = Object.entries(run.lot).filter(([, w]) => w).map(([k, w]) => `${k}:${w}`).join(',');
    console.log(`\n== ${run.naam}  ${lot}  ${run.toestel} oor=${run.oor}${run.grondig ? ' grondig' : ''}${run.doof ? ' doof' : ''}${run.storen ? ' storen=' + run.storen : ''}${run.zwerf ? ' zwerf=' + run.zwerf : ''}`);
    let spel;
    if (droog) spel = require('./droogspel.js').maak({ afl, P, lot: run.lot, plekken, oor: run.oor, tikken: run.tikken, geenmic: run.geenmic, dal, I, klaar: ['aflevering1'] });
    else {
      // het dal van tevoren: wat de loting ervan vraagt, wat --dal zegt, en bij `vol` alles anders dan gewoon
      const d = { ...(run.vol && Object.fromEntries(Object.entries(dal.waarden).filter(([, x]) => x.van < afl.nummer).map(([n, x]) => [n, (I.waarden(dal, n) || []).find((w) => w && w !== x.gewoon) || x.gewoon]))),
        ...Object.fromEntries((opt('dal', '')).split(',').filter(Boolean).map((p) => p.split(':'))), ...Object.fromEntries(Object.entries(run.lot).filter(([k, w]) => k.startsWith('dal.') && w).map(([k, w]) => [k.slice(4), w])) };
      const eerder = [...Array(Math.max(0, Math.min(afl.nummer, 7) - 1))].map((_, i) => 'aflevering' + (i + 1)).filter((n) => run.pakket?.includes(n) ?? true);
      const klaar = opt('klaar') ? opt('klaar').replace('niets', '') : afl.formaat > 1 && !run.leeg && !seizoen ? eerder.join(',') : '';
      const extra = afl.formaat > 1 || seizoen ? { ...(seizoen ? { verhaal: seizoen.join(',') } : { verhaal: afl.id }), ...(Object.keys(d).length && { dal: Object.entries(d).filter(([, w]) => w).map((x) => x.join(':')).join(',') }), ...(klaar && { klaar }) } : {};
      spel = await start({ map, url: opt('url'), browser: opt('browser'), oor: run.oor, toestel: run.toestel, tikken: run.tikken, gl: opt('gl'), mond: run.oor === 'echt', vraag: { lot: lot.split(',').filter((x) => !x.startsWith('dal.')).join(','), ...extra, ...(run.geenmic && { mic: 'nee' }), stil: 1, proef: 1, ...(vlag('echt') ? {} : { rust: 1 }) } });
      await spel.open(); await spel.begonnen();
      if (run.oor === 'echt') await spel.tot((s) => s.oor.nu === 'klaar', 180000, 'het echte oor is geladen');
      if (run.oor === 'nep') await spel.tot((s) => s.oor.nu === 'klaar', 15000, 'het nep-oor is klaar');
    }
    if (run.toestel !== 'telefoon') gezien.clear();                   // op een andere maat wil je alles opnieuw zien
    let sp = new Speler({ spel, afl, P, lot: run.lot, plekken, run, uit, gezien, dal, I });
    sp.maat = droog ? [360, 780] : [spel.page.viewportSize().width, spel.page.viewportSize().height];
    let u = await sp.speel();
    if (seizoen) u = await hetSeizoen({ u, sp, seizoen, spel, P, I, run, uit, gezien, map, maat: sp.maat, uitslagen });
    if (!droog) await Promise.race([spel.sluit(), wacht(4000)]);
    uitslagen.push(u);
    console.log(`== ${u.naam}: ${u.uitkomst.toUpperCase()} ${u.reden}  (${u.seconden} s) ${JSON.stringify(u.geteld)}`);
    if (u.echt) console.log('   echt oor:', JSON.stringify(u.echt));
    for (const m of u.meldingen) console.log(`   ${m.ernst}: ${m.tekst}`);
    if (u.vast) console.log('   laatste stappen:\n     ' + u.vast.spoor.join('\n     ') + '\n   stand: ' + JSON.stringify(u.vast.stand));
    if (uit) { fs.writeFileSync(path.join(uit, 'verslag.json'), JSON.stringify(uitslagen, null, 1)); fs.writeFileSync(path.join(uit, 'index.html'), bladzijde(uitslagen)); }
  }
  const mis = uitslagen.filter((u) => u.uitkomst !== 'goed');
  if (uit) console.log(`\nfoto's en verslag: ${path.relative(process.cwd(), uit)}/index.html`);
  console.log(mis.length ? `SPELER FOUT: ${mis.map((u) => `${u.naam} (${kort(u.reden, 160)})`).join('; ')}` : `SPELER GOED: ${uitslagen.length} keer uitgespeeld`);
  return mis.length ? 1 : 0;
}
module.exports = { Speler, kiesLotingen, maakRuns, gegevens, puzzels };
if (require.main === module) hoofd().then((c) => process.exit(c), (e) => { console.error(e); process.exit(2); });
