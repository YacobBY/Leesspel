#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De voorpagina van de site (boven /spel/): welke verhalen er zijn, en een grote knop. Alles zit in de pagina zelf. zet-online.sh gebruikt hem.
//   node gereedschap/spel/voorpagina.mjs > index.html
// De verhalen komen uit spel/verhaal/index.json (alleen wat af is), de plaatjes uit spel/beeld/kies.png. Een kind leest dit ook: zinnen op E4, keuren met toets_e4.mjs.
import fs from 'node:fs';
const uit = (f) => fs.readFileSync(new URL('../../spel/' + f, import.meta.url)), net = (t) => t.replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
const verhalen = JSON.parse(uit('verhaal/index.json')).afleveringen.filter((a) => a.af).sort((a, b) => a.nummer - b.nummer), { platen } = JSON.parse(uit('beeld/kies.json'));
const breed = Math.max(...Object.values(platen).map((p) => p.x + p.b));
const rij = (a) => { const p = platen[a.id]; return `<li><a href="spel/">${p ? `<i style="background-position:${-2 * p.x}px ${-2 * p.y}px"></i>` : ''}<b>${net(a.titel)}</b></a></li>`; };
console.log(`<!doctype html><html lang="nl"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Leesspel</title>
<meta name="description" content="Lees hardop, en het verhaal gaat verder. Voor kinderen van eind groep 4."><link rel="icon" href="spel/icoon.svg">
<style>
body{font:20px/1.5 system-ui,sans-serif;background:#fff7ec;color:#4b3f52;max-width:22em;margin:0 auto;padding:1.2em 1em}
h1{margin:0;font-size:2em}p{margin:.4em 0 1em}ul{list-style:none;margin:0 0 1.2em;padding:0}
li a{display:flex;align-items:center;gap:.8em;margin:.6em 0;padding:8px;color:#4b3f52;text-decoration:none;background:#fff;border:3px solid #8b7a94;border-radius:6px}
i{flex:none;width:96px;height:96px;background:url(data:image/png;base64,${uit('beeld/kies.png').toString('base64')}) 0 0/${2 * breed}px auto;image-rendering:pixelated}
.speel{display:block;padding:.6em;border-radius:6px;background:#7a4fa3;color:#fff;font-size:1.3em;font-weight:bold;text-align:center;text-decoration:none}
a{color:#7a4fa3}
small{display:block;margin-top:2em;font-size:.75em}
</style>
<h1>Leesspel</h1><p>Lees hardop, en het verhaal gaat verder.</p>
<ul>${verhalen.map(rij).join('\n')}</ul>
<a class="speel" href="spel/">Speel</a>
<small>Voor kinderen van eind groep 4 (AVI E4). Gratis en zonder reclame. Het geluid van je kind blijft op je eigen toestel.<br>
<a href="proef/">De proefpagina voor het voorlezen</a>. De broncode (GPL-3.0-or-later): <a href="https://github.com/YacobBY/Leesspel">github.com/YacobBY/Leesspel</a>.</small></html>`);
