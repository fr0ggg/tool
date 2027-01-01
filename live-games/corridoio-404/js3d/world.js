// CORRIDOIO 404 - scena 3D (three.js): corridoio in prima persona che finisce su una parete con due porte.
// Legge lo stato di gioco (S, DUR, CONFIG... definiti negli script classici) e lo traduce in
// camera, porte, indizi, luci e creatura. Look: stile 8 "PSX ibrido" di style-lab (copie non modificate in retro/):
// scena 360x640 -> passata normali/profondita' -> bloom -> retro/post.js (uStyle 8) -> upscale nearest.
import * as THREE from '../vendor/three.module.js';
import { makeTextures } from '../retro/textures.js';
import { createPost, createBloom } from '../retro/post.js';
import { buildFigure as buildFigureRaw } from '../retro/figure.js';
import { drawIcon as pxIcon } from '../retro/icons.js';
import { PSX_IBRIDO } from '../retro/pipeline.js';
import { createMaterials } from './material.js';
import { makeGameTextures, makePlate } from './tex.js';

const IW = 360, IH = 640;
const HW = 1.3, HH = 2.6, L = 6, BACK = 1.8, DEEP = 4.5;
const CAM_Y = 1.5, CAM_Z = -1.15, PITCH = -0.14, FOV = 62;
const DXm = [-0.62, 0.62], DWm = 0.88, DHm = 2.05, E = DWm / 2;

const glc = document.getElementById('gl');
const renderer = new THREE.WebGLRenderer({ canvas: glc, antialias: false, alpha: false, powerPreference: 'high-performance' });
renderer.setPixelRatio(1);
renderer.setSize(IW, IH, false);
const T0 = makeTextures(), TG = makeGameTextures();
for (const k in TG) T0[k] = { low: TG[k], hi: TG[k], px: TG[k] };
const texOf = (n) => (typeof n === 'string' ? T0[n].px : n);
const LOOK = PSX_IBRIDO;
const { G, M } = createMaterials(texOf);
G.uSnap.value.set(LOOK.snap[0], LOOK.snap[1]); G.uAffine.value = LOOK.affine;
G.uTone.value = LOOK.tone; G.uAO.value = LOOK.ao; G.uRoom.value.set(HW, HH, L);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(FOV, 9 / 16, 0.06, 16);
scene.add(camera);

const THEMES3D = [
  { wall: 'wall', floor: 'carpet', ceil: 'ceiling', door: 'doorHotel', trim: [0.42, 0.3, 0.2], props: ['quadro', 'termosifone'], lamp: [1, 0.83, 0.54], fog: [0.08, 0.105, 0.095] },
  { wall: 'wallHosp', floor: 'floorHosp', ceil: 'ceiling', door: 'doorHosp', trim: [0.5, 0.56, 0.52], props: ['orologio', 'estintore', 'corrimano'], lamp: [0.75, 0.95, 0.85], fog: [0.07, 0.11, 0.105] },
  { wall: 'wallSchool', floor: 'floorSchool', ceil: 'ceiling', door: 'doorSchool', trim: [0.3, 0.24, 0.16], props: ['armadietti', 'estintore'], lamp: [0.95, 0.9, 0.7], fog: [0.095, 0.1, 0.08] },
  { wall: 'wallCellar', floor: 'floorCellar', ceil: 'ceilCellar', door: 'doorCellar', trim: [0.16, 0.14, 0.12], props: ['tubi', 'quadroElettrico'], lamp: [1, 0.68, 0.38], fog: [0.09, 0.075, 0.06] }
];
const TINTS = [[1, 1, 1], [0.8, 0.95, 1.12], [1.12, 0.9, 0.8], [0.9, 1.08, 0.9]];

// ---------- helper geometria ----------
const segs = (len) => Math.max(1, Math.round(len / 0.5));
function rect(g, axis, c, a0, a1, b0, b1, mat, uvfn) {
  const w = a1 - a0, h = b1 - b0;
  const geo = new THREE.PlaneGeometry(w, h, segs(w), segs(h));
  const p = geo.attributes.position, uv = geo.attributes.uv;
  for (let i = 0; i < p.count; i++) { const r = uvfn(p.getX(i) + (a0 + a1) / 2, p.getY(i) + (b0 + b1) / 2); uv.setXY(i, r[0], r[1]); }
  const m = new THREE.Mesh(geo, mat); g.add(m);
  if (axis === 'z') m.position.set((a0 + a1) / 2, (b0 + b1) / 2, c);
  if (axis === 'xl') { m.rotation.y = Math.PI / 2; m.position.set(c, (b0 + b1) / 2, -(a0 + a1) / 2); }
  if (axis === 'xr') { m.rotation.y = -Math.PI / 2; m.position.set(c, (b0 + b1) / 2, -(a0 + a1) / 2); }
  if (axis === 'yf') { m.rotation.x = -Math.PI / 2; m.position.set((a0 + a1) / 2, c, -(b0 + b1) / 2); }
  if (axis === 'yc') { m.rotation.x = Math.PI / 2; m.position.set((a0 + a1) / 2, c, -(b0 + b1) / 2); }
  return m;
}
function box(g, w, h, d, x, y, z, mat) { const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mat); m.position.set(x, y, z); g.add(m); return m; }
function plane(g, w, h, x, y, z, mat, floor) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat); m.position.set(x, y, z);
  if (floor) m.rotation.x = -Math.PI / 2;
  g.add(m); return m;
}
const clampf = (v, a, b) => Math.max(a, Math.min(b, v));
const smooth = (p) => { p = clampf(p, 0, 1); return p * p * (3 - 2 * p); };

// ---------- segmento di corridoio + porte (ricostruito a ogni cambio tema) ----------
let seg = null;
const noND = [];
function decal(g, w, h, x, y, z, tex, o, floor) {
  const m = plane(g, w, h, x, y, z, M(tex, o.color || [0, 0, 0], { transparent: true, decal: true, emissive: o.emissive || [0, 0, 0], side: THREE.DoubleSide, fog: o.fog == null ? 0.6 : o.fog }), floor);
  m.userData.em = o.emissive || [0, 0, 0];
  m.visible = false; m.renderOrder = 3; noND.push(m);
  return m;
}
function buildDoor(i, th, g) {
  const dir = i === 0 ? 1 : -1;
  const pivot = new THREE.Group(); pivot.position.set(DXm[i] - dir * E, 0, -L + 0.012); g.add(pivot);
  const leafG = new THREE.Group(); leafG.position.x = dir * E; pivot.add(leafG);
  const leafMat = M(th.door, [1, 1, 1], { side: THREE.DoubleSide });
  const leaf = new THREE.Mesh(new THREE.PlaneGeometry(DWm, DHm, 6, 10), leafMat); leaf.position.y = DHm / 2; leafG.add(leaf);
  const d = { dir, pivot, leafG, leaf, leafMat, base: leaf.geometry.attributes.position.array.slice(), open: 0, bulged: false };
  const brass = M('white', [0.75, 0.6, 0.3]);
  box(leafG, 0.05, 0.16, 0.02, dir * 0.33, 1.0, 0.012, brass); box(leafG, 0.14, 0.028, 0.03, dir * 0.28, 1.02, 0.045, brass);
  d.plate = makePlate();
  d.plateG = new THREE.Group(); d.plateG.position.set(-0.16, 1.82, 0.016); leafG.add(d.plateG);
  plane(d.plateG, 0.32, 0.16, 0.16, -0.08, 0, M(d.plate.tex, [1, 1, 1], { emissive: [0.16, 0.13, 0.08] }));
  // indizi sull'anta
  d.graffi = decal(leafG, 0.62, 1.3, 0, 1.0, 0.014, 'scratch', { color: [1, 1, 1], emissive: [0.3, 0.29, 0.27] });
  d.gelo = decal(leafG, 0.66, 0.66, dir * 0.29, 1.0, 0.05, 'frost', { color: [1, 1, 1], emissive: [0.6, 0.7, 0.8], fog: 0.3 });
  d.ice = [];
  for (let k = 0; k < 3; k++) {
    const c = new THREE.Mesh(new THREE.ConeGeometry(0.018, 0.13 + k * 0.03, 5), M('white', [0.8, 0.9, 1], { emissive: [0.45, 0.55, 0.65] }));
    c.rotation.x = Math.PI; c.position.set(dir * (0.22 + k * 0.06), 0.93 - k * 0.015, 0.05); leafG.add(c); c.visible = false; d.ice.push(c);
  }
  d.waves = [-1, 1].map(sd => { const w = decal(leafG, 0.5, 0.5, sd * 0.2, 1.05, 0.03, 'wave', { emissive: [1, 1, 1], fog: 0.2 }); w.scale.x = sd; return w; });
  d.eye = decal(leafG, 0.6, 0.6, 0, 1.15, 0.03, 'eye', { emissive: [0.45, 1, 0.65], fog: 0.1 });
  // indizi davanti alla porta (non ruotano con l'anta)
  const f = new THREE.Group(); f.position.set(DXm[i], 0, -L); g.add(f); d.front = f;
  box(f, 0.18, 0.09, 0.1, 0, 2.3, 0.06, M('white', [0.1, 0.09, 0.08]));
  d.bulbMat = M('white', [0.3, 0.28, 0.24], { emissive: [1, 0.8, 0.5], fog: 0.2 });
  box(f, 0.13, 0.05, 0.08, 0, 2.235, 0.07, d.bulbMat);
  d.puddle = decal(f, 1.2, 1.05, 0, 0.007, 0.44, 'puddle', { color: [0.6, 0.6, 0.7], emissive: [0.05, 0.04, 0.09] }, true);
  d.gap = plane(f, 0.84, 0.07, 0, 0.035, 0.02, M('white', [0, 0, 0], { emissive: [1, 1, 1], fog: 0.1 })); d.gap.visible = false;
  d.glow = decal(f, 1.05, 1.0, 0, 0.009, 0.5, 'glow', { emissive: [1, 1, 1], fog: 0.2 }, true);
  d.glow.material.uniforms.uOpacity.value = 0.75;
  const blackM = M('white', [0, 0, 0], { fog: 0 });
  d.feet = [-1, 1].map(() => { const b = box(f, 0.11, 0.075, 0.02, 0, 0.037, 0.03, blackM); b.visible = false; return b; });
  d.feetSh = [-1, 1].map(() => { const s = plane(f, 0.15, 0.95, 0, 0.013, 0.5, M('white', [0, 0, 0], { transparent: true, opacity: 0.8, fog: 0 }), true); s.visible = false; s.renderOrder = 4; noND.push(s); return s; });
  d.flies = [];
  for (let k = 0; k < 10; k++) d.flies.push(decal(f, 0.075, 0.075, 0, 1.4, 0.2, 'fly', { color: [1, 1, 1], emissive: [0.3, 0.3, 0.3], fog: 0.2 }));
  d.frame = [];
  const gm = M('white', [0, 0, 0], { emissive: [0.45, 1, 0.65], fog: 0.1 });
  [[0.05, DHm + 0.1, -E - 0.06, DHm / 2], [0.05, DHm + 0.1, E + 0.06, DHm / 2], [DWm + 0.17, 0.05, 0, DHm + 0.08]].forEach(q => { const b = box(f, q[0], q[1], 0.03, q[2], q[3], 0.075, gm); b.visible = false; d.frame.push(b); });
  return d;
}

function buildSegment(ti) {
  if (seg) {
    scene.remove(seg.group);
    seg.group.traverse(o => { if (o.geometry) o.geometry.dispose(); if (o.material && o.material.dispose) o.material.dispose(); });
    seg.doors.forEach(d => d.plate.tex.dispose());
    noND.length = 0;
  }
  const th = THEMES3D[ti % THEMES3D.length], tint = TINTS[Math.floor(ti / THEMES3D.length) % TINTS.length];
  const g = new THREE.Group(); scene.add(g);
  const mWall = M(th.wall, tint), mFloor = M(th.floor, tint), mCeil = M(th.ceil, tint.map(v => v * 0.9));
  const mTrim = M('wood', th.trim.map(v => v * 1.7)), mDark = M('white', [0.06, 0.06, 0.06]);
  const wallUV = (a, b) => [a, b / HH], wallUVz = (a, b) => [-a, b / HH];
  const floorUV = (a, b) => [(a + HW) / (2 * HW), b / (2 * HW)];
  // guscio del corridoio (continua oltre le porte: e' il prossimo tratto)
  rect(g, 'yf', 0, -HW, HW, -BACK, L + DEEP, mFloor, floorUV);
  rect(g, 'yc', HH, -HW, HW, -BACK, L + DEEP, mCeil, (a, b) => [a + HW, b]);
  rect(g, 'xl', -HW, -BACK, L + DEEP, 0, HH, mWall, wallUVz);
  rect(g, 'xr', HW, -BACK, L + DEEP, 0, HH, mWall, wallUV);
  rect(g, 'z', -L - DEEP, -HW, HW, 0, HH, mDark, wallUV);
  // parete di fondo con i due vani
  rect(g, 'z', -L, -HW, DXm[0] - E, 0, HH, mWall, wallUV);
  rect(g, 'z', -L, DXm[0] + E, DXm[1] - E, 0, HH, mWall, wallUV);
  rect(g, 'z', -L, DXm[1] + E, HW, 0, HH, mWall, wallUV);
  rect(g, 'z', -L, DXm[0] - E, DXm[0] + E, DHm, HH, mWall, wallUV);
  rect(g, 'z', -L, DXm[1] - E, DXm[1] + E, DHm, HH, mWall, wallUV);
  box(g, 0.1, HH, DEEP, 0, HH / 2, -L - DEEP / 2 - 0.05, mDark);            // divisorio dietro le porte
  box(g, 2 * HW, HH, 0.08, 0, HH / 2 + DHm, -L - 0.05, mDark).scale.y = 0.001;
  // stipiti
  DXm.forEach(x => {
    box(g, 0.07, DHm + 0.07, 0.08, x - E - 0.035, (DHm + 0.07) / 2, -L + 0.03, mTrim);
    box(g, 0.07, DHm + 0.07, 0.08, x + E + 0.035, (DHm + 0.07) / 2, -L + 0.03, mTrim);
    box(g, DWm + 0.14, 0.07, 0.08, x, DHm + 0.035, -L + 0.03, mTrim);
  });
  // lampada a soffitto
  const lampMat = M('white', [0.5, 0.5, 0.45], { emissive: [0.9, 0.85, 0.7], fog: 0.3 });
  if (th.ceil === 'ceilCellar') { box(g, 0.012, 0.35, 0.012, 0, HH - 0.175, -3.4, mDark); const b = new THREE.Mesh(new THREE.SphereGeometry(0.06, 6, 5), lampMat); b.position.set(0, HH - 0.38, -3.4); g.add(b); }
  else { box(g, 0.5, 0.04, 0.16, 0, HH - 0.02, -3.4, M('white', [0.3, 0.3, 0.28])); box(g, 0.44, 0.03, 0.1, 0, HH - 0.05, -3.4, lampMat); }
  // uscita di sicurezza (solo pittogramma) sopra il pilastro centrale
  const exitMat = M('exit', [0.3, 0.3, 0.3], { emissive: [0.75, 0.95, 0.8], fog: 0.3 });
  box(g, 0.3, 0.16, 0.05, 0, 2.32, -L + 0.04, M('white', [0.1, 0.25, 0.14]));
  rect(g, 'z', -L + 0.067, -0.14, 0.14, 2.25, 2.39, exitMat, (a, b) => [(a + 0.14) / 0.28, (b - 2.25) / 0.14 * 0.82 + 0.09]);
  // oggetti di scena
  const P = th.props, red = M('white', [0.75, 0.1, 0.08]), grey = M('white', [0.72, 0.7, 0.62]);
  if (P.includes('estintore')) {
    const ex = new THREE.Group(); ex.position.set(HW - 0.1, 0, -4.1); g.add(ex);
    const c = new THREE.Mesh(new THREE.CylinderGeometry(0.075, 0.075, 0.42, 7), red); c.position.y = 0.98; ex.add(c);
    box(ex, 0.05, 0.09, 0.05, 0, 1.24, 0, mDark); box(ex, 0.03, 0.02, 0.13, 0, 1.3, 0.03, mDark); box(ex, 0.02, 0.26, 0.02, -0.05, 1.1, 0.085, mDark);
    box(ex, 0.02, 0.2, 0.2, 0.09, 1.55, 0, red);
  }
  if (P.includes('termosifone')) {
    const rad = new THREE.Group(); rad.position.set(-HW + 0.06, 0, -3.9); g.add(rad);
    for (let k = 0; k < 8; k++) box(rad, 0.09, 0.55, 0.055, 0, 0.47, -0.28 + k * 0.08, grey);
    box(rad, 0.03, 0.03, 0.78, 0, 0.16, 0, grey);
  }
  if (P.includes('quadro')) {
    const q = plane(g, 0.7, 0.7, HW - 0.02, 1.55, -4.2, M('painting', [1, 1, 1])); q.rotation.y = -Math.PI / 2;
    box(g, 0.3, 0.75, 0.9, HW - 0.16, 0.375, -2.7, mTrim);      // consolle
    box(g, 0.1, 0.22, 0.1, HW - 0.16, 0.86, -2.7, M('white', [0.45, 0.16, 0.14]));
  }
  if (P.includes('orologio')) { const q = plane(g, 0.42, 0.42, -HW + 0.02, 2.0, -4.3, M('clock', [1, 1, 1], { transparent: true })); q.rotation.y = Math.PI / 2; noND.push(q); }
  if (P.includes('corrimano')) [-1, 1].forEach(sd => box(g, 0.05, 0.05, L + BACK, sd * (HW - 0.07), 0.92, (BACK - L) / 2, grey));
  if (P.includes('armadietti')) for (let k = 0; k < 4; k++) {
    const q = plane(g, 0.62, 1.85, -HW + 0.31, 0.925, -2.6 - k * 0.63, M('locker', [1, 1, 1])); q.rotation.y = Math.PI / 2;
    box(g, 0.3, 1.85, 0.62, -HW + 0.15, 0.925, -2.6 - k * 0.63, M('white', [0.22, 0.31, 0.39])).position.x = -HW + 0.14;
    q.position.x = -HW + 0.295;
  }
  if (P.includes('tubi')) {
    [[-0.9, 0.06], [-0.72, 0.035], [1.0, 0.05]].forEach(q => { const c = new THREE.Mesh(new THREE.CylinderGeometry(q[1], q[1], L + BACK, 6), M('white', [0.32, 0.3, 0.28])); c.rotation.x = Math.PI / 2; c.position.set(q[0], HH - 0.14, (BACK - L) / 2); g.add(c); });
  }
  if (P.includes('quadroElettrico')) { box(g, 0.1, 0.6, 0.45, HW - 0.05, 1.5, -4.0, M('white', [0.4, 0.42, 0.4])); box(g, 0.03, 1.0, 0.03, HW - 0.03, 2.1, -4.0, mDark); box(g, 0.02, 0.05, 0.05, HW - 0.11, 1.32, -3.9, M('white', [0, 0, 0], { emissive: [1, 0.15, 0.1] })); }
  // ombra di qualcuno alle tue spalle (caccia / boss)
  const shadow = plane(g, 1.5, 3.0, 0, 0.011, -3.6, M('human', [0, 0, 0], { transparent: true, opacity: 0.8, fog: 0 }), true);
  shadow.visible = false; shadow.renderOrder = 2; noND.push(shadow);
  seg = { group: g, themeIdx: ti, th, lampMat, exitMat, shadow, doors: [buildDoor(0, th, g), buildDoor(1, th, g)] };
}

// ---------- la creatura: una persona qualunque con qualcosa di sbagliato (retro/figure.js) ----------
const figKit = { M: (tex, color, o) => M(tex, color, o), T: T0, noND };
const F = buildFigureRaw({ clothing: 'cardigan', hair: 'short', pose: 'stand', shadow: false,
  anomalies: { neckTilt: 0.52, armLength: 1.28, wideSmile: true } }, figKit);
scene.add(F.group); F.group.visible = false;
const FIG_EYE = 1.58;

// ---------- post-processing (retro/post.js, stile 8) ----------
const rtColor = new THREE.WebGLRenderTarget(IW, IH, { depthBuffer: true, generateMipmaps: false, magFilter: THREE.NearestFilter, minFilter: THREE.NearestFilter });
const rtND = new THREE.WebGLRenderTarget(IW, IH, { depthBuffer: true, generateMipmaps: false, magFilter: THREE.NearestFilter, minFilter: THREE.NearestFilter });
const post = createPost(), bloom = createBloom();
post.u.tColor.value = rtColor.texture; post.u.tND.value = rtND.texture; post.u.tBloom.value = bloom.texture;
post.u.uStyle.value = 8; post.u.uRes.value.set(IW, IH); post.u.uOut.value.set(IW, IH);
const ndClear = new THREE.Color().setRGB(0, 0, 1);
const fx = { fade: 0, red: 0, flash: 0 };      // dissolvenze: le disegna l'HUD 2D sopra la scena

// icone pixel art di style-lab per l'HUD (js/render.js le usa se presenti)
window.PX_ICONS = { tap: pxIcon('mano', 1), occhio: pxIcon('occhio', 1) };

// ---------- aggiornamento dallo stato di gioco ----------
const cam = { x: 0, z: CAM_Z };
let lastRoom = null, lastDoors = null, lastNow = performance.now();
const tmpV = new THREE.Vector3();
const setEm = (mat, c, k) => mat.uniforms.uEmissive.value.setRGB(c[0] * k, c[1] * k, c[2] * k);

function updateDoor(d, i, room, dt, lit, T) {
  const gd = room.doors[i], st = S.state, b = room.boss;
  const isOpen = S.chosen === i && (st === 'reveal' || st === 'safe' || st === 'scare') && !(b && b.type === 'rito');
  d.open += ((isOpen ? 1 : 0) - d.open) * (1 - Math.exp(-dt * (isOpen ? 5 : 30)));
  d.pivot.rotation.y = d.dir * d.open * 1.75;
  const cl = {};
  gd.clues.forEach(c => { cl[c.type] = clueA(c, room); });
  const has = t => cl[t] !== undefined && cl[t] > 0 && d.open < 0.3;
  const k = lit ? 1 : 0.12;
  const op = (m, a) => { m.visible = a > 0; if (a > 0) { m.material.uniforms.uOpacity.value = a; const e = m.userData.em; if (e) setEm(m.material, e, k); } };
  // colpi: scossone + onde
  let jolt = 0;
  if (has('colpi')) {
    const ph = (room.t + 0.01) % 2.4, kk = ph < 1.1 ? 1 - ph / 1.1 : 0;
    [0, 0.25, 0.5].forEach(o => { if (ph >= o && ph < o + 0.2) jolt = Math.sin((ph - o) / 0.2 * 30) * 0.03 * (1 - (ph - o) / 0.2); });
    d.waves.forEach((w, n) => { op(w, cl.colpi * Math.max(0.45, kk)); const s = 0.8 + (1 - kk) * 0.5; w.scale.set((n ? 1 : -1) * s, s, 1); w.position.x = (n ? 1 : -1) * (0.12 + (1 - kk) * 0.1); });
  } else d.waves.forEach(w => { w.visible = false; });
  d.leafG.position.z = jolt;
  // porta che respira: l'anta si gonfia verso di te
  const pos = d.leaf.geometry.attributes.position;
  if (has('respiro')) {
    const s = (0.5 - 0.5 * Math.cos(T * 2.6 + gd.seed)) * cl.respiro;
    for (let v = 0; v < pos.count; v++) { const x = d.base[v * 3], y = d.base[v * 3 + 1]; pos.setZ(v, 0.3 * s * Math.cos(x / DWm * Math.PI) * Math.cos(y / DHm * Math.PI)); }
    pos.needsUpdate = true; d.leaf.geometry.computeVertexNormals(); d.bulged = true;
    setEm(d.leafMat, [0.1, 0.09, 0.08], s * k);
  } else if (d.bulged) {
    for (let v = 0; v < pos.count; v++) pos.setZ(v, 0);
    pos.needsUpdate = true; d.leaf.geometry.computeVertexNormals(); d.bulged = false; setEm(d.leafMat, [0, 0, 0], 0);
  }
  if (b && b.lit === i && b.litT > 0) setEm(d.leafMat, [1, 0.85, 0.5], clampf(b.litT / 0.3, 0, 1)); else if (!d.bulged) setEm(d.leafMat, [0, 0, 0], 0);
  // targa storta
  d.plateG.rotation.z = has('targa') ? -1.05 + Math.sin(T * 2.4) * 0.22 : 0;
  op(d.graffi, has('graffi') ? cl.graffi : 0);
  op(d.gelo, has('gelo') ? cl.gelo : 0);
  d.ice.forEach(c => { c.visible = has('gelo'); });
  op(d.puddle, has('liquido') ? cl.liquido : 0);
  if (d.puddle.visible) { const gp = clampf(0.55 + room.t / 2.5, 0.55, 1); d.puddle.scale.set(gp, gp, 1); d.puddle.position.z = 0.44 * gp; }
  // luce sotto la porta: calda e ferma = sicura ; fredda con un'ombra che si muove = qualcuno e' li'
  const warm = has('calda'), cold = has('ombra');
  d.gap.visible = warm || cold; d.glow.visible = warm || cold;
  if (warm || cold) {
    const a = (warm ? cl.calda : cl.ombra) * k, c = warm ? [1.5, 1.0, 0.42] : [0.62, 0.72, 0.7];
    const pulse = warm ? 0.9 + 0.1 * Math.sin(T * 3 + gd.seed) : 1;
    setEm(d.gap.material, c, a * pulse); setEm(d.glow.material, c, a * pulse);
  }
  const sx = Math.sin(T * 1.5 + gd.seed) * 0.22;
  d.feet.forEach((f, n) => { f.visible = cold; f.position.x = sx + (n ? 0.09 : -0.09); });
  d.feetSh.forEach((f, n) => { f.visible = cold; f.position.x = sx * 1.15 + (n ? 0.11 : -0.11); });
  d.flies.forEach((f, n) => {
    op(f, has('mosche') ? cl.mosche : 0);
    const w = 2.2 + (n % 4) * 0.7, ph = gd.seed + n * 1.7;
    f.position.set(Math.cos(T * w + ph) * (0.22 + (n % 3) * 0.1), 1.25 + Math.sin(T * w * 1.31 + ph * 2) * (0.5 + (n % 2) * 0.2), 0.12 + (n % 4) * 0.07);
  });
  // regalo: la porta sicura si illumina
  const gl = room.glow > 0 && !gd.creature && d.open < 0.3;
  d.eye.visible = gl; d.frame.forEach(f => { f.visible = gl; });
  if (gl) d.eye.material.uniforms.uOpacity.value = clampf(room.glow, 0, 1) * (0.7 + 0.3 * Math.sin(T * 10));
  // applique sopra la porta
  const on = (has('luce') ? flick(T, gd.seed) : true) ? 1 : 0;
  setEm(d.bulbMat, [1, 0.8, 0.5], on * k);
  return on;
}

let frames = 0, fpsT = performance.now(), fps = 0;
function render() {
  const now = performance.now(), dt = Math.min(0.1, (now - lastNow) / 1000); lastNow = now;
  frames++; if (now - fpsT >= 1000) { fps = frames * 1000 / (now - fpsT); frames = 0; fpsT = now; }
  const room = S.room, st = S.state, T = S.time, b = room.boss;
  if (!seg || seg.themeIdx !== S.theme.idx) buildSegment(S.theme.idx);
  if (room !== lastRoom || room.doors !== lastDoors) {
    const snap = room !== lastRoom;
    lastRoom = room; lastDoors = room.doors;
    seg.doors.forEach((d, i) => { d.plate.set(room.plates[i]); d.open = 0; });
    if (snap) { cam.x = 0; cam.z = 1.0; }
  }
  // ----- camera: la camminata in 3D
  let tx = 0, tz = CAM_Z, bob = 0, fade = 0, snapCam = false;
  const dx = S.chosen >= 0 ? DXm[S.chosen] : 0;
  if (st === 'walk') {
    const p = clampf(S.t / DUR.walk, 0, 1), e = 1 - (1 - p) * (1 - p);
    tz = 1.0 + (CAM_Z - 1.0) * e; bob = Math.sin(p * Math.PI * 5) * 0.04 * (1 - p * 0.6); fade = clampf(1 - p * 2.6, 0, 1); snapCam = true;
  } else if (st === 'reveal') {
    const p = smooth(S.t / DUR.reveal); tx = dx * 0.8 * p; tz = CAM_Z + (-3.7 - CAM_Z) * p; bob = Math.sin(p * Math.PI * 3) * 0.025; snapCam = true;
  } else if (st === 'safe') {
    const p = clampf(S.t / DUR.safe, 0, 1);
    if (S.chosen >= 0) { tx = dx * (0.8 + 0.2 * p); tz = -3.7 + (-L - 1.7 + 3.7) * p; snapCam = true; } else tz = CAM_Z - 2 * p;
    bob = Math.sin(p * Math.PI * 4) * 0.035; fade = clampf((p - 0.55) / 0.45, 0, 1);
  } else if (st === 'scare') {
    if (S.chosen >= 0) { tx = dx * 0.8; tz = -3.7; }
    const p = S.t / DUR.scare; fade = p > 0.88 ? (p - 0.88) / 0.12 : 0;
  } else if (b && b.phase === 'gap') { const p = clampf(b.pt / 0.45, 0, 1); tz = CAM_Z - 1.4 * p; fade = p; bob = Math.sin(p * 12) * 0.04; }
  else if (st === 'gameover') fade = 0.55;
  const kc = snapCam ? 1 : 1 - Math.exp(-dt * 10);
  cam.x += (tx - cam.x) * kc; cam.z += (tz - cam.z) * kc;
  const sh = S.shake * 0.06 + (st === 'scare' ? 0.03 * (1 - S.t / DUR.scare) : 0);
  camera.position.set(cam.x + Math.sin(T * 0.5) * 0.025 + (Math.random() - 0.5) * sh, CAM_Y + bob + Math.sin(T * 0.83) * 0.01 + (Math.random() - 0.5) * sh, cam.z);
  camera.rotation.set(PITCH + (st === 'safe' || st === 'scare' ? 0.06 : 0) * (st === 'safe' ? clampf(S.t / DUR.safe * 2, 0, 1) : 1), Math.sin(T * 0.29) * 0.012 - cam.x * 0.05, Math.sin(T * 0.37) * 0.006);
  camera.updateMatrixWorld(); camera.matrixWorldInverse.copy(camera.matrixWorld).invert();

  // ----- luci
  const inPlay = st === 'room' || st === 'reveal';
  const lit = lightOn(room) || !inPlay;
  const k = lit ? 1 : 0.05, dim = 1 - room.dark * 1.6;
  const light = st === 'title' ? 0.8 : S.light;
  const fl = 0.93 + 0.05 * Math.sin(T * 11.3) + 0.035 * Math.sin(T * 23.7 + 1.3) - (light < 0.25 && Math.sin(T * 13) > 0.6 ? 0.25 : 0);
  const LI = LOOK.light, ti = (0.16 + 1.7 * light) * fl * (lit ? 1 : 0.3) * LI;
  G.uLPos.value[0].set(0.16, -0.28, 0.05); G.uLCol.value[0].setRGB(1.5 * ti, 1.08 * ti, 0.66 * ti);       // torcia = like
  const lc = seg.th.lamp, li = 0.8 * LI * k * dim * (0.45 + 0.55 * light);
  G.uLPos.value[1].set(0, HH - 0.25, -3.4).applyMatrix4(camera.matrixWorldInverse); G.uLCol.value[1].setRGB(lc[0] * li, lc[1] * li, lc[2] * li);
  setEm(seg.lampMat, [0.9 * lc[0], 0.9 * lc[1], 0.9 * lc[2]], k);
  setEm(seg.exitMat, [0.75, 0.95, 0.8], lit ? 1 : 0.5);
  seg.doors.forEach((d, i) => {
    const on = updateDoor(d, i, room, dt, lit, T) * k * dim;
    G.uLPos.value[2 + i].set(DXm[i], 2.15, -L + 0.35).applyMatrix4(camera.matrixWorldInverse);
    G.uLCol.value[2 + i].setRGB(0.8 * on, 0.6 * on, 0.34 * on);
  });
  const amb = k * (0.45 + 0.55 * light) * dim;
  G.uAmbient.value.setRGB(LOOK.amb[0] * amb, LOOK.amb[1] * amb, LOOK.amb[2] * amb);
  const chase = S.caccia.left > 0 || (b && b.type === 'fuga' && st === 'boss');
  const fg = seg.th.fog;
  const fk = (lit ? 1 : 0.2) * (0.35 + 0.65 * light);
  G.uFogDen.value = LOOK.fog[0] + room.dark * 0.1 + (1 - light) * 0.03;
  G.uFogCol.value.setRGB((fg[0] + (chase ? 0.05 : 0)) * fk, fg[1] * fk, fg[2] * fk);
  // ombra alle spalle
  const sw = !!chase && (st === 'room' || st === 'boss' || st === 'walk');
  seg.shadow.visible = sw;
  if (sw) { const u = 1 - timerFrac(); seg.shadow.position.set(cam.x + Math.sin(T * 2) * 0.05, 0.011, cam.z - 3.0 - u * 0.5); seg.shadow.scale.set(0.9 + u * 0.4, 0.9 + u * 0.5, 1); seg.shadow.material.uniforms.uOpacity.value = 0.55 + u * 0.4; }

  // ----- creatura
  const ci = room.doors[0].creature ? 0 : room.doors[1].creature ? 1 : -1;
  const behind = S.chosen >= 0 && S.chosen === ci;
  const showFig = (st === 'reveal' && behind) || st === 'scare';
  F.group.visible = showFig;
  if (showFig) {
    const base = S.chosen >= 0 ? tmpV.set(DXm[S.chosen], 0, -L - 0.95) : tmpV.set(0, 0, camera.position.z - 3.4);
    const kk = st === 'scare' ? smooth((S.t / DUR.scare - 0.16) / 0.26) : 0;
    const tzc = camera.position.z - 0.9, tyc = camera.position.y - FIG_EYE;
    F.group.position.set(base.x + (camera.position.x - base.x) * kk, tyc * kk, base.z + (tzc - base.z) * kk);
    F.group.rotation.y = Math.atan2(camera.position.x - F.group.position.x, camera.position.z - F.group.position.z);
    // da lontano sembra una persona; da vicino la testa si piega troppo
    F.update({ breathe: Math.sin(T * 1.25), sway: Math.sin(T * 0.6), blink: (T % 4.3) > 4.17 ? 0.1 : 1, tilt: 0.05 + kk * 0.5 + Math.sin(T * 9) * 0.02 * kk });
  }

  // ----- passate: scena 360x640 -> normali/profondita' (contorno solo sulla creatura, foschia) -> bloom -> post
  G.uPass.value = 0;
  renderer.setRenderTarget(rtColor); renderer.setClearColor(0x000000, 1);
  renderer.render(scene, camera);
  // senza la creatura in scena la passata serve solo alla foschia: basta aggiornarla un frame si' e uno no
  if (F.group.visible || (frames & 1) === 0) {
    const hidden = [];
    noND.forEach(m => { if (m.visible) { m.visible = false; hidden.push(m); } });
    G.uPass.value = 1;
    renderer.setRenderTarget(rtND); renderer.setClearColor(ndClear, 0);
    renderer.render(scene, camera);
    G.uPass.value = 0; hidden.forEach(m => { m.visible = true; });
  }
  bloom.render(renderer, rtColor.texture, IW, IH);
  post.u.uTime.value = T;
  renderer.setRenderTarget(null);
  renderer.render(post.scene, post.camera);
  fx.fade = clampf(fade, 0, 1);
  fx.red = chase && st !== 'gameover' ? 0.3 + 0.16 * Math.sin(T * 8) : (st === 'scare' ? 0.22 : 0);
  fx.flash = S.flash * 0.3 + S.amuletFx * 0.1;
}

window.Scene3D = { render, fx, G, post, get fps() { return fps; }, renderer };
