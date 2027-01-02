// The eleven aberrations of round 1, rebuilt on real anatomy (same ids, same rule broken, new bodies and gaits).
import * as THREE from '../vendor/three.module.js';
import { V, clamp, ss, lerp, fr, noise, hash, TAU, cyc, makeGrid, makeChain, makeBody, makeDrape, ramp, tone, MARK, BI } from './monsters-rig.js';
import { outfit, F, bipedDef, gaitPose, pinPose, scare, scareLen, snap, makeNeck, makeHair, makeTeeth, makeSkirt, contact, GAIT } from './monsters-anim.js';
import { fasi, recita, durata, tempiDi, mano, M, a, p } from './monsters-atto.js';
import { E, corpo, arti } from './monsters-posa.js';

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
  recita: {
    // it straightens until the ceiling stops it, both hands up there, and then lowers its face to yours from above, sideways, in no hurry
    lunge: { t: [0.4, 0.75, 0.4, 0.75, 1.0, 0.6], lento: 1, f: [a(0, -0.06, 0.1), a(0, 0.14, -0.1), a(0.03, 0.12, -0.08), [0.0, 0.05, -0.34], [0.0, 0.03, -0.25], [0.02, 0.62, -0.5]], h: [[0, 0.35, 0.3], [0, 0.2, 0.1], [0, 0.35, 0.85], [0, 0.15, 1.5], [0, 0.05, 1.62], [0, 0.5, 0.9]], y: [0.97, 0.99, 0.99, 0.95, 0.95, 0.98], jaw: [0, 0.06, 0.02, 0.05, 0.16, 0], arm: [null, M.soffitto(0.42, 0.35), M.soffitto(0.42, 0.35), M.soffitto(0.42, 0.55), M.soffitto(0.42, 0.55), null], passi: [[3, 0.1, 1, 0.16, 0, 0.35], [3, 0.55, -1, -0.28, 0, 0.35]], suoni: [[1, 0.5, 'crack'], [4, 0.5, 'crack']] },
    // the arms are already here while the face is still far; then the face walks in between them
    lunge2: { t: [0.35, 0.6, 0.35, 0.3, 1.2, 0.6], f: [a(0, -0.05, 0.02), a(0, -0.5, -0.12), a(0.02, -0.46, -0.08), [0.0, -0.02, -0.95], [0.02, -0.02, -0.52], a(0, -0.25, -0.1)], h: [[0, 0.3, 0.2], [0, 0.1, -0.1], [0, 0.1, -0.7], [0, 0.05, 0.25], [0, 0.0, -0.3], [0, 0.4, 0]], y: [0.95, 0.72, 0.74, 0.86, 0.86, 0.8], jaw: [0, 0.1, 0, 0.2, 1, 0.3], armL: [null, M.spalla(0.3, -0.75, 0.25), M.muro(1.35, 0.35), M.vetro(0.17, 0.02, -0.33), M.vetro(0.16, 0.0, -0.31), null], armR: [null, M.spalla(0.3, -0.75, 0.25), M.spalla(0.32, -0.6, 0.35), M.vetro(0.16, -0.2, -0.35), M.vetro(0.165, -0.22, -0.32), null] },
  },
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
  recita: {
    // it listens: one hand finds your face and closes over it, then the side of the head comes up against you
    lunge: { t: [0.45, 0.6, 0.45, 0.55, 1.1, 0.5], lento: 1, f: [a(0.03, 0, 0.02), a(-0.04, -0.03, -0.06), a(-0.02, -0.03, -0.04), [-0.035, 0.0, -0.36], [-0.02, 0.01, -0.285], a(0, 0, -0.1)], h: [[0.5, 0.05, 0.2], [-0.5, 0.05, -0.15], [0.9, 0.1, 0.25], [1.25, 0.05, 0.2], [1.35, 0.05, 0.3], [0.2, 0.1, 0]], jaw: [0, 0, 0, 0, 0.4, 0], armL: [M.spalla(0.02, -0.1, 0.45, { d: [-0.1, 0.5, 1], n: [0, -1, 0.5], sp: 0.9 }), M.spalla(0.12, 0.05, 0.42, { d: [0, 1, 0.5], n: [0, -0.3, 1], sp: 1, c: 0.1 }), M.spalla(0.1, 0.06, 0.46, { d: [0, 1, 0.5], n: [0, -0.3, 1], sp: 1, c: 0.05 }), M.copre(0.12, -0.16, -0.27, { c: 0.05 }), M.copre(0.085, -0.13, -0.24, { c: 0.18 }), M.spalla(0.1, -0.3, 0.3)], armR: [M.spalla(0.1, -0.3, 0.35), M.spalla(0.1, -0.25, 0.45, { d: [0, 0.4, 1], n: [0, -1, 0.3], sp: 1 }), M.spalla(0.1, -0.25, 0.45, { d: [0, 0.4, 1], n: [0, -1, 0.3], sp: 1 }), M.spalla(0.1, -0.4, 0.3), M.spalla(0.1, -0.4, 0.3), null] },
    // it hides the face it does not have; the hands open only when it is on you
    lunge2: { t: [0.35, 0.65, 0.5, 0.26, 1.2, 0.5], f: [a(0, 0, 0), a(0, -0.2, -0.1), a(0.02, -0.2, -0.08), [0, -0.01, -0.36], [0, 0.0, -0.3], a(0, 0.0, -0.3)], h: [[0, 0.1, 0.1], [0, 0.55, 0], [0, 0.5, 0.35], [0, 0.0, 0.0], [0, -0.1, -0.1], [0, 0.3, 0]], y: [0.96, 0.84, 0.84, 0.88, 0.88, 0.94], jaw: [0, 0, 0, 0.0, 1, 0], arm: [M.viso(0.1, -0.35, 0.12), M.viso(0.055, -0.12, 0.05), M.viso(0.055, -0.12, 0.05), M.viso(0.058, -0.13, 0.055), M.lato(0.24, -0.1, -0.32, { d: [-0.5, 1, 0.1], c: 0.1, sp: 1 }), null] },
  },
}),
// signature: the stride skips frames - it holds a pose, then is suddenly a quarter of a step further on
warp: (D) => Math.floor(D / 0.19 + 1e-6) * 0.19,
meta: { nome: 'Il Senzavolto', descrizione: 'Un uomo in giacca. Dove dovrebbe esserci la faccia la pelle è tirata sopra orbite e bocca, e qualcosa sotto urla. Ti cerca a tentoni, a scatti.', altezza: 1.85, posto: 'porta' } };

OLD.piegato = (() => {
  const spec = {
    fps: 8, speed: 0.55, runSpeed: 1.6, no: ['turn'], yaw0: PI, base0: { p: E(PI, 0.5), c: E(PI, 1.3), n: E(PI, 2.4), h: E(0, -0.15, PI) },
    recita: {
      // the hands leave the floor one at a time, the feet stamp, and the face swings up the wrong way round; it turns itself straight while it looks at you
      lunge: { sg: -1, t: [0.35, 0.7, 0.4, 0.34, 1.15, 0.6], f: [a(0, 0.06, -0.1), a(0, 0.24, -0.32), a(0.04, 0.27, -0.34), [0, 0.0, -0.35], [0.01, 0.0, -0.3], a(0, 0, 0)], p: [[PI, 0.5, 0], [PI, 0.35, 0], [PI, 0.35, 0], [PI, 0.3, 0], [PI, 0.3, 0], [PI, 0.5, 0]], c: [[PI, 1.2, 0], [PI, 1.1, 0], [PI, 1.1, 0], [PI, 0.9, 0], [PI, 0.9, 0], [PI, 1.2, 0]], n: [[PI, 2.4, 0], [PI, 2.2, 0], [PI, 2.2, 0.2], [PI, 1.9, 0], [PI, 1.9, 0], [PI, 2.4, 0]], h: [[0, -0.1, 3.3], [0, -0.3, 3.1], [0, -0.2, 3.7], [0, 0, 3.05], [0, 0, 2.6], [0, -0.1, 3.1]], y: [0.9, 0.78, 0.8, 0.86, 0.86, 0.9], jaw: [0.45, 0.2, 0.1, 1, 0.8, 0.4], arm: [M.terra(0.2, 0.68, { n: [0, -1, 0] }), M.terra(0.2, 0.68), M.terra(0.24, 0.72), M.sopra(0.17, 0.14, -0.3), M.sopra(0.16, 0.12, -0.28), M.terra(0.2, 0.68)] },
      // it goes flat. One hand comes over the lower edge, then a cheek, lying on it
      lunge2: { sg: -1, t: [0.35, 0.6, 0.6, 0.7, 1.1, 0.55], lento: 1, f: [a(0, 0, 0.02), a(0, -0.3, 0.1), a(0, -0.34, 0.14), [0.02, -0.1, -0.36], [0.01, -0.05, -0.3], [0.0, -0.8, -0.45]], p: [[PI, 0.5, 0], [PI, 0.3, 0], [PI, 0.3, 0], [PI, 0.3, 0], [PI, 0.3, 0], [PI, 0.3, 0]], c: [[PI, 1.2, 0], [PI, 1.2, 0], [PI, 1.2, 0], [PI, 0.9, 0], [PI, 0.9, 0], [PI, 1.2, 0]], n: [[PI, 2.4, 0], [PI, 2.2, 0.2], [PI, 2.2, 0.2], [PI, 1.7, 0.5], [PI, 1.7, 0.5], [PI, 2.2, 0]], h: [[0, -0.1, 3.3], [0, -0.2, 2.9], [0, -0.2, 2.8], [0, 0.1, 1.75], [0, 0, 1.6], [0, 0.2, 1.8]], y: [0.88, 0.5, 0.46, 0.8, 0.84, 0.5], jaw: [0.45, 0.2, 0.1, 0.12, 0.3, 0.2], armL: [M.terra(0.2, 0.68), M.terra(0.2, 0.68), M.artiglio(-0.05, -0.3, -0.35, { c: 0.5 }), M.artiglio(-0.05, -0.26, -0.34, { c: 0.35 }), M.artiglio(-0.05, -0.25, -0.33, { c: 0.45 }), M.terra(0.2, 0.7)], armR: [M.terra(0.2, 0.68), M.terra(0.2, 0.68), M.terra(0.2, 0.68), M.terra(0.26, 0.75), M.terra(0.26, 0.75), M.terra(0.2, 0.7)] },
    },
    cfg: { arm: [1.28, 1.32], neck: 1.3, hand: 1.15, thin: { arm: 0.85, leg: 0.9, torso: 0.92 }, jaw: { open: 0.85 },
      sculpt(p, i, f) { F.cheeks(p, f, 0.014); F.eyes(p, f, 0.01); F.chest(p, f, 0.035); F.belly(p, f, -0.03); F.long(p, f, 0.16); F.skull(p, f, 0.06); },
      paint: outfit({ skin: '#665f54', top: '#415258', gown: 0.5, shoes: null, eyes: 'white', socket: 0.5, lips: 0.25, sleeve: 0.5, hair: '#2a2420', stain: 0.3, grime: 0.5, neckline: 1.42, vneck: 1 }) },
    jaw0: 0.45,
    G: { S: 0.8, beta: [0.66, 0.66], lift: 0.06, sway: 0.05, bob: 0.03, lean: 0, armA: 0, hipK: 0.9, width: 0.17, toe: 0.3, yawA: 0.1, spC: 0 },
    extras(ctx, B, G) {
      const X = ctx.x = { h: { 1: contact(ctx, 'handL', 1), [-1]: contact(ctx, 'handR', -1) }, base: 0.6 };
      gaitPose(B, G, 0, 0, { yaw: PI, sp: [-1.8, 0, 0] }); X.base = B.shoulder(1).z + 0.1;
      X.bent = (c, ov, fold, a) => {
        if (c.st === 'peek') { const e2 = ss(0.1, 1.1, c.ts); ov.at = V(c.door.hw + 0.3 - 0.5 * e2, 0, -0.85); if (e2 < 1) ov.footLift = { 1: 1e-4, [-1]: 1e-4 }; ov.roll = 0; ov.sp = [0, 0, 0.12]; ov.nk = [0, 0, 0]; ov.hd = [0, 0, -0.5 * e2]; ov.y = 0; ov.arm = {}; }
        ov.yaw = PI; ov.sp[0] += -1.8 * fold; ov.nk[0] += -0.45 * fold; ov.hd[0] += -0.3 * fold; ov.hd[2] += 0.2 * Math.sin(c.t * 0.8);
        for (const s of [1, -1]) {
          const cy = cyc(c.d, G.S, s > 0 ? 0.3 : 0.8, 0.62), up = a && !cy.st ? 0.09 * Math.sin(PI * cy.u) : 0;
          X.h[s].p.set(-s * 0.2, up, X.base + (a ? cy.z : 0)); if (ov.at) X.h[s].p.add(ov.at); X.h[s].planted = fold >= 1 && (!a || cy.st) && !(ov.at && ov.footLift);
          if (fold > 0.6) ov.arm[s] = { p: X.h[s].p.clone().add(V(0, 0.07 + (1 - fold) * 1.2, -0.03)), pole: V(-s * 0.7, 0.2, 0.8), o: { dir: V(0, -0.15, 1), nrm: V(0, -1, 0), curl: 0.12, spread: 0.7 } };
        }
      };
      const te = makeTeeth(ctx.rig, B, { n: 11, jag: 0.7 }); X.te = te;
      return null;
    },
    ov(c, st, ov, api) { api.ctx.x.bent(c, ov, 1, LOCO[st] ? 1 : 0); },
    states: {
      unfold(c, B, api, ov) { const u = c.ts / 2.6, f = 0.5 * snap(clamp((u - 0.15) / 0.3)) + 0.5 * snap(clamp((u - 0.55) / 0.3)); api.ctx.x.bent(c, ov, f, 0); c.E(0.4, 'crack'); c.E(1.45, 'crack'); c.E(2.2, 'hand', { side: 0 }); B.m.jaw = 0.45 * f; gaitPose(B, api.G, 0, 0, ov); },
    },
  };
  const d = bipedDef(spec), build0 = d.build;
  d.build = (ctx) => { const pose = build0(ctx); return (c) => { if (!ctx.x.F0) ctx.x.F0 = V(0, 0.8, 0.7); pose(c); ctx.x.te(); if (c.st === 'idle') ctx.x.F0.copy(c.face); }; };
  d.scare = ['lunge', 'lunge2'];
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
    recita: {
      // the one in front lowers his head, and it is the one who sleeps that leans out over him
      lunge: { t: [0.35, 0.7, 0.4, 0.4, 1.1, 0.6], f: [a(0, -0.02, 0), a(0.05, -0.16, -0.08), a(0.05, -0.15, -0.06), [-0.09, -0.22, -0.52], [-0.1, -0.25, -0.5], a(0, -0.1, -0.1)], h: [[0, 0.1, 0.1], [0, 0.5, 0.2], [0, 0.55, 0.4], [0.2, 0.9, 0.4], [0.2, 1.0, 0.45], [0, 0.6, 0]], y: [0.96, 0.86, 0.86, 0.86, 0.86, 0.94], jaw: [0, 0.1, 0, 0, 0.1, 0], armR: [null, M.spalla(0.1, -0.6, 0.1), M.stipite(1.25), M.stipite(1.25), M.stipite(1.25), null] },
      // two half faces, cheek to cheek, one awake and one not
      lunge2: { t: [0.35, 0.55, 0.45, 0.3, 1.15, 0.6], f: [a(0, 0, 0), a(-0.1, -0.1, -0.1), a(-0.12, -0.1, -0.08), [-0.1, 0.0, -0.31], [-0.085, 0.01, -0.27], a(-0.1, 0, -0.1)], h: [[0, 0.05, 0.1], [0.4, 0.2, -0.35], [0.5, 0.1, -0.5], [0, 0, 0.12], [0.15, 0, 0.2], [0, 0.1, 0]], jaw: [0, 0.1, 0, 0.1, 0.55, 0], arm: null },
    },
    ov(c, st, ov) { ov.roll = (ov.roll || 0) + 0.1; ov.sp[2] += 0.12; ov.arm[1] = { add: V(0.1, 0.1, 0.05) }; },
    extras(ctx, A) {
      const teeth = makeTeeth(ctx.rig, A);
      const T2 = makeBody(ctx.rig, { sculpt: face2, paint: dorme, jaw: { open: 0.5, gape: 0.06 }, torso: 0.95, head: 0.96, arm: [1.1, 1.15], keep: (i, cls, side, p) => p.y > 1.03 || cls === 3 || cls === 4, cap: [40, 42, 46] }), te2 = makeTeeth(ctx.rig, T2);
      const q = new THREE.Quaternion(), e = new THREE.Euler();
      return (c, B, st, api) => { teeth();
        const z = api.z, due = st === 'lunge2', k = z ? z.K([0, 0, 0.12, 0.05, 1, 1, 0], due ? 0.1 : 0.16) : 0, br = Math.sin(c.t * TAU / 3.4 - 1);
        q.copy(B.Qw[2]).multiply(new THREE.Quaternion().setFromEuler(e.set(-0.1 + 0.25 * k, -0.45 + 0.4 * k, -0.78 + 0.5 * k + 0.03 * br, 'YXZ')));
        const root = B.Pw[2].clone().add(V(0.03 + 0.03 * k, -0.2 + 0.08 * k, -0.02 + 0.05 * k).applyQuaternion(B.Qw[2]));
        T2.m.jaw = 0.42 + 0.04 * br + (z ? z.K([0, 0, -0.3, -0.4, due ? -0.35 : 0, due ? -0.3 : 0.55, 0]) : 0);   // it never wakes up, not even in the scare
        const na = { root, q: q.slerp(Q1.setFromEuler(e.set(0.15, 0, -0.12, 'YXZ')), k), sp: [0.1, 0.5 * (1 - k), 0.5 * (1 - k)], nk: [0, 0.1, 0.25], hd: [-0.1 - 0.15 * k, 0.15 + 0.3 * noise(c.t * 0.5 - 0.44, 9) - 0.2 * k, 0.3 - 0.55 * k] };
        T2.torso(na); if (k > 0) T2.torso({ ...na, pin: T2.face().lerp(V(c.target.x + (due ? 0.1 : 0.03), c.target.y + (due ? -0.02 : 0.04) + 0.012 * noise(c.t * 23, 4), c.target.z - (due ? 0.33 : 0.36 - 0.06 * z.h)), k) });
        te2();
        T2.arm(-1, B.shoulder(-1).add(V(-0.02, 0.06, 0.07)), V(0.2, 0.5, -1), { curl: 0.6 });
        const hang = T2.shoulder(1).add(V(0.12, -T2.armLen * 0.9, 0.1 + 0.06 * Math.sin(c.t * 1.3)));
        if (k > 0) hang.lerp(due ? V(c.target.x + 0.3, c.target.y - 0.45, c.target.z - 0.5) : V(c.target.x + 0.15, c.target.y - 0.27 + 0.02 * noise(c.t * 3, 6), c.target.z - 0.4), k);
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
  recita: {
    // the jaw comes down over the lens: at the end there is nothing but the inside
    lunge: { t: [0.4, 0.75, 0.4, 0.34, 1.1, 0.5], f: [a(0, -0.02, 0), a(0, -0.1, -0.16), a(0.02, -0.08, -0.14), [0, 0.07, -0.25], [0, 0.105, -0.175], a(0, 0.05, -0.2)], h: [[0, 0.15, 0.1], [0, 0.35, 0], [0, 0.3, 0.3], [0, -0.3, 0], [0, -0.45, 0.06], [0, 0.1, 0]], jaw: [0.5, 0.2, 0.15, 1, 1, 0.5], arm: [null, M.spalla(0.16, -0.62, -0.1), M.spalla(0.16, -0.62, -0.1), M.spalla(0.2, -0.5, 0.1), M.spalla(0.2, -0.5, 0.1), null] },
    // she glides up with her head bowed, no hands, no sound; the eyes come up over the edge of the picture and stay there
    lunge2: { t: [0.5, 0.6, 0.5, 0.8, 1.1, 0.5], lento: 1, fermo: 1, f: [a(0, -0.03, 0.02), a(0, -0.1, 0.04), a(0, -0.1, 0.04), [0, -0.24, -0.36], [0, -0.115, -0.27], [0, -0.75, -0.42]], h: [[0, 0.25, 0], [0, 0.6, 0], [0, 0.6, 0.1], [0, 0.45, 0], [0, 0.22, 0.05], [0, 0.5, 0]], jaw: [0.5, 0.3, 0.3, 0.3, 0.3, 0.3], y: [0.965, 0.93, 0.93, 0.85, 0.87, 0.6] },
  },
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
  const K1 = [0.4, 0.75, 0.45, 0.45, 1.3, 0.55], K2 = [0.35, 0.65, 0.5, 0.3, 1.15, 0.6];
  const d = bipedDef({
    fps: 9, speed: 0.45, runSpeed: 1.5, more: ['lunge', 'lunge2'],
    recita: {
      // it holds the head up to look at you from above, then lets it hang before your eyes, swinging by the hair, mouth shut
      lunge: { t: K1, lento: 1, f: [a(0, 0, 0), a(0, -0.06, -0.14), a(0, -0.06, -0.14), a(0, -0.12, 0.16), a(0, -0.14, 0.22), a(0, 0, 0)], c: [[0, 0.15, 0], [-0.3, 0, 0.15], [-0.3, 0, 0.15], [-0.15, 0.3, 0.05], [-0.15, 0.35, 0.05], [0, 0.15, 0]], extra: (c, B, P, z) => B.testa(c, B, P, z, 1) },
      // the other arm is out of the way, the head hangs low and watches: what reaches your face is the hand that grows on the neck
      lunge2: { t: K2, f: [a(0, 0, 0), a(0, -0.16, -0.14), a(0.02, -0.14, -0.14), [-0.02, 0.06, -0.3], [-0.02, 0.1, -0.21], a(0, -0.05, -0.05)], c: [[0, 0.15, 0], [0, 0, 0.1], [0, 0, 0.16], [0, 0.5, 0], [0, 0.55, 0], [0, 0.15, 0]], n: [[0, 0.2, 0], [0, -0.4, 0], [0.2, -0.45, 0.3], [0, 0.75, 0], [0, 0.6, 0.15], [0, 0.2, 0]], h: [[0, 0.2, 0], [0, -0.4, 0], [0.2, -0.45, 0.3], [0, 0.5, 0], [0, 0.4, 0.2], [0, 0.2, 0]], extra: (c, B, P, z) => B.testa(c, B, P, z, 2) },
    },
    cfg: { paint, hand: 1.12, bones: { 'upperarm01.L': [1.55, 0.95], 'lowerarm01.L': [1.6, 0.9], 'upperarm01.R': [0.9, 1.12], 'lowerarm01.R': [0.85, 1.1], 'lowerleg01.R': [0.97, 0.85], 'foot.L': [1.1, 1.1] }, keep: (i, cls, sd, p) => cls !== 2 && p.y < 1.5, cap: [58, 59, 52],
      sculpt(p, i, f) { F.hunch(p, f, 0.8); if (f.cls < 2 && p.y > 1.43 && Math.abs(p.x) < 0.09) { const k = lerp(1, 0.3, ss(1.43, 1.475, p.y)); p.x *= k; p.z = 0.01 + (p.z - 0.01) * k; p.y -= 0.035 * ss(1.44, 1.5, p.y); } } },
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
        sacco.tube([B.chest(V(0, 0.02, 0.005)), B.bonePos('neck01').addScaledVector(ud, 0.012), nb.clone().addScaledVector(ud, 0.005), nb.clone().addScaledVector(ud, 0.05)], (s, th) => (lerp(0.12, 0.072, ss(0, 0.5, s)) - 0.048 * ss(0.62, 0.95, s)) * (1 + 0.05 * s * Math.sin(th * 11)), V(-1, 0, 0).applyQuaternion(B.Qw[5]));
        Hn.socket(1, nb, Hn.handQ(1, ud, fd), 'wrist'); Hn.fingers(1, [0.3, 0, 0, 0, 0].map((a, k) => 0.35 + 0.35 * Math.sin(c.t * 2.6 - k * 0.8) + (o.grab || 0)), 0.9);
        c.face.copy(X.head);
      };
      // the carried head in the two lunges
      B.testa = (c0, B2, P, z, n) => {
        const T = z.T, h0 = V(0.3, 1.66, 0.36), pend = z.vivo * Math.sin((z.ts - z.b[3]) * 3.3) * (1 - 0.4 * z.h), uno = n === 1;
        const p = uno ? z.K([h0, V(0.28, 1.7, 0.4), V(0.3, 1.98, 0.3), V(0.27, 1.99, 0.34), V(T.x, T.y + 0.04, T.z - 0.44), V(T.x, T.y + 0.03, T.z - 0.36), V(0.32, 1.6, 0.4)]) : z.K([h0, V(0.3, 1.6, 0.4), V(0.36, 1.2, 0.3), V(0.36, 1.18, 0.3), V(T.x + 0.16, T.y - 0.28, T.z - 0.56), V(T.x + 0.13, T.y - 0.24, T.z - 0.5), h0]);
        p.add(z.trema(1, 0.6)); const up = V((uno ? 0.28 : 0.1) * pend + (uno ? 0 : 0.35 * z.k * (1 - z.f)), 1, -0.05).normalize(); if (uno) { p.x -= 0.09 * pend; p.y += 0.012 * pend * pend; }
        X.look[1] = z.K([0.3, 0, 0, 0, uno ? 0.5 : 0, uno ? -0.25 : 0, 0]) + (uno ? 0.3 * Math.sin((z.ts - z.b[3]) * 2.1) * z.vivo : 0); X.look[2] = z.K([0, 0.1, uno ? -0.1 : 0.2, uno ? 0.5 : 0.2, 0, 0, 0]);
        Hd.m.jaw = z.K(uno ? [0.1, 0.15, 0.05, 0.02, 0.03, 0.06, 0.1] : [0.1, 0.1, 0.25, 0.1, 0.35, 0.6, 0.1]); X.opt = { pos: p, up, grab: uno ? 0.1 : z.K([0, 0, 0.5, -0.3, -0.25, 0.25, 0]), to: uno ? null : T };
        P.arm[1] = { p: p.clone().addScaledVector(up, 0.215).add(V(0.01, 0.02, -0.09)), pole: V(0.85, uno ? 0.1 : -0.4, -0.5), o: { dir: V(-0.1, -0.35, 1), nrm: V(0, -1, -0.3), curl: 0.62 } };
        if (!uno) P.arm[-1] = { p: z.K([1, 2, 3, 4, 5, 6, 7].map((_, i) => B2.shoulder(-1).add(i > 1 && i < 6 ? V(-0.12, -0.3, -0.3) : V(-0.07, -0.55, 0.05)))), pole: V(-0.5, 0.2, -1), o: { curl: 0.5 } };
        c0.E(z.b[1] + 0.1, 'cloth'); if (uno) { c0.E(z.b[4] + 0.5, 'cloth'); c0.E(z.b[4] + 1.0, 'cloth'); } else c0.E(z.b[3] + 0.2, 'hand', { side: 1 });
      };
      return (c, B, st) => { if (st !== 'lunge' && st !== 'lunge2') { Hd.m.jaw = X.jaw || 0; X.draw(c, {}); } else X.draw(c, X.opt); };
    },
    ov(c, st, ov, api) {
      const X = api.ctx.x, sw = LOCO[st] ? 1 : 0, sc = Math.sin(c.t * 0.9), z = sw ? 0.5 : 0.36, e = st === 'reveal' ? ss(0, 0.9, c.ts) : 0, u = st === 'unfold' ? ss(0.5, 1, c.ts / 2.6) : 1, yb = ov.yaw || 0;
      X.jaw = 0.1 + 0.8 * e; X.look[1] = 0.75 * Math.sign(sc) * ss(0.1, 0.5, Math.abs(sc)) * (1 - e); X.look[2] = 0.2 * noise(c.t * 0.5, 9);
      const h = V(0.3 + 0.16 * sc * (1 - e), lerp(0.75, 1.72 + 0.05 * Math.sin(c.t * 1.9) + 0.06 * e, u), z + 0.12 * e); ry(h, yb); if (ov.at) h.add(V(ov.at.x - 0.05, 0, ov.at.z + 0.2));
      ov.arm[1] = { p: h, pole: ry(V(0.7, -0.5, -0.6), yb), o: { dir: ry(V(-0.2, 0.05, 1), yb), nrm: V(0, -1, 0), curl: 0.62 } };
      if (st === 'peek') { ov.arm[1].p.set(c.door.hw - 0.1 - 0.16 * ss(0.3, 1.1, c.ts), 1.72, c.door.z + 0.24); X.look[1] = 0; X.jaw = 0.25; }
      ov.sp[2] += 0.1; if (sw) c.P(2.4, 'crack', {}, 0.7);
    },
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = durata(K1); d.durations.lunge2 = durata(K2); d.tempi = { lunge: tempiDi(K1), lunge2: tempiDi(K2) };
  return { ...d, meta: { nome: 'Il Cucito', descrizione: 'Cucito con i pezzi sbagliati: la testa la porta in mano come una lanterna, e sul collo ha una mano che tasta l\'aria.', altezza: 1.85, posto: 'porta' } };
})();

// ------------------------------------------------------------------ mani: a body that hangs limp from six long arms and walks on their hands
OLD.mani = (() => {
  const K1 = [0.35, 0.75, 0.4, 0.4, 1.15, 0.6], K2 = [0.3, 0.9, 0.5, 0.45, 1.15, 0.6];
  return { ...custom({
    fps: 10, speed: 0.55, runSpeed: 2.0, S: 0.72, heavy: false, states: ['idle', 'approach', 'walk', 'run', 'retreat', 'unfold', 'reveal', 'peek', 'lunge', 'lunge2'], durations: { lunge: durata(K1), lunge2: durata(K2) }, tempi: { lunge: tempiDi(K1), lunge2: tempiDi(K2) },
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
          // lunge: the hands arrive one by one and close round your head like a cage; then the face comes in through the gap. lunge2: it climbs, hangs the body from the ceiling like washing, lets it down in front of you, and the dead head lifts
          const T = c.target, two = st === 'lunge2', F0 = V(0, 1.05, 0.32); b = fasi(c, two ? K2 : K1, { lento: two }); k = b.k;
          face = (two ? b.K([F0, V(0, 1.12, 0.3), V(0, 2.12, 0.42), V(0, 2.08, 0.44), V(T.x, T.y + 0.16, T.z - 0.5), V(T.x, T.y + 0.03, T.z - 0.34), V(0, 2.5, 0.5)]) : b.K([F0, V(0, 1.15, 0.3), V(0, 1.22, -0.05), V(0.04, 1.26, -0.02), V(T.x, T.y - 0.05, T.z - 0.72), V(T.x, T.y - 0.01, T.z - 0.33), V(0, 1.1, 0.25)])).add(b.trema(1));
          pitch = two ? b.K([0.5, 0.4, 1.0, 1.0, 1.35, 1.3, 1.1]) : b.K([0.5, 0.35, -0.1, -0.15, 0.45, 0.5, 0.5]);
          hdp = two ? b.K([0.6, 0.2, 0.5, 0.5, 0.55, -1.45, 0.3]) : b.K([0.6, -0.3, 0.1, 0.1, -0.55, -0.6, 0.4]); hdr = two ? b.K([0.35, 0.2, 0, 0, -0.1, 0.4, 0]) + 0.1 * Math.sin(c.t * 2) * b.vivo : b.K([0.35, 0, 0.5, -0.5, 0.15, -0.15, 0.3]); hdy = 0;
          jaw = two ? b.K([0.15, 0.1, 0.1, 0.1, 0.2, 0.3, 0.1]) : b.K([0.15, 0.2, 0.05, 0, 0.1, 0.9, 0.2]); high = two ? b.K([0, 0, 1, 1, 1, 1, 1]) : 0; grab = two ? 0 : 1;
          if (two) for (let n = 0; n < 6; n++) c.E(b.b[1] + 0.12 * (n + 1), 'hand', { side: n % 2 ? -1 : 1 }); else for (let n = 0; n < 4; n++) c.E(b.b[3] + 0.1 + n * 0.09, 'hand', { side: n % 2 ? -1 : 1 });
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
            if (two && high > 0) { { const e = clamp(b.K([0, 0, 1, 1, 1, 1, 1], -0.02 * n) ); T.lerp(V(a.s * hw * 0.85, c.room.h - 0.03, a.z0 + 0.25), e); T.y = Math.min(T.y, c.room.h - 0.03); } nrm = V(0, 1, 0); dir = V(a.s * 0.4, 0.05, 0.9); pole = V(a.s * 1, -0.6, -0.2); planted = high >= 1 && b.i > 1; }
            if (!two && a.r === 0) { const e = b.K([0, 0, 1, 1, 1, 1, 0]); T.lerp(V(a.s * 0.6, 1.9, 0.25), e); if (e > 0) planted = false; }
            if (grab > 0 && a.r < 2) { const e = b.K([0, 0, 0, 0.06, 1, 1, 0], n * 0.07), g = V(t.x + a.s * [0.155, 0.13][a.r], t.y + [0.3, -0.27][a.r] - 0.03 * b.h * (a.r ? -1 : 1), t.z - [0.34, 0.33][a.r]); T.lerp(g, e); if (e > 0.25) { dir = a.r ? V(-a.s * 0.35, 1, 0.08) : V(-a.s * 0.45, -1, 0.08); nrm = V(-a.s * 0.15, 0, 1); pole = V(a.s * 1, [0.7, -0.5][a.r], -0.4); curl = 0.12 + 0.18 * b.h + 0.12 * noise(c.t * 8, n); } if (e > 0.02) planted = false; }
          }
          B.chest(a.off, sh); a.B.looseArm(a.s, sh, T, pole, { dir, nrm, curl, spread: 1 });
          a.c.p.copy(T); a.c.planted = planted && (st !== 'unfold' || fold === 0);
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
  const K1 = [0.35, 0.75, 0.45, 0.28, 1.25, 0.55], K2 = [0.4, 0.8, 0.5, 0.7, 1.1, 0.5], skin = '#7d7365';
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
      lunge(c, B, api) {   // coils back, misses you on purpose, and comes back from the side: an ear, a cheek, then the eye
        const z = fasi(c, K1), T = z.T, X = api.ctx.x, y = Math.min(T.y, 1.7), p = z.K([V(0.1, 1.9, 0.38), V(0, 1.78, 0.5), V(-0.14, 1.95, -0.08), V(-0.18, 1.9, -0.04), V(T.x + 0.17, y + 0.0, T.z - 0.26), V(T.x + 0.085, y - 0.01, T.z - 0.27), V(0, 1.9, 0.3)]).add(z.trema(1)), q = z.h * (1 - z.f), o = z.k * (1 - z.f);
        gaitPose(B, api.G, 0, 0, { pitch: -0.14 * z.an * (1 - z.k) + 0.18 * o, sp: [0, 0.25 * z.an * (1 - z.k) - 0.2 * o, 0], arm: { 1: { add: V(0.1 * o, 0.12 * o, -0.16 * o), o: { curl: 0.1, spread: o } }, [-1]: { add: V(-0.1 * o, 0.12 * o, -0.16 * o), o: { curl: 0.1, spread: o } } } });
        X.H.m.jaw = z.K([0.1, 0.05, 0.1, 0, 0, 0.16, 0]); c.E(z.b[1] + 0.3, 'crack'); c.E(z.b[2] - 0.1, 'crack'); c.E(z.b[4] + 0.3, 'crack');
        const g = z.K([0, 0, 0.3, 0.5, -1.45, -0.35, 0]);
        X.draw(c, p, V(0, 1, 0), V(Math.sin(g), z.K([0, -0.1, -0.15, -0.15, 0, 0, 0]), Math.cos(g)).normalize(), z.K([0.2, 0, 0.35, -0.35, 0.1, -0.25, 0]) + 0.05 * z.w(5, 12), z.K([0.12, 0.15, 0.5, 0.52, 0.05, 0.05, 0.12]), z.K([0, 0, 0.55, 0.6, -0.35, -0.3, 0])); void q; return true;
      },
      lunge2(c, B, api) {  // the head sinks, slides along the floor, rises past your face and looks down on you from the top of its own neck
        const z = fasi(c, K2, { lento: 1 }), T = z.T, X = api.ctx.x, p = z.K([V(0.1, 1.9, 0.38), V(0, 1.72, 0.5), V(0.2, 0.3, 0.5), V(0.05, 0.22, T.z - 0.6), V(T.x - 0.02, T.y - 0.05, T.z - 0.44), V(T.x, T.y + 0.15, T.z - 0.33), V(0, 1.9, 0.3)]).add(z.trema(1, 0.7)), o = z.K([0, 0, 1, 1, 0.6, 0.2, 0]);
        gaitPose(B, api.G, 0, 0, { pitch: 0.25 * o }); X.H.m.jaw = z.K([0.1, 0.05, 0, 0, 0.02, 0.9, 0.1]); c.E(z.b[1] + 0.3, 'cloth'); c.E(z.b[2], 'drag', { side: 1 }); c.E(z.b[3] + 0.3, 'crack');
        const g = z.K([0, 0.1, -0.1, 0.5, 0.15, -0.75, 0]);
        X.draw(c, p, V(0, 1, 0), V(T.x * 0.3 - p.x * 0.5, g, 1).normalize(), z.K([0.2, 0.1, 1.2, 1.4, 0.5, -0.1, 0]) + 0.05 * z.w(5, 12), z.K([0.12, 0.1, 0.35, 0.3, 0.1, -0.15, 0.12]), z.K([0, 0, 0.25, 0.2, 0.35, 0.45, 0])); return true;
      },
    },
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = durata(K1); d.durations.lunge2 = durata(K2); d.tempi = { lunge: tempiDi(K1), lunge2: tempiDi(K2) };
  return { ...d, meta: { nome: 'Lo Stirato', descrizione: 'Il corpo resta indietro. La testa arriva molto prima, in cima a un collo di un metro e mezzo, e sta ferma nell\'aria mentre lui cammina.', altezza: 1.95, posto: 'porta' } };
})();

// ------------------------------------------------------------------ soffitto: crawls on the ceiling, belly up against it, head hanging back
OLD.soffitto = (() => {
  const K1 = [0.35, 0.6, 0.45, 0.32, 1.15, 0.65], K2 = [0.35, 0.85, 0.55, 0.3, 1.15, 0.5], S = 0.84;
  return { ...custom({
    fps: 12, speed: 0.6, runSpeed: 2.4, S, states: ['idle', 'approach', 'walk', 'run', 'retreat', 'unfold', 'reveal', 'lunge', 'lunge2'], durations: { lunge: durata(K1), lunge2: durata(K2) }, tempi: { lunge: tempiDi(K1), lunge2: tempiDi(K2) },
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
          // lunge: lets go with the hands and swings down like a bat, mouth wide, upside down, then sways there. lunge2: the hair comes down first, then ten fingers over the top of the picture, and only the eyes
          const two = st === 'lunge2', F0 = V(0, H - 0.62, 0.42); b = fasi(c, two ? K2 : K1); k = b.k; const sw = b.vivo * Math.sin((c.ts - b.b[3]) * 3.1);
          pin = two ? b.K([F0, F0.clone().add(V(0, 0.02, 0)), V(0, T.y + 0.72, T.z - 0.5), V(0, T.y + 0.66, T.z - 0.48), V(T.x, T.y + 0.17, T.z - 0.36), V(T.x, T.y + 0.13, T.z - 0.31), V(0, H + 0.1, 0.5)]) : b.K([F0, F0.clone().add(V(0, 0.04, 0.02)), F0.clone().add(V(0, 0.16, -0.25)), F0.clone().add(V(0, 0.13, -0.22)), V(T.x, T.y - 0.02, T.z - 0.38), V(T.x, T.y - 0.01, T.z - 0.3), F0]); pin.add(b.trema(1)); if (!two) pin.x += 0.045 * sw;
          rel = two ? b.K([0, 0, 0.9, 0.9, 1, 1, 0.6]) : b.K([0, 0, 0, 0, 1, 1, 0]); pit = rel * 0.95; jaw = two ? b.K([0.12, 0.05, 0.05, 0, 0.02, 0.05, 0]) : b.K([0.12, 0.2, 0.1, 0.05, 1, 0.8, 0.2]); nk = lerp(-0.75, -0.25, rel); hd = lerp(-0.95, -0.38, rel); hr = two ? b.K([0.2, 0, 0.3, -0.3, 0.06, -0.06, 0]) : b.K([0.2, 0.1, 0.5, -0.5, -0.15, 0.15, 0]) + 0.12 * sw; hr += 0.05 * b.w(5, 12);
          if (two) { c.E(b.b[1] + 0.3, 'cloth'); c.E(b.b[2] + 0.1, 'hand', { side: 1 }); c.E(b.b[3] + 0.25, 'hand', { side: -1 }); } else c.E(b.b[3], 'hand', { side: 0 }); c.E(b.b[1] + 0.5, 'crack');
        }
        // pit tips the body from flat against the ceiling to hanging head down
        q.copy(qc); q1.setFromEuler(e.set(pit, yw, rl, 'YXZ')); q.premultiply(q1);
        B.m.jaw = jaw; B.torso({ root: V(0, H - drop, zr), q, sp, nk: [nk, 0, 0], hd: [hd, 0, hr], pin: pin || undefined });
        for (const s of [1, -1]) {   // local +x is on the world's -x side here
          const wx = -s; let cy = cyc(c.d, ST, s > 0 ? 0.05 : 0.55, be), lift = loco && !cy.st ? 0.16 * Math.sin(PI * cy.u) : 0;
          const h = V(wx * (0.5 - 0.28 * fold), H - 0.035 - lift, 0.42 - 0.25 * fold + (loco ? cy.z : 0)), hp = V(wx * 0.9, -1, 0.1), ho = { dir: V(wx * 0.5, 0.05, 0.9), nrm: V(0, 1, 0), curl: 0.14, spread: 1 };
          if (b && rel > 0) { const two = st === 'lunge2', e = two ? b.K([0, 0, 0, wx > 0 ? 0.75 : 0.1, 1, 1, 0]) : b.K([0, 0, 0, 0, 1, 1, 0], 0.06), g = two ? V(T.x + wx * 0.075, T.y + 0.285 - 0.02 * b.h, T.z - 0.26) : V(T.x + wx * 0.34, T.y - 0.25 + 0.03 * Math.sin(c.t * 2 + s), T.z - 0.5); h.lerp(g, clamp(e)); ho.curl = two ? 0.42 - 0.2 * b.h + 0.1 * noise(c.t * 7, s) : 0.25; if (rel > 0.3) { ho.dir = V(-wx * 0.15, -1, 0.08); ho.nrm = V(-wx * 0.15, 0, 1); hp.set(wx, 0.3, -0.8); } }
          B.arm(s, h, hp, ho); hc[s].p.copy(h); hc[s].planted = !(b && rel > 0) && (!loco || cy.st) && (st !== 'unfold' || fold === 0);
          cy = cyc(c.d, ST, s > 0 ? 0.62 : 0.12, be); lift = loco && !cy.st ? 0.13 * Math.sin(PI * cy.u) : 0;
          const f = V(wx * (0.4 - 0.15 * fold), H - 0.085 - lift, -0.72 + 0.3 * fold + (loco ? cy.z : 0)); B.ik('leg', s, f, V(wx * 0.8, -1, 0.25));
          Q1.copy(qB(V(-1, 0, 0), V(0, -1, 0), V(0, 0, 1))).premultiply(q1.setFromAxisAngle(V(0, 1, 0), wx * 0.6)); B.Qw[BI[s > 0 ? 'foot.L' : 'foot.R']].copy(Q1);
          fc[s].p.copy(f); fc[s].planted = (!loco || cy.st) && (st !== 'unfold' || fold === 0);
        }
        hair(); te(); c.face.copy(B.face());
      };
    },
  }), meta: { nome: 'Quello sul Soffitto', descrizione: 'Cammina sul soffitto con la pancia in su. La testa pende all\'indietro, capovolta, e ti guarda tra i capelli. Si muove a scatti improvvisi.', altezza: 2.6, posto: 'corridoio' } };
})();

// ------------------------------------------------------------------ lenzuolo: a bed sheet with more than one person under it
OLD.lenzuolo = (() => {
  const K1 = [0.35, 0.7, 0.45, 0.35, 1.25, 0.6], K2 = [0.3, 0.55, 0.65, 0.8, 1.1, 0.5], SH = '#7f7c72', RS = ramp(SH);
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
    recita: {
      // it breathes in until the hem leaves the floor; two palms press through first, then the face, and the mouth sucks the cloth
      lunge: { t: K1, f: [a(0, 0, 0), a(0, 0.06, -0.12), a(0.02, 0.05, -0.12), [0, -0.04, -0.58], [0, -0.01, -0.32], a(0, -0.15, -0.05)], h: [[0, 0.05, 0.1], [0, -0.25, 0.1], [0, -0.1, 0.45], [0, 0.35, 0.1], [0, -0.05, -0.12], [0, 0.4, 0]], arm: [M.spalla(0.02, -0.28, 0.3, { d: [0, 0.8, 0.5], n: [0, -0.3, 1], sp: 1 }), M.spalla(0.05, -0.2, 0.28, { d: [0, 1, 0.3], n: [0, 0, 1], sp: 1 }), M.spalla(0.05, -0.2, 0.3, { d: [0, 1, 0.3], n: [0, 0, 1], sp: 1 }), M.vetro(0.11, -0.16, -0.33), M.vetro(0.135, -0.26, -0.33), M.spalla(0.02, -0.28, 0.3, { d: [0, 0.8, 0.5], n: [0, -0.3, 1], sp: 1 })], suoni: [[1, 0.1, 'cloth'], [3, 0.3, 'cloth'], [4, 0.3, 'breath'], [4, 0.75, 'breath']] },
      // it empties: a sheet on the floor. Then something stands up inside it, too close, until the cloth is all there is
      lunge2: { t: K2, lento: 1, f: [a(0, 0, 0), a(0, -0.95, 0.2), a(0, -0.98, 0.22), [0.02, -0.12, -0.4], [0, 0.05, -0.235], [0, -1.0, -0.6]], h: [[0, 0.2, 0], [0, 0.7, 0.2], [0, 0.7, 0.2], [0, 0.35, 0.2], [0, -0.1, 0.0], [0, 0.6, 0]], y: [0.95, 0.34, 0.3, 0.86, 0.92, 0.3], arm: [M.spalla(0.02, -0.28, 0.3), M.spalla(0.0, -0.3, 0.25), M.spalla(0.0, -0.3, 0.25), M.spalla(0.0, -0.3, 0.25), M.spalla(0.02, -0.3, 0.25), M.spalla(0.0, -0.3, 0.25)], suoni: [[1, 0.2, 'cloth'], [2, 0.05, 'step', { side: 0, heavy: true }], [3, 0.1, 'cloth']] },
    },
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
        const br = Math.sin(c.t * TAU / 3.4 - 1.2), loco = LOCO[st], sc = st === 'lunge' || st === 'lunge2', z = api.z; if (z) { const u1 = st === 'lunge'; X.k = z.K([0, 0, 0, 0, 1, 1, 0]); X.up = u1 ? z.K([0, 0, 0.16, 0.14, 0.05, 0.05, 0]) : 0; const res = z.tiene ? 0.5 + 0.5 * Math.sin((c.ts - z.b[4]) * 8) : 0; A.m.urlo = clamp(u1 ? z.K([0.3, 0.2, 0.1, 0.1, 0.5, 0.65, 0.2]) + 0.35 * res : z.K([0.3, 0.1, 0, 0, 0.05, 0.35, 0])); } const k = X.k || 0;
        // the second one leans out of the first one's side, half a beat late, on its own pair of feet
        const r = A.Pw[0], d2 = c.d - 0.16, a = loco ? 1 : 0, feet = {}; const ro = V(r.x + 0.15, B2.hip * 0.84 + 0.015 * br, r.z - 0.16);
        if (st === 'peek') ro.x = r.x - 0.1; const yb = st === 'turn' ? 0 : 0;
        for (const s of [1, -1]) { const g = api.G, cy = cyc(d2, g.S, s > 0 ? 0.3 : 0.8, 0.7); feet[s] = { ball: V(ro.x + s * 0.1 - (r.x - 0) * (a ? 0 : 0), a && !cy.st ? 0.04 * Math.sin(PI * cy.u) : 0, -0.1 + (a ? cy.z : 0)), yaw: s * 0.5, pitch: 0, planted: (!a || cy.st) && st !== 'peek' && !(z && z.f > 0), prova: !!z }; feet[s].ball.x = 0.2 + s * 0.12 + (st === 'peek' ? r.x - 0.1 : 0); if (st !== 'peek' && !loco) feet[s].ball.z = r.z * 0 - 0.1; }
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
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = durata(K1); d.durations.lunge2 = durata(K2); d.tempi = { lunge: tempiDi(K1), lunge2: tempiDi(K2) };
  return { ...d, meta: { nome: 'Sotto il Lenzuolo', descrizione: 'Un lenzuolo in piedi. Sotto spingono due facce e troppe mani; da sotto l\'orlo spuntano quattro piedi.', altezza: 1.85, posto: 'porta' } };
})();

// ------------------------------------------------------------------ tremito: the body does not move at all. The head moves too fast to see
OLD.tremito = (() => {
  const K1 = [0.35, 0.85, 0.4, 0.14, 1.3, 0.5], K2 = [0.5, 0.5, 0.5, 0.1, 1.35, 0.5];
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
      lunge(c, B, api) {   // it shakes harder and harder, stops dead - and is there, three faces in one
        const X = api.ctx.x, z = fasi(c, K1), T = z.T, F0 = api.F0, q = z.ts >= z.b[3] + 0.05 && z.ts < z.b[5] + 0.12, memo = X.qui === 'a' + q && c.n ? X.memo : (X.memo = {}), f = q ? V(T.x, T.y - 0.03, lerp(T.z - 0.4, T.z - 0.31, z.h)).add(z.trema(1)) : F0.clone().add(V(0, -0.1 * z.an * (q ? 0 : 1), -0.05 * z.an));
        X.a = z.i === 2 ? 0 : z.i < 2 ? 1 + 0.5 * z.an : q ? 0.3 + 0.75 * ss(0.15, 0.9, z.h) : 1; B.m.jaw = q ? 0.35 + 0.65 * z.h : 0; c.E(z.b[2] + 0.02, 'breath'); c.E(z.b[3] + 0.05, 'step', { side: 0, heavy: true }); for (const x of [0.3, 0.5, 0.68, 0.84]) c.E(z.b[1] * 1 + z.t[1] * x, 'crack');
        pinPose(B, { memo, face: f, hd: [q ? 0 : 0.25 * z.an, 0, q ? 0.18 : 0], arm: q ? { 1: { p: V(T.x + 0.36, T.y - 0.62, T.z - 0.5), pole: V(1, 0, -1), o: { curl: 0.1, spread: 1 } }, [-1]: { p: V(T.x - 0.36, T.y - 0.62, T.z - 0.5), pole: V(-1, 0, -1), o: { curl: 0.1, spread: 1 } } } : undefined }); if (X.qui !== 'a' + q) { X.qui = 'a' + q; if (c.n) B.contacts.footL.planted = B.contacts.footR.planted = false; } return true;
      },
      lunge2(c, B, api) {  // closer every time you blink, and every time more still. At the end nothing moves but the eyes; then the head goes off like a bell
        const X = api.ctx.x, z = fasi(c, K2, { lento: 1 }), T = z.T, F0 = api.F0, via = z.ts > z.b[5] + 0.15, n = via ? 0 : z.ts >= z.b[3] + 0.05 ? 3 : z.ts >= z.b[2] ? 2 : z.ts >= z.b[1] ? 1 : 0, memo = X.qui === 'b' + n && c.n ? X.memo : (X.memo = {});
        const f = [F0, V(T.x - 0.2, F0.y - 0.04, lerp(F0.z, T.z - 0.5, 0.35)), V(T.x + 0.15, F0.y - 0.1, T.z - 0.68), V(T.x - 0.02, T.y + 0.0, T.z - 0.235)][n].clone(), sc = n === 3 && z.h > 0.78;
        X.a = n === 0 ? 1 : n === 3 ? (sc ? 1.1 : 0) : 0.12; B.m.jaw = sc ? 1 : 0; if (sc) f.add(z.trema(1, 2)); c.E(z.b[1], 'step', { side: 1 }); c.E(z.b[2], 'step', { side: -1 }); c.E(z.b[3] + 0.05, 'step', { side: 0, heavy: true }); c.E(z.b[4] + z.t[4] * 0.78, 'crack');
        pinPose(B, { memo, face: f, hd: [n === 3 ? 0.05 : 0, 0, [0, 0.3, -0.45, 0][n]] }); if (X.qui !== 'b' + n) { X.qui = 'b' + n; if (c.n) B.contacts.footL.planted = B.contacts.footR.planted = false; } return true;
      },
    },
  });
  d.scare = ['lunge', 'lunge2']; d.durations.lunge = durata(K1); d.durations.lunge2 = durata(K2); d.tempi = { lunge: tempiDi(K1), lunge2: tempiDi(K2) }; d.durations.reveal = 1.6;
  return { ...d, warp: (D) => Math.floor(D / 0.34 + 1e-6) * 0.34, blend: 0, meta: { nome: 'Il Tremito', descrizione: 'Il corpo è immobile. La testa si agita così forte che le facce sono tre. Quando si ferma, è già più vicino.', altezza: 1.78, posto: 'porta' } };
})();
