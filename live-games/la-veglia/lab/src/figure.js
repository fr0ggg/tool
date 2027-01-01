// Parametric human figure v2: an ordinary person, optionally with exactly one wrong detail.
// Smooth anatomy (lathe/capsule limbs, sculpted head), pixel-art face and clothing textures,
// contrapposto stance with leg IK, and a layered, seeded idle so two people never move in sync.
//
//   const fig = buildFigure({ clothing: 'coat', bag: 'shoulder', hair: 'sidepart',
//                             anomalies: { wideSmile: true } }, { M, T });
//   scene.add(fig.group);            // origin at the feet, facing +z
//   fig.update(idle(t));             // every frame; only a.time is needed (falls back to the clock)
//   fig.setPose('lean');             // eased transition
//
// kit.M   = material factory from createScene() (world.M), so figures follow every style
// kit.T   = texture table from makeTextures()
// kit.noND (optional array) receives objects that must be hidden in the normal/depth pass
import * as THREE from '../vendor/three.module.js';
import { canvasTexture } from './textures.js';

export const FIGURE_DEFAULTS = {
  clothing: 'cardigan',      // 'cardigan' | 'coat' | 'hoodie' | 'shirt' | 'jacket'
  bag: null,                 // null | 'shoulder' | 'backpack'
  height: 1.72,              // metres
  skin: '#c89a7c',
  hair: 'short',             // 'short' | 'fringe' | 'sidepart' | 'long' | 'bun' | 'bald'
  hairColor: '#2a1c14',
  clothColor: null,          // null = default for the clothing type
  trouserColor: '#2a2a33',
  pose: 'stand',             // 'stand' | 'knock' | 'wave' | 'lean' | 'lookback' | 'shiver'
  shadow: true,              // blob + cast shadow decal on the floor
  shadowDir: [0, 1],         // floor direction (x, z) the cast shadow falls towards
  // ---- v2 options
  build: 'average',          // 'slim' | 'average' | 'heavy'
  age: 'adult',              // 'young' | 'adult' | 'old'
  beard: null,               // null | 'stubble' | 'beard'
  scarf: null,               // null | colour string
  cap: null,                 // null | colour string
  shirtColor: '#b9b7a8',
  shoeColor: '#17130f',
  eyeColor: '#3b2a1e',
  seed: null,                // personality seed (null = different for every figure)
  mimic: null,               // null | 'still' (barely moves, never blinks) | 'loop' (idle loops too perfectly)
  anomalies: {
    neckTilt: 0,             // radians; ~0.5 is "tilted too far"
    armLength: 1,            // 1.3 = hands hang at the knees
    extraEye: false,         // third eye in the middle of the forehead (hairline is raised to show it)
    wideSmile: false,
    noShadow: false,
    noBreath: false,         // chest and shoulders perfectly still; the rest of the idle continues
    fingers: 5,              // per hand, thumb included (6 = one too many)
  },
};

// Ready-made people for tests and close-ups (names are just labels).
export const FIGURE_PRESETS = {
  // ordinary
  normale: { clothing: 'coat', bag: 'shoulder', hair: 'sidepart', clothColor: '#4a4238', scarf: '#6a2f2a' },
  pendolare: { clothing: 'jacket', bag: 'backpack', hair: 'short', beard: 'stubble', clothColor: '#34424e', skin: '#b98a6a' },
  studente: { clothing: 'hoodie', hair: 'fringe', age: 'young', build: 'slim', cap: '#2f3a4a', clothColor: '#7a6a3a', hairColor: '#4a3320', skin: '#d6ad92', height: 1.66 },
  anziano: { clothing: 'cardigan', hair: 'bald', age: 'old', build: 'heavy', beard: 'beard', hairColor: '#9a968e', clothColor: '#5a4a3c', skin: '#c9a48c', height: 1.68 },
  vicina: { clothing: 'shirt', hair: 'bun', age: 'old', build: 'slim', hairColor: '#8c8880', clothColor: '#7d8a92', skin: '#d2aa94', scarf: '#3f5a4a', height: 1.6 },
  turista: { clothing: 'shirt', hair: 'long', clothColor: '#a9a08a', hairColor: '#3a2418', skin: '#8a5e44', bag: 'shoulder', trouserColor: '#3a3f35' },
  // one wrong detail each
  sorriso: { clothing: 'hoodie', hair: 'short', hairColor: '#5a4630', skin: '#d3a88c', clothColor: '#6b3030', anomalies: { wideSmile: true } },
  dita: { clothing: 'shirt', hair: 'long', hairColor: '#3a2418', skin: '#c79274', pose: 'wave', anomalies: { fingers: 6 } },
  occhio: { clothing: 'cardigan', hair: 'fringe', hairColor: '#6a6560', skin: '#d0a890', anomalies: { extraEye: true } },
  collo: { clothing: 'cardigan', hair: 'short', pose: 'knock', anomalies: { neckTilt: 0.52 } },
  braccia: { clothing: 'jacket', hair: 'sidepart', clothColor: '#3f4a3c', anomalies: { armLength: 1.32 } },
  senzaombra: { clothing: 'coat', hair: 'short', clothColor: '#3d3f4a', anomalies: { noShadow: true } },
  senzarespiro: { clothing: 'hoodie', hair: 'fringe', clothColor: '#4b5a52', anomalies: { noBreath: true } },
};

const CLOTH_DEFAULT = { cardigan: '#5b6a80', coat: '#4a4238', hoodie: '#55604f', shirt: '#9aa3a0', jacket: '#34424e' };
const BUILD = { slim: [0.9, 0.9], average: [1, 1], heavy: [1.17, 1.13] };   // [torso, limbs]
let uid = 0;

// ---------------------------------------------------------------- small maths
const fract = (x) => x - Math.floor(x);
const h1 = (n) => fract(Math.sin(n * 127.1 + 311.7) * 43758.5453);
const vn = (x) => { const i = Math.floor(x), f = x - i, u = f * f * (3 - 2 * f); return h1(i) * (1 - u) + h1(i + 1) * u; };
const sn = (x) => vn(x) * 2 - 1;                                    // smooth noise -1..1
const ss = (a, b, x) => { x = Math.min(1, Math.max(0, (x - a) / (b - a))); return x * x * (3 - 2 * x); };
const lerp = (a, b, k) => a + (b - a) * k;
const gauss = (x, c, w) => Math.exp(-(((x - c) / w) ** 2));
const raw = (hex) => {
  if (hex && hex.isColor) return hex.clone();
  if (Array.isArray(hex)) return new THREE.Color().setRGB(hex[0], hex[1], hex[2]);
  const n = parseInt(hex.slice(1), 16);
  return new THREE.Color().setRGB(((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255);
};
const css = (c, k = 1, tint) => {
  const f = (v, t) => Math.max(0, Math.min(255, v * 255 * k * t)) | 0;
  const t = tint || [1, 1, 1];
  return `rgb(${f(c.r, t[0])},${f(c.g, t[1])},${f(c.b, t[2])})`;
};
const dith = (x, y) => ((x + y) & 1) === 0;

// ---------------------------------------------------------------- geometry helpers
// tapered capsule hanging from the local origin down to y = -len, rounded at both ends
function capsule(rTop, rBot, len, radial = 8, mid = null) {
  const p = [[0, -len - rBot], [rBot * 0.72, -len - rBot * 0.7], [rBot, -len]];
  if (mid) p.push([mid[1], -len * mid[0]]);
  p.push([rTop, 0], [rTop * 0.72, rTop * 0.7], [0, rTop]);
  return new THREE.LatheGeometry(p.map((q) => new THREE.Vector2(q[0], q[1])), radial);
}
// front half of the mesh -> left half of the texture, back half -> right half (planar projection)
function planarUV(geo, xHalf, y0, y1) {
  const g = geo.index ? geo.toNonIndexed() : geo;
  const p = g.attributes.position, uv = g.attributes.uv;
  for (let i = 0; i < p.count; i += 3) {
    const front = (p.getZ(i) + p.getZ(i + 1) + p.getZ(i + 2)) >= 0;
    for (let k = 0; k < 3; k++) {
      const x = Math.max(-1, Math.min(1, p.getX(i + k) / xHalf)) * 0.5 + 0.5;
      const v = Math.max(0.004, Math.min(0.996, (p.getY(i + k) - y0) / (y1 - y0)));
      uv.setXY(i + k, front ? 0.004 + x * 0.492 : 0.504 + (1 - x) * 0.492, v);
    }
  }
  return g;
}

// skull with jaw, chin, eye sockets, brow and cheekbones, from a direction on the unit sphere
const HEAD = { hx: 0.078, hy: 0.118, hz: 0.096 };
function shapeHead(dx, dy, dz, inflate = 1) {
  let x = dx * HEAD.hx, y = dy * HEAD.hy, z = dz * HEAD.hz;
  if (dy < -0.12) {
    const k = ss(-0.12, -1, dy);
    x *= 1 - 0.4 * k;
    z *= dz > 0 ? 1 - 0.1 * k : 1 - 0.55 * k;
    if (dz > 0) z += 0.006 * k;
  }
  if (dz < 0 && dy > -0.3) z *= 1.07;                       // back of the skull
  x *= 1 + 0.05 * gauss(y, -0.018, 0.03);                   // cheekbones
  if (dz > 0.25) {
    z -= 0.0065 * (gauss(x, 0.033, 0.017) + gauss(x, -0.033, 0.017)) * gauss(y, 0.008, 0.013);   // sockets
    z += 0.0035 * gauss(y, 0.03, 0.009) * ss(0.075, 0.03, Math.abs(x));                          // brow ridge
    z += 0.003 * gauss(y, -0.062, 0.012) * gauss(x, 0, 0.022);                                   // lips
    z += 0.004 * gauss(y, -0.105, 0.016) * gauss(x, 0, 0.02);                                    // chin
  }
  return [x * inflate, y * inflate, z * inflate];
}
function headGeo(ws, hs, inflate, keep) {
  const g = new THREE.SphereGeometry(1, ws, hs);
  const p = g.attributes.position;
  for (let i = 0; i < p.count; i++) {
    const dx = p.getX(i), dy = p.getY(i), dz = p.getZ(i);
    let [x, y, z] = shapeHead(dx, dy, dz, inflate);
    if (keep) { const k = keep(x / inflate, y / inflate, z / inflate); x *= k; y *= k; z *= k; }
    p.setXYZ(i, x, y, z);
  }
  g.computeVertexNormals();
  return g;
}
const HEAD_X = HEAD.hx * 1.05;                 // planar half width used by the face texture
const rowOf = (y) => 64 * (1 - (y + HEAD.hy) / (2 * HEAD.hy));
const colOf = (x) => 32 + (x / HEAD_X) * 32;

// where the hair ends on the face texture: returns the first skin row for a column (front view)
function hairline(o, an, col) {
  const c = col - 32, a = Math.abs(c);
  if (o.hair === 'bald') return -1;
  let r;
  if (o.hair === 'fringe') r = 20 + ((col * 7) % 3) - a * 0.06;
  else if (o.hair === 'sidepart') r = c < -7 ? 12 + (a - 7) * 0.5 : 12 + (c + 7) * 0.36;
  else if (o.hair === 'long') r = 12 + a * 0.32;
  else if (o.hair === 'bun') r = 11 + a * 0.12;
  else r = 12 + a * 0.16 + ((col * 5) % 2);
  if (an.extraEye && a < 12) r = Math.min(r, 11);          // never hide the third eye
  if (a > (o.hair === 'long' ? 23 : 27)) r = Math.max(r, o.hair === 'long' ? 64 : 30);   // sideburns / curtains
  return r;
}
const backRow = (o) => (o.hair === 'bald' ? -1 : o.hair === 'long' ? 64 : o.hair === 'bun' ? 44 : 47);

// ---------------------------------------------------------------- pixel-art textures
// 128x64: face front in x 0..63 (crown at the top, chin at the bottom), back of the head in 64..127
function drawFace(c, o, an, mode) {
  const skin = raw(o.skin), hair = raw(o.hairColor);
  const S = css(skin), SD = css(skin, 0.82, [1, 0.96, 0.94]), SDD = css(skin, 0.62, [1, 0.92, 0.9]), SL = css(skin, 1.1);
  const LIP = css(skin, 0.78, [1.08, 0.78, 0.78]), LIPD = css(skin, 0.5, [1.1, 0.7, 0.7]);
  const HC = css(hair), HD = css(hair, 0.68), HL = css(hair, 1.25);
  const old = o.age === 'old', young = o.age === 'young';
  const R = (x, y, w, h, col) => { c.fillStyle = col; c.fillRect(x, y, w, h); };
  const D = (x, y, w, h, col, odd = 0) => { c.fillStyle = col; for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) if (((i + j) & 1) === odd) c.fillRect(i, j, 1, 1); };
  R(0, 0, 128, 64, S);
  // form shading
  R(0, 0, 6, 64, SD); R(58, 0, 6, 64, SD); D(6, 0, 4, 64, SD); D(54, 0, 4, 64, SD);
  for (let y = 40; y < 64; y++) { const inset = Math.round((y - 40) * 0.55); D(8, y, inset, 1, SD); D(56 - inset, y, inset, 1, SD); }
  D(12, 57, 40, 7, SD); R(16, 61, 32, 3, SD);
  D(24, 14, 16, 5, SL); D(15, 34, 6, 3, SL); D(43, 34, 6, 3, SL); R(30, 55, 4, 2, SL);
  if (young) { D(14, 37, 6, 3, css(skin, 0.95, [1.08, 0.82, 0.82])); D(44, 37, 6, 3, css(skin, 0.95, [1.08, 0.82, 0.82])); }
  // eye sockets
  for (const ex of [23, 41]) { D(ex - 6, 26, 12, 8, SD); R(ex - 5, 27, 10, 1, SD); }
  const eye = (ex, ey, closed, gl) => {
    if (!closed) {
      R(ex - 4, ey - 1, 8, 3, '#e2dbcb'); R(ex - 4, ey - 1, 1, 1, SD); R(ex + 3, ey - 1, 1, 1, SD); R(ex - 4, ey + 1, 1, 1, SD); R(ex + 3, ey + 1, 1, 1, SD);
      R(ex - 2 + gl, ey - 1, 3, 3, css(raw(o.eyeColor))); R(ex - 1 + gl, ey - 1, 1, 2, '#0d0907'); R(ex - 2 + gl, ey - 1, 1, 1, '#f3efe4');
      R(ex - 4, ey - 2, 8, 1, '#1e1512');            // lash line / upper lid
      R(ex - 3, ey + 2, 6, 1, SD);
    } else {
      R(ex - 4, ey - 1, 8, 2, SD); R(ex - 4, ey + 1, 8, 1, '#2a1d18');
    }
    if (!young) R(ex - 3, ey + 4, 5, 1, old ? SDD : SD);      // tired under-eye
  };
  const gl = mode === 'l' ? -1 : mode === 'r' ? 1 : 0;
  eye(23, 30, mode === 'b', gl); eye(41, 30, mode === 'b', gl);
  // brows
  const BR = o.hair === 'bald' && !old ? SDD : HD;
  R(18, 24, 9, 1, BR); R(19, 25, 7, 1, BR); R(37, 24, 9, 1, BR); R(38, 25, 7, 1, BR); R(18, 25, 1, 1, BR); R(45, 25, 1, 1, BR);
  // nose (a small mesh sits on top): side shadows, nostrils, shadow underneath
  D(35, 32, 2, 7, SD); R(29, 40, 2, 1, SDD); R(33, 40, 2, 1, SDD); D(29, 41, 6, 1, SD);
  // mouth
  if (an.wideSmile) {
    const pts = [];
    for (let x = 9; x <= 55; x++) { const k = Math.abs(x - 32) / 23; pts.push([x, Math.round(49 - k * k * k * 11)]); }
    for (const [x, y] of pts) R(x, y, 1, 1, '#3a1416');
    for (const [x, y] of pts) if (Math.abs(x - 32) < 19) { R(x, y + 1, 1, 3, '#e4dccb'); R(x, y + 4, 1, 1, '#3a1416'); if (x % 3 === 0) R(x, y + 1, 1, 3, '#b3aa96'); }
    R(8, 37, 1, 3, SDD); R(56, 37, 1, 3, SDD);
  } else {
    R(27, 46, 10, 1, LIP); R(29, 45, 2, 1, LIP); R(33, 45, 2, 1, LIP);
    R(26, 47, 12, 1, LIPD); R(25, 46, 1, 1, SD); R(38, 46, 1, 1, SD);
    R(28, 48, 8, 2, LIP); R(30, 48, 3, 1, css(skin, 0.95, [1.1, 0.86, 0.86])); D(28, 51, 8, 1, SD);
  }
  if (old) { R(22, 15, 20, 1, SD); R(24, 18, 16, 1, SD); for (let i = 0; i < 6; i++) { R(25 - (i >> 1), 40 + i, 1, 1, SD); R(38 + (i >> 1), 40 + i, 1, 1, SD); } R(13, 30, 2, 1, SD); R(49, 30, 2, 1, SD); R(20, 36, 6, 1, SD); R(38, 36, 6, 1, SD); }
  // beard
  if (o.beard) {
    for (let y = 40; y < 64; y++) for (let x = 6; x < 58; x++) {
      const lips = !an.wideSmile && y >= 45 && y <= 50 && x >= 26 && x <= 37;
      const onJaw = y > 50 || Math.abs(x - 32) > 13 || (y >= 42 && y <= 44 && Math.abs(x - 32) < 9);
      if (lips || !onJaw || (an.wideSmile && y < 56 && Math.abs(x - 32) < 24)) continue;
      if (o.beard === 'beard') R(x, y, 1, 1, (x * 3 + y) % 5 === 0 ? HD : HC);
      else if (dith(x, y)) R(x, y, 1, 1, css(hair, 1, [1, 1, 1]).replace('rgb', 'rgba').replace(')', ',0.55)'));
    }
  }
  if (an.extraEye) { D(26, 14, 12, 7, SD); eye(32, 18, false, 0); }   // never blinks, never glances
  // hair painted under the hair mesh so no scalp shows through
  if (o.hair !== 'bald') {
    for (let x = 0; x < 64; x++) {
      const r = Math.round(hairline(o, an, x));
      R(x, 0, 1, Math.min(64, r), HC);
      if (x % 3 === 0) R(x, Math.max(0, r - 6 - (x * 5) % 4), 1, 4, HD);
      if (x % 7 === 2) R(x, Math.max(0, r - 9), 1, 3, HL);
    }
    if (o.hair === 'sidepart') R(24, 0, 1, 11, HD);
    const br = backRow(o);
    R(64, 0, 64, br, HC);
    for (let x = 64; x < 128; x += 3) R(x, 3 + (x * 5) % 11, 1, br - 12 - (x * 3) % 9, HD);
    for (let x = 66; x < 128; x += 7) R(x, 6 + (x * 3) % 9, 1, 8, HL);
    if (br < 64) D(64, br, 64, 2, HC);
  } else {
    D(0, 0, 64, 6, SL); D(64, 0, 64, 30, SD); if (old) { D(0, 22, 7, 14, HC); D(57, 22, 7, 14, HC); D(64, 24, 64, 18, HC); }
  }
}

// 128x64 clothing texture for the torso: front in x 0..63, back in 64..127; row 0 = neck, row 63 = hips
function drawTorso(c, o, rnd) {
  const C = raw(o.clothColor || CLOTH_DEFAULT[o.clothing] || '#5b6a80');
  const B = css(C), BD = css(C, 0.78), BDD = css(C, 0.56), BL = css(C, 1.16);
  const SH = css(raw(o.shirtColor)), SHD = css(raw(o.shirtColor), 0.78), SK = css(raw(o.skin), 0.92), SKD = css(raw(o.skin), 0.72);
  const INK = '#15110f';
  const R = (x, y, w, h, col) => { c.fillStyle = col; c.fillRect(x, y, w, h); };
  const D = (x, y, w, h, col, odd = 0) => { c.fillStyle = col; for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) if (((i + j) & 1) === odd) c.fillRect(i, j, 1, 1); };
  const line = (x0, y0, x1, y1, col) => { const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)); for (let i = 0; i <= n; i++) R(Math.round(x0 + (x1 - x0) * i / n), Math.round(y0 + (y1 - y0) * i / n), 1, 1, col); };
  R(0, 0, 128, 64, B);
  const knit = o.clothing === 'cardigan' || o.clothing === 'hoodie';
  for (let y = 0; y < 64; y++) for (let x = 0; x < 128; x++) {
    if (knit ? ((x % 4 === 0 && y % 2 === 0) || (x % 4 === 2 && y % 2 === 1)) : ((x * 7 + y * 13) % 11 === 0)) R(x, y, 1, 1, BD);
  }
  for (const ox of [0, 64]) {
    // form: darker flanks, lit chest, shadow under the chest, creases at the armpits and waist
    R(ox, 10, 3, 54, BD); R(ox + 61, 10, 3, 54, BD); D(ox + 3, 10, 4, 54, BD); D(ox + 57, 10, 4, 54, BD);
    if (!ox) { D(20, 15, 24, 8, BL); D(14, 27, 36, 2, BD); }
    line(ox + 5, 14, ox + 13, 24, BDD); line(ox + 58, 14, ox + 50, 24, BDD); line(ox + 7, 13, ox + 12, 19, BD); line(ox + 56, 13, ox + 51, 19, BD);
    for (let i = 0; i < 6; i++) { const x = ox + 6 + (rnd() * 44 | 0), y = 34 + (rnd() * 18 | 0), w = 5 + (rnd() * 9 | 0); line(x, y, x + w, y + (rnd() < 0.5 ? 1 : -1), BD); if (i % 2) line(x + 1, y + 1, x + w - 1, y + 1, BL); }
    for (let i = 0; i < 3; i++) { const x = ox + 12 + (rnd() * 40 | 0); line(x, 30 + (rnd() * 6 | 0), x + (rnd() * 3 | 0) - 1, 56, BD); }
  }
  const neckV = (w, d, col) => { for (let y = 0; y < d; y++) { const hw = Math.round(w * (1 - y / d)); R(32 - hw, y, hw * 2, 1, col); } };
  const buttons = (x, y0, y1, step, col = INK) => { for (let y = y0; y <= y1; y += step) { R(x, y, 2, 2, col); } };
  if (o.clothing === 'shirt') {
    neckV(7, 9, SK); R(31, 9, 2, 50, BD); R(30, 9, 1, 50, BL); buttons(31, 13, 56, 8, BDD);
    for (let y = 0; y < 9; y++) { R(32 - 9 + (y >> 1), y, 3, 1, BL); R(32 + 6 - (y >> 1), y, 3, 1, BL); R(32 - 10 + (y >> 1), y, 1, 1, BDD); R(32 + 9 - (y >> 1), y, 1, 1, BDD); }
    R(41, 19, 9, 1, BDD); R(41, 19, 1, 9, BDD); R(49, 19, 1, 9, BDD); R(41, 27, 9, 1, BDD);
    R(0, 60, 64, 1, BDD); R(64, 60, 64, 1, BDD);
  } else if (o.clothing === 'cardigan') {
    for (let y = 0; y < 36; y++) { const hw = Math.round(9 * (1 - y / 36)) + 1; R(32 - hw, y, hw * 2, 1, y % 9 === 8 ? SHD : SH); R(32 - hw - 2, y, 2, 1, BL); R(32 + hw, y, 2, 1, BL); R(32 - hw - 3, y, 1, 1, BDD); R(32 + hw + 2, y, 1, 1, BDD); }
    neckV(5, 6, SK); R(31, 6, 1, 28, SHD);
    R(31, 36, 3, 22, BL); R(34, 36, 1, 22, BDD); buttons(32, 38, 56, 6);
    for (let x = 0; x < 128; x++) R(x, 58, 1, 6, x % 2 ? BD : B); R(0, 57, 128, 1, BDD);
    R(9, 44, 12, 1, BDD); R(43, 44, 12, 1, BDD);
  } else if (o.clothing === 'coat') {
    for (let y = 0; y < 18; y++) { const hw = Math.round(7 * (1 - y / 18)); R(32 - hw, y, hw * 2, 1, o.scarf ? css(raw(o.scarf), y % 3 ? 1 : 0.8) : SH); }
    if (!o.scarf) neckV(4, 5, SK);
    for (let y = 0; y < 28; y++) {                 // lapels
      const inner = Math.round(7 * (1 - y / 18)), outer = Math.round(10 + 6 * Math.sin(Math.min(1, y / 22) * Math.PI));
      if (inner < outer) { R(32 - outer, y, outer - Math.max(0, inner), 1, BD); R(32 + Math.max(0, inner), y, outer - Math.max(0, inner), 1, BD); }
      R(32 - outer - 1, y, 1, 1, BDD); R(32 + outer, y, 1, 1, BDD);
    }
    line(16, 14, 22, 11, BDD); line(47, 14, 41, 11, BDD);
    R(35, 28, 1, 36, BDD); R(34, 28, 1, 36, BL);
    buttons(28, 32, 54, 11); buttons(39, 32, 54, 11);
    R(7, 47, 13, 2, BDD); R(44, 47, 13, 2, BDD); R(7, 46, 13, 1, BL); R(44, 46, 13, 1, BL);
    R(64, 34, 64, 1, BDD); R(95, 34, 2, 30, BDD);
  } else if (o.clothing === 'hoodie') {
    for (let y = 0; y < 8; y++) { const hw = Math.round(8 - y * 0.6); R(32 - hw, y, hw * 2, 1, y < 4 ? SK : BDD); }
    neckV(5, 5, SKD); for (let y = 0; y < 9; y++) { R(32 - 10 + (y >> 2), y, 2, 1, BL); R(32 + 8 - (y >> 2), y, 2, 1, BL); }
    R(28, 8, 1, 15, SH); R(35, 8, 1, 17, SH); R(27, 23, 3, 2, SHD); R(34, 25, 3, 2, SHD);
    line(14, 41, 50, 41, BDD); line(14, 41, 11, 56, BDD); line(50, 41, 53, 56, BDD); R(11, 56, 43, 1, BDD);
    line(15, 43, 19, 52, INK); line(49, 43, 45, 52, INK); D(15, 42, 35, 14, BL, 1);
    for (let x = 0; x < 128; x++) R(x, 59, 1, 5, x % 2 ? BD : B); R(0, 58, 128, 1, BDD);
    for (let y = 2; y < 20; y++) { const hw = Math.round(16 - Math.abs(y - 8) * 0.8); R(96 - hw, y, 1, 1, BDD); R(96 + hw, y, 1, 1, BDD); } D(84, 4, 24, 14, BD);
  } else {                                           // jacket
    for (let y = 0; y < 7; y++) { R(20 + y, y, 24 - 2 * y, 1, BD); } neckV(5, 6, SH); neckV(3, 4, SK);
    R(31, 6, 2, 53, INK); for (let y = 7; y < 58; y += 2) R(31, y, 1, 1, '#9a9a90'); R(30, 6, 1, 53, BL); R(33, 6, 1, 53, BDD);
    R(40, 20, 10, 1, INK); R(40, 21, 10, 1, BL); R(9, 46, 2, 10, BDD); R(53, 46, 2, 10, BDD);
    R(0, 57, 128, 1, BDD); for (let x = 0; x < 128; x++) R(x, 58, 1, 6, x % 3 ? BD : BDD);
    R(64, 14, 64, 1, BDD); D(64, 15, 64, 1, BL);
  }
  if (o.bag === 'shoulder') { for (let y = 2; y < 58; y++) { const x = Math.round(52 - y * 0.78); R(x, y, 4, 1, '#5a3a22'); R(x - 1, y, 1, 1, '#2e1c10'); R(x + 4, y, 1, 1, '#2e1c10'); } for (let y = 2; y < 58; y++) { const x = Math.round(76 + y * 0.78); R(x, y, 4, 1, '#5a3a22'); } }
  if (o.bag === 'backpack') { for (const x of [13, 47]) { R(x, 6, 4, 34, '#3a3128'); R(x - 1, 6, 1, 34, INK); R(x + 4, 6, 1, 34, INK); R(x, 38, 4, 3, '#8a8a80'); } }
}

// ---------------------------------------------------------------- poses
// per arm: direction of upper arm, forearm and hand (figure space), palm facing, finger curl
const V = (x, y, z) => new THREE.Vector3(x, y, z);
const ARM_REST = (s) => ({ u: V(s * 0.1, -1, 0.02), f: V(s * 0.06, -1, 0.2), h: V(s * 0.03, -1, 0.16), palm: V(-s, 0.1, -0.25), curl: 1 });
const POSES = {
  stand: { arms: (s) => ARM_REST(s) },
  knock: { arms: (s) => (s > 0 ? { u: V(0.5, -0.78, 0.36), f: V(-0.16, 0.8, 0.58), h: V(-0.05, 1, 0.04), palm: V(0, 0, 1), curl: 0.12 } : ARM_REST(s)), lean: 0.05, headYaw: -0.08 },
  wave: { arms: (s) => (s > 0 ? { u: V(0.75, -0.62, 0.2), f: V(0.1, 1, 0.22), h: V(0.06, 1, 0.02), palm: V(0, 0, 1), curl: 0.18 } : ARM_REST(s)), headYaw: -0.1 },
  lean: { arms: (s) => ({ u: V(s * 0.5, -0.42, 0.75), f: V(-s * 0.12, 0.72, 0.68), h: V(0, 1, 0.06), palm: V(0, 0, 1), curl: 0.05 }), lean: 0.2, headPitch: -0.16, shrug: 0.012 },
  lookback: { arms: (s) => ARM_REST(s), yaw: 0.45, headYaw: 0.85, headPitch: 0.06 },
  shiver: { arms: (s) => ({ u: V(s * 0.3, -1, 0.3), f: V(-s * 0.9, 0.22, 0.42), h: V(-s * 0.85, 0.42, 0.1), palm: V(0, 0, -1), curl: 0.7 }), shrug: 0.03, lean: 0.07, tremble: 1, headPitch: 0.12 },
};
const BODY_KEYS = ['lean', 'yaw', 'headYaw', 'headPitch', 'shrug', 'tremble'];

export function buildFigure(opts = {}, kit) {
  const o = { ...FIGURE_DEFAULTS, ...opts, anomalies: undefined };
  const an = { ...FIGURE_DEFAULTS.anomalies, ...(opts.anomalies || {}) };
  o.anomalies = an;
  const { M, T } = kit;
  const id = ++uid;
  const seed = o.seed ?? id * 7.31 + 0.137;
  let rs = Math.floor(seed * 9973) >>> 0;
  const rnd = () => { rs = (rs + 0x6d2b79f5) | 0; let t = Math.imul(rs ^ (rs >>> 15), 1 | rs); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  const [bw, lw] = BUILD[o.build] || BUILD.average;
  const old = o.age === 'old';
  const outer = o.clothing === 'coat' || o.clothing === 'jacket' ? 0.012 : o.clothing === 'hoodie' ? 0.008 : 0;
  const skinC = raw(o.skin), hairC = raw(o.hairColor), clothC = raw(o.clothColor || CLOTH_DEFAULT[o.clothing] || '#5b6a80');
  const trouserC = raw(o.trouserColor);
  const glow = (c, k) => c.clone().multiplyScalar(k);
  const FO = { fig: true, char: true };

  // ---- per-figure textures
  const keys = [];
  const reg = (k, t) => { T[k] = { low: t, hi: t, px: t }; keys.push(k); return k; };
  const kFace = {};
  for (const m of ['o', 'l', 'r', 'b']) kFace[m] = reg(`face${id}${m}`, canvasTexture(128, (c) => drawFace(c, o, an, m), 64));
  const kTorso = reg(`torso${id}`, canvasTexture(128, (c) => drawTorso(c, o, rnd), 64));
  // sleeves / coat skirt: same cloth, with elbow creases
  const kSleeve = reg(`sleeve${id}`, canvasTexture(32, (c) => {
    const B = css(clothC), BD = css(clothC, 0.78), BDD = css(clothC, 0.58), BL = css(clothC, 1.14);
    c.fillStyle = B; c.fillRect(0, 0, 32, 32);
    const knit = o.clothing === 'cardigan' || o.clothing === 'hoodie';
    c.fillStyle = BD;
    for (let y = 0; y < 32; y++) for (let x = 0; x < 32; x++) if (knit ? ((x % 4 === 0 && y % 2 === 0) || (x % 4 === 2 && y % 2 === 1)) : ((x * 7 + y * 13) % 11 === 0)) c.fillRect(x, y, 1, 1);
    for (const y of [5, 9, 24]) { c.fillStyle = BDD; c.fillRect((y * 5) % 9, y, 12, 1); c.fillRect(16 + (y * 3) % 7, y + 1, 9, 1); c.fillStyle = BL; c.fillRect((y * 5) % 9, y + 1, 10, 1); }
    c.fillStyle = BDD; c.fillRect(0, 0, 32, 2);
  }));
  const mt = {
    cloth: M(kTorso, raw('#ffffff'), { ...FO, emissive: raw('#1c1c1c') }),
    sleeve: M(kSleeve, raw('#ffffff'), { ...FO, emissive: raw('#1c1c1c') }),
    cloth2: M('white', glow(clothC, 0.7), { ...FO, emissive: glow(clothC, 0.07) }),
    shirt: M('white', raw(o.shirtColor), { ...FO, emissive: glow(raw(o.shirtColor), 0.1) }),
    trousers: M('white', trouserC, { ...FO, emissive: glow(trouserC, 0.09) }),
    shoes: M('white', raw(o.shoeColor), { ...FO, emissive: raw('#060504') }),
    skin: M('white', skinC, { ...FO, emissive: glow(skinC, 0.13) }),
    head: M(kFace.o, raw('#ffffff'), { ...FO, emissive: raw('#222120') }),
    hair: M('white', hairC, { ...FO, emissive: glow(hairC, 0.1) }),
    bag: M('white', raw('#5a3a22'), { ...FO, emissive: raw('#0c0805') }),
    dark: M('white', raw('#1c1a1a'), FO),
    accent: M('white', raw(o.scarf || o.cap || '#6a2f2a'), { ...FO, emissive: glow(raw(o.scarf || o.cap || '#6a2f2a'), 0.1) }),
    cap: M('white', raw(o.cap || '#2f3a4a'), { ...FO, emissive: glow(raw(o.cap || '#2f3a4a'), 0.1) }),
  };

  const root = new THREE.Group();
  root.scale.setScalar(o.height / 1.76);
  const mesh = (geo, mat, parent, x = 0, y = 0, z = 0) => { const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); parent.add(m); return m; };
  const blob = (r, mat, parent, x, y, z, sx = 1, sy = 1, sz = 1, ws = 10, hs = 8) => { const m = mesh(new THREE.SphereGeometry(r, ws, hs), mat, parent, x, y, z); m.scale.set(sx, sy, sz); return m; };

  // ================= lower body =================
  const HIP_Y = 0.93, ANKLE = 0.085, THIGH = 0.44, SHIN = 0.42;
  const hips = new THREE.Group(); hips.position.y = HIP_Y; root.add(hips);
  { const g = new THREE.LatheGeometry([[0, -0.125], [0.075, -0.118], [0.155, -0.06], [0.166, 0.0], [0.152, 0.08], [0.12, 0.1], [0, 0.1]].map((q) => new THREE.Vector2(q[0] * bw, q[1])), 14);
    const m = mesh(g, mt.trousers, hips); m.scale.set(1, 1, 0.64); }
  const legs = [-1, 1].map((s) => {
    const thigh = mesh(capsule(0.09 * lw, 0.062 * lw, THIGH, 8), mt.trousers, root);
    const shin = mesh(capsule(0.062 * lw, 0.048 * lw, SHIN, 8, [0.3, 0.067 * lw]), mt.trousers, root);
    const foot = V(s * 0.1 + (s > 0 ? 0.015 : 0), ANKLE, s > 0 ? 0.05 : 0.0);
    const shoe = new THREE.Group(); shoe.position.set(foot.x, 0, foot.z); shoe.rotation.y = s * (s > 0 ? 0.32 : 0.14); root.add(shoe);
    const sg = new THREE.SphereGeometry(1, 10, 8); const p = sg.attributes.position;
    for (let i = 0; i < p.count; i++) { let x = p.getX(i) * 0.05, y = p.getY(i) * 0.05, z = p.getZ(i) * 0.135; if (y < -0.03) y = -0.03; if (z > 0) y *= 1 - 0.45 * (z / 0.135); else x *= 0.88; p.setXYZ(i, x, y, z); }
    sg.computeVertexNormals();
    mesh(sg, mt.shoes, shoe, 0, 0.034, 0.055);
    mesh(new THREE.BoxGeometry(0.094, 0.012, 0.25), mt.dark, shoe, 0, 0.006, 0.055);
    return { s, thigh, shin, foot };
  });
  if (o.clothing === 'coat') {           // skirt of the coat hangs from the hips
    const g = new THREE.LatheGeometry([[0.185, -0.44], [0.19, -0.42], [0.18, -0.2], [0.17, 0.0], [0.155, 0.1]].map((q) => new THREE.Vector2(q[0] * bw + outer, q[1])), 16);
    g.rotateY(Math.PI);
    const p = g.attributes.position;
    for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i), ph = Math.atan2(x, z), k = ss(0.1, -0.44, y); const w = 1 + 0.045 * k * Math.sin(ph * 5 + 1.3) + 0.02 * k * Math.sin(ph * 11); p.setXYZ(i, x * w, y, z * w * lerp(0.66, 0.84, k)); }
    g.computeVertexNormals();
    mesh(g, mt.sleeve, hips);
  }

  // ================= torso =================
  const spine = new THREE.Group(); hips.add(spine);
  const chest = spine;                                        // v1 name
  { const prof = [[0.1, -0.07], [0.158, -0.03], [0.166, 0.02], [0.152, 0.1], [0.138, 0.16], [0.148, 0.26], [0.166, 0.36], [0.178, 0.43], [0.176, 0.475], [0.15, 0.503], [0.104, 0.528], [0.07, 0.55], [0.056, 0.572], [0.05, 0.6]];
    const pts = prof.map(([r, y]) => {
      let rr = r * lerp(bw, 1, ss(0.44, 0.56, y)) + outer * (1 - ss(0.5, 0.58, y));
      if (o.build === 'heavy') rr += 0.03 * gauss(y, 0.14, 0.12);
      if (o.build === 'slim') rr -= 0.008 * gauss(y, 0.43, 0.08);
      return new THREE.Vector2(rr, y);
    });
    let g = new THREE.LatheGeometry(pts, 18); g.rotateY(Math.PI);
    const p = g.attributes.position; let maxX = 0;
    for (let i = 0; i < p.count; i++) {
      let x = p.getX(i), y = p.getY(i), z = p.getZ(i);
      const ph = Math.atan2(x, z);
      z *= lerp(0.63, 1, ss(0.45, 0.575, y));
      if (z > 0) { z *= 1 + 0.1 * gauss(y, 0.34, 0.08) + (o.build === 'heavy' ? 0.42 * gauss(y, 0.13, 0.12) : 0.04 * gauss(y, 0.12, 0.1)); }
      else { z *= 1 + 0.1 * gauss(y, 0.4, 0.1) - 0.06 * gauss(y, 0.16, 0.08); }
      const fold = y < 0.42 ? 1 + 0.014 * Math.sin(ph * 6 + y * 34 + seed) * ss(0.42, 0.25, y) : 1;   // cloth bunching at the waist
      x *= fold; z *= fold;
      maxX = Math.max(maxX, Math.abs(x));
      p.setXYZ(i, x, y, z);
    }
    g.computeVertexNormals();
    g = planarUV(g, maxX, -0.07, 0.6);
    mesh(g, mt.cloth, spine);
  }
  const SH_X = 0.166 * lerp(bw, 1, 0.5) + outer * 0.5, SH_Y = 0.452;
  // collars / hood / scarf / bag
  const collar = (mat, r, tube, y, tilt, sx = 1.1, sz = 0.95) => { const m = mesh(new THREE.TorusGeometry(r, tube, 5, 14), mat, spine, 0, y, 0.004); m.rotation.x = Math.PI / 2 - tilt; m.scale.set(sx, sz, 1); return m; };
  if (o.clothing === 'shirt') collar(mt.sleeve, 0.058, 0.013, 0.575, 0.22);
  if (o.clothing === 'cardigan') collar(mt.shirt, 0.056, 0.011, 0.578, 0.22);
  if (o.clothing === 'jacket') collar(mt.cloth2, 0.062, 0.02, 0.578, 0.16, 1.1, 1.0);
  if (o.clothing === 'coat') { const m = collar(mt.cloth2, 0.07, 0.022, 0.565, 0.34, 1.18, 1.0); m.position.z = -0.006; }
  if (o.clothing === 'hoodie') {
    collar(mt.sleeve, 0.07, 0.026, 0.562, 0.36, 1.16, 1.0);
    const hg = new THREE.SphereGeometry(1, 10, 8); const p = hg.attributes.position;
    for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i); p.setXYZ(i, x * 0.125, y * 0.1 - 0.03 * Math.max(0, -y), z * 0.075 + (z < 0 ? -0.01 : 0)); }
    hg.computeVertexNormals(); mesh(hg, mt.sleeve, spine, 0, 0.5, -0.1);           // hood resting on the back
  }
  let scarfTail = null;
  if (o.scarf) {
    const m = collar(mt.accent, 0.066, 0.034, 0.6, 0.2, 1.1, 1.02); m.position.z = 0.0;
    scarfTail = new THREE.Group(); scarfTail.position.set(-0.045, 0.585, 0.075); spine.add(scarfTail);
    const t = mesh(capsule(0.03, 0.034, 0.24, 6), mt.accent, scarfTail); t.scale.z = 0.4; t.rotation.z = -0.08;
  }
  let bagG = null;
  if (o.bag === 'shoulder') {
    bagG = new THREE.Group(); bagG.position.set(0.15, 0.5, 0); spine.add(bagG);
    const body = mesh(new THREE.BoxGeometry(0.25, 0.19, 0.085), mt.bag, bagG, -0.39, -0.58, 0.03); body.rotation.y = 0.3;
    const flap = mesh(new THREE.BoxGeometry(0.256, 0.1, 0.09), mt.dark, bagG, -0.39, -0.53, 0.032); flap.rotation.y = 0.3;
    blob(0.012, mt.shirt, bagG, -0.37, -0.575, 0.082, 1, 1, 0.5, 6, 5);
    const st = mesh(new THREE.BoxGeometry(0.03, 0.2, 0.008), mt.bag, bagG, -0.345, -0.4, 0.075); st.rotation.z = -0.45;
  } else if (o.bag === 'backpack') {
    bagG = new THREE.Group(); bagG.position.set(0, 0.5, -0.1); spine.add(bagG);
    const g = new THREE.SphereGeometry(1, 10, 8); const p = g.attributes.position;
    for (let i = 0; i < p.count; i++) p.setXYZ(i, p.getX(i) * 0.15, p.getY(i) * 0.21, Math.max(-0.02, p.getZ(i) * 0.1));
    g.computeVertexNormals(); mesh(g, mt.bag, bagG, 0, -0.2, -0.04);
    mesh(new THREE.BoxGeometry(0.2, 0.1, 0.03), mt.dark, bagG, 0, -0.27, -0.14);
  }

  // ================= arms and hands =================
  const AL = an.armLength, U = 0.29 * AL, F = 0.262 * AL, HS = AL > 1.15 ? 1.25 : 1.14;
  const nF = Math.max(1, Math.round(an.fingers) - 1);       // fingers without the thumb
  const sleeveR = 1 * lw + outer * 6;
  function arm(s) {
    const clav = new THREE.Group(); clav.position.set(s * SH_X, SH_Y, -0.004); spine.add(clav);
    const sh = new THREE.Group(); clav.add(sh);
    mesh(capsule(0.05 * sleeveR, 0.043 * sleeveR, U, 8, [0.3, 0.051 * sleeveR]), mt.sleeve, sh);
    const el = new THREE.Group(); el.position.set(0, -U, 0); sh.add(el);
    mesh(capsule(0.045 * sleeveR, 0.034 * sleeveR, F - 0.012, 8, [0.28, 0.047 * sleeveR]), mt.sleeve, el);
    mesh(new THREE.CylinderGeometry(0.036 * sleeveR, 0.037 * sleeveR, 0.026, 8), o.clothing === 'shirt' || o.clothing === 'coat' ? mt.cloth2 : mt.sleeve, el, 0, -F + 0.02, 0);
    const hand = new THREE.Group(); hand.position.set(0, -F, 0); hand.scale.setScalar(HS); el.add(hand);
    mesh(capsule(0.024, 0.027, 0.03, 6), mt.skin, hand).scale.z = 0.75;                     // wrist
    const palmW = 0.066 + Math.max(0, nF - 4) * 0.013;
    // palm: flattened ellipsoid, wider at the knuckles, with the ball of the thumb
    const pg = new THREE.SphereGeometry(1, 8, 6); const pp = pg.attributes.position;
    for (let i = 0; i < pp.count; i++) { const x = pp.getX(i), y = pp.getY(i), z = pp.getZ(i); pp.setXYZ(i, x * (palmW / 2 + 0.006) * (1 - 0.14 * y), y * 0.047, z * 0.0125 + (z > 0 ? 0.004 * (1 - Math.abs(y)) : 0)); }
    pg.computeVertexNormals(); mesh(pg, mt.skin, hand, 0, -0.066, 0);
    blob(0.017, mt.skin, hand, s * (palmW / 2 - 0.012), -0.045, 0.008, 1, 1.5, 0.7, 6, 5);
    const lens = nF === 4 ? [0.066, 0.077, 0.072, 0.056] : null;
    const fingers = [];
    for (let i = 0; i < nF; i++) {
      const k = nF === 1 ? 0.5 : i / (nF - 1);
      const x = -s * (k - 0.5) * (palmW - 0.014);                      // index finger next to the thumb
      const len = lens ? lens[i] : 0.058 + 0.02 * Math.sin((0.12 + k * 0.8) * Math.PI);
      const r = Math.min(0.0096, (palmW - 0.01) / nF * 0.52);
      const a = new THREE.Group(); a.position.set(x, -0.108 + 0.006 * Math.abs(k - 0.45), 0); a.rotation.z = -s * (k - 0.5) * 0.16; hand.add(a);
      mesh(capsule(r, r * 0.92, len * 0.55, 5), mt.skin, a);
      const b = new THREE.Group(); b.position.y = -len * 0.55; a.add(b);
      mesh(capsule(r * 0.92, r * 0.78, len * 0.45, 5), mt.skin, b);
      fingers.push({ a, b, k });
    }
    // thumb in opposition: starts at the side of the palm, points away and towards the palm side
    const th = new THREE.Group(); th.position.set(s * (palmW / 2 - 0.004), -0.04, 0.008); th.rotation.set(-0.55, 0, s * 0.72); hand.add(th);
    mesh(capsule(0.0115, 0.0105, 0.034, 5), mt.skin, th);
    const th2 = new THREE.Group(); th2.position.y = -0.034; th2.rotation.set(-0.25, 0, -s * 0.3); th.add(th2);
    mesh(capsule(0.0105, 0.0088, 0.028, 5), mt.skin, th2);
    const q = () => new THREE.Quaternion();
    return { s, clav, sh, el, hand, fingers, th, cur: { sh: q(), el: q(), hand: q(), curl: 1 }, from: { sh: q(), el: q(), hand: q(), curl: 1 }, to: { sh: q(), el: q(), hand: q(), curl: 1 } };
  }
  const arms = { l: arm(-1), r: arm(1) };
  const _m = new THREE.Matrix4();
  function aim(parentQ, dir, front) {                 // local quaternion: -y along dir, +z towards front
    const y = dir.clone().normalize().negate();
    let z = front.clone().addScaledVector(y, -front.dot(y));
    if (z.lengthSq() < 1e-4) z = V(0, 1, 0).addScaledVector(y, -y.y);
    z.normalize();
    const x = y.clone().cross(z);
    const qW = new THREE.Quaternion().setFromRotationMatrix(_m.makeBasis(x, y, z));
    return [parentQ.clone().invert().multiply(qW), qW];
  }
  const body = { cur: {}, from: {}, to: {} };
  for (const k of BODY_KEYS) body.cur[k] = body.from[k] = body.to[k] = 0;
  let poseT0 = -1e9, poseDirty = false;
  function poseTargets(name) {
    const P = POSES[name] || POSES.stand, q0 = new THREE.Quaternion();
    for (const a of [arms.l, arms.r]) {
      const d = P.arms(a.s), fwd = V(0, 0, 1);
      const [l1, w1] = aim(q0, d.u, fwd); const [l2, w2] = aim(w1, d.f, fwd); const [l3] = aim(w2, d.h, d.palm);
      a.to.sh.copy(l1); a.to.el.copy(l2); a.to.hand.copy(l3); a.to.curl = d.curl;
    }
    for (const k of BODY_KEYS) body.to[k] = P[k] || 0;
  }
  function setPose(name, instant = false) {
    o.pose = POSES[name] ? name : 'stand';
    for (const a of [arms.l, arms.r]) { a.from.sh.copy(a.cur.sh); a.from.el.copy(a.cur.el); a.from.hand.copy(a.cur.hand); a.from.curl = a.cur.curl; }
    for (const k of BODY_KEYS) body.from[k] = body.cur[k];
    poseTargets(o.pose);
    if (instant) {
      for (const a of [arms.l, arms.r]) { a.from.sh.copy(a.to.sh); a.from.el.copy(a.to.el); a.from.hand.copy(a.to.hand); a.from.curl = a.to.curl; a.cur.sh.copy(a.to.sh); a.cur.el.copy(a.to.el); a.cur.hand.copy(a.to.hand); a.cur.curl = a.to.curl; }
      for (const k of BODY_KEYS) body.from[k] = body.cur[k] = body.to[k];
      poseT0 = -1e9;
    } else poseDirty = true;
  }

  // ================= neck and head =================
  const neck = new THREE.Group(); neck.position.set(0, 0.565, -0.004); spine.add(neck);
  mesh(capsule(0.047, 0.056, 0.1, 10), mt.skin, neck, 0, 0.1, 0.004);
  const head = new THREE.Group(); head.position.set(0, 0.082, 0.012); head.scale.setScalar(1.1); neck.add(head);
  const skullC = V(0, 0.073, 0.018);
  mesh(planarUV(headGeo(22, 16, 1), HEAD_X, -HEAD.hy, HEAD.hy), mt.head, head, skullC.x, skullC.y, skullC.z);
  for (const s of [-1, 1]) { const e = blob(0.026, mt.skin, head, s * 0.079, skullC.y + 0.002, skullC.z - 0.012, 0.32, 1, 0.62, 6, 6); e.rotation.y = s * 0.35; }
  { const n = mesh(capsule(0.0055, 0.0105, 0.034, 6), mt.skin, head, 0, skullC.y + 0.006, skullC.z + 0.093); n.rotation.x = -0.3; n.scale.set(1, 1, 0.9); }
  if (o.hair !== 'bald') {
    const br = backRow(o);
    const keep = (x, y, z) => {
      const row = rowOf(y), col = colOf(x);
      const covered = z > 0.012 ? row < hairline(o, an, Math.max(0, Math.min(63, col))) - 1 : row < br + 2;
      return covered ? 1 : 0.8;
    };
    const vol = o.hair === 'fringe' || o.hair === 'sidepart' ? 1.1 : o.hair === 'bun' ? 1.055 : 1.085;
    const hg = headGeo(18, 12, vol, keep);
    if (o.hair === 'sidepart') { const p = hg.attributes.position; for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i); if (y > 0.03 && x > 0) p.setX(i, x * 1.06); } hg.computeVertexNormals(); }
    mesh(hg, mt.hair, head, skullC.x, skullC.y + 0.002, skullC.z - 0.002);
    if (o.hair === 'long') {
      const g = new THREE.SphereGeometry(1, 10, 8); const p = g.attributes.position;
      for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i); p.setXYZ(i, x * 0.1 * (1 - 0.15 * y), y * 0.15, z * 0.055); }
      g.computeVertexNormals(); mesh(g, mt.hair, head, 0, -0.04, -0.045);
      for (const s of [-1, 1]) { const l = mesh(capsule(0.03, 0.02, 0.19, 6), mt.hair, head, s * 0.074, 0.06, 0.012); l.scale.z = 0.6; l.rotation.z = s * 0.06; }
    } else if (o.hair === 'bun') {
      blob(0.046, mt.hair, head, 0, skullC.y + 0.085, skullC.z - 0.085, 1, 0.9, 1, 8, 6);
    }
  }
  if (o.beard === 'beard') {
    const g = new THREE.SphereGeometry(1, 10, 6, 0, Math.PI, Math.PI * 0.5, Math.PI * 0.42); const p = g.attributes.position;
    for (let i = 0; i < p.count; i++) p.setXYZ(i, p.getX(i) * 0.062, p.getY(i) * 0.1, p.getZ(i) * 0.09);
    g.computeVertexNormals(); mesh(g, mt.hair, head, 0, skullC.y - 0.02, skullC.z + 0.012);
  }
  if (o.cap) {
    const dome = mesh(new THREE.SphereGeometry(1, 12, 6, 0, Math.PI * 2, 0, Math.PI * 0.5), mt.cap, head, skullC.x, skullC.y + 0.045, skullC.z - 0.004); dome.scale.set(0.09, 0.082, 0.11);
    const visor = mesh(new THREE.CylinderGeometry(0.075, 0.075, 0.008, 10, 1, false, -Math.PI / 2, Math.PI), mt.cap, head, 0, skullC.y + 0.05, skullC.z + 0.055); visor.scale.set(1, 1, 1.25); visor.rotation.x = 0.16;
    mesh(new THREE.TorusGeometry(0.087, 0.006, 4, 14), mt.cap, head, 0, skullC.y + 0.048, skullC.z - 0.004).rotation.x = Math.PI / 2;
  }

  // ================= fake shadows (decals) =================
  let shadow = null;
  if (o.shadow && !an.noShadow && T.shadow) {
    shadow = new THREE.Group(); root.add(shadow);
    const sm = M('shadow', 0x000000, { transparent: true, opacity: 0.8, fog: 0.3 });
    sm.polygonOffset = true; sm.polygonOffsetFactor = -2; sm.polygonOffsetUnits = -2;
    const bl = mesh(new THREE.PlaneGeometry(0.78, 0.56), sm, shadow, 0, 0.006, 0.03); bl.rotation.x = -Math.PI / 2;
    const sm2 = M('shadow', 0x000000, { transparent: true, opacity: 0.75, fog: 0.3 });
    sm2.polygonOffset = true; sm2.polygonOffsetFactor = -1; sm2.polygonOffsetUnits = -1;
    const cast = mesh(new THREE.PlaneGeometry(0.66, 2.1), sm2, shadow, 0, 0.004, 0); cast.rotation.x = -Math.PI / 2;
    const ang = Math.atan2(o.shadowDir[0], o.shadowDir[1]);
    cast.rotation.z = ang; cast.position.set(Math.sin(ang) * 0.9, 0.004, Math.cos(ang) * 0.9);
    for (const m of [bl, cast]) { m.userData.noND = true; m.renderOrder = 2; if (kit.noND) kit.noND.push(m); }
  }

  // ================= life =================
  // personality: every rate and phase is seeded, so two visitors never move in sync
  const P = { breath: 1.05 + rnd() * 0.5, bPh: rnd() * 6.28, shift: 7 + rnd() * 8, sPh: rnd() * 20, side: rnd() < 0.5 ? -1 : 1,
    look: 0.16 + rnd() * 0.14, lPh: rnd() * 50, blink: 2.8 + rnd() * 2.6, kPh: rnd() * 9, fid: 0.5 + rnd() * 0.6, fPh: rnd() * 30,
    calm: 0.75 + rnd() * 0.5, knock: 5 + rnd() * 3 };
  const still = o.mimic === 'still', loop = o.mimic === 'loop';
  const _e = new THREE.Euler(), _q = new THREE.Quaternion(), _q2 = new THREE.Quaternion(), _v = V(0, 0, 0), _h = V(0, 0, 0), _k = V(0, 0, 0), _d = V(0, 0, 0), _b = V(0, 0, 0), DOWN = V(0, -1, 0);
  const state = { breath: 0, weight: 0, blink: false };
  function update(a = {}) {
    const t = a.time ?? performance.now() / 1000;
    // ---- pose transition
    if (poseDirty) { poseT0 = t; poseDirty = false; }
    const pk = ss(0, 1, (t - poseT0) / 0.75);
    for (const k of BODY_KEYS) body.cur[k] = lerp(body.from[k], body.to[k], pk);
    // ---- idle layers
    const amp = still ? 0.06 : 1;
    const tl = loop ? (t % 2) / 2 * Math.PI * 2 : 0;                       // "loop" mimic: everything is one 2 s sine
    const breath = an.noBreath ? 0 : loop ? Math.sin(tl) : Math.sin(t * P.breath + P.bPh) * amp;
    // weight shifts from leg to leg every few seconds (eased), never symmetric
    let w;
    if (loop) w = P.side * (0.7 + 0.3 * Math.sin(tl));
    else { const u = (t + P.sPh) / P.shift, k = Math.floor(u), f = (u - k) * P.shift; const sg = (n) => (((n % 2) + 2) % 2 ? 1 : -1) * P.side * (0.75 + 0.25 * h1(n + seed)); w = lerp(sg(k - 1), sg(k), ss(0, 1.6, f)); if (still) w = P.side * 0.8; }
    const slow = loop ? Math.sin(tl) : sn(t * 0.23 + P.lPh) * amp, slow2 = loop ? Math.cos(tl) : sn(t * 0.31 + P.lPh + 17) * amp;
    const tr = body.cur.tremble;
    const shake = tr ? (Math.sin(t * 41) * 0.6 + Math.sin(t * 57.3 + 1) * 0.4) * tr : 0;
    state.breath = breath; state.weight = w;
    // pelvis: shifts over the standing leg and drops on the relaxed side; spine counter-rotates
    const stoop = old ? 0.11 : 0;
    hips.position.set(w * 0.03, HIP_Y - 0.014 * (1 - Math.abs(w)) - 0.004 - tr * 0.01, -0.01 * body.cur.lean);
    hips.rotation.set(0.02 + body.cur.lean * 0.25, w * 0.07 + body.cur.yaw * 0.35, w * 0.055);
    spine.rotation.set(0.03 + stoop + body.cur.lean * 0.75 + breath * 0.006 + slow2 * 0.012, -w * 0.05 + body.cur.yaw * 0.65 + slow * 0.02, -w * 0.082 + shake * 0.004);
    spine.scale.set(1 + breath * 0.007, 1 + breath * 0.005, 1 + breath * 0.03);
    // legs: feet stay planted, knees follow (two-bone IK)
    for (const L of legs) {
      _h.set(L.s * 0.086 * bw, -0.015, 0).applyEuler(hips.rotation).add(hips.position);
      _d.copy(L.foot).sub(_h); const d = Math.min(_d.length(), THIGH + SHIN - 0.002); _d.normalize();
      const ca = (THIGH * THIGH + d * d - SHIN * SHIN) / (2 * THIGH * d), sa = Math.sqrt(Math.max(0, 1 - ca * ca));
      _b.set(L.s * 0.2, 0, 1); _b.addScaledVector(_d, -_b.dot(_d)).normalize();
      _k.copy(_h).addScaledVector(_d, THIGH * ca).addScaledVector(_b, THIGH * sa);
      L.thigh.position.copy(_h); L.thigh.quaternion.setFromUnitVectors(DOWN, _v.copy(_k).sub(_h).normalize());
      L.shin.position.copy(_k); L.shin.quaternion.setFromUnitVectors(DOWN, _v.copy(L.foot).sub(_k).normalize());
    }
    // neck and head: keep the eyes level, look around, glance
    const yawIdle = (loop ? Math.sin(tl) * 0.12 : (sn(t * P.look + P.lPh) * 0.22 + sn(t * P.look * 2.7 + 3) * 0.06) * amp) * P.calm;
    const tilt = an.neckTilt ? an.neckTilt + (a.tilt !== undefined ? a.tilt - 0.52 : 0) : 0;
    neck.rotation.set(-stoop * 0.7 - body.cur.lean * 0.3 + body.cur.headPitch * 0.4, body.cur.headYaw * 0.4 + yawIdle * 0.4, w * 0.045 + tilt * 0.55 + shake * 0.006);
    head.rotation.set(0.02 + body.cur.headPitch * 0.6 + slow2 * 0.05 * P.calm - breath * 0.004, body.cur.headYaw * 0.6 + yawIdle * 0.6, w * 0.03 + tilt * 0.45 + slow * 0.025);
    // eyes: blink (sometimes twice), glance sideways now and then; "still" mimics never blink
    const bu = (t + P.kPh) / P.blink, bi = Math.floor(bu), bf = (bu - bi) * P.blink;
    const dbl = h1(bi * 3.7 + seed) > 0.72;
    const blink = !still && (loop ? (t % 2) < 0.12 : (bf < 0.13 || (dbl && bf > 0.3 && bf < 0.42)));
    const g = loop ? 0 : sn(t * 0.37 + P.lPh + 40);
    state.blink = blink;
    mt.head.uniforms.map.value = T[kFace[blink ? 'b' : g > 0.45 ? 'r' : g < -0.45 ? 'l' : 'o']].px;
    // arms: pose blend + breathing in the shoulders + small sway; fingers fidget
    for (const A of [arms.l, arms.r]) {
      A.cur.sh.slerpQuaternions(A.from.sh, A.to.sh, pk); A.cur.el.slerpQuaternions(A.from.el, A.to.el, pk); A.cur.hand.slerpQuaternions(A.from.hand, A.to.hand, pk);
      A.cur.curl = lerp(A.from.curl, A.to.curl, pk);
      A.clav.position.y = SH_Y + breath * 0.0045 + body.cur.shrug + (A.s * w > 0 ? 0.004 : -0.002) + shake * 0.0015;
      const swing = (loop ? Math.sin(tl) : sn(t * 0.41 + P.fPh + A.s * 5)) * 0.035 * amp;
      A.sh.quaternion.copy(A.cur.sh).multiply(_q.setFromEuler(_e.set(swing + breath * 0.008, 0, A.s * (breath * 0.012 - w * 0.02))));
      A.el.quaternion.copy(A.cur.el).multiply(_q.setFromEuler(_e.set(-Math.abs(swing) * 0.8 - 0.02, 0, 0)));
      A.hand.quaternion.copy(A.cur.hand);
      const raisedArm = A.s > 0 && (o.pose === 'knock' || o.pose === 'wave');
      if (raisedArm && o.pose === 'knock') {
        const ku = (t + P.kPh) % P.knock; const kk = a.knock !== undefined && a.knock > 0 ? a.knock : (ku < 0.5 ? Math.max(0, Math.sin(ku * Math.PI * 4)) ** 2 : 0);
        A.el.quaternion.multiply(_q.setFromEuler(_e.set(-kk * 0.2, 0, 0)));
      }
      if (raisedArm && o.pose === 'wave') A.el.quaternion.multiply(_q.setFromEuler(_e.set(0, 0, Math.sin(t * 5.2 + P.fPh) * 0.22 * pk)));
      const fid = loop ? 0.5 + 0.5 * Math.sin(tl) : Math.max(0, sn(t * P.fid + P.fPh + A.s * 9)) * amp;
      for (const f of A.fingers) {
        const own = loop ? 0 : Math.max(0, sn(t * 1.3 + f.k * 13 + P.fPh + A.s)) * 0.5 * amp;
        const c = A.cur.curl * (0.32 + 0.14 * f.k) + fid * 0.22 * A.cur.curl + own * 0.3 * A.cur.curl;
        f.a.rotation.x = -c; f.b.rotation.x = -c * 1.25 - 0.05;
      }
      A.th.rotation.x = -0.55 - A.cur.curl * 0.1 - fid * 0.12;
    }
    // things that dangle
    if (bagG) bagG.rotation.z = (loop ? Math.sin(tl) * 0.02 : Math.sin(t * 1.15 + P.bPh) * 0.012 * amp + (w - state.pw || 0) * 1.2) + w * 0.03;
    if (scarfTail) scarfTail.rotation.z = Math.sin(t * 0.9 + P.bPh) * 0.03 * amp + w * 0.05;
    if (shadow) shadow.position.x = w * 0.02;
    state.pw = w;
  }
  function dispose() {
    root.removeFromParent();
    root.traverse((m) => { if (m.geometry) m.geometry.dispose(); });
    for (const k of keys) { T[k].px.dispose(); delete T[k]; }
  }
  function triangles() { let n = 0; root.traverse((m) => { if (m.geometry) n += (m.geometry.index ? m.geometry.index.count : m.geometry.attributes.position.count) / 3; }); return Math.round(n); }

  setPose(o.pose, true);
  update({ time: 0 });
  return {
    group: root, update, setPose, dispose, opts: o, anomalies: an,
    parts: { chest, spine, hips, neck, head, arms, legs, shadow, bag: bagG },
    materials: mt,
    // v2
    state, personality: P, triangles, poses: Object.keys(POSES),
  };
}
