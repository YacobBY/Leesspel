#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De voorpagina van de site (boven /spel/): welke verhalen er zijn, en een grote knop. Alles zit in de pagina zelf. zet-online.sh gebruikt hem.
//   node gereedschap/spel/voorpagina.mjs > index.html
// De verhalen komen uit spel/verhaal/index.json (alleen wat af is), de plaatjes uit spel/beeld/kies_groot.png (dezelfde foto's als op het beginscherm, maat 48). Een kind leest dit ook: zinnen op E4, keuren met toets_e4.mjs.
// Voor welk moment een verhaal is komt uit zijn eigen `niveau` (geen = eind groep 4), net als bij "Voor grote mensen" in het spel.
import fs from 'node:fs';
const uit = (f) => fs.readFileSync(new URL('../../spel/' + f, import.meta.url)), net = (t) => t.replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
const verhalen = JSON.parse(uit('verhaal/index.json')).afleveringen.filter((a) => a.af).sort((a, b) => a.nummer - b.nummer), { platen } = JSON.parse(uit('beeld/kies_groot.json'));
const breed = uit('beeld/kies_groot.png').readUInt32BE(16);                       // de breedte van het vel staat in de kop van de png
const MOMENT = { B5: 'begin groep 5', M5: 'midden groep 5', E5: 'eind groep 5' }, moment = (a) => MOMENT[JSON.parse(uit(`verhaal/${a.id}/aflevering.json`)).niveau] || 'eind groep 4';
const voor = verhalen.some((a) => moment(a) !== 'eind groep 4') ? 'eind groep 4 en groep 5' : 'eind groep 4';
const rij = (a) => { const p = platen[a.id + '/48']; return `<li><a href="spel/">${p ? `<i style="background-position:${-2 * p.x}px ${-2 * p.y}px"></i>` : ''}<span><b>${net(a.titel)}</b><em>${moment(a)}</em></span></a></li>`; };
console.log(`<!doctype html><html lang="nl"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Leesspel</title>
<meta name="description" content="Lees hardop, en het verhaal gaat verder. Voor kinderen van ${voor}."><link rel="icon" href="spel/icoon.svg">
<link rel="manifest" href="spel/manifest.json"><link rel="apple-touch-icon" href="spel/icoon-192.png"><meta name="theme-color" content="#fff7ec">
<style>
body{font:20px/1.5 system-ui,sans-serif;background:#fff7ec;color:#4b3f52;max-width:22em;margin:0 auto;padding:1.2em 1em}
h1{margin:0;font-size:2em}p{margin:.4em 0 1em}ul{list-style:none;margin:0 0 1.2em;padding:0}
li a{display:flex;align-items:center;gap:.8em;margin:.6em 0;padding:8px;color:#4b3f52;text-decoration:none;background:#fff;border:3px solid #8b7a94;border-radius:6px}
i{flex:none;width:96px;height:96px;background:url(data:image/png;base64,${uit('beeld/kies_groot.png').toString('base64')}) 0 0/${2 * breed}px auto;image-rendering:pixelated}
em{display:block;font-style:normal;font-size:.75em;color:#7d6c86}
.speel{display:block;padding:.6em;border-radius:6px;background:#7a4fa3;color:#fff;font-size:1.3em;font-weight:bold;text-align:center;text-decoration:none}
a{color:#7a4fa3}
small{display:block;margin-top:2em;font-size:.75em}
#app{display:block;margin:1em auto 0;padding:.5em 1em;border:3px solid #8b7a94;border-radius:6px;background:#fff;color:#4b3f52;font:inherit}
</style>
<h1>Leesspel</h1><p>Lees hardop, en het verhaal gaat verder.</p>
<ul>${verhalen.map(rij).join('\n')}</ul>
<a class="speel" href="spel/">Speel</a>
<button id="app" type="button" hidden>Zet het spel op dit toestel</button>
<script>
// Als app op het toestel: het manifest is dat van het spel zelf. Chromium zegt wanneer het kan; dan staat de knop er.
let kans = null; const knop = document.getElementById('app');
addEventListener('beforeinstallprompt', (e) => { kans = e; knop.hidden = false; });
addEventListener('appinstalled', () => { knop.hidden = true; });
knop.addEventListener('click', async () => { const k = kans; kans = null; knop.hidden = true; try { await k?.prompt(); } catch { /* dan niet */ } });
</script>
<small>Voor kinderen van ${voor}: de verhalen worden langzaam moeilijker. Gratis en zonder reclame. Het geluid van je kind blijft op je eigen toestel.<br>
<a href="proef/">De proefpagina voor het voorlezen</a>. De broncode (GPL-3.0-or-later): <a href="https://github.com/YacobBY/Leesspel">github.com/YacobBY/Leesspel</a>.</small></html>`);
