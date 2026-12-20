// Kladscript: maakt tmp/richtingen.html met zes keer hetzelfde spelmoment in een andere stijl.
// node maak.js && node foto_alle.js
const fs = require('fs');

const ZINNEN = ['Waar stond de taart?', 'Ik zag een hond met slagroom.', 'Zullen we samen zoeken?'];
const BALLON = 'O nee! Mijn taart is weg.<br>Weet jij waar hij is?';

// ---------------------------------------------------------------- de vos (getekend)
// Oorsprong: tussen de voeten. De vos is ongeveer 130 breed en 235 hoog.
function vos(k) {
  // k: {lijn, dik, oranje, donker, wit, schort, oogwit, groep(fn)}
  const s = k.lijn ? `stroke="${k.lijn}" stroke-width="${k.dik}" stroke-linejoin="round" stroke-linecap="round"` : '';
  const g = (inhoud) => `<g ${k.deel || ''}>${inhoud}</g>`;
  const arm = (x1, y1, x2, y2) =>
    (k.lijn ? `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${k.lijn}" stroke-width="${15 + 2 * k.dik}" stroke-linecap="round"/>` : '') +
    `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${k.oranje}" stroke-width="15" stroke-linecap="round"/>` +
    `<circle cx="${x2}" cy="${y2}" r="9.5" fill="${k.donker}" ${s}/>`;
  return `
  ${g(`<path d="M22 -28 C70 -10 112 -52 92 -118 C86 -92 62 -84 30 -78 Z" fill="${k.oranje}" ${s}/>
       <path d="M92 -118 C97 -96 94 -78 84 -62 C76 -76 66 -84 60 -86 C76 -92 88 -102 92 -118 Z" fill="${k.wit}" ${s}/>`)}
  ${g(`<ellipse cx="-19" cy="-5" rx="17" ry="9" fill="${k.donker}" ${s}/><ellipse cx="19" cy="-5" rx="17" ry="9" fill="${k.donker}" ${s}/>`)}
  ${g(arm(-30, -92, -54, -58))}
  ${g(`<path d="M-39 -10 C-50 -62 -32 -112 0 -112 C32 -112 50 -62 39 -10 Z" fill="${k.oranje}" ${s}/>`)}
  ${g(`<path d="M-27 -14 C-31 -50 -28 -78 -22 -96 L22 -96 C28 -78 31 -50 27 -14 Z" fill="${k.schort}" ${s}/>
       <rect x="-11" y="-52" width="22" height="17" rx="3" fill="none" stroke="${k.lijn || k.schortlijn}" stroke-width="${k.lijn ? k.dik * 0.6 : 1.6}"/>`)}
  ${g(arm(30, -92, 60, -122))}
  ${g(`<path d="M-50 -186 L-50 -246 L-12 -208 Z" fill="${k.oranje}" ${s}/><path d="M50 -186 L50 -246 L12 -208 Z" fill="${k.oranje}" ${s}/>
       <path d="M-45 -200 L-45 -232 L-25 -211 Z" fill="${k.donker}"/><path d="M45 -200 L45 -232 L25 -211 Z" fill="${k.donker}"/>`)}
  ${g(`<path d="M0 -214 C32 -214 54 -194 55 -168 L72 -146 C54 -122 28 -108 0 -108 C-28 -108 -54 -122 -72 -146 L-55 -168 C-54 -194 -32 -214 0 -214 Z" fill="${k.oranje}" ${s}/>
       <path d="M0 -158 C-14 -156 -34 -148 -68 -146 C-52 -124 -27 -111 0 -111 C27 -111 52 -124 68 -146 C34 -148 14 -156 0 -158 Z" fill="${k.wit}"/>`)}
  ${k.ogen || `
  <ellipse cx="-22" cy="-170" rx="10.5" ry="13" fill="${k.oogwit}" ${s}/><ellipse cx="22" cy="-170" rx="10.5" ry="13" fill="${k.oogwit}" ${s}/>
  <circle cx="-20" cy="-167" r="6" fill="#2b1d1a"/><circle cx="20" cy="-167" r="6" fill="#2b1d1a"/>
  <circle cx="-22" cy="-170" r="2.2" fill="#fff"/><circle cx="18" cy="-170" r="2.2" fill="#fff"/>
  <path d="M-36 -188 L-14 -194" stroke="${k.donker}" stroke-width="3.5" stroke-linecap="round"/><path d="M36 -188 L14 -194" stroke="${k.donker}" stroke-width="3.5" stroke-linecap="round"/>`}
  <ellipse cx="0" cy="-144" rx="8" ry="6" fill="#2b1d1a"/>
  <ellipse cx="0" cy="-125" rx="8" ry="7" fill="${k.mond || '#7a2f2a'}" ${k.lijn ? `stroke="${k.lijn}" stroke-width="${k.dik * 0.7}"` : ''}/>
  ${g(`<rect x="-24" y="-226" width="48" height="14" rx="3" fill="${k.muts || '#fff'}" ${s}/>
       <path d="M-24 -224 C-44 -232 -36 -262 -14 -254 C-8 -272 16 -270 18 -254 C40 -260 44 -232 24 -224 Z" fill="${k.muts || '#fff'}" ${s}/>`)}`;
}

// ---------------------------------------------------------------- 1. tekenfilm
function r1() {
  const L = '#3b2433', s = `stroke="${L}" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"`;
  const steen = [[40, 420], [120, 470], [300, 430], [330, 480], [200, 492], [70, 492], [260, 468]]
    .map(([x, y]) => `<ellipse cx="${x}" cy="${y}" rx="22" ry="8" fill="#eec77d"/>`).join('');
  return `<defs>
    <linearGradient id="lucht1" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3fa9f5"/><stop offset="1" stop-color="#c8f0ff"/></linearGradient></defs>
  <rect width="360" height="400" fill="url(#lucht1)"/>
  <g fill="#fff" ${s}><path d="M20 205 q5 -22 28 -16 q10 -18 30 -6 q22 -4 20 22 Z"/><path d="M255 190 q8 -20 28 -12 q14 -16 30 0 q20 0 16 22 Z" transform="translate(10 6)"/></g>
  <path d="M-10 350 Q70 270 170 330 Q250 280 370 340 L370 420 L-10 420 Z" fill="#6cc24a" ${s}/>
  <!-- huizen -->
  <g ${s}>
    <path d="M282 372 L290 286 L352 290 L352 372 Z" fill="#7fd0c7"/><path d="M280 292 L324 240 L366 292 Z" fill="#8456c9"/>
    <path d="M308 372 L308 332 Q322 318 336 332 L336 372 Z" fill="#b8703a"/>
  </g>
  <!-- boom -->
  <g ${s}><path d="M150 372 L154 318 L166 318 L170 372 Z" fill="#9a5b2c"/><path d="M118 316 q-12 -34 22 -40 q8 -30 38 -14 q30 -6 26 26 q18 22 -10 34 q-40 14 -76 -6 Z" fill="#3fae49"/></g>
  <rect y="372" width="360" height="140" fill="#f7dc9c"/><path d="M0 372 H360" ${s}/>${steen}
  <!-- kraam met een leeg bord -->
  <g ${s}>
    <rect x="22" y="282" width="7" height="118" fill="#b8703a"/><rect x="141" y="282" width="7" height="118" fill="#b8703a"/>
    <path d="M10 292 L22 254 L148 254 L160 292 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 Z" fill="#fff"/>
    <g fill="#ff5a5f" stroke="none"><path d="M35 292 L43 254 L64 254 L60 292 q-12 14 -25 0Z"/><path d="M85 292 L85 254 L106 254 L110 292 q-12 14 -25 0Z"/><path d="M135 292 L127 254 L148 254 L160 292 q-12 14 -25 0Z"/></g>
    <path d="M10 292 L22 254 L148 254 L160 292 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 q-12 14 -25 0 Z" fill="none"/>
    <path d="M12 400 L158 400 L152 462 L18 462 Z" fill="#ff9d3c"/><rect x="8" y="388" width="154" height="14" rx="4" fill="#ffc45e"/>
    <ellipse cx="86" cy="384" rx="36" ry="8" fill="#fff"/>
  </g>
  <g fill="#b8703a"><circle cx="72" cy="383" r="2.2"/><circle cx="90" cy="386" r="2"/><circle cx="101" cy="382" r="1.8"/><circle cx="82" cy="381" r="1.5"/></g>
  <text x="85" y="438" text-anchor="middle" font-family="Comic Sans MS" font-weight="bold" font-size="20" fill="#fff" stroke="${L}" stroke-width="1">TAART</text>
  <ellipse cx="236" cy="462" rx="62" ry="10" fill="#d9b566"/>
  <g transform="translate(236 462)">${vos({ lijn: L, dik: 3, oranje: '#ff8a2b', donker: '#5a2d1c', wit: '#fff', schort: '#8fd3ff', oogwit: '#fff' })}</g>`;
}

// ---------------------------------------------------------------- 2. knipkunst, kijkdoos
function r2() {
  const sch = 'filter="url(#sch2)"';
  const schulp = (y, kleur, n = 9, r = 24) => {
    let d = `M-10 ${y}`;
    for (let i = 0; i < n; i++) d += ` a${r} ${r} 0 0 1 ${r * 2} 0`;
    return `<path d="${d} V520 H-10 Z" fill="${kleur}" ${sch}/>`;
  };
  const huis = (x, y, b, h, muur, dak) => `<g ${sch}><rect x="${x}" y="${y}" width="${b}" height="${h}" fill="${muur}"/></g>
    <g ${sch}><path d="M${x - 8} ${y + 4} L${x + b / 2} ${y - 40} L${x + b + 8} ${y + 4} Z" fill="${dak}"/></g>
    <rect x="${x + b / 2 - 9}" y="${y + 18}" width="18" height="20" fill="#fff6dd" ${sch}/>`;
  return `<defs>
    <filter id="sch2" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="3" stdDeviation="2.2" flood-color="#2a1a10" flood-opacity=".38"/></filter>
    <filter id="korrel2"><feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="2" seed="4"/><feColorMatrix values="0 0 0 0 0.35  0 0 0 0 0.25  0 0 0 0 0.15  0 0 0 0.5 -0.12"/></filter>
    <filter id="vezel2"><feTurbulence type="fractalNoise" baseFrequency="0.02 0.5" numOctaves="2" seed="9"/><feColorMatrix values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0 0 0 0.35 -0.1"/></filter>
  </defs>
  <rect width="360" height="780" fill="#a9d6d3"/>
  <!-- wolken aan een draadje -->
  <g stroke="#fff" stroke-width="1"><line x1="62" y1="0" x2="62" y2="186"/><line x1="296" y1="0" x2="296" y2="170"/></g>
  <g fill="#fdf8ec" ${sch}><path d="M30 208 a16 16 0 0 1 16 -18 a20 20 0 0 1 36 2 a14 14 0 0 1 14 16 Z"/><path d="M262 192 a16 16 0 0 1 16 -18 a20 20 0 0 1 36 2 a14 14 0 0 1 14 16 Z"/></g>
  <circle cx="186" cy="236" r="30" fill="#f6c453" ${sch}/>
  ${schulp(322, '#5f9e8f', 7, 30)}
  ${huis(184, 290, 62, 90, '#e9967a', '#8a4b3c')}${huis(262, 304, 70, 80, '#f1c75b', '#c2603f')}
  <g ${sch}><rect x="150" y="320" width="9" height="60" fill="#7a5238"/></g><g ${sch}><path d="M154 252 L186 330 L122 330 Z" fill="#3f7f63"/></g>
  ${schulp(384, '#e6cfa3', 10, 20)}
  <!-- kraam -->
  <g ${sch}><rect x="24" y="286" width="7" height="120" fill="#7a5238"/><rect x="140" y="286" width="7" height="120" fill="#7a5238"/></g>
  <g ${sch}><path d="M12 262 H160 V292 l-12.3 12 l-12.3 -12 l-12.3 12 l-12.3 -12 l-12.3 12 l-12.3 -12 l-12.3 12 l-12.3 -12 l-12.3 12 l-12.3 -12 l-12.3 12 l-12.3 -12 Z" fill="#d9534f"/></g>
  <g fill="#fdf8ec"><rect x="36.6" y="262" width="24.6" height="30"/><rect x="85.8" y="262" width="24.6" height="30"/><rect x="135" y="262" width="24.6" height="30"/></g>
  <g ${sch}><rect x="14" y="398" width="146" height="66" fill="#c98a4b"/></g><g ${sch}><rect x="8" y="388" width="158" height="14" fill="#e8b676"/></g>
  <g ${sch}><ellipse cx="86" cy="385" rx="34" ry="7" fill="#fdf8ec"/></g>
  <g fill="#7a5238"><circle cx="74" cy="384" r="2"/><circle cx="92" cy="386" r="2"/><circle cx="100" cy="383" r="1.6"/></g>
  <g ${sch}><rect x="50" y="418" width="74" height="26" fill="#fdf8ec" transform="rotate(-3 87 431)"/></g>
  <text x="87" y="438" text-anchor="middle" font-family="Ubuntu" font-weight="bold" font-size="17" fill="#8a4b3c" transform="rotate(-3 87 431)">TAART</text>
  <g transform="translate(236 462)">${vos({ deel: sch, oranje: '#e07b39', donker: '#5b3a2e', wit: '#fdf8ec', schort: '#7fb7be', schortlijn: '#4f8a92', muts: '#fdf8ec', mond: '#8a4b3c',
    ogen: '<circle cx="-21" cy="-168" r="6.5" fill="#2b1d1a"/><circle cx="21" cy="-168" r="6.5" fill="#2b1d1a"/><path d="M-36 -186 L-14 -192" stroke="#5b3a2e" stroke-width="3.5" stroke-linecap="round"/><path d="M36 -186 L14 -192" stroke="#5b3a2e" stroke-width="3.5" stroke-linecap="round"/>' })}</g>
  <rect y="500" width="360" height="280" fill="#8a5a3c" filter="url(#sch2)"/>
  <!-- papierkorrel over alles, en de rand van de doos -->
  <rect width="360" height="780" filter="url(#korrel2)" style="mix-blend-mode:multiply"/>
  <rect width="360" height="780" filter="url(#vezel2)" opacity=".5" style="mix-blend-mode:soft-light"/>
  <path d="M0 0 H360 V780 H0 Z M12 12 V768 H348 V12 Z" fill="#b98a5e" fill-rule="evenodd" filter="url(#sch2)"/>`;
}

// ---------------------------------------------------------------- 3. prentenboek
function r3() {
  const p = 'stroke="#6b5140" stroke-width="1.3" fill="none" stroke-linecap="round" filter="url(#wiebel3)"';
  const v = 'filter="url(#verf3)"';
  return `<defs>
    <filter id="verf3" x="-10%" y="-10%" width="120%" height="120%">
      <feTurbulence type="fractalNoise" baseFrequency="0.035" numOctaves="3" seed="3" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="9" result="d"/><feGaussianBlur in="d" stdDeviation="1.1" result="b"/>
      <feTurbulence type="fractalNoise" baseFrequency="0.6" numOctaves="2" seed="8" result="k"/>
      <feColorMatrix in="k" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 -0.9 1.05" result="gat"/>
      <feComposite in="b" in2="gat" operator="in"/>
    </filter>
    <filter id="wiebel3"><feTurbulence type="fractalNoise" baseFrequency="0.06" numOctaves="2" seed="5"/><feDisplacementMap in="SourceGraphic" scale="3.5"/></filter>
    <filter id="papier3"><feTurbulence type="fractalNoise" baseFrequency="0.7" numOctaves="3" seed="2"/><feColorMatrix values="0 0 0 0 0.45  0 0 0 0 0.35  0 0 0 0 0.2  0 0 0 0.35 -0.1"/></filter>
    <radialGradient id="vlek3" cx=".5" cy=".5" r=".5"><stop offset=".72" stop-color="#fff" stop-opacity="1"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
    <mask id="rand3"><ellipse cx="180" cy="340" rx="205" ry="190" fill="url(#vlek3)"/></mask>
  </defs>
  <rect width="360" height="780" fill="#fbf4e4"/>
  <g mask="url(#rand3)">
    <g ${v}>
      <path d="M-20 170 H380 V360 H-20 Z" fill="#cfe4e6" opacity=".9"/>
      <path d="M-20 340 Q80 280 180 322 Q270 286 380 330 V400 H-20 Z" fill="#b9cf9a"/>
      <path d="M284 372 V298 H350 V372 Z" fill="#e7c3b5"/><path d="M276 300 L317 252 L358 300 Z" fill="#8f9fb5"/>
      <path d="M152 372 V318 H164 V372 Z" fill="#a98466"/><ellipse cx="158" cy="296" rx="38" ry="34" fill="#8fb07a"/>
      <path d="M-20 372 H380 V520 H-20 Z" fill="#ecdcbb"/>
      <path d="M12 262 H160 L166 296 H6 Z" fill="#e2a39a"/>
      <path d="M14 398 H160 V464 H14 Z" fill="#d9a877"/><path d="M8 388 H166 V402 H8 Z" fill="#edc998"/>
      <ellipse cx="236" cy="464" rx="58" ry="8" fill="#cdb88f"/>
    </g>
    <g ${p}>
      <path d="M284 372 V298 H350 V372 M276 300 L317 252 L358 300 M306 372 v-36 q12 -12 24 0 v36"/>
      <path d="M152 372 V320 M164 372 V320 M124 300 q-6 -34 26 -36 q22 -18 40 4 q18 10 6 34 q-8 22 -40 20 q-26 2 -32 -22"/>
      <path d="M0 372 H12 M166 372 H360 M26 296 V388 M144 296 V388 M12 262 H160 L166 296 H6 Z M45 262 L41 296 M78 262 L76 296 M111 262 L113 296 M14 400 V464 H160 V400 M8 388 H166 V402 H8 Z"/>
      <ellipse cx="86" cy="385" rx="33" ry="6.5"/><path d="M74 384 h1 M90 386 h1 M99 383 h1" stroke-width="2.5"/>
      <path d="M30 196 q8 -16 24 -8 q14 -10 22 6 M270 206 q8 -14 22 -6 q12 -8 20 6"/>
    </g>
    <text x="87" y="440" text-anchor="middle" font-family="Georgia" font-style="italic" font-size="19" fill="#6b5140">taart</text>
    <g transform="translate(236 464)">
      <g>${vos({ oranje: '#fbf4e4', donker: '#fbf4e4', wit: '#fbf4e4', schort: '#fbf4e4', schortlijn: 'none', muts: '#fbf4e4', mond: '#fbf4e4', ogen: ' ' })}</g>
      <g ${v}>${vos({ oranje: '#e39a5c', donker: '#7b5646', wit: '#fbf4e4', schort: '#b7d3dc', schortlijn: 'none', muts: '#fffdf6', mond: '#a8625a', ogen: ' ' })}</g>
      <g ${p}>
        <path d="M0 -214 C32 -214 54 -194 55 -168 L72 -146 C54 -122 28 -108 0 -108 C-28 -108 -54 -122 -72 -146 L-55 -168 C-54 -194 -32 -214 0 -214 M-50 -186 L-50 -246 L-14 -210 M50 -186 L50 -246 L14 -210"/>
        <path d="M-39 -12 C-50 -62 -34 -106 -18 -110 M39 -12 C50 -62 34 -106 18 -110 M-27 -14 C-31 -50 -28 -78 -22 -96 L22 -96 C28 -78 31 -50 27 -14 M22 -28 C70 -10 112 -52 92 -118 C86 -92 62 -84 40 -80"/>
        <path d="M-24 -224 C-44 -232 -36 -262 -14 -254 C-8 -272 16 -270 18 -254 C40 -260 44 -232 24 -224 M-24 -213 H24"/>
      </g>
      <circle cx="-21" cy="-168" r="4.5" fill="#3b2a22"/><circle cx="21" cy="-168" r="4.5" fill="#3b2a22"/>
      <path d="M-34 -184 L-14 -190 M34 -184 L14 -190" stroke="#6b5140" stroke-width="1.8" stroke-linecap="round"/>
      <ellipse cx="0" cy="-144" rx="6.5" ry="5" fill="#3b2a22"/>
    </g>
  </g>
  <rect width="360" height="780" filter="url(#papier3)" style="mix-blend-mode:multiply"/>`;
}

// ---------------------------------------------------------------- 4 en 5. de platen van het rekenspel
function vloer(id, a, b, lijn, tw) {
  return `<pattern id="${id}" width="${tw}" height="${tw / 2}" patternUnits="userSpaceOnUse">
    <rect width="${tw}" height="${tw / 2}" fill="${a}"/><path d="M0 ${tw / 4} L${tw / 2} 0 L${tw} ${tw / 4} L${tw / 2} ${tw / 2} Z" fill="${b}"/>
    ${lijn ? `<path d="M0 ${tw / 4} L${tw / 2} 0 L${tw} ${tw / 4} L${tw / 2} ${tw / 2} Z" fill="none" stroke="${lijn}" stroke-width="1"/>` : ''}</pattern>`;
}
const plaat = (stijl, naam, x, y, z, flip) => {
  const { w, h } = maten[`${stijl}_${naam}`];
  const b = w * z, hh = h * z;                       // x,y = midden onder
  const tf = flip ? `transform="translate(${2 * x} 0) scale(-1 1)"` : '';
  return `<image href="platen/${stijl}_${naam}.png" x="${x - b / 2}" y="${y - hh}" width="${b}" height="${hh}" ${tf} ${stijl === 'pixel' ? 'style="image-rendering:pixelated"' : ''}/>`;
};
const maten = {};
function leesMaten() {
  for (const f of fs.readdirSync(__dirname + '/platen')) {
    const b = fs.readFileSync(__dirname + '/platen/' + f);
    maten[f.replace('.png', '')] = { w: b.readUInt32BE(16), h: b.readUInt32BE(20) };
  }
}
function r4() {
  const z = 0.34, P = (n, x, y, f) => plaat('voxel', n, x, y, z, f);
  return `<defs>${vloer('vl4', '#f3e3c4', '#ecd8b4', null, 48)}
    <linearGradient id="lucht4" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#bfe3f2"/><stop offset="1" stop-color="#fdf3df"/></linearGradient></defs>
  <rect width="360" height="520" fill="url(#lucht4)"/>
  <path d="M-10 356 L180 262 L370 356 L370 520 L-10 520 Z" fill="url(#vl4)"/>
  <path d="M-10 356 L180 262 L370 356" fill="none" stroke="#d9c39a" stroke-width="3"/>
  ${P('boom', 64, 318)}${P('boom', 300, 322, true)}
  ${P('bloemstruik', 232, 300)}${P('hekx', 120, 302)}
  ${P('hoedenkraam', 92, 440)}${P('koekbord', 112, 404)}
  ${P('pompoenen', 318, 404)}${P('pol1', 30, 470)}${P('pol0', 336, 490)}
  ${plaat('voxel', 'vos_rust_bakker', 236, 480, 0.42, true)}`;
}
function r5() {
  const P = (n, x, y, f) => plaat('pixel', n, Math.round(x), Math.round(y), 1, f);
  return `<defs>${vloer('vl5', '#f6e6c8', '#f0dab6', '#e3c99c', 32)}</defs>
  <rect width="360" height="520" fill="#cfe8ee"/>
  <g fill="#fff" shape-rendering="crispEdges"><path d="M30 196 h40 v6 h8 v6 h-56 v-6 h8 Z M262 214 h34 v6 h8 v6 h-50 v-6 h8 Z"/></g>
  <path d="M-12 356 L180 260 L372 356 L372 520 L-12 520 Z" fill="url(#vl5)" shape-rendering="crispEdges"/>
  ${P('boom', 60, 322)}${P('boom', 302, 326, true)}
  ${P('bloemstruik', 236, 304)}${P('hekx', 122, 306)}
  ${P('hoedenkraam', 92, 444)}${P('koekbord', 114, 406)}
  ${P('pompoenen', 314, 408)}${P('pol1', 30, 472)}${P('pol0', 336, 492)}
  ${plaat('pixel', 'vos_rust_bakker', 238, 482, 1, true)}`;
}

// ---------------------------------------------------------------- 6. vlakke vormen
function r6() {
  const O = '#ff7a3d', D = '#2d2a4a', W = '#fff8ee';
  return `<rect width="360" height="780" fill="#ffd166"/>
  <circle cx="180" cy="372" r="150" fill="#ffb84d"/>
  <g fill="#fff8ee"><rect x="20" y="196" width="70" height="20" rx="10"/><rect x="270" y="210" width="60" height="18" rx="9"/></g>
  <rect x="188" y="286" width="72" height="90" fill="#ef476f"/><path d="M180 286 L224 236 L268 286 Z" fill="${D}"/><rect x="214" y="304" width="20" height="24" rx="10" fill="#ffd166"/>
  <rect x="270" y="304" width="74" height="72" fill="#06b6a4"/><path d="M262 304 L307 258 L352 304 Z" fill="${D}"/><path d="M296 376 v-30 a11 11 0 0 1 22 0 v30 Z" fill="${D}"/>
  <rect x="152" y="320" width="8" height="56" fill="${D}"/><circle cx="156" cy="300" r="34" fill="#06b6a4"/>
  <rect y="372" width="360" height="420" fill="#fff8ee"/>
  <!-- kraam -->
  <rect x="26" y="290" width="6" height="110" fill="${D}"/><rect x="140" y="290" width="6" height="110" fill="${D}"/>
  <path d="M12 262 H160 V290 a12.33 12.33 0 0 1 -24.66 0 a12.33 12.33 0 0 1 -24.66 0 a12.33 12.33 0 0 1 -24.66 0 a12.33 12.33 0 0 1 -24.66 0 a12.33 12.33 0 0 1 -24.66 0 a12.33 12.33 0 0 1 -24.66 0 Z" fill="#ef476f"/>
  <g fill="#fff8ee"><path d="M36.66 262 h24.66 v28 a12.33 12.33 0 0 1 -24.66 0 Z"/><path d="M86 262 h24.66 v28 a12.33 12.33 0 0 1 -24.66 0 Z"/><path d="M135.33 262 h24.66 v28 a12.33 12.33 0 0 1 -24.66 0 Z"/></g>
  <rect x="14" y="396" width="146" height="68" fill="#06b6a4"/><rect x="8" y="386" width="158" height="14" rx="7" fill="${D}"/>
  <rect x="54" y="376" width="64" height="8" rx="4" fill="#ef476f"/>
  <g fill="${D}"><circle cx="72" cy="371" r="2.5"/><circle cx="88" cy="372" r="2"/><circle cx="100" cy="370" r="2.5"/></g>
  <text x="87" y="438" text-anchor="middle" font-family="Ubuntu" font-weight="bold" font-size="18" fill="#fff8ee" letter-spacing="2">TAART</text>
  <!-- de vos, uit cirkels en driehoeken -->
  <g transform="translate(236 464)">
    <ellipse cx="0" cy="0" rx="60" ry="8" fill="#f3e3c4"/>
    <g transform="rotate(32 30 -30)"><ellipse cx="30" cy="-74" rx="22" ry="50" fill="${O}"/><ellipse cx="30" cy="-104" rx="14" ry="19" fill="${W}"/></g>
    <rect x="-32" y="-12" width="26" height="12" rx="6" fill="${D}"/><rect x="6" y="-12" width="26" height="12" rx="6" fill="${D}"/>
    <path d="M-38 -8 V-74 a38 38 0 0 1 76 0 V-8 Z" fill="${O}"/>
    <path d="M-24 -8 V-66 a24 24 0 0 1 48 0 V-8 Z" fill="#06b6a4"/>
    <circle cx="-46" cy="-52" r="10" fill="${D}"/><circle cx="52" cy="-96" r="10" fill="${D}"/>
    <path d="M-62 -200 L-62 -262 L-14 -214 Z" fill="${O}"/><path d="M62 -200 L62 -262 L14 -214 Z" fill="${O}"/>
    <path d="M-55 -216 L-55 -246 L-33 -223 Z" fill="${D}"/><path d="M55 -216 L55 -246 L33 -223 Z" fill="${D}"/>
    <path d="M-62 -208 H62 L0 -106 Z" fill="${O}" stroke="${O}" stroke-width="16" stroke-linejoin="round"/>
    <path d="M-40 -164 L0 -144 L40 -164 L0 -106 Z" fill="${W}" stroke="${W}" stroke-width="9" stroke-linejoin="round"/>
    <circle cx="-24" cy="-184" r="7" fill="${D}"/><circle cx="24" cy="-184" r="7" fill="${D}"/>
    <circle cx="0" cy="-144" r="8" fill="${D}"/>
    <circle cx="0" cy="-122" r="6" fill="#ef476f"/>
    <rect x="-24" y="-232" width="48" height="16" rx="4" fill="${W}"/><circle cx="-14" cy="-244" r="14" fill="${W}"/><circle cx="14" cy="-244" r="14" fill="${W}"/><circle cx="0" cy="-254" r="15" fill="${W}"/>
  </g>`;
}

// ---------------------------------------------------------------- de pagina
const RICHTINGEN = [
  ['r1', 'Tekenfilm', r1], ['r2', 'Kijkdoos van papier', r2], ['r3', 'Prentenboek', r3],
  ['r4', 'Blokjes', r4], ['r5', 'Pastel pixels', r5], ['r6', 'Vlakke vormen', r6],
];
const MIC = `<svg viewBox="0 0 24 24" width="18" height="18"><rect x="8.5" y="2" width="7" height="12" rx="3.5" fill="currentColor"/><path d="M5 11a7 7 0 0 0 14 0M12 18v4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>`;

leesMaten();
const tel = ([id, , fn]) => `<section class="tel ${id}" id="${id}">
  <svg class="scene" viewBox="0 0 360 780" width="360" height="780">${fn()}</svg>
  <div class="ballon"><b class="naam">Vos de bakker</b>${BALLON}</div>
  <div class="boekje"><svg viewBox="0 0 24 24" width="24" height="24"><rect x="4" y="3" width="16" height="18" rx="2" fill="currentColor"/><path d="M8 8h8M8 12h8M8 16h5" stroke="var(--boekjelijn,#fff)" stroke-width="1.6" stroke-linecap="round"/></svg></div>
  <div class="paneel"><div class="hint">${MIC}<span>Lees een zin voor</span></div>
    ${ZINNEN.map((z, i) => `<div class="keus k${i}">${i === 0 ? z.replace('Waar stond', '<mark>Waar stond</mark>') : z}</div>`).join('')}
  </div></section>`;

const css = fs.readFileSync(__dirname + '/stijl.css', 'utf8');
fs.writeFileSync(__dirname + '/richtingen.html', `<!doctype html><meta charset="utf-8"><style>${css}</style>
<body><div class="rij">${RICHTINGEN.map((r, i) => `<figure><figcaption>${i + 1}. ${r[1]}</figcaption>${tel(r)}</figure>`).join('')}</div></body>`);
console.log('richtingen.html');
