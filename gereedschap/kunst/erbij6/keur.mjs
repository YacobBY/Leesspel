// SPDX-License-Identifier: GPL-3.0-or-later
// Hoort bij erbij6.sh.  node keur.mjs json <uit> <spel> <doel>                          maakt erbij.json: per plek wat er bij komt, in het formaat van MOTOR.md 7.1
//                       node keur.mjs plek <plek> <uit> <spel> <klad> <kunst> <vellen>   keurt de plek met alles erbij, met kern/keur.mjs en kern/kijkvel.gd
// GOED betekent: vloer, zicht, lopen, uitgangen, grapjes en zinnen kloppen, en staplekken die samen bezet zijn liggen ver genoeg uit elkaar (gegevens().samen).
import { readFileSync, writeFileSync, mkdirSync, copyFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
const [wat, a, b, c, d, e, f] = process.argv.slice(2);
const lees = (q) => JSON.parse(readFileSync(q, 'utf8'));
const vak = (o) => Object.fromEntries(Object.entries(o).filter(([, w]) => (Array.isArray(w) ? w.length : w && Object.keys(w).length)));
const ding = ({ grond, vlak, als, wanneer, ...q }) => ({ ...q, ...(vlak ? { vlak } : {}), ...((wanneer ?? als) ? { als: wanneer ?? als } : {}) });

if (wat === 'json') {
  const alles = lees(`${a}/alles.json`), uit = { dal6: {}, afl6: {} }, beelden = {};
  for (const [plek, q] of Object.entries(alles).sort()) {
    const g = q.gegevens, dal = new Set(q.dingen.filter((x) => x.atlas === 'dal6').map((x) => x.id));
    for (const soort of ['dal6', 'afl6']) {
      const mijn = (x) => dal.has(x.ding ?? x.id) === (soort === 'dal6'), nu = soort === 'afl6';
      const r = vak({
        weg: nu ? q.weg : [], dingen: q.dingen.filter((x) => mijn(x)).map(ding),
        blok: q.dingen.filter((x) => mijn(x) && (g.blok_ook ?? []).includes(x.id)).map((x) => x.grond).concat(nu ? g.blok ?? [] : []),
        staan: nu ? g.staan : {}, uitgangen: nu ? g.uitgangen : [], verstop: nu ? g.verstop : [],
        toestanden: nu ? g.toestanden : {}, grapjes: (g.grapjes ?? []).filter(mijn).map(({ vlak, ...x }) => { const v = vlak ?? q.dingen.find((y) => y.id === x.ding)?.vlak; return v ? { ...x, vlak: v } : x; }),
      });
      if (Object.keys(r).length) uit[soort][plek] = r;
    }
    if (Object.keys(q.beelden).length) beelden[plek] = q.beelden;
  }
  const regel = (o) => '{\n' + Object.entries(o).map(([p, q]) => `  ${JSON.stringify(p)}: {\n` + Object.entries(q).map(([k, w]) => `   ${JSON.stringify(k)}: ` + (['dingen', 'grapjes'].includes(k) ? '[\n' + w.map((x) => '    ' + JSON.stringify(x)).join(',\n') + ']' : JSON.stringify(w))).join(',\n') + '}').join(',\n') + '}';
  writeFileSync(c, `{"dal": ${regel(uit.dal6)},\n "afl6": ${regel(uit.afl6)},\n "beelden": ${regel(beelden)}}\n`);
  if (/null|"als":true/.test(readFileSync(c, 'utf8'))) { console.log('erbij.json: FOUT, er mist een blok of een als'); process.exit(1); }
} else {
  const plek = a, map = `${d}/samen/${plek}`, vel = `${d}/samen/${plek}-vel.png`;
  mkdirSync(map, { recursive: true });
  const env = { ...process.env, XDG_DATA_HOME: d, XDG_CONFIG_HOME: d, XDG_CACHE_HOME: d };
  const godot = (s, ...x) => spawnSync(process.env.GODOT ?? 'godot', ['--headless', '--path', e, '--script', s, '--', ...x], { encoding: 'utf8', env, timeout: 120000 });
  for (const r of [godot('res://erbij6/vel.gd', plek, b, map, '--samen'), godot('res://kern/kijkvel.gd', map, vel)]) {
    const t = r.stdout + r.stderr;
    for (const x of t.split('\n')) if (x.startsWith('MELDING')) console.log('  ' + x);
    if (!/^KLAAR/m.test(t) || /SCRIPT ERROR|^ERROR/m.test(t)) { console.log(`${plek}: FOUT\n${t.slice(0, 2500)}`); process.exit(1); }
  }
  copyFileSync(vel, `${f}/${plek}-vel.png`);
  const g = lees(`${b}/alles.json`)[plek].gegevens, j = lees(`${map}/plek.json`), zicht = readFileSync(vel.replace('.png', '.txt'), 'utf8');
  let mis = 0;
  const fout = (t) => { mis++; console.log(`  FOUT    ${t}`); };
  // staplekken die nooit tegelijk bezet zijn (wissel): kern/keur.mjs slaat ze over, dus hier vloer, zicht en afstand tot wie er dan wel staat
  const wis = g.wissel ?? [], px = (s) => [j.oorsprong[0] + (s[0] - s[1]) * 2, j.oorsprong[1] + s[0] + s[1]];
  const inVloer = (x, z) => { let i_ = false; for (let i = 0, k = j.vloer.length - 1; i < j.vloer.length; k = i++) { const [ax, az] = j.vloer[i], [bx, bz] = j.vloer[k]; if ((az > z) !== (bz > z) && x < ((bx - ax) * (z - az)) / (bz - az) + ax) i_ = !i_; } return i_; };
  for (const n of wis) {
    const s = j.staan[n];
    if (!inVloer(s[0], s[1])) fout(`staplek ${n} ligt buiten de vloer`);
    for (const [x0, z0, x1, z1] of j.blok) if (s[0] > x0 - 3 && s[0] < x1 + 3 && s[1] > z0 - 3 && s[1] < z1 + 3) fout(`staplek ${n} (${s}) ligt tegen een voorwerp [${[x0, z0, x1, z1]}]`);
    const m = zicht.match(new RegExp(`^bedekt ${n} (\\S+) (\\S+)`, 'm'));
    if (m && +m[1] > 0.15) fout(`staplek ${n}: ${Math.round(m[1] * 100)} % van een dier zit achter ${m[2]}`);
    const [x, y] = px(s);
    if (x < 24 || x > j.maat[0] - 24 || y < 44 || y > j.maat[1] - 6) fout(`staplek ${n}: een dier valt daar deels buiten beeld (${x}, ${y})`);
  }
  for (const rij of g.samen ?? []) for (let i = 0; i < rij.length; i++) for (let k = i + 1; k < rij.length; k++) {
    const [p, q] = [rij[i], rij[k]], af = Math.hypot(j.staan[p][0] - j.staan[q][0], j.staan[p][1] - j.staan[q][1]), nodig = [p, q].includes('maatje') ? 20 : 27;
    if (Math.round(af) < nodig) fout(`${p} en ${q} staan samen in beeld, ${af.toFixed(0)} voxels uit elkaar; het moeten er ${nodig} zijn`);
  }
  const r = spawnSync('node', [`${e}/kern/keur.mjs`, map, `${e}/plekken/${plek}`, `${c}/plekken`, vel.replace('.png', '.txt')], { encoding: 'utf8' });
  process.stdout.write(r.stdout + r.stderr);
  if (mis) console.log(`${plek}: AFGEKEURD, ${mis} fout(en) met de staplekken van aflevering 6`);
  process.exit(r.status || (mis ? 1 : 0));
}
