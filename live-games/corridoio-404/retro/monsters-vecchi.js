// The eleven aberrations of round 1, rebuilt on real anatomy (same ids, same rule broken, new bodies and gaits).
import * as THREE from '../vendor/three.module.js';
import { V, clamp, ss, lerp, fr, noise, hash, TAU, cyc, makeGrid, makeChain, makeBody, makeDrape, ramp, tone, MARK, BI } from './monsters-rig.js';
import { outfit, F, bipedDef, gaitPose, pinPose, scare, scareLen, snap, makeNeck, makeHair, makeTeeth, makeSkirt, contact, GAIT } from './monsters-anim.js';

export const OLD = {};
// a mouth that opens under the skin / the cloth: the lips part and the hollow deepens a little
const OPEN = (p) => { const d = Math.hypot(p.x * 1.2, (p.y - 1.553) * 0.8); if (p.z > 0.05 && d < 0.05) { const a = ss(0.05, 0.012, d); p.y += Math.sign(p.y - 1.553) * 0.016 * a; p.z -= 0.014 * a; } };
const Q1 = new THREE.Quaternion(), PI = Math.PI, LOCO = { walk: 1, approach: 1, run: 1, retreat: 1 };
const ry = (v, yaw) => { const c = Math.cos(yaw), s = Math.sin(yaw), x = v.x * c + v.z * s; v.z = -v.x * s + v.z * c; v.x = x; return v; };
const qB = (x, y, z) => new THREE.Quaternion().setFromRotationMatrix(new THREE.Matrix4().makeBasis(x, y, z));
const qHead = (up, fwd, roll = 0) => { const y = up.clone().normalize(), x = new THREE.Vector3().crossVectors(y, fwd).normalize(), z = new THREE.Vector3().crossVectors(x, y); const q = qB(x, y, z); return roll ? q.multiply(new THREE.Quaternion().setFromAxisAngle(V(0, 0, 1), roll)) : q; };
// timeline of a custom scare: anticipation, attack, hold, follow-through (+ the shared events)
const beat = (c, K) => { const t1 = K.ant, t2 = t1 + K.atk, t3 = t2 + K.hold, ts = c.ts; c.E(t1, 'attack'); c.E(t2, 'hold'); c.E(0.02, 'breath'); const hold = ts >= t1 && ts < t3; return { an: ss(0, K.ant, ts), k: snap((ts - t1) / K.atk), hold, f: ss(t3, t3 + K.fol, ts), t1, t2, t3, shk: hold ? V(noise(c.t * 31, 1) * 0.011, noise(c.t * 29, 2) * 0.011, noise(c.t * 27, 3) * 0.006) : V() }; };
const len = (K) => +(K.ant + K.atk + K.hold + K.fol).toFixed(2);

OLD.lungo = { ...bipedDef({
  fps: 8, speed: 0.6, runSpeed: 2.2,
  cfg: { leg: [1.5, 1.6], arm: [1.55, 1.75], torso: 1.15, neck: 1.9, hand: 1.3, finger: 1.35, shoulders: 0.9, thin: { arm: 0.72, leg: 0.74, torso: 0.84, neck: 0.8 }, jaw: { open: 0.5, gape: 0.045 },
    sculpt(p, i, f) { F.long(p, f, 0.42); F.cheeks(p, f, 0.012); F.eyes(p, f, 0.009); F.brow(p, f, 0.006); },
    paint: outfit({ skin: '#5d6058', crown: 0.5, top: '#25252a', bottom: '#202024', sleeve: 0.76, hem: 0.34, eyes: 'pin', socket: 0.5, lips: 0.2, buttons: true, collar: true, loose: 0.7 }) },
  G: { S: 1.9, beta: [0.68, 0.68], lift: 0.42, bob: 0.05, sway: 0.07, yawA: 0.2, rollA: 0.08, lean: 0.34, armA: 0.14, armDrop: 0.97, armZ: 0.14, hdP: -0.2, nkP: 0.2, width: 0.09, toe: 0.05, hipK: 0.93, curl: 0.15 },
  extras(ctx, B) { const sk = makeSkirt(ctx.rig, B, { top: 0.1, hem: 0.52, hex: '#25252a', rag: 0.1, flare: 0.1, rx: 0.15, rz: 0.112, zc: 0.1, open: 1 }), te = makeTeeth(ctx.rig, B, { n: 13, len: [0.022, 0.02] }); return () => { sk(); te(); }; },
  ov(c, st, ov) { ov.hd[2] += 0.7; ov.nk[2] += 0.3; if (LOCO[st]) { ov.hd[1] += 0.25 * Math.sin(c.d * TAU / 1.9); c.P(1.58, 'crack', {}, 0.4); } },
  K: { scare: { lunge: ['rush', { ant: 1.0, roll: 0.7, pole: [0.8, -0.4, -1] }], lunge2: ['hands', { pole: [0.8, -0.3, -1] }] } },
}), meta: { nome: 'Il Lungo', descrizione: 'Troppo alto per il corridoio: testa piegata contro il soffitto, braccia fino alle ginocchia, passo da trampoliere.', altezza: 2.45, posto: 'corridoio' } };

OLD.senzavolto = { ...bipedDef({
  fps: 10, speed: 0.5, runSpeed: 1.8,
  cfg: { arm: [1.18, 1.25], neck: 1.3, hand: 1.1, finger: 1.25, head: 1.06, thin: { arm: 0.84, leg: 0.9, neck: 0.85, torso: 0.94 }, jaw: { open: 0.12 },
    sculpt(p, i, f) { F.faceless(p, f, 1); F.eyes(p, f, 0.034, 0.04); if (f.hw > 0.5) { F.bulge(p, 0, 1.558, 0.15, 0.042, 0, -0.006, -0.03); F.both(p, 0.055, 1.585, 0.12, 0.04, -0.006, 0, -0.012); } },
    paint: outfit({ skin: '#8a8478', top: '#26272b', bottom: '#212124', eyes: 'skin', mouth: 'skin', lips: 0, socket: 0.3, age: 0, lapel: true, tie: '#1a1214', hair: null, shoes: '#121012', neckline: 1.455,
      face(s, ax) { const dm = Math.hypot(ax * 1.15, (s.y - 1.55) * 0.68), de = Math.hypot(ax - MARK.eye.x, (s.y - 1.632) * 1.1), st = Math.sin(Math.atan2(s.y - 1.556, s.x) * 13) * ss(0.075, 0.03, dm); return -0.95 * ss(0.036, 0.02, dm) - 0.62 * ss(0.027, 0.006, de) + 0.1 * st * ss(0.018, 0.032, dm) + 0.06; } }) },
  G: { S: 0.95, lift: 0.05, armA: 0.02, sway: 0.045, yawA: 0.05, bob: 0.012, lean: 0.05, nkP: 0.12, hdP: -0.05 },
  extras(ctx, B) { B.addMorph('urlo', (p, i, f) => { if (f.hw < 0.5) return false; OPEN(p); if (p.y < 1.545 && p.z > 0.05) p.y -= 0.035 * ss(1.55, 1.52, p.y); F.eyes(p, f, 0.014, 0.03); }); return (c, B2, st) => { B.m.urlo = clamp(B.m.jaw + (st === 'lunge' || st === 'lunge2' ? 0 : 0.25 + 0.25 * Math.sin(c.t * 1.7))); }; },
  // he cannot see: the hands search the air ahead of him, one after the other
  ov(c, st, ov, api) {
    if (st === 'peek' || st === 'unfold' || st === 'turn' || st === 'retreat') return;
    const B = api.B, w = LOCO[st] ? 1 : 0.75, yb = ov.yaw || 0; if (LOCO[st]) { ov.hd[2] += 0.35 * Math.sin(c.t * 0.9); ov.hd[1] += 0.3 * noise(c.t * 0.6, 4); }
    for (const s of [1, -1]) { const a = c.t * 1.3 + (s > 0 ? 0 : 2.2), y = B.hip + B.shY - (s > 0 ? 0.02 : 0.3) + 0.1 * Math.sin(a * 1.4); ov.arm[s] = { p: V(s * (0.14 + 0.12 * Math.sin(a)), y, (0.42 + 0.1 * Math.cos(a * 0.8)) * w), pole: V(s * 0.8, -0.7, -0.2), o: { dir: V(-s * 0.15 + 0.2 * Math.cos(a), 0.35 + 0.3 * Math.sin(a * 1.4), 1), nrm: V(0, -1, 0.35), curl: [0.1, 0.14 + 0.12 * Math.sin(c.t * 5), 0.14 + 0.12 * Math.sin(c.t * 5 - 0.7), 0.14 + 0.12 * Math.sin(c.t * 5 - 1.4), 0.2], spread: 0.9 } }; }
  },
  K: { scare: { lunge: ['hands', {}], lunge2: ['side', {}] } },
}),
// signature: the stride skips frames - it holds a pose, then is suddenly a quarter of a step further on
warp: (D) => Math.floor(D / 0.19 + 1e-6) * 0.19,
meta: { nome: 'Il Senzavolto', descrizione: 'Un uomo in giacca. Dove dovrebbe esserci la faccia la pelle è tirata sopra orbite e bocca, e qualcosa sotto urla. Ti cerca a tentoni, a scatti.', altezza: 1.85, posto: 'porta' } };

OLD.piegato = (() => {
  const KL = { ant: 0.9, atk: 0.32, hold: 1.1, fol: 1.0 }, KL2 = { ant: 1.2, atk: 0.3, hold: 1.0, fol: 0.9 };
  const pinBack = (B, face, bend, o = {}) => {
    for (let x = 2.7; x > 0.2; x -= 0.1) { const rest = Math.max(0, bend - x); B.torso({ root: V(), yaw: PI, pitch: -x * 0.2, sp: [-x * 0.8, 0, 0], nk: [-rest * 0.45, 0, (o.hr || 0) * 0.2], hd: [-rest * 0.55, o.hy || 0, (o.hr || 0) * 0.8], pin: face }); if (B.Pw[0].y <= B.hip * 0.96) break; }
    const r = B.Pw[0];
    for (const s of [1, -1]) {
      B.leg(s, { ball: ry(V(s * 0.16, 0, s > 0 ? 0.12 : -0.22), PI).add(V(r.x, 0, r.z)), yaw: PI + s * 0.3, pitch: 0, planted: true }, ry(V(s * 0.3, 0, 1), PI));
      const a = o.arm && o.arm[s]; if (a) B.arm(s, a.p, a.pole, a.o || {}); else B.arm(s, B.shoulder(s).add(V(-s * 0.08, -B.armLen * 0.9, 0.12)), V(-s * 0.5, 0, 1), { curl: 0.2 });
    }
  };
  const spec = {
    fps: 8, speed: 0.55, runSpeed: 1.6, no: ['turn'],
    cfg: { arm: [1.28, 1.32], neck: 1.3, hand: 1.15, thin: { arm: 0.85, leg: 0.9, torso: 0.92 }, jaw: { open: 0.85 },
      sculpt(p, i, f) { F.cheeks(p, f, 0.014); F.eyes(p, f, 0.01); F.chest(p, f, 0.035); F.belly(p, f, -0.03); F.long(p, f, 0.16); F.skull(p, f, 0.06); },
      paint: outfit({ skin: '#7d7466', top: '#415258', gown: 0.5, shoes: null, eyes: 'white', socket: 0.5, lips: 0.25, sleeve: 0.5, hair: '#2a2420', stain: 0.3, grime: 0.5, neckline: 1.42, vneck: 1 }) },
    jaw0: 0.45,
    G: { S: 0.8, beta: [0.66, 0.66], lift: 0.06, sway: 0.05, bob: 0.03, lean: 0, armA: 0, hipK: 0.9, width: 0.17, toe: 0.3, yawA: 0.1, spC: 0 },
    extras(ctx, B, G) {
      const X = ctx.x = { h: { 1: contact(ctx, 'handL', 1), [-1]: contact(ctx, 'handR', -1) }, base: 0.6 };
      gaitPose(B, G, 0, 0, { yaw: PI, sp: [-1.8, 0, 0] }); X.base = B.shoulder(1).z + 0.1;
      X.bent = (c, ov, fold, a) => {
        if (c.st === 'peek') { const e2 = ss(0.1, 1.1, c.ts); ov.at = V(c.door.hw + 0.3 - 0.5 * e2, 0, -0.85); ov.roll = 0; ov.sp = [0, 0, 0.12]; ov.nk = [0, 0, 0]; ov.hd = [0, 0, -0.5 * e2]; ov.y = 0; ov.arm = {}; }
        ov.yaw = PI; ov.sp[0] += -1.8 * fold; ov.nk[0] += -0.45 * fold; ov.hd[0] += -0.3 * fold; ov.hd[2] += 0.2 * Math.sin(c.t * 0.8);
        for (const s of [1, -1]) {
          const cy = cyc(c.d, G.S, s > 0 ? 0.3 : 0.8, 0.62), up = a && !cy.st ? 0.09 * Math.sin(PI * cy.u) : 0;
          X.h[s].p.set(-s * 0.2, up, X.base + (a ? cy.z : 0)); if (ov.at) X.h[s].p.add(ov.at); X.h[s].planted = fold >= 1 && (!a || cy.st);
          if (fold > 0.6) ov.arm[s] = { p: X.h[s].p.clone().add(V(0, 0.07 + (1 - fold) * 1.2, -0.03)), pole: V(-s * 0.7, 0.2, 0.8), o: { dir: V(0, -0.15, 1), nrm: V(0, -1, 0), curl: 0.12, spread: 0.7 } };
        }
      };
      const te = makeTeeth(ctx.rig, B, { n: 11, jag: 0.7 }); X.te = te;
      return null;
    },
    ov(c, st, ov, api) { api.ctx.x.bent(c, ov, 1, LOCO[st] ? 1 : 0); },
    states: {
      unfold(c, B, api, ov) { const u = c.ts / 2.6, f = 0.5 * snap(clamp((u - 0.15) / 0.3)) + 0.5 * snap(clamp((u - 0.55) / 0.3)); api.ctx.x.bent(c, ov, f, 0); c.E(0.4, 'crack'); c.E(1.45, 'crack'); c.E(2.2, 'hand', { side: 0 }); B.m.jaw = 0.45 * f; gaitPose(B, api.G, 0, 0, ov); },
      lunge(c, B, api) {
        const b = beat(c, KL), T = c.target, F1 = V(T.x, T.y - 0.05, T.z - 0.36), F0 = api.ctx.x.F0, face = F0.clone().add(V(0, -0.12 * b.an, -0.05 * b.an)).lerp(F1, b.k).add(b.shk).add(V(0, -0.02 * b.f, -0.1 * b.f));
        const arm = {}; for (const s of [1, -1]) if (b.k > 0.2) { const q = ss(0.2, 1, b.k); arm[s] = { p: V(T.x - s * 0.17, T.y + 0.12 + 0.5 * (1 - q) - 0.25 * b.f, T.z - 0.27 - 0.2 * (1 - q)), pole: V(-s, 0.3, 0.2), o: { curl: 0.1, spread: 1, dir: V(s * 0.1, -0.8, 0.5), nrm: V(0, 0.4, 1) } }; }
        B.m.jaw = 0.45 + 0.55 * b.k; c.E(b.t1 + 0.2, 'step', { side: 0, heavy: true }); c.E(b.t1 + 0.25, 'hand', { side: 0 }); c.E(0.3, 'crack');
        pinBack(B, face, lerp(2.5, 3.05, b.k), { arm, hr: (b.hold ? noise(c.t * 17, 5) * 0.06 : 0) + PI * ss(0.25, 0.9, b.f), hy: 0 });
      },
      lunge2(c, B, api) {
        const b = beat(c, KL2), T = c.target, td = 0.6, dr = snap((c.ts - td) / 0.25), F1 = V(T.x, T.y - 0.06, T.z - 0.35), Lp = V(T.x, 0.55, T.z - 0.5), F0 = api.ctx.x.F0;
        const face = F0.clone().lerp(Lp, dr).lerp(F1, b.k).add(b.shk).lerp(Lp, b.f), arm = {}, q = ss(b.t2 + 0.1, b.t2 + 0.45, c.ts) * (1 - b.f);
        for (const s of [1, -1]) if (q > 0) arm[s] = { p: V(T.x - s * 0.15, T.y - 0.18 - 0.3 * (1 - q), T.z - 0.24), pole: V(-s, -0.4, 0.3), o: { curl: 0.1, spread: 1, dir: V(s * 0.1, 0.8, 0.5), nrm: V(0, -0.4, 1) } };
        B.m.jaw = 0.45 + 0.55 * b.k; c.E(td, 'crack'); c.E(td + 0.15, 'step', { side: 0, heavy: true }); c.E(b.t2 + 0.3, 'hand', { side: 0 });
        pinBack(B, face, lerp(2.4, 2.9, b.k), { arm, hr: 0.5 * dr * (1 - b.k) - 0.35 * b.k });
      },
    },
  };
  const d = bipedDef(spec), build0 = d.build;
  d.build = (ctx) => { const pose = build0(ctx); return (c) => { if (!ctx.x.F0) ctx.x.F0 = V(0, 0.8, 0.7); pose(c); ctx.x.te(); if (c.st === 'idle') ctx.x.F0.copy(c.face); }; };
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = len(KL); d.durations.lunge2 = len(KL2);
  return { ...d, meta: { nome: 'Il Piegato', descrizione: 'Piegato all\'indietro fino a toccare terra con le mani: viene verso di te camminando al contrario, la faccia capovolta.', altezza: 1.1, posto: 'corridoio' } };
})();

OLD.doppio = (() => {
  const paint = outfit({ skin: '#7f766b', top: '#6f7378', bottom: '#3a3c44', stripes: 38, eyes: 'normal', iris: '#20262a', socket: 0.35, lips: 0.18, hair: '#3a2c22', shoes: '#1c1a19', buttons: true });
  // the second one: asleep, eyes sunk under closed lids, the jaw hanging
  const dorme = outfit({ skin: '#6b675f', top: '#6f7378', bottom: '#3a3c44', stripes: 38, eyes: 'skin', socket: 0.62, lips: 0.3, age: 1, hair: '#3a2c22', buttons: true,
    face: (s, ax) => { const y = 1.627 - 9 * (ax - 0.0335) ** 2 * -1, in2 = ss(0.02, 0.014, Math.abs(ax - 0.0335)); return -0.6 * in2 * ss(0.0032, 0.001, Math.abs(s.y - y)) + 0.14 * in2 * ss(0.009, 0.003, Math.abs(s.y - 1.637)); } });
  const face2 = (p, i, f) => { F.long(p, f, 0.16); F.eyes(p, f, 0.013, 0.036); F.cheeks(p, f, 0.02); };
  // the first one: a face put back on by someone who did not remember where things go
  const SLIDE = (p, f) => { if (f.hw < 0.5 || p.z < 0.05) return; const w = ss(0.05, 0.1, p.z), m = w * ss(0.075, 0.03, Math.hypot(p.x, (p.y - 1.556) * 1.1)), x0 = p.x; p.x += 0.02 * m; p.y += 0.34 * x0 * m; F.bulge(p, -0.0335, 1.634, 0.14, 0.06, -0.006, -0.03, 0.002); F.bulge(p, 0.0335, 1.634, 0.14, 0.05, 0.004, 0.012, 0); F.bulge(p, 0, 1.592, 0.16, 0.035, -0.012, 0, 0); };
  const face = (p, i, f) => { SLIDE(p, f); F.eyes(p, f, 0.006); F.cheeks(p, f, 0.013); F.jaw(p, f, 0.12); if (f.hw > 0.5 && !f.eye) F.both(p, 0.03, 1.562, 0.15, 0.03, 0.01, 0.007, -0.002); };
  const d = bipedDef({
    fps: 9, speed: 0.45, runSpeed: 1.5,
    cfg: { sculpt: face, paint, jaw: { open: 0.5, gape: 0.03 }, thin: { torso: 1.05 } },
    G: { S: 0.85, beta: [0.72, 0.56], off: [0, 0.42], lift: 0.07, sway: 0.07, rollA: 0.1, bob: 0.035, lean: 0.1, armA: 0.06, width: 0.13, yawA: 0.08 },
    K: { scare: { lunge: ['rush', {}], lunge2: ['side', { sd: -1 }] } },
    ov(c, st, ov) { ov.roll = (ov.roll || 0) + 0.1; ov.sp[2] += 0.12; ov.arm[1] = { add: V(0.1, 0.1, 0.05) }; },
    extras(ctx, A) {
      const teeth = makeTeeth(ctx.rig, A);
      const T2 = makeBody(ctx.rig, { sculpt: face2, paint: dorme, jaw: { open: 0.5, gape: 0.06 }, torso: 0.95, head: 0.96, arm: [1.1, 1.15], keep: (i, cls, side, p) => p.y > 1.03 || cls === 3 || cls === 4, cap: [40, 42, 46] }), te2 = makeTeeth(ctx.rig, T2);
      const q = new THREE.Quaternion(), e = new THREE.Euler();
      return (c, B, st) => { teeth();
        const sc = st === 'lunge' || st === 'lunge2', k = sc ? ss(1.25, 1.55, c.ts) * (1 - ss(2.3, 3, c.ts)) : 0, br = Math.sin(c.t * TAU / 3.4 - 1);
        q.copy(B.Qw[2]).multiply(new THREE.Quaternion().setFromEuler(e.set(-0.1 + 0.25 * k, -0.45 + 0.4 * k, -0.78 + 0.5 * k + 0.03 * br, 'YXZ')));
        const root = B.Pw[2].clone().add(V(0.03 + 0.03 * k, -0.2 + 0.08 * k, -0.02 + 0.05 * k).applyQuaternion(B.Qw[2]));
        T2.m.jaw = 0.42 + 0.04 * br + 0.5 * k;   // it never wakes up, not even in the scare
        const na = { root, q: q.slerp(Q1.setFromEuler(e.set(0.15, 0, -0.12, 'YXZ')), k), sp: [0.1, 0.5 * (1 - k), 0.5 * (1 - k)], nk: [0, 0.1, 0.25], hd: [-0.1 - 0.15 * k, 0.15 + 0.3 * noise(c.t * 0.5 - 0.44, 9) - 0.2 * k, 0.3 - 0.55 * k] };
        T2.torso(na); if (k > 0) T2.torso({ ...na, pin: T2.face().lerp(V(c.target.x + 0.15, c.target.y - 0.06 + 0.012 * noise(c.t * 23, 4), c.target.z - 0.47), k) });
        te2();
        T2.arm(-1, B.shoulder(-1).add(V(-0.02, 0.06, 0.07)), V(0.2, 0.5, -1), { curl: 0.6 });
        const hang = T2.shoulder(1).add(V(0.12, -T2.armLen * 0.9, 0.1 + 0.06 * Math.sin(c.t * 1.3)));
        if (k > 0) hang.lerp(V(c.target.x + 0.2, c.target.y - 0.12, c.target.z - 0.27), k);
        T2.arm(1, hang, V(0.6, -0.2, -0.6), { curl: 0.35 - 0.25 * k, spread: k });
      };
    },
  });
  return { ...d, sets: 2, meta: { nome: 'Il Doppio', descrizione: 'Due persone in un corpo solo: dal fianco del primo esce il busto del secondo, che ripete ogni suo gesto con un attimo di ritardo.', altezza: 1.8, posto: 'porta' } };
})();

OLD.bocca = { ...bipedDef({
  fps: 9, speed: 0.4, runSpeed: 1.5, cloth: true,
  cfg: { neck: 1.25, arm: [1.1, 1.15], thin: { arm: 0.8, neck: 0.85, torso: 0.9 }, jaw: { open: 0.55, gape: 0.13 },
    sculpt(p, i, f) { F.long(p, f, 0.3); F.eyes(p, f, 0.012); F.cheeks(p, f, 0.016); if (f.hw > 0.5 && f.inMouth) { p.z -= 0.03 * ss(0.15, 0.1, p.z); p.x *= 1.15; } },
    paint: outfit({ skin: '#7b766d', top: '#1f1c20', gown: 0.0, bottom: '#1f1c20', shoes: null, eyes: 'black', socket: 0.6, lips: 0.3, hair: '#0e0c0d', sleeve: 1.0, neckline: 1.44, grime: 0.5 }) },
  jaw0: 0.55,
  G: { S: 0.42, beta: [0.6, 0.6], lift: 0.015, bob: 0.003, sway: 0.008, yawA: 0.02, rollA: 0.01, lean: -0.03, armA: 0, armX: 0.03, width: 0.07, hdP: -0.28, heel: 0.3, curl: 0.1 },
  ov(c, st, ov, api) {
    const lk = ss(0.8, 0.86, fr(c.t / 5.2)) * ss(1, 0.95, fr(c.t / 5.2)); ov.hd[0] += 0.3 * lk; ov.hd[2] += 0.12 * Math.sin(c.t * 0.6); c.P(5.2, 'crack', {}, 0.8 * 5.2);
    api.B.m.jaw = 0.55 + 0.12 * Math.sin(c.t * 2.1) + 0.2 * lk;
  },
  K: { scare: { lunge: ['rush', { jaw: 1, roll: 0.25, dist: 0.3 }], lunge2: ['rise', { jaw: 1, dist: 0.3 }] } },
  extras(ctx, B) {
    const hair = makeHair(ctx.rig, B, 7, 0.5, '#0e0c0d', { arc: 2.0, w: 0.05 });
    const sk = makeSkirt(ctx.rig, B, { top: 0.17, hem: 0.012, hex: '#1f1c20', rag: 0.03, flare: 0.16, rows: 8 }), teeth = makeTeeth(ctx.rig, B, { n: 11, w: 0.03, len: [0.03, 0.026] });
    return () => { hair(); teeth(); sk(); };
  },
}), meta: { nome: 'La Bocca', descrizione: 'Una donna in nero che scivola senza rumore. La mandibola le pende fin sul petto e dentro è solo buio.', altezza: 1.8, posto: 'porta' } };

// ------------------------------------------------------------------ helpers for the bodies that are not bipeds
const CC = (hex) => ramp(hex)[1];
// generic wrapper: pose(c, api) per state, same metadata as bipedDef
const custom = (o) => { const S = o.S || 1, d = { idle: 3.4, walk: +(S / o.speed).toFixed(2), approach: +(S / o.speed).toFixed(2), retreat: +(S / o.speed).toFixed(2), run: +(S * (o.runS || 1.5) / o.runSpeed).toFixed(2), reveal: 1.6, peek: 0.9, unfold: 2.6, turn: 2.4, ...o.durations }; return { fps: 10, ...o, scare: o.scare || ['lunge', 'lunge2'], durations: d }; };

// ------------------------------------------------------------------ cucito: sewn together from the wrong parts. The head is not
// on the neck any more: the long left hand carries it by the hair like a lantern and looks around with it
OLD.cucito = (() => {
  const P0 = outfit({ skin: '#77705f', top: '#36413f', bottom: '#2c2a2b', shoes: '#191614', sleeve: 0.7, buttons: true, stain: 0.35, hem: 0.1 }), P1 = outfit({ skin: '#6a7068', top: '#4a453a', bottom: '#2c2a2b', sleeve: 0.34, loose: 0.8 }), P2 = outfit({ skin: '#7c6a5c', top: '#36413f', bottom: '#58503f', shoes: null, hem: 0.42, sleeve: 0.9 });
  const THREAD = [20, 15, 14], seam = (d, t, w = 0.004) => Math.abs(d) < w * 0.5 || (Math.abs(d) < w * 2.6 && fr(t) < 0.2);
  const paint = outfit({ custom(s) {
    const ax = Math.abs(s.x), w = s.w, arm = w[3] + w[4] > 0.5, leg = w[5] + w[6] > 0.5;
    if (!arm && !leg && w[2] < 0.5) { if (seam(s.x - 0.02 - 0.05 * Math.sin(s.y * 9), s.y * 42)) return THREAD; if (seam(s.y - 1.44 - 0.02 * s.x, s.x * 60)) return THREAD; }
    if (arm) { const t = ((ax - 0.177) * 0.686 + (1.417 - s.y) * 0.728) / 0.405; for (const q of s.x > 0 ? [0.02, 0.5, 1.0] : [0.06, 0.98]) if (seam((t - q) * 0.4, (s.z + s.x - s.y) * 50)) return THREAD; return (s.x > 0 ? P1 : P0)(s); }
    if (leg) { if (s.x < 0 && seam(s.y - 0.44, s.x * 60 + s.z * 60)) return THREAD; return (s.x < 0 ? P2 : P0)(s); }
    if (w[2] > 0.5 && s.z > 0.02) { const k = s.x * 0.8 + (s.y - 1.62) * 0.6; if (seam(k, (s.x - s.y) * 70, 0.003)) return THREAD; if (seam(s.y - 1.7 + s.x * 0.2, s.x * 70, 0.003)) return THREAD; }
    return null;
  }, skin: '#7f7769', top: '#36413f', bottom: '#2c2a2b', stain: 0.3, neckline: 1.43, eyes: 'normal', iris: '#3b3f38', socket: 0.5, age: 0.9, hair: '#1d1815' });
  paint.inflate = P0.inflate;
  const K1 = { ant: 0.95, atk: 0.3, hold: 1.1, fol: 0.9 }, K2 = { ant: 1.25, atk: 0.28, hold: 1.1, fol: 0.9 };
  const d = bipedDef({
    fps: 9, speed: 0.45, runSpeed: 1.5, more: ['lunge', 'lunge2'],
    cfg: { paint, hand: 1.12, bones: { 'upperarm01.L': [1.55, 0.95], 'lowerarm01.L': [1.6, 0.9], 'upperarm01.R': [0.9, 1.12], 'lowerarm01.R': [0.85, 1.1], 'lowerleg01.R': [0.97, 0.85], 'foot.L': [1.1, 1.1] }, keep: (i, cls, sd, p) => cls !== 2 && p.y < 1.5, cap: [58, 59, 52],
      sculpt(p, i, f) { F.hunch(p, f, 0.8); } },
    G: { S: 0.8, beta: [0.72, 0.5], off: [0, 0.44], lift: 0.06, sway: 0.075, rollA: 0.13, bob: 0.045, lean: 0.2, armA: 0.08, width: 0.12, drag: -1, yawA: 0.14 },
    K: { scare: {}, peek: { y: 1.25 } },
    extras(ctx, B) {
      const Hd = makeBody(ctx.rig, { paint, head: 1.12, jaw: { open: 0.75 }, keep: (i, cls, sd, p) => cls === 2 || (cls === 1 && p.y > 1.5), cap: [58, 59, 52], sculpt(p, i, f) { F.eyes(p, f, 0.008); F.cheeks(p, f, 0.014); F.brow(p, f, 0.006); if (p.x > 0.01) F.bulge(p, 0.05, 1.56, 0.11, 0.05, 0.004, -0.014, 0.004); } });
      const Hn = makeBody(ctx.rig, { paint, noPaint: true, hand: 1.25, finger: 1.15, keep: (i, cls, sd) => cls === 4 && sd === 1, cap: [58, 59, 52] });
      // the stump is closed: a sack of grey cloth, gathered and sewn round the wrist of the neck hand
      const RC = ramp('#5c5d55'), sacco = makeGrid(ctx.rig, 7, 14, 84, 40, (u, v, px, py) => (seam((v - 0.16) * 0.11, u * 22) || seam((v - 0.84) * 0.11, u * 15) ? THREAD : tone(RC, 0.55 + 0.24 * Math.sin(u * TAU * 11 + noise(u * 8, 2)) * (0.3 + v) - 0.25 * v + 0.1 * noise(u * 30 + v * 9, 5), px, py)));
      const te = makeTeeth(ctx.rig, Hd, { n: 9, jag: 0.9, hex: '#857a58' }), RH = ramp('#1d1815');
      const tuft = makeGrid(ctx.rig, 4, 7, 16, 24, (u, v, px, py) => tone(RH, 0.4 + 0.3 * Math.sin(u * 31) - 0.2 * v, px, py));
      const ch = makeChain(2, 0.245, { grav: 0.09, damp: 0.86 }), X = ctx.x = { Hd, hand: V(0.34, 1.5, 0.42), look: [0, 0, 0], head: V(), q: new THREE.Quaternion() };
      // the neck hand: fingers feeling the air where the face should be
      X.draw = (c, o = {}) => {
        const wrist = B.Pw[B.cfg.handBone || 15] && B.bonePos('wrist.L'), tip = B.handTip(1).lerp(wrist, 0.45), P = ch.step(tip);
        const up = o.up || P[0].clone().sub(P[1]).normalize(), pos = o.pos || P[0].clone().addScaledVector(up, -0.235), fwd = (o.to || V(c.target.x, c.target.y, c.target.z)).clone().sub(pos); fwd.y *= 0.4; fwd.normalize().applyAxisAngle(V(0, 1, 0), X.look[1]);
        const q = qHead(up, fwd, X.look[2]); Hd.headAt(pos.clone().add(V(0, -0.0, 0)), q); te(); X.head.copy(Hd.face());
        const top = Hd.headPoint(V(0, 0.155, 0.03)); tuft.tube([top, top.clone().lerp(tip, 0.5), tip, tip.clone().addScaledVector(up, 0.05)], (s, th) => 0.05 - 0.032 * s, V(-1, 0, 0));
        const nb = B.bonePos('neck01').lerp(B.bonePos('neck02'), 0.9), ud = V(0, 1, 0).applyQuaternion(B.Qw[6]), fd = V(0, 0, 1).applyQuaternion(B.Qw[6]);
        ud.applyAxisAngle(V(0, 0, 1), 0.25 * noise(c.t * 0.7, 31)).addScaledVector(fd, 0.18 + 0.15 * noise(c.t * 0.5, 33));
        sacco.tube([B.chest(V(0, 0.02, 0.005)), B.bonePos('neck01').addScaledVector(ud, 0.012), nb.clone().addScaledVector(ud, 0.005), nb.clone().addScaledVector(ud, 0.045)], (s, th) => lerp(0.1, 0.03, ss(0, 0.8, s)) * (1 + 0.07 * s * Math.sin(th * 11)) + 0.006 * ss(0.85, 1, s), V(1, 0, 0).applyQuaternion(B.Qw[5]));
        Hn.socket(1, nb, Hn.handQ(1, ud, fd), 'wrist'); Hn.fingers(1, [0.3, 0, 0, 0, 0].map((a, k) => 0.35 + 0.35 * Math.sin(c.t * 2.6 - k * 0.8) + (o.grab || 0)), 0.9);
        c.face.copy(X.head);
      };
      return (c, B, st) => { if (st !== 'lunge' && st !== 'lunge2') { Hd.m.jaw = X.jaw || 0; X.draw(c, {}); } };
    },
    ov(c, st, ov, api) {
      const X = api.ctx.x, sw = LOCO[st] ? 1 : 0, sc = Math.sin(c.t * 0.9), z = sw ? 0.5 : 0.36, e = st === 'reveal' ? ss(0, 0.9, c.ts) : 0, u = st === 'unfold' ? ss(0.5, 1, c.ts / 2.6) : 1, yb = ov.yaw || 0;
      X.jaw = 0.1 + 0.8 * e; X.look[1] = 0.75 * Math.sign(sc) * ss(0.1, 0.5, Math.abs(sc)) * (1 - e); X.look[2] = 0.2 * noise(c.t * 0.5, 9);
      const h = V(0.3 + 0.16 * sc * (1 - e), lerp(0.75, 1.72 + 0.05 * Math.sin(c.t * 1.9) + 0.06 * e, u), z + 0.12 * e); ry(h, yb); if (ov.at) h.add(V(ov.at.x - 0.05, 0, ov.at.z + 0.2));
      ov.arm[1] = { p: h, pole: ry(V(0.7, -0.5, -0.6), yb), o: { dir: ry(V(-0.2, 0.05, 1), yb), nrm: V(0, -1, 0), curl: 0.62 } };
      if (st === 'peek') { ov.arm[1].p.set(c.door.hw - 0.1 - 0.16 * ss(0.3, 1.1, c.ts), 1.72, c.door.z + 0.24); X.look[1] = 0; X.jaw = 0.25; }
      ov.sp[2] += 0.1; if (sw) c.P(2.4, 'crack', {}, 0.7);
    },
    states: {
      lunge(c, B, api) {   // the arm draws the head back, then punches it into your face while the body stays behind
        const X = api.ctx.x, b = beat(c, K1), T = c.target, h0 = V(0.34, 1.68, 0.3), hb = V(0.42, 1.9, 0.02), h1 = V(T.x + 0.01, T.y - 0.04, T.z - 0.5), p = h0.clone().lerp(hb, b.an).lerp(h1, b.k).add(b.shk).lerp(V(0.3, 1.45, T.z - 0.75), b.f);
        gaitPose(B, api.G, 0, 0, { pitch: 0.08 - 0.12 * b.an * (1 - b.k) + 0.42 * b.k * (1 - 0.5 * b.f), z: 0.3 * b.k, sp: [0, -0.35 * b.an * (1 - b.k) - 0.35 * b.k, 0.1], arm: { 1: { p: p.clone().add(V(0, 0.13, -0.12)), pole: V(0.8, 0.1, -0.5), o: { dir: V(-0.1, -0.35, 1), nrm: V(0, -1, -0.3), curl: 0.6 } } } });
        X.Hd.m.jaw = 0.1 + 0.9 * b.k * (1 - 0.6 * b.f); X.look[1] = 0; X.look[2] = 0.5 * b.an * (1 - b.k) + (b.hold && b.k > 0.9 ? 0.12 * noise(c.t * 15, 6) : 0); c.E(0.35, 'cloth'); c.E(b.t1 + 0.15, 'step', { side: 1, heavy: true });
        X.draw(c, b.k > 0.15 ? { pos: p.clone(), up: V(0.05, 1, -0.1), grab: 0.3 } : {});
      },
      lunge2(c, B, api) {  // it drops its own head; the head comes back up from below, upside down
        const X = api.ctx.x, b = beat(c, K2), T = c.target, td = 0.45, dr = snap(clamp((c.ts - td) / 0.25)), h0 = V(0.34, 1.68, 0.36), lo = V(0.1, 0.62, 0.7), h1 = V(T.x, T.y + 0.05, T.z - 0.47), p = h0.clone().lerp(lo, dr).lerp(h1, b.k).add(b.shk).lerp(lo, b.f);
        gaitPose(B, api.G, 0, 0, { pitch: 0.1 + 0.5 * dr, y: -0.12 * dr, z: 0.2 * b.k, sp: [0.25 * dr, -0.2, 0], arm: { 1: { p: p.clone().add(V(0.02, lerp(0.13, -0.24, dr), -0.1)), pole: V(0.9, 0.2, -0.4), o: { dir: V(-0.1, lerp(0, 0.9, dr), 0.7), nrm: V(0, lerp(-1, 0.3, dr), lerp(0, 0.9, dr)), curl: 0.5 } } } });
        X.Hd.m.jaw = 0.1 + 0.9 * b.k; X.look[1] = 0; X.look[2] = 0; c.E(td, 'crack'); c.E(td + 0.22, 'hand', { side: 1 });
        X.draw(c, dr > 0.1 ? { pos: p.clone(), up: V(0.25 * (1 - b.k) + 0.1 * (b.hold ? noise(c.t * 14, 6) : 0), lerp(1, -1, dr), 0.15), grab: 0.5 } : {});
      },
    },
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = len(K1); d.durations.lunge2 = len(K2);
  return { ...d, meta: { nome: 'Il Cucito', descrizione: 'Cucito con i pezzi sbagliati: la testa la porta in mano come una lanterna, e sul collo ha una mano che tasta l\'aria.', altezza: 1.85, posto: 'porta' } };
})();

// ------------------------------------------------------------------ mani: a body that hangs limp from six long arms and walks on their hands
OLD.mani = (() => {
  const K1 = { ant: 1.0, atk: 0.36, hold: 1.1, fol: 1.0 }, K2 = { ant: 1.3, atk: 0.3, hold: 1.0, fol: 0.9 };
  return { ...custom({
    fps: 10, speed: 0.55, runSpeed: 2.0, S: 0.72, heavy: false, states: ['idle', 'approach', 'walk', 'run', 'retreat', 'unfold', 'reveal', 'peek', 'lunge', 'lunge2'], durations: { lunge: len(K1), lunge2: len(K2) },
    build(ctx) {
      const paint = outfit({ skin: '#777063', top: '#39433f', gown: 0, sleeve: 0.46, eyes: 'white', socket: 0.6, age: 0.9, lips: 0.25, hair: '#15110f', stain: 0.35, neckline: 1.42 });
      const B = makeBody(ctx.rig, { paint, neck: 1.2, arm: [1.15, 1.2], thin: { torso: 0.9, arm: 0.8 }, jaw: { open: 0.8 }, keep: (i, cls, sd, p) => cls !== 5 && cls !== 6 && p.y > 0.93, cap: [20, 16, 16], sculpt(p, i, f) { F.long(p, f, 0.2); F.cheeks(p, f, 0.014); F.eyes(p, f, 0.008); F.hunch(p, f, 1); } });
      const sk = makeDrape(ctx.rig, 7, 14, 64, 56, (u, v, px, py) => tone(ramp('#39433f'), 0.5 + 0.2 * Math.sin(u * TAU * 7) * (0.3 + v) - 0.35 * v + 0.1 * noise(u * 40 + v * 13, 2), px, py)), lag = makeChain(4, 0.17, { grav: 0.07, damp: 0.78 });
      const hair = makeHair(ctx.rig, B, 6, 0.42, '#15110f', { arc: 1.9, w: 0.045 }), te = makeTeeth(ctx.rig, B, { n: 9 });
      // six arms: pairs at three heights on the back
      const A = []; for (let k = 0; k < 6; k++) { const s = k % 2 ? -1 : 1, r = k >> 1; A.push({ s, r, B: makeBody(ctx.rig, { paint, noPaint: true, arm: [3.3 + 0.2 * r, 3.7 - 0.2 * r], hand: 1.35, finger: 1.2, thin: { arm: 0.92 }, keep: (i, cls, sd) => (cls === 3 || cls === 4) && sd === s, noCap: true }), off: V(s * 0.1, [-0.02, -0.14, -0.27][r], -0.01), ph: (r % 2 ? 0.5 : 0) + (s > 0 ? 0 : 0.5) + r * 0.06, z0: [0.52, 0.02, -0.42][r], x0: [0.5, 0.62, 0.52][r], c: contact(ctx, 'hand' + k, s), p: V(), lift: 0 }); }
      const root = V(), sh = V(), q = V();
      const S1 = new Float32Array(3 * 4);
      return (c) => {
        const st = c.st, loco = LOCO[st], G = { S: st === 'run' ? 1.2 : 0.72, b: st === 'run' ? 0.5 : 0.68 }, br = Math.sin(c.t * TAU / 3.4), ph = TAU * c.d / G.S, hw = Math.min(0.66, c.room.hw - 0.1);
        let y = 0.98 + 0.02 * br, x = 0.02 * Math.sin(c.t * 0.8), z = 0, pitch = 0.5, hdp = 0.55, hdr = 0.35, hdy = 0.1 * noise(c.t * 0.4, 3), jaw = 0.15, face = null, sp = [0.15, 0, 0], yaw = 0, grab = 0, high = 0, k = 0;
        c.P(3.4, 'breath');
        if (loco) { y += 0.035 * Math.cos(2 * ph); x += 0.05 * Math.sin(ph); z = 0.03 * Math.sin(2 * ph); hdr = 0.35 + 0.18 * Math.sin(ph - 0.9); hdp = 0.6 + 0.12 * Math.sin(2 * ph - 0.8); sp[2] = 0.1 * Math.sin(ph - 0.5); yaw = 0.1 * Math.sin(ph); }
        let fold = 0;
        if (st === 'unfold') { const u = c.ts / 2.6; fold = 1 - (0.45 * snap(clamp((u - 0.15) / 0.3)) + 0.55 * snap(clamp((u - 0.55) / 0.35))); y = lerp(0.98, 0.42, fold); pitch = 0.5 + 0.5 * fold; c.E(0.4, 'hand', { side: 1 }); c.E(1.0, 'crack'); c.E(1.5, 'hand', { side: -1 }); c.E(1.9, 'crack'); }
        if (st === 'reveal') { const e = snap(clamp((c.ts - 0.35) / 0.2)); hdp = lerp(0.55, -0.55, e); hdr = lerp(0.35, -0.5, e); jaw = 0.15 + 0.6 * e; y += 0.1 * e; c.E(0.35, 'crack'); }
        if (st === 'peek') { const e = ss(0.2, 1, c.ts); x = c.door.hw + 0.34 - 0.24 * e; hdp = -0.3; hdr = 0.5 * e; z = -0.1; pitch = 0.45; }
        let b = null;
        if (st === 'lunge' || st === 'lunge2') {
          const T = c.target, two = st === 'lunge2'; b = beat(c, two ? K2 : K1); k = b.k; const F0 = V(0, 1.05, 0.32), F1 = V(T.x, T.y - 0.04, T.z - 0.36), up = two ? V(0, c.room.h + 0.1, 0.5) : V(0, 1.3, 0.1);
          const a = two ? ss(0.15, 0.75, c.ts) : b.an; face = F0.clone().lerp(up, a).lerp(F1, k).add(b.shk); if (b.f) face.lerp(two ? up : V(0, 1.2, 0.5), b.f);
          pitch = lerp(0.5, two ? 1.1 : -0.25, two ? a : a * (1 - k)) ; if (two) pitch = lerp(pitch, 0.5, k); else pitch = lerp(pitch, 0.35, k);
          hdp = lerp(two ? 0.3 : 0.6 - 0.8 * a, -pitch - 0.15, k); hdr = two ? -0.4 * k : 0.35 * (1 - k); jaw = 0.15 + 0.85 * k; grab = k * (1 - b.f); high = two ? a * (1 - grab) : 0;
          c.E(b.t1 + 0.12, 'hand', { side: 1 }); c.E(b.t1 + 0.2, 'hand', { side: -1 }); c.E(b.t1 + 0.28, 'hand', { side: 1 }); if (two) { c.E(0.2, 'hand', { side: 1 }); c.E(0.45, 'hand', { side: -1 }); }
        }
        root.set(x, y, z); B.m.jaw = jaw;
        B.torso({ root, yaw, pitch: pitch * 0.6, sp: [pitch * 0.4 + sp[0], sp[1], sp[2]], nk: [hdp * 0.5, 0, hdr * 0.5], hd: [hdp * 0.5, hdy, hdr * 0.5], pin: face || undefined });
        for (const s of [1, -1]) { B.shoulder(s, sh); q.set(sh.x + s * 0.05 + 0.03 * Math.sin(c.t * 1.1 + s), sh.y - B.armLen * 0.94, sh.z + 0.05 + 0.05 * Math.sin(ph - 1 + s)); B.arm(s, q, V(s * 0.4, 0, -1), { curl: 0.45 }); }
        const bx = B.Pw[0].x * 0.5;
        A.forEach((a, n) => {
          const cy = cyc(c.d, G.S, a.ph, G.b), sx = a.s * Math.min(hw, a.x0 * (1 - 0.35 * fold)); let lift = 0, pz = a.z0 * (1 - 0.5 * fold), planted = true;
          if (loco) { pz += cy.z; if (!cy.st) { lift = 0.24 * Math.sin(PI * cy.u); planted = false; } } else { const tap = ss(0.9, 1, fr(c.t / 2.9 + n * 0.37)); lift = 0.05 * Math.sin(tap * PI); planted = tap === 0 || tap === 1; }
          const T = V(sx + (st === 'peek' ? 0 : 0), 0.05 + lift, pz); let dir = V(a.s * 0.55, -0.12, 0.8 - a.r * 0.5), nrm = V(0, -1, 0), pole = V(a.s * 0.75, 1.5, -0.1 - 0.15 * a.r), curl = 0.12;
          if (st === 'peek' && a.s < 0) { T.set(c.door.hw + 0.02, [1.75, 1.3, 0.8][a.r], c.door.z + 0.02); dir = V(-1, 0.15, 0.2); nrm = V(0.1, 0, -1); pole = V(0.8, 0.5, -0.8); curl = 0.4; planted = false; } else if (st === 'peek') T.x = c.door.hw + 0.3;
          if (b) {
            const two = st === 'lunge2', t = c.target;
            if (two && high > 0) { T.lerp(V(a.s * hw, c.room.h - 0.25 - a.r * 0.35, a.z0), high); nrm = V(a.s, 0.2, 0); dir = V(0, 0.8, 0.5); pole = V(a.s * 0.2, -1, -0.3); planted = false; }
            if (!two && a.r === 0) T.lerp(V(a.s * 0.62, 1.75, 0.35), b.an * (1 - k));
            if (grab > 0 && a.r < 2) { const g = V(t.x + a.s * [0.17, 0.13][a.r], t.y + [0.29, -0.28][a.r], t.z - [0.33, 0.3][a.r]); T.lerp(g, clamp(grab * 1.15)); dir = a.r ? V(-a.s * 0.25, 1, 0.08) : V(-a.s * 0.5, -1, 0.08); nrm = V(-a.s * 0.15, 0, 1); pole = V(a.s * 1, [0.7, -0.5][a.r], -0.4); curl = 0.22 + 0.1 * noise(c.t * 12, n); planted = false; }
          }
          B.chest(a.off, sh); a.B.looseArm(a.s, sh, T, pole, { dir, nrm, curl, spread: 1 });
          a.c.p.copy(T); a.c.planted = planted;
        });
        te(); hair();
        // the gown hangs empty below the ribs
        const L = lag.step(B.local(V(0, 0.02, -0.01))); let m = 0; const w0 = B.Pw[0];
        for (const s of [1, -1]) { q.set(s * 0.1, 0.02, 0.04); B.local(q, sh); S1[m++] = sh.x; S1[m++] = sh.y; S1[m++] = sh.z; q.z = -0.08; B.local(q, sh); S1[m++] = sh.x; S1[m++] = sh.y; S1[m++] = sh.z; }
        sk.drape(S1, 4, { top: w0.y + 0.07, hem: (u) => Math.max(0.02, w0.y - 0.5 + 0.09 * Math.sin(u * 40)), slope: 0.1, lat: 20, pad: 0.03, pow: 1, rmin: (v) => 0.125 - 0.045 * v, centre: (v, o) => { const i = Math.min(2.999, v * 3), e = i | 0; o.x = lerp(L[e].x, L[e + 1].x, i % 1); o.z = lerp(L[e].z, L[e + 1].z, i % 1); } });
        c.face.copy(B.face());
      };
    },
  }), meta: { nome: 'Le Mani', descrizione: 'Sei braccia lunghissime escono dalla schiena e camminano sulle mani. Il corpo ci sta appeso in mezzo, molle, finché non alza la testa.', altezza: 1.75, posto: 'porta' } };
})();

// ------------------------------------------------------------------ stirato: the body stays back, the head comes ahead on a neck of a
// metre and a half. Signature: the head holds still in the air while the body walks under it, then snaps forward (like a bird)
OLD.stirato = (() => {
  const K1 = { ant: 0.95, atk: 0.3, hold: 1.2, fol: 0.9 }, K2 = { ant: 1.35, atk: 0.34, hold: 1.1, fol: 0.9 }, skin = '#7d7365';
  const d = bipedDef({
    fps: 10, speed: 0.5, runSpeed: 1.7, more: ['lunge', 'lunge2'],
    cfg: { keep: (i, cls, sd, p) => cls !== 2 && cls !== 1, noCap: true, arm: [1.1, 1.15], thin: { arm: 0.85, leg: 0.9, torso: 0.92 }, paint: outfit({ skin, top: '#3c4038', bottom: '#29272a', sleeve: 0.9, buttons: true, collar: true, stain: 0.3, neckline: 1.47 }) },
    G: { S: 0.72, beta: [0.66, 0.66], lift: 0.05, sway: 0.05, bob: 0.03, lean: -0.06, armA: 0.05, width: 0.12, rollA: 0.08, yawA: 0.12 },
    K: { scare: {} },
    extras(ctx, B) {
      const H = makeBody(ctx.rig, { keep: (i, cls, sd, p) => cls === 2 || (cls === 1 && p.y > 1.5), noCap: true, jaw: { open: 0.5, gape: 0.05 }, head: 1.05, sculpt(p, i, f) { F.long(p, f, 0.18); F.eyes(p, f, 0.008); F.cheeks(p, f, 0.015); F.brow(p, f, 0.004); }, paint: outfit({ skin, eyes: 'normal', iris: '#1b1a18', socket: 0.55, lips: 0.2, age: 1, hair: '#2b2520', hairline: 0.02 }) });
      const N = makeNeck(ctx.rig, 34, skin, 0.05), te = makeTeeth(ctx.rig, H, { n: 10 });
      const X = ctx.x = { H, head: V(0, 1.75, 0.45), q: new THREE.Quaternion(), px: 0, wz: null, from: 0 };
      const bez = (a, b, c0, e, t) => { const u = 1 - t; return V().addScaledVector(a, u * u * u).addScaledVector(b, 3 * u * u * t).addScaledVector(c0, 3 * u * t * t).addScaledVector(e, t * t * t); };
      // pos = centre of the head, fwd/up its frame, sag = how much the neck arches up (+) or droops (-)
      X.draw = (c, pos, up, fwd, roll, sag, side = 0) => {
        const q = qHead(up, fwd, roll), hb = pos.clone().add(V(0, -0.05, -0.03).applyQuaternion(q)); H.headAt(hb, q); te();
        const b0 = B.chest(V(0, 0.0, -0.01)), cu = V(0, 1, 0).applyQuaternion(B.Qw[5]), e = H.headPoint(V(0, -0.075, 0.0)), hu = V(0, 1, 0).applyQuaternion(q), hf = V(0, 0, 1).applyQuaternion(q), L = b0.distanceTo(e), w = 0.02 * Math.sin(c.t * 2.3);
        const p1 = b0.clone().addScaledVector(cu, 0.14 + 0.55 * L + sag), p2 = e.clone().addScaledVector(hu, -0.18 - 0.3 * L).addScaledVector(hf, -0.3 * L); p1.x += side + w; p2.x += side * 0.6 - w;
        const pts = []; for (let k = 0; k <= 10; k++) pts.push(bez(b0.clone().addScaledVector(cu, -0.05), p1, p2, e.clone().addScaledVector(hu, 0.03), k / 10));
        N.tube(pts, N.rad, V(1, 0, 0).applyQuaternion(q)); c.face.copy(H.face());
      };
      return (c, B2, st, api) => {
        if (st === 'lunge' || st === 'lunge2') return;
        const t = c.t, loco = LOCO[st], look = V(c.target.x, c.target.y, c.target.z + 1.5); let p = V(0.34 * Math.sin(t * 0.55 + 0.4), 1.98 - 0.1 * Math.sin(t * 0.9), 0.34), roll = 0.35 * Math.sin(t * 0.43), sag = 0.12, up = V(0, 1, 0), side = 0;
        H.m.jaw = 0.1;
        if (loco) { const q = api.G.S / 2, f = fr(c.d / q), z = q * (0.5 - f) + q * ss(0.72, 0.95, f); const n = Math.floor(c.d / q), sg = (k) => (k % 2 ? 1 : -1) * (0.2 + 0.1 * hash(k)); p.set(lerp(sg(n), sg(n + 1), ss(0.72, 0.95, f)), 1.84 + 0.1 * noise(n + ss(0.72, 0.95, f), 5), 0.5 + z); roll = 0.3 * Math.sin(Math.floor(c.d / q + 0.2) * 1.9); if (st === 'run') p.y -= 0.15; }
        if (st === 'reveal') { const e = ss(0, 1.3, c.ts); p.lerp(V(0, 1.55, 0.95), e); roll = lerp(roll, 1.2, ss(0.5, 1.4, c.ts)); H.m.jaw = 0.1 + 0.6 * ss(1, 1.5, c.ts); }
        if (st === 'unfold') { const u = clamp(c.ts / 2.6); p.lerp(V(0.1, 0.24, 0.55), 1 - 0.3 * snap(clamp((u - 0.35) / 0.25)) - 0.7 * snap(clamp((u - 0.68) / 0.25))); sag = lerp(0.25, 0.12, u); }
        if (st === 'turn') { const e = ss(0, 0.5, c.ts / 2.4); p.lerp(V(-0.35 * Math.sin(e * PI), 1.6, lerp(-0.45, 0.5, e)), 0.95); look.set(lerp(-0.4, 0, e), 1.5, lerp(-1.5, 2.5, e)); }
        if (st === 'peek') { const e = ss(0.1, 1.2, c.ts), hw = c.door.hw; p.set(hw + 0.15 - 0.62 * e, 1.55 - 0.1 * Math.sin(t), 0.1 + 0.3 * e); roll = 0.9 * e; side = 0; sag = 0.05; }
        const fwd = look.sub(p).normalize(); X.draw(c, p, up, fwd, roll, sag, side);
      };
    },
    ov(c, st, ov) { if (st === 'peek') { ov.at.x = c.door.hw + 0.38; ov.roll = 0; ov.sp[2] = 0.1; ov.nk[2] = 0; ov.arm[-1].o.curl = 0.5; } },
    states: {
      lunge(c, B, api) {   // the neck coils back like a snake, then strikes; during the hold the head slides round you
        const b = beat(c, K1), T = c.target, X = api.ctx.x, p = V(0, 1.72, 0.52).lerp(V(0.12, 1.95, -0.1), b.an).lerp(V(T.x, T.y + 0.05, T.z - 0.46), b.k).add(b.shk), h = b.k > 0.95 ? ss(b.t2 + 0.2, b.t3, c.ts) : 0; p.lerp(V(0, 1.7, 0.5), b.f);
        gaitPose(B, api.G, 0, 0, { pitch: -0.12 * b.an * (1 - b.k) + 0.16 * b.k, arm: { 1: { add: V(0.16 * b.k, 0.1 * b.k, -0.1 * b.k), o: { curl: 0.1, spread: b.k } }, [-1]: { add: V(-0.16 * b.k, 0.1 * b.k, -0.1 * b.k), o: { curl: 0.1, spread: b.k } } } });
        X.H.m.jaw = 0.1 + 0.9 * b.k * (1 - b.f); p.x += 0.05 * Math.sin(h * PI * 2); c.E(0.4, 'crack'); c.E(0.7, 'crack');
        X.draw(c, p, V(0, 1, 0), V(T.x - p.x * 0.8, T.y, T.z + 0.4).sub(p).normalize(), 0.35 * b.an * (1 - b.k) - 0.25 * b.k - 0.75 * h * (1 - b.f), lerp(0.12 + 0.3 * b.an, 0.1, b.k), 0.5 * b.an * (1 - b.k) + 0.28 * b.k * (1 - b.f)); return true;
      },
      lunge2(c, B, api) {  // the head sinks out of sight, crawls along the floor and rises in front of you, upside down
        const b = beat(c, K2), T = c.target, X = api.ctx.x, a = ss(0, 0.55, c.ts), a2 = ss(0.5, 1.3, c.ts), lo = V(0.2, 0.22, 0.55), lo2 = V(-0.05, 0.16, T.z - 0.5), p = V(0, 1.72, 0.52).lerp(lo, a).lerp(lo2, a2).lerp(V(T.x, T.y + 0.05, T.z - 0.46), b.k).add(b.shk); p.lerp(V(0, 1.7, 0.5), b.f);
        gaitPose(B, api.G, 0, 0, { pitch: 0.25 * a * (1 - 0.5 * b.k) }); X.H.m.jaw = 0.1 + 0.9 * b.k * (1 - b.f); c.E(0.5, 'cloth'); c.E(0.9, 'drag', { side: 1 });
        X.draw(c, p, V(0, 1, lerp(0, -0.7, a * (1 - b.k))), V(T.x, T.y, T.z + 0.4).sub(p).normalize(), 0.5 * a2 * (1 - b.k) + 0.45 * b.k * (1 - b.f), lerp(0.12, 0.35, a), 0.2 * a); return true;
      },
    },
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = len(K1); d.durations.lunge2 = len(K2);
  return { ...d, meta: { nome: 'Lo Stirato', descrizione: 'Il corpo resta indietro. La testa arriva molto prima, in cima a un collo di un metro e mezzo, e sta ferma nell\'aria mentre lui cammina.', altezza: 1.95, posto: 'porta' } };
})();

// ------------------------------------------------------------------ soffitto: crawls on the ceiling, belly up against it, head hanging back
OLD.soffitto = (() => {
  const K1 = { ant: 1.0, atk: 0.3, hold: 1.1, fol: 1.0 }, K2 = { ant: 1.6, atk: 0.26, hold: 1.1, fol: 0.9 }, S = 0.84;
  return { ...custom({
    fps: 12, speed: 0.6, runSpeed: 2.4, S, states: ['idle', 'approach', 'walk', 'run', 'retreat', 'unfold', 'reveal', 'lunge', 'lunge2'], durations: { lunge: len(K1), lunge2: len(K2) },
    // signature: nothing, nothing, then a burst - a third of the time it covers the whole stretch
    warp: (D) => { const p = 0.42, n = Math.floor(D / p), f = D / p - n; return (n + Math.min(1, f * 2.6)) * p; },
    build(ctx) {
      const B = makeBody(ctx.rig, { arm: [1.35, 1.45], leg: [1.05, 1.1], neck: 1.45, hand: 1.2, finger: 1.25, thin: { arm: 0.78, leg: 0.78, torso: 0.86, neck: 0.85 }, jaw: { open: 0.6, gape: 0.03 },
        sculpt(p, i, f) { F.long(p, f, 0.15); F.cheeks(p, f, 0.016); F.eyes(p, f, 0.012); F.belly(p, f, -0.045); F.chest(p, f, 0.02); F.hunch(p, f, 0.8); },
        paint: outfit({ skin: '#737468', top: '#4c5054', gown: 0.62, hem: 0.1, bottom: '#737468', shoes: null, sleeve: 0.3, eyes: 'pin', socket: 0.6, age: 0.9, lips: 0.3, hair: '#0f0d0e', stain: 0.4, neckline: 1.43, vneck: 1 }) });
      const hair = makeHair(ctx.rig, B, 11, 0.62, '#0f0d0e', { arc: 2.15, w: 0.05, grav: 0.1 }), te = makeTeeth(ctx.rig, B, { n: 11, jag: 0.8 }), rag = makeSkirt;
      const hc = { 1: contact(ctx, 'handL', 1), [-1]: contact(ctx, 'handR', -1) }, fc = { 1: contact(ctx, 'footL', 1, 'foot'), [-1]: contact(ctx, 'footR', -1, 'foot') };
      const qc = qB(V(-1, 0, 0), V(0, 0, 1), V(0, 1, 0)), e = new THREE.Euler(), q1 = new THREE.Quaternion(), q = new THREE.Quaternion();
      return (c) => {
        const st = c.st, H = c.room.h, loco = LOCO[st], ST = st === 'run' ? 1.15 : S, be = st === 'run' ? 0.52 : 0.68, ph = TAU * c.d / ST, br = Math.sin(c.t * TAU / 3.4), T = c.target;
        let drop = 0.34 + 0.012 * br, zr = -0.35, pit = 0, yw = 0, rl = 0, nk = -0.75, hd = -0.95, hr = 0.25 * Math.sin(c.t * 0.6), jaw = 0.12, rel = 0, pin = null, sp = [-0.25, 0, 0], armTo = null, fold = 0;
        c.P(3.4, 'breath');
        if (loco) { yw = 0.16 * Math.sin(ph); rl = 0.13 * Math.cos(ph); drop += 0.03 * Math.cos(2 * ph); sp[2] = -0.3 * Math.sin(ph); hr = 0.35 * Math.sin(ph * 0.5 + 1); }
        if (st === 'unfold') { const u = c.ts / 2.6; fold = 1 - 0.5 * snap(clamp((u - 0.15) / 0.25)) - 0.5 * snap(clamp((u - 0.55) / 0.3)); c.E(0.4, 'hand', { side: 1 }); c.E(1.45, 'hand', { side: -1 }); c.E(1.5, 'crack'); nk += 1.0 * fold; hd += 1.1 * fold; drop -= 0.1 * fold; }
        if (st === 'reveal') { const a = snap(clamp((c.ts - 0.3) / 0.2)); hr = 1.5 * a; jaw = 0.12 + 0.7 * ss(0.6, 1.2, c.ts); drop += 0.1 * a; c.E(0.3, 'crack'); }
        let b = null, k = 0;
        if (st === 'lunge' || st === 'lunge2') {
          const two = st === 'lunge2', F0 = V(0, H - 0.62, 0.42), F1 = V(T.x, T.y - 0.02, T.z - 0.36); b = beat(c, two ? K2 : K1); k = b.k; const a = two ? ss(0.2, 1.4, c.ts) : b.an;
          // lunge: lets go with the hands and swings down. lunge2: lowers itself slowly, hanging by the feet, and then snaps
          const M = two ? V(0.0, T.y + 0.25, T.z - 0.85) : F0.clone().add(V(0, 0.12, -0.2)); pin = F0.clone().lerp(M, a).lerp(F1, k).add(b.shk).lerp(two ? V(0, H - 0.5, 0.5) : F0, b.f);
          rel = (two ? a : k) * (1 - b.f); pit = rel * 0.95; jaw = 0.12 + 0.88 * k * (1 - b.f); nk = lerp(-0.75, -0.25, rel); hd = lerp(-0.95, -0.38, rel); hr = two ? 0.5 * Math.sin(c.ts * 2) * (1 - k) + 0.15 * k : 0.4 * b.an * (1 - k) - 0.2 * k; if (b.hold) hr += 0.05 * noise(c.t * 17, 5);
          c.E(two ? 0.3 : b.t1, 'hand', { side: 1 }); c.E(two ? 0.8 : b.t1 + 0.05, 'hand', { side: -1 }); c.E(0.6, 'crack');
        }
        // pit tips the body from flat against the ceiling to hanging head down
        q.copy(qc); q1.setFromEuler(e.set(pit, yw, rl, 'YXZ')); q.premultiply(q1);
        B.m.jaw = jaw; B.torso({ root: V(0, H - drop, zr), q, sp, nk: [nk, 0, 0], hd: [hd, 0, hr], pin: pin || undefined });
        for (const s of [1, -1]) {   // local +x is on the world's -x side here
          const wx = -s; let cy = cyc(c.d, ST, s > 0 ? 0.05 : 0.55, be), lift = loco && !cy.st ? 0.16 * Math.sin(PI * cy.u) : 0;
          const h = V(wx * (0.5 - 0.28 * fold), H - 0.035 - lift, 0.42 - 0.25 * fold + (loco ? cy.z : 0)), hp = V(wx * 0.9, -1, 0.1), ho = { dir: V(wx * 0.5, 0.05, 0.9), nrm: V(0, 1, 0), curl: 0.14, spread: 1 };
          if (b && rel > 0) { const g = V(T.x + wx * 0.155, T.y + (wx > 0 ? 0.29 : 0.23), T.z - 0.31), lo = V(wx * 0.4, T.y + 0.1, T.z - 0.9), two = st === 'lunge2', m = two ? lo.clone().lerp(g, k) : g; h.lerp(m, clamp(rel * 1.2)); if (rel > 0.3) { ho.dir = V(-wx * 0.15, -1, 0.08); ho.nrm = V(-wx * 0.15, 0, 1); hp.set(wx, 0.3, -0.8); } }
          B.arm(s, h, hp, ho); hc[s].p.copy(h); hc[s].planted = !(b && rel > 0) && (!loco || cy.st);
          cy = cyc(c.d, ST, s > 0 ? 0.62 : 0.12, be); lift = loco && !cy.st ? 0.13 * Math.sin(PI * cy.u) : 0;
          const f = V(wx * (0.4 - 0.15 * fold), H - 0.085 - lift, -0.72 + 0.3 * fold + (loco ? cy.z : 0)); B.ik('leg', s, f, V(wx * 0.8, -1, 0.25));
          Q1.copy(qB(V(-1, 0, 0), V(0, -1, 0), V(0, 0, 1))).premultiply(q1.setFromAxisAngle(V(0, 1, 0), wx * 0.6)); B.Qw[BI[s > 0 ? 'foot.L' : 'foot.R']].copy(Q1);
          fc[s].p.copy(f); fc[s].planted = !loco || cy.st;
        }
        hair(); te(); c.face.copy(B.face());
      };
    },
  }), meta: { nome: 'Quello sul Soffitto', descrizione: 'Cammina sul soffitto con la pancia in su. La testa pende all\'indietro, capovolta, e ti guarda tra i capelli. Si muove a scatti improvvisi.', altezza: 2.6, posto: 'corridoio' } };
})();

// ------------------------------------------------------------------ lenzuolo: a bed sheet with more than one person under it
OLD.lenzuolo = (() => {
  const K1 = { ant: 1.0, atk: 0.34, hold: 1.2, fol: 1.0 }, K2 = { ant: 1.4, atk: 0.3, hold: 1.1, fol: 0.9 }, SH = '#7f7c72', RS = ramp(SH);
  // cloth pulled tight over a face: sockets and mouth are only dents, and folds run into the mouth
  const cloth = outfit({ custom(s) {
    const ax = Math.abs(s.x); if (s.w[5] + s.w[6] > 0.5) return null; if (s.mouth > 0.45 || s.eye > 0.5) return [16, 14, 13];
    let v = 0.62 - s.cav * 1.4 + 0.07 * noise(s.x * 40 + s.y * 60, 3) + 0.05 * noise(s.y * 22 - s.z * 31, 8);
    if (s.w[2] > 0.4 && s.z > 0.05) { const dm = Math.hypot(ax * 1.1, (s.y - 1.55) * 0.72), de = Math.hypot(ax - 0.034, (s.y - 1.632) * 1.1); v += -0.95 * ss(0.034, 0.018, dm) - 0.75 * ss(0.03, 0.01, de) + 0.16 * Math.sin(Math.atan2(s.y - 1.548, s.x) * 11) * ss(0.085, 0.035, dm); }
    return tone(RS, v, s.px, s.py);
  }, skin: '#77705f', shoes: null, hem: 9, grime: 0.6 });
  cloth.inflate = (p, f) => (f.eye ? 0 : f.cls === 2 ? 0.012 : f.cls === 4 || f.cls === 3 ? 0.009 : 0);
  const sculpt = (p, i, f) => { F.faceless(p, f, 1); F.eyes(p, f, 0.034, 0.04); if (f.hw > 0.5) F.bulge(p, 0, 1.55, 0.15, 0.05, 0, -0.008, -0.028); };
  const d = bipedDef({
    fps: 10, speed: 0.4, runSpeed: 1.4, cloth: true, more: ['lunge', 'lunge2'],
    cfg: { paint: cloth, sculpt, skinAll: true, neck: 1.15, head: 1.04, jaw: { open: 0.1 }, keep: (i, cls, sd, p) => cls === 2 || cls === 4 || cls === 6 || (cls === 5 && p.y < 0.3), noCap: true },
    G: { S: 0.62, beta: [0.68, 0.68], lift: 0.05, sway: 0.06, bob: 0.025, lean: 0.1, armA: 0, width: 0.11, rollA: 0.07, yawA: 0.1 },
    K: { scare: {} },
    extras(ctx, A) {
      const B2 = makeBody(ctx.rig, { paint: cloth, sculpt, noPaint: true, skinAll: true, neck: 1.25, arm: [1.1, 1.15], jaw: { open: 0.1 }, keep: (i, cls, sd, p) => (cls === 2 && p.z > 0.01) || cls === 6 || (cls === 5 && p.y < 0.3), noCap: true });
      for (const X of [A, B2]) X.addMorph('urlo', (p, i, f) => { if (f.hw < 0.5) return false; OPEN(p); if (p.y < 1.54 && p.z > 0.05) p.y -= 0.05 * ss(1.545, 1.515, p.y); F.eyes(p, f, 0.016, 0.03); });
      const rows = 22, cols = 30, sk = makeDrape(ctx.rig, rows, cols, 420, 168, (u, v, px, py) => tone(RS, 0.6 + 0.16 * Math.sin(u * TAU * 11 + 3 * noise(v * 4 + u * 9, 3)) * (0.15 + v) - 0.2 * v * v + 0.1 * noise(u * 26 + v * 9, 6) - 0.28 * ss(0.25, 0.75, noise(u * 7 + v * 5, 15)) * 0.8 - 0.3 * ss(0.9, 1, v), px, py));
      // which skinned points the cloth rests on: dense on heads and hands, sparse elsewhere
      const pick = []; for (let i = 0; i < A.NV; i++) pick.push(i); const S = new Float32Array(3 * 2400), lag = makeChain(4, 0.45, { grav: 0.05, damp: 0.66 });
      const X = ctx.x = { A, B2, lift: 0 }, H1 = V(), H2 = V();
      const cls = A.classOf;
      X.cloth = (c) => {
        A.write(); B2.write(); let n = 0; const face1 = A.face(H1).clone(), face2 = B2.face(H2).clone();
        [A, B2].forEach((Bd, q) => { for (let i = 0; i < Bd.NV; i++) { const k = cls[i], st = k === 2 ? 3 : k === 4 ? 4 : 9; if ((i + q) % st || k === 6) continue; if (n > 2390) break; S[n * 3] = Bd.S[i * 3]; S[n * 3 + 1] = Bd.S[i * 3 + 1]; S[n * 3 + 2] = Bd.S[i * 3 + 2]; n++; } });
        let top = 0; for (let i = 0; i < n; i++) top = Math.max(top, S[i * 3 + 1]); const r = A.Pw[0], L = lag.step(V(r.x, r.y + 0.35, r.z)), tp = A.headPoint(V(0, 0.14, 0.03));
        const fx = face1.x, fy = face1.y, fz = face1.z;
        sk.drape(S, n, { top: Math.min(top, tp.y + 0.03) + 0.012, hem: (u) => 0.05 + X.lift + 0.045 * Math.sin(u * TAU * 5 + 1) + 0.03 * Math.sin(u * TAU * 13), slope: 0.2, lat: 46, pad: 0.024, pow: 0.95, rmin: (k) => 0.05 + 0.22 * k, centre: (k, o) => { const i = Math.min(2.999, k * 3), e = i | 0; o.x = lerp(tp.x, lerp(L[e].x, L[e + 1].x, i % 1), ss(0, 0.3, k)); o.z = lerp(tp.z, lerp(L[e].z, L[e + 1].z, i % 1), ss(0, 0.3, k)); } });
        if (X.k > 0) for (let i = 0; i < rows; i++) for (let j = 0; j <= cols; j++) { const k = (i * (cols + 1) + j) * 3, dx = sk.L[k] - fx; if (sk.L[k + 1] > fy - 0.06 && Math.abs(dx) < 0.22) { sk.L[k] = fx + clamp(dx, -0.07, 0.07); sk.L[k + 2] = Math.min(sk.L[k + 2], fz - 0.11); } }
        // between scares the hands stay just under the cloth they push
        if (!(X.k > 0.3)) for (const nm in BI) if (/^(wrist|finger)/.test(nm)) for (const Bd of [A]) { const p = Bd.Pw[BI[nm]]; p.x -= Math.sign(p.x - r.x) * 0.02; p.z -= 0.06; }
        // the faces stay in front of the sheet: pull the cloth back behind them
        const hk = X.k > 0.3 ? [1, -1].map((s) => A.handTip(s).lerp(A.bonePos(s > 0 ? 'wrist.L' : 'wrist.R'), 0.45)) : []; for (const fp of [face1, face2, ...hk]) for (let i = 1; i < rows; i++) for (let j = 0; j <= cols; j++) { const k = (i * (cols + 1) + j) * 3, dx = sk.L[k] - fp.x, dy = sk.L[k + 1] - fp.y + 0.01, dz = sk.L[k + 2] - fp.z, m = ss(1.25, 0.75, Math.hypot(dx / 0.085, dy / 0.125)); if (m > 0 && dz > -0.1) sk.L[k + 2] -= m * (dz + 0.075); }
      };
      return (c, B, st, api) => {
        const br = Math.sin(c.t * TAU / 3.4 - 1.2), loco = LOCO[st], sc = st === 'lunge' || st === 'lunge2', k = X.k || 0;
        // the second one leans out of the first one's side, half a beat late, on its own pair of feet
        const r = A.Pw[0], d2 = c.d - 0.16, a = loco ? 1 : 0, feet = {}; const ro = V(r.x + 0.15, B2.hip * 0.84 + 0.015 * br, r.z - 0.16);
        if (st === 'peek') ro.x = r.x - 0.1; const yb = st === 'turn' ? 0 : 0;
        for (const s of [1, -1]) { const g = api.G, cy = cyc(d2, g.S, s > 0 ? 0.3 : 0.8, 0.7); feet[s] = { ball: V(ro.x + s * 0.1 - (r.x - 0) * (a ? 0 : 0), a && !cy.st ? 0.04 * Math.sin(PI * cy.u) : 0, -0.1 + (a ? cy.z : 0)), yaw: s * 0.5, pitch: 0, planted: !a || cy.st }; feet[s].ball.x = 0.2 + s * 0.12 + (st === 'peek' ? r.x - 0.1 : 0); if (st !== 'peek' && !loco) feet[s].ball.z = r.z * 0 - 0.1; }
        if (st === 'unfold') ro.y = Math.min(ro.y, r.y + 0.02);
        const low = clamp((A.hip * 0.8 - r.y) / 0.4) + (st === 'peek' ? 0 : clamp((1.4 - A.face(H1).y) / 0.4) * (1 - k)); ro.y = lerp(ro.y, Math.min(ro.y, 0.3), clamp(low)); if (sc) { ro.z = Math.max(ro.z, A.Pw[5].z - 0.35); ro.x = lerp(ro.x, A.Pw[5].x + 0.06, clamp(low)); }
        B2.reach(ro, feet); const wob = noise(c.t * 0.6, 12), rise = st === 'reveal' ? ss(0.3, 1.2, c.ts) : 0;
        B2.m.urlo = clamp(0.25 + 0.3 * rise + k); B2.torso({ root: ro, pitch: 0.16 + 0.9 * clamp(low) * (1 - k), roll: -0.16, sp: [0.25 - 0.1 * k + 1.3 * clamp(low) * (1 - k), 0, -0.24 - 0.06 * wob - 0.2 * rise], nk: [0.1, 0, -0.1 - 0.2 * rise], hd: [-0.3, 0.2 * wob, 0.35 - 0.5 * rise] });
        for (const s of [1, -1]) B2.leg(s, feet[s]); B2.contacts.footL.name = '2footL'; B2.contacts.footR.name = '2footR';
        B2.arm(1, B2.shoulder(1).add(V(0.1, -0.35, 0.28 + 0.05 * Math.sin(c.t * 1.7))), V(0.6, -0.4, -0.5), { curl: 0.1, dir: V(0.2, 0.2, 1), nrm: V(0, -1, 0) });
        B2.arm(-1, B2.shoulder(-1).add(V(-0.1, -0.45, 0.1)), V(-0.6, -0.4, -0.5), {});
        if (!sc) A.m.urlo = clamp(0.3 + 0.2 * Math.sin(c.t * 1.9) + 0.6 * rise);
        X.lift = (X.up || 0); X.cloth(c); if (!sc) c.face.copy(A.face());
      };
    },
    ov(c, st, ov, api) {
      api.ctx.x.k = 0; api.ctx.x.up = 0;
      if (st === 'unfold' || st === 'turn') return; const B = api.B, yS = B.hip + B.shY, w = LOCO[st] ? 1 : 0.7, e = st === 'reveal' ? ss(0.2, 1, c.ts) : 0;
      if (LOCO[st]) { ov.hd[2] += 0.25 * Math.sin(c.d * TAU / 1.24); ov.hd[0] += 0.05; }
      if (st === 'peek') return;
      for (const s of [1, -1]) { const a = c.t * 1.1 + (s > 0 ? 0 : 2); ov.arm[s] = { p: V(s * (0.15 + 0.05 * Math.sin(a)), yS - 0.28 + 0.1 * Math.sin(a * 1.3) + 0.16 * e, (0.3 + 0.05 * Math.cos(a) + 0.08 * e) * w), pole: V(s * 0.8, -0.7, -0.3), o: { dir: V(0, 0.8, 0.5), nrm: V(0, -0.3, 1), curl: 0.05, spread: 1 } }; }
    },
    states: {
      lunge(c, B, api) {   // the sheet fills up, then the covered face and both palms hit you; the mouth sucks the cloth in
        const X = api.ctx.x, b = beat(c, K1), T = c.target, F0 = api.F0, f = F0.clone().add(V(0, 0.06 * b.an, -0.1 * b.an)).lerp(V(T.x, T.y - 0.02, T.z - 0.36), b.k).add(b.shk).add(V(0, -0.1 * b.f, -0.25 * b.f)), br = b.hold && b.k > 0.95 ? 0.5 + 0.5 * Math.sin((c.ts - b.t2) * 13) : 0, arm = {};
        for (const s of [1, -1]) { const q = ss(0.1, 1, b.k) * (1 - b.f); arm[s] = { p: V(s * 0.2, F0.y - 0.48 + 0.08 * b.an, 0.25 + 0.12 * b.an).lerp(V(T.x + s * 0.13, T.y - (s > 0 ? 0.25 : 0.3), T.z - 0.33), q), pole: V(s, -0.5, -0.4), o: { dir: V(-s * 0.2, 1, 0.1), nrm: V(0, 0, 1), curl: 0.05, spread: 1 } }; }
        X.k = b.k * (1 - b.f); X.up = 0.12 * b.an * (1 - b.k) + 0.1 * X.k; B.m.urlo = clamp(0.2 + X.k * (0.65 + 0.35 * br)); c.E(0.2, 'cloth'); c.E(b.t1 + 0.1, 'cloth'); c.E(b.t2 + 0.25, 'breath'); c.E(b.t2 + 0.75, 'breath'); c.E(b.t1 + 0.2, 'hand', { side: 0 });
        pinPose(B, { face: f, hd: [0.1 * b.an, 0, 0.3 * b.an * (1 - b.k) - 0.12 * X.k + 0.06 * br], arm }); return true;
      },
      lunge2(c, B, api) {  // it goes flat: only an empty sheet on the floor... then it stands up right in front of you
        const X = api.ctx.x, b = beat(c, K2), T = c.target, F0 = api.F0, td = 0.35, dr = ss(td, td + 0.4, c.ts), lo = V(T.x, 0.5, T.z - 0.62), f = F0.clone().lerp(lo, dr).lerp(V(T.x, T.y - 0.02, T.z - 0.36), b.k).add(b.shk).lerp(lo, b.f);
        const arm = {}; for (const s of [1, -1]) { const q = ss(0.1, 1, b.k) * (1 - b.f); arm[s] = { p: V(f.x + s * 0.2, Math.max(0.12, f.y - 0.3), f.z + 0.02).lerp(V(T.x + s * 0.13, T.y - 0.27, T.z - 0.33), q), pole: V(s, -0.2, -0.5), o: { dir: V(-s * 0.2, lerp(0, 1, q), 0.3), nrm: V(0, lerp(-1, 0, q), lerp(0.1, 1, q)), curl: 0.08, spread: 1 } }; }
        X.k = b.k * (1 - b.f); X.up = 0; B.m.urlo = clamp(0.15 + X.k); c.E(td, 'cloth'); c.E(td + 0.35, 'step', { side: 0, heavy: true }); c.E(b.t1, 'cloth');
        pinPose(B, { face: f, b0: dr * (1 - b.k) * 0.8, hd: [0.2 * dr * (1 - b.k), 0, 0.7 * b.k * (1 - ss(b.t2, b.t3, c.ts) * 0.6)], arm }); return true;
      },
    },
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = len(K1); d.durations.lunge2 = len(K2);
  return { ...d, meta: { nome: 'Sotto il Lenzuolo', descrizione: 'Un lenzuolo in piedi. Sotto spingono due facce e troppe mani; da sotto l\'orlo spuntano quattro piedi.', altezza: 1.85, posto: 'porta' } };
})();

// ------------------------------------------------------------------ tremito: the body does not move at all. The head moves too fast to see
OLD.tremito = (() => {
  const K1 = { ant: 1.1, atk: 0.16, hold: 1.3, fol: 0.8 }, K2 = { ant: 1.5, atk: 0.1, hold: 1.2, fol: 0.8 };
  const paint = outfit({ skin: '#7c7770', top: '#3f5258', gown: 0.5, bottom: '#7c7770', shoes: null, sleeve: 0.56, eyes: 'normal', iris: '#15161a', socket: 0.55, age: 0.8, lips: 0.3, hair: null, stain: 0.3, grime: 0.4, neckline: 1.43, vneck: 0.8 });
  const sculpt = (p, i, f) => { F.cheeks(p, f, 0.014); F.eyes(p, f, 0.005); F.long(p, f, 0.08); };
  const d = bipedDef({
    fps: 30, speed: 0.55, runSpeed: 2.2, more: ['lunge', 'lunge2'], no: ['turn'],
    cfg: { paint, sculpt, neck: 1.25, arm: [1.08, 1.1], thin: { arm: 0.8, leg: 0.85, neck: 0.85, torso: 0.92 }, jaw: { open: 0.5, gape: 0.05 } },
    G: { S: 1.0, lift: 0.05, sway: 0.02, bob: 0.01, lean: 0.04, armA: 0.1, armDrop: 0.985, armX: 0.02, width: 0.07, toe: -0.12, curl: 0.05, rollA: 0.02 },
    K: { scare: {} },
    extras(ctx, B) {
      const H = [0, 1].map(() => makeBody(ctx.rig, { paint, sculpt, noPaint: true, jaw: { open: 0.5, gape: 0.05 }, keep: (i, cls) => cls === 2, noCap: true })), q = new THREE.Quaternion(), e = new THREE.Euler();
      const X = ctx.x = { a: 1, spread: null }, sk = makeSkirt(ctx.rig, B, { top: 0.14, hem: 0.44, hex: '#3f5258', rag: 0.04, flare: 0.07, rows: 6, cols: 14 });
      return (c, B0, st) => { sk();
        // amp 1 = a smear of three faces, 0 = one still face
        const sc = st === 'lunge' || st === 'lunge2'; let amp = sc ? X.a : 1;
        if (st === 'reveal') amp = c.ts < 0.45 ? 1 : c.ts < 1.5 ? 0 : ss(1.5, 1.6, c.ts);
        if (st === 'idle' || LOCO[st]) { const w = fr(c.t / 4.6); if (w > 0.82 && w < 0.95) amp = 0; c.P(4.6, 'breath', {}, 4.6 * 0.82); }
        if (amp > 0) c.P(0.55, 'crack');
        const pos = B.Pw[8].clone(), base = B.Qw[8].clone(), n = c.n + (c.t * 30 | 0), j = B.m.jaw;
        const put = (Bd, k) => { const h1 = hash(n * 3 + k), h2 = hash(n * 5 + k * 7), h3 = hash(n * 7 + k * 3); Bd.m.jaw = clamp(j + amp * 0.7 * h3);
          e.set(amp * (h2 - 0.5) * 0.5, amp * ([0, 0.75, -0.75][k] + (h1 - 0.5) * 0.7), amp * ([0, -0.3, 0.34][k] + (h3 - 0.5) * 0.5), 'YXZ'); q.copy(base).multiply(Q1.setFromEuler(e));
          const p = pos.clone().add(V(amp * ([0, 0.055, -0.055][k] + (h1 - 0.5) * 0.05), amp * (h2 - 0.5) * 0.04, amp * (h3 - 0.5) * 0.03 - (amp < 0.05 && k ? 0.012 : 0)));
          if (k) Bd.headAt(p, amp < 0.05 ? base : q); else { Bd.setBone('head', q, p); const ji = Bd.Pw[BI.jaw]; Bd.headJaw(); } };
        put(B, 0); H.forEach((Bd, k) => put(Bd, k + 1));
      };
    },
    idle(c, ov) { ov.sp[0] = 0; ov.x = 0; ov.shrug = [0.06, 0.06]; ov.hd = [0, 0, 0]; },
    ov(c, st, ov) { if (st === 'peek') return; for (const s of [1, -1]) if (!ov.arm[s]) ov.arm[s] = { add: V(0, 0, 0.02), o: { curl: 0.02 } }; if (LOCO[st]) { const n = Math.round(c.d / 0.34); ov.hd[2] += 0.5 * (hash(n) - 0.5); ov.sp[2] += 0.16 * (hash(n + 9) - 0.5); ov.roll = 0.08 * (hash(n + 5) - 0.5); } },
    states: {
      lunge(c, B, api) {   // it shakes harder and harder, stops dead - and is there
        const X = api.ctx.x, b = beat(c, K1), T = c.target, F0 = api.F0, still = c.ts > b.t1 - 0.28 && c.ts < b.t1, f = b.k > 0.15 ? V(T.x, T.y - 0.03, T.z - 0.35).add(b.shk) : F0.clone(); f.lerp(F0, b.f > 0.3 ? 1 : 0);
        X.a = still ? 0 : c.ts < b.t1 ? 1 + 0.35 * b.an : b.f > 0.3 ? 1 : 0.34 + 0.4 * ss(b.t2 + 0.25, b.t3, c.ts); B.m.jaw = b.k > 0.15 && b.f < 0.3 ? 1 : 0; c.E(b.t1 - 0.28, 'breath'); c.E(b.t1 + 0.05, 'step', { side: 0, heavy: true });
        pinPose(B, { face: f, hd: [0, 0, b.k > 0.15 && b.f < 0.3 ? 0.18 : 0] }); return true;
      },
      lunge2(c, B, api) {  // three jumps closer without a step in between, the last one into your face
        const X = api.ctx.x, b = beat(c, K2), T = c.target, F0 = api.F0, n = c.ts > b.t1 ? 3 : c.ts > 1.0 ? 2 : c.ts > 0.5 ? 1 : 0, f = [F0, V(T.x - 0.22, F0.y - 0.06, lerp(F0.z, T.z - 0.5, 0.35)), V(T.x + 0.16, F0.y - 0.12, T.z - 0.62), V(T.x, T.y - 0.03, T.z - 0.33)][b.f > 0.3 ? 0 : n].clone();
        X.a = n === 3 ? 0.3 + 0.7 * hash(Math.floor(c.ts * 7)) : n === 0 ? 1 : 0.15; B.m.jaw = [0, 0.15, 0.4, 1][b.f > 0.3 ? 0 : n]; if (n === 3) f.add(b.shk); c.E(0.5, 'step', { side: 1 }); c.E(1.0, 'step', { side: -1 });
        pinPose(B, { face: f, hd: [0, 0, [0, 0.35, -0.5, 0.9][n] * (b.f > 0.3 ? 0 : 1)] }); return true;
      },
    },
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = len(K1); d.durations.lunge2 = len(K2); d.durations.reveal = 1.6;
  return { ...d, warp: (D) => Math.floor(D / 0.34 + 1e-6) * 0.34, blend: 0, meta: { nome: 'Il Tremito', descrizione: 'Il corpo è immobile. La testa si agita così forte che le facce sono tre. Quando si ferma, è già più vicino.', altezza: 1.78, posto: 'porta' } };
})();
