// SPDX-License-Identifier: GPL-3.0-or-later
// Een beurt: het kind leest een van de zinnen voor. Hier staat wat er kleurt, wanneer het kind klaar is en welke zin het was.
// Geen browser, geen klok: de tijd is het geluid dat binnenkwam. Daarom is dit in node te toetsen (proef/los.mjs).
const { LID, woorden, plekken, volg, deel, genoeg, kies } = await import(`./volg.js${new URL(import.meta.url).search}`);      // zie oor.js

export const HZ = 16000;

/** Zo lang stil terwijl de zin nog niet af is, maar het kind wel doorlas: het eind was niet te verstaan. */
export const STILTE_S = 3;
/** ... en zo lang als het stil bleef na het laatst gehoorde woord: het denkt na over het volgende, en krijgt de tijd. */
export const DENK_S = 5.5;
/** Zoveel s stem per letter van wat er nog kwam is doorlezen. Een vlot kind doet 0,06 s over een letter. */
const DOORLEES_S = 0.05;
/** ... of de herkenner schreef er nog iets anders achter, van minstens dit deel van de letters: "wat" voor "wel". */
const DOORLEES_DEEL = 0.8;
/** Zo lang duurt een gehoord woord op zijn minst, per letter, met wat naklank: de herkenner zet het einde vaak te vroeg. */
const LETTER_S = 0.07, NAKLANK_S = 0.4;
/** De herkenner kent de tekst, en schrijft in een stilte het volgende woord wel eens zelf op. Een woord telt alleen als er vanaf zijn begin iets klonk:
 *  twee tellen van 0,1 s in dit stuk (s voor en na het begin), en bij het laatste wat er klonk ook DOORLEES_S per letter: alleen de "m" is nog geen
 *  "maken". Hoort onze drempel dit kind bij de meeste woorden niet, dan telt alles. */
const KLONK_VOOR = 0.1, KLONK_NA = 0.8;
/** Een woord na een sprong vooruit (volg.js) kleurt pas als het vastligt of zo lang blijft staan: de eerste gok van de herkenner is er nog wel eens naast. */
const SPRONG_S = 0.8;
/** ... en een lidwoord zo lang: "de" en "het" gaan in die eerste gok het vaakst door elkaar. */
const LID_S = 0.6;
/** ... en zo lang als het laatste woord gehoord is en het genoeg woorden waren. */
export const STILTE_AF_S = 1;
/** Het laatste woord kleurt pas als het vastligt of zo lang blijft staan, en zo lang na alle woorden is de zin af. Achter het voorlaatste woord schrijft
 *  de herkenner het laatste er soms al even bij, voor het gezegd is. */
const VAST_S = 0.4;
/** Het is nooit stil in de kamer, maar de zin is uit en er komt al zo lang geen woord meer bij. */
const LAWAAI_S = 2.5;

export class Beurt {
  /** @param {{nr?: number, zinnen: string[], stilteS?: number, maxS?: number, vanaf?: number[]}} o */
  constructor({ nr = 0, zinnen, stilteS, maxS, vanaf = [] }) {
    this.nr = nr;
    this.zinnen = zinnen;
    this.stilteS = stilteS ?? STILTE_S;
    this.denkS = stilteS ?? DENK_S;
    this.vanaf = vanaf;            // zoveel woorden van elke zin las het kind al voor deze beurt
    // Een beginnende lezer doet over een woord ruim een seconde; niemand hoeft zich te haasten.
    this.maxS = maxS ?? Math.max(20, 8 + 2 * Math.max(...zinnen.map((z) => z.split(' ').length)));
    this._woorden = zinnen.map(plekken);
    this.raak = zinnen.map((z) => z.split(' ').map(() => false));
    this.anders = zinnen.map((z) => z.split(' ').map(() => false));     // daar klonk een ander lidwoord dan er staat
    this.gehoord = '';
    this.tijd = 0;                 // s geluid tot nu toe
    this.sterkte = 0;
    this.praat = false;
    this.reden = null;             // waarom de beurt voorbij is
    this._vast = []; this._los = [];
    this._ruis = 0.01;             // een gok: harder dan dit is meteen praten, ook in het eerste stukje
    this._laatst = null;           // het laatste moment (s) met stem; null = nog niets gezegd
    this._stem = [];               // alle momenten (s) met stem
    this._klank = [];              // ... en die waarop er iets klonk, hoe zacht ook
    this._gekleurd = 0;            // het laatste moment dat er een woord bij kleurde
    this._mag = zinnen.map((z) => z.split(' ').map(() => null));        // vanaf wanneer (s) een woord mag kleuren; null = het klinkt nu niet
    this._tot = zinnen.map(() => 0);         // tot zover (s) klonk het laatste woord dat bij de zin hoorde
    this._erna = zinnen.map(() => 0);        // zoveel letters schreef de herkenner daarna nog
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
    if (kracht > Math.max(0.002, this._ruis * 3.5)) { this._laatst = this.tijd; this._stem.push(this.tijd); }
    if (kracht > Math.max(0.001, this._ruis * 2)) this._klank.push(this.tijd);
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
    let alles = [...this._vast, ...this._los], vast = this._vast.length;
    this.gehoord = alles.map((w) => w.text).join(' ').replace(/\s+/g, ' ').trim();
    const lang = (w) => (w === alles.at(-1) ? 10 * DOORLEES_S * woorden(w.text).join('').length : 0);
    const echt = alles.filter((w) => this._klank.filter((t) => t > w.start - KLONK_VOOR && t <= w.start + KLONK_NA).length >= Math.max(2, lang(w)));
    if (echt.length > alles.length / 2) { vast = this._vast.filter((w) => echt.includes(w)).length; alles = echt; }
    // Een zacht pratend kind komt soms niet boven de ruis uit, maar de herkenner verstaat het wel: dat telt ook als praten.
    const eind = Math.min(this.tijd, alles.at(-1)?.end ?? 0);
    if (alles.length && eind > (this._laatst ?? 0)) this._laatst = eind;
    const g = [], van = [];                  // van[j] = bij welk woord van de herkenner g[j] hoort
    alles.forEach((w, k) => woorden(w.text).forEach((x) => { g.push(x); van.push(k); }));
    this.zinnen.forEach((z, i) => {
      const v = volg(z, g, this.vanaf[i]), laatst = Math.max(...v.bij), w = alles[van[laatst]];
      if (w) this._tot[i] = Math.max(w.end, w.start + LETTER_S * w.text.length);
      this._erna[i] = laatst < 0 ? 0 : g.slice(laatst + 1).join('').length;
      this.anders[i] = v.anders;
      v.raak.forEach((r, j) => {
        if (!r) this._mag[i][j] = null;
        else if (van[v.bij[j]] < vast) this._mag[i][j] = 0;
        else if (v.sprong[j]) this._mag[i][j] ??= this.tijd + SPRONG_S;
        else this._mag[i][j] = Math.min(this._mag[i][j] ?? Infinity, this.tijd + (LID.has(this._woorden[i][j]) ? LID_S : j === v.raak.length - 1 ? VAST_S : 0));
      });
      this._kleur();
      // Heel = elk woord is gekleurd, of klinkt nu (ook een ander lidwoord telt), en het laatste staat ook nu nog in de tekst.
      if (!v.raak.at(-1) && !v.anders.at(-1) || this._mag[i].some((t, j) => t === null && !this.raak[i][j] && !v.anders[j])) this._vol[i] = null;
      else this._vol[i] ??= this.tijd;
    });
    return this._kijk();
  }

  /** Kleurt wat mag. Een gekleurd woord gaat nooit terug. */
  _kleur(tot = this.tijd) {
    this._mag.forEach((rij, i) => rij.forEach((t, j) => {
      if (t === null || this.raak[i][j] || tot < t - 1e-6) return;
      this.raak[i][j] = true; this._gekleurd = this.tijd;
    }));
  }

  /** Las het kind na het laatst gehoorde woord van zin i nog door, maar was het niet te verstaan? Zo niet, dan is het stil omdat het nadenkt. */
  doorgelezen(i) {
    const laatste = this.raak[i].lastIndexOf(true), rest = this._woorden[i].slice(laatste + 1).join('').length;
    return laatste < 0 || this._erna[i] >= DOORLEES_DEEL * Math.max(1, rest) || this._stem.filter((t) => t > this._tot[i] + NAKLANK_S).length / 10 >= DOORLEES_S * rest;
  }

  _kijk() {
    if (this.reden) return this.reden;
    this._kleur();
    const stil = this.stil;
    this.praat = this._laatst !== null && stil < 0.35;
    if (this.vol !== null && this.tijd - this.vol >= VAST_S - 1e-6) this.reden = 'alles';
    else if (this._laatst !== null) {
      const i = this.raak.reduce((a, r, b) => (deel(r) > deel(this.raak[a]) ? b : a), 0);
      const af = (this.raak[i].at(-1) || this.anders[i].at(-1)) && genoeg(this.raak[i]);
      const net = af && this._vol[i] !== null && this.tijd - this._gekleurd < VAST_S;       // alles staat er, het laatste nog maar net: het spel rondt zelf af
      if (!net && stil >= (af ? Math.min(STILTE_AF_S, this.stilteS) : this.doorgelezen(i) ? this.stilteS : this.denkS) - 1e-6) this.reden = 'stilte';
      else if (af && this.tijd - this._gekleurd >= Math.max(LAWAAI_S, STILTE_AF_S)) this.reden = 'stilte';
    }
    if (!this.reden && this.tijd >= this.maxS) this.reden = 'te lang';
    return this.reden;
  }

  /** De tussenstand, zoals het spel hem krijgt. */
  stand() {
    return {
      nr: this.nr,
      zinnen: this.raak.map((raak, i) => ({
        raak: [...raak], anders: raak.map((r, j) => !r && this.anders[i][j]), doorgelezen: this.doorgelezen(i),
        komt: raak.map((r, j) => !r && this._mag[i][j] !== null),          // gehoord, maar het kleurt nog niet: het spel laat zien dat het eraan komt
        aantal: raak.filter(Boolean).length, totaal: raak.length,
      })),
      praat: this.praat, sterkte: this.sterkte, gehoord: this.gehoord,
    };
  }

  /** De uitslag. `reden` alleen als de beurt van buiten is afgerond ('knop', 'fout'). */
  uitslag(reden = this.reden) {
    this._kleur(Infinity);                   // er komt niets meer: wat nu klinkt telt
    const keuze = kies(this.raak);
    return { ...this.stand(), praat: false, keuze, zeker: keuze < 0 ? 0 : deel(this.raak[keuze]), reden };
  }
}
