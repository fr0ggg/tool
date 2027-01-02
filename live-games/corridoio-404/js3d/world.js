// CORRIDOIO 404 - scena 3D (three.js): corridoio in prima persona che finisce su una parete con due porte.
// Legge lo stato di gioco (S, DUR, CONFIG... definiti negli script classici) e lo traduce in
// camera, porte, indizi, luci e creatura. Look: stile 8 "PSX ibrido" di style-lab (copie non modificate in retro/):
// scena 360x640 -> passata normali/profondita' -> bloom -> retro/post.js (uStyle 8) -> upscale nearest.
import * as THREE from '../vendor/three.module.js';
import { createSide, makeFeetTex, makeStainTex, dip, SIDE, BACKDOOR_Z } from './side.js';
import { createLoops } from './loops.js';
import { makeTextures } from '../retro/textures.js';
import { createPost, createBloom } from '../retro/post.js';
import { createCreatures } from './creature.js';
import { createWalker } from './walk.js';
import { createScares } from './scares.js';
import { createAtmo } from './atmo.js';
import { createScenari } from './scenari.js';
import { createRari } from './rari.js';
import { PSX_IBRIDO } from '../retro/pipeline.js';
import { createMaterials, quality } from './material.js';
import { makeGameTextures, makePlate } from './tex.js';

// risoluzione interna: 480x854 (lato PS2 dell'ibrido). ?res=360 la forza piu' bassa; senza parametro,
// se il computer non regge (meno di ~24 fps per qualche secondo) scende da sola a 360x640.
const RES_Q = +(new URLSearchParams(location.search).get('res') || 0);
let IW = RES_Q === 360 ? 360 : 480, IH = RES_Q === 360 ? 640 : 854;
const MB = window.MOB || null;      // telefono: larghezza fissa, altezza secondo lo schermo
if (MB) { IW = RES_Q || MB.resW(); IH = Math.round(IW / MB.ratio); }
const HW = 1.3, HH = 2.6, L = 6, BACK = 7.5, DEEP = 8;
const CAM_Y = 1.5, CAM_Z = -1.5, PITCH = -0.07, FOV = 62;
const DXm = [-0.62, 0.62], DWm = 0.88, DHm = 2.05, E = DWm / 2;

const glc = document.getElementById('gl');
const renderer = new THREE.WebGLRenderer({ canvas: glc, antialias: false, alpha: false, powerPreference: 'high-performance' });
renderer.setPixelRatio(1);
renderer.setSize(IW, IH, false);
const T0 = makeTextures(), TG = makeGameTextures();
for (const k in TG) T0[k] = { low: TG[k], hi: TG[k], px: TG[k] };
const texOf = (n) => (typeof n === 'string' ? (T0[n].hi || T0[n].px) : n);      // texture 256 px filtrate (lato PS2)
const LOOK = PSX_IBRIDO;
const { G, M } = createMaterials(texOf);
G.uSnap.value.set(IW, IH); G.uAffine.value = LOOK.affine;
G.uTone.value = LOOK.tone; G.uAO.value = LOOK.ao; G.uRoom.value.set(HW, HH, L);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(FOV, 9 / 16, 0.06, 16);
// stessa vista in orizzontale qualunque sia l'altezza (sugli schermi corti si allarga un poco, cosi' restano pavimento e soffitto)
function fitCamera() {
  const a = MB.ratio, half = Math.tan(FOV * Math.PI / 360) * (9 / 16) / a * (a > 9 / 16 ? Math.sqrt(a * 16 / 9) : 1);
  camera.aspect = a; camera.fov = Math.atan(half) * 360 / Math.PI; camera.updateProjectionMatrix(); fov0 = camera.fov;
}
let fov0 = camera.fov;
if (MB) { fitCamera(); MB.watch(glc); }
const baseFov = () => fov0;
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
function box(g, w, h, d, x, y, z, mat) { if (mat.defines && !mat.defines.VLIT && Math.max(w, h, d) < 1.2) { mat.defines.VLIT = 1; mat.needsUpdate = true; }      // oggetti piccoli: luce per vertice (costa meno, non si nota)
  const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mat); m.position.set(x, y, z); g.add(m); return m; }
function plane(g, w, h, x, y, z, mat, floor) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat); m.position.set(x, y, z);
  if (floor) m.rotation.x = -Math.PI / 2;
  g.add(m); return m;
}
const clampf = (v, a, b) => Math.max(a, Math.min(b, v));
const smooth = (p) => { p = clampf(p, 0, 1); return p * p * (3 - 2 * p); };

// ---------- segmento di corridoio + porte (ricostruito a ogni cambio tema) ----------
let seg = null;
const side = createSide({ THREE, M, box, rect, plane, K: { HW, HH, DHm, BACK, L } }), loops = createLoops(), feetTex = makeFeetTex(THREE), stainTex = makeStainTex(THREE), wetTex = makeStainTex(THREE, 0.78);
// l'acqua che esce da sotto la porta: sulla moquette riflette, sui pavimenti chiari li scurisce
const WET = [[[0.3, 0.28, 0.25], [0.026, 0.027, 0.028]], [[0.18, 0.2, 0.18], [0.012, 0.014, 0.014]], [[0.15, 0.145, 0.13], [0.014, 0.014, 0.014]], [[0.34, 0.35, 0.34], [0.026, 0.029, 0.031]]];
const noND = [];
function decal(g, w, h, x, y, z, tex, o, floor) {
  const m = plane(g, w, h, x, y, z, M(tex, o.color || [0, 0, 0], { transparent: true, decal: true, emissive: o.emissive || [0, 0, 0], side: THREE.DoubleSide, fog: o.fog == null ? 0.6 : o.fog }), floor);
  m.userData.em = o.emissive || [0, 0, 0];
  m.visible = false; m.renderOrder = 3; noND.push(m);
  return m;
}
function buildDoor(i, th, g) {
  const dir = i === 0 ? 1 : -1;
  const rootG = new THREE.Group(); rootG.position.set(DXm[i], 0, -L); g.add(rootG);      // gli scenari spostano questo
  const pivot = new THREE.Group(); pivot.position.set(-dir * E, 0, 0.012); rootG.add(pivot);
  const leafG = new THREE.Group(); leafG.position.x = dir * E; pivot.add(leafG);
  const leafMat = M(th.door, [1, 1, 1], { side: THREE.DoubleSide, vlit: true });
  const leaf = new THREE.Mesh(new THREE.PlaneGeometry(DWm, DHm, 8, 16), leafMat); leaf.position.y = DHm / 2; leafG.add(leaf);
  const d = { dir, root: rootG, pivot, leafG, leaf, leafMat, base: leaf.geometry.attributes.position.array.slice(), open: 0, bulged: false };
  const brass = M('white', [0.75, 0.6, 0.3]);
  box(leafG, 0.05, 0.16, 0.02, dir * 0.33, 1.0, 0.012, brass); d.lever = new THREE.Group(); d.lever.position.set(dir * 0.33, 1.02, 0.045); leafG.add(d.lever); box(d.lever, 0.14, 0.028, 0.03, -dir * 0.055, 0, 0, brass);
  d.ang = 0; d.vel = 0; d.tO = -1; d.fl = {};
  d.plate = makePlate();
  d.plateG = new THREE.Group(); d.plateG.position.set(-0.16, 1.82, 0.016); leafG.add(d.plateG);
  plane(d.plateG, 0.32, 0.16, 0.16, -0.08, 0, M(d.plate.tex, [1, 1, 1], { emissive: [0.16, 0.13, 0.08] }));
  // indizi sull'anta
  d.graffi = decal(leafG, 0.62, 1.3, 0, 1.0, 0.014, 'scratch', { color: [1, 1, 1], emissive: [0.03, 0.025, 0.02], fog: 1 });
  d.gelo = decal(leafG, 0.66, 0.66, dir * 0.29, 1.0, 0.05, 'frost', { color: [1, 1, 1], emissive: [0.6, 0.7, 0.8], fog: 0.3 });
  d.ice = [];
  for (let k = 0; k < 3; k++) {
    const c = new THREE.Mesh(new THREE.ConeGeometry(0.018, 0.13 + k * 0.03, 5), M('white', [0.8, 0.9, 1], { emissive: [0.45, 0.55, 0.65] }));
    c.rotation.x = Math.PI; c.position.set(dir * (0.22 + k * 0.06), 0.93 - k * 0.015, 0.05); leafG.add(c); c.visible = false; d.ice.push(c);
  }
  // ferramenta: spioncino, chiudiporta, toppa
  const dk = M('white', [0.07, 0.065, 0.06]);
  const peep = new THREE.Mesh(new THREE.CylinderGeometry(0.016, 0.016, 0.012, 10), brass); peep.rotation.x = Math.PI / 2; peep.position.set(0, 1.5, 0.008); leafG.add(peep);
  const lens = new THREE.Mesh(new THREE.CylinderGeometry(0.008, 0.008, 0.014, 8), dk); lens.rotation.x = Math.PI / 2; lens.position.set(0, 1.5, 0.009); leafG.add(lens);
  box(leafG, 0.012, 0.03, 0.006, dir * 0.33, 0.9, 0.024, dk);
  box(leafG, 0.2, 0.045, 0.05, -dir * 0.3, DHm - 0.06, 0.03, M('white', [0.32, 0.31, 0.29]));
  const arm = box(leafG, 0.26, 0.012, 0.014, -dir * 0.16, DHm - 0.03, 0.06, M('white', [0.32, 0.31, 0.29])); arm.rotation.y = dir * 0.25;
  // cio' che e' montato sull'anta segue il rigonfiamento quando la porta "respira"
  d.hw = leafG.children.filter(o => o !== leaf).map(o => { const lx = o.position.x, ly = o.position.y - DHm / 2; return { o, z0: o.position.z, f: Math.max(0, Math.cos(lx / DWm * Math.PI) * Math.cos(ly / DHm * Math.PI)) }; });
  // indizi davanti alla porta (non ruotano con l'anta)
  const f = new THREE.Group(); rootG.add(f); d.front = f;
  box(f, 0.18, 0.09, 0.1, 0, 2.3, 0.06, M('white', [0.1, 0.09, 0.08]));
  d.bulbMat = M('white', [0.3, 0.28, 0.24], { emissive: [1, 0.8, 0.5], fog: 0.2 });
  box(f, 0.13, 0.05, 0.08, 0, 2.235, 0.07, d.bulbMat);
  d.puddle = decal(f, 1.2, 1.05, 0, 0.007, 0.44, wetTex, { color: WET[S.theme.idx % 4][0], emissive: WET[S.theme.idx % 4][1] }, true);
  d.gap = plane(f, 0.84, 0.07, 0, 0.035, 0.02, M('white', [0, 0, 0], { emissive: [1, 1, 1], fog: 0.1 })); d.gap.visible = false;
  d.glow = decal(f, 1.05, 1.0, 0, 0.009, 0.5, 'glow', { emissive: [1, 1, 1], fog: 0.2 }, true);
  d.glow.material.uniforms.uOpacity.value = 0.75;
  const blackM = M('white', [0, 0, 0], { fog: 0 });
  d.feet = [-1, 1].map(() => { const b = box(f, 0.11, 0.075, 0.02, 0, 0.037, 0.03, blackM); b.visible = false; return b; });
  d.feetSh = [-1, 1].map(() => { const s = plane(f, 0.19, 0.95, 0, 0.013, 0.5, M(feetTex, [0, 0, 0], { transparent: true, opacity: 0.9, fog: 0 }), true); s.visible = false; s.renderOrder = 4; noND.push(s); return s; });
  d.flies = [];
  for (let k = 0; k < 10; k++) d.flies.push(decal(f, 0.075, 0.075, 0, 1.4, 0.2, 'fly', { color: [1, 1, 1], emissive: [0.3, 0.3, 0.3], fog: 0.2 }));
  // polvere che cade quando qualcuno bussa da dentro
  d.dust = [];
  for (let k = 0; k < 12; k++) { const q = plane(f, 0.012, 0.012, 0, 2, 0.06, M('white', [0.8, 0.75, 0.65], { transparent: true, opacity: 0.8, fog: 0.5 })); q.visible = false; noND.push(q); d.dust.push(q); }
  // voti della chat: puntini fiochi sull'architrave
  d.votes = [];
  for (let k = 0; k < 6; k++) { const q = box(f, 0.022, 0.022, 0.01, (k - 2.5) * 0.07, DHm + 0.036, 0.075, M('white', [0, 0, 0], { emissive: [0.9, 0.62, 0.3], fog: 0.3 })); q.visible = false; d.votes.push(q); }
  return d;
}

// Unisce in una sola mesh tutti i pezzi fermi che usano lo stesso materiale (pareti, cornici, oggetti): meno chiamate di disegno.
function mergeStatic(g) {
  const groups = new Map();
  g.children.slice().forEach(o => { if (o.isMesh && !o.userData.dyn && o.visible && o.renderOrder === 0) { if (!groups.has(o.material)) groups.set(o.material, []); groups.get(o.material).push(o); } });
  groups.forEach((list, mat) => {
    if (list.length < 2) return;
    const P = [], N = [], U = []; const v = new THREE.Vector3(), nm = new THREE.Matrix3();
    list.forEach(o => {
      o.updateMatrix(); nm.getNormalMatrix(o.matrix);
      const ge = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry, p = ge.attributes.position, n = ge.attributes.normal, u = ge.attributes.uv;
      for (let i = 0; i < p.count; i++) {
        v.fromBufferAttribute(p, i).applyMatrix4(o.matrix); P.push(v.x, v.y, v.z);
        v.fromBufferAttribute(n, i).applyMatrix3(nm).normalize(); N.push(v.x, v.y, v.z);
        U.push(u.getX(i), u.getY(i));
      }
      g.remove(o); o.geometry.dispose(); if (ge !== o.geometry) ge.dispose();
    });
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); geo.setAttribute('normal', new THREE.Float32BufferAttribute(N, 3)); geo.setAttribute('uv', new THREE.Float32BufferAttribute(U, 2));
    g.add(new THREE.Mesh(geo, mat));
  });
}
// ombra di chi ti segue: una sagoma morbida, senza bordi
const shadowTex = (() => {
  const c = document.createElement('canvas'); c.width = 64; c.height = 128; const x = c.getContext('2d');
  const blob = (cx, cy, rx, ry, a) => { x.save(); x.translate(cx, cy); x.scale(rx, ry); const gr = x.createRadialGradient(0, 0, 0, 0, 0, 1); gr.addColorStop(0, 'rgba(255,255,255,' + a + ')'); gr.addColorStop(0.55, 'rgba(255,255,255,' + a * 0.6 + ')'); gr.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = gr; x.fillRect(-1, -1, 2, 2); x.restore(); };
  blob(32, 22, 11, 13, 0.75); blob(32, 50, 21, 20, 0.8); blob(32, 84, 17, 34, 0.8); blob(22, 60, 9, 30, 0.45); blob(42, 60, 9, 30, 0.45);
  return new THREE.CanvasTexture(c);
})();
function buildSegment(ti) {
  if (seg) {
    scenari.leave(seg); rari.leave();
    scene.remove(seg.group);
    seg.group.traverse(o => { if (o.geometry) o.geometry.dispose(); if (o.material && o.material.dispose) o.material.dispose(); });
    seg.doors.forEach(d => d.plate.tex.dispose());
    noND.length = 0;
    atmo.dispose(camera);
  }
  const th = THEMES3D[ti % THEMES3D.length], tint = TINTS[Math.floor(ti / THEMES3D.length) % TINTS.length];
  const g = new THREE.Group(); scene.add(g);
  // pezzi separati, cosi' uno scenario (js3d/scenari.js) puo' tenerne alcuni e sostituire gli altri
  const sub = () => { const q = new THREE.Group(); g.add(q); return q; }, gF = sub(), gS = sub(), gW = sub(), gL = sub(), gA = sub(), gC = sub();      // pavimento, guscio, parete delle porte, candele, atmosfera, amuleti
  const mWall = M(th.wall, tint), mFloor = M(th.floor, tint), mCeil = M(th.ceil, tint.map(v => v * 0.9));
  const mTrim = M('wood', th.trim.map(v => v * 1.7)), mDark = M('white', [0.06, 0.06, 0.06]);
  const wallUV = (a, b) => [a, b / HH], wallUVz = (a, b) => [-a, b / HH];
  const fr = th.floor === 'carpet' ? 2 : 1;
  const floorUV = (a, b) => [(a + HW) / (2 * HW) * fr, b / (2 * HW) * fr];
  // guscio del corridoio (continua oltre le porte: e' il prossimo tratto)
  rect(gF, 'yf', 0, -HW, HW, -BACK, L + DEEP, mFloor, floorUV);
  rect(gS, 'yc', HH, -HW, HW, -BACK, L + DEEP, mCeil, (a, b) => [a + HW, b]);
  side.walls(gS, mWall, mFloor, mCeil, mTrim, mDark, L + DEEP, wallUVz, wallUV, floorUV);      // pareti laterali, ognuna con un passaggio chiuso da una tenda
  rect(gW, 'z', -L - DEEP, -HW, HW, 0, HH, mDark, wallUV);
  const bw = rect(gS, 'z', BACK, -HW, HW, 0, HH, mWall, wallUV); bw.rotation.y = Math.PI;      // fondo del corridoio alle tue spalle
  // parete di fondo con i due vani
  rect(gW, 'z', -L, -HW, DXm[0] - E, 0, HH, mWall, wallUV);
  rect(gW, 'z', -L, DXm[0] + E, DXm[1] - E, 0, HH, mWall, wallUV);
  rect(gW, 'z', -L, DXm[1] + E, HW, 0, HH, mWall, wallUV);
  rect(gW, 'z', -L, DXm[0] - E, DXm[0] + E, DHm, HH, mWall, wallUV);
  rect(gW, 'z', -L, DXm[1] - E, DXm[1] + E, DHm, HH, mWall, wallUV);
  rect(gW, 'xr', -0.05, L, L + DEEP, 0, HH, mWall, wallUV); rect(gW, 'xl', 0.05, L, L + DEEP, 0, HH, mWall, wallUVz);      // divisorio: parete vera da tutte e due le parti
  const mFix = M('white', [0.2, 0.2, 0.19]), mFar = M('white', [0, 0, 0], { emissive: [0.55, 0.45, 0.28], fog: 0.75 });
  DXm.forEach(x => {
    box(gW, 0.42, 0.04, 0.15, x * 1.05, HH - 0.02, -L - 2.1, mFix); box(gW, 0.36, 0.03, 0.1, x * 1.05, HH - 0.05, -L - 2.1, M('white', [0.16, 0.16, 0.15]));      // lampada morta
    box(gW, 0.3, 0.025, 0.08, x * 1.05, HH - 0.05, -L - 6.6, mFar);                                                                                    // un lume in fondo, mangiato dalla nebbia
    box(gW, 0.05, 0.12, L * 0.0 + DEEP - 0.3, x * 2.02, 0.06, -L - DEEP / 2, mTrim);                                                                   // battiscopa
  });
  box(gW, 2 * HW, HH, 0.08, 0, HH / 2 + DHm, -L - 0.05, mDark).scale.y = 0.001;
  // stipiti
  DXm.forEach(x => {
    box(gW, 0.07, DHm + 0.07, 0.08, x - E - 0.035, (DHm + 0.07) / 2, -L + 0.03, mTrim);
    box(gW, 0.07, DHm + 0.07, 0.08, x + E + 0.035, (DHm + 0.07) / 2, -L + 0.03, mTrim);
    box(gW, DWm + 0.14, 0.07, 0.08, x, DHm + 0.035, -L + 0.03, mTrim);
  });
  // lampada a soffitto
  const lampMat = M('white', [0.5, 0.5, 0.45], { emissive: [0.9, 0.85, 0.7], fog: 0.3 });
  if (th.ceil === 'ceilCellar') { box(gS, 0.012, 0.35, 0.012, 0, HH - 0.175, -3.4, mDark); const b = new THREE.Mesh(new THREE.SphereGeometry(0.06, 6, 5), lampMat); b.position.set(0, HH - 0.38, -3.4); gS.add(b); }
  else { box(gS, 0.5, 0.04, 0.16, 0, HH - 0.02, -3.4, M('white', [0.3, 0.3, 0.28])); box(gS, 0.44, 0.03, 0.1, 0, HH - 0.05, -3.4, lampMat); }
  // uscita di sicurezza (solo pittogramma) sopra il pilastro centrale
  const exitMat = M('exit', [0.3, 0.3, 0.3], { emissive: [0.75, 0.95, 0.8], fog: 0.3 });
  box(gW, 0.3, 0.16, 0.05, 0, 2.32, -L + 0.04, M('white', [0.1, 0.25, 0.14]));
  rect(gW, 'z', -L + 0.067, -0.14, 0.14, 2.25, 2.39, exitMat, (a, b) => [(a + 0.14) / 0.28, (b - 2.25) / 0.14 * 0.82 + 0.09]);
  // oggetti di scena
  let painting = null;
  const P = th.props, red = M('white', [0.75, 0.1, 0.08]), grey = M('white', [0.72, 0.7, 0.62]);
  if (P.includes('estintore')) {
    const ex = new THREE.Group(); ex.position.set(HW - 0.1, 0, -4.1); gS.add(ex);
    const c = new THREE.Mesh(new THREE.CylinderGeometry(0.075, 0.075, 0.42, 7), red); c.position.y = 0.98; ex.add(c);
    box(ex, 0.05, 0.09, 0.05, 0, 1.24, 0, mDark); box(ex, 0.03, 0.02, 0.13, 0, 1.3, 0.03, mDark); box(ex, 0.02, 0.26, 0.02, -0.05, 1.1, 0.085, mDark);
    box(ex, 0.02, 0.2, 0.2, 0.09, 1.55, 0, red);
  }
  if (P.includes('termosifone')) {
    const rad = new THREE.Group(); rad.position.set(-HW + 0.06, 0, -3.9); gS.add(rad);
    for (let k = 0; k < 8; k++) box(rad, 0.09, 0.55, 0.055, 0, 0.47, -0.28 + k * 0.08, grey);
    box(rad, 0.03, 0.03, 0.78, 0, 0.16, 0, grey);
  }
  if (P.includes('quadro')) {
    const q = plane(gS, 0.7, 0.7, HW - 0.02, 1.55, -4.2, M('painting', [1, 1, 1], { side: THREE.DoubleSide })); q.rotation.y = -Math.PI / 2; painting = q;
    box(gS, 0.3, 0.75, 0.9, HW - 0.16, 0.375, -2.7, mTrim);      // consolle
    box(gS, 0.1, 0.22, 0.1, HW - 0.16, 0.86, -2.7, M('white', [0.45, 0.16, 0.14]));
  }
  if (P.includes('orologio')) { const q = plane(gS, 0.42, 0.42, -HW + 0.02, 2.0, -4.3, M('clock', [1, 1, 1], { transparent: true })); q.rotation.y = Math.PI / 2; noND.push(q); }
  if (P.includes('corrimano')) [-1, 1].forEach(sd => box(gS, 0.05, 0.05, SIDE.a0 - 0.06 + BACK, sd * (HW - 0.07), 0.92, (BACK - SIDE.a0 + 0.06) / 2, grey));
  if (P.includes('armadietti')) for (let k = 0; k < 4; k++) {
    const q = plane(gS, 0.62, 1.85, -HW + 0.31, 0.925, -2.6 - k * 0.63, M('locker', [1, 1, 1])); q.rotation.y = Math.PI / 2;
    box(gS, 0.3, 1.85, 0.62, -HW + 0.15, 0.925, -2.6 - k * 0.63, M('white', [0.22, 0.31, 0.39])).position.x = -HW + 0.14;
    q.position.x = -HW + 0.295;
  }
  if (P.includes('tubi')) {
    [[-0.9, 0.06], [-0.72, 0.035], [1.0, 0.05]].forEach(q => { const c = new THREE.Mesh(new THREE.CylinderGeometry(q[1], q[1], L + BACK, 6), M('white', [0.32, 0.3, 0.28])); c.rotation.x = Math.PI / 2; c.position.set(q[0], HH - 0.14, (BACK - L) / 2); gS.add(c); });
  }
  if (P.includes('quadroElettrico')) { box(gS, 0.1, 0.6, 0.45, HW - 0.05, 1.5, -4.0, M('white', [0.4, 0.42, 0.4])); box(gS, 0.03, 1.0, 0.03, HW - 0.03, 2.1, -4.0, mDark); box(gS, 0.02, 0.05, 0.05, HW - 0.11, 1.32, -3.9, M('white', [0, 0, 0], { emissive: [1, 0.15, 0.1] })); }
  // le vite: tre candele vere su una mensola tra le due porte
  box(gL, 0.2, 0.018, 0.1, 0, 1.12, -L + 0.06, mTrim);
  const wax = M('white', [0.78, 0.74, 0.62], { emissive: [0.05, 0.045, 0.03] });
  const candles = [-0.065, 0, 0.065].map((x, n) => {
    const h = 0.15 - n * 0.02;
    const c = new THREE.Mesh(new THREE.CylinderGeometry(0.017, 0.019, h, 8), wax); c.position.set(x, 1.13 + h / 2, -L + 0.06); gL.add(c);
    box(gL, 0.004, 0.014, 0.004, x, 1.13 + h + 0.007, -L + 0.06, mDark);
    const fl = new THREE.Mesh(new THREE.ConeGeometry(0.012, 0.045, 6), M('white', [0, 0, 0], { emissive: [2.2, 1.5, 0.6], fog: 0 })); fl.position.set(x, 1.13 + h + 0.034, -L + 0.06); gL.add(fl);
    return fl;
  });
  // amuleti: ciondoli appesi alla lampada, si spezzano al posto tuo
  const charms = [-0.13, 0.13].map(x => {
    const c = new THREE.Group(); c.position.set(x, HH - 0.05, -3.4); gC.add(c);
    box(c, 0.004, 0.42, 0.004, 0, -0.21, 0, mDark);
    const o = new THREE.Mesh(new THREE.OctahedronGeometry(0.045), M('white', [0.8, 0.62, 0.25], { emissive: [0.25, 0.18, 0.06] })); o.position.y = -0.46; o.scale.y = 1.4; c.add(o);
    c.visible = false; return c;
  });
  // interruttore
  box(gW, 0.075, 0.075, 0.012, HW - 0.12, 1.2, -L + 0.006, M('white', [0.7, 0.68, 0.58])); box(gW, 0.02, 0.03, 0.008, HW - 0.12, 1.2, -L + 0.016, M('white', [0.35, 0.33, 0.28]));
  // ombra di qualcuno alle tue spalle (caccia / boss)
  const shadow = plane(g, 1.3, 3.2, 0, 0.011, -3.6, M(shadowTex, [0, 0, 0], { transparent: true, opacity: 0.5, fog: 0 }), true);
  shadow.visible = false; shadow.renderOrder = 2; noND.push(shadow);
  const sd = side.build(gS, ti, th, mWall, mTrim, lampMat); sd.curtains.forEach(c => { c.m.userData.dyn = true; });
  [gF, gS, gW, gL].forEach(mergeStatic); mergeStatic(sd.back);
  atmo.build(gA, th, mCeil, camera);
  seg = { group: g, floorG: gF, shell: gS, wallG: gW, livesG: gL, atmoG: gA, charmsG: gC, themeIdx: ti, th, painting, pictureDown: false, lampMat, exitMat, shadow, candles, charms, doors: [buildDoor(0, th, g), buildDoor(1, th, g)] };
}

// ---------- la creatura: una persona qualunque con qualcosa di sbagliato (retro/figure.js) ----------
const figND = [];                    // pezzi delle creature da nascondere nella passata normali (non si svuota col cambio di tema)
const figMul = { value: 0.5 };       // la creatura resta piu' scura dell'ambiente, in parte in ombra
const figKit = { M: (tex, color, o) => { const m = M(tex, color, Object.assign({ vlit: true }, o || {})); if (o && o.fig) m.uniforms.uMul = figMul; return m; }, T: T0, noND: figND };
// tutte le creature passano dall'adattatore js3d/creature.js (mostri di monsters.js oppure segnaposto)
const creatures = await createCreatures({ scene, kit: figKit, door: { hw: E, h: DHm }, room: { hw: HW, h: HH },
  warm: (m) => renderer.initTexture(m.uniforms.map.value) });      // la texture va subito alla scheda video, non al primo sguardo
let torchK = 1;
// tutto cio' che in un frame sposta la camera o le luci oltre al percorso base (spaventi, atmosfera)
const mod = {};
function resetMod() {
  mod.dz = 0; mod.back = 0; mod.yaw = 0; mod.pitch = 0; mod.roll = 0; mod.black = 0; mod.torch = 1; mod.shake = 0;
  mod.look = 0; mod.lookAt = null; mod.dark = 0; mod.hit = 0; mod.hitDone = true; mod.lamp = 1; mod.sc = [1, 1]; mod.amb = 0; mod.run = false; mod.wind = 0; mod.cross = null; mod.backAng = 0.02; mod.glance = 0; mod.glowFig = 0;
  mod.dy = 0; mod.fov = 1; mod.fog = 1; mod.sweep = 0; mod.hush = 0; mod.slow = 1; mod.glowDoor = null;
}
const camS = { bx: 0, bz: CAM_Z, eye: new THREE.Vector3(0, CAM_Y, CAM_Z) };
const stepName = () => { const f = seg ? seg.th.floor : 'carpet'; return f === 'carpet' ? 'step' : /School/.test(f) ? 'stepWood' : 'stepStone'; };
const walker = createWalker((side, amp, run) => Snd.play(run ? 'stepRun' : stepName(), { vol: 0.4 + 0.5 * amp, pan: side * 0.12 }));
const atmo = createAtmo({ THREE, M, box, plane, K: { HW, HH, L, DXm, stain: stainTex }, mod, creatures, noND });
const scares = createScares({ THREE, creatures, K: { HH, L, DXm, DEEP, inView: (p) => { tmpV.copy(p).project(camera); return tmpV.z < 1 && Math.abs(tmpV.x) < 0.95 && Math.abs(tmpV.y) < 0.95; } }, mod, cam: camS });
const kit3 = { THREE, M, box, rect, plane, noND, mergeStatic, texOf, makePlate, setEm: (a, b, c) => setEm(a, b, c), mod, creatures, scene, G, side, K: { HW, HH, L, DXm, DEEP, DWm, DHm, E, CAM_Y, CAM_Z, BACK } };
const scenari = createScenari(kit3), rari = createRari(kit3);
let chaser = null, chaserState = '', chaseWho = '', farWho = '', chaseZ = 0, far = null, farRoom = -1, wasScare = false, hitFlash = 0, lagYaw = 0, lagPitch = 0, prevX = 0, prevZ = CAM_Z;
const QS = new URLSearchParams(location.search);
const SIGHT = QS.get('sight') === '1';      // solo per le prove: avvistamento a ogni stanza
const angDiff = (a, b) => { let d = (a - b) % (Math.PI * 2); if (d > Math.PI) d -= Math.PI * 2; if (d < -Math.PI) d += Math.PI * 2; return d; };
const dbg = { nd: true, bloom: true, post: true };
const chaseGl = { room: null, n: 0, t: -1, side: 1 };
let chaseStep = 0;

// ---------- post-processing (retro/post.js, stile 8) ----------
const rtColor = new THREE.WebGLRenderTarget(IW, IH, { depthBuffer: true, generateMipmaps: false, magFilter: THREE.NearestFilter, minFilter: THREE.NearestFilter });
const rtND = new THREE.WebGLRenderTarget(IW, IH, { depthBuffer: true, generateMipmaps: false, magFilter: THREE.NearestFilter, minFilter: THREE.NearestFilter });
const post = createPost(), bloom = createBloom();
post.u.tColor.value = rtColor.texture; post.u.tND.value = rtND.texture; post.u.tBloom.value = bloom.texture;
post.u.uStyle.value = 8; post.u.uRes.value.set(IW, IH); post.u.uOut.value.set(IW, IH);
function setRes(w, h) {
  IW = w; IH = h;
  renderer.setSize(w, h, false); rtColor.setSize(w, h); rtND.setSize(w, h);
  G.uSnap.value.set(w, h); post.u.uRes.value.set(w, h); post.u.uOut.value.set(w, h);
}
let slowSecs = 0, fpsSecs = 0, viewVer = -1;
function allVlit() { quality.vlit = true; if (seg) seg.group.traverse(o => { const m = o.material; if (m && m.defines && !m.defines.VLIT) { m.defines.VLIT = 1; m.needsUpdate = true; } }); }
function refit() { viewVer = MB.ver; fitCamera(); const w = RES_Q || MB.resW(); setRes(w, Math.round(w / MB.ratio)); }
const ndClear = new THREE.Color().setRGB(0, 0, 1);
const fx = { fade: 0, red: 0, flash: 0, vig: 0 };      // dissolvenze: le disegna l'HUD 2D sopra la scena

// ---------- aggiornamento dallo stato di gioco ----------
const cam = { x: 0, z: CAM_Z };
let lastRoom = null, lastDoors = null, lastNow = performance.now();
const tmpV = new THREE.Vector3();
const setEm = (mat, c, k) => mat.uniforms.uEmissive.value.setRGB(c[0] * k, c[1] * k, c[2] * k);

// Ogni porta ha un carattere: la maniglia scende, lo scrocco cede, l'anta parte con il suo peso e va un filo oltre.
//   normal = si apre e basta;  creak = lenta, cigola;  stuck = incastrata, due strattoni, poi cede di colpo;
//   pushed = spinta da dentro, sbatte;  long = la maniglia scende... e per un po' non succede niente.
function doorMotion(d, i, isOpen, dt, T) {
  const pan = i ? 0.5 : -0.5;
  if (!isOpen) {
    if (d.tO >= 0) { d.tO = -1; d.fl = {}; }
    d.ang += (0 - d.ang) * (1 - Math.exp(-dt * 30)); d.vel = 0;
    d.lever.rotation.z += (-d.dir * 0.6 * (d.atmoLev || 0) - d.lever.rotation.z) * Math.min(1, dt * 20);
  } else {
    if (d.tO < 0) { d.tO = T; d.kind = (S.plan && S.plan.door) || 'normal'; d.quick = S.state !== 'reveal'; }
    const t = T - d.tO + (d.quick ? 0.78 : 0), k = d.kind;
    const once = (key, at, name, o) => { if (t >= at && !d.fl[key]) { d.fl[key] = 1; if (!d.quick || at > 0.75) Snd.play(name, Object.assign({ pan }, o || {})); } };
    let target = 0, ks = 34, cs = 5.2, lev = 0;
    const hand = (a, b) => smooth((t - a) / 0.16) * (1 - smooth((t - b) / 0.25));
    if (k === 'creak') { lev = hand(0.62, 1.5); target = 1.5 * smooth((t - 0.9) / 1.6) + (t > 0.9 && t < 2.5 ? 0.02 * Math.sin(t * 19) : 0); ks = 80; cs = 18; once('h', 0.62, 'handle'); once('o', 0.9, 'doorCreak'); }
    else if (k === 'stuck') { lev = hand(0.62, 2.1); target = t > 1.85 ? 1.7 : ((t > 0.9 && t < 1.05) || (t > 1.32 && t < 1.49) ? 0.2 : 0); ks = t > 1.85 ? 90 : 300; cs = t > 1.85 ? 6 : 30; once('h', 0.62, 'handle'); once('s1', 0.9, 'doorShake'); once('s2', 1.32, 'doorShake'); once('o', 1.85, 'doorOpen', { vol: 1 }); }
    else if (k === 'pushed') { target = t > 0.8 ? 1.75 : 0; ks = 150; cs = 7; once('o', 0.8, 'doorSlam', { vol: 0.8 }); }
    else if (k === 'long') { lev = hand(0.62, 3.0); target = t > 2.5 ? 1.55 : (t > 0.95 ? 0.035 : 0); ks = t > 2.5 ? 12 : 200; cs = t > 2.5 ? 5 : 25; once('h', 0.62, 'handle'); once('l', 0.95, 'lock'); once('o', 2.5, 'doorCreak'); }
    else { lev = hand(0.62, 1.25); target = t > 0.88 ? 1.62 : 0; once('h', 0.62, 'handle'); once('o', 0.88, 'doorOpen'); }
    for (let n = 0; n < 2; n++) {
      const h = dt / 2; d.vel += (ks * (target - d.ang) - cs * d.vel) * h; d.ang += d.vel * h;
      if (d.ang > 1.92) { d.ang = 1.92; d.vel *= -0.35; } if (d.ang < 0) { d.ang = 0; d.vel *= -0.3; }
    }
    d.lever.rotation.z = -d.dir * 0.6 * lev;
  }
  d.open = clampf(d.ang / 1.5, 0, 1);
  if (d.slide) { d.pivot.rotation.y = 0; d.leafG.position.x = d.dir * (E - 0.86 * smooth(d.ang / 1.5)); }      // porta scorrevole
  else { d.pivot.rotation.y = d.dir * (d.ang + (d.atmoAng || 0)); d.leafG.position.x = d.dir * E; }
}

function updateDoor(d, i, room, dt, lit, T) {
  const gd = room.doors[i], st = S.state, b = room.boss;
  const isOpen = S.chosen === i && (st === 'reveal' || st === 'safe' || st === 'scare') && !(b && b.type === 'rito');
  doorMotion(d, i, isOpen, dt, T);
  const cl = {};
  gd.clues.forEach(c => { cl[c.type] = clueA(c, room); });
  const has = t => cl[t] !== undefined && cl[t] > 0 && d.open < 0.3;
  const k = lit ? 1 : 0.12;
  const op = (m, a) => { m.visible = a > 0; if (a > 0) { m.material.uniforms.uOpacity.value = a; const e = m.userData.em; if (e) setEm(m.material, e, k); } };
  // colpi: l'anta trema sui cardini e cade polvere dallo stipite
  let jolt = 0, ph = -1;
  if (has('colpi')) {
    ph = (room.t + 0.01) % 2.4;
    [0, 0.25, 0.5].forEach(o => { if (ph >= o && ph < o + 0.2) jolt = Math.sin((ph - o) / 0.2 * 30) * 0.045 * (1 - (ph - o) / 0.2) * cl.colpi; });
  }
  if (isOpen && d.kind === 'stuck' && !d.quick && T - d.tO > 0.95) ph = T - d.tO - 0.95;      // strattoni: polvere dallo stipite
  jolt += d.atmoJolt || 0;
  d.leafG.position.z = Math.abs(jolt); d.leafG.rotation.y = jolt * 0.5;
  d.dust.forEach((q, n) => {
    const t = ph - 0.05 - (n % 3) * 0.25;
    q.visible = ph >= 0 && t > 0 && t < 1.1;
    if (q.visible) { q.position.set(((n * 0.37) % 1 - 0.5) * 0.8, DHm - 0.02 - t * t * 1.6 - (n % 4) * 0.05, 0.05 + (n % 3) * 0.02); q.material.uniforms.uOpacity.value = 0.7 * (1 - t / 1.1) * k; }
  });
  // porta che respira: l'anta si gonfia verso di te
  const pos = d.leaf.geometry.attributes.position;
  if (has('respiro')) {
    const s = (0.5 - 0.5 * Math.cos(T * 2.6 + gd.seed)) * cl.respiro;
    for (let v = 0; v < pos.count; v++) { const x = d.base[v * 3], y = d.base[v * 3 + 1]; pos.setZ(v, 0.3 * s * Math.cos(x / DWm * Math.PI) * Math.cos(y / DHm * Math.PI)); }
    pos.needsUpdate = true; d.leaf.geometry.computeVertexNormals(); d.bulged = true;
    d.hw.forEach(h => { h.o.position.z = h.z0 + 0.3 * s * Math.min(1, h.f * 1.3) + 0.004; });
    setEm(d.leafMat, [0.1, 0.09, 0.08], s * k);
  } else if (d.bulged) {
    for (let v = 0; v < pos.count; v++) pos.setZ(v, 0);
    pos.needsUpdate = true; d.leaf.geometry.computeVertexNormals(); d.bulged = false; setEm(d.leafMat, [0, 0, 0], 0);
    d.hw.forEach(h => { h.o.position.z = h.z0; });
  }
  if (b && b.lit === i && b.litT > 0) setEm(d.leafMat, [1.6, 1.3, 0.75], clampf(b.litT / 0.15, 0, 1)); else if (!d.bulged) setEm(d.leafMat, [0, 0, 0], 0);
  // targa storta
  d.plateG.rotation.z = has('targa') ? -1.05 + Math.sin(T * 2.4) * 0.22 : 0;
  op(d.graffi, has('graffi') ? cl.graffi : 0);
  op(d.gelo, has('gelo') ? cl.gelo : 0);
  d.ice.forEach(c => { c.visible = has('gelo'); });
  op(d.puddle, has('liquido') ? cl.liquido : 0);
  if (d.puddle.visible) { const gp = clampf(0.55 + room.t / 2.5, 0.55, 1); d.puddle.scale.set(gp, gp, 1); d.puddle.position.z = 0.44 * gp; }
  // luce sotto la porta: calda e ferma = sicura ; fredda con un'ombra che si muove = qualcuno e' li'
  const gift = room.glow > 0 && !gd.creature && d.open < 0.3;      // regalo: luce calda forte sotto la porta sicura
  const warm = has('calda') || gift, cold = has('ombra') && !gift;
  d.gap.visible = warm || cold; d.glow.visible = warm || cold;
  if (warm || cold) {
    const a = (gift ? 1.5 * clampf(room.glow, 0, 1) : warm ? cl.calda : cl.ombra) * k, c = warm ? [1.5, 1.0, 0.42] : [0.62, 0.72, 0.7];
    const pulse = gift ? 0.8 + 0.2 * Math.sin(T * 7) : warm ? 0.9 + 0.1 * Math.sin(T * 3 + gd.seed) : 1;
    setEm(d.gap.material, c, a * pulse); setEm(d.glow.material, c, a * pulse);
  }
  const sx = Math.sin(T * 1.5 + gd.seed) * 0.22;
  d.feet.forEach((f, n) => { f.visible = cold; f.position.x = sx + (n ? 0.09 : -0.09); });
  d.feetSh.forEach((f, n) => { f.visible = cold; f.position.x = sx * 1.15 + (n ? 0.11 : -0.11); });
  if (d.atmoSh && !warm && !cold) {      // atmosfera: un'ombra attraversa la fessura
    d.gap.visible = true; setEm(d.gap.material, [0.62, 0.72, 0.7], 0.9 * d.atmoSh.a * k); d.glow.visible = true; setEm(d.glow.material, [0.62, 0.72, 0.7], 0.8 * d.atmoSh.a * k);
    d.feet.forEach((f, n) => { f.visible = true; f.position.x = d.atmoSh.x * 0.8 + (n ? 0.09 : -0.09); });
    d.feetSh.forEach((f, n) => { f.visible = true; f.position.x = d.atmoSh.x + (n ? 0.11 : -0.11); f.material.uniforms.uOpacity.value = 0.8 * d.atmoSh.a; });
  }
  d.flies.forEach((f, n) => {
    op(f, has('mosche') ? cl.mosche : 0);
    const w = 2.2 + (n % 4) * 0.7, ph = gd.seed + n * 1.7;
    f.position.set(Math.cos(T * w + ph) * (0.22 + (n % 3) * 0.1), 1.25 + Math.sin(T * w * 1.31 + ph * 2) * (0.5 + (n % 2) * 0.2), 0.12 + (n % 4) * 0.07);
  });
  // voti della chat
  const vc = S.voteCounts || [0, 0], vt = Math.max(6, vc[0] + vc[1]);
  const nv = (S.state === 'room' || S.state === 'boss') ? Math.round(6 * vc[i] / vt) : 0;
  d.votes.forEach((q, n) => { q.visible = n < nv; });
  // applique sopra la porta
  const on = (has('luce') ? flick(T, gd.seed) : true) ? 1 : 0;
  setEm(d.bulbMat, [1, 0.8, 0.5], on * k);
  return on;
}

let frames = 0, fpsT = performance.now(), fps = 0;
function render() {
  const now = performance.now(); lastNow = now;
  const dt = clampf(S.time - lastT, 0, 0.1); lastT = S.time;      // tempo di gioco (segue ?speed=)
  if (MB && viewVer !== MB.ver) refit();
  frames++;
  if (now - fpsT >= 1000) {
    fps = frames * 1000 / (now - fpsT); frames = 0; fpsT = now; fpsSecs++;
    if (MB) { if (!RES_Q && !document.hidden) { const q = MB.tune(fps, S.state === 'walk' || S.state === 'title'); if (q === 'res') refit(); else if (q === 'vlit') allVlit(); } }
    else if (!RES_Q && IW > 360 && fpsSecs > 2 && !document.hidden) { slowSecs = fps < 24 ? slowSecs + 1 : 0; if (slowSecs >= 3) setRes(360, 640); }
    else if (!RES_Q && !quality.vlit && fpsSecs > 2 && !document.hidden) {      // ancora lento a 360: luci per vertice ovunque (quasi identico, un decimo in meno di lavoro)
      slowSecs = fps < 24 ? slowSecs + 1 : 0;
      if (slowSecs >= 6) { quality.vlit = true; seg.group.traverse(o => { const m = o.material; if (m && m.defines && !m.defines.VLIT) { m.defines.VLIT = 1; m.needsUpdate = true; } }); }
    }
  }
  const room = S.room, st = S.state, sc = () => scenari.cur, T = S.time, b = room.boss, plan = S.plan;
  if (!seg || seg.themeIdx !== S.theme.idx) { buildSegment(S.theme.idx); Snd.ambience(S.theme.nome || null); }
  let teleport = false;
  if (room !== lastRoom || room.doors !== lastDoors) {
    const snap = room !== lastRoom;
    lastRoom = room; lastDoors = room.doors;
    seg.doors.forEach((d, i) => { d.plate.set(room.plates[i]); d.open = 0; d.ang = 0; d.vel = 0; d.tO = -1; d.fl = {}; });
    if (snap) {
      if (st !== 'title') creatures.newRoom();
      scares.prepare(S, room, scenari.def(room));
      if (S.caccia.left > 0 || (b && b.clou)) { if (!chaseWho) chaseWho = creatures.chaseId(Math.max(1, S.roomN)); creatures.want(chaseWho, 1, true); } else chaseWho = '';
      farWho = creatures.walkers.includes(scares.next.id) && !scares.next.wide ? '' : creatures.walkerId(Math.max(1, S.roomN));
      scares.next.fakeId = farWho || scares.next.id; if (S.roomN >= 3) creatures.want(scares.next.fakeId, 1, false);
    }
    if (snap) { scenari.leave(seg); rari.leave(); if (room.scena) scenari.enter(S, room, seg, scares.next); else if (room.raro) rari.enter(S, room, seg); }
    if (snap) { cam.x = 0; cam.z = 1.6; teleport = true; slamAt = (st === 'walk' && !(S.caccia.left > 0) && S.roomN > 1 && Math.random() < 0.3) ? 0.3 : -1; }
  }
  resetMod();
  // lo stesso mostro puo' fare piu' parti (attraversa, insegue, aspetta dietro la porta): a inizio fotogramma sono tutti nascosti, poi chi lo usa lo mostra
  for (const c of creatures.cache.values()) { c.group.visible = false; c.group.rotation.x = c.group.rotation.z = 0; }
  // un mostro per fotogramma, finche' e' buio (titolo, inizio del tratto nuovo, fine partita)
  if (st === 'title' || st === 'gameover' || (st === 'walk' && S.t / walkDur() < (S.caccia.left > 0 ? 0.1 : 0.2))) {
    const keep = [scares.cur, chaser, far, scenari.actor, rari.actor], late = st === 'walk' && S.t / walkDur() > (S.caccia.left > 0 ? 0.05 : 0.1);      // verso la fine del buio si costruisce tutto quello che resta
    while (creatures.pump(keep) && late);
  }
  creatures.paint(st === 'room' ? 3 : st === 'walk' || st === 'title' ? 9 : 5);      // telefono: la pittura dei mostri nuovi, a fette
  // ogni tanto la porta da cui sei passato si richiude di schianto alle tue spalle
  if (slamAt >= 0 && st === 'walk' && S.t >= slamAt) { slamAt = -1; slamK = 1; Snd.play('doorSlam', { dist: 3, vol: 0.9 }); }
  slamK *= Math.exp(-dt * 6); mod.shake = slamK * 0.35;
  const keep = [scares.cur, chaser, far, scenari.actor, rari.actor];
  const chaseOn = S.caccia.left > 0 && !room.scena, clouOn = !!(b && b.clou && st === 'boss' && b.phase !== 'intro' && b.phase !== 'done');
  // ----- percorso base della camera
  let tx = 0, tz = CAM_Z, snapCam = false, dark = 0, baseYaw = 0, fadeMin = 0;
  const dx = S.chosen >= 0 ? DXm[S.chosen] : 0;
  if (st === 'walk') {                       // esci dal buio nel tratto nuovo; durante la caccia ti volti a guardare
    const p = clampf(S.t / walkDur(), 0, 1), e = 1 - (1 - p) * (1 - p);
    tz = 1.6 + (CAM_Z - 1.6) * e; snapCam = true; dark = 1 - smooth(p / (chaseOn ? 0.14 : 0.3));
    if (chaseOn && p > 0.2 && p < 0.8) mod.torch = 1.7;      // ti volti con la torcia puntata
    if (chaseOn) baseYaw = Math.PI * 0.95 * (smooth((p - 0.26) / 0.14) - smooth((p - 0.74) / 0.2));
  } else if (st === 'reveal') {              // due passi fino alla porta, poi la mano sulla maniglia
    const p = smooth(S.t / 0.85); tx = dx * 0.8 * p; tz = CAM_Z + (-3.7 - CAM_Z) * p; snapCam = true;
    if (plan.door === 'stuck') [0.9, 1.32].forEach((a, n) => {      // due strattoni: tiri con tutto il peso
      const e = S.t - a; if (e > 0 && e < 0.5) { const j = Math.exp(-e * 9) * Math.sin(Math.min(1, e / 0.07) * Math.PI / 2); mod.dz += 0.1 * j; mod.roll += (n ? -0.035 : 0.03) * j * (S.chosen ? -1 : 1); mod.pitch -= 0.03 * j; mod.shake = Math.max(mod.shake, 0.45 * j); }
    });
  } else if (st === 'safe') {                // attraverso la porta, dentro il buio del tratto dopo
    snapCam = true;
    const hold = plan.safe === 'false' ? 1.9 : 0, tt = S.t - hold;
    if (S.chosen < 0) { const p = clampf(S.t / plan.safeDur, 0, 1); tz = CAM_Z - 2 * p; dark = smooth((p - 0.5) / 0.5); }
    else if (tt < 0) { tx = dx * 0.8; tz = -3.7; far = scares.updateFalse(S, S.t, T, keep); }
    else {
      const p = clampf(tt / (plan.safeDur - hold), 0, 1), e = 0.45 * p + 0.55 * p * p;
      tx = dx * (0.8 + 0.25 * smooth(p * 2.5)); tz = -3.7 + (-L - 3.2 + 3.7) * e; dark = smooth((p - 0.6) / 0.4);
    }
  } else if (st === 'scare') {
    snapCam = true;
    if (S.chosen >= 0) { tx = dx * 0.8; tz = -3.7; }
    if (!wasScare) { scares.begin(S, room, b, T, keep); lagYaw = 0; }
    scares.update(S, S.t, plan.scareDur, T, dt);
    dark = mod.dark;
  } else if (b && b.phase === 'gap') { const p = clampf(b.pt / 0.45, 0, 1); tz = CAM_Z - 1.4 * p; dark = p; }
  else if (st === 'gameover') fadeMin = 0.55;
  if (st !== 'safe' || plan.safe !== 'false' || S.t > 1.95) scares.hideFake();
  wasScare = st === 'scare';
  if (!sc() && !room.raro) atmo.update(S, room, seg, st, T, dt, cam.x, cam.z, keep); else atmo.idle(seg);
  // scenario: quando scegli, e' il mondo che gira attorno a te finche' la porta scelta non e' davanti, come in ogni altra stanza
  const qd = S.chosen >= 0 && !b ? (st === 'reveal' ? smooth(S.t / 0.85) : st === 'safe' || st === 'scare' || st === 'gameover' ? 1 : 0) : 0;
  if (sc()) scenari.update({ S, room, seg, st, T, dt, q: qd, keep, next: scares.next, lives: S.lives }); else if (room.raro) rari.update({ S, room, seg, st, T, dt, keep });
  room.slow = mod.slow;
  seg.group.updateMatrixWorld(true);
  const kc = snapCam ? 1 : 1 - Math.exp(-dt * 10);
  cam.x += (tx - cam.x) * kc; cam.z += (tz - cam.z) * kc;
  const moved = teleport ? 0.03 : Math.hypot(cam.x - prevX, cam.z + mod.dz - prevZ);
  prevX = cam.x; prevZ = cam.z + mod.dz;
  walker.update(dt, Math.min(moved, 0.4), mod.run);
  const w = walker.o;
  camS.bx = cam.x; camS.bz = cam.z;
  // ----- sguardo: deriva lenta, rollio del passo, spaventi
  if (chaseGl.t >= 0 && (st === 'room' || clouOn)) { const g = smooth(chaseGl.t / 0.24) * (1 - smooth((chaseGl.t - 0.95) / 0.26)); mod.yaw += chaseGl.side * Math.PI * 0.97 * g; mod.glance = g; mod.torch = 1 + 1.5 * g; }
  else if (chaseOn && st === 'walk') mod.glance = clampf(baseYaw / Math.PI, 0, 1);
  let yaw = baseYaw + mod.yaw - cam.x * 0.05 + 0.016 * Math.sin(T * 0.23) + 0.01 * Math.sin(T * 0.61 + 1.3);
  let pitch = PITCH + mod.pitch + w.pitch + 0.01 * Math.sin(T * 0.31 + 2) + (st === 'safe' ? 0.05 * clampf(S.t * 2, 0, 1) : 0);
  const roll = w.roll + mod.roll + Math.sin(T * 0.37) * 0.005;
  const sh = S.shake * 0.05 + mod.shake * 0.06;
  camera.position.set(
    cam.x + w.x * Math.cos(yaw) + Math.sin(yaw) * mod.back + (Math.random() - 0.5) * sh,
    CAM_Y + mod.dy + w.y + Math.sin(T * 1.15) * 0.008 + (Math.random() - 0.5) * sh,
    cam.z + mod.dz - w.x * Math.sin(yaw) + Math.cos(yaw) * mod.back);
  if (mod.look > 0 && mod.lookAt) {
    const ax = mod.lookAt.x - camera.position.x, ay = mod.lookAt.y - camera.position.y, az = mod.lookAt.z - camera.position.z;
    yaw += angDiff(Math.atan2(-ax, -az), yaw) * mod.look;
    pitch += (clampf(Math.atan2(ay, Math.hypot(ax, az)), -0.7, 0.8) - pitch) * mod.look;
  }
  const fv = baseFov() * mod.fov; if (Math.abs(camera.fov - fv) > 0.01) { camera.fov = fv; camera.updateProjectionMatrix(); }
  const backView = Math.abs(angDiff(yaw, 0)) > Math.PI / 2;      // guardi dietro: la lampada che conta e' l'altra, a specchio
  camera.rotation.order = 'YXZ';
  camera.rotation.set(pitch, yaw, roll);
  camera.updateMatrixWorld();
  camS.eye.copy(camera.position);
  // la torcia e' in mano: segue lo sguardo con un attimo di ritardo e dondola col passo
  lagYaw += angDiff(yaw, lagYaw) * (1 - Math.exp(-dt * 7)); lagPitch += (pitch - lagPitch) * (1 - Math.exp(-dt * 7));
  G.uTorchDir.value.set(Math.sin(clampf(angDiff(yaw, lagYaw), -0.6, 0.6)) + w.hx + mod.sweep, -(pitch - lagPitch) - w.hy, -1).normalize();
  // ----- luci
  const inPlay = st === 'room' || st === 'reveal';
  const lit = lightOn(room) || !inPlay;
  const k = lit ? 1 : 0.05, dim = 1 - room.dark * 1.6;
  const light = st === 'title' ? 0.8 : S.light;
  const blackK = 1 - mod.black, darkK = 1 - dark;
  const fl = 0.93 + 0.05 * Math.sin(T * 11.3) + 0.035 * Math.sin(T * 23.7 + 1.3) - (light < 0.25 && Math.sin(T * 13) > 0.6 ? 0.25 : 0);
  torchK += (mod.torch - torchK) * (1 - Math.exp(-dt * 12));
  const LI = LOOK.light, tq = (0.16 + 1.7 * light) * fl * (lit ? 1 : 0.3) * LI * torchK * blackK * (1 - dark * 0.8);
  G.uLPos.value[0].set(0.16 + w.hx, -0.28 - w.hy, 0.05); G.uLCol.value[0].setRGB(1.5 * tq, 1.08 * tq, 0.66 * tq);       // torcia = like
  // il tempo che finisce: la lampada si abbassa e sfarfalla sempre piu' in fretta
  const timed = st === 'room' || (st === 'boss' && b && (b.phase === 'input' || b.phase === 'pick'));
  const tf = timed ? timerFrac() : 1, ur = 1 - tf;
  let lampK = (0.42 + 0.58 * tf) * mod.lamp * blackK * darkK;
  if (ur > 0.35 && dip(T, 0.15 + ur * 0.8)) lampK *= 0.35;
  lampK += (1 - lampK) * mod.glance * blackK * darkK;
  figMul.value = 0.5 + 0.4 * mod.glance + mod.glowFig;
  fx.vig = ur * ur * (1 - 0.85 * mod.glance);
  const chase = chaseOn || !!(b && b.type === 'fuga' && st === 'boss');
  const lc0 = (sc() && sc().lamp) || seg.th.lamp, lc = chase ? [lc0[0] * 1.15, lc0[1] * 0.55, lc0[2] * 0.45] : lc0;
  const li = 0.78 * LI * k * dim * (0.45 + 0.55 * light) * lampK;
  if (sc() && !(backView && sc().shellKept)) G.uLPos.value[1].copy(sc().lampAt(tmpV)).applyMatrix4(camera.matrixWorldInverse); else G.uLPos.value[1].set(0, HH - 0.25, backView ? (st === 'scare' ? cam.z + 0.45 : 0.4) : -3.4).applyMatrix4(camera.matrixWorldInverse); G.uLCol.value[1].setRGB(lc[0] * li, lc[1] * li, lc[2] * li);
  setEm(seg.lampMat, [0.9 * lc[0], 0.9 * lc[1], 0.9 * lc[2]], k * lampK);
  G.uDownVS.value.set(0, sc() && sc().flip ? 1 : -1, 0).transformDirection(camera.matrixWorldInverse);
  const nl = st === 'title' ? CONFIG.lives : S.lives + (st === 'scare' && !mod.hitDone && S.scare && !S.scare.saved ? 1 : 0);
  seg.candles.forEach((c, n) => { c.visible = n < nl; c.scale.y = 0.85 + 0.2 * Math.sin(T * 9 + n * 2.1); });
  if (sc()) sc().after && sc().after(nl);
  seg.charms.forEach((c, n) => { c.visible = st !== 'title' && n < S.amulets; c.rotation.z = Math.sin(T * 1.3 + n) * 0.06; });
  setEm(seg.exitMat, [0.75, 0.95, 0.8], (lit ? 1 : 0.5) * (0.25 + 0.75 * blackK));
  side.update(T, dt, mod.wind, mod.cross, { show: backView && !chaseOn, ang: mod.backAng });
  loops.update({ st, t: S.t - (st === 'scare' ? 1.5 : 0), hit: mod.hitDone, theme: seg.themeIdx % 4, hum: k * lampK, tf, chase, wind: mod.wind, depth: Math.min(1, room.n / 40), light, hush: mod.hush, bed: sc() && sc().bed });
  seg.doors.forEach((d, i) => {
    const on = updateDoor(d, i, room, dt, lit, T) * k * dim * mod.sc[i] * blackK * darkK;
    if (mod.sc[i] * blackK < 0.5) setEm(d.bulbMat, [1, 0.8, 0.5], 0.03);
    G.uLPos.value[2 + i].set(0, 2.15, 0.35).applyMatrix4(d.root.matrixWorld).applyMatrix4(camera.matrixWorldInverse);
    G.uLCol.value[2 + i].setRGB(0.8 * on, 0.6 * on, 0.34 * on);
  });
  const roomL = 0.3 + 0.7 * Math.min(1, mod.lamp) * (0.5 + 0.25 * (mod.sc[0] + mod.sc[1]));      // se le lampade muoiono, resta solo la torcia
  const amb = k * (0.45 + 0.55 * light) * dim * blackK * darkK * roomL;
  G.uAmbient.value.setRGB(LOOK.amb[0] * amb * 0.6 + mod.amb * 0.55, LOOK.amb[1] * amb * 0.6 + mod.amb * 0.62, LOOK.amb[2] * amb * 0.6 + mod.amb * 0.8);
  const fg = (sc() && sc().fog) || seg.th.fog;
  const fk = (lit ? 1 : 0.2) * (0.35 + 0.65 * light) * blackK * darkK * roomL;
  G.uFogDen.value = (LOOK.fog[0] + room.dark * 0.1 + (1 - light) * 0.03) * mod.fog + dark * dark * 3.2;
  G.uFogCol.value.setRGB((fg[0] + (chase ? 0.05 : 0)) * fk, fg[1] * fk, fg[2] * fk);
  // ombra alle spalle
  const sw = chase && mod.glance < 0.05 && (st === 'room' || st === 'boss');
  seg.shadow.visible = sw;
  if (sw) { const u = 1 - timerFrac(), run = Math.sin(T * 9); seg.shadow.position.set(cam.x * 0.5 + Math.sin(T * 4.5) * 0.07, 0.011, cam.z - 1.9 - u * 1.3); seg.shadow.scale.set(0.8 + u * 0.5 + run * 0.03, 0.7 + u * 0.75 + run * 0.025, 1); seg.shadow.material.uniforms.uOpacity.value = (0.6 + u * 0.4) * (lit ? 1 : 0.4); }

  // ----- la caccia: chi ti segue corre davvero, col suo passo, e si avvicina mentre il tempo finisce.
  // Lo vedi quando ti volti entrando, e in due occhiate alle spalle mentre scegli (a 60% e a 28% del tempo).
  let showChaser = false;
  if ((chaseOn && (st === 'walk' || st === 'room')) || clouOn) {
    if (!chaseWho) { chaseWho = creatures.chaseId(Math.max(1, S.roomN)); }
    const cid = chaseWho;
    if (!chaser || chaser.id !== cid) { chaser = creatures.get(cid, 1, keep, true); creatures.note(cid); chaserState = ''; }
    let D, looking;
    if (st === 'walk') { const p = clampf(S.t / walkDur(), 0, 1); looking = p > 0.15 && p < 0.97; chaseZ = BACK - 0.6 - chaser.gait.runSpeed * Math.max(0, S.t - 0.2 * walkDur()); D = chaseZ - cam.z; }
    else { looking = chaseGl.t >= 0; D = looking ? chaseZ - cam.z : 1.7 + 4.6 * tf; }
    if (st === 'room' || clouOn) {
      if (room !== chaseGl.room) { chaseGl.room = room; chaseGl.n = 0; chaseGl.t = -1; }
      if (clouOn) { if (chaseGl.t < 0 && chaseGl.n < 4 && tf < [0.96, 0.7, 0.42, 0.18][chaseGl.n]) { chaseGl.n++; chaseGl.t = 0; chaseZ = cam.z + 7 - chaseGl.n; chaseGl.side = chaseGl.n % 2 ? 1 : -1; } }
      else if (chaseGl.t < 0 && ((chaseGl.n === 0 && tf < 0.6) || (chaseGl.n === 1 && tf < 0.28))) { chaseGl.n++; chaseGl.t = 0; chaseZ = cam.z + (chaseGl.n === 1 ? 6.0 : 4.2); chaseGl.side = chaseGl.n % 2 ? 1 : -1; }
      if (chaseGl.t >= 0) { chaseGl.t += dt; chaseZ = Math.max(cam.z + 1.7, chaseZ - chaser.gait.runSpeed * dt); D = chaseZ - cam.z; looking = true; if (chaseGl.t > 1.22) chaseGl.t = -1; }
    }
    showChaser = looking;
    const stn = 'run';
    if (chaserState !== stn) { chaserState = stn; chaser.setState(stn, T); }
    chaser.group.position.set(0, 0, cam.z + D);
    chaser.group.rotation.y = Math.PI;
    chaser.dist = D; chaser.pan = 0;
    if (looking) chaser.update(T);
    const who = S.caccia.coda && S.caccia.coda[0];
    if (looking && who && window.DoniLive && mod.glance > 0.75) {      // nome e foto di chi l'ha mandato, sopra la testa
      camera.updateMatrixWorld(); tmpV.set(0, (chaser.height || 1.9) + 0.22, cam.z + D).project(camera);
      if (tmpV.z < 1 && Math.abs(tmpV.x) < 1.1) window.DoniLive.tag(who.u, 0.5 + tmpV.x / 2, clampf(0.5 - tmpV.y / 2, 0.3, 0.7), clampf(4.5 / Math.max(1, D), 0.75, 1.5));
    }
    // i suoi passi si sentono sempre, piu' forti da vicino (se il mostro non li segnala da solo)
    chaseStep -= dt;
    if (chaseStep <= 0) { chaseStep = 0.26 + 0.12 * clampf(D / 6, 0, 1); if (!looking) Snd.monster(cid, 'step', { dist: D, pan: 0 }); }
  } else { chaseGl.t = -1; chaserState = ''; }      // intanto puo' averlo usato uno spavento: alla prossima riparte di corsa
  if (showChaser && chaser && !(chaser === scares.cur && st === 'scare')) chaser.group.visible = true;
  // avvistamento lontano: ogni tanto, oltre la porta giusta, in fondo al buio c'e' qualcuno fermo
  const sightRoom = creatures.hasMonsters && st === 'safe' && plan.safe !== 'false' && S.chosen >= 0 && !chaseOn && !b && !sc()
    && (SIGHT || (S.roomN >= 4 && ((S.roomN * 7919) % 9) === 0));
  if (sightRoom) {
    if (farRoom !== S.roomN) { farRoom = S.roomN; far = creatures.get(scares.next.fakeId, 1, keep); creatures.note(far.id); far.setState((S.roomN >> 1) % 2 ? 'idle' : 'walk', T); }
    far.group.position.set(DXm[S.chosen], 0, -L - 5.2 + ((S.roomN >> 1) % 2 ? 0 : S.t * far.gait.speed)); far.group.rotation.y = 0; far.group.visible = true;
    far.update(T);
  }
  const anyone = (scares.cur && scares.cur.group.visible) || (chaser && chaser.group.visible) || (far && far.group.visible) || atmo.walkerOn || scenari.on || rari.on;

  // ----- passate: scena -> normali/profondita' (contorno solo sulle creature, foschia) -> bloom -> post
  G.uPass.value = 0;
  if (!dbg.post) { renderer.setRenderTarget(null); renderer.setClearColor(0x000000, 1); renderer.render(scene, camera); return; }
  renderer.setRenderTarget(rtColor); renderer.setClearColor(0x000000, 1);
  renderer.render(scene, camera);
  calls = renderer.info.render.calls;
  frameN++;
  if (dbg.nd && (anyone || (frameN & 3) === 0)) {      // senza creature serve solo alla foschia: un frame su quattro
    const hidden = [];
    noND.forEach(m => { if (m.visible) { m.visible = false; hidden.push(m); } });
    figND.forEach(m => { if (m.visible) { m.visible = false; hidden.push(m); } });
    G.uPass.value = 1;
    renderer.setRenderTarget(rtND); renderer.setClearColor(ndClear, 0);
    renderer.render(scene, camera);
    G.uPass.value = 0; hidden.forEach(m => { m.visible = true; });
  }
  if (dbg.bloom && (frameN & 1) === 0) bloom.render(renderer, rtColor.texture, IW, IH);      // l'alone cambia piano: un frame su due
  post.u.uTime.value = T;
  renderer.setRenderTarget(null);
  renderer.render(post.scene, post.camera);
  if (mod.hit) { hitFlash = 1; if (MB) MB.vib([70, 40, 160]); }
  hitFlash = Math.max(0, hitFlash - dt * 3.2);
  fx.fade = clampf(Math.max(fadeMin, smooth((dark - 0.72) / 0.28), mod.black * 0.9), 0, 1);
  fx.red = chase && st !== 'gameover' && st !== 'scare' ? (0.16 + 0.06 * Math.sin(T * 5)) * (1 - 0.7 * mod.glance) : 0;
  fx.flash = hitFlash * 0.22 + S.amuletFx * 0.12;
}
let calls = 0, lastT = 0, frameN = 0, slamAt = -1, slamK = 0;

window.Scene3D = { quality, render, side, loops, chaseGl, fx, G, post, creatures, scares, atmo, scenari, rari, get chaseN() { return chaseGl.n; }, mod, dbg, get calls() { return calls; }, get creature() { return scares.cur; }, get chaser() { return chaser; }, get fps() { return fps; }, get res() { return IW + 'x' + IH; }, renderer };
