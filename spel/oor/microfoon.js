// SPDX-License-Identifier: GPL-3.0-or-later
// De microfoon: 16 kHz mono, in stukjes van een tiende seconde. Het geluid blijft op het toestel.
//
// Wat er op telefoons mis kan gaan en wat er dan gebeurt:
//   geweigerd, geen microfoon, bezet      open() geeft een MicrofoonFout met `soort` (en de `name` van de browser)
//   de browser kan geen 16 kHz geven      we nemen zijn eigen tempo en rekenen zelf om (omreken.js)
//   de AudioContext is opgeschort         open() en wek() zetten hem weer aan
//   de microfoon valt weg (telefoontje, oordopjes uit)   `weg` wordt waar; open() haalt een nieuwe
const { Omreken } = await import(`./omreken.js${new URL(import.meta.url).search}`);      // zie oor.js

const HZ = 16000;
const WENS = { audio: { channelCount: 1, echoCancellation: false, noiseSuppression: false, autoGainControl: true } };

export class MicrofoonFout extends Error {
  /** @param {'geweigerd'|'geen microfoon'|'bezet'|'kan niet'} soort */
  constructor(soort, e) {
    super(e?.message || String(e || soort));
    this.name = e?.name || 'MicrofoonFout';
    this.soort = soort;
  }
}
const SOORT = { NotAllowedError: 'geweigerd', SecurityError: 'geweigerd', NotFoundError: 'geen microfoon', OverconstrainedError: 'geen microfoon',
  NotReadableError: 'bezet', AbortError: 'bezet' };

/** Een poging die al opgegeven is krijgt nog zo lang om af te lopen; dan vragen we het gewoon opnieuw. Zo telt de tik van het kind nog. */
const LAAT_MS = 250;
/** Heeft iets anders de microfoon net vast, dan na zo lang nog een keer. */
const BEZET_MS = 400;

const wacht = (ms) => new Promise((ok) => { setTimeout(ok, ms); });

export class Microfoon {
  /** @param {(pcm: Float32Array) => void} opStuk */
  constructor(opStuk) {
    this.opStuk = opStuk;
    this.hz = 0;                   // het tempo van de AudioContext; 16000 = de browser rekent zelf om
    this._ctx = null; this._knoop = null; this._bron = null; this._stroom = null;
    this._opent = null; this._opentVoor = 0;      // de belofte van een open() die bezig is, en bij welke _beurt hij hoort
    this._beurt = 0;               // sluit() telt door: een open() die nog bezig is wordt daarmee ongeldig
  }

  /** Geeft de microfoon (nog) geluid? */
  get weg() { return this._stroom?.getAudioTracks()[0]?.readyState !== 'live'; }
  /** Is hij nog aan het opengaan? De browser vraagt het misschien nog. */
  get bezig() { return !!this._opent; }
  /** De telefoon heeft hem even afgepakt (een gesprek): er komt stilte binnen die niets zegt. */
  get gedempt() { return !!this._stroom?.getAudioTracks()[0]?.muted; }

  /** Open de microfoon, of zorg dat hij weer loopt. Mag vaker; de eerste keer vanuit een tik. */
  open() {
    if (this._opent && this._opentVoor === this._beurt) return this._opent;
    if (!this._opent && !this.weg) return this.wek();
    // Gesloten terwijl hij nog openging, en nu toch weer open: eerst het oude openen laten aflopen, maar daar niet op blijven wachten.
    const eerder = this._opent, mijn = this._opentVoor = ++this._beurt;
    const p = (eerder ? Promise.race([eerder.catch(() => {}), wacht(LAAT_MS)]) : Promise.resolve()).then(() => this._open(mijn)).finally(() => { if (this._opent === p) this._opent = null; });
    return this._opent = p;
  }

  async _open(mijn) {
    if (mijn !== this._beurt) throw new MicrofoonFout('kan niet', 'de microfoon is alweer gesloten');
    if (!navigator.mediaDevices?.getUserMedia) throw new MicrofoonFout('kan niet', 'deze pagina mag de microfoon niet gebruiken (geen https?)');
    let stroom;
    for (let keer = 1; !stroom; keer++) {
      try { stroom = await navigator.mediaDevices.getUserMedia(WENS); }
      catch (e) {
        const soort = SOORT[e?.name] || 'kan niet';
        if (soort !== 'bezet' || keer > 1 || mijn !== this._beurt) throw new MicrofoonFout(soort, e);
        await wacht(BEZET_MS);
      }
    }
    try {
      if (mijn === this._beurt) await this._sluitAan(stroom);
      if (mijn !== this._beurt) throw new MicrofoonFout('kan niet', 'de microfoon is alweer gesloten');
    } catch (e) {
      stroom.getTracks().forEach((t) => t.stop());
      if (this._stroom === stroom) this._stroom = null;
      throw e instanceof MicrofoonFout ? e : new MicrofoonFout('kan niet', e);
    }
    await this.wek();
  }

  /** De eerste AudioContext die deze microfoon aanneemt. Firefox weigert een ander tempo dan dat van de microfoon. */
  async _sluitAan(stroom) {
    const eigen = stroom.getAudioTracks()[0]?.getSettings?.().sampleRate;
    let fout;
    for (const hz of [null, HZ, undefined, eigen]) {      // null = de context die er nog is van de vorige keer
      if (hz === null && !this._ctx) continue;
      try {
        if (hz !== null) await this._maak(hz);
        this._bron?.disconnect();
        this._bron = this._ctx.createMediaStreamSource(stroom);
        this._bron.connect(this._knoop);
        this._stroom = stroom;
        return;
      } catch (e) { fout = e; }
    }
    throw fout;
  }

  async _maak(hz) {
    this._ctx?.close().catch(() => {});
    this._ctx = this._bron = null;
    const ctx = new AudioContext(hz ? { sampleRate: hz } : {});
    try {
      await ctx.audioWorklet.addModule(new URL('opname-worklet.js', import.meta.url).href);
      const knoop = new AudioWorkletNode(ctx, 'opname', { numberOfOutputs: 1, channelCount: 1, channelCountMode: 'explicit' });
      const stil = ctx.createGain();
      stil.gain.value = 0;                       // niets terug naar de luidspreker; zonder uitgang rekent de browser de knoop niet uit
      knoop.connect(stil).connect(ctx.destination);
      const om = ctx.sampleRate === HZ ? null : new Omreken(ctx.sampleRate);
      knoop.port.onmessage = (e) => { if (this._ctx === ctx && !this.weg) this.opStuk(om ? om.voed(e.data) : e.data); };
      this._ctx = ctx; this._knoop = knoop; this.hz = ctx.sampleRate;
    } catch (e) { ctx.close().catch(() => {}); throw e; }
  }

  /** Zet de AudioContext weer aan als de browser hem heeft opgeschort. Blijft nooit hangen: buiten een tik mag hij soms niet. */
  async wek() {
    const ctx = this._ctx;
    if (ctx && ctx.state !== 'running') await Promise.race([ctx.resume().catch(() => {}), wacht(1500)]);
  }

  /** Laat de microfoon los: het lampje gaat uit. De AudioContext blijft bewaard, dan is de volgende keer openen snel. */
  sluit() {
    this._beurt++;
    this._bron?.disconnect();
    this._stroom?.getTracks().forEach((t) => t.stop());
    this._bron = this._stroom = null;
    if (this._ctx?.state === 'running') this._ctx.suspend().catch(() => {});
  }
}
