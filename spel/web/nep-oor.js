// SPDX-License-Identifier: GPL-3.0-or-later
// Het nep-oor (?oor=nep): hetzelfde gezicht als het echte, zonder microfoon en zonder model. Bestuurd met window.nepOor:
//   nepOor.lees(1)        leest de 1e zin op het scherm voor, woord voor woord
//   nepOor.lees(1, 0.6)   ... en het oor verstaat maar 60 % van de woorden
//   nepOor.stil()         het kind zegt niets
//   nepOor.stuk()         het oor gaat stuk, midden in een beurt
// ?traag=5000   het laden duurt zo lang (ms)      ?laadt=niet   het laden mislukt de eerste keer
const vraag = new URLSearchParams(location.search), per = 60;                       // ms per woord
let beurt = null, nr = 0, mislukt = vraag.get('laadt') === 'niet';
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms));
const stand = (praat) => ({ nr: beurt.nr, zinnen: beurt.raak.map((raak) => ({ raak: [...raak], aantal: raak.filter(Boolean).length, totaal: raak.length })),
  praat, sterkte: praat ? 0.4 : 0, gehoord: '(nep)' });
function rond(reden, keuze = -1) {
  if (!beurt) return;
  const b = beurt, u = { ...stand(false), keuze, zeker: keuze < 0 ? 0 : 1, reden };
  beurt = null; b.opKlaar?.(u);
}
export const Oor = {
  async laad({ voortgang } = {}) {
    const ms = +vraag.get('traag') || 0;
    for (let i = 1; i < 10 && ms; i++) { voortgang?.(i, 10); await slaap(ms / 10); }
    if (mislukt) { mislukt = false; throw new Error('nep: laden mislukt'); }
    voortgang?.(1, 1);
    return { draden: 0, uitOpslag: true };
  },
  async open() {},
  luister(zinnen, o = {}) { beurt = { ...o, nr: ++nr, raak: zinnen.map((z) => z.split(' ').map(() => false)) }; return nr; },
  klaar() { rond('knop'); },
  stop() { beurt = null; },
  sluit() {},
};
window.nepOor = {
  async lees(welke = 1, deel = 1) {
    const b = beurt, raak = b?.raak[welke - 1];
    if (!raak) throw new Error(`het oor luistert niet naar een zin ${welke}`);
    for (let i = 0; i < raak.length; i++) {
      await slaap(per);
      if (beurt !== b) return;
      raak[i] = i < Math.round(raak.length * deel);
      b.opTussen?.(stand(true));
    }
    rond(deel === 1 ? 'alles' : 'stilte', deel >= 0.5 ? welke - 1 : -1);
  },
  stil() { rond('stilte'); },
  stuk() { rond('fout'); },
};
