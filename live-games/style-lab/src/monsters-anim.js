// Monster animation kit (round 2): procedural outfits and face sculpts for the base mesh, the biped gait
// with world-locked feet, the shared jumpscare choreographies and the generic biped state machine.
import { recita, durata, tempiDi } from './monsters-atto.js';
import { arti } from './monsters-posa.js';
import { V, clamp, ss, lerp, fr, noise, hash, TAU, ramp, tone, cyc, makeBody, makeGrid, makeChain, MARK } from './monsters-rig.js';

export const snap = (x) => { x = clamp(x); const s = 1 - (1 - x) ** 3; return s + Math.sin(x * Math.PI) * 0.12 * (1 - x); };   // fast in, small overshoot
const ry = (v, yaw) => { const c = Math.cos(yaw), s = Math.sin(yaw), x = v.x * c + v.z * s; v.z = -v.x * s + v.z * c; v.x = x; return v; };

export const MOUTH = [27, 22, 18];   // inside of every mouth, behind the lips: near-black brown, never red

// ------------------------------------------------------------------ outfit painter (canonical space of the base mesh)
export function outfit(o0) {
  const o = { skin: '#8d887c', top: '#55524c', bottom: '#2b2a2e', shoes: '#181513', sleeve: 1.02, hem: 0.1, waist: 1.0, neckline: 1.45, vneck: 0, hair: null, hairline: 0, crown: 0.1, eyes: 'black', lips: 0.1, socket: 0.3, tie: null, buttons: false, stripes: 0, stain: 0, gown: null, grime: 0.25, collar: false, bare: false, ...o0 };
  const RS = ramp(o.skin), RT = ramp(o.top), RB = ramp(o.bottom), RSH = ramp(o.shoes || '#000'), RH = ramp(o.hair || '#000'), RTI = ramp(o.tie || '#000'), RW = ramp('#c9c4b2'), DK = [13, 9, 11], PIN = [236, 230, 204];
  const paint = (s) => {
    if (o.custom) { const r = o.custom(s); if (r) return r; }
    const w = s.w, ax = Math.abs(s.x), n = noise(s.x * 37 + s.y * 91, 3) * 0.5 + noise(s.z * 53 - s.y * 29, 7) * 0.5;
    let v = 0.6 - s.cav * (s.w[0] + s.w[3] + s.w[5] > 0.6 && !o.bare ? 0.7 : 1.7) + n * 0.06 + s.ny * 0.07 - o.grime * ss(0.3, 0, s.y);
    const headish = w[1] + w[2], armish = w[3] + w[4], legish = w[5] + w[6];
    if (headish > 0.5) {
      if (s.mouth > 0.45 && o.mouth === 'skin') return DK;
      if (s.mouth > 0.45) { const d = clamp((0.158 - s.z) / 0.05); return [lerp(MOUTH[0], 6, d) | 0, lerp(MOUTH[1], 5, d) | 0, lerp(MOUTH[2], 4, d) | 0]; }
      if (s.eye > 0.5 && o.eyes !== 'skin') {
        const de = Math.hypot(ax - MARK.eye.x, s.y - MARK.eye.y);
        if (o.eyes === 'black') return DK;
        if (o.eyes === 'pin') return de < 0.0042 && s.z > 0.135 ? PIN : DK;
        if (o.eyes === 'white') return tone(RW, 0.7 - de * 30 - (de < 0.0075 ? 0.06 : 0) - 0.25 * ss(0.55, 0.9, Math.abs(noise(s.x * 420 + s.y * 260, 19))), s.px, s.py);
        return de < 0.004 ? DK : de < 0.0085 ? tone(ramp(o.iris || '#3a2c20'), 0.5, s.px, s.py) : tone(RW, 0.8 - de * 10, s.px, s.py);
      }
      if (o.hair) {
        const thr = (s.z > 0.1 ? 1.722 : lerp(1.722, 1.545, ss(0.1, -0.035, s.z))) + o.hairline + (ax > 0.07 && s.z > 0.02 ? 0.02 : 0);
        // strands combed back from the forehead; the edge thins out into stubble instead of stopping
        const ang = Math.atan2(s.x, s.z - 0.04), str = noise(ang * 30, 5) * 0.6 + noise(ang * 74, 6) * 0.4, e = s.y - thr - (s.z > 0.06 ? 0.012 * ss(0.022, 0.05, ax) : 0) - str * 0.007;
        if (w[2] > 0.5 && e > -0.016) {
          const den = ss(-0.016, 0.012, e); if (den > 0.25 + 0.6 * hash(s.px * 3.7 + s.py * 11.3)) return tone(RH, 0.42 + 0.24 * str + 0.16 * ss(1.77, 1.7, s.y) - s.cav, s.px, s.py);
          v -= 0.42 * den;
        }
      }
      if (w[2] > 0.5) v -= o.crown * ss(1.655, 1.74, s.y);
      if (s.z > 0.09 && w[2] > 0.5) {
        v -= o.socket * ss(0.034, 0.008, Math.hypot(ax - MARK.eye.x, (s.y - MARK.eye.y) * 1.25));
        if (ax < 0.03 && Math.abs(s.y - 1.566) < 0.011 && s.z > 0.15) v -= o.lips;
        const dy = s.y - MARK.eye.y, ag = o.age == null ? 0.5 : o.age;
        v -= ag * 0.3 * ss(0.006, 0, Math.abs(Math.hypot(ax - 0.033, dy - 0.004) - 0.027)) * ss(0.004, -0.01, dy);                            // bags under the eyes
        v -= ag * 0.34 * ss(0.0042, 0, Math.abs(ax - 0.019 - (1.596 - s.y) * 0.52)) * ss(1.542, 1.56, s.y) * ss(1.602, 1.588, s.y);               // nasolabial fold
        v -= ag * 0.07 * ss(-0.1, 0.3, noise(s.x * 30, 43)) * ss(0.0026, 0, Math.abs(fr((s.y + 0.1 * ax * ax * 20) * 92) - 0.5) * 0.011) * ss(1.672, 1.682, s.y) * ss(0.055, 0.03, ax) * ss(1.715, 1.7, s.y);   // forehead
        v -= ag * 0.3 * ss(0.0025, 0, Math.abs(ax - 0.006)) * ss(0.012, 0.0, Math.abs(s.y - 1.655));                                         // frown
        v -= (0.1 + ag * 0.24) * ss(0.03, 0.005, Math.hypot((ax - 0.056) * 0.8, s.y - 1.572 - (ax - 0.056) * 0.5));                               // hollow cheek
        v += 0.1 * ss(0.014, 0, Math.hypot((ax - 0.052) * 0.5, s.y - 1.607 - (ax - 0.05) * 0.2));                                              // cheekbone
        if (o.face) v += o.face(s, ax);
      }
      if (s.y < o.neckline + 0.02 || w[2] > 0.3 || !o.turtle) return tone(RS, v, s.px, s.py);
    }
    // clothes
    const fold = 0.09 * noise(s.x * 24 + s.y * 4 - s.z * 9, 21) + 0.06 * noise(s.y * 17 + s.z * 12 + s.x * 7, 23) + (o.stain ? -o.stain * ss(0.1, 0.5, noise(s.x * 9 + s.y * 13, 11) * 0.5 + noise(s.z * 11 - s.y * 7, 13) * 0.5 + 0.2) : 0);
    if (armish > 0.5) {
      const t = ((ax - 0.177) * 0.686 + (1.417 - s.y) * 0.728) / 0.405;
      if (!o.bare && t < o.sleeve) return tone(RT, v + fold - 0.12 * ss(o.sleeve - 0.04, o.sleeve, t), s.px, s.py);
      return tone(RS, v, s.px, s.py);
    }
    if (legish > 0.5) {
      if (w[6] > 0.5 || s.y < 0.085) { if (o.shoes) return tone(RSH, v - 0.1 + (s.y < 0.02 ? -0.2 : 0), s.px, s.py); return tone(RS, v, s.px, s.py); }
      if (o.gown != null && s.y > o.gown) return tone(RT, v + fold, s.px, s.py);
      if (s.y > o.hem + noise(s.x * 70 + s.z * 50, 17) * (o.ragged || 0)) return tone(RB, v + fold * 0.8 - 0.1 * ss(o.hem + 0.03, o.hem, s.y), s.px, s.py);
      return tone(RS, v, s.px, s.py);
    }
    // torso
    if (s.y > o.neckline - Math.max(0, o.vneck * (0.06 - ax)) && ax < 0.088 && !o.turtle) return tone(RS, v, s.px, s.py);
    if (o.bare) return tone(RS, v + (o.bareFn ? o.bareFn(s, ax) : 0), s.px, s.py);
    if (s.y < o.waist && o.gown == null) {
      if (o.belt && s.y > o.waist - 0.03) return tone(ramp(o.belt), v - 0.1, s.px, s.py);
      return tone(RB, v + fold * 0.8, s.px, s.py);
    }
    if (s.nz > 0.2) {
      if (o.lapel && s.y > 1.1) {
        const hw = 0.062 * ss(1.1, 1.44, s.y), e = ax - hw;
        if (e < 0) { if (!(o.tie && ax < 0.012 + 0.016 * ss(1.42, 1.14, s.y))) return tone(RW, v - 0.1 + fold - 0.35 * ss(-0.016, 0, e), s.px, s.py); }
        else if (e < 0.03) v += 0.14 - 0.5 * ss(0.022, 0.03, e);
      }
      if (o.tie && s.y > 1.1 && ax < 0.012 + 0.016 * ss(1.42, 1.14, s.y) * ss(1.09, 1.14, s.y) + (s.y > 1.4 ? 0.01 : 0)) return tone(RTI, v + 0.05, s.px, s.py);
      if (o.buttons) { if (ax < 0.006 && fr(s.y * 13) < 0.22) return tone(RT, v - 0.4, s.px, s.py); if (ax < 0.003) v -= 0.12; }
      if (o.collar && s.y > o.neckline - 0.05 - ax * 0.25) v += 0.16;
    }
    if (o.stripes && fr(s.x * o.stripes + (s.nz < 0 ? 0.5 : 0)) < 0.35) v -= 0.14;
    return tone(RT, v + fold, s.px, s.py);
  };
  // volume of the clothes (metres along the normal), so a dressed body does not read as body paint
  paint.inflate = (p, f) => {
    const ax = Math.abs(p.x), L = o.loose == null ? 1 : o.loose;
    if (f.cls === 0) { if (o.bare || (p.y > o.neckline + 0.005 && ax < 0.088)) return 0; if (p.y < o.waist && o.gown == null) return 0.012 * L; return (0.014 + 0.02 * ss(0.95, 1.12, p.y) * ss(1.3, 1.14, p.y) + 0.012 * ss(1.3, 1.4, p.y)) * L; }
    if (f.cls === 3) { const t = ((ax - 0.177) * 0.686 + (1.417 - p.y) * 0.728) / 0.405; return !o.bare && t < o.sleeve ? (0.011 + 0.006 * ss(0.5, 1, t)) * L : 0; }
    if (f.cls === 5) return p.y > o.hem ? (o.gown != null && p.y > o.gown ? 0.02 : 0.012 + 0.006 * ss(0.5, 0.15, p.y)) * L : 0;
    if (f.cls === 6) return o.shoes ? 0.007 : 0;
    if (f.cls === 2 && o.hair) return 0.006 * ss(0, 0.02, p.y - (p.z > 0.1 ? 1.722 : lerp(1.722, 1.545, ss(0.1, -0.035, p.z))) - o.hairline);   // hair has a little body
    return 0;
  };
  return paint;
}

// ------------------------------------------------------------------ sculpt helpers (canonical space, metres)
const bulge = (p, cx, cy, cz, r, dx, dy, dz) => { const f = ss(r, 0, Math.hypot(p.x - cx, p.y - cy, p.z - cz)); if (f > 0) { p.x += dx * f; p.y += dy * f; p.z += dz * f; } return f; };
export const F = {
  bulge,
  both(p, cx, cy, cz, r, dx, dy, dz) { bulge(p, cx, cy, cz, r, dx, dy, dz); bulge(p, -cx, cy, cz, r, -dx, dy, dz); },
  long(p, f, k, y0 = 1.65) { if (f.hw > 0 && p.y < y0) p.y = y0 - (y0 - p.y) * (1 + k * f.hw); },
  eyes(p, f, depth, r = 0.032) { if (f.hw > 0.5) F.both(p, 0.0335, 1.634, 0.14, r, 0, 0, -depth); },
  cheeks(p, f, k) { if (f.hw > 0.5) F.both(p, 0.05, 1.578, 0.115, 0.042, -k * 0.6, 0, -k); },
  brow(p, f, k) { if (f.hw > 0.5) F.both(p, 0.033, 1.662, 0.14, 0.034, 0, 0, k); },
  skull(p, f, k) { if (f.hw > 0.5 && p.y > 1.64) { const a = ss(1.64, 1.7, p.y) * k; p.x *= 1 + a; p.z = 0.04 + (p.z - 0.04) * (1 + a); p.y += a * 0.03; } },
  jaw(p, f, k) { if (f.hw > 0.5 && p.y < 1.59 && p.z > 0.02) { const a = ss(1.6, 1.54, p.y) * k; p.x *= 1 + a; } },
  // wipe the features: pull the front of the head onto a smooth ovoid, then press shallow hollows back in
  faceless(p, f, k) {
    if (f.hw < 0.5 || p.z < 0.03) return;
    const cx = 0, cy = 1.642, cz = 0.04, rx = 0.09, ryy = 0.128, rz = 0.125, dx = (p.x - cx) / rx, dy = (p.y - cy) / ryy, dz = (p.z - cz) / rz, l = Math.hypot(dx, dy, dz) || 1;
    const m = (f.eye ? 0.72 : f.inMouth ? 0.96 : 1) / l, a = k * ss(0.03, 0.09, p.z) * ss(1.49, 1.53, p.y);
    p.x = lerp(p.x, cx + dx * m * rx, a); p.y = lerp(p.y, cy + dy * m * ryy, a); p.z = lerp(p.z, cz + dz * m * rz, a);
  },
  hunch(p, f, k) { if (f.cls === 0) bulge(p, 0, 1.36, -0.05, 0.2, 0, 0.02 * k, -0.09 * k); },
  belly(p, f, k) { if (f.cls === 0) bulge(p, 0, 1.1, 0.13, 0.17, 0, 0, k); },
  chest(p, f, k) { if (f.cls === 0) bulge(p, 0, 1.3, 0.1, 0.16, 0, 0, k); },
};

// ------------------------------------------------------------------ biped gait with world-locked feet
export const GAIT = { S: 1.1, beta: [0.62, 0.62], off: [0, 0.5], width: 0.1, lift: 0.09, bob: 0.025, sway: 0.03, yawA: 0.12, rollA: 0.05, lean: 0.06, spC: 1.6, armA: 0.16, armX: 0.09, armDrop: 0.93, armZ: 0.03, toe: 0.12, hipK: 0.975, curl: 0.3, heel: 1, spP: 0, nkP: 0, hdP: 0, drag: 0, inv: false, zb: 0 };
// d = distance travelled (m), a = 0 standing / 1 walking. ov: { yaw, x,y,z, pitch, roll, sp:[], nk:[], hd:[], shrug, arm:{1:{p,pole,o},-1:..}, footYaw:{}, footLift:{}, wide }
export function gaitPose(B, G, d, a, ov = {}) {
  const yaw = ov.yaw || 0, A = TAU * (fr(d / G.S + G.off[0]) - G.beta[0] / 2), feet = {};
  for (const s of [1, -1]) {
    const k = s > 0 ? 0 : 1, c = cyc(d, G.S, G.off[k], G.beta[k]), fy = ov.footYaw ? ov.footYaw[s] : yaw, f = { ball: V(), pitch: 0, yaw: fy + s * G.toe, roll: 0, planted: true, prova: true, c };
    let y = 0, pt = 0;
    if (a) {
      if (c.st) pt = c.k < 0.12 ? -0.25 * (1 - c.k / 0.12) : 0.75 * ss(0.6, 1, c.k);
      else { y = G.lift * Math.sin(Math.PI * c.u); pt = lerp(0.75, -0.25, ss(0.05, 0.85, c.u)); f.planted = false; }
      pt *= G.heel;
      if (G.drag === s && !c.st) { y = 0.012; pt = 0.55; f.roll = -s * 0.5; f.yaw = fy - s * 0.5; f.dragging = true; }
    }
    if (ov.footLift && ov.footLift[s]) { y += ov.footLift[s]; f.planted = false; }
    f.pitch = pt; ry(f.ball.set(s * (G.width + (ov.wide || 0)), 0, 0), fy); f.ball.y = y; f.ball.z += a ? c.z : 0; f.ball.z += ov.fz ? ov.fz[s] || 0 : 0; f.ball.x += ov.fx ? ov.fx[s] || 0 : 0;
    feet[s] = f;
  }
  const sway = G.sway * Math.cos(A) * a, bob = (G.bob * Math.cos(2 * A) - G.bob) * a, pyaw = G.yawA * Math.sin(A) * a, proll = G.rollA * Math.cos(A) * a;
  if (ov.at) for (const s of [1, -1]) { feet[s].ball.x += ov.at.x; feet[s].ball.z += ov.at.z; }
  const root = ry(V(sway, 0, 0), yaw); if (ov.at) { root.x += ov.at.x; root.z += ov.at.z; } root.x += ov.x || 0; root.y = B.hip * G.hipK + bob + (ov.y || 0); root.z += G.zb + (ov.z || 0);
  B.reach(root, feet);
  const sp = ov.sp || [0, 0, 0], nk = ov.nk || [0, 0, 0], hd = ov.hd || [0, 0, 0], pit = G.lean + (ov.pitch || 0);
  B.torso({ root, yaw: yaw + pyaw, pitch: pit * 0.35, roll: proll + (ov.roll || 0),
    sp: [pit * 0.65 + G.spP + sp[0], -pyaw * G.spC + sp[1], -proll * 0.9 + sp[2]], nk: [G.nkP + nk[0] - pit * 0.3, pyaw * (G.spC - 1) * 0.5 + nk[1], nk[2]], hd: [G.hdP + hd[0] - pit * 0.3, hd[1], hd[2] - proll * 0.3], shrug: ov.shrug });
  for (const s of [1, -1]) {
    const o = ov.arm && ov.arm[s];
    if (o && o.p) B.arm(s, o.p, o.pole, o.o || {});
    else {
      const sw = G.armA * Math.sin(A) * a * s, h = ry(V(s * G.armX, -B.armLen * G.armDrop, G.armZ + sw + Math.abs(sw) * 0.3), yaw + pyaw * (1 - G.spC)); if (o && o.add) h.add(o.add);
      B.arm(s, h.add(B.shoulder(s)), ry(V(s * 0.35, -0.2, -1), yaw), { curl: G.curl, ...(o && o.o) });
    }
    B.leg(s, feet[s], ry(V(s * 0.1, 0, 1), yaw), { inv: G.inv });
    B.contacts[s > 0 ? 'footL' : 'footR'].drag = !!feet[s].dragging;
  }
  return { A, feet, root };
}

// ------------------------------------------------------------------ face-pinned pose (jumpscares): the face goes exactly
// where the choreography wants it and the body bends just enough for the feet to stay on the floor
export function pinPose(B, o) {
  const yaw = o.yaw || 0, hd = o.hd || [0, 0, 0], sp = o.sp || [0, 0, 0], bs = o.bs || 1;
  // the lower the face, the more the back bends: the pelvis stays up instead of squatting
  for (let b = o.b0 || 0; b <= 1.8; b += 0.1) {
    B.torso({ root: V(), yaw, pitch: bs * b * 0.45 + (o.pitch || 0), roll: o.roll || 0, sp: [bs * b * 0.85 + sp[0], sp[1], sp[2]], nk: [-bs * b * 0.6, hd[1] * 0.4, hd[2] * 0.3], hd: [-bs * b * 0.7 - sp[0] - (o.pitch || 0) + hd[0], hd[1] * 0.6, hd[2] * 0.7], shrug: o.shrug, pin: o.face });
    if (B.Pw[0].y >= B.hip * (o.hipMin || 0.84)) break;
  }
  const root = B.Pw[0], lead = o.lead || 1, w = o.width || 0.12;
  for (const s of [1, -1]) {
    const f = (o.feet && o.feet[s]) || { ball: ry(V(s * w, 0, s === lead ? 0.14 : -0.42 * Math.min(1, root.y / B.hip + 0.2)), yaw).add(V(root.x, 0, root.z)), yaw: yaw + s * 0.15, pitch: s === lead ? 0 : 0.5, planted: true };
    f.ball.y = Math.max(0, f.ball.y || 0); if (o.memo) { if (o.memo[s]) f.ball.copy(o.memo[s]); else o.memo[s] = f.ball.clone(); f.prova = true; }
    B.leg(s, f, ry(V(s * 0.25, 0, 1), yaw), { inv: o.inv });
    const a = o.arm && o.arm[s];
    if (a && a.p) B.arm(s, a.p, a.pole, a.o || {});
    else B.arm(s, ry(V(s * 0.1, -B.armLen * 0.92, 0.08), yaw).add(B.shoulder(s)), ry(V(s * 0.35, -0.2, -1), yaw), { curl: 0.3 });
  }
  return root;
}

// shared choreographies. kind: 'rush' | 'rise' | 'hands' | 'side'. K: { ant, atk, hold, fol, dist, jaw, roll, sd }
export const SCARE_T = { rush: { ant: 0.8, atk: 0.36, hold: 1.0, fol: 0.9 }, rise: { ant: 1.3, atk: 0.3, hold: 1.1, fol: 1.0 }, hands: { ant: 0.9, atk: 0.5, hold: 1.0, fol: 0.9 }, side: { ant: 1.1, atk: 0.3, hold: 1.0, fol: 0.8 } };
export const scareLen = (kind, K = {}) => { const k = { ...SCARE_T[kind], ...K }; return +(k.ant + k.atk + k.hold + k.fol).toFixed(2); };
export function scare(B, c, kind, K0 = {}, F0) {
  const K = { dist: 0.36, jaw: 1, roll: 0.4, sd: 1, ...SCARE_T[kind], ...K0 }, T0 = K.t0 || 0, ts = c.ts - T0, T = c.target, cE = c.E; c = Object.create(c); c.E = (t, n, d) => cE(t + T0, n, d);
  const t1 = K.ant, t2 = t1 + K.atk, t3 = t2 + K.hold, an = ss(0, K.ant, ts), k = snap((ts - t1) / K.atk), hold = ts >= t2 && ts < t3, f = ss(t3, t3 + K.fol, ts);
  c.E(t1, 'attack', { kind }); c.E(t2, 'hold'); c.E(0.02, 'breath');
  const shk = hold || (ts >= t1 && ts < t2) ? V(noise(c.t * 31, 1) * 0.011, noise(c.t * 29, 2) * 0.011, noise(c.t * 27, 3) * 0.006) : V();
  const F1 = V(T.x, Math.min(T.y - 0.03, F0.y + 0.1), T.z - K.dist), face = V(), hd = [0, 0, 0], arm = {};
  let lead = 1, sp = [0, 0, 0], b0 = 0, shrug = [an * 0.15, an * 0.15];
  const handAt = (s, x, y, z, o) => { const hl = Math.max(0, B.handLen - 0.15); arm[s] = { p: V(T.x + s * (x + 0.02 + hl * 0.3) * (K.hx || 1), T.y + y - 0.03 - hl * 0.8 + (K.hy || 0), T.z + z + (K.hz || 0)), pole: K.pole ? V(s * K.pole[0], K.pole[1], K.pole[2]) : V(s * 0.8, -0.5, -0.3), o: { curl: 0.14, spread: 1, dir: V(s * -0.2, 1, 0.08), nrm: V(-s * 0.15, 0, 1), ...o } }; };
  if (kind === 'rush') {
    face.copy(F0).add(V(0, 0.02 * an, -0.08 * an)).lerp(F1, k).add(shk).add(V(0, -0.03 * f, -0.16 * f));
    hd[2] = K.roll * an * (1 - k) - 0.12 * k + (hold ? noise(c.t * 17, 5) * 0.05 : 0) - 0.5 * f; hd[0] = -0.1 * an * (1 - k);
    if (k > 0.3) { const q = ss(0.3, 1, k) * (1 - f * 0.8); handAt(1, 0.125, -0.27 - 0.5 * (1 - q), -0.3 - 0.3 * (1 - q)); handAt(-1, 0.13, -0.31 - 0.5 * (1 - q), -0.31 - 0.3 * (1 - q)); c.E(t1 + K.atk * 0.5, 'hand', { side: 0 }); }
    c.E(t1 + K.atk * 0.6, 'step', { side: 1, heavy: true });
  } else if (kind === 'rise') {
    const td = K.ant * 0.5, dr = snap((ts - td) / 0.22), Lp = V(T.x * 0.8, Math.min(0.78, F0.y - 0.5), T.z - 0.44);
    face.copy(F0).add(V(0, -0.05 * ss(0, td, ts), 0.03 * ss(0, td, ts))).lerp(Lp, dr).lerp(F1, k).add(shk).lerp(Lp, f);
    hd[0] = 0.5 * ss(0, td, ts) * (1 - k); hd[2] = K.sd * (1.3 * ss(td, t1, ts) - 0.45 * ss(t2, t3, ts)); b0 = dr * (1 - k) * 0.8;
    c.E(td, 'crack'); c.E(td + 0.12, 'step', { side: 0, heavy: true }); c.E(td + 0.2, 'cloth');
    const q = ss(t2 + 0.15, t2 + 0.5, ts) * (1 - f);
    if (q > 0) { handAt(1, 0.12, -0.29 - 0.3 * (1 - q), -0.29); handAt(-1, 0.13, -0.22 - 0.3 * (1 - q), -0.3); c.E(t2 + 0.3, 'hand', { side: 0 }); }
  } else if (kind === 'hands') {
    const k1 = snap((ts - t1) / (K.atk * 0.4)), k2 = snap((ts - t1 - K.atk * 0.45) / (K.atk * 0.55));
    face.copy(F0).add(V(0, 0, -0.05 * an)).lerp(F1, k2).add(shk).add(V(0, -0.02 * f, -0.12 * f));
    hd[2] = -K.roll * an * (1 - k2 * 0.6) + (hold ? noise(c.t * 17, 5) * 0.04 : 0);
    const up = an * (1 - k1), tr = hold ? noise(c.t * 40, 8) * 0.008 : 0;
    for (const s of [1, -1]) {
      if (k1 > 0) handAt(s, lerp(0.4, 0.135, k1), lerp(-0.1, s > 0 ? -0.13 : -0.19, k1) + tr - 0.35 * f, lerp(-0.7, -0.31, k1) - 0.1 * f, { curl: 0.05 + 0.25 * f });
      else arm[s] = { p: V(F0.x + s * (B.shW + 0.08), F0.y - 0.78 + 0.66 * up, F0.z - 0.14 + 0.28 * up), pole: V(s * 0.8, -0.6, -0.6), o: { curl: 0.1, spread: up, dir: V(-s * 0.1, lerp(-0.6, 1, up), 0.35), nrm: V(-s * 0.3, lerp(-0.4, 0, up), 1) } };
    }
    c.E(t1 + K.atk * 0.3, 'hand', { side: 1 }); c.E(t1 + K.atk * 0.36, 'hand', { side: -1 }); c.E(t1 + K.atk * 0.8, 'step', { side: 1, heavy: true });
  } else {   // side
    const sd = K.sd, td = K.ant * 0.45, dr = ss(td, t1 - 0.15, ts), Sp = V(T.x + sd * 0.55, T.y - 0.12, T.z - 0.5);
    face.copy(F0).lerp(Sp, dr).lerp(F1, k).add(shk); face.x += sd * 0.5 * f; face.z -= 0.1 * f;
    hd[2] = -sd * (0.5 * dr + 0.95 * k - 0.3 * ss(t2, t3, ts)); hd[1] = -sd * 0.3 * dr * (1 - k); lead = sd;
    c.E(td, 'step', { side: sd, heavy: false }); c.E(t1 - 0.1, 'crack'); c.E(t1 + K.atk * 0.7, 'step', { side: sd, heavy: true });
    if (k > 0.5) handAt(sd, 0.12, -0.24 - 0.3 * f, -0.3, {});
  }
  B.m.jaw = K.jaw * clamp(0.08 * an + k - 0.25 * f);
  if (K.hdYaw) hd[1] += K.hdYaw;
  pinPose(B, { face, hd, sp, b0, lead, shrug, arm, inv: K.inv, yaw: K.yaw || 0, bs: K.bs });
  return { k, f, hold, an, face };
}

// ------------------------------------------------------------------ generic biped monster
// spec: { fps, cfg (body), G (gait), run (gait overrides), K: { scare:{lunge:[kind,K], lunge2:[kind,K]}, peek:{...} },
//         extras(ctx, B) -> after(c, B, st) , idle(c, ov), ov(c, st, ov), states: { name(c, B, api) } }
export function bipedDef(spec) {
  const def = {
    fps: spec.fps || 10, speed: spec.speed || 0.55, runSpeed: spec.runSpeed || 1.9,
    scare: Object.keys((spec.K && spec.K.scare) || { lunge: 1 }).concat(spec.scareExtra || []),
    durations: {},
    build(ctx) {
      const B = makeBody(ctx.rig, spec.cfg), G = { ...GAIT, ...spec.G }, GR = { ...G, S: G.S * 1.75, beta: [0.4, 0.4], lift: 0.2, lean: G.lean + 0.25, armA: 0.3, bob: 0.05, curl: 0.6, ...spec.run };
      const after = spec.extras ? spec.extras(ctx, B, G) : null;
      const F0 = V(), feet0 = gaitPose(B, G, 0, 0, { yaw: spec.yaw0 || 0 }).feet; B.face(F0);
      const api = { B, G, GR, F0, ctx };
      const SC = (spec.K && spec.K.scare) || { lunge: ['rush'], lunge2: ['rise'] };
      return (c) => {
        const st = c.st, ts = c.ts, t = c.t; let ov = { sp: [0, 0, 0], nk: [0, 0, 0], hd: [0, 0, 0], arm: {} };
        B.m.jaw = spec.jaw0 || 0;
        const br = Math.sin(t * TAU / 3.4), idleOv = () => { ov.sp[0] += -0.025 * br; ov.shrug = [0.03 + 0.03 * br, 0.03 + 0.03 * br]; ov.x = 0.012 * Math.sin(t * 0.7); ov.hd[1] += 0.1 * noise(t * 0.35, 2); ov.hd[2] += 0.05 * noise(t * 0.3, 4); c.P(3.4, 'breath'); if (spec.idle) spec.idle(c, ov, api); };
        if (spec.states && spec.states[st]) { if (spec.states[st](c, B, api, ov) !== false) { c.face.copy(B.face()); if (after) after(c, B, st, api); return; } }
        if (spec.recita && spec.recita[st]) { const P = {}; api.z = recita(B, c, P, spec.recita[st], (ctx.x && ctx.x.F0) || F0, feet0, { yaw: spec.yaw0 || 0, base: spec.base0, jaw0: spec.jaw0 }); arti(B, P); c.face.copy(B.face()); if (after) after(c, B, st, api); return; }
        api.z = null;
        if (SC[st]) { const r = scare(B, c, SC[st][0], SC[st][1], F0); if (spec.onScare) spec.onScare(c, B, r, api); }
        else if (st === 'walk' || st === 'approach' || st === 'retreat' || st === 'run') {
          const g = st === 'run' ? GR : G;
          if (st === 'retreat') { ov.pitch = -0.08; ov.hd[0] = 0.12; }
          if (spec.ov) spec.ov(c, st, ov, api);
          const r = gaitPose(B, g, c.d, 1, ov); if (g.drag) c.P(g.S / def.speed, 'drag', { side: g.drag });
          if (spec.cloth) c.P(g.S / def.speed / 2, 'cloth');
        } else if (st === 'turn') {
          // back to the viewer, then round on the spot: the head arrives first, the feet follow one at a time
          const D = def.durations.turn, u = clamp(ts / D), yb = Math.PI * (1 - ss(0.25, 0.95, u)), yh = Math.PI * (1 - ss(0.0, 0.5, u));
          const pg = (a, b) => { const x = clamp((u - a) / (b - a)) * 3, i = Math.min(2, Math.floor(x)); return [i, ss(0.1, 0.75, x - i)]; }, fs = (a, b) => { const [i, q] = pg(a, b); return Math.PI * (1 - (i + q) / 3); }, lf = (a, b) => { const q = pg(a, b)[1]; return q > 0 && q < 1 ? 0.06 * Math.sin(q * Math.PI) : 0; };   // a foot turns only while it is in the air
          ov.yaw = yb; ov.footYaw = { 1: fs(0.25, 0.8), [-1]: fs(0.4, 0.95) }; ov.footLift = { 1: lf(0.25, 0.8), [-1]: lf(0.4, 0.95) };
          const dy = clamp(yh - yb, -1.9, 1.9); ov.nk[1] = dy * 0.5; ov.hd[1] = dy * 0.5; ov.sp[1] = dy * 0.25; ov.hd[2] = 0.25 * Math.sin(u * Math.PI);
          c.E(0.1, 'crack'); c.E(D * 0.45, 'crack');
          if (spec.ov) spec.ov(c, st, ov, api);
          gaitPose(B, G, 0, 0, ov);
        } else if (st === 'unfold') {
          // from a tight crouch on the floor to full height, in jerks: pelvis first, spine after, head last
          const D = def.durations.unfold, u = ts / D, j = (a, b) => snap(clamp((u - a) / (b - a))), u1 = j(0.12, 0.45), u2 = j(0.4, 0.72), u3 = j(0.7, 0.95), q = 1 - u2;
          ov.y = -(B.hip * G.hipK - 0.36) * (1 - u1); ov.z = -0.27 * (1 - u1); ov.pitch = 0.9 * (1 - u1) + 0.2 * q; ov.sp[0] = 0.75 * q; ov.nk[0] = 0.5 * (1 - u3); ov.hd[0] = 0.55 * (1 - u3); ov.hd[2] = 0.3 * (1 - u3) * (u2 > 0 ? 1 : 0);
          for (const s of [1, -1]) if (u2 < 1) ov.arm[s] = { add: V(-s * 0.05 * q, 0.1 * q, 0.28 * q), o: { curl: 0.2 + 0.5 * q } };
          c.E(D * 0.12, 'crack'); c.E(D * 0.4, 'crack'); c.E(D * 0.7, 'crack'); c.E(D * 0.3, 'cloth');
          if (spec.ov) spec.ov(c, st, ov, api);
          gaitPose(B, G, 0, 0, ov);
        } else if (st === 'peek') {
          const P = { lean: 0.55, y: 1.3, ...(spec.K && spec.K.peek) }, e = ss(0, 0.9, ts), hw = c.door.hw, w2 = 0.5 + 0.5 * Math.sin(ts * 0.8);
          ov.at = V(hw + 0.24, 0, -0.06); ov.x = 0.06 * (1 - e); ov.roll = P.lean * 0.35 * e; ov.sp[2] = P.lean * (0.75 * e + 0.08 * w2); ov.nk[2] = 0.2 * e; ov.hd[2] = 0.15 * e + 0.1 * w2; ov.hd[1] = -0.12; ov.y = -0.04 * e;
          const hy = Math.min(P.y, B.hip + B.shY);
          ov.arm[-1] = { p: V(hw + 0.02, hy * (0.85 + 0.15 * e), c.door.z + 0.01), pole: V(0.6, -0.6, -0.5), o: { curl: 0.45 * e, dir: V(-1, 0.15, 0.25), nrm: V(0.1, 0, -1) } };
          c.E(0.35, 'hand', { side: -1 }); c.P(3.4, 'breath');
          if (spec.ov) spec.ov(c, st, ov, api);
          gaitPose(B, G, 0, 0, ov);
        } else if (st === 'reveal' && spec.reveal) { spec.reveal(c, ov, api); gaitPose(B, G, 0, 0, ov); }
        else { idleOv(); if (st === 'reveal') { const e = ss(0, 1.6, ts); ov.hd[0] -= 0.25 * e; ov.hd[2] += 0.45 * e; B.m.jaw = 0.6 * e; c.E(0.4, 'crack'); } if (spec.ov) spec.ov(c, st, ov, api); gaitPose(B, G, 0, 0, ov); }
        c.face.copy(B.face());
        if (after) after(c, B, st, api);
      };
    },
  };
  const SC = (spec.K && spec.K.scare) || { lunge: ['rush'], lunge2: ['rise'] };
  for (const k in SC) def.durations[k] = scareLen(SC[k][0], SC[k][1]);
  for (const k in spec.recita || {}) { def.durations[k] = durata(spec.recita[k].t); (def.tempi = def.tempi || {})[k] = tempiDi(spec.recita[k].t); }
  const G = { ...GAIT, ...spec.G };
  Object.assign(def.durations, { idle: 3.4, walk: +(G.S / def.speed).toFixed(2), approach: +(G.S / def.speed).toFixed(2), retreat: +(G.S / def.speed).toFixed(2), run: +(G.S * 1.75 / def.runSpeed).toFixed(2), turn: 2.4, unfold: 2.6, peek: 0.9, reveal: 1.6, ...(spec.durations || {}) });
  def.states = ['idle', 'approach', 'walk', 'run', 'turn', 'unfold', 'retreat', 'reveal', 'peek', ...Object.keys(SC)].filter((s) => !(spec.no || []).includes(s)).concat(spec.more || []);
  return def;
}
export { V, clamp, ss, lerp, fr, noise, hash, TAU, cyc };

// ------------------------------------------------------------------ extras shared by several monsters
// long neck: a lofted tube with the tendons, the larynx and the vertebrae of a real neck pulled long
export function makeNeck(rig, rows, skinHex, r0 = 0.043) {
  const R = ramp(skinHex);
  const G = makeGrid(rig, rows, 10, 40, 96, (u, v, px, py) => {
    const th = u * TAU, f = Math.cos(th - Math.PI), tend = Math.exp(-((Math.abs(th - Math.PI) - 0.75) ** 2) * 14), vert = f < -0.6 ? 0.1 * Math.abs(Math.sin(v * 44)) : 0;
    return tone(R, 0.56 + 0.14 * tend - 0.16 * Math.exp(-((th - Math.PI) ** 2) * 6) * (0.6 + 0.4 * Math.sin(v * 30)) - vert + 0.05 * noise(v * 40 + u * 9, 3) - 0.1 * Math.abs(v - 0.5), px, py);
  });
  G.rad = (s, th) => { const a = Math.abs(th - Math.PI); return r0 * (1 + 0.22 * Math.exp(-((a - 0.75) ** 2) * 14) + 0.1 * Math.exp(-(a * a) * 8) * (s > 0.75 ? 1.6 : 0.5) + (a > 2.5 ? 0.12 * Math.abs(Math.sin(s * 22)) : 0)) * (0.85 + 0.3 * (s - 0.5) ** 2 * 4 * 0.5); };
  return G;
}
// hair: flat locks hanging from the scalp on verlet chains
export function makeHair(rig, B, n, len, hex, o = {}) {
  const R = ramp(hex), locks = [], seg = len / 4, arc = o.arc || 2.3;
  for (let k = 0; k < n; k++) {
    const a = (n === 1 ? 0 : (k / (n - 1) - 0.5) * 2 * arc) + Math.PI, top = V(Math.sin(a) * 0.03, 0.149, 0.035 + Math.cos(a) * 0.04), mid = V(Math.sin(a) * 0.068, 0.134, 0.038 + Math.cos(a) * 0.082), off = V(Math.sin(a) * 0.082, 0.076, 0.045 - Math.cos(a) * -0.1 * 1).multiplyScalar(1);
    off.z = 0.04 + Math.cos(a) * 0.1;
    const G = makeGrid(rig, 8, 5, 10, 40, (u, v, px, py) => tone(R, 0.48 - 0.22 * v + 0.22 * noise(u * 9 + k * 5, 4) + 0.1 * noise(v * 5 + k, 7), px, py));
    locks.push({ G, off, top, mid, a: V(), b: V(), ch: makeChain(5, seg * (0.8 + 0.4 * hash(k + 7)), { grav: o.grav == null ? 0.08 : o.grav, damp: 0.58, stiff: o.stiff == null ? 0.3 : o.stiff }), side: V(Math.cos(a), 0, -Math.sin(a)) });
  }
  const w = o.w || 0.04, tmp = V(), sd = V(), ou = V();
  return () => {
    for (const L of locks) {
      B.headPoint(L.off, tmp); const P = L.ch.step(tmp, (i, out) => out.set(tmp.x, tmp.y - i * seg, tmp.z)); for (let i = 1; i < P.length; i++) P[i].y = Math.min(P[i].y, P[0].y - 0.05 * i);   // locks fly back, never up
      sd.copy(L.side).applyQuaternion(B.Qw[8]); ou.set(-L.side.z, 0, L.side.x).applyQuaternion(B.Qw[8]);   // the lock lies flat against the scalp, whatever way the head hangs
      const hx = ou.z, hz = -ou.x, hl = Math.hypot(hx, hz); if (hl > 0.3) sd.set(hx, 0, hz); else { sd.y = 0; if (sd.lengthSq() < 0.05) sd.set(1, 0, 0); }
      tmp.copy(P[2]).sub(P[0]).normalize(); const fy = 0.25 + 0.75 * Math.abs(tmp.y), cr = V().crossVectors(ou, tmp); if (cr.lengthSq() > 0.2) sd.copy(cr);   // flying locks turn edge-on and narrow
      const pts = [B.headPoint(L.top, L.a), B.headPoint(L.mid, L.b), ...P];   // from the crown, over the skull, then free
      L.G.tube(pts, (s, th) => { const rx = w * lerp(1, fy * fy, ss(0, 0.15, s)) * (0.12 + 0.88 * ss(0, 0.24, s)) * (1 - 0.55 * s * s) * (s > 0.97 ? 0.1 : 1), rz = 0.011; return (rx * rz) / Math.hypot(rz * Math.sin(th), rx * Math.cos(th)); }, sd);
    }
  };
}
// skirt / coat tails: rings hung from the pelvis, pushed out by the thighs, knees and ankles, lagging behind the hips.
// o: { top (m above the pelvis bone), hem (m above the floor), hex, rag, flare, rx, rz, open, rows, cols, paint }
export function makeSkirt(rig, B, o = {}) {
  const rows = o.rows || 7, cols = o.cols || 18, R = ramp(o.hex || '#222'), top = o.top == null ? 0.12 : o.top, hem = o.hem == null ? 0.1 : o.hem, rag = o.rag || 0;
  const G = makeGrid(rig, rows, cols, 84, 56, o.paint || ((u, v, px, py) => tone(R, 0.55 + 0.2 * Math.sin(u * TAU * 9 + 2 * noise(v * 3 + u * 7, 4)) * (0.25 + 0.75 * v) - 0.28 * v * v + 0.1 * noise(u * 60 + v * 23, 2) - (o.open && Math.abs(u - 0.5) < 0.008 ? 0.5 : 0), px, py)));
  const S = [], N = 12; for (let k = 0; k < N; k++) S.push(V()); const lag = makeChain(3, 0.32, { grav: 0.04, damp: 0.62 }), t = V(), pv = V(), rr = new Float32Array((cols + 1) * rows), q = V();
  return () => {
    const r = B.Pw[0], L = lag.step(V(r.x, r.y, r.z)), g = o.ground || 0; let n = 0;
    for (const s of [1, -1]) { const sf = s > 0 ? '.L' : '.R', h = B.hipJ(s), kn = B.bonePos('lowerleg01' + sf), an = B.bonePos('foot' + sf); S[n++].copy(h); S[n++].copy(h).lerp(kn, 0.5); S[n++].copy(kn); S[n++].copy(kn).lerp(an, 0.35); S[n++].copy(kn).lerp(an, 0.7); S[n++].copy(an); }
    const ty = r.y + top, hy = Math.min(Math.max(g + hem, r.y - (B.hip - hem)), ty - 0.1), rx = o.rx || 0.165, rz = o.rz || 0.122, zc = o.zc == null ? 0.115 : o.zc;   // the pelvis bone sits at the back of the body
    for (let i = 0; i < rows; i++) {
      const k = i / (rows - 1), y = lerp(ty, hy, k), a = Math.min(1, k * 1.2), fl = (o.flare == null ? 0.07 : o.flare) * k;
      const li = Math.min(1.999, k * 2), cx = lerp(L[Math.floor(li)].x, L[Math.floor(li) + 1].x, li % 1), cz = lerp(L[Math.floor(li)].z, L[Math.floor(li) + 1].z, li % 1) + zc * (1 - k);
      for (let j = 0; j < cols; j++) {
        const th = (j / cols) * TAU + Math.PI, sx = -Math.sin(th), cc = Math.cos(th); let m = 1 / Math.hypot(sx / (rx + fl), cc / (rz + fl));
        for (const p of S) { const near = 1 - Math.min(1, Math.abs(p.y - y) / 0.3); if (near <= 0) continue; const d = (p.x - cx) * sx + (p.z - cz) * cc, l2 = (p.x - cx) ** 2 + (p.z - cz) ** 2 - d * d; if (d > 0) m = Math.max(m, lerp(m, d + 0.075 - l2 * 2.2, near)); }
        rr[i * (cols + 1) + j] = m * (1 + 0.05 * k * Math.sin(j * 2.1 + i * 0.4));
      }
      for (let j = 0; j <= cols; j++) {
        const jj = j % cols, th = (jj / cols) * TAU + Math.PI, a0 = rr[i * (cols + 1) + jj], m = a0 * 0.6 + 0.2 * (rr[i * (cols + 1) + (jj + 1) % cols] + rr[i * (cols + 1) + (jj + cols - 1) % cols]);
        t.set(cx - Math.sin(th) * m, y + (i === rows - 1 ? rag * (hash(jj * 7 + 3) - 0.3) : 0), cz + Math.cos(th) * m);
        if (a < 1) { q.set(-Math.sin(th) * m, top - (ty - y), Math.cos(th) * m + zc); B.local(q, pv); t.lerp(pv, 1 - a); }
        G.set(i, j, t.x, Math.max(g + 0.006, t.y), t.z);
      }
    }
  };
}
// teeth: two open strips inside the lips. o: { n, len:[upper, lower], w, hex, gap, jag, gumU, gumL }
export function makeTeeth(rig, B, o = {}) {
  const n = o.n || 9, R = ramp(o.hex || '#8f8768'), L = o.len || [0.021, 0.019], hw = o.w || 0.027, rows = [];
  for (const up of [1, 0]) {
    const pts = [], G = makeGrid(rig, 2, n * 2, n * 5, 8, (u, v, px, py) => { const k = fr(u * n), e = Math.abs(k - 0.5) * 2; if (e > 0.84 - (o.gap || 0)) return [14, 8, 8]; return tone(R, 0.95 - 0.5 * e * e - 0.55 * (1 - v) + 0.12 * (hash(Math.floor(u * n) + up * 40) - 0.5), px, py); }, false);
    for (let j = 0; j < n * 2; j++) {
      const k = Math.floor(j / 2), x = -(((k + (j % 2 ? 0.98 : 0.02)) / n) * 2 - 1) * hw * (up ? 1 : 0.9), q = x / hw, z = (up ? 0.1545 : 0.1515) - 0.02 * q * q, len = L[up ? 0 : 1] * (1 + (hash(k * 3 + up * 17) - 0.5) * (o.jag == null ? 0.5 : o.jag)) * (1 - 0.3 * q * q), g = up ? (o.gumU || 1.573) : (o.gumL || 1.546);
      pts.push([B.anchor(x, g - 0.001, z - 0.001, up ? 'head' : 'jaw'), B.anchor(x * 0.98, up ? g - len : g + len, z + 0.001, up ? 'head' : 'jaw')]);
    }
    rows.push([G, pts, up]);
  }
  const t = V();
  return () => { for (const [G, pts] of rows) pts.forEach((p, j) => { p[0](t); G.set(0, j, t.x, t.y, t.z); p[1](t); G.set(1, j, t.x, t.y, t.z); }); };
}
// contacts of hands (or anything that is not a foot handled by Body.leg)
export const contact = (ctx, name, side, kind = 'hand') => { const x = { name, side, kind, p: V(), planted: false }; ctx.contacts.push(x); return x; };
export { makeBody, makeGrid, makeChain, ramp, tone, MARK };
