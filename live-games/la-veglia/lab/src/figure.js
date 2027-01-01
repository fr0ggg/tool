// Parametric human figure v3: an ordinary person, optionally with exactly one wrong detail.
// The body is ONE continuous skinned mesh derived from the MakeHuman base mesh (CC0, see
// assets/CREDITS.md and src/human-base.js): real anatomy and proportions, artist-made skin weights.
// Clothing is painted into a per-figure atlas and given volume by inflating the covered regions;
// hair is a shell grown from the scalp; the skeleton is posed on the CPU every frame, so the figure
// works with any material from kit.M (no skinning support needed in the shader).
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
import { HUMAN_BASE as HB } from './human-base.js';
import { MOTION_CLIPS, MOTION_BONES, MOTION_FPS } from './motion-data.js';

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
  bust: 0.3,                 // 0 flat chest .. 1 full bust of the base mesh
  face: null,                // null = seeded; or { jaw, cheek, nose, noseW, brow, chin } each -1..1 (only the ones given are fixed)
  onEvent: null,             // (name, data) => {} for 'step' (data: +1 left / -1 right foot), 'knock', 'cloth', 'breath', 'end'
  mimic: null,               // null | 'still' (barely moves, never blinks) | 'loop' (idle loops too perfectly)
                             // | 'late' (head and eyes follow lookAt() half a second late) | 'sync' (repeats every gesture identically)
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
  vicina: { clothing: 'shirt', hair: 'bun', age: 'old', build: 'slim', hairColor: '#8c8880', clothColor: '#7d8a92', skin: '#d2aa94', scarf: '#3f5a4a', height: 1.6, bust: 0.7 },
  turista: { clothing: 'shirt', hair: 'long', clothColor: '#a9a08a', hairColor: '#3a2418', skin: '#8a5e44', bag: 'shoulder', trouserColor: '#3a3f35', bust: 0.8 },
  // one wrong detail each
  sorriso: { clothing: 'hoodie', hair: 'short', hairColor: '#5a4630', skin: '#d3a88c', clothColor: '#6b3030', anomalies: { wideSmile: true } },
  dita: { clothing: 'shirt', hair: 'long', hairColor: '#3a2418', skin: '#c79274', pose: 'wave', bust: 0.8, anomalies: { fingers: 6 } },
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

const rgb = (c, k = 1, t = [1, 1, 1]) => [Math.max(0, Math.min(255, c.r * 255 * k * t[0])) | 0, Math.max(0, Math.min(255, c.g * 255 * k * t[1])) | 0, Math.max(0, Math.min(255, c.b * 255 * k * t[2])) | 0];
const clamp01 = (x) => Math.max(0, Math.min(1, x));

// ---------------------------------------------------------------- base mesh (shared by every figure)
const NB = HB.bones.length, NV = HB.positions.length / 3;
const BI = {}; HB.bones.forEach((b, i) => { BI[b.name] = i; });
const PARENT = HB.bones.map((b) => b.parent);
const CLS = HB.bones.map((b) => (/^(wrist|finger)/.test(b.name) ? 'hand' : /arm/.test(b.name) ? 'arm' : /leg/.test(b.name) ? 'leg' : /^foot/.test(b.name) ? 'foot' : /^(neck|head|jaw)/.test(b.name) ? 'neck' : 'torso'));
const SIDE = HB.bones.map((b) => (b.name.endsWith('.L') ? 1 : b.name.endsWith('.R') ? -1 : 0));
// the base mesh has a ~7.1-head figure; a slightly smaller head gives the 7.5-head adult canon
const HEAD_S = 0.93, HEAD_PIVOT = HB.bones[BI.head].head;
const fixHead = (p, w = 1) => [0, 1, 2].map((k) => p[k] + (HEAD_S - 1) * w * (p[k] - HEAD_PIVOT[k]));
const BASE_P = new Float32Array(NV * 3);
const A = { arm: new Float32Array(NV), low: new Float32Array(NV), hand: new Float32Array(NV), leg: new Float32Array(NV), shin: new Float32Array(NV), foot: new Float32Array(NV), neck: new Float32Array(NV), head: new Float32Array(NV), side: new Float32Array(NV), pinky: new Float32Array(NV) };
for (let i = 0; i < NV; i++) {
  for (let j = 0; j < 4; j++) {
    const b = HB.boneIndex[i * 4 + j], w = HB.boneWeight[i * 4 + j], n = HB.bones[b].name, c = CLS[b];
    if (!w) continue;
    if (c === 'arm' || c === 'hand') { A.arm[i] += w; A.side[i] += w * SIDE[b]; }
    if (c === 'hand' || n.startsWith('lowerarm')) A.low[i] += w;
    if (c === 'hand') A.hand[i] += w;
    if (c === 'leg' || c === 'foot') A.leg[i] += w;
    if (c === 'foot' || n.startsWith('lowerleg')) A.shin[i] += w;
    if (c === 'foot') A.foot[i] += w;
    if (c === 'neck') A.neck[i] += w;
    if (n === 'head' || n === 'jaw') A.head[i] += w;
    if (n.startsWith('finger5')) A.pinky[i] += w * SIDE[b];
  }
  const p = fixHead([HB.positions[i * 3], HB.positions[i * 3 + 1], HB.positions[i * 3 + 2]], A.head[i]);
  BASE_P.set(p, i * 3);
}
const jointOf = (n) => HB.bones[BI[n]].head;
const markOf = (n, end = 'head') => fixHead(HB.marks[n][end]);
const EYE = markOf('eye.L'), EYE_X = EYE[0], EYE_Y = EYE[1];
const MOUTH_Y = (markOf('oris05', 'tail')[1] + markOf('oris01', 'tail')[1]) / 2;
let HX = 0, HY0 = 9, HY1 = -9, NOSE_Y = 0, NOSE_Z = -9, HEAD_ZC = 0;
{ let zmin = 9; for (let i = 0; i < NV; i++) if (A.head[i] > 0.5) { const x = BASE_P[i * 3], y = BASE_P[i * 3 + 1], z = BASE_P[i * 3 + 2]; HX = Math.max(HX, Math.abs(x)); HY0 = Math.min(HY0, y); HY1 = Math.max(HY1, y); zmin = Math.min(zmin, z); if (z > NOSE_Z) { NOSE_Z = z; NOSE_Y = y; } }
  HX += 0.002; HY0 -= 0.004; HY1 += 0.002; HEAD_ZC = (zmin + NOSE_Z - 0.03) / 2; }
const FACE_W = 256, FACE_H = 192;                  // front of the head in x 0..127, back in 128..255
const FK = 64 / HX, FKY = FACE_H / (HY1 - HY0);    // pixels per metre

// hair coverage, shared by the face texture and the hair shell.
// front: hair covers everything higher than this many metres above eye level, at head x
function hairTop(o, an, x) {
  if (o.hair === 'bald') return 9;
  const ax = Math.abs(x);
  let h;
  if (o.hair === 'fringe') h = 0.03 + 0.004 * Math.sin(x * 400) + 0.003 * Math.sin(x * 1130);
  else if (o.hair === 'sidepart') h = x < -0.02 ? 0.062 - (ax - 0.02) * 0.25 : 0.062 - (x + 0.02) * 0.3;
  else if (o.hair === 'long') h = 0.064 - ax * 0.3;
  else if (o.hair === 'bun') h = 0.06 - ax * 0.06;
  else h = 0.066 - ax * 0.12 + 0.002 * Math.sin(x * 900);
  if (an.extraEye && ax < 0.026) h = Math.max(h, 0.064);       // never hide the third eye
  if (o.hair === 'long') { if (ax > 0.056) h = -0.3; }                                          // curtains
  else if (ax > 0.046) h = lerp(h, Math.min(h, 0.006), ss(0.046, 0.062, ax));                    // temples curve down to the sideburns
  return h;
}
const hairBack = (o) => (o.hair === 'bald' ? 9 : o.hair === 'long' ? -0.3 : o.hair === 'bun' ? -0.034 : -0.05);

// ---------------------------------------------------------------- pixel-art textures
// Face: features sit on the real landmarks of the mesh (eyes on the eyeballs, mouth on the lips).
function drawFace(c, o, an, mode) {
  const skin = raw(o.skin), hair = raw(o.hairColor);
  const S = css(skin), SD = css(skin, 0.84, [1, 0.95, 0.93]), SDD = css(skin, 0.64, [1, 0.9, 0.88]), SL = css(skin, 1.09);
  const LIP = css(skin, 0.9, [1.06, 0.85, 0.85]), LIPL = css(skin, 0.97, [1.06, 0.9, 0.9]), LIPD = css(skin, 0.7, [1.06, 0.78, 0.78]);
  const HC = css(hair), HD = css(hair, 0.68), HL = css(hair, 1.25);
  const old = o.age === 'old', young = o.age === 'young';
  const X = (x) => 64 + x * FK, Y = (dy) => (HY1 - (EYE_Y + dy)) * FKY;      // metres -> pixels (dy = above eye level)
  const R = (x, y, w, h, col) => { c.fillStyle = col; c.fillRect(Math.round(x), Math.round(y), Math.max(1, Math.round(w)), Math.max(1, Math.round(h))); };
  // rectangle in metres: centre x, top dy, width, height
  const M = (cx, dyTop, w, h, col) => R(X(cx - w / 2), Y(dyTop), w * FK, h * FKY, col);
  const MD = (cx, dyTop, w, h, col, odd = 0) => { c.fillStyle = col; const x0 = Math.round(X(cx - w / 2)), y0 = Math.round(Y(dyTop)), x1 = x0 + Math.max(1, Math.round(w * FK)), y1 = y0 + Math.max(1, Math.round(h * FKY)); for (let j = y0; j < y1; j++) for (let i = x0; i < x1; i++) if (((i + j) & 1) === odd) c.fillRect(i, j, 1, 1); };
  const mDy = MOUTH_Y - EYE_Y, nDy = NOSE_Y - EYE_Y, chinDy = HY0 + 0.004 - EYE_Y;
  R(0, 0, FACE_W, FACE_H, S);
  // form: sides of the head fall away from the light, forehead and cheekbones catch it
  for (let px = 0; px < 128; px++) { const ax = Math.abs(px - 63.5) / FK; const SF = css(skin, 0.93, [1, 0.98, 0.97]); if (ax > 0.07) R(px, 0, 1, FACE_H, SF); else if (ax > 0.056) { c.fillStyle = SF; for (let j = (px & 1); j < FACE_H; j += 2) c.fillRect(px, j, 1, 1); } }
  MD(0, 0.052, 0.05, 0.02, SL); MD(-0.043, -0.022, 0.018, 0.01, SL); MD(0.043, -0.022, 0.018, 0.01, SL); MD(0, -0.006, 0.006, 0.028, SL);
  MD(0, mDy - 0.03, 0.09, 0.03, SD); M(0, mDy - 0.046, 0.1, 0.03, SD);                                  // under the jaw
  MD(0, mDy - 0.02, 0.02, 0.008, SL, 1);                                                               // chin
  if (young) { MD(-0.046, -0.03, 0.022, 0.014, css(skin, 0.97, [1.08, 0.84, 0.84])); MD(0.046, -0.03, 0.022, 0.014, css(skin, 0.97, [1.08, 0.84, 0.84])); }
  // eyes
  const eye = (ex, dy, closed, gl, lids = true) => {
    const cx = X(ex), cy = Y(dy) + (mode === 'h' && lids ? 1 : 0), rx = 0.0135 * FK, ry = 0.0052 * FKY * (mode === 'h' && lids ? 0.45 : 1);
    if (lids) { MD(ex, dy + 0.014, 0.036, 0.024, SD); M(ex, dy + 0.0105, 0.03, 0.0016, SDD); }   // socket shadow + lid crease
    for (let j = Math.floor(cy - ry - 2); j <= cy + ry + 2; j++) for (let i = Math.floor(cx - rx - 1); i <= cx + rx + 1; i++) {
      const u = (i + 0.5 - cx) / rx, v = (j + 0.5 - cy) / ry, d = u * u + v * v;
      if (closed) { if (Math.abs(u) < 1 && Math.abs(j + 0.5 - (cy + ry * 0.6 * (1 - u * u))) < 0.8) R(i, j, 1, 1, '#2a1d18'); else if (d < 1) R(i, j, 1, 1, SD); continue; }
      if (d >= 1) { if (d < 1.55 && v < 0 && Math.abs(u) < 1.05) R(i, j, 1, 1, '#241814'); continue; }      // upper lash line
      const ix = (i + 0.5 - cx - gl * 0.0034 * FK) / (0.0058 * FK), iy = (j + 0.5 - cy) / (0.0058 * FKY), id = ix * ix + iy * iy;
      R(i, j, 1, 1, id < 0.16 ? '#0b0807' : id < 1 ? css(raw(o.eyeColor), v < -0.2 ? 0.75 : 1.05) : (v < -0.45 ? '#b9b2a6' : '#e0d9cb'));
    }
    if (!closed) R(cx - gl * -0.0034 * FK - 2, cy - 2, 1, 1, '#f6f2e8');
    if (lids && !young) M(ex, dy - 0.0085, 0.02, 0.0016, old ? SDD : SD);
  };
  const gl = 0;                                   // the gaze is done by sliding the eyeball UVs
  eye(-EYE_X, 0, mode === 'b', gl); eye(EYE_X, 0, mode === 'b', gl);
  // brows: thicker towards the nose, a soft arch
  const BR = o.hair === 'bald' && !old ? SDD : HD;
  for (const s of [-1, 1]) for (let k = 0; k <= 1; k += 0.04) { const x = s * (0.013 + k * 0.034), dy = 0.0195 + 0.0045 * Math.sin(k * 2.6) - (k > 0.8 ? (k - 0.8) * 0.02 : 0); M(x, dy + 0.002, 0.0022, k < 0.7 ? 0.0046 : 0.003, BR); }
  // nose: the mesh has the shape; paint the side planes, nostrils and the shadow underneath
  const SN = css(skin, 0.91, [1, 0.96, 0.94]), SNN = css(skin, 0.72, [1, 0.88, 0.85]);
  MD(-0.0105, -0.012, 0.004, -nDy - 0.012, SN); MD(0.0105, -0.012, 0.004, -nDy - 0.012, SN, 1);
  M(-0.0068, nDy - 0.0082, 0.0042, 0.0024, SNN); M(0.0068, nDy - 0.0082, 0.0042, 0.0024, SNN);
  MD(0, nDy - 0.0112, 0.022, 0.003, SN);
  // mouth on the real lip line
  if (an.wideSmile) {
    const W2 = 0.047, top = (x) => mDy - 0.001 + Math.pow(Math.abs(x) / W2, 2.6) * 0.04;
    for (let x = -W2; x <= W2; x += 0.0007) { const t = top(x); M(x, t + 0.0016, 0.0016, 0.0032, '#3a1416'); if (Math.abs(x) < W2 * 0.86) { M(x, t - 0.0014, 0.0016, 0.0076, '#e6dfcf'); M(x, t - 0.009, 0.0016, 0.0022, '#3a1416'); } }
    for (let x = -W2 * 0.84; x <= W2 * 0.84; x += 0.0052) M(x, top(x) - 0.0014, 0.0015, 0.0076, '#a79f8c');
    M(-W2 - 0.002, top(W2) + 0.008, 0.0016, 0.008, SDD); M(W2 + 0.002, top(W2) + 0.008, 0.0016, 0.008, SDD);
  } else {
    for (let x = -0.024; x <= 0.024; x += 0.0007) {
      const k = Math.abs(x) / 0.024, up = 0.0052 * (1 - k * k) * (1 - 0.25 * gauss(x, 0, 0.004)), lo = 0.0074 * Math.sqrt(Math.max(0, 1 - k * k * 1.15));
      if (up > 0.0008) M(x, mDy + up, 0.0016, up, LIP);
      if (lo > 0.0008) { M(x, mDy - 0.0012, 0.0016, lo, LIPL); if (k < 0.45) M(x, mDy - 0.0028, 0.0016, 0.002, css(skin, 1.02, [1.1, 0.9, 0.9])); }
      if (k < 0.85) M(x, mDy + 0.0002 - 0.0006 * k, 0.0016, 0.001, LIPD);
    }
    M(-0.0255, mDy + 0.0004, 0.003, 0.003, SD); M(0.0255, mDy + 0.0004, 0.003, 0.003, SD);
    MD(0, mDy - 0.0095, 0.026, 0.0035, SD);
  }
  if (old) {
    M(0, 0.052, 0.06, 0.0016, SD); M(0, 0.043, 0.05, 0.0016, SD); M(0, 0.034, 0.042, 0.0016, SD);
    for (const s of [-1, 1]) { for (let k = 0; k <= 1; k += 0.05) M(s * (0.013 + k * 0.012), nDy - 0.006 - k * (nDy - mDy - 0.002), 0.0018, 0.003, SD); M(s * 0.05, 0.002, 0.008, 0.0016, SD); M(s * 0.05, -0.004, 0.006, 0.0016, SD); MD(s * EYE_X, -0.012, 0.022, 0.006, SD); }
  }
  if (o.beard) {
    const BA = css(hair, 1).replace('rgb', 'rgba').replace(')', ',0.5)');
    const x0 = Math.round(X(-0.075)), x1 = Math.round(X(0.075)), y0 = Math.round(Y(nDy - 0.004)), y1 = Math.round(Y(chinDy - 0.02));
    for (let j = y0; j < y1; j++) for (let i = x0; i < x1; i++) {
      const x = (i + 0.5 - 64) / FK, dy = EYE_Y ? (HY1 - (j + 0.5) / FKY) - EYE_Y : 0;
      const lips = !an.wideSmile && (x / 0.027) ** 2 + ((dy - mDy + 0.0012) / 0.0088) ** 2 < 1;
      const mous = dy > mDy + 0.002 && Math.abs(x) < 0.036 && dy < nDy - 0.012 - x * x * 6;
      const jaw = dy < mDy - 0.009 || Math.abs(x) > 0.026 + Math.max(0, dy - mDy) * 0.6;
      if (lips || !(mous || jaw) || (an.wideSmile && dy > mDy - 0.012 && Math.abs(x) < 0.05)) continue;
      if (o.beard === 'beard') R(i, j, 1, 1, (i * 3 + j) % 5 === 0 ? HD : HC); else if (dith(i, j)) R(i, j, 1, 1, BA);
    }
  }
  if (an.extraEye) eye(0, 0.041, false, 0, false);           // never blinks, never glances
  // hair is also painted under the hair shell so no scalp shows through
  if (o.hair !== 'bald') {
    for (let px = 0; px < 128; px++) {
      const x = (px + 0.5 - 64) / FK, r0 = Y(hairTop(o, an, x)), tip = h1(Math.floor(px / 2) * 3.1 + 7) * 4 + h1(px * 1.7) * 2, r = Math.round(r0 - 1 + tip * (o.hair === 'fringe' ? 1.3 : 0.8));
      R(px, 0, 1, Math.min(FACE_H, r), HC);
      if (!(px & 1)) R(px, r, 1, 2, css(skin, 0.7, [1, 0.93, 0.9]));                                   // thinning roots: the line is never a hard edge
      if (px % 3 === 0) R(px, Math.max(0, r - 12 - (px * 5) % 7), 1, 8, HD);
      if (px % 7 === 2) R(px, Math.max(0, r - 18), 1, 6, HL);
    }
    const br = Math.min(FACE_H, Math.round(Y(hairBack(o))));
    R(128, 0, 128, br, HC);
    for (let px = 128; px < 256; px += 3) R(px, 6 + (px * 5) % 21, 1, Math.max(2, br - 24 - (px * 3) % 17), HD);
    for (let px = 130; px < 256; px += 7) R(px, 12 + (px * 3) % 17, 1, 16, HL);
    if (br < FACE_H) { R(128, br, 128, FACE_H - br, SD); c.fillStyle = HC; for (let i = 128; i < 256; i += 2) c.fillRect(i, br, 1, 3); }
  } else {
    R(128, 0, 128, FACE_H, SD);
    if (old) { const HA = css(hair); c.fillStyle = HA; for (let j = Math.round(Y(0.03)); j < Y(-0.04); j++) for (let i = 0; i < 256; i++) { const side = i < 128 ? Math.abs(i - 63.5) / FK > 0.066 : true; if (side && dith(i, j)) c.fillRect(i, j, 1, 1); } }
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
const ARM_REST = (s) => ({ u: V(s * 0.2, -1, -0.02), f: V(s * 0.1, -1, 0.2), h: V(s * 0.03, -1, 0.16), palm: V(-s, 0.1, -0.25), curl: 1 });
const POSES = {
  stand: { arms: (s) => ARM_REST(s) },
  knock: { arms: (s) => (s > 0 ? { u: V(0.5, -0.78, 0.36), f: V(-0.16, 0.8, 0.58), h: V(-0.05, 1, 0.04), palm: V(0, 0, 1), curl: 0.12 } : ARM_REST(s)), lean: 0.05, headYaw: -0.08 },
  wave: { arms: (s) => (s > 0 ? { u: V(0.75, -0.62, 0.2), f: V(0.1, 1, 0.22), h: V(0.06, 1, 0.02), palm: V(0, 0, 1), curl: 0.18 } : ARM_REST(s)), headYaw: -0.1 },
  lean: { arms: (s) => ({ u: V(s * 0.5, -0.42, 0.75), f: V(-s * 0.12, 0.72, 0.68), h: V(0, 1, 0.06), palm: V(0, 0, 1), curl: 0.05 }), lean: 0.2, headPitch: -0.16, shrug: 0.012 },
  lookback: { arms: (s) => ARM_REST(s), yaw: 0.45, headYaw: 0.85, headPitch: 0.06 },
  shiver: { arms: (s) => ({ u: V(s * 0.3, -1, 0.3), f: V(-s * 0.9, 0.22, 0.42), h: V(-s * 0.85, 0.42, 0.1), palm: V(0, 0, -1), curl: 0.7 }), shrug: 0.03, lean: 0.07, tremble: 1, headPitch: 0.12 },
};
const BODY_KEYS = ['lean', 'yaw', 'headYaw', 'headPitch', 'shrug', 'tremble'];

// key poses used only by gestures (s > 0 is the figure's left arm, the one at +x)
const REST2 = (s) => ARM_REST(s);
Object.assign(POSES, {
  knockUp: { arms: (s) => (s > 0 ? { u: V(0.42, -0.8, 0.42), f: V(-0.22, 0.82, 0.5), h: V(-0.1, 0.95, 0.2), palm: V(-1, 0, -0.2), curl: 2.1 } : REST2(s)), lean: 0.04, headYaw: -0.06, yaw: 0.05 },
  knockHit: { arms: (s) => (s > 0 ? { u: V(0.4, -0.72, 0.56), f: V(-0.2, 0.6, 0.78), h: V(-0.08, 0.75, 0.62), palm: V(-1, 0, -0.2), curl: 2.1 } : REST2(s)), lean: 0.06, headYaw: -0.06, yaw: -0.1, headPitch: 0.04 },
  knockHardUp: { arms: (s) => (s > 0 ? { u: V(0.5, -0.55, 0.25), f: V(-0.25, 0.95, 0.2), h: V(-0.1, 1, 0.0), palm: V(-1, 0, -0.2), curl: 2.3 } : REST2(s)), lean: -0.02, shrug: 0.01, yaw: 0.14, headYaw: -0.14 },
  knockHardHit: { arms: (s) => (s > 0 ? { u: V(0.38, -0.6, 0.7), f: V(-0.18, 0.45, 0.88), h: V(-0.05, 0.5, 0.85), palm: V(-1, 0, -0.2), curl: 2.3 } : REST2(s)), lean: 0.13, headPitch: 0.05, yaw: -0.2, headYaw: 0.14 },
  waveA: { arms: (s) => (s > 0 ? { u: V(0.78, -0.58, 0.22), f: V(0.32, 1, 0.2), h: V(0.42, 1, 0.02), palm: V(0, 0, 1), curl: 0.15 } : REST2(s)), headYaw: -0.1, yaw: -0.05, shrug: 0.008 },
  waveB: { arms: (s) => (s > 0 ? { u: V(0.72, -0.62, 0.22), f: V(-0.22, 1, 0.22), h: V(-0.36, 1, 0.02), palm: V(0, 0, 1), curl: 0.15 } : REST2(s)), headYaw: -0.1 },
  peek: { arms: (s) => ({ u: V(s * 0.3, -0.1, 0.95), f: V(-s * 0.6, 0.8, 0.0), h: V(-s * 0.25, 0.8, 0.5), palm: V(-s, 0, 0.15), curl: 0.75 }), lean: 0.3, headPitch: -0.14, shrug: 0.012 },
  peekL: { arms: (s) => ({ u: V(s * 0.3, -0.1, 0.95), f: V(-s * 0.6, 0.8, 0.0), h: V(-s * 0.25, 0.8, 0.5), palm: V(-s, 0, 0.15), curl: 0.75 }), lean: 0.32, headPitch: -0.14, shrug: 0.012, yaw: 0.16, headYaw: 0.1 },
  peekR: { arms: (s) => ({ u: V(s * 0.3, -0.1, 0.95), f: V(-s * 0.6, 0.8, 0.0), h: V(-s * 0.25, 0.8, 0.5), palm: V(-s, 0, 0.15), curl: 0.75 }), lean: 0.32, headPitch: -0.14, shrug: 0.012, yaw: -0.16, headYaw: -0.1 },
  watch: { arms: (s) => (s < 0 ? { u: V(-0.3, -0.88, 0.38), f: V(0.8, 0.32, 0.5), h: V(0.9, 0.25, 0.3), palm: V(0, -0.75, -0.65), curl: 1.2 } : REST2(s)), headPitch: 0.42, headYaw: -0.12 },
  watchTurn: { arms: (s) => (s < 0 ? { u: V(-0.3, -0.86, 0.42), f: V(0.78, 0.4, 0.48), h: V(0.9, 0.3, 0.3), palm: V(0, -0.45, -0.9), curl: 1.2 } : REST2(s)), headPitch: 0.46, headYaw: -0.14 },
  bagReach: { arms: (s) => (s > 0 ? { u: V(0.3, -0.85, 0.42), f: V(-0.6, 0.72, 0.32), h: V(-0.6, 0.6, 0.2), palm: V(0.2, 0, -1), curl: 1.7 } : REST2(s)), headPitch: 0.18, headYaw: 0.2 },
  bagTug: { arms: (s) => (s > 0 ? { u: V(0.36, -0.8, 0.46), f: V(-0.52, 0.82, 0.22), h: V(-0.5, 0.75, 0.1), palm: V(0.2, 0, -1), curl: 1.9 } : REST2(s)), headPitch: 0.1, headYaw: 0.12, shrug: 0.022 },
  shiverA: { arms: (s) => ({ u: V(s * 0.24, -1, 0.34), f: V(-s * 0.9, 0.34, 0.4), h: V(-s * 0.8, 0.52, 0.1), palm: V(0, 0, -1), curl: 0.8 }), shrug: 0.036, lean: 0.1, yaw: 0.05, headYaw: 0.1, tremble: 1.1, headPitch: 0.16 },
  shiverB: { arms: (s) => ({ u: V(s * 0.36, -1, 0.24), f: V(-s * 0.9, s > 0 ? 0.02 : 0.24, 0.44), h: V(-s * 0.88, s > 0 ? 0.2 : 0.4, 0.1), palm: V(0, 0, -1), curl: 0.62 }), shrug: 0.026, lean: 0.06, yaw: -0.05, headYaw: -0.12, tremble: 0.7, headPitch: 0.08 },
  // a start is never symmetrical: one hand flies up in front of the face, the other to the chest
  startle: { arms: (s) => (s > 0 ? { u: V(0.5, -0.7, 0.55), f: V(-0.28, 0.78, 0.55), h: V(-0.1, 0.9, 0.35), palm: V(0, 0, 1), curl: 0.3 } : { u: V(-0.42, -0.95, 0.12), f: V(0.55, 0.3, 0.75), h: V(0.5, 0.55, 0.45), palm: V(0.1, 0, 1), curl: 0.5 }), lean: -0.16, yaw: 0.14, headYaw: -0.12, shrug: 0.04, headPitch: -0.08, tremble: 0.5 },
  startleHold: { arms: (s) => (s > 0 ? { u: V(0.28, -0.98, 0.22), f: V(-0.72, 0.5, 0.45), h: V(-0.8, 0.4, 0.05), palm: V(0, 0, -1), curl: 0.7 } : { u: V(-0.3, -1, 0.05), f: V(0.1, -0.6, 0.75), h: V(0.1, -0.35, 0.8), palm: V(0.2, -0.9, 0.3), curl: 0.9 }), lean: -0.06, yaw: 0.08, headYaw: -0.06, shrug: 0.028, headPitch: 0.04, tremble: 0.25 },
  lookL: { arms: (s) => REST2(s), yaw: 0.28, headYaw: 0.8 },
  lookR: { arms: (s) => REST2(s), yaw: -0.28, headYaw: -0.8 },
  lookUp: { arms: (s) => REST2(s), headPitch: -0.32, headYaw: 0.15 },
});
// gestures: [time (s), pose, 'hit' = accelerate into this key]; events: [time, name, data]
const GESTURES = {
  knock: { keys: [[0, 'stand'], [0.45, 'knockUp'], [0.57, 'knockHit', 'hit'], [0.72, 'knockUp'], [0.84, 'knockHit', 'hit'], [0.99, 'knockUp'], [1.11, 'knockHit', 'hit'], [1.4, 'knockUp'], [2.1, 'stand']], events: [[0.57, 'knock', 1], [0.84, 'knock', 1], [1.11, 'knock', 1]] },
  knockHard: { keys: [[0, 'stand'], [0.4, 'knockHardUp'], [0.5, 'knockHardHit', 'hit'], [0.68, 'knockHardUp'], [0.78, 'knockHardHit', 'hit'], [0.96, 'knockHardUp'], [1.06, 'knockHardHit', 'hit'], [1.24, 'knockHardUp'], [1.34, 'knockHardHit', 'hit'], [1.7, 'knockHardUp'], [2.3, 'stand']], events: [[0.5, 'knock', 2], [0.78, 'knock', 2], [1.06, 'knock', 2], [1.34, 'knock', 2]] },
  wave: { keys: [[0, 'stand'], [0.5, 'waveA'], [0.78, 'waveB'], [1.06, 'waveA'], [1.34, 'waveB'], [1.62, 'waveA'], [1.9, 'waveB'], [2.7, 'stand']], events: [[0.3, 'cloth', 0]] },
  peekGlass: { keys: [[0, 'stand'], [0.9, 'peek'], [1.8, 'peek'], [2.5, 'peekL'], [3.3, 'peekL'], [4.1, 'peekR'], [4.9, 'peekR'], [5.5, 'peek'], [6.4, 'stand']], events: [[0.5, 'cloth', 0], [0.9, 'knock', 0]] },
  shiver: { loop: true, keys: [[0, 'shiver'], [0.45, 'shiverA'], [0.85, 'shiver'], [1.3, 'shiverB'], [1.7, 'shiverA'], [2.2, 'shiverA'], [2.65, 'shiverB'], [3.2, 'shiver']], events: [[0.2, 'breath', { phase: 'shiver' }], [1.3, 'cloth', 0]] },
  checkWatch: { keys: [[0, 'stand'], [0.7, 'watch'], [1.5, 'watch'], [1.9, 'watchTurn'], [2.7, 'watchTurn'], [3.5, 'stand']], events: [[0.3, 'cloth', 0]] },
  adjustBag: { keys: [[0, 'stand'], [0.6, 'bagReach'], [0.85, 'bagTug'], [1.1, 'bagReach'], [1.32, 'bagTug'], [1.7, 'bagReach'], [2.4, 'stand']], events: [[0.85, 'cloth', 1], [1.32, 'cloth', 1]] },
  startle: { keys: [[0, 'stand'], [0.14, 'startle', 'hit'], [0.55, 'startle'], [1.1, 'startleHold'], [1.9, 'startleHold'], [2.7, 'stand']], events: [[0.05, 'breath', { phase: 'gasp' }], [0.1, 'cloth', 2]] },
  lookAround: { keys: [[0, 'stand'], [0.8, 'lookL'], [1.9, 'lookL'], [3.0, 'lookR'], [4.1, 'lookR'], [4.9, 'lookUp'], [5.6, 'lookUp'], [6.4, 'stand']], events: [] },
};
// every name setMotion() accepts
export const MOTIONS = [...new Set([...Object.keys(MOTION_CLIPS), ...Object.keys(GESTURES)])];



// ---------------------------------------------------------------- limb parameters on the base mesh
const v3 = (a) => new THREE.Vector3(a[0], a[1], a[2]);
const LIMB = {};
for (const s of [1, -1]) {
  const sx = s > 0 ? 'L' : 'R';
  const Sh = v3(jointOf(`upperarm01.${sx}`)), El = v3(jointOf(`lowerarm01.${sx}`)), Wr = v3(jointOf(`wrist.${sx}`));
  const Hp = v3(jointOf(`upperleg01.${sx}`)), Kn = v3(jointOf(`lowerleg01.${sx}`)), An = v3(jointOf(`foot.${sx}`));
  LIMB[s] = { Sh, El, Wr, Hp, Kn, An, dU: El.clone().sub(Sh).normalize(), dF: Wr.clone().sub(El).normalize(), LU: El.distanceTo(Sh), LF: Wr.distanceTo(El),
    dT: Kn.clone().sub(Hp).normalize(), dS: An.clone().sub(Kn).normalize(), LT: Kn.distanceTo(Hp), LS: An.distanceTo(Kn) };
}
const T_ARM = new Float32Array(NV), T_LEG = new Float32Array(NV);
{ const p = new THREE.Vector3();
  for (let i = 0; i < NV; i++) {
    p.set(BASE_P[i * 3], BASE_P[i * 3 + 1], BASE_P[i * 3 + 2]);
    const L = LIMB[p.x >= 0 ? 1 : -1];
    const tu = clamp01(p.clone().sub(L.Sh).dot(L.dU) / L.LU), tf = Math.max(0, Math.min(1.5, p.clone().sub(L.El).dot(L.dF) / L.LF));
    T_ARM[i] = lerp(tu, 1 + tf, clamp01(A.low[i] * 1.5 - 0.25));
    const tt = clamp01(p.clone().sub(L.Hp).dot(L.dT) / L.LT), ts = Math.max(0, Math.min(1.3, p.clone().sub(L.Kn).dot(L.dS) / L.LS));
    T_LEG[i] = lerp(tt, 1 + ts, clamp01(A.shin[i] * 1.5 - 0.25));
  } }
const HEM_Y = 0.9;                                   // where upper garments end
const THICK = { shirt: 0.004, cardigan: 0.008, hoodie: 0.014, jacket: 0.015, coat: 0.018 };

function computeNormals(P, tris, N, count) {
  N.fill(0, 0, count * 3);
  for (let t = 0; t < tris.length; t += 3) {
    const a = tris[t] * 3, b = tris[t + 1] * 3, c = tris[t + 2] * 3;
    const ux = P[b] - P[a], uy = P[b + 1] - P[a + 1], uz = P[b + 2] - P[a + 2], vx = P[c] - P[a], vy = P[c + 1] - P[a + 1], vz = P[c + 2] - P[a + 2];
    const nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx;
    for (const k of [a, b, c]) { N[k] += nx; N[k + 1] += ny; N[k + 2] += nz; }
  }
  for (let i = 0; i < count * 3; i += 3) { const l = Math.hypot(N[i], N[i + 1], N[i + 2]) || 1; N[i] /= l; N[i + 1] /= l; N[i + 2] /= l; }
}

const _n = new THREE.Vector3(), _n2 = new THREE.Vector3();

export function buildFigure(opts = {}, kit) {
  const o = { ...FIGURE_DEFAULTS, ...opts, anomalies: undefined };
  const an = { ...FIGURE_DEFAULTS.anomalies, ...(opts.anomalies || {}) };
  o.anomalies = an;
  const { M, T } = kit;
  const id = ++uid;
  const seed = o.seed ?? id * 7.31 + 0.137;
  let rs = Math.floor(seed * 9973) >>> 0;
  const rnd = () => { rs = (rs + 0x6d2b79f5) | 0; let t = Math.imul(rs ^ (rs >>> 15), 1 | rs); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  const old = o.age === 'old', heavy = o.build === 'heavy', slim = o.build === 'slim';
  const TH = THICK[o.clothing] ?? 0.008;
  const skinC = raw(o.skin), hairC = raw(o.hairColor), clothC = raw(o.clothColor || CLOTH_DEFAULT[o.clothing] || '#5b6a80');
  const trouserC = raw(o.trouserColor), shoeC = raw(o.shoeColor);
  const glow = (c, k) => c.clone().multiplyScalar(k);
  const FO = { fig: true, char: true };

  // ================= 1. rest shape of this person =================
  const extraF = Math.max(0, Math.round(an.fingers) - 5);
  const MAXV = NV + 1200;
  const P = new Float32Array(MAXV * 3), N = new Float32Array(MAXV * 3), WI = new Uint8Array(MAXV * 4), WW = new Float32Array(MAXV * 4);
  const uvSrc = new Int32Array(MAXV), baseOf = new Int32Array(MAXV);
  P.set(BASE_P); WI.set(HB.boneIndex); WW.set(HB.boneWeight);
  for (let i = 0; i < NV; i++) { uvSrc[i] = i; baseOf[i] = i; }
  let nV = NV;
  const heads = HB.bones.map((b) => v3(b.head));
  const baseTris = Array.from(HB.indices);
  // chest: the base mesh has a bust; flatten it by (1 - bust)
  for (let i = 0; i < NV; i++) {
    const y = P[i * 3 + 1], z = P[i * 3 + 2];
    if (z > 0.1 && A.arm[i] < 0.3) P[i * 3 + 2] = z - (z - 0.1) * (1 - clamp01(o.bust)) * 0.72 * ss(1.1, 1.19, y) * ss(1.41, 1.33, y);
  }
  // anomaly: arms too long (stretch the rest pose along upper arm and forearm)
  {                      // arms: the base is ~5% short of the canon; armLength 1.3 puts the hands at the knees
    const k = 1.05 * (1 + (an.armLength - 1) * 1.9) - 1, p = new THREE.Vector3();
    for (let i = 0; i < NV; i++) {
      if (A.arm[i] < 0.01) continue;
      const L = LIMB[A.side[i] >= 0 ? 1 : -1], a = clamp01(A.arm[i]), b = clamp01(A.low[i]), h = clamp01(A.hand[i]);
      p.set(P[i * 3], P[i * 3 + 1], P[i * 3 + 2]);
      const pu = Math.max(0, Math.min(L.LU, p.clone().sub(L.Sh).dot(L.dU))), pf = Math.max(0, Math.min(L.LF, p.clone().sub(L.El).dot(L.dF)));
      p.addScaledVector(L.dU, k * ((a - b) * pu + b * L.LU)).addScaledVector(L.dF, k * ((b - h) * pf + h * L.LF));
      P[i * 3] = p.x; P[i * 3 + 1] = p.y; P[i * 3 + 2] = p.z;
    }
    HB.bones.forEach((b, i) => { if ((CLS[i] !== 'arm' && CLS[i] !== 'hand') || b.name.startsWith('upperarm') || !SIDE[i]) return; const L = LIMB[SIDE[i]]; heads[i].addScaledVector(L.dU, k * L.LU); if (CLS[i] === 'hand') heads[i].addScaledVector(L.dF, k * L.LF); });
  }
  // build: real proportions per region (trunk girth, belly depth, shoulder and hip width, limb girth, neck, jowls)
  const BK = heavy ? 1 : slim ? -0.6 : 0;
  if (BK) {
    const hb = (n) => heads[BI[n]], shX = Math.abs(hb('upperarm01.L').x), hipX = Math.abs(hb('upperleg01.L').x), kSh = BK * (heavy ? 0.035 : 0.07), kHip = BK * 0.1, p = new THREE.Vector3(), ax = new THREE.Vector3(), c = new THREE.Vector3();
    const radial = (i, a, b, k) => { ax.copy(b).sub(a); const u = clamp01(p.set(P[i * 3], P[i * 3 + 1], P[i * 3 + 2]).sub(a).dot(ax) / ax.lengthSq()); c.copy(a).addScaledVector(ax, u); for (let j = 0; j < 3; j++) P[i * 3 + j] = c.getComponent(j) + (P[i * 3 + j] - c.getComponent(j)) * k; };
    for (let i = 0; i < NV; i++) {
      const x = P[i * 3], y = P[i * 3 + 1], z = P[i * 3 + 2], s = A.side[i] >= 0 ? 1 : -1, S = s > 0 ? 'L' : 'R';
      const a = clamp01(A.arm[i] * 2), l = clamp01(A.leg[i] * 1.5), hd = clamp01(A.head[i] + A.neck[i]), t = (1 - a) * (1 - l) * (1 - hd);
      P[i * 3] = x + BK * (0.07 + 0.08 * gauss(y, 1.05, 0.16)) * x * t + s * kSh * shX * a + s * kHip * hipX * l;
      P[i * 3 + 2] = z + BK * (0.07 + 0.2 * gauss(y, 1.08, 0.15)) * (z - 0.02) * t * (z > 0.02 ? 1 : 0.55);
      if (a > 0) radial(i, ...(A.low[i] > 0.5 ? [hb('lowerarm01.' + S), hb('wrist.' + S)] : [hb('upperarm01.' + S), hb('lowerarm01.' + S)]).map((h) => h.clone().setX(h.x + s * kSh * shX)), 1 + BK * 0.15 * a * (1 - clamp01(A.hand[i] * 2)));
      if (l > 0) radial(i, ...(A.shin[i] > 0.5 ? [hb('lowerleg01.' + S), hb('foot.' + S)] : [hb('upperleg01.' + S), hb('lowerleg01.' + S)]).map((h) => h.clone().setX(h.x + s * kHip * hipX)), 1 + BK * (A.shin[i] > 0.5 ? 0.09 : 0.14) * l * (1 - clamp01(A.foot[i] * 2)));
      const nkw = A.neck[i] * (1 - A.head[i]);
      if (nkw > 0) { P[i * 3] *= 1 + BK * 0.12 * nkw; P[i * 3 + 2] += BK * 0.1 * nkw * (P[i * 3 + 2] - 0.0); }
      if (A.head[i] > 0.5 && y < EYE_Y) P[i * 3] *= 1 + BK * 0.06 * ss(EYE_Y, EYE_Y - 0.09, y);
    }
    HB.bones.forEach((b, i) => { if (!SIDE[i] || b.name.startsWith('clavicle')) return; if (CLS[i] === 'arm' || CLS[i] === 'hand') heads[i].x += SIDE[i] * kSh * shX; if (CLS[i] === 'leg' || CLS[i] === 'foot') heads[i].x += SIDE[i] * kHip * hipX; });
  }
  // a face of one's own: small seeded differences in the bones and the soft parts (the features stay on the same landmarks)
  const fc = (k, n) => (o.face && o.face[k] !== undefined ? o.face[k] : h1(seed * 1.37 + n * 11.9) * 2 - 1);
  const F = { jaw: fc('jaw', 1), cheek: fc('cheek', 2), nose: fc('nose', 3), noseW: fc('noseW', 4), brow: fc('brow', 5), chin: fc('chin', 6) };
  for (let i = 0; i < NV; i++) {
    if (A.head[i] < 0.5 || HB.eye[i]) continue;
    let x = P[i * 3], y = P[i * 3 + 1], z = P[i * 3 + 2]; const ax = Math.abs(x), fr = ss(HEAD_ZC, HEAD_ZC + 0.05, z), sx2 = Math.sign(x), cy = EYE_Y - 0.03;
    const low = ss(EYE_Y - 0.02, MOUTH_Y - 0.01, y);
    x *= 1 + F.jaw * 0.075 * low;                                                                    // jaw width
    x += sx2 * F.cheek * 0.0035 * gauss(ax, 0.05, 0.022) * gauss(y, cy - 0.004, 0.016) * fr;            // cheekbones
    z -= (old ? 0.005 : slim ? 0.003 : 0) * gauss(ax, 0.044, 0.016) * gauss(y, MOUTH_Y + 0.018, 0.018) * fr;   // hollow cheeks
    if (old) { x += sx2 * 0.0035 * gauss(ax, 0.046, 0.014) * gauss(y, MOUTH_Y - 0.022, 0.014) * fr; y -= 0.002 * gauss(ax, 0.04, 0.016) * gauss(y, MOUTH_Y - 0.015, 0.016) * fr; }   // jowls
    const ng = gauss(x, 0, 0.014) * fr;
    z += ng * ((F.nose * 0.0038 + (old ? 0.0028 : 0)) * gauss(y, NOSE_Y + 0.003, 0.014) + F.nose * 0.002 * gauss(y, NOSE_Y + 0.022, 0.012));
    if (ax < 0.022) x *= 1 + (F.noseW * 0.17 + (old ? 0.06 : 0)) * gauss(y, NOSE_Y - 0.002, 0.011) * fr;
    z += (F.brow * 0.5 + 0.2) * 0.003 * gauss(y, EYE_Y + 0.02, 0.008) * ss(0.045, 0.03, ax) * fr;
    z += F.chin * 0.0045 * gauss(y, HY0 + 0.022, 0.014) * gauss(ax, 0, 0.022) * fr;
    P[i * 3] = x; P[i * 3 + 1] = y; P[i * 3 + 2] = z;
  }
  computeNormals(P, baseTris, N, NV);
  // clothing and build: inflate the covered regions along the normal
  const gUp = new Float32Array(NV), breathW = new Float32Array(MAXV);
  for (let i = 0; i < NV; i++) {
    const y = P[i * 3 + 1], arm = clamp01(A.arm[i]);
    const torsoT = clamp01(1 - A.neck[i] * 2.2) * ss(HEM_Y - 0.03, HEM_Y + 0.02, y), armT = clamp01(1 - A.hand[i] * 2.5) * ss(1.96, 1.86, T_ARM[i]);
    const up = lerp(torsoT, armT, clamp01(arm * 2)), shoe = clamp01(A.foot[i] * 2);
    const low = (1 - up) * (1 - shoe) * (y < HEM_Y + 0.03 ? 1 : 0) * (1 - clamp01(arm * 2));
    gUp[i] = up;
    let d = up * (TH * lerp(1, 0.45, clamp01(arm * 2)) + (heavy ? 0.004 : slim ? -0.002 : 0)) + low * (0.006 + (heavy ? 0.003 : slim ? -0.002 : 0)) + shoe * 0.007;      // sleeves are thinner than the body of a garment
    if (heavy && A.head[i] > 0.5 && y < EYE_Y - 0.03) d += 0.005;
    if (heavy) d += A.neck[i] * (1 - A.head[i]) * 0.006;
    P[i * 3] += N[i * 3] * d; P[i * 3 + 1] += N[i * 3 + 1] * d; P[i * 3 + 2] += N[i * 3 + 2] * d;
    if (heavy && arm < 0.3) P[i * 3 + 2] += 0.035 * gauss(y, 1.06, 0.13) * clamp01(N[i * 3 + 2] + 0.35);
    breathW[i] = (1 - arm) * (1 - clamp01(A.neck[i] * 2)) * gauss(y, 1.3, 0.13) * clamp01(N[i * 3 + 2] + 0.2);
  }
  computeNormals(P, baseTris, N, NV);
  // light the face like soft flesh, not like carved planes: normals lean towards those of a smooth head, most around the nose
  // hair: normals turned a little towards the front, so the stepped light does not cut it into a dark cap with a pale window
  const N0 = N.slice(0, NV * 3);
  for (let i = 0; i < NV; i++) { if (A.head[i] < 0.5) continue; const fr = ss(HEAD_ZC - 0.05, HEAD_ZC + 0.05, P[i * 3 + 2]); _n.set(N0[i * 3], N0[i * 3 + 1] * (1 - 0.5 * fr), N0[i * 3 + 2] + 0.9 * fr).normalize(); N0[i * 3] = _n.x; N0[i * 3 + 1] = _n.y; N0[i * 3 + 2] = _n.z; }
  for (let i = 0; i < NV; i++) {
    if (A.head[i] < 0.5 || HB.eye[i]) continue;
    const x = P[i * 3], y = P[i * 3 + 1], z = P[i * 3 + 2], fr = ss(HEAD_ZC - 0.03, HEAD_ZC + 0.05, z); if (fr <= 0) continue;
    _n.set(x / 0.0058, (y - (EYE_Y - 0.01)) / 0.022, (z - HEAD_ZC + 0.04) / 0.0095).normalize();
    const k = fr * (0.5 + 0.2 * gauss(x, 0, 0.022) * gauss(y, NOSE_Y + 0.008, 0.03));
    _n.multiplyScalar(k).add(_n2.set(N[i * 3], N[i * 3 + 1], N[i * 3 + 2]).multiplyScalar(1 - k)).normalize();
    N[i * 3] = _n.x; N[i * 3 + 1] = _n.y; N[i * 3 + 2] = _n.z;
  }

  // triangles of the figure: [a, b, c, material]  (0 body atlas, 1 head, 2 hair)
  const tris = [];
  const isHeadTri = (a, b, c) => (A.head[a] > 0.5) + (A.head[b] > 0.5) + (A.head[c] > 0.5) >= 2;
  for (let t = 0; t < baseTris.length; t += 3) tris.push([baseTris[t], baseTris[t + 1], baseTris[t + 2], isHeadTri(baseTris[t], baseTris[t + 1], baseTris[t + 2]) ? 1 : 0]);
  const addVert = (src, x, y, z, nx, ny, nz) => { const i = nV++; P[i * 3] = x; P[i * 3 + 1] = y; P[i * 3 + 2] = z; N[i * 3] = nx; N[i * 3 + 1] = ny; N[i * 3 + 2] = nz; for (let j = 0; j < 4; j++) { WI[i * 4 + j] = WI[src * 4 + j]; WW[i * 4 + j] = WW[src * 4 + j]; } uvSrc[i] = src; baseOf[i] = src; return i; };
  // anomaly: extra fingers, grown next to the little finger and skinned like it
  for (let e = 1; e <= extraF; e++) for (const s of [1, -1]) {
    const sx = s > 0 ? 'L' : 'R', off = heads[BI[`finger5-1.${sx}`]].clone().sub(heads[BI[`finger4-1.${sx}`]]).multiplyScalar(0.98 * e);
    const map = new Map();
    for (let t = 0; t < baseTris.length; t += 3) {
      const tv = [baseTris[t], baseTris[t + 1], baseTris[t + 2]];
      if (!tv.every((v) => A.pinky[v] * s > 0.45)) continue;
      const nv = tv.map((v) => { if (!map.has(v)) map.set(v, addVert(v, P[v * 3] + off.x, P[v * 3 + 1] + off.y, P[v * 3 + 2] + off.z, N[v * 3], N[v * 3 + 1], N[v * 3 + 2])); return map.get(v); });
      tris.push([nv[0], nv[1], nv[2], 0]);
    }
  }
  // hair: a shell grown from the scalp, following the same hairline as the face texture
  if (o.hair !== 'bald') {
    const th = { short: 0.011, fringe: 0.017, sidepart: 0.015, long: 0.017, bun: 0.01 }[o.hair] ?? 0.011;
    const covered = (v) => {
      const x = P[v * 3], dy = P[v * 3 + 1] - EYE_Y, z = P[v * 3 + 2];
      if (Math.abs(x) > HX - 0.013 && o.hair !== 'long') return false;             // ears stay out
      return z > HEAD_ZC - 0.012 ? dy > hairTop(o, an, x) + 0.002 : dy > hairBack(o);
    };
    const map = new Map();
    for (const [a, b, c, m] of tris.slice()) {
      if (m !== 1 || !(covered(a) || covered(b) || covered(c))) continue;
      const nv = [a, b, c].map((v) => {
        if (!map.has(v)) {
          const cov = covered(v), y = P[v * 3 + 1];
          // thin at the hairline, full above it, with uneven locks: hair, not a helmet
          const fr = P[v * 3 + 2] > HEAD_ZC - 0.012, edge = y - EYE_Y - (fr ? hairTop(o, an, P[v * 3]) : hairBack(o));
          if (o.cap && y > EYE_Y + 0.05) { map.set(v, addVert(v, P[v * 3] - N0[v * 3] * 0.004, y - N0[v * 3 + 1] * 0.004, P[v * 3 + 2] - N0[v * 3 + 2] * 0.004, N0[v * 3], N0[v * 3 + 1], N0[v * 3 + 2])); return map.get(v); }      // pressed flat under the cap
          const lock = 0.72 + 0.56 * h1(v * 0.731 + seed);
          let d = cov ? (0.0022 + (th - 0.0022) * ss(0, o.hair === 'fringe' ? 0.012 : 0.032, edge)) * lock + 0.006 * ss(EYE_Y + 0.06, HY1, y) : -0.006;
          if (cov && o.hair === 'sidepart' && P[v * 3] > 0) d += 0.005;
          if (cov && o.hair === 'long' && y < EYE_Y) d += 0.006;
          map.set(v, addVert(v, P[v * 3] + N0[v * 3] * d, y + N0[v * 3 + 1] * d, P[v * 3 + 2] + N0[v * 3 + 2] * d + (cov && o.hair === 'fringe' && P[v * 3 + 2] > HEAD_ZC + 0.05 ? 0.004 : 0), N0[v * 3], N0[v * 3 + 1], N0[v * 3 + 2]));
        }
        return map.get(v);
      });
      tris.push([nv[0], nv[1], nv[2], 2]);
    }
  }

  // ================= 2. render vertices, charts and UVs =================
  let BX = 0, BY1 = 0;
  for (let i = 0; i < NV; i++) if (A.head[i] <= 0.5) { BX = Math.max(BX, Math.abs(P[i * 3])); BY1 = Math.max(BY1, P[i * 3 + 1]); }
  BX += 0.012 + extraF * 0.03; BY1 += 0.01;
  const rvMap = new Map(), rvSrc = [], rvUV = [], index = [[], [], []];
  const rv = (v, chart) => {
    const key = v * 8 + chart;
    if (rvMap.has(key)) return rvMap.get(key);
    const r = rvSrc.length; rvSrc.push(v); rvMap.set(key, r);
    const s = uvSrc[v], x = P[s * 3], y = P[s * 3 + 1];
    if (chart < 2) { const u = clamp01(x / BX * 0.5 + 0.5); rvUV.push(chart === 0 ? 0.002 + u * 0.496 : 0.502 + (1 - u) * 0.496, clamp01(y / BY1)); }
    else if (chart < 4) { const u = clamp01(x / HX * 0.5 + 0.5); rvUV.push(chart === 2 ? 0.002 + u * 0.496 : 0.502 + (1 - u) * 0.496, clamp01((y - HY0) / (HY1 - HY0))); }
    else {                                            // hair: strands run from the crown down, front and back sheets
      const r2 = Math.hypot(x, y - EYE_Y, P[s * 3 + 2] - HEAD_ZC) || 1, u = clamp01(x / HX * 0.5 + 0.5);
      rvUV.push(chart === 4 ? 0.02 + u * 0.46 : 0.52 + (1 - u) * 0.46, 1 - Math.acos(Math.max(-1, Math.min(1, (y - EYE_Y) / r2))) / Math.PI);
    }
    return r;
  };
  const atlasTris = [];
  for (const [a, b, c, m] of tris) {
    const ux = P[b * 3] - P[a * 3], uy = P[b * 3 + 1] - P[a * 3 + 1], vx = P[c * 3] - P[a * 3], vy = P[c * 3 + 1] - P[a * 3 + 1];
    const front = ux * vy - uy * vx >= 0;
    const chart = m * 2 + (front ? 0 : 1);
    const r = [rv(a, chart), rv(b, chart), rv(c, chart)];
    index[m].push(r[0], r[1], r[2]);
    if (m === 0) atlasTris.push(r);
  }
  const nR = rvSrc.length;

  // ================= 3. textures =================
  const keys = [];
  const reg = (k, t) => { T[k] = { low: t, hi: t, px: t }; keys.push(k); return k; };
  const kFace = {};
  for (const m of ['o', 'h', 'b']) kFace[m] = reg(`face${id}${m}`, canvasTexture(FACE_W, (c) => drawFace(c, o, an, m), FACE_H));
  const kHair = reg(`hair${id}`, canvasTexture(128, (c) => {      // greyscale strands, tinted by the hair colour
    for (let x = 0; x < 128; x++) {
      const lk = h1(Math.floor(x / 5) * 1.9 + seed), b0 = 0.62 + 0.2 * lk + 0.16 * h1(x * 2.3 + seed);
      for (let y = 0; y < 64; y++) { const sh = 0.1 * Math.exp(-(((y - 15 - lk * 5) / 5) ** 2)), cut = h1(x * 7.7 + Math.floor((y + lk * 20) / 9) * 3.3) > 0.82 ? -0.16 : 0; const g = Math.round(255 * clamp01(b0 + sh + cut + (y > 40 ? -0.06 : 0))); c.fillStyle = `rgb(${g},${g},${g})`; c.fillRect(x, y, 1, 1); }
    }
  }, 64));
  // body atlas: rasterise the mesh into the texture so every pixel knows which part of the body it is on
  const AW = 512, AH = 512, NA = 11;
  const kBody = reg(`body${id}`, canvasTexture(AW, (c) => {
    const tc = document.createElement('canvas'); tc.width = 128; tc.height = 64;
    const tcx = tc.getContext('2d', { willReadFrequently: true }); drawTorso(tcx, o, rnd);
    const TC = tcx.getImageData(0, 0, 128, 64).data;
    const buf = new Float32Array(AW * AH * NA), cover = new Uint8Array(AW * AH);
    const at = (r) => { const v = rvSrc[r], s = uvSrc[v]; return [clamp01(A.arm[s]), clamp01(A.hand[s]), clamp01(A.leg[s]), clamp01(A.foot[s]), clamp01(A.neck[s]), T_ARM[s], T_LEG[s], Math.abs(N[v * 3 + 2]), gUp[s], P[s * 3], P[s * 3 + 1]]; };
    for (const r of atlasTris) {
      const a = r.map(at), px = r.map((k) => rvUV[k * 2] * AW), py = r.map((k) => (1 - rvUV[k * 2 + 1]) * AH);
      const area = (px[1] - px[0]) * (py[2] - py[0]) - (px[2] - px[0]) * (py[1] - py[0]);
      if (Math.abs(area) < 1e-6) continue;
      const x0 = Math.max(0, Math.floor(Math.min(...px) - 1)), x1 = Math.min(AW - 1, Math.ceil(Math.max(...px) + 1)), y0 = Math.max(0, Math.floor(Math.min(...py) - 1)), y1 = Math.min(AH - 1, Math.ceil(Math.max(...py) + 1));
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
        const qx = x + 0.5, qy = y + 0.5;
        let w0 = ((px[1] - qx) * (py[2] - qy) - (px[2] - qx) * (py[1] - qy)) / area, w1 = ((px[2] - qx) * (py[0] - qy) - (px[0] - qx) * (py[2] - qy)) / area, w2 = 1 - w0 - w1;
        const e = -0.6 / Math.sqrt(Math.abs(area));                         // a little bleed past the edges
        if (w0 < e || w1 < e || w2 < e) continue;
        const inside = w0 >= 0 && w1 >= 0 && w2 >= 0, k = y * AW + x;
        if (cover[k] === 2 || (cover[k] === 1 && !inside)) continue;
        cover[k] = inside ? 2 : 1;
        for (let j = 0; j < NA; j++) buf[k * NA + j] = a[0][j] * w0 + a[1][j] * w1 + a[2][j] * w2;
      }
    }
    const tones = (col) => [rgb(col), rgb(col, 0.8), rgb(col, 0.6), rgb(col, 1.14)];
    const CL = tones(clothC), TR = tones(trouserC), SH = tones(shoeC), SK = [rgb(skinC), rgb(skinC, 0.84, [1, 0.95, 0.93]), rgb(skinC, 0.66, [1, 0.9, 0.88]), rgb(skinC, 1.08)];
    const INNER = tones(o.scarf ? raw(o.scarf) : raw(o.shirtColor)), knit = o.clothing === 'cardigan' || o.clothing === 'hoodie', TWD = 0.2 + TH;
    const img = c.getImageData(0, 0, AW, AH), D = img.data;
    for (let y = 0; y < AH; y++) for (let x = 0; x < AW; x++) {
      const k = y * AW + x; if (!cover[k]) continue;
      const b = k * NA, arm = buf[b], hand = buf[b + 1], foot = buf[b + 3], neck = buf[b + 4], tA = buf[b + 5], tL = buf[b + 6], nz = buf[b + 7], up = buf[b + 8], bx = buf[b + 9], by = buf[b + 10];
      const back = x >= AW / 2, dz = ((x + y) & 1) === 0;
      let col, tone = 0;
      if (foot > 0.5 || (tL > 1.93 && by < 0.2)) { col = SH; tone = by < 0.02 ? 2 : (by < 0.05 && dz) ? 1 : 0; }
      else if (arm > 0.5 && tA > 1.9) { col = SK; tone = 0; }
      else if (arm > 0.5) {                                                    // sleeve
        col = CL; tone = (knit ? ((x % 4 === 0 && y % 2 === 0) || (x % 4 === 2 && y % 2 === 1)) : ((x * 7 + y * 13) % 11 === 0)) ? 1 : 0;
        if (Math.abs(tA - 0.95) < 0.014 || Math.abs(tA - 1.06) < 0.012 || (Math.abs(tA - 1.13) < 0.01 && dz) || (Math.abs(tA - 0.2) < 0.012 && dz)) tone = 2;
        if (tA > 1.82) tone = knit ? ((x & 1) ? 1 : 0) : 0; if (tA > 1.8 && tA < 1.82) tone = 1;
      } else if (neck < 0.45 && by > HEM_Y - 0.014) {                                                    // torso: sample the painted garment
        const u = clamp01(bx / TWD * 0.5 + 0.5), row = Math.max(0, Math.min(63, Math.floor((1.51 - by) / (1.51 - (HEM_Y - 0.02)) * 64)));
        const cx = back ? 64 + Math.min(63, Math.floor((1 - u) * 64)) : Math.min(63, Math.floor(u * 64)), q = (row * 128 + cx) * 4;
        col = [[TC[q], TC[q + 1], TC[q + 2]]]; tone = 0;
      } else if (by > 1.3 && by < (o.clothing === 'shirt' ? 1.452 : 1.474) + bx * bx * 2) { col = o.clothing === 'hoodie' || o.clothing === 'shirt' ? CL : INNER; tone = dz ? 1 : 0; }
      else if (by > 1.3) { col = SK; tone = by > EYE_Y - 0.16 ? (dz ? 1 : 2) : by > 1.47 ? 1 : 0; }
      else {                                                                    // trousers
        col = o.clothing === 'coat' && by > 0.58 ? CL : TR; tone = ((x * 5 + y * 11) % 13 === 0) ? 1 : 0;
        if (Math.abs(tL - 0.95) < 0.012 || Math.abs(tL - 1.05) < 0.012 || (Math.abs(tL - 0.1) < 0.012 && dz)) tone = 1;
        if (tL > 1.86 && tL < 1.885) tone = 2;
        if (o.clothing === 'shirt' && by > HEM_Y - 0.034) { col = [[26, 21, 18], [26, 21, 18], [14, 11, 10], [160, 150, 120]]; tone = (!back && Math.abs(bx) < 0.014) ? 3 : 0; }
        else if (by > HEM_Y - 0.026) tone = dz ? 2 : 1;                         // shade under the hem
        else if (!back && Math.abs(bx) < 0.004 && by > 0.8) tone = 2;
      }
      let px = col[Math.min(tone, col.length - 1)];
      // form shading baked in: surfaces turning away from the viewer get darker (dithered step, then solid)
      const flat = col === SK || col === SH || arm > 0.5;          // arms and hands are not seen from the front in the rest pose
      const sh = flat ? 1 : nz < 0.3 ? 0.66 : (nz < 0.52 && dz) ? 0.82 : 1;
      D[k * 4] = px[0] * sh; D[k * 4 + 1] = px[1] * sh; D[k * 4 + 2] = px[2] * sh; D[k * 4 + 3] = 255;
    }
    // grow the painted area a little so texture filtering never samples empty texels
    for (let pass = 0; pass < 3; pass++) {
      const done = cover.slice();
      for (let y = 1; y < AH - 1; y++) for (let x = 1; x < AW - 1; x++) {
        const k = y * AW + x; if (cover[k]) continue;
        for (const n of [k - 1, k + 1, k - AW, k + AW]) if (cover[n]) { D[k * 4] = D[n * 4]; D[k * 4 + 1] = D[n * 4 + 1]; D[k * 4 + 2] = D[n * 4 + 2]; D[k * 4 + 3] = 255; done[k] = 1; break; }
      }
      cover.set(done);
    }
    for (let k = 0; k < AW * AH; k++) if (!cover[k]) { D[k * 4] = CL[1][0]; D[k * 4 + 1] = CL[1][1]; D[k * 4 + 2] = CL[1][2]; D[k * 4 + 3] = 255; }
    c.putImageData(img, 0, 0);
  }, AH));

  const mt = {
    body: M(kBody, raw('#ffffff'), { ...FO, emissive: raw('#1c1b1a') }),
    head: M(kFace.o, raw('#ffffff'), { ...FO, emissive: raw('#272422') }),
    hair: M(kHair, glow(hairC, 1.24), { ...FO, emissive: glow(hairC, 0.12) }),
    sleeve: M('white', clothC, { ...FO, emissive: glow(clothC, 0.1) }),
    cloth2: M('white', glow(clothC, 0.72), { ...FO, emissive: glow(clothC, 0.07) }),
    shirt: M('white', raw(o.shirtColor), { ...FO, emissive: glow(raw(o.shirtColor), 0.1) }),
    bag: M('white', raw('#5a3a22'), { ...FO, emissive: raw('#0c0805') }),
    dark: M('white', raw('#1c1a1a'), FO),
    accent: M('white', raw(o.scarf || '#6a2f2a'), { ...FO, emissive: glow(raw(o.scarf || '#6a2f2a'), 0.1) }),
    cap: M('white', raw(o.cap || '#2f3a4a'), { ...FO, emissive: glow(raw(o.cap || '#2f3a4a'), 0.1) }),
  };
  mt.cloth = mt.body; mt.skin = mt.body; mt.trousers = mt.body; mt.shoes = mt.body;      // v2 names

  // ================= 4. the skinned mesh =================
  const root = new THREE.Group();
  root.scale.setScalar(o.height / 1.76);
  const geo = new THREE.BufferGeometry();
  const posA = new THREE.BufferAttribute(new Float32Array(nR * 3), 3), norA = new THREE.BufferAttribute(new Float32Array(nR * 3), 3);
  posA.setUsage(THREE.DynamicDrawUsage); norA.setUsage(THREE.DynamicDrawUsage);
  geo.setAttribute('position', posA); geo.setAttribute('normal', norA); const uvA = new THREE.BufferAttribute(new Float32Array(rvUV), 2); geo.setAttribute('uv', uvA);
  // the eyeballs: their UVs slide to move the iris under the lids
  const eyeRV = [], eyeG = { x: 0, y: 0 };
  rvMap.forEach((r, key) => { const v = Math.floor(key / 8); if (v < NV && HB.eye[v] && key % 8 === 2) eyeRV.push([r, rvUV[r * 2], rvUV[r * 2 + 1]]); });
  geo.setIndex([...index[0], ...index[1], ...index[2]]);
  geo.addGroup(0, index[0].length, 0); geo.addGroup(index[0].length, index[1].length, 1); geo.addGroup(index[0].length + index[1].length, index[2].length, 2);
  const bodyMesh = new THREE.Mesh(geo, [mt.body, mt.head, mt.hair]);
  bodyMesh.frustumCulled = false;
  root.add(bodyMesh);

  // joints that accessories (and games) can hang things on; they follow the bones every frame
  const J = {};
  const joint = (name) => { if (!J[name]) { const g = new THREE.Group(); g.matrixAutoUpdate = false; g.userData.bone = BI[name]; root.add(g); J[name] = g; } return J[name]; };
  const mesh = (geoX, mat, bone, x = 0, y = 0, z = 0) => { const m = new THREE.Mesh(geoX, mat); const h = heads[BI[bone]]; m.position.set(x - h.x, y - h.y, z - h.z); joint(bone).add(m); return m; };
  const blob = (r, mat, bone, x, y, z, sx = 1, sy = 1, sz = 1, ws = 10, hs = 8) => { const m = mesh(new THREE.SphereGeometry(r, ws, hs), mat, bone, x, y, z); m.scale.set(sx, sy, sz); return m; };
  for (const n of ['root', 'spine02', 'spine01', 'neck01', 'head', 'wrist.L', 'wrist.R']) joint(n);
  // measure the clothed body so accessories fit this build
  const ring = (y, maxX = 0.3, neckOnly = false) => { let xr = 0, zf = -9, zb = 9; for (let i = 0; i < NV; i++) if (Math.abs(P[i * 3 + 1] - y) < 0.025 && Math.abs(P[i * 3]) < maxX && A.arm[i] < 0.3 && (!neckOnly || (A.neck[i] > 0.5 && A.head[i] < 0.3))) { xr = Math.max(xr, Math.abs(P[i * 3])); zf = Math.max(zf, P[i * 3 + 2]); zb = Math.min(zb, P[i * 3 + 2]); } return { xr, zf, zb, zc: (zf + zb) / 2, zr: (zf - zb) / 2 }; };
  const nk = ring(1.49, 0.09, true), hp = ring(0.96), ch = ring(1.3);
  // collars: a flared band of cloth, open at the throat, that stays on the chest while the neck moves inside it
  const collar = (mat, grow, h, y, tilt, gap = 1.0, flare = 1.16) => { const m = mesh(new THREE.CylinderGeometry(flare, 1, h, 12, 1, true, gap / 2, Math.PI * 2 - gap), mat, 'spine01', 0, y, nk.zc + 0.004); m.rotation.x = -tilt; m.scale.set(nk.xr + grow, 1, nk.zr + grow); return m; };
  if (o.clothing === 'shirt') collar(mt.sleeve, 0.004, 0.034, 1.474, 0.34, 0.9, 1.22);
  if (o.clothing === 'cardigan') collar(mt.shirt, 0.004, 0.03, 1.474, 0.34, 0.9, 1.2);
  if (o.clothing === 'jacket') collar(mt.cloth2, 0.008, 0.045, 1.476, 0.3, 1.3, 1.28);
  if (o.clothing === 'coat') collar(mt.cloth2, 0.012, 0.06, 1.474, 0.38, 1.4, 1.34);
  if (o.clothing === 'hoodie') {
    collar(mt.sleeve, 0.012, 0.05, 1.468, 0.42, 0, 1.3);
    const hg = new THREE.SphereGeometry(1, 10, 8); const p = hg.attributes.position;
    for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i); p.setXYZ(i, x * 0.12, y * 0.1 - 0.03 * Math.max(0, -y), z * 0.07 + (z < 0 ? -0.01 : 0)); }
    hg.computeVertexNormals(); mesh(hg, mt.sleeve, 'spine01', 0, 1.42, ring(1.42).zb - 0.025);
  }
  let skirt = null;
  if (o.clothing === 'coat') {           // the skirt of the coat hangs from the hips and is pushed by the thighs
    const g = new THREE.LatheGeometry([[1.2, -0.46], [1.22, -0.44], [1.13, -0.2], [1.04, 0.0], [0.97, 0.1]].map((q) => new THREE.Vector2(q[0], q[1])), 16);
    g.rotateY(Math.PI);
    const p = g.attributes.position;
    for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i), ph = Math.atan2(x, z), k = ss(0.1, -0.44, y); const w = 1 + 0.04 * k * Math.sin(ph * 5 + 1.3) + 0.02 * k * Math.sin(ph * 11); p.setXYZ(i, x * w * (hp.xr + 0.012), y, z * w * (hp.zr + 0.014) * lerp(1, 1.12, k)); }
    g.computeVertexNormals();
    const sm = mesh(g, mt.sleeve, 'root', 0, 0.93, hp.zc);
    skirt = { pos: p, rest: Float32Array.from(p.array), oy: 0.93, oz: hp.zc };
    sm.frustumCulled = false;
  }
  let scarfTail = null;
  if (o.scarf) {
    const m = mesh(new THREE.TorusGeometry(1, 0.46, 6, 14), mt.accent, 'neck01', 0, 1.487, nk.zc + 0.006); m.rotation.x = Math.PI / 2 - 0.28; m.scale.set(nk.xr + 0.012, nk.zr + 0.016, 0.075);
    scarfTail = new THREE.Group(); const h = heads[BI.spine01]; scarfTail.position.set(-0.04 - h.x, 1.47 - h.y, nk.zf + 0.03 - h.z); joint('spine01').add(scarfTail);
    const g = new THREE.CylinderGeometry(0.03, 0.036, 0.25, 6, 3); g.translate(0, -0.125, 0);
    const t = new THREE.Mesh(g, mt.accent); t.scale.z = 0.36; t.rotation.set(0.1, 0, -0.06); scarfTail.add(t);
  }
  let bagG = null;
  if (o.bag === 'shoulder') {
    bagG = new THREE.Group(); const h = heads[BI.spine01]; bagG.position.set(0.12 - h.x, 1.44 - h.y, 0.02 - h.z); joint('spine01').add(bagG);
    const bx = -(hp.xr + 0.055) - 0.12, by = 0.87 - 1.44;
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.25, 0.19, 0.085), mt.bag); body.position.set(bx, by, 0.03); body.rotation.y = 0.3; bagG.add(body);
    const flap = new THREE.Mesh(new THREE.BoxGeometry(0.256, 0.1, 0.09), mt.dark); flap.position.set(bx, by + 0.05, 0.032); flap.rotation.y = 0.3; bagG.add(flap);
    const st = new THREE.Mesh(new THREE.BoxGeometry(0.03, 0.2, 0.008), mt.bag); st.position.set(bx + 0.06, by + 0.18, 0.08); st.rotation.z = -0.5; bagG.add(st);
  } else if (o.bag === 'backpack') {
    bagG = new THREE.Group(); const h = heads[BI.spine02]; bagG.position.set(-h.x, 1.42 - h.y, ch.zb - 0.01 - h.z); joint('spine02').add(bagG);
    // a soft rounded box that sags a little, with a lid, a front pocket and a grab handle
    const rbox = (w, h, d, r, mat, x, y, z, sag = 0) => { const g = new THREE.BoxGeometry(w, h, d, 4, 5, 3), p = g.attributes.position, c = new THREE.Vector3(), v = new THREE.Vector3();
      for (let i = 0; i < p.count; i++) { v.fromBufferAttribute(p, i); c.set(Math.max(-w / 2 + r, Math.min(w / 2 - r, v.x)), Math.max(-h / 2 + r, Math.min(h / 2 - r, v.y)), Math.max(-d / 2 + r, Math.min(d / 2 - r, v.z))); v.sub(c).normalize().multiplyScalar(r).add(c); const k = 0.5 - v.y / h; v.z -= sag * k * k * (v.z < 0 ? 1 : 0); v.x *= 1 - 0.1 * (1 - k); p.setXYZ(i, v.x, v.y, v.z); }
      g.computeVertexNormals(); const m = new THREE.Mesh(g, mat); m.position.set(x, y, z); bagG.add(m); return m; };
    const bw = Math.min(0.3, ch.xr * 1.55);
    rbox(bw, 0.4, 0.13, 0.05, mt.bag, 0, -0.2, -0.07, 0.035);
    rbox(bw * 0.78, 0.15, 0.05, 0.022, mt.dark, 0, -0.29, -0.155, 0.01);
    rbox(bw * 0.96, 0.1, 0.14, 0.04, mt.dark, 0, -0.04, -0.072);
    const hd2 = new THREE.Mesh(new THREE.TorusGeometry(0.028, 0.006, 4, 8, Math.PI), mt.dark); hd2.position.set(0, 0.01, -0.05); hd2.rotation.y = Math.PI / 2; bagG.add(hd2);
  }
  if (o.hair === 'long') {
    const g = new THREE.SphereGeometry(1, 10, 8); const p = g.attributes.position;
    for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i); p.setXYZ(i, x * 0.1 * (1 - 0.12 * y), y * 0.15, z * 0.05); }
    g.computeVertexNormals(); mesh(g, mt.hair, 'head', 0, EYE_Y - 0.13, HEAD_ZC - 0.08);
    for (const s of [-1, 1]) { const l = mesh(new THREE.CylinderGeometry(0.026, 0.018, 0.17, 6), mt.hair, 'head', s * (HX - 0.016), EYE_Y - 0.12, HEAD_ZC + 0.012); l.scale.z = 0.7; }
  } else if (o.hair === 'bun') blob(0.046, mt.hair, 'head', 0, HY1 - 0.035, HEAD_ZC - 0.085, 1, 0.9, 1, 8, 6);
  if (o.cap) {
    const cy = EYE_Y + 0.052;
    const dome = mesh(new THREE.SphereGeometry(1, 12, 6, 0, Math.PI * 2, 0, Math.PI * 0.5), mt.cap, 'head', 0, cy, HEAD_ZC + 0.004); dome.scale.set(HX + 0.007, HY1 - cy + 0.018, 0.124);
    const visor = mesh(new THREE.CylinderGeometry(0.074, 0.074, 0.008, 10, 1, false, -Math.PI / 2, Math.PI), mt.cap, 'head', 0, cy + 0.006, HEAD_ZC + 0.085); visor.scale.set(1, 1, 1.2); visor.rotation.x = 0.14;
  }

  // ================= 5. fake shadows (decals) =================
  let shadow = null;
  if (o.shadow && !an.noShadow && T.shadow) {
    shadow = new THREE.Group(); root.add(shadow);
    const sm = M('shadow', 0x000000, { transparent: true, opacity: 0.8, fog: 0.3 });
    sm.polygonOffset = true; sm.polygonOffsetFactor = -2; sm.polygonOffsetUnits = -2;
    const bl = new THREE.Mesh(new THREE.PlaneGeometry(0.78, 0.56), sm); bl.position.set(0, 0.006, 0.03); bl.rotation.x = -Math.PI / 2; shadow.add(bl);
    const sm2 = M('shadow', 0x000000, { transparent: true, opacity: 0.75, fog: 0.3 });
    sm2.polygonOffset = true; sm2.polygonOffsetFactor = -1; sm2.polygonOffsetUnits = -1;
    const cast = new THREE.Mesh(new THREE.PlaneGeometry(0.66, 2.1), sm2); cast.rotation.x = -Math.PI / 2; shadow.add(cast);
    const ang = Math.atan2(o.shadowDir[0], o.shadowDir[1]);
    cast.rotation.z = ang; cast.position.set(Math.sin(ang) * 0.9, 0.004, Math.cos(ang) * 0.9);
    for (const m of [bl, cast]) { m.userData.noND = true; m.renderOrder = 2; if (kit.noND) kit.noND.push(m); }
  }

  // ================= 6. skeleton =================
  const q = HB.bones.map(() => new THREE.Quaternion()), Qw = HB.bones.map(() => new THREE.Quaternion()), tw = HB.bones.map(() => new THREE.Vector3());
  const rootPos = new THREE.Vector3();
  const _a = new THREE.Vector3(), _b = new THREE.Vector3(), _c = new THREE.Vector3(), _d = new THREE.Vector3(), _e = new THREE.Euler(), _q = new THREE.Quaternion(), _q2 = new THREE.Quaternion(), _m = new THREE.Matrix4(), _k = new THREE.Vector3(), _d1 = new THREE.Vector3(), _d2 = new THREE.Vector3();
  const fk = (i) => { const p = PARENT[i]; if (p < 0) { Qw[i].copy(q[i]); tw[i].copy(rootPos); } else { Qw[i].multiplyQuaternions(Qw[p], q[i]); tw[i].copy(heads[i]).sub(heads[p]).applyQuaternion(Qw[p]).add(tw[p]); } };
  // local rotation that takes restDir to worldDir under parent rotation pq, twisting so restRef lands near worldRef
  function aimQ(out, pq, restDir, worldDir, restRef, worldRef, twistK = 1) {
    _q.copy(pq).invert();
    _a.copy(worldDir).normalize().applyQuaternion(_q);
    out.setFromUnitVectors(restDir, _a);
    if (restRef) {
      _b.copy(restRef).applyQuaternion(out); _c.copy(worldRef).applyQuaternion(_q);
      _b.addScaledVector(_a, -_b.dot(_a)); _c.addScaledVector(_a, -_c.dot(_a));
      if (_b.lengthSq() > 1e-4 && _c.lengthSq() > 1e-4) { _b.normalize(); _c.normalize(); const ang = Math.atan2(_d.crossVectors(_b, _c).dot(_a), _b.dot(_c)); out.premultiply(_q2.setFromAxisAngle(_a, ang * twistK)); }
    }
    return out;
  }
  const ARM = {};
  for (const s of [1, -1]) {
    const sx = s > 0 ? 'L' : 'R', b = (n) => BI[`${n}.${sx}`];
    const up = b('upperarm01'), lo = b('lowerarm01'), wr = b('wrist'), mid = b('finger3-1');
    const palmN = new THREE.Vector3().crossVectors(heads[b('finger2-1')].clone().sub(heads[wr]), heads[b('finger5-1')].clone().sub(heads[wr])).normalize();
    if (palmN.y > 0) palmN.negate();                                         // palms face down in the rest pose
    const fingers = [];
    for (let f = 1; f <= 5; f++) {
      const d = heads[b(`finger${f}-2`)].clone().sub(heads[b(`finger${f}-1`)]).normalize();
      fingers.push({ bones: [b(`finger${f}-1`), b(`finger${f}-2`), b(`finger${f}-3`)], axis: new THREE.Vector3().crossVectors(d, palmN).normalize(), k: (f - 2) / 3 });
    }
    const Q = () => new THREE.Quaternion();
    ARM[s] = { s, clav: b('clavicle'), up, lo, wr, palmN, fingers, dU: heads[lo].clone().sub(heads[up]).normalize(), dF: heads[wr].clone().sub(heads[lo]).normalize(), dH: heads[mid].clone().sub(heads[wr]).normalize(),
      cur: { sh: Q(), el: Q(), hand: Q(), curl: 1 }, from: { sh: Q(), el: Q(), hand: Q(), curl: 1 }, to: { sh: Q(), el: Q(), hand: Q(), curl: 1 }, hand: joint(`wrist.${sx}`) };
  }
  const LEG = [1, -1].map((s) => { const sx = s > 0 ? 'L' : 'R', up = BI[`upperleg01.${sx}`], lo = BI[`lowerleg01.${sx}`], ft = BI[`foot.${sx}`];
    return { s, up, lo, ft, L1: heads[lo].distanceTo(heads[up]), L2: heads[ft].distanceTo(heads[lo]), d1: heads[lo].clone().sub(heads[up]).normalize(), d2: heads[ft].clone().sub(heads[lo]).normalize(),
      foot: new THREE.Vector3(s * 0.1 + (s > 0 ? 0.012 : 0), heads[ft].y, heads[ft].z + (s > 0 ? 0.045 : -0.005)), yaw: new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0, 1, 0), s * (s > 0 ? 0.3 : 0.12)) }; });
  const SPINE = ['spine05', 'spine04', 'spine03', 'spine02', 'spine01'].map((n) => BI[n]);
  const ORDER = HB.bones.map((_, i) => i);

  // ---- poses: arm targets (chest frame) solved once per figure, cached by name
  const IDQ = new THREE.Quaternion();
  const solved = {};
  function solvePose(name) {
    if (solved[name]) return solved[name];
    const Pz = POSES[name] || POSES.stand, w1 = new THREE.Quaternion(), w2 = new THREE.Quaternion(), out = { body: {} };
    for (const a of [ARM[1], ARM[-1]]) {
      const d = Pz.arms(a.s), r = { sh: new THREE.Quaternion(), el: new THREE.Quaternion(), hand: new THREE.Quaternion(), curl: d.curl };
      aimQ(r.sh, IDQ, a.dU, d.u, a.dF, d.f, 1); w1.copy(r.sh);
      aimQ(r.el, w1, a.dF, d.f, a.palmN, d.palm, 0.55); w2.multiplyQuaternions(w1, r.el);
      aimQ(r.hand, w2, a.dH, d.h, a.palmN, d.palm, 1);
      out[a.s] = r;
    }
    for (const k of BODY_KEYS) out.body[k] = Pz[k] || 0;
    return (solved[name] = out);
  }
  const body = { cur: {}, from: {}, to: {}, use: {} };
  for (const k of BODY_KEYS) body.cur[k] = body.from[k] = body.to[k] = body.use[k] = 0;
  for (const a of [ARM[1], ARM[-1]]) a.use = { sh: new THREE.Quaternion(), el: new THREE.Quaternion(), hand: new THREE.Quaternion(), curl: 1 };
  let poseT0 = -1e9, poseDirty = false;
  function poseTargets(name) {
    const S = solvePose(name);
    for (const a of [ARM[1], ARM[-1]]) { a.to.sh.copy(S[a.s].sh); a.to.el.copy(S[a.s].el); a.to.hand.copy(S[a.s].hand); a.to.curl = S[a.s].curl; }
    for (const k of BODY_KEYS) body.to[k] = S.body[k];
  }
  function setPose(name, instant = false) {
    o.pose = POSES[name] ? name : 'stand';
    for (const a of [ARM[1], ARM[-1]]) { a.from.sh.copy(a.cur.sh); a.from.el.copy(a.cur.el); a.from.hand.copy(a.cur.hand); a.from.curl = a.cur.curl; }
    for (const k of BODY_KEYS) body.from[k] = body.cur[k];
    poseTargets(o.pose);
    if (instant) {
      for (const a of [ARM[1], ARM[-1]]) for (const st of [a.from, a.cur]) { st.sh.copy(a.to.sh); st.el.copy(a.to.el); st.hand.copy(a.to.hand); st.curl = a.to.curl; }
      for (const k of BODY_KEYS) body.from[k] = body.cur[k] = body.to[k];
      poseT0 = -1e9;
    } else poseDirty = true;
  }

  // ================= 7. motions =================
  // clips: motion capture (walk, walkOld, walkHurry, limp, stepBack, turnL, turnR, idle) sampled onto the bones
  // gestures: keyframed sequences of poses played on the standing body (knock, wave, peekGlass, ...)
  const still = o.mimic === 'still', loop = o.mimic === 'loop', late = o.mimic === 'late', sync = o.mimic === 'sync';
  const CLIP_B = MOTION_BONES.map((n) => BI[n]), inClip = new Uint8Array(NB); for (const b of CLIP_B) inClip[b] = 1;
  const BODY_B = HB.bones.map((b, i) => i).filter((i) => !/^(finger|jaw)/.test(HB.bones[i].name));
  const emit = (name, data) => { if (o.onEvent) o.onEvent(name, data); };
  let layers = [], gest = null, gestOut = null, plays = 0, pending = null;
  const kind = (name) => (MOTION_CLIPS[name] ? 'clip' : GESTURES[name] ? 'gesture' : null);
  function setMotion(name, mo = {}) {
    const k = kind(name);
    pending = { name: k ? name : null, kind: k, speed: mo.speed ?? 1, fade: mo.fade ?? 0.3, loop: mo.loop, at: mo.at };
    state.motion = pending.name; state.motionDone = false;
  }
  function startPending(t) {
    const m = pending; pending = null;
    const fadeOut = (L) => { L.out = true; L.w0 = L.w; L.t1 = t; L.fade = m.fade; };
    if (m.kind === 'clip') {
      const c = MOTION_CLIPS[m.name];
      if (c.loop && !c.speed && m.at == null && !sync && !loop) { m.at = h1(seed * 2.1 + 5) * c.n / MOTION_FPS; m.speed *= 0.93 + 0.14 * h1(seed + 9); }      // two people idling never move together
      layers.push({ name: m.name, clip: c, ts: t, t0: t - (m.at || 0) / m.speed, speed: m.speed, fade: m.fade, loop: m.loop ?? c.loop, w: 0, last: (m.at || 0) - 1e-4, out: false });
      if (layers.length > 3) layers.shift();
      if (gest) { gestOut = gest; gestOut.t1 = t; gestOut.fade = m.fade; gest = null; }
    } else {
      for (const L of layers) if (!L.out) fadeOut(L);
      if (gest) { gestOut = gest; gestOut.t1 = t; gestOut.fade = m.fade; gest = null; }
      if (m.kind === 'gesture') {
        const G = GESTURES[m.name];
        // people never repeat a gesture exactly; a 'sync' mimic does
        const vary = sync ? 1 : 0.93 + 0.14 * h1(++plays * 5.3 + seed);
        gest = { name: m.name, G, ts: t, t0: t - (m.at || 0) / m.speed, speed: m.speed / vary, fade: m.fade, loop: m.loop ?? !!G.loop, last: (m.at || 0) - 1e-4, done: false };
        emit('cloth', { motion: m.name });
      }
    }
  }
  const fire = (events, t0, t1, dur, looped, scale) => {            // events whose time lies in (t0, t1], with loop wrap
    if (!events || !(t1 > t0) || t1 - t0 > dur * 0.9) return;
    for (const e of events) { const te = e[0] * scale; if (looped) { const k0 = Math.floor((t0 - te) / dur), k1 = Math.floor((t1 - te) / dur); if (k1 > k0) emit(e[1], e[2]); } else if (te > t0 && te <= t1) emit(e[1], e[2]); }
  };
  const _cq = new THREE.Quaternion(), _cp = new THREE.Vector3();
  function sampleClip(L, tm, apply) {              // blends the clip pose at time tm into q / rootPos with weight L.w
    const c = L.clip, nb = CLIP_B.length, dur = c.n / MOTION_FPS;
    let f = tm * MOTION_FPS;
    if (L.loop) f = ((f % c.n) + c.n) % c.n; else f = Math.max(0, Math.min(c.n - 1, f));
    const f0 = Math.floor(f), f1 = L.loop ? (f0 + 1) % c.n : Math.min(c.n - 1, f0 + 1), u = f - f0;
    for (let i = 0; i < nb; i++) {
      const a = (f0 * nb + i) * 4, b = (f1 * nb + i) * 4;
      _cq.set(c.q[a], c.q[a + 1], c.q[a + 2], c.q[a + 3]).normalize(); _q2.set(c.q[b], c.q[b + 1], c.q[b + 2], c.q[b + 3]).normalize();
      _cq.slerp(_q2, u); q[CLIP_B[i]].slerp(_cq, apply);
    }
    for (const b of SPINE) if (!inClip[b]) q[b].slerp(IDQ, apply);
    _cp.set(lerp(c.p[f0 * 3], c.p[f1 * 3], u), lerp(c.p[f0 * 3 + 1], c.p[f1 * 3 + 1], u), lerp(c.p[f0 * 3 + 2], c.p[f1 * 3 + 2], u)).multiplyScalar(1e-4);
    rootPos.lerp(_cp, apply);
    return dur;
  }
  const _gA = { 1: { sh: new THREE.Quaternion(), el: new THREE.Quaternion(), hand: new THREE.Quaternion(), curl: 1 }, [-1]: { sh: new THREE.Quaternion(), el: new THREE.Quaternion(), hand: new THREE.Quaternion(), curl: 1 }, body: {} };
  function evalGesture(g, tm) {                    // pose of a gesture at its own time tm -> _gA
    const K = g.G.keys, dur = K[K.length - 1][0];
    const tt = g.loop ? ((tm % dur) + dur) % dur : Math.max(0, Math.min(dur, tm));
    let i = 0; while (i < K.length - 2 && tt >= K[i + 1][0]) i++;
    const A0 = solvePose(K[i][1]), A1 = solvePose(K[i + 1][1]), span = K[i + 1][0] - K[i][0];
    let u = clamp01((tt - K[i][0]) / span); u = K[i + 1][2] === 'hit' ? u * u : u * u * (3 - 2 * u);      // 'hit' keys accelerate into the contact
    for (const s of [1, -1]) { _gA[s].sh.slerpQuaternions(A0[s].sh, A1[s].sh, u); _gA[s].el.slerpQuaternions(A0[s].el, A1[s].el, u); _gA[s].hand.slerpQuaternions(A0[s].hand, A1[s].hand, u); _gA[s].curl = lerp(A0[s].curl, A1[s].curl, u); }
    for (const k of BODY_KEYS) _gA.body[k] = lerp(A0.body[k], A1.body[k], u);
    return dur;
  }

  // ================= 8. life =================
  // personality: every rate and phase is seeded, so two visitors never move in sync
  const PS = { breath: 1.05 + rnd() * 0.5, bPh: rnd() * 6.28, shift: 7 + rnd() * 8, sPh: rnd() * 20, side: rnd() < 0.5 ? -1 : 1,
    look: 0.16 + rnd() * 0.14, lPh: rnd() * 50, blink: 2.8 + rnd() * 2.6, kPh: rnd() * 9, fid: 0.5 + rnd() * 0.6, fPh: rnd() * 30,
    calm: 0.75 + rnd() * 0.5, knock: 5 + rnd() * 3 };
  const state = { breath: 0, weight: 0, blink: false, pw: 0, motion: null, motionDone: false, gaze: { x: 0, y: 0 }, jaw: 0, talk: 0 };
  const SM = new Float32Array(NB * 12), SKP = new Float32Array(nV * 3), SKN = new Float32Array(nV * 3);
  const rootRest = heads[BI.root].clone();
  // gaze: eyes lead, the head follows; lookAt(null) goes back to idle glances
  const look = { target: null, yaw: 0, pitch: 0, hy: 0, hp: 0, hist: [], init: false };
  function lookAt(target) { look.target = target ? (look.target || new THREE.Vector3()).copy(target) : null; }
  const talk = (level = 1) => { state.talk = level; };
  let lastT = null, lastBreath = 0;
  function update(a = {}) {
    const t = a.time ?? performance.now() / 1000;
    const dt = lastT === null ? 0 : Math.max(0, Math.min(0.1, t - lastT)); const first = lastT === null; lastT = t;
    if (poseDirty) { poseT0 = t; poseDirty = false; }
    if (pending) startPending(t);
    const pk = ss(0, 1, (t - poseT0) / 0.75);
    for (const k of BODY_KEYS) body.cur[k] = lerp(body.from[k], body.to[k], pk);
    for (const Ar of [ARM[1], ARM[-1]]) {
      Ar.cur.sh.slerpQuaternions(Ar.from.sh, Ar.to.sh, pk); Ar.cur.el.slerpQuaternions(Ar.from.el, Ar.to.el, pk); Ar.cur.hand.slerpQuaternions(Ar.from.hand, Ar.to.hand, pk);
      Ar.cur.curl = lerp(Ar.from.curl, Ar.to.curl, pk);
      Ar.use.sh.copy(Ar.cur.sh); Ar.use.el.copy(Ar.cur.el); Ar.use.hand.copy(Ar.cur.hand); Ar.use.curl = Ar.cur.curl;
    }
    for (const k of BODY_KEYS) body.use[k] = body.cur[k];
    // ---- gestures: blended over the held pose
    let gestActive = false, gestW = 0;
    for (const g of [gestOut, gest]) {
      if (!g) continue;
      const tm = (t - g.t0) * g.speed, dur = evalGesture(g, tm);
      let w = g.fade > 0 ? ss(0, 1, (t - g.ts) / g.fade) : 1;
      if (g === gestOut) { w *= g.fade > 0 ? 1 - ss(0, 1, (t - g.t1) / g.fade) : 0; if (w <= 0) { gestOut = null; continue; } }
      else { fire(g.G.events, g.last, tm, dur, g.loop, 1); g.last = tm; if (!g.loop && tm >= dur && !g.done) { g.done = true; state.motionDone = true; emit('end', { motion: g.name }); } gestActive = w > 0.5; gestW = w; }
      for (const Ar of [ARM[1], ARM[-1]]) { const G = _gA[Ar.s]; Ar.use.sh.slerp(G.sh, w); Ar.use.el.slerp(G.el, w); Ar.use.hand.slerp(G.hand, w); Ar.use.curl = lerp(Ar.use.curl, G.curl, w); }
      for (const k of BODY_KEYS) body.use[k] = lerp(body.use[k], _gA.body[k], w);
    }
    const B = body.use;
    // ---- idle layers
    // a 'sync' mimic drops every personal idle layer while it gestures, so each repeat is the same to the millimetre
    const syncK = sync ? gestW : 0;
    const amp = (still ? 0.06 : 1) * (1 - syncK);
    const tl = loop ? (t % 2) / 2 * Math.PI * 2 : 0;                       // "loop" mimic: everything is one 2 s sine
    const bph = t * PS.breath + PS.bPh;
    const breath = an.noBreath ? 0 : loop ? Math.sin(tl) : Math.sin(bph) * (still ? 0.06 : 1) * (1 - syncK);
    if (!an.noBreath && !first) { const c0 = Math.floor((lastBreath + Math.PI / 2) / (2 * Math.PI)), c1 = Math.floor((bph + Math.PI / 2) / (2 * Math.PI)); if (c1 > c0 && dt > 0) emit('breath', { phase: 'in' }); }
    lastBreath = bph;
    let w;                                                                 // weight shifts from leg to leg, eased, never symmetric
    if (loop) w = PS.side * (0.7 + 0.3 * Math.sin(tl));
    else { const u = (t + PS.sPh) / PS.shift, k = Math.floor(u), f = (u - k) * PS.shift; const sg = (n) => (((n % 2) + 2) % 2 ? 1 : -1) * PS.side * (0.75 + 0.25 * h1(n + seed)); w = lerp(sg(k - 1), sg(k), ss(0, 1.6, f)); if (still) w = PS.side * 0.8; w = lerp(w, PS.side * 0.8, syncK); }
    const slow = loop ? Math.sin(tl) : sn(t * 0.23 + PS.lPh) * amp, slow2 = loop ? Math.cos(tl) : sn(t * 0.31 + PS.lPh + 17) * amp;
    const tr = B.tremble;
    const shake = tr ? (Math.sin(t * 41) * 0.6 + Math.sin(t * 57.3 + 1) * 0.4) * tr : 0;
    state.breath = breath; state.weight = w;
    for (const k of q) k.identity();
    // pelvis: shifts over the standing leg and drops on the relaxed side; the spine counter-rotates
    const stoop = old ? 0.16 : 0;
    rootPos.set(rootRest.x + w * 0.032, rootRest.y - 0.012 - 0.012 * (1 - Math.abs(w)) - tr * 0.01 - Math.abs(B.lean) * 0.03, rootRest.z + 0.02 * B.lean);
    q[BI.root].setFromEuler(_e.set(0.01 + B.lean * 0.25, w * 0.07 + B.yaw * 0.35, w * 0.06));
    fk(BI.root);
    {                                                  // people stand on straight legs: lift the pelvis until the loaded leg is almost extended
      let top = 9; const ext = old ? 0.993 : 0.9978;
      for (const L of LEG) { _a.copy(heads[L.up]).sub(heads[BI.root]).applyQuaternion(Qw[BI.root]).add(tw[BI.root]); const R = (L.L1 + L.L2) * ext, h2 = Math.hypot(_a.x - L.foot.x, _a.z - L.foot.z); top = Math.min(top, rootPos.y + L.foot.y + Math.sqrt(Math.max(0, R * R - h2 * h2)) - _a.y); }
      rootPos.y = top - tr * 0.01 - Math.abs(B.lean) * 0.03; fk(BI.root);
    }
    const sxr = (0.02 + stoop + B.lean * 0.75 + slow2 * 0.012) / 5, syr = (-w * 0.05 + B.yaw * 0.65 + slow * 0.02) / 5, szr = (-w * 0.088 + shake * 0.004) / 5;
    for (const b of SPINE) { q[b].setFromEuler(_e.set(sxr, syr, szr)); fk(b); }
    const yawIdle = (loop ? Math.sin(tl) * 0.12 : (sn(t * PS.look + PS.lPh) * 0.22 + sn(t * PS.look * 2.7 + 3) * 0.06) * amp) * PS.calm * (look.target || gestActive ? 0.25 : 1);
    const tilt = an.neckTilt ? an.neckTilt + (a.tilt !== undefined ? a.tilt - 0.52 : 0) : 0;
    const nx = (-stoop * 0.55 - B.lean * 0.3 + B.headPitch * 0.4) / 2, ny = (B.headYaw * 0.4 + yawIdle * 0.4) / 2, nzr = (w * 0.045 + shake * 0.006) / 2;
    q[BI.neck01].setFromEuler(_e.set(nx, ny, nzr)); fk(BI.neck01);
    q[BI.neck02].setFromEuler(_e.set(nx, ny, nzr)); fk(BI.neck02);
    q[BI.head].setFromEuler(_e.set(-0.01 + B.headPitch * 0.6 + slow2 * 0.05 * PS.calm - breath * 0.004, B.headYaw * 0.6 + yawIdle * 0.6, w * 0.03 + slow * 0.025)); fk(BI.head);
    // legs: feet stay planted, knees follow (two-bone IK)
    for (const L of LEG) {
      const H = _c.copy(heads[L.up]).sub(heads[BI.root]).applyQuaternion(Qw[BI.root]).add(tw[BI.root]);       // hip joint
      _d.copy(L.foot).sub(H); const dist = Math.min(_d.length(), L.L1 + L.L2 - 0.002); _d.normalize();
      const ca = (L.L1 * L.L1 + dist * dist - L.L2 * L.L2) / (2 * L.L1 * dist), sa = Math.sqrt(Math.max(0, 1 - ca * ca));
      const bend = _b.set(L.s * 0.18, 0, 1); bend.addScaledVector(_d, -bend.dot(_d)).normalize();
      _k.copy(H).addScaledVector(_d, L.L1 * ca).addScaledVector(bend, L.L1 * sa);
      _d1.copy(_k).sub(H); _d2.copy(L.foot).sub(_k);
      aimQ(q[L.up], Qw[BI.root], L.d1, _d1); fk(L.up);
      aimQ(q[L.lo], Qw[L.up], L.d2, _d2); fk(L.lo);
      q[L.ft].copy(Qw[L.lo]).invert().multiply(L.yaw);
    }
    // arms: pose or gesture + breathing in the shoulders + small sway
    for (const Ar of [ARM[1], ARM[-1]]) {
      q[Ar.clav].setFromEuler(_e.set(0, 0, Ar.s * (-0.13 + breath * 0.022 + B.shrug * 6 + (Ar.s * w > 0 ? 0.02 : -0.01) + shake * 0.01)));
      const swing = (loop ? Math.sin(tl) : sn(t * 0.41 + PS.fPh + Ar.s * 5)) * 0.04 * amp;
      const raised = Ar.s > 0 && !gestActive && (o.pose === 'knock' || o.pose === 'wave');
      let kx = 0, kz = 0;
      if (raised && o.pose === 'knock') { const ku = (t + PS.kPh) % PS.knock; const kk = a.knock !== undefined && a.knock > 0 ? a.knock : (ku < 0.5 ? Math.max(0, Math.sin(ku * Math.PI * 4)) ** 2 : 0); kx = -kk * 0.16 * pk; }
      if (raised && o.pose === 'wave') kz = Math.sin(t * 5.2 + PS.fPh) * 0.2 * pk;
      q[Ar.up].setFromEuler(_e.set(-swing - breath * 0.008 + kx, 0, Ar.s * (breath * 0.012 - w * 0.02) + kz * 0.3)).multiply(Ar.use.sh).premultiply(_q.copy(q[Ar.clav]).invert());
      q[Ar.lo].setFromEuler(_e.set(0, 0, kz * 0.7)).multiply(Ar.use.el);
      q[Ar.wr].copy(Ar.use.hand);
    }
    // ---- motion-capture clips over the standing body
    let clipW = 0;
    for (let i = 0; i < layers.length; i++) {
      const L = layers[i], tm = (t - L.t0) * L.speed * (still && L.loop && !L.clip.speed ? 0.05 : 1);     // a 'still' mimic hardly idles at all
      L.w = L.out ? (L.fade > 0 ? L.w0 * (1 - ss(0, 1, (t - L.t1) / L.fade)) : 0) : L.fade > 0 ? ss(0, 1, (t - L.ts) / L.fade) : 1;
      if (L.out && L.w <= 0) { layers.splice(i--, 1); continue; }
      const dur = sampleClip(L, tm, L.w);
      if (!L.out) { fire(L.clip.events, L.last * MOTION_FPS, tm * MOTION_FPS, L.clip.n, L.loop, 1); L.last = tm; if (!L.loop && tm >= dur && !L.done) { L.done = true; state.motionDone = true; emit('end', { motion: L.name }); } }
      clipW = Math.max(clipW, L.w);
    }
    if (clipW > 0 && !syncK) {                        // the captured body keeps its own breath, glances and small corrections
      const go = layers.some((L) => !L.out && L.clip.speed) ? 0.45 : 1, kb = clipW * go;
      q[BI.spine01].multiply(_q.setFromEuler(_e.set(-breath * 0.011 * clipW, slow * 0.016 * kb, slow2 * 0.01 * kb)));
      for (const Ar of [ARM[1], ARM[-1]]) { q[Ar.clav].multiply(_q.setFromEuler(_e.set(0, 0, Ar.s * breath * 0.02 * clipW))); q[Ar.wr].multiply(_q.setFromEuler(_e.set(sn(t * 0.47 + PS.fPh + Ar.s * 3) * 0.09 * amp * kb, 0, sn(t * 0.33 + PS.fPh + Ar.s * 11) * 0.07 * amp * kb))); }
      q[BI.head].multiply(_q.setFromEuler(_e.set(slow2 * 0.035 * kb, look.target ? 0 : sn(t * PS.look + PS.lPh) * 0.11 * amp * kb * PS.calm, slow * 0.022 * kb)));
    }
    { const top = layers[layers.length - 1]; if (top && !top.out && top.w >= 1 && layers.length > 1) layers = [top]; }
    // ---- gaze: eyes first, then the head; a 'late' mimic reacts half a second after everyone else
    let gx = 0, gy = 0;
    if (look.target) {
      _a.copy(look.target); root.worldToLocal(_a);
      const ty = Math.atan2(_a.x, _a.z), tp = Math.atan2(_a.y - (EYE_Y - 0.02), Math.hypot(_a.x, _a.z));
      look.hist.push([t, ty, tp]); while (look.hist.length > 2 && look.hist[1][0] <= t - 0.5) look.hist.shift();
      const src = late ? look.hist[0] : look.hist[look.hist.length - 1];
      look.yaw = Math.max(-1.2, Math.min(1.2, src[1])); look.pitch = Math.max(-0.5, Math.min(0.5, src[2]));
    } else { look.yaw = 0; look.pitch = 0; look.hist.length = 0; }
    const kh = first || !look.init ? 1 : 1 - Math.exp(-dt * (late ? 9 : 5));
    look.init = true;
    look.hy += (look.yaw * 0.8 - look.hy) * kh; look.hp += (look.pitch * 0.7 - look.hp) * kh;
    if (look.target) { gx = Math.max(-1, Math.min(1, (look.yaw - look.hy) / 0.3)); gy = Math.max(-1, Math.min(1, (look.pitch - look.hp) / 0.25)); }
    else if (!loop && !still) { const g = sn(t * 0.37 + PS.lPh + 40); gx = Math.abs(g) > 0.45 ? Math.sign(g) * ss(0.45, 0.6, Math.abs(g)) : 0; gy = sn(t * 0.29 + PS.lPh + 70) * 0.3; }
    for (const [b, sh] of [[BI.neck01, 0.25], [BI.neck02, 0.25], [BI.head, 0.5]]) q[b].multiply(_q.setFromEuler(_e.set(-look.hp * sh, look.hy * sh, 0)));
    // anomaly: the neck tilts too far, whatever the body is doing
    if (tilt) { q[BI.neck01].multiply(_q.setFromEuler(_e.set(0, 0, tilt * 0.275))); q[BI.neck02].multiply(_q); q[BI.head].multiply(_q.setFromEuler(_e.set(0, 0, tilt * 0.45))); }
    state.gaze.x = gx; state.gaze.y = gy;
    // jaw: a little with the breath, more when talking
    const jaw = Math.max(0, breath) * 0.012 + state.talk * Math.max(0, sn(t * 7.3 + PS.fPh) * 0.6 + sn(t * 13.1) * 0.4) * 0.11;
    state.jaw = jaw; q[BI.jaw].setFromEuler(_e.set(jaw, 0, 0));
    // fingers fidget (relaxed while walking, so the hands do not look frozen)
    for (const Ar of [ARM[1], ARM[-1]]) {
      const curl = lerp(Ar.use.curl, 1, clipW);
      const fid = loop ? 0.5 + 0.5 * Math.sin(tl) : Math.max(0, sn(t * PS.fid + PS.fPh + Ar.s * 9)) * amp;
      for (const f of Ar.fingers) {
        const thumb = f.k < 0;
        const own = loop ? 0 : Math.max(0, sn(t * 1.3 + f.k * 13 + PS.fPh + Ar.s)) * 0.5 * amp;
        const c = thumb ? curl * 0.06 + fid * 0.1 : curl * (0.3 + 0.16 * f.k) + (fid * 0.22 + own * 0.3) * Math.min(1, curl);
        q[f.bones[0]].setFromAxisAngle(f.axis, c); q[f.bones[1]].setFromAxisAngle(f.axis, c * 1.2); q[f.bones[2]].setFromAxisAngle(f.axis, c * 0.7);
      }
    }
    for (const i of ORDER) fk(i);
    // eyes: blink through a half-closed frame (sometimes twice); "still" mimics never blink
    const bu = (t + PS.kPh) / PS.blink, bi = Math.floor(bu), bf = (bu - bi) * PS.blink;
    const dbl = h1(bi * 3.7 + seed) > 0.72, b2 = dbl ? bf - 0.3 : -1;
    const lid = (x) => (x < 0 || x > 0.15 ? 'o' : x < 0.03 || x > 0.11 ? 'h' : 'b');
    let eyeTex = still ? 'o' : loop ? lid(t % 2) : lid(bf) !== 'o' ? lid(bf) : lid(b2);
    state.blink = eyeTex !== 'o';
    mt.head.uniforms.map.value = T[kFace[eyeTex]].px;
    if (eyeRV.length && (gx !== eyeG.x || gy !== eyeG.y)) {                 // slide the iris under the lids
      eyeG.x = gx; eyeG.y = gy;
      const du = -gx * 0.0042 * 0.248 / HX, dv = -gy * 0.0022 / (HY1 - HY0), ua = uvA.array;
      for (const e of eyeRV) { ua[e[0] * 2] = e[1] + du; ua[e[0] * 2 + 1] = e[2] + dv; }
      uvA.needsUpdate = true;
    }
    // ---- skin matrices: v' = R (v - head) + t
    for (const i of ORDER) {
      const m = _m.makeRotationFromQuaternion(Qw[i]).elements, h = heads[i], o12 = i * 12;
      SM[o12] = m[0]; SM[o12 + 1] = m[4]; SM[o12 + 2] = m[8]; SM[o12 + 3] = m[1]; SM[o12 + 4] = m[5]; SM[o12 + 5] = m[9]; SM[o12 + 6] = m[2]; SM[o12 + 7] = m[6]; SM[o12 + 8] = m[10];
      SM[o12 + 9] = tw[i].x - (m[0] * h.x + m[4] * h.y + m[8] * h.z); SM[o12 + 10] = tw[i].y - (m[1] * h.x + m[5] * h.y + m[9] * h.z); SM[o12 + 11] = tw[i].z - (m[2] * h.x + m[6] * h.y + m[10] * h.z);
    }
    for (const g of Object.values(J)) { const i = g.userData.bone; g.matrix.makeRotationFromQuaternion(Qw[i]).setPosition(tw[i]); g.matrixWorldNeedsUpdate = true; }
    const br = breath * 0.0045;
    for (let v = 0; v < nV; v++) {
      const v3i = v * 3, bw = breathW[baseOf[v]] * br;
      const x = P[v3i] + N[v3i] * bw, y = P[v3i + 1] + N[v3i + 1] * bw, z = P[v3i + 2] + N[v3i + 2] * bw, nx0 = N[v3i], ny0 = N[v3i + 1], nz0 = N[v3i + 2];
      let px = 0, py = 0, pz = 0, ax = 0, ay = 0, az = 0;
      for (let j = 0; j < 4; j++) {
        const wj = WW[v * 4 + j]; if (wj === 0) continue;
        const m = WI[v * 4 + j] * 12;
        px += wj * (SM[m] * x + SM[m + 1] * y + SM[m + 2] * z + SM[m + 9]); py += wj * (SM[m + 3] * x + SM[m + 4] * y + SM[m + 5] * z + SM[m + 10]); pz += wj * (SM[m + 6] * x + SM[m + 7] * y + SM[m + 8] * z + SM[m + 11]);
        ax += wj * (SM[m] * nx0 + SM[m + 1] * ny0 + SM[m + 2] * nz0); ay += wj * (SM[m + 3] * nx0 + SM[m + 4] * ny0 + SM[m + 5] * nz0); az += wj * (SM[m + 6] * nx0 + SM[m + 7] * ny0 + SM[m + 8] * nz0);
      }
      SKP[v3i] = px; SKP[v3i + 1] = py; SKP[v3i + 2] = pz; SKN[v3i] = ax; SKN[v3i + 1] = ay; SKN[v3i + 2] = az;
    }
    const pa = posA.array, na = norA.array;
    for (let r = 0; r < nR; r++) { const s = rvSrc[r] * 3, d = r * 3; pa[d] = SKP[s]; pa[d + 1] = SKP[s + 1]; pa[d + 2] = SKP[s + 2]; na[d] = SKN[s]; na[d + 1] = SKN[s + 1]; na[d + 2] = SKN[s + 2]; }
    posA.needsUpdate = true; norA.needsUpdate = true;
    // the skirt of the coat follows each thigh, so a stride opens it instead of poking through
    if (skirt) {
      const ra = skirt.rest, pa2 = skirt.pos.array, iq = _q.copy(Qw[BI.root]).invert(), D = [], C = [];
      for (const L of LEG) { _a.copy(tw[L.lo]).sub(tw[L.up]).normalize().applyQuaternion(iq); D.push([_a.x - L.d1.x, _a.z - L.d1.z, heads[L.up].y - skirt.oy, -L.d1.y, L.s]);
        _b.copy(tw[L.ft]).sub(tw[L.lo]).normalize().applyQuaternion(iq); const hu = heads[L.up], ky = hu.y + _a.y * L.L1; C.push([hu.x, hu.y - skirt.oy, hu.z - skirt.oz, _a.x, _a.y, _a.z, ky - skirt.oy, hu.x + _a.x * L.L1, hu.z + _a.z * L.L1 - skirt.oz, _b.x, Math.min(-0.3, _b.y), _b.z]); }
      for (let i = 0; i < ra.length; i += 3) {
        const x = ra[i], y = ra[i + 1], wl = clamp01(0.5 + x / 0.14);
        let dx = 0, dz = 0;
        for (const d of D) { const wgt = d[4] > 0 ? wl : 1 - wl, len = Math.max(0, d[2] - y) / d[3]; dx += d[0] * len * wgt; dz += d[1] * len * wgt; }
        let X = x + dx * (dx * x > 0 ? 1 : 0.5), Z = ra[i + 2] + dz;
        for (const c of C) {                         // never let a thigh or a shin through the cloth
          const th = y > c[6], k = th ? Math.max(0, (y - c[1]) / Math.min(-0.3, c[4])) : (y - c[6]) / c[10], cx = th ? c[0] + c[3] * k : c[7] + c[9] * k, cz = th ? c[2] + c[5] * k : c[8] + c[11] * k;
          const R = (th ? lerp(0.126, 0.096, clamp01(k / 0.42)) : 0.092) * (heavy ? 1.14 : 1) * ss(0.05, -0.05, y), ex = X - cx, ez = Z - cz, d = Math.hypot(ex, ez); if (d < R && d > 1e-4) { X = cx + ex / d * R; Z = cz + ez / d * R; }
        }
        pa2[i] = X; pa2[i + 2] = Z;
      }
      skirt.pos.needsUpdate = true;
    }
    // things that dangle
    if (bagG) bagG.rotation.z = (loop ? Math.sin(tl) * 0.02 : Math.sin(t * 1.15 + PS.bPh) * 0.012 * amp + (w - state.pw) * 1.2) + w * 0.03 * (1 - clipW);
    if (scarfTail) scarfTail.rotation.z = Math.sin(t * 0.9 + PS.bPh) * 0.03 * amp + w * 0.05;
    if (shadow) shadow.position.set(tw[BI.root].x, 0, tw[BI.root].z - rootRest.z);
    state.pw = w;
  }
  const hs = o.height / 1.76;
  const motionSpeed = (name, speed = 1) => (MOTION_CLIPS[name] ? MOTION_CLIPS[name].speed * hs * speed : 0);       // m/s along the figure's +z
  const motionTurn = (name, speed = 1) => (MOTION_CLIPS[name] ? MOTION_CLIPS[name].turn * speed : 0);             // rad/s about y
  const motionDuration = (name) => (MOTION_CLIPS[name] ? MOTION_CLIPS[name].n / MOTION_FPS : GESTURES[name] ? GESTURES[name].keys[GESTURES[name].keys.length - 1][0] : 0);
  // world position of a joint, or of a point given as an offset from it in the rest pose (e.g. the ball of the foot)
  const jointWorld = (name, out = new THREE.Vector3(), offset = null) => { root.updateMatrixWorld(); const i = BI[name]; if (offset) out.copy(offset).applyQuaternion(Qw[i]).add(tw[i]); else out.copy(tw[i]); return out.applyMatrix4(root.matrixWorld); };
  function dispose() {
    root.removeFromParent();
    root.traverse((m) => { if (m.geometry) m.geometry.dispose(); });
    for (const k of keys) { T[k].px.dispose(); delete T[k]; }
  }
  function triangles() { let n = 0; root.traverse((m) => { if (m.geometry && !m.userData.noND) n += (m.geometry.index ? m.geometry.index.count : m.geometry.attributes.position.count) / 3; }); return Math.round(n); }
  // landmark heights of this person in the rest pose (metres, before the height scale), for proportion checks
  const jy = (n) => heads[BI[n]].y;
  const crotch = (() => { let y = 9; for (let i = 0; i < NV; i++) if (Math.abs(P[i * 3]) < 0.012 && P[i * 3 + 1] > 0.6 && P[i * 3 + 1] < y) y = P[i * 3 + 1]; return y; })();
  const tipB = BI['finger3-3.L'];
  const measure = () => ({ crotch, posed: { shoulder: tw[ARM[1].up].y, elbow: tw[ARM[1].lo].y, wrist: tw[ARM[1].wr].y, fingertip: tw[tipB].y - 0.03, knee: tw[LEG[0].lo].y, hip: tw[LEG[0].up].y }, top: HY1 - 0.002, chin: HY0 + 0.004, eyes: EYE_Y, mouth: MOUTH_Y, shoulder: jy('upperarm01.L'), elbow: jy('lowerarm01.L'), wrist: jy('wrist.L'), hip: jy('upperleg01.L'), knee: jy('lowerleg01.L'), ankle: jy('foot.L'),
    headWidth: 2 * (HX - 0.016), shoulderWidth: 2 * ring(jy('upperarm01.L') - 0.02, 0.4).xr, upperArm: ARM[1] && heads[ARM[1].lo].distanceTo(heads[ARM[1].up]), forearm: heads[ARM[1].wr].distanceTo(heads[ARM[1].lo]) });

  setPose(o.pose, true);
  update({ time: 0 });
  return {
    group: root, update, setPose, dispose, opts: o, anomalies: an,
    parts: { chest: J.spine02, spine: J.spine02, hips: J.root, neck: J.neck01, head: J.head, arms: { l: ARM[-1], r: ARM[1] }, legs: LEG, shadow, bag: bagG, mesh: bodyMesh },
    materials: mt,
    state, personality: PS, triangles, poses: Object.keys(POSES), measure, joints: J,
    // v4: motions
    setMotion, motionSpeed, motionTurn, motionDuration, motions: MOTIONS, lookAt, talk, jointWorld,
  };
}
