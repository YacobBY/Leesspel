// SPDX-License-Identifier: GPL-3.0-or-later
// Kleine server voor de proefpagina op deze computer:  node server.js [poort]
// Zet de twee koppen die de browser nodig heeft om met meerdere draden te rekenen.
const http = require('http'), fs = require('fs'), path = require('path');
const poort = +process.argv[2] || 8791;
const soort = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.gz': 'application/gzip', '.css': 'text/css' };
http.createServer((vraag, antwoord) => {
  let p = decodeURIComponent(vraag.url.split('?')[0]);
  if (p.endsWith('/')) p += 'index.html';
  const bestand = path.join(__dirname, path.normalize(p));
  if (!bestand.startsWith(__dirname) || bestand.includes('node_modules')) { antwoord.writeHead(403).end(); return; }
  fs.stat(bestand, (fout, st) => {
    if (fout || !st.isFile()) { antwoord.writeHead(404).end('niet gevonden'); return; }
    antwoord.writeHead(200, {
      'Content-Type': soort[path.extname(bestand)] || 'application/octet-stream', 'Content-Length': st.size,
      'Cross-Origin-Opener-Policy': 'same-origin', 'Cross-Origin-Embedder-Policy': 'credentialless', 'Cache-Control': 'no-cache',
    });
    fs.createReadStream(bestand).pipe(antwoord);
  });
}).listen(poort, () => console.log(`proef op http://localhost:${poort}/`));
