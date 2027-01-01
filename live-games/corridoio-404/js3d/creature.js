// Adattatore per "la cosa dietro la porta sbagliata".
// Il gioco parla solo con questa interfaccia; dietro puo' esserci:
//   - un mostro di retro/monsters.js (buildMonster(id, kit, opts) -> { group, update, setState, dispose, height })
//   - oppure, finche' monsters.js non c'e', una persona di retro/figure.js come segnaposto.
// Per attivare i mostri: copiare style-lab/src/monsters.js in retro/ e mettere USE_MONSTERS = true qui sotto.
import * as THREE from '../vendor/three.module.js';
import { buildFigure } from '../retro/figure.js';

export const USE_MONSTERS = false;

// Chi compare, e quando. I nomi sono gli id del roster di monsters.js; quelli che mancano vengono ignorati.
export const PLAN = {
  tiers: [                      // dal piu' "leggero" al peggiore: piu' vai avanti, piu' se ne sbloccano
    ['senzavolto', 'bocca'],            // stanze 1+
    ['piegato', 'tremito'],             // 6+
    ['stirato', 'lenzuolo'],            // 12+
    ['doppio', 'cucito'],               // 20+
    ['mani']                            // 30+
  ],
  tierFrom: [1, 6, 12, 20, 30],
  boss: ['mani', 'doppio', 'stirato'],  // fissi per le prove ogni 10 stanze (a rotazione)
  chase: ['lungo', 'soffitto']          // quello che ti segue durante la caccia
};

function hash(n) { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); }

export async function createCreatures({ scene, kit, door, room }) {
  let mod = null;
  if (USE_MONSTERS) { try { mod = await import('../retro/monsters.js'); } catch (e) { console.warn('monsters.js non disponibile, uso il segnaposto'); } }
  const have = (id) => !!(mod && mod.MONSTERS[id]);
  const cache = new Map();      // id -> creatura costruita (al massimo 3 in memoria)

  function wrapMonster(id) {
    const m = mod.buildMonster(id, kit, { door: { hw: door.hw, h: door.h, z: 0.12 }, room: { hw: room.hw, h: room.h }, target: [0, 1.5, 1.95], shadow: false });     // la camera e' a 2.42 m dalla porta aperta: il mostro si ferma mezzo metro prima
    const meta = mod.MONSTERS[id];
    return {
      id, monster: true, group: m.group, height: m.height || meta.altezza || 1.8, eye: Math.min(1.6, (m.height || meta.altezza || 1.8) * 0.88),
      states: meta.stati || mod.MONSTER_STATES, doorZ: -0.12,
      setState(s, t) { if (this.states.includes(s)) m.setState(s, t); else m.setState('idle', t); },
      update(T) { m.update({ time: T }); },
      dispose() { m.dispose(); }
    };
  }
  function wrapFigure() {
    const f = buildFigure({ clothing: 'cardigan', hair: 'sidepart', pose: 'stand', shadow: false, build: 'slim',
      anomalies: { neckTilt: 0.52, armLength: 1.3, wideSmile: true } }, kit);
    let st = 'idle', t0 = 0;
    return {
      id: 'segnaposto', monster: false, group: f.group, height: 1.72, eye: 1.6, states: ['idle', 'approach', 'reveal', 'lunge', 'peek'], doorZ: -1.5,
      setState(s, t) { st = s; t0 = t; },
      update(T) {
        const k = st === 'lunge' ? Math.min(1, (T - t0) / 0.5) : 0;
        f.update({ time: T, breathe: Math.sin(T * 1.25), sway: Math.sin(T * 0.6), blink: (T % 4.3) > 4.17 ? 0.1 : 1, tilt: 0.05 + k * 0.5 });
      },
      dispose() { f.dispose(); }
    };
  }
  function get(id) {
    if (cache.has(id)) { const c = cache.get(id); cache.delete(id); cache.set(id, c); return c; }
    const c = id === 'segnaposto' ? wrapFigure() : wrapMonster(id);
    c.group.visible = false; scene.add(c.group);
    cache.set(id, c);
    if (cache.size > 3) { const old = cache.keys().next().value; const o = cache.get(old); cache.delete(old); scene.remove(o.group); o.dispose(); }
    return c;
  }
  // quale creatura per questa stanza
  function pickId(roomN, ctx) {
    if (!mod) return 'segnaposto';
    const ok = (list) => list.filter(have);
    if (ctx.chase) { const l = ok(PLAN.chase); if (l.length) return l[0]; }
    if (ctx.boss) { const l = ok(PLAN.boss); if (l.length) return l[Math.floor(roomN / 10) % l.length]; }
    let pool = [], last = [];
    PLAN.tiers.forEach((t, i) => { if (roomN >= PLAN.tierFrom[i]) { const l = ok(t).filter(id => mod.MONSTERS[id].stati.includes('peek')); if (l.length) { last = l; pool = pool.concat(l); } } });
    if (!pool.length) pool = Object.keys(mod.MONSTERS);
    // i piu' recenti (i peggiori sbloccati) escono piu' spesso
    const r = hash(roomN);
    return r < 0.5 && last.length ? last[Math.floor(hash(roomN + 7) * last.length)] : pool[Math.floor(hash(roomN + 13) * pool.length)];
  }
  function chaseId() { if (!mod) return 'segnaposto'; const l = PLAN.chase.filter(have); return l.length ? l[0] : pickId(1, {}); }

  return { get, pickId, chaseId, hasMonsters: !!mod, roster: mod ? Object.keys(mod.MONSTERS) : [] };
}
