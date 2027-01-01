// Seven new aberrations on the MakeHuman rig. NUOVI has the same table shape as the other monsters (imported by monsters-core.js).
// Every pose is written with world-space leans: E(yaw, lx, lz) = turn by yaw, then lean lx towards +z (the viewer) and lz towards -x.
import * as THREE from '../vendor/three.module.js';
import { V, clamp, ss, lerp, fr, noise, hash, TAU, BI, cyc, makeGrid, makeChain, makeBody, ramp, tone } from './monsters-rig.js';
import { outfit, F } from './monsters-anim.js';
import { HUMAN_BASE as HB } from './human-base.js';

export const NUOVI = {};
export const NEW = NUOVI;
const PI = Math.PI, LOCO = { walk: 1, approach: 1, run: 1, retreat: 1 }, STATI = ['idle', 'approach', 'walk', 'run', 'turn', 'unfold', 'retreat', 'reveal', 'peek', 'lunge', 'lunge2'];

// ------------------------------------------------------------------ pose kit
const E = (yaw = 0, lx = 0, lz = 0) => ({ yaw, lx, lz });
const mix = (a, b, k) => E(lerp(a.yaw, b.yaw, k), lerp(a.lx, b.lx, k), lerp(a.lz, b.lz, k));
const eu = new THREE.Euler(), tv = V();
const GIRO = new THREE.Quaternion(), SU = V(0, 1, 0);          // whole-body turn of the crawlers, applied on top of every lean
const gira = (g) => GIRO.setFromAxisAngle(SU, g);
const qE = (e, out = new THREE.Quaternion()) => out.setFromEuler(eu.set(e.lx, e.yaw, e.lz, 'ZXY')).premultiply(GIRO);
const ry = (v, yaw) => { const c = Math.cos(yaw), s = Math.sin(yaw), x = v.x * c + v.z * s; v.z = -v.x * s + v.z * c; v.x = x; return v; };
const scatto = (x) => { x = clamp(x); return 1 - (1 - x) ** 3 + Math.sin(x * PI) * 0.12 * (1 - x); };   // very fast start, small overshoot
const len = (K) => +(K.ant + K.atk + K.hold + K.fol).toFixed(2);
const PARI = HB.bones.map((b) => b.parent), CLAV = { 1: BI['clavicle.L'], [-1]: BI['clavicle.R'] }, SPAL = { 1: BI['upperarm01.L'], [-1]: BI['upperarm01.R'] }, ANCA = { 1: BI['upperleg01.L'], [-1]: BI['upperleg01.R'] };
const SPINA = [5, 4, 3, 2, 1].map((n) => BI[`spine0${n}`]), N1 = BI.neck01, N2 = BI.neck02, TESTA = BI.head, qz = new THREE.Quaternion();
const JAW = BI.jaw, mandibola = (B) => { if (JAW == null) return; const m = B.m.jaw || 0, a = ((B.cfg.jaw && B.cfg.jaw.open) || 0.5) * m * 0.72, k = B.cfg.head || 1; B.Pw[JAW].copy(B.N[JAW]).sub(B.N[TESTA]); B.Pw[JAW].y -= 0.024 * m * k; B.Pw[JAW].z += 0.016 * m * k; B.Pw[JAW].applyQuaternion(B.Qw[TESTA]).add(B.Pw[TESTA]); B.Qw[JAW].copy(B.Qw[TESTA]).multiply(qz.setFromEuler(eu.set(a, 0, 0, 'YXZ'))); };
// torso from world leans. P: { root, p (pelvis), c (chest), n (neck), h (head), shrug:{1,-1}, pin (the face lands there), bow }
function corpo(B, P) {
  const { Qw, Pw, N } = B, fk = (i) => { const pa = PARI[i]; Pw[i].copy(N[i]).sub(N[pa]).applyQuaternion(Qw[pa]).add(Pw[pa]); };
  qE(P.p, Qw[0]); Pw[0].copy(P.root);
  SPINA.forEach((b, k) => { const u = (k + 1) / 5; const e = mix(P.p, P.c, u); if (P.bow) e.lx += P.bow * Math.sin(u * PI); qE(e, Qw[b]); fk(b); });
  const n = P.n || mix(P.c, P.h, 0.5); qE(mix(P.c, n, 0.6), Qw[N1]); fk(N1); qE(P.n ? n : mix(P.c, P.h, 0.7), Qw[N2]); fk(N2);
  fk(TESTA); qE(P.h, Qw[TESTA]);
  for (const s of [1, -1]) { const q = Qw[CLAV[s]].copy(Qw[SPINA[4]]); q.multiply(qz.setFromEuler(eu.set(0, -s * ((P.fwd && P.fwd[s]) || 0), s * ((P.shrug && P.shrug[s]) || 0), 'YXZ'))); fk(CLAV[s]); fk(SPAL[s]); Qw[SPAL[s]].copy(Qw[CLAV[s]]); fk(ANCA[s]); Qw[ANCA[s]].copy(Qw[0]); }
  if (P.pin) { const d = tv.copy(P.pin).sub(B.face()).clone(); for (const i of [0, ...SPINA, N1, N2, TESTA, CLAV[1], CLAV[-1], SPAL[1], SPAL[-1], ANCA[1], ANCA[-1]]) Pw[i].add(d); P.root.copy(Pw[0]); }
  mandibola(B);
}
const HANG = { curl: 0.28 };
// limbs of a biped from P.feet / P.arm (default: arms hang from the shoulders, elbows back)
function arti(B, P) {
  for (const s of [1, -1]) {
    const f = P.feet[s]; B.leg(s, f, f.pole || ry(V(s * 0.14, 0, 1), P.p.yaw), { inv: P.inv });
    const a = (P.arm && P.arm[s]) || {}, y = P.c.yaw;
    if (a.p) B.arm(s, a.p, a.pole || ry(V(s * 0.6, -0.5, -0.8), y), a.o || HANG);
    else { const h = ry(V(s * 0.07, -B.armLen * 0.95, 0.05), y); if (a.add) h.add(a.add); B.arm(s, h.add(B.shoulder(s)), a.pole || ry(V(s * 0.35, -0.2, -1), y), a.o || HANG); }
  }
}
const GA = { S: 1.1, beta: [0.62, 0.62], off: [0, 0.5], width: 0.1, lift: 0.09, bob: 0.03, sway: 0.035, yawA: 0.12, rollA: 0.06, toe: 0.12, hipK: 0.97, heel: 1, arm: 0.14, lean: 0.05 };
// gait with planted feet: returns feet, pelvis offsets and the phase. yaw = where the legs point (PI = walking backwards)
function passi(B, G, d, a, yaw = 0) {
  const A = TAU * (fr(d / G.S + G.off[0]) - G.beta[0] / 2), feet = {};
  for (const s of [1, -1]) {
    const k = s > 0 ? 0 : 1, cy = cyc(d, G.S, G.off[k], G.beta[k]), f = { ball: V(), pitch: 0, yaw: yaw + s * G.toe, roll: 0, planted: true, cy }; let y = 0, pt = 0;
    if (a) {
      if (cy.st) pt = cy.k < 0.12 ? -0.25 * (1 - cy.k / 0.12) : 0.75 * ss(0.62, 1, cy.k);
      else { const u = cy.u; y = G.lift * Math.sin(PI * u ** 0.8); pt = lerp(0.75, -0.25, ss(0.05, 0.85, u)); f.planted = false; }
      pt *= G.heel; if (G.tip) pt = Math.max(pt, G.tip);
      if (G.drag === s && !cy.st) { y = 0.01; pt = 0.6; f.roll = -s * 0.5; f.trascina = true; }
    } else if (G.tip) pt = G.tip;
    f.pitch = pt; ry(f.ball.set(s * G.width, 0, 0), yaw); f.ball.y = y; if (a) f.ball.z += cy.z; feet[s] = f;
  }
  return { A, feet, x: G.sway * Math.cos(A) * a, y: (G.bob * Math.cos(2 * A) - G.bob) * a, yaw: G.yawA * Math.sin(A) * a, lz: G.rollA * Math.cos(A) * a };
}
// lower the pelvis until both feet are reachable
const siedi = (B, P) => { for (let it = 0; it < 3; it++) { let need = 0; qE(P.p, qz); for (const s of [1, -1]) { const f = P.feet[s], h = tv.copy(B.N[ANCA[s]]).sub(B.N[0]).applyQuaternion(qz).add(P.root), dx = f.ball.x - h.x, dz = f.ball.z - h.z - Math.cos(f.yaw) * B.ball * 0.7, up = Math.max(0, f.pitch) * 0.09, hy = Math.sqrt(Math.max(0.01, (B.legLen * 0.992) ** 2 - dx * dx - dz * dz)); need = Math.max(need, h.y - (f.ball.y + B.ank + up) - hy); } if (need <= 0) break; P.root.y -= need; } };

// ------------------------------------------------------------------ jumpscare engine. The face is pinned, the trunk bends only as much as the legs need,
// the feet really step. K: { ant, atk, hold, fol, ritiro:V (wind-up offset), via:V (mid point, e.g. down on the floor), dist, jaw, h0/h1 (head leans), c0 (chest), py, lead, arm(s, z) }
function assalto(B, c, P, K, F0, feet0) {
  const ts = c.ts, T = c.target, t1 = K.ant, t2 = t1 + K.atk, t3 = t2 + K.hold, an = ss(0, K.ant * 0.8, ts), k = scatto((ts - t1) / K.atk), hold = ts >= t2 && ts < t3, f = ss(t3, t3 + K.fol, ts), h = ss(t2, t3, ts);
  c.E(0.02, 'breath'); c.E(t1, 'attack'); c.E(t2, 'hold');
  const F1 = V(T.x, Math.min(T.y - 0.03, B.hip + B.headY + (K.su || 0)), T.z - (K.dist || 0.36)).add(K.off || V()), viva = ts >= t1 && ts < t3 ? 1 : 0, w = (s, q = 27) => noise(c.t * q, s) * viva;
  const A0 = F0.clone().addScaledVector(K.ritiro || V(0, -0.06, -0.14), an), kv = K.via ? scatto((ts - t1 * 0.45) / (K.tv || 0.22)) : 0;
  if (K.via) { A0.lerp(tv.set(T.x, 0, T.z).add(K.via), kv); c.E(t1 * 0.45, 'crack'); c.E(t1 * 0.45 + 0.15, 'step', { side: 0, heavy: true }); }
  const face = A0.clone().lerp(F1, k); const fin = face.clone(); face.add(V(w(1) * 0.012, w(2) * 0.012, w(3) * 0.008 + 0.03 * h * (1 - f))).add((K.uscita || V(0, -0.1, -0.22)).clone().multiplyScalar(f));
  B.m.jaw = (K.jaw == null ? 1 : K.jaw) * clamp(0.1 * an + 0.85 * k + 0.15 * h - 0.35 * f);
  const h0 = K.h0 || E(0, 0.1, 0.3), h1 = K.h1 || E(0, -0.05, -0.12), c0 = K.c0 || E(), p0 = K.p0 || E();
  if (K.n) P.n = K.n; P.h = mix(mix(E(), h0, an), h1, k);
  const yF = B.hip * (K.alto || 0.8), risolvi = (pin, minY) => { for (let b = K.b0 || 0; b < 1.9; b += 0.08) { P.p = E(p0.yaw, p0.lx + b * 0.5, p0.lz); P.c = E(c0.yaw, c0.lx + b, c0.lz); P.pin = pin; P.root = V(); corpo(B, P); if (B.Pw[0].y >= minY) break; } return B.Pw[0]; };
  if (ts < t2 || !B._r1) B._r1 = risolvi(F1, yF).clone(); const r1 = B._r1, yaw = p0.yaw, lead = K.lead || 1, mr = Math.sqrt(Math.max(0.01, (B.legLen * 0.96) ** 2 - (r1.y - B.hipDrop - B.ank) ** 2)), g = V(r1.x, 0, r1.z); risolvi(face, K.via ? lerp(0.34, yF, clamp(k)) : yF);
  P.h.lz += w(5, 15) * 0.06 + (K.gira || 0.25) * h; P.h.yaw += w(6, 13) * 0.04; P.root = V(); corpo(B, P);
  const kf = (s) => ss(s === lead ? 0.05 : 0.3, s === lead ? 0.6 : 0.95, clamp((ts - t1) / K.atk)); P.feet = {};
  for (const s of [1, -1]) { const q = kf(s), a = feet0[s].ball, e = ry(V(s * (K.largo || 0.15), 0, 0), yaw).add(g); e.z += s === lead ? Math.min(0.17, mr * 0.5) : -Math.min(0.32, mr * 0.6); e.add(tv.copy(K.uscita || V(0, -0.1, -0.22)).setY(0).multiplyScalar(f)); P.feet[s] = { ball: a.clone().lerp(e, q).setY(Math.sin(q * PI) * 0.12), yaw: yaw + s * 0.15, pitch: lerp(feet0[s].pitch || 0, s === lead ? 0.02 : 0.45, q), roll: 0, planted: ts < t1 || (ts >= t2 && f <= 0) }; }
  c.E(t1 + K.atk * 0.6, 'step', { side: lead, heavy: true });
  const z = { an, k, h, f, hold, face: fin, T, w, ts, t1, t2, t3, kv }; P.arm = {}; if (K.arm) for (const s of [1, -1]) P.arm[s] = K.arm(s, z, B, c); if (K.extra) K.extra(c, B, P, z);
  return z;
}
// open hands that close in on both sides of the camera
const artiglio = (s, z, q, o = {}) => ({ p: V(z.T.x + s * lerp(0.5, o.x || 0.15, q), z.T.y + lerp(-0.5, o.y == null ? -0.25 : o.y, q) + z.w(20 + s, 30) * 0.008 - 0.3 * z.f, z.T.z + lerp(-0.85, o.z || -0.43, q) - 0.15 * z.f), pole: V(s, -0.6, -0.3), o: { curl: lerp(0.15, 0.3, z.h), spread: 1, dir: V(-s * 0.18, 1, 0.22), nrm: V(-s * 0.25, -0.2, 1) } });

// ------------------------------------------------------------------ biped state machine
function bipede(spec) {
  const G0 = { ...GA, ...spec.G }, GR = { ...G0, S: G0.S * 1.6, beta: [0.42, 0.42], lift: G0.lift * 2, lean: G0.lean + 0.3, arm: G0.arm * 2, bob: G0.bob * 1.6, ...spec.run }, by = spec.yaw || 0, cyaw = spec.cyaw == null ? by : spec.cyaw;
  const ciclo = +(G0.S / spec.speed).toFixed(2), D = { idle: 3.6, approach: ciclo, walk: ciclo, retreat: ciclo, run: +(GR.S / spec.runSpeed).toFixed(2), turn: 2.4, unfold: 2.8, reveal: 2.2, peek: 1.6, lunge: len(spec.scare.lunge), lunge2: len(spec.scare.lunge2), ...(spec.durations || {}) };
  return {
    fps: spec.fps, speed: spec.speed, runSpeed: spec.runSpeed, heavy: spec.heavy, warp: spec.warp, blend: spec.blend, sets: spec.sets, scare: ['lunge', 'lunge2'], durations: D, states: STATI,
    build(ctx) {
      const B = makeBody(ctx.rig, spec.cfg), api = { B, G0, GR, D, ctx, F0: V(), feet0: null }, dopo = spec.parti ? spec.parti(ctx, B, api) : null;
      const nuova = () => ({ root: V(0, B.hip * G0.hipK, 0), p: E(by), c: E(cyaw, G0.lean), h: E(0), shrug: { 1: 0, [-1]: 0 }, arm: {} });
      const base = (c, st, P, G, d, a, giro = 0) => {
        const g = passi(B, G, d, a, by + giro); P.feet = P.feet || g.feet; P.g = g; P.a = a;
        P.root.x += g.x; P.root.y += g.y; P.p.yaw += g.yaw + giro; P.p.lz -= g.lz; P.p.lx += G.lean * 0.3; P.c.yaw += giro - g.yaw * 0.7; P.c.lz += g.lz * 0.5; P.c.lx += G.lean - G0.lean;
        if (a) for (const s of [1, -1]) P.arm[s] = { add: ry(V(0, Math.abs(Math.sin(g.A)) * 0.02, G.arm * Math.sin(g.A) * s), P.c.yaw), o: { curl: 0.3 } };
      };
      { const P = nuova(); base({}, 'idle', P, G0, 0, 0); if (spec.posa) spec.posa({ st: 'idle', t: 0, ts: 0, d: 0, E() {}, P() {}, door: ctx.door, room: ctx.room, target: ctx.target, side: 1 }, 'idle', P, api); siedi(B, P); corpo(B, P); B.face(api.F0); api.feet0 = P.feet; }
      return (c) => {
        const st = c.st, P = nuova(), u = clamp(c.ts / D[st]); B.m.jaw = spec.jaw0 || 0; api.z = null;
        if (st === 'lunge' || st === 'lunge2') { api.z = assalto(B, c, P, spec.scare[st], api.F0, api.feet0); if (spec.inAssalto) spec.inAssalto(c, st, P, api); arti(B, P); c.face.copy(B.face()); if (dopo) dopo(c, P, st); return; }
        const br = Math.sin(c.t * TAU / 3.6);
        if (LOCO[st]) base(c, st, P, st === 'run' ? GR : G0, c.d, 1);
        else if (st === 'turn') {
          const yb = PI * (1 - ss(0.25, 0.95, u)), yh = PI * (1 - ss(0.02, 0.4, u)), fs = (a, b) => { const x = clamp((u - a) / (b - a)) * 3, i = Math.min(2, Math.floor(x)), q = ss(0.1, 0.7, x - i); return { y: PI * (1 - (i + q) / 3), l: x > 0 && x < 3 && q > 0 && q < 1 ? Math.sin(q * PI) * 0.07 : 0 }; };
          base(c, st, P, G0, 0, 0, yb); P.h.yaw += yh; c.E(0.1, 'crack'); c.E(D.turn * 0.45, 'crack');
          for (const s of [1, -1]) { const f = fs(s > 0 ? 0.25 : 0.38, s > 0 ? 0.82 : 0.95), b = P.feet[s]; b.yaw = by + f.y + s * G0.toe; ry(b.ball.set(s * G0.width, 0, 0), by + f.y); b.ball.y = f.l; b.planted = f.l === 0; }
        } else if (st === 'unfold') {
          const j = (a, b) => scatto((u - a) / (b - a)), a1 = j(0.1, 0.38), a2 = j(0.36, 0.66), a3 = j(0.64, 0.9), dir = Math.cos(cyaw);
          base(c, st, P, G0, 0, 0); P.root.y -= (B.hip * G0.hipK - 0.34) * (1 - a1); P.root.z -= 0.22 * (1 - a1) * Math.cos(by); P.p.lx += 0.5 * (1 - a1) * Math.cos(by); P.c.lx += 1.5 * (1 - a2) * dir; P.h.lx += 1.5 * (1 - a3) * dir; P.h.lz += 0.5 * (1 - a3) * a2;
          for (const s of [1, -1]) P.arm[s] = { add: ry(V(-s * 0.05, 0.16, 0.3), cyaw).multiplyScalar(1 - a2), o: { curl: 0.3 + 0.4 * (1 - a2) } };
          c.E(D.unfold * 0.1, 'crack'); c.E(D.unfold * 0.36, 'crack'); c.E(D.unfold * 0.64, 'crack'); c.E(D.unfold * 0.3, 'cloth');
        } else if (st === 'peek') {
          const e = ss(0, 0.9, c.ts), w = 0.5 + 0.5 * Math.sin(c.ts * 0.8), hw = c.door.hw; base(c, st, P, G0, 0, 0); P.ps = { e, w, hw };
          const dx = hw + 0.3 - 0.07 * e; P.root.x += dx; P.root.z -= 0.06; for (const s of [1, -1]) { P.feet[s].ball.x += hw + 0.3; P.feet[s].ball.z -= 0.06; }
          P.p.lz += 0.16 * e; P.c.lz += (spec.sporge || 0.5) * e + 0.04 * w; P.h.lz += (spec.sporge || 0.5) * e + 0.2 + 0.1 * w; const s = Math.cos(cyaw) > 0 ? -1 : 1, hy = Math.min(spec.manoY || 1.25, B.hip + B.shY);
          P.arm[s] = { p: V(hw + 0.02, hy * (0.85 + 0.15 * e), c.door.z + 0.01), pole: V(0.6, -0.6, -0.5), o: { curl: 0.45 * e, dir: V(-1, 0.15, 0.25), nrm: V(0.1, 0, -1) } }; c.E(0.35, 'hand', { side: s }); c.P(3.6, 'breath');
        } else {
          base(c, st, P, G0, 0, 0); P.c.lx -= 0.025 * br; P.shrug[1] = P.shrug[-1] = 0.03 + 0.03 * br; P.root.x += 0.014 * Math.sin(c.t * 0.7); P.root.y -= 0.004; P.h.yaw += 0.08 * noise(c.t * 0.35, 2); P.h.lz += 0.05 * noise(c.t * 0.3, 4); c.P(3.6, 'breath');
          if (st === 'reveal') c.E(0.4, 'crack');
        }
        if (spec.posa) spec.posa(c, st, P, api, u);
        siedi(B, P); corpo(B, P); if (spec.braccia) spec.braccia(c, st, P, api, u); arti(B, P); c.face.copy(B.face()); if (dopo) dopo(c, P, st);
      };
    },
  };
}
// skirt / coat tail: rings around both legs with the lower rings dragged behind by a verlet chain. o: { rows, cols, top (above the pelvis), hem (0 hip .. 1 ankle), rx, rz, flare, tw, th }
function gonna(rig, B, paint, o) {
  const R = o.rows || 7, C = o.cols || 14, ap = o.aperta || 0, NC = ap ? C - 1 : C, G = makeGrid(rig, R, C, o.tw || 64, o.th || 48, paint, !ap), ch = makeChain(4, 0.22, { grav: 0.05, damp: 0.55 }), leg = (s, t, out) => { const h = B.Pw[ANCA[s]], k = B.Pw[BI[s > 0 ? 'lowerleg01.L' : 'lowerleg01.R']], a = B.Pw[BI[s > 0 ? 'foot.L' : 'foot.R']]; return t < 0.5 ? out.copy(h).lerp(k, t * 2) : out.copy(k).lerp(a, t * 2 - 1); };
  const a = V(), b = V(), m = V(), x = V(), z = V();
  return () => {
    const P = ch.step(tv.copy(B.Pw[0]));
    for (let i = 0; i < R; i++) {
      const t = i / (R - 1), q = Math.max(0, t * (1 + o.top) - o.top) * o.hem / 1, up = Math.max(0, o.top - t * (1 + o.top)) * 0.5;
      leg(1, q, a); leg(-1, q, b); m.copy(a).add(b).multiplyScalar(0.5); m.addScaledVector(tv.set(0, 1, 0).applyQuaternion(B.Qw[0]), up);
      x.copy(a).sub(b).setY(0); const d = x.length() / 2; if (d < 1e-3) x.set(1, 0, 0); x.normalize(); const want = V(1, 0, 0).applyQuaternion(B.Qw[0]).setY(0).normalize(); if (x.dot(want) < 0) x.negate(); x.lerp(want, 0.35).normalize(); z.set(-x.z, 0, x.x);
      const st0 = lerp(o.vita || 0.66, 1, ss(0, 0.35, t)), fl = o.flare * t, lg = ch.P[Math.min(3, Math.round(t * 3))], lx = (lg.x - B.Pw[0].x) * 0.5 * t, lz = (lg.z - B.Pw[0].z) * 0.5 * t;
      for (let j = 0; j <= NC; j++) { const th = ap + (j / NC) * (TAU - 2 * ap), w = 1 + (0.05 + 0.09 * t) * Math.cos(th * 5 + 1) * t, rx = st0 * (Math.max(d, 0.1) + o.rx + fl) * w, rz = st0 * (o.rz + fl + d * 0.25) * w, sn = -Math.sin(th), cs = Math.cos(th); G.set(i, j, m.x + x.x * sn * rx - z.x * cs * rz * -1 + lx, m.y + (i === R - 1 ? 0.012 * Math.cos(th * 3) : 0), m.z + x.z * sn * rx + z.z * cs * rz + lz); }
    }
  };
}
// drawn flesh: bags under the eyes, nose-to-mouth folds, forehead creases, hollow temples, blotches (k = strength)
const rughe = (k, o = {}) => (s, ax) => {
  const g = (x, y, rx, yy) => Math.exp(-(((ax - x) / rx) ** 2) - ((s.y - y) / yy) ** 2); let v = 0;
  v -= 0.34 * g(0.033, 1.614, 0.02, 0.0035) + 0.2 * g(0.034, 1.605, 0.022, 0.003) + 0.22 * g(0.062, 1.588, 0.016, 0.022) + 0.15 * g(0.08, 1.665, 0.014, 0.02);
  const t = clamp((1.6 - s.y) / 0.045), lx = lerp(0.019, 0.037, t); if (s.y < 1.602 && s.y > 1.55) v -= 0.34 * Math.exp(-(((ax - lx) / 0.0035) ** 2));
  if (s.y > 1.668) v -= 0.16 * ss(0.5, 1, Math.sin(s.y * 520 + Math.cos(s.x * 40) * 1.5)) * ss(0.06, 0.03, ax); v -= 0.22 * Math.exp(-(((ax - 0.007) / 0.0025) ** 2) - ((s.y - 1.65) / 0.009) ** 2);
  v -= 0.12 * ss(0.1, 0.5, noise(s.x * 45 + 3, 21) * noise(s.y * 50, 22) * 2); return v * k + (o.dopo ? o.dopo(s, ax) : 0);
};
// a head without a body: every other bone follows it rigidly, so the cut of the neck never stretches
function testaSciolta(B, pos, q) { const n8 = B.N[TESTA]; for (let i = 0; i < B.Qw.length; i++) { B.Qw[i].copy(q); B.Pw[i].copy(B.N[i]).sub(n8).applyQuaternion(q).add(pos); } mandibola(B); }
const OCCHIO = [112, 104, 80], BUIO = [11, 9, 7];
// small dull pupils in black sockets
const gola = (s) => s.w[2] > 0.5 && (s.mouth > 0.15 || (Math.abs(s.x) < 0.033 && s.z < 0.1415 && s.z > 0.055 && s.y > 1.528 && s.y < 1.602));   // everything behind the lips stays black
const umani = (s) => { if (gola(s)) return BUIO; if (s.eye < 0.5 || s.w[2] < 0.5) return null; const d = Math.hypot(Math.abs(s.x) - 0.0335, s.y - 1.6345); return d < 0.0032 ? BUIO : d < 0.0068 ? [52, 50, 46] : d < 0.0078 ? [26, 24, 22] : ((Math.abs(s.x) - 0.0335) / 0.0135) ** 2 + ((s.y - 1.634) / 0.0085) ** 2 < 1 ? [104, 98, 86] : [34, 26, 23]; };   // ordinary eyes, too wide open
const spilli = (s, r = 0.0026, c = OCCHIO) => gola(s) ? BUIO : (s.eye > 0.5 && s.w[2] > 0.5 ? (Math.hypot(Math.abs(s.x) - 0.0335, s.y - 1.6336) < r ? c : BUIO) : null);
// verlet chain that is carried along by sudden jumps of its root instead of being whipped by them
function catena(n, seg, o) {
  const P = [], O = []; for (let i = 0; i < n; i++) { P.push(V()); O.push(V()); } let init = false; const d = V();
  return { P, sposta(q) { for (const x of O) x.add(q); }, step(root) {
    if (!init) { init = true; for (let i = 0; i < n; i++) { P[i].set(root.x, root.y - i * seg, root.z); O[i].copy(P[i]); } } P[0].copy(root);
    for (let i = 1; i < n; i++) { d.copy(P[i]).sub(O[i]).multiplyScalar(o.damp); O[i].copy(P[i]); P[i].add(d); P[i].y = Math.max(0.01, P[i].y - o.grav); }
    for (let it = 0; it < 3; it++) for (let i = 1; i < n; i++) { d.copy(P[i]).sub(P[i - 1]); const l = d.length() || 1; P[i].copy(P[i - 1]).addScaledVector(d, seg / l); } return P; } };
}
// long hair: flat locks combed over the skull from the parting, then hanging on verlet chains
function capelli(rig, B, o) {
  const H = tinta(o.hex), ciocche = [], n = o.n || 11;
  for (let k = 0; k < n; k++) {
    const a = PI + (k / (n - 1) - 0.5) * 2 * (o.arco || 2.3), sg = o.len / 5 * (0.75 + 0.5 * hash(k + 3)), w = (o.w || 0.036) * (0.8 + 0.5 * hash(k + 31));
    const G = makeGrid(rig, 9, 5, 12, 40, (u, v, px, py) => H(0.42 + 0.3 * Math.sin(u * 23 + k * 2 + v * 3) - 0.2 * v + 0.25 * Math.exp(-(((v - 0.16) / 0.05) ** 2)), px, py));
    ciocche.push({ G, ch: catena(5, sg, { grav: 0.07, damp: 0.5 }), pr: null, a0: V(Math.sin(a) * 0.022, 0.15, 0.035 + Math.cos(a) * 0.03), a1: V(Math.sin(a) * 0.077, 0.118, 0.035 + Math.cos(a) * 0.088), a2: V(Math.sin(a) * 0.094, 0.05, 0.03 + Math.cos(a) * 0.108), side: V(Math.cos(a), 0, -Math.sin(a)), w });
  }
  const pt = [V(), V()], sd = V(); return () => { for (const L of ciocche) { B.headPoint(L.a0, pt[0]); B.headPoint(L.a1, pt[1]); const r0 = B.headPoint(L.a2, V()), dl = L.pr ? r0.clone().sub(L.pr) : V(), m0 = dl.length(); if (m0 > 0.07) { dl.multiplyScalar(1 - 0.07 / m0); for (const q of L.ch.P) q.add(dl); L.ch.sposta(dl); } L.pr = r0; const P = L.ch.step(r0); sd.copy(L.side).applyQuaternion(B.Qw[TESTA]); L.G.tube([pt[0], pt[1], ...P], (s, th) => { const rx = L.w * (s < 0.15 ? 0.6 + s * 2.6 : 1 - 0.6 * s * s) * (s > 0.97 ? 0.15 : 1), rz = 0.009; return (rx * rz) / Math.hypot(rz * Math.sin(th), rx * Math.cos(th)); }, sd); } };
}
const tinta = (hex) => { const R = ramp(hex); return (v, px, py) => tone(R, v, px, py); };

// ---- monsters
// ================================================================== 1. TORTO: a heavy man whose trunk has been wrung 180 degrees over his legs
NUOVI.torto = (() => {
  const T = tinta('#33414d'), BR = tinta('#33291f');
  const paint = outfit({ skin: '#6e6259', top: '#33414d', bottom: '#2c2722', shoes: '#15110f', sleeve: 0.5, neckline: 1.475, face: rughe(1.1), socket: 0.5, lips: 0.2, stain: 0.1, grime: 0.4, loose: 1.3, belt: '#1c1411', buttons: true, collar: true,
    custom(s) {
      const e = spilli(s); if (e) return e; if (s.w[0] < 0.5 || s.y > 1.4) return null; const ax = Math.abs(s.x);
      if (s.y < 0.99 && s.nz < -0.2 && Math.abs(ax - 0.07) < 0.036 && s.y > 0.86 && s.y < 0.96) return BR(0.42 - s.cav + (s.y > 0.95 || Math.abs(Math.abs(ax - 0.07) - 0.033) < 0.004 ? -0.3 : 0), s.px, s.py);   // back pockets, in front
      if (s.y > 1.0 && Math.abs(ax - 0.085) < 0.016 && s.y < 1.4) return BR(0.5 - s.cav, s.px, s.py);                     // braces
      if (s.y > 0.97 && s.y < 1.2) { const a = Math.atan2(s.x, s.z), k = ss(1.2, 1.06, s.y); return T(0.55 + 0.42 * k * Math.sin(a * 7 + s.y * 46) - 0.2 * k - s.cav, s.px, s.py); }   // the cloth is wrung like a rag
      return null;
    } });
  const inf = paint.inflate; paint.inflate = (p, f) => inf(p, f) + (f.cls === 0 && p.y < 1.14 && p.y > 0.98 ? -0.01 : 0);
  return { ...bipede({
    fps: 10, speed: 0.48, runSpeed: 1.5, heavy: true, yaw: PI, cyaw: 0,
    cfg: { arm: [1.12, 1.1], neck: 0.85, head: 0.95, shoulders: 1.15, hips: 0.82, jaw: { open: 0.66 }, torso: 1.06, hand: 1.18, thin: { torso: 1.2, arm: 1.3, leg: 0.98, neck: 1.35 }, paint,
      sculpt(p, i, f) {
        F.belly(p, f, 0.19); if (f.cls === 0) { const k = ss(0.1, 0, Math.abs(p.y - 1.03)); p.x *= 1 - 0.2 * k; p.x *= 1 - 0.24 * ss(1.02, 0.92, p.y); p.z = 0.01 + (p.z - 0.01) * (1 - 0.3 * k); F.hunch(p, f, 0.6); }
        F.eyes(p, f, 0.012, 0.03); F.brow(p, f, 0.014); F.jaw(p, f, 0.3); F.cheeks(p, f, -0.006);
        if (f.hw > 0.5) { if (p.y > 1.66) { p.x *= 1 - 0.14 * ss(1.66, 1.74, p.y); p.z -= 0.012 * ss(1.66, 1.72, p.y); } F.bulge(p, 0, 1.53, 0.1, 0.06, 0, -0.014, 0.012); F.bulge(p, 0, 1.6, 0.165, 0.02, 0, -0.004, -0.008); }
      } },
    jaw0: 0.12,
    G: { S: 0.82, beta: [0.66, 0.66], lift: 0.07, width: 0.15, sway: 0.075, rollA: 0.11, bob: 0.03, yawA: 0.3, toe: 0.3, heel: -0.5, hipK: 0.94, arm: 0.05, lean: 0.16 },
    run: { S: 1.15, lift: 0.14, lean: 0.4, yawA: 0.5 },
    posa(c, st, P, api, u) {
      P.h.lx += 0.12; P.h.lz += 0.1;
      if (LOCO[st]) { const A = P.g.A; P.c.yaw = -0.35 * Math.sin(A) + P.g.yaw * 0.2; P.c.lz += 0.13 * Math.cos(A); P.h.yaw *= 0.3; P.h.lz -= 0.1 * Math.cos(A - 0.6); P.shrug[1] = 0.12 * Math.max(0, Math.cos(A - 0.5)); P.shrug[-1] = 0.12 * Math.max(0, -Math.cos(A - 0.5)); c.P(api.G0.S / 0.48, 'crack', {}, 0.5); c.P(api.G0.S / 0.96, 'cloth'); for (const s of [1, -1]) P.arm[s].add.add(V(s * 0.1, 0.03, 0.05 * Math.cos(A - 0.8))); if (st === 'retreat') P.h.lx -= 0.15; }
      else for (const s of [1, -1]) if (!P.arm[s]) P.arm[s] = { add: V(s * 0.1, 0.02, 0.06) };
      if (st === 'turn') { const q = scatto((u - 0.08) / 0.3); P.c.yaw = PI * (1 - q); P.h.yaw = PI * (1 - scatto((u - 0.02) / 0.2)); }      // the trunk wrings itself round first, the legs are dragged after
      if (st === 'reveal') { const q = scatto((c.ts - 0.5) / 0.3) - ss(1.4, 2.1, c.ts); P.c.yaw += 0.9 * q; P.h.lz += 0.25 * q; P.root.y -= 0.03 * q; c.E(0.5, 'crack'); c.E(0.6, 'cloth'); }
    },
    scare: {
      lunge: { ant: 0.95, atk: 0.26, hold: 1.1, fol: 0.9, ritiro: V(0, -0.1, -0.2), p0: E(PI), n: E(0, 0.15, 0), c0: E(0, 0.05), largo: 0.2, h0: E(-0.5, 0.25, -0.2), h1: E(0, -0.28, 0.1), jaw: 1, dist: 0.35, arm: (s, z) => z.k > 0.15 ? artiglio(s, z, ss(0.15, 1, z.k)) : { add: V(s * 0.16, 0.12 * z.an, -0.1 * z.an) } },
      // winds up like a spring, then unwinds into your face
      lunge2: { ant: 1.25, atk: 0.3, hold: 1.0, fol: 0.9, ritiro: V(0.03, -0.2, -0.06), p0: E(PI), n: E(0, 0.15, 0), largo: 0.2, h0: E(0, 0.2, 0.35), h1: E(0, -0.28, -0.3), gira: 0.45, dist: 0.33, arm: (s, z) => (s > 0 ? z.k > 0.1 : z.h > 0.3) ? artiglio(s, z, s > 0 ? z.k : ss(0.3, 0.6, z.h)) : { add: V(s * 0.2, 0.1, -0.15 * z.an) },
        extra(c, B, P, z) { c.E(0.35, 'crack'); c.E(0.7, 'crack'); c.E(0.9, 'cloth'); } },
    },
    inAssalto(c, st, P, api) { if (st === 'lunge2' && api.z.k < 1) { const z = api.z, a = -1.5 * z.an * (1 - z.k); P.c.yaw = a; P.pin = null; corpo(api.B, P); } },
  }), meta: { nome: 'Il Torto', descrizione: 'Un uomo pesante strizzato in vita come uno straccio: le gambe guardano dall\'altra parte, il busto guarda te.', altezza: 1.72, posto: 'porta' } };
})();

// ================================================================== 2. ROVESCIO: she comes backwards; the face sits on the back of the head, sunk between the shoulder blades
NUOVI.rovescio = (() => {
  const H = tinta('#15110f'), D = tinta('#4d4240');
  const paint = outfit({ skin: '#6f6860', top: '#4d4240', gown: 0.0, bottom: '#5b4a46', shoes: null, sleeve: 0.62, hem: 0.2, neckline: 1.455, face: rughe(0.9), socket: 0.55, lips: 0.28, grime: 0.5, stain: 0.08, loose: 0.9,
    custom(s) {
      const e = spilli(s, 0.0022); if (e) return e;
      if (s.w[2] > 0.5) { const ax = Math.abs(s.x); if (s.z < 0.075 || ax > 0.06 + 0.02 * ss(1.7, 1.64, s.y) || s.y > 1.716 - 0.55 * ax - 0.004 * hash(Math.floor(s.x * 420))) return H(0.4 + 0.3 * Math.sin(s.x * 210 + s.y * 30) - s.cav, s.px, s.py); }
      if (s.w[0] > 0.5 && s.nz < 0 && Math.abs(s.x) < 0.008 && s.y < 1.44) return D(fr(s.y * 26) < 0.3 ? 0.95 : 0.12, s.px, s.py);       // the row of buttons on her back, towards you
      return null;
    } });
  return { ...bipede({
    fps: 12, speed: 0.62, runSpeed: 2.3, yaw: PI,
    cfg: { arm: [1.2, 1.28], leg: [1.08, 1.12], neck: 1.9, shoulders: 1.05, hand: 1.1, finger: 1.35, thin: { torso: 0.84, arm: 0.7, leg: 0.72, neck: 0.78 }, jaw: { open: 0.95 }, paint,
      sculpt(p, i, f) { F.long(p, f, 0.2); F.eyes(p, f, 0.011); F.cheeks(p, f, 0.014); F.brow(p, f, 0.005); F.jaw(p, f, -0.12); if (f.cls === 0) { F.both(p, 0.085, 1.34, -0.1, 0.07, 0, 0, -0.03); F.chest(p, f, -0.03); } } },
    jaw0: 0.06,
    G: { S: 0.66, beta: [0.58, 0.58], lift: 0.05, width: 0.075, sway: 0.02, rollA: 0.07, bob: 0.018, yawA: 0.16, toe: -0.12, heel: 0.3, tip: 0.5, hipK: 0.95, arm: 0.0, lean: -0.12 },
    run: { S: 1.25, lift: 0.16, lean: 0.1 },
    parti(ctx, B) {
      const sk = gonna(ctx.rig, B, (u, v, px, py) => D(0.5 + 0.2 * Math.sin(u * TAU * 6) * (0.4 + v) - 0.28 * v * v + 0.06 * noise(u * 30 + v * 9, 4), px, py), { top: 0.25, hem: 0.72, rx: 0.1, rz: 0.13, flare: 0.05 });
      const ch = capelli(ctx.rig, B, { hex: '#1a1512', len: 0.62 }); return () => { sk(); ch(); };
    },
    posa(c, st, P, api, u) {
      // the neck is broken back: the head hangs low over her spine and never stops looking at you
      P.n = E(P.c.yaw, 1.75, 0); P.h.yaw *= st === 'turn' ? 0 : 1; if (st !== 'unfold') P.h.lx = 0.02; P.shrug[1] = P.shrug[-1] = 0.42;
      const L = LOCO[st], A = P.g.A;
      if (st === 'turn') { P.h.yaw = 0; P.h.lz = 0.5 * Math.sin(u * PI); }                                                   // the body goes round under a head that stays still
      if (L) { P.h.lz += 0.22 * Math.sin(A * 0.5) + 0.1 * Math.cos(A); P.c.lz += 0.06 * Math.cos(A); const k = st === 'run' ? 1 : 0; if (k) P.c.lx += 0.2; c.P(2.1, 'crack', {}, 0.6); }
      for (const s of [1, -1]) if (!P.arm[s] || !P.arm[s].p) { const b = 0.5 + 0.5 * Math.sin(c.t * 1.1 + s), j = L ? 0.05 * Math.sin(A + s) : 0; P.arm[s] = { z: V(-s * (0.13 + 0.02 * b), (st === 'run' ? -0.3 : -0.46) + 0.03 * b + j, (st === 'run' ? 0.52 : 0.34) + j), pole: V(-s * 0.45, -0.6, -1), o: { curl: 0.12 + 0.1 * b, spread: 0.5, dir: V(s * 0.2, -0.5, 1), nrm: V(0, -1, -0.4) } }; }
      if (st === 'unfold') for (const s of [1, -1]) P.arm[s] = null;
      if (st === 'reveal') { const q = scatto((c.ts - 0.5) / 0.25) - ss(1.5, 2.2, c.ts); P.h.lz += 1.35 * q; B_jaw(api, 0.06 + 0.7 * q); c.E(0.5, 'crack'); }
    },
    braccia(c, st, P, api) { for (const s of [1, -1]) { const a = P.arm[s]; if (a && a.z) a.p = api.B.shoulder(s).add(a.z); } },
    scare: {
      lunge: { ant: 0.8, atk: 0.24, hold: 1.1, fol: 0.8, ritiro: V(0, -0.14, -0.12), p0: E(PI), n: E(PI, 1.75, 0), c0: E(PI, -0.1), h0: E(0, 0.1, 0.9), h1: E(0, 0, -0.1), gira: -0.35, dist: 0.3, arm: (s, z) => z.k > 0.1 ? artiglio(-s, z, z.k) : null },
      // drops out of sight backwards, then the face comes up from below, the wrong way up, and rolls straight
      lunge2: { ant: 1.2, atk: 0.28, hold: 1.2, fol: 0.9, via: V(0, 0.62, -0.5), p0: E(PI), n: E(PI, 1.75, 0), c0: E(PI), h0: E(0, 0.2, 1.5), h1: E(0, 0, 2.6), gira: -2.5, dist: 0.3, arm: (s, z) => z.h > 0.35 ? artiglio(-s, z, ss(0.35, 0.6, z.h)) : null },
    },
  }), meta: { nome: 'Il Rovescio', descrizione: 'Cammina all\'indietro, in punta di piedi. La faccia è dalla parte della schiena e non smette di guardarti.', altezza: 1.75, posto: 'corridoio' } };
})();
function B_jaw(api, v) { api.B.m.jaw = v; }

// ================================================================== 3. PORTATESTA: a stiff footman without a head; he carries it under his arm and it watches you
NUOVI.portatesta = (() => {
  const C = tinta('#23242b'), W = tinta('#77746a'), S = tinta('#8a8377'), H = tinta('#1a1513');
  const paint = outfit({ skin: '#716a60', top: '#23242b', bottom: '#1b1b20', shoes: '#0f0d0d', sleeve: 1.0, neckline: 1.5, turtle: true, face: rughe(1), socket: 0.45, lips: 0.25, grime: 0.15, loose: 1,
    custom(s) {
      const ax = Math.abs(s.x);
      if (s.w[2] > 0.5) { const e = umani(s); if (e) return e; const thr = s.z > 0.1 ? 1.708 + 0.01 * Math.cos(s.x * 70) : lerp(1.7, 1.56, ss(0.1, 0.0, s.z)); const e2 = s.y - thr - 0.006 * noise(Math.atan2(s.x, s.z - 0.04) * 40, 5); if (ss(-0.01, 0.01, e2) > 0.2 + 0.65 * hash(s.px * 3.7 + s.py * 11.3)) return H(0.4 + 0.25 * noise(Math.atan2(s.x, s.z - 0.04) * 50, 3) - s.cav, s.px, s.py); return null; }
      if (s.w[1] > 0.4 && s.y > 1.44) return W(0.7 - s.cav, s.px, s.py);                                         // closed high collar
      if (s.w[0] > 0.5 && s.nz > 0.1) { if (ax < 0.05 * ss(1.1, 1.42, s.y) + 0.004) return W(0.62 + (fr(s.y * 16) < 0.15 && ax < 0.006 ? -0.5 : 0) - s.cav, s.px, s.py); if (Math.abs(ax - 0.07) < 0.008 && s.y < 1.36 && s.y > 1.02 && fr(s.y * 14) < 0.35) return [128, 112, 62]; }
      return null;
    } });
  const face = (p, i, f) => { F.long(p, f, 0.1); F.eyes(p, f, 0.008); F.cheeks(p, f, 0.012); F.brow(p, f, 0.006); };
  return { ...bipede({
    fps: 10, speed: 0.5, runSpeed: 1.9, scare: {
      // the whole body strides in and both arms shove the head into your face; the body itself stays upright behind it
      lunge: { ant: 0.9, atk: 0.26, hold: 1.1, fol: 0.9, dist: 0.95, su: 0.05, off: V(0.03, 0.05, 0), ritiro: V(0, -0.03, -0.1), c0: E(0, 0.05), jaw: 0 },
      // he lifts it, sets it back on the collar, askew, and then comes himself
      lunge2: { ant: 1.7, atk: 0.28, hold: 1.1, fol: 0.9, dist: 0.35, ritiro: V(0, -0.02, -0.05), h0: E(0.25, -0.05, 0.75), h1: E(0, 0, 0.3), gira: -0.5, arm: (s, z) => z.k > 0.1 ? artiglio(s, z, z.k) : null },
    },
    cfg: { arm: [1.14, 1.16], leg: [1.16, 1.18], shoulders: 1.08, hand: 1.1, finger: 1.1, neck: 0.5, thin: { arm: 0.9, leg: 0.8, torso: 0.95 }, paint, keep: (i, cls, side, p) => cls !== 2 && p.y < 1.5, cap: [16, 14, 17] },
    G: { S: 1.05, beta: [0.6, 0.6], lift: 0.1, width: 0.085, sway: 0.03, rollA: 0.05, bob: 0.03, yawA: 0.1, hipK: 0.975, arm: 0.02, lean: -0.05 },
    run: { S: 1.9, lift: 0.2, lean: 0.25 },
    parti(ctx, B, api) {
      const X = api.x = {}, hd = X.hd = makeBody(ctx.rig, { sculpt: face, paint, head: 1.16, jaw: { open: 0.9 }, keep: (i, cls, side, p) => cls === 2 || (cls === 1 && p.y > 1.5), cap: [30, 27, 30] });
      const code = gonna(ctx.rig, B, (u, v, px, py) => C((Math.abs(u - 0.5) < 0.035 ? 0.08 : 0.5) + 0.1 * Math.sin(u * TAU * 5) * v - 0.2 * v, px, py), { top: 0.35, hem: 0.52, rx: 0.1, rz: 0.125, flare: 0.05, rows: 6, aperta: 1.0, vita: 0.74 });
      // stiff stand-up collar around nothing
      const col = makeGrid(ctx.rig, 4, 12, 32, 16, (u, v, px, py) => (v > 0.72 ? [14, 12, 14] : W(0.72 - 0.3 * v + (Math.abs(u - 0.5) < 0.03 ? -0.4 : 0), px, py))), cp = V();
      X.colletto = () => { for (let i = 0; i < 4; i++) for (let j = 0; j <= 12; j++) { const th = (j / 12) * TAU, k = [0.075, 0.07, 0.074, 0.056][i], y = [0.0, 0.045, 0.085, 0.03][i]; B.chest(cp.set(-Math.sin(th) * k, 0.15 + y + 0.012 * Math.cos(th), 0.012 - Math.cos(th) * -k * -1.02 * -1), cp); col.set(i, j, cp.x, cp.y, cp.z); } };
      X.q = new THREE.Quaternion(); X.pos = V(); X.f = V();
      // ce = centre of the head, he = its world lean, tesa 0 = tucked under the arm .. 1 = held out on the open palm
      X.metti = (c, P, ce, he, y, tesa) => {
        qE(he, X.q); X.pos.copy(ce).sub(tv.set(0, 0.045, 0.028).multiplyScalar(1.16).applyQuaternion(X.q));
        const a = ry(V(0.03, -0.205, 0.0), y), b = ry(V(0, -0.225, -0.07), y), w = a.lerp(b, tesa).add(ce);
        P.arm[1] = { p: w, pole: ry(V(lerp(0.9, 0.4, tesa), -0.5, lerp(-0.9, -0.3, tesa)), y), o: { curl: lerp(0.42, 0.2, tesa), spread: 0.3, dir: ry(V(lerp(-0.75, -0.1, tesa), 0.12, lerp(0.6, 1, tesa)), y), nrm: V(0, 1, 0) } };
      };
      X.duemani = (P, ce, sp = 0.5) => { for (const s of [1, -1]) P.arm[s] = { p: ce.clone().add(V(s * 0.115, -0.13, -0.09)), pole: V(s, -0.6, -0.2), o: { curl: 0.16, spread: sp, dir: V(-s * 0.12, 0.75, 0.65), nrm: V(-s, 0.1, 0.1) } }; };
      return (c) => { hd.m.jaw = X.jaw || 0; testaSciolta(hd, X.pos, X.q); hd.face(X.f); c.face.copy(X.f); code(); X.colletto(); };
    },
    // the head rides on the left forearm, against the ribs; its gaze is stabilised on the viewer while the body sways
    posa(c, st, P, api) {
      P.h = mix(P.c, P.c, 0); const L = LOCO[st], A = P.g.A; P.shrug[1] = 0.14;
      if (L && st !== 'retreat') { const t = c.d / api.G0.S; P.cerca = V(-0.16 - 0.16 * Math.sin(t * 2.3) - 0.06 * noise(t * 3, 4), -0.2 + 0.12 * Math.sin(t * 1.7), 0.5); }  // blind: the free hand feels the air ahead
      if (st === 'peek') { P.p.lz *= 0.3; P.c.lz *= 0.15; P.root.x += 0.05; }
    },
    braccia(c, st, P, api, u) {
      const B = api.B, X = api.x, sh = B.shoulder(1), y = P.c.yaw; X.jaw = 0.04 + 0.05 * Math.max(0, noise(c.t * 0.9, 9));
      let off = V(0.075, -0.33, 0.2), he = E(0, 0.05, -0.12 + 0.05 * noise(c.t * 0.4, 3)), sguardo = true;
      if (st === 'peek') { const e = P.ps.e; off = V(0, 0, 0).add(V(c.door.hw - 0.13 * e + 0.08, 1.34 + 0.02 * P.ps.w, 0.14)).sub(sh); off.applyAxisAngle(V(0, 1, 0), -y); he = E(0, 0, 0.35 * e + 0.15 * P.ps.w); }     // only the head is held out round the jamb
      if (st === 'reveal') { const q = ss(0.3, 1.5, c.ts); off.lerp(V(-0.06, 0.16, 0.34), q); he.lz = -0.12 - 0.3 * q; X.jaw = 0.5 * ss(1.4, 1.9, c.ts); }
      if (st === 'unfold') { const q = 1 - ss(0.5, 0.95, u); off.lerp(V(-0.02, -0.28, 0.34), q); he.lx += 0.5 * q; }
      const ce = ry(off.clone(), y).add(sh); he.yaw = st === 'turn' ? y * (1 - ss(0.1, 0.5, u)) + y * 0.0 : st === 'reveal' || st === 'peek' ? 0 : y * 0.15;
      X.metti(c, P, ce, he, y, st === 'reveal' ? ss(0.4, 1.4, c.ts) : st === 'peek' ? 1 : 0);
      if (P.cerca) P.arm[-1] = { p: ry(P.cerca.clone(), y).add(B.shoulder(-1)), pole: V(-0.6, -0.6, -0.4), o: { curl: 0.1, spread: 0.7, dir: V(0.05, 0.35, 1), nrm: V(0, -0.6, 1) } };
      else if (st !== 'peek' && !(P.arm[-1] && P.arm[-1].p)) P.arm[-1] = { add: V(0, 0.01, 0), o: { curl: 0.45 } };
    },
    inAssalto(c, st, P, api) {
      const B = api.B, X = api.x, z = api.z, sh = B.shoulder(1), sotto = V(0.075, -0.33, 0.2).add(sh), F = V(0, 0.005, -0.15);   // F: face point -> centre of the head
      if (st === 'lunge') {
        const fin = V(z.T.x, z.T.y - 0.04, z.T.z - 0.33).add(F), q = ss(0.3, 0.8, c.ts) * (1 - z.k), ce = sotto.clone().lerp(sh.clone().add(V(-0.16, -0.16, 0.24)), ss(0.2, 0.8, c.ts)).lerp(fin, z.k); ce.add(V(z.w(1) * 0.012, z.w(2) * 0.012, 0.04 * z.h)).add(V(0, -0.2 * z.f, -0.22 * z.f));
        X.metti(c, P, ce, E(z.w(6, 13) * 0.05, 0.1 * q, -0.12 - 0.25 * z.an * (1 - z.k) + 0.15 * z.k + 0.3 * z.h + z.w(5, 15) * 0.08), 0, 1); if (c.ts > 0.55) X.duemani(P, ce); X.jaw = clamp(0.1 * z.an + z.k - 0.4 * z.f); c.E(0.55, 'hand', { side: 0 });
      } else {
        const su = B.Pw[TESTA].clone().add(V(0, 0.05, 0.03).applyQuaternion(B.Qw[TESTA])), a = ss(0.2, 1.05, c.ts), posa = ss(1.0, 1.25, c.ts), ce = sotto.clone().lerp(sh.clone().add(V(-0.18, 0.02, 0.36)), a).lerp(su, posa);
        const he = mix(E(0, 0.1, -0.12), P.h, posa); c.E(0.25, 'cloth'); c.E(1.25, 'crack');
        if (c.ts < 1.5) { X.metti(c, P, ce, he, 0, 1); if (c.ts > 0.35) X.duemani(P, ce, 0.3); } else { qE(P.h, X.q); X.pos.copy(B.Pw[TESTA]); }
        X.jaw = clamp(0.15 * posa + z.k - 0.4 * z.f);
      }
    },
  }), meta: { nome: 'Il Portatesta', descrizione: 'Un cameriere in livrea, rigido, senza testa: la porta sotto il braccio ed è lei che ti guarda. La mano libera tasta l\'aria.', altezza: 1.75, posto: 'porta' } };
})();

// ================================================================== 4. PARETE: pressed flat on the wall, it slides along the corridor like a stain with limbs
NUOVI.parete = (() => {
  const C = tinta('#35352a'), K = { ant: 1.0, atk: 0.28, hold: 1.1, fol: 0.9 }, K2 = { ant: 1.3, atk: 0.3, hold: 1.1, fol: 0.9 };
  const paint = outfit({ skin: '#5c5849', top: '#35352a', gown: 0.62, bottom: '#35352a', shoes: null, sleeve: 0.3, hem: 0.6, neckline: 1.47, face: rughe(1.2), socket: 0.6, lips: 0.3, grime: 0.5, stain: 0.25, loose: 0.6, ragged: 0.06,
    custom(s) { const e = spilli(s, 0.0024); if (e) return e; if (s.w[0] > 0.5 && s.nz > 0 && s.y > 1.16) { const r = Math.sin((s.y - Math.abs(s.x) * 0.5) * 190); if (r > 0.55) return C(0.43 - s.cav, s.px, s.py); } return null; } });
  const S = 0.72, sp = 0.5, rs = 2.2, D = { idle: 3.6, walk: +(S / sp).toFixed(2), approach: +(S / sp).toFixed(2), retreat: +(S / sp).toFixed(2), run: +(1.1 / rs).toFixed(2), turn: 2.4, unfold: 2.8, reveal: 2.2, peek: 1.6, lunge: len(K), lunge2: len(K2) };
  return {
    fps: 10, speed: sp, runSpeed: rs, scare: ['lunge', 'lunge2'], durations: D, states: STATI, blend: 2,
    build(ctx) {
      const B = makeBody(ctx.rig, { arm: [1.3, 1.36], leg: [1.1, 1.14], neck: 1.5, hand: 1.25, finger: 1.4, shoulders: 1.35, hips: 1.5, head: 1.05, thin: { arm: 0.72, leg: 0.74, neck: 0.8 }, jaw: { open: 0.95 }, paint,
        sculpt(p, i, f) {
          if (f.cls === 0) { const k = 0.42; p.z = -0.02 + (p.z + 0.02) * k; p.x *= 1.3 + 0.12 * ss(1.1, 1.35, p.y); }                                     // the trunk is squashed to a hand's breadth and spread
          if (f.hw > 0.5) { p.z = 0.05 + (p.z - 0.05) * 0.8; p.x *= 1.14; } F.long(p, f, 0.12); F.eyes(p, f, 0.008); F.cheeks(p, f, 0.014);
        } });
      const mani = { 1: { name: 'handL', side: 1, kind: 'hand', p: V(), planted: false }, [-1]: { name: 'handR', side: -1, kind: 'hand', p: V(), planted: false } }; ctx.contacts.push(mani[1], mani[-1]);
      const F0 = V();
      return (c) => {
        const st = c.st, ts = c.ts, L = LOCO[st], sd = c.side < 0 ? -1 : 1, hw = c.room.hw, W = sd * (hw - 0.075), run = st === 'run', s0 = run ? 1.1 : S, u = clamp(ts / D[st]); B.m.jaw = 0.08;
        // back on the wall, belly to the corridor: yaw = -sd*90deg. lungo = the hand that leads (towards +z)
        const yw = -sd * PI / 2, lead = sd, P = { root: V(W, 0, 0), p: E(yw), c: E(yw), h: E(0), shrug: { 1: 0.1, [-1]: 0.1 }, arm: {}, feet: {} };
        const A = L ? TAU * c.d / s0 : 0, pull = L ? Math.sin(A) : 0, br = Math.sin(c.t * TAU / 3.6), H = 1.02;
        // the slide: the front hand slaps, the trunk is hauled after it in one pull, then it waits
        const fase = fr(c.d / s0), tira = L ? (ss(0.1, 0.6, fase) - fase) * s0 * 0.55 : 0;
        P.root.set(W, H + (L ? 0.05 * Math.cos(A * 1) : 0.008 * br), tira); P.p.lx = 0.16 * Math.sin(A + 0.8) * (L ? 1 : 0) - 0.06; P.c.lx = 0.34 + 0.2 * Math.sin(A) * (L ? 1 : 0) + 0.015 * br; P.bow = 0.12 * Math.sin(A + 2) * (L ? 1 : 0);
        P.n = E(yw * 0.5, 0.75 + 0.1 * pull, sd * 0.25); P.h = E(0, 0.1, sd * 0.35 + 0.1 * noise(c.t * 0.5, 3));
        const limbs = [[lead, 'arm', 0, 0.46, 2.1], [-lead, 'arm', 0.5, -0.5, 1.42], [lead, 'leg', 0.3, 0.3, 0.36], [-lead, 'leg', 0.8, -0.36, 0.3]], X = {};
        for (const [s, k, off, z0, y0] of limbs) { const cy = cyc(c.d, s0, off, run ? 0.5 : 0.64), lf = L && !cy.st ? Math.sin(PI * cy.u) : 0; X[k + s] = { z: z0 + (L ? cy.z : 0), y: y0 + lf * 0.1, x: sd * (hw - 0.012) - sd * lf * 0.13, pl: !L || cy.st }; }
        let stacca = 0;
        if (st === 'turn') { const q = scatto((u - 0.05) / 0.4); P.h = E(-PI * sd * (1 - q), 0.1 - 0.3 * (1 - q), sd * 0.35 * q); P.n.lx = lerp(-0.75, 0.75, q); P.c.lx = lerp(-0.3, 0.34, ss(0.35, 0.9, u)); c.E(0.12, 'crack'); c.E(1.0, 'crack'); }
        else if (st === 'unfold') { const q = 1 - scatto((u - 0.1) / 0.35), q2 = 1 - scatto((u - 0.45) / 0.35); P.root.y -= 0.42 * q; P.c.lx += 0.9 * q2; P.h.lz -= sd * 0.9 * q2; X['arm' + lead].y -= 1.6 * q; X['arm' + lead].z -= 0.25 * q; X['arm' + -lead].y -= 0.95 * q2; c.E(0.28, 'crack'); c.E(1.26, 'crack'); c.E(1.5, 'hand', { side: lead }); X['arm' + lead].pl = q === 0; X['arm' + -lead].pl = q2 === 0; }
        else if (st === 'reveal') { const q = scatto((ts - 0.4) / 0.3); P.h.lz += -sd * 1.3 * q; B.m.jaw = 0.08 + 0.7 * ss(0.8, 1.3, ts); P.n.lz += sd * 0.3 * q; const q2 = scatto((ts - 0.75) / 0.35); P.root.x -= sd * 0.36 * q2; P.c.lz += sd * 0.55 * q2; P.p.lz += sd * 0.2 * q2; c.E(0.4, 'crack'); c.E(0.8, 'crack'); }
        else if (st === 'peek') {          // on the far side of the wall, a hand and a long flat face come round the jamb
          const e = ss(0, 1, ts), dw = c.door.hw, zz = c.door.z - 0.13; P.root.set(dw + 0.33 - 0.05 * e, H, zz - 0.02); P.p = E(0, 0, 0.1); P.c = E(0, 0, 0.3 * e); P.n = E(0, 0, 1.25 * e); P.h = E(0, 0, 0.9 * e + 0.12 * Math.sin(ts * 0.8));
          X['arm-1'] = { x: dw + 0.01, y: 1.22, z: c.door.z + 0.01, pl: e > 0.9, jamb: 1 }; X.arm1 = { x: dw + 0.6, y: 1.5, z: zz - 0.05, pl: false }; X.leg1 = { x: dw + 0.5, y: 0, z: zz, pl: true }; X['leg-1'] = { x: dw + 0.3, y: 0, z: zz, pl: true }; c.E(0.35, 'hand', { side: -1 }); c.P(3.6, 'breath');
        }
        let fin = null;
        if (st === 'lunge' || st === 'lunge2') {
          // peels off the wall: first the head, then the shoulders, then it is all in front of you, feet still on the wall
          const k0 = st === 'lunge' ? K : K2, t1 = k0.ant, t2 = t1 + k0.atk, t3 = t2 + k0.hold, an = ss(0, t1 * 0.85, ts), k = scatto((ts - t1) / k0.atk), f = ss(t3, t3 + k0.fol, ts), h = ss(t2, t3, ts), vv = ts >= t1 && ts < t3 ? 1 : 0, w = (i) => noise(c.t * 27, i) * vv * 0.012, T = c.target;
          c.E(0.02, 'breath'); c.E(t1 * 0.5, 'crack'); c.E(t1, 'attack'); c.E(t1 + k0.atk * 0.7, 'hand', { side: 0 }); c.E(t2, 'hold');
          const alto = st === 'lunge2', F1 = V(T.x + sd * 0.02, T.y - 0.02, T.z - 0.34), uscita = V(sd * 0.3, 0.1, -0.3).multiplyScalar(f), RA = P.root.clone().add(alto ? V(0, 0.34 * an, 0.05 * an) : V(-sd * 0.4 * ss(0.45, 0.92, ts / t1), -0.08 * an, -0.1 * an));
          const posaK = (q) => { P.h = mix(E(0, 0.1, sd * 0.35), alto ? E(0, 0.3, sd * 2.5) : E(0, 0, -sd * 0.35), alto ? an * 0.5 * (1 - q) + q : q); P.h.lz += (alto ? -sd * 0.5 : sd * 0.4) * h + w(5) * 4; P.c = mix(E(yw, 0.34 + (alto ? 0.25 : 0.15) * an, alto ? 0 : sd * 0.3 * ss(0.45, 0.92, ts / t1)), E(yw * 0.35, alto ? 1.9 : 0.95, sd * 0.35), q); P.p = mix(E(yw, -0.06), E(yw * 0.75, alto ? 1.1 : 0.7, sd * 0.25), q); P.n = mix(E(yw * 0.5, 0.75, sd * 0.25), E(0, alto ? 1.7 : 1.0, sd * 0.1), q); };
          posaK(1); P.root = V(); P.pin = F1.clone().add(V(w(1), w(2), w(3) * 0.6 + 0.03 * h)).add(uscita); corpo(B, P); const RB = P.root.clone(); P.pin = null; posaK(k); P.root = RA.lerp(RB, k); B.m.jaw = clamp(0.1 + k - 0.3 * f); fin = { k, h, f, w, T };
          if (alto) { for (const q of ['arm1', 'arm-1']) X[q].y += 0.3 * ss(0.2, 0.6, ts); X.leg1.y += 0.3 * ss(0.4, 0.9, ts); X['leg-1'].y += 0.3 * ss(0.5, 1, ts); if (ts > 0.15 && ts < 1.05) X.leg1.pl = X['leg-1'].pl = X.arm1.pl = X['arm-1'].pl = false; c.E(0.5, 'hand', { side: 1 }); }
          for (const s of [1, -1]) { const g = X['leg' + s], gz = 0.25 + (s === lead ? 0.28 : -0.2), gy = s === lead ? 0.5 : 0.28; g.z = lerp(g.z, gz, k); g.y = lerp(g.y, gy, k); g.pl = (k <= 0 && !(alto && ts > 0.15 && ts < 1.05)) || ts > t2; }
          stacca = k;
        } else if (st === 'idle') { c.P(3.6, 'breath'); const tp = ss(0.9, 0.95, fr(c.t / 2.7)); X['arm' + lead].tap = tp; }
        corpo(B, P);
        for (const s of [1, -1]) {
          const g = X['leg' + s]; let ank;
          if (st === 'peek') { B.leg(s, { ball: V(g.x, 0, g.z), yaw: 0.2 * s, pitch: 0, planted: false }, V(s * 0.3, 0, 1)); continue; }
          // soles flat on the wall, toes up and out like a gecko
          ank = V(sd * (hw - 0.02) - sd * 0.06 - (sd * hw - g.x - sd * 0.012) * 1, g.y, g.z); const hip = B.hipJ(s), dd = ank.distanceTo(hip), mx = B.legLen * 0.995; const ok = dd <= mx; if (!ok) ank.sub(hip).multiplyScalar(mx / dd).add(hip);
          B.ik('leg', s, ank, V(-sd * 0.55, 0.75, s === lead ? 0.55 : -0.55)); const up = V(0, 0.75, s === lead ? 0.65 : -0.65).normalize(), n = V(-sd, 0, 0), x = V().crossVectors(n, up).normalize();   // foot axes: z = toes, y = away from the wall
          B.Qw[BI[s > 0 ? 'foot.L' : 'foot.R']].setFromRotationMatrix(new THREE.Matrix4().makeBasis(x, n, up)); const q = B.contacts[s > 0 ? 'wallL' : 'wallR'] = B.contacts[s > 0 ? 'wallL' : 'wallR'] || { p: V(), planted: false }; q.p.copy(ank); q.planted = g.pl && ok; q.kind = 'hand';
        }
        for (const s of [1, -1]) {
          const g = X['arm' + s], free = fin && fin.k > 0 && (s === lead || fin.h > 0.25), m = mani[s];
          if (free) { const q = s === lead ? fin.k : ss(0.25, 0.55, fin.h), z = { T: fin.T, w: (i) => fin.w(i), f: fin.f, h: fin.h }; B.arm(s, V(lerp(g.x, fin.T.x - sd * (s === lead ? 1 : -1) * 0.135, q), lerp(g.y, fin.T.y - 0.24 - 0.3 * fin.f, q), lerp(g.z, fin.T.z - 0.44 - 0.2 * fin.f, q)), V(sd * (s === lead ? -1 : 1), 0.4, -0.3), { curl: 0.15 + 0.2 * fin.h, spread: 1, dir: V(0, 1, 0.2), nrm: V(0, -0.2, 1) }); m.planted = false; continue; }
          const p = V(g.x - sd * 0.02, g.y, g.z), sh = B.shoulder(s); if (g.jamb) { B.arm(s, p, V(0.6, 0.4, -0.5), { curl: 0.5, dir: V(-1, 0.25, 0.2), nrm: V(0.1, 0, -1) }); m.p.copy(p); m.planted = g.pl; continue; }
          const ok = p.distanceTo(sh) < B.armLen * 0.995; B.arm(s, p, V(-sd * 0.7, st === 'peek' ? -0.5 : s === lead ? 0.9 : 0.35, s === lead ? -0.9 : 0.5), { curl: 0.04 + 0.3 * (g.tap || 0), spread: 1.1, dir: V(0, s === lead ? 0.8 : 0.55, s === lead ? 0.6 : -0.8), nrm: V(sd, 0, 0) }); m.p.copy(B.bonePos(s > 0 ? 'wrist.L' : 'wrist.R')); m.planted = g.pl && ok && st !== 'peek';
        }
        c.face.copy(B.face()); if (st === 'idle' || !F0.y) F0.copy(c.face);
        if (L) c.P(D.walk / 2, 'drag'); void stacca;
      };
    },
    meta: { nome: 'La Parete', descrizione: 'Un corpo schiacciato contro il muro, piatto come una macchia: avanza scivolando sulla carta da parati, mani e piedi aperti.', altezza: 1.9, posto: 'corridoio' },
  };
})();

// ------------------------------------------------------------------ crawler kit
const tempi = (c, K) => { const ts = c.ts, t1 = K.ant, t2 = t1 + K.atk, t3 = t2 + K.hold, vv = ts >= t1 && ts < t3 ? 1 : 0; c.E(0.02, 'breath'); c.E(t1, 'attack'); c.E(t2, 'hold'); return { ts, t1, t2, t3, T: c.target, an: ss(0, t1 * 0.85, ts), k: scatto((ts - t1) / K.atk), h: ss(t2, t3, ts), f: ss(t3, t3 + K.fol, ts), w: (i, q = 27) => noise(c.t * q, i) * vv }; };
const presa = (ctx, name, side, kind) => { const x = { name, side, kind, p: V(), planted: false }; ctx.contacts.push(x); return x; };
// stepwise turn of one limb: { g (angle left), l (lift) }
const passoGiro = (u, a, b, n = 3) => { const x = clamp((u - a) / (b - a)) * n, i = Math.min(n - 1, Math.floor(x)), q = ss(0.1, 0.7, x - i); return { g: PI * (1 - (i + q) / n), l: x > 0 && x < n && q > 0 && q < 1 ? Math.sin(q * PI) : 0 }; };
// hand flat on the floor (or on anything with normal n); the wrist is what stays put
const palmo = (B, s, p, pole, dir, o = {}) => { B.arm(s, p, pole, { curl: 0.06, spread: 0.9, dir, nrm: V(0, -1, 0), ...o }); return p.distanceTo(B.shoulder(s)) < B.armLen * 0.995; };
// foot dragged on its back
const piedeMorto = (B, s, dir) => { const z = dir.clone().normalize(), x = V().crossVectors(V(0, -1, 0), z).normalize(), y = V().crossVectors(z, x); B.Qw[BI[s > 0 ? 'foot.L' : 'foot.R']].setFromRotationMatrix(new THREE.Matrix4().makeBasis(x, y, z)); };

// ================================================================== 5. STRASCICO: a bride who cannot stand; she hauls herself along on endless arms, legs and train dragging behind
NUOVI.strascico = (() => {
  const A0 = tinta('#635f54'), S = 0.95, SR = 1.5, sp = 0.5, rs = 2.0, K = { ant: 1.0, atk: 0.26, hold: 1.15, fol: 0.8 }, K2 = { ant: 1.9, atk: 0.22, hold: 1.1, fol: 0.9 };
  const stoffa = (u, v, px, py) => A0(0.52 + 0.22 * Math.sin(u * 31 + Math.sin(v * 9) * 1.4) * (0.5 + v * 0.5) - 0.5 * v * v - 0.12 * ss(0.2, 0.7, noise(u * 7 + v * 9, 3)) + (fr(u * 14 + Math.floor(v * 16) * 0.5) < 0.12 && v > 0.75 ? 0.2 : 0), px, py);
  const paint = outfit({ skin: '#6b6863', top: '#635f54', gown: 0.0, bottom: '#635f54', shoes: null, sleeve: 0.92, hem: 0.12, neckline: 1.46, face: rughe(1.1), socket: 0.6, lips: 0.35, grime: 0.6, stain: 0.3, loose: 0.9,
    custom(s) {
      if (gola(s)) return BUIO; if (s.w[2] < 0.5) return null; const ax = Math.abs(s.x);
      if (s.eye > 0.5) return ((ax - 0.0335) / 0.0125) ** 2 + ((s.y - 1.634) / 0.0075) ** 2 < 1 ? [112, 110, 104] : BUIO;                      // blind white eyes
      if (s.z < 0.075 || ax > 0.06 + 0.02 * ss(1.7, 1.64, s.y) || s.y > 1.716 - 0.55 * ax) return [17, 14, 13]; return null;
    } });
  const D = { idle: 3.6, walk: +(S / sp).toFixed(2), approach: +(S / sp).toFixed(2), retreat: +(S / sp).toFixed(2), run: +(SR / rs).toFixed(2), turn: 2.8, unfold: 2.6, reveal: 2.4, peek: 1.6, lunge: len(K), lunge2: len(K2) };
  return {
    fps: 10, speed: sp, runSpeed: rs, scare: ['lunge', 'lunge2'], durations: D, states: STATI,
    build(ctx) {
      const B = makeBody(ctx.rig, { arm: [1.62, 1.75], neck: 1.35, hand: 1.2, finger: 1.35, shoulders: 1.1, thin: { arm: 0.72, torso: 0.86, leg: 0.78, neck: 0.8 }, jaw: { open: 0.9 }, paint,
        sculpt(p, i, f) { F.long(p, f, 0.15); F.eyes(p, f, 0.007); F.cheeks(p, f, 0.017); F.brow(p, f, 0.006); F.chest(p, f, -0.03); F.hunch(p, f, 0.5); if (f.hw > 0.5 && Math.abs(p.y - 1.563) < 0.016 && p.z > 0.12) p.x *= 1.25; } });
      const ch = capelli(ctx.rig, B, { hex: '#14110f', len: 0.55, n: 11 }), NC = 10, NR = 9, velo = makeGrid(ctx.rig, NR, NC, 72, 96, stoffa, false), mani = { 1: presa(ctx, 'handL', 1, 'hand'), [-1]: presa(ctx, 'handR', -1, 'hand') };
      let Fi = null, lagX = [];
      return (c) => {
        const st = c.st, ts = c.ts, u = clamp(ts / D[st]), L = LOCO[st], run = st === 'run', s0 = run ? SR : S, A = L ? TAU * c.d / s0 : 0, sn = L ? Math.sin(A) : 0, br = Math.sin(c.t * TAU / 3.6); B.m.jaw = 0.1 + 0.05 * br;
        // shoulders roll towards the arm that is pulling; the trunk is heaved up, then drops and slides
        const fase = fr(c.d / (s0 / 2)), colpo = L ? (ss(0.05, 0.55, fase) - fase) * s0 * 0.16 : 0, su = L ? 0.05 * Math.sin(PI * fase) : 0;
        const P = { root: V(0.03 * sn, 0.17, -0.42 + colpo), p: E(0.12 * sn, 1.55, 0.1 * sn), c: E(0.24 * sn, 1.02 - 0.1 * su / 0.05 + 0.02 * br, 0.16 * sn), n: E(0.1 * sn, 0.75, 0), h: E(0, 0.06, 0.12 - 0.22 * sn + 0.06 * noise(c.t * 0.4, 2)), shrug: { 1: 0.35, [-1]: 0.35 } };
        const X = {}; let dietro = 0, alza = 0, gz = 0;
        for (const s of [1, -1]) { const cy = cyc(c.d, s0, s > 0 ? 0 : 0.5, run ? 0.5 : 0.62), lf = L && !cy.st ? Math.sin(PI * cy.u ** 0.85) : 0; X[s] = { x: s * (0.36 + 0.06 * lf), y: 0.035 + lf * (run ? 0.3 : 0.24), z: 0.56 + (s > 0 ? 0.06 : -0.06) * (L ? 0 : 1) + (L ? cy.z : 0), pl: !L || cy.st, curl: 0.06 + 0.25 * lf, g: 0, lf }; }
        let z = null;
        if (st === 'turn') { const g = PI * (1 - ss(0.12, 0.95, u)); gz = g; for (const s of [1, -1]) { const q = passoGiro(u, s > 0 ? 0.08 : 0.16, s > 0 ? 0.86 : 0.95, 4); X[s].g = q.g; X[s].y += 0.14 * q.l; X[s].pl = q.l === 0; } P.h.yaw -= clamp(g, 0, 1.5) * (1 - ss(0.9, 1, u)); P.h.lz += 0.3 * Math.sin(u * PI); c.E(0.2, 'crack'); c.P(0.7, 'drag'); }
        else if (st === 'unfold') { const q1 = scatto((u - 0.12) / 0.25), q2 = scatto((u - 0.4) / 0.25), q3 = scatto((u - 0.68) / 0.22); P.c.lx = lerp(1.66, P.c.lx, q3); P.h.lx = lerp(1.35, P.h.lx, scatto((u - 0.84) / 0.12)); P.n.lx = lerp(1.7, P.n.lx, q3); for (const s of [1, -1]) { const q = s > 0 ? q1 : q2; X[s].z = lerp(-0.15, X[s].z, q); X[s].y += Math.sin(clamp(q) * PI) * 0.35; X[s].pl = q === 0 || q === 1; } c.E(0.35, 'crack'); c.E(0.75, 'hand', { side: 1 }); c.E(1.45, 'hand', { side: -1 }); c.E(1.8, 'crack'); c.E(2.2, 'crack'); }
        else if (st === 'reveal') { const q = ss(0.1, 1.1, ts), q2 = scatto((ts - 1.2) / 0.25); alza = q; P.c.lx -= 0.62 * q; P.n.lx -= 0.45 * q; P.p.lx -= 0.25 * q; P.h.lz += 0.95 * q2; B.m.jaw += 0.75 * q2; for (const s of [1, -1]) X[s].z -= 0; c.E(0.2, 'drag'); c.E(1.2, 'crack'); }
        else if (st === 'peek') { const e = ss(0, 1, ts), hw = c.door.hw; P.root.set(hw + 0.34, 0.2, -0.75); P.p = E(0, 1.3, 0.1); P.c = E(0.2, 0.7, 0.85 * e); P.n = E(0, 0.5, 0.95 * e); P.h = E(0, 0.05, 0.6 * e + 0.12 * Math.sin(ts * 0.8)); X[-1] = { x: hw - 0.14, y: 0.035, z: c.door.z + 0.16, pl: e > 0.95, curl: 0.15, g: 0, lf: 0 }; X[-1].x += 0.5 * (1 - scatto((ts - 0.1) / 0.3)); X[1] = { x: hw + 0.75, y: 0.035, z: -0.2, pl: true, curl: 0.06, g: 0, lf: 0 }; c.E(0.35, 'hand', { side: -1 }); c.P(3.6, 'breath'); }
        else if (st === 'lunge' || st === 'lunge2') {
          const due = st === 'lunge2', K0 = due ? K2 : K; z = tempi(c, K0); const { T, k, an, h, f, w } = z;
          // lunge: presses herself flat, then springs off both hands. lunge2: one hand, the other hand, and only then the face comes up between them
          const r1 = due ? ss(0.85, 1.05, ts) : 0, r2 = due ? ss(1.35, 1.55, ts) : 0, sale = due ? ss(0.2, 0.8, ts) : 0, RA = P.root.clone().add(V(0, 0, due ? 0.25 * sale : -0.16 * an)), F1 = V(T.x, T.y - 0.04, T.z - 0.33), basso = V(T.x, T.y - 0.62, T.z - 0.42);
          const pA = P.p, cA = E(0, due ? 1.02 : 1.02 + 0.35 * an, 0), nA = E(0, due ? 0.75 : 0.75 + 0.2 * an, 0), hA = E(0, 0.06 - 0.2 * an, due ? 0 : 0.45 * an), pF = (q) => { P.p = mix(pA, E(0, 1.05, 0), q); P.c = mix(cA, E(0, 0.5, 0), q); P.n = mix(nA, E(0, 0.55, 0), q); P.h = mix(hA, E(0, 0, due ? 0.15 : -0.2), q); P.h.lz += (due ? -0.55 : 0.5) * h + w(5, 15) * 0.07; P.h.yaw += w(6, 13) * 0.04; };
          const q = due ? 0.55 * sale + 0.45 * k : k; pF(1); P.root = V(); P.pin = (due ? basso.lerp(F1, k) : F1).clone().add(V(w(1) * 0.012, w(2) * 0.012, w(3) * 0.007 + 0.03 * h)).add(V(0, -0.75 * f, -0.3 * f)); corpo(B, P); const RB = P.root.clone(); P.pin = null; pF(q); P.root = RA.lerp(RB, due ? Math.max(sale, k) : k); if (due && sale >= 1) P.root.copy(RB); alza = due ? sale : k;
          B.m.jaw = clamp(0.1 + 0.95 * k - 0.3 * f); if (due) { c.E(0.2, 'drag'); c.E(1.0, 'hand', { side: 1 }); c.E(1.5, 'hand', { side: -1 }); } else { c.E(0.4, 'drag'); c.E(z.t1 + 0.18, 'hand', { side: 0 }); }
          for (const s of [1, -1]) { const e = due ? (s > 0 ? r1 : r2) : k, tg = V(T.x + s * 0.175, T.y - 0.27 + w(20 + s, 30) * 0.008 - 0.5 * f, T.z - 0.46 - 0.15 * f); X[s].mano = e; X[s].tg = tg; if (e > 0) X[s].pl = false; }
        } else if (st === 'idle') { c.P(3.6, 'breath'); const tp = ss(0.9, 0.94, fr(c.t / 3.1)) * ss(1, 0.96, fr(c.t / 3.1)); X[1].curl += 0.5 * tp; }
        gira(gz); P.root.applyQuaternion(GIRO); corpo(B, P);
        for (const s of [1, -1]) {
          const x = X[s], p = ry(V(x.x, x.y, x.z), x.g), sh = B.shoulder(s), pole = ry(V(s * 0.75, 1, -0.45), gz), m = mani[s];
          if (x.mano > 0) { p.lerp(x.tg, x.mano); p.y += Math.sin(clamp(x.mano) * PI) * 0.15; B.arm(s, p, V(s * 1, lerp(1, -0.35, x.mano), -0.3), { curl: 0.15 + 0.2 * z.h, spread: 1, dir: V(-s * 0.15, x.mano, 1 - 0.8 * x.mano), nrm: V(0, -1 + 0.8 * x.mano, x.mano) }); m.planted = false; }
          else { const ok = palmo(B, s, p, pole, ry(V(s * 0.25, -0.05 - 0.5 * (x.lf || 0), 1), x.g), { curl: x.curl }); m.planted = x.pl && ok; }
          m.p.copy(B.bonePos(s > 0 ? 'wrist.L' : 'wrist.R'));
        }
        // dead legs: the ankles trail behind the pelvis with a delay
        const rt = B.Pw[0], cod = (k) => 0.07 * Math.sin(A - 0.9 - k * 0.55) * (L ? 1 : 0), sosp = Math.max(0, rt.y - 0.17);
        for (const s of [1, -1]) { const a = ry(V(s * 0.1 + cod(3) + (s > 0 ? 0.05 : -0.02), 0, -0.8 + 0.5 * Math.min(1, sosp * 1.6)), gz).add(rt); a.y = 0.075; if (sosp > 0.5) a.y = Math.max(0.075, rt.y - 0.84); B.ik('leg', s, a, ry(V(s * 0.8, 0.25, 0.3), gz)); piedeMorto(B, s, ry(V(s * 0.25, -0.1, -1), gz)); }
        // the train: lies over hips and legs, then fans out on the floor
        const off = V(), e0 = B.Qw[SPINA[0]], yv = V();
        for (let i = 0; i < NR; i++) { const v = i / (NR - 1); for (let j = 0; j < NC; j++) { const a = j / (NC - 1) * 2 - 1;
          const wd = lerp(0.17, 0.5, ss(0, 0.8, v)) * (1 + 0.1 * Math.sin(v * 7)), x = a * wd + cod(v * 6) * (0.4 + v), zz = 0.08 - v * 1.45 + 0.1 * a * a * v, dosso = lerp(0.14, 0.02, ss(0.1, 0.85, v)) * Math.sqrt(Math.max(0, 1 - a * a * lerp(0.75, 0.96, v)));
          ry(off.set(x, 0, zz + 0.6 * sosp * v), gz); const gy = 0.012 + dosso + 0.018 * (1 + Math.sin(a * 9 + v * 11)) * ss(0.35, 1, v) * ss(1.02, 0.9, Math.abs(a)); yv.copy(off).add(rt); velo.set(i, j, yv.x, Math.max(0.012, gy + (rt.y - 0.1) * (1 - ss(0, 0.5 + 0.45 * Math.min(1, sosp), v))), yv.z); } }
        void e0; void lagX; gira(0);
        ch(); c.face.copy(B.face()); if (!Fi) Fi = c.face.clone(); if (L) c.P(s0 / (run ? rs : sp) / 2, 'drag');
      };
    },
    meta: { nome: 'Lo Strascico', descrizione: 'Una sposa che non sta più in piedi: si trascina a terra su braccia lunghissime, le gambe morte e lo strascico dietro.', altezza: 0.85, posto: 'corridoio' },
  };
})();

// ================================================================== 6. VALIGIA: a man folded in a suitcase. Shut, it is luggage; then the limbs come out and it walks; then he unfolds
// rigid box with its own atlas faces. set(pos, quat) places it, open face painted black
function scatola(rig, w, h, d, tinte, sotto) {
  const F6 = [[[1, 0, 0], [0, 1, 0], [0, 0, 1], w, h, d], [[-1, 0, 0], [0, 1, 0], [0, 0, -1], w, h, d], [[0, 0, 1], [0, 1, 0], [-1, 0, 0], d, h, w], [[0, 0, -1], [0, 1, 0], [1, 0, 0], d, h, w], [[1, 0, 0], [0, 0, -1], [0, 1, 0], w, d, h], [[1, 0, 0], [0, 0, 1], [0, -1, 0], w, d, h]];   // u axis, v axis, normal
  const P = [], N = [], ap = tinte.apre, rec = tinte.fondo || 0.05, lip = 0.022, base = rig.alloc(24 + (ap == null ? 0 : 32));   // the open face is a real tray: rim, inner walls, lining
  const quad = (c, n, r) => { const q = base + P.length, g = V().subVectors(c[1], c[0]).cross(V().subVectors(c[2], c[0])).dot(n) > 0; c.forEach((p, i) => { P.push(p); N.push(n); rig.uv.push((r.x + 0.5 + (i === 1 || i === 2 ? r.w - 1 : 0)) / rig.W, 1 - (r.y + 0.5 + (i > 1 ? 0 : r.h - 1)) / rig.H); }); if (g) rig.idx.push(q, q + 1, q + 2, q, q + 2, q + 3); else rig.idx.push(q, q + 2, q + 1, q, q + 3, q + 2); };
  F6.forEach(([u, v, n, a, b, e], k) => {
    const tw = Math.max(8, Math.round(a * 130)), th = Math.max(8, Math.round(b * 130)), r = rig.rect(tw, th);
    for (let y = 0; y < th; y++) for (let x = 0; x < tw; x++) rig.put(r.x + x, r.y + y, tinte(k, (x + 0.5) / tw, (y + 0.5) / th, a, b, x, y));
    const at = (i, j, in1, dep) => V(...u).multiplyScalar(i * (a / 2 - in1)).addScaledVector(V(...v), j * (b / 2 - in1)).addScaledVector(V(...n), e / 2 - dep), C4 = [[-1, -1], [1, -1], [1, 1], [-1, 1]];
    if (k === ap) {
      quad(C4.map(([i, j]) => at(i, j, lip, rec)), V(...n), r); const rs = [[rig.rect(8, 8), 7], [rig.rect(16, 8), 8]]; for (const [q, kk] of rs) for (let y = 0; y < 8; y++) for (let x = 0; x < q.w; x++) rig.put(q.x + x, q.y + y, tinte(kk, x / q.w, y / 8, a, b, x, y));
      for (let s = 0; s < 4; s++) { const A = C4[s], D2 = C4[(s + 1) % 4], inn = V(...u).multiplyScalar(-(A[0] + D2[0]) / 2).addScaledVector(V(...v), -(A[1] + D2[1]) / 2); quad([at(...A, 0, 0), at(...D2, 0, 0), at(...D2, lip, 0), at(...A, lip, 0)], V(...n), rs[0][0]); quad([at(...A, lip, rec), at(...D2, lip, rec), at(...D2, lip, 0), at(...A, lip, 0)], inn, rs[1][0]); }
      return;
    }
    for (const [i, j] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) { P.push(V(...u).multiplyScalar(i * a / 2).addScaledVector(V(...v), j * b / 2).addScaledVector(V(...n), e / 2)); N.push(V(...n)); rig.uv.push((r.x + 0.5 + (i + 1) / 2 * (tw - 1)) / rig.W, 1 - (r.y + 0.5 + (1 - (j + 1) / 2) * (th - 1)) / rig.H); }
    const q = base + P.length - 4; rig.idx.push(q, q + 1, q + 2, q, q + 2, q + 3);
  });
  const pos = V(), quat = new THREE.Quaternion(), t = V(), B = { pos, quat, write() { for (let i = 0; i < P.length; i++) { const o = (base + i) * 3; t.copy(P[i]).applyQuaternion(quat).add(pos); rig.pos[o] = t.x; rig.pos[o + 1] = t.y; rig.pos[o + 2] = t.z; t.copy(N[i]).applyQuaternion(quat); rig.nor[o] = t.x; rig.nor[o + 1] = t.y; rig.nor[o + 2] = t.z; } } }; void sotto;
  rig.parts.push(B); return B;
}
NUOVI.valigia = (() => {
  const S = 0.56, SR = 1.0, sp = 0.5, rs = 2.1, K = { ant: 1.1, atk: 0.26, hold: 1.1, fol: 0.9 }, K2 = { ant: 2.0, atk: 0.22, hold: 1.1, fol: 0.9 };
  const C = tinta('#4a3022'), O = tinta('#6f5d38'), R = tinta('#231711'), W = 0.52, DZ = 0.8, HB2 = 0.125, W2 = tinta('#39424b');
  const FO = tinta('#4b4d42'), cuoio = (apre, fondo) => Object.assign((k, u, v, a, b, px, py) => {
    if (k === apre) {   // lining: faded striped cloth with a gathered pocket, stained in the middle, dark along the walls
      const ed = Math.min(Math.min(u, 1 - u) * a, Math.min(v, 1 - v) * b), tasca = apre === 5 && v > 0.56 && v < 0.9 && u > 0.1 && u < 0.9;
      return FO(0.5 + (fr(u * 11) < 0.3 ? -0.1 : 0.03) + 0.1 * noise(u * 8 + v * 5, 9) - 0.3 * ss(0.07, 0, ed) - 0.22 * ss(0.3, 0.05, Math.hypot(u - 0.45, v - 0.45)) + (tasca ? 0.08 + 0.12 * Math.sin(u * 90) * ss(0.56, 0.64, v) - (v < 0.585 || v > 0.885 ? 0.25 : 0) : 0), px, py); }
    if (k === 7) return C(0.72, px, py); if (k === 8) return FO(0.16 + 0.14 * v, px, py); const eu2 = Math.min(u, 1 - u) * a, ev = Math.min(v, 1 - v) * b, big = k >= 4;
    if (eu2 < 0.045 && ev < 0.045 && big) return O(0.5 + 0.2 * noise(px * 0.4, py), px, py);                                                       // brass corners
    if (big ? Math.abs(Math.abs(u - 0.5) - 0.26) < 0.045 : k < 2 && Math.abs(Math.abs(u - 0.5) - 0.26) < 0.045) return R(0.55, px, py);               // straps
    if (k === 0 && Math.abs(Math.abs(u - 0.5) - 0.26) < 0.06) return O(0.6, px, py);
    return C(0.55 - (Math.min(eu2, ev) < 0.014 ? 0.2 : 0) + 0.16 * noise(u * 9 + k, 5) * noise(v * 11, 6) + (hash(px * 7.1 + py * 3.3) > 0.97 ? 0.22 : 0), px, py); }, { apre, fondo });
  const paint = outfit({ skin: '#6f6a60', top: '#39424b', bottom: '#2b2622', shoes: null, sleeve: 0.9, hem: 0.2, neckline: 1.46, face: rughe(1.25), socket: 0.55, lips: 0.3, grime: 0.4, stain: 0.2, loose: 0.8, buttons: true, collar: true,
    custom(s) { const e = umani(s); if (e) return e; if (s.w[0] > 0.5 && s.y > 1.0) { if (Math.abs(fr(s.y * 9) - 0.5) < 0.045 || Math.abs(fr(s.x * 9 + 0.25) - 0.5) < 0.04) return W2(0.28 - s.cav, s.px, s.py); } return null; } });   // the creases of a shirt kept folded for years
  const D = { idle: 3.6, walk: +(S / sp).toFixed(2), approach: +(S / sp).toFixed(2), retreat: +(S / sp).toFixed(2), run: +(SR / rs).toFixed(2), turn: 2.6, unfold: 3.8, reveal: 2.4, peek: 1.6, lunge: len(K), lunge2: len(K2) };
  return {
    fps: 12, speed: sp, runSpeed: rs, scare: ['lunge', 'lunge2'], durations: D, states: STATI,
    build(ctx) {
      const giu = scatola(ctx.rig, W, HB2, DZ, cuoio(4, 0.05)), su = scatola(ctx.rig, W, HB2, DZ, cuoio(5, 0.09));
      const B = makeBody(ctx.rig, { arm: [1.5, 1.6], leg: [1.16, 1.2], neck: 1.7, torso: 0.92, shoulders: 0.8, hand: 1.15, finger: 1.4, thin: { torso: 0.68, arm: 0.66, leg: 0.68, neck: 0.72 }, jaw: { open: 0.95 }, paint,
        sculpt(p, i, f) { F.cheeks(p, f, 0.016); F.eyes(p, f, 0.005); F.brow(p, f, 0.008); F.skull(p, f, 0.1); F.long(p, f, 0.14); if (f.cls === 0) { F.chest(p, f, -0.035); F.belly(p, f, -0.03); } } });
      const mani = { 1: presa(ctx, 'handL', 1, 'hand'), [-1]: presa(ctx, 'handR', -1, 'hand') }, qc = new THREE.Quaternion(), ql2 = new THREE.Quaternion(), v1 = V();
      // the whole monster is a blend between two poses: q = 0 prone inside the case, q = 1 standing in it
      return (c) => {
        const st = c.st, ts = c.ts, u = clamp(ts / D[st]), L = LOCO[st], run = st === 'run', s0 = run ? SR : S, br = Math.sin(c.t * TAU / 3.6), A = L ? TAU * c.d / s0 : 0;
        let fuori = L || st === 'turn' || st === 'reveal' ? 1 : 0, alto = 0.0, gap = 0.16 + 0.07 * br, gz = 0, q1 = 0, q2 = 0, q3 = 0, roll = 0, pitch = 0, ox = 0, oz = 0, testa = 0, z = null, apri = 0; B.m.jaw = 0.1;
        const X = {}; for (const s of [1, -1]) { X['a' + s] = { dita: 1, mano: 0 }; X['l' + s] = {}; }
        if (fuori) { alto = (run ? 0.3 : 0.38) + (L ? 0.03 * Math.abs(Math.sin(A * 1)) + 0.012 * noise(c.t * 9, 4) : 0.008 * br); gap = 0.34 + (L ? 0.07 * Math.abs(Math.sin(A + 0.6)) : 0.05 * br); roll = L ? 0.09 * Math.sin(A) : 0; pitch = -0.1 + (L ? 0.05 * Math.sin(2 * A) : 0); testa = 1; }
        if (st === 'idle') { const tp = ss(0.7, 0.74, fr(c.t / 4.7)) * ss(0.95, 0.9, fr(c.t / 4.7)); gap += 0.16 * tp; c.P(3.6, 'breath'); c.P(4.7, 'crack', {}, 0.72 * 4.7); }
        if (L) { c.P(s0 / (run ? rs : sp) / 2, 'cloth'); }
        if (st === 'turn') gz = PI * (1 - ss(0.1, 0.95, u));
        if (st === 'reveal') { const q = scatto((ts - 0.5) / 0.3), q0 = ss(1.0, 1.7, ts); gap += 0.55 * q; pitch -= 0.3 * q; testa = 1 + q0; B.m.jaw = 0.1 + 0.6 * ss(1.6, 2, ts); c.E(0.5, 'cloth'); c.E(1.0, 'crack'); }
        if (st === 'unfold') { q1 = scatto((u - 0.3) / 0.16); q2 = scatto((u - 0.52) / 0.18); q3 = scatto((u - 0.8) / 0.12); gap = lerp(gap, 1.95, scatto((u - 0.04) / 0.08)); apri = 1; c.E(D.unfold * 0.05, 'cloth'); c.E(D.unfold * 0.16, 'hand', { side: 1 }); c.E(D.unfold * 0.25, 'hand', { side: -1 }); for (const x of [0.3, 0.42, 0.52, 0.66, 0.8]) c.E(D.unfold * x, 'crack'); }
        if (st === 'peek') { const e = ss(0, 1, ts); fuori = 1; alto = 0.5; testa = 1 + 0.3 * e; ox = c.door.hw + 0.34 - 0.24 * e; oz = -0.52; gap = 0.5; roll = 0.25 * e; c.E(0.35, 'hand', { side: -1 }); c.P(3.6, 'breath'); }
        if (st === 'lunge' || st === 'lunge2') z = tempi(c, st === 'lunge' ? K : K2);
        if (z) { const r0 = st === 'lunge' ? z.k : Math.max(z.k, ss(0.25, 0.85, ts)); q1 = q2 = q3 = r0; if (st === 'lunge') { const sc = z.an * (1 - z.k); roll = 0.1 * noise(c.t * 20, 1) * sc; oz = 0.02 * noise(c.t * 17, 2) * sc; gap = lerp(0.16 * (1 - z.an), 2.0, z.k); for (const t of [0.35, 0.6, 0.85]) c.E(t, 'step', { side: 0 }); c.E(z.t1 + 0.02, 'cloth'); } else { gap = lerp(0.2, 2.0, ss(0.15, 0.7, ts)); c.E(0.2, 'cloth'); c.E(1.05, 'hand', { side: 1 }); c.E(1.55, 'hand', { side: -1 }); } }
        // ---- the case
        gira(gz); qc.setFromEuler(eu.set(pitch, 0, roll, 'YXZ')).premultiply(GIRO); const base = ry(V(ox, 0, oz), gz); base.y = alto + HB2 / 2 + 0.005; const loc = (x, y, zz, out = V()) => out.set(x, y, zz).applyQuaternion(qc).add(base);
        giu.pos.copy(base); giu.quat.copy(qc); ql2.copy(qc).multiply(qz.setFromEuler(eu.set(-gap, 0, 0, 'YXZ'))); loc(0, HB2 / 2, -DZ / 2, su.pos).add(v1.set(0, HB2 / 2 + 0.002, DZ / 2).applyQuaternion(ql2)); su.quat.copy(ql2);
        // ---- the body
        const dentro = { root: loc(0, 0.05, -0.27), p: E(0, 1.57 + pitch, roll), c: E(0, 1.5 + pitch, roll), n: E(0, testa > 0 ? 1.25 - 0.45 * (testa - 1) : 1.5, 0), h: E(0, testa > 0 ? 0.08 : 0.3, 0.12 + 0.12 * noise(c.t * 0.6, 3)) };
        if (st === 'turn') { dentro.h.yaw = -clamp(gz, 0, 1.3); dentro.h.lz = 0.4 * Math.sin(u * PI); } if (testa > 1) dentro.h.lz -= 0.9 * (testa - 1); if (st === 'peek') { dentro.h.lz += 0.5; dentro.n.lz = 0.9; }
        if (L) dentro.h.lz += 0.14 * Math.sin(A * 0.5); if (testa === 0) {      // shut in: only the head and the hands fit in the case, the rest is folded out of sight below
          const e = { p: E(0, 1.57), c: E(0, 1.45), n: E(0, 0.15), h: E(0, -0.3, 0.3 + 0.1 * noise(c.t * 0.6, 3)), root: V(), pin: loc(0.02, 0.035 + 0.06 * Math.min(1, gap), 0.27), shrug: {} }; corpo(B, e); dentro.root.copy(e.root); dentro.p = e.p; dentro.c = e.c; dentro.n = e.n; dentro.h = e.h; }
        const piedi = V(0, HB2 + 0.02, -0.06), su2 = { root: V(0, B.hip * 0.985 + piedi.y - 0.0, -0.05), p: E(0, 0), c: E(0, 0.12 + 0.02 * br), n: E(0, 0.55), h: E(0, 0.1, 0.25) };
        const P = { shrug: { 1: 0.1, [-1]: 0.1 } };
        const sale = z && st === 'lunge2' ? ss(0.25, 0.85, ts) : 0;
        if (z && (z.k > 0 || sale > 0)) {
          const T = z.T, kk = Math.max(sale, z.k), F1 = (st === 'lunge' ? V(T.x, T.y - 0.03, T.z - 0.33) : V(T.x, T.y - 0.64, T.z - 0.42).lerp(V(T.x, T.y - 0.03, T.z - 0.33), z.k)).add(V(z.w(1) * 0.012, z.w(2) * 0.012, z.w(3) * 0.007 + 0.03 * z.h)).add(V(0, -0.15 * z.f, -0.35 * z.f));
          Object.assign(P, { p: E(0, 0.35), c: E(0, 0.85), n: E(0, 0.75), h: E(z.w(6, 13) * 0.04, -0.03, (st === 'lunge' ? -0.2 : 0.35) + (st === 'lunge' ? 0.55 : -0.7) * z.h + z.w(5, 15) * 0.07), root: V(), pin: F1 }); corpo(B, P); const RB = P.root.clone(); P.pin = null; const k = kk;
          P.root = dentro.root.clone().lerp(RB, k); P.p = mix(dentro.p, P.p, k); P.c = mix(dentro.c, P.c, k); P.n = mix(dentro.n, P.n, k); P.h = mix(dentro.h, P.h, k); B.m.jaw = clamp(0.1 + 0.95 * z.k - 0.35 * z.f);
        } else {
          // joint by joint: chest first (arched, head hanging), pelvis and legs after, the neck last
          P.root = dentro.root.clone().lerp(su2.root, q2); P.root.y = lerp(dentro.root.y, su2.root.y, q2); P.p = mix(dentro.p, su2.p, q2); P.c = mix(mix(dentro.c, E(0, 0.75), q1), su2.c, ss(0.3, 1, q2)); P.c.lx += 0.75 * Math.sin(clamp(q2) * PI); P.n = mix(mix(dentro.n, E(0, 2.1, 0.2), q1), su2.n, q3); P.h = mix(mix(dentro.h, E(0, 2.2, 0.4), q1), su2.h, q3);
        }
        corpo(B, P);
        // ---- limbs
        const diag = (s, hind) => cyc(c.d, s0, (s > 0) === !hind ? 0 : 0.5, run ? 0.46 : 0.6), eretto = z ? z.k : q2;
        for (const s of [1, -1]) {
          // legs
          const f = { ball: V(), yaw: 0, pitch: 0, planted: true }; let pole = null;
          if (fuori) {
            const cy = diag(s, true), lf = L && !cy.st ? Math.sin(PI * cy.u ** 0.85) : 0; let g = gz; f.ball.set(s * (0.5 + 0.05 * lf), 0.11 * lf * (run ? 1.5 : 1), -0.42 + (L ? cy.z : 0)); f.planted = !L || cy.st;
            if (st === 'turn') { const q = passoGiro(u, s > 0 ? 0.12 : 0.04, s > 0 ? 0.95 : 0.88, 5); g = q.g; f.ball.y = 0.1 * q.l; f.planted = q.l === 0; }
            if (st === 'peek') { f.ball.add(V(c.door.hw + 0.34 + (s < 0 ? 0.15 : 0), 0, oz)); f.planted = false; } ry(f.ball, g); f.yaw = g + s * 0.9; f.pitch = 0.35; pole = ry(V(s * 0.85, 1.1, -0.15), gz);
          } else {
            // knees to the chest inside the case, then standing in it
            const chiuso = V(s * 0.12, 0.03, -0.3), stesa = V(s * 0.11, piedi.y, 0.02); const e = q2; f.ball.copy(chiuso).lerp(stesa, clamp(e * 1.4)); f.ball.y = lerp(0.02, piedi.y - 0.02, clamp(e * 2)); f.yaw = s * 0.25; f.pitch = (1 - clamp(e)) * 1.1; pole = V(s * (0.25 + 0.5 * Math.sin(clamp(e) * PI)), lerp(-0.4, 0.1, clamp(e * 2)), 1); f.planted = e >= 1;
          }
          B.leg(s, f, pole);
          // arms
          const m = mani[s], sh = B.shoulder(s); let pl = false;
          if (st === 'peek' && s < 0) { const e = scatto((ts - 0.1) / 0.3), p = V(c.door.hw + 0.02 + 0.3 * (1 - e), 0.92, c.door.z + 0.01); B.arm(s, p, V(0.5, 0.8, -0.3), { curl: 0.45 * e, dir: V(-1, 0.15, 0.25), nrm: V(0.1, 0, -1) }); pl = e >= 1; }
          else if (fuori) {
            const cy = diag(s, false), lf = L && !cy.st ? Math.sin(PI * cy.u ** 0.85) : 0; let g = gz; const p = V(s * (0.47 + 0.06 * lf), 0.035 + 0.16 * lf * (run ? 1.4 : 1), 0.4 + (L ? cy.z : 0)); pl = !L || cy.st;
            if (st === 'turn') { const q = passoGiro(u, s > 0 ? 0.04 : 0.12, s > 0 ? 0.88 : 0.95, 5); g = q.g; p.y += 0.13 * q.l; pl = q.l === 0; } if (st === 'peek') p.add(V(ox + 0.1, 0, oz)); ry(p, g);
            pl = palmo(B, s, p, ry(V(s * 0.8, 1.2, -0.1), gz), ry(V(s * 0.45, -0.1 - 0.5 * lf, 1), g), { curl: 0.1 + 0.2 * lf }) && pl;
          } else if (z && (st === 'lunge' ? z.k > 0 : ts > (s > 0 ? 0.85 : 1.35))) {
            const e = st === 'lunge' ? z.k : ss(s > 0 ? 0.85 : 1.35, s > 0 ? 1.08 : 1.58, ts), T = z.T, a = V(s * 0.16, HB2 + 0.05, DZ / 2), b = V(T.x + s * 0.14, T.y - 0.24 + z.w(20 + s, 30) * 0.008 - 0.4 * z.f, T.z - 0.44 - 0.25 * z.f); a.lerp(b, e); a.y += Math.sin(clamp(e) * PI) * 0.1;
            B.arm(s, a, V(s * 1, 0.5 - e, -0.3), { curl: lerp(0.5, 0.14, e) + 0.2 * z.h, spread: e, dir: V(-s * 0.12, e, 1 - 0.8 * e), nrm: V(0, -1 + 0.8 * e, e) });
          } else if (st === 'unfold') {
            // the arms shoot out, plant beside the case and lift the trunk; they let go when he stands
            const q = scatto((u - (s > 0 ? 0.1 : 0.19)) / 0.06), v = ss(0.15, 0.95, q2), p = V(s * 0.15, HB2 + 0.07, DZ / 2 - 0.02).lerp(V(s * 0.5, 0.035, 0.34), q); p.y += Math.sin(clamp(q) * PI) * 0.5; const giu2 = B.shoulder(s).add(V(s * 0.06, -B.armLen * 0.96, 0.08)); p.lerp(giu2, v);
            B.arm(s, p, V(s * 0.8, lerp(1, -0.2, v), lerp(-0.3, -1, v)), { curl: lerp(0.1, 0.3, v), spread: 1 - v, dir: V(s * 0.3 * (1 - v), lerp(-0.05, -1, v), lerp(1, 0.12, v)), nrm: V(-s * v, v - 1, 0) }); pl = q >= 1 && v <= 0;
          } else {
            // fingers over the lip of the case
            const p = loc(s * 0.15, HB2 / 2 + 0.03 + 0.1 * Math.sin(gap / 2), DZ / 2 - 0.035); B.arm(s, p, V(s * 0.05, -1, -0.5), { curl: 0.55 + 0.1 * noise(c.t * 1.5, s + 8), spread: 0.2, dir: V(s * 0.1, 0.15, 1), nrm: V(0, -1, 0) }); pl = false;
          }
          m.planted = pl && !(st === 'peek' && s > 0); m.p.copy(B.bonePos(s > 0 ? 'wrist.L' : 'wrist.R'));
        }
        gira(0); c.face.copy(B.face()); void eretto; void apri;
      };
    },
    meta: { nome: 'La Valigia', descrizione: 'Una valigia da cui spuntano delle dita. Poi cammina, e alla fine ne esce un uomo intero, un\'articolazione alla volta.', altezza: 2.0, posto: 'porta' },
  };
})();

// ================================================================== 7. TRE: three grown men run together into one animal. Six limbs walk, two faces look, the same face
NUOVI.tre = (() => {
  const S = 0.92, SR = 1.5, sp = 0.55, rs = 2.0, K = { ant: 1.1, atk: 0.28, hold: 1.2, fol: 0.9 }, K2 = { ant: 1.2, atk: 0.26, hold: 1.5, fol: 0.9 };
  const M = tinta('#2f3b3a');
  const paint = outfit({ skin: '#645c53', top: '#2f3b3a', bottom: '#25221f', shoes: null, sleeve: 0.55, hem: 0.16, neckline: 1.46, face: rughe(1.1), socket: 0.5, lips: 0.28, grime: 0.5, stain: 0.3, loose: 1.1, hair: '#1b1614', hairline: 0.02, collar: true,
    custom(s) { const e = spilli(s, 0.0026); if (e) return e; if (s.w[0] > 0.5 && s.y < 1.14 && s.y > 0.96) { const r = Math.sin(Math.atan2(s.x, s.z) * 9 + s.y * 70); return M(0.5 + 0.28 * r - s.cav - 0.15 * ss(1.14, 1.0, s.y), s.px, s.py); } return null; } });   // the cloth puckers where the trunks join
  const volto = (p, i, f) => { F.eyes(p, f, 0.01); F.cheeks(p, f, 0.012); F.brow(p, f, 0.01); F.long(p, f, 0.1); if (f.cls === 0) { F.hunch(p, f, 0.8); F.belly(p, f, 0.03); } };
  const D = { idle: 3.6, walk: +(S / sp).toFixed(2), approach: +(S / sp).toFixed(2), retreat: +(S / sp).toFixed(2), run: +(SR / rs).toFixed(2), turn: 3.0, unfold: 3.0, reveal: 2.4, peek: 1.6, lunge: len(K), lunge2: len(K2) };
  return {
    fps: 10, speed: sp, runSpeed: rs, heavy: true, scare: ['lunge', 'lunge2'], durations: D, states: STATI,
    build(ctx) {
      const base = { arm: [1.28, 1.3], leg: [0.95, 0.98], neck: 1.15, hand: 1.12, finger: 1.15, thin: { torso: 1.06, arm: 0.95, leg: 0.95 }, jaw: { open: 0.9 }, sculpt: volto, paint };
      const A = makeBody(ctx.rig, { ...base, arm: [2.15, 2.25], shoulders: 1.2, hand: 1.3, hips: 1.3, leg: [0.98, 1.0], thin: { torso: 1.12, arm: 1.0, leg: 0.95 } });      // the first: a trunk reared up on arms as long as forelegs
      const C = makeBody(ctx.rig, { ...base, noPaint: true, neck: 1.5, keep: (i, cls, side, p) => p.y > 1.43 && cls < 3, cap: [26, 32, 31] });                 // the second: only neck and face are out, from the ribs of the first
      const G = makeBody(ctx.rig, { ...base, noPaint: true, keep: (i, cls, side, p) => cls === 5 || cls === 6 || (cls === 0 && p.y < 1.36), cap: [26, 32, 31] });     // the third: lies behind like the rump of an animal, its legs walk
      const mani = { 1: presa(ctx, 'handL', 1, 'hand'), [-1]: presa(ctx, 'handR', -1, 'hand') }, H0 = V(), cc = V();
      for (const k of ['footL', 'footR']) { G.contacts[k] = { p: V(), planted: false, name: 'hind' + k.slice(4), heavy: true }; }
      return (c) => {
        const st = c.st, ts = c.ts, u = clamp(ts / D[st]), L = LOCO[st], run = st === 'run', s0 = run ? SR : S, f0 = L ? TAU * c.d / s0 : 0, br = Math.sin(c.t * TAU / 3.6), br2 = Math.sin(c.t * TAU / 3.6 - 1.1);
        let gz = 0, z = null, chi = C; A.m.jaw = 0.12 + 0.06 * br; C.m.jaw = 0.08 + 0.05 * br2;
        // six limbs in two tripods; a heave runs from the hind legs to the upper trunk a little late
        const on = L ? 1 : 0, bob = on * 0.035 * Math.sin(2 * f0), rol = on * 0.11 * Math.sin(f0), yw = on * 0.14 * Math.sin(f0);
        const Pa = { root: V(0.05 * Math.sin(f0) * on, 0.72 + bob + 0.006 * br, -0.06), p: E(yw, 0.55 + 0.05 * on * Math.sin(2 * f0 + 1), rol), c: E(-yw * 0.9, 1.0 - 0.07 * on * Math.sin(2 * f0) - 0.02 * br, -rol * 0.9), n: E(0, 0.85, 0), h: E(0.1 * noise(c.t * 0.4, 2), 0.08, 0.34 - 0.14 * on * Math.sin(f0) + 0.06 * noise(c.t * 0.35, 3)), shrug: { 1: 0.15 + 0.15 * on * Math.max(0, Math.sin(f0)), [-1]: 0.15 + 0.15 * on * Math.max(0, -Math.sin(f0)) } };
        const Pc = { off: V(0.25, 0.17, 0.17), p: E(0.3, 1.1, -0.5), c: E(0.3, 1.25, -0.7), n: E(0.15, 0.95, -0.6), h: E(0.12 * noise(c.t * 0.45 - 0.5, 2), -0.05, -0.55 + 0.14 * on * Math.sin(f0 - 1.3) + 0.06 * noise(c.t * 0.35 - 0.5, 3)) };
        const X = { a: {}, l: {}, g: {} }; let su = 0, mx = 0, mz = 0;
        if (st === 'turn') { gz = PI * (1 - ss(0.1, 0.95, u)); Pa.h.yaw -= clamp(gz, 0, 1.3); Pc.h.yaw = -clamp(gz, 0, 0.8); c.E(0.15, 'crack'); c.E(1.4, 'crack'); }
        if (st === 'unfold') { const q1 = scatto((u - 0.1) / 0.2), q2 = scatto((u - 0.36) / 0.2), q3 = scatto((u - 0.62) / 0.18), q4 = scatto((u - 0.82) / 0.12); Pa.root.y = lerp(0.2, Pa.root.y, q1); Pa.p.lx = lerp(1.5, Pa.p.lx, q1); Pa.c.lx = lerp(1.7, Pa.c.lx, q2); Pa.h.lx = lerp(1.7, Pa.h.lx, q2); Pa.n.lx = lerp(1.7, Pa.n.lx, q2); Pc.off.x = lerp(0.1, Pc.off.x, q3); Pc.off.y = lerp(0.02, Pc.off.y, q3); Pc.h.lx = lerp(1.2, Pc.h.lx, q4); Pc.h.lz = lerp(-1.6, Pc.h.lz, q4); for (const x of [0.1, 0.36, 0.62, 0.82]) c.E(D.unfold * x, 'crack'); c.E(D.unfold * 0.15, 'step', { side: 0, heavy: true }); }
        if (st === 'reveal') { const q = ss(0.2, 1.0, ts), q2 = scatto((ts - 1.1) / 0.3); Pa.c.lx -= 0.3 * q; Pc.off.x += 0.05 * q; Pc.off.z += 0.05 * q; Pc.h.lz -= 0.9 * q2; Pa.h.lz += 1.1 * q2; C.m.jaw += 0.8 * q2; A.m.jaw += 0.6 * q2; c.E(1.1, 'crack'); c.E(0.25, 'cloth'); }
        if (st === 'peek') { const e = ss(0, 1, ts); mx = c.door.hw + 0.52 - 0.1 * e; mz = -0.42; Pa.c.lz = 0.45 * e; Pa.n.lz = 0.5 * e; Pa.h.lz = 0.5 * e; Pc.off.x = -0.27; for (const k of ['p', 'c', 'n']) Pc[k].lz *= -1; Pc.h.lz = 0.45 * e + 0.1 * Math.sin(ts); c.E(0.3, 'hand', { side: -1 }); c.P(3.6, 'breath'); }
        if (st === 'lunge' || st === 'lunge2') z = tempi(c, st === 'lunge' ? K : K2);
        const prova = (q, pin) => {     // pose of the two trunks for a rearing amount q, whole animal moved by root
          const a = { ...Pa, root: Pa.root.clone() }, d = { ...Pc };
          if (z) { const due = st === 'lunge2'; a.root.y -= 0.14 * z.an * (1 - q); a.root.z -= 0.14 * z.an * (1 - q);
            a.p = mix(Pa.p, E(0, 0.3), q); a.c = mix(Pa.c, E(0, due ? 0.35 : 0.75), q); a.n = mix(Pa.n, E(0, due ? 0.5 : 0.75), q); a.h = mix(E(0, 0.08 + 0.2 * z.an, 0.2 + 0.4 * z.an), E(0, due ? 0.5 : 0, due ? 0.3 : -0.1), q); d.off = Pc.off.clone().add(V((due ? 0.0 : -0.04) * q, (due ? -0.06 : 0) * q, (due ? 0.12 : 0.04) * q)); d.h = mix(E(0, -0.05, -0.55 - 0.4 * z.an), E(0, -0.1, due ? 0.1 : -0.5), q);
            const T = z.w(5, 15) * 0.07; a.h.lz += T + 0.3 * z.h; d.h.lz -= T * 1.3 + 0.35 * z.h; }
          if (pin) a.root.copy(pin);
          if (mx) { a.root.x += mx; a.root.z += mz; }
          gira(gz); a.root.applyQuaternion(GIRO); corpo(A, a); d.root = V(); d.pin = A.chest(cc.copy(d.off), V()); corpo(C, d); return a;
        };
        if (z && z.k > 0) {
          const due = st === 'lunge2', T = z.T, F1 = V(T.x, T.y - 0.03, T.z - 0.34).add(V(z.w(1) * 0.012, z.w(2) * 0.012, z.w(3) * 0.007 + 0.03 * z.h)).add(V(0, -0.2 * z.f, -0.35 * z.f));
          // lunge: the upper one reaches over and gets there first. lunge2: the lower face, then, when you think it is over, the other one slides in beside it
          const lead = due ? C : A; prova(1, V()); const d = F1.clone().sub(lead.face()); const q0 = prova(0, null).root; const fin = prova(z.k, q0.lerp(d, z.k)); void fin;
          if (due) { const q = ss(z.t2 + 0.4, z.t2 + 0.75, ts) * (1 - z.f); if (q > 0) { const mv = V(T.x - 0.115, T.y + 0.08, T.z - 0.4).sub(A.face()).multiplyScalar(q); A.Pw[N1].addScaledVector(mv, 0.35); A.Pw[N2].addScaledVector(mv, 0.7); A.Pw[TESTA].add(mv); c.E(z.t2 + 0.45, 'crack'); } C.m.jaw = clamp(0.1 + z.k - 0.4 * z.f); A.m.jaw = 0.1 + 0.85 * q; }
          else { A.m.jaw = clamp(0.1 + z.k - 0.4 * z.f); C.m.jaw = clamp(0.1 + 0.6 * z.k); }
          mandibola(A); mandibola(C); su = z.k; chi = lead;
        } else { prova(0, null); chi = A; if (z && st === 'lunge2') chi = C; if (z) c.E(0.5, 'crack'); }
        if (st === 'idle' || L) { c.P(3.6, 'breath'); }
        const rt = A.Pw[0], terra = (v, g) => ry(v, g).add(V(mx, 0, mz)), arr = ss(0, 1, su);
        // ---- six feet on the ground
        for (const s of [1, -1]) {
          const giro = (a, b) => st === 'turn' ? passoGiro(u, a, b, 4) : { g: gz, l: 0 }, m = mani[s], cicl = (off) => { const cy = cyc(c.d, s0, off, run ? 0.48 : 0.62); return { z: L ? cy.z : 0, l: L && !cy.st ? Math.sin(PI * cy.u ** 0.85) : 0, pl: !L || cy.st }; };
          const a1 = cicl(s > 0 ? 0 : 0.5), a2 = cicl(s > 0 ? 0.56 : 0.06), a3 = cicl(s > 0 ? 0.12 : 0.62), g1 = giro(s > 0 ? 0.06 : 0.16, s > 0 ? 0.86 : 0.95), g2 = giro(s > 0 ? 0.18 : 0.08, s > 0 ? 0.95 : 0.88), g3 = giro(s > 0 ? 0.1 : 0.2, s > 0 ? 0.9 : 0.97), ff = z && ts >= z.t1 && ts < z.t2 ? false : !(z && z.f > 0);
          // front: the hands of the first
          const p = terra(V(s * 0.4, 0.035 + 0.17 * a1.l + 0.12 * g1.l, 0.62 + a1.z), g1.g), sh = A.shoulder(s), pole = ry(V(s * 1.0, 0.25, -0.75), gz);
          if (st === 'peek' && s < 0) { const e = scatto((ts - 0.1) / 0.3); B2(A, s, V(c.door.hw + 0.02 + 0.3 * (1 - e), 0.75, c.door.z + 0.01), V(0.5, 0.6, -0.3), { curl: 0.45 * e, dir: V(-1, 0.15, 0.25), nrm: V(0.1, 0, -1) }); m.planted = e >= 1; }
          else if (su > 0) { const q = s > 0 ? su : Math.max(0, su * ss(0.0, 0.35, z.h + 0.1)), b = V(z.T.x + s * 0.15, z.T.y - 0.26 + z.w(20 + s, 30) * 0.008 - 0.45 * z.f, z.T.z - 0.44 - 0.2 * z.f), h = p.clone().lerp(b, q); B2(A, s, h, V(s, 0.3 - q, -0.3), { curl: 0.12 + 0.2 * z.h, spread: 1, dir: V(-s * 0.12, q, 1 - 0.8 * q), nrm: V(0, -1 + 0.8 * q, q) }); m.planted = false; }
          else m.planted = palmo(A, s, p, pole, ry(V(s * 0.3, -0.05 - 0.4 * a1.l, 1), g1.g), { curl: 0.1 + 0.2 * a1.l }) && a1.pl && g1.l === 0;
          m.p.copy(A.bonePos(s > 0 ? 'wrist.L' : 'wrist.R'));
          // legs of the first: wide, just behind the arms
          const passo = z ? arr * 0.35 : 0, f = { ball: terra(V(s * 0.36, 0.13 * a3.l + 0.1 * g3.l + Math.sin(arr * PI) * 0.1, 0.0 + a3.z + passo), g3.g), yaw: g3.g + s * 0.6, pitch: Math.max(0.05, 0.5 * a3.l), planted: a3.pl && g3.l === 0 && ff && st !== 'peek' }; A.leg(s, f, ry(V(s * 0.9, 0.5, 0.6), gz));
          // the third: his trunk runs back from the hips of the first, his legs are the hind legs
          if (s > 0) { const back = ry(V(0.0, 0.0, 1), gz), pz = A.Pw[0], e = { p: E(-yw * 1.4, 1.2, rol * 0.6), c: E(-yw, 1.62, rol), n: E(0, 1.6), h: E(0, 1.6), root: V(pz.x, Math.max(0.3, pz.y * 0.9 - 0.04 - 0.1 * arr), pz.z).addScaledVector(back, -0.46 + 0.1 * arr), shrug: {} }; corpo(G, e); }
          const f2 = { ball: terra(V(s * 0.19, 0.13 * a2.l + 0.1 * g2.l + Math.sin(arr * PI) * 0.08, -0.57 + a2.z + passo), g2.g), yaw: g2.g + s * 0.3, pitch: Math.max(0.15, 0.5 * a2.l), planted: a2.pl && g2.l === 0 && ff && st !== 'peek' }; G.leg(s, f2, ry(V(s * 0.6, 0.2, 1), gz));
        }
        void rt; void H0; gira(0); c.face.copy(chi.face()); if (L) c.P(s0 / (run ? rs : sp), 'breath', {}, 0.3);
      };
    },
    meta: { nome: 'I Tre', descrizione: 'Tre uomini fusi in una bestia sola: sei arti che camminano come quelli di un unico animale, e due volte la stessa faccia.', altezza: 1.45, posto: 'corridoio' },
  };
})();
function B2(B, s, p, pole, o) { B.arm(s, p, pole, o); }
