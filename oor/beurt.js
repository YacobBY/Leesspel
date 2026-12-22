// SPDX-License-Identifier: GPL-3.0-or-later
// Een beurt: het kind leest een van de zinnen voor. Hier staat wat er kleurt, wanneer het kind klaar is en welke zin het was.
// Geen browser, geen klok: de tijd is het geluid dat binnenkwam. Daarom is dit in node te toetsen (proef/los.mjs).
import { woorden, volg, deel, genoeg, kies } from './volg.js';

export const HZ = 16000;

/** Zo lang stil terwijl de zin nog niet af is: een kind dat halverwege nadenkt over een woord krijgt de tijd. */
export const STILTE_S = 3;
/** ... en zo lang als het laatste woord gehoord is en het genoeg woorden waren. */
export const STILTE_AF_S = 1;
/** Alle woorden gekleurd: zo lang moet dat zo blijven, of zo lang moet het kind stil zijn, voor de zin echt af is. De herkenner
 *  loopt soms een woord vooruit. */
const VAST_S = 0.3;
/** Het is nooit stil in de kamer, maar de zin is uit en er komt al zo lang geen woord meer bij. */
const LAWAAI_S = 2.5;

export class Beurt {
  /** @param {{nr?: number, zinnen: string[], stilteS?: number, maxS?: number}} o */
  constructor({ nr = 0, zinnen, stilteS = STILTE_S, maxS }) {
    this.nr = nr;
    this.zinnen = zinnen;
    this.stilteS = stilteS;
    // Een beginnende lezer doet over een woord ruim een seconde; niemand hoeft zich te haasten.
    this.maxS = maxS ?? Math.max(20, 8 + 2 * Math.max(...zinnen.map((z) => z.split(' ').length)));
    this.raak = zinnen.map((z) => z.split(' ').map(() => false));
    this.gehoord = '';
    this.tijd = 0;                 // s geluid tot nu toe
    this.sterkte = 0;
    this.praat = false;
    this.reden = null;             // waarom de beurt voorbij is
    this._vast = []; this._los = [];
    this._ruis = 0.01;             // een gok: harder dan dit is meteen praten, ook in het eerste stukje
    this._laatst = null;           // het laatste moment (s) met stem; null = nog niets gezegd
    this._gekleurd = 0;            // het laatste moment dat er een woord bij kleurde
    this._vol = zinnen.map(() => null);      // sinds wanneer staat de zin er heel, ook in de tekst van nu
  }

  /** s stil sinds het laatste geluid van het kind (0 als het nog niets zei). */
  get stil() { return this._laatst === null ? 0 : this.tijd - this._laatst; }

  /** Sinds wanneer (s) staat er een zin helemaal, terwijl de andere hoogstens half gekleurd zijn? null = nog niet. */
  get vol() {
    const i = this._vol.findIndex((t, k) => t !== null && this.raak.every((r, a) => a === k || deel(r) <= 0.5));
    return i < 0 ? null : this._vol[i];
  }

  /** Een stukje geluid (16 kHz). Geeft de reden als de beurt daarmee voorbij is, anders null. */
  geluid(pcm) {
    let som = 0;
    for (let i = 0; i < pcm.length; i++) som += pcm[i] * pcm[i];
    const kracht = pcm.length ? Math.sqrt(som / pcm.length) : 0;
    this.tijd += pcm.length / HZ;
    // De ruis van de kamer is het zachtste van de laatste tijd. Hij kruipt omhoog, zodat een kind dat meteen begint te praten de
    // drempel niet bederft. Echt niets (een microfoon die nog opstart, een ruisfilter) zegt niets over de kamer: vandaar de bodem.
    this._ruis = Math.max(0.0006, Math.min(this._ruis * 1.02, kracht));
    if (kracht > Math.max(0.002, this._ruis * 3.5)) this._laatst = this.tijd;
    this.sterkte = Math.min(1, 4 * kracht);
    return this._kijk();
  }

  /** Wat de herkenner meldt: een lijst gebeurtenissen van tinyasr. Geeft de reden als de beurt daarmee voorbij is, anders null. */
  hoor(gebeurd) {
    for (const g of gebeurd) {
      if (g.type === 'commit') { this._vast.push(...g.words); this._los = []; }
      else if (g.type === 'replace') { this._vast = [...g.words]; this._los = []; }
      else if (g.type === 'partial') this._los = [...(g.open || []), ...(g.tail || [])];
    }
    const alles = [...this._vast, ...this._los];
    this.gehoord = alles.map((w) => w.text).join(' ').replace(/\s+/g, ' ').trim();
    // Een zacht pratend kind komt soms niet boven de ruis uit, maar de herkenner verstaat het wel: dat telt ook als praten.
    const eind = Math.min(this.tijd, alles.at(-1)?.end ?? 0);
    if (alles.length && eind > (this._laatst ?? 0)) this._laatst = eind;
    const g = woorden(this.gehoord);
    this.zinnen.forEach((z, i) => {
      const v = volg(z, g);
      v.raak.forEach((r, j) => { if (r && !this.raak[i][j]) { this.raak[i][j] = true; this._gekleurd = this.tijd; } });    // nooit terug
      // Heel = alle woorden zijn gekleurd, en het laatste staat ook nu nog in de tekst.
      if (!this.raak[i].every(Boolean) || !v.raak.at(-1)) this._vol[i] = null;
      else this._vol[i] ??= this.tijd;
    });
    return this._kijk();
  }

  _kijk() {
    if (this.reden) return this.reden;
    const stil = this.stil;
    this.praat = this._laatst !== null && stil < 0.35;
    if (this.vol !== null && Math.max(stil, this.tijd - this.vol) >= VAST_S - 1e-6) this.reden = 'alles';
    else if (this._laatst !== null) {
      const beste = this.raak.reduce((a, b) => (deel(b) > deel(a) ? b : a));
      const af = beste.at(-1) && genoeg(beste);
      if (stil >= (af ? Math.min(STILTE_AF_S, this.stilteS) : this.stilteS)) this.reden = 'stilte';
      else if (af && this.tijd - this._gekleurd >= Math.max(LAWAAI_S, STILTE_AF_S)) this.reden = 'stilte';
    }
    if (!this.reden && this.tijd >= this.maxS) this.reden = 'te lang';
    return this.reden;
  }

  /** De tussenstand, zoals het spel hem krijgt. */
  stand() {
    return {
      nr: this.nr,
      zinnen: this.raak.map((raak) => ({ raak: [...raak], aantal: raak.filter(Boolean).length, totaal: raak.length })),
      praat: this.praat, sterkte: this.sterkte, gehoord: this.gehoord,
    };
  }

  /** De uitslag. `reden` alleen als de beurt van buiten is afgerond ('knop', 'fout'). */
  uitslag(reden = this.reden) {
    const keuze = kies(this.raak);
    return { ...this.stand(), praat: false, keuze, zeker: keuze < 0 ? 0 : deel(this.raak[keuze]), reden };
  }
}
