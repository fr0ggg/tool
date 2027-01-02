// Monster rig (round 2): real anatomy for the aberrations.
// Every monster is ONE dynamic mesh + ONE pixel atlas, made of
//   - bodies: the MakeHuman CC0 base mesh (src/human-base.js), re-proportioned bone by bone, sculpted,
//     cut into pieces if needed, posed with FK + two-bone IK and skinned on the CPU;
//   - grids: lofted tubes / sheets for what a human body does not have (long necks, cloth, hair, cases).
// The atlas is painted by rasterising the triangles with a procedural painter that works in the
// canonical coordinates of the base mesh, so clothes and faces never need hand-made UVs.
import * as THREE from '../vendor/three.module.js';
import { canvasTexture } from './textures.js';
import { HUMAN_BASE as HB } from './human-base.js';

export const V = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z);
export const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
export const ss = (a, b, x) => { const t = clamp((x - a) / (b - a)); return t * t * (3 - 2 * t); };
export const lerp = (a, b, t) => a + (b - a) * t;
export const fr = (x) => x - Math.floor(x);
export const hash = (n) => fr(Math.sin(n * 127.1 + 311.7) * 43758.5453);
export const noise = (t, seed = 0) => { const i = Math.floor(t), f = t - i, u = f * f * (3 - 2 * f); return lerp(hash(i + seed * 57.3), hash(i + 1 + seed * 57.3), u) * 2 - 1; };
export const TAU = Math.PI * 2;

// ------------------------------------------------------------------ base mesh tables
const NB = HB.bones.length, NV = HB.positions.length / 3, NT = HB.indices.length / 3;
export const BI = {}; HB.bones.forEach((b, i) => { BI[b.name] = i; });
const PAR = HB.bones.map((b) => b.parent);
const H0 = HB.bones.map((b) => V(...b.head));
// classes: 0 torso 1 neck 2 head 3 arm 4 hand 5 leg 6 foot
const CLS = HB.bones.map((b) => (/^(wrist|finger)/.test(b.name) ? 4 : /arm|clav/.test(b.name) ? 3 : /leg/.test(b.name) ? 5 : /^foot/.test(b.name) ? 6 : /^neck/.test(b.name) ? 1 : /^(head|jaw)$/.test(b.name) ? 2 : 0));
const KNOWN = /^(root|spine0\d|neck0\d|head|jaw|clavicle|upperarm01|lowerarm01|wrist|finger\d-\d|upperleg01|lowerleg01|foot)(\.[LR])?$/;
const OTHER = []; HB.bones.forEach((b, i) => { if (!KNOWN.test(b.name)) OTHER.push(i); });   // bones added to the base mesh later simply follow their parent
const JAW = HB.bones.findIndex((b) => b.name === 'jaw');
const SIDE = HB.bones.map((b) => (b.name.endsWith('.L') ? 1 : b.name.endsWith('.R') ? -1 : 0));
const childOf = (n) => {
  const m = n.match(/^(.*?)(\.[LR])?$/), s = m[2] || '', k = m[1];
  const t = { root: 'spine05', spine05: 'spine04', spine04: 'spine03', spine03: 'spine02', spine02: 'spine01', spine01: 'neck01', neck01: 'neck02', neck02: 'head', clavicle: 'upperarm01', upperarm01: 'lowerarm01', lowerarm01: 'wrist', upperleg01: 'lowerleg01', lowerleg01: 'foot' }[k];
  if (t) return t + s;
  const f = k.match(/^finger(\d)-(\d)$/); if (f && f[2] < 3) return `finger${f[1]}-${+f[2] + 1}${s}`;
  return null;
};
const AX = HB.bones.map((b) => { const c = childOf(b.name); return (c ? H0[BI[c]].clone() : V(...b.tail)).sub(V(...b.head)).normalize(); });
const JW = new Float32Array(HB.positions.length / 3); for (let i = 0; i < JW.length; i++) for (let j = 0; j < 4; j++) if (JAW >= 0 && HB.boneIndex[i * 4 + j] === JAW) JW[i] += HB.boneWeight[i * 4 + j];   // how much a vertex belongs to the lower jaw
const P0 = HB.positions, IDX = HB.indices, WI = HB.boneIndex, WW = HB.boneWeight;
// per-vertex class weights, dominant class, side
const VC = new Float32Array(NV * 7), VD = new Uint8Array(NV), VS = new Int8Array(NV), VB = [];
for (let i = 0; i < NV; i++) {
  let bw = -1;
  for (let j = 0; j < 4; j++) { const w = WW[i * 4 + j]; if (w <= 0) continue; VC[i * 7 + CLS[WI[i * 4 + j]]] += w; if (w > bw) { bw = w; VB[i] = HB.bones[WI[i * 4 + j]].name; VD[i] = CLS[WI[i * 4 + j]]; VS[i] = SIDE[WI[i * 4 + j]] || Math.sign(P0[i * 3]); } }
}
function smoothNormals(P, tris, out) {
  out.fill(0);
  for (let t = 0; t < tris.length; t += 3) {
    const a = tris[t] * 3, b = tris[t + 1] * 3, c = tris[t + 2] * 3;
    const ux = P[b] - P[a], uy = P[b + 1] - P[a + 1], uz = P[b + 2] - P[a + 2], vx = P[c] - P[a], vy = P[c + 1] - P[a + 1], vz = P[c + 2] - P[a + 2];
    const nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx;
    out[a] += nx; out[a + 1] += ny; out[a + 2] += nz; out[b] += nx; out[b + 1] += ny; out[b + 2] += nz; out[c] += nx; out[c + 1] += ny; out[c + 2] += nz;
  }
  for (let i = 0; i < out.length; i += 3) { const l = Math.hypot(out[i], out[i + 1], out[i + 2]) || 1; out[i] /= l; out[i + 1] /= l; out[i + 2] /= l; }
  return out;
}
const N0 = smoothNormals(P0, IDX, new Float32Array(NV * 3));
// inside of the mouth (the base mesh has a real mouth pocket behind the lips)
const INM = new Uint8Array(NV);
{
  const adj = Array.from({ length: NV }, () => []); for (let t = 0; t < IDX.length; t += 3) for (let k = 0; k < 3; k++) { const a = IDX[t + k], b = IDX[t + (k + 1) % 3]; adj[a].push(b); adj[b].push(a); }
  const inBox = (i) => { const x = P0[i * 3], y = P0[i * 3 + 1], z = P0[i * 3 + 2]; return Math.abs(x) < 0.045 && y > 1.5 && y < 1.61 && z > 0.05 && z < 0.1592 - 14.5 * x * x; };
  let seed = -1, bd = 1; for (let i = 0; i < NV; i++) { const d = Math.hypot(P0[i * 3], P0[i * 3 + 1] - 1.569, P0[i * 3 + 2] - 0.062); if (d < bd) { bd = d; seed = i; } }
  const st = [seed]; INM[seed] = 1; while (st.length) for (const j of adj[st.pop()]) if (!INM[j] && inBox(j)) { INM[j] = 1; st.push(j); }
}
export const MARK = { eye: V(0.0335, 1.6336, 0.15), mouth: V(0, 1.565, 0.165), jaw: V(0, 1.59, 0.068), head: V(0, 1.645, 0.045), face: V(0, 1.62, 0.16) };

// ------------------------------------------------------------------ pixel helpers
const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
export function ramp(hex, n = 6) {
  const c = new THREE.Color(hex), h = {}; c.getHSL(h, THREE.SRGBColorSpace); const out = [];
  for (let i = 0; i < n; i++) {
    const k = i / (n - 1), l = clamp(h.l * (0.22 + 1.1 * k)), s = clamp(h.s * (1.15 - 0.35 * k));
    const q = new THREE.Color().setHSL((h.h + (0.5 - k) * 0.035 + 1) % 1, s, l, THREE.SRGBColorSpace);
    out.push([Math.round(q.r ** (1 / 2.2) * 255), Math.round(q.g ** (1 / 2.2) * 255), Math.round(q.b ** (1 / 2.2) * 255)]);
  }
  return out;
}
export const tone = (R, v, px, py) => { const f = clamp(v) * (R.length - 1), i = Math.floor(f); return R[Math.min(R.length - 1, i + (f - i > (BAYER[(px & 3) + (py & 3) * 4] + 0.5) / 16 ? 1 : 0))]; };

// atlas layout of one body (pixels): front / back / side projections + cylindrical head chart
const SC = 270, CH = { f: [0, 0, 286, 405], b: [286, 0, 286, 405], s: [572, 0, 138, 405], h: [0, 406, 420, 190], a: [0, 768, 177, 105], e: [422, 558, 105, 37] };   // a: upper / under side of each arm (4 strips), e: the sides of the fingers (2 strips)
const AW = 712, AHT = 874;
// head chart: the face gets more pixels than the nape
const headU = (x, z) => { const a = Math.atan2(x, z - 0.04) / Math.PI, m = Math.abs(a); return 0.5 + 0.5 * Math.sign(a) * (1 - (1 - m) ** 1.4); };

// Painting an atlas is most of the build time. With PAINT.defer = [] the painting is queued as { n, fn(i) } jobs instead of run at once:
// the caller runs them in order, a few per frame, then calls rig.repaint(). Default (null): everything at once, as before.
export const PAINT = { defer: null };
export const paintJob = (n, fn) => { if (PAINT.defer) PAINT.defer.push({ n, fn, i: 0 }); else for (let i = 0; i < n; i++) fn(i); };

// ------------------------------------------------------------------ rig container
export function createRig(sets = 1) {
  const W = AW * sets, H = AHT, data = new Uint8ClampedArray(W * H * 4), mask = new Uint8Array(W * H);
  for (let i = 0; i < W * H; i++) { data[i * 4] = 20; data[i * 4 + 1] = 18; data[i * 4 + 2] = 18; data[i * 4 + 3] = 255; }
  const uv = [], idx = [], parts = [];
  let nv = 0, bodies = 0;
  const free = []; for (let s = 0; s < sets; s++) free.push({ x: s * AW, y: 597, w: 712, h: 171, cx: 0, cy: 0, rh: 0 }, { x: s * AW + 421, y: 406, w: 291, h: 150, cx: 0, cy: 0, rh: 0 });
  const rig = {
    W, H, data, mask, uv, idx, parts, pos: null, nor: null, mesh: null, prev: null, blend: 1,
    alloc(n) { const b = nv; nv += n; return b; },
    nextSet() { return Math.min(sets - 1, bodies++); },
    riserva(s) { for (const f of free) if (f.x === s * AW + 421) f.h = 0; },
    rect(w, h) {
      for (const f of free) {
        if (f.cx + w > f.w) { f.cx = 0; f.cy += f.rh; f.rh = 0; }
        if (f.cy + h <= f.h && f.cx + w <= f.w) { const r = { x: f.x + f.cx, y: f.y + f.cy, w, h }; f.cx += w; f.rh = Math.max(f.rh, h); return r; }
      }
      throw new Error('monster atlas full');
    },
    put(x, y, c, soft) { if (x < 0 || y < 0 || x >= W || y >= H) return; const k = y * W + x; if (soft && mask[k]) return; if (!soft) mask[k] = 1; data[k * 4] = c[0]; data[k * 4 + 1] = c[1]; data[k * 4 + 2] = c[2]; },
    build(mat) {
      const g = new THREE.BufferGeometry();
      rig.pos = new Float32Array(nv * 3); rig.nor = new Float32Array(nv * 3);
      g.setAttribute('position', new THREE.BufferAttribute(rig.pos, 3)); g.setAttribute('normal', new THREE.BufferAttribute(rig.nor, 3));
      g.setAttribute('uv', new THREE.BufferAttribute(new Float32Array(uv), 2)); g.setIndex(idx);
      g.attributes.position.setUsage(THREE.DynamicDrawUsage); g.attributes.normal.setUsage(THREE.DynamicDrawUsage);
      rig.mesh = new THREE.Mesh(g, mat); rig.mesh.frustumCulled = false; rig.geo = g;
      return rig.mesh;
    },
    texture() {
      const t = canvasTexture(W, (c) => c.putImageData(new ImageData(data, W, H), 0, 0), H);
      t.magFilter = t.minFilter = THREE.NearestFilter; t.generateMipmaps = false; t.wrapS = t.wrapT = THREE.ClampToEdgeWrapping; t.needsUpdate = true;
      rig.repaint = () => { t.image.getContext('2d').putImageData(new ImageData(data, W, H), 0, 0); t.needsUpdate = true; };
      return t;
    },
    snapshot() { if (rig.pos) { rig.prev = rig.prev || new Float32Array(rig.pos.length); rig.prev.set(rig.pos); } },
    flush(k = 1) {
      for (const p of parts) p.write();
      if (k < 1 && rig.prev) { const P = rig.pos, Q = rig.prev; for (let i = 0; i < P.length; i++) P[i] = Q[i] + (P[i] - Q[i]) * k; }
      rig.geo.attributes.position.needsUpdate = true; rig.geo.attributes.normal.needsUpdate = true;
    },
    get triangles() { return idx.length / 3; },
  };
  return rig;
}

// ------------------------------------------------------------------ body
// cfg: { leg:[u,l], arm:[u,l], neck, torso, head, hand, finger, foot, shoulders, hips, size,
//        thin:{arm,leg,neck,torso}, sculpt(p,i,info), keep(i,cls,side,p) -> bool, snap:'head'|bone, paint(s), cap:[r,g,b], jaw:{open,deep} }
const tV = V(), tV2 = V(), tV3 = V(), tQ = new THREE.Quaternion(), tQ2 = new THREE.Quaternion(), tM = new THREE.Matrix4(), tE = new THREE.Euler();
const bX = V(), bZ = V();
const basisQ = (dir, axis, out) => { const x = bX.copy(axis).addScaledVector(dir, -axis.dot(dir)).normalize(), z = bZ.crossVectors(x, dir); return out.setFromRotationMatrix(tM.makeBasis(x, dir, z)); };
export function makeBody(rig, cfg = {}) {
  const c = { leg: [1, 1], arm: [1, 1], neck: 1, torso: 1, head: 1, hand: 1, finger: 1, foot: 1, shoulders: 1, hips: 1, size: 1, ...cfg }, th = { arm: 1, leg: 1, neck: 1, torso: 1, ...(cfg.thin || {}) };
  const set = rig.nextSet();
  // ---- per bone scale (len along the bone, rad across)
  const LEN = new Float32Array(NB).fill(1), RAD = new Float32Array(NB).fill(1);
  HB.bones.forEach((b, i) => {
    const n = b.name.replace(/\.[LR]$/, '');
    if (n === 'root') { RAD[i] = th.torso; LEN[i] = 1; }
    else if (/^spine/.test(n)) { LEN[i] = c.torso; RAD[i] = th.torso; }
    else if (/^neck/.test(n)) { LEN[i] = c.neck; RAD[i] = th.neck; }
    else if (n === 'head' || n === 'jaw') { LEN[i] = RAD[i] = c.head; }
    else if (n === 'clavicle') { LEN[i] = c.shoulders; RAD[i] = th.torso; }
    else if (n === 'upperarm01') { LEN[i] = c.arm[0]; RAD[i] = th.arm; }
    else if (n === 'lowerarm01') { LEN[i] = c.arm[1]; RAD[i] = th.arm; }
    else if (n === 'wrist') { LEN[i] = RAD[i] = c.hand; }
    else if (/^finger/.test(n)) { LEN[i] = c.hand * c.finger; RAD[i] = c.hand; }
    else if (n === 'upperleg01') { LEN[i] = c.leg[0]; RAD[i] = th.leg; }
    else if (n === 'lowerleg01') { LEN[i] = c.leg[1]; RAD[i] = th.leg; }
    else if (n === 'foot') { LEN[i] = RAD[i] = c.foot; }
    if (c.bones && c.bones[b.name]) { LEN[i] *= c.bones[b.name][0]; RAD[i] *= c.bones[b.name][1]; }
  });
  const Mb = (i, v, out) => { const a = AX[i], d = v.dot(a) * (LEN[i] - RAD[i]); return out.copy(v).multiplyScalar(RAD[i]).addScaledVector(a, d); };
  const N = []; // new rest heads
  for (let i = 0; i < NB; i++) {
    if (PAR[i] < 0) { N.push(H0[i].clone()); continue; }
    const off = tV.copy(H0[i]).sub(H0[PAR[i]]);
    if (CLS[i] === 5 && PAR[i] === 0) off.x *= c.hips;
    N.push(Mb(PAR[i], off, V()).add(N[PAR[i]]));
  }
  // ---- rest positions: sculpt in canonical space, then re-proportion
  const R = new Float32Array(NV * 3), p = V(), q = V(), acc = V();
  const info = { hw: 0, cls: 0, side: 0, inMouth: 0, eye: 0 };
  const restOf = (i, src, out) => {
    acc.set(0, 0, 0);
    for (let j = 0; j < 4; j++) { const w = WW[i * 4 + j]; if (w <= 0) continue; const b = WI[i * 4 + j]; Mb(b, q.copy(src).sub(H0[b]), tV).add(N[b]); acc.addScaledVector(tV, w); }
    return out.copy(acc);
  };
  const sculpted = (i, out) => {
    out.set(P0[i * 3], P0[i * 3 + 1], P0[i * 3 + 2]);
    info.hw = VC[i * 7 + 2]; info.cls = VD[i]; info.side = VS[i]; info.inMouth = INM[i]; info.eye = HB.eye[i]; info.jw = JW[i];
    // default: flatten the bust so every torso reads as a clothed, sexless trunk
    if (VD[i] === 0 && out.y > 1.17 && out.y < 1.4 && out.z > 0.09) out.z = 0.09 + (out.z - 0.09) * lerp(1, 0.2, ss(1.17, 1.24, out.y) * ss(1.4, 1.33, out.y));
    if (c.sculpt) c.sculpt(out, i, info);
    if (c.paint && c.paint.inflate) { const a = c.paint.inflate(out, info); if (a) { out.x += N0[i * 3] * a; out.y += N0[i * 3 + 1] * a * 0.5; out.z += N0[i * 3 + 2] * a; } }
    return out;
  };
  for (let i = 0; i < NV; i++) { restOf(i, sculpted(i, p), acc); R[i * 3] = acc.x; R[i * 3 + 1] = acc.y; R[i * 3 + 2] = acc.z; }
  // ---- morphs (sparse deltas in rest space)
  const morphs = {}, Rc = new Float32Array(R);
  const addMorph = (name, fn) => {
    const ix = [], dl = [], a = V(), b = V();
    for (let i = 0; i < NV; i++) {
      sculpted(i, p); a.copy(p); if (fn(p, i, info) === false) continue; if (p.distanceToSquared(a) < 1e-10) continue;
      restOf(i, p, b); ix.push(i); dl.push(b.x - R[i * 3], b.y - R[i * 3 + 1], b.z - R[i * 3 + 2]);
    }
    morphs[name] = { ix, dl, a: 0, cur: 0 };
  };
  const jw = { open: 0.5, ...(c.jaw || {}) };
  // ---- triangles kept, charts, duplicated vertices
  const keepV = new Uint8Array(NV).fill(1);
  if (c.keep) for (let i = 0; i < NV; i++) keepV[i] = c.keep(i, VD[i], VS[i], p.set(P0[i * 3], P0[i * 3 + 1], P0[i * 3 + 2]), VB[i]) ? 1 : 0;
  const tris = []; for (let t = 0; t < NT; t++) { const a = IDX[t * 3], b = IDX[t * 3 + 1], d = IDX[t * 3 + 2]; if (!c.hidden && keepV[a] && keepV[b] && keepV[d]) tris.push(a, b, d); }
  const RN = smoothNormals(R, tris, new Float32Array(NV * 3));
  // cavity: > 0 in creases and hollows (baked into the paint so forms read at 360x640)
  const cav = new Float32Array(NV), cn = new Uint16Array(NV);
  for (let t = 0; t < tris.length; t += 3) for (let k = 0; k < 3; k++) {
    const a = tris[t + k], b = tris[t + (k + 1) % 3], dx = R[b * 3] - R[a * 3], dy = R[b * 3 + 1] - R[a * 3 + 1], dz = R[b * 3 + 2] - R[a * 3 + 2], l = Math.hypot(dx, dy, dz) || 1;
    cav[a] += (RN[a * 3] * dx + RN[a * 3 + 1] * dy + RN[a * 3 + 2] * dz) / l; cn[a]++;
    cav[b] -= (RN[b * 3] * dx + RN[b * 3 + 1] * dy + RN[b * 3 + 2] * dz) / l; cn[b]++;
  }
  for (let i = 0; i < NV; i++) if (cn[i]) cav[i] /= cn[i];
  if (c.testaGrande) rig.riserva(set);      // a head alone in its set gets the charts of the missing body: three times finer
  const ox = set * AW, dupKey = new Map(), dupOrig = [], duv = [], ptx = [], bidx = [];
  const mouthR = c.hidden ? null : rig.rect(34, 26);
  const chartOf = (a, b, d) => {
    if (VD[a] === 2 && INM[a] + INM[b] + INM[d] > 0) return 4;
    if (VD[a] === 2 && VD[b] === 2 && VD[d] === 2) return 3;
    const ux = P0[b * 3] - P0[a * 3], uy = P0[b * 3 + 1] - P0[a * 3 + 1], uz = P0[b * 3 + 2] - P0[a * 3 + 2], vx = P0[d * 3] - P0[a * 3], vy = P0[d * 3 + 1] - P0[a * 3 + 1], vz = P0[d * 3 + 2] - P0[a * 3 + 2];
    const nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx;
    if (VD[a] > 2 && VD[a] < 5 && VD[b] > 2 && VD[b] < 5 && VD[d] > 2 && VD[d] < 5) { const sd = Math.sign(P0[a * 3]), m = nx * sd * 0.728 + ny * 0.686, e = Math.abs(nx * sd * 0.686 - ny * 0.728); if (e > Math.abs(m) && e > Math.abs(nz) && VD[a] + VD[b] + VD[d] === 12) return sd > 0 ? 9 : 10; return Math.abs(m) > Math.abs(nz) * 0.85 ? 5 + (sd > 0 ? 0 : 1) + (m > 0 ? 0 : 2) : nz > 0 ? 0 : 1; }
    return Math.abs(nz) >= Math.abs(nx) * 0.8 ? (nz > 0 ? 0 : 1) : 2;
  };
  const chartUV = (i, ch, wrap) => {
    const x = P0[i * 3], y = P0[i * 3 + 1], z = P0[i * 3 + 2];
    if (ch === 0) return [CH.f[0] + (x + 0.528) * SC, CH.f[1] + (1.5 - y) * SC];
    if (ch === 1) return [CH.b[0] + (0.528 - x) * SC, CH.b[1] + (1.5 - y) * SC];
    if (ch === 2) return [CH.s[0] + (z + 0.125) * SC, CH.s[1] + (1.5 - y) * SC];
    if (ch === 4) return [mouthR.x - ox + 17 + clamp(x / 0.04, -1, 1) * 15, mouthR.y + 2 + clamp((0.165 - z) / 0.1) * 21];
    if (ch > 8) return [CH.e[0] + (ch - 9) * CH.e[2] + 2 + (z + 0.042) * 260, CH.e[1] + 2 + ((Math.abs(x) - 0.15) * 0.728 + (y - 1.42) * 0.686 + 0.057) * 260];
    if (ch > 4) return [CH.a[0] + (ch - 5) * CH.a[2] + 2 + ((Math.abs(x) - 0.15) * 0.686 + (1.44 - y) * 0.728 + 0.074) * 260, CH.a[1] + 2 + (z + 0.042) * 260];
    let u = headU(x, z); if (wrap && u < 0.5) u += 1; u = Math.min(u, 1.2);
    if (c.testaGrande) return [4 + u * 586, 2 + (1.765 - y) / 0.33 * 590];
    return [CH.h[0] + 4 + u * 340, CH.h[1] + 2 + (1.765 - y) / 0.33 * 186];
  };
  const base0 = rig.uv.length / 2;
  for (let t = 0; t < tris.length; t += 3) {
    const v3 = [tris[t], tris[t + 1], tris[t + 2]], ch = chartOf(...v3);
    let wrap = false;
    if (ch === 3) { const us = v3.map((i) => headU(P0[i * 3], P0[i * 3 + 2])); wrap = Math.max(...us) - Math.min(...us) > 0.5; }
    const tri = [];
    for (const i of v3) {
      const key = i * 32 + ch + (wrap ? 16 : 0); let d = dupKey.get(key);
      if (d === undefined) { d = dupOrig.length; dupKey.set(key, d); dupOrig.push(i); const [u, v] = chartUV(i, ch, wrap); ptx.push(u, v); duv.push((u + ox) / rig.W, 1 - v / rig.H); }
      tri.push(d);
    }
    bidx.push(...tri);
  }
  // caps over the cuts (partial bodies): fan to the loop centre, painted with cfg.cap
  const used = new Uint8Array(NV); for (const i of tris) used[i] = 1; if (c.hidden || c.skinAll) used.fill(1);
  const extra = []; // {pos: Vector3 rest, bone}
  if (c.keep && !c.hidden && !c.noCap) {
    const E = new Map();
    for (let t = 0; t < tris.length; t += 3) for (let k = 0; k < 3; k++) { const a = tris[t + k], b = tris[t + (k + 1) % 3], key = a < b ? a * 4096 + b : b * 4096 + a; E.set(key, E.has(key) ? null : [a, b]); }
    const nxt = new Map(); for (const e of E.values()) if (e) nxt.set(e[1], e[0]);   // reversed so the cap faces out
    const capR = rig.rect(4, 4), cc = c.cap || [26, 18, 18]; for (let y = 0; y < 4; y++) for (let x = 0; x < 4; x++) rig.put(capR.x + x, capR.y + y, cc);
    const cu = (capR.x + 2) / rig.W, cv2 = 1 - (capR.y + 2) / rig.H;
    const seen = new Set();
    for (const s of nxt.keys()) {
      if (seen.has(s)) continue; const loop = []; let a = s;
      while (a !== undefined && !seen.has(a)) { seen.add(a); loop.push(a); a = nxt.get(a); }
      if (loop.length < 3) continue;
      if (c.capPiano && loop.length > 3) {   // a long flat cut (a body split lengthways): filled by ear clipping in its own plane, every corner stays on its own bones
        const nn = V(); for (let k = 0; k < loop.length; k++) { const a0 = loop[k] * 3, b0 = loop[(k + 1) % loop.length] * 3; nn.x += (R[a0 + 1] - R[b0 + 1]) * (R[a0 + 2] + R[b0 + 2]); nn.y += (R[a0 + 2] - R[b0 + 2]) * (R[a0] + R[b0]); nn.z += (R[a0] - R[b0]) * (R[a0 + 1] + R[b0 + 1]); }
        nn.normalize(); const ux = V(Math.abs(nn.x) > 0.8 ? 0 : 1, Math.abs(nn.x) > 0.8 ? 1 : 0, 0); ux.addScaledVector(nn, -ux.dot(nn)).normalize(); const uy = V().crossVectors(nn, ux), pv = V();
        const ld = loop.map((i) => { const d = dupOrig.length; dupOrig.push(i); duv.push(cu, cv2); ptx.push(-1, -1); return d; });
        for (const f of THREE.ShapeUtils.triangulateShape(loop.map((i) => { pv.set(R[i * 3], R[i * 3 + 1], R[i * 3 + 2]); return new THREE.Vector2(pv.dot(ux), pv.dot(uy)); }), [])) bidx.push(ld[f[0]], ld[f[1]], ld[f[2]]);
        continue;
      }
      const cen = V(); for (const i of loop) cen.add(tV.set(R[i * 3], R[i * 3 + 1], R[i * 3 + 2])); cen.multiplyScalar(1 / loop.length);
      const ci = dupOrig.length; dupOrig.push(NV + extra.length); duv.push(cu, cv2); ptx.push(-1, -1);
      let bb = 0, bw = -1; for (let j = 0; j < 4; j++) if (WW[loop[0] * 4 + j] > bw) { bw = WW[loop[0] * 4 + j]; bb = WI[loop[0] * 4 + j]; }
      extra.push({ pos: cen, bone: bb });
      const ld = loop.map((i) => { const d = dupOrig.length; dupOrig.push(i); duv.push(cu, cv2); ptx.push(-1, -1); return d; });
      for (let k = 0; k < ld.length; k++) bidx.push(ci, ld[k], ld[(k + 1) % ld.length]);
    }
  }
  const nd = dupOrig.length, vbase = rig.alloc(nd);
  for (const x of duv) rig.uv.push(x);
  for (const x of bidx) rig.idx.push(x + vbase);
  // ---- paint the atlas
  if (c.paint && !c.noPaint && !c.hidden) {
    const s = { x: 0, y: 0, z: 0, nx: 0, ny: 0, nz: 0, cav: 0, w: new Float32Array(7), eye: 0, mouth: 0, px: 0, py: 0, side: 0 };
    paintJob(Math.ceil(tris.length / 3), (ti) => { const t = ti * 3;
      const d0 = bidx[t], d1 = bidx[t + 1], d2 = bidx[t + 2], i0 = dupOrig[d0], i1 = dupOrig[d1], i2 = dupOrig[d2];
      const x0 = ptx[d0 * 2], y0 = ptx[d0 * 2 + 1], x1 = ptx[d1 * 2], y1 = ptx[d1 * 2 + 1], x2 = ptx[d2 * 2], y2 = ptx[d2 * 2 + 1];
      const area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0); if (Math.abs(area) < 1e-6) return;
      if (HB.eye[i0] && HB.eye[i1] && HB.eye[i2] && P0[i0 * 3 + 2] + P0[i1 * 3 + 2] + P0[i2 * 3 + 2] < 0.1316 * 3) return;   // back of the eyeball
      const pad = 1.3 * Math.max(Math.hypot(x1 - x0, y1 - y0), Math.hypot(x2 - x1, y2 - y1), Math.hypot(x0 - x2, y0 - y2)) / Math.abs(area);
      const mnx = Math.floor(Math.min(x0, x1, x2) - 1), mxx = Math.ceil(Math.max(x0, x1, x2) + 1), mny = Math.floor(Math.min(y0, y1, y2) - 1), mxy = Math.ceil(Math.max(y0, y1, y2) + 1);
      for (let py = mny; py <= mxy; py++) for (let px = mnx; px <= mxx; px++) {
        const cx = px + 0.5, cy = py + 0.5;
        let l1 = ((cx - x0) * (y2 - y0) - (x2 - x0) * (cy - y0)) / area, l2 = ((x1 - x0) * (cy - y0) - (cx - x0) * (y1 - y0)) / area, l0 = 1 - l1 - l2;
        if (l0 < -pad || l1 < -pad || l2 < -pad) continue;
        const soft = l0 < 0 || l1 < 0 || l2 < 0;
        if (soft) { l0 = clamp(l0); l1 = clamp(l1); l2 = clamp(l2); const sm = l0 + l1 + l2; l0 /= sm; l1 /= sm; l2 /= sm; }
        s.x = P0[i0 * 3] * l0 + P0[i1 * 3] * l1 + P0[i2 * 3] * l2; s.y = P0[i0 * 3 + 1] * l0 + P0[i1 * 3 + 1] * l1 + P0[i2 * 3 + 1] * l2; s.z = P0[i0 * 3 + 2] * l0 + P0[i1 * 3 + 2] * l1 + P0[i2 * 3 + 2] * l2;
        s.nx = RN[i0 * 3] * l0 + RN[i1 * 3] * l1 + RN[i2 * 3] * l2; s.ny = RN[i0 * 3 + 1] * l0 + RN[i1 * 3 + 1] * l1 + RN[i2 * 3 + 1] * l2; s.nz = RN[i0 * 3 + 2] * l0 + RN[i1 * 3 + 2] * l1 + RN[i2 * 3 + 2] * l2;
        s.cav = cav[i0] * l0 + cav[i1] * l1 + cav[i2] * l2;
        for (let k = 0; k < 7; k++) s.w[k] = VC[i0 * 7 + k] * l0 + VC[i1 * 7 + k] * l1 + VC[i2 * 7 + k] * l2;
        s.eye = Math.abs(HB.eye[i0]) * l0 + Math.abs(HB.eye[i1]) * l1 + Math.abs(HB.eye[i2]) * l2; s.mouth = INM[i0] + INM[i1] + INM[i2] > 0 ? 1 : 0;
        s.px = px; s.py = py; s.side = s.x >= 0 ? 1 : -1;
        rig.put(px + ox, py, c.paint(s), soft);
      }
    });
  }
  // ---- skeleton state
  const Qw = HB.bones.map(() => new THREE.Quaternion()), Pw = HB.bones.map((_, i) => N[i].clone()), ql = HB.bones.map(() => new THREE.Quaternion());
  const bm = new Float32Array(NB * 12);
  const TORSO = ['spine05', 'spine04', 'spine03', 'spine02', 'spine01', 'neck01', 'neck02', 'head', 'clavicle.L', 'clavicle.R', 'upperarm01.L', 'upperarm01.R', 'upperleg01.L', 'upperleg01.R'].map((n) => BI[n]);
  const fk = (i) => { const pa = PAR[i]; Qw[i].copy(Qw[pa]).multiply(ql[i]); Pw[i].copy(N[i]).sub(N[pa]).applyQuaternion(Qw[pa]).add(Pw[pa]); };
  const limb = (s, kind) => {
    const sf = s > 0 ? '.L' : '.R', a = BI[(kind === 'arm' ? 'upperarm01' : 'upperleg01') + sf], b = BI[(kind === 'arm' ? 'lowerarm01' : 'lowerleg01') + sf], e = BI[(kind === 'arm' ? 'wrist' : 'foot') + sf];
    const dU = N[b].clone().sub(N[a]), dL = N[e].clone().sub(N[b]), l1 = dU.length(), l2 = dL.length(); dU.normalize(); dL.normalize();
    const chain = N[e].clone().sub(N[a]).normalize(), perp = N[b].clone().sub(N[a]); perp.addScaledVector(chain, -perp.dot(chain));
    if (perp.length() < 1e-4) perp.set(0, 0, kind === 'arm' ? -1 : 1); perp.normalize();
    const ax0 = V().crossVectors(perp, chain).normalize();
    return { a, b, e, l1, l2, iU: basisQ(dU, ax0, new THREE.Quaternion()).invert(), iL: basisQ(dL, ax0, new THREE.Quaternion()).invert() };
  };
  const LIMB = { arm: { 1: limb(1, 'arm'), [-1]: limb(-1, 'arm') }, leg: { 1: limb(1, 'leg'), [-1]: limb(-1, 'leg') } };
  // hands
  const HAND = {};
  for (const s of [1, -1]) {
    const sf = s > 0 ? '.L' : '.R', w = BI['wrist' + sf], dir = N[BI['finger3-1' + sf]].clone().sub(N[w]).normalize();
    const nrm = V().crossVectors(dir, N[BI['finger2-1' + sf]].clone().sub(N[BI['finger5-1' + sf]])).normalize(); if (nrm.x * s > 0) nrm.negate();
    const fingers = [];
    for (let f = 1; f <= 5; f++) {
      const bs = [1, 2, 3].map((k) => BI[`finger${f}-${k}${sf}`]), fd = N[bs[2]].clone().sub(N[bs[0]]).normalize();
      fingers.push({ bs, axis: V().crossVectors(fd, nrm).normalize(), spr: V().copy(nrm).multiplyScalar((f - 3.2) * (f === 1 ? 0 : 1)) });
    }
    HAND[s] = { w, dir, nrm, fingers, inv: basisQ(dir, V().crossVectors(nrm, dir).normalize(), new THREE.Quaternion()).invert(), len: N[BI['finger3-3' + sf]].distanceTo(N[w]) + 0.02 * c.hand * c.finger };
  }
  const footS = c.foot, ANK = 0.076 * footS;
  const B = {
    cfg: c, N, Qw, Pw, morphs, addMorph, m: {},
    hip: 0, legLen: LIMB.leg[1].l1 + LIMB.leg[1].l2, armLen: LIMB.arm[1].l1 + LIMB.arm[1].l2, ank: ANK, ball: 0.125 * footS, heel: 0.055 * footS, handLen: HAND[1].len,
    hipW: Math.abs(N[BI['upperleg01.L']].x), shW: Math.abs(N[BI['upperarm01.L']].x), shY: 0, headY: 0, faceOff: V(), contacts: {},
    // torso chain. o: { root:V, yaw,pitch,roll, sp:[p,y,r], nk:[p,y,r], hd:[p,y,r], shrug:[L,R], pin:V (face lands here) }
    torso(o) {
      if (o.q) Qw[0].copy(o.q); else Qw[0].setFromEuler(tE.set(o.pitch || 0, o.yaw || 0, o.roll || 0, 'YXZ')); Pw[0].copy(o.root);
      const sp = o.sp || [0, 0, 0], nk = o.nk || [0, 0, 0], hd = o.hd || [0, 0, 0];
      for (let k = 1; k <= 5; k++) ql[k].setFromEuler(tE.set(sp[0] / 5, sp[1] / 5, sp[2] / 5, 'YXZ'));
      ql[6].setFromEuler(tE.set(nk[0] / 2, nk[1] / 2, nk[2] / 2, 'YXZ')); ql[7].copy(ql[6]); ql[8].setFromEuler(tE.set(hd[0], hd[1], hd[2], 'YXZ'));
      const sh = o.shrug || [0, 0];
      ql[BI['clavicle.L']].setFromEuler(tE.set(0, 0, sh[0], 'YXZ')); ql[BI['clavicle.R']].setFromEuler(tE.set(0, 0, -sh[1], 'YXZ'));
      for (const i of TORSO) { if (CLS[i] !== 0 && CLS[i] !== 1 && CLS[i] !== 2 && !/clav/.test(HB.bones[i].name)) { const pa = PAR[i]; Pw[i].copy(N[i]).sub(N[pa]).applyQuaternion(Qw[pa]).add(Pw[pa]); Qw[i].copy(Qw[pa]); } else fk(i); }
      if (o.pin) { const d = tV.copy(o.pin).sub(B.face(tV2)); Pw[0].add(d); for (const i of TORSO) Pw[i].add(d); }
      if (JAW >= 0) { ql[JAW].setFromEuler(tE.set(jw.open * (B.m.jaw || 0), 0, 0, 'YXZ')); fk(JAW); }
      for (const i of OTHER) { ql[i].identity(); fk(i); }
      return B;
    },
    face(out = V()) { return out.copy(B.faceOff).applyQuaternion(Qw[8]).add(Pw[8]); },
    headPoint(off, out = V()) { return out.copy(off).multiplyScalar(c.head).applyQuaternion(Qw[8]).add(Pw[8]); },
    shoulder(s, out = V()) { return out.copy(Pw[LIMB.arm[s].a]); },
    hipJ(s, out = V()) { return out.copy(Pw[LIMB.leg[s].a]); },
    // a point of the base mesh in canonical metres (e.g. a tooth), sculpted like the skin around it, riding a bone rigidly
    anchor(x, y, z, bone = 'head') {
      const i = BI[bone], a = V(x, y, z); info.hw = 1; info.cls = 2; info.side = Math.sign(x); info.inMouth = 1; info.eye = 0; info.jw = bone === 'jaw' ? 1 : 0; if (c.sculpt) c.sculpt(a, -1, info);
      const o = Mb(i, a.sub(H0[i]), V()); return (out = V()) => out.copy(o).applyQuaternion(Qw[i]).add(Pw[i]);
    },
    bonePos(name, out = V()) { return out.copy(Pw[BI[name]]); },
    setBone(name, quat, pos) { const i = BI[name]; Qw[i].copy(quat); Pw[i].copy(pos); },
    local(v, out = V()) { return out.copy(v).applyQuaternion(Qw[0]).add(Pw[0]); },   // pelvis space -> rig space
    chest(v, out = V()) { return out.copy(v).applyQuaternion(Qw[5]).add(Pw[5]); },  // upper-chest space (origin at spine01)
    // two-bone IK. pole = world direction the elbow/knee points to; o.inv bends the joint the wrong way
    ik(kind, s, target, pole, o = {}) {
      const L = LIMB[kind][s], a = Pw[L.a], d = tV.copy(target).sub(a); let len = d.length();
      const mx = (L.l1 + L.l2) * (o.stretch || 0.999), mn = Math.abs(L.l1 - L.l2) + 0.01; len = clamp(len, mn, mx); d.normalize();
      const x = (L.l1 * L.l1 - L.l2 * L.l2 + len * len) / (2 * len), h = Math.sqrt(Math.max(0, L.l1 * L.l1 - x * x));
      const pp = tV2.copy(pole).addScaledVector(d, -pole.dot(d)); if (pp.lengthSq() < 1e-8) pp.set(d.y, d.z, d.x).addScaledVector(d, -(d.y * d.x + d.z * d.y + d.x * d.z)); pp.normalize();
      const axis = V().crossVectors(pp, d).normalize(), el = Pw[L.b].copy(a).addScaledVector(d, x).addScaledVector(pp, o.inv ? -h : h);
      const end = Pw[L.e].copy(a).addScaledVector(d, len);
      const dU = V().copy(el).sub(a).normalize(), dL = V().copy(end).sub(el).normalize();
      basisQ(dU, axis, Qw[L.a]).multiply(L.iU); basisQ(dL, axis, Qw[L.b]).multiply(L.iL); Qw[L.e].copy(Qw[L.b]);
      return end;
    },
    // arm: hand (wrist) target; o.dir/o.nrm orient the hand (fingers / palm normal), o.curl 0..1, o.spread
    arm(s, target, pole, o = {}) {
      B.ik('arm', s, target, pole || tV3.set(s * 0.3, -0.3, -1), o);
      const Hd = HAND[s];
      if (o.dir) { const n = o.nrm || tV.set(0, -1, 0); basisQ(tV3.copy(o.dir).normalize(), V().crossVectors(n, o.dir).normalize(), Qw[Hd.w]).multiply(Hd.inv); }
      return B.fingers(s, o.curl == null ? 0.25 : o.curl, o.spread || 0);
    },
    fingers(s, curl, spread = 0) {
      const Hd = HAND[s];
      Hd.fingers.forEach((f, k) => {
        const cu = Array.isArray(curl) ? curl[k] : curl;
        f.bs.forEach((b, j) => {
          tQ.setFromAxisAngle(f.axis, cu * (k === 0 ? [0.5, 0.5, 0.6][j] : [1.25, 1.5, 1.1][j]));
          if (j === 0 && spread) tQ.premultiply(tQ2.setFromAxisAngle(tV.copy(Hd.nrm), spread * (k === 0 ? -1.2 : (k - 2.2) * 0.22) * -s));
          ql[b].copy(tQ); fk(b);
        });
      });
      return B;
    },
    // rigid socket for a loose piece (an arm, a hand): every bone follows the frame, the shoulder lands on pos
    socket(s, pos, quat, at = 'upperarm01') { const a = BI[at + (s > 0 ? '.L' : '.R')]; for (let i = 0; i < NB; i++) { Qw[i].copy(quat); Pw[i].copy(N[i]).sub(N[a]).applyQuaternion(quat).add(pos); } return B; },
    // a loose head: the head bone goes to pos/quat, the jaw follows
    headAt(pos, quat) { for (let i = 0; i < NB; i++) { Qw[i].copy(quat); Pw[i].copy(N[i]).sub(N[8]).applyQuaternion(quat).add(pos); } if (JAW >= 0) { ql[JAW].setFromEuler(tE.set(jw.open * (B.m.jaw || 0), 0, 0, 'YXZ')); fk(JAW); } return B; },
    handQ(s, dir, nrm, out = new THREE.Quaternion()) { return basisQ(tV.copy(dir).normalize(), V().crossVectors(nrm, dir).normalize(), out).multiply(HAND[s].inv); },
    // a loose arm (no body): shoulder at pos, IK to target, everything that is not this arm follows the upper arm
    looseArm(s, pos, target, pole, o = {}) {
      const L = LIMB.arm[s]; Pw[L.a].copy(pos); B.arm(s, target, pole, o);
      for (let i = 0; i < NB; i++) { if ((CLS[i] === 3 || CLS[i] === 4) && SIDE[i] === s && !/clav/.test(HB.bones[i].name)) continue; Qw[i].copy(Qw[L.a]); Pw[i].copy(N[i]).sub(N[L.a]).applyQuaternion(Qw[L.a]).add(pos); }
      return B;
    },
    handTip(s, out = V()) { return out.copy(HAND[s].dir).multiplyScalar(HAND[s].len).applyQuaternion(Qw[HAND[s].w]).add(Pw[HAND[s].w]); },
    // leg: f = { ball:V (ground contact under the ball of the foot), pitch (heel up > 0), yaw, roll }
    leg(s, f, pole, o = {}) {
      const L = LIMB.leg[s], yaw = f.yaw || 0, pt = f.pitch || 0;
      const Qf = tQ2.setFromEuler(tE.set(pt, yaw, f.roll || 0, 'YXZ'));
      // ankle from the pivot: the ball when the heel is up, the heel when the toes are up
      const piv = pt >= 0 ? 0 : -(B.ball + B.heel), an = V(0, ANK, -B.ball - piv).applyQuaternion(Qf);
      an.x += f.ball.x - Math.sin(yaw) * -piv; an.y += f.ball.y; an.z += f.ball.z + Math.cos(yaw) * piv;
      const hip = Pw[L.a], dd = an.distanceTo(hip), mx = (L.l1 + L.l2) * 0.999;
      if (dd > mx && !o.noClamp) an.sub(hip).multiplyScalar(mx / dd).add(hip);
      B.ik('leg', s, an, pole || tV3.set(Math.sin(yaw) + s * 0.12, 0, Math.cos(yaw)), o);
      Qw[L.e].copy(Qf);
      const c2 = B.contacts[s > 0 ? 'footL' : 'footR'] || (B.contacts[s > 0 ? 'footL' : 'footR'] = { p: V(), planted: false });
      c2.p.set(0, -ANK, B.ball).applyQuaternion(Qf).add(Pw[L.e]); c2.planted = !!f.planted && pt >= 0 && !(f.prova && dd > mx + 0.008);
      return B;
    },
    // lower the pelvis until both ankles are reachable (call after torso(), before leg())
    reach(root, feet, slack = 0.995) {
      for (let it = 0; it < 4; it++) {
        let need = 0;
        for (const s of [1, -1]) { const f = feet[s]; if (!f || f.free) continue; const hx = root.x + s * B.hipW, dx = f.ball.x - hx, dz = f.ball.z - B.ball * 0.6 - root.z, hy = Math.sqrt(Math.max(0.01, ((LIMB.leg[s].l1 + LIMB.leg[s].l2) * slack) ** 2 - dx * dx - dz * dz)); need = Math.max(need, root.y - (B.N[0].y - B.N[BI['upperleg01.L']].y) - (f.ball.y + ANK) - hy); }
        if (need <= 0) break; root.y -= need;
      }
      return root;
    },
    write() {
      if (jw.gape) B.m._gape = clamp(B.m.jaw || 0);
      // morphs
      for (const k in morphs) { const m = morphs[k], a = B.m[k] || 0; if (a === m.cur) continue; const d = a - m.cur; m.cur = a; for (let j = 0; j < m.ix.length; j++) { const i = m.ix[j] * 3; Rc[i] += m.dl[j * 3] * d; Rc[i + 1] += m.dl[j * 3 + 1] * d; Rc[i + 2] += m.dl[j * 3 + 2] * d; } }
      for (let b = 0; b < NB; b++) {
        const e = tM.makeRotationFromQuaternion(Qw[b]).elements, n = N[b], o = b * 12;
        bm[o] = e[0]; bm[o + 1] = e[4]; bm[o + 2] = e[8]; bm[o + 3] = Pw[b].x - (e[0] * n.x + e[4] * n.y + e[8] * n.z);
        bm[o + 4] = e[1]; bm[o + 5] = e[5]; bm[o + 6] = e[9]; bm[o + 7] = Pw[b].y - (e[1] * n.x + e[5] * n.y + e[9] * n.z);
        bm[o + 8] = e[2]; bm[o + 9] = e[6]; bm[o + 10] = e[10]; bm[o + 11] = Pw[b].z - (e[2] * n.x + e[6] * n.y + e[10] * n.z);
      }
      const S = B._S || (B._S = new Float32Array((NV + extra.length) * 3)), SN = B._SN || (B._SN = new Float32Array((NV + extra.length) * 3));
      const one = (x, y, z, i, k) => {
        let ox2 = 0, oy = 0, oz = 0;
        for (let j = 0; j < 4; j++) { const w = WW[i * 4 + j]; if (w <= 0) continue; const o = WI[i * 4 + j] * 12; ox2 += w * (bm[o] * x + bm[o + 1] * y + bm[o + 2] * z + bm[o + 3]); oy += w * (bm[o + 4] * x + bm[o + 5] * y + bm[o + 6] * z + bm[o + 7]); oz += w * (bm[o + 8] * x + bm[o + 9] * y + bm[o + 10] * z + bm[o + 11]); }
        S[k] = ox2; S[k + 1] = oy; S[k + 2] = oz;
      };
      const snapB = c.snap ? BI[c.snap] * 12 : -1;
      for (let i = 0; i < NV; i++) {
        if (!used[i]) continue; const x = Rc[i * 3], y = Rc[i * 3 + 1], z = Rc[i * 3 + 2];
        if (snapB >= 0) { const o = snapB; S[i * 3] = bm[o] * x + bm[o + 1] * y + bm[o + 2] * z + bm[o + 3]; S[i * 3 + 1] = bm[o + 4] * x + bm[o + 5] * y + bm[o + 6] * z + bm[o + 7]; S[i * 3 + 2] = bm[o + 8] * x + bm[o + 9] * y + bm[o + 10] * z + bm[o + 11]; } else one(x, y, z, i, i * 3);
      }
      extra.forEach((e, k) => { const o = (snapB >= 0 ? snapB : e.bone * 12), x = e.pos.x, y = e.pos.y, z = e.pos.z, i = (NV + k) * 3; S[i] = bm[o] * x + bm[o + 1] * y + bm[o + 2] * z + bm[o + 3]; S[i + 1] = bm[o + 4] * x + bm[o + 5] * y + bm[o + 6] * z + bm[o + 7]; S[i + 2] = bm[o + 8] * x + bm[o + 9] * y + bm[o + 10] * z + bm[o + 11]; });
      smoothNormals(S, tris, SN);
      const P = rig.pos, Nn = rig.nor;
      for (let d = 0; d < nd; d++) { const i = dupOrig[d] * 3, o = (vbase + d) * 3; P[o] = S[i]; P[o + 1] = S[i + 1]; P[o + 2] = S[i + 2]; Nn[o] = SN[i]; Nn[o + 1] = SN[i + 1]; Nn[o + 2] = SN[i + 2]; }
      B.S = S;
    },
    used, NV, classOf: VD,
    headJaw() { if (JAW >= 0) { ql[JAW].setFromEuler(tE.set(jw.open * (B.m.jaw || 0), 0, 0, 'YXZ')); fk(JAW); } return B; },   // after setBone('head', ...)
  };
  // jaw: { gape: m } drops the lower jaw straight down besides the rotation (long, unhinged mouths)
  if (jw.gape) addMorph('_gape', (p, i, f) => { if (!f.jw) return false; p.y -= jw.gape * f.jw; });
  // gaze: the eyeballs turn (B.m.occhiX / occhiY, -1..1); set by monsters-core.js every frame
  if (!c.cieco) { const giro = (ax) => (p, i, f) => { if (!f.eye) return false; const s = p.x > 0 ? 1 : -1, x = p.x - s * 0.0335, y = p.y - 1.634, cz = 0.137, z = p.z - cz, a = 0.42, C = Math.cos(a), N2 = Math.sin(a); if (ax) { p.x += x * C + z * N2 - x; p.z = cz + z * C - x * N2; } else { p.y += y * C + z * N2 - y; p.z = cz + z * C - y * N2; } }; addMorph('occhiX', giro(1)); addMorph('occhiY', giro(0)); }
  // standing measures
  B.hip = N[0].y - (N[BI['foot.L']].y - ANK);
  B.hipDrop = N[0].y - N[BI['upperleg01.L']].y;
  B.shY = N[BI['upperarm01.L']].y - N[0].y; B.headY = N[8].y - N[0].y;
  B.faceOff.copy(MARK.face).sub(H0[8]).multiplyScalar(c.head);
  B.stand = B.hip + B.headY + 0.16 * c.head;
  rig.parts.push(B); if (rig.bodies) rig.bodies.push(B);
  return B;
}

// ------------------------------------------------------------------ grids (tubes, sheets)
// paint(u, v, px, py) -> [r,g,b]; u around (0.5 = front), v along (0 = first row)
export function makeGrid(rig, rows, cols, tw, thh, paint, closed = true) {
  const nc = closed ? cols + 1 : cols, base = rig.alloc(rows * nc), r = rig.rect(tw, thh);
  paintJob(thh, (y) => { for (let x = 0; x < tw; x++) rig.put(r.x + x, r.y + y, paint((x + 0.5) / tw, (y + 0.5) / thh, x, y)); });
  for (let i = 0; i < rows; i++) for (let j = 0; j < nc; j++) rig.uv.push((r.x + 0.5 + (j / (nc - 1)) * (tw - 1)) / rig.W, 1 - (r.y + 0.5 + (i / (rows - 1)) * (thh - 1)) / rig.H);
  for (let i = 0; i < rows - 1; i++) for (let j = 0; j < nc - 1; j++) { const a = base + i * nc + j, b = a + 1, c = a + nc, d = c + 1; rig.idx.push(a, b, c, b, d, c); }
  const L = new Float32Array(rows * nc * 3);
  const G = {
    rows, cols, nc, L,
    set(i, j, x, y, z) { const k = (i * nc + j) * 3; L[k] = x; L[k + 1] = y; L[k + 2] = z; },
    // loft along points (array of Vector3). rad(s, th, i) -> radius; side = reference "right" vector
    tube(pts, rad, side0) {
      const n = pts.length, side = tV.copy(side0 || V(1, 0, 0)), tan = V(), fw = V(), c = V(), pv = V();
      for (let i = 0; i < rows; i++) {
        const f = (i / (rows - 1)) * (n - 1), k = Math.min(n - 2, Math.floor(f)), u = f - k;
        const p0 = pts[Math.max(0, k - 1)], p1 = pts[k], p2 = pts[k + 1], p3 = pts[Math.min(n - 1, k + 2)];
        const u2 = u * u, u3 = u2 * u;
        c.set(0, 0, 0).addScaledVector(p0, -0.5 * u3 + u2 - 0.5 * u).addScaledVector(p1, 1.5 * u3 - 2.5 * u2 + 1).addScaledVector(p2, -1.5 * u3 + 2 * u2 + 0.5 * u).addScaledVector(p3, 0.5 * u3 - 0.5 * u2);
        tan.set(0, 0, 0).addScaledVector(p0, -1.5 * u2 + 2 * u - 0.5).addScaledVector(p1, 4.5 * u2 - 5 * u).addScaledVector(p2, -4.5 * u2 + 4 * u + 0.5).addScaledVector(p3, 1.5 * u2 - u).normalize();
        side.addScaledVector(tan, -side.dot(tan)).normalize(); fw.crossVectors(side, tan);
        for (let j = 0; j < nc; j++) {
          const th = (j / cols) * TAU, rr = rad(i / (rows - 1), th, i), sx = -Math.sin(th), cz = -Math.cos(th);
          G.set(i, j, c.x + (side.x * sx + fw.x * cz) * rr, c.y + (side.y * sx + fw.y * cz) * rr, c.z + (side.z * sx + fw.z * cz) * rr);
        }
      }
      return pv;
    },
    write() {
      const P = rig.pos, Nn = rig.nor;
      for (let i = 0; i < rows; i++) for (let j = 0; j < nc; j++) {
        const k = (i * nc + j) * 3, o = (base + i * nc + j) * 3; P[o] = L[k]; P[o + 1] = L[k + 1]; P[o + 2] = L[k + 2];
        const iu = Math.max(0, i - 1), id = Math.min(rows - 1, i + 1), jl = closed ? (j - 1 + cols) % cols : Math.max(0, j - 1), jr = closed ? (j + 1) % cols : Math.min(nc - 1, j + 1);
        const a = (iu * nc + j) * 3, b = (id * nc + j) * 3, c = (i * nc + jl) * 3, d = (i * nc + jr) * 3;
        const ux = L[b] - L[a], uy = L[b + 1] - L[a + 1], uz = L[b + 2] - L[a + 2], vx = L[d] - L[c], vy = L[d + 1] - L[c + 1], vz = L[d + 2] - L[c + 2];
        let nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx; const l = -(Math.hypot(nx, ny, nz) || 1);
        Nn[o] = nx / l; Nn[o + 1] = ny / l; Nn[o + 2] = nz / l;
      }
    },
  };
  rig.parts.push(G);
  return G;
}

// ------------------------------------------------------------------ verlet chain (hair, hanging necks, dangling limbs)
export function makeChain(n, seg, o = {}) {
  const P = [], O = []; for (let i = 0; i < n; i++) { P.push(V(0, -i * seg, 0)); O.push(V(0, -i * seg, 0)); }
  const g = o.grav == null ? 0.06 : o.grav, damp = o.damp == null ? 0.72 : o.damp; let init = false;
  return {
    P,
    step(root, rest) {   // rest(i, out) optional: pose the chain tends to (stiffness o.stiff)
      if (!init) { init = true; for (let i = 0; i < n; i++) { if (rest) rest(i, P[i]); else P[i].set(root.x, root.y - i * seg, root.z); O[i].copy(P[i]); } }
      P[0].copy(root);
      for (let i = 1; i < n; i++) { const vx = (P[i].x - O[i].x) * damp, vy = (P[i].y - O[i].y) * damp, vz = (P[i].z - O[i].z) * damp; O[i].copy(P[i]); P[i].x += vx; P[i].y += vy - g; P[i].z += vz; if (rest && o.stiff) P[i].lerp(rest(i, tV), o.stiff); if (o.floor != null && P[i].y < o.floor) P[i].y = o.floor; }
      for (let it = 0; it < 3; it++) for (let i = 1; i < n; i++) { const d = tV.copy(P[i]).sub(P[i - 1]), l = d.length() || 1; P[i].copy(P[i - 1]).addScaledVector(d, seg / l); }
      return P;
    },
  };
}

// ------------------------------------------------------------------ gait: one contact of a cycle driven by distance
// ph = d / stride + offset. Returns z (local, relative to the neutral point), stance flag, u = swing progress.
// During stance dz/dd = -1 exactly: the contact stays where it is in the world while the group advances.
export function cyc(d, S, off, beta) {
  const ph = fr(d / S + off);
  if (ph < beta) return { st: true, z: S * (beta * 0.5 - ph), k: ph / beta, u: 0, ph };
  const u = (ph - beta) / (1 - beta), e = u * u * (3 - 2 * u);
  return { st: false, z: S * beta * (e - 0.5), k: 0, u, ph };
}

// ------------------------------------------------------------------ drape: a cloth that hangs over whatever is under it
// samples: Float32Array of xyz points (skinned vertices); the sheet is polar around a vertical axis that can move row by row
export function makeDrape(rig, rows, cols, tw, thh, paint) {
  const G = makeGrid(rig, rows, cols, tw, thh, paint, true), R = new Float32Array(rows * (cols + 1));
  // o: { top, hem, slope, lat, pad, rmin(i/rows), centre(k, out) -> {x,z}, skip(sampleIndex) }
  G.drape = (S, n, o) => {
    const cx = new Float32Array(rows), cz = new Float32Array(rows), ys = new Float32Array(rows), c = { x: 0, z: 0 };
    for (let i = 0; i < rows; i++) { const k = i / (rows - 1); o.centre(k, c); cx[i] = c.x; cz[i] = c.z; ys[i] = o.top - (o.top - o.hem(0)) * Math.pow(k, o.pow || 0.9); }
    R.fill(0);
    const lat = o.lat || 90, slope = o.slope == null ? 0.16 : o.slope, pad = o.pad || 0.012, dc = [], ds = [];
    for (let j = 0; j <= cols; j++) { const th = (j / cols) * TAU + Math.PI; dc.push(Math.cos(th)); ds.push(-Math.sin(th)); }
    for (let q = 0; q < n; q++) {
      if (o.skip && o.skip(q)) continue;
      const x = S[q * 3], y = S[q * 3 + 1], z = S[q * 3 + 2];
      for (let i = 1; i < rows; i++) {
        if (ys[i] > y + 0.03) continue;
        const dx = x - cx[i], dz = z - cz[i], fall = slope * (y - ys[i]), rr = Math.hypot(dx, dz);
        if (rr < 1e-4) continue;
        for (let j = 0; j < cols; j++) {
          const pr = dx * ds[j] + dz * dc[j]; if (pr <= 0) continue;
          const l2 = rr * rr - pr * pr, v = pr + pad - lat * l2 * (0.25 + 0.75 * Math.min(1, fall * 6 + 0.0)) * 0.12 - fall;
          const k = i * (cols + 1) + j; if (v > R[k]) R[k] = v;
        }
      }
    }
    for (let i = 0; i < rows; i++) {
      const k = i / (rows - 1), mn = i === 0 ? 0 : o.rmin(k);
      for (let j = 0; j <= cols; j++) {
        const jj = j % cols; let r = Math.max(mn, R[i * (cols + 1) + jj]);
        if (i > 0) { const a = R[i * (cols + 1) + (jj + 1) % cols], b = R[i * (cols + 1) + (jj + cols - 1) % cols]; r = Math.max(r, (Math.max(a, mn) + Math.max(b, mn)) * 0.5 - 0.02); }
        const y = i === rows - 1 ? o.hem(j / cols) : ys[i];
        G.set(i, j, cx[i] + ds[jj] * r, y, cz[i] + dc[jj] * r);
      }
    }
  };
  return G;
}
