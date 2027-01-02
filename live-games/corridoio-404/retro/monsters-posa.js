// Pose kit shared by the monsters on the MakeHuman rig: world-space leans, trunk/limb solvers, planted gait, hair, skirts, boxes,
// and the biped state machine. Every pose is written with world-space leans: E(yaw, lx, lz) = turn by yaw, then lean lx towards +z
// (the viewer) and lz towards -x.
import * as THREE from '../vendor/three.module.js';
import { V, clamp, ss, lerp, fr, noise, hash, TAU, BI, cyc, makeGrid, makeChain, makeBody, ramp, tone, paintJob } from './monsters-rig.js';
import { HUMAN_BASE as HB } from './human-base.js';
import { recita, durata, tempiDi } from './monsters-atto.js';

export const PI = Math.PI, LOCO = { walk: 1, approach: 1, run: 1, retreat: 1 }, STATI = ['idle', 'approach', 'walk', 'run', 'turn', 'unfold', 'retreat', 'reveal', 'peek', 'lunge', 'lunge2'];

// ------------------------------------------------------------------ pose kit
export const E = (yaw = 0, lx = 0, lz = 0) => ({ yaw, lx, lz });
export const mix = (a, b, k) => E(lerp(a.yaw, b.yaw, k), lerp(a.lx, b.lx, k), lerp(a.lz, b.lz, k));
export const eu = new THREE.Euler(), tv = V();
export const GIRO = new THREE.Quaternion(), SU = V(0, 1, 0);          // whole-body turn of the crawlers, applied on top of every lean
export const gira = (g) => GIRO.setFromAxisAngle(SU, g);
export const qE = (e, out = new THREE.Quaternion()) => out.setFromEuler(eu.set(e.lx, e.yaw, e.lz, 'ZXY')).premultiply(GIRO);
export const ry = (v, yaw) => { const c = Math.cos(yaw), s = Math.sin(yaw), x = v.x * c + v.z * s; v.z = -v.x * s + v.z * c; v.x = x; return v; };
export const scatto = (x) => { x = clamp(x); return 1 - (1 - x) ** 3 + Math.sin(x * PI) * 0.12 * (1 - x); };   // very fast start, small overshoot
export const len = (K) => +(K.ant + K.atk + K.hold + K.fol).toFixed(2);
export const PARI = HB.bones.map((b) => b.parent), CLAV = { 1: BI['clavicle.L'], [-1]: BI['clavicle.R'] }, SPAL = { 1: BI['upperarm01.L'], [-1]: BI['upperarm01.R'] }, ANCA = { 1: BI['upperleg01.L'], [-1]: BI['upperleg01.R'] };
export const SPINA = [5, 4, 3, 2, 1].map((n) => BI[`spine0${n}`]), N1 = BI.neck01, N2 = BI.neck02, TESTA = BI.head, qz = new THREE.Quaternion();
export const JAW = BI.jaw, mandibola = (B) => { if (JAW == null) return; const m = B.m.jaw || 0, a = ((B.cfg.jaw && B.cfg.jaw.open) || 0.5) * m * 0.72, k = B.cfg.head || 1; B.Pw[JAW].copy(B.N[JAW]).sub(B.N[TESTA]); B.Pw[JAW].y -= 0.024 * m * k; B.Pw[JAW].z += 0.016 * m * k; B.Pw[JAW].applyQuaternion(B.Qw[TESTA]).add(B.Pw[TESTA]); B.Qw[JAW].copy(B.Qw[TESTA]).multiply(qz.setFromEuler(eu.set(a, 0, 0, 'YXZ'))); };
// torso from world leans. P: { root, p (pelvis), c (chest), n (neck), h (head), shrug:{1,-1}, pin (the face lands there), bow }
export function corpo(B, P) {
  const { Qw, Pw, N } = B, fk = (i) => { const pa = PARI[i]; Pw[i].copy(N[i]).sub(N[pa]).applyQuaternion(Qw[pa]).add(Pw[pa]); };
  qE(P.p, Qw[0]); Pw[0].copy(P.root);
  SPINA.forEach((b, k) => { const u = (k + 1) / 5; const e = mix(P.p, P.c, u); if (P.bow) e.lx += P.bow * Math.sin(u * PI); qE(e, Qw[b]); fk(b); });
  const n = P.n || mix(P.c, P.h, 0.5); qE(mix(P.c, n, 0.6), Qw[N1]); fk(N1); qE(P.n ? n : mix(P.c, P.h, 0.7), Qw[N2]); fk(N2);
  fk(TESTA); qE(P.h, Qw[TESTA]);
  for (const s of [1, -1]) { const q = Qw[CLAV[s]].copy(Qw[SPINA[4]]); q.multiply(qz.setFromEuler(eu.set(0, -s * ((P.fwd && P.fwd[s]) || 0), s * ((P.shrug && P.shrug[s]) || 0), 'YXZ'))); fk(CLAV[s]); fk(SPAL[s]); Qw[SPAL[s]].copy(Qw[CLAV[s]]); fk(ANCA[s]); Qw[ANCA[s]].copy(Qw[0]); }
  if (P.pin) { const d = tv.copy(P.pin).sub(B.face()).clone(); for (const i of [0, ...SPINA, N1, N2, TESTA, CLAV[1], CLAV[-1], SPAL[1], SPAL[-1], ANCA[1], ANCA[-1]]) Pw[i].add(d); P.root.copy(Pw[0]); }
  mandibola(B);
}
export const HANG = { curl: 0.28 };
// limbs of a biped from P.feet / P.arm (default: arms hang from the shoulders, elbows back)
export function arti(B, P) {
  for (const s of [1, -1]) {
    const f = P.feet[s]; B.leg(s, f, f.pole || ry(V(s * 0.14, 0, 1), P.p.yaw), { inv: P.inv });
    const a = (P.arm && P.arm[s]) || {}, y = P.c.yaw;
    if (a.p) B.arm(s, a.p, a.pole || ry(V(s * 0.6, -0.5, -0.8), y), a.o || HANG);
    else { const h = ry(V(s * 0.07, -B.armLen * 0.95, 0.05), y); if (a.add) h.add(a.add); B.arm(s, h.add(B.shoulder(s)), a.pole || ry(V(s * 0.35, -0.2, -1), y), a.o || HANG); }
  }
}
export const GA = { S: 1.1, beta: [0.62, 0.62], off: [0, 0.5], width: 0.1, lift: 0.09, bob: 0.03, sway: 0.035, yawA: 0.12, rollA: 0.06, toe: 0.12, hipK: 0.97, heel: 1, arm: 0.14, lean: 0.05 };
// gait with planted feet: returns feet, pelvis offsets and the phase. yaw = where the legs point (PI = walking backwards)
export function passi(B, G, d, a, yaw = 0) {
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
export const siedi = (B, P) => { for (let it = 0; it < 3; it++) { let need = 0; qE(P.p, qz); for (const s of [1, -1]) { const f = P.feet[s], h = tv.copy(B.N[ANCA[s]]).sub(B.N[0]).applyQuaternion(qz).add(P.root), dx = f.ball.x - h.x, dz = f.ball.z - h.z - Math.cos(f.yaw) * B.ball * 0.7, up = Math.max(0, f.pitch) * 0.09, hy = Math.sqrt(Math.max(0.01, (B.legLen * 0.992) ** 2 - dx * dx - dz * dz)); need = Math.max(need, h.y - (f.ball.y + B.ank + up) - hy); } if (need <= 0) break; P.root.y -= need; } };

// ------------------------------------------------------------------ biped state machine
export function bipede(spec) {
  const G0 = { ...GA, ...spec.G }, GR = { ...G0, S: G0.S * 1.6, beta: [0.42, 0.42], lift: G0.lift * 2, lean: G0.lean + 0.3, arm: G0.arm * 2, bob: G0.bob * 1.6, ...spec.run }, by = spec.yaw || 0, cyaw = spec.cyaw == null ? by : spec.cyaw;
  const ciclo = +(G0.S / spec.speed).toFixed(2), D = { idle: 3.6, approach: ciclo, walk: ciclo, retreat: ciclo, run: +(GR.S / spec.runSpeed).toFixed(2), turn: 2.4, unfold: 2.8, reveal: 2.2, peek: 1.6, lunge: durata(spec.scare.lunge.t), lunge2: durata(spec.scare.lunge2.t), ...(spec.durations || {}) };
  return {
    fps: spec.fps, speed: spec.speed, runSpeed: spec.runSpeed, heavy: spec.heavy, warp: spec.warp, blend: spec.blend, sets: spec.sets, scare: ['lunge', 'lunge2'], durations: D, tempi: { lunge: tempiDi(spec.scare.lunge.t), lunge2: tempiDi(spec.scare.lunge2.t) }, states: STATI,
    build(ctx) {
      const B = makeBody(ctx.rig, spec.cfg), api = { B, G0, GR, D, ctx, F0: V(), feet0: null }, dopo = spec.parti ? spec.parti(ctx, B, api) : null;
      const nuova = () => ({ root: V(0, B.hip * G0.hipK, 0), p: E(by), c: E(cyaw, G0.lean), h: E(0), shrug: { 1: 0, [-1]: 0 }, arm: {} });
      const base = (c, st, P, G, d, a, giro = 0) => {
        const g = passi(B, G, d, a, by + giro); P.feet = P.feet || g.feet; P.g = g; P.a = a;
        P.root.x += g.x; P.root.y += g.y; P.p.yaw += g.yaw + giro; P.p.lz -= g.lz; P.p.lx += G.lean * 0.3; P.c.yaw += giro - g.yaw * 0.7; P.c.lz += g.lz * 0.5; P.c.lx += G.lean - G0.lean;
        if (a) for (const s of [1, -1]) P.arm[s] = { add: ry(V(0, Math.abs(Math.sin(g.A)) * 0.02, G.arm * Math.sin(g.A) * s), P.c.yaw), o: { curl: 0.3 } };
      };
      { const P = nuova(); base({}, 'idle', P, G0, 0, 0); if (spec.posa) spec.posa({ st: 'idle', t: 0, ts: 0, d: 0, E() {}, P() {}, door: ctx.door, room: ctx.room, target: ctx.target, side: 1 }, 'idle', P, api); siedi(B, P); corpo(B, P); B.face(api.F0); api.feet0 = P.feet; api.base0 = { p: P.p, c: P.c, h: P.h, n: P.n }; }
      return (c) => {
        const st = c.st, P = nuova(), u = clamp(c.ts / D[st]); B.m.jaw = spec.jaw0 || 0; api.z = null;
        if (st === 'lunge' || st === 'lunge2') { api.z = recita(B, c, P, spec.scare[st], api.F0, api.feet0, { yaw: by, base: api.base0, jaw0: spec.jaw0 }); if (spec.inAssalto) spec.inAssalto(c, st, P, api); arti(B, P); c.face.copy(B.face()); if (dopo) dopo(c, P, st); return; }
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
export function gonna(rig, B, paint, o) {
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
export const rughe = (k, o = {}) => (s, ax) => {
  const g = (x, y, rx, yy) => Math.exp(-(((ax - x) / rx) ** 2) - ((s.y - y) / yy) ** 2); let v = 0;
  v -= 0.34 * g(0.033, 1.614, 0.02, 0.0035) + 0.2 * g(0.034, 1.605, 0.022, 0.003) + 0.22 * g(0.062, 1.588, 0.016, 0.022) + 0.15 * g(0.08, 1.665, 0.014, 0.02);
  const t = clamp((1.6 - s.y) / 0.045), lx = lerp(0.019, 0.037, t); if (s.y < 1.602 && s.y > 1.55) v -= 0.34 * Math.exp(-(((ax - lx) / 0.0035) ** 2));
  if (s.y > 1.668) for (const [yy, kk] of [[1.684, 0.1], [1.697, 0.07]]) v -= kk * ss(-0.1, 0.35, noise(s.x * 34 + yy * 900, 41)) * Math.exp(-(((s.y - yy - 0.1 * ax - 0.003 * noise(s.x * 50 + yy * 99, 9)) / 0.0022) ** 2)) * ss(0.055, 0.03, ax);      // two broken creases, not a grain
  v -= 0.22 * Math.exp(-(((ax - 0.007) / 0.0025) ** 2) - ((s.y - 1.65) / 0.009) ** 2);
  v -= 0.12 * ss(0.1, 0.5, noise(s.x * 45 + 3, 21) * noise(s.y * 50, 22) * 2); return v * k + (o.dopo ? o.dopo(s, ax) : 0);
};
// a head without a body: every other bone follows it rigidly, so the cut of the neck never stretches
export function testaSciolta(B, pos, q) { const n8 = B.N[TESTA]; for (let i = 0; i < B.Qw.length; i++) { B.Qw[i].copy(q); B.Pw[i].copy(B.N[i]).sub(n8).applyQuaternion(q).add(pos); } mandibola(B); }
export const OCCHIO = [112, 104, 80], BUIO = [11, 9, 7];
// small dull pupils in black sockets
export const gola = (s) => s.w[2] > 0.5 && (s.mouth > 0.15 || ((s.z < 0.117 || s.nz < 0.1) && s.ny > -0.45 && Math.abs(s.nx) < 0.75 && Math.abs(s.x) < 0.033 && s.z < 0.1415 && s.z > 0.055 && s.y > 1.528 && s.y < 1.602));   // everything behind the lips stays black
export const umani = (s) => { if (gola(s)) return BUIO; if (s.eye < 0.5 || s.w[2] < 0.5) return null; const d = Math.hypot(Math.abs(s.x) - 0.0335, s.y - 1.6345); return d < 0.0032 ? BUIO : d < 0.0068 ? [52, 50, 46] : d < 0.0078 ? [26, 24, 22] : ((Math.abs(s.x) - 0.0335) / 0.0135) ** 2 + ((s.y - 1.634) / 0.0085) ** 2 < 1 ? [104, 98, 86] : [34, 26, 23]; };   // ordinary eyes, too wide open
export const spilli = (s, r = 0.0026, c = OCCHIO) => gola(s) ? BUIO : (s.eye > 0.5 && s.w[2] > 0.5 ? (Math.hypot(Math.abs(s.x) - 0.0335, s.y - 1.6336) < r ? c : BUIO) : null);
// verlet chain that is carried along by sudden jumps of its root instead of being whipped by them
export function catena(n, seg, o) {
  const P = [], O = []; for (let i = 0; i < n; i++) { P.push(V()); O.push(V()); } let init = false; const d = V();
  return { P, sposta(q) { for (const x of O) x.add(q); }, step(root) {
    if (!init) { init = true; for (let i = 0; i < n; i++) { P[i].set(root.x, root.y - i * seg, root.z); O[i].copy(P[i]); } } P[0].copy(root);
    for (let i = 1; i < n; i++) { d.copy(P[i]).sub(O[i]).multiplyScalar(o.damp); O[i].copy(P[i]); P[i].add(d); P[i].y = Math.max(0.01, P[i].y - o.grav); }
    for (let it = 0; it < 3; it++) for (let i = 1; i < n; i++) { d.copy(P[i]).sub(P[i - 1]); const l = d.length() || 1; P[i].copy(P[i - 1]).addScaledVector(d, seg / l); } return P; } };
}
// long hair: flat locks combed over the skull from the parting, then hanging on verlet chains
export function capelli(rig, B, o) {
  const H = tinta(o.hex), ciocche = [], n = o.n || 11;
  for (let k = 0; k < n; k++) {
    const a = PI + (k / (n - 1) - 0.5) * 2 * (o.arco || 2.3), sg = o.len / 5 * (0.75 + 0.5 * hash(k + 3)), w = (o.w || 0.036) * (0.8 + 0.5 * hash(k + 31));
    const G = makeGrid(rig, 9, 5, 12, 40, (u, v, px, py) => H(0.42 + 0.3 * Math.sin(u * 23 + k * 2 + v * 3) - 0.2 * v + 0.25 * Math.exp(-(((v - 0.16) / 0.05) ** 2)), px, py));
    ciocche.push({ G, ch: catena(5, sg, { grav: 0.07, damp: 0.5 }), pr: null, a0: V(Math.sin(a) * 0.022, 0.15, 0.035 + Math.cos(a) * 0.03), a1: V(Math.sin(a) * 0.077, 0.118, 0.035 + Math.cos(a) * 0.088), a2: V(Math.sin(a) * 0.094, 0.05, 0.03 + Math.cos(a) * 0.108), side: V(Math.cos(a), 0, -Math.sin(a)), w });
  }
  const pt = [V(), V()], sd = V(); return () => { for (const L of ciocche) { B.headPoint(L.a0, pt[0]); B.headPoint(L.a1, pt[1]); const r0 = B.headPoint(L.a2, V()), dl = L.pr ? r0.clone().sub(L.pr) : V(), m0 = dl.length(); if (m0 > 0.07) { dl.multiplyScalar(1 - 0.07 / m0); for (const q of L.ch.P) q.add(dl); L.ch.sposta(dl); } L.pr = r0; const P = L.ch.step(r0); sd.copy(L.side).applyQuaternion(B.Qw[TESTA]); L.G.tube([pt[0], pt[1], ...P], (s, th) => { const rx = L.w * (s < 0.15 ? 0.6 + s * 2.6 : 1 - 0.6 * s * s) * (s > 0.97 ? 0.15 : 1), rz = 0.009; return (rx * rz) / Math.hypot(rz * Math.sin(th), rx * Math.cos(th)); }, sd); } };
}
export const tinta = (hex) => { const R = ramp(hex); return (v, px, py) => tone(R, v, px, py); };

// ---- monsters
// ------------------------------------------------------------------ crawler kit
export const presa = (ctx, name, side, kind) => { const x = { name, side, kind, p: V(), planted: false }; ctx.contacts.push(x); return x; };
// stepwise turn of one limb: { g (angle left), l (lift) }
export const passoGiro = (u, a, b, n = 3) => { const x = clamp((u - a) / (b - a)) * n, i = Math.min(n - 1, Math.floor(x)), q = ss(0.1, 0.7, x - i); return { g: PI * (1 - (i + q) / n), l: x > 0 && x < n && q > 0 && q < 1 ? Math.sin(q * PI) : 0 }; };
// hand flat on the floor (or on anything with normal n); the wrist is what stays put
export const palmo = (B, s, p, pole, dir, o = {}) => { B.arm(s, p, pole, { curl: 0.06, spread: 0.9, dir, nrm: V(0, -1, 0), ...o }); return p.distanceTo(B.shoulder(s)) < B.armLen * 0.995; };
// foot dragged on its back
export const piedeMorto = (B, s, dir) => { const z = dir.clone().normalize(), x = V().crossVectors(V(0, -1, 0), z).normalize(), y = V().crossVectors(z, x); B.Qw[BI[s > 0 ? 'foot.L' : 'foot.R']].setFromRotationMatrix(new THREE.Matrix4().makeBasis(x, y, z)); };

// rigid box with its own atlas faces. set(pos, quat) places it, open face painted black
export function scatola(rig, w, h, d, tinte, sotto) {
  const F6 = [[[1, 0, 0], [0, 1, 0], [0, 0, 1], w, h, d], [[-1, 0, 0], [0, 1, 0], [0, 0, -1], w, h, d], [[0, 0, 1], [0, 1, 0], [-1, 0, 0], d, h, w], [[0, 0, -1], [0, 1, 0], [1, 0, 0], d, h, w], [[1, 0, 0], [0, 0, -1], [0, 1, 0], w, d, h], [[1, 0, 0], [0, 0, 1], [0, -1, 0], w, d, h]];   // u axis, v axis, normal
  const P = [], N = [], ap = tinte.apre, rec = tinte.fondo || 0.05, lip = 0.022, base = rig.alloc(24 + (ap == null ? 0 : 32));   // the open face is a real tray: rim, inner walls, lining
  const quad = (c, n, r) => { const q = base + P.length, g = V().subVectors(c[1], c[0]).cross(V().subVectors(c[2], c[0])).dot(n) > 0; c.forEach((p, i) => { P.push(p); N.push(n); rig.uv.push((r.x + 0.5 + (i === 1 || i === 2 ? r.w - 1 : 0)) / rig.W, 1 - (r.y + 0.5 + (i > 1 ? 0 : r.h - 1)) / rig.H); }); if (g) rig.idx.push(q, q + 1, q + 2, q, q + 2, q + 3); else rig.idx.push(q, q + 2, q + 1, q, q + 3, q + 2); };
  F6.forEach(([u, v, n, a, b, e], k) => {
    const tw = Math.max(8, Math.round(a * 130)), th = Math.max(8, Math.round(b * 130)), r = rig.rect(tw, th);
    paintJob(th, (y) => { for (let x = 0; x < tw; x++) rig.put(r.x + x, r.y + y, tinte(k, (x + 0.5) / tw, (y + 0.5) / th, a, b, x, y)); });
    const at = (i, j, in1, dep) => V(...u).multiplyScalar(i * (a / 2 - in1)).addScaledVector(V(...v), j * (b / 2 - in1)).addScaledVector(V(...n), e / 2 - dep), C4 = [[-1, -1], [1, -1], [1, 1], [-1, 1]];
    if (k === ap) {
      quad(C4.map(([i, j]) => at(i, j, lip, rec)), V(...n), r); const rs = [[rig.rect(8, 8), 7], [rig.rect(16, 8), 8]]; for (const [q, kk] of rs) paintJob(8, (y) => { for (let x = 0; x < q.w; x++) rig.put(q.x + x, q.y + y, tinte(kk, x / q.w, y / 8, a, b, x, y)); });
      for (let s = 0; s < 4; s++) { const A = C4[s], D2 = C4[(s + 1) % 4], inn = V(...u).multiplyScalar(-(A[0] + D2[0]) / 2).addScaledVector(V(...v), -(A[1] + D2[1]) / 2); quad([at(...A, 0, 0), at(...D2, 0, 0), at(...D2, lip, 0), at(...A, lip, 0)], V(...n), rs[0][0]); quad([at(...A, lip, rec), at(...D2, lip, rec), at(...D2, lip, 0), at(...A, lip, 0)], inn, rs[1][0]); }
      return;
    }
    for (const [i, j] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) { P.push(V(...u).multiplyScalar(i * a / 2).addScaledVector(V(...v), j * b / 2).addScaledVector(V(...n), e / 2)); N.push(V(...n)); rig.uv.push((r.x + 0.5 + (i + 1) / 2 * (tw - 1)) / rig.W, 1 - (r.y + 0.5 + (1 - (j + 1) / 2) * (th - 1)) / rig.H); }
    const q = base + P.length - 4; rig.idx.push(q, q + 1, q + 2, q, q + 2, q + 3);
  });
  const pos = V(), quat = new THREE.Quaternion(), t = V(), B = { pos, quat, write() { for (let i = 0; i < P.length; i++) { const o = (base + i) * 3; t.copy(P[i]).applyQuaternion(quat).add(pos); rig.pos[o] = t.x; rig.pos[o + 1] = t.y; rig.pos[o + 2] = t.z; t.copy(N[i]).applyQuaternion(quat); rig.nor[o] = t.x; rig.nor[o + 1] = t.y; rig.nor[o + 2] = t.z; } } }; void sotto;
  rig.parts.push(B); return B;
}
