#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Kleine server voor de webexport: open http://localhost:8655/ in Chrome.
//   node gereedschap/spel/serveer.js [map] [poort] [--koppen] [--gzip] [--rem=BYTES_PER_S] [--kas=S]
// zonder opties = zoals GitHub Pages zonder gzip: geen COOP/COEP, dus de service worker moet het doen.
//   --koppen  zet COOP/COEP zelf      --gzip   pakt in als Pages      --rem=1100000  een lijn van ~9 Mbit/s
//   --kas=600 max-age zoals Pages (standaard no-cache)
'use strict';
const http = require('http'), fs = require('fs'), path = require('path'), zlib = require('zlib');
const SOORT = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json',
  '.png': 'image/png', '.svg': 'image/svg+xml', '.gz': 'application/gzip', '.ttf': 'font/ttf', '.ogg': 'audio/ogg', '.mp3': 'audio/mpeg' };
const ingepakt = new Map();
function serveer({ map, poort = 0, koppen = false, gzip = false, rem = 0, kas = 0, log = null }) {
  map = path.resolve(map);
  const srv = http.createServer((vraag, uit) => {
    if (srv.grijp?.(vraag, uit)) return;                // voor proeven: een lijn die wegvalt, of een server die iets anders geeft
    let naam; try { naam = decodeURIComponent(vraag.url.split('?')[0]); } catch { uit.writeHead(400).end(); return; }
    if (naam.endsWith('/')) naam += 'index.html';
    const pad = path.join(srv.map || map, path.normalize(naam));
    if (!pad.startsWith((srv.map || map) + path.sep) || !fs.existsSync(pad) || !fs.statSync(pad).isFile()) { uit.writeHead(404).end('niet gevonden'); return; }
    let data = fs.readFileSync(pad);
    const ext = path.extname(pad);
    const kop = { 'Content-Type': SOORT[ext] || 'application/octet-stream', 'Cache-Control': kas ? `max-age=${kas}` : 'no-cache' };
    if (koppen) Object.assign(kop, { 'Cross-Origin-Opener-Policy': 'same-origin', 'Cross-Origin-Embedder-Policy': 'require-corp' });
    if (gzip && ['.wasm', '.pck', '.js', '.html', '.json', '.svg'].includes(ext) && /gzip/.test(vraag.headers['accept-encoding'] || '')) {
      const s = pad + fs.statSync(pad).mtimeMs;
      if (!ingepakt.has(s)) ingepakt.set(s, zlib.gzipSync(data, { level: 6 }));
      data = ingepakt.get(s); kop['Content-Encoding'] = 'gzip';
    }
    kop['Content-Length'] = data.length;
    log?.({ naam: vraag.url, bytes: data.length, van: vraag.headers['sec-fetch-dest'] });
    uit.writeHead(200, kop);
    if (!rem || data.length < 100000) { uit.end(data); return; }
    let i = 0;                                          // alle grote stromen delen samen de lijn
    srv.stromen = (srv.stromen || 0) + 1;
    const t = setInterval(() => {
      const stuk = Math.max(1024, Math.floor(rem / 20 / srv.stromen));
      if (!uit.destroyed) { uit.write(data.subarray(i, i + stuk)); i += stuk; }
      if (i >= data.length || uit.destroyed) { clearInterval(t); srv.stromen--; uit.end(); }
    }, 50);
  });
  return new Promise((ok) => srv.listen(poort, '127.0.0.1', () => ok({ srv, url: `http://localhost:${srv.address().port}/` })));
}
module.exports = { serveer };
if (require.main === module) {
  const los = process.argv.slice(2), vlag = (n) => { const a = los.find((x) => x.startsWith('--' + n)); return a && (+a.split('=')[1] || true); };
  const [map, poort] = los.filter((x) => !x.startsWith('--'));
  serveer({ map: map || path.join(__dirname, '../../tmp/spel/debug'), poort: +poort || 8655, koppen: !!vlag('koppen'), gzip: !!vlag('gzip'), rem: +vlag('rem') || 0, kas: +vlag('kas') || 0 })
    .then(({ url }) => console.log('leesspel op ' + url));
}
