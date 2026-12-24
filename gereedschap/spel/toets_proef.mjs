#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Proeft de toetsen zelf: maakt telkens een ding stuk in een verhaal en kijkt of toets_inhoud.mjs of toets_puzzels.js dat ziet, en in het spel of toets_pakketten.mjs dat ziet.
//   node gereedschap/spel/toets_proef.mjs
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { toets, lotingen } from './toets_puzzels.js';

const HIER = path.dirname(fileURLToPath(import.meta.url)), VERHAAL = path.join(HIER, '../../spel/verhaal'), werk = fs.mkdtempSync(path.join(fs.mkdirSync(path.join(HIER, '../../tmp/spel'), { recursive: true }) || path.join(HIER, '../../tmp/spel'), 'toets-'));
const lees = (id) => JSON.parse(fs.readFileSync(path.join(VERHAAL, id, 'aflevering.json'), 'utf8'));
let mis = 0, n = 0;
const klopt = (goed, wat) => { n++; if (!goed) { mis++; console.log('MIS  ' + wat); } };
fs.mkdirSync(path.join(werk, 'x')); fs.copyFileSync(path.join(VERHAAL, 'dal.json'), path.join(werk, 'dal.json'));
function inhoud(id, wat, verander, hoort) {
  const a = lees(id); verander(a); const f = path.join(werk, 'x/aflevering.json'); fs.writeFileSync(f, JSON.stringify(a));
  let uit = ''; try { uit = execFileSync('node', [path.join(HIER, 'toets_inhoud.mjs'), f, '--plekken', path.join(HIER, '../../spel/plekken'), '--beeld', path.join(HIER, '../../spel/beeld')], { encoding: 'utf8' }); } catch (e) { uit = e.stdout; }
  klopt(hoort ? uit.split('\n').some((r) => r.startsWith('FOUT') && r.includes(hoort)) : uit.includes('\nGOED'), `${id}, ${wat}: ${uit.split('\n').filter((r) => /FOUT|GOED/.test(r)).slice(0, 3).join(' / ')}`);
}
function puzzel(wat, verander, hoort) {
  const a = lees('proef2'); verander(a); let r; try { r = toets(a, { stil: true, alles: true }); } catch (e) { r = { fouten: [e.message], dood: [] }; }
  klopt(hoort ? r.fouten.some((f) => f.includes(hoort)) : !r.fouten.length && !r.dood.length, `puzzel, ${wat}: ${r.fouten.slice(0, 2).join(' / ') || 'geen fout'}`);
}
// Het hele spel met harde koppelingen, zodat het niets kost; wat een proef verandert wordt eerst losgemaakt.
const spel = path.join(werk, 'spel'), SPEL = path.join(HIER, '../../spel');
execFileSync('cp', ['-rl', ...fs.readdirSync(SPEL).filter((f) => f !== '.godot').map((f) => path.join(SPEL, f)), (fs.mkdirSync(spel), spel)]);
/** `anders` = {bestand: tekst => nieuwe tekst} (een bestand dat er niet is begint leeg). */
function pakket(wat, anders, hoort) {
  const was = Object.keys(anders).map((f) => { const p = path.join(spel, f), t = fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : null; fs.rmSync(p, { force: true }); fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, anders[f](t || '')); return [p, t]; });
  let uit = ''; try { uit = execFileSync('node', [path.join(HIER, 'toets_pakketten.mjs'), '--spel', spel], { encoding: 'utf8', stdio: 'pipe' }); } catch (e) { uit = e.stdout; }
  klopt(hoort ? uit.split('\n').some((r) => r.startsWith('FOUT') && r.includes(hoort)) : uit.includes('PAKKETTEN GOED'), `pakketten, ${wat}: ${uit.split('\n').filter((r) => /FOUT|GOED/.test(r)).slice(0, 3).join(' / ')}`);
  for (const [p, t] of was) if (t === null) fs.rmSync(p); else fs.writeFileSync(p, t);
}
const erbij = (r) => (t) => `${t}\n${r}\n`, lijst = (f) => (t) => { const l = JSON.parse(t); f(l); return JSON.stringify(l); };
const hub = (a) => a.gesprekken.bol.knopen.hub, zin = (t) => ['x_1', 'komma', 'neutraal', t];
try {
  inhoud('aflevering1', 'zoals hij is', () => {});
  inhoud('proef2', 'zoals hij is', () => {});
  inhoud('aflevering1', 'dal mag', (a) => a.gesprekken.tjilp.knopen.weer.dan = [['dal', 'lid', 'ja']]);
  inhoud('aflevering1', 'kleed', (a) => a.gesprekken.tjilp.knopen.weer.dan = [['kleed', 'pet']], 'onbekend gevolg kleed');
  inhoud('aflevering1', 'als', (a) => a.gesprekken.tjilp.knopen.weer.dan = [['als', 'regel1', [['hint']]]], 'formaat 2');
  inhoud('aflevering1', 'een voorwaarde', (a) => a.wonen[0].als = ['klaar', 'aflevering1'], 'formaat 2');
  inhoud('aflevering1', 'een sleutel', (a) => a.wereld.tijd = [{ jaar: 'herfst' }], 'formaat 2');
  inhoud('proef2', 'een dalnaam', (a) => hub(a).dan = [['dal', 'kluer', 'roze']], 'dal kluer');
  inhoud('proef2', 'een dalwaarde', (a) => hub(a).dan = [['dal', 'wagon.2', 'schoen']], 'kent de waarde schoen niet');
  inhoud('proef2', 'een naam die er niet is', (a) => hub(a).zeg = [zin('Dag {pan}!')], '{pan} staat niet in dal.json');
  inhoud('proef2', 'een zin die met EEN naam te lang is', (a) => hub(a).kies[0].zin[1] = 'Mag {wagon} een tijdje bij mij blijven staan?', 'De Dappere Laars');
  inhoud('proef2', 'twee namen in een kindzin', (a) => hub(a).kies[0].zin[1] = 'Is {wagon} wel {kleur}?', 'hoogstens een naam');
  inhoud('proef2', 'kaartjes die met een naam op elkaar lijken', (a) => { hub(a).kies[0].zin[1] = 'Rijdt De Stille Sok?'; delete hub(a).kies[0].als; hub(a).kies[1].zin[1] = 'Is dat dan {wagon}?'; }, 'De Stille Sok');
  inhoud('proef2', 'per zonder alle waarden', (a) => hub(a).zeg = [{ per: 'dal.kleur', goud: [zin('Goud.')] }], 'mist de waarde rood');
  inhoud('proef2', 'per over de dader zonder anders', (a) => hub(a).zeg = [{ per: 'dal.dader', knol: [], bol: [], dommel: [] }], 'niets gekozen');
  inhoud('proef2', 'een echo die niet klopt', (a) => a.gesprekken.knol.knopen.hub.kies[1].zeg[0][3] = 'Brood!', 'echo');
  inhoud('proef2', 'per_regel te kort', (a) => a.leesdingen.broodrijm_goed.per_regel.pop(), 'per_regel heeft 1');
  inhoud('proef2', 'nadert: meer stappen dan er zijn', (a) => { a.leesdingen.brief.nadert.tot = 9; }, 'past niet in 4 stappen');
  inhoud('proef2', 'een steenrij met vier woorden', (a) => { a.leesdingen.natbord.soort = 'steenrij'; }, 'drie woorden per regel');
  inhoud('proef2', 'een rijm van vier regels op een bord', (a) => { const l = a.leesdingen.natbord; l.regels = [...l.regels, ...l.regels]; }, 'hoogstens drie regels');
  inhoud('proef2', 'een grapje dat uit is als een vlag die niet kan', (a) => { a.wereld.grapjes['markt/luik'].uit = ['lot', 'plek_steen', 'maan']; }, 'kent maan niet');
  inhoud('proef2', 'dracht die naar zichzelf kijkt', (a) => { a.dracht[0].als = ['draagt', 'dons', 'pan']; }, 'kijkt naar wat een bewoner draagt');
  inhoud('proef2', 'een foto van iets anders', (a) => a.aankomst[0].dan.push(['foto', 1, 'zee']), '"foto", nr, "lucht"');
  inhoud('proef2', 'een vlag per regel', (a) => a.leesdingen.broodrijm_goed.per_regel[0].push(['zet', 'x']), 'gevolg zet mag hier niet');
  inhoud('proef2', 'een spel dat er niet is', (a) => hub(a).dan = [['speel', 'lijn']], 'spel lijn bestaat niet');
  inhoud('proef2', 'een gesprekje met wie er nooit is', (a) => a.gesprekjes[0].wie = ['knol', 'flap'], 'staan nooit samen');
  inhoud('proef2', 'een jaargetijde', (a) => a.wereld.tijd[3].jaar = 'zomer2', 'jaar zomer2');
  inhoud('proef2', 'toon van een ding dat er niet is', (a) => a.na_lezen[0].dan = [['toon', 'markt/boom', [{ hop: 1 }]]], 'toon markt/boom');
  inhoud('proef2', 'een ding uit erbij', (a) => a.na_lezen[0].dan = [['toon', 'markt/grote_taart', [{ hop: 1 }]]]);
  inhoud('proef2', 'een toestand zonder plaat', (a) => a.toestanden.push({ ding: 'markt/put', beeld: 'put_op_zijn_kop' }), 'mist de plaat put_op_zijn_kop');
  inhoud('proef2', 'een toestand die iets weghaalt', (a) => a.toestanden.push({ ding: 'markt/put', beeld: '', als: 'kar_los' }));
  inhoud('proef2', 'iets dat een bewoner niet op kan', (a) => a.dracht.push({ figuur: 'bol', stuk: 'zwembroek' }), 'zwembroek kan een bewoner niet dragen');
  inhoud('proef2', 'een kledingstuk', (a) => hub(a).dan = [['kleed', 'zwembroek']], 'kledingstuk zwembroek');
  inhoud('proef2', 'een knoop die `vol` heet, en `als` in de gegevens van een speelvorm', (a) => { a.gesprekken.bol.knopen.vol = { zeg: [['p2_bol_vol_1', 'bol', 'blij', 'Mijn buik is vol.']], naar: 'einde' }; hub(a).kies[0].naar = 'vol'; a.spelen.kar_los.in.doet = [{ als: ['kort'] }]; });
  inhoud('proef2', 'een loting in de gegevens van een speelvorm', (a) => { a.spelen.kar_los.in.doet = [{ mits: ['lot', 'kwijt', 'nu'] }]; }, 'loting kwijt');
  inhoud('proef2', 'schud in ms', (a) => a.na_lezen[0].dan = [['toon', 'markt/put', [{ schud: 300 }]]], 'kunstpixels');
  inhoud('proef2', 'motor 3', (a) => a.motor = 3, 'motor');
  // het niveau van een verhaal
  const lang_ = 'Weet jij waarom de bakker vandaag zo vroeg naar huis is?';
  inhoud('proef2', 'een lange kindzin op E4', (a) => { hub(a).kies[0].zin[1] = lang_; }, '11 woorden');
  inhoud('proef2', '... en op B5', (a) => { a.niveau = 'B5'; hub(a).kies[0].zin[1] = lang_; });
  inhoud('proef2', 'een cadeau op M5', (a) => { a.niveau = 'M5'; hub(a).kies[0].zin[1] = 'Wat een mooi cadeau heb jij daar!'; }, 'eau (pas vanaf E5)');
  inhoud('proef2', '... en op E5', (a) => { a.niveau = 'E5'; hub(a).kies[0].zin[1] = 'Wat een mooi cadeau heb jij daar!'; });
  inhoud('proef2', 'een niveau dat er niet is', (a) => { a.niveau = 'M9'; }, 'niveau M9');
  inhoud('aflevering1', 'een niveau in formaat 1', (a) => { a.niveau = 'M5'; }, 'niveau is van formaat 2');
  inhoud('proef2', 'een vaste zin blijft E4', (a) => { a.niveau = 'E5'; a.vast.weiger = [['x_v', 'komma', 'neutraal', 'Dat is een cadeau voor de baby van de politie.']]; }, 'pas vanaf');
  inhoud('proef2', 'een brief van zes regels op M5', (a) => { a.niveau = 'M5'; const l = a.leesdingen.natbord; l.regels = [1, 2, 3, 4, 5, 6].map((n) => [`x_r${n}`, `Dit is regel ${['een', 'twee', 'drie', 'vier', 'vijf', 'zes'][n - 1]} van de brief.`]); delete l.per_regel; delete a.lied; });
  inhoud('proef2', '... en op E4', (a) => { const l = a.leesdingen.natbord; l.regels = [1, 2, 3, 4, 5, 6].map((n) => [`x_r${n}`, `Dit is regel ${['een', 'twee', 'drie', 'vier', 'vijf', 'zes'][n - 1]} van de brief.`]); delete l.per_regel; delete a.lied; }, 'hoogstens drie regels');
  puzzel('zoals hij is', () => {});
  klopt(lotingen(lees('proef2')).length === 8 && lotingen(lees('proef2')).every((l) => 'dal.dader' in l), 'een dalwaarde in een puzzel is een loting');
  puzzel('een dalwaarde van nu', (a) => a.wonen.find((w) => w.figuur === 'bol').als = ['en', ['niet', 'brood_op'], ['dal', 'kleur', 'goud']], 'dat verandert hier');
  klopt((() => { const a = lees('proef2'), n = toets(a, { stil: true }).gerekend; a.lotingen.push({ id: 'praat', uit: ['a', 'b', 'c'] }); hub(a).zeg = [{ per: 'praat', a: [], b: [], c: [] }]; return toets(a, { stil: true }).gerekend === n; })(), 'een loting die alleen bepaalt wat iemand zegt wordt niet apart doorgerekend');
  puzzel('kleren in een puzzel', (a) => a.dingen['markt/kar'].doe[0].als = ['draagt', 'speler', 'pet'], 'mag niet in iets waar een puzzel van afhangt');
  puzzel('uitkomsten die verschillen', (a) => a.spelen.kar_los.uit.scheef.shift(), 'niet hetzelfde');
  puzzel('na_lezen dat iets doet', (a) => a.na_lezen[0].dan.push(['zet', 'kar_los']), 'na_lezen');
  puzzel('een aankomst die eens iets doet', (a) => { a.aankomst.push({ plek: 'markt', als: 'brood_op', dan: [['zet', 'kar_los']] }); a.dingen['markt/kar'].doe[0].dan = [['hint']]; });
  puzzel('een aankomst die maar eens komt en af te breken is', (a) => { a.aankomst.push({ plek: 'markt', eens: true, als: 'brood_op', dan: [['lees', 'brief'], ['zet', 'kar_los']] }); a.dingen['markt/kar'].doe[0].dan = [['hint']]; }, 'lopen vast');
  puzzel('als: een kant die niets geeft', (a) => { const k = a.gesprekken.bol.knopen.lepel; k.dan = [['neem', 'lepel'], ['zet', 'op'], ['als', 'rijm_goed', [['zet', 'bol_roert']]]]; for (const f of ['knol', 'flap']) { const c = a.gesprekken[f].knopen.hub.kies[0]; c.als = ['en', c.als, ['niet', 'op']]; } }, 'lopen vast');
  puzzel('weglopen uit een speelvorm voor de vlag', (a) => { a.dingen['markt/kar'].doe[0].dan = [['zet', 'duwde'], ['speel', 'kar_los']]; a.dingen['markt/kar'].doe[0].als = ['en', 'brood_op', ['niet', 'duwde']]; }, 'lopen vast');

  pakket('zoals het is', {});
  pakket('het eerste pakket leest een speelvorm in', { 'kern/verhaal.gd': erbij('const S := preload("res://schermen/slee/slee.gd")') }, 'kern/verhaal.gd zit in het eerste pakket en wijst naar schermen/slee/slee.gd');
  pakket('in commentaar mag dat, en een # in een tekst is geen commentaar', { 'kern/verhaal.gd': erbij('const K := "#fff"   # zie res://schermen/slee/slee.gd') });
  pakket('na een # in een tekst telt het weer', { 'kern/verhaal.gd': erbij('var k := ["#fff", load("res://schermen/slapers/slapers.tscn")]') }, 'wijst naar schermen/slapers/slapers.tscn');
  pakket('een half pad telt ook', { 'kern/verhaal.gd': erbij('func x(n: String) -> Variant: return load("res://schermen/slee/%s.gd" % n)') }, 'kern/verhaal.gd zit in het eerste pakket en wijst naar schermen/slee/');
  pakket('en gegevens uit die map', { 'kern/verhaal.gd': erbij('const Z := "res://schermen/race/zinnen.json"') }, 'wijst naar schermen/race/zinnen.json');
  pakket('maar los.json zit in het eerste pakket', { 'kern/verhaal.gd': erbij('const Z := "res://schermen/race/los.json"') });
  pakket('een class_name in een pakket', { 'schermen/slee/regels.gd': erbij('class_name SleeRegels') }, 'heeft een class_name (SleeRegels)');
  pakket('en die naam als type', { 'schermen/slee/regels.gd': erbij('class_name SleeRegels'), 'kern/verhaal.gd': erbij('func x(s: SleeRegels) -> void: pass') }, 'wijst naar schermen/slee/regels.gd');
  pakket('een script dat verhuisd is', { 'schermen/slapers/slapers.gd': erbij('const S := preload("res://schermen/slapers/spul.gd")') }, 'wijst naar schermen/slapers/spul.gd, en dat is er niet');
  pakket('een vorm leent van een ander verhaal', { 'schermen/slapers/slapers.gd': erbij('const S := preload("res://schermen/slee/wagen.gd")') }, 'schermen/slapers/slapers.gd zit in p-afl4 en wijst naar schermen/slee/wagen.gd');
  pakket('een vorm leent van een los spelletje: dat is er dan ook', { 'schermen/slapers/slapers.gd': erbij('const S := preload("res://schermen/letterbord/bord.gd")') });
  pakket('andersom niet, want dat speelt ook zonder verhaal', { 'schermen/letterbord/bord.gd': erbij('const S := preload("res://schermen/slapers/zinbord.gd")') }, 'wijst naar schermen/slapers/zinbord.gd');
  pakket('een speelvorm zonder regel', { 'pakketten.json': lijst((l) => { delete l.vormen.slee; }) }, 'slee is een speelvorm en staat niet onder "vormen"');
  pakket('een vorm in een verkeerd pakket', { 'pakketten.json': lijst((l) => { l.vormen.slee.pakket = 'p-afl4'; }) }, 'een slee) zit in p-afl4');
  pakket('een vorm die een verhaal leent', { 'verhaal/aflevering4/aflevering.json': lijst((a) => { a.spelen.x = { ...Object.values(a.spelen)[0], vorm: 'praatlijn' }; }) }, 'een praatlijn) zit in p-afl2');
  pakket('een nieuwe speelvorm is een regel', { 'schermen/nieuw/nieuw.gd': () => 'extends Speelvorm\nconst R := preload("res://schermen/nieuw/regels.gd")\n', 'schermen/nieuw/regels.gd': () => 'extends RefCounted\n', 'pakketten.json': lijst((l) => { l.vormen.nieuw = { pakket: 'p-afl6' }; }) });
} finally { fs.rmSync(werk, { recursive: true, force: true }); }
console.log(`toetsen: ${n - mis} van ${n} goed`);
process.exit(mis ? 1 : 0);
