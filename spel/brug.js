// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van de brug (de Godot-kant is spel/kern/brug.gd). Zet window.LeesBrug neer voor Godot start.
// Een JSON-tekst per bericht, in beide richtingen. De verstane tekst (`gehoord`) gaat er NIET overheen.
//   ?oor=nep   het nep-oor (nep-oor.js), voor speel.js        ?oor=geen   doen alsof er geen oor is

import { bewaar } from './bewaar.js';        // voor Godot start: de opslag, en spellen naar een bestand en terug
import * as letters from './letterwind.js';

/** Zo lang na de vraag is het spel stil (Geluid.STIL_MS in spel/kern/geluid.gd): pas daarna telt wat de microfoon hoort. */
const STIL_MS = 450;
const kies = new URLSearchParams(location.search).get('oor');
let Oor = null;                                // pas ophalen bij 'laad': een stuk oor houdt het spel niet tegen
let haalt = null, keer = 0;
/** Een browser onthoudt een module die niet binnenkwam, en vraagt hem nooit meer op. Na een mislukking krijgt hij dus een ander adres (oor.js geeft dat door aan wat het zelf haalt). */
async function haalOor() {
  if (kies === 'geen') throw new Error('geen oor');
  haalt ??= import((kies === 'nep' ? './nep-oor.js' : './oor/oor.js') + (keer ? `?keer=${keer + 1}` : ''))
    .then((m) => { Oor = m.Oor; return Oor; }, (e) => { keer++; haalt = null; throw e; });
  return haalt;
}

let bordje = null, vlak = [0, 0, 0, 0, 0];
let naarGodot = null, geefStand = null, standTekst = '{}', beurt = 0, zachtBezig = false, ooitOpen = false, gaatOpen = 0;      // gaatOpen: de beurt waarvoor de microfoon nu opengaat
const wachtrij = [];
function meld(soort, gegevens = {}) {
  const tekst = JSON.stringify({ soort, ...gegevens });
  if (naarGodot) naarGodot(tekst); else wachtrij.push(tekst);
}
const tekstVan = (e) => (e?.message ? `${e.name}: ${e.message}` : String(e));
/** 'granted', 'denied' of 'prompt'; '' als de browser het niet zegt. */
const magMic = async () => navigator.permissions?.query({ name: 'microphone' }).then((m) => m.state).catch(() => '') ?? '';
/** Belt `vraagt` als de browser nu een vraag laat zien. Zegt hij dat niet, dan is een halve seconde wachten het antwoord. */
function alsHijVraagt(vraagt) {
  magMic().then((m) => { if (m === 'prompt') vraagt(); else if (!m) setTimeout(vraagt, 500); });
}
/** Mag de microfoon al, of zet een groot mens hem later aan bij het slotje: dan hoort het spel dat meteen, en is het (weer) voorlezen. */
if (!['nep', 'geen'].includes(kies)) navigator.permissions?.query({ name: 'microphone' }).then((m) => {
  const kijk = () => { if (m.state === 'granted') meld('mic', { stand: 'mag' }); };
  m.onchange = kijk; kijk();
}).catch(() => {});
const net = (s, nr) => { const { gehoord, meting, ...rest } = s; return { ...rest, nr }; };

// Als app op het toestel (het beginscherm). Alleen Chromium zegt wanneer het kan (beforeinstallprompt) en laat de pagina het zelf vragen; in Safari
// en Firefox doet een groot mens het in het menu van de browser. Wij houden de vraag van de browser niet tegen: wie hem ziet mag er gewoon op tikken.
// De kans zelf bewaart de pagina (shell.html, window.leesKans): die komt soms voor dit bestand er is.
function hoeThuis() {
  const u = navigator.userAgent, los = matchMedia('(display-mode: standalone)').matches || navigator.standalone === true;      // niet "fullscreen": dat is ook de knop voor volledig scherm
  const hoe = los ? 'thuis' : /iPhone|iPad|iPod/.test(u) || (/Macintosh/.test(u) && navigator.maxTouchPoints > 1) ? 'ios'
    : /Firefox\//.test(u) ? (/Android/.test(u) ? 'firefox' : '') : 'onbeforeinstallprompt' in window ? 'chromium' : '';
  return { hoe, kan: !!window.leesKans };
}
for (const wat of ['beforeinstallprompt', 'appinstalled']) addEventListener(wat, () => setTimeout(() => meld('thuis', hoeThuis()), 0));      // na de pagina zelf

const doe = {
  staat() { klaarmelden(); },
  async laad() {
    try { meld('geladen', await (await haalOor()).laad({ voortgang: (binnen, totaal) => meld('voortgang', { binnen, totaal }) })); }
    catch (e) { console.warn('oor laadt niet:', e); meld('oorfout', { fout: tekstVan(e) }); }
  },
  async luister(b) {
    const mijn = ++beurt;                      // een latere luister, stop of "app weg" maakt deze beurt ongeldig
    if (!Oor) { meld('oorfout', { nr: b.nr, fout: 'niet geladen' }); return; }
    Oor.stop();
    const stil = new Promise((ok) => { setTimeout(ok, STIL_MS); });      // loopt gelijk op met het openen van de microfoon
    let open = false;
    gaatOpen = mijn;
    if (kies !== 'nep') alsHijVraagt(() => { if (mijn === beurt && !open) meld('microfoon', { nr: b.nr, stand: 'vraagt' }); });
    try { await Oor.open(); open = ooitOpen = true; }
    catch (e) {
      open = true;
      console.info('[proef] microfoon gaat niet open:', tekstVan(e));
      const vast = kies !== 'nep' && await magMic() === 'denied';        // hij is geweigerd, en een tik helpt dan niet
      if (mijn === beurt) meld('oorfout', { nr: b.nr, fout: 'microfoon', waarom: tekstVan(e), vast });
      return;
    } finally { if (gaatOpen === mijn) gaatOpen = 0; }
    await stil;
    if (mijn !== beurt) { if (document.visibilityState === 'hidden') Oor.sluit(); return; }
    meld('microfoon', { nr: b.nr, stand: 'open' });
    try {
      Oor.luister(b.zinnen, { ...(b.stilteS && { stilteS: b.stilteS }), ...(b.maxS && { maxS: b.maxS }), ...(b.vanaf && { vanaf: b.vanaf }),
        opTussen: (s) => { if (mijn === beurt) meld('tussen', net(s, b.nr)); },
        opKlaar: (u) => {
          if (mijn !== beurt) return;
          window.leesSchil.meting = u.meting;
          // Een oor dat stukgaat is geen poging van het kind: het spel wacht en laadt het oor bij de volgende ronde opnieuw.
          if (u.reden !== 'fout') meld('uitslag', net(u, b.nr));
          else meld('oorfout', u.gedempt ? { nr: b.nr, fout: 'microfoon', waarom: 'stil' } : { nr: b.nr, fout: 'gestopt' });
        } });
    } catch (e) { console.warn('luisteren lukt niet:', e); meld('oorfout', { nr: b.nr, fout: tekstVan(e) }); }
  },
  /** Alleen om toestemming vragen (blad "luister"). Mag het, dan gaat de microfoon meteen weer dicht, tot de eerste zin.
   *  `zacht`: het spel probeert het zelf, zonder tik. Zou de browser er iets over vragen, of zei hij al nee, dan laten we het. `stil`: hij was open en er kwam
   *  niets uit (iemand zette hem op stil): dan mag het pas als er weer geluid binnenkomt. */
  async mic({ zacht, stil } = {}) {
    let open = false;
    if (zacht) {
      if (gaatOpen || zachtBezig || document.visibilityState === 'hidden') return;
      const m = kies === 'nep' ? (window.nepOor?.mic === 'ja' ? 'granted' : 'denied') : await magMic();
      if (m !== 'granted' && (m || !ooitOpen)) return;      // een browser die het niet zegt: alleen als hij hier al eens open was
      zachtBezig = true;
      try { const o = await haalOor(); await o.open(); const hoort = !stil || !o.hoort || await o.hoort(); if (!gaatOpen) o.sluit(); if (hoort) meld('mic', { stand: 'mag' }); }
      catch { /* nog niet: straks weer */ } finally { zachtBezig = false; }
      return;
    }
    alsHijVraagt(() => { if (!open) meld('mic', { stand: 'vraagt' }); });
    for (;;) {
      const keer = wegNr;
      try {
        const o = await haalOor(); await o.open(); open = ooitOpen = true;
        const hoort = !stil || !o.hoort || await o.hoort();
        o.sluit(); meld('mic', hoort ? { stand: 'mag' } : { stand: 'nee', waarom: 'stil' }); return;
      }
      catch (e) {
        if (keer !== wegNr) { await terugInBeeld(); continue; }      // de app was even weg terwijl de vraag er stond: dat is geen nee
        open = true;
        console.info('[proef] de microfoon mag niet:', tekstVan(e));
        meld('mic', { stand: 'nee', waarom: e?.soort || 'kan niet' });
        return;
      }
    }
  },
  klaar() { Oor?.klaar(); },
  /** Ging de microfoon nog open, dan laten we die poging vallen: sommige browsers blijven hangen tot er een tik komt, en die tik moet het opnieuw vragen. */
  stop() { beurt++; Oor?.stop(); if (gaatOpen) { gaatOpen = 0; Oor?.sluit(); } },
  sluit() { Oor?.sluit(); },
  zeg(b) { zegVoor(b.tekst); },
  wakker(b) { window.leesToestel?.wakker(b.aan); },
  scherm(b) { document.documentElement.dataset.scherm = b.naam; },
  tafel(b) { document.documentElement.style.setProperty('--tafel', b.kleur); },      // de tafel om het boek wordt mee donker (spel/ui/boek.gd)
  /** Letters in de wind over het canvas heen, zolang het oor of een verhaal binnenkomt (spel/kern/letterwind.gd). */
  letters(b) {
    if (b.vlak) vlak = b.vlak;
    if (b.aan === false) { letters.stop(); bordje?.remove(); bordje = null; return; }
    if (b.aan) {
      bordje?.remove(); bordje = Object.assign(document.createElement('div'), { className: 'lw-los' }); document.body.append(bordje);
      let was = false; const kijk = setInterval(() => { if (!bordje) { clearInterval(kijk); return; } if (letters.bezig() !== was) meld('letters', { bezig: was = !was }); }, 150);
      const x = () => window.leesSchil.kolom.x + vlak[0];
      const leg = () => {                                       // in het midden van de plaat, of links als daar de knop om weg te gaan in de weg zit
        const b = Math.min(vlak[4], 340), midden = (vlak[2] - b) / 2;
        Object.assign(bordje.style, { left: x() + (midden + b <= vlak[4] + 12 ? midden : 12) + 'px', top: vlak[1] + 'px', width: b + 'px' }); bordje.style.setProperty('--ruim', b + 'px');
      };
      leg();
      letters.begin({ bord: bordje, lucht: () => { leg(); const y = bordje.getBoundingClientRect().bottom + 6; return [x(), y, vlak[2], Math.max(118, vlak[3] - y)]; }, opWoord: (woord, hoeveel) => meld('letters', { woord, hoeveel }) });
    } else if (b.rond) letters.rond(12000).then(() => meld('letters', { af: true }));
    else dispatchEvent(new Event('resize'));                  // alleen een andere plaats
  },
  pong(b) { window.LeesBrug.pong?.(b.nr); },
  ...bewaar(meld),
  /** Welke pakketten liggen er op dit toestel, en is er internet? */
  async pakketten() {
    const { LOS } = await import('./bestanden.js'), kas = await caches.open('leesspel-bestanden').catch(() => null), lag = (await kas?.keys() ?? []).map((k) => k.url);
    const kort = (l) => l.map((n) => n.replace('.pck.gz', ''));
    meld('pakketten', { heb: kort(Object.keys(LOS).filter((n) => lag.some((u) => u.endsWith(`/${n}?h=${LOS[n]}`)))), alle: kort(Object.keys(LOS)), net: navigator.onLine });
  },
  async pakketten_weg(b) {
    const kas = await caches.open('leesspel-bestanden');
    for (const k of await kas.keys()) if (new URL(k.url).pathname.split('/').pop().startsWith(b.begin)) await kas.delete(k);
  },
  herlaad() { location.reload(); },
  /** Kan het spel als app op dit toestel, en hoe? Antwoord: thuis {hoe: "thuis" | "chromium" | "ios" | "firefox" | "", kan: de browser laat het ons vragen}. */
  thuis() { meld('thuis', hoeThuis()); },
  /** De vraag van de browser zelf. Mag alleen vanuit een tik, en een keer per kans. */
  async zet_thuis() {
    const k = window.leesKans; window.leesKans = null;
    try { await k?.prompt(); console.log('[proef] beginscherm=' + (await k?.userChoice)?.outcome); } catch (e) { console.info('[proef] beginscherm lukt niet:', String(e)); }
    meld('thuis', hoeThuis());
  },
};

// Een woord voorzeggen als er geen opname van is. Alleen met een Nederlandse stem die OP het toestel staat; anders blijft het stil.
function zegVoor(tekst) {
  const spreek = window.speechSynthesis, stem = spreek?.getVoices().find((s) => s.localService && /^nl/i.test(s.lang));
  if (!stem) return;
  const u = new SpeechSynthesisUtterance(tekst);
  Object.assign(u, { voice: stem, lang: stem.lang, rate: 0.8 });
  spreek.cancel(); spreek.speak(u);
}
window.speechSynthesis?.getVoices();           // de lijst komt later; nu alvast vragen

let klaarmelden;
window.LeesBrug = {
  /** Wordt waar als de titel van het spel er staat. */
  staat: new Promise((ok) => { klaarmelden = ok; }),
  /** Godot belt dit een keer: zijn twee callbacks. */
  verbind(bericht, stand) { naarGodot = bericht; geefStand = stand; for (const t of wachtrij.splice(0)) naarGodot(t); },
  /** Godot -> pagina. Een fout hier mag het spel nooit stilzetten. */
  stuur(tekst) {
    const b = JSON.parse(tekst);
    Promise.resolve().then(() => doe[b.soort]?.(b)).catch((e) => console.warn('brug:', b.soort, e));
  },
  /** Voor speel.js: wat is er NU te zien en te tikken? Rechthoeken in css-pixels van het venster. */
  zetStand(tekst) { standTekst = tekst; },
  stand() {
    geefStand?.();                             // belt Godot, en die belt meteen zetStand
    const s = JSON.parse(standTekst), c = document.getElementById('canvas'), r = c.getBoundingClientRect(), fx = r.width / c.width, fy = r.height / c.height;
    for (const l of [s.knoppen || {}, s.woorden || {}]) for (const [id, [x, y, b, h]] of Object.entries(l)) l[id] = [r.x + x * fx, r.y + y * fy, b * fx, h * fy];
    return s;
  },
  meld,
};
/** De app gaat weg, of de telefoon ligt dwars: de microfoon los. Het kind tikt straks op "Ik lees voor". */
let wegNr = 0;                                 // hoe vaak de app al weg was
const terugInBeeld = () => new Promise((ok) => {
  const kijk = () => { if (document.visibilityState === 'hidden') return; document.removeEventListener('visibilitychange', kijk); ok(); };
  document.addEventListener('visibilitychange', kijk); kijk();
});
window.LeesBrug.evenWeg = () => {
  wegNr++;
  if (!Oor) return;
  beurt++;
  Oor.stop(); Oor.sluit();
  meld('afgebroken');
};
document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'hidden') window.LeesBrug.evenWeg(); });
// Valt het internet weg of komt het terug, dan horen de wolkjes op het beginscherm dat.
for (const soort of ['online', 'offline']) addEventListener(soort, () => doe.pakketten().catch(() => {}));
