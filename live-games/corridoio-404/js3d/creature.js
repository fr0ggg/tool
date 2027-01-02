// Adattatore per "la cosa dietro la porta sbagliata".
// Il gioco parla solo con questa interfaccia; dietro ci sono i mostri di retro/monsters.js (buildMonster(id, kit, opts)).
// Se il modulo manca, resta una persona di retro/figure.js (caricata solo in quel caso).

export const USE_MONSTERS = true;

// Chi compare, e quando: dal meno al piu' aberrante. Gli id sono quelli di monsters.js; quelli che mancano vengono ignorati.
export const PLAN = {
  tiers: [
    ['senzavolto', 'bocca', 'torto', 'rovescio', 'lungo'],      // quasi persone: stanze 1+
    ['portatesta', 'lenzuolo', 'piegato', 'cappotto'],          // 3+
    ['doppio', 'cucito', 'tremito', 'sfasato', 'sedia'],        // 6+
    ['stirato', 'valigia', 'parete', 'soffitto', 'compasso'],   // 10+
    ['mani', 'strascico', 'tre', 'groviglio', 'colonna']        // 15+
  ],
  tierFrom: [1, 3, 6, 10, 15],
  boss: ['mani', 'groviglio', 'tre', 'colonna', 'strascico', 'soffitto', 'compasso'],    // fissi per le prove ogni 10 stanze (a rotazione)
  chase: [['lungo', 1], ['rovescio', 1], ['piegato', 6], ['tre', 9], ['compasso', 9], ['groviglio', 11], ['strascico', 12], ['soffitto', 12], ['mani', 15]],      // chi ti insegue, e da che stanza
  walkers: ['senzavolto', 'rovescio', 'bocca', 'torto', 'portatesta', 'tremito', 'cucito', 'stirato', 'cappotto', 'sfasato'],      // abbastanza stretti per una tenda o uno spiraglio
  dim: ['senzavolto', 'bocca', 'lenzuolo', 'tremito', 'cappotto']           // sagoma quasi umana: meglio nelle stanze buie o con la luce che salta
};

// Quali spaventi sa fare ognuno (i larghi e gli altissimi non stanno in un vano di porta: ti arrivano alle spalle o dall'alto).
const ANY = ['rush', 'blink', 'sprint', 'grab', 'behind'];
export const KINDS = {
  senzavolto: ANY, bocca: ANY, torto: ANY, portatesta: ANY, tremito: ANY, cucito: ['rush', 'blink', 'sprint', 'behind'],
  rovescio: ['sprint', 'backrun', 'behind', 'rush'], doppio: ['blink', 'behind', 'backrun'], stirato: ['rush', 'sprint', 'grab', 'behind'],
  lenzuolo: ['blink', 'behind', 'sprint'], piegato: ['sprint', 'backrun', 'behind'], valigia: ['case', 'blink'],
  lungo: ['behind', 'backrun'], parete: ['behind', 'backrun'], soffitto: ['drop', 'backrun'], mani: ['behind', 'backrun'],
  strascico: ['sprint', 'backrun', 'behind'], tre: ['backrun', 'behind'],
  compasso: ['sprint', 'backrun', 'behind'], colonna: ['behind', 'backrun'], groviglio: ['backrun', 'behind', 'sprint'], sfasato: ANY, cappotto: ANY, sedia: ['blink', 'sprint', 'behind'], padrone: ['behind']
};

// I tempi degli scatti (nota, carica, tempo falso, attacco, faccia, uscita) li dice la libreria: MONSTERS[id].tempi. Questi servono solo se mancano.
const TEMPI0 = { windup: 0.35, beat: 0.7, attack: 1, hold: 1.33, exit: 2.3, end: 2.9 };

// Inquadratura dello scatto: il mostro si ferma con la faccia a circa 36 cm dal bersaglio = gli occhi di chi guarda.
//   back = metri in piu' tra te e il bersaglio (si vede piu' corpo),  up = piu' in alto/basso,  torch = quanto resta accesa la torcia
export const FRAME = {
  default: { back: 0.16, up: 0, side: 0, torch: 0.9 },
  bocca: { back: 0.3 }, stirato: { back: 0.28 },
  cucito: { back: 0.3, aim: [0, -0.02] }      // la faccia e' quella che porta in mano: si guarda dove la spinge
};

function hash(n) { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); }

export async function createCreatures({ scene, kit, door, room, warm }) {
  let mod = null, fig = null;
  if (USE_MONSTERS) { try { mod = await import('../retro/monsters.js'); } catch (e) { console.warn('monsters.js non disponibile, uso il segnaposto'); } }
  if (!mod) fig = await import('../retro/figure.js');
  const have = (id) => !!(mod && mod.MONSTERS[id]);
  let forced = new URLSearchParams(location.search).get('mon');      // solo per le prove: ?mon=<id>
  const cache = new Map();      // chiave -> creatura costruita (al massimo 3 in memoria)

  // wide = corridoio intero (pareti a 1,3 m); altrimenti il passaggio oltre la porta, largo la meta'
  function wrapMonster(id, side, wide) {
    let self = null;
    const meta = mod.MONSTERS[id], slice = sliced && mod.PAINT;      // telefono: la pittura si fa un po' per fotogramma (vedi paint)
    if (slice) mod.PAINT.defer = [];
    const m = mod.buildMonster(id, kit, { door: { hw: door.hw, h: door.h, z: 0.12 }, room: { hw: wide ? room.hw : 0.6, h: room.h }, side, shadow: false,
      onEvent: (name) => { if (self && self.group.visible && typeof Snd !== 'undefined') { const w = m.tempi && m.tempi[m.state]; Snd.monster(id, name, { pan: self.pan || 0, dist: self.dist == null ? 3 : self.dist, st: m.state, wait: w ? (w.hold - w.attack) / (self.rate || 1) : 0 }); } } });
    const jobs = slice ? mod.PAINT.defer : null; if (slice) mod.PAINT.defer = null;
    return self = {
      jobs, m, id, monster: true, ev: true, gait: meta.gait, durations: meta.durations, tempi: ['lunge', 'lunge2'].map(k => Object.assign({}, TEMPI0, (meta.tempi || {})[k], (m.tempi || {})[k])), kinds: KINDS[id] || ANY,
      face: (v) => m.facePoint(v), group: m.group, height: m.height, states: m.states, place: meta.posto, doorZ: -0.14, wide, side,
      frame: { ...FRAME.default, ...(FRAME[id] || {}) }, material: m.material,
      setState(s, t) { return m.setState(s, t); },
      aim(x, y, z) { if (Math.abs(m.target.x - x) + Math.abs(m.target.y - y) + Math.abs(m.target.z - z) > 0.002) m.setTarget(x, y, z); },
      update(T) { m.update({ time: T }); },
      triangles() { return m.triangles(); },
      dispose() { m.dispose(); }
    };
  }
  function wrapFigure() {
    const f = fig.buildFigure({ clothing: 'cardigan', hair: 'sidepart', pose: 'stand', shadow: false, build: 'slim',
      anomalies: { neckTilt: 0.52, armLength: 1.3, wideSmile: true } }, kit);
    let st = 'idle', t0 = 0;
    return {
      id: 'segnaposto', monster: false, tempi: [TEMPI0, TEMPI0], kinds: ['rush', 'behind', 'blink'], side: 1, gait: { speed: 0.8, runSpeed: 4 }, durations: {}, variants: [], face: null, group: f.group, height: 1.72, eye: 1.6, states: ['idle', 'approach', 'reveal', 'lunge', 'peek'], place: 'porta', doorZ: -1.5,
      frame: { ...FRAME.default },
      setState(s, t) { st = s; t0 = t; return true; },
      aim() {},
      update(T) {
        const k = st === 'lunge' ? Math.min(1, (T - t0) / 0.5) : 0;
        f.update({ time: T, breathe: Math.sin(T * 1.25), sway: Math.sin(T * 0.6), blink: (T % 4.3) > 4.17 ? 0.1 : 1, tilt: 0.05 + k * 0.5 });
      },
      triangles() { return f.triangles ? (typeof f.triangles === 'function' ? f.triangles() : f.triangles) : 0; },
      dispose() { f.dispose(); }
    };
  }
  const keyOf = (id, side, wide) => id + (side < 0 ? '-' : '+') + (wide ? 'w' : 'n');
  const MAX = typeof window !== 'undefined' && window.MOB ? 6 : 9;      // costruirne uno costa 0,1-0,4 s: si tengono gli ultimi e si costruisce solo al buio (vedi pump)
  const builds = [], sliced = typeof window !== 'undefined' && !!window.MOB;
  // dipinge per al massimo ms millisecondi (tutto, se ms manca); true quando quella creatura e' finita
  function paintOne(c, ms) {
    const t0 = performance.now(); while (c.jobs && c.jobs.length) { const j = c.jobs[0]; j.i = j.i || 0; while (j.i < j.n) { j.fn(j.i++); if (ms && performance.now() - t0 > ms) return false; } c.jobs.shift(); }
    if (c.jobs) { c.jobs = null; c.m.rig.repaint(); if (warm && c.material) warm(c.material); } return true;
  }
  function paint(ms) { if (!sliced) return; for (const c of cache.values()) if (c.jobs) { paintOne(c, ms); return; } }
  function get(id, side = 1, keep = [], wide = false, lazy = false) {
    const key = keyOf(id, side, wide);
    if (cache.has(key)) { const c = cache.get(key); cache.delete(key); cache.set(key, c); if (c.jobs && !lazy) paintOne(c); return c; }
    builds.push([id, S.state, +S.t.toFixed(2)]); if (builds.length > 200) builds.shift();      // per le prove: dove si costruisce (mai a luce accesa)
    const c = id === 'segnaposto' ? wrapFigure() : wrapMonster(id, side, wide);
    c.key = key; c.group.visible = false; scene.add(c.group);
    if (c.jobs && !lazy) paintOne(c); if (!c.jobs && warm && c.material) warm(c.material);
    cache.set(key, c);
    if (cache.size > MAX) for (const [k, o] of cache) { if (o === c || o.id === reserved || keep.includes(o) || o.group.visible || queue.some(q => q.key === k)) continue; cache.delete(k); scene.remove(o.group); o.dispose(); break; }
    return c;
  }
  // prenotazioni: si costruisce un mostro per fotogramma, mentre lo schermo e' nero tra una stanza e l'altra
  const queue = [];
  let reserved = '';      // la creatura dell'evento raro di questa stanza: non si butta via prima che serva
  function want(id, side, wide) { if (!id) return; const key = keyOf(id, side, wide); if (!queue.some(q => q.key === key)) queue.push({ key, id, side, wide }); }
  function pump(keep) { while (queue.length) { const q = queue[0]; queue.shift(); if (cache.has(q.key)) { get(q.id, q.side, keep, q.wide, true); continue; } get(q.id, q.side, keep.concat(queue.map(x => cache.get(x.key))), q.wide, true); return true; } return false; }

  const seen = new Map(), turn = new Map();      // ultimo giorno in cui si e' visto / quale dei due scatti tocca
  const DAY = { n: 0 };                          // conta le stanze senza mai tornare indietro (anche tra una partita e l'altra)
  function newRoom() { DAY.n++; }
  function note(id) { seen.set(id, DAY.n); }
  function variant(id, peek) { const v = turn.has(id) ? turn.get(id) : Math.random() < 0.5 ? 0 : 1; turn.set(id, peek ? v : 1 - v); return v; }
  // chi non si vede da almeno 6 stanze; se non basta, chi manca da piu' tempo
  function fresh(list) {
    const ago = (id) => seen.has(id) ? DAY.n - seen.get(id) : 99, l = list.filter(id => ago(id) >= 6); if (l.length) return l;
    const m = Math.max(...list.map(ago)); return list.filter(id => ago(id) === m);
  }
  const any = (l) => l[Math.floor(Math.random() * l.length)];
  // quale creatura dietro la porta di questa stanza. ctx: { boss, dim }
  if (mod) {      // mostri aggiunti alla libreria dopo questa tabella: in fondo alla lista
    const known = new Set([].concat(...PLAN.tiers)); Object.keys(mod.MONSTERS).forEach(id => { if (!known.has(id) && !mod.MONSTERS[id].rara) PLAN.tiers[4].push(id); });
  }
  function pickId(roomN, ctx = {}) {
    if (!mod) return 'segnaposto';
    if (forced && have(forced)) return forced;
    if (ctx.boss) return any(fresh(PLAN.boss.filter(have)));
    let pool = [], last = [];
    PLAN.tiers.forEach((t, i) => { if (roomN >= PLAN.tierFrom[i]) { last = t.filter(have); pool = pool.concat(last); } });
    if (ctx.dim && Math.random() < 0.5) { const l = fresh(pool).filter(id => PLAN.dim.includes(id)); if (l.length) return any(l); }
    const fl = last.filter(id => fresh(pool).includes(id));
    return fl.length && Math.random() < 0.45 ? any(fl) : any(fresh(pool));      // spesso uno degli ultimi sbloccati
  }
  // per gli scenari: uno della lista (piu' quelli che la libreria assegna a questo scenario con meta.scena)
  function pickFrom(list, roomN, scena) {
    if (!mod) return 'segnaposto';
    if (forced && have(forced)) return forced;
    const extra = Object.keys(mod.MONSTERS).filter(id => [].concat(mod.MONSTERS[id].scena || []).includes(scena));
    return any(fresh(list.concat(extra).filter(have)));
  }
  const rara = mod ? Object.keys(mod.MONSTERS).filter(id => mod.MONSTERS[id].rara) : [];      // riservata all'evento rarissimo
  // chi attraversa il corridoio, chi sta nello spiraglio, chi si intravede in fondo
  function walkerId(roomN) {
    if (!mod) return 'segnaposto';
    if (forced && have(forced)) return forced;
    const ok = [].concat(...PLAN.tiers.filter((t, i) => roomN + 3 >= PLAN.tierFrom[i])); return any(fresh(PLAN.walkers.filter(id => have(id) && ok.includes(id))));
  }
  // chi ti segue: lo stesso per tutta la caccia
  function chaseId(roomN = 1) {
    if (!mod) return 'segnaposto';
    if (forced && have(forced)) return forced;
    return any(fresh(PLAN.chase.filter(c => have(c[0]) && roomN >= c[1]).map(c => c[0])));
  }
  const kindsOf = (id) => KINDS[id] || ['rush', 'behind', 'blink'], cached = (id, side, wide) => cache.has(keyOf(id, side, wide));
  return { builds, paint, reserve(id) { reserved = id || ''; }, force(id) { forced = id; }, walkers: PLAN.walkers, kindsOf, cached, get, want, pump, newRoom, pickId, pickFrom, rara, walkerId, chaseId, note, variant, has: have, hasMonsters: !!mod, roster: mod ? Object.keys(mod.MONSTERS) : [], meta: mod ? mod.MONSTERS : {}, cache, queue, seen };
}
