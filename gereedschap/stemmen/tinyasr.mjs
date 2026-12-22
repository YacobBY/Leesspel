#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Laat opnames terug verstaan door tinyasr, het oor van het spel, zonder te vertellen wat er gezegd zou zijn.
// Leest paden van stdin (16 kHz mono float32), een per regel, en schrijft per pad een regel JSON: de verstane tekst.
import fs from 'node:fs'; import zlib from 'node:zlib'; import readline from 'node:readline'; import path from 'node:path';
const proef = new URL('../../proef/', import.meta.url).pathname, los = process.env.STEMMEN_TINYASR;
const zoek = (n, ...m) => (los ? path.join(los, n) : path.join(proef, ...m, n));
const x = new WebAssembly.Instance(new WebAssembly.Module(fs.readFileSync(zoek('tinyasr.wasm', 'lib', 'tinyasr'))), { env: { now: () => performance.now() / 1000 } }).exports;
const mem = () => new Uint8Array(x.memory.buffer);
const str = (p) => { if (!p) return null; const m = mem(); let e = p; while (m[e]) e++; return new TextDecoder().decode(m.slice(p, e)); };
const put = (b) => { const p = x.tinyasr_alloc(b.length); mem().set(b, p); return [p, b.length]; };
const model = put(zlib.gunzipSync(fs.readFileSync(zoek('nl-sv-no-da-is-af.tzf.gz', 'modellen')))), vad = put(zlib.gunzipSync(fs.readFileSync(zoek('silero_vad.onnx.gz', 'modellen'))));
const err = x.tinyasr_alloc(256), M = x.tinyasr_load(model[0], model[1], vad[0], vad[1], err, 256);
if (!M) throw new Error(str(err));
const taal = put(new TextEncoder().encode('nl\0'));
function versta(pad) {
  const b = fs.readFileSync(pad), a = new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length)), stil = new Float32Array(a.length + 24000); stil.set(a, 8000);
  const S = x.tinyasr_session_new(M, taal[0], taal[0], x.tinyasr_clock(), 1, 0), vast = []; let open = [];
  const op = (ev) => { for (const g of ev) { if (g.type === 'commit') { vast.push(...g.words); open = []; } else if (g.type === 'replace') { vast.splice(0, vast.length, ...g.words); open = []; } else if (g.type === 'partial') open = [...(g.open || []), ...(g.tail || [])]; } };
  for (let i = 0; i < stil.length; i += 1600) {
    const s = stil.subarray(i, i + 1600), p = x.tinyasr_alloc(s.length * 4);
    new Float32Array(x.memory.buffer, p, s.length).set(s);
    op(JSON.parse(str(x.tinyasr_session_push(S, p, s.length)))); x.tinyasr_dealloc(p, s.length * 4);
  }
  op(JSON.parse(str(x.tinyasr_session_finish(S)))); x.tinyasr_session_free(S);
  return [...vast, ...open].map((w) => w.text ?? w.word ?? w.w ?? w).join(' ');
}
for await (const pad of readline.createInterface({ input: process.stdin })) if (pad.trim()) process.stdout.write(JSON.stringify(versta(pad.trim())) + '\n');
