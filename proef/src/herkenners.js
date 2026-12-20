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
import { fromHub, fromUrls, getModelFile } from 'parakeet.js';
import * as ort from 'onnxruntime-web';

// De rekenkern komt uit de eigen map, niet van een ander adres.
const ORT = new URL('lib/ort/', location.href).href;
ort.env.wasm.wasmPaths = ORT;
const HZ = 16000;

function plak(stukken, lengte) {
  const uit = new Float32Array(lengte);
  let o = 0;
  for (const s of stukken) { uit.set(s, o); o += s.length; }
  return uit;
}

/** Parakeet kan niet stromen: de hele opname tot nu toe gaat er steeds opnieuw in. */
function parakeetSessie(model, { opTekst }) {
  const stukken = [];
  let lengte = 0, gedaanTot = 0, bezig = null, gestopt = false;
  const passen = [];
  async function pas() {
    const pcm = plak(stukken, lengte);
    gedaanTot = lengte;
    const t0 = performance.now();
    const r = await model.transcribe(pcm, HZ, {});
    const meting = { audioS: pcm.length / HZ, rekenMs: performance.now() - t0 };
    passen.push(meting);
    return { tekst: r.utterance_text || '', meting };
  }
  function misschien() {
    if (bezig || gestopt || lengte - gedaanTot < HZ * 0.6) return;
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

async function laadParakeet(opties, voortgang) {
  const per = {};
  const model = await fromHub('parakeet-tdt-0.6b-v3', {
    ...opties, decoderQuant: 'int8', wasmPaths: ORT,
    progress: (p) => { per[p.file] = p; voortgang(per); },
  });
  return { begin: (o) => parakeetSessie(model, o) };
}

/** Parakeet Ultra van een derde: 8 bits en toch op WebGPU, dus half zo groot als fp16. */
async function laadUltra(map, backend, voortgang) {
  const repo = 'vyach-g/asr-onnx-web-builds';
  const per = {};
  const haal = (f) => getModelFile(repo, f, { subfolder: map, progress: (p) => { per[p.file] = p; voortgang(per); } });
  const model = await fromUrls({
    encoderUrl: await haal('encoder-model.int8.onnx'),
    decoderUrl: await haal('decoder_joint-model.int8.onnx'),
    tokenizerUrl: await haal('vocab.txt'),
    backend, preprocessorBackend: 'js', wasmPaths: ORT,
  });
  return { begin: (o) => parakeetSessie(model, o) };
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

export const HERKENNERS = [
  { id: 'parakeet-gpu', naam: 'Parakeet v3 op de grafische chip', maat: '1,3 GB', gpu: true,
    uitleg: 'De hoofdroute. Heeft WebGPU nodig.',
    laad: (v) => laadParakeet({ backend: 'webgpu', encoderQuant: 'fp16' }, v) },
  { id: 'ultra-gpu', naam: 'Parakeet Ultra op de grafische chip', maat: '0,67 GB', gpu: true,
    uitleg: 'Half zo groot. Door een derde gemaakt.',
    laad: (v) => laadUltra('parakeet-ultra-0.6b-int8-gpu', 'webgpu', v) },
  { id: 'parakeet-cpu', naam: 'Parakeet v3 op de processor', maat: '0,67 GB', gpu: false,
    uitleg: 'Zonder WebGPU. Waarschijnlijk traag op een telefoon.',
    laad: (v) => laadParakeet({ backend: 'wasm', encoderQuant: 'int8' }, v) },
  { id: 'vosk', naam: 'Vosk klein', maat: '39 MB', gpu: false,
    uitleg: 'De terugval. Luistert alleen naar de woorden van de zin.',
    laad: (v) => laadVosk(v) },
];
