#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Een foto van elk scherm op elke maat: zo zie je of een wijziging op een telefoon of een staande tablet iets stuk maakt.
// Groepen van maten: telefoons, tablets (rechtop) en liggend (een tablet op zijn kant, een laptop: het boek).
//   gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/maten.js --map tmp/x/web --uit tmp/x/maten --maten telefoons,tablets
//   ... --vraag 'bevroren=1&rust=1'   erbij in het adres: zo beweegt er niets, voor gelijk.py
//   ... --alleen wereld,gesprek      alleen die schermen (het begin van de naam telt)      --maten 768x1024,390x844@3      --tegelijk 3
// Uit komt <map>/<maat>/<scherm>.png. Naast elkaar zetten: vel.py uit.png foto1.png foto2.png ...
'use strict';
const fs = require('fs'), path = require('path');
const { spawn } = require('child_process');
const argv = process.argv.slice(2), opt = (n, d) => { const i = argv.indexOf('--' + n); return i < 0 ? d : argv[i + 1]; };
const MATEN = { telefoons: ['320x640@2', '360x640', '360x780', '390x664', '390x844', '412x732@2.625', '412x915@2.625', '430x932'],
  tablets: ['768x1024', '800x1280@1.5', '810x1080', '820x1180', '834x1194', '1024x1366'],
  liggend: ['1024x768@2', '1180x820@2', '1280x800@1.5', '1366x768@1', '1920x950@1'] };      // een opengeslagen boek: links de plaat, rechts de bladzij
const Z3 = ['De oude visser vangt een heel grote vis.', 'Zullen we samen de sleutel zoeken?', 'Ik loop liever over het smalle pad.'];
const j = JSON.stringify;
const lees = (soort, titel, regels, erbij = {}) => `open leesding ${j({ soort, titel, regels, wie: 'muis', ...erbij })}; wacht 700; foto lees_${soort}; terug; wacht 300`;
// Groep 5: zinnen van het grootste aantal tekens dat de keuring op dat niveau doorlaat (toets_e4.mjs, GRENZEN; een paar hebben een of twee woorden meer dan mag), met drie en twee kaartjes, een ballon alleen, en een lange brief van een paar bladen.
const G5 = {
  B5: { kind: ['Zullen we eerst de brieven bezorgen en daarna gaan zwemmen?', 'De baby van de molenaar slaapt gewoon door het onweer heen.', 'Kunnen we niet beter wachten tot het donker is?', 'Ik neem liever een extra deken mee.'],
    dier: ['Vannacht waaide mijn allermooiste hoed weg, en daar woont nu een zeemeeuw in.', 'De zee is weg en niemand weet waar ze heen ging.'] },
  M5: { kind: ['Heeft de politie eigenlijk al gezien dat er een taxi bij het circus staat?', 'Eerlijk gezegd vind ik een parachute een slecht idee voor een olifant.', 'Opa\'s oude camera ligt nog ergens op de zolder.', 'Ik bewaar de foto\'s liever onder mijn bed.'],
    dier: ['Gisteravond stond er opeens een kist voor mijn deur, zo zwaar dat vier ezels hem niet optilden.', 'Morgen vertrekt de laatste boot naar het eiland, en ik heb nog geen kaartje gekocht.'] },
  E5: { kind: ['Als wij vandaag nog vertrekken, zijn we op tijd voor de voorstelling van morgen.', 'Het is toch logisch dat je een cadeau niet uitpakt voordat je echt jarig bent?', 'Niemand begreep hoe die ballon in het museum kwam.', 'De chauffeur wist de weg niet meer.'],
    dier: ['De directeur van het theater beweert dat de piano vannacht vanzelf is gaan spelen, en ik geloof hem ook nog.', 'Wie zijn koffer in de garage laat staan, hoeft later niet te klagen dat hij naar olie ruikt.'] },
};
const G5_BRIEF = { B5: ['Lieve Komma, hier regent het nu al elf dagen.', 'Mijn paraplu waaide weg, recht over de molen heen.', 'Nu slaap ik in een ton die gelukkig niet lekt.', 'Wil jij mijn droge sokken opsturen, het liefst de dikke?', 'De groeten aan iedereen die mij mist.'],
  M5: ['Beste bakker, ik schrijf je vanaf een eiland, dus het is hier heel rustig.', 'Gisteren at ik een citroen, en eergisteren ook al.', 'De meeuwen brengen mij foto\'s van taarten, maar die kun je niet eten.', 'Stuur daarom een brood, en doe er een kaars bij.', 'Als het brood in zee valt, stuur dan meteen een tweede.', 'Zodra ik een boot heb gebouwd, kom ik zelf betalen.', 'Tot dan groet ik je uit de verte.'],
  E5: ['Geachte burgemeester, hierbij klaag ik over de wolk boven mijn huis.', 'Hij hangt daar al sinds april en luistert mee met alles wat ik zeg.', 'Vorige week heb ik hem vriendelijk gevraagd om te vertrekken.', 'Hij begon toen te donderen, precies op het moment dat mijn cake in de oven stond.', 'Dat vind ik niet logisch en ook niet netjes.', 'Ik stel voor dat u hem een baan geeft bij het zwembad.', 'Daar hebben ze altijd water nodig, en niemand schrikt er van wat gespetter.', 'Met een natte groet, de kapster van de haven.'] };
const g5 = (n) => { const { kind: k, dier: d } = G5[n], b = G5_BRIEF[n]; return [`rust=1&niveau=${n}`, [`ga wereld {"plek":"haven"}`, `open lezen ${j({ zinnen: k.slice(0, 3), vraag: d[0], wie: 'kangoeroe@bakker' })}`, `wacht 700`, `foto g5_${n}_drie`, 'lees 1 0.4', 'wacht 300', `foto g5_${n}_drie_leest`, 'terug', `wacht 300`,
  `open lezen ${j({ zinnen: [k[0], k[2], k[3]], vraag: d[1], wie: 'kangoeroe@bakker' })}`, 'wacht 700', `foto g5_${n}_drie_kort`, 'terug', 'wacht 300', `open lezen ${j({ zinnen: k.slice(0, 2), vraag: d[0], wie: 'kangoeroe@bakker' })}`, 'wacht 700', `foto g5_${n}_twee`, 'terug', 'wacht 300',
  `open gesprek ${j({ met: 'kangoeroe@bakker', zeg: [['', 'kangoeroe@bakker', 'neutraal', d[0]], ['', 'muis@komma', 'blij', d[1]]] })}`, 'wacht 600', `foto g5_${n}_ballon`, 'terug', 'wacht 300', `open leesding ${j({ soort: 'brief', titel: 'De brief uit de fles', regels: b, wie: 'muis' })}`, 'wacht 700', `foto g5_${n}_brief1`, 'lees', 'wacht 1500', `foto g5_${n}_brief2`,
  ...(n === 'B5' ? [] : ['lees', 'wacht 1500', `foto g5_${n}_brief3`])].join('; ')]; };
// naam: [het adres, de stappen]. `foto <naam>` maakt een plaatje. Een sessie die blijft steken levert de foto's tot daar.
const SESSIES = {
  titel: ['rust=1', 'foto titel; komma; foto titel_komma; ouder; wacht 400; foto ouder; dicht; open naam {"vraag":"Hoe heet jij?","naam":"Sam"}; wacht 300; foto naam; terug; open spellen; wacht 300; foto spellen; terug; open bestand {"wat":"heen"}; wacht 300; foto bestand'],
  titel2: ['rust=1&verhaal=aflevering2&klaar=aflevering1', 'foto titel_meer; afl_aflevering1; wacht 900; foto titel_uit; nogeens; wacht 400; foto titel_vakje'],
  begin: ['', 'speel; tot blad=kiesdier; wacht 700; foto kiesdier; dier_vos; tot scherm=intro; wacht 1500; foto film1; door; wacht 1800; foto film2; door; wacht 2200; foto film3; door; wacht 2200; foto film4; overslaan; tot blad=lezen; wacht 1200; foto lezen_naam; lees; tot scherm=wereld; wacht 2500; foto gesprek_markt; beurt; wacht 600; foto gesprek_beurt'],
  wereld: ['klaar=aflevering1', 'aflevering aflevering2 vos@markt; vrij; wacht 1200; foto wereld; kaart; wacht 500; foto kaart; dicht; boekje; wacht 500; foto boekje; tab_jaar; wacht 600; foto boekje_jaar; dicht; maatje; wacht 900; foto wereld_hint'],
  kast: ['rust=1', `open kleerkast {"speler":"vos"}; wacht 700; foto kleerkast; terug; open rust; wacht 300; foto rust; terug; open ophalen {"vol":true}; wacht 400; foto ophalen`],
  lezen: ['rust=1', `ga wereld {"plek":"haven"}; open lezen ${j({ zinnen: Z3, vraag: 'Waar gaan jullie heen, en wat zoek je daar?', wie: 'bol' })}; wacht 700; foto lezen_drie; terug; open gesprek ${j({ met: 'bol', zeg: [['', 'komma', 'blij', 'Kijk, daar komt de post al aan!'], ['', 'bol', 'neutraal', 'Wat een mooie dag om naar de haven te lopen.']] })}; wacht 600; foto gesprek_twee; terug`],
  spellen: ['rust=1', `ga wereld {"plek":"haven"}; open lezen ${j({ zinnen: ['Het waait bij de windmolenwieken.', 'Wij gaan mee.'], vraag: 'Waar vliegt het vliegerfeestje heen?', wie: 'bol' })}; wacht 500; woord1_1; wacht 300; foto spellen_het; wacht 2500; woord1_5; wacht 1500; foto spellen_lang; woord1_5; foto spellen_heel; wacht 2500; woord0_4; wacht 900; foto spellen_ballon; terug; open leesding ${j({ soort: 'bord', titel: 'Het bord op de markt', regels: ['Vanavond is het grote feest!', 'Kom je ook naar het strand?'], wie: 'muis' })}; wacht 700; woord1_5; wacht 900; foto spellen_bord`],
  wachtblad: ['mic=nee', 'speel; tot blad=luister; wacht 700; luister; wacht 1500; foto wachtblad'],
  leesding: ['rust=1', ['ga wereld {"plek":"molen"}', lees('bord', 'Het bord op de markt', ['Vanavond is het grote feest!', 'Kom je ook naar het strand?', 'De wind doet de rest.']), lees('brief', '', ['Lieve Komma, de wieken staan stil.', 'Ik zoek de zwengel van de takel.']),
    lees('lied', '', ['Waai maar, wind, over de zee.', 'Neem de molen en de vlieger mee.']), lees('steen', '', ['Wie hier staat, hoort de zee.'])].join('; ')],
  groep5_B5: g5('B5'), groep5_M5: g5('M5'), groep5_E5: g5('E5'), ...Object.fromEntries(Object.keys(G5).map((n) => [`groep5vak_${n}`, [`niveau=${n}`, `aflevering aflevering4 vos@markt; doe ${j([['kijk', ['', 'komma', 'neutraal', G5[n].dier[1]]]])}; wacht 1200; foto g5_${n}_tekstvak; boekje; wacht 700; foto g5_${n}_boekje`]])),
  groep5woord: ['rust=1&niveau=E5', `ga wereld {"plek":"haven"}; open lezen ${j({ zinnen: ["'s Avonds zoekt de chef van het café zijn foto's."], vraag: 'Wat een ongelooflijk vakantieavontuur!', wie: 'kangoeroe@bakker' })}; wacht 500; woord1_1; wacht 200; foto g5_woord_s; wacht 2500; woord1_8; wacht 1700; foto g5_woord_cafe; wacht 2500; woord1_10; wacht 2600; foto g5_woord_fotos; wacht 2500; woord0_4; wacht 3000; foto g5_woord_lang`],
  slot: ['rust=1&klaar=aflevering1,aflevering2', 'ga einde {"lintjes":12,"dader":"knol","speler":"vos","nogeens":true}; wacht 1500; foto einde; ga vorige {"aflevering":"aflevering3"}; wacht 800; foto vorige; ga uit {"aflevering":"aflevering2","tekst":[["","Zo kwam alles goed."]],"lintjes":7}; wacht 1500; foto uit; open blijft {"aflevering":"aflevering2"}; wacht 400; foto blijft'],
  spelletjes: ['rust=1&klaar=aflevering1,aflevering2', 'wacht 1500; foto titel_spelletjes; spelletjes; wacht 600; foto spelletjes; dicht; wacht 300; open cadeau {"kleed":"vergiet","zeg":["","knol","blij","De mutsen zijn op. Jij krijgt mijn vergiet. Ook warm."]}; wacht 600; foto cadeau; trek_aan; wacht 600; foto cadeau_aan'],
  praatlijn: ['', 'aflevering aflevering2 vos@boomhut; doe [["speel","lijn_boomhut"]]; wacht 1500; foto praatlijn1; vorm 0 tot deel=nooit foto'],
  slee: ['', 'aflevering aflevering3 vos@sneeuwtop; doe [["speel","slee_beer"]]; wacht 1500; foto slee1; vorm 0 tot deel=nooit foto'],
  slapers: ['', 'aflevering aflevering4 vos@markt; doe [["speel","kring_flap_bank"]]; wacht 1500; foto slapers1; vorm 0 tot deel=nooit foto'],
  koor: ['', 'aflevering aflevering5 vos@vijver; doe [["speel","koor_lelies"]]; wacht 1500; foto koor1; vorm 0 tot deel=nooit foto'],
  ...Object.fromEntries(['treinen', 'wolken', 'letterbord', 'stokken', 'mutsen'].map((n) => [n, ['klaar=aflevering1,aflevering2,aflevering3,aflevering4,aflevering5,aflevering6', `spelletjes; wacht 700; spel_${n}; wacht 2500; foto ${n}1; vorm 0 foto`]])),
  race: ['', 'aflevering aflevering1 vos@bijenwei; doe [["speel","race_vrij"]]; wacht 1500; foto race1; vorm 0 foto'],
  stenen: ['', 'aflevering aflevering6 vos@markt; doe [["speel","stenen_markt"]]; wacht 1500; foto stenen1; vorm 0 tot deel=nooit foto'],
};
const web = path.resolve(opt('map', path.join(__dirname, '../../tmp/spel/debug'))), uit = path.resolve(opt('uit', path.join(__dirname, '../../tmp/spel/maten')));
const maten = opt('maten', 'telefoons,tablets').split(',').flatMap((m) => MATEN[m] || [m]), alleen = opt('alleen') ? opt('alleen').split(',') : null;
const werk = maten.flatMap((m) => Object.keys(SESSIES).filter((s) => !alleen || alleen.some((a) => s.startsWith(a))).map((s) => [m, s]));
let mis = 0;
const een = ([maat, naam]) => new Promise((af) => {
  const klad = path.join(uit, '.klad-' + maat + '-' + naam), [eigen, stappen] = SESSIES[naam], vraag = [eigen, opt('vraag')].filter(Boolean).join('&'), doel = path.join(uit, maat.replace(/@.*/, ''));
  fs.rmSync(klad, { recursive: true, force: true }); fs.mkdirSync(klad, { recursive: true }); fs.mkdirSync(doel, { recursive: true });
  const doe = 'wacht 1500; js dispatchEvent(new Event("pointerup")); ' + stappen.split(';').map((s) => s.trim()).filter(Boolean).join('; ');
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
