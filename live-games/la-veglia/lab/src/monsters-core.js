// Monster library, round 2: public builder. See MOSTRI.md.
//   import { MONSTERS, buildMonster } from './monsters.js';
//   const m = buildMonster('lungo', { M: world.M, T: world.T, noND: world.noND, mats: world.mats }, { onEvent: (name, data) => sfx(name, data) });
//   scene.add(m.group);                       // origin at the feet, facing +z, metres
//   m.setState('walk');                       // then move m.group.position along its +z at MONSTERS.lungo.gait.speed
//   m.update(idle(t));                        // every frame
//   m.facePoint(v)                            // world position of the face, for the camera
import * as THREE from '../vendor/three.module.js';
import { createRig, V, hash } from './monsters-rig.js';
import { OLD } from './monsters-vecchi.js';
import * as NV from './monsters-nuovi.js';
import { ABOMINI } from './monsters-abomini.js';
import { SCENE } from './monsters-scene.js';

const DEFS = { ...OLD, ...(NV.NUOVI || NV.NEW || {}), ...ABOMINI };
const LOCO = { walk: 1, approach: 1, run: 1, retreat: -1 };
export const MONSTER_STATES = ['idle', 'approach', 'walk', 'run', 'turn', 'unfold', 'retreat', 'reveal', 'peek', 'lunge', 'lunge2'];
export const MONSTERS = {};
// pace of the scares: the scenes are written a little slower than they are played
const PASSO = 0.84, passo = (d) => (d.meta && d.meta.rara ? 1 : PASSO), R3 = (v) => +v.toFixed(3);
for (const id in DEFS) {
  const d = DEFS[id];
  MONSTERS[id] = { scena: SCENE[id] || '', rara: false, ...d.meta, stati: d.states.slice(), gait: { speed: d.speed, runSpeed: d.runSpeed }, scare: d.scare.slice(), durations: Object.fromEntries(Object.entries(d.durations).map(([k, v]) => [k, /^lunge/.test(k) ? R3(v * passo(d)) : v])), tempi: Object.fromEntries(Object.entries(d.tempi || {}).map(([k, t]) => [k, Object.fromEntries(Object.entries(t).map(([e, v]) => [e, R3(v * passo(d))]))])) };
}

let uid = 0;
// opts: { fps, scale, shadow, side (+1/-1 jamb for 'peek'), glow (hex), door:{hw,h,z}, room:{hw,h}, target:[x,y,z] (viewer's eyes in
//         the monster's own space for the lunges), scareScale (> 1 = slower lunges; monster.durations / monster.tempi give the real times),
//         onEvent(name, data) }
export function buildMonster(id, kit, opts = {}) {
  const def = DEFS[id];
  if (!def) throw new Error(`unknown monster "${id}" (have: ${Object.keys(DEFS).join(', ')})`);
  const meta = MONSTERS[id];
  const o = { fps: def.fps, scale: 1, shadow: true, side: 1, glow: 0x191919, scareScale: 1, ...opts };
  const door = { hw: 0.55, h: 2.1, z: 0.12, ...(opts.door || {}) }, room = { hw: 0.8, h: 2.6, ...(opts.room || {}) };
  const target = V(0, 1.5, 1.25); if (opts.target) target.set(...opts.target);
  const rig = createRig(def.sets || 1); rig.bodies = [];
  const ctx = { rig, door, room, target, opts: o, contacts: [] };
  const pose = def.build(ctx);
  const key = `monster${++uid}`, tex = rig.texture();
  kit.T[key] = { low: tex, hi: tex, px: tex };
  const mat = kit.M(key, 0xffffff, { fig: true, char: true, emissive: new THREE.Color(o.glow) });
  const root = new THREE.Group(), inner = new THREE.Group();
  root.scale.setScalar(o.scale); root.add(inner); inner.add(rig.build(mat));
  const extraMats = [mat];
  let shadow = null;
  if (o.shadow && kit.T.shadow) {
    const sm = kit.M('shadow', 0x000000, { transparent: true, opacity: 0.78, fog: 0.3 });
    sm.polygonOffset = true; sm.polygonOffsetFactor = -2; sm.polygonOffsetUnits = -2; extraMats.push(sm);
    shadow = new THREE.Mesh(new THREE.PlaneGeometry(1.0, 0.8), sm); shadow.rotation.x = -Math.PI / 2; shadow.position.y = 0.006; shadow.renderOrder = 2; shadow.userData.noND = true;
    inner.add(shadow); if (kit.noND) kit.noND.push(shadow);
  }
  let state = 'idle', t0 = null, lastTick = null, dirty = true, lastT = 0, prevTs = null, nTick = 0, blendN = 0;
  let trav = 0, tickTrav = 0, D = 0, Dw = 0, lastPos = null, lastTq = null, skipC = true;
  const fwd = V(), dp = V(), face = V(0, 1.5, 0), prevC = new Map();
  const fire = (name, data) => { if (o.onEvent) o.onEvent(name, data || {}); };
  const c = {
    st: 'idle', t: 0, ts: 0, d: 0, dt: 0, door, room, target, side: o.side, face, ground: V(), opts: o,
    E(time, name, data) { const p = prevTs == null ? c.ts - 1 / o.fps - 1e-6 : prevTs; if (time > p && time <= c.ts) fire(name, data); },
    P(period, name, data, phase = 0) { if (prevTs != null && Math.floor((c.ts - phase) / period) !== Math.floor((prevTs - phase) / period)) fire(name, data); },
    ev: fire,
  };
  const sc = Math.max(0.25, o.scareScale || 1), durate = { ...meta.durations }, tempi = {};
  for (const k of meta.scare) { durate[k] = +(durate[k] * sc).toFixed(3); tempi[k] = {}; for (const e in meta.tempi[k] || {}) tempi[k][e] = +(meta.tempi[k][e] * sc).toFixed(3); }
  const allContacts = () => { const out = []; for (const B of rig.bodies) for (const k in B.contacts) { const x = B.contacts[k]; x.name = x.name || k; out.push(x); } for (const x of ctx.contacts) out.push(x); return out; };
  const api = {
    id, group: root, rig, height: meta.altezza * o.scale, meta, durations: durate, tempi, states: meta.stati.slice(), target, material: mat,
    get state() { return state; },
    get stateTime() { return t0 === null ? 0 : lastT - t0; },
    // at: clock value (same units as idleState.time) at which the state begins; default = now
    setState(name, at) {
      const ok = meta.stati.includes(name), nx = ok ? name : 'idle';
      if (rig.pos && lastTick !== null && nx !== state) { rig.snapshot(); blendN = nx === 'peek' || state === 'peek' ? 0 : (def.blend == null ? 3 : def.blend); } else blendN = 0;
      state = nx; t0 = at ?? null; dirty = true; prevTs = null; nTick = 0; skipC = true; lastTq = null;
      inner.scale.x = state === 'peek' && o.side < 0 ? -1 : 1;
      return ok;
    },
    setTarget(x, y, z) { target.set(x, y, z); dirty = true; },
    update(a) {
      const t = a && a.time != null ? a.time : performance.now() / 1000;
      lastT = t; if (t0 === null) t0 = t;
      // how far the game has carried the group along its own forward axis since the last call
      fwd.set(0, 0, 1).applyQuaternion(root.quaternion);
      if (lastPos) trav += dp.copy(root.position).sub(lastPos).dot(fwd) / o.scale; else lastPos = V();
      lastPos.copy(root.position);
      const tick = Math.floor(t * o.fps + 1e-4);
      if (tick !== lastTick || dirty) {
        lastTick = tick; dirty = false;
        const tq = tick / o.fps, ts = Math.max(0, Math.floor((t - t0) * o.fps + 1e-4) / o.fps) / (/^lunge/.test(state) ? sc * passo(def) : 1), dTr = trav - tickTrav, dt = lastTq == null ? ts : Math.max(0, tq - lastTq);
        if (Math.abs(dTr) > 1e-6) D += dTr; else if (LOCO[state]) D += LOCO[state] * (state === 'run' ? def.runSpeed : def.speed) * dt;
        tickTrav = trav; lastTq = tq;
        Dw = def.warp ? def.warp(D, tq, state) : D;
        c.st = state; c.t = tq; c.ts = ts; c.d = Dw; c.dt = dt; c.raw = t; c.n = nTick; c.sguardo = null;
        pose(c);
        // the eyes are never quite still: small jumps, then back on you
        { const n = Math.floor(tq * 1.4), g = c.sguardo || (hash(n) > 0.55 ? [(hash(n + 5) - 0.5) * 1.1, (hash(n + 11) - 0.5) * 0.4] : [0, 0]); for (const B of rig.bodies) if (B.morphs.occhiX) { B.m.occhiX = g[0]; B.m.occhiY = g[1]; } }
        rig.flush(nTick < blendN ? (nTick + 1) / (blendN + 1) : 1);
        for (const x of allContacts()) {
          const was = prevC.get(x); prevC.set(x, x.planted);
          if (!skipC && x.planted && was === false) fire(x.kind === 'hand' ? 'hand' : 'step', { side: x.side != null ? x.side : (/L$/.test(x.name) ? 1 : -1), heavy: !!(x.heavy || def.heavy) });
        }
        skipC = false; prevTs = ts; nTick++;
        if (shadow) { const g = rig.bodies[0] ? rig.bodies[0].Pw[0] : face; shadow.position.set(g.x, 0.006, g.z + 0.03); }
      }
      // stop-motion hold: between two animation frames the body stays where it was drawn, so planted feet never creep
      inner.position.z = (tickTrav - trav) + (Dw - D);
    },
    facePoint(out = new THREE.Vector3()) { root.updateWorldMatrix(true, true); return inner.localToWorld(out.copy(face)); },
    contacts() { root.updateWorldMatrix(true, true); return allContacts().map((x) => ({ name: x.name, planted: !!x.planted, p: inner.localToWorld(x.p.clone()).toArray() })); },
    triangles: () => rig.triangles + (shadow ? 2 : 0),
    dispose() {
      root.removeFromParent();
      root.traverse((m) => { if (m.geometry) m.geometry.dispose(); });
      tex.dispose(); delete kit.T[key];
      if (shadow && kit.noND) { const i = kit.noND.indexOf(shadow); if (i >= 0) kit.noND.splice(i, 1); }
      for (const m of extraMats) { m.dispose(); if (kit.mats) { const i = kit.mats.indexOf(m); if (i >= 0) kit.mats.splice(i, 1); } }
    },
  };
  api.update({ time: 0 }); t0 = null; lastTick = null; prevTs = null; nTick = 0; skipC = true; lastTq = null; D = 0; Dw = 0; lastPos = null; trav = 0; tickTrav = 0;
  return api;
}
export { PAINT } from './monsters-rig.js';      // see monsters-rig.js: lets a game paint a new monster a few rows per frame
