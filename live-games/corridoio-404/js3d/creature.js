// Adattatore per "la cosa dietro la porta sbagliata".
// Il gioco parla solo con questa interfaccia; dietro ci sono i mostri di retro/monsters.js
// (buildMonster(id, kit, opts)) oppure, se il modulo manca o USE_MONSTERS e' false, una persona di retro/figure.js.
import { buildFigure } from '../retro/figure.js';

export const USE_MONSTERS = true;

// Chi compare, e quando. Gli id sono quelli del roster di monsters.js; quelli che mancano vengono ignorati.
export const PLAN = {
  tiers: [                      // piu' vai avanti, piu' se ne sbloccano (e i peggiori escono piu' spesso)
    ['senzavolto', 'bocca'],            // stanze 1+
    ['piegato', 'tremito'],             // 6+
    ['stirato', 'lenzuolo'],            // 12+
    ['doppio', 'cucito'],               // 20+
    ['mani']                            // 30+
  ],
  tierFrom: [1, 6, 12, 20, 30],
  boss: ['mani', 'doppio', 'stirato'],  // fissi per le prove ogni 10 stanze (a rotazione)
  chase: ['lungo', 'soffitto'],         // quelli che ti seguono nel corridoio (caccia e avvistamenti lontani)
  dim: ['senzavolto', 'lenzuolo', 'tremito']   // sagoma debole: meglio nelle stanze buie o con la luce che salta
};

// Inquadratura dello scatto, mostro per mostro. Il mostro porta la testa (o le mani) a circa mezzo metro
// dal "bersaglio" = gli occhi di chi guarda; qui si decide dove mettere quel bersaglio rispetto alla camera:
//   back = metri PRIMA della camera (piu' grande = il mostro si ferma piu' lontano e si vede piu' corpo)
//   up   = metri sopra/sotto l'altezza degli occhi,  side = metri di lato
//   torch = quanto resta accesa la torcia durante lo scatto (da vicino brucia i toni chiari)
export const FRAME = {
  default:    { back: 0.45, up: 0, side: 0, torch: 0.6, peek: true },
  senzavolto: { back: 0.5, up: -0.06 },                  // la testa liscia tra le mani che cercano
  bocca:      { back: 0.7, up: 0.08 },                   // il nero della bocca, ma con la testa intorno
  piegato:    { back: 0.5 },                             // la faccia rovesciata tra i palmi
  tremito:    { back: 0.4, torch: 0.9 },                 // vestito scuro: serve piu' luce per vedere la testa che vibra
  stirato:    { back: 0.55 },                            // la testa arriva prima del corpo
  lenzuolo:   { back: 1.5, up: 0.1, peek: false },       // troppo largo per sbirciare: resta fermo sulla soglia
  doppio:     { back: 0.75, up: 0.02 },                  // le due teste insieme
  cucito:     { back: 0.45 },
  mani:       { back: 0.95, up: 0.05 },                  // le braccia che si aprono intorno allo stipite
  lungo:      { back: 0.55 },
  soffitto:   { back: 0.5 }
};

function hash(n) { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); }

export async function createCreatures({ scene, kit, door, room }) {
  let mod = null;
  if (USE_MONSTERS) { try { mod = await import('../retro/monsters.js'); } catch (e) { console.warn('monsters.js non disponibile, uso il segnaposto'); } }
  const have = (id) => !!(mod && mod.MONSTERS[id]);
  const forced = new URLSearchParams(location.search).get('mon');      // solo per le prove: ?mon=<id>
  const cache = new Map();      // chiave -> creatura costruita (al massimo 3 in memoria)

  function wrapMonster(id, side) {
    let self = null;
    const m = mod.buildMonster(id, kit, { door: { hw: door.hw, h: door.h, z: 0.12 }, room: { hw: room.hw, h: room.h }, side, shadow: false,
      onEvent: (name, data) => { const w = self; if (w) w.ev = true; if (w && w.group.visible && typeof Snd !== 'undefined') Snd.monster(id, name, { pan: w.pan || 0, dist: w.dist == null ? 3 : w.dist }); } });
    const meta = mod.MONSTERS[id];
    return self = {
      id, monster: true, gait: meta.gait || { speed: 0.8, runSpeed: 4 }, durations: meta.durations || {}, variants: meta.scare || [],
      face: typeof m.facePoint === 'function' ? (v) => m.facePoint(v) : null,
      group: m.group, height: m.height, states: (FRAME[id] && FRAME[id].peek === false) ? m.states.filter(s => s !== 'peek') : m.states, place: meta.posto, doorZ: -0.32,
      frame: { ...FRAME.default, ...(FRAME[id] || {}) },
      setState(s, t) { return m.setState(s, t); },
      aim(x, y, z) { m.setTarget(x, y, z); },
      update(T) { m.update({ time: T }); },
      triangles() { return m.triangles(); },
      dispose() { m.dispose(); }
    };
  }
  function wrapFigure() {
    const f = buildFigure({ clothing: 'cardigan', hair: 'sidepart', pose: 'stand', shadow: false, build: 'slim',
      anomalies: { neckTilt: 0.52, armLength: 1.3, wideSmile: true } }, kit);
    let st = 'idle', t0 = 0;
    return {
      id: 'segnaposto', monster: false, gait: { speed: 0.8, runSpeed: 4 }, durations: {}, variants: [], face: null, group: f.group, height: 1.72, eye: 1.6, states: ['idle', 'approach', 'reveal', 'lunge', 'peek'], place: 'porta', doorZ: -1.5,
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
  function get(id, side = 1, keep = []) {
    const key = id + (side < 0 ? '-' : '+');
    if (cache.has(key)) { const c = cache.get(key); cache.delete(key); cache.set(key, c); return c; }
    const c = id === 'segnaposto' ? wrapFigure() : wrapMonster(id, side);
    c.key = key; c.group.visible = false; scene.add(c.group);
    cache.set(key, c);
    if (cache.size > 3) for (const [k, o] of cache) { if (o === c || keep.includes(o) || o.group.visible) continue; cache.delete(k); scene.remove(o.group); o.dispose(); break; }
    return c;
  }
  // quale creatura dietro la porta di questa stanza. ctx: { boss, dim }
  // mostri nuovi (monsters.js v2) non ancora nella tabella: distribuiti sulla profondita' in ordine di elenco
  if (mod) {
    const known = new Set([].concat(...PLAN.tiers, PLAN.chase));
    const extra = Object.keys(mod.MONSTERS).filter(id => !known.has(id) && mod.MONSTERS[id].posto !== 'corridoio');
    extra.forEach((id, k) => { PLAN.tiers[1 + (k % (PLAN.tiers.length - 1))].push(id); });
    Object.keys(mod.MONSTERS).filter(id => !known.has(id) && mod.MONSTERS[id].posto === 'corridoio').forEach(id => PLAN.chase.push(id));
  }
  const recent = [];            // gli ultimi usciti: lo stesso mostro non torna prima di circa 6 stanze
  function note(id, roomN) { recent.push({ id, n: roomN }); while (recent.length > 6) recent.shift(); }
  const fresh = (list, roomN) => { const l = list.filter(id => !recent.some(r => r.id === id && Math.abs(roomN - r.n) < 6)); return l.length ? l : list; };
  function pickId(roomN, ctx = {}) {
    if (!mod) return 'segnaposto';
    if (forced && have(forced)) return forced;
    const low = (id) => !ctx.maxH || (mod.MONSTERS[id].altezza || mod.MONSTERS[id].height || 1.8) <= ctx.maxH;      // chi deve passare sotto un'apertura
    const ok = (list) => list.filter(id => have(id) && low(id));
    if (ctx.boss) { const l = ok(PLAN.boss); if (l.length) return l[Math.floor(roomN / 10) % l.length]; }
    let pool = [], last = [];
    PLAN.tiers.forEach((t, i) => { if (roomN >= PLAN.tierFrom[i]) { const l = ok(t); if (l.length) { last = l; pool = pool.concat(l); } } });
    if (!pool.length) pool = Object.keys(mod.MONSTERS);
    // stanza buia o luce che salta: tocca a quelli che da lontano sembrano quasi una persona
    if (ctx.dim) { const l = fresh(pool.filter(id => PLAN.dim.includes(id)), roomN); if (l.length && !recent.some(r => r.id === l[0] && l.length === 1)) return l[Math.floor(hash(roomN + 3) * l.length)]; }
    // meta' delle volte esce uno degli ultimi sbloccati (i peggiori)
    last = fresh(last, roomN); pool = fresh(pool, roomN);
    return hash(roomN) < 0.5 && last.length ? last[Math.floor(hash(roomN + 7) * last.length)] : pool[Math.floor(hash(roomN + 13) * pool.length)];
  }
  // chi ti segue: di solito Il Lungo; nelle stanze dispari quello che cammina sul soffitto
  function chaseId(roomN = 0) {
    if (!mod) return 'segnaposto';
    const l = PLAN.chase.filter(have); if (!l.length) return pickId(1);
    return l[roomN % 2 ? Math.min(1, l.length - 1) : 0];
  }
  return { get, pickId, chaseId, note, has: have, hasMonsters: !!mod, roster: mod ? Object.keys(mod.MONSTERS) : [], meta: mod ? mod.MONSTERS : {} };
}
