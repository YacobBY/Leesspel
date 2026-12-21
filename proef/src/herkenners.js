// De herkenners van de proef, achter één gezicht:
//
//   const h = await HERKENNERS[i].laad(voortgang)      // downloadt en start het model
//   const s = h.begin({ woorden, opTekst })            // één zin
//   s.voed(float32)                                    // stukjes geluid, 16 kHz mono
//   const { tekst } = await s.einde()                  // wat er gezegd is
//
// `opTekst(tekst, meting)` komt tussendoor, zodat de pagina woorden kan laten
// meekleuren.  `meting` = { audioS, rekenMs }: hoeveel geluid er was en hoe lang
// het rekenen duurde.  rekenMs / (audioS * 1000) onder de 1 = het model houdt het bij.
const HZ = 16000;

function plak(stukken, lengte) {
  const uit = new Float32Array(lengte);
  let o = 0;
  for (const s of stukken) { uit.set(s, o); o += s.length; }
  return uit;
}

/**
 * Parakeet kan niet stromen: de hele opname tot nu toe gaat er steeds opnieuw in.
 * Rekent het model trager dan `liveGrens` keer de lengte van het geluid, dan slaan we
 * de tussenstanden over en rekenen we één keer, na de zin.
 */
function parakeetSessie(reken, live, { opTekst }) {
  const stukken = [];
  let lengte = 0, gedaanTot = 0, bezig = null, gestopt = false;
  const passen = [];
  async function pas() {
    const pcm = plak(stukken, lengte);
    gedaanTot = lengte;
    const audioS = pcm.length / HZ;
    const { tekst, rekenMs } = await reken(pcm);
    const meting = { audioS, rekenMs };
    passen.push(meting);
    return { tekst, meting };
  }
  function misschien() {
    if (!live || bezig || gestopt || lengte - gedaanTot < HZ * 0.6) return;
    bezig = pas().then(({ tekst, meting }) => { bezig = null; if (!gestopt) opTekst(tekst, meting); misschien(); },
      (e) => { bezig = null; console.error(e); });
  }
  return {
    voed(stuk) { stukken.push(stuk); lengte += stuk.length; misschien(); },
    async einde() {
      gestopt = true;
      if (bezig) await bezig;
      if (lengte < HZ * 0.2) return { tekst: '', passen };
      const { tekst } = await pas();
      return { tekst, passen };
    },
  };
}

const LIVE_GRENS = 0.5;

/** Start de rekendraad, laadt het model erin en meet hoe snel het is. */
function laadParakeet(manier, opties, voortgang) {
  const werker = new Worker(new URL('werker.js', location.href), { type: 'module' });
  const wachtend = new Map();
  let nr = 0;
  const reken = (pcm) => new Promise((ok, mis) => {
    wachtend.set(++nr, { ok, mis });
    werker.postMessage({ soort: 'reken', nr, pcm }, [pcm.buffer]);
  });
  return new Promise((ok, mis) => {
    werker.onerror = (e) => mis(new Error(e.message || 'de rekendraad start niet'));
    werker.onmessage = ({ data: m }) => {
      if (m.soort === 'voortgang') voortgang(m.per);
      else if (m.soort === 'opwarmen') voortgang(null, 'Opwarmen en snelheid meten…');
      else if (m.soort === 'geladen') {
        const factor = m.snelheid.rekenMs / (m.snelheid.audioS * 1000);
        const live = factor < LIVE_GRENS;
        ok({ snelheid: { ...m.snelheid, factor: +factor.toFixed(2), live }, begin: (o) => parakeetSessie(reken, live, o) });
      } else if (m.soort === 'tekst') { wachtend.get(m.nr)?.ok(m); wachtend.delete(m.nr); }
      else if (m.soort === 'fout') {
        const w = wachtend.get(m.nr);
        if (w) { w.mis(new Error(m.fout)); wachtend.delete(m.nr); } else { werker.terminate(); mis(new Error(m.fout)); }
      }
    };
    werker.postMessage({ soort: 'laad', manier, opties });
  });
}

/** Vosk stroomt echt, en luistert alleen naar de woorden die op het scherm staan. */
async function laadVosk(voortgang) {
  voortgang({ 'vosk-model-small-nl-0.22.tar.gz': { loaded: 0, total: 40443496 } });
  const model = await window.Vosk.createModel(new URL('modellen/vosk-model-small-nl-0.22.tar.gz', location.href).href);
  voortgang({ 'vosk-model-small-nl-0.22.tar.gz': { loaded: 40443496, total: 40443496 } });
  return {
    begin({ woorden, opTekst }) {
      const rec = new model.KaldiRecognizer(HZ, JSON.stringify([...new Set(woorden), '[unk]']));
      const klaar = [];
      let wacht = null, audio = 0;
      const t0 = performance.now();
      const alles = (extra) => [...klaar, extra].filter(Boolean).join(' ').replace(/\[unk\]/g, '').replace(/\s+/g, ' ').trim();
      rec.on('partialresult', (m) => opTekst(alles(m.result.partial), { audioS: audio / HZ, rekenMs: null, wandMs: performance.now() - t0 }));
      rec.on('result', (m) => { klaar.push(m.result.text); if (wacht) { const w = wacht; wacht = null; w(); } });
      return {
        voed(stuk) { audio += stuk.length; rec.acceptWaveformFloat(stuk, HZ); },
        async einde() {
          await new Promise((ok) => { wacht = ok; rec.retrieveFinalResult(); setTimeout(ok, 4000); });
          rec.remove();
          return { tekst: alles(''), passen: [] };
        },
      };
    },
  };
}

/**
 * tinyasr stroomt echt: het geeft tijdens het praten vaste woorden ("commit") en een
 * voorlopig staartje ("partial").  De woorden op het scherm gaan mee als verwachte tekst.
 */
function laadTinyasr(voortgang) {
  const werker = new Worker(new URL('tinyasr-werker.js', location.href));
  let sessie = null, nr = 0;
  return new Promise((ok, mis) => {
    werker.onerror = (e) => mis(new Error(e.message || 'de rekendraad start niet'));
    werker.onmessage = ({ data: m }) => {
      if (m.soort === 'voortgang') voortgang(m.per);
      else if (m.soort === 'fout') { if (sessie?.mis) sessie.mis(new Error(m.fout)); else mis(new Error(m.fout)); }
      else if (m.soort === 'geladen') ok({ draden: m.draden, begin });
      else if (sessie && m.nr === sessie.nr) sessie.op(m);
    };
    werker.postMessage({ soort: 'laad', lib: new URL('lib/tinyasr/', location.href).href,
      modellen: new URL('modellen/', location.href).href, model: 'nl-sv-no-da-is-af.tzf' });
  });
  function begin({ woorden, opTekst }) {
    const vast = [];
    let los = [], klaar = null;
    const tekst = () => [...vast, ...los].map((w) => w.text ?? w).join(' ').replace(/\s+/g, ' ').trim();
    const verwerk = (gebeurd) => {
      for (const g of gebeurd) {
        if (g.type === 'commit') { vast.push(...g.words); los = []; }
        else if (g.type === 'replace') { vast.splice(0, vast.length, ...g.words); los = []; }
        else if (g.type === 'partial') los = [...(g.open || []), ...(g.tail || [])];
      }
    };
    const s = { nr: ++nr, mis: null, op(m) {
      verwerk(m.gebeurd);
      if (m.soort === 'klaar') klaar?.({ tekst: tekst(), passen: m.audioS > 0 ? [{ audioS: m.audioS, rekenMs: m.rekenMs }] : [] });
      else opTekst(tekst(), {});
    } };
    sessie = s;
    werker.postMessage({ soort: 'begin', taal: 'nl', verwacht: [...new Set(woorden)].join(' ') });
    return {
      voed(stuk) { werker.postMessage({ soort: 'geluid', nr: s.nr, pcm: stuk }); },
      einde() { return new Promise((ok, mis) => { klaar = ok; s.mis = mis; werker.postMessage({ soort: 'einde', nr: s.nr }); }); },
    };
  }
}

export const HERKENNERS = [
  { id: 'tinyasr', naam: 'tinyasr', maat: '40 MB', gpu: false,
    uitleg: 'Nieuw en klein. Loopt live mee en kent de zinnen op het scherm.',
    laad: (v) => laadTinyasr(v) },
  { id: 'parakeet-gpu', naam: 'Parakeet v3 op de grafische chip', maat: '1,3 GB', gpu: true,
    uitleg: 'De hoofdroute. Heeft WebGPU nodig.',
    laad: (v) => laadParakeet('hub', { backend: 'webgpu', encoderQuant: 'fp16' }, v) },
  { id: 'ultra-gpu', naam: 'Parakeet Ultra op de grafische chip', maat: '0,67 GB', gpu: true,
    uitleg: 'Half zo groot. Door een derde gemaakt.',
    laad: (v) => laadParakeet('ultra', { map: 'parakeet-ultra-0.6b-int8-gpu', backend: 'webgpu' }, v) },
  { id: 'parakeet-cpu', naam: 'Parakeet v3 op de processor', maat: '0,67 GB', gpu: false,
    uitleg: 'Zonder WebGPU. Waarschijnlijk traag op een telefoon.',
    laad: (v) => laadParakeet('hub', { backend: 'wasm', encoderQuant: 'int8' }, v) },
  { id: 'vosk', naam: 'Vosk klein', maat: '39 MB', gpu: false,
    uitleg: 'De terugval. Luistert alleen naar de woorden van de zin.',
    laad: (v) => laadVosk(v) },
];
