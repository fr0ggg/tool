// Acted jumpscares. Every lunge is a small scene in six phases:
//   notare (it finds you) > carica (weight goes down, breath in) > falso (freeze, tilt, a step that stops) > attacco > tiene (alive at the face) > esce
// t = [notare, carica, falso, attacco, tiene, esce] in seconds. Events: windup, beat, attack (the strike leaves), hold (it has arrived), exit.
//   fasi(c, t, o)  clock for hand-written bodies: z.K([v0, notare, carica, falso, attacco, tiene, esce], lag) plays a track of numbers, vectors or leans
//   recita(B, c, P, S, F0, feet0)  the same for anything with a trunk and two legs: the face is placed, the body is solved under it, the feet really step
import { V, clamp, ss, lerp, noise, hash } from './monsters-rig.js';
import { E, mix, corpo, ry } from './monsters-posa.js';

export const durata = (t) => +t.reduce((a, b) => a + b, 0).toFixed(2);
export const tempiDi = (t) => { const s = []; t.reduce((a, b, i) => (s[i] = +(a + b).toFixed(2)), 0); return { windup: s[0], beat: s[1], attack: s[2], hold: s[3], exit: s[4], end: s[5] }; };
const scatta = (x) => { x = clamp(x); return 1 - (1 - x) ** 3; };
const EASE = [(x) => ss(0.12, 0.9, x), (x) => ss(0, 0.94, x), (x) => scatta(x / 0.34), (x) => clamp(x * 1.04) ** 1.9, (x) => ss(0, 1, x), (x) => clamp(x) ** 1.55];
const misto = (a, b, k) => {
  if (k <= 0) return cp(a); if (k >= 1) return cp(b); if (typeof a === 'number') return a + (b - a) * k; if (a.isVector3) return a.clone().lerp(b, k); if (a.yaw !== undefined) return mix(a, b, k); return a.map((v, i) => v + (b[i] - v) * k);
};
const cp = (a) => (typeof a === 'number' ? a : a.isVector3 ? a.clone() : a.yaw !== undefined ? { ...a } : a.slice());
const piene = (k) => { const o = []; for (let i = 0; i < 7; i++) o[i] = k[i] == null ? o[i - 1] : k[i]; return o; };

export function fasi(c, t, o = {}) {
  const b = [0]; for (const x of t) b.push(b[b.length - 1] + x); const ts = c.ts; let i = 0; while (i < 5 && ts >= b[i + 1]) i++;
  c.E(0.02, 'breath'); c.E(b[1], 'windup'); c.E(b[1] + 0.05, 'breath'); c.E(b[2], 'beat'); c.E(b[3], 'attack'); c.E(b[4], 'hold'); c.E(b[5], 'exit');
  const at = (keys, q) => {       // value of a track at time q
    let n = 0; while (n < 5 && q >= b[n + 1]) n++; const x = (q - b[n]) / t[n]; const e = n === 3 && o.lento ? ss(0, 1, x) : n === 5 && o.piano ? ss(0, 1, x) : EASE[n](Math.max(0, x)); let v = misto(keys[n], keys[n + 1], e);
    // weight: what has just struck goes a little too far and comes back
    if (n === 4 && !o.lento) { const y = (q - b[4]) / 0.32; if (y < 1) { const m = 0.055 * Math.sin(y * Math.PI) * (1 - y) * 2, A = keys[3], C = keys[4]; if (typeof v === 'number') v += (C - A) * m; else if (v.isVector3) v.add(C.clone().sub(A).multiplyScalar(m)); else if (v.yaw !== undefined) { v.yaw += (C.yaw - A.yaw) * m; v.lx += (C.lx - A.lx) * m; v.lz += (C.lz - A.lz) * m; } } }
    return v;
  };
  const vivo = ts >= b[3] && ts < b[5] + 0.1 ? 1 : 0, tiene = ts >= b[4] && ts < b[5], sg = Math.floor(c.t * 4.3);
  // the eyes: elsewhere, then on you, then searching your face
  c.sguardo = ts < t[0] * 0.3 ? [0.9 * (c.side || 1), 0.25] : tiene ? [1.1 * (hash(sg) - 0.5), 0.5 * (hash(sg + 9) - 0.5)] : [0, 0];
  return { ts, t, b, i, T: c.target, at: (k, q) => at(piene(k), q), K: (k, lag = 0) => at(piene(k), Math.max(0, ts - lag)), vivo, tiene,
    an: ss(b[1], b[2], ts), fa: clamp((ts - b[2]) / t[2]), k: at([0, 0, 0, 0, 1, 1, 1], ts), h: ss(b[4], b[5], ts), f: at([0, 0, 0, 0, 0, 0, 1], ts), t1: b[3], t2: b[4], t3: b[5], w: (s, q = 27) => noise(c.t * q, s) * vivo, trema: (s, a = 1) => V(noise(c.t * 29, s) * 0.008 * a, noise(c.t * 31, s + 1) * 0.008 * a, noise(c.t * 27, s + 2) * 0.006 * a).multiplyScalar(vivo) };
}

// ------------------------------------------------------------------ hands. Written for the left one (x outwards), mirrored for the right.
// where: t from the viewer's eyes, w in the monster's space, v from its own face, sh from its own shoulder. d fingers, n palm, c curl, sp spread
export const M = {
  artiglio: (x = 0.15, y = -0.25, z = -0.43, o) => ({ t: [x, y, z], d: [-0.18, 1, 0.22], n: [-0.25, -0.2, 1], pole: [1, -0.6, -0.3], c: 0.16, sp: 1, ...o }),
  vetro: (x = 0.13, y = -0.2, z = -0.36, o) => ({ t: [x, y, z], d: [-0.08, 1, 0], n: [0, 0, 1], pole: [1, -0.5, -0.4], c: 0.03, sp: 0.8, ...o }),          // flat palms, as on a window pane
  sopra: (x = 0.14, y = 0.3, z = -0.36, o) => ({ t: [x, y, z], d: [-0.12, -1, 0.1], n: [0, 0, 1], pole: [1, 0.4, -0.5], c: 0.14, sp: 1, ...o }),         // fingers coming down from the top edge
  lato: (x = 0.3, y = 0, z = -0.36, o) => ({ t: [x, y, z], d: [-1, 0.1, 0.25], n: [0, 0, 1], pole: [0.8, -0.2, -0.8], c: 0.2, sp: 0.7, ...o }),           // from the side edge
  copre: (x = 0.02, y = -0.13, z = -0.24, o) => ({ t: [x, y, z], d: [-0.1, 1, 0.05], n: [0, 0, 1], pole: [1, -0.5, -0.3], c: 0.1, sp: 1, ...o }),         // over the viewer's eyes
  muro: (y = 1.4, z = 0.35, o) => ({ w: [0.77, y, z], d: [0, 0.8, 0.6], n: [1, 0, 0], pole: [0.2, -1, -0.6], c: 0.05, sp: 1, ...o }),
  stipite: (y = 1.4, o) => ({ w: [0.545, y, 0.13], d: [0.35, 0.5, 0.75], n: [1, 0, 0.1], pole: [0.5, -0.7, -0.7], c: 0.35, sp: 0.6, ...o }),
  terra: (x = 0.3, z = 0.4, o) => ({ w: [x, 0.035, z], d: [0.2, -0.05, 1], n: [0, -1, 0], pole: [0.8, 0.8, -0.4], c: 0.06, sp: 0.9, ...o }),
  soffitto: (x = 0.35, z = 0.3, h = 2.56, o) => ({ w: [x, h, z], d: [0.2, 0.05, 1], n: [0, 1, 0], pole: [0.9, -0.4, -0.4], c: 0.06, sp: 1, ...o }),
  viso: (x = 0.05, y = -0.1, z = 0.04, o) => ({ v: [x, y, z], d: [-0.1, 1, -0.05], n: [-0.1, 0, -1], pole: [1, -0.7, 0.1], c: 0.14, sp: 0.4, ...o }),      // over its own face
  spalla: (x = 0.1, y = -0.5, z = 0.1, o) => ({ sh: [x, y, z], d: [0, -1, 0.3], n: [-0.6, 0, 0], pole: [0.5, -0.2, -1], c: 0.28, sp: 0.2, ...o }),
};
const risolvi = (B, m, s, T, face, sg) => {
  const q = s * sg, g = (a) => V(a[0] * q, a[1], a[2]); let p;
  if (!m) { p = V(q * 0.07, -B.armLen * 0.95, 0.05 * sg).add(B.shoulder(s)); return { p, pole: V(q * 0.35, -0.2, -sg), d: V(q * 0.05, -1, 0.12 * sg), n: V(-q, 0, 0.1 * sg), c: 0.28, sp: 0 }; }
  if (m.t) p = g(m.t).add(T); else if (m.w) p = g(m.w); else if (m.v) p = g(m.v).add(face); else p = g(m.sh).multiplyScalar(m.k || 1).add(B.shoulder(s));
  return { p, pole: g(m.pole), d: g(m.d), n: g(m.n), c: m.c, sp: m.sp };
};
// plays a track of hand specs for side s
export function mano(B, c, z, chiavi, s, face, o = {}) {
  const k = [null, ...chiavi]; for (let i = 1; i < 7; i++) if (k[i] === undefined) k[i] = k[i - 1];
  let n = 0; const q = Math.max(0, z.ts - (o.lag || 0) - (s < 0 ? 0.05 : 0)); while (n < 5 && q >= z.b[n + 1]) n++;
  const A = risolvi(B, k[n], s, z.T, face, o.sg || 1), C = risolvi(B, k[n + 1], s, z.T, face, o.sg || 1), a = z.at([0, 0, 0, 0, 0, 0, 0].map((_, i) => (i > n ? 1 : 0)), q), f = z.at([0, 0, 0, 0, 0, 0, 0].map((_, i) => (i > n ? 1 : 0)), Math.max(z.b[n], q - 0.07));   // the fingers arrive after the wrist
  const fermo = (m) => !!(m && m.w), att = fermo(k[n]) && fermo(k[n + 1]) && k[n] === k[n + 1];
  const p = A.p.lerp(C.p, a), viva = z.vivo && !att ? 1 : 0; if (k[n] !== k[n + 1]) p.y += Math.sin(clamp(a) * Math.PI) * (o.arco == null ? 0.05 : o.arco);
  if (viva) p.add(z.trema(20 + s * 3, 0.8)).add(V(noise(c.t * 2.1, s + 40) * 0.014, noise(c.t * 2.6, s + 50) * 0.016, 0).multiplyScalar(z.h));
  const cu = lerp(A.c, C.c, f), ser = z.tiene || (z.vivo && att) ? 1 : 0;      // searching fingers, one after the other
  const curl = [0, 1, 2, 3, 4].map((i) => clamp(cu + ser * (0.1 * Math.sin(c.t * 7 - i * 0.9 + s) + 0.05 * noise(c.t * 9, i + s * 7)), 0, 1));
  if (k[n + 1] && (k[n + 1].w || k[n + 1].t) && k[n] !== k[n + 1]) c.E(z.b[n + 1] - 0.04 + (s < 0 ? 0.05 : 0), 'hand', { side: s });
  return { p, pole: A.pole.lerp(C.pole, a), o: { curl, spread: lerp(A.sp, C.sp, f), dir: A.d.lerp(C.d, a), nrm: A.n.lerp(C.n, a) } };
}

// ------------------------------------------------------------------ the biped. S:
//   t, lento (glides instead of striking), piano (soft exit)
//   f  [notare, carica, falso, attacco, tiene, esce]: the face. [x,y,z] from the viewer's eyes, a(x,y,z) from where it stands, p(x,y,z) absolute
//   h head leans, c chest leans, p pelvis leans, n neck leans ([yaw, forward, sideways], world), y pelvis height (fraction of standing)
//   jaw, arm (both) / armL / armR, passi [[phase, when 0..1, side, dz, dx, seconds, to phase end]], lead, largo, vola (from this phase the feet leave the floor), sg -1 when the chest has its back to you
export const a = (x = 0, y = 0, z = 0) => ({ a: [x, y, z] }), p = (x = 0, y = 0, z = 0) => ({ w: [x, y, z] });
const leans = (base, k) => [base, ...(k || []).map((q) => (q ? E(...q) : null))];
export function recita(B, c, P, S, F0, feet0, o = {}) {
  const z = fasi(c, S.t, S), T = z.T, yaw = o.yaw || 0, b0 = o.base || {}, top = B.hip + B.headY + 0.02;
  const loc = (q) => (q == null ? null : q.a ? V(...q.a).add(F0) : q.w ? V(...q.w) : V(T.x + q[0], Math.min(T.y, top) + q[1], T.z + q[2]));
  const kf = [F0.clone(), ...S.f.map(loc)], kh = leans(b0.h || E(), S.h), kc = leans(b0.c || E(0, 0.05), S.c), kp = leans(b0.p || E(yaw), (S.p || [[yaw, 0, 0]]).map((q) => q && [q[0] || yaw, q[1], q[2]])), kn = S.n || b0.n ? leans(b0.n || E(0, 0.1), S.n) : null, ky = [0.965, ...(S.y || [null, 0.9, 0.88, 0.86, 0.86, 0.9])], kj = [o.jaw0 || 0, ...(S.jaw || [0.02, 0.1, 0.05, 1, 1, 0.5])];
  // the trunk bends just enough to keep the pelvis at the height asked for
  const risolvi2 = (t, l = 0) => {
    const q = (k, d = 0) => z.at(k, Math.max(0, t - d * l)); const face = q(kf), c1 = q(kc), p1 = q(kp), h1 = q(kh, 0.07), y = q(ky) * B.hip; if (kn) P.n = q(kn, 0.03); P.h = h1;
    const prova = (b) => { P.p = E(p1.yaw, p1.lx + b * 0.42, p1.lz); P.c = E(c1.yaw, c1.lx + b, c1.lz); P.pin = face; P.root = V(); corpo(B, P); return B.Pw[0].y; };
    let lo = 0, hi = 1.75; if (prova(0) < y) { for (let i = 0; i < 7; i++) { const m = (lo + hi) / 2; if (prova(m) < y) lo = m; else hi = m; } prova(hi); }
    return face;
  };
  const chiave = `${c.st}|${T.x},${T.y},${T.z}`; if (!B._atto || B._atto.chiave !== chiave || z.ts < B._atto.ts) { const R = [0, 1, 2, 3, 4, 5, 6].map((i) => { risolvi2(z.b[i] - (i ? 1e-4 : 0)); return B.Pw[0].clone(); }); B._atto = { chiave, R }; } B._atto.ts = z.ts; const R = B._atto.R;
  const face = risolvi2(z.ts, 1), h = P.h; h.lz += z.w(5, 13) * 0.05; h.yaw += z.w(6, 11) * 0.05; h.lx += z.w(7, 12) * 0.035; face.add(z.trema(1, S.fermo ? 0.35 : 1));
  const resp = z.an * (1 - z.fa * 0.3) * (1 - z.k); P.shrug = { 1: 0.06 + 0.22 * resp + (z.tiene ? 0.05 * noise(c.t * 5, 3) : 0), [-1]: 0.06 + 0.22 * resp + (z.tiene ? 0.05 * noise(c.t * 5, 4) : 0) };
  const j = z.K(kj, 0.06); B.m.jaw = clamp(j + (z.tiene ? (0.06 + 0.1 * j) * noise(c.t * 6, 12) : 0));
  // ---- feet: planted until a step takes them under the next pelvis
  const lead = S.lead || 1, w = S.largo || 0.14, lontano = Math.hypot(R[6].x - R[5].x, R[6].z - R[5].z) > 0.14, passi = S.passi || [[3, 0.05, lead, 0.16], [3, 0.5, -lead, -0.26], ...(lontano ? [[5, 0, lead, 0.06, 0, 0.24], [5, 0.36, -lead, -0.08, 0, 0.24]] : [])];
  const vola = S.vola != null && z.ts >= z.b[S.vola]; P.feet = {};
  for (const s of [1, -1]) {
    let f = { ball: feet0[s].ball.clone(), yaw: feet0[s].yaw, pitch: feet0[s].pitch || 0 }, mosso = false;
    for (const [fa, u, ss2, dz, dx = 0, dur = 0.28, fino = fa + 1] of passi) {
      if (ss2 !== s) continue; const t0 = z.b[fa] + u * S.t[fa]; if (z.ts < t0) break; const q = clamp((z.ts - t0) / dur), g = R[fino], e = ry(V(s * w + dx, 0, 0), yaw).add(V(g.x, 0, g.z + dz)), mr = Math.sqrt(Math.max(0.01, (B.legLen * 0.97) ** 2 - Math.max(0, g.y - B.hipDrop - B.ank) ** 2)); e.z = clamp(e.z, g.z - mr - 0.1, g.z + mr); e.y = 0;
      const e2 = ss(0, 1, q), b = f.ball.clone().lerp(e, e2); b.y = Math.sin(q * Math.PI) * 0.1; f = { ball: b, yaw: lerp(f.yaw, yaw + s * 0.16, e2), pitch: lerp(f.pitch, dz < -0.15 ? 0.42 : 0, e2) + 0.35 * Math.sin(q * Math.PI) }; mosso = q < 1;
    }
    f.roll = 0; f.prova = true; f.planted = !mosso && !vola; P.feet[s] = f;
  }
  P.pin = face; P.root = V(); corpo(B, P);
  if (vola) for (const s of [1, -1]) { const q = ss(0, 0.35, z.ts - z.b[S.vola]), hp = B.hipJ(s), b = V(hp.x + s * 0.03, Math.max(0, hp.y - B.legLen * (S.gambe || 0.9) - 0.04), hp.z - 0.12 - 0.05 * s + 0.06 * Math.sin(c.t * 5 + s)); P.feet[s].ball.lerp(b, q); P.feet[s].pitch = lerp(P.feet[s].pitch, 0.9, q); }
  else {
    // heels come up first; if that is not enough the pelvis sinks and the face with it
    let need = 0; for (const s of [1, -1]) { const f = P.feet[s], hp = B.hipJ(s), dx = f.ball.x - hp.x, dz = f.ball.z - hp.z - Math.cos(f.yaw) * B.ball * 0.7, hy = Math.sqrt(Math.max(0.01, (B.legLen * 0.99) ** 2 - dx * dx - dz * dz)), n = hp.y - (f.ball.y + B.ank) - hy; if (n > 0) { const up = Math.min(1.1, Math.asin(clamp(n / (B.ball + 0.02)))); f.pitch = Math.max(f.pitch, up); need = Math.max(need, n - Math.sin(f.pitch) * B.ball); } }
    if (need > 0) { if (need > 0.07) { for (const s of [1, -1]) if (P.feet[s].pitch > 1) P.feet[s].planted = false; need = 0.07; } P.pin = null; P.root = B.Pw[0].clone(); P.root.y -= need; corpo(B, P); }
  }
  // ---- hands
  P.arm = {}; const fc = B.face(V()); for (const s of [1, -1]) { const k = (s > 0 ? S.armL : S.armR) || S.arm; P.arm[s] = mano(B, c, z, k || [null, null, null, null, null, null], s, fc, { sg: S.sg || 1 }); }
  for (const k of ['footL', 'footR']) if (B.contacts[k]) B.contacts[k].heavy = z.i === 3 || z.i === 4;      // the steps of the strike are the heavy ones
  for (const e of S.suoni || []) c.E(z.b[e[0]] + e[1] * S.t[e[0]], e[2], e[3]);
  if (S.extra) S.extra(c, B, P, z);
  P.face = face; return z;
}
