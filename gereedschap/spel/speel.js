#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// SPEEL het echte spel in een browser zonder scherm, stap voor stap, met na elke stap een foto en de stand van het spel.
//   gereedschap/spel/export.sh debug && node gereedschap/spel/speel.js --doe "speel; verder; ding:eend; lees; lees 1; lees 3; verder"
//
// Stappen, gescheiden door ;
//   <naam>  of  tik <naam>   tik op een knop of ding (de namen staan achter "knoppen" in de uitvoer). Wacht tot 5 s tot hij er is
//   lees 2 0.3               het kind leest zin 2 voor en het oor verstaat 30 % (standaard: zin 1, alles). Tikt zelf eerst op "Ik lees voor"
//   mee 0.6                  het kind leest de ballon van het dier hardop mee; het oor verstaat 60 %
//   stil                     het kind zegt niets (tikt ook zelf eerst op "Ik lees voor")
//   woord1_2                 een tik op het tweede woord van kaartje 1: het wordt gespeld (woord0_<nr> = in de ballon)
//   houd <naam>              een vinger die blijft liggen
//   beurt                    tikt op Verder tot het kind aan de beurt is
//   begin hond               van de titel tot de eerste zin op de markt: dat dier, film overslaan, de naam lezen
//   tot blad=lezen           wacht tot de stand dit zegt, ook met een punt: tot oor.nu=klaar      tot blad=  (geen blad)
//   ga wereld {"plek":"x"}   spring naar een scherm         open lezen {"zinnen":["Ik zie een vis."]}   leg een blad op (alleen debug)
//   doe [["ga","markt"],["speel","kring_flap_bank"]]     laat het verhaal dat loopt deze gevolgen doen: zo begin je midden in een aflevering (alleen debug)
//   aflevering aflevering4 hond@markt ["st_a"]     sta in die aflevering met dit dier op die plek, met deze vlaggen (alleen debug)
//   vorm 2 foto              speel de speelvorm die er ligt uit, met zijn eigen zet(); eerst 2 omwegen; `foto` = bij elke zet een plaatje; `tot deel=lelies` stopt daar
//   veeg 300 200 60 200      een vinger schuift van x y naar x y (css-pixels)
//   wacht 500 | terug (terugknop van de telefoon) | appweg (de app even weg en terug; `weg` ook, als er geen knop `weg` staat) | herlaad | netweg (geen internet meer) | foto naam
//   draai                    het toestel een kwartslag draaien (nog een keer: terug), of `draai 1366 768`: naar die maat
//   vrij                     praat en leest alles uit wat er bij het binnenkomen gebeurt, tot je in de wereld kunt lopen
//   js <code>                voer JavaScript uit in de pagina
// Opties:  --toestel telefoon|tabblad|smal|pixel7|tablet|ipad|ipadliggend|ipadair|androidliggend|chromebook|laptop|pc (met een muis)|liggend (een telefoon) of 1024x768@1.5    --gl auto|soft|gpu (wie tekent)    --oor nep|echt|geen (geen: alles met tikken, alleen in een debug-export)    --wav BESTAND (bij --oor echt)
//          --map EXPORTMAP   --url URL   --uit FOTOMAP   --vraag "rust=1&stil=1"   --opslag BESTAND.json (begin midden in het verhaal)
//          --browser firefox|webkit (nodig: Playwright met die browser)
//          --cpu 4 (trager)  --rem 1100000 (een lijn van 9 Mbit/s)  --geenmic (de browser weigert de microfoon)   --alleen-eind (een foto)   --praat (alle consoleregels)
// Laatste regel: SPEEL GOED of SPEEL FOUT: <reden>. Ook een fout in de console is fout.
'use strict';
const fs = require('fs'), path = require('path');
const { start, wacht } = require('./besturing.js');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; }, vlag = (n) => argv.includes('--' + n);
const pak = (s, pad) => pad.split('.').reduce((o, k) => o?.[k], s);

(async () => {
  const toestel = opt('toestel', 'telefoon'), uit = path.resolve(opt('uit', path.join(__dirname, '../../tmp/spel/fotos')));
  fs.mkdirSync(uit, { recursive: true });
  const vraag = Object.fromEntries(new URLSearchParams(opt('vraag', '')));
  if (opt('opslag')) vraag.opslag = Buffer.from(fs.readFileSync(opt('opslag'))).toString('base64url');
  const oor = opt('oor', 'nep');
  const spel = await start({ oor, wav: opt('wav'), toestel, map: opt('map'), url: opt('url'), cpu: +opt('cpu', 1), vraag, mic: !vlag('geenmic'),
    rem: +opt('rem', 0), gzip: !!opt('rem'), praat: vlag('praat'), gl: opt('gl'), ...(opt('browser') && { browser: opt('browser') }) });
  let nr = 0, merk = 0, reden = null;
  const foto = async (naam, plaatje = true) => {
    const f = path.join(uit, `${toestel}-${String(++nr).padStart(2, '0')}-${naam.replace(/[^\w.-]+/g, '_').slice(0, 40)}.png`);
    if (plaatje) await spel.page.screenshot({ path: f });
    const s = await spel.stand();
    const { scherm, blad, oor: o, knoppen = {}, beeld_ms, wisselt, raak, ...rest } = s || {};
    console.log(`${nr}. ${naam}${plaatje ? '  ->  ' + path.relative(process.cwd(), f) : ''}\n   scherm=${scherm}${blad ? ' blad=' + blad : ''} oor=${o?.nu} knoppen=[${Object.keys(knoppen).join(' ')}] ${JSON.stringify(rest)}`
      + (raak ? ' raak=' + raak.map((r) => `${r.filter(Boolean).length}/${r.length}`).join(' ') : ''));
    for (const { r } of spel.regels.slice(merk).filter((x) => x.r.includes('[proef]'))) console.log('   ' + r);
    merk = spel.regels.length;
  };
  const rustig = () => spel.tot((s) => !s.wisselt, 15000, 'de overgang is klaar');
  const luister = async () => { if ((await spel.tot((s) => s.knoppen?.lees || s.oor.nu === 'luistert', 15000, 'het kind is aan de beurt')).knoppen.lees) await spel.tik('lees'); await spel.tot((s) => s.oor.nu === 'luistert', 8000, 'het oor luistert'); };
  const leest = (s) => ['slaapt', 'klaar', 'luistert', 'tikken'].includes(s.fase) && s.zinnen?.length > 0;
  const beurt = async () => { for (let i = 0; i < 40; i++) { const s = await spel.tot((q) => leest(q) || q.knoppen?.verder, 15000, 'er is iemand aan de beurt'); if (leest(s)) return; await spel.tik('verder'); await wacht(300); } };
  const leesNaam = async () => {
    const s = await spel.tot((q) => q.fase === 'tikken' || q.oor.nu === 'luistert', 15000, 'het kind is aan de beurt');
    if (s.fase === 'tikken') await spel.tik('zin1'); else await spel.lees(1);
  };
  const begin = async (dier) => {
    await spel.tik('speel');
    if ((await spel.tot((s) => s.blad === 'luister' || s.blad === 'kiesdier', 8000, 'luister of kiesdier')).blad === 'luister') { await wacht(600); await spel.tik('luister'); }
    await spel.tot((s) => s.blad === 'kiesdier', 8000, 'kiesdier'); await wacht(600); await spel.tik('dier_' + dier);
    if ((await spel.tot((s) => !s.wisselt && (s.scherm === 'intro' || s.scherm === 'wereld'), 15000, 'de film of de markt')).scherm === 'intro') {
      await spel.tik('overslaan'); await spel.tot((s) => s.blad === 'lezen', 40000, 'de naam van het verhaal'); await leesNaam();
    }
    await spel.tot((s) => s.scherm === 'wereld' && s.blad, 20000, 'het eerste gesprek'); await beurt();
  };
  /** Midden in een aflevering: de opslag klaarzetten en herladen. */
  const aflevering = async (id, wie, vlaggen) => {
    const nr = +id.replace(/\D/g, ''), [dier, plek = ''] = wie.split('@');
    const klaar = Object.fromEntries(Array.from({ length: nr - 1 }, (_, i) => [`aflevering${i + 1}`, { keer: 1, lintjes: 3, speler: dier }]));
    const u = new URL(spel.adres); u.searchParams.set('verhaal', id);
    u.searchParams.set('opslag', Buffer.from(JSON.stringify({ versie: 3, voorlezen: true, plek, tas: [], vlaggen: Object.fromEntries(vlaggen.map((v) => [v, true])), boek: { speler: dier, klaar },
      verhaal: { aflevering: id, speler: dier, zaad: 5, begonnen: true, intro: true }, instellingen: { mic_gevraagd: true, liever_tikken: oor === 'geen' } })).toString('base64url'));
    await spel.page.goto(u.href, { waitUntil: 'commit' }); await spel.begonnen();
    u.searchParams.delete('opslag'); await spel.page.evaluate((a) => history.replaceState(history.state, '', a), u.href);      // na herladen telt wat het spel zelf bewaarde
    await spel.tik('verder');
    await spel.tot((s) => s.scherm === 'wereld' && !s.wisselt, 30000, 'de wereld');
  };
  /** Iemand die bij het binnenkomen iets zegt laten uitpraten. */
  const vrij = async () => {
    for (let i = 0; i < 60; i++) {
      const s = await spel.tot((q) => q.knoppen?.verder || leest(q) || (!q.blad && q.verhaal && !q.verhaal.bezig && !q.wisselt), 20000, 'het verhaal heeft niets te doen');
      if (!s.blad) break;
      await spel.tik(s.knoppen.verder ? 'verder' : 'zin1').catch(() => {}); if (!s.knoppen.verder && s.fase === 'luistert') await spel.lees(1); await wacht(300);
    }
  };
  const vorm = async (omwegen, meer) => {
    const tot = meer.includes('tot') ? meer[meer.indexOf('tot') + 1].split('=') : null, id = (await spel.tot((s) => s.spel, 15000, 'er ligt een speelvorm')).spel.id;
    for (let i = 0, stil = 0; i < 400 && stil < 200; i++) {
      const s = await spel.stand();
      if (!s?.spel || s.spel.id !== id || (tot && String(s.spel[tot[0]]) === tot[1])) return;
      let z = s.spel.zet || {};
      const om = omwegen > 0 && Object.keys(s.spel.omweg || {}).length > 0; if (om) z = s.spel.omweg;
      if (!Object.keys(z).length || (z.lees && s.oor.nu === 'vraagt')) { stil++; i--; await wacht(100); continue; }
      if (z.lees && !(s.fase === 'tikken' || s.oor.nu === 'luistert')) { stil++; i--; await wacht(100); continue; }
      stil = 0; if (om) omwegen--;                      // pas als hij echt gezet wordt
      if (meer.includes('foto')) await foto(`${id}-${z.tik || (z.lees ? 'lees' + z.lees : 'sleep')}`);
      if (z.tik) { if (z.tik === 'verder' && s.praat) await wacht(500); await spel.tik(z.tik).catch(() => {}); }
      else if (z.lees && s.fase === 'tikken') await spel.tik('zin' + z.lees).catch(() => {});
      else if (z.lees) { await spel.lees(z.lees, 1); await wacht(700); }
      else { const k = (n) => { const [x, y, b, h] = s.knoppen[n]; return [x + b / 2, y + h / 2]; }; await spel.veeg(k(z.sleep[0]), k(z.sleep[1])); }
      await wacht(+opt('tempo', 220));
    }
    throw new Error(`${id} komt niet uit`);
  };
  try {
    await spel.open();
    await spel.begonnen();
    if (oor === 'nep' && !vraag.traag && !vraag.laadt) await spel.tot((s) => s.oor.nu === 'klaar', 10000, 'het nep-oor is klaar');
    if (!vlag('alleen-eind')) await foto('begin');
    for (const stap of opt('doe', '').split(';').map((s) => s.trim()).filter(Boolean)) {
      const [wat, a, ...meer] = stap.split(/\s+/), rest = meer.join(' ');
      if (wat === 'wacht') await wacht(+a);
      else if (wat === 'beurt') await beurt();
      else if (wat === 'vrij') await vrij();
      else if (wat === 'draai') await spel.draai(a ? [+a, +meer[0]] : null);
      else if (wat === 'begin') await begin(a || 'hond', meer[0]);
      else if (wat === 'lees' && oor === 'nep') { await luister(); await spel.lees(+(a || 1), +(meer[0] || 1)); }
      else if (wat === 'mee') { await luister(); await spel.mee(+(a || 1)); }
      else if (wat === 'houd') await spel.houd(a);
      else if (wat === 'stil') { await luister(); await spel.stil(); }
      else if (wat === 'tot') { const [pad, w = ''] = a.split('='); await spel.tot((s) => String(pak(s, pad) ?? '') === w, 60000, stap); }
      else if (wat === 'ga' || wat === 'open') { await spel.meld(wat, { naam: a, gegevens: rest ? JSON.parse(rest) : {} }); await spel.tot((s) => (wat === 'ga' ? s.scherm : s.blad) === a, 5000, stap); }
      else if (wat === 'doe') {
        await vrij();
        await spel.meld('doe', { gevolgen: JSON.parse(stap.slice(4)) });
      }
      else if (wat === 'aflevering') await aflevering(a, meer[0] || 'hond', JSON.parse(meer.slice(1).join(' ') || '[]'));
      else if (wat === 'vorm') await vorm(+(a || 0), meer);
      else if (wat === 'herlaad') await spel.herlaad();
      else if (wat === 'netweg') await spel.netWeg();
      else if (wat === 'terug') await spel.terug();
      else if (wat === 'veeg') await spel.veeg([+a, +meer[0]], [+meer[1], +meer[2]]);
      else if (wat === 'js') console.log('   js ->', JSON.stringify(await spel.page.evaluate(stap.slice(3))));
      else if (wat === 'appweg' || (wat === 'weg' && !(await spel.stand())?.knoppen?.weg)) await spel.weg();
      else if (wat !== 'foto') await spel.tik(wat === 'tik' ? a : stap);
      await wacht(350);
      await rustig();
      await foto(wat === 'foto' ? a : stap, !vlag('alleen-eind') || wat === 'foto');
    }
    if (vlag('alleen-eind')) await foto('eind');
  } catch (e) { reden = e.message.split('\n')[0]; await foto('FOUT').catch(() => {}); }
  if (!reden && spel.fouten.length) reden = `${spel.fouten.length} consolefouten, eerste: ${spel.fouten[0]}`;
  if (!reden && spel.regels.some((x) => x.r.includes('melding=Het spel viel'))) reden = 'de grafische kaart liet los (te druk?): dit zijn geen foto\'s van het spel';
  await Promise.race([spel.sluit(), wacht(4000)]);
  console.log(reden ? `SPEEL FOUT: ${reden}` : 'SPEEL GOED');
  process.exit(reden ? 1 : 0);
})();
