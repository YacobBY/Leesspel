// SPDX-License-Identifier: GPL-3.0-or-later
// Hoort bij erbij5.sh.  node keur.mjs json <map met alles.json> <doel>   maakt erbij5.json: per plek wat er bij komt (MOTOR.md 7.1): "dal" = dal.json, "afl5" = wereld.erbij
//                       node keur.mjs plek <plek> <klad> <kunst>          keurt de plek met alles erbij (kern/keur.mjs en kern/kijkvel.gd)
//                       node keur.mjs bloesem <kopie van kunst>           geeft de bloesem daar vreemde kleuren
import { readFileSync, writeFileSync, mkdirSync, copyFileSync, rmSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
const [wat, a, b, c] = process.argv.slice(2);
const lees = (f) => JSON.parse(readFileSync(f, 'utf8'));
const vak = (o) => Object.fromEntries(Object.entries(o).filter(([, w]) => (Array.isArray(w) ? w.length : w && Object.keys(w).length)));
const ding = ({ grond, vlak, als, wanneer, vul, ...q }) => ({ ...q, ...(vul ? { plaat: vul, beeld: [vul] } : {}), vlak, ...((wanneer ?? als) ? { als: wanneer ?? als } : {}) });

if (wat === 'json') {
  const uit = { dal: {}, afl5: {} };
  for (const [plek, q] of Object.entries(lees(`${a}/alles.json`)).sort()) {
    const g = q.gegevens, blijft = Object.fromEntries(q.dingen.map((x) => [x.id, x.atlas === 'dal5' || (g.blijft ?? []).includes(x.id)]));
    const vlak = (x) => x.vlak ?? q.dingen.find((y) => y.id === x.ding)?.vlak;
    for (const soort of ['dal', 'afl5']) {
      const d = soort === 'dal', van = d ? { van: 5 } : {}, mijn = (id) => (blijft[id] ?? false) === d, w = q.dingen.filter((x) => mijn(x.id));
      const r = vak({
        weg: d ? [] : q.weg, dingen: w.map((x) => ({ ...van, ...ding(x) })),
        blok: w.filter((x) => (g.blok_ook ?? []).includes(x.id)).map((x) => x.grond).concat(d ? [] : g.blok ?? []),
        staan: d ? {} : g.staan, uitgangen: d ? [] : g.uitgangen, verstop: d ? [] : g.verstop,
        grapjes: (g.grapjes ?? []).filter((x) => mijn(x.ding ?? x.id)).map((x) => ({ ...van, ...x, atlas: d ? 'dal5' : 'afl5', ...(vlak(x) ? { vlak: vlak(x) } : {}) })),
        toestanden: d ? {} : g.toestanden,
      });
      if (Object.keys(r).length) uit[soort][plek] = r;
    }
  }
  const regel = (o) => '{\n' + Object.entries(o).map(([p, q]) => `  ${JSON.stringify(p)}: {\n` + Object.entries(q).map(([k, w]) => `   ${JSON.stringify(k)}: ` + (['dingen', 'grapjes'].includes(k) ? '[\n' + w.map((x) => '    ' + JSON.stringify(x)).join(',\n') + ']' : JSON.stringify(w))).join(',\n') + '}').join(',\n') + '}';
  const t = `{"dal": ${regel(uit.dal)},\n "afl5": ${regel(uit.afl5)}}\n`;
  JSON.parse(t);
  writeFileSync(`${b}.nieuw`, t); copyFileSync(`${b}.nieuw`, b); rmSync(`${b}.nieuw`);
  if (/null|"als":true/.test(t)) { console.log('erbij5.json: FOUT, er mist een blok of een als'); process.exit(1); }
} else if (wat === 'bloesem') {
  const anders = (r) => r.replace(/#([0-9A-F]{2})([0-9A-F]{2})([0-9A-F]{2})/g, (_, x, y, z) => `#${z}${(parseInt(y, 16) >> 1).toString(16).padStart(2, '0')}${x}`);
  for (const [f, namen] of [['kern/jaargetijde.gd', ['WITBLOEI', 'ROZEBLOEI']], ['kern/palet.gd', ['BLOESEM']]]) {
    const t = readFileSync(`${a}/${f}`, 'utf8').split('\n').map((r) => (namen.some((n) => r.startsWith(`const ${n} `)) ? anders(r) : r)).join('\n');
    writeFileSync(`${a}/${f}`, t);
  }
} else {
  const plek = a, map = `${b}/samen/${plek}`, vel = `${b}/samen/${plek}-vel.png`;
  mkdirSync(map, { recursive: true });
  const env = { ...process.env, XDG_DATA_HOME: b, XDG_CONFIG_HOME: b, XDG_CACHE_HOME: b };
  const godot = (s, ...x) => spawnSync(process.env.GODOT ?? 'godot', ['--headless', '--path', c, '--script', s, '--', ...x], { encoding: 'utf8', env, timeout: 120000 });
  for (const r of [godot('res://erbij5/vel.gd', plek, `${b}/uit`, map, '--samen'), godot('res://kern/kijkvel.gd', map, vel)]) {
    const t = r.stdout + r.stderr;
    for (const x of t.split('\n')) if (x.startsWith('MELDING')) console.log('  ' + x);
    if (!/^KLAAR/m.test(t) || /SCRIPT ERROR|^ERROR/m.test(t)) { console.log(`${plek}: FOUT\n${t.slice(0, 2500)}`); process.exit(1); }
  }
  copyFileSync(vel, `${process.env.VEL}/${plek}-vel.png`);
  const r = spawnSync('node', [`${c}/kern/keur.mjs`, map, `${c}/plekken/${plek}`, `${process.env.WORTEL}/spel/plekken`, vel.replace('.png', '.txt')], { encoding: 'utf8' });
  process.stdout.write(r.stdout + r.stderr);
  process.exit(r.status);
}
