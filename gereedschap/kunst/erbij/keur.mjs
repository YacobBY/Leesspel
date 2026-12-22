// SPDX-License-Identifier: GPL-3.0-or-later
// Hoort bij erbij.sh.  node keur.mjs json <uit> <spel> <doel>   maakt erbij.json: per plek wat er bij komt, in het formaat van MOTOR.md 7.1
//                      node keur.mjs plek <plek> <uit> <spel> <klad> <kunst>   keurt de plek met alles erbij, met kern/keur.mjs en kern/kijkvel.gd
import { readFileSync, writeFileSync, mkdirSync, existsSync, copyFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
const [wat, a, b, c, d, e] = process.argv.slice(2);
const lees = (f) => JSON.parse(readFileSync(f, 'utf8'));
const vak = (o) => Object.fromEntries(Object.entries(o).filter(([, w]) => (Array.isArray(w) ? w.length : w && Object.keys(w).length)));
const ding = ({ grond, vlak, als, wanneer, ...q }) => ({ ...q, vlak, ...((wanneer ?? als) ? { als: wanneer ?? als } : {}) });

if (wat === 'json') {
  const alles = lees(`${a}/alles.json`), uit = { dal: {}, afl2: {} };
  for (const [plek, q] of Object.entries(alles).sort()) {
    const g = q.gegevens, waar = Object.fromEntries(q.dingen.map((x) => [x.id, x.atlas])), blijft = (x) => (waar[x.ding ?? x.id ?? x] || 'dal') === 'dal' && (x.ding ?? x) in waar;
    for (const soort of ['dal', 'afl2']) {
      const mijn = (x) => blijft(x) === (soort === 'dal');
      const r = vak({
        weg: soort === 'afl2' ? q.weg : [], dingen: q.dingen.filter((x) => (x.atlas || 'dal') === soort).map(ding),
        blok: q.dingen.filter((x) => x.atlas === soort && (g.blok_ook ?? []).includes(x.id)).map((x) => x.grond).concat(soort === 'afl2' ? g.blok ?? [] : []),
        staan: soort === 'afl2' ? g.staan : {}, uitgangen: soort === 'afl2' ? g.uitgangen : [], verstop: soort === 'afl2' ? g.verstop : [],
        grapjes: (g.grapjes ?? []).filter(mijn).map((x) => ({ ...x, vlak: x.vlak ?? q.dingen.find((y) => y.id === x.ding)?.vlak })).map(({ vlak, ...x }) => (vlak ? { ...x, vlak } : x)),
      });
      if (Object.keys(r).length) uit[soort][plek] = r;
    }
  }
  const regel = (o) => '{\n' + Object.entries(o).map(([p, q]) => `  ${JSON.stringify(p)}: {\n` + Object.entries(q).map(([k, w]) => `   ${JSON.stringify(k)}: ` + (['dingen', 'grapjes'].includes(k) ? '[\n' + w.map((x) => '    ' + JSON.stringify(x)).join(',\n') + ']' : JSON.stringify(w))).join(',\n') + '}').join(',\n') + '}';
  writeFileSync(c, `{"dal": ${regel(uit.dal)},\n "afl2": ${regel(uit.afl2)}}\n`);
  JSON.parse(readFileSync(c, 'utf8'));
  if (/null|"als":true/.test(readFileSync(c, 'utf8'))) { console.log('erbij.json: FOUT, er mist een blok of een als'); process.exit(1); }
} else {
  const plek = a, map = `${d}/samen/${plek}`, vel = `${d}/samen/${plek}-vel.png`;
  mkdirSync(map, { recursive: true });
  const env = { ...process.env, XDG_DATA_HOME: d, XDG_CONFIG_HOME: d, XDG_CACHE_HOME: d };
  const godot = (s, ...x) => spawnSync(process.env.GODOT ?? 'godot', ['--headless', '--path', e, '--script', s, '--', ...x], { encoding: 'utf8', env, timeout: 120000 });
  for (const r of [godot('res://erbij/vel.gd', plek, b, map, '--samen'), godot('res://kern/kijkvel.gd', map, vel)]) {
    const t = r.stdout + r.stderr;
    for (const x of t.split('\n')) if (x.startsWith('MELDING')) console.log('  ' + x);
    if (!/^KLAAR/m.test(t) || /SCRIPT ERROR|^ERROR/m.test(t)) { console.log(`${plek}: FOUT\n${t.slice(0, 2500)}`); process.exit(1); }
  }
  copyFileSync(vel, `${c}/../tmp/keur/aflevering2/${plek}-vel.png`);
  const r = spawnSync('node', [`${e}/kern/keur.mjs`, map, `${e}/plekken/${plek}`, `${c}/plekken`, vel.replace('.png', '.txt')], { encoding: 'utf8' });
  process.stdout.write(r.stdout + r.stderr);
  process.exit(r.status);
}
