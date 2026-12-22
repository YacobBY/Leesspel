// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt oor/bestanden.js: grootte en sha256 van de rekenkern en het model. bouw.sh draait dit; met de hand mag ook.
import fs from 'node:fs'; import zlib from 'node:zlib'; import { createHash } from 'node:crypto';
const oor = new URL('../', import.meta.url), sha = (b) => createHash('sha256').update(b).digest('hex');
const kijk = (naam, map, uit) => {
  const b = fs.readFileSync(new URL(map + naam, oor)), r = { naam, bytes: b.length, sha: sha(b) };
  if (uit) { const u = zlib.gunzipSync(b); r.uit = { bytes: u.length, sha: sha(u) }; }
  return r;
};
const lijst = {};
for (const n of ['tinyasr', 'tinyasr-relaxed', 'tinyasr-mt', 'tinyasr-mt-relaxed']) lijst[n + '.wasm'] = kijk(n + '.wasm', 'lib/');
lijst.model = kijk('nl-sv-no-da-is-af.tzf.gz', 'modellen/', true);
lijst.vad = kijk('silero_vad.onnx.gz', 'modellen/', true);
fs.writeFileSync(new URL('bestanden.js', oor), `// Gemaakt door tinyasr/lijst.mjs: wat het oor ophaalt, en hoe het eruit hoort te zien (\`uit\` = uitgepakt).
export const BESTANDEN = ${JSON.stringify(lijst, null, 1)};\n`);
console.log('oor/bestanden.js gemaakt');
