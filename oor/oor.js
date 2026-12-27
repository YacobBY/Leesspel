// SPDX-License-Identifier: GPL-3.0-or-later
// Het oor van het leesspel: het kind leest een van de zinnen op het scherm voor, en hier komt binnen welke woorden gehoord zijn.
// Alles gebeurt op het toestel; het geluid gaat nergens heen. Hoe je het gebruikt staat in LEESMIJ.md.
// Komt een van deze bestanden niet binnen, dan onthoudt de browser dat en vraagt hij het nooit meer op. Een nieuwe poging haalt oor.js daarom met iets achter
// zijn adres (oor.js?keer=2, zie spel/web/brug.js), en wat hij zelf nodig heeft krijgt dat ook.
const keer = new URL(import.meta.url).search;
const [{ Beurt }, { Microfoon }, { BESTANDEN }] = await Promise.all(['beurt', 'microfoon', 'bestanden'].map((n) => import(`./${n}.js${keer}`)));

const hier = (naam) => new URL(naam, import.meta.url).href;
/** Zo lang wachten we op het slot van de herkenner; daarna telt wat er al gekleurd is. */
const SLOT_MS = 4000;

let werker = null, laden = null, meten = null;
let beurt = null, teller = 0;                    // beurt = { b: Beurt, opTussen, opKlaar, ... }
const mic = new Microfoon((pcm) => { proef?.(pcm); stukje(pcm); });
let proef = null;                                // hoort(): kijkt of er iets uit de microfoon komt

/** Komt er geluid uit de open microfoon? Een echte is nooit helemaal stil; een die op stil staat geeft precies niets. */
function hoort(ms = 900) {
  return new Promise((ok) => {
    const klaar = (ja) => { clearTimeout(t); proef = null; ok(ja); }, t = setTimeout(() => klaar(false), ms);
    proef = (pcm) => { if (!mic.gedempt && pcm.some((x) => Math.abs(x) > 1e-4)) klaar(true); };
  });
}

/** Een fout in het spel mag het oor niet stilzetten. */
function bel(fn, wat) { try { fn?.(wat); } catch (e) { console.error(e); } }

// ------------------------------------------------------------------ laden
function laad({ voortgang } = {}) {
  return laden ??= new Promise((ok, mis) => {
    const mijn = werker = new Worker(hier('tinyasr-werker.js'));
    const stuk = (fout) => {                     // ook midden in een beurt; de volgende laad() begint opnieuw, uit de opslag
      if (werker !== mijn) return;
      mijn.terminate();
      werker = laden = null;
      const e = new Error(fout);
      mis(e); meten?.mis(e); meten = null;
      rond('fout');
    };
    mijn.onerror = (e) => { e.preventDefault(); stuk(e.message || 'de rekendraad start niet'); };
    mijn.onmessage = ({ data: m }) => {
      if (m.soort === 'voortgang') bel(() => voortgang?.(m.binnen, m.totaal));
      else if (m.soort === 'geladen') ok({ draden: m.draden, uitOpslag: m.uitOpslag });
      else if (m.soort === 'gemeten') { const { soort, ...getallen } = m; meten?.ok(getallen); meten = null; }
      else if (m.soort === 'fout') stuk(m.fout);
      else if (beurt && m.nr === beurt.b.nr) hoor(m);
    };
    mijn.postMessage({ soort: 'laad', lib: hier('lib/'), modellen: hier('modellen/'), bestanden: BESTANDEN });
  });
}

/** Hoe snel is dit toestel? Een vaste som van een paar tellen; niet tijdens een beurt. */
async function meet() {
  await laad();
  if (beurt) throw new Error('niet tijdens het luisteren');
  meten ??= (() => { let k; const p = new Promise((ok, mis) => { k = { ok, mis }; }); werker.postMessage({ soort: 'meet' }); return { ...k, p }; })();
  return meten.p;
}

// ------------------------------------------------------------------ een beurt
function luister(zinnen, { opTussen, opKlaar, stilteS, maxS, vanaf } = {}) {
  if (!werker) throw new Error('eerst Oor.laad()');
  if (!Array.isArray(zinnen) || !zinnen.length || !zinnen.every((z) => typeof z === 'string' && z.trim())) throw new Error('geef 1 tot 3 zinnen');
  stop();
  const b = new Beurt({ nr: ++teller, zinnen, ...(stilteS > 0 && { stilteS }), ...(maxS > 0 && { maxS }), ...(Array.isArray(vanaf) && { vanaf }) });
  const mijn = beurt = { b, opTussen, opKlaar, af: false, meting: null, zonder: 0, hersteld: false };
  werker.postMessage({ soort: 'begin', nr: b.nr, zinnen });
  mic.open().catch(() => { if (beurt === mijn && !document.hidden) rond('fout'); });       // meestal is hij al open
  mijn.wacht = setInterval(() => waak(mijn), 1000);
  return b.nr;
}

/** Een tiende seconde geluid van de microfoon. */
function stukje(pcm) {
  const n = beurt;
  if (!n || n.af || document.hidden) return;
  if (mic.gedempt) return;                       // een telefoontje: die stilte is geen stilte van het kind
  n.zonder = 0;
  const reden = n.b.geluid(pcm);
  werker.postMessage({ soort: 'geluid', nr: n.b.nr, pcm }, [pcm.buffer]);
  bel(n.opTussen, n.b.stand());                  // tien keer per seconde, ook zonder nieuw woord: hier danst de meter op
  if (beurt === n && reden) einde(reden);
}

function hoor(m) {
  const n = beurt, reden = n.b.hoor(m.gebeurd);
  n.meting = { rekenMs: Math.round(m.rekenMs), audioS: m.audioS, stroom: m.stroom, ...(n.af && { slotMs: Math.round(performance.now() - n.afMs) }) };
  if (m.soort === 'klaar') { rond(n.reden); return; }
  if (n.af) {                                    // een traag toestel is nog aan het inhalen; staat de zin er al helemaal, dan is het goed
    if (n.b.vol !== null) rond(n.reden === 'stilte' ? 'alles' : n.reden);
    return;
  }
  bel(n.opTussen, n.b.stand());
  if (beurt === n && reden) einde(reden);
}

/** Het kind is klaar. Bij 'alles' valt er niets meer te horen; anders kan de herkenner aan het slot nog woorden vinden. */
function einde(reden) {
  const n = beurt;
  if (!n || n.af) return;
  n.af = true; n.reden = reden; n.afMs = performance.now();
  if (reden === 'alles') { rond(reden); return; }
  werker.postMessage({ soort: 'einde', nr: n.b.nr });
  n.slot = setTimeout(() => { if (beurt === n) rond(reden); }, SLOT_MS);
}

function rond(reden) {
  const n = beurt;
  if (!n) return;
  stop();
  bel(n.opKlaar, { ...n.b.uitslag(reden), meting: n.meting, ...(reden === 'fout' && mic.gedempt && { gedempt: true }) });      // gedempt: het toestel gaf de microfoon weg (een telefoontje); het oor zelf is heel
}

function stop() {
  const n = beurt;
  if (!n) return;
  beurt = null;
  clearInterval(n.wacht); clearTimeout(n.slot);
  werker?.postMessage({ soort: 'stop' });
}

// ------------------------------------------------------------------ de microfoon in de gaten houden
/** Elke seconde. Er hoort tien keer per seconde geluid te komen; blijft dat weg, dan eerst wekken, dan opnieuw openen, dan opgeven. */
function waak(n) {
  if (beurt !== n || n.af || document.hidden) return;
  n.zonder++;
  if (mic.bezig) { if (n.zonder > 30) rond('fout'); return; }      // de browser vraagt het nog aan de grote mens
  if (n.zonder === 2) mic.wek();
  else if (n.zonder === 4 && !n.hersteld) {
    n.hersteld = true;
    mic.sluit();
    mic.open().catch(() => { if (beurt === n) rond('fout'); });
  } else if (n.zonder >= 8) rond('fout');
}

document.addEventListener('visibilitychange', () => {
  if (document.hidden) { mic.sluit(); return; }  // de app is weg: het lampje van de microfoon gaat uit, de beurt staat stil
  const n = beurt;
  if (!n || n.af) return;
  n.zonder = 0;
  mic.open().catch(() => { if (beurt === n) rond('fout'); });
});

export const Oor = {
  laad,
  open: () => mic.open(),
  hoort,
  luister,
  klaar() { einde('knop'); },
  stop,
  sluit() { mic.sluit(); },
  meet,
  /** Het tempo waarop de browser de microfoon geeft; 16000 = hij rekent zelf om. */
  get tempo() { return mic.hz; },
};
window.Oor = Oor;
export default Oor;
