// Seven abominations: bodies assembled wrong. Same table shape as the other monsters (imported by monsters-core.js).
// 1 compasso  2 colonna  3 groviglio  4 sfasato  5 cappotto  6 sedia  7 padrone (rare)
import * as THREE from '../vendor/three.module.js';
import { V, clamp, ss, lerp, fr, noise, hash, TAU, BI, cyc, makeGrid, makeChain, makeBody, ramp, tone } from './monsters-rig.js';
import { outfit, F } from './monsters-anim.js';
import { BUIO, E, LOCO, N1, N2, PI, SPINA, STATI, TESTA, arti, bipede, capelli, corpo, eu, gola, gonna, mandibola, mix, passoGiro, presa, qE, qz, rughe, ry, scatola, scatto, spilli, testaSciolta, tinta, tv, umani } from './monsters-posa.js';
import { fasi, mano, durata, tempiDi, M, a, p } from './monsters-atto.js';
import { VOLTI } from './monsters-volti.js';

export const ABOMINI = {};
const giro = (S, sp) => +(S / sp).toFixed(2);
// metadata common to the hand-built ones. o: { fps, speed, runSpeed, S, SR, K, K2, durations, build, meta, ... }
const mostro = (o) => ({ scare: ['lunge', 'lunge2'], states: STATI, ...o, durations: { idle: 3.6, walk: giro(o.S, o.speed), approach: giro(o.S, o.speed), retreat: giro(o.S, o.speed), run: giro(o.SR, o.runSpeed), turn: 2.8, unfold: 2.8, reveal: 2.4, peek: 1.8, lunge: durata(o.K), lunge2: durata(o.K2), ...o.durations }, tempi: { lunge: tempiDi(o.K), lunge2: tempiDi(o.K2) } });
const volto = (k = 1, o = {}) => (p, i, f) => { F.long(p, f, 0.12 * k); F.eyes(p, f, 0.009 * k); F.cheeks(p, f, 0.014 * k); F.brow(p, f, 0.006 * k); if (o.jaw) F.jaw(p, f, o.jaw); };
const verso = (v) => v.clone().normalize();

// ================================================================== 1. COMPASSO: a person folded once, at the hips, like a deckchair. Arms and legs are the two frames; it opens and shuts its way along
ABOMINI.compasso = (() => {
  const C = tinta('#5f5a4c'), S = 0.96, SR = 1.5, K = [0.35, 0.75, 0.45, 0.3, 1.15, 0.6], K2 = [0.4, 0.75, 0.55, 0.6, 1.15, 0.55];
  const paint = outfit({ skin: '#6a645a', top: '#5f5a4c', bottom: '#2c2b2f', shoes: null, sleeve: 0.95, hem: 0.1, neckline: 1.45, buttons: true, collar: true, face: rughe(1), socket: 0.55, lips: 0.3, grime: 0.3, stain: 0.3, age: 0.9,
    custom(s) { const e = spilli(s, 0.0027); if (e) return e; if (s.w[0] > 0.5 && s.y > 1.0 && s.nz < 0 && Math.abs(fr(s.y * 8) - 0.5) < 0.03) return C(0.25, s.px, s.py); return null; } });
  return mostro({
    fps: 10, speed: 0.5, runSpeed: 1.8, S, SR, K, K2,
    build(ctx) {
      const B = makeBody(ctx.rig, { arm: [1.5, 1.56], leg: [1.3, 1.36], neck: 1.7, torso: 1.05, hand: 1.25, finger: 1.3, thin: { arm: 0.72, leg: 0.74, torso: 0.8, neck: 0.8 }, jaw: { open: 0.9 }, paint, sculpt: volto(1) });
      const mani = { 1: presa(ctx, 'handL', 1, 'hand'), [-1]: presa(ctx, 'handR', -1, 'hand') }, LB = () => B.armLen * 0.985 + 0.5;
      return (c) => {
        const st = c.st, ts = c.ts, L = LOCO[st], run = st === 'run', s0 = run ? SR : S, D = { turn: 2.8, unfold: 2.8 }, u = clamp(ts / (D[st] || 1)), br = Math.sin(c.t * TAU / 3.6), H = {}, G = {}; B.m.jaw = 0.12 + 0.05 * br;
        let z = null, rig = 0, pin = null, fold = 1;      // rig = 1: the hinge has opened flat and it stands like a ruler
        const be = run ? 0.5 : 0.6, apre = 0.44;
        for (const s of [1, -1]) {
          const ch = cyc(c.d, s0, s > 0 ? 0 : 0.1, be), cf = cyc(c.d, s0, s > 0 ? 0.5 : 0.6, be);
          H[s] = { x: s * 0.24, z: (L ? 0.26 + ch.z : apre), l: L && !ch.st ? Math.sin(PI * ch.u) * 0.12 : 0, pl: !L || ch.st }; G[s] = { x: s * 0.15, z: (L ? -0.26 + cf.z : -apre), l: L && !cf.st ? Math.sin(PI * cf.u) * 0.09 : 0, pl: !L || cf.st };
        }
        let yaw = 0, h = E(0.12 * noise(c.t * 0.4, 2), 0.02, PI + 0.28 * Math.sin(c.t * 0.5)), giu = 0, jx = 0, jz = 0;
        if (L) { h.lz = PI + 0.35 * Math.sin(TAU * c.d / s0 - 0.9); c.P(giro(s0, run ? 1.8 : 0.5) / 2, 'crack'); }
        if (st === 'unfold') { const q = ss(0.1, 0.45, u) * 0.4 + scatto((u - 0.55) / 0.18) * 0.6; for (const s of [1, -1]) { H[s].z = lerp(0.1, H[s].z, q); G[s].z = lerp(-0.06, G[s].z, q); H[s].pl = G[s].pl = q >= 1 || q <= 0; } giu = 0; h.lz = lerp(PI * 0.5, h.lz, scatto((u - 0.8) / 0.12)); h.yaw = 1.2 * (1 - scatto((u - 0.8) / 0.12)); for (const x of [0.15, 0.55, 0.8]) c.E(2.8 * x, 'crack'); }   // shut, leaning on nothing, then it opens with a clap
        if (st === 'turn') yaw = PI * (1 - ss(0.08, 0.95, u));
        if (st === 'reveal') { const q = scatto((ts - 0.5) / 0.25) - ss(1.7, 2.3, ts); h.lz -= 2.2 * q; B.m.jaw += 0.6 * ss(1, 1.4, ts) * q; for (const s of [1, -1]) { H[s].z -= 0.1 * 0; } c.E(0.5, 'crack'); c.E(1.0, 'breath'); }
        if (st === 'peek') { const e = ss(0, 1, ts); jx = c.door.hw + 0.26; jz = -0.55; h.lz = PI - 0.55 * e; }
        if (st === 'idle') c.P(3.6, 'breath');
        const loc = (o) => ry(V(o.x, 0, o.z), o.g == null ? yaw : o.g).add(V(jx, 0, jz));
        if (st === 'turn') for (const s of [1, -1]) { const q = passoGiro(u, s > 0 ? 0.06 : 0.14, s > 0 ? 0.86 : 0.94, 4), q2 = passoGiro(u, s > 0 ? 0.14 : 0.06, s > 0 ? 0.94 : 0.86, 4); H[s].g = q.g; H[s].l = q.l * 0.12; H[s].pl = q.l === 0; G[s].g = q2.g; G[s].l = q2.l * 0.1; G[s].pl = q2.l === 0; }
        // the hinge sits over the middle, as high as both frames allow
        const mh = loc(H[1]).add(loc(H[-1])).multiplyScalar(0.5), mf = loc(G[1]).add(loc(G[-1])).multiplyScalar(0.5), hinge = mh.clone().lerp(mf, 0.42), rh = Math.hypot(mh.x - hinge.x, mh.z - hinge.z), rf = Math.hypot(mf.x - hinge.x, mf.z - hinge.z);
        hinge.y = Math.min(Math.sqrt(LB() ** 2 - rh * rh) + 0.02, Math.sqrt((B.legLen * 0.985) ** 2 - rf * rf) + B.ank + 0.02) - giu - 0.012 * (1 - br);
        const dy = hinge.y - 0.1, th = PI - Math.atan2(rh, dy) * 1.0, P = { root: hinge, p: E(yaw, th * 0.5), c: E(yaw, th), n: E(yaw, th + 0.45), h, arm: {}, feet: {}, shrug: { 1: 0.2, [-1]: 0.2 } };
        let T = null;
        if (st === 'lunge' || st === 'lunge2') {
          const due = st === 'lunge2'; z = fasi(c, due ? K2 : K, { lento: due }); T = z.T;
          // lunge: shuts, flat as a board, and opens the other way: the trunk swings up and the face arrives last, like the end of a whip. lunge2: it walks its hands up the air in front of you until it is upright, and hangs its face down from above
          const q = z.K([0, 0, due ? 0 : -0.12, due ? 0.05 : -0.14, 1, 1, due ? 1 : 0]), F0 = V(0, 0, 0); corpo(B, P); B.face(F0);
          const tgt = due ? V(T.x, T.y + 0.1 - 0.07 * z.h, T.z - 0.36 + 0.07 * z.h) : V(T.x, T.y - 0.02, T.z - 0.33 + 0.08 * z.h), up = due ? E(0, 0.55) : E(0, 0.42), PA = { p: P.p, c: P.c, n: P.n, h: P.h, root: P.root.clone() };
          const PB = { p: E(0, 0.1), c: up, n: E(0, due ? 1.5 : 0.35), h: due ? z.K([E(), E(), E(), E(), E(0, 0.75, 2.6), E(0, 0.25, PI), E(0, 0.3, PI)]) : z.K([E(), E(), E(), E(), E(0, -0.15, 0.9), E(0, 0.0, 1.62), E(0, 0, 0.6)]), root: V(), shrug: P.shrug, pin: tgt.add(z.trema(1)).add(V(0, due ? 0.5 * z.f : 0, -0.3 * z.f)) };
          corpo(B, PB); const RB = B.Pw[0].clone(); RB.y = Math.min(RB.y, B.legLen * 0.96 + B.ank + B.hipDrop); const k = clamp(q, -0.2, 1);
          P.root = PA.root.clone().lerp(RB, Math.max(0, k)); P.root.y += due ? 0 : 0.28 * Math.sin(PI * clamp(k)) * (z.i === 3 ? 1 : 0.4); P.p = mix(PA.p, PB.p, k); P.c = mix(PA.c, PB.c, k); P.n = mix(PA.n, PB.n, ss(0.1, 1, k)); P.h = mix(z.K([PA.h, E(0, 0, PI), E(0, 0, due ? PI - 0.3 : PI + 1.2), E(0, 0, due ? PI + 0.4 : PI + 1.5), PA.h, PA.h, PA.h], 0.03), PB.h, ss(0.45, 1, k)); P.h.lz += z.w(5, 12) * 0.05;
          const ch = z.K([0, 0, 1, 1, 0, 0, 0]); for (const s of [1, -1]) { H[s].z = lerp(H[s].z, due ? 0.5 : 0.1, ch); G[s].z = lerp(G[s].z, due ? -0.3 : 0.0, ch); if (ch > 0 && ch < 1) { H[s].pl = G[s].pl = false; H[s].l = 0.06 * Math.sin(PI * ch); } }
          if (!due && z.k <= 0 && z.ts < z.b[3]) { const q2 = ch; P.root.y = lerp(PA.root.y, Math.min(LB(), B.legLen * 0.985) - 0.03, q2); P.root.z = lerp(PA.root.z, 0.03, q2); P.c.lx = lerp(PA.c.lx, PI - 0.06, q2); P.n.lx = lerp(PA.n.lx, PI + 0.2, q2); }
          B.m.jaw = due ? z.K([0.12, 0.1, 0.05, 0, 0.05, 0.3, 0.1]) : z.K([0.12, 0.1, 0.3, 0.1, 0.25, 0.03, 0.1]); rig = Math.max(0, k); c.E(z.b[1] + 0.15, 'crack'); c.E(z.b[2] - 0.05, 'hand', { side: 0 }); c.E(z.b[3] + 0.05, 'crack'); if (due) { c.E(z.b[3] + 0.3, 'crack'); c.E(z.b[3] + 0.5, 'crack'); }
        }
        corpo(B, P);
        for (const s of [1, -1]) {
          const g = loc(G[s]), m = mani[s], sh = B.shoulder(s), hp = loc(H[s]); hp.y = 0.035 + H[s].l; g.y = G[s].l;
          B.leg(s, { ball: g, yaw: (G[s].g == null ? yaw : G[s].g) + s * 0.18, pitch: 0.12 + 0.5 * (G[s].l > 0 ? 1 : 0) + 0.35 * rig, planted: G[s].pl && !(z && (z.i === 3 || z.i === 5)), prova: true }, ry(V(s * 0.25, 0.1, -0.35), yaw), { inv: false });
          if (rig > 0) { const due = st === 'lunge2', to = due ? V(T.x + s * 0.34, c.room.h - 0.03, T.z - 0.5) : V(T.x + s * (0.2 + 0.06 * (1 - z.h)), T.y - 0.36 + 0.02 * Math.sin(c.t * 5 + s), T.z - 0.4), q = ss(0.1, 1, rig); hp.lerp(to, q); hp.y += due ? 0 : 0.25 * Math.sin(PI * q); B.arm(s, hp, V(s, -0.3, -0.5), { curl: 0.1 + 0.15 * z.h, spread: 1, dir: due ? V(s * 0.3, 0.05 + 0.9 * Math.sin(PI * q), 1) : V(s * 0.25, q, 1 - 0.7 * q), nrm: due ? V(0, lerp(-1, 1, q), 0.2 + Math.sin(PI * q)) : V(0, q - 1, q + 0.05) }); m.planted = false; }
          else { B.arm(s, hp, ry(V(s * 0.9, 0.5, 0.6), yaw), { curl: 0.06 + 0.3 * (H[s].l > 0 ? 1 : 0), spread: 0.9, dir: ry(V(s * 0.2, -0.05 - 2 * H[s].l, 1), H[s].g == null ? yaw : H[s].g), nrm: V(0, -1, 0) }); m.planted = H[s].pl && hp.distanceTo(sh) < B.armLen * 0.997; }
          m.p.copy(B.bonePos(s > 0 ? 'wrist.L' : 'wrist.R'));
        }
        c.face.copy(B.face());
      };
    },
    meta: { nome: 'Il Compasso', descrizione: 'Una persona piegata in due una volta sola, come una sdraio: braccia e gambe sono i due telai. Si apre e si chiude per camminare, e la faccia pende in mezzo.', altezza: 1.45, posto: 'corridoio' },
  });
})();

// ================================================================== 2. COLONNA: torsos growing out of torsos, each one climbing out of the collar of the one below
ABOMINI.colonna = (() => {
  const A = tinta('#3d4246'), S = 0.7, SR = 1.1, K = [0.4, 0.85, 0.45, 0.34, 1.15, 0.6], K2 = [0.4, 0.8, 0.55, 0.75, 1.1, 0.5], TO = 3;
  const colori = ['#3d4246', '#4b4338', '#454a40'], dip = colori.map((top, k) => { const X = tinta(top), skin = ['#5f5a51', '#666055', '#6f695e'][k]; return outfit({ ...VOLTI.colonna.tinte, top, bottom: top, sleeve: 0.97, neckline: 1.47, buttons: true, collar: true, grime: 0.1, stain: 0.35, 
    custom(s) { const e = VOLTI.colonna.custom(s); if (e) return e; if (s.w[0] > 0.5 && s.y < 1.12) return X(0.5 + 0.2 * Math.sin(Math.atan2(s.x, s.z) * 11 + s.y * 40) - 0.5 * ss(1.1, 1.0, s.y) - s.cav, s.px, s.py); return null; } }); });
  return mostro({
    fps: 10, speed: 0.4, runSpeed: 1.4, S, SR, K, K2, sets: 3, heavy: true,
    build(ctx) {
      const T3 = dip.map((paint, k) => makeBody(ctx.rig, { paint, arm: k === 0 ? [1.35, 1.45] : [1.0, 1.05], neck: k === 2 ? 1.5 : 0.8, shoulders: 1.2 - 0.1 * k, hand: [1.25, 1.1, 1.1][k], finger: 1.2, head: 1.06, thin: { torso: 1.22 - 0.1 * k, arm: 0.95 - 0.06 * k, neck: 0.95 }, jaw: { open: 0.95 }, sculpt: (p, i, f) => VOLTI.colonna.forma(p, f), cap: [20, 19, 19], keep: (i, cls, side, p) => (cls === 0 && p.y > 0.98) || cls === 3 || cls === 4 || (k === 2 && (cls === 1 || cls === 2)) }));
      const mani = { 1: presa(ctx, 'handL', 1, 'hand'), [-1]: presa(ctx, 'handR', -1, 'hand') }, lag = makeChain(4, 0.2, { grav: 0.03, damp: 0.7 });
      // the lowest shirt has no end: it goes on as a wet heap of cloth on the floor
      const R = 7, N = 16, orlo = makeGrid(ctx.rig, R, N, 96, 60, (u, v, px, py) => A(0.52 + 0.2 * Math.sin(u * TAU * 9 + 2 * noise(v * 4 + u * 9, 3)) * (0.3 + v) - 0.3 * v + 0.12 * noise(u * 30 + v * 9, 5), px, py)), q = V();
      const top = T3[2];
      return (c) => {
        const st = c.st, ts = c.ts, L = LOCO[st], run = st === 'run', s0 = run ? SR : S, u = clamp(ts / 2.8), br = Math.sin(c.t * TAU / 3.6), f0 = L ? TAU * c.d / s0 : 0; let z = null, yaw = 0, jx = 0, jz = 0;
        // peristalsis: each torso is pushed out of the one below and sinks back, a little later the higher it is
        const sp = [0, 0.395, 0.40], su = (k) => 0.045 * Math.sin((L ? f0 * 2 : c.t * 1.7) - k * 1.3), base = V(0.05 * Math.sin(f0) * (L ? 1 : 0), 0.34 + 0.02 * Math.sin(f0 * 2), 0);
        const le = [0, 1, 2].map((k) => E(0.1 * Math.sin(c.t * 0.5 + k * 1.9), 0.1 - 0.1 * k + 0.05 * Math.sin(c.t * 0.7 - k), 0.13 * Math.sin((L ? f0 : c.t * 0.8) - k * 1.1)));
        let tele = [1, 1, 1], h = E(0.15 * noise(c.t * 0.4, 2), 0.1, 0.16 + 0.15 * noise(c.t * 0.35, 3)), n = null, zz = 0; top.m.jaw = 0.08 + 0.04 * br;
        if (run) le.forEach((e, k) => { e.lx += 0.2 + 0.18 * k; });
        if (st === 'retreat') le.forEach((e, k) => { e.lx -= 0.08 * k; });
        if (st === 'turn') { yaw = PI * (1 - ss(0.1, 0.9, u)); le.forEach((e, k) => { e.yaw += PI * (1 - ss(0.02 + 0.16 * (2 - k), 0.5 + 0.2 * (2 - k), u)) - yaw; }); h.yaw -= 0; c.E(0.3, 'crack'); c.E(1.1, 'crack'); c.E(1.8, 'crack'); }
        if (st === 'unfold') { tele = [0, 1, 2].map((k) => scatto((u - 0.12 - 0.27 * k) / 0.2)); le.forEach((e, k) => { e.lx += 0.5 * (1 - tele[k]); }); h.lx += 1.3 * (1 - scatto((u - 0.82) / 0.1)); for (let k = 0; k < 3; k++) { c.E(2.8 * (0.12 + 0.27 * k), 'crack'); c.E(2.8 * (0.16 + 0.27 * k), 'cloth'); } }
        if (st === 'reveal') { const q = ss(0.1, 1.2, ts), q2 = scatto((ts - 1.3) / 0.25); tele = [1, 1 + 0.16 * q, 1 + 0.22 * q]; h.lx += 0.35 * q; h.lz += 0.9 * q2; top.m.jaw += 0.5 * q2; c.E(0.3, 'cloth'); c.E(1.3, 'crack'); }
        if (st === 'peek') { const e = ss(0, 1, ts); jx = c.door.hw + 0.42 - 0.08 * e; jz = -0.35; le[1].lz += 0.25 * e; le[2].lz += 0.55 * e; h.lz += 0.4 * e; }
        if (st === 'idle') c.P(3.6, 'breath'); if (L) c.P(giro(s0, run ? 1.4 : 0.4) / 2, 'cloth');
        const due = st === 'lunge2', B0 = V(jx, 0, jz);
        if (st === 'lunge' || due) {
          z = fasi(c, due ? K2 : K, { lento: due }); zz = z.k;
          // lunge: sways back until it nearly falls, hangs there, and comes down like a tree; the lower ones hold on to what they can. lunge2: it sinks into itself, collar after collar, until only the head is left at the height of yours; then hands that are not its own open its mouth
          const o = z.K(due ? [0, 0, -1, -1, 0, 0, 0] : [0, 0, -0.4, -0.45, 1, 1, 0.15]);
          if (!due) { le[0].lx += 0.25 * o; le[1].lx += 0.75 * o; le[2].lx += 1.15 * o; }
          tele = due ? [1, z.K([1, 1, 0.35, 0.3, 0.8, 0.85, 0.2]), z.K([1, 1, 0.45, 0.3, 0.75, 0.9, 0.2], 0.05)] : [1, 1 + 0.14 * z.k * (1 - z.f), 1 + 0.25 * z.k * (1 - z.f)];
          h = due ? z.K([E(), E(0, 0, 0), E(0, 0.5, 0.2), E(0, 0.6, 0.3), E(0, 0, 0), E(0, -0.1, -0.12), E(0, 0.5, 0)], 0.05) : z.K([E(0, 0.1, 0.1), E(0, 0.25, 0), E(0, 0.3, 0.4), E(0, 0.35, 0.55), E(0, 0.45, -0.3), E(0, 0.12, 0.1), E(0, 0.2, 0)], 0.06); h.lz += z.w(5, 12) * 0.05;
          top.m.jaw = due ? z.K([0.1, 0.05, 0, 0, 0.05, 1, 0.2]) : z.K([0.1, 0.05, 0.2, 0.1, 0.35, 0.1, 0.1]); c.E(z.b[1] + 0.2, 'crack'); c.E(z.b[1] + 0.5, 'cloth'); c.E(z.b[3] + 0.12, 'crack');
        }
        const P = []; const sc = (dx = 0, dy = 0, dzz = 0) => {
          let r = base.clone(); r.y += -0.2 * (1 - clamp(tele[0])); ry(r, yaw); r.add(B0).add(V(dx, dy, dzz));
          for (let k = 0; k < 3; k++) { const e = E(le[k].yaw + yaw, le[k].lx, le[k].lz), X = T3[k], o = { root: r, p: e, c: e, n: n || E(h.yaw * 0.4 + e.yaw, k === 2 ? mix(e, h, 0.5).lx : e.lx, e.lz), h: k === 2 ? E(h.yaw + (st === 'turn' ? le[2].yaw + yaw : 0), h.lx, h.lz) : e, shrug: { 1: 0.25, [-1]: 0.25 } }; corpo(X, o); P[k] = o; if (k < 2) r = X.chest(V(0, -0.145 + (sp[k + 1] + su(k + 1)) * clamp(tele[k + 1], 0, 1.6) - 0.36, 0.0).add(V(0, 0.18, 0)), V()); }
        };
        sc();
        if (z) { const fc = top.face(V()), t = due ? V(z.T.x, z.T.y - 0.01, z.T.z - 0.34 + 0.05 * z.h) : V(z.T.x, z.T.y + 0.05 - 0.04 * z.h, z.T.z - 0.35 + 0.07 * z.h); t.add(z.trema(1)); const w = z.K([0, 0, 0, 0, 1, 1, due ? 0.6 : 0]), d = t.sub(fc).multiplyScalar(w); if (due) d.y = Math.max(d.y, -0.4);
          // the error is spread up the column, so that the foot of it stays where it is
          let r = base.clone().add(B0); for (let k = 0; k < 3; k++) { const q2 = [0.0, 0.42, 0.82][k], o = P[k]; o.root = T3[k].Pw[0].clone().addScaledVector(d, q2); corpo(T3[k], o); } const rest = t.copy(d).multiplyScalar(0.18); for (const [i, w2] of [[SPINA[3], 0.25], [SPINA[4], 0.5], [N1, 0.7], [N2, 0.85], [TESTA, 1], [BI.jaw, 1]]) top.Pw[i].addScaledVector(rest, w2); for (const s of [1, -1]) for (const nn of ['clavicle', 'upperarm01']) top.Pw[BI[nn + (s > 0 ? '.L' : '.R')]].addScaledVector(rest, 0.5); void r; mandibola(top); }
        // ---- hands: the lowest pair walks, the others hold on to the shoulders they came out of
        for (const s of [1, -1]) {
          const cy = cyc(c.d, s0, s > 0 ? 0 : 0.5, run ? 0.5 : 0.62), lf = L && !cy.st ? Math.sin(PI * cy.u) : 0, m = mani[s]; let g = yaw, l = lf * 0.2; if (st === 'turn') { const q3 = passoGiro(u, s > 0 ? 0.06 : 0.14, s > 0 ? 0.86 : 0.94, 4); g = q3.g; l = 0.15 * q3.l; }
          const h0 = ry(V(s * 0.46, 0.035 + l, 0.34 + (L ? cy.z : 0)), g).add(B0), A0 = T3[0]; let pl = (!L || cy.st) && l < 0.001; if (st === 'unfold') { const q4 = scatto((u - 0.02) / 0.1); h0.lerp(V(s * 0.25, 0.035, 0.25), 1 - q4); pl = q4 >= 1; }
          let arc = 0; if (z && !due) { const o = clamp(z.K([0, 0, 0, 0, 1, 1, 0], s < 0 ? 0.06 : 0)); h0.lerp(V(s * (c.room.hw - 0.03), 0.95, 0.62), o); arc = o; if (o > 0) pl = o >= 1 && z.i === 4 && z.h > 0.15; }
          A0.arm(s, h0, ry(V(s * 1, 0.5, -0.5), g), { curl: 0.08 + 0.3 * lf, spread: 1, dir: ry(V(s * 0.3, -0.05 - lf * 0.4 + 0.7 * arc, 1), g), nrm: V(s * arc, arc - 1, 0) }); m.planted = pl && h0.distanceTo(A0.shoulder(s)) < A0.armLen * 0.995 && st !== 'peek'; m.p.copy(A0.bonePos(s > 0 ? 'wrist.L' : 'wrist.R')); 
          for (const k of [1, 2]) {
            const X = T3[k], sot = T3[k - 1], preme = 0.5 + 0.5 * Math.sin((L ? f0 * 2 : c.t * 1.7) - k * 1.3 + s), h1 = sot.shoulder(s).add(V(s * 0.0, 0.085, 0.03).applyQuaternion(sot.Qw[SPINA[4]])); let po = V(s * 1, 0.1, -0.5), o = { curl: 0.35 + 0.15 * preme, spread: 0.3, dir: V(s * 0.35, -0.5, 0.75), nrm: V(-s * 0.15, -1, -0.25) };
            if (z && due && k === 1) { const w = z.K([0, 0, 0, 0, 1, 1, 0.2], s < 0 ? 0.08 : 0), fc = top.face(V()); h1.lerp(fc.add(V(s * lerp(0.085, 0.07, z.h), -0.15 - 0.03 * z.h, 0.01)), w); o = { curl: lerp(0.35, 0.3, w), spread: 0.4, dir: V(-s * 0.35 * w + 0.3 * s * (1 - w), lerp(-0.5, 0.9, w), lerp(0.75, 0.3, w)), nrm: V(-s * (0.15 + 0.6 * w), w - 1, lerp(-0.25, -0.6, w)) }; po = V(s, -0.5, 0.1); }
            if (z && !due && k === 2) { const w = z.K([0, 0, 0, 0, 1, 1, 0], s < 0 ? 0.1 : 0.03); h1.lerp(V(z.T.x + s * 0.2, z.T.y - 0.3 + 0.03 * Math.sin(c.t * 4 + s), z.T.z - 0.48), w); if (w > 0) o = { curl: 0.15 + 0.2 * z.h, spread: w, dir: V(0, lerp(-0.5, 0.8, w), 0.8), nrm: V(0, -1 + 0.6 * w, w) }; }
            X.arm(s, h1, po, o);
          }
        }
        // ---- the heap
        const r0 = T3[0].Pw[0], LG = lag.step(V(r0.x, 0.3, r0.z)); for (let i = 0; i < R; i++) { const v = i / (R - 1); for (let j = 0; j <= N; j++) { const t = (j / N) * TAU, w = 1 + 0.09 * Math.sin(t * 5 + 1) * v + 0.05 * Math.sin(t * 9 + c.d * 6) * v, rx = lerp(0.17, 0.4, v ** 1.7) * w, rz = lerp(0.13, 0.36, v ** 1.7) * w, lz = (LG[3].z - r0.z) * v * v, lx = (LG[3].x - r0.x) * v * v; q.set(r0.x - Math.sin(t) * rx + lx, 0, r0.z + Math.cos(t) * rz + lz - 0.1 * v * v); q.y = Math.max(0.01, (r0.y + 0.1) * (1 - ss(0, 0.92, v)) + 0.02 * (1 + Math.sin(t * 7)) * ss(0.5, 1, v) * (v < 1 ? 1 : 0)); orlo.set(i, j, q.x, q.y, q.z); } }
        void zz; c.face.copy(top.face());
      };
    },
    meta: { nome: 'La Colonna', descrizione: 'Busti che escono dal colletto di altri busti, uno sopra l\'altro fino al soffitto. Ognuno si arrampica fuori da quello sotto, e non finisce mai.', altezza: 2.3, posto: 'corridoio' },
  });
})();

// ================================================================== 3. GROVIGLIO: a wheel of arms that rolls on its palms. In the hub a calm face that always stays upright
ABOMINI.groviglio = (() => {
  const NA = 8, S = 0.82, SR = 1.64, K = [0.4, 0.75, 0.5, 0.4, 1.2, 0.6], K2 = [0.35, 0.7, 0.5, 0.34, 1.25, 0.5], CY = 0.72, C = tinta('#4b4a44');
  const maniche = ['#4b4a44', '#4c3f3a', '#3c464c', '#555043'];
  const pA = maniche.map((top) => outfit({ skin: '#6c665b', top, sleeve: 0.62, grime: 0, stain: 0.35, loose: 1.1 }));
  const pV = outfit({ skin: '#7a7468', eyes: 'skin', socket: 0.4, age: 0.5, lips: 0.22, face: (s, ax) => { const y = 1.627 + 9 * (ax - 0.0335) ** 2, in2 = ss(0.02, 0.014, Math.abs(ax - 0.0335)); return -0.6 * in2 * ss(0.0032, 0.001, Math.abs(s.y - y)) + 0.12 * in2 * ss(0.009, 0.003, Math.abs(s.y - 1.637)); } });      // lids closed
  const pO = outfit({ skin: '#7a7468', custom: (s) => umani(s), socket: 0.45, age: 0.5, lips: 0.22 });
  return mostro({
    fps: 12, speed: 0.55, runSpeed: 2.3, S, SR, K, K2, sets: 3,
    build(ctx) {
      const scA = (p, i, f) => { volto(0.35)(p, i, f); }, kV = (i, cls, sd, p) => cls === 2 || (cls === 1 && p.y > 1.5);
      const Vo = makeBody(ctx.rig, { paint: pV, head: 1.45, jaw: { open: 0.5 }, sculpt: scA, keep: kV, cap: [24, 22, 21] });
      const arms = []; for (let n = 0; n < NA; n++) { const s = n % 2 ? -1 : 1, B = makeBody(ctx.rig, { paint: pA[n % 4], arm: [1.22, 1.3], hand: 1.3, finger: 1.2, thin: { arm: 0.9 }, keep: (i, cls, sd) => (cls === 3 || cls === 4) && sd === s, noCap: true }); arms.push({ s, B, al: (n / NA) * TAU, c: presa(ctx, 'hand' + n, s, 'hand') }); }
      const G = makeGrid(ctx.rig, 9, 14, 96, 64, (u, v, px, py) => C(0.42 + 0.26 * Math.sin(u * 40 + 5 * Math.sin(v * 7 + u * 9)) + 0.14 * noise(u * 20 + v * 17, 3), px, py)), q = V(), eye = { ap: 0 };      // the knot: sleeves wound on each other
      const occhi = makeBody(ctx.rig, { paint: pO, head: 1.452, jaw: { open: 0.5 }, sculpt: scA, keep: (i, cls, sd, p) => cls === 2 && p.z > 0.1 && Math.abs(p.y - 1.634) < 0.022 && Math.abs(Math.abs(p.x) - 0.0335) < 0.03, noCap: true });      // the same lids, open
      return (c) => {
        const st = c.st, ts = c.ts, L = LOCO[st], run = st === 'run', R = (NA * S) / TAU / 2 * 1.5, u = clamp(ts / 2.8), br = Math.sin(c.t * TAU / 3.6);
        // one hand every S/2 metres. al = angle of an arm from straight down, towards the viewer
        const rot = c.d / (S / 2) * (TAU / NA), O = V(0, CY + 0.02 * br + (L ? 0.03 * Math.cos(rot * NA) : 0), 0), lie = L ? 0 : 1; let z = null, yaw = 0, hp = E(0.08 * noise(c.t * 0.4, 2), 0, 0.04 * br), ap = 0, fuori = 0, chiudi = 0, mento = 0;
        if (st === 'turn') { yaw = PI * (1 - ss(0.1, 0.92, u)); } if (st === 'unfold') { chiudi = 1 - ss(0.15, 0.9, u); O.y = lerp(0.4, O.y, scatto((u - 0.35) / 0.3)); for (const x of [0.15, 0.4, 0.6, 0.8]) c.E(2.8 * x, 'crack'); c.E(1.1, 'hand', { side: 1 }); c.E(1.3, 'hand', { side: -1 }); }
        if (st === 'reveal') { ap = scatto((ts - 0.9) / 0.1) - ss(2.1, 2.2, ts); fuori = 0.35 * ss(0.1, 0.8, ts); c.E(0.3, 'crack'); c.E(0.9, 'breath'); } if (st === 'peek') { const e = ss(0, 1, ts); O.x = c.door.hw + 0.26 - 0.22 * e; O.z = -0.38; hp.lz = 0.25 * e; } if (st === 'idle') { c.P(3.6, 'breath'); } if (L) c.P(giro(S, run ? 2.3 : 0.55) / 2, 'cloth');
        let T = null; const due = st === 'lunge2', gioco = V();
        if (st === 'lunge' || due) {
          z = fasi(c, due ? K2 : K); T = z.T;
          // lunge: the hub rises on its arms, they open round you like the petals of something, and the sleeper opens its eyes. lunge2: every palm closes over the picture; through the gap between two of them, one eye
          const f = due ? z.K([O, O.clone(), V(0, 0.95, -0.2), V(0, 0.98, -0.22), V(T.x + 0.02, T.y + 0.05, T.z - 1.0), V(T.x + 0.03, T.y + 0.02, T.z - 0.8), V(0, 0.75, 0)]) : z.K([O, O.clone(), V(0, 0.52, -0.12), V(0.03, 0.55, -0.12), V(T.x, T.y + 0.0, T.z - 1.05), V(T.x, T.y + 0.02, T.z - 0.9), V(0, 0.8, 0.1)]); O.copy(f).add(z.trema(1, 0.6));
          fuori = z.K([0, 0, 0.25, 0.3, 1, 1, 0]); ap = due ? z.K([0, 0, 0, 0, 1, 1, 0]) : (z.i === 4 && z.h > 0.42) || (z.i === 5 && z.f < 0.25) ? 1 : 0; hp = z.K([E(), E(0, 0.1, 0.1), E(0, 0.2, -0.1), E(0, 0.1, 0.35), due ? E(0, 0, -0.3) : E(0, 0.12, 0), due ? E(0.1, 0, 0.25) : E(0, 0, 0), E()], 0.05); c.E(z.b[1] + 0.3, 'crack'); for (let n = 0; n < 4; n++) c.E(z.b[3] + 0.08 + n * 0.09, 'hand', { side: n % 2 ? 1 : -1 }); if (!due) c.E(z.b[4] + 0.42 * z.t[4], 'breath');
        }
        Vo.m.jaw = z ? (due ? z.K([0, 0, 0, 0, 0.1, 0.5, 0]) : z.K([0.02, 0, 0, 0, 0, 0.16, 0])) : 0.02; hp.yaw += yaw; qE(hp, qz); const Q = qz.clone(), pos = V(0, 0.0, 0.1).applyQuaternion(Q).add(O); testaSciolta(Vo, pos.clone().add(V(0, -0.06, 0).applyQuaternion(Q)), Q); occhi.m.jaw = 0; testaSciolta(occhi, pos.clone().add(V(0, -0.06, lerp(-0.03, 0.0035, ap)).applyQuaternion(Q)), Q);
        // ---- the arms
        arms.forEach((A, n) => {
          const s = A.s, lim = 0.42; let al = A.al - (L ? rot : 0) + (L ? 0 : 0.2); al = al - TAU * Math.round(al / TAU); const giu = clamp(1 - (Math.abs(al) - lim) / 0.5), base = ry(V(s * 0.13, 0.04 - 0.1 * Math.cos(al), 0.1 * Math.sin(al) - 0.06), yaw).add(O);
          const suolo = V(s * (0.3 + 0.05 * (n % 3)), 0.035, al / (TAU / NA) * (S / 2)), rr = A.B.armLen * (0.86 - 0.32 * (run ? 0.4 : 1) * Math.max(0, -Math.cos(al) * 0.6)), aria = V(s * (0.27 + 0.13 * Math.abs(Math.sin(al))), O.y - rr * Math.cos(al), rr * Math.sin(al) * 0.95);
          let h = aria.clone().lerp(suolo, ss(0, 1, giu)), pl = Math.abs(al) < lim + 0.02, dir = V(s * 0.25, -0.05, 1).lerp(V(s * 0.15, -Math.cos(al), Math.sin(al) + 0.2), 1 - giu), nrm = V(0, -1, 0).lerp(V(0, -Math.sin(al) * 0.5, 1), 1 - giu), curl = 0.07 + 0.35 * (1 - giu) + 0.06 * Math.sin(c.t * 2 + n), pole = V(s * 1, 0.5 * giu, -0.25 - 0.4 * (1 - giu));
          if (st === 'turn') { const q3 = passoGiro(u, 0.04 + 0.02 * n, 0.8 + 0.02 * n, 5); ry(h, pl ? q3.g : yaw); ry(dir, yaw); ry(nrm, yaw); ry(pole, yaw); if (pl) { h.y += 0.12 * q3.l; pl = q3.l === 0; } }
          if (chiudi > 0) { h.lerp(V(s * 0.16, O.y - 0.16 * Math.cos(al) + 0.02, 0.25 * Math.sin(al)).add(V(0, 0, 0.12)), chiudi); pl = pl && chiudi <= 0; h.y = Math.max(0.035, h.y); }
          if (st === 'peek') { h.x += O.x; h.z += O.z; if (n === 1 || n === 3) { h.set(c.door.hw + 0.02, n === 1 ? 1.35 : 0.8, c.door.z + 0.01); dir = V(-1, 0.15, 0.25); nrm = V(0.1, 0, -1); curl = 0.45; } pl = false; }
          if (fuori > 0) {
            const k = (n + 0.5) / NA, th = k * TAU, cx = Math.sin(th), cyy = Math.cos(th), lato = Math.sign(cx); let e = z ? z.K([0, 0, 0, 0, 1, 1, 0], 0.03 * ((n * 3) % NA)) : 0, to, g;
            if (!z) { to = V(cx * 0.42, O.y + cyy * 0.5, 0.45); e = fuori; g = V(cx, cyy, 0.5); } else if (due) { const gap = n === 2 || n === 3 ? 0.035 : 0; to = V(T.x + [0.13, -0.13, 0.17, -0.19, 0.06, -0.07, 0.16, -0.17][n] + Math.sign(s) * gap * z.h, T.y + [-0.3, -0.33, -0.12, -0.15, 0.3, 0.33, 0.27, 0.22][n], T.z - 0.3 - 0.01 * n); g = V(-to.x + T.x, n < 4 ? 1 : -1, 0.02); g.x = [-0.25, 0.25, -0.1, 0.15, -0.1, 0.1, -0.5, 0.5][n]; } else { to = V(T.x + cx * 0.24, T.y + cyy * 0.36 - 0.02, T.z - 0.46 + 0.05 * z.h); g = V(cx * 0.55, cyy, 0.75 - 0.5 * z.h); }
            if (z && z.i < 3) { const ch = z.K([0, 0, 1, 1, 1, 1, 0]); if (giu < 0.5) h.lerp(V(s * 0.2, O.y + 0.1 - 0.25 * Math.cos(al), 0.3), ch); } h.lerp(to, e); if (e > 0) { pl = false; dir.lerp(g, e); nrm.lerp(due ? V(0, 0, 1) : V(-cx * 0.5, -cyy * 0.5, 1), e); curl = lerp(curl, due ? 0.05 : 0.12 + 0.25 * (z ? z.h : 0), e) + (z ? 0.07 * Math.sin(c.t * 6 + n * 1.7) * z.vivo : 0); pole.lerp(V(lato * 1, cyy * 0.5, -0.6), e); }
            if (z && z.vivo) h.add(z.trema(10 + n, 0.7));
          }
          A.B.looseArm(s, base, h, pole, { dir, nrm, curl, spread: 0.8 }); A.c.p.copy(h); A.c.planted = pl && (!z || z.i === 0) && h.distanceTo(base) < A.B.armLen * 1.0;
        });
        // ---- the knot behind the face, turning with the wheel
        for (let i = 0; i < 9; i++) for (let j = 0; j <= 14; j++) { const v = i / 8 * PI, t = (j / 14) * TAU + (L ? 0 : 0), w = 1 + 0.16 * Math.sin(t * 3 + i * 1.9); q.set(Math.cos(v) * 0.2 * (1 + 0.1 * Math.sin(t * 4)), Math.sin(v) * Math.cos(t) * 0.17 * w, Math.sin(v) * Math.sin(t) * 0.17 * w - 0.03); q.applyAxisAngle(tv.set(1, 0, 0), L ? rot : 0.1 * br); ry(q, yaw); q.add(O); q.z -= 0.0; G.set(i, j, q.x, q.y, q.z); }
        void mento; void gioco; void R; void lie; void eye; c.face.copy(Vo.face());
      };
    },
    meta: { nome: 'Il Groviglio', descrizione: 'Una ruota di braccia che rotola sui palmi. Nel mozzo c\'è una faccia addormentata che resta sempre dritta, qualunque cosa facciano le braccia.', altezza: 1.45, posto: 'corridoio' },
  });
})();

// ================================================================== 4. SFASATO: the front half and the back half of one man, walking out of step
ABOMINI.sfasato = (() => {
  const S = 1.0, SR = 1.7, K = [0.4, 0.75, 0.5, 0.36, 1.2, 0.55], K2 = [0.35, 0.8, 0.55, 0.28, 1.15, 0.55], J = tinta('#43382f');
  const paint = outfit({ ...VOLTI.sfasato.tinte, top: '#43382f', bottom: '#2a2a2e', shoes: '#141110', sleeve: 1.0, neckline: 1.46, lapel: true, tie: '#1d2226', grime: 0.15, custom(s) { const e = VOLTI.sfasato.custom(s); if (e) return e; if (s.w[0] > 0.5 && s.nz < 0 && Math.abs(s.x) < 0.004) return J(0.2, s.px, s.py); return null; } });
  // where the man is cut, along each part of the body
  const taglio = (cls, p) => (cls === 2 ? 0.045 : cls === 1 ? 0.03 : cls === 0 ? 0.012 : cls === 5 ? lerp(-0.022, 0.012, ss(0.1, 0.9, p.y)) : cls === 6 ? 0.03 : 0);
  const dav = (i, cls, sd, p) => (cls === 3 || cls === 4 ? sd === 1 : p.z > taglio(cls, p)), die = (i, cls, sd, p) => (cls === 3 || cls === 4 ? sd === -1 : p.z < taglio(cls, p) + 0.006);
  return mostro({
    fps: 10, speed: 0.55, runSpeed: 2.0, S, SR, K, K2, sets: 2,
    build(ctx) {
      const cf = { paint, arm: [1.1, 1.14], leg: [1.08, 1.1], neck: 1.15, thin: { torso: 1, arm: 0.92, leg: 0.95 }, jaw: { open: 0.9 }, sculpt: (p, i, f) => VOLTI.sfasato.forma(p, f), cap: [34, 30, 28], capPiano: true }, A = makeBody(ctx.rig, { ...cf, keep: dav }), D2 = makeBody(ctx.rig, { ...cf, keep: die });
      for (const k of ['footL', 'footR']) { A.contacts[k] = { p: V(), planted: false, name: k }; D2.contacts[k] = { p: V(), planted: false, name: 'retro' + k }; }
      const G0 = { S, be: 0.62, lift: 0.1 }; let memo = null;
      const passo = (B, d, L, s0, be, off, yaw, dx, dz, P) => { const A1 = TAU * (fr(d / s0 + off) - be / 2), f = {}; for (const s of [1, -1]) { const cy = cyc(d, s0, off + (s > 0 ? 0 : 0.5), be), l = L && !cy.st ? Math.sin(PI * cy.u) : 0, b = ry(V(s * 0.095, 0, 0), yaw); b.x += dx; b.z += dz + (L ? cy.z : 0); b.y = 0.11 * l; f[s] = { ball: b, yaw: yaw + s * 0.12, pitch: L ? (cy.st ? 0.7 * ss(0.6, 1, cy.k) : lerp(0.7, -0.2, ss(0.05, 0.85, cy.u))) : 0, planted: !L || cy.st, prova: true }; } P.feet = f; return A1; };
      return (c) => {
        const st = c.st, ts = c.ts, L = LOCO[st], run = st === 'run', s0 = run ? SR : S, be = run ? 0.44 : 0.62, u = clamp(ts / 2.8), br = Math.sin(c.t * TAU / 3.6); let z = null; A.m.jaw = 0.06; D2.m.jaw = 0.06;
        // the same walk, a third of a cycle apart; the gap between the halves opens and shuts like a pair of scissors
        const ap = L ? 0.12 + 0.05 * Math.sin(TAU * c.d / s0) : 0.045 + 0.03 * br, Y = (B) => B.hip * 0.965, fuo = st === 'turn' || st === 'unfold' || st === 'peek' ? 0 : L ? 0.085 + 0.045 * Math.sin(TAU * c.d / s0 - 0.8) : 0.05 + 0.06 * ss(0.55, 0.75, fr(c.t / 5)) * ss(1, 0.85, fr(c.t / 5)), mk = (B, off, dz, lag) => { const lx = lag ? fuo * 1.3 : -fuo, P = { arm: {}, shrug: { 1: 0.05, [-1]: 0.05 } }, a1 = passo(B, c.d, L, s0, be, off, 0, L ? (lag ? 0.1 : -0.075) : lag ? 0.065 : -0.05, Math.sign(dz) * (L ? 0.12 : 0.045), P), w = L ? 1 : 0, t = c.t - lag; P.root = V(0.03 * Math.cos(a1) * w + lx, Y(B) + 0.025 * Math.cos(2 * a1) * w - 0.02 * w, dz); P.p = E(0.12 * Math.sin(a1) * w, 0.03, -0.05 * Math.cos(a1) * w); P.c = E(-0.1 * Math.sin(a1) * w, run ? 0.35 : 0.05 - 0.02 * br, 0.04 * Math.cos(a1) * w + 0.03 * Math.sin(t * 0.8)); P.h = E(0.12 * noise(t * 0.5, 2), 0.02, 0.1 * noise(t * 0.45, 3) + lx * 1.3); P.c.lz -= lx * 1.1; P.a1 = a1; return P; };
        const P = mk(A, 0, ap, 0), Q = mk(D2, 0.3, -ap, 0.9);
        for (const [X, s] of [[P, 1], [Q, -1]]) X.arm[s] = { add: V(s * 0.02, 0.01, (L ? 0.2 * Math.sin(X.a1) * s : 0)), o: { curl: 0.3 } };
        if (st === 'idle') c.P(3.6, 'breath'); if (L) c.P(giro(s0, run ? 2 : 0.55), 'crack', {}, 0.3);
        const gira = (X, B, g, dz, ql) => { X.p.yaw += g; X.c.yaw += g; X.h.yaw += g; X.root.set(0, Y(B), 0).add(ry(V(0, 0, dz), g)); for (const s of [1, -1]) { const q = ql(s); X.feet[s].yaw = q.g + s * 0.12; X.feet[s].ball.copy(ry(V(s * 0.095, 0.09 * q.l, dz), q.g)); X.feet[s].ball.y = 0.09 * q.l; X.feet[s].planted = q.l === 0; X.feet[s].pitch = 0; } };
        if (st === 'turn') { gira(P, A, PI * (1 - ss(0.0, 0.5, u)), 0.05, (s) => passoGiro(u, s > 0 ? 0 : 0.06, s > 0 ? 0.48 : 0.55, 3)); gira(Q, D2, PI * (1 - ss(0.45, 0.97, u)), -0.05, (s) => passoGiro(u, s > 0 ? 0.45 : 0.5, s > 0 ? 0.9 : 0.97, 3)); c.E(0.1, 'crack'); c.E(1.4, 'crack'); }      // the face comes round first and stands there waiting for its own back
        if (st === 'unfold') { const q = (k) => scatto((u - k) / 0.25); [[P, A, 0.1, 0.12], [Q, D2, 0.5, -0.1]].forEach(([X, B, k, dz]) => { const e = 1 - q(k), e2 = 1 - q(k + 0.18); X.root.y -= (Y(B) - 0.36) * e; X.root.z -= 0.2 * e; X.c.lx += 1.3 * e2; X.h.lx += 1.2 * e2; X.p.lx += 0.4 * e; c.E(2.8 * k, 'crack'); c.E(2.8 * (k + 0.18), 'crack'); }); }
        if (st === 'reveal') { const q = ss(0.2, 1.1, ts); P.root.z += 0.16 * q; for (const s of [1, -1]) P.feet[s].ball.z += s > 0 ? 0.2 * q : 0; Q.root.x += 0.16 * q; Q.c.lz -= 0.35 * q; Q.h.lz -= 0.5 * q; P.h.lz += 0.25 * q; A.m.jaw += 0.5 * ss(1.1, 1.5, ts); for (const s of [1, -1]) P.feet[s].planted = q === 0 || q === 1 || s < 0; c.E(0.2, 'crack'); c.E(1.1, 'breath'); }
        if (st === 'peek') { const e = ss(0, 1, ts), e2 = ss(0.5, 1.5, ts), hw = c.door.hw + 0.3; for (const [X, k, dz] of [[P, e, 0], [Q, e2, -0.1]]) { X.root.x += hw; X.root.z = dz - 0.06; for (const s of [1, -1]) { X.feet[s].ball.x += hw; X.feet[s].ball.z = dz - 0.06; } X.c.lz += 0.6 * k; X.p.lz += 0.15 * k; X.h.lz += 0.6 * k; } Q.arm[-1] = { p: V(c.door.hw + 0.02, 1.2, c.door.z + 0.01), pole: V(0.6, -0.6, -0.5), o: { curl: 0.45 * e, dir: V(-1, 0.15, 0.25), nrm: V(0.1, 0, -1) } }; c.E(0.35, 'hand', { side: -1 }); }
        if (st === 'lunge' || st === 'lunge2') {
          const due = st === 'lunge2'; z = fasi(c, due ? K2 : K, { lento: false }); const T = z.T;
          // lunge: the front half comes alone, stops, and shuts its eyes side to you; then the back half walks up and stands next to it: a head with no face in it. lunge2: they part like two doors, and clap shut on the picture
          const tr = z.trema(1), fP = due ? z.K([V(0, 0, 0), V(0, -0.02, 0), V(0.3, -0.1, 0.1), V(0.33, -0.12, 0.08), V(), V(), V()]) : V(), base = (B, X) => { siediA(B, X); corpo(B, X); return B.face(V()); };
          const siediA = (B, X) => { X.root.y = Math.min(X.root.y, Y(B)); };
          const Fa = base(A, P).clone(), Fb = base(D2, Q).clone(), ty = Math.min(T.y, Fa.y - 0.04);
          const ka = due ? [Fa, Fa.clone(), Fa.clone().add(V(0.26, -0.1, 0.05)), Fa.clone().add(V(0.3, -0.12, 0.02)), V(T.x + 0.1, ty - 0.01, T.z - 0.31), V(T.x + 0.072, ty, T.z - 0.28), Fa.clone().add(V(0.2, 0, 0))] : [Fa, Fa.clone(), Fa.clone().add(V(0, -0.14, -0.05)), Fa.clone().add(V(-0.03, -0.12, 0.06)), V(T.x - 0.085, ty - 0.01, T.z - 0.33), V(T.x - 0.1, ty + 0.01, T.z - 0.29), Fa];
          const kb = due ? [Fb, Fb.clone(), Fb.clone().add(V(-0.3, -0.1, 0.1)), Fb.clone().add(V(-0.34, -0.12, 0.08)), V(T.x - 0.1, ty, T.z - 0.4), V(T.x - 0.075, ty, T.z - 0.37), Fb.clone().add(V(-0.2, 0, 0))] : [Fb, Fb.clone(), Fb.clone().add(V(0.1, 0, -0.16)), Fb.clone().add(V(0.13, 0, -0.14)), Fb.clone().add(V(0.14, 0, 0.1)), V(T.x + 0.1, ty - 0.01, T.z - 0.38), Fb];
          const ha = due ? [E(), E(0, 0, 0.1), E(-0.6, 0.1, 0.2), E(-0.8, 0.1, 0.25), E(0, 0, 0.05), E(0.05, 0, -0.1), E()] : [E(), E(0, 0, 0.15), E(0, 0.2, -0.1), E(0.2, 0.1, 0.4), E(0, 0, -0.1), E(0.1, 0, 0.16), E()];
          const hb = due ? [E(), E(), E(0.6, 0.1, -0.2), E(0.8, 0.1, -0.25), E(PI, 0, 0.05), E(PI, 0, 0.1), E()] : [E(), E(), E(0, 0, -0.3), E(0, 0, -0.5), E(PI * 0.6, 0.05, 0.1), E(PI, 0, -0.12), E()];      // the back half shows you the flat side of its head
          const R1 = [[A, P, ka, ha, 0], [D2, Q, kb, hb, due ? 0.04 : 0.1]]; const chi = st + T.x + T.y + T.z; if (!memo || memo.k !== chi || ts < memo.ts) memo = { k: chi, f: {} }; memo.ts = ts;
          R1.forEach(([B, X, kf, kh, lag], n) => {
            const pone = (face, hh, q) => { let b = 0; for (; b < 1.5; b += 0.05) { X.p = E(0, 0.03 + b * 0.4, 0); X.c = E(due ? (n ? 0.3 : -0.3) * (1 - q) * z.an : n && !due ? 0.5 * q : 0, 0.05 + b, due ? (n ? 0.25 : -0.25) * z.an * (1 - q) : 0); X.h = hh; X.pin = face; X.root = V(); corpo(B, X); if (B.Pw[0].y >= Y(B) * lerp(0.965, 0.9, q)) break; } return B.Pw[0]; };
            const q = z.K([0, 0, 0, 0, 1, 1, 0], lag), r1 = (memo.f[n] = memo.f[n] || { s: pone(z.at(kf, z.b[4] - 1e-4), E(), 1).clone(), e: pone(z.at(kf, z.b[5] - 1e-4), E(), 1).clone() });
            const f0 = {}; for (const s of [1, -1]) f0[s] = X.feet[s].ball.clone(); const h2 = z.K(kh, lag + 0.05); h2.lz += z.w(5 + n, 12) * 0.05; pone(z.K(kf, lag).add(tr), h2, q); delete X.pin;
            for (const s of [1, -1]) { const giu = (r, dz) => V(r.x + s * 0.1, 0, r.z + dz), ld = s > 0 ? 0.14 : -0.24, e1 = giu(r1.s, ld), e2 = giu(r1.e, ld), t1 = z.b[3] + (s > 0 ? 0 : 0.16) + lag, t2 = z.b[4] + 0.15 + (s > 0 ? 0 : 0.3), m1 = clamp((ts - t1) / 0.26), lungo = r1.s.distanceTo(r1.e) > 0.15, m2 = lungo ? clamp((ts - t2) / 0.28) : 0, t3 = z.b[5] + (s > 0 ? 0 : 0.2), m3 = clamp((ts - t3) / 0.26), ball = f0[s].clone().lerp(e1, ss(0, 1, m1)); if (lungo) ball.lerp(e2, ss(0, 1, m2)); ball.lerp(f0[s], ss(0, 1, m3)); const in2 = [m1, m2, m3].find((m) => m > 0 && m < 1); ball.y = in2 ? 0.09 * Math.sin(PI * in2) : 0; X.feet[s] = { ball, yaw: s * 0.14, pitch: ld < 0 && m1 > 0.5 && m3 < 0.5 ? 0.42 : 0, planted: !in2, prova: true }; }
          });
          A.m.jaw = due ? z.K([0.06, 0.1, 0.2, 0.05, 1, 0.8, 0.1]) : z.K([0.06, 0.05, 0.1, 0, 0, 0.05, 0]);
          const aL = due ? [null, M.spalla(0.25, -0.5, 0.1), M.spalla(0.35, -0.3, 0.05), M.spalla(0.15, -0.5, 0.25), M.spalla(0.15, -0.5, 0.25), null] : [null, M.spalla(0.1, -0.5, 0.15), M.spalla(0.1, -0.5, 0.15), M.spalla(0.1, -0.55, 0.12), M.spalla(0.1, -0.55, 0.12), null], aR = due ? aL : [null, null, null, null, M.artiglio(0.06, -0.26, -0.36), null];
          P.arm = { 1: mano(A, c, z, aL, 1, A.face(V())) }; Q.arm = { [-1]: mano(D2, c, z, aR, -1, D2.face(V())) }; c.E(z.b[1] + 0.2, 'crack'); if (due) c.E(z.b[3] + 0.2, 'crack'); else c.E(z.b[4] + 0.5, 'crack'); void fP;
        }
        for (const [B, X] of [[A, P], [D2, Q]]) { B.reach(X.root, X.feet); if (!z) corpo(B, X); arti(B, X); } c.face.copy(A.face()); void G0;
      };
    },
    meta: { nome: 'Lo Sfasato', descrizione: 'Un uomo tagliato di piatto: la metà davanti e la metà dietro camminano fuori tempo, e ogni tanto una arriva prima dell\'altra.', altezza: 1.8, posto: 'porta' },
  });
})();

// ================================================================== 5. CAPPOTTO: a person with nothing inside, hung up by the nape. Breath goes in and it stands; breath goes out and it is a coat again
ABOMINI.cappotto = (() => {
  const C = tinta('#454036'), R = tinta('#2c2a2a'), K = tinta('#6a6356');
  const paint = outfit({ ...VOLTI.cappotto.tinte, top: '#454036', bottom: '#2f2d2c', shoes: '#171412', sleeve: 0.99, neckline: 1.47, grime: 0.15, stain: 0.3, loose: 1.3, collar: true,
    custom(s) { if (gola(s)) return BUIO; const ax = Math.abs(s.x); if (s.eye > 0.5 && s.w[2] > 0.5) return BUIO; const e = VOLTI.cappotto.custom(s); if (e) return e; if (s.w[0] > 0.5 && s.nz > 0) { if (ax > 0.02 && ax < 0.052 + 0.03 * ss(1.1, 1.4, s.y) && s.y > 1.2) return C(0.78 - s.cav, s.px, s.py); if (Math.abs(ax - 0.045) < 0.008 && fr(s.y * 9) < 0.14) return K(0.5, s.px, s.py); } return null; } });
  // everything collapses onto a sheet two fingers thick; the face too
  const piatto = (p, i, f) => { const zc = f.cls === 2 ? 0.1 : f.cls === 6 ? 0.03 : 0.0, k = f.cls === 2 ? 0.84 : 0.88; p.z = zc + (p.z - zc) * (1 - k); if (f.cls === 0) p.x *= 1.12; if (f.cls === 2) { p.x *= 1.16; p.y -= 0.02 * ss(1.62, 1.5, p.y); } if (f.cls === 5 || f.cls === 3) p.y -= 0.01; };
  return { ...bipede({
    fps: 10, speed: 0.45, runSpeed: 1.7,
    cfg: { arm: [1.16, 1.2], leg: [1.06, 1.08], neck: 1.35, shoulders: 1.06, hand: 1.05, thin: { torso: 1.1, arm: 1.05, neck: 0.8 }, jaw: { open: 0.9, gape: 0.03 }, paint, sculpt(p, i, f) { VOLTI.cappotto.forma(p, f); if (f.cls === 0 && p.z > 0.02) p.z -= 0.035 * ss(0.92, 1.02, p.y) * ss(1.3, 1.15, p.y); } },
    G: { S: 0.74, beta: [0.68, 0.68], lift: 0.05, width: 0.09, sway: 0.02, rollA: 0.03, bob: 0.02, yawA: 0.1, toe: 0.05, heel: 0.6, hipK: 0.95, arm: 0.03, lean: 0.02 }, run: { S: 1.3, lift: 0.1, lean: 0.15 },
    sporge: 0.65,
    parti(ctx, B, api) {
      B.addMorph('piatto', piatto); const X = api.x = { v: 1, kv: 1 };
      const rows = 9, N = 16, G = makeGrid(ctx.rig, rows, N, 112, 72, (u, v, px, py) => (Math.abs(u - 0.5) < 0.012 ? R(0.1, px, py) : C(0.5 + 0.15 * Math.sin(u * TAU * 6 + 3 * noise(v * 3, 2)) * (0.3 + v) - 0.3 * v * v + 0.1 * noise(u * 34 + v * 9, 5) - 0.15 * ss(0.1, 0.5, noise(u * 7 + v * 6, 12)), px, py))), ch = makeChain(4, 0.2, { grav: 0.05, damp: 0.6 }), q = V(), x = V(), y = V();
      return (c, P) => {      // the long skirts of the coat: round when it is full, a flat rag when it is not
        const w0 = B.local(V(0, 0.16, 0.0)), Lg = ch.step(w0.clone()), v = X.v, pn = B.Qw[0]; x.set(1, 0, 0).applyQuaternion(pn); y.set(0, 0, 1).applyQuaternion(pn); const fl = Math.max(0.05, w0.y - 0.62);
        for (let i = 0; i < rows; i++) { const t = i / (rows - 1), lx = (Lg[Math.min(3, Math.round(t * 3))].x - w0.x) * 0.7 * t, lz = (Lg[Math.min(3, Math.round(t * 3))].z - w0.z) * 0.7 * t; for (let j = 0; j <= N; j++) { const th = (j / N) * TAU + PI, sn = -Math.sin(th), cs = Math.cos(th), rx = lerp(0.205, 0.2 + 0.1 * t, v) + 0.035 * t, rz = lerp(0.035 + 0.02 * Math.sin(j * 2.3) * t, 0.145 + 0.1 * t, v), w = 1 + 0.07 * t * Math.cos(th * 5); let kz = 0; for (const s of [1, -1]) { const kn = B.bonePos(s > 0 ? 'lowerleg01.L' : 'lowerleg01.R'); const dd = Math.exp(-(((kn.x - (w0.x + x.x * sn * rx)) / 0.12) ** 2)) * ss(0.3, 0.9, t); kz = Math.max(kz, dd * Math.max(0, (kn.z - w0.z) * Math.sign(cs) - rz + 0.07)); }
          q.copy(w0).addScaledVector(x, sn * rx * w).addScaledVector(y, cs * (rz * w + kz)); q.x += lx; q.z += lz; q.y = Math.max(0.012 + 0.02 * (1 + Math.sin(j)) * t, lerp(w0.y, fl, t) + 0.014 * Math.cos(th * 4) * t); G.set(i, j, q.x, q.y, q.z); } }
      };
    },
    posa(c, st, P, api, u) {
      const B = api.B, X = api.x || (api.x = {}), L = LOCO[st]; let v;      // v = air inside, 0..1 (more = too much)
      if (L) { const q = fr(c.d / (api.G0.S / 2)); v = 0.16 + 0.84 * ss(0, 0.35, q) * (1 - 0.85 * ss(0.45, 1, q)); c.P(api.G0.S / 2 / (st === 'run' ? 1.7 : 0.45), 'breath'); }
      else if (st === 'idle' || st === 'peek') { const q = fr(c.t / 4.2); v = 0.12 + 0.3 * ss(0.3, 0.55, q) * ss(0.95, 0.65, q); }
      else if (st === 'turn') v = 0.5 + 0.3 * Math.sin(u * PI * 3);
      else if (st === 'unfold') { v = 0.05 + 0.4 * scatto((u - 0.1) / 0.25) + 0.55 * scatto((u - 0.5) / 0.3); for (const k of [0.1, 0.35, 0.6]) c.E(2.8 * k, 'breath'); }
      else if (st === 'reveal') { v = 0.1 + 1.15 * ss(0.2, 1.3, c.ts) - 1.05 * ss(1.7, 2.1, c.ts); c.E(0.2, 'breath'); c.E(1.7, 'breath'); } else v = 1;
      X.v = v; B.m.piatto = 1 - v; const m = 1 - clamp(v);
      if (!/^lunge/.test(st)) {      // hung by the nape: shoulders up, head on the chest, arms dangling, knees giving way
        P.h.lx += 0.95 * m; P.h.lz += 0.35 * m * Math.sin(c.t * 0.9); P.c.lx += 0.1 * m; P.n = E(P.c.yaw, P.c.lx + 0.3 * m, P.c.lz); P.shrug[1] = P.shrug[-1] = 0.42 * m; P.root.y -= 0.05 * m; P.c.lz += 0.06 * Math.sin(c.t * 1.1) * m; if (!L && st !== 'unfold') for (const s of [1, -1]) if (!P.arm[s]) P.arm[s] = { add: V(-s * 0.04 * m, -0.01, 0.02), o: { curl: 0.15 + 0.3 * m } };
        B.m.jaw = 0.06 + 0.3 * clamp(v - 0.9, 0, 1) * 4 * (st === 'reveal' ? 1 : 0); }
    },
    scare: {
      // all the air goes out of it. Then it all comes back at once, and it is too much
      lunge: { t: [0.35, 0.75, 0.55, 0.3, 1.2, 0.6], f: [a(0, -0.02, 0), a(0.03, -0.5, 0.06), a(0.04, -0.72, 0.1), [0, -0.02, -0.36], [0, 0.0, -0.29], a(0, -0.55, -0.1)], h: [[0, 0.5, 0.1], [0, 1.1, 0.3], [0, 1.4, 0.5], [0, 0.1, -0.2], [0, -0.85, 0.12], [0, 1.2, 0.3]], c: [[0, 0.1, 0], [0, 0.5, 0.1], [0, 0.6, 0.15], [0, 0.0, 0], [0, 0, 0], [0, 0.7, 0]], y: [0.95, 0.62, 0.45, 0.94, 0.95, 0.55], jaw: [0.05, 0, 0, 0.1, 0, 0], arm: [null, M.spalla(0.03, -0.6, 0.1), M.spalla(0.05, -0.45, 0.2), M.spalla(0.42, -0.14, 0.25, { d: [1, 0.1, 0.5], n: [0, -1, 0], sp: 1, c: 0 }), M.spalla(0.46, -0.06, 0.22, { d: [1, 0.3, 0.4], n: [0, -1, 0.2], sp: 1, c: 0 }), M.spalla(0.03, -0.6, 0.1)], suoni: [[1, 0.1, 'breath'], [1, 0.6, 'cloth'], [3, 0.0, 'breath'], [5, 0.1, 'breath'], [5, 0.5, 'cloth']] },
      // it floats up, flat, like washing in a draught, and lays itself over the picture: a face as wide as the frame with nothing behind it
      lunge2: { t: [0.4, 0.7, 0.5, 0.8, 1.2, 0.55], lento: 1, f: [a(0, 0, 0), a(-0.08, 0.02, -0.14), a(0.08, 0.04, -0.12), [0.03, 0.02, -0.3], [0.0, 0.0, -0.17], [0.3, -0.35, -0.4]], h: [[0, 0.6, 0.1], [0, 0.3, -0.3], [0, 0.2, 0.35], [0, -0.1, 0.2], [0, 0, -0.06], [0.3, 0.4, 0.8]], c: [[0, 0.1, 0], [0, -0.05, -0.2], [0, -0.05, 0.2], [0, 0.1, 0.05], [0, 0.1, 0], [0.3, 0.3, 0.3]], y: [0.95, 0.97, 0.97, 0.94, 0.94, 0.7], jaw: [0.05, 0, 0, 0.0, 0.1, 0], arm: [null, M.spalla(0.15, -0.5, 0.15), M.spalla(0.2, -0.35, 0.3), M.vetro(0.2, 0.1, -0.24), M.vetro(0.19, 0.16, -0.2), null], suoni: [[1, 0.2, 'cloth'], [2, 0.3, 'cloth'], [3, 0.3, 'cloth'], [4, 0.5, 'breath']] },
    },
    inAssalto(c, st, P, api) { const z = api.z, X = api.x, B = api.B; X.v = st === 'lunge' ? z.K([0.4, 0.7, 0.12, 0.02, 1.25, 1.32, 0.05]) + (z.tiene ? 0.09 * Math.sin((c.ts - z.b[4]) * 7) : 0) : z.K([0.4, 0.6, 0.25, 0.2, 0.15, 0.02, 0.3]) + (z.vivo ? 0.05 * Math.sin(c.t * 5) : 0); B.m.piatto = 1 - X.v; },
  }), meta: { nome: 'Il Cappotto', descrizione: 'Una persona vuota, appesa per la nuca come un cappotto. Si riempie d\'aria e sta in piedi; poi l\'aria esce e si affloscia, faccia compresa.', altezza: 1.85, posto: 'porta' } };
})();

// ================================================================== 6. SEDIA: a man and a chair that cannot be told apart. It comes forward the way one walks a wardrobe: a corner at a time
ABOMINI.sedia = (() => {
  const L0 = tinta('#4a3322'), S = 0.44, SR = 0.62, K = [0.4, 0.8, 0.5, 0.34, 1.15, 0.6], K2 = [0.45, 0.75, 0.55, 0.9, 1.1, 0.5], W = 0.25, DF = 0.21, DB = -0.21, HS = 0.47, C = tinta('#5a5748');
  const legno = (k, u, v, aa, b, px, py) => L0(0.5 + 0.16 * Math.sin((aa > b ? v : u) * 34 + 5 * noise((aa > b ? u : v) * 6 + k, 3)) + 0.1 * noise(u * 20 + v * 31, k + 4) - 0.25 * ss(0.06, 0.0, Math.min(Math.min(u, 1 - u), Math.min(v, 1 - v))), px, py);
  const paint = outfit({ ...VOLTI.sedia.tinte, top: '#39443f', bottom: '#33302c', shoes: null, sleeve: 0.93, neckline: 1.46, buttons: true, collar: true, grime: 0, stain: 0.35, 
    custom(s) { const e = VOLTI.sedia.custom(s); if (e) return e; if (s.w[3] + s.w[4] > 0.5) { const t = ((Math.abs(s.x) - 0.177) * 0.686 + (1.417 - s.y) * 0.728) / 0.405; if (t > 0.72 + 0.14 * noise(s.x * 60 + s.y * 40, 4) && t < 1.02) return L0(0.5 + 0.2 * Math.sin(s.z * 300 + 4 * noise(s.y * 30, 2)) - s.cav, s.px, s.py); } if (s.w[5] > 0.5 && s.y < 0.62 + 0.03 * noise(s.x * 90 + s.z * 70, 6)) return L0(0.5 + 0.2 * Math.sin(s.x * 260 + 4 * noise(s.y * 20, 3)) - s.cav, s.px, s.py); return null; } });      // cloth, then skin, then grain
  return mostro({
    fps: 10, speed: 0.34, runSpeed: 1.3, S, SR, K, K2, heavy: true, sets: 2,
    build(ctx) {
      const B = makeBody(ctx.rig, { paint, arm: [0.98, 1.0], neck: 1.5, torso: 1.02, leg: [0.7, 1.0], thin: { torso: 0.9, arm: 0.85, leg: 0.8, neck: 0.85 }, hand: 1.1, finger: 1.15, jaw: { open: 0.9 }, sculpt(p, i, f) { VOLTI.sedia.forma(p, f); F.chest(p, f, -0.03); if (f.cls === 5) { const q = 1 - 0.72 * ss(0.5, 0.33, p.y), cx = f.side * 0.1; p.x = cx + (p.x - cx) * q; p.z = 0.0 + p.z * q; } }, keep: (i, cls, sd, p) => cls !== 6 && !(cls === 5 && p.y < 0.3), cap: [46, 32, 22], capPiano: true });
      const P = []; const asse = (w, h, d, x, y, z) => { const b = scatola(ctx.rig, w, h, d, Object.assign((...q) => legno(...q), {})); P.push({ b, o: V(x, y, z) }); return b; };
      for (const s of [1, -1]) { asse(0.05, HS, 0.05, s * W, HS / 2, DF); asse(0.05, 1.28, 0.045, s * (W - 0.01), 0.64, DB); asse(0.045, 0.035, 0.47, s * (W + 0.02), 0.715, -0.01); asse(0.035, 0.25, 0.035, s * (W + 0.015), 0.59, DF - 0.03); }
      asse(0.53, 0.045, 0.48, 0, HS + 0.012, 0); asse(0.5, 0.085, 0.03, 0, 1.25, DB); asse(0.47, 0.06, 0.022, 0, 0.99, DB); asse(0.47, 0.055, 0.02, 0, 1.03, -0.02 + 0.13); asse(0.47, 0.035, 0.03, 0, 0.2, DF);      // one of the back slats passes in front of his chest
      const LT = B.legLen - B.N[BI['lowerleg01.L']].distanceTo(B.N[BI['upperleg01.L']]);
      const pd = {}; for (const s of [1, -1]) for (const k of ['A', 'P']) pd[k + s] = presa(ctx, `gamba${k}${s > 0 ? 'L' : 'R'}`, s, 'foot');
      const Q = new THREE.Quaternion(), ce = V(), q0 = V();
      return (c) => {
        const st = c.st, ts = c.ts, L = LOCO[st], run = st === 'run', s0 = run ? SR : S, u = clamp(ts / 2.8), br = Math.sin(c.t * TAU / 3.6); let z = null, yaw = 0, roll = 0, pitch = 0, piv = V(), off = V(0, 0, 0), pl = { 1: true, [-1]: true }, h = E(0.1 * noise(c.t * 0.4, 2), 0.2, 0.3 + 0.1 * noise(c.t * 0.3, 3)), cu = E(0.0, 0.08 - 0.03 * br, 0.05), inc = 0, ant = true, ang = null; B.m.jaw = 0.08 + 0.04 * br;
        const al = { 1: 0, [-1]: 0 };
        if (L) {      // the two sides are the two feet: one stays down, the other is swung round it
          const f = fr(c.d / s0) * 2, s = f < 1 ? 1 : -1, v = f % 1, Y = Math.asin(s0 / 4 / W), q = ss(0.08, 0.92, v); yaw = s * Y * (2 * q - 1); roll = -s * Math.sin(PI * q) * (run ? 0.2 : 0.13); ang = V(s * W * Math.cos(Y), 0, DF + s0 * (0.25 - v / 2)); ang.s = s; pl = { 1: s > 0 || roll === 0, [-1]: s < 0 || roll === 0 };      // everything turns about one front leg, exactly
           h.lz += roll * 2.2; h.lx += 0.08 * Math.abs(roll) * 4; cu.lz -= roll * 0.9; h.yaw -= yaw * 0.6; if (run) { pitch = 0.06; }
          c.P(giro(s0, run ? 1.3 : 0.34) / 2, 'drag'); }
        if (st === 'idle') { c.P(3.6, 'breath'); const t = ss(0.8, 0.83, fr(c.t / 5)) * ss(0.9, 0.87, fr(c.t / 5)); roll = 0.02 * t; h.lz += 0.25 * t; c.P(5, 'crack', {}, 4); }
        if (st === 'turn') { const q = passoGiro(u, 0.05, 0.95, 6); yaw = q.g; roll = 0.1 * q.l * (Math.floor(clamp((u - 0.05) / 0.9) * 6) % 2 ? 1 : -1); pl = { 1: q.l === 0, [-1]: q.l === 0 }; h.lz += roll * 2; h.yaw -= clamp(q.g, 0, 1) * 0.6; }
        if (st === 'unfold') { const q = [0.12, 0.42, 0.7].map((k) => scatto((u - k) / 0.14)); cu.lx = lerp(1.35, cu.lx, q[0] * 0.5 + q[1] * 0.5); h.lx = lerp(2.0, h.lx, q[2]); h.lz = lerp(-0.4, h.lz, q[2]); [0.12, 0.42, 0.7].forEach((k) => c.E(2.8 * k, 'crack')); }      // a chair with a coat on it. Then the coat sits up
        if (st === 'reveal') { const q = ss(0.1, 1.0, ts), q2 = scatto((ts - 1.2) / 0.2); cu.lx += 0.4 * q; h.lx -= 0.35 * q; h.lz -= 0.9 * q2; B.m.jaw += 0.6 * q2; c.E(0.1, 'crack'); c.E(1.2, 'crack'); }
        if (st === 'peek') { const e = ss(0, 1, ts); off.set(c.door.hw + 0.36 - 0.08 * e, 0, -0.42); yaw = -0.3; cu.lz += 0.55 * e; h.lz += 0.5 * e; h.yaw += 0.2; c.E(0.2, 'drag'); }
        if (st === 'lunge' || st === 'lunge2') {
          const due = st === 'lunge2'; z = fasi(c, due ? K2 : K, { lento: due }); const T = z.T;
          // lunge: rocks on its back legs like a bored schoolboy, stays there, balanced, and lets itself fall on you; the front legs never touch down. lunge2: scrapes up to you, a corner at a time, knees almost against yours, leans its head on its shoulder and looks
          if (!due) { pitch = z.K([0, 0, -0.3, -0.36, 0.62, 0.68, 0.0]); inc = z.k * (1 - z.f); off.z = z.K([0, 0, -0.02, -0.02, 0.28, 0.33, 0]); cu = z.K([cu, E(0, 0.1, 0), E(0, 0.25, 0), E(0, 0.3, 0.1), E(0, 0.72, 0), E(0, 0.8, 0), E(0, 0.1, 0)], 0.04); h = z.K([h, E(0, 0.1, 0), E(0, 0.0, 0.2), E(0, -0.05, -0.5), E(0, 0.3, 0.2), E(0, 0.2, -0.05), E(0, 0.3, 0.3)], 0.07); B.m.jaw = z.K([0.08, 0.1, 0.05, 0, 0.3, 0.02, 0.1]); pl = { 1: z.i < 3, [-1]: z.i < 3 }; ant = z.i < 1; c.E(z.b[1] + 0.2, 'crack'); c.E(z.b[2] - 0.05, 'crack'); c.E(z.b[3] + 0.15, 'step', { side: 0, heavy: true }); c.E(z.b[5] + 0.45, 'step', { side: 0, heavy: true }); }
          else { const q = z.K([0, 0, 0, 0, 1, 1, 0]), nn = 4, x = clamp(z.k) * nn, lf = z.i === 3 ? Math.abs(Math.sin(x * PI)) : 0, sg = Math.floor(x) % 2 ? 1 : -1; off.z = z.K([0, 0, -0.05, -0.05, 0.38, 0.38, -0.1]); roll = 0.09 * lf * sg; yaw = 0.16 * lf * sg; void q; cu = z.K([cu, E(0, 0, 0), E(0, -0.08, 0), E(0, -0.1, 0), E(0, 0.3, 0.15), E(0, 0.42, 0.2), E(0, 0.1, 0)], 0.05); h = z.K([h, E(0, 0.05, 0), E(0, 0.05, 0), E(0, 0.1, 0.5), E(0, 0.1, 0.2), E(0.1, 0.05, 0.95), E(0, 0.4, 0.3)], 0.05); B.m.jaw = z.K([0.08, 0.05, 0, 0, 0, 0.1, 0]); pl = { 1: z.i < 3 || z.i === 4, [-1]: z.i < 3 || z.i === 4 }; if (z.i === 4 && z.h < 0.15) pl = { 1: false, [-1]: false }; for (let i = 0; i < nn; i++) c.E(z.b[3] + (i + 0.35) / nn * z.t[3], 'drag', { side: i % 2 ? 1 : -1 }); for (let i = 1; i <= nn; i++) c.E(z.b[3] + i / nn * z.t[3] - 0.03, 'step', { side: i % 2 ? 1 : -1, heavy: true }); c.E(z.b[4] + 0.6, 'crack'); if (z.i === 2 || z.i === 1) off.z = z.K([0, 0, -0.05, -0.05, 0, 0, 0]); if (z.i === 1) pl = { 1: false, [-1]: false }; }
          h.lz += z.w(5, 12) * 0.04;
        }
        // ---- rigid chair: yaw on the floor, tipped over the legs that stay down
        Q.setFromEuler(eu.set(pitch, yaw, roll, 'YXZ')); piv.set(roll > 0 ? -W : roll < 0 ? W : 0, 0, pitch < 0 ? DB : pitch > 0 ? DF : 0); ce.copy(piv).applyAxisAngle(tv.set(0, 1, 0), yaw).sub(q0.copy(piv).applyQuaternion(Q)).add(off); if (ang) { const r = q0.set(ang.s * W, 0, DF).applyQuaternion(Q); ce.copy(ang).sub(r); } const loc = (v, out = V()) => out.copy(v).applyQuaternion(Q).add(ce);
        for (const g of P) { loc(g.o, g.b.pos); g.b.quat.copy(Q); }
        for (const s of [1, -1]) for (const k of ['A', 'P']) { const x = pd[k + s]; loc(V(s * W, 0, k === 'A' ? DF : DB), x.p); x.planted = pl[s] && st !== 'peek' && !(ang && (k === 'P' || s !== ang.s || roll === 0)) && (k === 'P' || (ant && !(z && st === 'lunge'))) && Math.abs(pitch) < 0.01 | 0 ? true : pl[s] && k === 'P' && pitch < 0 && z && z.i < 3 && z.i > 1; }
        // ---- the man: pelvis sunk in the seat, thighs run into the front legs, forearms into the armrests
        const add = (e) => E(e.yaw + yaw, e.lx + pitch, e.lz + roll), X = { root: loc(V(0, HS + 0.1, -0.15)), p: E(yaw, pitch - 0.05, roll), c: add(cu), n: null, h: st === 'lunge' || st === 'lunge2' ? E(h.yaw, h.lx, h.lz) : E(h.yaw + yaw, h.lx + pitch * 0.5, h.lz), shrug: { 1: 0.16, [-1]: 0.16 }, arm: {}, feet: {} };
        corpo(B, X);
        if (z) { const T = z.T, due = st === 'lunge2', w = z.K([0, 0, 0, 0, 1, 1, 0]); if (w > 0) { const t = due ? V(T.x - 0.02, T.y - 0.14 + 0.05 * z.h, T.z - 0.56 + 0.1 * z.h) : V(T.x, T.y - 0.07 - 0.07 * z.h, T.z - 0.36 + 0.09 * z.h); t.add(z.trema(1, due ? 0.4 : 1)); const d = t.sub(B.face(V())).multiplyScalar(w); [0.12, 0.28, 0.45, 0.62, 0.78].forEach((q, i) => B.Pw[SPINA[i]].addScaledVector(d, q)); B.Pw[N1].addScaledVector(d, 0.88); B.Pw[N2].addScaledVector(d, 0.95); B.Pw[TESTA].add(d); for (const s of [1, -1]) for (const nn of ['clavicle', 'upperarm01']) B.Pw[BI[nn + (s > 0 ? '.L' : '.R')]].addScaledVector(d, 0.76); mandibola(B); } }
        for (const s of [1, -1]) {
          const kn = loc(V(s * W, HS + 0.045, DF + 0.0)), hip = B.hipJ(s), fin = loc(V(s * W, HS + 0.045 - LT, DF)); B.ik('leg', s, fin, kn.clone().sub(hip).multiplyScalar(2));
          const w = loc(V(s * (W + 0.02), 0.745, 0.13)), ba = 0.12 * Math.max(0, Math.sin(c.t * 3.3 + s)); let p0 = w, o = { curl: [0.3, 0.55 - 0.4 * ba, 0.55 - 0.2 * ba, 0.6, 0.65], spread: 0.15, dir: V(0, -0.12, 1).applyQuaternion(Q), nrm: V(0, -1, -0.05).applyQuaternion(Q) };
          B.arm(s, p0, V(s * 1, 0.2, -0.9).applyQuaternion(Q), o);
        }
        void inc; void arti; c.face.copy(B.face());
      };
    },
    meta: { nome: 'La Sedia', descrizione: 'Un uomo seduto che è diventato la sedia: le tibie sono gambe di legno, gli avambracci braccioli. Avanza un angolo alla volta, come si sposta un armadio.', altezza: 1.45, posto: 'corridoio' },
  });
})();

// ================================================================== 7. PADRONE (rare): a face as tall as the corridor, asleep, carried along the floor by ordinary hands under a cloak of its own hair. It is never in a hurry
ABOMINI.padrone = (() => {
  const S = 0.5, SR = 0.7, KT = 6.1, NA = 8, K = [0.6, 1.0, 0.7, 1.15, 1.4, 0.7], K2 = [0.5, 0.9, 0.9, 1.0, 1.5, 0.7], H = tinta('#1c1715'), P0 = tinta('#6f685c');
  const CH = 1.505, OC = [0.0335, 1.634, 0.1315];
  const ruga = rughe(1.7), pF = outfit({ skin: '#6f685c', eyes: 'skin', socket: 0.35, age: 1, lips: 0.3, crown: 0, grime: 0, face: (s, ax) => ruga(s, ax) + 0.1 * noise(s.x * 190, 3) * noise(s.y * 210 + s.z * 90, 5) - 0.13 * ss(0.3, 0.55, Math.abs(noise(s.x * 620 + 40 * s.z, 7) * noise(s.y * 640, 8)) * 1.6) - 0.1 * ss(0.06, 0, Math.abs(noise(s.x * 150 + 2 * noise(s.y * 60, 4), 23) + noise(s.y * 170, 29))) * ss(0.06, 0.02, Math.abs(s.y - 1.6)) - (ax < 0.03 && Math.abs(s.y - 1.565) < 0.012 ? 0.12 * ss(0.3, 0.8, Math.abs(noise(s.x * 700, 31))) : 0), custom(s) {      // the flesh round the eye is painted as one soft hollow, out to where the cheek and the brow begin
    if (gola(s)) return BUIO; if (s.w[2] < 0.5 || s.z < 0.08) return null; const r = Math.hypot((Math.abs(s.x) - OC[0]) * 0.92, s.y - OC[1] + 0.001); if (r > 0.029) return null;
    const k = ss(0.029, 0.021, r); if (k < 1 && hash(s.px * 3.1 + s.py * 7.7) > k) return null; return P0(0.4 + 0.1 * ss(0.018, 0.028, r) - 0.1 * ss(0.3, 0.9, Math.sin(r * 2300 + 3 * noise(Math.atan2(s.y - OC[1], s.x) * 3, 6))) * ss(0.03, 0.016, r) + 0.09 * noise(s.x * 420, 11) * noise(s.y * 420, 12) * 2, s.px, s.py); } });
  const pA = outfit({ skin: '#67604f', top: '#2a2624', sleeve: 0.5, grime: 0, stain: 0.3 });
  const iride = (u, v, px, py) => { const r = v, n = noise(u * 60, 3) * 0.5 + noise(u * 23 + r * 9, 5) * 0.5; if (r < 0.085) return BUIO; if (r < 0.25) { const k = 0.3 + 0.5 * n * ss(0.07, 0.2, r) + 0.2 * ss(0.12, 0.2, r) - 0.6 * ss(0.215, 0.25, r); return [lerp(20, 118, clamp(k)) | 0, lerp(18, 116, clamp(k)) | 0, lerp(16, 92, clamp(k)) | 0]; } const k = 1 - 0.55 * ss(0.3, 0.75, r) - 0.1 * ss(0.3, 0.6, Math.abs(noise(u * 40 + 3 * noise(r * 9, 2), 9))); return [(150 * k) | 0, (142 * k) | 0, (118 * k) | 0]; };
  return mostro({
    fps: 12, speed: 0.26, runSpeed: 0.7, S, SR, K, K2, sets: 3, heavy: true,
    build(ctx) {
      const Vo = makeBody(ctx.rig, { paint: pF, head: KT, cieco: true, testaGrande: true, jaw: { open: 0.95 }, sculpt(p, i, f) { volto(0.9)(p, i, f); F.jaw(p, f, 0.06); const r = Math.hypot(Math.abs(p.x) - OC[0], p.y - OC[1]); if (p.z > 0.09 && r < 0.0175) p.z = Math.min(p.z, 0.118 + 0.02 * ss(0.0135, 0.0175, r)); }, keep: (i, cls) => cls === 2, cap: [14, 11, 10] });
      const arms = []; for (let n = 0; n < NA; n++) { const s = n % 2 ? -1 : 1, B = makeBody(ctx.rig, { paint: pA, arm: [1.12, 1.16], hand: 1.25, finger: 1.15, thin: { arm: 0.9 }, keep: (i, cls, sd) => (cls === 3 || cls === 4) && sd === s, noCap: true }); arms.push({ s, B, riga: n >> 1, c: presa(ctx, 'hand' + n, s, 'hand') }); }
      const occhi = [1, -1].map((s) => ({ s, G: makeGrid(ctx.rig, 7, 12, 96, 64, iride), L: [1, -1].map((v) => ({ v, G: makeGrid(ctx.rig, 5, 10, 48, 32, (u, w, px, py) => P0(0.38 - 0.14 * Math.abs(Math.sin(w * 15)) - 0.3 * ss(0.82, 1, w) + 0.08 * noise(u * 30 + w * 20, 4), px, py)) })) }));
      const RH = 13, NH = 22, G = makeGrid(ctx.rig, RH, NH, 176, 128, (u, v, px, py) => H(0.34 + 0.3 * Math.sin(u * 150 + 5 * noise(u * 9 + v * 2, 3)) + 0.2 * noise(u * 70, 5) + 0.3 * Math.exp(-(((v - 0.16) / 0.06) ** 2)) - 0.15 * v, px, py)), lag = makeChain(4, 0.35, { grav: 0.05, damp: 0.6 });
      const HB0 = Vo.N[TESTA].clone(), Q = new THREE.Quaternion(), pos = V(), q = V(), T0 = V(), mq = new THREE.Quaternion(), w1 = V(), cam = V();
      const pt = (x, y, z, out = V()) => out.set((x - HB0.x) * KT, (y - HB0.y) * KT, (z - HB0.z) * KT).applyQuaternion(Q).add(pos);
      return (c) => {
        const st = c.st, ts = c.ts, L = LOCO[st], run = st === 'run', s0 = run ? SR : S, u = clamp(ts / 2.8), br = Math.sin(c.t * TAU / 5), f0 = L ? TAU * c.d / s0 : 0; let z = null, yaw = 0, chin = 0.46 + 0.012 * br, off = V(0, 0, -0.05), h = E(0.03 * Math.sin(c.t * 0.3), 0.06 + 0.012 * br, 0.03 * Math.sin(c.t * 0.23)), ap = [0, 0], dl = 0, labbro = 0, fuori = 0; const sguardo = cam.copy(c.target || tv.set(0, 1.5, 1.25)); Vo.m.jaw = 0.02;
        if (L) { chin += 0.02 * Math.cos(f0 * 2); h.lz += 0.045 * Math.sin(f0); off.x = 0.03 * Math.sin(f0); c.P(giro(s0, run ? 0.7 : 0.26), 'breath'); if (run) { ap = [1, 1]; h.lx += 0.08; } }
        if (st === 'idle') { c.P(5, 'breath'); const k = fr(c.t / 9); ap[1] = 0.16 * ss(0.6, 0.64, k) * ss(0.8, 0.74, k); }      // once in a while one lid lifts by a finger
        if (st === 'turn') yaw = PI * (1 - ss(0.05, 0.95, u));
        if (st === 'unfold') { const k = ss(0.1, 0.95, u); chin = lerp(0.03, chin, ss(0.15, 0.85, u)); h.lx += 0.75 * (1 - k); c.E(0.2, 'breath'); c.E(1.6, 'cloth'); }      // a heap of hair, and then the heap looks up
        if (st === 'reveal') { ap = [ss(1.1, 2.0, ts), ss(0.5, 1.5, ts)]; h.lz += 0.1 * ss(0.3, 1.6, ts); c.E(0.3, 'breath'); }
        if (st === 'peek') { const e = ss(0, 1.5, ts); off.set(c.door.hw + 0.52 - 0.3 * e, 0, -0.85); ap = [0, ss(0.9, 1.5, ts)]; chin = 0.6; h.lz += 0.05; }
        const due = st === 'lunge2', rs = off.clone();
        if (st === 'lunge' || due) {
          z = fasi(c, due ? K2 : K, { lento: true }); const T = z.T;
          // lunge: comes up without a sound until there is nothing but skin. Then the skin has a lid, and the lid lifts. lunge2: two of its hands take hold of its own lip and pull it down; out of the dark come two more
          h = due ? z.K([h, E(0, 0.02, 0), E(0, -0.08, 0.05), E(0, -0.08, 0.06), E(0, -0.1, 0), E(0, -0.14, 0), h]) : z.K([h, E(0, 0.1, 0), E(0.05, 0.02, 0.12), E(0.05, 0.02, 0.14), E(0.04, 0, 0.05), E(0, -0.02, -0.03), h]);
          const e0 = { p: V(off.x, chin, off.z) }, fin = (x, y, zz, d, b) => { qE(h, Q); pos.set(0, 0, 0); const r = pt(x, y, zz); return V(T.x - r.x + b, T.y - r.y, T.z - d - r.z); };
          const casa = V(off.x, chin + (HB0.y - CH) * KT, off.z - 0.06 * KT + 0.0), a1 = due ? fin(0, 1.548, 0.15, 0.62, 0) : fin(-OC[0], OC[1], 0.146, 0.44, 0), a2 = due ? fin(0, 1.545, 0.15, 0.46, 0) : fin(-OC[0], OC[1], 0.146, 0.34, 0);
          pos.copy(z.K([casa, casa.clone().add(V(0, 0.03, -0.03)), casa.clone().add(V(0, -0.05, -0.1)), casa.clone().add(V(0, -0.05, -0.1)), a1, a2, casa.clone().add(V(0, -0.1, -0.35))])); void e0; dl = pos.z - casa.z; rs.copy(off); pos.y += 0.008 * Math.sin(c.t * 2.1) * z.vivo;
          ap = due ? z.K([[0, 0], [0.1, 0.1], [0.45, 0.45], [0.5, 0.5], [0.8, 0.8], [1, 1], [0, 0]]) : [z.K([0, 0, 0.12, 0, 0, 0.3, 0]), z.i === 4 ? ss(0.25, 0.62, z.h) : z.i === 5 ? 1 - ss(0, 0.35, z.f) : z.K([0, 0, 0.12, 0, 0, 1, 0])]; labbro = due ? z.K([0, 0.15, 1, 1, 1, 1, 0]) : 0; fuori = due ? z.K([0, 0, 0, 0, 0.45, 1, 0]) : 0; Vo.m.jaw = due ? z.K([0.02, 0.02, 0.05, 0.12, 0.85, 1, 0.02]) : z.K([0.02, 0.02, 0.05, 0.02, 0.02, 0.05, 0.02]);
          c.E(z.b[1] + 0.1, 'breath'); if (due) { c.E(z.b[3] + 0.1, 'crack'); c.E(z.b[3] + 0.6, 'crack'); c.E(z.b[4] + 0.4, 'hand', { side: 1 }); } else c.E(z.b[4] + 0.3 * z.t[4], 'breath');
        }
        qE(E(h.yaw + yaw, h.lx, h.lz), Q); if (!z) { pos.set(0, chin + (HB0.y - CH) * KT, -0.06 * KT); ry(pos, yaw); pos.add(off); } testaSciolta(Vo, pos, Q);
        // ---- eyes: real balls behind real lids
        for (const O of occhi) {
          const ce = pt(O.s * OC[0], OC[1], OC[2] - 0.0026, w1).clone(), R = 0.0168 * KT, a = clamp(ap[O.s > 0 ? 0 : 1]), d = q.copy(sguardo).sub(ce).applyQuaternion(mq.copy(Q).invert()).normalize(); const yw = clamp(Math.atan2(d.x, d.z), -0.5, 0.5), pc = clamp(Math.asin(clamp(d.y, -1, 1)), -0.16, 0.2); mq.setFromEuler(eu.set(-pc, yw, 0, 'YXZ')).premultiply(Q);
          for (let i = 0; i < 7; i++) for (let j = 0; j <= 12; j++) { const th = (i / 6) * 1.6, ph = -(j / 12) * TAU; q.set(Math.sin(th) * Math.cos(ph), Math.sin(th) * Math.sin(ph), Math.cos(th)).multiplyScalar(R * (1 + 0.05 * Math.exp(-((th / 0.4) ** 2)))).applyQuaternion(mq).add(ce); O.G.set(i, j, q.x, q.y, q.z); }
          for (const l of O.L) { const bordo = l.v > 0 ? lerp(-0.2, 0.5, a) : lerp(-0.18, -0.42, a); for (let i = 0; i < 5; i++) for (let j = 0; j <= 10; j++) { const az = ((j / 10) - 0.5) * 2.9 * -l.v, el = lerp(l.v * 1.5, bordo, i / 4) * (1 - 0.0 * az), r = R * (1.075 + 0.02 * (i === 4 ? 1 : 0)), y2 = Math.sin(el), c2 = Math.cos(el); q.set(Math.sin(az) * c2, y2, Math.cos(az) * c2).multiplyScalar(r).applyQuaternion(Q).add(ce); l.G.set(i, j, q.x, q.y, q.z); } }
        }
        // ---- hands on the floor, rows rippling from back to front
        arms.forEach((A, n) => {
          const s = A.s, r = A.riga, x0 = s * [0.34, 0.5, 0.52, 0.34][r], z0 = [0.3, 0.06, -0.3, -0.58][r], cy = cyc(c.d, s0, r * 0.22 + (s > 0 ? 0 : 0.5), 0.66), sw = L && !cy.st ? Math.sin(PI * cy.u) : 0; let g = yaw, l = sw * 0.07, pl = !L || cy.st, dz = L ? cy.z : 0;
          if (st === 'turn') { const p3 = passoGiro(u, 0.03 + 0.02 * r, 0.85 + 0.03 * r, 5); g = p3.g; l = 0.07 * p3.l; pl = p3.l === 0; }
          const ho = ry(V(x0, 0.035 + l, z0 + dz), g).add(rs), ba = pt(s * [0.045, 0.06, 0.06, 0.045][r], 1.535, [0.09, 0.06, 0.02, -0.01][r], V()); let dir = ry(V(s * 0.25, -0.05 - sw * 0.3, 1), g), nrm = V(0, -1, 0), curl = 0.06 + 0.25 * sw, pole = ry(V(s * 1, 0.7, -0.3), g);
          if (z) {      // the steps of the approach, hand by hand
            const a0 = z.b[3] + 0.06 + 0.11 * ((n * 3) % NA) , m = clamp((ts - a0) / 0.3), e0 = z.b[5] + 0.03 * n, m2 = clamp((ts - e0) / 0.28), fine = (due ? 0.5 : 0.62); ho.z += fine * (ss(0, 1, m) - ss(0, 1, m2)); const k = m > 0 && m < 1 ? m : m2 > 0 && m2 < 1 ? m2 : 0; if (k) { ho.y += 0.07 * Math.sin(PI * k); pl = false; }
            if (due && r === 0) { const lb = pt(s * 0.019, 1.553 - 0.021 * Vo.m.jaw * 1.9, 0.148 - 0.008 * Vo.m.jaw, V()), e = clamp(labbro - (s < 0 ? 0.1 * (1 - labbro) : 0)); ho.lerp(lb.add(V(s * 0.02, -0.13, 0.04)), e); ho.z += 0.2 * Math.sin(PI * e); if (e > 0) pl = false; dir.lerp(V(-s * 0.15, 1, -0.15), e); nrm.lerp(V(0, 0.1, -1), e); curl = lerp(curl, 0.35, e); pole.lerp(V(s * 1, -0.5, 0.5), e); }
            if (due && r === 3 && z.i >= 2 && z.i <= 5) { const bo = pt(s * 0.012, 1.548, 0.05, V()); ba.copy(bo); const T = z.T, a3 = pt(s * 0.008, 1.552, 0.1, V()), a4 = V(T.x + s * (0.1 - 0.03 * z.h), T.y - 0.1 + 0.05 * (s > 0 ? z.h : 0.3) + 0.015 * Math.sin(c.t * 1.9 + s), T.z - 0.33 + (s > 0 ? 0.06 : 0) * z.h); ho.copy(a3).lerp(a4, ss(s > 0 ? 0.15 : 0.35, s > 0 ? 0.9 : 1, fuori)); pl = false; dir = V(-s * 0.15, 0.25 + 0.5 * z.h, 1); nrm = V(0, -1, 0.4); curl = 0.5 - 0.35 * fuori + 0.08 * Math.sin(c.t * 2.6 + s); pole = V(s, -0.6, -0.3); }
          }
          A.B.looseArm(s, ba, ho, pole, { dir, nrm, curl, spread: 0.7 }); A.c.p.copy(ho); A.c.planted = pl && st !== 'peek' && ho.distanceTo(ba) < A.B.armLen * 0.995;
        });
        // ---- the hair: over the skull, then down to the floor like a cloak
        const ce2 = pt(0, 1.655, 0.045, V()), LG = lag.step(ce2.clone());
        for (let j = 0; j <= NH; j++) {
          const an = lerp(-2.42, 2.42, j / NH) + PI, sx = Math.sin(an), sz = Math.cos(an), ci = 1 + 0.05 * Math.sin(j * 2.7) + 0.03 * Math.sin(j * 5.1);
          const tem = pt(sx * 0.095 * ci, 1.63, 0.045 + sz * 0.114 * ci + 0.0, V()), gr = tv.set(sx * 0.66 * ci, 0.01 + 0.012 * (j % 3), sz * 0.62 * ci - 0.1); ry(gr, st === 'turn' ? yaw : 0); const gx = gr.x + rs.x + (L ? 0 : 0) + (z ? pos.x * 0 : 0), gy = gr.y, gz = gr.z + rs.z + dl * 0.85;
          for (let i = 0; i < RH; i++) { if (i < 6) { const ph = lerp(0.05, 1.45, i / 5); pt(Math.sin(ph) ** 0.8 * sx * 0.095 * ci, 1.655 + Math.cos(ph) * 0.124, 0.045 + Math.sin(ph) ** 0.8 * sz * 0.114 * ci + 0.03 * Math.cos(ph), q); } else { const v = (i - 5) / (RH - 6), o = Math.sin(v * 9 + j * 1.3) * 0.018; q.set(lerp(tem.x, gx, v ** 0.8), lerp(tem.y, gy, v), lerp(tem.z, gz, v ** 0.8)); const k = Math.sin(v * PI) * 0.4; q.x += (LG[2].x - ce2.x) * k + sx * o; q.z += (LG[2].z - ce2.z) * k + sz * o; } if (st === 'peek') q.x = Math.max(q.x, c.door.hw - 0.14 + 0.0 * i); G.set(i, j, q.x, Math.max(0.01, q.y), q.z); }
        }
        void T0; void cam; c.face.copy(z ? (due ? pt(0, 1.55, 0.15, q) : pt(-OC[0], OC[1], 0.145, q)) : pt(0, 1.61, 0.15, q));
      };
    },
    meta: { rara: true, nome: 'Il Padrone', descrizione: 'Una faccia alta quanto il corridoio, addormentata, portata a spasso da mani normali sotto un mantello dei suoi capelli. Non ha mai fretta. Quando apre un occhio, è già arrivata.', altezza: 2.05, posto: 'corridoio' },
  });
})();
