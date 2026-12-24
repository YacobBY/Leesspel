#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Beproeft de verhaaltaal (schrijf.mjs): elke aflevering heen en terug, alle voorbeelden uit SCHRIJVEN.md, vaste zin-id's, en foute invoer met het goede regelnummer.   node gereedschap/spel/schrijf_proef.mjs
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { schrijf, terug } from './schrijf.mjs';
const HIER = path.dirname(fileURLToPath(import.meta.url)), VERHAAL = path.join(HIER, '../../spel/verhaal');
let goed = 0, mis = 0;
const klopt = (wat, ja, meer = '') => { if (ja) goed++; else { mis++; console.log(`MIS: ${wat} ${meer}`); } };
const s = (x) => JSON.stringify(x);

// 1. elke aflevering heen en terug, zonder de json van de vorige keer
for (const m of fs.readdirSync(VERHAAL)) {
  const f = path.join(VERHAAL, m, 'aflevering.json'); if (!fs.existsSync(f)) continue;
  const ruw = fs.readFileSync(f, 'utf8'), a = JSON.parse(ruw), t = terug(a), r = schrijf(t.tekst), precies = JSON.stringify(r.json, null, 1) + '\n' === ruw;
  klopt(`${m} heen en terug`, t.precies || (m !== 'aflevering1' && !r.fouten.length)); klopt(`${m}: geen fouten`, !r.fouten.length, s(r.fouten.slice(0, 5)));
  if (m === 'aflevering1') { klopt('aflevering1: tot op de letter hetzelfde bestand', precies); klopt('aflevering1: niets als JSON gelaten', !t.rauw.length, s(t.rauw)); }
  console.log(`${m}: ${Math.round(ruw.length / 1024)} kB json, ${Math.round(t.tekst.length / 1024)} kB script, ${precies ? 'terug tot op de letter hetzelfde' : 'terug dezelfde inhoud'}`);
  const txt = path.join(VERHAAL, m, `${m}.txt`);
  if (fs.existsSync(txt)) klopt(`${m}: het script en de json horen bij elkaar`, s(schrijf(fs.readFileSync(txt, 'utf8'), { oud: a }).json) === s(a), '(draai schrijf.mjs)');
}

// 2. de voorbeelden uit de uitleg vormen samen een verhaal zonder fouten
const uitleg = fs.readFileSync(path.join(HIER, 'SCHRIJVEN.md'), 'utf8');
const T = [...uitleg.matchAll(/```verhaal\n(.*?)```/gs)].map((m) => m[1]).join(''), R = T.split('\n');
const dal = { waarden: { kleur: { uit: ['goud', 'rood', 'roze'] }, wagon: { delen: [{ stille: 'Stille' }, { sok: 'Sok' }] } } };
const v = schrijf(T, { dal }), a = v.json;
klopt('SCHRIJVEN.md hoogstens 145 regels', uitleg.trimEnd().split('\n').length <= 145);
klopt('SCHRIJVEN.md zonder fouten', !v.fouten.length, s(v.fouten)); klopt('SCHRIJVEN.md: zinnen op niveau', !v.letop.length, s(v.letop));
klopt('SCHRIJVEN.md heen en terug', s(schrijf(terug(a).tekst, { dal }).json) === s(a));
const hub = a.gesprekken.bol.knopen.hub.kies;
klopt('kaartje', s(hub[0]) === s({ id: 'laatst', zin: ['a9_bol_hub_k_laatst', 'Waar zag je de trein het laatst?'], als: ['niet', 'trein_terug'], eens: true, zeg: [['a9_bol_hub_laatst_1', 'bol', 'neutraal', 'Hier. Of daar. Hij was in elk geval groot.']] }), s(hub[0]));
klopt('ballon na een gevolg', s(hub[1].dan) === s([['lees', 'rijm'], ['zet', 'bord_gezien'], ['zeg', ['a9_bol_hub_rijm_1', 'bol', 'blij', 'Ga je gang! Er staat iets geks op.']]]), s(hub[1].dan));
klopt('als en anders, toon, plaatje', s(hub[2].dan) === s([['als', ['niet', ['dal', 'kleur']], [['dal', 'kleur', 'roze'], ['kleed', 'pet', 'aan']], [['zeg', ['a9_bol_hub_kleur_2', 'komma', 'neutraal', 'Alweer?']]]], ['toon', 'markt/kar', [{ hop: 2 }, { geluid: 'plof' }]], ['foto', 1]]) && hub[2].zeg[0][4] === 'tas/meel', s(hub[2]));
klopt('per_regel', s(a.leesdingen.rijm.per_regel) === s([[['geluid', 'plop'], ['waai', 0.3]]]));
klopt('kort', s(a.dingen['markt/put'].doe[1].als) === s(['en', ['heeft', 'pet'], ['of', ['lot', 'meel', 'ruil'], 'trein_terug']]));
klopt('verhaaltaal in JSON', s(a.wereld.tijd[0].als) === s(['en', 'trein_terug', ['niet', 'bord_gezien']]) && s(a.spelen.lijn.in.doet[0].zeg) === s([['a9_spel_lijn_1', 'bol', 'blij', 'Hij hoort ons!']]) && a.spelen.lijn.in.kaartjes[0].zin[0] === 'a9_spel_lijn_2');
klopt('bladzij', s(v.bladzij) === s([['b9_1', 'Mijn deur werd {kleur}.']]));

// het niveau: in de json, heen en terug, en de let op's gaan erop af
const m5 = schrijf(T.replace('titel: De trein is zoek\n', 'titel: De trein is zoek\nniveau: M5\n').replace('Waar zag je de trein het laatst?', 'Weet jij waar de trein van Rem gisteren het laatst gezien is?'), { dal });
klopt('niveau: M5', m5.json.niveau === 'M5' && !m5.fouten.length && !m5.letop.length, s([m5.fouten, m5.letop])); klopt('niveau heen en terug', schrijf(terug(m5.json).tekst, { dal }).json.niveau === 'M5');
klopt('dezelfde zin zonder niveau: let op', schrijf(T.replace('Waar zag je de trein het laatst?', 'Weet jij waar de trein van Rem gisteren het laatst gezien is?'), { dal }).letop.length === 1);

// 3. een zin houdt zijn id zolang hij er staat
const bij = (t, was) => { const r = schrijf(t, { dal, oud: was }); klopt('verbouwd script', !r.fouten.length, s(r.fouten)); return r.json; };
const wee = '    bol sip: Ach en wee, de trein is zoek!\n', extra = bij(T.replace(wee, '    bol: Stil eens.\n' + wee), a);
klopt('ertussen gezet', s(extra.gesprekken.bol.knopen.hallo.zeg.slice(0, 2).map((z) => z[0])) === s(['a9_bol_hallo_2', 'a9_bol_hallo_1']));
klopt('nog eens: hetzelfde', s(bij(T.replace(wee, '    bol: Stil eens.\n' + wee), extra)) === s(extra));
klopt('verbeterd: zelfde id', bij(T.replace('Ach en wee, de trein', 'Ach en wee, die trein'), a).gesprekken.bol.knopen.hallo.zeg[0][0] === 'a9_bol_hallo_1');
const om = bij(T.replace(wee, '').replace('  knoop hub\n', '  knoop hub\n' + wee), a);
klopt('verhuisd: zelfde id', om.gesprekken.bol.knopen.hub.zeg[0][0] === 'a9_bol_hallo_1');
klopt('kaartje houdt zijn id als het woordelijk blijft', bij(T.replace('[rijm] Mag', 'Mag'), a).gesprekken.bol.knopen.hub.kies[1].id === 'rijm');
klopt('eigen id blijft', schrijf(T.replace('bol sip: Ach', 'bol sip [a9_ach]: Ach')).json.gesprekken.bol.knopen.hallo.zeg[0][0] === 'a9_ach');

// 4. foute invoer: [wat er staat, wat het wordt, wat de melding zegt, hoeveel regels lager de melding hoort]
const FOUT = [
  ['    bol sip: Ach', '    bolt sip: Ach', /figuur "bolt" ken ik niet \(bedoel je "bol"\?\)/],
  ['    bol sip: Ach', '    bol sib: Ach', /gevoel "sib" ken ik niet \(bedoel je "sip"\?\)/],
  ['    bol sip: Ach', '     bol sip: Ach', /springt anders in/, 1],
  ['    bol sip: Ach en wee, de trein is zoek!', '    bol sip:', /zegt niets/],
  ['    bol sip: Ach', '\tbol sip: Ach', /tab/],
  ['  start eens -> hallo', '  start eens -> halo', /knoop "halo" is er niet in gesprek bol \(bedoel je "hallo"\?\)/],
  ['  start eens -> hallo', '  strat eens -> hallo', /"strat" ken ik hier niet/],
  ['als niet trein_terug; eens\n      bol', 'als niet trien_terug; eens\n      bol', /vlag "trien_terug" wordt nergens gezet \(bedoel je "trein_terug"\?\)/],
  ['als niet trein_terug; eens\n      bol', 'als niet trein_terug; een\n      bol', /"een" ken ik hier niet \(bedoel je "eens"\?\)/],
  ['als niet trein_terug; eens\n      bol', 'als trein_terug en bord_gezien of niet rijm_gelezen\n      bol', /door elkaar.*haakjes/],
  ['als niet trein_terug; eens\n      bol', 'als niet (trein_terug; eens\n      bol', /mist een haakje/],
  ['als niet trein_terug; eens\n      bol', 'als niet trein_terug eens; eens\n      bol', /dat snap ik niet/],
  ['als trein_terug\n      bol: Roze', 'als lot meel takkel\n      bol: Roze', /loting meel heeft geen waarde "takkel"/],
  ['lees rijm; zet', 'lees rijmpje; zet', /leesding "rijmpje" ken ik niet/],
  ['lees rijm; zet', 'lees rijm zet', /te veel achter "lees".*hoort ;/],
  ['      bol blij: Ga je gang', '    bol blij: Ga je gang', /onder de kaartjes maar hoort er niet bij/],
  ['        dal kleur roze;', '        dal kleur paars;', /dal kleur heeft geen waarde "paars"/],
  ['        dal kleur roze;', '        dal kleurtje roze;', /dalwaarde "kleurtje" ken ik niet/],
  ['hop 2, geluid plof', 'hop 2, gelui plof', /stap "gelui" ken ik niet \(bedoel je "geluid"\?\)/],
  ['    neem pet; draag', '    neem pat; draag', /voorwerp "pat" ken ik niet/],
  ['    neem pet; draag', '    neemt pet; draag', /"neemt" ken ik hier niet \(bedoel je "neem"\?\)/],
  ['    ? anders\n', '    ? speler poes\n', /speler heeft geen waarde "poes"/, -2],
  ['  knoop pet |', '  knoop hub |', /knoop "hub" is er al/],
  ['voorwerp pet: de pet |', 'voorwerp pet |', /schrijf: voorwerp naam: naam/],
  ['ding markt/put: de put', 'ding mark/put: de put', /plek "mark" ken ik niet \(bedoel je "markt"\?\)/],
  ['leesding rijm bord:', 'leesding rijm bort:', /soort leesding "bort" ken ik niet/],
  ['  rijm_gelezen: rijm 1', '  rijm_gelezen: rijm 7', /heeft geen regel 7/],
  ['hint trein |', 'hnit trein |', /"hnit" ken ik niet \(bedoel je "hint"\?\)/],
  ['hint trein |', 'hint trein', /te veel op deze regel/],
  ['  komma denkt: Bol', 'komma denkt: Bol', /helemaal links|ken ik niet|snap ik niet/],
  ['toon 1.9; volgt', 'toon hoog; volgt', /hoort een getal, geen "hoog"/],
  ['{"palen": 2, "dieren"', '{"palen": 2 "dieren"', /geen goede JSON/],
  ['    > Waar zag je', '    > [a9_x]', /mist een zin|kort id/, 0],
  ['  ruil bewijs/ding_bol: Een trein zonder bel.\n', '', /mist een zin voor "ruil"/, -1],
  ['    komma: Nee, die pet blijft droog.\n', '', /horen gevolgen of dierzinnen/, -1],
  ['doel trein: Zoek de trein. | klaar trein_terug', 'doel trein: Zoek de trein.', /mist nog "klaar/],
  ['    bol blij: Mijn pet! Kom maar gauw op mijn hoofd.', '    bol blij [a9_bol_hub_kleur_1]: Mijn pet!\n    bol blij [a9_bol_hub_kleur_1]: Jouw pet!', /wordt al gebruikt/, 1],
  ['nummer: 9\n', '', /bovenaan mist "nummer/, 'top'],
  ['titel: De trein is zoek\n', 'titel: De trein is zoek\nniveau: M6\n', /niveau "M6" ken ik niet.*wel: E4, B5, M5, E5/, 1],
];
for (const [van, naar, melding, lager = 0] of FOUT) {
  const i = T.indexOf(van); if (i < 0) { klopt(`staat in het voorbeeld: ${van}`, false); continue; }
  const t = van.startsWith('    > Waar') ? T.replace(/ {4}> Waar zag je de trein het laatst\?/, naar) : T.replace(van, naar), nr = lager === 'top' ? 1 : T.slice(0, i).split('\n').length + lager;
  const f = schrijf(t, { dal }).fouten;
  klopt(`"${naar.trim().split('\n')[0]}" op regel ${nr}`, f.some(([n, m]) => n === nr && melding.test(m)), s(f.slice(0, 4)));
}

// 5. de opdracht zelf: niets schrijven bij een fout, en geen handwerk in de json weggooien
const map = fs.mkdtempSync(path.join(process.env.TMPDIR || os.tmpdir(), 'schrijf-')), txt = path.join(map, 'aflevering9.txt'), uit = path.join(map, 'aflevering.json');
const doe = (...x) => spawnSync(process.execPath, [path.join(HIER, 'schrijf.mjs'), ...x], { encoding: 'utf8' });
const zet = (f, t, min) => { fs.writeFileSync(f, t); const d = new Date(Date.now() - min * 60000); fs.utimesSync(f, d, d); };
zet(txt, T, 5);
klopt('--keur schrijft niets', doe('--keur', txt).status === 0 && !fs.existsSync(uit));
klopt('maken', doe(txt).status === 0 && s(JSON.parse(fs.readFileSync(uit, 'utf8'))) === s(a));
zet(txt, T.replace('knoop hub', 'knop hub'), 0); const voor = fs.readFileSync(uit, 'utf8'), f = doe(txt);
klopt('fout: uitgang 1, json blijft', f.status === 1 && fs.readFileSync(uit, 'utf8') === voor && /aflevering9\.txt:\d+: FOUT/.test(f.stderr), f.stderr);
zet(txt, T, 5); zet(uit, voor.replace('Stil', 'Stil').replace('Zoek de trein.', 'Vind de trein.'), 1);
klopt('handwerk in de json blijft, tot --toch', doe(txt).status === 1 && doe('--toch', txt).status === 0 && fs.readFileSync(uit, 'utf8') === voor);
klopt('--terug nooit over een script heen', doe('--terug', uit).status === 1);
fs.rmSync(map, { recursive: true });

console.log(mis ? `NIET GOED: ${mis} van ${goed + mis}` : `GOED: ${goed} proefjes, ${FOUT.length} foute invoeren`);
process.exitCode = mis ? 1 : 0;
