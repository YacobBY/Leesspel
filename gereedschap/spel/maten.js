#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Een foto van elk scherm op elke maat: zo zie je of een wijziging op een telefoon of een staande tablet iets stuk maakt.
//   gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/maten.js --map tmp/x/web --uit tmp/x/maten --maten telefoons,tablets
//   ... --alleen wereld,gesprek      alleen die schermen (het begin van de naam telt)      --maten 768x1024,390x844@3      --tegelijk 3
// Uit komt <map>/<maat>/<scherm>.png. Naast elkaar zetten: vel.py uit.png foto1.png foto2.png ...
'use strict';
const fs = require('fs'), path = require('path');
const { spawn } = require('child_process');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; };
const MATEN = { telefoons: ['320x640@2', '360x640', '360x780', '390x664', '390x844', '412x732@2.625', '412x915@2.625', '430x932'],
  tablets: ['768x1024', '800x1280@1.5', '810x1080', '820x1180', '834x1194', '1024x1366'] };
const Z3 = ['De oude visser vangt een heel grote vis.', 'Zullen we samen de sleutel zoeken?', 'Ik loop liever over het smalle pad.'];
const j = JSON.stringify;
const lees = (soort, titel, regels, erbij = {}) => `open leesding ${j({ soort, titel, regels, wie: 'muis', ...erbij })}; wacht 700; foto lees_${soort}; terug; wacht 300`;
// naam: [het adres, de stappen]. `foto <naam>` maakt een plaatje. Een sessie die blijft steken levert de foto's tot daar.
const SESSIES = {
  titel: ['rust=1', 'foto titel; komma; foto titel_komma; ouder; wacht 400; foto ouder; dicht; open naam {"vraag":"Hoe heet jij?","naam":"Sam"}; wacht 300; foto naam; terug; open spellen; wacht 300; foto spellen; terug; open bestand {"wat":"heen"}; wacht 300; foto bestand'],
  titel2: ['rust=1&verhaal=aflevering2&klaar=aflevering1', 'foto titel_meer; afl_aflevering1; wacht 900; foto titel_uit; nogeens; wacht 400; foto titel_vakje'],
  begin: ['', 'speel; tot blad=kiesdier; wacht 700; foto kiesdier; dier_vos; tot scherm=intro; wacht 1500; foto film1; door; wacht 1800; foto film2; door; wacht 2200; foto film3; door; wacht 2200; foto film4; overslaan; tot blad=lezen; wacht 1200; foto lezen_naam; lees; tot scherm=wereld; wacht 2500; foto gesprek_markt; beurt; wacht 600; foto gesprek_beurt'],
  wereld: ['klaar=aflevering1', 'aflevering aflevering2 vos@markt; wacht 2500; beurt?; foto wereld; kaart; wacht 500; foto kaart; dicht; boekje; wacht 500; foto boekje; tab_jaar; wacht 600; foto boekje_jaar; dicht; maatje; wacht 900; foto wereld_hint'],
  kast: ['rust=1', `open kleerkast {"speler":"vos"}; wacht 700; foto kleerkast; terug; open rust; wacht 300; foto rust; terug; open ophalen {"vol":true}; wacht 400; foto ophalen`],
  lezen: ['rust=1', `ga wereld {"plek":"haven"}; open lezen ${j({ zinnen: Z3, vraag: 'Waar gaan jullie heen, en wat zoek je daar?', wie: 'bol' })}; wacht 700; foto lezen_drie; terug; open gesprek ${j({ met: 'bol', zeg: [['', 'komma', 'blij', 'Kijk, daar komt de post al aan!'], ['', 'bol', 'neutraal', 'Wat een mooie dag om naar de haven te lopen.']] })}; wacht 600; foto gesprek_twee; terug`],
  spellen: ['rust=1', `ga wereld {"plek":"haven"}; open lezen ${j({ zinnen: ['Het waait bij de windmolenwieken.', 'Wij gaan mee.'], vraag: 'Waar vliegt het vliegerfeestje heen?', wie: 'bol' })}; wacht 500; woord1_1; wacht 300; foto spellen_het; wacht 2500; woord1_5; wacht 1500; foto spellen_lang; woord1_5; foto spellen_heel; wacht 2500; woord0_4; wacht 900; foto spellen_ballon; terug; open leesding ${j({ soort: 'bord', titel: 'Het bord op de markt', regels: ['Vanavond is het grote feest!', 'Kom je ook naar het strand?'], wie: 'muis' })}; wacht 700; woord1_5; wacht 900; foto spellen_bord`],
  wachtblad: ['mic=nee', 'speel; tot blad=luister; wacht 700; luister; wacht 1500; foto wachtblad'],
  leesding: ['rust=1', ['ga wereld {"plek":"molen"}', lees('bord', 'Het bord op de markt', ['Vanavond is het grote feest!', 'Kom je ook naar het strand?', 'De wind doet de rest.']), lees('brief', '', ['Lieve Komma, de wieken staan stil.', 'Ik zoek de zwengel van de takel.']),
    lees('lied', '', ['Waai maar, wind, over de zee.', 'Neem de molen en de vlieger mee.']), lees('steen', '', ['Wie hier staat, hoort de zee.'])].join('; ')],
  slot: ['rust=1&klaar=aflevering1,aflevering2', 'ga einde {"lintjes":12,"dader":"knol","speler":"vos","nogeens":true}; wacht 1500; foto einde; ga vorige {"aflevering":"aflevering3"}; wacht 800; foto vorige; ga uit {"aflevering":"aflevering2","tekst":[["","Zo kwam alles goed."]],"lintjes":7}; wacht 1500; foto uit; open blijft {"aflevering":"aflevering2"}; wacht 400; foto blijft'],
  spelletjes: ['rust=1&klaar=aflevering1,aflevering2', 'wacht 1500; foto titel_spelletjes; spelletjes; wacht 600; foto spelletjes; dicht; wacht 300; open cadeau {"kleed":"vergiet","zeg":["","knol","blij","De mutsen zijn op. Jij krijgt mijn vergiet. Ook warm."]}; wacht 600; foto cadeau; trek_aan; wacht 600; foto cadeau_aan'],
  praatlijn: ['', 'aflevering aflevering2 vos@boomhut; doe [["speel","lijn_boomhut"]]; wacht 1500; foto praatlijn1; vorm 0 tot deel=nooit foto'],
  slee: ['', 'aflevering aflevering3 vos@sneeuwtop; doe [["speel","slee_beer"]]; wacht 1500; foto slee1; vorm 0 tot deel=nooit foto'],
  slapers: ['', 'aflevering aflevering4 vos@markt; doe [["speel","kring_flap_bank"]]; wacht 1500; foto slapers1; vorm 0 tot deel=nooit foto'],
  koor: ['', 'aflevering aflevering5 vos@vijver; doe [["speel","koor_lelies"]]; wacht 1500; foto koor1; vorm 0 tot deel=nooit foto'],
  stenen: ['', 'aflevering aflevering6 vos@markt; doe [["speel","stenen_markt"]]; wacht 1500; foto stenen1; vorm 0 tot deel=nooit foto'],
};
const web = path.resolve(opt('map', path.join(__dirname, '../../tmp/spel/debug'))), uit = path.resolve(opt('uit', path.join(__dirname, '../../tmp/spel/maten')));
const maten = opt('maten', 'telefoons,tablets').split(',').flatMap((m) => MATEN[m] || [m]), alleen = opt('alleen') ? opt('alleen').split(',') : null;
const werk = maten.flatMap((m) => Object.keys(SESSIES).filter((s) => !alleen || alleen.some((a) => s.startsWith(a))).map((s) => [m, s]));
let mis = 0;
const een = ([maat, naam]) => new Promise((af) => {
  const klad = path.join(uit, '.klad-' + maat + '-' + naam), [vraag, stappen] = SESSIES[naam], doel = path.join(uit, maat.replace(/@.*/, ''));
  fs.rmSync(klad, { recursive: true, force: true }); fs.mkdirSync(klad, { recursive: true }); fs.mkdirSync(doel, { recursive: true });
  const doe = 'wacht 1500; js dispatchEvent(new Event("pointerup")); ' + stappen.split(';').map((s) => s.trim()).filter((s) => s && !s.endsWith('?')).join('; ');
  const p = spawn(process.execPath, [path.join(__dirname, 'speel.js'), '--map', web, '--toestel', maat, '--uit', klad, '--alleen-eind', '--oor', 'nep', '--vraag', vraag, '--doe', doe]);
  let tekst = ''; p.stdout.on('data', (d) => tekst += d); p.stderr.on('data', (d) => tekst += d);
  const klok = setTimeout(() => p.kill(), 420000);
  p.on('close', () => {
    clearTimeout(klok);
    const keer = {};
    for (const f of fs.readdirSync(klad).sort()) { const n = f.replace(/^.*?-\d+-/, '').replace(/^FOUT/, 'FOUT_' + naam); if (n === 'eind.png') continue; keer[n] = (keer[n] || 0) + 1; if (Object.values(keer).reduce((a, b) => a + b, 0) > 18) { fs.rmSync(path.join(klad, f)); continue; } fs.renameSync(path.join(klad, f), path.join(doel, keer[n] > 1 ? n.replace('.png', `_${keer[n]}.png`) : n)); }
    fs.rmSync(klad, { recursive: true, force: true });
    const eind = tekst.trim().split('\n').pop();
    if (!eind.includes('SPEEL GOED')) mis++;
    console.log(`${maat} ${naam}: ${eind.slice(0, 220)}`);
    af();
  });
});
(async () => {
  const rij = [...werk];
  await Promise.all(Array.from({ length: +opt('tegelijk', 3) }, async () => { while (rij.length) await een(rij.shift()); }));
  console.log(mis ? `MATEN: ${mis} sessies bleven steken` : 'MATEN GOED');
  process.exit(mis ? 1 : 0);
})();
