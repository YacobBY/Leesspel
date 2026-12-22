#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Wat mist de eigen Godot? Zet een leeg project met de gewone en met de eigen sjabloon in de browser, vraagt aan allebei wat er in zit, en vergelijkt.
//   node gereedschap/godot/vergelijk.js        na elke bouw. Schrijft weg.txt (de klassen die er niet zijn); export.sh kijkt daarin
// Noemt het spel iets dat weg is, dan staat dat er als LET OP. Een klasse is dan fout. Een lid (functie, eigenschap) kan ook van een andere klasse zijn:
// kijk na, en gebruik zo nodig `x.set("naam", ..)`.
'use strict';
const fs = require('fs'), path = require('path'), os = require('os'), { execFileSync } = require('child_process');
const { start, wacht } = require('../spel/besturing.js');
const HIER = __dirname, SPEL = path.join(HIER, '../../spel'), VERSIE = fs.readFileSync(path.join(HIER, 'sjabloon/versie.txt'), 'utf8').trim();
const VRAAG = `extends Node
func _ready() -> void:
	var u := {}
	for c in ClassDB.get_class_list():
		var l := []
		for m in ClassDB.class_get_method_list(c, true): l.append(m.name)
		for m in ClassDB.class_get_property_list(c, true): l.append(m.name)
		for m in ClassDB.class_get_signal_list(c, true): l.append(m.name)
		for m in ClassDB.class_get_integer_constant_list(c, true): l.append(m)
		u[c] = l
	JavaScriptBridge.eval("window.LIJST=" + JSON.stringify(u), true)
`;
(async () => {
  const werk = fs.mkdtempSync(path.join(os.tmpdir(), 'godot-vergelijk-')), proj = path.join(werk, 'proj');
  const lijst = {};
  try {
    fs.mkdirSync(proj);
    fs.writeFileSync(path.join(proj, 'project.godot'), 'config_version=5\n[application]\nrun/main_scene="res://a.tscn"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\nrenderer/rendering_method.web="gl_compatibility"\ntextures/vram_compression/import_etc2_astc=true\n');
    fs.writeFileSync(path.join(proj, 'a.gd'), VRAAG);
    fs.writeFileSync(path.join(proj, 'a.tscn'), '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://a.gd" id="1"]\n[node name="A" type="Node"]\nscript = ExtResource("1")\n');
    fs.writeFileSync(path.join(proj, 'export_presets.cfg'), fs.readFileSync(path.join(SPEL, 'export_presets.cfg'), 'utf8').replace(/^(html\/custom_html_shell|export_path|include_filter|exclude_filter)=.*/gm, '$1=""'));
    const eigen = path.join(werk, 'data/godot/export_templates', VERSIE);
    fs.mkdirSync(eigen, { recursive: true });
    fs.copyFileSync(path.join(HIER, 'sjabloon/web_nothreads_debug.zip'), path.join(eigen, 'web_nothreads_debug.zip'));
    const godot = (args, env = {}) => execFileSync('godot', ['--headless', '--path', proj, ...args], { stdio: 'ignore', env: { ...process.env, ...env } });
    godot(['--import']);
    for (const [naam, env] of [['gewoon', {}], ['eigen', { XDG_DATA_HOME: path.join(werk, 'data') }]]) {
      const map = path.join(werk, naam); fs.mkdirSync(map);
      godot(['--export-debug', 'Web', path.join(map, 'index.html')], env);
      const s = await start({ map, oor: 'geen', sw: false, gl: 'soft' });
      await s.page.goto(s.url);
      await s.page.waitForFunction(() => window.LIJST, null, { timeout: 60000 });
      lijst[naam] = await s.page.evaluate(() => window.LIJST);
      await Promise.race([s.sluit(), wacht(3000)]);
    }
  } finally { fs.rmSync(werk, { recursive: true, force: true }); }
  const { gewoon, eigen } = lijst, weg = Object.keys(gewoon).filter((k) => !eigen[k]).sort(), woorden = new Map();
  (function loop(m) {
    for (const n of fs.readdirSync(m)) {
      const p = path.join(m, n);
      if (n === '.godot' || n === 'tests') continue;
      if (fs.statSync(p).isDirectory()) loop(p);
      else if (/\.(gd|tscn|tres)$|^project\.godot$/.test(n)) for (const w of fs.readFileSync(p, 'utf8').replace(n.endsWith('.gd') ? /#.*/g : /$^/, '').match(/\w+/g) || []) if (!woorden.has(w)) woorden.set(w, path.relative(SPEL, p));
    }
  }(SPEL));
  fs.writeFileSync(path.join(HIER, 'weg.txt'), weg.join('\n') + '\n');
  const fout = weg.filter((k) => woorden.has(k));
  for (const k of fout) console.log(`FOUT   klasse ${k} is weg, maar staat in ${woorden.get(k)}`);
  for (const [k, leden] of Object.entries(eigen)) for (const l of gewoon[k] || []) if (!leden.includes(l) && woorden.has(l)) console.log(`LET OP ${k}.${l} is weg; dat woord staat in ${woorden.get(l)}`);
  console.log(`VERGELIJK ${fout.length ? 'FOUT' : 'GOED'}: gewoon ${Object.keys(gewoon).length} klassen, eigen ${Object.keys(eigen).length}`);
  process.exit(fout.length ? 1 : 0);
})().catch((e) => { console.error(e); process.exit(2); });
