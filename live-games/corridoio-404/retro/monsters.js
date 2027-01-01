// Aberrations for the "PSX ibrido" pipeline. Original designs: real anatomy (8-head canon)
// with ONE rule broken hard per creature. No gore: the horror is shape, proportion and motion.
//
//   import { MONSTERS, buildMonster } from './monsters.js';
//   const m = buildMonster('stirato', { M: world.M, T: world.T, noND: world.noND });
//   scene.add(m.group);                 // origin on the floor, facing +z, metres
//   m.setState('peek');                 // 'idle' | 'approach' | 'reveal' | 'lunge' | 'peek'
//   m.update(idle(t));                  // every frame; only .time is read
//
// How the bodies are made: every creature is ONE dynamic mesh (one draw call, one 256 px
// pixel-art atlas). Limbs, torsos and necks are cross-sections lofted along bone chains and
// re-lofted on the CPU only when the stepped animation clock ticks (8-12 fps, stop-motion),
// so there are no visible primitives, no skinning shader and no extra render pass.
import * as THREE from '../vendor/three.module.js';
import { canvasTexture } from './textures.js';

export const MONSTERS = {
  lungo: { nome: 'Il Lungo', descrizione: 'Troppo alto per il corridoio: testa piegata contro il soffitto, braccia fino a terra.', altezza: 2.6, posto: 'corridoio', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  senzavolto: { nome: 'Senza Volto', descrizione: 'La pelle è tesa e liscia dove dovrebbe esserci la faccia. Ti cerca a tentoni.', altezza: 1.8, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  piegato: { nome: 'Il Piegato', descrizione: 'Piegato all\'indietro a ponte, cammina su mani e piedi. La testa rovesciata è calma.', altezza: 1.0, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  doppio: { nome: 'Il Doppio', descrizione: 'Due busti su un solo bacino. Uno dorme, l\'altro ti guarda. Non si muovono insieme.', altezza: 1.75, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  bocca: { nome: 'La Bocca', descrizione: 'La mascella pende fino allo sterno. Dentro è solo nero.', altezza: 1.72, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  cucito: { nome: 'Il Cucito', descrizione: 'Pezzi al posto sbagliato: una mano sul collo, la testa in cima a un braccio, mani al posto dei piedi.', altezza: 1.85, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  mani: { nome: 'Le Mani', descrizione: 'Otto braccia dalla schiena afferrano lo stipite. Il corpo resta appeso in mezzo.', altezza: 2.1, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  stirato: { nome: 'Lo Stirato', descrizione: 'Un collo lungo più di un metro. La testa arriva molto prima del corpo.', altezza: 2.3, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  soffitto: { nome: 'Quello sul Soffitto', descrizione: 'Aggrappato al soffitto, la testa pende rovesciata e i capelli cadono dritti.', altezza: 2.6, posto: 'corridoio', stati: ['idle', 'approach', 'reveal', 'lunge'] },
  lenzuolo: { nome: 'Sotto il Lenzuolo', descrizione: 'Una forma sotto un lenzuolo. Sotto ci sono troppe teste, troppe braccia, troppi piedi.', altezza: 1.9, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
  tremito: { nome: 'Il Tremito', descrizione: 'Il corpo è immobile. La testa vibra così forte che non si vede più.', altezza: 1.78, posto: 'porta', stati: ['idle', 'approach', 'reveal', 'lunge', 'peek'] },
};
export const MONSTER_STATES = ['idle', 'approach', 'reveal', 'lunge', 'peek'];

// ------------------------------------------------------------------ small maths
const V = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z);
const UP = V(0, 1, 0);
const TAU = Math.PI * 2;
const fract = (x) => x - Math.floor(x);
const h1 = (n) => fract(Math.sin(n * 127.1 + 311.7) * 43758.5453);
const vn = (x) => { const i = Math.floor(x), f = x - i, u = f * f * (3 - 2 * f); return h1(i) * (1 - u) + h1(i + 1) * u; };
const sn = (x) => vn(x) * 2 - 1;
const vn2 = (x, y) => { const i = Math.floor(x), j = Math.floor(y), f = x - i, g = y - j, u = f * f * (3 - 2 * f), w = g * g * (3 - 2 * g);
  const a = h1(i + j * 57.3), b = h1(i + 1 + j * 57.3), c = h1(i + (j + 1) * 57.3), d = h1(i + 1 + (j + 1) * 57.3);
  return (a * (1 - u) + b * u) * (1 - w) + (c * (1 - u) + d * u) * w; };
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const ss = (a, b, x) => { x = clamp((x - a) / (b - a)); return x * x * (3 - 2 * x); };
const lerp = (a, b, k) => a + (b - a) * k;
const gauss = (x, c, w) => Math.exp(-(((x - c) / w) ** 2));
const mixv = (a, b, k) => a.clone().lerp(b, k);
const nrm = (v) => v.clone().normalize();
const two = (v) => (Array.isArray(v) ? v : [v, v]);
// a value that is 0 most of the time and jumps for single animation steps (twitch)
const twitch = (t, seed, rate = 1.3, p = 0.8) => { const i = Math.floor(t * rate); return h1(i * 1.7 + seed) > p ? sn(i * 3.1 + seed * 2.3) : 0; };
// fast attack with a little overshoot, for snaps
const snap = (x) => { x = clamp(x); return x < 0.7 ? (x / 0.7) ** 2 * 1.12 : lerp(1.12, 1, (x - 0.7) / 0.3); };
// two-bone IK: position of the middle joint; stretches the limb when the target is out of reach
function ik(a, c, l1, l2, pole) {
  const d = c.clone().sub(a), L = d.length(), dir = L > 1e-6 ? d.multiplyScalar(1 / L) : V(0, -1, 0);
  const Lc = clamp(L, Math.abs(l1 - l2) + 1e-3, l1 + l2 - 1e-3);
  const x = (l1 * l1 - l2 * l2 + Lc * Lc) / (2 * Lc), h = Math.sqrt(Math.max(0, l1 * l1 - x * x));
  const pp = pole.clone().addScaledVector(dir, -pole.dot(dir));
  if (pp.lengthSq() < 1e-8) pp.set(0.3, 0, 1).addScaledVector(dir, -dir.z);
  pp.normalize();
  return a.clone().addScaledVector(dir, x * L / Lc).addScaledVector(pp, h);
}
// n points on a cubic Bezier from A (leaving along dA) to B (arriving along dB)
function curve(n, A, dA, B, dB) {
  const c1 = A.clone().add(dA), c2 = B.clone().sub(dB), out = [];
  for (let i = 0; i < n; i++) { const k = i / (n - 1), m = 1 - k;
    out.push(A.clone().multiplyScalar(m * m * m).addScaledVector(c1, 3 * m * m * k).addScaledVector(c2, 3 * m * k * k).addScaledVector(B, k * k * k)); }
  return out;
}

// ------------------------------------------------------------------ pixel-art atlas
const B4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
const dth = (x, y) => (B4[(x & 3) + (y & 3) * 4] + 0.5) / 16;
const hexc = (h) => { const n = parseInt(h.slice(1), 16); return [(n >> 16) & 255, (n >> 8) & 255, n & 255]; };
// 5-tone ramp from one base colour; the dark end drifts cold, the way old sprite ramps do
const ramp = (h) => { const c = typeof h === 'string' ? hexc(h) : h;
  return [[0.36, 0.9, 1.0, 1.05], [0.54, 0.94, 1.0, 1.03], [0.76, 0.98, 1, 1], [1, 1, 1, 1], [1.13, 1.02, 1, 0.97]].map(([k, r, g, b]) => [c[0] * k * r, c[1] * k * g, c[2] * k * b]); };
const pick = (R, v, x, y, amt = 1) => R[clamp(Math.floor(clamp(v, 0, 0.999) * (R.length - 1) + 0.5 + (dth(x, y) - 0.5) * amt), 0, R.length - 1)];
const INK = [5, 5, 6], SEAM = [26, 22, 22];

function makeAtlas(size = 256) {
  const data = new Uint8ClampedArray(size * size * 4).fill(255);
  let sx = 0, sy = 0, rowH = 0;
  return {
    size,
    rect(w, h, paint) {
      if (sx + w > size) { sx = 0; sy += rowH; rowH = 0; }
      if (sy + h > size) throw new Error('monster atlas full');
      const r = { x: sx, y: sy, w, h }; sx += w; rowH = Math.max(rowH, h);
      const put = (x, y, c) => { x |= 0; y |= 0; if (x < 0 || y < 0 || x >= w || y >= h) return; const i = ((r.y + y) * size + r.x + x) * 4; data[i] = c[0]; data[i + 1] = c[1]; data[i + 2] = c[2]; };
      paint(put, w, h);
      return r;
    },
    texture() {
      const t = canvasTexture(size, (c) => c.putImageData(new ImageData(data, size, size), 0, 0));
      t.minFilter = t.magFilter = THREE.NearestFilter; t.generateMipmaps = false; t.needsUpdate = true;
      return t;
    },
  };
}

// Generic body-part texture. The picture is drawn "as worn": row 0 is the end nearer the head.
// o: { skin: ramp, cloth: ramp|null, from, to (fraction of length covered by cloth), pattern,
//      stitches: [fractions], cuff, seed, nails (fraction from which the skin is a hand/foot) }
function paintPart(o) {
  const seed = o.seed ?? 1;
  return (put, w, h) => {
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const u = (x + 0.5) / w, fy = (y + 0.5) / h, front = 0.5 + 0.5 * Math.cos((u - 0.5) * TAU);
      let v = 0.3 + 0.55 * front + (vn2(x * 0.33 + seed * 9.1, y * 0.21 + seed) - 0.5) * 0.24;
      const fray = o.fray ? (h1(x * 3.7 + seed) * 0.06) : 0;
      const inCloth = o.cloth && fy >= (o.from ?? 0) && fy < (o.to ?? 1) - fray;
      if (inCloth) {
        if (o.pattern === 'knit') { if ((x % 4 === 0 && y % 2 === 0) || (x % 4 === 2 && y % 2 === 1)) v -= 0.2; }
        else if (o.pattern === 'stripe') { if (y % 6 < 2) v -= 0.22; }
        else if ((x * 7 + y * 13) % 11 === 0) v -= 0.16;
        if ((y + Math.floor(2.5 * sn(x * 0.23 + seed * 5))) % 9 === 0) v -= 0.2;           // creases
        if (o.cuff && fy > (o.to ?? 1) - 0.035) v -= 0.3;
        put(x, y, pick(o.cloth, v, x, y));
      } else {
        if (vn2(x * 0.5 + seed * 3, y * 0.09) > 0.74 && (x + seed) % 3 === 0) v -= 0.2;     // faint veins
        if (o.dirtFrom != null && fy > o.dirtFrom) v -= (fy - o.dirtFrom) / (1 - o.dirtFrom) * 0.42;
        put(x, y, pick(o.skin, v, x, y));
      }
    }
    for (const f of o.stitches || []) {                                                       // seam: dark line crossed by stitches
      const y0 = Math.round(f * (h - 1));
      for (let x = 0; x < w; x++) { put(x, y0 + (h1(x * 0.7 + f * 31) > 0.6 ? 1 : 0), SEAM); if (x % 3 === 0) { put(x, y0 - 1, INK); put(x, y0 + 2, INK); put(x, y0 + 1, INK); } }
    }
  };
}
// Torso chain (crotch -> neck base): neck root, top garment, belt, trousers.
function paintTorso(o) {
  const seed = o.seed ?? 2, topTo = o.topTo ?? 0.8;
  return (put, w, h) => {
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const u = (x + 0.5) / w, fy = (y + 0.5) / h, front = 0.5 + 0.5 * Math.cos((u - 0.5) * TAU), cx = Math.abs(u - 0.5);
      let v = 0.3 + 0.52 * front + (vn2(x * 0.3 + seed * 7, y * 0.25) - 0.5) * 0.22, R;
      const bare = o.bare && fy > o.bare[0] && fy < o.bare[1] + h1(x * 1.9) * 0.03;
      if (o.shirt && fy >= 0.1 && fy < 0.46 && cx < (0.46 - fy) * 0.3) { R = o.shirt; v += 0.1; if (cx > (0.46 - fy) * 0.3 - 0.02) v -= 0.5; if (fy < 0.15) v += 0.15; if (o.tie && cx < 0.022) { R = o.tie; v -= 0.25; } put(x, y, pick(R, v, x, y)); continue; }
      if (fy < 0.1 || bare || (o.vneck && cx < (0.17 - fy) * 0.9)) { R = o.skin; if (bare && Math.abs(fy - (o.bare[0] + o.bare[1]) / 2) < 0.02 && cx < 0.015) v -= 0.4; }
      else if (fy < topTo) {
        R = o.top;
        if (o.pattern === 'knit') { if ((x % 4 === 0 && y % 2 === 0) || (x % 4 === 2 && y % 2 === 1)) v -= 0.2; }
        else if (o.pattern === 'stripe') { if (y % 6 < 2) v -= 0.22; }
        else if ((x * 7 + y * 13) % 11 === 0) v -= 0.14;
        if (fy > 0.5 && (y + Math.floor(3 * sn(x * 0.2 + seed))) % 6 === 0) v -= 0.2;          // waist folds
        if (fy > 0.3 && fy < 0.5 && cx > 0.17 && cx < 0.27) v -= 0.18;                        // armpit shadow
        if (fy < 0.155) v += 0.22;                                                            // collar
        if (o.buttons) { if (x === (w >> 1) - 1 && fy > 0.16) v -= 0.25; if (x === (w >> 1) && fy > 0.18 && y % 7 === 3) v += 0.6; }
        if (o.tie && cx < 0.035 + (fy > 0.5 ? 0 : 0.012) && fy > 0.13 && fy < 0.62) { R = o.tie; v += 0.1; }
        if (fy > topTo - 0.02) v -= 0.25;
      } else { R = o.bottom; if (fy < topTo + 0.03) v -= 0.3; if (x === (w >> 1)) v -= 0.18; }
      put(x, y, pick(R, v, x, y));
    }
    for (const st of o.stitches || []) {            // [fy0, fy1, u0, u1]: a stitched line across the body
      const n = Math.round((st[1] - st[0]) * h);
      for (let i = 0; i <= n; i++) { const y = Math.round(st[0] * h) + i, x = Math.round(lerp(st[2], st[3], i / Math.max(1, n)) * w); put(x, y, SEAM); if (i % 3 === 0) { put(x - 1, y, INK); put(x + 1, y, INK); put(x - 2, y, INK); put(x + 2, y, INK); } }
    }
  };
}
// Head (sphere map: columns = longitude, front in the middle; rows = latitude, crown on top).
// o: { skin, eyes: 'sunken'|'pin'|'hollow'|'wide'|'closed'|'dent'|'smear'|'none', mouth: 'line'|'dent'|'open'|'smear'|'none',
//      hair: { style: 'short'|'parted'|'thin'|'long'|'bald', color }, eyeDY: [l, r], gaunt }
function paintFace(o) {
  const S = o.skin, seed = o.seed ?? 3, hair = o.hair || { style: 'bald' }, HR = hair.color ? ramp(hair.color) : null;
  return (put, w, h) => {
    const fx = (lon) => w / 2 + lon / 360 * w, fyOf = (ym) => Math.acos(clamp(ym / 0.118, -1, 1)) / Math.PI * h;
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const lon = (x + 0.5) / w * 360 - 180, al = Math.abs(lon), fy = (y + 0.5) / h, front = 0.5 + 0.5 * Math.cos(lon * Math.PI / 180);
      let v = 0.32 + 0.56 * front + (vn2(x * 0.3 + seed * 5, y * 0.3) - 0.5) * 0.18;
      if (!o.blank && al > 80 && al < 100 && fy > 0.44 && fy < 0.58) v -= 0.18;                // ear shadow
      if (o.gaunt && al > 22 && al < 58 && fy > 0.55 && fy < 0.78) v -= 0.16;               // hollow cheeks
      if (!o.blank && al < 62 && fy > 0.4 && fy < 0.45) v -= 0.1;                           // brow shadow
      if (o.blank && al < 60) {                                                             // skin pulled tight over whatever is underneath
        if (x % 5 === 0 && fy > 0.3 && fy < 0.8 && h1(x * 2.1 + y * 0.31) > 0.35) v += 0.13;
        const ex = (al - 23) / 9, eyy = (fy - 0.47) / 0.05, ed = ex * ex + eyy * eyy;
        if (ed < 1) v += 0.16 * (1 - ed); else if (ed < 2.4 && fy > 0.47) v -= 0.1;
        if (al < 6 && fy > 0.5 && fy < 0.6) v += 0.1;
      }
      let line = al < 52 ? 0.25 : al < 100 ? lerp(0.25, 0.56, (al - 52) / 48) : 0.68;
      line += (h1(x * 1.3 + seed) - 0.5) * 0.035;
      if (hair.style === 'parted' && lon > -25 && lon < 52) line += 0.05 * gauss(lon, 18, 22);
      let isHair = HR && hair.style !== 'bald' && fy < line;
      if (isHair && hair.style === 'thin') isHair = h1(x * 7.13 + seed) > 0.45 || fy < 0.1;
      if (isHair) put(x, y, pick(HR, 0.25 + 0.5 * front + (h1(x * 3.3 + seed) - 0.5) * 0.5 - (fy > line - 0.04 ? 0.15 : 0), x, y));
      else put(x, y, pick(S, v, x, y));
    }
    const ell = (cx, cy, rx, ry, fn) => { for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) { const d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2; if (d <= 1) fn(x, y, d); } };
    const ey = fyOf(0.008), ex = 23 / 360 * w, dY = o.eyeDY || [0, 0], k = w / 96;
    [-1, 1].forEach((s, i) => {
      const cx = fx(0) + s * ex, cy = ey + dY[i] * k;
      const socket = (rx, ry) => ell(cx, cy, rx * k, ry * k, (x, y, d) => put(x, y, d > 0.55 ? (dth(x, y) > 0.45 ? S[1] : S[2]) : (dth(x, y) > 0.3 ? S[0] : S[1])));
      if (o.eyes === 'sunken' || o.eyes === 'pin') { socket(5.2, 4); ell(cx, cy + 0.3, 2.4 * k, 1.5 * k, (x, y) => put(x, y, INK)); if (o.eyes === 'pin') put(cx, cy, [214, 210, 196]); }
      else if (o.eyes === 'hollow') { socket(5.4, 4.6); ell(cx, cy, 3.5 * k, 3 * k, (x, y) => put(x, y, INK)); }
      else if (o.eyes === 'wide') { socket(5.6, 6.6); ell(cx, cy + k, 3.6 * k, 5 * k, (x, y) => put(x, y, INK)); }
      else if (o.eyes === 'closed') { socket(4.6, 3.2); for (let x = -3; x <= 3; x++) put(cx + x * k, cy + 1 + (Math.abs(x) > 2 ? -1 : 0), S[0]); }
      else if (o.eyes === 'dent') { ell(cx, cy, 5 * k, 4 * k, (x, y, d) => { if (dth(x, y) > 0.25 + d * 0.5) put(x, y, S[1]); }); ell(cx, cy - k, 2.2 * k, 1.6 * k, (x, y) => put(x, y, S[3])); }
      else if (o.eyes === 'smear') { for (let x = -11; x <= 11; x++) for (let y = -1; y <= 1; y++) if (h1(x * 3.1 + y * 7 + i) > 0.25 + Math.abs(x) * 0.05) put(cx + x * k, cy + y, Math.abs(x) < 5 ? INK : S[0]); }
    });
    if (o.eyes !== 'smear' && o.eyes !== 'dent' && o.eyes !== 'none') {                      // nose: one shadowed side, nostrils
      for (let y = ey + 3 * k; y < fyOf(-0.036); y++) put(fx(0) + 1, y, S[1]);
      put(fx(0) - 1, fyOf(-0.04), S[0]); put(fx(0) + 2, fyOf(-0.04), S[0]);
    }
    const my = fyOf(-0.064);
    if (o.mouth === 'line') { for (let x = -6; x <= 6; x++) put(fx(0) + x * k, my + (Math.abs(x) > 5 ? 1 : 0), Math.abs(x) > 4 ? S[0] : INK); for (let x = -3; x <= 3; x++) put(fx(0) + x, my + 2, S[1]); }
    else if (o.mouth === 'dent') ell(fx(0), my + 1, 5 * k, 3 * k, (x, y, d) => { if (dth(x, y) > 0.3 + d * 0.5) put(x, y, S[1]); });
    else if (o.mouth === 'open') ell(fx(0), my + 1, 3.4 * k, 3 * k, (x, y) => put(x, y, INK));
    else if (o.mouth === 'smear') { for (let x = -13; x <= 13; x++) if (h1(x * 5.1) > 0.3) put(fx(0) + x * k, my + (h1(x) > 0.7 ? 1 : 0), Math.abs(x) < 6 ? INK : S[0]); }
  };
}

// ------------------------------------------------------------------ the dynamic skin
// A part is a grid of rows x (cols + 1) vertices that wraps around in the column direction.
// tube(): cross-sections lofted along a chain of joints.  blob(): a sculpted closed shape moved
// rigidly by a matrix.  grid(): anything else (the sheet).  Normals are rebuilt from the grid.
function createSkin() {
  const parts = [];
  let pos, nor, geo, mesh;
  const add = (p) => { p.buf = new Float32Array(p.rows * (p.cols + 1) * 3); p.visible = true; parts.push(p); return p; };
  const sk = {
    parts,
    tube(d) {
      const n = d.n, sub = d.sub ?? 3, cols = d.cols ?? 8, capA = d.capA !== false, capB = d.capB !== false, m = (n - 1) * sub + 1;
      const R = d.R.map((r) => (Array.isArray(r) ? r.slice() : [r, r]));
      const p = add({ kind: 'tube', n, sub, cols, m, capA, capB, rows: m + (capA ? 2 : 0) + (capB ? 2 : 0), rect: d.rect, dir: d.dir || 'down',
        tension: d.tension ?? 0.5, cap: d.cap ?? 0.9, P: Array.from({ length: n }, () => V()), R, R0: R.map((r) => r.slice()), side: V(1, 0, 0), sideEnd: null,
        C: new Float32Array(m * 3), RR: new Float32Array(m * 2), S: new Float32Array(m * 3), Tn: new Float32Array(m * 3) });
      p.vrow = [];
      if (capA) p.vrow.push(0, 0);
      for (let k = 0; k < m; k++) p.vrow.push(k / (m - 1));
      if (capB) p.vrow.push(1, 1);
      p.write = () => writeTube(p);
      return p;
    },
    blob(d) {
      const ws = d.ws ?? 24, hs = d.hs ?? 16;
      const p = add({ kind: 'blob', cols: ws, rows: hs + 1, rect: d.rect, dir: 'up', M: new THREE.Matrix4() });
      p.L = new Float32Array(p.buf.length); p.vrow = [];
      for (let i = 0; i <= hs; i++) {
        const v = i / hs, th = Math.PI * (1 - v); p.vrow.push(v);
        for (let j = 0; j <= ws; j++) {
          const ph = TAU * (j % ws) / ws, q = d.shape(-Math.sin(ph) * Math.sin(th), Math.cos(th), -Math.cos(ph) * Math.sin(th));
          p.L.set(q, (i * (ws + 1) + j) * 3);
        }
      }
      p.write = () => { const e = p.M.elements, L = p.L, b = p.buf;
        for (let i = 0; i < L.length; i += 3) { const x = L[i], y = L[i + 1], z = L[i + 2];
          b[i] = e[0] * x + e[4] * y + e[8] * z + e[12]; b[i + 1] = e[1] * x + e[5] * y + e[9] * z + e[13]; b[i + 2] = e[2] * x + e[6] * y + e[10] * z + e[14]; } };
      p.place = (at, fwd, up, k = 1) => {
        const f = nrm(fwd), u = up.clone().addScaledVector(f, -up.dot(f)).normalize(), r = u.clone().cross(f);
        const s = typeof k === 'number' ? [k, k, k] : k;
        p.M.makeBasis(r.clone().multiplyScalar(s[0]), u.clone().multiplyScalar(s[1]), f.clone().multiplyScalar(s[2])).setPosition(at);
        return { pos: at.clone(), fwd: f, up: u, right: r, k: s[1] };
      };
      return p;
    },
    grid(d) { const p = add({ kind: 'grid', cols: d.cols, rows: d.rows, rect: d.rect, dir: d.dir || 'down', vrow: d.vrow }); p.write = () => d.write(p.buf, p); return p; },
    build(material, atlasSize) {
      let nv = 0, ni = 0;
      for (const p of parts) { p.v0 = nv; nv += p.rows * (p.cols + 1); ni += (p.rows - 1) * p.cols * 6; }
      pos = new Float32Array(nv * 3); nor = new Float32Array(nv * 3);
      const uv = new Float32Array(nv * 2), idx = nv > 65535 ? new Uint32Array(ni) : new Uint16Array(ni);
      let ii = 0;
      for (const p of parts) {
        const C = p.cols + 1, r = p.rect;
        for (let i = 0; i < p.rows; i++) for (let j = 0; j < C; j++) {
          const vv = p.vrow[i], cy = r.y + 0.5 + (p.dir === 'up' ? 1 - vv : vv) * (r.h - 1), o = (p.v0 + i * C + j) * 2;
          uv[o] = (r.x + 0.5 + (j / p.cols) * (r.w - 1)) / atlasSize; uv[o + 1] = 1 - cy / atlasSize;
        }
        for (let i = 0; i < p.rows - 1; i++) for (let j = 0; j < p.cols; j++) {
          const a = p.v0 + i * C + j, b = a + 1, c = a + C + 1, e = a + C;
          idx[ii++] = a; idx[ii++] = b; idx[ii++] = c; idx[ii++] = a; idx[ii++] = c; idx[ii++] = e;
        }
      }
      geo = new THREE.BufferGeometry();
      geo.setAttribute('position', new THREE.BufferAttribute(pos, 3).setUsage(THREE.DynamicDrawUsage));
      geo.setAttribute('normal', new THREE.BufferAttribute(nor, 3).setUsage(THREE.DynamicDrawUsage));
      geo.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
      geo.setIndex(new THREE.BufferAttribute(idx, 1));
      mesh = new THREE.Mesh(geo, material); mesh.frustumCulled = false;
      sk.triangles = ni / 3;
      return mesh;
    },
    flush() {
      for (const p of parts) {
        const o = p.v0 * 3;
        if (!p.visible) { pos.fill(0, o, o + p.buf.length); continue; }     // degenerate = not drawn
        p.write();
        pos.set(p.buf, o);
        gridNormals(p.buf, p.rows, p.cols, nor, o);
      }
      geo.attributes.position.needsUpdate = true; geo.attributes.normal.needsUpdate = true;
    },
  };
  return sk;
}
function gridNormals(b, rows, cols, out, off) {
  const C = cols + 1, I = (i, j) => (i * C + j) * 3;
  for (let i = 0; i < rows; i++) {
    const im = Math.max(i - 1, 0), ip = Math.min(i + 1, rows - 1);
    for (let j = 0; j <= cols; j++) {
      const jj = j % cols, a = I(i, (jj + 1) % cols), c = I(i, (jj + cols - 1) % cols), d = I(ip, jj), e = I(im, jj);
      const ux = b[a] - b[c], uy = b[a + 1] - b[c + 1], uz = b[a + 2] - b[c + 2], vx = b[d] - b[e], vy = b[d + 1] - b[e + 1], vz = b[d + 2] - b[e + 2];
      let nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx, l = Math.hypot(nx, ny, nz);
      if (l < 1e-12) {                       // pole: point along the chain
        const q = I(i === 0 ? 1 : i - 1, jj), p = I(i, jj), s = i === 0 ? 1 : 1; nx = (b[p] - b[q]) * s; ny = (b[p + 1] - b[q + 1]) * s; nz = (b[p + 2] - b[q + 2]) * s; l = Math.hypot(nx, ny, nz) || 1;
        if (i !== 0 && i !== rows - 1) { nx = 0; ny = 1; nz = 0; l = 1; }
      }
      const o = off + I(i, j); out[o] = nx / l; out[o + 1] = ny / l; out[o + 2] = nz / l;
    }
  }
}
function writeTube(tb) {
  const { n, sub, cols, m, P, R, C, RR, S, Tn, buf } = tb, tau = tb.tension;
  for (let k = 0; k < m; k++) {
    const i = Math.min(Math.floor(k / sub), n - 2), f = k / sub - i, f2 = f * f, f3 = f2 * f;
    const h00 = 2 * f3 - 3 * f2 + 1, h10 = f3 - 2 * f2 + f, h01 = -2 * f3 + 3 * f2, h11 = f3 - f2;
    const p0 = P[Math.max(i - 1, 0)], p1 = P[i], p2 = P[i + 1], p3 = P[Math.min(i + 2, n - 1)];
    C[k * 3] = h00 * p1.x + h10 * tau * (p2.x - p0.x) + h01 * p2.x + h11 * tau * (p3.x - p1.x);
    C[k * 3 + 1] = h00 * p1.y + h10 * tau * (p2.y - p0.y) + h01 * p2.y + h11 * tau * (p3.y - p1.y);
    C[k * 3 + 2] = h00 * p1.z + h10 * tau * (p2.z - p0.z) + h01 * p2.z + h11 * tau * (p3.z - p1.z);
    const r0 = R[Math.max(i - 1, 0)], r1 = R[i], r2 = R[i + 1], r3 = R[Math.min(i + 2, n - 1)];
    for (let a = 0; a < 2; a++) RR[k * 2 + a] = Math.max(0.0015, h00 * r1[a] + h10 * 0.5 * (r2[a] - r0[a]) + h01 * r2[a] + h11 * 0.5 * (r3[a] - r1[a]));
  }
  let sx = tb.side.x, sy = tb.side.y, sz = tb.side.z;
  for (let k = 0; k < m; k++) {
    const a = Math.max(k - 1, 0) * 3, b = Math.min(k + 1, m - 1) * 3;
    let tx = C[b] - C[a], ty = C[b + 1] - C[a + 1], tz = C[b + 2] - C[a + 2]; const tl = Math.hypot(tx, ty, tz) || 1; tx /= tl; ty /= tl; tz /= tl;
    Tn[k * 3] = tx; Tn[k * 3 + 1] = ty; Tn[k * 3 + 2] = tz;
    const d = sx * tx + sy * ty + sz * tz; let qx = sx - tx * d, qy = sy - ty * d, qz = sz - tz * d, ql = Math.hypot(qx, qy, qz);
    if (ql < 1e-5) { qx = ty; qy = -tx; qz = 0; ql = Math.hypot(qx, qy) || 1; if (ql < 1e-5) { qx = 1; ql = 1; } }
    sx = qx / ql; sy = qy / ql; sz = qz / ql;
    S[k * 3] = sx; S[k * 3 + 1] = sy; S[k * 3 + 2] = sz;
  }
  if (tb.sideEnd) {                          // spread the twist needed to reach sideEnd along the chain
    const e = (m - 1) * 3, tx = Tn[e], ty = Tn[e + 1], tz = Tn[e + 2], q = tb.sideEnd;
    const d = q.x * tx + q.y * ty + q.z * tz, dx = q.x - tx * d, dy = q.y - ty * d, dz = q.z - tz * d;
    const cx = S[e + 1] * dz - S[e + 2] * dy, cy = S[e + 2] * dx - S[e] * dz, cz = S[e] * dy - S[e + 1] * dx;
    const ang = Math.atan2(cx * tx + cy * ty + cz * tz, S[e] * dx + S[e + 1] * dy + S[e + 2] * dz);
    for (let k = 1; k < m; k++) {
      const a = ang * k / (m - 1), ca = Math.cos(a), sa = Math.sin(a), o = k * 3, x = S[o], y = S[o + 1], z = S[o + 2], ux = Tn[o], uy = Tn[o + 1], uz = Tn[o + 2];
      S[o] = x * ca + (uy * z - uz * y) * sa; S[o + 1] = y * ca + (uz * x - ux * z) * sa; S[o + 2] = z * ca + (ux * y - uy * x) * sa;
    }
  }
  const Cn = cols + 1; let row = 0;
  const ring = (k, off, rs) => {
    const o = k * 3, tx = Tn[o], ty = Tn[o + 1], tz = Tn[o + 2], ax = S[o], ay = S[o + 1], az = S[o + 2];
    const fx = ay * tz - az * ty, fy = az * tx - ax * tz, fz = ax * ty - ay * tx;       // fwd = side x tangent
    const rx = RR[k * 2] * rs, rz = RR[k * 2 + 1] * rs, cx = C[o] + tx * off, cy = C[o + 1] + ty * off, cz = C[o + 2] + tz * off;
    for (let j = 0; j <= cols; j++) {
      const th = TAU * (j % cols) / cols, a = -Math.sin(th) * rx, b = -Math.cos(th) * rz, q = (row * Cn + j) * 3;
      buf[q] = cx + ax * a + fx * b; buf[q + 1] = cy + ay * a + fy * b; buf[q + 2] = cz + az * a + fz * b;
    }
    row++;
  };
  const cl0 = Math.min(RR[0], RR[1]) * tb.cap, cl1 = Math.min(RR[(m - 1) * 2], RR[(m - 1) * 2 + 1]) * tb.cap;
  if (tb.capA) { ring(0, -cl0, 0.1); ring(0, -cl0 * 0.58, 0.8); }
  for (let k = 0; k < m; k++) ring(k, 0, 1);
  if (tb.capB) { ring(m - 1, cl1 * 0.58, 0.8); ring(m - 1, cl1, 0.1); }
}

// ------------------------------------------------------------------ anatomy
// Skull with jaw, sockets, brow, nose and chin from a direction on the unit sphere (metres).
function headShape(o = {}) {
  const jaw = o.jaw ?? 1, tall = o.tall ?? 1, smooth = o.smooth ?? 0;
  return (dx, dy, dz) => {
    let x = dx * 0.08, y = dy * 0.118, z = dz * 0.096;
    if (dy < 0) x *= 1 + 0.3 * ss(-0.15, -0.8, dy);                 // a jaw, not an egg
    if (dy < -0.1) { const k = ss(-0.1, -1, dy); x *= 1 - 0.22 * k * jaw; z *= dz > 0 ? 1 - 0.1 * k : 1 - 0.52 * k; if (dz > 0) z += 0.007 * k; }
    if (dz < 0 && dy > -0.3) z *= 1.08;
    x *= 1 + 0.05 * gauss(y, -0.018, 0.03);
    if (!smooth && Math.abs(dz) < 0.3) x *= 1 + 0.13 * gauss(y, -0.005, 0.026) * gauss(dz, -0.05, 0.16);     // ears
    if (dz > 0.2) {
      const so = gauss(x, 0.032, 0.018) + gauss(x, -0.032, 0.018);
      z -= (smooth ? 0.004 : 0.008) * so * gauss(y, 0.008, 0.014);
      if (smooth) z += 0.006 * (gauss(x, 0.032, 0.008) + gauss(x, -0.032, 0.008)) * gauss(y, 0.008, 0.007);     // something pressing from inside
      else {
        z += 0.004 * gauss(y, 0.032, 0.009) * ss(0.075, 0.03, Math.abs(x));
        z += 0.013 * gauss(x, 0, 0.012) * gauss(y, -0.026, 0.024);
        z += 0.003 * gauss(y, -0.064, 0.012) * gauss(x, 0, 0.024);
      }
      z += 0.004 * gauss(y, -0.105, 0.016) * gauss(x, 0, 0.02);
    }
    return [x, y * tall, z];
  };
}

// Hand: palm + fingers, all lofted. set(wrist, dir, palmNormal, curl, spread) poses it.
function makeHand(sk, rSkin, rFinger, o = {}) {
  const k = o.k ?? 1, fl = o.fl ?? 1, nf = o.nf ?? 4, cols = o.cols ?? 5, sub = o.sub ?? 2, th = o.thumb ?? 1;
  const palm = sk.tube({ n: 3, sub: 2, cols: Math.max(6, cols + 1), rect: rSkin, R: [[0.026 * k, 0.02 * k], [0.043 * k, 0.015 * k], [0.04 * k, 0.012 * k]], tension: 0.5, capA: false });
  const fr = 0.0098 * k * (o.fat ?? 1);
  const fingers = Array.from({ length: nf }, () => sk.tube({ n: 4, sub, cols, rect: rFinger, R: [fr, fr * 0.92, fr * 0.8, fr * 0.62], tension: 0.3, capA: false }));
  const thumb = th ? sk.tube({ n: 3, sub, cols, rect: rFinger, R: [fr * 1.25, fr * 1.05, fr * 0.8], tension: 0.3, capA: false }) : null;
  const pl = 0.095 * k, tubes = [palm, ...fingers, ...(thumb ? [thumb] : [])];
  return {
    tubes, reach: pl + 0.099 * k * fl,
    show(v) { for (const t of tubes) t.visible = v; },
    set(W, Din, Nin, curl = 0.25, spread = 0.1, thumbSide = 1) {
      const D = nrm(Din), N = Nin.clone().addScaledVector(D, -Nin.dot(D));
      if (N.lengthSq() < 1e-8) N.set(0, 0, 1).addScaledVector(D, -D.z);
      N.normalize();
      const S = D.clone().cross(N);
      palm.P[0].copy(W).addScaledVector(D, -0.012 * k); palm.P[1].copy(W).addScaledVector(D, pl * 0.55); palm.P[2].copy(W).addScaledVector(D, pl);
      palm.side.copy(S);
      const cf = typeof curl === 'function' ? curl : () => curl;
      fingers.forEach((f, i) => {
        const off = i - (nf - 1) / 2, a = off * spread * 2.2, c = cf(i);
        const d0 = D.clone().multiplyScalar(Math.cos(a)).addScaledVector(S, Math.sin(a));
        const lens = [0.045, 0.03, 0.024].map((l) => l * k * fl * (1 - 0.1 * Math.abs(off) - (i === nf - 1 ? 0.08 : 0)));
        let p = W.clone().addScaledVector(D, pl).addScaledVector(S, off * 0.021 * k * (4 / nf));
        f.P[0].copy(p).addScaledVector(D, -0.014 * k);
        let A = 0;
        for (let j = 0; j < 3; j++) { A += c * (0.55 + j * 0.3); p = p.clone().addScaledVector(d0, Math.cos(A) * lens[j]).addScaledVector(N, Math.sin(A) * lens[j]); f.P[j + 1].copy(p); }
        f.side.copy(S);
      });
      if (thumb) {
        const c = cf(-1), d0 = D.clone().multiplyScalar(0.7).addScaledVector(S, 0.72 * thumbSide).addScaledVector(N, 0.2 + c * 0.5).normalize();
        const p0 = W.clone().addScaledVector(D, pl * 0.22).addScaledVector(S, thumbSide * 0.03 * k);
        thumb.P[0].copy(p0); thumb.P[1].copy(p0).addScaledVector(d0, 0.042 * k * fl); thumb.P[2].copy(thumb.P[1]).addScaledVector(d0, 0.03 * k * fl).addScaledVector(N, c * 0.012);
        thumb.side.copy(N);
      }
    },
  };
}
// Long hair: flat locks that always hang along gravity, whatever the head does.
function makeHair(sk, rect, o = {}) {
  const n = o.n ?? 5, w = o.w ?? 0.045, len = o.len ?? 0.4, arc = o.arc ?? [-2.2, 2.2];
  const locks = Array.from({ length: n }, () => sk.tube({ n: 5, sub: 2, cols: 4, rect, R: [[w * 0.8, 0.014], [w * 1.1, 0.013], [w, 0.012], [w * 0.85, 0.01], [w * 0.45, 0.005]], capA: false }));
  return {
    locks,
    set(H, t, lenK = 1, floor = 0.012) {
      locks.forEach((lk, i) => {
        const a = lerp(arc[0], arc[1], n > 1 ? i / (n - 1) : 0.5), d = H.right.clone().multiplyScalar(Math.sin(a)).addScaledVector(H.fwd, -Math.cos(a));
        const an = H.pos.clone().addScaledVector(H.up, 0.07 * H.k).addScaledVector(d, 0.05 * H.k);
        const oh = d.clone().addScaledVector(UP, -d.y); if (oh.lengthSq() < 1e-4) oh.copy(H.fwd); oh.y = 0; oh.normalize();
        lk.P[0].copy(an);
        const p = an.clone().addScaledVector(oh, 0.045 * H.k).addScaledVector(UP, -0.05);
        lk.P[1].copy(p);
        const seg = len * lenK * (0.85 + 0.3 * h1(i * 3.3)) / 3;
        for (let j = 2; j < 5; j++) {
          p.y -= seg; p.x += Math.sin(t * 0.9 + i * 1.7) * 0.006 * j; p.addScaledVector(oh, 0.006);
          if (p.y < floor) { p.y = floor + j * 0.001; p.addScaledVector(oh, seg * 0.8); }
          lk.P[j].copy(p);
        }
        lk.side.copy(V(oh.z, 0, -oh.x));
      });
    },
  };
}

const BODY = {
  skin: '#b6b1a2', top: '#5b6a70', bottom: '#33343a', shoe: '#17130f', pattern: 'plain', buttons: false, tie: null, vneck: false,
  sleeve: 0.94, trouser: 0.97, feet: 'shoe',            // feet: 'shoe' | 'bare' | 'hand' | 'none'
  spine: 0.5, shW: 0.185, chestW: 0.172, chestD: 0.112, waistW: 0.142, waistD: 0.098, pelvisW: 0.168, pelvisD: 0.114, hipW: 0.09,
  upArm: 0.3, foreArm: 0.27, armK: 1, thigh: 0.44, shin: 0.43, legK: 1, ankleH: 0.075,
  neckN: 3, neckLen: 0.07, neckR: 0.05, headK: 1, head: true, legs: true, arms: true, hands: true,
  handK: 1, fl: 1, cols: 14, face: { eyes: 'sunken', mouth: 'line', hair: { style: 'short', color: '#241c17' } }, headShape: {},
};
// A human rig made of lofted chains. Nothing here is "normal": every monster bends the numbers.
function makeBody(sk, at, cfg = {}) {
  const c = { ...BODY, ...cfg };
  for (const k of ['upArm', 'foreArm', 'armK', 'thigh', 'shin', 'legK', 'sleeve', 'trouser', 'feet', 'arms', 'hands', 'handK', 'fl']) c[k] = two(c[k]);
  const SK = ramp(c.skin), TOP = ramp(c.top), BOT = ramp(c.bottom), seed = c.seed ?? 1;
  const b = { c, SK, TOP, BOT, o: {} };
  b.rSkin = at.rect(24, 32, paintPart({ skin: SK, seed }));
  b.rFinger = at.rect(8, 16, (put, w, h) => { for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) put(x, y, pick(SK, 0.35 + 0.5 * (0.5 + 0.5 * Math.cos(((x + 0.5) / w - 0.5) * TAU)) - (y % 5 === 4 ? 0.2 : 0) - (c.dirtyHands ? (y / h) * 0.35 : 0), x, y)); });
  b.torso = sk.tube({ n: 7, sub: 3, cols: c.cols, dir: 'up', rect: at.rect(48, 64, paintTorso({ skin: SK, top: TOP, bottom: BOT, pattern: c.pattern, buttons: c.buttons, tie: c.tie && ramp(c.tie), shirt: c.shirt && ramp(c.shirt), vneck: c.vneck, bare: c.bare, stitches: c.torsoStitches, topTo: c.topTo, seed })),
    R: [[0.085, 0.075], [c.pelvisW, c.pelvisD], [c.waistW, c.waistD], [c.chestW, c.chestD], [c.shW * 0.98, c.chestD * 0.9], [c.shW * 0.8, 0.075], [c.neckR * 1.25, c.neckR * 1.25]] });
  if (c.neckN) b.neck = sk.tube({ n: c.neckN, sub: c.neckN > 4 ? 2 : 3, cols: 8, dir: 'up', rect: c.neckRect || b.rSkin, R: Array.from({ length: c.neckN }, () => c.neckR), capA: false, capB: false });
  if (c.head) {
    b.rHead = at.rect(96, 64, paintFace({ skin: SK, seed, ...c.face }));
    b.head = sk.blob({ rect: b.rHead, shape: headShape(c.headShape) });
    if (c.face2) { b.head2 = sk.blob({ rect: at.rect(96, 64, paintFace({ skin: SK, seed, ...c.face2 })), shape: headShape(c.headShape) }); b.head2.visible = false; }
    if (c.hairLong) b.hair = makeHair(sk, at.rect(8, 32, (put, w, h) => { const HR = ramp(c.face.hair.color); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) put(x, y, pick(HR, 0.3 + 0.4 * h1(x * 3.1 + seed) + (x % 3 === 0 ? 0.15 : 0), x, y)); }), c.hairLong);
  }
  const armR = (k) => [[0.052 * k, 0.05 * k], [0.046 * k, 0.045 * k], [0.037 * k, 0.036 * k], [0.037 * k, 0.034 * k], [0.027 * k, 0.022 * k]];
  const legR = (k) => [[0.086 * k, 0.09 * k], [0.074 * k, 0.078 * k], [0.054 * k, 0.055 * k], [0.053 * k, 0.056 * k], [0.036 * k, 0.038 * k]];
  b.arms = [null, null]; b.hands = [null, null, null, null]; b.legs = [null, null]; b.feet = [null, null];
  for (let i = 0; i < 2; i++) {
    if (c.arms[i]) {
      b.arms[i] = sk.tube({ n: 5, sub: 3, cols: 8, tension: 0.25, R: armR(c.armK[i]), capB: false, cap: 0.55,
        rect: at.rect(20, 64, paintPart({ skin: SK, cloth: c.sleeve[i] > 0 ? TOP : null, to: c.sleeve[i], pattern: c.pattern, cuff: true, fray: c.fray, stitches: c.armStitches?.[i], seed: seed + i, dirtFrom: c.dirtyHands ? 0.7 : null })) });
      if (c.hands[i]) b.hands[i] = makeHand(sk, b.rSkin, b.rFinger, { k: c.handK[i], fl: c.fl[i], ...(c.hand || {}) });
    }
    if (c.legs) {
      b.legs[i] = sk.tube({ n: 5, sub: 3, cols: 10, tension: 0.25, R: legR(c.legK[i]), capB: c.feet[i] === 'none',
        rect: at.rect(24, 64, paintPart({ skin: SK, cloth: c.trouser[i] > 0 ? BOT : null, to: c.trouser[i], cuff: true, fray: c.fray, stitches: c.legStitches?.[i], seed: seed + 5 + i, dirtFrom: c.feet[i] === 'bare' || c.feet[i] === 'hand' ? 0.8 : null })) });
      if (c.feet[i] === 'hand') b.hands[2 + i] = makeHand(sk, b.rSkin, b.rFinger, { k: 1.25, fl: 1.25 });
      else if (c.feet[i] !== 'none') {
        const bare = c.feet[i] === 'bare', SH = ramp(c.shoe), fk = c.legK[i] < 0.8 ? 0.9 : 1;
        b.feet[i] = sk.tube({ n: 4, sub: 2, cols: 8, R: [[0.03 * fk, 0.03], [0.038 * fk, 0.046], [0.047 * fk, 0.027], [0.036 * fk, 0.016]], cap: 0.7,
          rect: at.rect(16, 16, (put, w, h) => { for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const fr = 0.5 + 0.5 * Math.cos(((x + 0.5) / w - 0.5) * TAU); put(x, y, bare ? pick(SK, 0.2 + 0.5 * fr - (y > 12 && x % 2 ? 0.25 : 0) - y * 0.012, x, y) : pick(SH, 0.3 + 0.5 * fr + (y === 3 ? 0.3 : 0), x, y)); } }) });
      }
    }
  }
  // p: { pelvis, chest, front, arch, breath, hand[2], pole[2], palm[2], handDir[2], curl[2], spread[2], shOff[2],
  //      foot[2], knee[2], toe[2], footUp[2], neck[], headPos, headFwd, headUp, headScale, t, xf }
  b.apply = (p) => {
    if (p.xf) {
      for (const k of ['pelvis', 'chest', 'headPos']) if (p[k]) p[k].applyMatrix4(p.xf);
      for (const k of ['hand', 'foot', 'neck']) if (p[k]) for (const v of p[k]) if (v) v.applyMatrix4(p.xf);
      for (const k of ['front', 'headFwd', 'headUp']) if (p[k]) p[k].transformDirection(p.xf);
      for (const k of ['pole', 'palm', 'handDir', 'knee', 'toe', 'footUp', 'shOff']) if (p[k]) for (const v of p[k]) if (v) v.transformDirection(p.xf).multiplyScalar(k === 'shOff' ? v.length() : 1);
    }
    const s = p.chest.clone().sub(p.pelvis).normalize();
    const f = p.front.clone().addScaledVector(s, -p.front.dot(s)).normalize(), x = s.clone().cross(f);
    const arch = p.arch ?? 0.012, T = b.torso, br = 1 + (p.breath || 0) * 0.04;
    const at_ = (k, fo = 0, so = 0) => mixv(p.pelvis, p.chest, k).addScaledVector(f, fo).addScaledVector(s, so);
    T.P[0].copy(at_(0, 0, -0.105)); T.P[1].copy(at_(0)); T.P[2].copy(at_(0.36, arch)); T.P[3].copy(at_(0.72, arch * 0.7)); T.P[4].copy(at_(1, 0, -0.03)); T.P[5].copy(at_(1, 0, 0.035)); T.P[6].copy(at_(1, 0, 0.075));
    T.side.copy(x); T.R[3][1] = T.R0[3][1] * br; T.R[4][1] = T.R0[4][1] * br; T.R[2][1] = T.R0[2][1] * (2 - br);
    const o = b.o; o.s = s; o.f = f; o.x = x; o.sh = []; o.el = []; o.wr = []; o.hip = []; o.kn = [];
    for (let i = 0; i < 2; i++) {
      const sg = i ? 1 : -1;
      if (b.arms[i]) {
        const sh = p.chest.clone().addScaledVector(x, sg * (c.shW - 0.02)).addScaledVector(s, -0.05 + (p.breath || 0) * 0.004); if (p.shOff?.[i]) sh.add(p.shOff[i]);
        const wr = p.hand[i], pole = p.pole?.[i] || f.clone().multiplyScalar(-0.8).addScaledVector(s, -0.3).addScaledVector(x, sg * 0.35);
        const el = ik(sh, wr, c.upArm[i], c.foreArm[i], pole), A = b.arms[i];
        A.P[0].copy(sh); A.P[1].copy(mixv(sh, el, 0.5)); A.P[2].copy(el); A.P[3].copy(mixv(el, wr, 0.5)); A.P[4].copy(wr); A.side.copy(x).negate();
        o.sh[i] = sh; o.el[i] = el; o.wr[i] = wr;
        if (b.hands[i]) b.hands[i].set(wr, p.handDir?.[i] || wr.clone().sub(el), p.palm?.[i] || x.clone().multiplyScalar(-sg), p.curl?.[i] ?? 0.28, p.spread?.[i] ?? 0.08, p.thumb?.[i] ?? sg);
      }
      if (b.legs[i]) {
        const hip = p.pelvis.clone().addScaledVector(x, sg * c.hipW).addScaledVector(s, -0.03), an = p.foot[i];
        const kn = ik(hip, an, c.thigh[i], c.shin[i], p.knee?.[i] || f), Lg = b.legs[i];
        Lg.P[0].copy(hip); Lg.P[1].copy(mixv(hip, kn, 0.5)); Lg.P[2].copy(kn); Lg.P[3].copy(mixv(kn, an, 0.5)); Lg.P[4].copy(an); Lg.side.copy(x).negate();
        o.hip[i] = hip; o.kn[i] = kn;
        const toe = nrm(p.toe?.[i] || V(sg * 0.16, 0, 1)), fu = p.footUp?.[i] || UP, aH = c.ankleH;
        if (b.feet[i]) { const F = b.feet[i];
          F.P[0].copy(an).addScaledVector(toe, -0.065).addScaledVector(fu, -(aH - 0.03)); F.P[1].copy(an).addScaledVector(toe, 0.02).addScaledVector(fu, -(aH - 0.05));
          F.P[2].copy(an).addScaledVector(toe, 0.125).addScaledVector(fu, -(aH - 0.03)); F.P[3].copy(an).addScaledVector(toe, 0.19 * (c.footLen ?? 1)).addScaledVector(fu, -(aH - 0.02));
          F.side.copy(toe.clone().cross(fu)); }
        if (b.hands[2 + i]) b.hands[2 + i].set(an, toe.clone().addScaledVector(fu, -0.25), fu.clone().negate(), p.footCurl?.[i] ?? 0.12, 0.2, sg);
      }
    }
    const hk = c.headK * (p.headK ?? 1), hu = p.headUp ? nrm(p.headUp) : s.clone(), hf = p.headFwd ? nrm(p.headFwd) : f.clone();
    const hp = p.headPos || p.chest.clone().addScaledVector(s, 0.075 + c.neckLen + 0.095 * hk);
    if (b.head) {
      const sc = p.headScale ? p.headScale.map((q) => q * hk) : hk;
      o.head = b.head.place(hp, hf, hu, sc);
      if (b.head2) { b.head2.place(hp, hf, hu, sc); b.head2.visible = !!p.face2; b.head.visible = !p.face2; }
      if (b.hair) b.hair.set(o.head, p.t || 0, p.hairLen ?? 1);
    } else { const u = hu.clone().addScaledVector(hf, -hu.dot(hf)).normalize(); o.head = { pos: hp.clone(), fwd: hf, up: u, right: u.clone().cross(hf), k: hk }; }
    if (b.neck) {
      const nb = p.chest.clone().addScaledVector(s, 0.04), hb = hp.clone().addScaledVector(o.head.up, -0.078 * hk).addScaledVector(o.head.fwd, -0.014 * hk), N = b.neck;
      for (let i = 0; i < N.n; i++) N.P[i].copy(p.neck ? p.neck[i] : mixv(nb, hb, i / (N.n - 1)));
      N.side.copy(x); N.sideEnd = o.head.right; o.nb = nb; o.hb = hb;
    }
    return o;
  };
  // neutral standing pose to start from
  b.stand = (t = 0) => {
    const py = c.ankleH + (c.thigh[0] + c.shin[0]) * 0.985, pelvis = V(0, py, 0), chest = V(0, py + c.spine, 0);
    return { t, pelvis, chest, front: V(0, 0, 1), arch: 0.012, breath: 0,
      hand: [-1, 1].map((sg, i) => V(sg * (c.shW + 0.05), chest.y - 0.02 - (c.upArm[i] + c.foreArm[i]) * 0.975, 0.03)),
      foot: [-1, 1].map((sg) => V(sg * c.hipW * 1.15, c.ankleH, 0)), toe: [V(-0.16, 0, 1), V(0.16, 0, 1)],
      pole: [null, null], palm: [null, null], handDir: [null, null], curl: [0.3, 0.3], spread: [0.07, 0.07], knee: [null, null], shOff: [null, null] };
  };
  // in-place walk: moves feet, bobs the pelvis; the game moves group.position
  b.walk = (p, ph, stride = 0.2, lift = 0.07) => {
    for (let i = 0; i < 2; i++) { const a = ph + i * Math.PI; p.foot[i].z += Math.sin(a) * stride; p.foot[i].y += Math.max(0, Math.cos(a)) * lift; }
    const bob = Math.abs(Math.sin(ph)) * 0.025; p.pelvis.y -= bob; p.chest.y -= bob;
    return p;
  };
  return b;
}
// move the chest so the spine leans (fwd: radians toward +z, side: toward +x)
const lean = (p, c, fwd = 0, side = 0) => { p.chest.copy(p.pelvis).add(V(Math.sin(side) * Math.cos(fwd), Math.cos(side) * Math.cos(fwd), Math.sin(fwd)).multiplyScalar(c.spine)); return p; };

// ------------------------------------------------------------------ the creatures
// Each builder creates its parts and returns pose({ t, ts, st }): t = stepped clock,
// ts = stepped seconds since setState, st = state name.
const DEFS = {};

// 1. IL LUNGO: legs and arms twice as long as the canon allows, in clothes cut for a normal man.
DEFS.lungo = {
  fps: 8,
  build({ sk, at, room, door, target }) {
    const b = makeBody(sk, at, { skin: '#b4b1a4', top: '#46503f', bottom: '#26252a', buttons: true, sleeve: 0.34, trouser: 0.56, fray: true, feet: 'bare', footLen: 1.25, dirtyHands: true,
      thigh: 0.84, shin: 0.84, spine: 0.5, upArm: 0.95, foreArm: 0.95, armK: 0.6, legK: 0.64, shW: 0.15, chestW: 0.148, waistW: 0.118, pelvisW: 0.132, hipW: 0.072,
      neckN: 5, neckR: 0.034, headK: 0.78, fl: 2.4, handK: 1.12, face: { eyes: 'sunken', mouth: 'line', gaunt: true, hair: { style: 'thin', color: '#2a2622' } } });
    const c = b.c;
    return ({ t, ts, st }) => {
      const p = b.stand(t), sway = sn(t * 0.13) * 0.025, tw = twitch(t, 3, 1.1, 0.86);
      p.pelvis.x += sway; lean(p, c, 0.13, -sway * 0.8);
      p.breath = Math.sin(t * 0.55);
      let hp = V(p.chest.x + 0.19 + tw * 0.05, room.h - 0.072, p.chest.z + 0.1), hu = V(1, 0.06, 0), hf = V(0.05, -0.3, 1), neckUp = 0.16;
      for (let i = 0; i < 2; i++) { const sg = i ? 1 : -1;
        p.hand[i].set(p.chest.x + sg * 0.25, 0.27, 0.12 + sn(t * 0.2 + i) * 0.04); p.handDir[i] = V(sg * 0.1, -1, 0.2); p.palm[i] = V(0, -0.2, -1);
        p.curl[i] = (f) => 0.32 + 0.12 * sn(t * 1.1 + f * 2.3 + i * 7) + (twitch(t, f + i * 5, 2, 0.8) > 0 ? 0.35 : 0); p.spread[i] = 0.1; }
      if (st === 'approach') {
        const ph = t * 4.2; b.walk(p, ph, 0.34, 0.1); lean(p, c, 0.2, Math.sin(ph) * 0.05);
        for (let i = 0; i < 2; i++) p.hand[i].z = -0.12 - Math.sin(ph + i * Math.PI) * 0.16;       // fingers drag behind
        hp.x += Math.sin(ph) * 0.05; hp.z += 0.1;
      } else if (st === 'reveal') {
        if (ts >= 0.5) { const k = snap((ts - 0.5) / 0.25); hp = mixv(hp, V(p.chest.x + 0.03, room.h - 0.44, p.chest.z + 0.3), k); hu = mixv(hu, V(0.22, 1, 0), k); hf = mixv(hf, V(0, -0.55, 0.83), k); lean(p, c, 0.13 + 0.2 * ss(0.8, 1.6, ts)); }
        else hp.x += 0.04 * Math.floor(ts * 8) / 4;
      } else if (st === 'lunge') {
        const k = ts < 0.12 ? -0.25 * (ts / 0.12) : snap((ts - 0.12) / 0.3);
        p.pelvis.y -= 0.42 * Math.max(0, k); p.pelvis.z += 0.28 * k; lean(p, c, 0.13 + 1.55 * k); p.knee = [V(-0.5, 0, 1), V(0.5, 0, 1)];
        hp = mixv(hp, target.clone().add(V(0.02, -0.04, -0.43)), clamp(k)); hu = mixv(hu, V(0.12, 1, 0), clamp(k)); hf = mixv(hf, V(0, 0.02, 1), clamp(k)); neckUp = 0.1;
        for (let i = 0; i < 2; i++) { const sg = i ? 1 : -1; p.hand[i].lerp(target.clone().add(V(sg * 0.3, -0.16, -0.36)), clamp(k)); if (k > 0.3) { p.handDir[i] = V(-sg * 0.2, 0.35, 1); p.palm[i] = V(-sg, 0, 0.3); p.curl[i] = 0.12; p.spread[i] = 0.26; p.pole[i] = V(sg, 0.6, -0.3); } }
      } else if (st === 'peek') {
        const k = ss(0.4, 1.5, ts), X = door.hw;
        p.pelvis.set(X + 0.42, p.pelvis.y, door.z - 0.34); lean(p, c, 0.05, -0.55 * k);
        p.foot[0].set(X + 0.36, c.ankleH, door.z - 0.3); p.foot[1].set(X + 0.55, c.ankleH, door.z - 0.36);
        hp = V(lerp(X + 0.2, X - 0.22, k) + tw * 0.02, door.h - 0.17, door.z + 0.04); hu = V(-1, 0.12, 0); hf = V(-0.1, -0.1, 1);
        [1.42, 0.45].forEach((y, i) => { const kk = ss(i * 0.5, i * 0.5 + 0.4, ts);
          p.hand[i].set(X + 0.16 - 0.13 * kk, y + tw * 0.03 * i, door.z - 0.02); p.handDir[i] = V(-1, 0.08, 0.3); p.palm[i] = V(0, 0, 1); p.pole[i] = V(0.3, i ? -1 : 1, -1);
          p.curl[i] = (f) => 0.62 + 0.1 * sn(t * 0.9 + f * 3 + i); p.spread[i] = 0.09; });
      }
      p.headPos = hp; p.headUp = hu; p.headFwd = hf;
      const nb = p.chest.clone().add(V(0, 0.04, 0)), hb = hp.clone().addScaledVector(nrm(hu), -0.07 * c.headK);
      p.neck = curve(5, nb, V(0, neckUp, 0.02), hb, nrm(hu).multiplyScalar(0.1));
      b.apply(p);
      return p.pelvis;
    };
  },
};

// 2. SENZA VOLTO: the canon is intact, the face is not there.
DEFS.senzavolto = {
  fps: 10,
  build({ sk, at, door, target }) {
    const b = makeBody(sk, at, { skin: '#c4bcad', top: '#5e5230', bottom: '#2b2d33', pattern: 'knit', vneck: true, neckR: 0.056, neckLen: 0.06, headK: 1.1, headShape: { smooth: 1, jaw: 0.8 }, fl: 1.8, handK: 1.12,
      face: { eyes: 'none', mouth: 'none', blank: true, hair: { style: 'parted', color: '#33251a' } } });
    const c = b.c;
    return ({ t, ts, st }) => {
      const p = b.stand(t), w = sn(t * 0.21) * 0.03;
      p.pelvis.x += w - 0.05; lean(p, c, 0.1, -w * 0.7 + 0.05); p.breath = Math.sin(t * 0.8);
      let yaw = 0.75 * Math.sign(sn(Math.floor(t * 0.35) * 3.3) || 1) + sn(t * 0.3) * 0.12, pitch = 0.22, open = 0, hx = -0.18 * Math.sign(yaw);
      if (twitch(t, 11, 0.9, 0.84)) { yaw = 0; pitch = 0.02; hx = 0; }                // it heard you
      const feel = (i) => (f) => 0.32 + 0.3 * sn(t * 0.9 + f * 2.1 + i * 5.3) - open * 0.5;
      // one hand reads the air in front of it, the other reads the door frame
      p.hand[0].set(-0.2 + sn(t * 0.23) * 0.1, 1.28 + sn(t * 0.19) * 0.1, 0.5 + sn(t * 0.27) * 0.06); p.handDir[0] = V(-0.1, 0.45, 1); p.palm[0] = V(0.1, -0.5, 1); p.curl[0] = feel(0); p.spread[0] = 0.16; p.pole[0] = V(-0.5, -1, -0.2);
      p.hand[1].set(door.hw - 0.05, 1.18 + 0.3 * sn(t * 0.16), door.z + 0.0); p.handDir[1] = V(0.55, 0.7, 0.3); p.palm[1] = V(1, 0, 0.2); p.curl[1] = feel(1); p.spread[1] = 0.13; p.pole[1] = V(0.5, -1, -0.3);
      if (st === 'approach') {
        const ph = t * 5; b.walk(p, ph, 0.1, 0.03);
        p.hand[1].set(0.22 + Math.sin(ph * 0.5) * 0.12, 1.2, 0.45); p.handDir[1] = V(0.1, 0.45, 1); p.palm[1] = V(-0.1, -0.5, 1); p.hand[0].x += Math.sin(ph * 0.5 + 2) * 0.1;
      } else if (st === 'reveal') {
        if (ts >= 0.3) { yaw = 0; pitch = -0.04; hx = 0; open = 1; const k = snap((ts - 0.3) / 0.2); p.hand[0].set(-0.16, 1.42, 0.5 + 0.2 * k); p.spread[0] = 0.3; p.hand[1].set(lerp(door.hw - 0.05, 0.2, k), 1.3, lerp(door.z, 0.6, k)); p.handDir[1] = V(0, 0.5, 1); p.palm[1] = V(0, -0.5, 1); p.spread[1] = 0.3; }
        else yaw *= 0.5;
      } else if (st === 'lunge') {
        const k = ts < 0.1 ? -0.3 * (ts / 0.1) : snap((ts - 0.1) / 0.25), kk = clamp(k);
        p.pelvis.z += 0.42 * k; p.pelvis.y -= 0.06 * kk; lean(p, c, 0.1 + 0.4 * k); p.foot[1].z += 0.4 * kk; yaw = 0; pitch = 0.05; hx = 0; open = 1;
        p.headPos = target.clone().add(V(0, -0.02, -0.5)).lerp(p.chest.clone().add(V(0, 0.24, 0.05)), 1 - kk);
        for (let i = 0; i < 2; i++) { const sg = i ? 1 : -1; p.hand[i].lerp(target.clone().add(V(sg * 0.14, -0.22, -0.36)), kk); p.handDir[i] = V(-sg * 0.25, 0.8, 0.6); p.palm[i] = V(-sg, -0.2, 0.5); p.spread[i] = 0.3; p.pole[i] = V(sg, -0.4, -0.3); }
      } else if (st === 'peek') {
        const k = ss(0.8, 1.6, ts), X = door.hw;
        p.pelvis.set(X + 0.3, p.pelvis.y, door.z - 0.26); lean(p, c, 0.05, -0.22 * k);
        p.foot[0].set(X + 0.22, c.ankleH, door.z - 0.26); p.foot[1].set(X + 0.42, c.ankleH, door.z - 0.26);
        p.hand[0].set(X + 0.04, 1.22 + 0.16 * Math.sin(t * 1.3), door.z - 0.02); p.handDir[0] = V(-1, 0.25, 0.25); p.palm[0] = V(0, 0, 1);
        p.curl[0] = (f) => 0.55 + 0.3 * Math.sin(t * 5 + f * 1.6); p.pole[0] = V(0.2, -1, -1);
        p.hand[1].set(X + 0.5, 0.95, door.z - 0.2); p.curl[1] = 0.3; p.handDir[1] = null; p.palm[1] = null; p.pole[1] = null;
        p.headPos = V(lerp(X + 0.16, X - 0.06, k), 1.6, door.z - 0.01); yaw = -0.3; pitch = 0.05; hx = -0.3;
      }
      p.headFwd = V(Math.sin(yaw), pitch, Math.cos(yaw)); p.headUp = V(hx, 1, -pitch * 0.5);
      p.headScale = [1, 1, 1 + 0.035 * Math.sin(t * 0.8)];                            // the skin is sucked in with every breath
      b.apply(p);
      return p.pelvis;
    };
  },
};

// 3. IL PIEGATO: the spine bends the wrong way. Belly to the ceiling, head upside-down and calm.
DEFS.piegato = {
  fps: 8,
  build({ sk, at, door, target }) {
    const b = makeBody(sk, at, { skin: '#bdb6a6', top: '#8a8f86', bottom: '#4a5058', pattern: 'stripe', bare: [0.52, 0.8], sleeve: 0.5, trouser: 0.82, feet: 'bare',
      upArm: 0.39, foreArm: 0.36, armK: 0.82, legK: 0.85, neckN: 4, neckR: 0.042, fl: 1.5, handK: 1.1,
      face: { eyes: 'pin', mouth: 'line', hair: { style: 'long', color: '#17120f' } }, hairLong: { n: 6, len: 0.5, w: 0.05, arc: [-1.9, 1.9] } });
    const c = b.c, peekM = new THREE.Matrix4();
    return ({ t, ts, st }) => {
      const p = b.stand(t), br = Math.sin(t * 0.5), tw = twitch(t, 5, 1.2, 0.84);
      p.pelvis.set(0, 0.76, -0.2); p.chest.set(0, 0.74, 0.29); p.front = V(0, 1, 0); p.arch = 0.15 + br * 0.012; p.breath = br;
      p.foot = [V(0.21, c.ankleH, -0.52), V(-0.21, c.ankleH, -0.52)]; p.toe = [V(0.35, 0, -1), V(-0.35, 0, -1)]; p.knee = [V(0.5, 1, -0.2), V(-0.5, 1, -0.2)];
      p.hand = [V(0.3, 0.035, 0.5), V(-0.3, 0.035, 0.5)]; p.handDir = [V(0.75, -0.12, 0.65), V(-0.75, -0.12, 0.65)]; p.palm = [V(0, -1, 0), V(0, -1, 0)];
      p.pole = [V(0.75, 0.8, 0.1), V(-0.75, 0.8, 0.1)]; p.curl = [0.1, 0.1]; p.spread = [0.2, 0.2]; p.thumb = [-1, 1];
      let hp = V(sn(t * 0.3) * 0.02 + tw * 0.015, 0.5, 0.52), hu = V(Math.sin(t * 0.4) * 0.06, -1, 0.12), hf = V(0, 0.06, 1), roll = 0;
      const gait = (rate, amp) => { const ph = Math.floor(t * rate);
        for (let i = 0; i < 2; i++) { const up = (ph + i) % 2 === 0; p.hand[i].y += up ? amp : 0; p.hand[i].z += up ? 0.1 : -0.04; p.foot[1 - i].y += up ? amp * 0.8 : 0; p.foot[1 - i].z += up ? 0.1 : -0.03; }
        p.pelvis.y += (ph % 2) * 0.03; p.chest.x += ((ph % 2) - 0.5) * 0.05; hp.y += (ph % 2) * 0.02; };
      if (st === 'approach') gait(4, 0.09);
      else if (st === 'reveal') { roll = ts < 0.4 ? 0 : Math.min(1, Math.floor((ts - 0.4) * 8) / 4) * Math.PI; hp.y += 0.05 * ss(0.4, 0.9, ts); hp.z += 0.04; }
      else if (st === 'lunge') {
        const k = ts < 0.1 ? 0 : snap((ts - 0.1) / 0.3), kk = clamp(k); gait(8, 0.05);
        p.chest.set(0, 0.74 + 0.38 * k, 0.29 + 0.25 * k); p.pelvis.z += 0.3 * kk; p.pelvis.y -= 0.12 * kk; p.foot[0].z += 0.25 * kk; p.foot[1].z += 0.25 * kk;
        hp = mixv(hp, target.clone().add(V(0, -0.1, -0.42)), kk); hu = mixv(hu, V(0, -1, 0.3), kk); hf = V(0, 0.12, 1);
        for (let i = 0; i < 2; i++) { const sg = i ? -1 : 1; p.hand[i].lerp(target.clone().add(V(sg * 0.15, -0.2, -0.36)), kk); if (kk > 0.3) { p.handDir[i] = V(-sg * 0.2, 0.8, 0.6); p.palm[i] = V(-sg, 0, 0.4); p.spread[i] = 0.3; p.pole[i] = V(sg, -0.3, -0.5); } }
      } else if (st === 'peek') {          // the whole bridge is turned so the head end comes round the jamb at floor level
        const k = ss(0.3, 1.4, ts);
        peekM.makeRotationY(-Math.PI / 2 + 0.25).setPosition(door.hw + lerp(0.75, 0.2, k), 0, door.z - 0.12); p.xf = peekM;
        hf = V(0.2, 0.05, 1); hp.y += 0.04; if (ts > 1.5) gait(1.2, 0.04);
      }
      hu.applyAxisAngle(nrm(hf), roll);
      p.headPos = hp; p.headUp = hu; p.headFwd = hf;
      const nb = p.chest.clone().add(V(0, -0.01, 0.04));
      p.neck = curve(4, nb, V(0, -0.02, 0.1), hp.clone().addScaledVector(nrm(hu), -0.075), nrm(hu).multiplyScalar(0.08));
      b.apply(p);
      return p.pelvis;
    };
  },
};

// 4. IL DOPPIO: one pelvis, one pair of legs, two upper bodies that do not agree.
DEFS.doppio = {
  fps: 9,
  build({ sk, at, door, target }) {
    const shared = { skin: '#b9b2a4', top: '#3f3b36', bottom: '#25262b', buttons: true, pelvisW: 0.19, hipW: 0.1, waistW: 0.135 };
    const A = makeBody(sk, at, { ...shared, arms: [true, false], torsoStitches: [[0.45, 0.8, 0.8, 0.7]], face: { eyes: 'pin', mouth: 'line', gaunt: true, hair: { style: 'short', color: '#231b16' } } });
    const B = makeBody(sk, at, { ...shared, seed: 4, legs: false, spine: 0.47, shW: 0.165, chestW: 0.155, headK: 0.93, upArm: 0.34, foreArm: 0.33, armK: 0.85, fl: 1.5, sleeve: 0.72, torsoStitches: [[0.45, 0.8, 0.2, 0.3]],
      face: { eyes: 'closed', mouth: 'line', hair: { style: 'parted', color: '#4a4238' } }, face2: { eyes: 'hollow', mouth: 'line', gaunt: true, hair: { style: 'parted', color: '#4a4238' } } });
    const c = A.c;
    // sg: -1 = A, the one that is awake; +1 = B, which grows out of A's side and mostly hangs there
    const half = (b, sg, t, st, ts, base) => {
      const p = b.stand(t), late = sg > 0, cc = b.c;
      p.pelvis.copy(base.pelvis); p.foot = base.foot; p.knee = base.knee;
      let a = late ? 0.86 + 0.04 * sn(t * 0.2) : -0.13 + 0.02 * sn(t * 0.17), fw = late ? 0.3 : 0.03, awake = !late, limp = late ? 1 : 0;
      let hf = V(0.12, 0, 1), hu = V(-0.1, 1, 0), hp = null, reach = null, rk = 0;
      if (late) { hu = V(0.75 + 0.05 * Math.sin(t * 0.5), 0.35, 0.3); hf = V(0.2, -0.75, 0.6); if (twitch(t, 23, 0.7, 0.86)) { hu = V(0.5, 0.8, 0); hf = V(0.4, -0.2, 0.8); } }
      else if (twitch(t, 7, 0.8, 0.8)) hf = V(0.55, -0.1, 0.8);                     // A glances at the other one
      if (st === 'approach') { a += (late ? 0.08 : 0.04) * Math.sin(t * 4.4 - (late ? 1.4 : 0)); fw += 0.06; }
      else if (st === 'reveal') { if (ts >= (late ? 0.6 : 0.1)) { awake = true; limp = 0; if (late) { a = 0.55; fw = 0.1; } hf = V(-sg * 0.3, -0.02, 1); hu = V(sg * 0.12, 1, 0); } }
      else if (st === 'lunge') { const k = ts < 0.1 ? -0.2 * ts / 0.1 : snap((ts - (late ? 0.2 : 0.1)) / 0.25); rk = clamp(k); awake = true; limp = 0; a = late ? lerp(0.86, 0.5, rk) : -0.13 - 0.25 * rk; fw += 0.45 * k;
        hp = target.clone().add(V(sg * 0.09, 0.01 - (late ? 0.09 : 0), -0.52)); hf = V(-sg * 0.2, 0, 1); hu = V(sg * 0.35, 1, 0); reach = target.clone().add(V(sg * 0.17, -0.24, -0.38)); }
      else if (st === 'peek') { const k = ss(late ? 1.3 : 0.4, late ? 1.8 : 1.1, ts); awake = true; limp = 0; a = late ? -0.55 - 0.35 * k : -0.5 - 0.2 * k; fw = 0.05;
        hp = late ? V(door.hw + lerp(0.25, -0.1, k), 0.98, door.z + 0.02) : V(door.hw + lerp(0.25, -0.13, k), 1.56, door.z + 0.02);
        hu = late ? V(-1, -0.2, 0) : V(-0.45, 1, 0); hf = V(-0.2, 0, 1); }
      const dir = V(Math.sin(a) * Math.cos(fw), Math.cos(a) * Math.cos(fw), Math.sin(fw));
      p.chest.copy(p.pelvis).addScaledVector(dir, cc.spine); p.breath = Math.sin(t * (late ? 0.45 : 0.9));
      const xax = nrm(dir.clone().cross(V(0, 0, 1)));
      for (let i = 0; i < 2; i++) { if (!b.arms[i]) continue; const s2 = i ? 1 : -1, sh = p.chest.clone().addScaledVector(xax, s2 * cc.shW), len = (cc.upArm[i] + cc.foreArm[i]) * 0.97;
        p.hand[i].copy(sh).add(limp ? V(0.02 * s2 + 0.03 * Math.sin(t * 0.8), -len, 0.06) : V(s2 * 0.09, -len * 0.98, 0.05)); p.curl[i] = 0.3 + (limp ? 0.3 * Math.max(0, twitch(t, 31 + i, 2.2, 0.7)) : 0);
        if (reach && rk > 0) { p.hand[i].lerp(reach.clone().add(V(0, i === (late ? 0 : 1) ? -0.3 : 0, 0)), rk); if (rk > 0.3) { p.handDir[i] = V(-sg * 0.3, 0.3, 1); p.palm[i] = V(-sg, 0, 0.3); p.spread[i] = 0.28; p.curl[i] = 0.1; } } }
      p.headFwd = hf; p.headUp = hu;
      if (hp) p.headPos = st === 'lunge' ? hp.lerp(p.chest.clone().addScaledVector(dir, 0.24), 1 - rk) : hp;
      p.face2 = late && awake;
      b.apply(p);
    };
    return ({ t, ts, st }) => {
      const base = A.stand(t); base.pelvis.x += sn(t * 0.15) * 0.02 - 0.08; base.foot[0].x -= 0.06; base.foot[1].x -= 0.04;
      if (st === 'approach') A.walk(base, t * 4.4, 0.17, 0.05);
      if (st === 'lunge') { const kk = clamp((ts - 0.1) / 0.25); base.pelvis.z += 0.3 * kk; base.pelvis.y -= 0.08 * kk; base.foot[0].z += 0.35 * kk; }
      if (st === 'peek') { base.pelvis.set(door.hw + 0.42, base.pelvis.y, door.z - 0.3); base.foot[0].set(door.hw + 0.3, c.ankleH, door.z - 0.3); base.foot[1].set(door.hw + 0.55, c.ankleH, door.z - 0.3); }
      half(A, -1, t, st, ts, base); half(B, 1, Math.max(0, t - 0.44), st, ts, base);
      return base.pelvis;
    };
  },
};

// 5. LA BOCCA: the jaw is a sack of skin that hangs to the sternum; the mouth is most of the face.
DEFS.bocca = {
  fps: 9,
  build({ sk, at, door, target }) {
    const b = makeBody(sk, at, { skin: '#c3bcae', top: '#a9a596', bottom: '#a9a596', topTo: 1.1, sleeve: 0.45, trouser: 0, feet: 'bare', head: false, neckR: 0.04, neckLen: 0.09,
      shW: 0.16, chestW: 0.15, waistW: 0.125, pelvisW: 0.15, armK: 0.78, legK: 0.8, upArm: 0.32, foreArm: 0.3, fl: 1.35, fray: true });
    const c = b.c, SK = b.SK, HR = ramp('#15110e');
    const rFace = at.rect(64, 112, (put, w, h) => {
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const u = (x + 0.5) / w, fy = (y + 0.5) / h, cx = u - 0.5, ax = Math.abs(cx), front = 0.5 + 0.5 * Math.cos(cx * TAU);
        let v = 0.32 + 0.55 * front + (vn2(x * 0.3, y * 0.12) - 0.5) * 0.2;
        if (fy > 0.3 && (x * 5) % 7 === 0) v -= 0.12;                                       // skin pulled into long vertical creases
        const hairline = ax < 0.2 ? 0.1 : ax < 0.3 ? lerp(0.1, 0.3, (ax - 0.2) / 0.1) : 0.34;
        if (fy < hairline + (h1(x * 1.7) - 0.5) * 0.02) { put(x, y, pick(HR, 0.3 + 0.4 * h1(x * 3.3), x, y)); continue; }
        // the void: a long teardrop from under the nose to the bottom of the sack
        const my = (fy - 0.3) / 0.66, mw = my > 0 && my < 1 ? 0.03 + 0.125 * Math.sin(Math.min(1, my * 1.35) * Math.PI * 0.5) * (my > 0.8 ? Math.sqrt(Math.max(0, (1 - my) / 0.2)) : 1) : -1;
        if (ax < mw) { put(x, y, ax > mw - 0.014 && dth(x, y) > 0.4 ? [30, 18, 20] : INK); continue; }
        if (ax < mw + 0.022) v -= 0.28;                                                      // lip rim
        // eyes dragged into tall ovals by the weight of the jaw
        const ey = (fy - 0.215) / 0.05, ex = (ax - 0.115) / 0.034, ed = ex * ex + ey * ey;
        if (ed < 1) { put(x, y, ed < 0.55 ? INK : SK[0]); continue; }
        if (ed < 2 || (ax > 0.09 && ax < 0.14 && fy > 0.26 && fy < 0.42 && dth(x, y) > 0.55)) v -= 0.22;
        put(x, y, pick(SK, v, x, y));
      }
    });
    const jaw = sk.tube({ n: 6, sub: 3, cols: 14, rect: rFace, tension: 0.5, R: [[0.05, 0.06], [0.075, 0.09], [0.075, 0.09], [0.066, 0.078], [0.062, 0.06], [0.04, 0.036]] });
    const skirt = sk.tube({ n: 4, sub: 3, cols: 14, rect: at.rect(48, 48, paintPart({ skin: SK, cloth: b.TOP, to: 1, fray: true, seed: 8 })), R: [[0.15, 0.11], [0.19, 0.14], [0.22, 0.17], [0.235, 0.185]], capA: false, capB: false });
    const hair = makeHair(sk, at.rect(8, 32, (put, w, h) => { for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) put(x, y, pick(HR, 0.3 + 0.4 * h1(x * 3.1) + (x % 3 === 0 ? 0.15 : 0), x, y)); }), { n: 6, len: 0.62, w: 0.045, arc: [-1.75, 1.75] });
    let swing = 0;
    return ({ t, ts, st }) => {
      const p = b.stand(t), w = sn(t * 0.18) * 0.025;
      p.pelvis.x += w; lean(p, c, 0.16, -w); p.breath = Math.sin(t * 0.6);
      let drop = 0.3 + 0.02 * Math.sin(t * 0.6) + (twitch(t, 9, 0.6, 0.8) > 0 ? 0.07 : 0), wide = 0, tilt = -0.12, hp = null, roll = sn(t * 0.23) * 0.14, side = 0;
      for (let i = 0; i < 2; i++) { p.hand[i].z = 0.1; p.curl[i] = 0.2; p.hand[i].y += 0.03; }
      swing = Math.sin(t * 1.1) * 0.012;
      if (st === 'approach') { const ph = t * 4.6; b.walk(p, ph, 0.12, 0.03); swing = Math.sin(ph) * 0.05; }
      else if (st === 'reveal') { const k = ts < 0.35 ? 0 : Math.min(1, Math.floor((ts - 0.35) * 9) / 5); drop = lerp(0.03, 0.36, k); tilt = lerp(-0.5, 0.02, clamp(ts / 0.35)); roll = 0; wide = 0.1 * k; }
      else if (st === 'lunge') { const k = ts < 0.1 ? -0.2 * ts / 0.1 : snap((ts - 0.1) / 0.28), kk = clamp(k);
        p.pelvis.z += 0.45 * k; lean(p, c, 0.16 + 0.35 * k); p.foot[0].z += 0.4 * kk; drop = lerp(drop, 0.62, kk); wide = 1.1 * kk; tilt = 0.32 * kk; roll = 0;
        hp = target.clone().add(V(0, 0.16, -0.5)).lerp(p.chest.clone().add(V(0, 0.25, 0.05)), 1 - kk);
        for (let i = 0; i < 2; i++) { const sg = i ? 1 : -1; p.hand[i].lerp(target.clone().add(V(sg * 0.36, -0.3, -0.3)), kk * 0.8); p.spread[i] = 0.25; } }
      else if (st === 'peek') { const k = ss(0.5, 1.5, ts), X = door.hw;
        p.pelvis.set(X + 0.32, p.pelvis.y, door.z - 0.28); lean(p, c, 0.05, -0.3 * k); p.foot[0].set(X + 0.24, c.ankleH, door.z - 0.28); p.foot[1].set(X + 0.42, c.ankleH, door.z - 0.28);
        p.hand[0].set(X + 0.5, 0.8, door.z - 0.2); p.hand[1].set(X + 0.5, 0.8, door.z - 0.3);
        hp = V(lerp(X + 0.2, X - 0.12, k), 1.6, door.z + 0.02); side = -0.55; drop = lerp(0.1, 0.42, ss(1.6, 2.4, ts)); tilt = 0; roll = 0; }
      p.headUp = V(roll + side, 1, -tilt); p.headFwd = V(0, tilt, 1); if (hp) p.headPos = hp;
      const o = b.apply(p), H = o.head, hc = H.pos, u = H.up, f = H.fwd, g = V(swing, -1, 0.02).normalize();
      // the sack hangs along gravity from the upper lip, whatever the head does
      jaw.P[0].copy(hc).addScaledVector(u, 0.105); jaw.P[1].copy(hc).addScaledVector(u, 0.05); jaw.P[2].copy(hc).addScaledVector(u, -0.025);
      jaw.P[3].copy(hc).addScaledVector(u, -0.09).addScaledVector(f, 0.012);
      jaw.P[4].copy(jaw.P[3]).addScaledVector(g, drop * 0.55).addScaledVector(f, 0.03 + wide * 0.05); jaw.P[5].copy(jaw.P[3]).addScaledVector(g, drop).addScaledVector(f, 0.02 + wide * 0.03);
      jaw.side.copy(H.right).negate(); jaw.R[3][0] = 0.066 * (1 + wide * 0.5); jaw.R[4][0] = 0.062 * (1 + wide * 1.1); jaw.R[4][1] = 0.06 * (1 + wide * 0.4); jaw.R[5][0] = 0.04 * (1 + wide * 0.8);
      hair.set(H, t, 1);
      const sw = V(swing * 1.5, 0, 0);
      skirt.P[0].copy(p.pelvis).add(V(0, 0.02, 0)); skirt.P[1].copy(p.pelvis).add(V(0, -0.2, 0.01)).addScaledVector(sw, 0.5); skirt.P[2].copy(p.pelvis).add(V(0, -0.42, 0.02)).add(sw); skirt.P[3].set(p.pelvis.x + sw.x * 2, 0.34, 0.03); skirt.side.copy(o.x).negate();
      return p.pelvis;
    };
  },
};

// 6. IL CUCITO: every part is human, none is where it belongs.
DEFS.cucito = {
  fps: 8,
  build({ sk, at, door, target }) {
    const b = makeBody(sk, at, { skin: '#b8b0a0', top: '#5d5347', bottom: '#3b3a36', head: false, neckN: 0, feet: 'hand', trouser: 0.8, sleeve: [0.6, 0.7], fray: true,
      upArm: [0.24, 0.4], foreArm: [0.22, 0.42], armK: [0.95, 0.85], hands: [true, false], thigh: [0.44, 0.4], shin: [0.44, 0.4],
      torsoStitches: [[0.12, 0.78, 0.36, 0.58], [0.1, 0.12, 0.3, 0.7]], armStitches: [[0.05], [0.05, 0.93]], legStitches: [[0.1, 0.9], [0.16, 0.9]] });
    const c = b.c, SK = b.SK;
    const hump = sk.tube({ n: 3, sub: 3, cols: 10, rect: b.torso.rect, dir: 'up', R: [[0.1, 0.09], [0.085, 0.08], [0.06, 0.058]], capA: false });
    const stalk = sk.tube({ n: 3, sub: 3, cols: 8, rect: at.rect(16, 32, paintPart({ skin: SK, stitches: [0.8], seed: 4 })), dir: 'up', R: [0.055, 0.042, 0.03], capA: false, capB: false });
    const crown = makeHand(sk, b.rSkin, b.rFinger, { k: 1.55, fl: 1.35, fat: 0.95 });
    const rib = sk.tube({ n: 5, sub: 3, cols: 8, tension: 0.25, rect: at.rect(20, 64, paintPart({ skin: SK, stitches: [0.06], seed: 6 })), R: [[0.04, 0.04], [0.036, 0.034], [0.03, 0.03], [0.03, 0.028], [0.024, 0.02]], capB: false });
    const ribHand = makeHand(sk, b.rSkin, b.rFinger, { k: 1, fl: 1.3 });
    const head = sk.blob({ rect: at.rect(96, 64, paintFace({ skin: SK, eyes: 'pin', mouth: 'line', gaunt: true, eyeDY: [0, 3], hair: { style: 'long', color: '#2a211a' } })), shape: headShape({}) });
    const hair = makeHair(sk, at.rect(8, 32, (put, w, h) => { const HR = ramp('#2a211a'); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) put(x, y, pick(HR, 0.3 + 0.4 * h1(x * 3.1) + (x % 3 === 0 ? 0.15 : 0), x, y)); }), { n: 5, len: 0.34, w: 0.04, arc: [-1.8, 1.8] });
    return ({ t, ts, st }) => {
      const p = b.stand(t), w = sn(t * 0.2) * 0.02, tw = twitch(t, 13, 1.4, 0.8);
      p.pelvis.y = 0.03 + 0.87 * 0.97; p.pelvis.x += w; lean(p, c, 0.1, 0.1 - w);
      p.foot = [V(-0.17, 0.035, 0.02), V(0.13, 0.035, -0.06)]; p.toe = [V(-0.5, 0, 1), V(0.35, 0, 1)]; p.footCurl = [0.1 + 0.2 * Math.max(0, twitch(t, 3, 2, 0.8)), 0.1];
      p.shOff = [V(0.02, -0.07, 0), V(0.04, 0.17, 0)]; p.breath = Math.sin(t * 0.7);
      p.hand[0].set(-0.3, 1.0, 0.06); p.curl[0] = 0.5;
      // the head lives on top of the long right arm, held up like a lantern
      let hp = V(0.56 + sn(t * 0.27) * 0.04, 1.62 + sn(t * 0.21) * 0.04, 0.16), hyaw = sn(t * 0.16) * 0.9 + tw * 0.4, htilt = 0.1, pole = V(1, -0.6, -0.1);
      let grab = 0.35 + 0.3 * Math.sin(t * 0.9), cd = V(0.05, 1, 0.1), ribT = V(-0.2 + sn(t * 0.3) * 0.06, 1.02 + sn(t * 0.26) * 0.07, 0.42 + tw * 0.04), ribCurl = (f) => 0.3 + 0.3 * sn(t * 1.2 + f * 2);
      if (st === 'approach') { const ph = Math.floor(t * 3.2), up = ph % 2; p.foot[up].y += 0.1; p.foot[up].z += 0.16; p.foot[1 - up].z -= 0.1; p.pelvis.y -= up * 0.06; lean(p, c, 0.16, up ? 0.2 : -0.02); hp.z += 0.12; }
      else if (st === 'reveal') { if (ts >= 0.35) { const k = snap((ts - 0.35) / 0.22); hp = mixv(hp, V(0.3, 1.72, 0.55), k); hyaw = -0.25; htilt = -0.1; grab = -0.1; cd = V(0, 0.9, 0.45); } else hyaw *= 0.3; }
      else if (st === 'lunge') { const k = ts < 0.1 ? -0.25 * ts / 0.1 : snap((ts - 0.1) / 0.26), kk = clamp(k);
        p.pelvis.z += 0.35 * k; lean(p, c, 0.1 + 0.75 * k, 0.1); p.foot[0].z += 0.35 * kk;
        hp = mixv(hp, target.clone().add(V(0.09, -0.02, -0.42)), kk); hyaw = -0.15 * kk; htilt = 0; pole = V(1, 0.4, -0.5); grab = -0.15; cd = V(0, 0.55, 1);
        ribT = mixv(ribT, target.clone().add(V(-0.3, -0.25, -0.2)), kk); ribCurl = () => 0.1; }
      else if (st === 'peek') { const k = ss(0.3, 1.2, ts), X = door.hw;
        p.pelvis.set(X + 0.45, p.pelvis.y, door.z - 0.3); lean(p, c, 0.05, -0.35); p.foot = [V(X + 0.32, 0.035, door.z - 0.28), V(X + 0.6, 0.035, door.z - 0.32)];
        hp = V(lerp(X + 0.22, X - 0.2, k), 1.08 + sn(t * 0.3) * 0.03, door.z + 0.04); hyaw = -0.3; htilt = 0; pole = V(0, -1, -0.5);
        ribT = V(X + 0.03, lerp(0.6, 0.62, k), door.z - 0.02); p.hand[0].set(X + 0.1, 1.2, door.z - 0.25); }
      // arm 1 ends at the base of the skull
      const hf = V(Math.sin(hyaw), htilt, Math.cos(hyaw)), hu = V(st === 'peek' ? -0.4 : 0.12, 1, 0), H = head.place(hp, hf, hu, 1);
      p.hand[1] = hp.clone().addScaledVector(H.up, -0.1); p.pole[1] = pole;
      const o = b.apply(p), s = o.s, x = o.x, f = o.f;
      b.arms[1].P[4].copy(hp).addScaledVector(H.up, -0.06); b.arms[1].P[3].lerp(hp.clone().addScaledVector(H.up, -0.2), 0.5);
      hair.set(H, t, 1);
      hump.P[0].copy(p.chest).addScaledVector(x, 0.04).addScaledVector(s, -0.06); hump.P[1].copy(mixv(p.chest, o.sh[1], 0.55)).addScaledVector(s, 0.03); hump.P[2].copy(o.sh[1]).addScaledVector(x, -0.01); hump.side.copy(f);
      // where the neck should be: a forearm that ends in a large hand
      const nb = p.chest.clone().addScaledVector(s, 0.03).addScaledVector(x, -0.03), cdn = nrm(cd);
      if (st === 'peek') { const k = ss(1.1, 1.7, ts); cdn.set(-1, 0.5, 0.25).normalize(); stalk.P[2].copy(V(door.hw + lerp(0.3, 0.02, k), 1.93, door.z - 0.02)); stalk.P[0].copy(nb); stalk.P[1].copy(mixv(nb, stalk.P[2], 0.5)).add(V(0, 0.08, 0)); grab = 0.6; }
      else { stalk.P[0].copy(nb); stalk.P[1].copy(nb).addScaledVector(cdn, 0.12); stalk.P[2].copy(nb).addScaledVector(cdn, 0.25); }
      stalk.side.copy(x);
      crown.set(stalk.P[2], cdn, st === 'peek' ? V(0, 0, 1) : f, (i) => grab + 0.18 * Math.sin(t * 1.3 + i * 0.9), 0.24, 1);
      // an arm that grows from the left ribs
      const r0 = mixv(p.pelvis, p.chest, 0.62).addScaledVector(x, -0.13).addScaledVector(f, 0.06), re = ik(r0, ribT, 0.3, 0.3, V(-0.6, -1, 0));
      rib.P[0].copy(r0).addScaledVector(x, 0.05); rib.P[1].copy(mixv(r0, re, 0.5)); rib.P[2].copy(re); rib.P[3].copy(mixv(re, ribT, 0.5)); rib.P[4].copy(ribT); rib.side.copy(x);
      ribHand.set(ribT, st === 'peek' ? V(-1, 0.1, 0.3) : ribT.clone().sub(re), st === 'peek' ? V(0, 0, 1) : V(0.2, -1, 0.2), st === 'peek' ? 0.6 : ribCurl, 0.16, -1);
      return p.pelvis;
    };
  },
};

// 7. LE MANI: eight arms with one elbow too many. The body is only what they carry.
DEFS.mani = {
  fps: 10,
  build({ sk, at, door, room, target }) {
    const b = makeBody(sk, at, { skin: '#bcb6a8', top: '#7f8288', bottom: '#7f8288', topTo: 1.1, arms: false, trouser: 0, feet: 'bare', legK: 0.78, shW: 0.15, chestW: 0.15, waistW: 0.12, pelvisW: 0.15,
      neckN: 4, neckR: 0.04, face: { eyes: 'hollow', mouth: 'line', gaunt: true, hair: { style: 'long', color: '#14100e' } }, hairLong: { n: 7, len: 0.42, w: 0.05, arc: [-2.0, 2.0] } });
    const c = b.c, SK = b.SK, N = 8;
    const rArm = at.rect(20, 64, paintPart({ skin: SK, cloth: b.TOP, to: 0.08, fray: true, seed: 9, dirtFrom: 0.75 }));
    const skirt = sk.tube({ n: 3, sub: 3, cols: 12, rect: at.rect(48, 32, paintPart({ skin: SK, cloth: b.TOP, to: 1, fray: true, seed: 8 })), R: [[0.15, 0.11], [0.17, 0.13], [0.18, 0.14]], capA: false, capB: false });
    const arms = Array.from({ length: N }, () => ({ tube: sk.tube({ n: 7, sub: 2, cols: 7, tension: 0.22, rect: rArm, R: [0.04, 0.034, 0.028, 0.03, 0.025, 0.026, 0.02], capB: false }), hand: makeHand(sk, b.rSkin, b.rFinger, { k: 1.05, fl: 1.55, cols: 4, sub: 1 }) }));
    // where each hand holds the frame: [side (-1, +1, 0 = lintel), height or x]
    const GRIP = [[-1, 1.78], [1, 1.86], [-1, 1.18], [1, 1.3], [-1, 0.55], [1, 0.7], [0, -0.27], [0, 0.3]];
    return ({ t, ts, st }) => {
      const corridor = st === 'approach', hw = corridor ? room.hw : door.hw, hh = corridor ? room.h : door.h, fz = corridor ? 0.35 : door.z;
      const p = b.stand(t), sw = sn(t * 0.22);
      let py = 1.02 + 0.03 * sw, pz = corridor ? 0 : door.z - 0.42, px = sw * 0.04, fw = 0.12, look = 0, k = 0;
      if (st === 'approach') { py += 0.05 * Math.sin(t * 6); px = 0.08 * Math.sin(t * 3); fw = 0.3; }
      if (st === 'reveal') look = ts < 0.3 ? 0 : Math.min(1, Math.floor((ts - 0.3) * 10) / 3);
      if (st === 'lunge') { k = ts < 0.12 ? -0.3 * ts / 0.12 : snap((ts - 0.12) / 0.28); pz += 0.75 * k; py -= 0.14 * clamp(k); fw = 0.12 + 0.5 * clamp(k); look = clamp(k * 2); }
      if (st === 'peek') { px = door.hw + 0.55; pz = door.z - 0.45; }
      p.pelvis.set(px, py, pz); lean(p, c, fw, -sw * 0.05);
      p.foot = [V(px - 0.07, py - 0.82, pz - 0.05 - fw * 0.3), V(px + 0.08, py - 0.8, pz + 0.02 - fw * 0.3)]; p.toe = [V(-0.1, -1, 0.25), V(0.1, -1, 0.3)]; p.footUp = [V(0, 0.3, 1), V(0, 0.3, 1)];
      p.headFwd = mixv(V(sw * 0.1, -0.85, 0.5), V(0, -0.05, 1), look); p.headUp = mixv(V(0, 0.6, 0.8), V(sw * 0.05, 1, 0), look);
      p.headPos = p.chest.clone().add(mixv(V(0, 0.16, 0.12), V(0, 0.24, 0.05), look)); p.breath = Math.sin(t * 0.6);
      const o = b.apply(p);
      skirt.P[0].copy(p.pelvis).add(V(0, 0.03, 0)); skirt.P[1].copy(p.pelvis).add(V(0, -0.2, -fw * 0.05)); skirt.P[2].copy(p.pelvis).add(V(sw * 0.02, -0.4, -fw * 0.12)); skirt.side.copy(o.x).negate();
      arms.forEach((a, i) => {
        const [sd, q] = GRIP[i], root = p.chest.clone().add(V((i % 2 ? 1 : -1) * (0.05 + 0.02 * (i >> 1)), -0.02 - 0.07 * (i >> 1), -0.09));
        // one hand at a time lets go and takes a new hold
        const cyc = t * (corridor ? 2.6 : 0.8) + i * 0.618 * 8, ph = fract(cyc / 8 * (corridor ? 4 : 1) + i * 0.37), moving = st !== 'reveal' && ph < (corridor ? 0.3 : 0.12), jit = h1(Math.floor(cyc / 8 + i * 0.37) + i * 7.7) - 0.5;
        let W, D, Nn, curl = 0.72, lift = moving ? 0.1 : 0;
        if (st === 'peek') {              // every hand comes round the same jamb, one after the other
          const kk = ss(i * 0.28, i * 0.28 + 0.3, ts), y = 0.32 + i * 0.235 + jit * 0.05;
          if (i < 6) { W = V(door.hw + 0.2 - 0.17 * kk, y, door.z - 0.02); D = V(-1, 0.15 * (i % 2 ? 1 : -1), 0.28); Nn = V(0, 0, 1); }
          else { W = V(door.hw - 0.08 - (i - 6) * 0.2, door.h + 0.2 - 0.17 * kk, door.z - 0.02); D = V(0.1, -1, 0.28); Nn = V(0, 0, 1); }
          curl = 0.55 + 0.25 * kk; lift = 0;
        } else if (sd === 0) { W = V(q + jit * 0.1, hh + 0.03 - lift, fz - 0.02 + (corridor ? jit * 0.5 : 0)); D = V(0, corridor ? 0.2 : -1, corridor ? 1 : 0.28); Nn = corridor ? V(0, 1, 0) : V(0, 0, 1); }
        else { W = V(sd * (hw + 0.03 - lift), q * (corridor ? 1.15 : 1) + jit * 0.12, fz - 0.02 + (corridor ? jit * 0.6 + (i % 4) * 0.12 : 0)); D = V(corridor ? 0 : -sd, 0.12, corridor ? 1 : 0.28); Nn = corridor ? V(sd, 0, 0) : V(0, 0, 1); }
        if (corridor) curl = 0.15;
        if (st === 'lunge' && i >= 2 && i < 6) {      // four arms let go and come for you
          const kk = clamp(k), tgt = target.clone().add(V((i % 2 ? 1 : -1) * (0.22 + 0.16 * (i >> 2)), (i < 4 ? 0.16 : -0.3), -0.25));
          W.lerp(tgt, kk); if (kk > 0.3) { D = V((i % 2 ? -1 : 1) * 0.25, i < 4 ? -0.2 : 0.4, 1); Nn = V(i % 2 ? -1 : 1, 0, 0.3); curl = 0.12; }
        }
        if (st === 'reveal' && look > 0.5) curl = 0.45;
        const d = W.clone().sub(root), perp = nrm(V(-d.y, d.x, 0)), back = V(0, 0.12, -1), L = d.length(), T = a.tube;
        const e1 = mixv(root, W, 0.36).addScaledVector(back, 0.1 + 0.22 * clamp(1.2 - L)).addScaledVector(perp, 0.13 * (i % 2 ? 1 : -1));
        const e2 = mixv(root, W, 0.74).addScaledVector(back, 0.05 + 0.1 * clamp(1.2 - L)).addScaledVector(perp, -0.1 * (i % 2 ? 1 : -1));
        T.P[0].copy(root); T.P[1].copy(mixv(root, e1, 0.5)); T.P[2].copy(e1); T.P[3].copy(mixv(e1, e2, 0.5)); T.P[4].copy(e2); T.P[5].copy(mixv(e2, W, 0.5)); T.P[6].copy(W);
        T.side.copy(V(0, 0, 1));
        a.hand.set(W, D, Nn, moving ? 0.2 : (f) => curl + 0.06 * sn(t + f + i), moving ? 0.25 : 0.12, i % 2 ? 1 : -1);
      });
      return p.pelvis;
    };
  },
};

// 8. LO STIRATO: seven cervical vertebrae, a metre and a half of neck.
DEFS.stirato = {
  fps: 10,
  build({ sk, at, door, target }) {
    const b0 = { skin: '#c1b9aa', top: '#55616a', bottom: '#24252b', shirt: '#a7a596', tie: '#4a1d22', buttons: true, neckN: 10, neckR: 0.038, fl: 1.1,
      face: { eyes: 'pin', mouth: 'line', hair: { style: 'parted', color: '#2b2019' } } };
    const SK = ramp(b0.skin);
    b0.neckRect = at.rect(16, 96, (put, w, h) => { paintPart({ skin: SK, seed: 6 })(put, w, h);
      for (let y = 5; y < h; y += 8) for (let x = 0; x < w; x++) { const fr = Math.abs((x + 0.5) / w - 0.5); if (fr < 0.3) put(x, y + (x % 2), SK[1]); if (fr < 0.14) put(x, y + 1, SK[0]); } });   // vertebrae and tendons pressing against the skin
    const b = makeBody(sk, at, b0), c = b.c;
    return ({ t, ts, st }) => {
      const p = b.stand(t), w = sn(t * 0.2) * 0.03;
      p.pelvis.x += w; lean(p, c, 0.08, -w); p.breath = Math.sin(t * 0.9);
      // idle: the neck pours forward off the shoulders and the head hangs at knee height, upright, swinging
      const sw = Math.sin(t * 0.9) * 0.16, tw = twitch(t, 17, 1.2, 0.85);
      let hp = V(0.02 + sw, 0.6 + 0.03 * Math.abs(sw) * 6, 0.44), hf = V(-sw * 0.8 + tw * 0.5, 0.28, 1), hu = V(sw * 1.3, 1, -0.1), dA = V(0, 0.3, 0.3), into = V(-sw * 0.5, 1, 0.25), arrive = 0.42;
      if (st === 'approach') { b.walk(p, t * 4.8, 0.16, 0.05); hp = V(0.12 * Math.sin(t * 0.7), 0.42, 0.95); hf = V(0, 0.35, 1); hu = V(0.1, 1, -0.2); dA = V(0, 0.1, 0.5); into = V(0, 0.45, 1); arrive = 0.5; }
      else if (st === 'reveal') { const k = ts < 0.3 ? 0 : Math.min(1, Math.floor((ts - 0.3) * 10) / 12), e = k * k * (3 - 2 * k);
        hp = V(0.02 + 0.2 * Math.sin(e * 5), lerp(0.6, 1.86, e), lerp(0.44, 0.5, e)); hf = V(0, lerp(0.28, -0.2, e), 1); hu = V(0.3 * Math.sin(e * 5 + 1), 1, 0); dA = V(0.25 * e, 0.16 + 0.3 * e, 0.36); into = V(-0.3 * e, 1, 0.2); arrive = 0.42; }
      else if (st === 'lunge') { const k = ts < 0.14 ? -0.3 * ts / 0.14 : snap((ts - 0.14) / 0.22), kk = clamp(k);
        hp = mixv(V(0.02, 0.6 - 0.1 * Math.min(0, k) * -3, 0.44 + 0.3 * Math.min(0, k)), target.clone().add(V(0, 0.0, -0.36)), kk); hf = V(0, lerp(0.28, 0, kk), 1); hu = V(0.5 * kk, 1, 0);
        dA = V(0, 0.16, 0.36 + 0.3 * kk); into = V(0, lerp(1, 0.25, kk), lerp(0.25, 1, kk)); arrive = lerp(0.42, 0.3, kk); lean(p, c, 0.08 + 0.25 * kk); }
      else if (st === 'peek') { const k = ss(0.2, 2.0, ts), X = door.hw;
        p.pelvis.set(X + 0.5, p.pelvis.y, door.z - 0.32); lean(p, c, 0.02, -0.12); p.foot[0].set(X + 0.4, c.ankleH, door.z - 0.32); p.foot[1].set(X + 0.6, c.ankleH, door.z - 0.32);
        p.hand[0].set(X + 0.3, 0.88, door.z - 0.3); p.hand[1].set(X + 0.72, 0.88, door.z - 0.3);
        hp = V(lerp(X + 0.12, -0.14, k) + 0.015 * tw, 1.42 + 0.05 * Math.sin(k * 6), door.z + 0.1); hf = V(-0.25 + 0.25 * k, 0, 1); hu = V(-0.75, 0.66, 0); dA = V(-0.18, 0.12, 0.12); into = V(-1, 0.15, 0.1); arrive = 0.25 + 0.2 * k; }
      p.headPos = hp; p.headFwd = hf; p.headUp = hu;
      const nb = p.chest.clone().add(V(0, 0.04, 0.01)), H = nrm(hu), F = nrm(hf);
      p.neck = curve(10, nb, dA, hp.clone().addScaledVector(H, -0.06).addScaledVector(F, -0.03), nrm(into).multiplyScalar(arrive));
      b.apply(p);
      return p.pelvis;
    };
  },
};

// 9. QUELLO SUL SOFFITTO: gravity is for the hair only.
DEFS.soffitto = {
  fps: 8,
  build({ sk, at, room, target }) {
    const b = makeBody(sk, at, { skin: '#b5b0a3', top: '#3f4a44', bottom: '#2a2b2e', pattern: 'knit', sleeve: 0.8, trouser: 0.85, feet: 'bare', upArm: 0.4, foreArm: 0.38, armK: 0.8, legK: 0.82, thigh: 0.5, shin: 0.5,
      neckN: 5, neckR: 0.04, fl: 1.7, handK: 1.1, face: { eyes: 'hollow', mouth: 'line', gaunt: true, hair: { style: 'long', color: '#120f0d' } }, hairLong: { n: 7, len: 0.7, w: 0.05, arc: [-3.0, 3.0] } });
    const c = b.c;
    return ({ t, ts, st }) => {
      const Hc = room.h, p = b.stand(t), tw = twitch(t, 21, 1.2, 0.84), br = Math.sin(t * 0.45);
      p.pelvis.set(0, Hc - 0.2, -0.45); p.chest.set(0, Hc - 0.22, 0.05); p.front = V(0, 1, 0); p.arch = -0.03; p.breath = br;
      // index 0 is the creature's own left, which is +x here because it faces the ceiling
      p.hand = [V(0.56, Hc - 0.03, 0.42), V(-0.56, Hc - 0.03, 0.42)]; p.handDir = [V(0.8, 0.1, 0.6), V(-0.8, 0.1, 0.6)]; p.palm = [V(0, 1, 0), V(0, 1, 0)]; p.thumb = [1, -1];
      p.pole = [V(0.4, -1, 0), V(-0.4, -1, 0)]; p.curl = [0.12, 0.12]; p.spread = [0.24, 0.24];
      p.foot = [V(0.5, Hc - c.ankleH, -1.02), V(-0.5, Hc - c.ankleH, -1.02)]; p.toe = [V(0.7, 0, -0.7), V(-0.7, 0, -0.7)]; p.footUp = [V(0, -1, 0), V(0, -1, 0)]; p.knee = [V(0.8, -1, 0.1), V(-0.8, -1, 0.1)];
      let hp = V(sn(t * 0.25) * 0.03 + tw * 0.02, Hc - 0.5, 0.36), hu = V(Math.sin(t * 0.35) * 0.08, -1, 0.1), hf = V(0, 0.12, 1), hairLen = 1;
      const crawl = (rate, amp) => { const ph = Math.floor(t * rate);
        for (let i = 0; i < 2; i++) { const up = (ph + i) % 2 === 0; p.hand[i].y -= up ? amp : 0; p.hand[i].z += up ? 0.14 : -0.06; p.foot[1 - i].y -= up ? amp : 0; p.foot[1 - i].z += up ? 0.14 : -0.06; }
        p.chest.x += ((ph % 2) - 0.5) * 0.08; p.pelvis.x -= ((ph % 2) - 0.5) * 0.06; };
      if (st === 'approach') crawl(3.5, 0.1);
      else if (st === 'reveal') { const k = ts < 0.4 ? 0 : Math.min(1, Math.floor((ts - 0.4) * 8) / 8); hp.y -= 0.42 * k; hp.z += 0.12 * k; hf = V(0, lerp(0.12, 0.3, k), 1); }
      else if (st === 'lunge') { const k = ts < 0.1 ? 0 : snap((ts - 0.1) / 0.3), kk = clamp(k);
        // it lets go with its hands and swings down from its feet
        p.pelvis.lerp(V(0, Hc - 0.5, -0.1), kk); p.chest.lerp(V(0, Hc - 0.86, 0.26), kk); p.front.lerp(V(0, 0.5, 1), kk).normalize(); p.arch = lerp(-0.03, 0.05, kk);
        p.foot[0].z = p.foot[1].z = lerp(-1.02, -0.5, kk); p.foot[0].x = 0.3; p.foot[1].x = -0.3;
        hp = mixv(hp, target.clone().add(V(0, 0.07, -0.42)), kk); hu = V(0, -1, 0.15); hf = V(0, 0.05, 1); hairLen = 0.55;
        for (let i = 0; i < 2; i++) { const sg = i ? -1 : 1; p.hand[i].lerp(target.clone().add(V(sg * 0.32, -0.1, -0.25)), kk); if (kk > 0.3) { p.handDir[i] = V(-sg * 0.2, -0.35, 1); p.palm[i] = V(-sg, 0, 0.3); p.spread[i] = 0.3; p.pole[i] = V(sg, 0.3, -0.4); } } }
      p.headPos = hp; p.headUp = hu; p.headFwd = hf; p.hairLen = hairLen;
      const nb = p.chest.clone().add(V(0, -0.02, 0.05));
      p.neck = curve(5, nb, V(0, -0.03, 0.12), hp.clone().addScaledVector(nrm(hu), -0.075), nrm(hu).multiplyScalar(0.12));
      b.apply(p);
      return V(0, 0, -0.2);
    };
  },
};

// 10. SOTTO IL LENZUOLO: you never see it. You see what pushes the sheet from inside.
DEFS.lenzuolo = {
  fps: 8,
  build({ sk, at, door, target }) {
    const ROWS = 30, COLS = 32, SH = ramp('#8b887d'), SK = ramp('#b9b2a2');
    const rSheet = at.rect(128, 128, (put, w, h) => {
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const u = (x + 0.5) / w, fy = (y + 0.5) / h, front = 0.5 + 0.5 * Math.cos((u - 0.5) * TAU), fold = Math.sin(7 * u * TAU + 1.3 + 2 * Math.sin(3 * u * TAU));
        let v = 0.42 + 0.42 * front + (vn2(x * 0.11, y * 0.09) - 0.5) * 0.2 - ss(0.25, 1, fy) * (fold < -0.2 ? 0.26 : fold < 0.3 ? 0.08 : 0);
        if (x % 12 < 2 && y % 2) v -= 0.1;                                    // faded ticking stripes
        if (vn2(x * 0.06 + 3, y * 0.05) > 0.72) v -= 0.08;                    // damp
        if (fy > 0.9) v -= (fy - 0.9) * 3.2;                                   // dirty hem
        const ax = Math.abs(u - 0.5), sm = (ax / 0.022) ** 2 + ((fy - 0.16) / 0.024) ** 2;
        if (sm < 1) v -= 0.5 * (1 - sm * 0.5);                                 // wet where the mouth pulls the cloth in
        put(x, y, pick(SH, v, x, y, 0.55));
      }
    });
    const blobs = [], dents = [];
    let top = 1.86, leanF = 0, cx = 0, hem = 0.13;
    const vrow = Array.from({ length: ROWS }, (_, i) => Math.min(1, i / (ROWS - 2)));
    const rad = new Float32Array(ROWS * COLS), tmp = new Float32Array(ROWS * COLS), ys = new Float32Array(ROWS);
    sk.grid({ rows: ROWS, cols: COLS, rect: rSheet, vrow, write(buf) {
      for (let i = 0; i < ROWS; i++) {
        const k = Math.min(1, i / (ROWS - 2)), y = i === ROWS - 1 ? hem + 0.03 : top + 0.012 - (top + 0.012 - hem) * (k * (0.55 + 0.45 * k)); ys[i] = y;
        for (let j = 0; j < COLS; j++) {
          const ph = TAU * j / COLS, dx = Math.sin(ph), dz = -Math.cos(ph); let r = 0.004;
          for (const b of blobs) { const dy = y - b.y; if (dy >= b.r) continue; const e = b.x * dx + b.z * dz + (dy > 0 ? Math.sqrt(b.r * b.r - dy * dy) : b.r + -dy * (b.f ?? 0.045)); if (e > r) r = e; }
          rad[i * COLS + j] = r;
        }
      }
      for (let pass = 0; pass < 1; pass++) {            // cloth does not follow every bump: relax the surface
        for (let i = 0; i < ROWS; i++) for (let j = 0; j < COLS; j++) { const a = rad[i * COLS + (j + 1) % COLS], b = rad[i * COLS + (j + COLS - 1) % COLS], c = rad[Math.max(i - 1, 0) * COLS + j], d = rad[Math.min(i + 1, ROWS - 1) * COLS + j], m = rad[i * COLS + j];
          tmp[i * COLS + j] = Math.max(m * 0.97, (a + b + c + d + m * 2) / 6); }
        rad.set(tmp);
      }
      for (let i = 0; i < ROWS; i++) for (let j = 0; j <= COLS; j++) {
        const jj = j % COLS, ph = TAU * jj / COLS, dx = Math.sin(ph), dz = -Math.cos(ph), y = ys[i], fold = ss(top - 0.5, hem, y);
        let r = rad[i * COLS + jj] * (1 + fold * 0.085 * Math.sin(7 * ph + 1.3 + 2 * Math.sin(3 * ph))) + 0.035 * fold * fold;
        for (const d of dents) { let da = ph - d.a; da = Math.atan2(Math.sin(da), Math.cos(da)); r -= d.d * gauss(da, 0, d.w) * gauss(y, d.y, d.h); }
        if (i === ROWS - 1) r *= 0.5; if (i === 0) r = 0.003;
        const o = (i * (COLS + 1) + j) * 3;
        buf[o] = cx + dx * r; buf[o + 1] = y * Math.cos(leanF) ; buf[o + 2] = dz * r + y * Math.sin(leanF);
      }
    } });
    // what shows under the hem: three bare feet, and later an arm
    const rLeg = at.rect(16, 32, paintPart({ skin: SK, seed: 2, dirtFrom: 0.4 }));
    const feet = [0, 1, 2].map(() => sk.tube({ n: 4, sub: 2, cols: 8, rect: rLeg, R: [[0.03, 0.03], [0.038, 0.046], [0.047, 0.027], [0.036, 0.016]], cap: 0.7 }));
    const shins = [0, 1, 2].map(() => sk.tube({ n: 3, sub: 2, cols: 8, rect: rLeg, R: [0.06, 0.05, 0.034], capA: false, capB: false }));
    const rSkin = at.rect(24, 32, paintPart({ skin: SK, seed: 1 })), rFinger = at.rect(8, 16, (put, w, h) => { for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) put(x, y, pick(SK, 0.55 - (y % 5 === 4 ? 0.2 : 0), x, y)); });
    const rArm = at.rect(20, 64, paintPart({ skin: SK, seed: 7, dirtFrom: 0.6 }));
    const arms = [0, 1, 2, 3].map(() => ({ tube: sk.tube({ n: 5, sub: 3, cols: 8, tension: 0.25, rect: rArm, R: [0.04, 0.036, 0.03, 0.03, 0.023], capB: false }), hand: makeHand(sk, rSkin, rFinger, { k: 1.1, fl: 1.7 }) }));
    const setFoot = (F, x, z, yaw, y = 0) => { const toe = V(Math.sin(yaw), 0, Math.cos(yaw)), an = V(x, 0.075 + y, z);
      F.P[0].copy(an).addScaledVector(toe, -0.065).add(V(0, -0.045, 0)); F.P[1].copy(an).addScaledVector(toe, 0.02).add(V(0, -0.025, 0)); F.P[2].copy(an).addScaledVector(toe, 0.125).add(V(0, -0.045, 0)); F.P[3].copy(an).addScaledVector(toe, 0.2).add(V(0, -0.055, 0)); F.side.copy(toe.clone().cross(UP));
      const S = shins[feet.indexOf(F)]; S.P[2].copy(an); S.P[1].copy(an).add(V(-toe.x * 0.02, 0.32, -toe.z * 0.02)); S.P[0].copy(an).add(V(-toe.x * 0.08 - (x - cx) * 0.4, 0.78, -toe.z * 0.08 - z * 0.6)); S.side.set(-1, 0, 0); };
    return ({ t, ts, st }) => {
      const br = Math.sin(t * 0.7), tw = twitch(t, 4, 1.0, 0.8);
      let grow = 0, push = 0, rise = 0.12 * sn(t * 0.2), lift = 0, duck = 0; cx = 0; leanF = 0.02;
      if (st === 'approach') { cx = Math.sin(t * 2.4) * 0.03; leanF = 0.06; lift = 0.12; }
      if (st === 'reveal') { grow = ts < 0.4 ? 0 : Math.min(1, Math.floor((ts - 0.4) * 8) / 7); rise = grow; lift = grow; }
      if (st === 'lunge') { const k = ts < 0.1 ? -0.2 * ts / 0.1 : snap((ts - 0.1) / 0.3); push = clamp(k); duck = 0.27 * push; rise = 0.3 * push; lift = 0.5 * push; }
      if (st === 'peek') { cx = lerp(door.hw + 0.45, door.hw + 0.08, ss(0.3, 1.6, ts)); rise = 0.3; }
      top = 1.86 + 0.42 * grow - duck + 0.008 * br; hem = 0.13 + 0.5 * lift;
      const hy = top - 0.115, hz = 0.04 + 0.5 * push, wander = (k, a) => sn(t * 0.35 + k * 7.7) * a;
      blobs.length = 0; dents.length = 0;
      blobs.push({ x: -0.03, y: hy, z: hz, r: 0.112, f: 0.02 });                                           // a head, where a head should be
      blobs.push({ x: -0.21, y: hy - 0.25, z: hz * 0.5, r: 0.072, f: 0.02 }, { x: 0.15, y: hy - 0.26, z: hz * 0.5, r: 0.072, f: 0.02 });
      // ...and two more heads where nothing should be, rocking slowly; they stand up when it has seen you
      blobs.push({ x: 0.27 + 0.03 * sn(t * 0.3), y: hy - 0.4 + 0.33 * rise + 0.02 * Math.sin(t * 0.8), z: 0.05, r: 0.105, f: 0.01 });
      blobs.push({ x: -0.3 + 0.03 * sn(t * 0.27 + 4), y: hy - 0.78 + 0.5 * rise + 0.02 * Math.sin(t * 0.6 + 2), z: 0.1, r: 0.1, f: 0.01 });
      // hands pressing the sheet from inside, wandering
      blobs.push({ x: -0.13 + wander(1, 0.05), y: 1.22 + wander(2, 0.1), z: 0.22 + 0.03 * tw + 0.3 * push, r: 0.052, f: 0.02 });
      blobs.push({ x: 0.1 + wander(3, 0.05), y: 0.98 + wander(4, 0.1), z: 0.22 + 0.2 * push, r: 0.052, f: 0.02 });
      blobs.push({ x: 0, y: 0.75, z: -0.02, r: 0.15, f: 0.03 });                                           // the bulk of it
      // the cloth is drawn into the mouth with every breath, and sits in the sockets
      const suck = 0.022 + 0.022 * Math.max(0, br) + 0.03 * push, ha = Math.PI + 0.3;
      dents.push({ a: ha - 0.3, y: hy + 0.018, d: suck * 0.6, w: 0.13, h: 0.026 }, { a: ha + 0.3, y: hy + 0.018, d: suck * 0.6, w: 0.13, h: 0.026 }, { a: ha, y: hy - 0.055 - 0.02 * push, d: suck * (1.3 + push), w: 0.16 + 0.08 * push, h: 0.03 + 0.025 * push });
      const sh = st === 'approach' ? Math.floor(t * 3) % 2 : 0;
      setFoot(feet[0], cx - 0.13, 0.2 + sh * 0.06, -0.2, sh * 0.02); setFoot(feet[1], cx + 0.08, 0.22 - sh * 0.04, 0.15, 0); setFoot(feet[2], cx + 0.27, 0.16, 1.3 + 0.1 * tw);
      // under the hem: more arms than one body has. Two rest on the floor; the others show when the sheet lifts
      arms.forEach((a, i) => {
        const sg = i % 2 ? 1 : -1, show = i < 2 || lift > 0.25 || st === 'peek';
        a.tube.visible = show; a.hand.show(show); if (!show) return;
        const creep = Math.max(0, twitch(t, 40 + i, 1.6, 0.78)) * 0.05;
        const a0 = V(cx + [-0.2, 0.18, -0.05, 0.3][i], 0.34 + 0.55 * lift, [0.1, 0.08, 0.14, 0.02][i] + 0.3 * push);
        let aw = V(cx + [-0.5, 0.46, -0.22, 0.4][i], 0.035, [0.4, 0.34, 0.52, 0.5][i] + creep), D = V(sg * 0.5, -0.1, 1), Nn = V(0, -1, 0), pole = V(sg * 0.8, 0.2 + 0.5 * lift, 0.35);
        if (st === 'peek' && i === 0) { const k = ss(1.2, 1.9, ts); aw = mixv(aw, V(door.hw - 0.02, 1.15, door.z - 0.02), k); if (k > 0.5) { D = V(-1, 0.1, 0.3); Nn = V(0, 0, 1); pole = V(0, -1, -0.5); } }
        if (st === 'lunge' && i >= 2) { aw = mixv(aw, target.clone().add(V(sg * 0.15, -0.22, -0.36)), push); if (push > 0.3) { D = V(-sg * 0.2, 0.8, 0.6); Nn = V(-sg, 0, 0.3); pole = V(sg, -0.5, -0.3); } }
        const ae = ik(a0, aw, 0.45, 0.45, pole), T = a.tube;
        T.P[0].copy(a0); T.P[1].copy(mixv(a0, ae, 0.5)); T.P[2].copy(ae); T.P[3].copy(mixv(ae, aw, 0.5)); T.P[4].copy(aw); T.side.set(1, 0, 0);
        a.hand.set(aw, D, Nn, (f) => (st === 'peek' && i === 0 ? 0.6 : 0.12) + 0.22 * Math.max(0, sn(t * 1.4 + f * 2 + i * 3)), 0.22, sg);
      });
      return V(cx, 0, 0);
    };
  },
};

// 11. IL TREMITO: a man standing far too still, and a head that is never in one place.
DEFS.tremito = {
  fps: 30,
  build({ sk, at, door, target, ghostSkin }) {
    const b = makeBody(sk, at, { skin: '#bfb7a8', top: '#23262b', bottom: '#1f2024', shirt: '#b3b0a3', tie: '#2a1012', neckR: 0.046, upArm: 0.31, foreArm: 0.3,
      face: { eyes: 'hollow', mouth: 'open', hair: { style: 'short', color: '#1d1714' } }, face2: { eyes: 'hollow', mouth: 'line', gaunt: true, hair: { style: 'short', color: '#1d1714' } } });
    const c = b.c, gs = ghostSkin(0.34), NG = 9, ghosts = Array.from({ length: NG }, () => gs.blob({ rect: b.rHead, shape: headShape({}), ws: 16, hs: 12 }));
    return ({ t, ts, st, raw }) => {
      const body = Math.floor(raw * 6) / 6;                  // the body itself moves on sixes
      const p = b.stand(body);
      p.shOff = [V(0, 0.035, 0), V(0, 0.035, 0)]; p.curl = [1.0, 1.0]; p.foot[0].x = -0.06; p.foot[1].x = 0.06; p.toe = [V(0, 0, 1), V(0, 0, 1)];
      for (let i = 0; i < 2; i++) { p.hand[i].x = (i ? 1 : -1) * 0.235; p.hand[i].z = 0; }
      let amp = 1, still = false, shake = 0;
      if (st === 'reveal') { still = ts >= 0.4; amp = ts < 0.4 ? 1.5 : 0; }
      else if (st === 'lunge') { const k = ts < 0.08 ? 0 : 1; amp = 1.8 * k + 1; shake = k; p.pelvis.z += 0.55 * k; lean(p, c, 0.25 * k); p.foot[1].z += 0.5 * k;
        for (let i = 0; i < 2; i++) { p.hand[i].lerp(target.clone().add(V((i ? 1 : -1) * 0.3, -0.25, -0.3)), k); if (k) { p.curl[i] = 0.1; p.spread[i] = 0.3; p.handDir[i] = V(0, 0.3, 1); p.palm[i] = V(i ? -1 : 1, 0, 0.3); } } }
      else if (st === 'peek') { const k = ss(0.3, 0.9, ts), X = door.hw; p.pelvis.set(lerp(X + 0.4, X + 0.1, k), p.pelvis.y, door.z - 0.22); lean(p, c, 0);
        p.foot[0].set(p.pelvis.x - 0.06, c.ankleH, door.z - 0.22); p.foot[1].set(p.pelvis.x + 0.06, c.ankleH, door.z - 0.22); for (let i = 0; i < 2; i++) p.hand[i].set(p.pelvis.x + (i ? 1 : -1) * 0.235, p.hand[i].y, door.z - 0.22); }
      else if (st === 'approach') amp = 1.3;                 // it does not walk: the game moves it between frames
      if (shake) { const j = (k) => (h1(raw * 91.7 + k) - 0.5) * 0.05; p.pelvis.x += j(1); p.chest.x += j(2); for (let i = 0; i < 2; i++) { p.hand[i].x += j(3 + i) * 2; p.hand[i].y += j(5 + i) * 2; } }
      p.headFwd = V(0, 0, 1); p.headUp = V(0, 1, 0); p.face2 = still;
      if (st === 'lunge' && shake) p.headPos = target.clone().add(V(0, -0.02, -0.48));
      const o = b.apply(p), H = o.head;
      b.head.visible = false; if (b.head2) b.head2.visible = still;
      // the smear: the same head in nine places at once, translucent, different every frame, widest side to side
      ghosts.forEach((g, i) => {
        g.visible = !still; if (still) return;
        const r = (k) => h1(raw * 53.1 + i * 7.3 + k) - 0.5, side = (i / (NG - 1) - 0.5) * 2, a = amp * (0.75 + 0.5 * h1(Math.floor(raw * 3) + i));
        const fw = V(side * 1.1 * a + r(1) * 0.6, r(2) * 0.5 * a, 1), up = V(side * 0.45 * a + r(3) * 0.4, 1, r(4) * 0.3);
        g.place(H.pos.clone().add(V((side * 0.1 + r(5) * 0.05) * a, r(6) * 0.05 * a - Math.abs(side) * 0.025 * a, r(7) * 0.03)), fw, up, 1 + r(8) * 0.08);
      });
      return p.pelvis;
    };
  },
};

// ------------------------------------------------------------------ public builder
let uid = 0;
// opts: { fps, scale, shadow, side (+1/-1: which jamb it peeks round), glow (hex), seed,
//         door: { hw, h, z }  half width / height of the door it uses, z = how far in front of the origin the wall is,
//         room: { hw, h }     corridor half width / ceiling height (Il Lungo, Le Mani, Quello sul Soffitto),
//         target: [x, y, z]   where the viewer's eyes are in the creature's own space when it lunges }
export function buildMonster(id, kit, opts = {}) {
  const def = DEFS[id];
  if (!def) throw new Error(`unknown monster "${id}" (have: ${Object.keys(DEFS).join(', ')})`);
  const meta = MONSTERS[id];
  const o = { fps: def.fps, scale: 1, shadow: true, side: 1, glow: 0x191919, ...opts };
  const door = { hw: 0.55, h: 2.1, z: 0.12, ...(opts.door || {}) }, room = { hw: 0.8, h: 2.6, ...(opts.room || {}) };
  const target = V(0, 1.5, 1.25); if (opts.target) target.set(...opts.target);
  const sk = createSkin(), at = makeAtlas(256);
  const ctx = { sk, at, door, room, target, opts: o, ghost: null, ghostSkin(opacity) { ctx.ghost = createSkin(); ctx.ghostOpacity = opacity; return ctx.ghost; } };
  const pose = def.build(ctx);
  const key = `monster${++uid}`, tex = at.texture();
  kit.T[key] = { low: tex, hi: tex, px: tex };
  const mat = kit.M(key, 0xffffff, { fig: true, char: true, emissive: new THREE.Color(o.glow) });
  const root = new THREE.Group(), inner = new THREE.Group();
  root.scale.setScalar(o.scale); root.add(inner); inner.add(sk.build(mat, at.size));
  const extraMats = [mat];
  if (ctx.ghost) {          // translucent copies (Il Tremito's head): same shader, hidden from the outline pass
    const gm = kit.M(key, 0xffffff, { fig: true, emissive: new THREE.Color(o.glow), transparent: true, opacity: ctx.ghostOpacity });
    const gmesh = ctx.ghost.build(gm, at.size); gmesh.userData.noND = true; gmesh.renderOrder = 3; inner.add(gmesh); extraMats.push(gm);
    if (kit.noND) kit.noND.push(gmesh); ctx.gmesh = gmesh;
  }
  let shadow = null;
  if (o.shadow && kit.T.shadow) {
    const sm = kit.M('shadow', 0x000000, { transparent: true, opacity: 0.78, fog: 0.3 });
    sm.polygonOffset = true; sm.polygonOffsetFactor = -2; sm.polygonOffsetUnits = -2; extraMats.push(sm);
    shadow = new THREE.Mesh(new THREE.PlaneGeometry(1.0, 0.8), sm); shadow.rotation.x = -Math.PI / 2; shadow.position.y = 0.006; shadow.renderOrder = 2; shadow.userData.noND = true;
    inner.add(shadow); if (kit.noND) kit.noND.push(shadow);
  }
  let state = 'idle', t0 = null, lastStep = null, dirty = true, lastT = 0;
  const api = {
    id, group: root, height: meta.altezza * o.scale, meta, states: meta.stati.slice(), target, material: mat,
    get state() { return state; },
    get stateTime() { return t0 === null ? 0 : lastT - t0; },
    // at: clock value (same units as idleState.time) at which the state begins; default = now
    setState(name, at) {
      const ok = meta.stati.includes(name);
      state = ok ? name : 'idle'; t0 = at ?? null; dirty = true;
      inner.scale.x = state === 'peek' && o.side < 0 ? -1 : 1;
      return ok;
    },
    setTarget(x, y, z) { target.set(x, y, z); dirty = true; },
    update(a) {
      const t = a && a.time != null ? a.time : performance.now() / 1000;
      lastT = t; if (t0 === null) t0 = t;
      const step = Math.floor(t * o.fps + 1e-4);
      if (step === lastStep && !dirty) return;
      lastStep = step; dirty = false;
      const ground = pose({ t: step / o.fps, ts: Math.max(0, Math.floor((t - t0) * o.fps + 1e-4) / o.fps), st: state, raw: t });
      sk.flush(); if (ctx.ghost) ctx.ghost.flush();
      if (shadow && ground) shadow.position.set(ground.x, 0.006, ground.z + 0.03);
    },
    triangles: () => sk.triangles + (ctx.ghost ? ctx.ghost.triangles : 0) + (shadow ? 2 : 0),
    dispose() {
      root.removeFromParent();
      root.traverse((m) => { if (m.geometry) m.geometry.dispose(); });
      tex.dispose(); delete kit.T[key];
      for (const m of [shadow, ctx.gmesh]) if (m && kit.noND) { const i = kit.noND.indexOf(m); if (i >= 0) kit.noND.splice(i, 1); }
      for (const m of extraMats) { m.dispose(); if (kit.mats) { const i = kit.mats.indexOf(m); if (i >= 0) kit.mats.splice(i, 1); } }
    },
  };
  api.update({ time: 0 }); t0 = null; lastStep = null;
  return api;
}
