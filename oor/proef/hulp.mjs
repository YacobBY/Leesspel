// SPDX-License-Identifier: GPL-3.0-or-later
// Gereedschap voor de proeven: een servertje, geluid in elkaar zetten, en de browser met de nepmicrofoon.
import fs from 'node:fs'; import http from 'node:http'; import os from 'node:os'; import path from 'node:path';
import { createRequire } from 'node:module'; import { fileURLToPath } from 'node:url';

export const PROEF = path.dirname(fileURLToPath(import.meta.url)), OOR = path.dirname(PROEF);
const HZ = 16000;

// ------------------------------------------------------------------ geluid
export function leesWav(naam) {
  const b = fs.readFileSync(path.isAbsolute(naam) ? naam : path.join(PROEF, 'wav', naam + '.wav')), i0 = b.indexOf('data') + 8;
  return new Float32Array((b.length - i0) >> 1).map((_, k) => b.readInt16LE(i0 + 2 * k) / 32768);
}
/** Zacht kamergeruis: een echte microfoon geeft nooit precies nul. */
export const stilte = (s, sterkte = 0.0006) => { let z = 1; return new Float32Array(Math.round(s * HZ)).map(() => { z = (z * 1103515245 + 12345) % 2147483648; return (z / 1073741824 - 1) * sterkte; }); };
export function plak(...stukken) {
  const uit = new Float32Array(stukken.reduce((n, s) => n + s.length, 0));
  let o = 0;
  for (const s of stukken) { uit.set(s, o); o += s.length; }
  return uit;
}
export const knip = (x, van, tot) => x.slice(Math.round(van * HZ), Math.round(tot * HZ));
/** Alleen de lage tonen: zo klinkt gemompel achter een hand. Zes keer een eenvoudig filter op 300 Hz. */
export function mompel(x) {
  const a = 1 - Math.exp(-2 * Math.PI * 300 / HZ);
  for (let keer = 0; keer < 6; keer++) { let y = 0; x = x.map((v) => (y += a * (v - y))); }
  const top = x.reduce((m, v) => Math.max(m, Math.abs(v)), 0);
  return x.map((v) => 0.25 * v / top);
}
export function schrijfWav(pad, x) {
  const b = Buffer.alloc(44 + 2 * x.length);
  b.write('RIFF', 0); b.writeUInt32LE(36 + 2 * x.length, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22);
  b.writeUInt32LE(HZ, 24); b.writeUInt32LE(2 * HZ, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(2 * x.length, 40);
  x.forEach((v, i) => b.writeInt16LE(Math.max(-32768, Math.min(32767, Math.round(v * 32767))), 44 + 2 * i));
  fs.writeFileSync(pad, b);
}

// ------------------------------------------------------------------ het servertje
const SOORT = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm', '.gz': 'application/gzip' };
/** Een N keer tragere rekendraad: elke keer dat tinyasr op de klok kijkt, wacht de draad tot er N keer zoveel tijd voorbij is. De sessie
 *  merkt dat en past zich aan, zoals op een echt traag toestel. De CPU-rem van de browser doet dit niet: die remt alleen de pagina. */
const REM = (n) => `
;{ let begin = 0; const kijk = () => { const t = performance.now(), tot = begin + ${n} * (t - begin); while (performance.now() < tot); return begin = performance.now(); };
klok = echteKlok = () => kijk() / 1000;
for (const s of ['geluid', 'einde', 'begin', 'meet']) { const oud = doe[s], post = globalThis.postMessage;
  doe[s] = (m) => { begin = performance.now(); let laat = []; globalThis.postMessage = (...a) => laat.push(a); try { oud(m); kijk(); } finally { globalThis.postMessage = post; } for (const a of laat) post(...a); }; } }`;
/** o: { koppen: COOP/COEP aan, rem: N, stuk: (naam, bytes) => bytes | null (null = 503) } - mag tussendoor veranderen. */
export function serveer(o = {}, poort = 0) {
  const srv = http.createServer((vraag, uit) => {
    const naam = path.normalize(decodeURIComponent(vraag.url.split('?')[0])), pad = path.join(OOR, naam);
    if (!pad.startsWith(OOR + path.sep) || !fs.existsSync(pad) || !fs.statSync(pad).isFile()) { uit.writeHead(404).end(); return; }
    let data = fs.readFileSync(pad);
    if (o.rem > 1 && naam.endsWith('tinyasr-werker.js')) data = Buffer.concat([data, Buffer.from(REM(o.rem))]);
    if (o.stuk) data = o.stuk(naam, data);
    if (!data) { uit.writeHead(503).end(); return; }
    uit.writeHead(200, { 'Content-Type': SOORT[path.extname(pad)] || 'application/octet-stream', 'Content-Length': data.length, 'Cache-Control': 'no-cache',
      ...(o.koppen ? { 'Cross-Origin-Opener-Policy': 'same-origin', 'Cross-Origin-Embedder-Policy': 'require-corp' } : {}) }).end(data);
  });
  return new Promise((ok) => { srv.listen(poort, '127.0.0.1', () => ok({ o, url: `http://localhost:${srv.address().port}/proef/proef.html`, dicht: () => srv.close() })); });
}

// ------------------------------------------------------------------ de browser
const PLAYWRIGHT = [process.env.PLAYWRIGHT_PAD, (process.env.HOME + '/.cache/leesspel/playwright'), path.join(os.homedir(), 'Documents/leesspel/gereedschap/node_modules/playwright')]
  .find((p) => p && fs.existsSync(p)) || 'playwright';
export async function browser({ wav, mag = true, apparaat = true, profiel }) {
  let pw;
  try { pw = createRequire(import.meta.url)(PLAYWRIGHT); }
  catch { throw new Error('Playwright niet gevonden: npm i playwright, of zet PLAYWRIGHT_PAD'); }
  const args = [apparaat ? '--use-fake-device-for-media-stream' : '--disable-audio-input'];
  args.push('--use-fake-ui-for-media-stream' + (mag ? '' : '=deny'));
  if (wav) args.push(`--use-file-for-fake-audio-capture=${wav}%noloop`);      // %noloop: anders begint de opname telkens opnieuw
  const ctx = await pw.chromium.launchPersistentContext(profiel, { headless: true, args, viewport: { width: 360, height: 780 }, permissions: mag ? ['microphone'] : [] });
  const page = ctx.pages()[0] || await ctx.newPage(), fouten = [];
  page.on('console', (m) => { if (m.type() === 'error') fouten.push(m.text()); });
  page.on('pageerror', (e) => fouten.push('paginafout: ' + e.message));
  return { ctx, page, fouten, cdp: await ctx.newCDPSession(page) };
}
