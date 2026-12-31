// SPDX-License-Identifier: GPL-3.0-or-later
// tinyasr in een eigen draad, met onze wijziging: de zinnen op het scherm wegen mee (tinyasr/LEESMIJ.md).
// Naar de werker van de demopagina van tinyasr (github.com/dkaraush/tinyasr, web/index.html; GPL-3.0-or-later).
//
// Berichten naar hier:   laad {lib, modellen, bestanden}   begin {nr, zinnen}   geluid {nr, pcm}   einde {nr}   stop   meet
// Berichten terug:       voortgang {binnen, totaal}   geladen {draden, uitOpslag}   gebeurd {nr, gebeurd, rekenMs, audioS, stroom}
//                        klaar {nr, gebeurd, rekenMs, audioS, stroom}   gemeten {...}   fout {fout}      stroom = deze beurt loopt met de stroompas
const HZ = 16000, STUKJE = 640;                  // tinyasr werkt per 40 ms
/** Zo breed zoekt de volledige pas. Hiermee is de steun afgesteld en gemeten. */
const BEAM = 2;
/**
 * tinyasr luistert op twee manieren tegelijk: een stroompas die elk stukje geluid meteen verstaat, en om de 0,32 s een volledige pas over alles. De stroompas
 * kost vijf keer zoveel als een volledige pas. Houdt een toestel ze niet allebei bij (de stroompas kost meer dan dit deel van de tijd; het is de grens van
 * tinyasr zelf), dan laat de sessie de stroompas vallen. Maar dat weet ze pas na een tel geluid, en bij elke beurt opnieuw: tot dan loopt alles achter. Hier
 * onthouden we het dus: wie de vorige beurt te traag was begint de volgende zonder. Wat dat doet staat in LEESMIJ.md onder "Gemeten (27 december 2026)".
 * Op een toestel dat het wel bijhoudt blijft alles zoals het was: daar kleuren er met de stroompas net iets meer gelezen woorden.
 */
const STROOM_DUUR = 0.55;
/** ... en zo vaak loopt er dan toch een beurt met de stroompas, om te zien of het toestel het nu wel bijhoudt (het was even druk, of warm). */
const PEIL_NA = 6;

let MEM, H = 0, ctl, runTask, x = null, M = 0, S = 0, nr = 0, rekenMs = 0, monsters = 0, nl = 0;
let zonder = false, sinds = 0, stroom = true, last = -1;      // zonder: dit toestel is te traag voor de stroompas; sinds: beurten sinds de laatste peiling; last: wat hij deze beurt kostte
function echteKlok() { return performance.now() / 1000; }
let klok = echteKlok;                            // de meting en het inhalen zetten er even een andere klok in
const now = () => klok();

const mem = () => new Uint8Array(MEM.buffer);
function str(p) { if (!p) return null; const m = mem(); let e = p; while (m[e]) e++; return new TextDecoder().decode(m.slice(p, e)); }
function put(b) { const p = x.tinyasr_alloc(b.length); mem().set(b, p); return [p, b.length]; }
const cstr = (s) => put(new TextEncoder().encode(s + '\0'));
const vrij = ([p, n]) => x.tinyasr_dealloc(p, n);
function duw(sessie, pcm) {
  const n = pcm.length * 4, p = x.tinyasr_alloc(n);
  new Float32Array(MEM.buffer, p, pcm.length).set(pcm);
  try { return str(x.tinyasr_session_push(sessie, p, pcm.length)); } finally { x.tinyasr_dealloc(p, n); }
}

// ------------------------------------------------------------------ meer draden
// Zo lang (ms) blijft een draad wakker op het volgende stapje wachten. Er zijn er duizenden per tel, en in slaap vallen en gewekt worden duurt langer dan zo een
// stapje zelf: met 3 ms rekent Chromium 3 tot 4 keer zo vlug en Firefox 2 keer (gemeten op een AMD-machine, ook met maar 4 kernen; een M1: 1,2 keer). Een tijd en geen aantal
// rondjes, want Firefox draait die veel vlugger. WebKit (Safari, en elke browser op een iPad) wordt er juist trager van, tot 7 keer: daar kort draaien en dan slapen.
const WEBKIT = /AppleWebKit/.test(navigator.userAgent) && !/Chrom/.test(navigator.userAgent), WAKKER_MS = WEBKIT ? 0 : 3;
const WACHT = `(ctl, plek, was, ms, slaapMs) => {
  for (let k = 1, tot = 0; Atomics.load(ctl, plek) === was; k++) {
    if (k & 255) continue;
    const t = performance.now();
    if (!tot) tot = t + ms; else if (t > tot) Atomics.wait(ctl, plek, was, slaapMs);
  }
}`;
const wachtOp = new Function(`return ${WACHT}`)();
function parallel_for(n, task, ctx) {
  ctl[1] = n; ctl[4] = task; ctl[5] = ctx; Atomics.store(ctl, 2, 0); Atomics.store(ctl, 3, 0);
  Atomics.add(ctl, 0, 1); Atomics.notify(ctl, 0);
  for (;;) { const i = Atomics.add(ctl, 2, 1); if (i >= n) break; runTask(task, ctx, i); }
  if (WAKKER_MS) for (let af; (af = Atomics.load(ctl, 3)) < H;) wachtOp(ctl, 3, af, WAKKER_MS, 1);
  else for (let k = 0, af; (af = Atomics.load(ctl, 3)) < H; k++) if (k > 2000) Atomics.wait(ctl, 3, af, 1);
}
// Een hulpdraad: dezelfde module op hetzelfde geheugen, met een eigen stapel.
const HULP = `onmessage = ev => {
  const w = ev.data;
  const e = new WebAssembly.Instance(w.mod, { env: { memory: w.memory, now: () => performance.now() / 1000, parallel_for: () => { throw new Error("nested parallel step"); } } }).exports;
  e.__stack_pointer.value = w.top; e.__wasm_init_tls(w.tls);
  postMessage("up");
  const ctl = w.ctl, runTask = e.tinyasr_web_task, wachtOp = ${WACHT}; let seen = 0;
  for (;;) {
    if (w.ms) wachtOp(ctl, 0, seen, w.ms, Infinity);
    else for (let k = 0; Atomics.load(ctl, 0) === seen; k++) if (k > 2000) Atomics.wait(ctl, 0, seen);
    seen = Atomics.load(ctl, 0);
    const n = ctl[1], task = ctl[4], ctx = ctl[5];
    for (;;) { const i = Atomics.add(ctl, 2, 1); if (i >= n) break; runTask(task, ctx, i); }
    Atomics.add(ctl, 3, 1); Atomics.notify(ctl, 3);
  }
};`;
async function metDraden(code, draden) {
  const hulp = [];
  let src, klaar;
  try {
    MEM = new WebAssembly.Memory({ initial: 1024, maximum: 16384, shared: true });
    ctl = new Int32Array(new SharedArrayBuffer(64));
    const mod = await WebAssembly.compile(code);
    const ex = (await WebAssembly.instantiate(mod, { env: { memory: MEM, now, parallel_for } })).exports;
    runTask = ex.tinyasr_web_task;
    if (!runTask) throw new Error('geen bouw met draden');
    const STAPEL = 1 << 20;
    src = URL.createObjectURL(new Blob([HULP], { type: 'text/javascript' }));
    await new Promise((ok, mis) => {
      let op = 0;
      klaar = setTimeout(() => mis(new Error('de hulpdraden starten niet')), 10000);
      for (let k = 1; k < draden; k++) {
        const w = new Worker(src);
        hulp.push(w);
        w.onerror = w.onmessageerror = (e) => { e.preventDefault?.(); mis(new Error(e.message || 'een hulpdraad start niet')); };
        w.onmessage = () => { if (++op === draden - 1) ok(); };
        w.postMessage({ mod, memory: MEM, ctl, top: ex.tinyasr_alloc(STAPEL) + STAPEL, tls: ex.tinyasr_alloc(ex.__tls_size.value), ms: WAKKER_MS });
      }
    });
    for (const w of hulp) w.onerror = w.onmessageerror = w.onmessage = null;
    H = hulp.length;
    return ex;
  } catch (e) {
    hulp.forEach((w) => w.terminate());
    runTask = MEM = null; H = 0;
    console.warn('tinyasr: verder met een draad.', e);
    return null;
  } finally {
    clearTimeout(klaar);
    if (src) URL.revokeObjectURL(src);
  }
}
async function metEenDraad(code) {
  const ex = (await WebAssembly.instantiate(await WebAssembly.compile(code), { env: { now } })).exports;
  MEM = ex.memory;
  return ex;
}

// ------------------------------------------------------------------ bestanden, met de vaste versie en de controle erbij
const KAS = 'leesspel-oor';
const slaap = (ms) => new Promise((ok) => { setTimeout(ok, ms); });
async function klopt(bytes, sha) {
  if (!self.crypto?.subtle) return true;
  const h = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
  return [...h].map((b) => b.toString(16).padStart(2, '0')).join('') === sha;
}
// Het model is 40 MB, ingepakt ook. Zulke stukken gaan niet via een Blob of een tweede kopie, en zijn weg zodra ze niet meer nodig zijn:
// de browser ruimt ze anders pas minuten later op, en dan zit er op een telefoon ruim 100 MB te veel in het geheugen.
const laatLos = (bytes) => { try { bytes.buffer.transfer?.(0); } catch { /* dan ruimt de browser hem later op */ } };
/** Een stroom gzip -> de bytes van het uitgepakte bestand `uit`. Is hij korter, langer of kapot, dan is het een fout. `deel(0..1)` hoort hoe ver het is. */
async function pakUit(stroom, uit, deel) {
  const vol = new Uint8Array(uit.bytes), lezer = stroom.pipeThrough(new DecompressionStream('gzip')).getReader();
  let n = 0;
  for (;;) {
    const { done, value } = await lezer.read();
    if (done) break;
    vol.set(value, n); n += value.length;
    deel?.(n / uit.bytes);
  }
  if (n !== uit.bytes) throw new Error(`uitgepakt ${n} van ${uit.bytes} bytes`);
  return vol;
}
function alsStroom(bytes) {
  let n = 0;
  return new ReadableStream({ pull(s) { if (n >= bytes.length) s.close(); else { s.enqueue(bytes.slice(n, n + 262144)); n += 262144; } } });
}

// Hoe ver het laden is: bytes die binnenkwamen, van het net of uit de opslag van dit toestel. laad() zet vooraf klaar hoeveel het er samen zijn: anders is het eerste kleine bestand alles.
let teGaan = 0, binnen = 0, uitOpslag = true, gemeld = 0;
function meldVer() {
  if (Date.now() - gemeld < 80 && binnen < teGaan) return;
  gemeld = Date.now();
  postMessage({ soort: 'voortgang', binnen: Math.min(binnen, teGaan), totaal: teGaan });
}
/** Haalt een bestand van het net. Valt de lijn weg, dan gaat hij verder waar hij was. */
async function download(url, bytes, ruimte, vers) {
  const uit = new Uint8Array(ruimte);
  let n = 0, fout;
  for (let keer = 0; keer < 4; keer++) {
    if (keer) await slaap(500 * 3 ** (keer - 1));
    const af = new AbortController();
    let wekker = setTimeout(() => af.abort(), 30000);
    try {
      const r = await fetch(url, { signal: af.signal, cache: vers ? 'reload' : 'default', headers: n ? { Range: `bytes=${n}-` } : {} });
      if (!r.ok) { const e = new Error(`${url.split('/').pop()}: ${r.status}`); e.vast = r.status === 404; throw e; }
      if (n && r.status !== 206) { binnen -= n; n = 0; }
      const lezer = r.body.getReader();
      for (;;) {
        const { done, value } = await lezer.read();
        clearTimeout(wekker);
        if (done) break;
        wekker = setTimeout(() => af.abort(), 30000);        // een halve minuut niets: opnieuw proberen
        if (n + value.length > ruimte) { af.abort(); return uit.subarray(0, n); }      // een ander bestand; dat ziet de controle van haal()
        uit.set(value, n); n += value.length; binnen += value.length;
        meldVer();
      }
      if (n < bytes) throw new Error(`${url.split('/').pop()}: ${n} van ${bytes} bytes`);
      return uit.subarray(0, n);
    } catch (e) { fout = e; if (e.vast) break; } finally { clearTimeout(wekker); }
  }
  throw fout;
}
/** b = {naam, bytes, sha, uit?: {bytes, sha}}; `uit` = het uitgepakte bestand van een .gz. */
async function haal(map, b) {
  const kas = await self.caches?.open(KAS).catch(() => null);
  // Op naam en inhoud, niet op adres: de proefpagina en het spel delen zo een kopie, en een nieuwe versie komt altijd binnen.
  const sleutel = new URL(`/leesspel-oor/${b.naam}?${b.sha}`, location.origin).href;
  const ligt = await kas?.match(sleutel).catch(() => null);
  if (ligt && b.uit) {
    let was = 0;
    const bytes = await pakUit(ligt.body, b.uit, (d) => { binnen += d * b.bytes - was; was = d * b.bytes; meldVer(); }).catch(() => null);       // beschadigd: opnieuw ophalen
    if (bytes) return bytes;
    binnen -= was;
  } else if (ligt) {
    const bytes = new Uint8Array(await ligt.arrayBuffer());
    if (bytes.length === b.bytes) { binnen += b.bytes; meldVer(); return bytes; }
  }
  uitOpslag = false;
  for (const vers of [false, true]) {
    const bytes = await download(`${map}${b.naam}?${b.sha.slice(0, 12)}`, Math.min(b.bytes, b.uit?.bytes ?? Infinity), Math.max(b.bytes, b.uit?.bytes ?? 0), vers);
    if (await klopt(bytes, b.sha)) {
      if (kas) {
        await kas.put(sleutel, new Response(bytes)).catch(() => {});       // geen plek: dan de volgende keer opnieuw ophalen
        for (const k of await kas.keys()) if (new URL(k.url).pathname === new URL(sleutel).pathname && k.url !== sleutel) kas.delete(k);
      }
      if (!b.uit) return bytes;
      const vol = await pakUit(alsStroom(bytes), b.uit);
      laatLos(bytes);
      return vol;
    }
    if (b.uit && await klopt(bytes, b.uit.sha)) return bytes;             // de server pakte het al uit
    binnen -= bytes.length;
  }
  throw new Error(`${b.naam} komt beschadigd binnen`);
}

// Kan deze browser relaxed SIMD (sneller), of alleen gewone SIMD?
const KOP = [0, 97, 115, 109, 1, 0, 0, 0, 1, 5, 1, 96, 0, 1, 123, 3, 2, 1, 0, 10];
const kan = (...rest) => WebAssembly.validate(new Uint8Array([...KOP, ...rest]));
const kanSimd = () => kan(10, 1, 8, 0, 65, 0, 253, 15, 253, 98, 11);
const kanRelaxed = () => kan(15, 1, 13, 0, 65, 1, 253, 15, 65, 2, 253, 15, 253, 128, 2, 11);

async function laad(m) {
  if (typeof WebAssembly !== 'object' || !kanSimd()) throw new Error('deze browser is te oud (geen WebAssembly SIMD)');
  const staart = kanRelaxed() ? '-relaxed.wasm' : '.wasm';
  const deelt = self.crossOriginIsolated && typeof SharedArrayBuffer === 'function';
  const draden = deelt ? Math.min(4, navigator.hardwareConcurrency || 1) : 1;
  const wasm = (naam) => haal(m.lib, m.bestanden[naam + staart]), eerst = draden > 1 ? 'tinyasr-mt' : 'tinyasr';
  binnen = 0; teGaan = [m.bestanden[eerst + staart], m.bestanden.vad, m.bestanden.model].reduce((som, b) => som + b.bytes, 0);
  const [code, vad, model] = await Promise.all([
    wasm(eerst), haal(m.modellen, m.bestanden.vad), haal(m.modellen, m.bestanden.model),
  ]);
  x = (draden > 1 && await metDraden(code, draden)) || await metEenDraad(draden > 1 ? await wasm('tinyasr') : code);
  const a = put(model);
  laatLos(model);
  const v = put(vad), fout = x.tinyasr_alloc(256);
  M = x.tinyasr_load(a[0], a[1], v[0], v[1], fout, 256);
  vrij(a); vrij(v);
  const e = str(fout); x.tinyasr_dealloc(fout, 256);
  if (!M) throw new Error(e || 'het model laadt niet');
  if (H) x.tinyasr_set_parallel_for(M, x.tinyasr_web_parallel_for(), 0, H + 1);
  nl = cstr('nl')[0];
  self.caches?.delete('tinyasr-1').catch(() => {});         // zo heette de opslag van de proefpagina tot december 2026
  postMessage({ soort: 'geladen', draden: H + 1, uitOpslag });
}

// ------------------------------------------------------------------ de vaste meting
/** Zes tellen gemaakt gebrabbel: een zoemtoon door drie klanktonen, in lettergrepen. De stemdetectie slaat erop aan. */
function gebrabbel(seconden) {
  const uit = new Float32Array(HZ * seconden), VORM = [[750, 1250, 2500], [300, 2200, 2900], [450, 800, 2500], [550, 1800, 2500]];
  const st = [[0, 0], [0, 0], [0, 0]];
  let fase = 0, top = 0;
  for (let i = 0; i < uit.length; i++) {
    const t = i / HZ, greep = Math.floor(t / 0.22), u = (t / 0.22) % 1;
    fase += (210 + 30 * Math.sin(t * 5) + 15 * (greep % 3)) / HZ;
    let bron = -0.02, y = 0;
    if (fase >= 1) { fase -= 1; bron += 1; }
    VORM[greep % 4].forEach((f, k) => {
      const r = Math.exp(-Math.PI * (80 + 40 * k) / HZ), o = bron * (1 - r) * 4 + 2 * r * Math.cos(2 * Math.PI * f / HZ) * st[k][0] - r * r * st[k][1];
      st[k][1] = st[k][0]; st[k][0] = o; y += o / (k + 1);
    });
    uit[i] = y * Math.min(1, Math.max(0, Math.sin(Math.PI * u) * 1.6 - 0.2));
    top = Math.max(top, Math.abs(uit[i]));
  }
  return uit.map((v) => 0.4 * v / top);
}
/**
 * Hoe snel rekent dit toestel, los van hoe de sessie zich aanpast? tinyasr leest zijn klok vlak voor en na elke stroompas en elke
 * volledige pas; daar kijken we mee. De stroompas wordt duurder tot er vier tellen geluid achter hem liggen: die eerste vier
 * tellen dus niet. Voor de volledige passen zegt de klok steeds dezelfde nette tijd: de sessie zet dan, hoe traag het toestel ook
 * is, haar stroom niet uit en doet er maar een paar. De laatste, aan het slot over alles, is de meting.
 */
function meet() {
  const DUUR = 6, VANAF = 4, pcm = gebrabbel(DUUR);
  const s = x.tinyasr_session_new(M, nl, nl, x.tinyasr_clock(), BEAM, 0);
  let keren = [], nep = 0, stroom = 0, tot = 0;
  klok = () => {
    keren.push(echteKlok());
    if (keren.length % 2 === 0) nep += keren.length > 2 ? 0.44 * (tot + 0.5) : 0.001;
    return nep;
  };
  try {
    for (let i = 0; i + STUKJE <= pcm.length; i += STUKJE) {
      keren = []; tot = i / HZ;
      duw(s, pcm.subarray(i, i + STUKJE));
      if (tot >= VANAF) stroom += keren[1] - keren[0];
    }
    keren = [];
    x.tinyasr_session_finish(s);
    const per = (t, sec) => (t >= 0 ? Math.round(1000 * t / sec) : null);
    return { stroomMsPerS: per(stroom, DUUR - VANAF), volMsPerS: per(keren[1] - keren[0], DUUR), draden: H + 1 };
  } finally { klok = echteKlok; x.tinyasr_session_free(s); }
}

// ------------------------------------------------------------------ luisteren
/** Wat kostte de stroompas deze beurt? Alleen te vragen zolang de echte klok loopt. -1 = niet te zeggen (de beurt was korter dan een tel, of liep zonder). */
function peil() { if (S && klok === echteKlok && x.tinyasr_session_stream_load) last = x.tinyasr_session_stream_load(S); }
function weg() {
  peil();
  if (S) { x.tinyasr_session_free(S); S = 0; }
  if (last >= 0) zonder = last > STROOM_DUUR;
  last = -1; klok = echteKlok;
}
/**
 * Het kind is klaar, maar op een traag toestel ligt er nog geluid te wachten. Een klok die bij elke blik tien tellen verder is, zegt
 * tegen de sessie dat elke pas eeuwen duurt: ze slaat de tussenpassen over. Het slot doet daarna toch alles nog een keer in het geheel.
 */
function haalIn() { peil(); let t = echteKlok(); klok = () => (t += 10); }

const doe = {
  laad,
  meet() { postMessage({ soort: 'gemeten', ...meet() }); },
  begin(m) {
    weg();
    nr = m.nr; rekenMs = 0; monsters = 0;
    S = x.tinyasr_session_new(M, nl, nl, x.tinyasr_clock(), BEAM, 0);
    stroom = !zonder || ++sinds >= PEIL_NA || !x.tinyasr_session_no_stream;
    if (stroom) sinds = 0; else x.tinyasr_session_no_stream(S);
    const c = cstr(m.zinnen.map((z) => z.replace(/\s+/g, ' ')).join('\n'));
    x.tinyasr_session_set_expected(S, c[0], 0);              // 0 = de vaste, afgestelde sterkte
    vrij(c);
  },
  geluid(m) {
    if (!S || m.nr !== nr) return;
    const t = performance.now(), gebeurd = JSON.parse(duw(S, m.pcm));
    rekenMs += performance.now() - t; monsters += m.pcm.length;
    if (gebeurd.length) postMessage({ soort: 'gebeurd', nr, gebeurd, rekenMs, audioS: monsters / HZ, stroom });
  },
  einde(m) {
    if (!S || m.nr !== nr) return;
    const t = performance.now(), gebeurd = JSON.parse(str(x.tinyasr_session_finish(S)));
    rekenMs += performance.now() - t;
    weg();
    postMessage({ soort: 'klaar', nr, gebeurd, rekenMs, audioS: monsters / HZ, stroom });
  },
  stop() { weg(); },
};

// Een voor een, en tussendoor kijken of er iets nieuws is: na "stop" of een nieuwe beurt hoeft het oude geluid niet meer.
const rij = [], tik = new MessageChannel();
let bezig = false;
onmessage = ({ data: m }) => {
  if (m.soort === 'stop' || m.soort === 'begin') for (let i = rij.length; i--;) if (rij[i].soort === 'geluid' || rij[i].soort === 'einde') rij.splice(i, 1);
  if (m.soort === 'einde' && rij.length > 3) haalIn();
  rij.push(m);
  if (!bezig) { bezig = true; tik.port2.postMessage(0); }
};
tik.port1.onmessage = async () => {
  const m = rij.shift();
  try { if (m) await doe[m.soort](m); }
  catch (e) { postMessage({ soort: 'fout', fout: String(e?.message || e) }); }
  if (rij.length) tik.port2.postMessage(0); else bezig = false;
};
