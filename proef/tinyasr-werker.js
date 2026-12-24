// SPDX-License-Identifier: GPL-3.0-or-later
// tinyasr in een eigen draad.  Naar de werker van de demopagina van tinyasr
// (github.com/dkaraush/tinyasr, web/index.html; GPL-3.0-or-later), ingekort tot wat de proef nodig heeft:
// één model, één taal, live luisteren, en de zinnen op het scherm als verwachte tekst.
let MEM, H = 0, ctl, runTask, x = null, M = 0, S = 0, rekenMs = 0, monsters = 0;
const mem = () => new Uint8Array(MEM.buffer);
function str(p) { if (!p) return null; const m = mem(); let e = p; while (m[e]) e++; return new TextDecoder().decode(m.slice(p, e)); }
const SPIN = 2000;
function parallel_for(n, task, ctx) {
  ctl[1] = n; ctl[4] = task; ctl[5] = ctx; Atomics.store(ctl, 2, 0); Atomics.store(ctl, 3, 0);
  Atomics.add(ctl, 0, 1); Atomics.notify(ctl, 0);
  for (;;) { const i = Atomics.add(ctl, 2, 1); if (i >= n) break; runTask(task, ctx, i); }
  for (let k = 0, done; (done = Atomics.load(ctl, 3)) < H; k++) if (k > SPIN) Atomics.wait(ctl, 3, done, 1);
}
// Een hulpdraad: dezelfde module op hetzelfde geheugen, met een eigen stapel.
const HULP = `onmessage = ev => {
  const w = ev.data;
  const e = new WebAssembly.Instance(w.mod, { env: { memory: w.memory, now: () => performance.now() / 1000, parallel_for: () => { throw new Error("nested parallel step"); } } }).exports;
  e.__stack_pointer.value = w.top; e.__wasm_init_tls(w.tls);
  postMessage("up");
  const ctl = w.ctl, runTask = e.tinyasr_web_task; let seen = 0;
  for (;;) {
    for (let k = 0; Atomics.load(ctl, 0) === seen; k++) if (k > w.spin) Atomics.wait(ctl, 0, seen);
    seen = Atomics.load(ctl, 0);
    const n = ctl[1], task = ctl[4], ctx = ctl[5];
    for (;;) { const i = Atomics.add(ctl, 2, 1); if (i >= n) break; runTask(task, ctx, i); }
    Atomics.add(ctl, 3, 1); Atomics.notify(ctl, 3);
  }
};`;
async function instantiate(m) {
  const now = () => performance.now() / 1000;
  if (m.mt && m.threads > 1 && self.crossOriginIsolated && typeof SharedArrayBuffer === 'function') {
    const helpers = [];
    let src, timeout;
    try {
      MEM = new WebAssembly.Memory({ initial: 1024, maximum: 16384, shared: true });
      ctl = new Int32Array(new SharedArrayBuffer(64));
      const mod = new WebAssembly.Module(m.mt);
      const ex = new WebAssembly.Instance(mod, { env: { memory: MEM, now, parallel_for } }).exports;
      runTask = ex.tinyasr_web_task;
      if (!runTask) throw new Error('not a threaded build');
      const STACK = 1 << 20, alloc = ex.tinyasr_alloc;
      src = URL.createObjectURL(new Blob([HULP], { type: 'text/javascript' }));
      await new Promise((resolve, reject) => {
        let up = 0;
        timeout = setTimeout(() => reject(new Error('helper startup timed out')), 10000);
        for (let k = 1; k < m.threads; k++) {
          const w = new Worker(src);
          helpers.push(w);
          w.onerror = w.onmessageerror = (e) => { e.preventDefault(); reject(e); };
          w.onmessage = () => { if (++up === m.threads - 1) resolve(); };
          w.postMessage({ mod, memory: MEM, ctl, top: alloc(STACK) + STACK, tls: alloc(ex.__tls_size.value), spin: SPIN });
        }
      });
      H = helpers.length;
      for (const w of helpers) w.onerror = w.onmessageerror = w.onmessage = null;
      return ex;
    } catch (err) {
      helpers.forEach((w) => w.terminate());
      runTask = null; H = 0;
      console.warn('tinyasr: één draad', err);
    } finally {
      clearTimeout(timeout);
      if (src) URL.revokeObjectURL(src);
    }
  }
  const ex = new WebAssembly.Instance(new WebAssembly.Module(m.wasm), { env: { now } }).exports;
  MEM = ex.memory;
  return ex;
}
function put(b) { const p = x.tinyasr_alloc(b.length); mem().set(b, p); return [p, b.length]; }
function cstr(s) { return put(new TextEncoder().encode(s + '\0')); }
function free([p, n]) { x.tinyasr_dealloc(p, n); }
function withPcm(a, f) {
  const p = x.tinyasr_alloc(a.length * 4);
  new Float32Array(MEM.buffer, p, a.length).set(a);
  try { return f(p); } finally { x.tinyasr_dealloc(p, a.length * 4); }
}

const per = {};
/** Haalt een bestand op, met voortgang; uit de opslag van de browser als het er al staat. */
async function haal(url, uitpakken) {
  const cache = await caches.open('tinyasr-1').catch(() => null);
  let r = cache && await cache.match(url);
  const vers = !r;
  if (vers) { r = await fetch(url); if (!r.ok) throw new Error(`${url}: ${r.status}`); if (cache) cache.put(url, r.clone()).catch(() => {}); }
  const totaal = +r.headers.get('content-length') || 0;
  const lezer = r.body.getReader(), stukken = [];
  let binnen = 0;
  for (;;) {
    const { done, value } = await lezer.read();
    if (done) break;
    stukken.push(value); binnen += value.length;
    if (vers) { per[url] = { loaded: binnen, total: totaal || binnen }; postMessage({ soort: 'voortgang', per }); }
  }
  let blob = new Blob(stukken);
  const kop = new Uint8Array(await blob.slice(0, 2).arrayBuffer());
  if (uitpakken && kop[0] === 0x1f && kop[1] === 0x8b) blob = await new Response(blob.stream().pipeThrough(new DecompressionStream('gzip'))).blob();
  return new Uint8Array(await blob.arrayBuffer());
}
async function wasm(naam) {
  const b = await haal(naam + '-relaxed.wasm').catch(() => null);
  return b && WebAssembly.validate(b) ? b : haal(naam + '.wasm');
}

onmessage = async (ev) => {
  const m = ev.data;
  try {
    if (m.soort === 'laad') {
      const threads = self.crossOriginIsolated && typeof SharedArrayBuffer === 'function' ? Math.min(4, navigator.hardwareConcurrency || 1) : 1;
      const [mt, enkel, vad, model] = await Promise.all([
        threads > 1 ? wasm(m.lib + 'tinyasr-mt') : null, wasm(m.lib + 'tinyasr'),
        haal(m.modellen + 'silero_vad.onnx.gz', true), haal(m.modellen + m.model + '.gz', true),
      ]);
      x = await instantiate({ mt, wasm: enkel, threads });
      const a = put(model), v = put(vad), err = x.tinyasr_alloc(256);
      M = x.tinyasr_load(a[0], a[1], v[0], v[1], err, 256);
      free(a); free(v);
      const e = str(err); x.tinyasr_dealloc(err, 256);
      if (!M) throw new Error(e || 'het model laadt niet');
      if (H) x.tinyasr_set_parallel_for(M, x.tinyasr_web_parallel_for(), 0, H + 1);
      postMessage({ soort: 'geladen', draden: H + 1 });
    } else if (m.soort === 'begin') {
      if (S) { x.tinyasr_session_free(S); S = 0; }
      const l = cstr(m.taal);
      S = x.tinyasr_session_new(M, l[0], l[0], x.tinyasr_clock(), 1, 0);
      if (m.verwacht) { const c = cstr(m.verwacht); x.tinyasr_session_set_context(S, c[0], 0, 0, 0); free(c); }
      free(l); rekenMs = 0; monsters = 0;
    } else if (m.soort === 'geluid') {
      if (!S) return;
      const t = performance.now();
      const gebeurd = JSON.parse(str(withPcm(m.pcm, (p) => x.tinyasr_session_push(S, p, m.pcm.length))));
      rekenMs += performance.now() - t; monsters += m.pcm.length;
      if (gebeurd.length) postMessage({ soort: 'gebeurd', nr: m.nr, gebeurd });
    } else if (m.soort === 'einde') {
      const t = performance.now();
      const gebeurd = S ? JSON.parse(str(x.tinyasr_session_finish(S))) : [];
      rekenMs += performance.now() - t;
      if (S) { x.tinyasr_session_free(S); S = 0; }
      postMessage({ soort: 'klaar', nr: m.nr, gebeurd, rekenMs, audioS: monsters / 16000 });
    }
  } catch (fout) { postMessage({ soort: 'fout', fout: String(fout && fout.message || fout) }); }
};
