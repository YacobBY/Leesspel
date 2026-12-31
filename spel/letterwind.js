// SPDX-License-Identifier: GPL-3.0-or-later
// Letters in de wind: iets te doen terwijl het spel of het oor nog binnenkomt. De wind blaast losse letters voorbij, en met een tik vang je ze op volgorde tot het woord er
// staat. Niets is fout: een andere letter wiebelt en waait door. Er is geen klok, en het mag op elk moment ophouden.
// Het draait in de pagina en niet in Godot, want het eerste wachten is voor Godot er is. Later vraagt het spel erom via de brug (spel/schermen/intro/plekje.gd).
//   begin({ lucht: () => [x, y, b, h], bord: element, opWoord })     lucht = waar ze waaien, in css-pixels; in het bord komen de vakjes en de woorden die er al zijn
//   bezig()     heeft het kind net nog een letter gevangen?       rond(ms)   een belofte: zijn woord mag af (hoogstens ms); speelt er niemand, dan meteen
//   stop()      nu ophouden                                       stand()    voor de proef

/** Woorden uit Klaverdal, van kort naar lang. Letters die er in elk letterboek hetzelfde uitzien, geen trema's en geen ij. */
const WOORDEN = [['wind', 'kaas', 'muis', 'boot', 'vos', 'gans', 'post', 'tent', 'put', 'soep', 'koek', 'das'],
  ['molen', 'strik', 'haven', 'toren', 'wagon', 'regen', 'trein', 'draak', 'tafel', 'feest', 'letter', 'sneeuw'],
  ['vlieger', 'kikker', 'bakker', 'konijn', 'heuvel', 'kasteel', 'theepot', 'schipper', 'vuurtoren', 'boomhut', 'postbode', 'windmolen']];
const ANDERS = 'aeioubdgklmnprstvw', KLEUREN = ['#cbb9e6', '#ffe9a8', '#f7c6d0', '#bfe0b4', '#cfe8ee'];
const MAAT = 58, PER_S = 50, OM_DE = 1100, MEEST = 8, STIL_MS = 7000;      // css-pixels; zo vlug waait een letter, op elk scherm even rustig
const NOTEN = [523.25, 587.33, 659.25, 783.99, 880, 1046.5, 1174.66, 1318.51, 1567.98];
const stil = new URLSearchParams(location.search).get('stil') === '1';
const maak = (soort, klas, tekst = '') => Object.assign(document.createElement(soort), { className: klas, textContent: tekst });
const kies = (l) => l[Math.floor(Math.random() * l.length)];

let nu = null;                              // het spelletje dat loopt
const gehad = [];                           // de gevangen woorden, ook van het vorige wachten
let klank = null;

function noot(hz, na = 0, duur = 0.22, sterk = 0.06) {
  if (stil) return;
  try {
    klank ??= new AudioContext();
    if (klank.state === 'suspended') klank.resume();
    const t = klank.currentTime + na, o = klank.createOscillator(), v = klank.createGain();
    o.type = 'triangle'; o.frequency.value = hz;
    v.gain.setValueAtTime(0.0001, t); v.gain.exponentialRampToValueAtTime(sterk, t + 0.015); v.gain.exponentialRampToValueAtTime(0.0001, t + duur);
    o.connect(v).connect(klank.destination); o.start(t); o.stop(t + duur + 0.02);
  } catch { /* dan zonder geluid */ }
}

export function begin({ lucht, bord, opWoord }) {
  stop();
  const s = nu = { lucht, bord, opWoord, woord: '', nr: 0, tikt: 0, laatste: false, eind: null, rijen: 0, baan: 0 };
  s.veld = maak('div', 'lw-lucht'); s.vak = maak('div', 'lw-bord'); s.rij = maak('div', 'lw-rij'); s.slinger = maak('div', 'lw-slinger');
  s.vak.append(maak('p', 'lw-zin', 'Vang het woord!'), s.rij, s.slinger);
  bord.append(s.vak); document.body.append(s.veld);
  s.leg = () => { const [x, y, b, h] = lucht(); Object.assign(s.veld.style, { left: x + 'px', top: y + 'px', width: b + 'px', height: h + 'px' }); s.b = b; s.h = h; };
  hang(s); nieuw(s);
  s.leg(); addEventListener('resize', s.leg);              // nu pas: de letters waaien onder het bord door, en dat heeft nu zijn hoogte
  s.klok = setInterval(() => waai(s), OM_DE); waai(s);
}

function nieuw(s) {
  const al = new Set(gehad), lijst = WOORDEN[gehad.length < 2 ? 0 : gehad.length < 6 ? 1 : 2], vrij = lijst.filter((w) => !al.has(w));
  s.woord = kies(vrij.length ? vrij : lijst); s.nr = 0;
  s.rij.replaceChildren(...[...s.woord].map((l) => maak('i', 'lw-vak', l)));
  s.rij.style.setProperty('--n', s.woord.length);
  wijs(s);
}
const wijs = (s) => [...s.rij.children].forEach((v, i) => { v.classList.toggle('vol', i < s.nr); v.classList.toggle('nu', i === s.nr); });
const hang = (s) => s.slinger.replaceChildren(...gehad.slice(-4).map((w, i) => { const e = maak('b', '', w); e.style.background = KLEUREN[(gehad.length - i) % 5]; return e; }));

/** Een volgende letter. Die het kind nu nodig heeft is er altijd, of komt meteen. */
function waai(s) {
  if (nu !== s || document.visibilityState === 'hidden' || s.nr >= s.woord.length) return;
  if (s.veld.childElementCount >= MEEST) { const l = s.veld.lastElementChild; if ([...s.veld.children].some((k) => k.dataset.l === s.woord[s.nr] && !k.weg)) return; l.remove(); }
  const nodig = s.woord[s.nr], er = [...s.veld.children].some((k) => k.dataset.l === nodig && !k.weg && k.getBoundingClientRect().left < s.veld.getBoundingClientRect().left + s.b * 0.6);
  const rest = [...s.woord.slice(s.nr + 1)], l = er ? kies(rest.length && Math.random() < 0.6 ? rest : [...ANDERS]) : nodig;
  // Elke baan is even vlug, en een letter begint pas als de vorige daar een eind weg is: zo ligt er nooit een over een ander heen.
  const k = maak('button', 'lw-letter'), banen = Math.max(2, Math.floor(s.h / (MAAT + 8))), links = s.veld.getBoundingClientRect().left;
  const vrij = [...Array(banen).keys()].filter((b) => ![...s.veld.children].some((o) => +o.dataset.baan === b && o.getBoundingClientRect().left < links + 14));
  if (!vrij.length) return;
  s.baan = kies(vrij.length > 1 ? vrij.filter((b) => b !== s.baan) : vrij); k.dataset.baan = s.baan;
  k.type = 'button'; k.dataset.l = l; k.append(maak('b', '', l)); k.firstChild.style.background = kies(KLEUREN);
  k.style.cssText = `top:${Math.round(s.baan * (s.h - MAAT) / Math.max(1, banen - 1))}px;--weg:${s.b + 2 * MAAT}px;--duur:${((s.b + 2 * MAAT) / PER_S).toFixed(2)}s;--dein:-${Math.random() * 2}s`;
  k.addEventListener('pointerdown', (e) => { e.preventDefault(); vang(s, k); });
  k.addEventListener('animationend', (e) => { if (e.target === k) k.remove(); });
  s.veld.append(k);
}

function vang(s, k) {
  if (nu !== s || k.weg) return;
  s.tikt = Date.now();
  if (k.dataset.l !== s.woord[s.nr]) {
    noot(220, 0, 0.12, 0.04);
    k.firstChild.animate([{ transform: 'rotate(0)' }, { transform: 'rotate(-16deg)' }, { transform: 'rotate(14deg)' }, { transform: 'rotate(0)' }], { duration: 320 });
    return;
  }
  k.weg = true;
  const van = k.getBoundingClientRect(), vak = s.rij.children[s.nr], naar = vak.getBoundingClientRect(), i = s.nr++;
  noot(NOTEN[Math.min(i, NOTEN.length - 1)]);
  const vlieg = k.firstChild.cloneNode(true); vlieg.className = 'lw-vlieg';
  Object.assign(vlieg.style, { left: van.left + 'px', top: van.top + 'px' });
  document.body.append(vlieg); k.remove();
  const af = () => { vlieg.remove(); if (nu !== s) return; wijs(s); if (s.nr === s.woord.length && i === s.nr - 1) woordAf(s); };
  const a = vlieg.animate([{ transform: 'none' }, { transform: `translate(${naar.left - van.left + (naar.width - van.width) / 2}px, ${naar.top - van.top + (naar.height - van.height) / 2}px) scale(${naar.width / van.width})` }],
    { duration: 260, easing: 'ease-in' });
  a.onfinish = a.oncancel = af;
  if (s.nr < s.woord.length) waai(s);
}

function woordAf(s) {
  gehad.push(s.woord);
  [0, 2, 4, 5].forEach((n, i) => noot(NOTEN[n], 0.08 + i * 0.09, 0.3));
  [...s.rij.children].forEach((v, i) => v.animate([{ transform: 'none' }, { transform: 'translateY(-12px)' }, { transform: 'none' }], { duration: 380, delay: i * 45 }));
  try { s.opWoord?.(s.woord, gehad.length); } catch (e) { console.error(e); }
  setTimeout(() => {
    if (nu !== s) return;
    if (s.laatste) { s.eind?.(); return; }
    hang(s); nieuw(s); s.leg(); waai(s);
  }, 1100);
}

/** Is het kind hier nu mee bezig? Na zeven tellen zonder tik niet meer. */
export const bezig = () => !!nu && nu.tikt > 0 && Date.now() - nu.tikt < STIL_MS;

export function rond(ms = 15000) {
  const s = nu;
  if (!s) return Promise.resolve();
  if (!bezig()) { stop(); return Promise.resolve(); }
  s.laatste = true;
  return new Promise((ok) => {
    s.eind = () => { stop(); ok(); };
    const t0 = Date.now(), kijk = setInterval(() => { if (nu !== s) { clearInterval(kijk); ok(); } else if (Date.now() - t0 > ms || !bezig()) { clearInterval(kijk); stop(); ok(); } }, 200);
  });
}

export function stop() {
  const s = nu;
  if (!s) return;
  nu = null;
  clearInterval(s.klok); removeEventListener('resize', s.leg);
  s.veld.remove(); s.vak.remove();
  document.querySelectorAll('.lw-vlieg').forEach((v) => v.remove());
  const k = klank; klank = null;
  if (k) setTimeout(() => k.close().catch(() => {}), 700);        // het laatste nootje mag uitklinken
}

export const stand = () => (nu ? { woord: nu.woord, nr: nu.nr, gehad: [...gehad], letters: [...nu.veld.children].map((k) => { const r = k.getBoundingClientRect(); return { l: k.dataset.l, x: r.x + r.width / 2, y: r.y + r.height / 2 }; }) } : null);

/** Op het wachtvel van de pagina (web/shell.html): de letters waaien door de lucht boven de heuvel, en de vakjes komen in het bord met de laadbalk. */
export function opWachtvel() {
  const raam = document.getElementById('raam'), bord = document.querySelector('#wacht .bord'), vlieger = document.querySelector('.vlieger s');
  if (!raam || !bord) return;
  setTimeout(() => {
    if (!document.contains(raam) || document.getElementById('wacht').hidden || window.leesSchil.laad?.ver() > 0.4) return;      // op een vlugge lijn is het laden zo voorbij
    begin({ bord, lucht: () => { const r = raam.getBoundingClientRect(), boek = document.documentElement.classList.contains('boek'); return [r.left, r.top + r.height * 0.03, r.width, r.height * (boek ? 0.72 : 0.52)]; },
      opWoord: () => vlieger?.animate([{ transform: 'rotate(0)' }, { transform: 'rotate(360deg)' }], { duration: 900, easing: 'ease-in-out', composite: 'add' }) });
  }, 1200);
}

window.leesSchil.letterwind = { begin, bezig, rond, stop, stand };        // voor de brug en de proef
