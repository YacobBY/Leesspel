// SPDX-License-Identifier: GPL-3.0-or-later
// Parakeet rekent hier, in een eigen draad.  Zo blijft de pagina vrij: de knoppen
// reageren meteen en er valt geen geluid van de microfoon weg tijdens het rekenen.
import { fromHub, fromUrls, getModelFile } from 'parakeet.js';
import * as ort from 'onnxruntime-web';

const ORT = new URL('lib/ort/', self.location.href).href;
ort.env.wasm.wasmPaths = ORT;
const HZ = 16000;
let model = null;

async function laad(soort, opties) {
  const per = {};
  const progress = (p) => { per[p.file] = { loaded: p.loaded, total: p.total }; postMessage({ soort: 'voortgang', per }); };
  if (soort === 'hub') {
    return fromHub('parakeet-tdt-0.6b-v3', { ...opties, decoderQuant: 'int8', wasmPaths: ORT, progress });
  }
  // Parakeet Ultra van een derde: 8 bits en toch op WebGPU, dus half zo groot als fp16.
  const repo = 'vyach-g/asr-onnx-web-builds';
  const haal = (f) => getModelFile(repo, f, { subfolder: opties.map, progress });
  return fromUrls({
    encoderUrl: await haal('encoder-model.int8.onnx'),
    decoderUrl: await haal('decoder_joint-model.int8.onnx'),
    tokenizerUrl: await haal('vocab.txt'),
    backend: opties.backend, preprocessorBackend: 'js', wasmPaths: ORT,
  });
}

/** Zacht geruis van vaste lengte: genoeg om te meten hoe snel het model rekent. */
async function meet(seconden) {
  const pcm = new Float32Array(HZ * seconden);
  for (let i = 0; i < pcm.length; i++) pcm[i] = (Math.random() - 0.5) * 0.02;
  const t0 = performance.now();
  await model.transcribe(pcm, HZ, {});
  return performance.now() - t0;
}

onmessage = async (e) => {
  const m = e.data;
  try {
    if (m.soort === 'laad') {
      model = await laad(m.manier, m.opties);
      postMessage({ soort: 'opwarmen' });
      const eersteMs = await meet(4);          // de eerste keer bouwt de chip zijn programma's nog
      const rekenMs = await meet(4);
      postMessage({ soort: 'geladen', snelheid: { eersteMs: Math.round(eersteMs), rekenMs: Math.round(rekenMs), audioS: 4 } });
    } else if (m.soort === 'reken') {
      const t0 = performance.now();
      const r = await model.transcribe(m.pcm, HZ, {});
      postMessage({ soort: 'tekst', nr: m.nr, tekst: r.utterance_text || '', rekenMs: performance.now() - t0 });
    }
  } catch (fout) {
    postMessage({ soort: 'fout', nr: m.nr, fout: String(fout?.message || fout) });
  }
};
