// SPDX-License-Identifier: GPL-3.0-or-later
// Hoort bij erbij3.sh.  node keur.mjs json <map met alles.json> <doel>   maakt erbij3.json: per plek wat er bij komt (MOTOR.md 7.1): "dal" = dal.json, "afl3" = wereld.erbij
//                       node keur.mjs plek <plek> <klad> <kunst>          keurt de plek met alles erbij (kern/keur.mjs en kern/kijkvel.gd)
import { readFileSync, writeFileSync, mkdirSync, copyFileSync, rmSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
const [wat, a, b, c] = process.argv.slice(2);
const lees = (f) => JSON.parse(readFileSync(f, 'utf8'));
const vak = (o) => Object.fromEntries(Object.entries(o).filter(([, w]) => (Array.isArray(w) ? w.length : w && Object.keys(w).length)));
// een ding krijgt zijn blok zelf mee: dat telt dan alleen zolang het er staat. `sjabloon` = de plaat hangt af van wat het kind koos ("lijf_{dier.2#}").
const ding = ({ grond, vlak, als, wanneer, sjabloon, later: _l, ...q }, ook) => ({ ...q, ...(sjabloon ? { plaat: sjabloon, beeld: [sjabloon] } : {}), vlak, ...(ook.includes(q.id) ? { blok: grond } : {}), ...((wanneer ?? als) ? { als: wanneer ?? als } : {}) });

if (wat === 'json') {
  // Wat blijft staat er twee keer in: in "afl3" met zijn vlag, en in "dal" met "van": 4 en alleen nog wat van de keuze van het kind afhangt (een vlag van
  // deze aflevering bestaat later niet meer, en zonder "van" stond het ook in aflevering 1).
  const uit = { dal: {}, afl3: {} };
  const later = (als) => { const d = JSON.stringify(als ?? '').match(/\["dal","[a-z0-9]+","[a-z]+"\]/); return d ? JSON.parse(d[0]) : undefined; };
  for (const [plek, q] of Object.entries(lees(`${a}/alles.json`)).sort()) {
    const g = q.gegevens, ook = g.blok_ook ?? [], blijft = q.dingen.filter((x) => x.atlas === 'dal3' && x.id !== `lapje_${plek}`), ids = blijft.map((x) => x.id);
    const grap = (x) => { const v = x.vlak ?? q.dingen.find((y) => y.id === x.ding)?.vlak; return v ? { ...x, vlak: v } : x; };
    uit.afl3[plek] = vak({ weg: q.weg, dingen: q.dingen.map((x) => ding(x, ook)), blok: g.blok ?? [], staan: { ...g.staan_blijft, ...g.staan }, uitgangen: g.uitgangen, verstop: g.verstop, grapjes: (g.grapjes ?? []).map(grap) });
    const d = vak({
      dingen: blijft.map((x) => { const { als, wanneer, ...r } = x; return { ...ding({ ...r, als: later(wanneer ?? als) }, ook), ...(x.later ? { plaat: x.later, beeld: [x.later] } : {}), van: 4 }; }),
      grapjes: (g.grapjes ?? []).filter((x) => ids.includes(x.ding)).map((x) => ({ ...grap(x), van: 4 })),
    });
    if (Object.keys(d).length) uit.dal[plek] = d;
  }
  const regel = (o) => '{\n' + Object.entries(o).map(([p, q]) => `  ${JSON.stringify(p)}: {\n` + Object.entries(q).map(([k, w]) => `   ${JSON.stringify(k)}: ` + (['dingen', 'grapjes'].includes(k) ? '[\n' + w.map((x) => '    ' + JSON.stringify(x)).join(',\n') + ']' : JSON.stringify(w))).join(',\n') + '}').join(',\n') + '}';
  const t = `{"dal": ${regel(uit.dal)},\n "afl3": ${regel(uit.afl3)}}\n`;
  JSON.parse(t);
  writeFileSync(`${b}.nieuw`, t); copyFileSync(`${b}.nieuw`, b); rmSync(`${b}.nieuw`);
  if (/null|"als":true/.test(t)) { console.log('erbij3.json: FOUT, er mist een blok of een als'); process.exit(1); }
} else {
  const plek = a, map = `${b}/samen/${plek}`, vel = `${b}/samen/${plek}-vel.png`;
  mkdirSync(map, { recursive: true });
  const env = { ...process.env, XDG_DATA_HOME: b, XDG_CONFIG_HOME: b, XDG_CACHE_HOME: b };
  const godot = (s, ...x) => spawnSync(process.env.GODOT ?? 'godot', ['--headless', '--path', c, '--script', s, '--', ...x], { encoding: 'utf8', env, timeout: 120000 });
  for (const r of [godot('res://erbij3/vel.gd', plek, `${b}/uit`, map, '--samen'), godot('res://kern/kijkvel.gd', map, vel)]) {
    const t = r.stdout + r.stderr;
    for (const x of t.split('\n')) if (x.startsWith('MELDING')) console.log('  ' + x);
    if (!/^KLAAR/m.test(t) || /SCRIPT ERROR|^ERROR/m.test(t)) { console.log(`${plek}: FOUT\n${t.slice(0, 2500)}`); process.exit(1); }
  }
  copyFileSync(vel, `${process.env.VEL}/${plek}-vel.png`);
  const r = spawnSync('node', [`${c}/kern/keur.mjs`, map, `${c}/plekken/${plek}`, `${process.env.WORTEL}/spel/plekken`, vel.replace('.png', '.txt')], { encoding: 'utf8' });
  process.stdout.write(r.stdout + r.stderr);
  process.exit(r.status);
}
