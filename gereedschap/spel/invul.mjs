// SPDX-License-Identifier: GPL-3.0-or-later
// Zelfgekozen namen in zinnen ("{wagon} vertrekt nooit."), precies zoals kern/dal.gd ze invult. Voor de toetsen, de automatische speler en de schrijver.
//   const dal = leesDal(afleveringPad)                        spel/verhaal/dal.json, naast de map van de aflevering (of die van het spel zelf)
//   vul('{wagon} rijdt.', dal, {wagon: 'stille_sok'})         'De Stille Sok rijdt.'; wat niet gekozen is krijgt het gewone geval
//   varianten('{wagon} rijdt.', dal)                          alle negen: [{tekst, keuze: {wagon: 'dappere_slak'}}, ...]; zonder naam: alleen de zin zelf
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HIER = path.dirname(fileURLToPath(import.meta.url));
export function leesDal(afleveringPad = '') {
  for (const p of [afleveringPad && path.join(path.dirname(String(afleveringPad)), '../dal.json'), path.join(HIER, '../../spel/verhaal/dal.json')]) if (p && fs.existsSync(p)) return JSON.parse(fs.readFileSync(p, 'utf8'));
  return { waarden: {} };
}
const NAAM = /\{(\w+)(?:\.(\d))?(#)?\}/g;
/** De namen in een tekst, zonder deel erachter: ['wagon']. */
export const namenIn = (t) => [...new Set([...t.matchAll(NAAM)].map((m) => m[1]))];
/** Alles wat `naam` (of een deel, 'wagon.2') kan zijn, het gewone geval erbij; '' = niets gekozen (alleen dader en lid). null = die naam is er niet. */
export function waarden(dal, naam) {
  const [n, deel] = naam.split('.'), d = dal.waarden[n];
  if (!d || (deel && !d.delen?.[deel - 1])) return null;
  if (deel) return Object.keys(d.delen[deel - 1]);
  if (d.delen) return d.delen.map((x) => Object.keys(x)).reduce((x, y) => x.flatMap((p) => y.map((q) => `${p}_${q}`)));
  return d.uit ? [...new Set([...d.uit, d.gewoon])] : [d.gewoon];
}
function tekstVan(dal, naam, deel, hek, w) {
  const d = dal.waarden[naam], delen = String(w).split('_');
  if (deel) return hek ? delen[deel - 1] : d.delen[deel - 1][delen[deel - 1]];
  if (hek || !w) return w;
  if (d.delen) return delen.reduce((t, x, i) => t.replace(`{${i + 1}}`, d.delen[i][x]), d.tekst || delen.map((_, i) => `{${i + 1}}`).join(' '));
  return d.tekst?.[w] ?? w;
}
export function vul(t, dal, keuze = {}) {
  return t.replace(NAAM, (alles, n, deel, hek) => (dal.waarden[n] && (!deel || dal.waarden[n].delen?.[deel - 1]) ? tekstVan(dal, n, deel, hek, keuze[n] ?? dal.waarden[n].gewoon) : alles));
}
export function varianten(t, dal) {
  let uit = [{}];
  for (const n of namenIn(t)) uit = uit.flatMap((k) => (waarden(dal, n) || []).map((w) => ({ ...k, [n]: w })));
  return uit.map((keuze) => ({ tekst: vul(t, dal, keuze), keuze }));
}
/** Wat een bewoner op kan hebben (schermen/wereld/dracht.gd): een plaat `dracht/<stuk>` in beeld/slaap, gemeen, dal of het vel van een aflevering, of een reeks in beeld/dal_dracht. */
export function drachtstukken(beeld) {
  const namen = (f) => (fs.existsSync(`${beeld}/${f}.json`) ? Object.keys(JSON.parse(fs.readFileSync(`${beeld}/${f}.json`, 'utf8')).platen) : []);
  return new Set([...namen('dal_dracht').map((n) => n.split('/')[0]), ...['slaap', 'gemeen', 'dal', ...[2, 3, 4, 5, 6].map((n) => `afl${n}`)].flatMap(namen).filter((n) => n.startsWith('dracht/')).map((n) => n.slice(7).split(/[#@]/)[0])]);
}
