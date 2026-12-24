// SPDX-License-Identifier: GPL-3.0-or-later
// Rekent geluid om naar 16 kHz, in stukjes achter elkaar. Voor browsers en telefoons die de microfoon niet zelf op 16 kHz geven
// (Firefox, sommige Android-telefoons). Eerst alles boven de 7,5 kHz eruit: anders klapt de s om naar lagere tonen.

const ggd = (a, b) => (b ? ggd(b, a % b) : a);
const FASEN = 1024;                              // meer fasen zijn alleen nodig bij vreemde tempo's; dan ronden we af

export class Omreken {
  constructor(van, naar = 16000) {
    const d = ggd(Math.round(van), naar);
    this.stap = van / naar;
    this.fasen = Math.min(FASEN, naar / d);
    const laag = Math.min(1, naar / van) * 0.94;  // de grens, als deel van de halve bemonstering van de bron
    this.half = Math.ceil(16 / laag);             // zoveel monsters aan elke kant
    const n = 2 * this.half;
    this.tabel = Array.from({ length: this.fasen + 1 }, (_, f) => {
      const rij = new Float32Array(n);
      let som = 0;
      for (let k = 0; k < n; k++) {
        const x = k - this.half + 1 - f / this.fasen, u = x / this.half;
        const sinc = x === 0 ? 1 : Math.sin(Math.PI * x * laag) / (Math.PI * x * laag);
        rij[k] = Math.abs(u) >= 1 ? 0 : sinc * (0.42 + 0.5 * Math.cos(Math.PI * u) + 0.08 * Math.cos(2 * Math.PI * u));    // Blackman
        som += rij[k];
      }
      for (let k = 0; k < n; k++) rij[k] /= som;
      return rij;
    });
    this.rest = new Float32Array(this.half - 1);  // het staartje van het vorige stuk
    this.plek = this.half - 1;                    // waar het volgende monster ligt, geteld vanaf het begin van `rest`
  }

  /** @param {Float32Array} stuk @returns {Float32Array} op 16 kHz; de som van alle stukken klopt, een los stuk scheelt een monster */
  voed(stuk) {
    const x = new Float32Array(this.rest.length + stuk.length);
    x.set(this.rest); x.set(stuk, this.rest.length);
    const uit = [], n = 2 * this.half;
    let p = this.plek;
    for (;;) {
      let i = Math.floor(p), f = Math.round((p - i) * this.fasen);
      const a = i - this.half + 1;
      if (a + n > x.length) break;
      const rij = this.tabel[f];
      let som = 0;
      for (let k = 0; k < n; k++) som += x[a + k] * rij[k];
      uit.push(som);
      p += this.stap;
    }
    const weg = Math.min(x.length, Math.floor(p) - this.half + 1);
    this.rest = x.slice(weg);
    this.plek = p - weg;
    return Float32Array.from(uit);
  }
}
