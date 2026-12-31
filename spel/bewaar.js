// SPDX-License-Identifier: GPL-3.0-or-later
// De opslag van het spel, aan de kant van de pagina: lukt het bewaren echt, twee ramen tegelijk, en spellen naar een bestand en terug.
// De spellen zelf zijn van Godot (spel/kern/spellen.gd). Godot houdt zijn bestanden in het geheugen en zet na elke verandering alles wat nieuw is
// in een keer in IndexedDB. Dat heeft twee gevolgen waar dit bestand voor zorgt:
//  - is het toestel vol, dan merkt Godot niets. Wij kijken mee met elke schrijfbeurt en melden `opslag`.
//  - de schrijfbeurt maakt de opslag precies gelijk aan het geheugen van DAT raam. Een ouder raam zou weggooien wat een nieuwer erbij zette. Daarom
//    gaat een ouder raam slapen, en heeft het Leesspel een eigen database: "/userfs" is van elk Godot-spel op hetzelfde adres (het rekenspel ook).

const GODOT = '/userfs', EIGEN = '/userfs-leesspel', KAST = 'FILE_DATA', ONS = '/userfs/godot/app_userdata/Leesspel';
const GROOTST = 32 << 20;                      // zie Spellen.GROOTST
const vraag = (r) => new Promise((ok, nee) => { r.onsuccess = () => ok(r.result); r.onerror = () => nee(r.error); });
const af = (t) => new Promise((ok, nee) => { t.oncomplete = () => ok(); t.onabort = t.onerror = () => nee(t.error || new Error('afgebroken')); });
const echtOpen = window.indexedDB?.open.bind(window.indexedDB);
let meld = () => {}, naam = GODOT, mislukt = 0, telaat = false, beurtNu = null;
/** Al eens verhuisd? Dan nooit terug naar de oude database, ook niet als er iets hapert: daar ligt een oude stand. */
const merk = { lees() { try { return localStorage.getItem('leesspel-opslag') === 'eigen'; } catch { return false; } }, zet() { try { localStorage.setItem('leesspel-opslag', 'eigen'); } catch { /* dan niet */ } } };

/** Hoe oud was het spel in de gedeelde database toen wij het overnamen? Speelt daar een raam met een oude versie nog door, dan wordt het jonger. */
const stempel = { lees() { try { const s = localStorage.getItem('leesspel-oud'); return s === null ? null : +s; } catch { return Infinity; } }, zet(t) { try { localStorage.setItem('leesspel-oud', String(t)); } catch { /* dan niet */ } } };

/** De database zoals Godot hem ook maakt (IDBFS van Emscripten, versie 21). */
function maakOpen(n) {
  const r = echtOpen(n, 21);
  r.onupgradeneeded = () => { if (!r.result.objectStoreNames.contains(KAST)) r.result.createObjectStore(KAST).createIndex('timestamp', 'timestamp', { unique: false }); };
  return vraag(r);
}
/** De gedeelde database, of null als er geen is; die maken we ook niet. */
async function opOud() {
  const r = echtOpen(GODOT);
  r.onupgradeneeded = () => r.transaction.abort();
  const oud = await vraag(r).catch(() => null);
  if (oud && !oud.objectStoreNames.contains(KAST)) { oud.close(); return null; }
  return oud;
}
/** Een keer: neem over wat er van dit spel in de gedeelde database ligt. In een beurt, dus helemaal of niet; het oude blijft liggen. */
async function verhuis() {
  const db = await maakOpen(EIGEN);
  try {
    if (await vraag(db.transaction(KAST).objectStore(KAST).count())) return;
    const oud = await opOud();
    if (!oud) { stempel.zet(0); return; }
    try {
      const kast = oud.transaction(KAST).objectStore(KAST), sleutels = (await vraag(kast.getAllKeys())).filter((k) => k === ONS || k.startsWith(ONS + '/') || ONS.startsWith(k + '/'));
      const dingen = await Promise.all(sleutels.map((k) => vraag(kast.get(k))));
      if (!sleutels.includes(ONS)) { stempel.zet(0); return; }
      if (telaat) return;
      const t = beurtNu = db.transaction(KAST, 'readwrite');
      sleutels.forEach((k, i) => t.objectStore(KAST).put(dingen[i], k));
      await af(t);
      stempel.zet(+(dingen[sleutels.indexOf(ONS + '/spel.json')]?.timestamp ?? 0));
      console.log(`[proef] opslag verhuisd: ${sleutels.length}`);
    } finally { oud.close(); }
  } finally { db.close(); }
}
/** Is er in een raam met een oude versie nog doorgespeeld sinds we verhuisden? Leg dat klaar; Spellen._neem_later() zet het erbij. */
async function haalIn() {
  const oud = await opOud();
  if (!oud) return;
  let ding;
  try { ding = await vraag(oud.transaction(KAST).objectStore(KAST).get(ONS + '/spel.json')); } finally { oud.close(); }
  const toen = stempel.lees(), nu = +(ding?.timestamp ?? 0);
  if (toen === null) { stempel.zet(nu); return; }
  if (nu <= toen || telaat) return;
  const db = await maakOpen(EIGEN);
  try {
    if (await vraag(db.transaction(KAST).objectStore(KAST).getKey(ONS)) === undefined) return;
    const t = beurtNu = db.transaction(KAST, 'readwrite');
    t.objectStore(KAST).put(ding, ONS + '/spel.json.later');
    await af(t);
    stempel.zet(nu);
    console.log('[proef] een oud raam speelde door: dat komt erbij');
  } finally { db.close(); }
}
/** Meekijken: elke schrijfbeurt van Godot loopt goed af, of niet. */
function kijkMee(db) {
  const beurt = db.transaction.bind(db);
  db.transaction = (kast, hoe, ...r) => {
    const t = beurt(kast, hoe, ...r);
    if (hoe !== 'readwrite') return t;
    let mis = false;
    const fout = (e) => { if (mis) return; mis = true; mislukt++; console.warn('bewaren lukt niet:', String(t.error || e.target?.error)); meld('opslag', { goed: false }); };
    t.addEventListener('error', fout); t.addEventListener('abort', fout);
    t.addEventListener('complete', () => { if (!mis) meld('opslag', { goed: true }); });
    return t;
  };
}
if (echtOpen) {
  try {
    await Promise.race([verhuis().then(haalIn), new Promise((_, nee) => { setTimeout(() => nee(new Error('duurt te lang')), 5000); })]);
    naam = EIGEN; merk.zet();
  } catch (e) {                                // vol, of het mag niet: dan zoals vroeger, en de volgende keer nog eens
    telaat = true;
    try { beurtNu?.abort(); } catch { /* al klaar */ }
    if (merk.lees()) naam = EIGEN;
    console.warn('opslag:', naam, String(e));
  }
  window.indexedDB.open = (n, ...r) => {
    const v = echtOpen(n === GODOT ? naam : n, ...r);
    if (n === GODOT) v.addEventListener('success', () => kijkMee(v.result));
    return v;
  };
}

// --- Twee ramen. Wie het laatst opent speelt; het andere raam schrijft niets meer en zegt waar het spel gebleven is.
const omroep = window.BroadcastChannel ? new BroadcastChannel('leesspel-raam') : null;
if (omroep) {
  omroep.onmessage = () => {
    omroep.close();
    meld('elders'); window.LeesBrug?.evenWeg?.();
    for (const c of window.leesSchil.audio) { c.resume = () => Promise.resolve(); if (c.state !== 'closed') c.suspend().catch(() => {}); }      // en stil, ook als het zichtbaar blijft
    window.leesSchil.fout('Je speelt nu in een ander raam.', '');
    document.querySelector('#melding button').textContent = 'Speel hier verder';
  };
  omroep.postMessage('hier');
}

// --- Naar een bestand, en terug.
/** Op een telefoon of tablet het deelmenu (daar zit "bewaar in bestanden" in); kan of mag dat niet, dan gewoon downloaden. */
async function naarBestand({ naam: hoeHeetHet, tekst }) {
  const f = new File([tekst], hoeHeetHet, { type: 'application/json' });
  if (matchMedia('(pointer: coarse)').matches && navigator.canShare?.({ files: [f] })) {
    try { await navigator.share({ files: [f] }); return 'gedeeld'; }
    catch (e) { if (e?.name === 'AbortError') return 'niet'; console.info('[proef] delen gaat niet:', String(e)); }      // Chrome deelt geen .json
  }
  const a = Object.assign(document.createElement('a'), { href: URL.createObjectURL(f), download: hoeHeetHet });
  document.body.appendChild(a); a.click(); a.remove();
  setTimeout(() => URL.revokeObjectURL(a.href), 60000);
  return 'gedownload';
}
/** De terugknop: ligt het vel van kiesBestand() er, dan gaat dat dicht en blijft het spel waar het is. */
export function velWeg() {
  const v = document.getElementById('bestandvel');
  if (!v || v.hidden) return false;
  v.remove(); return true;
}
/** Kiezen mag alleen vanuit een tik. Is die van Godot al te lang geleden (Safari is streng), dan staat er een knop van de pagina zelf. */
function kiesBestand() {
  document.getElementById('bestandvel')?.remove();
  const kies = Object.assign(document.createElement('input'), { type: 'file', accept: '.json,application/json,text/plain,application/octet-stream', id: 'bestandkeus' });
  const vel = Object.assign(document.createElement('div'), { id: 'bestandvel', className: 'vel' }), p = document.createElement('p');
  const knop = (tekst, doe) => { const k = Object.assign(document.createElement('button'), { type: 'button', textContent: tekst }); k.addEventListener('click', doe); return k; };
  vel.style.zIndex = 3;                        // over de knop "volledig scherm" heen
  p.textContent = 'Kies het bestand met de spellen.';
  kies.style.display = 'none';
  kies.addEventListener('change', async () => {
    const f = kies.files?.[0];
    vel.remove();
    if (!f) return;
    if (f.size > GROOTST) meld('bestand', { fout: 'groot' });
    else try { meld('bestand', { tekst: await f.text() }); } catch (e) { console.warn('bestand:', String(e)); meld('bestand', { fout: 'vreemd' }); }
  });
  kies.addEventListener('cancel', () => vel.remove());
  vel.append(p, knop('Kies een bestand', () => kies.click()), knop('Terug', () => vel.remove()), kies);
  vel.lastElementChild.previousElementSibling.className = 'zacht';
  document.body.appendChild(vel);
  vel.hidden = navigator.userActivation?.isActive === true;
  if (vel.hidden) kies.click();
}

/** Wat Godot mag vragen; brug.js zet dit bij de rest. */
export const bewaar = (meld_) => { meld = meld_; return {
  async naar_bestand(b) { meld('naar_bestand', { hoe: await naarBestand(b).catch((e) => { console.warn('bestand:', e); return 'fout'; }) }); },
  uit_bestand() { kiesBestand(); },
  /** Ligt dit bestand al in de opslag, en paste ook al het andere van die beurt? Zie Spellen.zeker(). Firefox zet bij een volle opslag de kleine
   *  bestanden er nog wel in en alleen het grote niet: dan is het antwoord nee. */
  async ligt({ nr, pad }) {
    const toen = mislukt, eind = Date.now() + 8000;
    let ja = false, db = null;
    try {
      db = await vraag(echtOpen(naam));
      while (!ja && mislukt === toen && Date.now() < eind) {
        ja = await vraag(db.transaction(KAST).objectStore(KAST).getKey(pad)) !== undefined;
        if (!ja) await new Promise((ok) => { setTimeout(ok, 60); });
      }
    } catch (e) { console.warn('opslag:', String(e)); }
    db?.close();
    meld('ligt', { nr, ja: ja && mislukt === toen });
  },
}; };
