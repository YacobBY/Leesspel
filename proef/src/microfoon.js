// SPDX-License-Identifier: GPL-3.0-or-later
// De microfoon: 16 kHz mono, in stukjes.  Het geluid blijft op het toestel.
const HZ = 16000;

export async function openMicrofoon() {
  const stream = await navigator.mediaDevices.getUserMedia({
    audio: { channelCount: 1, echoCancellation: false, noiseSuppression: false, autoGainControl: true },
  });
  // Gaat er hierna iets mis (Firefox weigert soms 16 kHz), dan moet de microfoon ook echt weer uit.
  let ctx = null;
  try { return await sluitAan(stream, ctx = new AudioContext({ sampleRate: HZ })); }
  catch (e) { stream.getTracks().forEach((t) => t.stop()); ctx?.close().catch(() => {}); throw e; }
}

async function sluitAan(stream, ctx) {
  await ctx.audioWorklet.addModule(new URL('opname-worklet.js', location.href).href);
  const bron = ctx.createMediaStreamSource(stream);
  const knoop = new AudioWorkletNode(ctx, 'opname');
  const stil = ctx.createGain();
  stil.gain.value = 0;                       // niets terug naar de luidspreker
  bron.connect(knoop).connect(stil).connect(ctx.destination);
  let luisteraar = null;
  knoop.port.onmessage = (e) => { if (luisteraar) luisteraar(e.data); };
  return {
    hz: ctx.sampleRate,
    async wek() { if (ctx.state !== 'running') await ctx.resume(); },
    luister(fn) { luisteraar = fn; },
    sluit() { luisteraar = null; stream.getTracks().forEach((t) => t.stop()); ctx.close(); },
  };
}

/**
 * Hoort wanneer het kind begint en ophoudt met praten, uit de sterkte van het geluid.
 * `voed(stuk)` geeft 'stil', 'praat' of 'klaar' (er was spraak, daarna lang genoeg stilte).
 * De ruis van de kamer is het zachtste wat er pas te horen was; hij kruipt langzaam
 * omhoog, zodat een kind dat meteen begint te praten de drempel niet bederft.
 */
export function stilteWacht({ stilteS = 1.4, maxS = 20 } = {}) {
  let ruis = null, praatte = false, stil = 0, totaal = 0;
  return {
    voed(stuk) {
      let som = 0;
      for (let i = 0; i < stuk.length; i++) som += stuk[i] * stuk[i];
      const sterkte = Math.sqrt(som / stuk.length);
      totaal += stuk.length;
      ruis = ruis === null || sterkte < ruis ? sterkte : ruis * 1.02;
      const luid = sterkte > Math.max(0.002, ruis * 3.5);
      if (luid) { praatte = true; stil = 0; } else stil += stuk.length;
      if (totaal > HZ * maxS) return 'klaar';
      if (praatte && stil > HZ * stilteS) return 'klaar';
      return praatte ? 'praat' : 'stil';
    },
  };
}
