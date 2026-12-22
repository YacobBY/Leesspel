// SPDX-License-Identifier: GPL-3.0-or-later
// Een nagemaakt spel zonder browser en zonder Godot, met hetzelfde gezicht als besturing.js. Hiermee toets je de automatische speler zelf
// (speler.js --droog) en of een aflevering met de regels van de motor te spelen is. Geen vervanging van het echte spel: hier staat
// niets in de weg en gaat niets traag.
'use strict';

const { waarIn } = require('./besturing.js');

exports.maak = function maak({ afl, P, lot, plekken, oor, tikken = false, geenmic = false, dal = {}, I = null, klaar = [] }) {
  const doet = new Set([...afl.wereld.plekken, ...afl.wereld.uitstapjes]);
  let st = { v: new Set(), t: new Set(), lot, zag: new Set(), was: new Set(), pak: new Set() };
  let scherm = 'titel', blad = null, plek = '', gesprek = '', kaartjes = [], hand = '', bezig = 0, beurt = 0;
  let tikt = oor === 'geen' || tikken || geenmic, mic = geenmic ? 'nee' : 'ja';      // zo gaat het nu; en mag de microfoon?
  const wie = (z) => z[1], klopt = (v) => waarIn(P, v, { ...st, plek, was: st.was, dal: hetDal(), weet: weet() });
  const nieuw = afl.formaat > 1, koos = {}, heeft = new Set(), kwam = new Set();
  const weet = () => ({ klaar, gekozen: Object.keys(koos), heeft: [...heeft], speler: [], komma: [], grapjes: [], lintjes: [...st.pak].filter((x) => x.startsWith('lint_')).length, kwam: [...kwam] });
  const hetDal = () => (nieuw ? Object.fromEntries(Object.entries(dal.waarden || {}).filter(([, d]) => d.van <= afl.nummer).map(([n, d]) => [n, koos[n] || lot['dal.' + n] || d.gewoon])) : {});
  const vul = (t) => (I && typeof t === 'string' && t.includes('{') ? I.vul(t, dal, hetDal()) : t);
  const plat = (l) => (l || []).flatMap((g) => (g[0] === 'als' ? plat(klopt(g[1]) ? g[2] : g[3]) : [g]));
  const waarde = (n) => n.startsWith('dal.') ? hetDal()[n.slice(4)] : (afl.afgeleid?.[n] ? afl.afgeleid[n].find(([, v]) => klopt(v))?.[0] : lot[n]);
  const zinnen = (l = []) => l.flatMap((z) => (Array.isArray(z) ? [z] : zinnen(z[waarde(z.per)] || z.anders || [])));
  const leg = (b) => new Promise((ok) => { blad = { ...b, klaar: (u) => { blad = null; ok(u); } }; });
  const mis = [], fout = (t) => mis.push('droogspel: ' + t);

  async function zeg(lijst) { for (const z of zinnen(lijst)) if ((await leg({ naam: 'gesprek', wie: wie(z), tekst: vul(z[3]) })).weg) return false; return true; }
  async function lees(id) {
    const d = afl.leesdingen[id];
    if (!await zeg(d.voor || [])) return false;
    const u = await leg({ naam: 'leesding', zinnen: d.regels.map((r) => vul(r[1])), regel: 0, bord: true, pogingen: 0 });
    if (u.weg) return false;
    await zeg(d.na || []);
    return doe(d.dan || []);
  }
  /** Zoals de regie (kern/verhaal.gd): de lijst valt in stukken na elke `lees` of `gesprek`; wat een stuk verandert staat vast voor de eerste
      ballon. false = het kind ging weg of een ander gesprek nam het over; wat hierna kwam vervalt. */
  const BREEKT = ['lees', 'gesprek', 'speel', 'rust'], direct = { dal: (n, w) => { const [k, deel] = n.split('.'); if (!deel) koos[k] = w; else { const x = hetDal()[k].split('_'); x[deel - 1] = w; koos[k] = x.join('_'); } }, kleed: (x) => heeft.add(x), staart: () => {}, zet: (x) => st.v.add(x), wis: (x) => st.v.delete(x), geef: (x) => st.t.add(x), neem: (x) => st.t.delete(x) };
  async function doe(gevolgen) {
    const b = beurt;
    gevolgen = plat(gevolgen);
    for (const [i, g] of gevolgen.entries()) {
      if (!i || BREEKT.includes(gevolgen[i - 1][0])) for (let j = i; j < gevolgen.length && !BREEKT.includes(gevolgen[j][0]); j++) direct[gevolgen[j][0]]?.(gevolgen[j][1], gevolgen[j][2]);
      if (g[0] === 'zeg') { if (!await zeg(g.slice(1))) return false; } else if (g[0] === 'lees') { if (!await lees(g[1])) return false; }
      else if (g[0] === 'gesprek') { await praat(g[1], g[2]); return false; } else if (g[0] === 'ga') { plek = g[1]; await aan(); }
      else if (g[0] === 'speel') { const sp = afl.spelen[g[1]]; if ((await leg({ naam: sp.vorm, spel: { id: g[1], vorm: sp.vorm, deel: '', bezig: false, zet: { tik: 'goed' }, omweg: {} } })).weg) return !!sp.vrij; if (!sp.vrij && !await doe(Object.values(sp.uit)[0])) return false; }
      else if (g[0] === 'rust') { if ((await leg({ naam: 'rust' })).weg) { scherm = 'titel'; return false; } }
      if (b !== beurt) return false;
    }
    return true;
  }
  /** Wat het verhaal doet als je ergens aankomt. */
  async function aan() {
    for (const [i, r] of (afl.aankomst || []).entries()) {
      const p = [r.plek ?? '*'].flat();
      if (!(p.includes('*') || p.includes(plek)) || (r.eens && kwam.has(String(r.id ?? i))) || !klopt(r.als)) continue;
      if (r.eens) kwam.add(String(r.id ?? i));
      await doe(r.dan);
    }
  }
  /** Een gesprek; begint een gevolg een ander gesprek, dan houdt dit op. */
  async function praat(id, knoop, met) {
    const nr = ++beurt, G = afl.gesprekken[id];
    knoop ||= met ? G.geef?.find((r) => r.met === met && klopt(r.als))?.naar : G.start.find((r) => klopt(r.als) && !(r.eens && st.zag.has(`${id}.${r.naar}`)))?.naar;
    while (knoop && knoop !== 'einde' && nr === beurt) {
      const K = G.knopen[knoop], hier = `${id}.${knoop}`;
      if (!K) { fout('geen knoop ' + hier); break; }
      gesprek = hier; kaartjes = []; st.zag.add(hier);
      if (!await zeg(K.zeg || [])) break;
      const uitgepraat = await doe(K.dan || []);
      if (nr !== beurt) return;
      if (!uitgepraat) break;
      if (!K.kies?.length) { knoop = K.naar || 'einde'; continue; }
      let volgende = null;
      while (!volgende) {
        gesprek = hier;
        const al = (c) => st.zag.has(`${hier}.${c.id}`), kan = K.kies.filter((c) => klopt(c.als) && !(c.eens && al(c))), sluit = kan.find((c) => c.sluit);
        const rij = [...kan.filter((c) => c !== sluit && !al(c)), ...kan.filter((c) => c !== sluit && al(c))].slice(0, sluit ? 2 : 3).concat(sluit || []);
        if (!rij.length) { fout('geen kaartje over in ' + hier); break; }
        kaartjes = rij.map((c) => c.id);
        const u = await leg({ naam: 'lezen', zinnen: rij.map((c) => vul(c.zin[1])), pogingen: 0 });
        if (u.weg) { gesprek = ''; kaartjes = []; return; }
        const c = rij[u.keuze];
        st.zag.add(`${hier}.${c.id}`);
        for (const g of plat(c.dan)) { if (BREEKT.includes(g[0])) break; direct[g[0]]?.(g[1], g[2]); }
        if (!await zeg(c.zeg || [])) { gesprek = ''; kaartjes = []; return; }
        const uitgepraat = await doe(c.dan || []);
        if (nr !== beurt) return;
        if (!uitgepraat) { gesprek = ''; kaartjes = []; return; }
        volgende = c.naar || null;
      }
      knoop = volgende;
    }
    if (nr === beurt) { gesprek = ''; kaartjes = []; }
  }
  const daar = () => { const gezien = new Set(); return afl.wonen.map((w) => (Array.isArray(w.figuur) ? { ...w, figuur: w.figuur[0] } : w)).filter((w) => !gezien.has(w.figuur) && klopt(w.als) && gezien.add(w.figuur)).filter((w) => w.plek === plek); };
  const ligt = () => [...afl.liggen.filter((l) => klopt(l.als) && !st.pak.has(l.voorwerp) && (typeof l.plek === 'string' ? l.plek : lot[l.plek.lot]) === plek).map((l) => l.voorwerp),
    ...afl.verzamel.filter((l) => l.plek === plek && !st.pak.has('lint_' + plek)).map(() => 'lint_' + plek)];
  async function werk(f) { bezig++; try { await f(); } catch (e) { fout(e.stack); } bezig--; if (!bezig && !blad && scherm === 'wereld') { st.was.add(plek); if (klopt(afl.einde.als)) scherm = 'einde'; } }

  function knoppen() {
    if (blad) {
      if (blad.naam === 'gesprek') return ['verder', 'weg'];
      if (blad.spel) return ['goed', 'weg'];
      if (blad.naam === 'rust') return ['verder_lezen', 'stoppen'];
      if (blad.naam === 'kies') return ['afl_' + afl.id];
      if (blad.naam === 'luister') return blad.nee ? ['luister', 'verder'] : ['luister'];
      if (blad.naam === 'kiesdier') return afl.spelers.map((s) => 'dier_' + s.id);
      if (blad.naam === 'kaart') return ['dicht', ...[...st.was].map((p) => 'plek_' + p)];
      if (blad.naam === 'boekje') return ['dicht', 'tab_lied', 'tab_sporen', 'tab_watnu', 'tab_lintjes'];
      return [tikt || blad.pogingen >= 2 ? (blad.bord ? 'zin' + (blad.regel + 1) : null) : blad.luistert ? 'klaar' : 'lees', 'weg', geenmic && tikt ? 'hoorniet' : null, ...(!blad.bord && (tikt || blad.pogingen >= 2) ? blad.zinnen.map((_, i) => 'zin' + (i + 1)) : [])].filter(Boolean);
    }
    if (scherm === 'titel' && nieuw) return st.was.size ? ['verder', 'kies'] : ['kies', 'speel'];
    if (scherm === 'vorige') return ['verder', 'overslaan'];
    if (scherm === 'titel') return st.was.size ? ['verder', 'speel'] : ['speel'];
    if (scherm === 'intro') return ['overslaan', 'door'];
    if (scherm === 'einde') return ['nogeens', 'titel'];
    if (bezig) return [];
    return ['kaart', 'boekje', 'maatje', 'menu', ...(oor === 'geen' ? [] : ['lampje']), ...[...st.t].map((v) => 'tas_' + v), ...(hand ? ['kijk'] : []), ...(plekken[plek]?.uitgangen || []).filter((u) => doet.has(u.naar)).map((u) => 'uitgang:' + u.id),
      ...Object.keys(afl.dingen).filter((d) => d.startsWith(plek + '/')).map((d) => 'ding:' + d.split('/')[1]), ...daar().map((w) => 'dier:' + w.figuur), ...ligt().map((v) => 'voorwerp:' + v)];
  }
  const fase = () => (!blad ? undefined : blad.zinnen ? (tikt || blad.pogingen >= 2 ? 'tikken' : blad.luistert ? 'luistert' : 'klaar') : 'spreekt');

  const spel = {
    droog: true, fouten: mis, stap: 0, regels: [],
    async stand() {
      await new Promise((ok) => setImmediate(ok));
      return { scherm, blad: blad?.naam || '', wisselt: false, plek, loopt: false, ligt: ligt(), tekst: blad?.tekst, wie: blad?.wie, fase: scherm === 'intro' && !blad ? 'film' : fase(), zinnen: blad?.zinnen, pogingen: blad?.pogingen, regel: blad?.regel, hand,
        oor: { nu: oor === 'geen' ? 'geen' : blad?.luistert ? 'luistert' : 'klaar' }, knoppen: Object.fromEntries(knoppen().map((k, i) => [k, [i * 50, 0, 48, 48]])), stap: spel.stap,
        ...(blad?.spel && { spel: blad.spel }), verhaal: { dal: hetDal(), weet: weet(), aflevering: afl.id, lot, vlaggen: [...st.v], tas: [...st.t], gesprek, kaartjes, bezig: bezig > 0 } };
    },
    async tik(id) {
      if (!knoppen().includes(id)) throw new Error(`"${id}" is niet te tikken; wel: ${knoppen()}`);
      spel.stap++;
      const [, soort, naam] = id.match(/^(dier|ding|voorwerp|uitgang):(.+)$/) || [];
      if (id === 'verder' && blad) return blad.klaar({});
      if (id === 'goed' || id === 'verder_lezen') return blad.klaar({});
      if (id === 'stoppen') return blad.klaar({ weg: true });
      if (id === 'kies') { leg({ naam: 'kies' }).then(() => (geenmic ? leg({ naam: 'luister', tekst: 'Mag ik luisteren?' }) : null)).then(() => leg({ naam: 'kiesdier' })).then(() => { scherm = 'vorige'; }); return; }
      if (id.startsWith('afl_')) return blad.klaar({});
      if (scherm === 'vorige' && !blad) { leg({ naam: 'lezen', zinnen: [afl.titel + '!'], pogingen: 0 }).then(() => { scherm = 'wereld'; plek = afl.wereld.start.plek; werk(async () => { await doe(afl.wereld.start.dan); await aan(); }); }); return; }
      if (id === 'weg') return blad.klaar({ weg: true });
      if (id === 'dicht') return blad.klaar({});
      if (id === 'lees') { blad.luistert = true; return; }
      if (id === 'klaar') return spel.stil();
      if (/^zin\d$/.test(id)) { if (blad.bord && ++blad.regel < blad.zinnen.length) return; return blad.klaar({ keuze: +id.slice(3) - 1 }); }
      if (id === 'hoorniet') { const onder = blad; leg({ naam: 'luister', nee: true, tekst: 'Ik hoor jou niet.' }).then(() => { blad = onder; }); return; }
      if (id === 'luister') { if (mic === 'nee') { blad.nee = true; return; } tikt = false; return blad.klaar({}); }
      if (id === 'lampje') return;
      if (id.startsWith('dier_')) return blad.klaar({});
      if (id.startsWith('tab_')) return;
      if (id.startsWith('plek_')) { plek = id.slice(5); st.was.add(plek); blad.klaar({}); werk(aan); return; }
      if (id === 'speel') {                       // mag ik luisteren (als dat nog niet mocht), welk dier, de film, en de naam van het verhaal
        (geenmic ? leg({ naam: 'luister', tekst: 'Mag ik luisteren?' }) : Promise.resolve()).then(() => leg({ naam: 'kiesdier' })).then(() => { scherm = 'intro'; });
        return;
      }
      if (id === 'overslaan' || (id === 'door' && scherm === 'intro')) {
        leg({ naam: 'lezen', zinnen: [afl.titel + '!'], pogingen: 0 }).then(() => { scherm = 'wereld'; plek = afl.wereld.start.plek; werk(() => doe(afl.wereld.start.dan)); });
        return;
      }
      if (id === 'verder') { scherm = 'wereld'; return; }
      if (id === 'kaart' || id === 'boekje') { leg({ naam: id }); return; }
      if (id.startsWith('tas_') && afl.voorwerpen[id.slice(4)].doe?.[0]?.[0] === 'lees' && afl.leesdingen[afl.voorwerpen[id.slice(4)].doe[0][1]].dan.some((g) => g[0] === 'zet' && !st.v.has(g[1]))) { const v = afl.voorwerpen[id.slice(4)]; hand = ''; werk(() => doe(v.doe)); return; }
      if (id.startsWith('tas_')) { hand = hand === id.slice(4) ? '' : id.slice(4); return; }
      if (id === 'kijk') { const v = afl.voorwerpen[hand]; hand = ''; werk(() => (v.doe ? doe(v.doe) : zeg(v.kijk))); return; }
      const met = hand; hand = '';
      if (soort === 'uitgang') {
        const naar = plekken[plek].uitgangen.find((u) => u.id === naam).naar, d = (afl.wereld.dicht || []).find((x) => x.van === plek && x.naar === naar && !klopt(x.tenzij));
        if (d) werk(() => doe(d.dan)); else { plek = naar; st.was.add(naar); werk(aan); }
      } else if (soort === 'voorwerp') { st.pak.add(naam); if (!naam.startsWith('lint_')) st.t.add(naam); }
      else if (soort === 'ding') { const D = afl.dingen[`${plek}/${naam}`], r = (D.doe || []).find((x) => (x.met || '') === met && klopt(x.als)); werk(() => (r ? doe(r.dan) : zeg(met ? [afl.vast.weiger[0]] : D.kijk || []))); }
      else if (soort === 'dier') { const w = daar().find((x) => x.figuur === naam); if (w.gesprek) werk(() => (met && !afl.gesprekken[w.gesprek].geef?.some((r) => r.met === met && klopt(r.als)) ? zeg([afl.vast.weiger[0]]) : praat(w.gesprek, '', met))); }
    },
    async mic(w) { mic = w; },
    async lees(n, deel = 1) {
      if (!blad?.luistert) throw new Error('het oor luistert niet');
      spel.stap++; blad.luistert = false;
      if (deel >= 0.5) blad.klaar({ keuze: n - 1 }); else if (++blad.pogingen >= 2 && blad.zinnen.length === 1) blad.klaar({ keuze: 0 }); else if (blad.bord && blad.pogingen >= 2) blad.klaar({});
    },
    async stil() { return spel.lees(1, 0); },
    async tot(test, ms, wat) { for (let i = 0; i < 200; i++) { const s = await spel.stand(); if (test(s)) return s; } throw new Error('nog niet: ' + wat); },
    async terug() { spel.stap++; if (blad && blad.naam !== 'kiesdier') blad.klaar({ weg: true }); },
    async weg() { spel.stap++; if (blad) blad.luistert = false; },
    async herlaad() { spel.stap++; blad = null; beurt++; bezig = 0; gesprek = ''; kaartjes = []; hand = ''; scherm = 'titel'; },
    async foto() {},
  };
  return spel;
};
