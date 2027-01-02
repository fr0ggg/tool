// La Veglia — scena 3D nello stile "PSX ibrido" (stile 8 di style-lab, copiato in ../lab senza modifiche).
// Da lab/ arrivano: pipeline di render + post (nebbia, grana, bloom, 15 bit con retino, contorno solo sui
// personaggi), materiali, texture in pixel art e il costruttore di persone world.buildFigure().
// Qui c'è solo ciò che è specifico del gioco: l'ingresso dell'appartamento, la porta, il pianerottolo,
// il legame con lo stato di gioco e i dettagli sbagliati che la libreria non ha (collo lungo, occhi, ombra...).
// game.js chiama VScene.render(stato) a ogni frame e riceve i punti proiettati per l'interfaccia 2D.
import * as THREE from '../lab/vendor/three.module.js';
import { createScenari } from './scenari.js';
import { createPipeline } from '../lab/src/pipeline.js';
import { idle } from '../lab/src/layout.js';
import { canvasTexture } from '../lab/src/textures.js';
import { HUMAN_BASE } from '../lab/src/human-base.js';

// ?low=1: 360x640 per computer lenti; ?low=0: sempre 480x854. Senza parametro decide il gioco: se sulla schermata
// iniziale gli fps restano sotto 24 lo ricorda (localStorage) e riparte a 360x640.
const MOB = !!window.MOBILE;         // pagina per telefono: vista a tutto schermo e risoluzione variabile (setView)
const QSP = new URLSearchParams((() => { try { return MOB ? '' : location.search; } catch (e) { return ''; } })()), LOWQ = QSP.get('low'), LOWKEY = 'laVeglia.low';
let lowStored = null; try { lowStored = localStorage.getItem(LOWKEY); } catch (e) { /* ignora */ }
const LOW = MOB || LOWQ === '1' || (LOWQ !== '0' && lowStored === '1');
let RW = LOW ? 360 : 480, RH = LOW ? 640 : 854;          // lato PS2 dell'ibrido: più risoluzione, grana più fine
const canvas = document.getElementById('gl');
let pipe = null;
try { pipe = createPipeline(canvas, { outW: RW, outH: RH }); } catch (e) { console.warn('WebGL non disponibile: ' + e.message); }

if (pipe) {
  const world = pipe.world, M = world.M, T = world.T, G = world.G, mt = world.mt, scene = world.scene, camera = world.camera;
  // stanza: mezza larghezza, altezza, distanza camera -> parete della porta
  const HW = 1.15, RHGT = 2.7, L = 2.6;
  pipe.setStyle(8, { w: RW, h: RH, snap: [RW, RH], affine: 0.03, fog: [0.1, 0.075, 0.1, 0.09], fx: false, figure2: false, camDY: -0.05, camZ: 0, spot: 1, lamp: [3.0, 2.5, 1.65] });
  for (const k in world.lods) world.lods[k].group.visible = false;      // via il corridoio dimostrativo
  for (const d of world.decals.children) d.visible = false;
  G.uRoom.value.set(HW, RHGT, L);

  // ---- camera: occhi a 1.45 m; orizzonte un po' sopra il centro (lens shift), verticali dritte ----
  let QS = RW / 480, FULL_H = 1140 * QS, F = 741 * QS, PPY = 287 * QS;          // F = focale in pixel -> 285 px per metro sulla porta
  camera.fov = 2 * Math.atan(FULL_H / 2 / F) * 180 / Math.PI; camera.aspect = RW / FULL_H;
  camera.setViewOffset(RW, FULL_H, 0, FULL_H / 2 - PPY, RW, RH); camera.updateProjectionMatrix();
  const CAMY = 1.45;
  const lan = world.lods.hi.lantern; const LAN = [0.275, -0.5, -0.9]; lan.position.set(...LAN);

  const col = (r, g, b) => new THREE.Color().setRGB(r, g, b);
  const root = new THREE.Group(); scene.add(root);
  const BOX = new THREE.BoxGeometry(1, 1, 1), SPH = new THREE.SphereGeometry(0.5, 14, 10);
  function box(parent, m, x, y, z, w, h, d) { const o = new THREE.Mesh(BOX, m); o.position.set(x, y, z); o.scale.set(w, h, d); parent.add(o); return o; }
  // rettangolo con uv in metri: fn(a, b) -> [u, v]
  function rect(parent, m, axis, c, a0, a1, b0, b1, uvfn) {
    const w = a1 - a0, h = b1 - b0, g = new THREE.PlaneGeometry(w, h, Math.max(1, Math.round(w / 0.45)), Math.max(1, Math.round(h / 0.45)));
    const p = g.attributes.position, uv = g.attributes.uv;
    for (let i = 0; i < p.count; i++) { const [u, v] = uvfn(p.getX(i) + (a0 + a1) / 2, p.getY(i) + (b0 + b1) / 2); uv.setXY(i, u, v); }
    const o = new THREE.Mesh(g, m); parent.add(o);
    if (axis === 'z') o.position.set((a0 + a1) / 2, (b0 + b1) / 2, c);
    if (axis === 'xl') { o.rotation.y = Math.PI / 2; o.position.set(c, (b0 + b1) / 2, -(a0 + a1) / 2); }
    if (axis === 'xr') { o.rotation.y = -Math.PI / 2; o.position.set(c, (b0 + b1) / 2, -(a0 + a1) / 2); }
    if (axis === 'yf') { o.rotation.x = -Math.PI / 2; o.position.set((a0 + a1) / 2, c, -(b0 + b1) / 2); }
    if (axis === 'yc') { o.rotation.x = Math.PI / 2; o.position.set((a0 + a1) / 2, c, -(b0 + b1) / 2); }
    return o;
  }
  const wallUV = (a, b) => [a, b / RHGT], woodUV = (a, b) => [a * 1.3, b * 0.6];

  // macchia morbida a retino: fiato sul vetro, aloni delle candele
  {
    const t = canvasTexture(32, (c) => {
      const im = c.createImageData(32, 32), B = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
      for (let y = 0; y < 32; y++) for (let x = 0; x < 32; x++) {
        const d = Math.hypot(x - 15.5, y - 15.5) / 15.5, a = Math.max(0, 1 - d * d), i = (y * 32 + x) * 4;
        im.data[i] = im.data[i + 1] = im.data[i + 2] = 255; im.data[i + 3] = a * 1.1 > (B[(x & 3) + (y & 3) * 4] + 0.5) / 16 ? Math.min(255, 110 + a * 170) : 0;
      }
      c.putImageData(im, 0, 0);
    });
    T.fogdot = { low: t, hi: t, px: t };
  }
  // ---------- ingresso dell'appartamento ----------
  const DW = 0.95, DH = 2.0, GW = 0.8, GY0 = 1.0, GY1 = 1.92, TH = 0.045;
  rect(root, mt.carpet, 'yf', 0, -HW, HW, -0.8, L, (a, b) => [(a + HW) / 1.6, b / 1.6]);
  rect(root, mt.ceiling, 'yc', RHGT, -HW, HW, -0.8, L, (a, b) => [a + HW, b]);
  rect(root, mt.wall, 'xl', -HW, -0.8, L, 0, RHGT, (a, b) => [-a, b / RHGT]);
  rect(root, mt.wall, 'xr', HW, -0.8, L, 0, RHGT, wallUV);
  rect(root, mt.wall, 'z', -L, -HW, -DW / 2 - 0.03, 0, RHGT, wallUV);
  rect(root, mt.wall, 'z', -L, DW / 2 + 0.03, HW, 0, RHGT, wallUV);
  rect(root, mt.wall, 'z', -L, -DW / 2 - 0.03, DW / 2 + 0.03, DH + 0.03, RHGT, wallUV);
  for (const sx of [-1, 1]) box(root, mt.black, sx * (DW / 2 + 0.03), (DH + RHGT) / 2 + 0.1, -L - 0.03, 0.08, RHGT - DH + 0.3, 0.02);   // dietro le giunture del muro: niente spiragli
  for (const s of [-1, 1]) box(root, mt.frame, s * (DW / 2 + 0.045), (DH + 0.07) / 2, -L + 0.03, 0.09, DH + 0.07, 0.07);
  box(root, mt.frame, 0, DH + 0.05, -L + 0.03, DW + 0.18, 0.09, 0.07);
  box(root, M('cloth', col(0.42, 0.3, 0.2)), 0, 0.012, -L + 0.3, 0.82, 0.024, 0.46);                    // zerbino
  // citofono (a destra)
  box(root, mt.cream, 0.67, 1.5, -L + 0.03, 0.2, 0.3, 0.06); box(root, mt.black, 0.615, 1.5, -L + 0.065, 0.055, 0.25, 0.04);
  for (let i = 0; i < 4; i++) box(root, mt.black, 0.70, 1.6 - i * 0.025, -L + 0.062, 0.09, 0.01, 0.006);
  const mLed = M('white', col(0.2, 0.04, 0.04), { emissive: col(0.05, 0.01, 0.01), fog: 0 });
  box(root, mLed, 0.70, 1.44, -L + 0.064, 0.03, 0.03, 0.01); box(root, mt.black, 0.70, 1.395, -L + 0.064, 0.03, 0.02, 0.01);
  box(root, mt.black, 0.615, 1.25, -L + 0.04, 0.008, 0.26, 0.008);
  world.addBlobShadow(0.69, 1.44, -L + 0.004, 0.42, 0.5, 0.5, 'z');
  // interruttore, attaccapanni (un cappotto per ogni persona salvata) e la spranga appoggiata al muro (a sinistra)
  box(root, mt.cream, -0.72, 1.02, -L + 0.012, 0.08, 0.08, 0.024); box(root, mt.lampBase, -0.72, 1.02, -L + 0.028, 0.022, 0.036, 0.012);
  box(root, mt.wood, -0.7, 1.74, -L + 0.015, 0.3, 0.05, 0.03);
  const COATN = 6, coats = [];
  function coatGeo() {      // cappotto appeso: spalle sulla gruccia, corpo che cade a pieghe, due maniche
    const parts = [];
    const add = (g, x, y, z, sx, sy, sz, rz) => { const o = new THREE.Object3D(); o.position.set(x, y, z); o.scale.set(sx, sy, sz); o.rotation.z = rz || 0; o.updateMatrix(); g.applyMatrix4(o.matrix); parts.push(g); };
    const body = new THREE.CylinderGeometry(0.086, 0.105, 0.56, 10, 5, true), bp = body.attributes.position;
    for (let i = 0; i < bp.count; i++) { const x = bp.getX(i), y = bp.getY(i), z = bp.getZ(i), a = Math.atan2(x, z), k = 0.5 - y / 0.56; bp.setXYZ(i, x * (1 + 0.1 * k * Math.sin(a * 4 + 1)), y, z * (1 + 0.16 * k * Math.cos(a * 5))); }
    add(body, 0, 1.34, 0, 1, 1, 0.42);
    add(new THREE.SphereGeometry(0.5, 10, 6), 0, 1.615, 0, 0.215, 0.085, 0.085);                       // spalle
    add(new THREE.CylinderGeometry(0.03, 0.036, 0.44, 6, 2), -0.1, 1.38, 0.012, 1, 1, 0.8, -0.05);       // maniche
    add(new THREE.CylinderGeometry(0.03, 0.036, 0.44, 6, 2), 0.1, 1.38, 0.012, 1, 1, 0.8, 0.05);
    add(new THREE.CylinderGeometry(0.045, 0.06, 0.05, 8, 1), 0, 1.665, 0.004, 1, 1, 0.6);                 // colletto
    let n = 0, ni = 0; for (const g of parts) { n += g.attributes.position.count; ni += g.index.count; }
    const P = new Float32Array(n * 3), N = new Float32Array(n * 3), U = new Float32Array(n * 2), I = new Uint16Array(ni); let o = 0, oi = 0;
    for (const g of parts) { g.computeVertexNormals(); P.set(g.attributes.position.array, o * 3); N.set(g.attributes.normal.array, o * 3); U.set(g.attributes.uv.array, o * 2); for (let i = 0; i < g.index.count; i++) I[oi + i] = g.index.array[i] + o; o += g.attributes.position.count; oi += g.index.count; }
    const G2 = new THREE.BufferGeometry(); G2.setAttribute('position', new THREE.BufferAttribute(P, 3)); G2.setAttribute('normal', new THREE.BufferAttribute(N, 3)); G2.setAttribute('uv', new THREE.BufferAttribute(U, 2)); G2.setIndex(new THREE.BufferAttribute(I, 1));
    G2.translate(0, -1.7, 0); return G2;      // origine sul gancio: dondola da lì
  }
  const COATG = coatGeo();
  for (let i = 0; i < COATN; i++) {
    const x = -0.625 - i * 0.04, z = -L + 0.1 - i * 0.008, m = M('cloth', col(0.4, 0.4, 0.4)), g = new THREE.Group(); m.side = THREE.DoubleSide;
    box(root, mt.brass, x, 1.72, -L + 0.045, 0.012, 0.012, 0.05);
    g.add(new THREE.Mesh(COATG, m));
    g.position.set(x, 1.7, z); g.userData.rz = (i % 2 ? 1 : -1) * 0.03; g.rotation.y = (i % 3 - 1) * 0.12; g.visible = false; root.add(g); coats.push({ g, m });
  }
  world.addBlobShadow(-0.7, 1.7, -L + 0.004, 0.44, 0.2, 0.35, 'z');
  const bar = box(root, M('wood', col(1.5, 1.25, 0.95)), -0.615, 0.62, -L + 0.1, 0.11, 1.24, 0.04); bar.rotation.z = -0.07; bar.rotation.x = -0.1;
  // mensola con tre candele (le vite) e orologio a muro (a destra)
  box(root, mt.wood, 0.665, 1.0, -L + 0.075, 0.27, 0.025, 0.15); box(root, mt.frame, 0.58, 0.955, -L + 0.06, 0.02, 0.07, 0.1); box(root, mt.frame, 0.75, 0.955, -L + 0.06, 0.02, 0.07, 0.1);
  world.addBlobShadow(0.665, 0.93, -L + 0.004, 0.4, 0.22, 0.5, 'z');
  const CYL = new THREE.CylinderGeometry(0.5, 0.5, 1, 10), CONE = new THREE.ConeGeometry(0.5, 1, 8);
  const mWax = M('white', col(0.86, 0.82, 0.7), { emissive: col(0.1, 0.09, 0.06) }), mFlame = M('white', 0x000000, { emissive: col(1.6, 1.1, 0.45), fog: 0 });
  const candles = [];
  for (let i = 0; i < 3; i++) {
    const x = 0.58 + i * 0.075, z = -L + 0.085 + (i % 2) * 0.02, hgt = 0.13 - i * 0.018;
    const wax = new THREE.Mesh(CYL, mWax); wax.position.set(x, 1.0125 + hgt / 2, z); wax.scale.set(0.034, hgt, 0.034); root.add(wax);
    const wick = box(root, mt.black, x, 1.0125 + hgt + 0.008, z, 0.004, 0.016, 0.004);
    const fl = new THREE.Mesh(CONE, mFlame); fl.position.set(x, 1.0125 + hgt + 0.04, z); fl.scale.set(0.024, 0.055, 0.024); root.add(fl);
    const halo = new THREE.Mesh(new THREE.PlaneGeometry(0.3, 0.3), M('fogdot', 0x000000, { transparent: true, emissive: col(1.0, 0.62, 0.22), fog: 0, opacity: 0.11 }));
    halo.material.blending = THREE.AdditiveBlending; halo.position.set(x, 1.0125 + hgt + 0.04, z + 0.02); halo.renderOrder = 3; root.add(halo); world.noND.push(halo);
    candles.push({ wax, fl, halo, wick, hgt, x, z });
  }
  const clock = new THREE.Group(); clock.position.set(0.76, 2.1, -L + 0.02); root.add(clock);
  { const rim = new THREE.Mesh(CYL, mt.frame); rim.rotation.x = Math.PI / 2; rim.scale.set(0.3, 0.03, 0.3); clock.add(rim);
    const face = new THREE.Mesh(CYL, M('white', col(0.8, 0.78, 0.66))); face.rotation.x = Math.PI / 2; face.scale.set(0.26, 0.034, 0.26); clock.add(face);
    for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; box(clock, mt.black, Math.sin(a) * 0.108, Math.cos(a) * 0.108, 0.019, i % 3 ? 0.006 : 0.012, i % 3 ? 0.014 : 0.024, 0.004).rotation.z = -a; } }
  const hourHand = new THREE.Group(), minHand = new THREE.Group(); clock.add(hourHand, minHand);
  box(hourHand, mt.black, 0, 0.032, 0.022, 0.014, 0.075, 0.004); box(minHand, mt.black, 0, 0.048, 0.026, 0.008, 0.108, 0.004); box(clock, mt.brass, 0, 0, 0.03, 0.016, 0.016, 0.006);
  world.addBlobShadow(0.77, 2.08, -L + 0.004, 0.44, 0.44, 0.45, 'z');
  world.addBlobShadow(0, 0.004, -L + 0.14, DW + 0.4, 0.5, 0.6);

  // ---------- porta (cardine a sinistra, si apre verso l'interno) ----------
  const leaf = new THREE.Group(); leaf.position.set(-DW / 2, 0, -L); root.add(leaf);
  const cx = DW / 2, SW = (DW - GW) / 2;
  rect(leaf, mt.endDoor, 'z', TH / 2, 0, DW, 0, GY0, woodUV); rect(leaf, mt.endDoor, 'z', TH / 2, 0, DW, GY1, DH, woodUV);
  rect(leaf, mt.endDoor, 'z', TH / 2, 0, SW, GY0, GY1, woodUV); rect(leaf, mt.endDoor, 'z', TH / 2, DW - SW, DW, GY0, GY1, woodUV);
  box(leaf, mt.frame, DW + 0.001, DH / 2, 0, 0.004, DH, TH);                                              // taglio della porta
  box(leaf, mt.frame, cx, 0.45, TH / 2 + 0.006, 0.7, 0.6, 0.012); rect(leaf, mt.endDoor, 'z', TH / 2 + 0.013, cx - 0.31, cx + 0.31, 0.19, 0.71, woodUV);
  for (const s of [-1, 1]) box(leaf, mt.frame, cx + s * GW / 2, (GY0 + GY1) / 2, TH / 2 + 0.012, 0.03, GY1 - GY0 + 0.03, 0.024);
  box(leaf, mt.frame, cx, GY0, TH / 2 + 0.012, GW + 0.03, 0.03, 0.024); box(leaf, mt.frame, cx, GY1, TH / 2 + 0.012, GW + 0.03, 0.03, 0.024);
  const glass = rect(leaf, mt.glass, 'z', 0, SW, DW - SW, GY0, GY1, (a, b) => [a * 2.2, b * 2.2]); glass.renderOrder = 5; world.noND.push(glass);
  box(leaf, mt.brass, cx + 0.4, 0.93, TH / 2 + 0.012, 0.045, 0.16, 0.024); const lever = new THREE.Group(); lever.position.set(cx + 0.4, 0.95, TH / 2 + 0.045); leaf.add(lever); box(lever, mt.brass, -0.05, 0, 0, 0.13, 0.024, 0.024); box(lever, mt.brass, 0, 0, -0.016, 0.03, 0.03, 0.03);   // maniglia
  box(leaf, mt.brass, cx, 0.1, TH / 2 + 0.004, 0.31, 0.075, 0.008); box(leaf, mt.black, cx, 0.1, TH / 2 + 0.008, 0.25, 0.05, 0.004);                    // buca lettere
  const flap = new THREE.Group(); flap.position.set(cx, 0.128, TH / 2 + 0.014); leaf.add(flap); box(flap, mt.brass, 0, -0.027, 0, 0.26, 0.056, 0.006);
  const slotEyes = new THREE.Group(); slotEyes.position.set(cx, 0.098, TH / 2 + 0.013); slotEyes.visible = false; leaf.add(slotEyes);
  { const mW = M('white', col(0.8, 0.8, 0.74), { emissive: col(0.5, 0.5, 0.45), fog: 0 });
    for (const sx of [-1, 1]) { box(slotEyes, mW, sx * 0.04, 0, 0.002, 0.042, 0.026, 0.004); box(slotEyes, mt.black, sx * 0.04, 0, 0.005, 0.013, 0.026, 0.004); } }
  const slotFingers = new THREE.Group(); slotFingers.position.set(cx, 0.1, TH / 2 + 0.013); slotFingers.visible = false; leaf.add(slotFingers);
  { const mS = M('white', col(0.62, 0.6, 0.54), { emissive: col(0.1, 0.1, 0.09) });
    for (let i = 0; i < 4; i++) { const f = box(slotFingers, mS, -0.06 + i * 0.038, -0.02, 0.012, 0.018, 0.075, 0.016); f.rotation.x = 0.5; f.rotation.z = (i - 1.5) * 0.06; } }
  for (const y of [0.22, 1.0, 1.78]) box(leaf, mt.brass, 0.012, y, TH / 2 + 0.006, 0.03, 0.11, 0.012);                                               // cerniere
  box(leaf, mt.brass, cx + 0.4, 0.78, TH / 2 + 0.008, 0.04, 0.09, 0.014); box(leaf, mt.black, cx + 0.4, 0.775, TH / 2 + 0.016, 0.008, 0.026, 0.004);   // serratura
  { const kn = new THREE.Mesh(SPH, mt.brass); kn.position.set(cx + 0.4, 1.09, TH / 2 + 0.018); kn.scale.set(0.05, 0.05, 0.03); leaf.add(kn); box(leaf, mt.brass, cx + 0.4, 1.09, TH / 2 + 0.036, 0.012, 0.04, 0.01); }   // chiavistello
  const handle = new THREE.Vector3(0.4, 0.95, -L + 0.06);
  // crepe nel vetro (boss, faccia contro il vetro): una texture sola, cresce con l'opacità
  { const t = canvasTexture(256, (c) => {
      c.clearRect(0, 0, 256, 256); c.lineCap = 'round';
      const R = (n) => { const q = Math.sin(n * 91.7) * 43758.5; return q - Math.floor(q); };
      const X0 = 118, Y0 = 150;
      for (let i = 0; i < 13; i++) {            // raggi sottili e spezzati, che si diramano
        let x = X0, y = Y0, a = i / 13 * 6.28 + R(i) * 0.5; const n = 5 + Math.floor(R(i + 9) * 6);
        for (let k = 0; k < n; k++) { const x1 = x, y1 = y; a += (R(i * 7 + k) - 0.5) * 0.55; const d = 10 + R(k + i) * 22; x += Math.cos(a) * d; y += Math.sin(a) * d;
          c.strokeStyle = `rgba(235,245,245,${0.28 + R(i + k * 3) * 0.5 - k * 0.03})`; c.lineWidth = k < 2 ? 1.3 : 0.8; c.beginPath(); c.moveTo(x1, y1); c.lineTo(x, y); c.stroke();
          if (R(i * 5 + k) > 0.72) { const b = a + (R(k) > 0.5 ? 0.8 : -0.8), l = 8 + R(k + 2) * 16; c.lineWidth = 0.6; c.beginPath(); c.moveTo(x, y); c.lineTo(x + Math.cos(b) * l, y + Math.sin(b) * l); c.stroke(); } } }
      for (let r = 14; r < 70; r += 17 + R(r) * 9) for (let i = 0; i < 13; i++) { if (R(i + r) > 0.55) continue; const a0 = i / 13 * 6.28, a1 = a0 + 0.42, r0 = r + R(i * 3 + r) * 7, r1 = r + R(i * 3 + 3 + r) * 7;
        c.strokeStyle = `rgba(230,240,240,${0.18 + R(i * r) * 0.3})`; c.lineWidth = 0.7; c.beginPath(); c.moveTo(X0 + Math.cos(a0) * r0, Y0 + Math.sin(a0) * r0); c.lineTo(X0 + Math.cos(a1) * r1, Y0 + Math.sin(a1) * r1); c.stroke(); }
      const g = c.createRadialGradient(X0, Y0, 0, X0, Y0, 12); g.addColorStop(0, 'rgba(240,250,250,0.55)'); g.addColorStop(1, 'rgba(240,250,250,0)'); c.fillStyle = g; c.fillRect(X0 - 12, Y0 - 12, 24, 24);
    }); T.crack = { low: t, hi: t, px: t }; }
  const mCrack = M('crack', 0x000000, { transparent: true, emissive: col(0.62, 0.7, 0.68), fog: 0, opacity: 0 });
  const crack = new THREE.Mesh(new THREE.PlaneGeometry(GW, GY1 - GY0), mCrack); crack.position.set(cx, (GY0 + GY1) / 2, 0.006); crack.renderOrder = 7; leaf.add(crack); world.noND.push(crack);
  // catenella
  const chain = new THREE.Group(); root.add(chain);
  box(chain, mt.brass, DW / 2 + 0.03, 1.2, -L + 0.075, 0.03, 0.05, 0.02); box(chain, mt.brass, 0.37, 1.2, -L + 0.045, 0.12, 0.03, 0.012);
  const mChain = M('white', col(0.62, 0.6, 0.55));
  const links = [];
  for (let i = 0; i < 9; i++) { const k = i / 8, o = box(chain, mChain, DW / 2 + 0.03 - k * 0.14, 1.2 - Math.sin(k * Math.PI) * 0.055, -L + 0.08 - k * 0.02, 0.018, 0.018, 0.012); o.rotation.z = i % 2 ? 0.7 : -0.2; links.push({ o, x: o.position.x, y: o.position.y, z: o.position.z }); }
  // assi
  const mPlank = M('wood', col(1.5, 1.25, 0.95)), planks = [];
  for (let i = 0; i < 3; i++) {
    const p = new THREE.Group(); rect(p, mPlank, 'z', 0.018, -0.66, 0.66, -0.065, 0.065, (a, b) => [a * 0.7, b * 0.5 + i * 0.3]); box(p, mt.frame, 0, 0, 0, 1.32, 0.13, 0.034);
    for (const s of [-1, 1]) for (const q of [-1, 1]) box(p, mt.black, s * 0.6, q * 0.035, 0.02, 0.018, 0.018, 0.006);
    p.visible = false; root.add(p); planks.push(p);
  }

  // ---------- pianerottolo ----------
  // Un pianerottolo vero: di fronte la porta del vicino (a sinistra) e il vano scale (a destra): una rampa scende,
  // una sale; in fondo la finestra delle scale (notte, pioggia, poi l'alba). Dal vetro smerigliato si intravede, a porta aperta si vede bene.
  const land = new THREE.Group(); root.add(land);
  const LD = 1.5, SX0 = 0.0, SXM = 0.5, SX1 = 1.0, NST = 9, RISE = 0.17, RUN = 0.27, ZS = -L - LD, ZF = ZS - NST * RUN - 0.9;
  const mPlaster = M('ceiling', col(0.62, 0.66, 0.6)), mDado = M('ceiling', col(0.3, 0.38, 0.33)), mStep = M('ceiling', col(0.5, 0.52, 0.5)), mRail = M('wood', col(0.5, 0.36, 0.26));
  const mTread = M('ceiling', col(0.7, 0.7, 0.64)), mNose = M('ceiling', col(0.2, 0.2, 0.18)), mShadowOut = M('ceiling', col(0.13, 0.14, 0.13));
  const ident = (a, b) => [a, b];
  const landLow = new THREE.Group(); land.add(landLow);
  const mLFloor = M('ceiling', col(0.5, 0.52, 0.5)), mNDoor = M('wood', col(0.62, 0.5, 0.4));
  const LANDM = [[mPlaster, 0.24, 0.225, 0.16], [mDado, 0.08, 0.11, 0.08], [mStep, 0.13, 0.125, 0.1], [mTread, 0.3, 0.285, 0.21], [mNose, 0.04, 0.04, 0.03], [mRail, 0.16, 0.1, 0.055], [mLFloor, 0.19, 0.18, 0.14], [mNDoor, 0.17, 0.115, 0.07], [mShadowOut, 0.04, 0.038, 0.03]];
  rect(landLow, mLFloor, 'yf', -0.002, -1.5, 1.5, L, L + LD, ident);
  rect(land, mPlaster, 'yc', RHGT + 0.05, -1.5, 1.5, L, -ZF, ident);
  rect(land, mPlaster, 'xl', -1.5, L, L + LD, 0, RHGT + 0.05, ident); rect(land, mPlaster, 'xr', 1.5, L, L + LD, 0, RHGT + 0.05, ident);
  rect(land, mPlaster, 'z', ZS, -1.5, SX0, 0, RHGT + 0.05, ident); rect(land, mPlaster, 'z', ZS, SX1, 1.5, 0, RHGT + 0.05, ident);
  rect(land, mDado, 'z', ZS + 0.004, -1.5, SX0, 0, 1.05, ident); rect(land, mDado, 'z', ZS + 0.004, SX1, 1.5, 0, 1.05, ident);
  // porta del vicino
  box(land, mt.frame, -0.62, 1.03, ZS + 0.02, 0.98, 2.1, 0.05); rect(land, mNDoor, 'z', ZS + 0.05, -1.04, -0.2, 0, 2.0, woodUV); box(land, mt.frame, -0.62, 0.5, ZS + 0.058, 0.6, 0.62, 0.012); box(land, mt.frame, -0.62, 1.42, ZS + 0.058, 0.6, 0.82, 0.012);
  box(land, mt.brass, -0.3, 0.98, ZS + 0.07, 0.05, 0.05, 0.04); box(land, mt.brass, -0.62, 1.55, ZS + 0.056, 0.1, 0.06, 0.006); box(land, mt.black, -0.62, 1.45, ZS + 0.056, 0.03, 0.03, 0.008);
  box(landLow, M('cloth', col(0.3, 0.26, 0.22)), -0.62, 0.01, ZS + 0.3, 0.7, 0.02, 0.4);
  // applique delle scale
  const mBulb = M('white', 0x000000, { emissive: col(1.2, 1.05, 0.7), fog: 0 });
  box(land, mt.lampBase, 0.36, 2.46, ZS + 0.12, 0.012, 0.6, 0.012); box(land, mt.lampBase, 0.36, 2.2, ZS + 0.12, 0.07, 0.05, 0.07); const bulb = new THREE.Mesh(SPH, mBulb); bulb.position.set(0.36, 2.12, ZS + 0.12); bulb.scale.set(0.15, 0.15, 0.15); land.add(bulb);
  // vano scale: pareti, rampe, corrimano, muro in fondo con la finestra
  rect(land, mPlaster, 'xl', SX0, -ZS, -ZF, -NST * RISE - 0.2, RHGT + 0.05, ident); rect(land, mPlaster, 'xr', SX1, -ZS, -ZF, -NST * RISE - 0.2, RHGT + 0.05, ident);
  for (let i = 0; i < NST; i++) {
    const zc = ZS - (i + 0.5) * RUN;
    box(landLow, mStep, (SX0 + SXM) / 2, -(i + 1) * RISE - 0.4, zc, SXM - SX0, 0.8 + RISE, RUN);             // scende
    box(land, mStep, (SXM + SX1) / 2, (i + 1) * RISE - 0.4, zc, SX1 - SXM, 0.8 + RISE, RUN);              // sale
    rect(landLow, mTread, 'yf', -(i + 1) * RISE + RISE / 2 + 0.003, SX0, SXM, -zc - RUN / 2, -zc + RUN / 2, ident); box(landLow, mNose, (SX0 + SXM) / 2, -(i + 1) * RISE + RISE / 2 - 0.006, zc - RUN / 2 + 0.01, SXM - SX0, 0.03, 0.012);
    rect(land, mTread, 'yf', (i + 1) * RISE + RISE / 2 + 0.003, SXM, SX1, -zc - RUN / 2, -zc + RUN / 2, ident); box(land, mNose, (SXM + SX1) / 2, (i + 1) * RISE + RISE / 2 - 0.018, zc + RUN / 2 + 0.004, SX1 - SXM, 0.04, 0.012);
  }
  box(landLow, mStep, (SX0 + SXM) / 2, -NST * RISE - 0.1, ZF + 0.45, SXM - SX0, 0.2, 0.9);                    // pianerottolo di sotto
  { const len = Math.hypot(NST * RUN, NST * RISE), ang = Math.atan2(NST * RISE, NST * RUN);
    const r1 = box(land, mRail, SXM, 0.92 - NST * RISE / 2, ZS - NST * RUN / 2, 0.05, 0.05, len); r1.rotation.x = -ang;
    const r2 = box(land, mRail, SXM, 0.92 + NST * RISE / 2, ZS - NST * RUN / 2, 0.05, 0.05, len); r2.rotation.x = ang;
    const w1 = box(land, mDado, SXM, 0.42 - NST * RISE / 2, ZS - NST * RUN / 2, 0.03, 0.95, len); w1.rotation.x = -ang;
    box(land, mRail, SXM, 0.5, ZS + 0.03, 0.075, 1.0, 0.075); box(land, mRail, SXM, 1.02, ZS + 0.03, 0.1, 0.04, 0.1); }
  rect(land, mPlaster, 'z', ZF, SXM, SX1, 0, RHGT + 0.05, ident);
  rect(land, mPlaster, 'z', ZF, SX0, SXM + 0.02, -NST * RISE - 0.2, RHGT + 0.05, ident);
  { const t = canvasTexture(32, (c) => {        // finestra: cielo, telaio, gocce
      c.fillStyle = '#9aa4b8'; c.fillRect(0, 0, 32, 32);
      for (let y = 0; y < 32; y++) { c.fillStyle = `rgba(255,255,255,${0.25 * (1 - y / 32)})`; c.fillRect(0, y, 32, 1); }
      c.fillStyle = 'rgba(255,255,255,0.5)'; for (let i = 0; i < 40; i++) { const x = (i * 13) % 32, y = (i * 29) % 32; c.fillRect(x, y, 1, 2 + (i % 3)); }
      c.fillStyle = '#20241f'; c.fillRect(0, 0, 32, 2); c.fillRect(0, 30, 32, 2); c.fillRect(0, 0, 2, 32); c.fillRect(30, 0, 2, 32); c.fillRect(15, 0, 2, 32); c.fillRect(0, 12, 32, 2);
    }); T.stairwin = { low: t, hi: t, px: t }; }
  const mWin = M('stairwin', 0x000000, { emissive: col(0.1, 0.13, 0.2), fog: 0.25 });
  const win = rect(land, mWin, 'z', ZF + 0.01, SX0 + 0.06, SXM - 0.04, -0.55, 0.75, (a, b) => [(a - SX0 - 0.06) / (SXM - SX0 - 0.1), (b + 0.55) / 1.3]);
  // percorso di chi arriva: dal pianerottolo di sotto, su per la rampa, fino alla porta
  const PATH = [[0.25, -8 * RISE, ZS - 8 * RUN], [0.25, 0, ZS - 0.05], [0.1, 0, ZS + 0.55]];
  const DX = -0.03, PTS = PATH.concat([[DX, 0, -L - 0.5]]), LEN = PTS.slice(1).map((p, i) => Math.hypot(p[0] - PTS[i][0], p[1] - PTS[i][1], p[2] - PTS[i][2])), PTOT = LEN.reduce((a, b) => a + b, 0);
  function pathAt(d, outV) {      // d = metri percorsi dal fondo della rampa
    let i = 0; d = Math.max(0, Math.min(PTOT, d)); while (i < LEN.length - 1 && d > LEN[i]) { d -= LEN[i]; i++; }
    const f = d / LEN[i], a = PTS[i], b = PTS[i + 1]; outV.set(a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f);
    return { yaw: Math.atan2(b[0] - a[0], b[2] - a[2]), seg: i, last: i === LEN.length - 1 ? f : 0 };
  }
  const LAMP = new THREE.Vector3(-0.15, 2.45, -L - 0.1);

  // ombra che attraversa il pianerottolo; mani che sbattono sul vetro (boss)
  let ghost = null;      // ombra che attraversa il pianerottolo: una persona vera in controluce, costruita alla prima occorrenza
  const mPale = M('white', col(0.4, 0.37, 0.32), { emissive: col(0.05, 0.05, 0.045) });
  const slapHands = [];
  {       // mano e avambraccio veri, ritagliati dal corpo di base e distesi col palmo verso il vetro
    const B = HUMAN_BASE, P = B.positions, bone = (n) => new THREE.Vector3(...B.bones.find((q) => q.name === n).head), W = bone('wrist.L'), up = bone('finger3-2.L').sub(W).normalize();
    const nrm = new THREE.Vector3().crossVectors(up, bone('finger5-1.L').sub(bone('finger2-1.L'))).normalize(); if (nrm.y > 0) nrm.negate(); const ax = new THREE.Vector3().crossVectors(up, nrm), q = new THREE.Vector3();   // nrm = verso del palmo
    const own = (i) => { let k = 0; for (let j = 0; j < 4; j++) { const n = B.bones[B.boneIndex[i * 4 + j]].name; if (/^(wrist|finger|lowerarm).*\.L$/.test(n)) k += B.boneWeight[i * 4 + j]; } return k; }, tot = (i) => { let k = 0; for (let j = 0; j < 4; j++) k += B.boneWeight[i * 4 + j]; return k; };
    for (const sx of [-1, 1]) {
      const pos = [], keep = {}; for (let t = 0; t < B.indices.length; t += 3) { const f = [B.indices[t], B.indices[t + 1], B.indices[t + 2]]; if (!f.every((i) => i in keep ? keep[i] : (keep[i] = own(i) > 0.5 * tot(i)))) continue; if (sx < 0) f.reverse();
        for (const i of f) { q.set(P[i * 3], P[i * 3 + 1], P[i * 3 + 2]).sub(W); const y = q.dot(up), z = -q.dot(nrm); pos.push(q.dot(ax) * sx * 1.15, y * 1.12, y > 0 ? z * 0.45 : z + y * y * 1.2); } }
      const ge = new THREE.BufferGeometry(); ge.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); ge.setAttribute('uv', new THREE.Float32BufferAttribute(pos.flatMap((v, i) => i % 3 === 2 ? [] : [v * 4]), 2)); ge.computeVertexNormals();
      const h = new THREE.Group(); h.add(new THREE.Mesh(ge, mPale)); h.visible = false; root.add(h); slapHands.push({ g: h, sx, at: -9, x: 0, y: 0, rz: 0 });
    }
  }
  // geometria statica fusa per materiale: molte meno chiamate di disegno
  function mergeStatic(grp, skip) {
    const buckets = new Map();
    for (const c of grp.children.slice()) {
      if (!c.isMesh || (skip && skip.has(c)) || world.noND.includes(c) || c.material.transparent || c.renderOrder) continue;
      c.updateMatrix(); const g = c.geometry.clone(); g.applyMatrix4(c.matrix);
      let b = buckets.get(c.material); if (!b) buckets.set(c.material, b = []); b.push(g); grp.remove(c);
    }
    for (const [m, list] of buckets) {
      let n = 0, ni = 0; for (const g of list) { n += g.attributes.position.count; ni += g.index.count; }
      const P = new Float32Array(n * 3), N = new Float32Array(n * 3), U = new Float32Array(n * 2), I = n > 65535 ? new Uint32Array(ni) : new Uint16Array(ni); let o = 0, oi = 0;
      for (const g of list) { P.set(g.attributes.position.array, o * 3); N.set(g.attributes.normal.array, o * 3); U.set(g.attributes.uv.array, o * 2); const ix = g.index.array; for (let i = 0; i < ix.length; i++) I[oi + i] = ix[i] + o; o += g.attributes.position.count; oi += ix.length; g.dispose(); }
      const G2 = new THREE.BufferGeometry(); G2.setAttribute('position', new THREE.BufferAttribute(P, 3)); G2.setAttribute('normal', new THREE.BufferAttribute(N, 3)); G2.setAttribute('uv', new THREE.BufferAttribute(U, 2)); G2.setIndex(new THREE.BufferAttribute(I, 1));
      grp.add(new THREE.Mesh(G2, m));
    }
  }
  { const dyn = new Set([bar, bulb]); for (const c of candles) { dyn.add(c.wax); dyn.add(c.fl); dyn.add(c.wick); }
    mergeStatic(root, dyn); mergeStatic(leaf, dyn); mergeStatic(clock, dyn); mergeStatic(landLow, dyn); mergeStatic(land, dyn); }

  const mFog = M('fogdot', 0x000000, { transparent: true, emissive: col(0.86, 0.9, 0.88), fog: 0, opacity: 0.8 });
  const fog = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), mFog); fog.renderOrder = 6; fog.visible = false; root.add(fog); world.noND.push(fog);
  const mShadowIn = M('ceiling', col(0.24, 0.24, 0.16), { emissive: col(0.022, 0.022, 0.014), fog: 0 });
  world.setTex('px');

  // ---------- persone ----------
  // persone comuni, tutte diverse: corporatura, età, capelli, barba, sciarpa, berretto, borsa, posa, ritmo dei gesti
  const CLOTHES = ['coat', 'cardigan', 'shirt', 'jacket', 'hoodie', 'coat', 'jacket'], HAIRS = [['bald', 'short'], ['short', 'fringe', 'sidepart'], ['long', 'long', 'fringe'], ['bun', 'sidepart']];
  const BUILDS = ['average', 'slim', 'heavy', 'average'];
  const ANOM = { fingers: { fingers: 7 }, smile: { wideSmile: true }, tilt: { neckTilt: 0.62 }, breath: { noBreath: true }, third: { extraEye: true }, monster: { wideSmile: true, extraEye: true } };
  function optsOf(v, kind) {
    const Lk = v.look, sd = Lk.seed || 0, r = (i) => hsh(sd * 13.7 + i * 3.1), pk = (arr, i) => arr[Math.floor(r(i) * arr.length) % arr.length];
    const age = r(1) < 0.22 ? 'old' : r(1) < 0.45 ? 'young' : 'adult', hs = HAIRS[Lk.hair | 0] || HAIRS[1];
    let hgt = 1.72 + (Lk.h || 0) * 0.0044 + (age === 'old' ? -0.04 : 0) + (v.boss ? 0.04 : 0);
    if (kind === 'neck' || kind === 'arm') hgt = Math.min(hgt, 1.68);
    const eyeTell = kind === 'third' || kind === 'monster';
    const pose = 'knock';
    return {
      clothing: Lk.hat === 1 ? 'hoodie' : pk(CLOTHES, 2), bag: Lk.bag ? 'shoulder' : (Lk.umbrella ? 'backpack' : null),
      height: hgt, skin: Lk.skin, hairColor: age === 'old' ? pk(['#9a968e', '#b4b0a6', '#6e6a64'], 3) : Lk.hairCol, clothColor: Lk.coat,
      hair: eyeTell && (Lk.hair | 0) === 2 ? 'long' : pk(hs, 4), build: pk(BUILDS, 5), age, beard: (Lk.hair | 0) < 2 && r(6) < 0.4 ? (r(6) < 0.2 ? 'beard' : 'stubble') : null,
      scarf: Lk.scarf || null, cap: !eyeTell && Lk.hat >= 2 ? Lk.hatCol : null, trouserColor: pk(['#2a2a33', '#33302a', '#1f2530', '#3a3f35'], 8), eyeColor: pk(['#3b2a1e', '#2a3a44', '#3a4030', '#1e1712'], 9),
      seed: sd + 0.37, pose: kind === 'arm' ? pose : 'stand', mimic: v.mimic && !v.boss ? pk([null, 'late', 'sync', 'still', 'loop'], 12) : null, bust: (Lk.hair | 0) >= 2 ? 0.45 + r(10) * 0.5 : r(10) * 0.35, shadow: false, anomalies: Object.assign({}, ANOM[kind] || {})
    };
  }
  const V3 = (x, y, z) => new THREE.Vector3(x, y, z);
  // punti di riferimento del corpo base (posa di riposo, metri, prima della scala d'altezza)
  const HBN = {}; HUMAN_BASE.bones.forEach((b) => { HBN[b.name] = b; });
  const HEAD0 = V3(...HBN.head.head), EYE0 = V3(...HUMAN_BASE.marks['eye.L'].head);
  const _a = V3(0, 0, 0), _b = V3(0, 0, 0), _c = V3(0, 0, 0), _d = V3(0, 0, 0), _q = new THREE.Quaternion(), _q2 = new THREE.Quaternion();
  function aimQ(out, pq, restDir, worldDir, restRef, worldRef, twistK) {      // come in lab/src/figure.js
    _q.copy(pq).invert(); _a.copy(worldDir).normalize().applyQuaternion(_q); out.setFromUnitVectors(restDir, _a);
    _b.copy(restRef).applyQuaternion(out); _c.copy(worldRef).applyQuaternion(_q);
    _b.addScaledVector(_a, -_b.dot(_a)); _c.addScaledVector(_a, -_c.dot(_a));
    if (_b.lengthSq() > 1e-4 && _c.lengthSq() > 1e-4) { _b.normalize(); _c.normalize(); out.premultiply(_q2.setFromAxisAngle(_a, Math.atan2(_d.crossVectors(_b, _c).dot(_a), _b.dot(_c)) * twistK)); }
    return out;
  }
  // una "variante" = una figura della libreria + i dettagli del gioco (sorriso, terzo occhio, occhi a fessura, collo, braccio)
  function buildVariant(v, kind) {
    const n0 = world.mats.length;
    const fig = world.buildFigure(optsOf(v, kind)), P = fig.parts, head = P.head, ms = fig.measure(), x = { fig, kind, third: null, slits: null };
    const FO = { fig: true, char: true };
    const hy = (y) => y - HEAD0.y, eyeZ = EYE0.z - HEAD0.z, eyeX = Math.abs(EYE0.x);
    // il sorriso dipinto dalla libreria si perde dietro il vetro: una fessura scura da guancia a guancia, coi denti appena visibili
    if (kind === 'smile') {
      const Rr = ms.headWidth * 0.5 + 0.002, g = new THREE.Group(); g.position.set(0, hy(ms.mouth) + 0.002, eyeZ + 0.0155 - Rr); head.add(g);
      const mD = M('white', col(0.1, 0.035, 0.03), FO), mT = M('white', col(0.5, 0.45, 0.35), FO);
      for (let i = -7; i <= 7; i++) { const a = i * 0.125, seg = new THREE.Group(), th = 1 - Math.abs(i) / 9; seg.position.set(Math.sin(a) * Rr, i * i * 0.0009, Math.cos(a) * Rr); seg.rotation.y = a; seg.rotation.z = i * 0.125; g.add(seg); box(seg, mD, 0, 0, 0, 0.0125, 0.013 * th + 0.003, 0.004); if (Math.abs(i) < 6) box(seg, mT, 0, 0.001, 0.001, 0.0075, 0.008 * th, 0.004); }
    }
    // il terzo occhio è un bulbo vero, appena sporgente, che ogni tanto si chiude
    if (kind === 'third' || kind === 'monster') {
      const g = new THREE.Group(); g.position.set(0, hy(ms.eyes) + 0.041, eyeZ + 0.006); g.rotation.x = -0.2; head.add(g); x.third = g;
      for (const [m, z, w, h, d] of [[M('white', col(0.3, 0.17, 0.13), FO), -0.005, 0.042, 0.03, 0.02], [M('white', col(0.78, 0.74, 0.66), { ...FO, emissive: col(0.1, 0.09, 0.08) }), 0, 0.034, 0.021, 0.022], [M('white', col(0.1, 0.06, 0.04), FO), 0.0075, 0.013, 0.015, 0.009]]) { const o = new THREE.Mesh(SPH, m); o.position.z = z; o.scale.set(w, h, d); g.add(o); }
    }
    if (kind === 'eyes' || kind === 'monster') {        // occhi gialli con pupilla a fessura: sbattono di lato, uno alla volta
      x.slits = [];
      for (const s of [-1, 1]) {
        const g = new THREE.Group(); g.position.set(s * eyeX, hy(ms.eyes), eyeZ + 0.014); g.rotation.y = s * 0.22; head.add(g);
        const ball = (m, z, w, h, d) => { const o = new THREE.Mesh(SPH, m); o.position.z = z; o.scale.set(w, h, d); g.add(o); };
        ball(M('white', col(0.8, 0.66, 0.2), { ...FO, emissive: col(0.34, 0.26, 0.05) }), -0.004, 0.031, 0.018, 0.02); ball(M('white', col(0.02, 0.02, 0.02), FO), 0.0035, 0.005, 0.0165, 0.008);
        x.slits.push(g);
      }
    }
    if (kind === 'arm') {                               // gomito basso, avambraccio lungo il doppio, mano sopra la testa
      const a = P.arms.r, q0 = new THREE.Quaternion(), w1 = new THREE.Quaternion(), w2 = new THREE.Quaternion();
      const u = V3(0.42, -0.86, 0.22), f = V3(-0.2, 1, 0.12).normalize(), palm = V3(0, 0, 1);
      aimQ(a.to.sh, q0, a.dU, u, a.dF, f, 1); w1.copy(a.to.sh);
      aimQ(a.to.el, w1, a.dF, f, a.palmN, palm, 0.55); w2.multiplyQuaternions(w1, a.to.el);
      aimQ(a.to.hand, w2, a.dH, V3(-0.05, 1, 0.02), a.palmN, palm, 1); a.to.curl = 0.1;
      for (const k of ['cur', 'from']) { a[k].sh.copy(a.to.sh); a[k].el.copy(a.to.el); a[k].hand.copy(a.to.hand); a[k].curl = 0.1; }
      x.fixed = true; x.foreLen = ms.forearm; x.armV = null; fig.update({ time: 0 }); stretch(x, 0);
    }
    world.setTex('px');
    fig.opts.onEvent = (n, d) => { if (!x.quiet) { if (n === 'step') out.ev.push(x.floor || 'step'); else if (n === 'knock' && d) out.ev.push(d === 2 ? 'knockHard' : 'knock'); } };
    x.mats = world.mats.splice(n0);          // i materiali della persona non restano nell'elenco globale
    order(fig.group, -6); fig.group.visible = false; chars.add(fig.group);
    return x;
  }
  // ritocchi dopo lo skinning (il corpo è una mesh unica): collo, avambraccio e mani si allungano spostando i vertici
  const sst = (a, b, v) => { const k = Math.max(0, Math.min(1, (v - a) / (b - a))); return k * k * (3 - 2 * k); };
  function stretch(x, t) {
    const f = x.fig, P = f.parts, pos = P.mesh.geometry.attributes.position, arr = pos.array, n = pos.count;
    if (x.kind === 'neck') {
      const y0 = P.neck.matrix.elements[13] + 0.005, D = 0.2 + Math.sin(t * 1.1) * 0.015;
      for (let i = 0; i < n; i++) { const y = arr[i * 3 + 1]; if (y > y0) arr[i * 3 + 1] = y + D * sst(y0, y0 + 0.085, y); }
      for (const o of P.head.children) o.matrixWorldNeedsUpdate = true;
      P.head.matrix.elements[13] += D; P.head.matrixWorldNeedsUpdate = true;
    } else if (x.kind === 'arm') {
      const L = x.foreLen, S = L * 1.15, W = _a.setFromMatrixPosition(P.arms.r.hand.matrix), E = f.group.worldToLocal(f.jointWorld('lowerarm01.L', _c)), d = _b.copy(W).sub(E).normalize();
      if (x.armV === null) { x.armV = []; const U = f.group.worldToLocal(f.jointWorld('upperarm01.L')).sub(E), ul = U.length(); U.divideScalar(ul); for (let i = 0; i < n; i++) { const px = arr[i * 3] - E.x, py = arr[i * 3 + 1] - E.y, pz = arr[i * 3 + 2] - E.z, tt = px * d.x + py * d.y + pz * d.z; if (tt > 0.02 && tt < L + 0.3 && px * px + py * py + pz * pz - tt * tt < 0.013) { const r2 = px * px + py * py + pz * pz, tu = Math.max(0, Math.min(ul, px * U.x + py * U.y + pz * U.z)), du = r2 - 2 * tu * (px * U.x + py * U.y + pz * U.z) + tu * tu; if (du > r2 - tt * tt) x.armV.push(i); } } }
      for (const i of x.armV) { const k = S * sst(0.02, L, (arr[i * 3] - E.x) * d.x + (arr[i * 3 + 1] - E.y) * d.y + (arr[i * 3 + 2] - E.z) * d.z); arr[i * 3] += d.x * k; arr[i * 3 + 1] += d.y * k; arr[i * 3 + 2] += d.z * k; }
      const e = P.arms.r.hand.matrix.elements; e[12] += d.x * S; e[13] += d.y * S; e[14] += d.z * S;
    } else if (x.kind === 'fingers') {
      for (const a of [P.arms.r, P.arms.l]) {
        const W = _a.setFromMatrixPosition(a.hand.matrix), d = _b.copy(a.dH).applyQuaternion(_q.setFromRotationMatrix(a.hand.matrix)), K = 0.42;
        for (let i = 0; i < n; i++) {
          const px = arr[i * 3] - W.x, py = arr[i * 3 + 1] - W.y, pz = arr[i * 3 + 2] - W.z, tt = px * d.x + py * d.y + pz * d.z;
          if (tt < -0.01 || px * px + py * py + pz * pz > 0.066) continue;
          const k = K * sst(-0.01, 0.03, tt); arr[i * 3] += px * k; arr[i * 3 + 1] += py * k; arr[i * 3 + 2] += pz * k;
        }
      }
    } else return;
    pos.needsUpdate = true;
  }
  // ombra sul muro: la sagoma vera della persona (stessa geometria, schiacciata), quindi si muove con lei
  function buildShadow(hgt) {
    const g = new THREE.Group(), k = hgt / 1.76, body = new THREE.Mesh(BOX, mShadowOut); g.add(body);
    const flat = (geo, x, y, w, h, rz, par) => { const o = new THREE.Mesh(geo, mShadowOut); o.position.set(x, y, 0); o.scale.set(w, h, 0.004); o.rotation.z = rz || 0; par.add(o); return o; };
    const wrong = new THREE.Group(); g.add(wrong);                 // quello che la persona non ha: corna, un braccio in più con le dita lunghe
    for (const s of [-1, 1]) { flat(CONE, s * 0.09, 1.86 * k, 0.05, 0.34, -s * 0.38, wrong); flat(CONE, s * 0.19, 2.04 * k, 0.035, 0.22, -s * 0.9, wrong); }
    flat(BOX, -0.34, 1.5 * k, 0.055, 0.62, 0.75, wrong);
    for (let i = 0; i < 4; i++) flat(CONE, -0.58 - i * 0.03, 1.8 * k + i * 0.01, 0.028, 0.26, 0.5 + i * 0.32, wrong);
    g.userData.wrong = wrong; g.userData.k = 1; g.userData.body = body; root.add(g); return g;
  }
  function castShadow(e, x, mat) {
    const b = e.shadow.userData.body, k0 = x.fig.opts.height / 1.76; b.geometry = x.fig.parts.mesh.geometry; b.frustumCulled = false; b.scale.set(k0, k0, 0.006);
    e.shadow.traverse((o) => { if (o.isMesh) o.material = mat; });
  }
  // ---------- mostri: adattatore per lab/src/monsters.js ----------
  // Alla porta il mimic resta una persona con un solo dettaglio sbagliato; la vera forma si vede quando entra
  // (reveal -> lunge), quando viene buttato fuori dal controllo, e sempre per il boss. Se la libreria manca o
  // è spenta (MON.on = false) resta lo spavento di prima. Per accenderla di default basta cambiare MON.on.
  const MON = { on: QSP.get('monsters') !== '0', lib: null, REVEAL: 0.95 };      // ?monsters=0 torna allo spavento semplice
  // il dettaglio sbagliato era un indizio vero: la forma finale gli somiglia (tutti i mostri, tranne quello raro, hanno almeno un dettaglio)
  const TRUE_FORM = { neck: ['stirato', 'lungo', 'colonna'], smile: ['bocca', 'portatesta'], arm: ['lungo', 'strascico', 'mani', 'compasso', 'groviglio'], fingers: ['mani', 'cucito', 'tre', 'groviglio'], noshadow: ['lenzuolo', 'tremito', 'soffitto', 'cappotto', 'sfasato'], breath: ['senzavolto', 'valigia', 'portatesta', 'cappotto'],
    eyes: ['doppio', 'parete', 'rovescio', 'sfasato'], third: ['doppio', 'tre', 'cucito', 'colonna'], tilt: ['torto', 'rovescio', 'stirato', 'piegato', 'compasso', 'sedia'], shadow: ['lenzuolo', 'parete', 'soffitto', 'piegato', 'sfasato', 'sedia'], typo: ['valigia', 'senzavolto', 'torto'], boss: ['mani', 'mani', 'tre'] };
  const BOSSES = ['mani', 'tre'];
  // tinta dei vestiti: il mimic porta già i colori del mostro che nasconde, così il cambio non stacca
  const CLOTH = { lungo: '#35353c', senzavolto: '#36373d', piegato: '#415258', doppio: '#6f7378', bocca: '#332e34', cucito: '#3c4845', mani: '#3f4a45', stirato: '#484d43', soffitto: '#4c5054', lenzuolo: '#8d8676', tremito: '#3f5258', torto: '#33414d', rovescio: '#4d4240', portatesta: '#31323b', parete: '#45453a', strascico: '#635f54', valigia: '#39424b', tre: '#35423f', compasso: '#5b5449', colonna: '#4a5146', groviglio: '#3f4a4c', sfasato: '#3d3832', cappotto: '#46453d', sedia: '#3e4a45' };
  if (MON.on) import('../lab/src/monsters.js').then((m) => { MON.lib = m; }).catch((e) => console.warn('mostri non disponibili', e));
  const cast = new Map(), used = {};                 // un esemplare per mostro, costruito una volta sola (0,2-0,4 s)
  // mo.h = dove sta; m.group si muove solo quando cammina davvero (il passo conta i metri)
  function getMonster(id, lazy) {
    let mo = cast.get(id); if (mo) { mo.used = ++castN; if (!lazy) finishPaint(mo); return mo; }
    if (MOB) { trimCast(); MON.lib.PAINT.defer = []; }
    const m = MON.lib.buildMonster(id, { M, T: world.T, noND: world.noND, mats: world.mats }, { shadow: false, door: { hw: DW / 2, h: DH, z: 0.14 }, room: { hw: id === 'parete' ? 0.5 : HW, h: RHGT }, target: [0, CAMY, L + 0.14],
      onEvent: (n, d) => { if (mo && mo.m.group.visible) { const w = mo.m.tempi && mo.m.tempi[mo.m.state]; out.ev.push({ mon: id, n, d, st: mo.m.state, wait: w ? w.hold - w.attack : 0 }); } } });
    world.setTex('px'); order(m.group, -6); m.group.visible = false; const h = new THREE.Group(); h.add(m.group); h.userData.mon = m.group; h.userData.rig = m.rig; chars.add(h); mo = { m, h, state: null, used: ++castN, jobs: MOB ? MON.lib.PAINT.defer : null }; cast.set(id, mo);
    const tx = m.material.uniforms && m.material.uniforms.map; if (!MOB && tx && tx.value) pipe.renderer.initTexture(tx.value);
    if (MOB) { MON.lib.PAINT.defer = null; if (!lazy) finishPaint(mo); }
    return mo;
  }
  // telefono: la pittura dei vestiti (due terzi del lavoro) si fa a fettine di pochi millisecondi mentre il visitatore sale le scale; in memoria pochi mostri
  let castN = 0;
  function paintSlice(mo, ms) {
    const t0 = performance.now(), J = mo.jobs; while (J && J.length) { const j = J[0]; while (j.i < j.n) { j.fn(j.i++); if ((j.i & 7) === 0 && performance.now() - t0 > ms) return false; } J.shift(); }
    if (J) { mo.jobs = null; mo.m.rig.repaint(); const u = mo.m.material.uniforms.map; if (u && u.value) pipe.renderer.initTexture(u.value); } return true;
  }
  const finishPaint = (mo) => { if (mo.jobs) paintSlice(mo, 1e9); };
  function trimCast() {
    while (cast.size >= 7) { const keep = frameSt && frameSt.visitor && frameSt.visitor.look.monster; const prep = frameSt && frameSt.prep; let old = null; for (const [k, mo] of cast) if (k !== keep && k !== prep && !BOSSES.includes(k) && !mo.m.group.visible && (!old || mo.used < old[1].used)) old = [k, mo]; if (!old) return; old[1].m.dispose(); old[1].h.removeFromParent(); cast.delete(old[0]); }
  }
  function prebuild() {           // nei momenti fermi (titolo, ora, fine partita): uno alla volta
    if (!MON.lib) return false; const id = BOSSES.concat(Object.keys(MON.lib.MONSTERS)).find((k) => !cast.has(k) && !MON.lib.MONSTERS[k].rara); if (!id) return false; getMonster(id); return true;
  }
  function pickMonster(tell, want, scn, list) {      // tra quelli adatti al dettaglio (o allo scenario), il meno visto
    if (!MON.lib) return null; const all = MON.lib.MONSTERS; let id = want && all[want] ? want : null;
    if (!id && scn) { const A = Object.keys(all).filter((k) => !all[k].rara), c = (list || []).filter((k) => all[k]), q0 = c.length ? c : A, lo = Math.min(...q0.map((k) => used[k] || 0)), q = q0.filter((k) => (used[k] || 0) === lo); id = q[Math.floor(Math.random() * q.length)]; }
    if (!id) { const pool = (TRUE_FORM[tell] || []).filter((k) => all[k]), c = pool.length ? pool : Object.keys(all).filter((k) => !all[k].rara); if (tell === 'boss') id = c[Math.floor(Math.random() * c.length)]; else { const lo = Math.min(...c.map((k) => used[k] || 0)), q = c.filter((k) => (used[k] || 0) === lo); id = q[Math.floor(Math.random() * q.length)]; } }
    used[id] = (used[id] || 0) + 1; return { id, cloth: CLOTH[id], tempi: ['lunge', 'lunge2'].map((k) => all[id].tempi[k]) };
  }
  function monsterOf(v, e) {
    if (!MON.lib) return null;
    if (!v.look.monster || !MON.lib.MONSTERS[v.look.monster]) v.look.monster = pickMonster(v.boss ? 'boss' : v.tell).id;
    return e.mon = getMonster(v.look.monster);
  }
  function place(mo) { mo.m.group.position.set(0, 0, 0); mo.m.group.rotation.set(0, 0, 0); mo.m.group.scale.setScalar(1); return mo.h; }
  function walkFree(mo) { mo.h.position.set(0, 0, 0); mo.h.rotation.set(0, 0, 0); return mo.m.group; }
  function fitBehind(mo, mg, e) {        // a porta chiusa niente deve spuntare dal legno: arretra un poco e si schiaccia in profondità (di fronte non si vede)
    const P = mo.m.rig.geo.attributes.position, A = P.array; let mz = 0.2; for (let i = 2; i < P.count * 3; i += 3) if (A[i] > mz) mz = A[i];
    e.fz = e.fz == null ? mz : e.fz + (mz - e.fz) * 0.15; const S = mg.scale.x, near = -L - 0.07; if (mg.position.z > -L - 1) mg.position.z = Math.min(mg.position.z, -L - 0.3 - 0.35 * Math.min(1, Math.max(0, e.fz * S - 0.3)));
    mg.scale.z = Math.max(0.12, Math.min(S, (near - mg.position.z) / mz));
  }
  function showMonster(mo, state, t, at) {
    if (mo.state !== state || mo.t0 > t) { mo.state = state; mo.m.setState(state, at == null ? t : at); } mo.t0 = at == null ? t : Math.min(t, at);
    mo.m.group.visible = true; mo.m.update({ time: t });
  }
  const chars = new THREE.Group(); root.add(chars);        // persone e mostri: gli unici con il contorno
  // dal più vicino al più lontano: la porta chiusa copre quasi tutto il pianerottolo, così quei pixel non si calcolano nemmeno
  const order = (o, n) => o.traverse((m) => { if (m.isMesh && !m.renderOrder && !m.material.transparent) m.renderOrder = n; });
  if (QSP.get('ord') !== '0') { order(lan, -9); order(land, -4); for (const c of root.children) if (c !== land && c !== chars) order(c, c === leaf ? -8 : -7); }
  // tutto l'ingresso in un gruppo solo: gli scenari possono nasconderlo o copiarlo
  const hall = new THREE.Group(); for (const c of root.children.slice()) if (c !== land && c !== chars && c !== bar && c !== fog && !planks.includes(c) && !slapHands.some((h) => h.g === c)) hall.add(c); root.add(hall);
  const people = new Map();
  function entry(v) {
    let e = people.get(v);
    if (!e) { e = { vars: {}, cur: null, taps: [], shadow: buildShadow(optsOf(v, '').height), seed: v.look.seed || 0 }; people.set(v, e); }
    e.seen = true; if (e.mon) e.mon.m.group.visible = false; return e;
  }
  // trasformazione a vista: testa oltre il limite, mandibola che cede col buio dentro, braccia e gambe che si allungano a scatti
  const mGround = M('shadow', 0x000000, { transparent: true, opacity: 0.7, fog: 0.3 }); mGround.polygonOffset = true; mGround.polygonOffsetFactor = mGround.polygonOffsetUnits = -2;
  const grounds = [0, 1].map(() => { const q = new THREE.Mesh(new THREE.PlaneGeometry(0.62, 0.46), mGround); q.rotation.x = -Math.PI / 2; q.renderOrder = 2; q.position.y = -60; root.add(q); return q; });
  const mVoid = M('white', 0x000000, { emissive: col(0.004, 0.003, 0.003), fog: 0 });
  function deform(x, t, T) {
    const f = x.fig, P = f.parts, pos = P.mesh.geometry.attributes.position, arr = pos.array, n = pos.count, ms = x.ms || (x.ms = f.measure());
    const tilt = 1.02 * sst(0.55, 1.5, t) + 0.05 * Math.sin(t * 27) * sst(1.2, 1.6, t), jaw = 0.085 * sst(1.15, T - 0.1, t), side = x.kind === 'tilt' ? -1 : 1;
    let jk = 0; for (const a of [0.95, 1.3, 1.62, 1.85]) jk += 0.25 * ease((t - a) / 0.07);      // quattro scatti
    const N = _a.setFromMatrixPosition(P.neck.matrix).clone(), H = _b.setFromMatrixPosition(P.head.matrix).clone(), iH = x.iH || (x.iH = new THREE.Matrix4()); iH.copy(P.head.matrix).invert();
    const ySh = N.y - 0.1, yk = 0.5, A = 0.42 * jk, my = ms.mouth - HEAD0.y, cy = ms.chin - HEAD0.y, pz = EYE0.z - HEAD0.z, q = new THREE.Vector3(), rise = 0.16 * jk, pv = N.y + 0.05;
    for (let i = 0; i < n; i++) {
      let px = arr[i * 3], py = arr[i * 3 + 1], z = arr[i * 3 + 2]; const ax = Math.abs(px);
      if (py > N.y - 0.02) {
        q.set(px, py, z).applyMatrix4(iH);                              // spazio della testa: sotto la bocca scende la mandibola
        const jw = sst(my + 0.008, my - 0.012, q.y) * sst(-0.02, 0.05, q.z) * sst(cy - 0.07, cy - 0.01, q.y); if (jw > 0) { q.y -= jaw * jw; q.z -= jaw * 0.25 * jw; q.applyMatrix4(P.head.matrix); px = q.x; py = q.y; z = q.z; }
        const w = sst(N.y, N.y + 0.11, arr[i * 3 + 1]), an = -side * tilt * w, c = Math.cos(an), sn = Math.sin(an), dx = px - N.x, dy = py - pv; px = N.x + dx * c - dy * sn; py = pv + dx * sn + dy * c;
      } else if (ax > 0.19 && py < ySh && py > 0.35) py = ySh - (ySh - py) * (1 + A * sst(0.19, 0.26, ax));
      py += rise * sst(0.08, 0.85, arr[i * 3 + 1]);                      // le gambe si allungano: i piedi restano a terra
      arr[i * 3] = px; arr[i * 3 + 1] = py; arr[i * 3 + 2] = z;
    }
    const m = P.head.matrix, an = -side * tilt, R4 = new THREE.Matrix4().makeTranslation(N.x, pv + rise, N.z).multiply(new THREE.Matrix4().makeRotationZ(an)).multiply(new THREE.Matrix4().makeTranslation(-N.x, -pv, -N.z)); m.premultiply(R4); P.head.matrixWorldNeedsUpdate = true;
    for (const o of P.head.children) o.matrixWorldNeedsUpdate = true;
    if (!x.hole) { x.hole = new THREE.Mesh(SPH, mVoid); P.head.add(x.hole); }
    x.hole.visible = jaw > 0.004; x.hole.position.set(0, my - jaw * 0.5, pz + 0.004); x.hole.scale.set(0.042 - jaw * 0.1, 0.012 + jaw * 1.05, 0.03);
    pos.needsUpdate = true;
  }
  // ---------- movimento: clip veri (setMotion di lab/src/figure.js); il gruppo avanza esattamente quanto camminano i piedi ----------
  const PACE = { walk: 0.95, walkHurry: 0.9, walkOld: 1.3, limp: 1.4, walkHunched: 1.6, stepBack: 1.15 };      // ritmo: qui non c'è tempo per passi lentissimi
  function play(x, name, o) {
    if (x.motion === name && !(o && o.again)) return;
    x.motion = name; x.fig.setMotion(name, Object.assign({ fade: 0.3, speed: PACE[name] || 1 }, o || {}));
  }
  const gaitOf = (x, v) => x.fig.opts.age === 'old' && (!v.gait || /^walk(Hurry)?$/.test(v.gait)) ? 'walkOld' : v.gait || 'walk';
  const speedOf = (x, name) => x.fig.motionSpeed(name, PACE[name] || 1);
  // quanto sporge in avanti ogni gesto (m, persona di 1,76): il corpo si mette alla distanza giusta prima, così le mani toccano la porta e non la attraversano
  const REACH = { knock: 0.56, knockHard: 0.6, peekGlass: 0.5, shiver: 0.3, checkWatch: 0.42, adjustBag: 0.34, startle: 0.45, wave: 0.4, scared: 0.5, look: 0.25 };
  const DUR = { idle: 3.2, idleSway: 3.4, idleOld: 3.2, look: 3.6, shiver: 2.6, checkWatch: 3.5, adjustBag: 2.4, peekGlass: 4.2, lookAround: 4.0, scared: 3.4 };
  function gesture(v, e, x, st, tell) {            // un gesto alla volta, fino in fondo; poi un altro
    if ((v.knockN || 0) !== (e.knockN || 0)) { e.knockN = v.knockN; if (!x.fixed) { e.gest = v.knockHard ? 'knockHard' : 'knock'; e.gUntil = v.t + (v.knockHard ? 1.75 : 1.45); play(x, e.gest, { at: 0.2, fade: 0.2, again: true }); } else for (let i = 0; i < 3; i++) e.taps.push(v.t + 0.35 + i * 0.27); }
    while (e.taps.length && e.taps[0] <= v.t) { e.taps.shift(); out.ev.push('knock'); }
    if (x.fixed) { play(x, null); return 'arm'; }
    if (v.t >= (e.gUntil || 0)) {
      const i = e.gi = (e.gi || 0) + 1, r = hsh(i * 7.7 + e.seed * 31), old = x.fig.opts.age === 'old', calm = old ? 'idleOld' : i % 4 < 2 ? 'idleSway' : null;
      let pool = [calm, calm, 'look', 'shiver', 'checkWatch', 'peekGlass', calm]; if (x.fig.opts.bag) pool.push('adjustBag', 'adjustBag');
      if (v.mimic && hsh(e.seed * 5.1) < 0.5) pool = [null, null, 'peekGlass'];       // certi mimic restano fermi troppo a lungo
      if (['smile', 'third', 'eyes', 'tilt', 'breath'].includes(tell)) pool = pool.filter((g) => g !== 'peekGlass' && g !== 'checkWatch' && g !== 'look');      // le mani non coprono il dettaglio sbagliato
      if (tell === 'fingers') pool = ['shiver', 'adjustBag', 'shiver'];      // mani davanti al petto: le dita si contano, il volto resta scoperto
      let g = pool[Math.floor(r * pool.length) % pool.length]; if (g === e.gest && g && tell !== 'fingers') g = calm;
      e.gest = g; e.gUntil = v.t + (DUR[g] || 2.6) * (0.9 + 0.2 * r); play(x, g, { fade: 0.45, again: true, at: g === 'peekGlass' ? 0.5 : 0 });
    }
    return e.gest;
  }
  // rete di sicurezza: nessun vertice passa oltre la porta chiusa
  function clearDoor(x, g, e, dt) {
    const arr = x.fig.parts.mesh.geometry.attributes.position.array, sc = g.scale.z; let mz = -9;
    for (let i = 2; i < arr.length; i += 3) if (arr[i] > mz) mz = arr[i];
    const over = Math.max(0, g.position.z + mz * sc - (-L - 0.03)); e.over = Math.max(over, (e.over || 0) - dt * 0.25); g.position.z -= e.over;
  }
  const KINDS = ['fingers', 'smile', 'tilt', 'third', 'arm', 'neck', 'eyes', 'breath'];
  function pickVariant(v, e, on, monster) {
    let kind = 'plain';
    if (monster) kind = 'monster';
    else if (on && v.mimic) kind = v.tell === 'boss' ? 'monster' : (KINDS.includes(v.tell) ? v.tell : 'plain');
    let x = e.vars[kind]; if (!x) x = e.vars[kind] = buildVariant(v, kind);
    if (e.cur !== x) { if (e.cur) e.cur.fig.group.visible = false; e.cur = x; }
    x.fig.group.visible = true; return x;
  }
  const CAMP = new THREE.Vector3(0, 1.5, 0);
  function animate(x, e, t, still) {               // t = tempo della persona
    const f = x.fig, s = e.seed;
    f.update({ time: t + s * 7, tilt: 0.52 + 0.04 * Math.sin(t * 0.8) }); stretch(x, t);
    if (x.third) { const c = ((t * 0.7 + s) % 2.3) < 0.1 ? 0.15 : 1; for (let i = 1; i < 3; i++) x.third.children[i].visible = c === 1; }
    if (x.slits) { const ph = Math.floor(t * 2.4) % 4; x.slits[0].scale.x = ph === 0 ? 0.12 : 1; x.slits[1].scale.x = ph === 2 ? 0.12 : 1; }
  }
  const tmpV = new THREE.Vector3(), tmpW = new THREE.Vector3();
  function anchor(x, name) {
    const P = x.fig.parts; x.fig.group.updateWorldMatrix(true, true);
    if (name === 'head') return P.head.localToWorld(new THREE.Vector3(0, EYE0.y - HEAD0.y, 0.02));
    if (name === 'mouth') return P.head.localToWorld(new THREE.Vector3(0, EYE0.y - HEAD0.y - 0.07, EYE0.z - HEAD0.z + 0.02));
    return P.arms.r.hand.localToWorld(new THREE.Vector3().copy(P.arms.r.dH).multiplyScalar(0.09));
  }
  function proj(p, rM) {   // -> [x, y, raggio] in pixel della scena 360x640
    tmpW.copy(p).applyMatrix4(camera.matrixWorldInverse); const depth = -tmpW.z;
    tmpV.copy(p).project(camera);
    return [(tmpV.x * 0.5 + 0.5) * RW, (1 - (tmpV.y * 0.5 + 0.5)) * RH, (rM || 0) * F / Math.max(0.2, depth)];
  }
  const ease = (x) => { x = Math.max(0, Math.min(1, x)); return 1 - Math.pow(1 - x, 3); };
  const hsh = (n) => { const s = Math.sin(n * 127.1) * 43758.5453; return s - Math.floor(s); };

  // disegno: come pipe.render, ma il passaggio dei contorni riusa la profondità già calcolata e ridisegna solo i personaggi
  // (prima ridisegnava tutta la stanza). Così si rifà a ogni fotogramma e le linee non restano mai indietro rispetto ai corpi.
  let resizeRT = null, lens = null;
  const draw = (() => {
    const R = pipe.renderer, near = { depthBuffer: true, generateMipmaps: false, magFilter: THREE.NearestFilter, minFilter: THREE.NearestFilter };
    const dt1 = new THREE.DepthTexture(RW, RH), dt2 = dt1, rtC = new THREE.WebGLRenderTarget(RW, RH, { ...near, depthTexture: dt1 }), rtN = new THREE.WebGLRenderTarget(RW, RH, { ...near, depthTexture: dt2 });
    const u = pipe.post.u, far = new THREE.Color(0, 0, 1), black = new THREE.Color(0); u.tColor.value = rtC.texture; u.tND.value = rtN.texture;
    resizeRT = (w, h) => { rtC.setSize(w, h); rtN.setSize(w, h); };
    return (a, t) => {
      const s = pipe.cfg; world.update(a, s); world.setNDPass(false);
      R.setRenderTarget(rtC); R.setClearColor(black, 1); R.render(scene, camera);
      const off = []; for (const o of scene.children) if (o !== root && o.visible) { o.visible = false; off.push(o); } for (const o of root.children) if (o !== chars && o.visible) { o.visible = false; off.push(o); }
      world.setNDPass(true); R.setRenderTarget(rtN); R.autoClear = false; R.setClearColor(far, 0); R.clear(true, false, false); R.render(scene, camera); R.autoClear = true;
      world.setNDPass(false); for (const o of off) o.visible = true;
      pipe.bloom.render(R, rtC.texture, s.w, s.h); u.uTime.value = t;
      if (FX.lens > 0) {       // spioncino: bolla, bordo nero, colori che si separano appena
        if (!lens) { const m = new THREE.ShaderMaterial({ depthTest: false, depthWrite: false, uniforms: { t: { value: null }, asp: { value: 1 }, ir: { value: 1 } }, vertexShader: 'varying vec2 q; void main(){ q = position.xy; gl_Position = vec4(position.xy, 0.0, 1.0); }',
            fragmentShader: `uniform sampler2D t; uniform float asp, ir; varying vec2 q;
              void main(){ vec2 p = vec2(q.x, (q.y - 0.02) * asp) / 0.94; float r = length(p); if (r > ir) { gl_FragColor = vec4(vec3(0.006, 0.006, 0.005) + 0.05 * vec3(1.0, 0.8, 0.45) * smoothstep(0.05, 0.0, r - ir) * step(0.5, ir), 1.0); return; }
                float k = 0.34 + 0.66 * pow(r, 2.4); vec2 d = p * k * 0.98; vec3 c; for (int i = 0; i < 3; i++) { vec2 e = d * (1.0 + (float(i) - 1.0) * 0.012 * r); vec2 uv = vec2(e.x, e.y / asp) * 0.5 + 0.5; c[i] = texture2D(t, uv)[i]; }
                c *= 1.15 * (1.0 - smoothstep(0.55, 1.02, r) * 0.92); c += vec3(0.05, 0.055, 0.045) * smoothstep(0.12, 0.0, abs(length(p - vec2(-0.5, 0.52)) - 0.14)) * step(p.y, 0.72); gl_FragColor = vec4(c, 1.0); }` });
          lens = { m, sc: new THREE.Scene(), rt: new THREE.WebGLRenderTarget(4, 4, { depthBuffer: false, generateMipmaps: false }) }; const q = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), m); q.frustumCulled = false; lens.sc.add(q); }
        if (lens.rt.width !== s.w || lens.rt.height !== s.h) lens.rt.setSize(s.w, s.h);
        R.setRenderTarget(lens.rt); R.render(pipe.post.scene, pipe.post.camera); lens.m.uniforms.t.value = lens.rt.texture; lens.m.uniforms.asp.value = s.h / s.w; lens.m.uniforms.ir.value = FX.iris; R.setRenderTarget(null); R.render(lens.sc, pipe.post.camera);
      } else { R.setRenderTarget(null); R.render(pipe.post.scene, pipe.post.camera); }
    };
  })();

  // ---------- telefono: stessa larghezza di scena a ogni formato; sopra e sotto si vede più soffitto e più pavimento ----------
  // ratio = altezza/larghezza, top = unità di scena (su 480) aggiunte sopra
  const LEVELS = [288, 360, 432, 480], Q = { i: 1, max: 3, good: 0, bad: 0, t0: 0, n: 0, want: 1, busy: 0, ratio: 0, top: 0, tries: 0 };
  function setView(ratio, top) {
    const lw = LEVELS[Q.i]; if (ratio === Q.ratio && top === Q.top && lw === RW) return; Q.ratio = ratio; Q.top = top; Q.busy = 3;
    RW = lw; RH = Math.round(lw * ratio / 2) * 2; QS = RW / 480; FULL_H = 1140 * QS; F = 741 * QS; PPY = (287 + top) * QS;
    pipe.cfg.w = RW; pipe.cfg.h = RH; pipe.cfg.snap = [RW, RH]; G.uSnap.value.set(RW, RH); pipe.post.u.uRes.value.set(RW, RH); pipe.post.u.uOut.value.set(RW, RH);
    pipe.renderer.setSize(RW, RH, false); resizeRT(RW, RH);
    camera.aspect = RW / FULL_H; camera.setViewOffset(RW, FULL_H, 0, FULL_H / 2 - PPY, RW, RH); camera.updateProjectionMatrix();
  }
  // qualità: si misura ogni 2 s; scende se non regge i 30, risale piano e non riprova il livello che ha fallito. Mai durante uno spavento
  function autoQ(now, st) {
    if (Q.busy > 0) { Q.busy--; Q.n = 0; Q.t0 = now; return; }
    Q.n++; const d = now - Q.t0; if (d >= 2000) {
      const f = Q.n * 1000 / d; Q.n = 0; Q.t0 = now;
      if (f < 24) { Q.good = 0; if (++Q.bad >= 2 && Q.i > 0) { Q.max = Q.i - 1; Q.want = Q.i - 1; } } else { Q.bad = 0; Q.good = f > 28 ? Q.good + 1 : 0; if (Q.good >= 5 && Q.i < Q.max) Q.want = Q.i + 1; else if (Q.good >= 15 && Q.i < 3 && Q.tries < 2) { Q.tries++; Q.good = 0; Q.max = Q.want = Q.i + 1; } }
    }
    if (Q.want !== Q.i && !st.scare) { Q.i = Q.want; Q.good = Q.bad = 0; setView(Q.ratio, Q.top); }
  }
  let glLost = false;
  canvas.addEventListener('webglcontextlost', (e) => { e.preventDefault(); glLost = true; });
  canvas.addEventListener('webglcontextrestored', () => { glLost = false; Q.busy = 10; });

  // dopo l'aggiornamento della libreria (camera, luci) si applicano i valori del gioco
  let frameSt = null; const FX = { amb: 1, bolt: 0, swing: 0, sv: 0, cam: { x: 0, y: 0, z: 0, yaw: 0, pitch: 0, roll: 0, zoom: 1, far: 14 } };
  const FOG0 = G.uFogDen.value, hide = {}, NOHIDE = { hall: false, land: false, lan: false, bar: false, low: false, noLow: false, bulb: false, flap: 0 };
  function fxReset() { Object.assign(FX, { flick: 1, lampK: 1, ambK: 1, ambTint: null, l1: null, l2: null, l2col: null, fog: null, lens: 0, iris: 1 }); Object.assign(FX.cam, { x: 0, y: 0, z: 0, yaw: 0, pitch: 0, roll: 0, zoom: 1, far: 14 }); Object.assign(hide, NOHIDE); }
  fxReset(); let camZoom = 1;
  function aim(a, sh) {          // camera: respiro, scosse, e lo spostamento chiesto da scenari ed eventi
    const c = FX.cam, j = () => (sh ? (Math.random() - 0.5) * sh : 0);
    camera.position.set(a.camX * 0.4 + j() * 0.05 + c.x, CAMY + a.camY * 0.5 + j() * 0.05 + c.y, c.z); camera.rotation.set(c.pitch, a.camYaw * 0.5 + c.yaw, a.camRoll * 0.6 + j() * 0.02 + c.roll);
    if (c.zoom !== camZoom || camera.far !== c.far) { camZoom = c.zoom; camera.far = c.far; camera.fov = 2 * Math.atan(FULL_H / 2 / (F * camZoom)) * 180 / Math.PI; camera.updateProjectionMatrix(); }
    camera.updateMatrixWorld(); camera.matrixWorldInverse.copy(camera.matrixWorld).invert();
  }
  const baseUpdate = world.update;
  world.update = (a, s) => {
    baseUpdate(a, s);
    const st = frameSt, sh = st.shake || 0;
    aim(a, sh);
    if (FX.l1) G.uL1Pos.value.copy(FX.l1).applyMatrix4(camera.matrixWorldInverse); else G.uL1Pos.value.set(LAN[0], LAN[1] + 0.09, LAN[2]);
    G.uL2Pos.value.copy(FX.l2 || LAMP).applyMatrix4(camera.matrixWorldInverse); if (FX.l2col) G.uL2Col.value.setRGB(FX.l2col[0] * 1.9 * a.lamp, FX.l2col[1] * 1.9 * a.lamp, FX.l2col[2] * 1.9 * a.lamp);
    G.uFogDen.value = FX.fog == null ? FOG0 : FX.fog; G.uL2Spot.value = FX.l2 ? 0 : 1;
    G.uDownVS.value.set(0, -1, 0).transformDirection(camera.matrixWorldInverse);
    const fl = st.flash || 0, am = s.amb, k = (0.75 + 0.25 * st.lantern) * FX.amb, dw = st.dawn || 0, bo = FX.bolt;
    G.uAmbient.value.setRGB(am[0] * k + fl + dw * 0.34 + bo * 0.5, am[1] * k + fl + dw * 0.25 + bo * 0.58, am[2] * k + fl * 0.9 + dw * 0.14 + bo * 0.8); if (FX.ambTint) { const q = G.uAmbient.value; q.setRGB(q.r * FX.ambTint[0], q.g * FX.ambTint[1], q.b * FX.ambTint[2]); }
    lan.rotation.z = FX.swing; lan.rotation.x = FX.swing * 0.4;
  };

  let doorAng = 0, doorVel = 0, lastT = 0, frames = 0, fpsT0 = performance.now(), fps = 0, fpsMark = performance.now() + 1500, slow = 0, monScare = false, bossShow = false, prevShake = 0, prevTry = -1, stepN = -1;
  const out = { handle: [354, 430, 80], bar: [64, 444, 80], name: [240, 560], souls: [40, 180], glass: [126, 153, 228, 262], zones: null, inside: null, fps: 0, ev: [] };
  const BIG = 1.12, SINK = 0.2;       // alla porta la persona è resa più grande (e affondata) per leggere bene il volto
  const P3 = new THREE.Vector3(), lerp = (a, b, k) => a + (b - a) * k, c01 = (x) => Math.max(0, Math.min(1, x));
  const NIGHT = col(0.1, 0.13, 0.2), DAWNC = col(1.25, 0.8, 0.45), BULBC = col(1.2, 1.05, 0.7);

  // lo scatto è tutto della libreria (attesa, colpo, tenuta viva): qui si decide solo da dove parte e quando. ts0 = istante del colpo
  function lungeAt(mo, st, ts, t, z) {
    const mg = place(mo), t0 = st.scareHit - st.scareAtt; mg.scale.setScalar(1); mg.rotation.set(0, 0, 0); mg.position.set(0, 0, z);
    if (mo.tz !== z) { mo.tz = z; mo.m.setTarget(0, CAMY - 0.02, -z); }
    showMonster(mo, st.scareVar || 'lunge', t, t - (ts - t0) - (st.scareSkip || 0));
  }

  const SCN = createScenari({ THREE, M, mt, T, world, root, box, rect, canvasTexture, mergeStatic, G, FX, DW, DH, GW, GY0, GY1, L, HW, RHGT, CAMY, BIG, SINK, c01, ease, lerp, hsh, sst,
    entry, pickVariant, animate, play, gesture, clearDoor, anchor, proj, speedOf, monsterOf, getMonster, place, walkFree, showMonster, lan, leaf, chain, landLow, coatG: COATG, hide, handGeo: (sx) => slapHands[sx < 0 ? 0 : 1].g.children[0].geometry,
    anchorLocalHead: (x) => { const q = x.fig.parts.head.matrix.elements; return q[13] + EYE0.y - HEAD0.y; },
    raraId: () => { if (!MON.lib) return null; const A = MON.lib.MONSTERS; return Object.keys(A).find((k) => A[k].rara) || 'tre'; },
    hallStatic(last) { const q = hall.clone(true), at = (o) => q.children[hall.children.indexOf(o)], lf = at(leaf), ck = at(clock); lf.visible = true; lf.rotation.y = last ? 0 : -1.22; at(chain).visible = false; q.visible = true; q.userData = { min: ck.children[clock.children.indexOf(minHand)], hour: ck.children[clock.children.indexOf(hourHand)] }; return q; } });

  function render(st) {
    const t = st.time, dt = Math.min(0.1, Math.max(0, t - lastT)); lastT = t; frameSt = st; out.ev.length = 0;
    for (const e of people.values()) e.seen = false;
    const a = idle(t); a.time = t;
    const at = st.atmo, ak = at ? at.kind : '', atT = at ? at.t : 0, atK = at ? at.t / at.dur : 0, dark = st.dark || 0;
    // lanterna (like) e lampada delle scale
    const l = st.lantern, dk = 1 - l;
    let flick = a.flick; if (l < 0.25) flick *= 0.8 + 0.2 * Math.sin(t * 31);
    a.flick = flick * (st.scare && MON.lib ? 0.72 + 0.22 * l : 0.3 + 0.7 * l) * (st.inside ? 0.72 : 1) * (1 - dark);       // lanterna bassa durante lo spavento: il mostro vicino non brucia
    let flickDip = 1, lamp = 1 - dk * 0.4; const lh = hsh(Math.floor(t * 6) + 40.5);
    if (dk > 0.55 && lh > 0.78) lamp *= 0.5; else if (lh > 0.94) lamp *= 0.75;
    const ur = st.urgency || 0;       // il tempo che scade si vede: la luce delle scale trema sempre di più
    if (ur > 0.35 && hsh(Math.floor(t * (7 + ur * 12)) + 3.3) < (ur - 0.35) * 0.75) lamp *= 0.3;
    if (st.scare) lamp = st.scareLamp == null ? 0.25 : st.scareLamp;
    if (st.scare && MON.lib) {      // gli scambi persona -> mostro avvengono sempre in un breve calo di luce
      const tS = st.scareT, t0 = st.scareHit - st.scareAtt, k = st.scareKind, dip = (c) => tS > c - 0.1 && tS < c + 0.1;
      if (k === 'glass' ? dip(st.scareHit - 0.14) : (k !== 'morph' && dip(0.24)) || (k !== 'rush' && dip(t0))) { lamp = 0.03; flickDip = 0.25; }
    }
    a.flick *= flickDip;
    if (bossShow) lamp = 2.1; bossShow = false;
    fxReset(); leaf.visible = chain.visible = true; if (st.scn || st.rare || SCN.dirty) SCN.frame(st, t, dt, doorAng);
    if (st.scareBeat && st.scare) {       // luce e camera seguono la recita del mostro: si carica, resta fermo un attimo, colpisce
      const B = st.scareBeat, ts = st.scareT, w = c01((ts - B.windup) / 0.25) * (1 - c01((ts - B.attack) / 0.08)), h = c01((ts - B.beat) / 0.3) * (1 - c01((ts - B.attack) / 0.1)), q = Math.max(0, ts - B.attack);
      const p0 = c01((ts - B.start) / 0.5) * (1 - c01((ts - B.attack) / 0.2)); FX.flick *= 1 - 0.2 * w; FX.lampK *= 1 + 0.25 * p0 - 0.35 * h; const near = st.scareKind === 'inside' || (st.visitor && st.visitor.scn === 'ritorno' && !st.visitor.mimic), p = ease((ts - B.start) / Math.max(0.4, B.beat - B.start)) * (1 - c01((ts - B.attack) / 0.16)), low = st.visitor && MON.lib && st.visitor.look.monster && (MON.lib.MONSTERS[st.visitor.look.monster].altezza < 1.5 || st.visitor.look.monster === 'valigia') ? 1 : 0;
      FX.cam.z -= (near ? 0.1 : 0.62) * p + 0.07 * h; FX.cam.y -= 0.02 * w + (near ? 0 : 0.28 * low * p); FX.cam.pitch -= (near ? 0.1 : ['strascico', 'valigia'].includes(st.visitor && st.visitor.look.monster) ? 0.34 : 0.05) * low * p; if (q > 0) FX.cam.z += 0.1 * Math.exp(-q * 2.4) * c01(q / 0.08);
    }
    const SX = SCN.c; hall.visible = !hide.hall; land.visible = !hide.land; lan.visible = !hide.lan; a.flick *= FX.flick; lamp *= FX.lampK;
    let amb = FX.ambK, bolt = 0, bulbOn = hide.bulb ? 0 : 1;
    if (ak === 'power') { const on = atT < 0.12 ? 1 : atT < 0.24 ? 0 : atT < 0.36 ? 1 : (at.dur - atT < 0.12 ? 1 : 0); lamp *= on; bulbOn = on; amb *= 0.28 + 0.72 * on; }
    if (ak === 'timer') { const on = atK < 0.1 || atK > 0.86 ? 1 : 0; lamp *= on * 0.9 + 0.1; bulbOn = on; }
    if (ak === 'thunder') bolt = atT < 0.1 ? 1 : atT < 0.42 ? 0 : atT < 0.55 ? 0.7 : Math.max(0, 0.25 - (atT - 0.55) * 0.5);
    if (ak === 'upstairs' && atT < 0.2) lamp *= 0.05;
    if (st.lampOff) { lamp *= 0.08; bulbOn = 0; }
    const dw = st.dawn || 0; lamp = lamp * (1 - dw) + 1.9 * dw;
    a.lamp = lamp * 0.66 * (1 - dark); FX.amb = amb * (1 - dark * 0.85); FX.bolt = bolt;
    const mins = st.clock || 0, day = Math.max(dw, c01((mins - 285) / 75) * 0.8);
    mBulb.uniforms.uEmissive.value.copy(BULBC).multiplyScalar(bulbOn * (st.scare ? 0.5 : 1) * (1 - dark));
    { const LL = (0.2 + 1.5 * bulbOn * Math.min(1.3, lamp)) * (1 - dark) * (st.scare && lamp < 0.4 ? 1.6 : 1) + day * 0.5 + bolt * 1.5, open = 1 + 0.9 * c01(doorAng / 0.5); for (const m of LANDM) m[0].uniforms.uEmissive.value.setRGB(m[1] * LL * open, m[2] * LL * open, m[3] * LL * open + bolt * 0.04); }
    mWin.uniforms.uEmissive.value.copy(NIGHT).lerp(DAWNC, day).multiplyScalar(1 + bolt * 7);
    mLed.uniforms.uEmissive.value.setRGB(ak === 'intercom' && Math.floor(atT * 5) % 2 === 0 ? 3 : (ak === 'power' && bulbOn === 0 ? 0 : 0.05), ak === 'intercom' && Math.floor(atT * 5) % 2 === 0 ? 0.5 : 0.01, 0.01);
    // candele = vite, cappotti = persone salvate, lancette = ora
    for (let i = 0; i < 3; i++) {
      const c = candles[i], on = i < st.lives, hgt = on ? c.hgt : c.hgt * 0.45;
      let gut = 1; if (ak === 'candle' && i === Math.min(st.lives - 1, Math.floor(at.seed * 3))) gut = 0.12 + 0.88 * Math.abs(Math.cos(Math.min(1, atK * 1.15) * Math.PI));
      c.wax.scale.y = hgt; c.wax.position.y = 1.0125 + hgt / 2; c.wick.position.y = 1.0125 + hgt + 0.008; c.fl.visible = on; c.halo.position.y = on && gut > 0.4 ? 1.0125 + hgt + 0.04 : -60;
      if (on) { const f = (0.85 + 0.25 * Math.sin(t * (9 + i) + i * 2.1) + (hsh(Math.floor(t * 11) + i) > 0.85 ? 0.2 : 0)) * gut; c.fl.scale.set(0.024 * (0.5 + 0.5 * gut), 0.05 * f, 0.024); c.fl.position.y = 1.0125 + hgt + 0.018 + 0.025 * f; }
    }
    const cs = st.coats || [], cn = st.coatNew == null ? 9 : st.coatNew, sway = ak === 'coats' ? Math.sin(Math.min(1, atK) * Math.PI) : 0;
    for (let i = 0; i < COATN; i++) {
      const k = cs.length - COATN + i, cc = cs[k < 0 ? i : k], o = coats[i]; o.g.visible = i < cs.length;
      if (cc && o.hex !== cc) { o.hex = cc; const n = parseInt(cc.slice(1), 16); o.m.uniforms.uColor.value.setRGB(((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255); }
      let rz = o.g.userData.rz + Math.sin(t * 0.9 + i * 1.7) * 0.006 + sway * Math.sin(t * 3.1 + i * 0.8) * (0.1 + 0.05 * (i % 2));
      if (i === Math.min(cs.length, COATN) - 1 && cn < 3) rz += Math.exp(-cn * 1.6) * Math.sin(cn * 8) * 0.32;      // appena appeso: dondola
      o.g.rotation.z = rz;
    }
    { const m2 = ak === 'clock' ? at.m0 - Math.min(1, atT * 3) * 4 * (atK < 0.9 ? 1 : 0) + Math.sin(atT * 19) * 1.2 * (atK < 0.9 ? 1 : 0) : mins; minHand.rotation.z = -(m2 % 60) / 60 * Math.PI * 2; hourHand.rotation.z = -(m2 / 720) * Math.PI * 2; }
    // camera e matrici servono già ora per i punti di ancoraggio: stesso calcolo di world.update
    aim(a, 0);
    // ---- porta: maniglia, catenella, anta con inerzia ----
    const act = st.act, aT = act ? act.t : 9, apri = !!act && act.kind === 'apri';
    const wd = st.scn || st.rare ? SCN.wantDoor() : null, wantOpen = wd != null && !st.scare ? wd === 1 : st.doorOpen && !(apri && aT < 0.2), tgt = wantOpen ? 1.22 : 0;
    const kS = st.doorSlam ? 260 : wantOpen ? 60 : 90, cS = st.doorSlam ? 13 : wantOpen ? 9 : 15;
    doorVel += ((tgt - doorAng) * kS - doorVel * cS) * dt; doorAng += doorVel * dt;
    if (doorAng < 0) { doorAng = 0; if (doorVel < -0.8) out.ev.push('shut'); doorVel = -doorVel * 0.2; }
    if (doorAng > 1.36) { doorAng = 1.36; if (doorVel > 1.5) out.ev.push('bang'); doorVel = -doorVel * 0.35; }
    let lev = 0, rattle = 0;
    if (apri && aT < 0.5) lev = Math.sin(aT / 0.5 * Math.PI) * 0.75;
    if (ak === 'handle') { const n = Math.floor(atT * 1.3), ph = (atT * 1.3) % 1; if (ph < 0.4 && atK < 0.85) { lev = Math.sin(ph / 0.4 * Math.PI) * 0.8; rattle = (hsh(Math.floor(t * 18)) - 0.5) * 0.016; if (n !== prevTry) { prevTry = n; out.ev.push('handle'); } } } else prevTry = -1;
    if (st.doorShake) rattle += (hsh(Math.floor(t * 22) + 2) - 0.5) * 0.03 * st.doorShake;
    lever.rotation.z = lev; leaf.rotation.y = -doorAng + (doorAng < 0.02 ? rattle : 0);
    { const s1 = apri ? c01(aT / 0.14) : 0, s2 = doorAng > 0.03 ? 1 : apri && aT < 0.7 ? ease((aT - 0.14) / 0.22) : 0, ax = DW / 2 + 0.03;
      for (let i = 0; i < links.length; i++) { const lk = links[i], k = i / 8, sw = Math.sin(t * 7 + k) * 0.012 * k * (doorAng > 0.03 && doorAng < 1.1 ? 1 : 0.15);
        lk.o.position.set(lerp(lk.x - s1 * 0.05 * k, ax + sw, s2), lerp(lk.y, 1.2 - k * 0.15, s2), lerp(lk.z, -L + 0.082, s2)); } }
    // ---- assi: sollevata dal muro, appoggiata, inchiodata a colpi ----
    let flying = false;
    for (let i = 0; i < planks.length; i++) {
      const p = st.planks && st.planks[i], m = planks[i];
      if (!p || p.t < 0) { m.visible = false; continue; }
      m.visible = true; const tt = p.t * (p.h ? 1.7 : 1), k = ease(tt / 0.3), h = p.h || 1.25, arc = Math.sin(Math.min(1, tt / 0.42) * Math.PI), sgn = i % 2 ? -1 : 1;
      if (tt < 0.3) flying = true;
      let z = -L + 0.07 + arc * 0.3, rz = (Math.PI / 2 - 0.07) * (1 - k) + (sgn * 0.03 + (p.h ? 0 : 0.03)) * k;
      for (const ht of [0.42, 0.64, 0.86]) { const d = tt - ht; if (d >= 0 && d < 0.12) { z += 0.014 * (1 - d / 0.12); rz += sgn * 0.012 * (1 - d / 0.12); } }
      m.position.set(-0.615 * (1 - k), 0.62 + (h - 0.62) * k + arc * 0.1, z); m.rotation.z = rz;
    }
    bar.visible = !flying && !(st.planks && st.planks.length) && !hide.hall && !hide.bar;
    // ---- atmosfera: buca delle lettere, ombra sul pianerottolo ----
    { const open = ak === 'slot' ? sst(0, 0.2, atK) * (1 - sst(0.82, 1, atK)) : 0;
      flap.rotation.x = -1.45 * Math.max(open, hide.flap); slotEyes.visible = open > 0.6 && at.seed < 0.5; slotFingers.visible = open > 0.45 && at.seed >= 0.5;
      if (slotEyes.visible) { slotEyes.position.x = cx + Math.sin(atT * 2.2) * 0.03; slotEyes.scale.y = ((atT * 0.9) % 1) < 0.06 ? 0.1 : 1; }
      if (slotFingers.visible) slotFingers.children.forEach((f, i) => { f.rotation.x = 0.5 + Math.sin(atT * 5 + i * 1.3) * 0.25; }); }
    if (ak === 'shadow' || ak === 'upstairs') {
      if (!ghost) { const n0 = world.mats.length; ghost = world.buildFigure({ clothing: 'coat', hair: 'long', height: 1.84, build: 'slim', age: 'adult', shadow: false, seed: 3.3, pose: 'stand', anomalies: {} }); for (const m of world.mats.splice(n0)) { m.uniforms.uColor.value.setRGB(0.05, 0.055, 0.055); m.uniforms.uEmissive.value.setRGB(0.012, 0.014, 0.016); } ghost.opts.onEvent = (n) => { if (n === 'step') out.ev.push('step'); }; world.setTex('px'); root.add(ghost.group); }
      if (ak === 'upstairs') {        // qualcuno sale all'ultimo piano, di spalle
        const g = ghost.group; if (at.g !== ghost) { at.g = ghost; at.gx = 0.7; ghost.setMotion('walkOld', { speed: 1, fade: 0 }); }
        at.gx += ghost.motionSpeed('walkOld', 1) * 0.8 * dt; g.visible = atT > 0.12 && at.gx < NST * RUN + 0.2; g.position.set((SXM + SX1) / 2 - 0.06, Math.min(NST, at.gx / RUN + 0.5) * RISE, ZS - at.gx); g.rotation.y = Math.PI; ghost.update({ time: t });
      } else {
      const d = at.seed < 0.5 ? 1 : -1, sp = ghost.motionSpeed('walkOld', 1.05), g = ghost.group; if (at.g !== ghost) { at.g = ghost; at.gx = -1.3 * d; ghost.setMotion('walkOld', { speed: 1.05, fade: 0 }); }
      at.gx += d * sp * dt; g.visible = true; g.position.set(at.gx, 0, -L - 0.62); g.rotation.y = d * Math.PI / 2; ghost.update({ time: t });
      }
    } else if (ghost) ghost.group.visible = false;
    landLow.visible = (doorAng > 0.01 || hide.low) && !hide.noLow;
    // lanterna che reagisce ai colpi
    { const sh = st.shake || 0; if (sh > prevShake + 0.05) FX.sv += (sh - prevShake) * 1.4 * (hsh(t) > 0.5 ? 1 : -1); prevShake = sh;
      FX.sv += (-FX.swing * 34 - FX.sv * 2.2) * dt; FX.swing = Math.max(-0.5, Math.min(0.5, FX.swing + FX.sv * dt)); }
    for (const h of slapHands) h.g.visible = false;
    mCrack.uniforms.uOpacity.value = c01(st.crack || 0); crack.position.y = (st.crack || 0) > 0.02 ? (GY0 + GY1) / 2 : -60;
    out.zones = null; out.inside = null; fog.position.set(0, -50, 0);   // (la libreria riaccende .visible a ogni frame)

    // ---- visitatore ----
    const v = st.visitor && !st.visitor.hidden ? st.visitor : null;
    if (SX && v && !SX.free) {           // ---- scenario: la messa in scena è di scenari.js; da t0 in poi lo scatto è quello della libreria ----
      const e0 = people.get(v), e = e0 && e0.seen ? e0 : entry(v), ts = SX.ts; if (st.scare && ts >= SX.t0) { const mo = monsterOf(v, e); if (e.cur) e.cur.fig.group.visible = false; if (mo) lungeAt(mo, st, ts, v.t, v.scn === 'ritorno' && !v.mimic ? -L + 0.62 : -L - 0.14); }
      if (SX.head) out.zones = { head: SX.head, hand: SX.head, mouth: SX.head, shadow: SX.head };
    } else if (v && !(v.scn && !SX)) {
      const e = entry(v), ts = st.scareT || 0, HT = st.scareHit || MON.REVEAL, kind = st.scareKind || 'rush';
      const x = pickVariant(v, e, v.tellOn, false), f = x.fig, g = f.group, k0 = f.opts.height / 1.76;
      const tell = v.mimic && v.tellOn ? v.tell : '', lv = v.leave, mo = (st.scare || v.boss) ? monsterOf(v, e) : null;
      const arriving = v.arr != null, entering = v.walkIn != null; let tm = v.t, name = null;
      if (e.d == null) { e.d = ['walkOld', 'limp', 'walkHunched'].includes(gaitOf(x, v)) ? LEN[0] * 0.2 : LEN[0] * 0.06; e.yaw = 0; e.big = 0; if (!arriving) e.d = PTOT; }
      // ---- passi: velocità del corpo = velocità del clip ----
      if (arriving && !v.boss) {
        const gait = gaitOf(x, v), r = PTOT - e.d, sp = speedOf(x, gait); x.floor = e.d < LEN[0] ? 'stair' : 'step';
        if (r > sp * 0.3) play(x, gait); else play(x, null, { fade: 0.35 });
        e.d = Math.min(PTOT, e.d + Math.min(sp, r / 0.22 + 0.02) * dt); if (r < 0.02) v.arrived = true;
        name = gait;
      } else if (lv) {
        if (e.lt == null) { e.lt = v.t; e.dir = e.seed > 0.5 ? 1 : -1; } const lt = v.t - e.lt;
        if (lv.kind === 'walk') {          // sussulto, si volta, se ne va giù per le scale
          const gait = v.gait === 'walk' && x.fig.opts.age !== 'old' ? 'walkHurry' : gaitOf(x, v); x.floor = e.d < LEN[0] ? 'stair' : 'step';
          if (lt < 0.95) play(x, 'startle', { fade: 0.08 });
          else if (lt < 1.65) { play(x, e.dir > 0 ? 'turnL' : 'turnR', { speed: 2, fade: 0.2 }); e.yaw += e.dir * Math.abs(f.motionTurn('turnL', 2)) * dt; }
          else { play(x, gait, { fade: 0.25 }); e.yaw += e.dir * Math.min(5 * dt, Math.max(0, Math.PI - Math.abs(e.yaw))); e.d -= speedOf(x, gait) * dt * c01((lt - 1.65) / 0.3); if (e.d < LEN[0] * 0.14) v.gone = true; }
        } else if (lv.kind === 'back') {   // arretra senza voltarsi, con gli occhi addosso
          x.floor = 'step'; if (lt < 0.8) play(x, null, { fade: 0.2 }); else { play(x, 'stepBack', { loop: true }); e.d -= Math.abs(speedOf(x, 'stepBack')) * dt * c01((lt - 0.8) / 0.3); }
        } else tm = lv.t0;                 // immobile: nemmeno respira
      } else if (entering) {
        x.floor = 'stepIn'; const inT = e.it = (e.it || 0) + dt;
        if (inT < 0.12) play(x, null, { fade: 0.15 }); else play(x, gaitOf(x, v) === 'walkOld' ? 'walkOld' : 'walk', { fade: 0.25, again: false });
      } else if (st.scare) { if (!e.sc) { e.sc = 1; play(x, kind === 'glass' ? 'peekGlass' : null, { fade: 0.5 }); } if (kind === 'morph') tm = e.stT = e.stT == null ? v.t : e.stT + dt * 0.15; }
      else if (!v.boss) name = gesture(v, e, x, st, tell);
      f.lookAt(entering || (lv && lv.kind === 'walk') || (!v.mimic && name === 'look') ? null : tmpW.set(CAMP.x, CAMP.y, arriving ? -L : 0).clone());
      if (!(mo && (v.boss || (st.scare && ts >= HT && !e.morphing)))) animate(x, e, tm);      // figure nascoste: niente skinning
      const reach = ((REACH[name] || 0.2) + 0.03) * k0 * BIG, wantBack = arriving ? 0.24 : x.fixed ? 0.3 : Math.max(0.2, reach);
      e.back = e.back == null ? 0.24 : e.back + (wantBack - e.back) * Math.min(1, dt * (wantBack > e.back ? 9 : 1.8));
      // vicino al vetro la persona è un po' più grande; appena la porta si apre torna alla misura vera, coi piedi per terra
      const wantBig = st.scare && kind === 'glass' ? 1 : doorAng > 0.01 || apri || entering ? 0 : arriving ? pathAt(e.d, P3).last : lv && lv.kind === 'walk' ? c01(pathAt(e.d, P3).last) : lv && lv.kind === 'back' ? pathAt(e.d, P3).last : 1;
      e.big += (wantBig - e.big) * Math.min(1, dt * 9);
      const DZ = -L - 0.1 - e.back;
      g.rotation.set(0, e.yaw, 0); g.visible = true; e.shadow.visible = false; g.scale.setScalar(k0 * lerp(1, BIG, e.big));
      const onPath = () => { const info = pathAt(e.d, P3); g.position.copy(P3); g.position.z = lerp(P3.z, DZ, info.last); g.position.y -= SINK * e.big; return info; };
      if (st.scare && mo) {                 // ---- la vera forma: cinque coreografie ----
        const mg = place(mo), t0 = HT - st.scareAtt, DOORZ = -L - 0.14, has = (k) => mo.m.states.includes(k); g.visible = false;
        if (kind === 'glass') {             // il vetro si crepa, la porta cede di schianto: il mostro è già a metà del colpo
          if (ts >= HT - 0.14) lungeAt(mo, st, ts, v.t, DOORZ); else { g.visible = true; onPath(); g.position.z = Math.max(g.position.z, -L - 0.42); clearDoor(x, g, e, dt); }
        } else if (kind === 'morph') {      // sta troppo fermo; la testa si piega oltre il limite; la mandibola cede; gli arti si allungano a scatti
          if (ts < t0) { g.visible = true; onPath(); g.position.z -= 0.12; g.position.x += x.kind === 'tilt' ? 0.16 : 0.05; deform(x, ts, t0); } else lungeAt(mo, st, ts, v.t, DOORZ);
        } else if (kind === 'inside') {     // la soglia era vuota, la porta si è richiusa... è già dentro
          if (ts < 0.24) { g.visible = true; onPath(); } else if (ts >= t0) lungeAt(mo, st, ts, v.t, -L + 0.62);
        } else if (kind === 'empty') {      // apri: nessuno. Poi si affaccia dallo stipite, sparisce, ed è qui
          if (ts < 0.24) { g.visible = true; onPath(); } else if (ts >= t0) lungeAt(mo, st, ts, v.t, DOORZ);
          else if (ts > t0 - 1.35 && has('peek')) { mg.scale.setScalar(1); mg.rotation.set(0, 0, 0); mg.position.set(0, 0, DOORZ); showMonster(mo, 'peek', v.t); }
        } else if (!st.scareShut && ts < 0.24) { g.visible = true; onPath(); }
        else if (ts >= t0) lungeAt(mo, st, ts, v.t, DOORZ);      // 'rush'
        else { mg.scale.setScalar(1); mg.rotation.set(0, 0, 0); mg.position.set(0, 0, DOORZ); showMonster(mo, 'reveal', v.t); }
      } else if (mo && v.boss) {   // ---- il boss: preme sul vetro, batte le mani, cerca uno spiraglio; quando si scopre si tira indietro ----
        const mg = walkFree(mo), slip = v.tellOn && !st.bossCalm; g.visible = false;
        e.slipK = (e.slipK || 0) + ((slip ? 1 : 0) - (e.slipK || 0)) * Math.min(1, dt * 11); const sk = e.slipK, press = 1 - sk;
        const arr = arriving ? 0 : 1, sx = Math.sin(v.t * 1.25) * 0.17 + Math.sin(v.t * 2.9) * 0.05, hasWalk = mo.m.states && mo.m.states.includes('walk');
        if (arriving) { const sp = 1.15; e.d = Math.min(PTOT, e.d + Math.min(sp, (PTOT - e.d) / 0.2 + 0.02) * dt); if (PTOT - e.d < 0.02) v.arrived = true;
          const info = pathAt(e.d, P3), n = Math.floor(e.d / 0.55); if (n !== stepN) { stepN = n; out.ev.push(info.seg === 0 ? 'stair' : 'step'); }
          mg.scale.setScalar(lerp(1, BIG, info.last)); mg.position.copy(P3); mg.position.y -= SINK * info.last; mg.rotation.set(0, info.yaw * 0.5, hasWalk ? 0 : Math.sin(e.d / 0.55 * Math.PI) * 0.05); }
        else { mg.scale.setScalar(BIG * (1 + sk * 0.06)); mg.position.set(sx * press, -SINK + sk * 0.1 + Math.abs(Math.sin(v.t * 2.2)) * 0.02 * press, -L - 0.3 - sk * 0.42); mg.rotation.set(-sk * 0.16, sx * 0.5 * press, Math.sin(v.t * 0.83) * 0.09 * press); }
        showMonster(mo, slip ? 'reveal' : arriving && hasWalk ? 'walk' : 'idle', v.t);
        mg.position.y += (mo.m.id === 'tre' ? 0.34 : 0.16) * (arriving ? pathAt(e.d, tmpW).last : 1 - sk);      // creature basse: la testa deve stare nel vetro
        fitBehind(mo, mg, e);
        bossShow = slip;
        if (arr >= 1 && !st.bossCalm) for (let i = 0; i < 2; i++) {      // mani che sbattono sul vetro, a turno
          const h = slapHands[i], per = 1.1, ph = ((v.t + i * per / 2) % per), n = Math.floor((v.t + i * per / 2) / per);
          if (h.n !== n) { h.n = n; h.x = h.sx * (0.12 + hsh(n * 3.1 + i) * 0.2); h.y = 1.2 + hsh(n * 5.7 + i) * 0.5; h.rz = -h.sx * (0.1 + hsh(n * 1.3) * 0.5); h.hit = false; }
          if (sk > 0.3 || ph > 0.62) continue;
          const kk = ph < 0.09 ? ph / 0.09 : ph > 0.5 ? 1 - (ph - 0.5) / 0.12 : 1;
          if (ph >= 0.09 && !h.hit) { h.hit = true; out.ev.push('hand'); }
          h.g.visible = true; h.g.position.set(h.x, h.y, -L - 0.03 - (1 - kk) * 0.3); h.g.rotation.set(0.1 * (1 - kk), Math.PI, h.rz); h.g.scale.setScalar(1.25);
        }
        out.zones = { head: proj(tmpW.set(0, 1.5, -L - 0.3).clone(), 0.3), hand: null, mouth: null, shadow: null };
      } else if (st.scare) {        // (senza libreria dei mostri) il mimic ti arriva addosso
        const k = ease(st.scare);
        g.scale.setScalar(k0); g.position.set(0, 0, 0);
        const hy = anchor(x, 'head').y;
        g.position.set((Math.random() - 0.5) * 0.015, CAMY - hy - 0.025 + (Math.random() - 0.5) * 0.015, -1.5 + k * 1.08);
      } else if (entering) {           // accolto: varca la soglia, piega verso destra ed esce di lato
        if (e.px == null) { e.px = DX; e.pz = DZ; }
        const sp = x.motion ? speedOf(x, x.motion) * c01((e.it - 0.12) / 0.3) : 0; e.yaw += ((e.pz > -L + 0.3 ? 1.05 : 0.06) - e.yaw) * Math.min(1, dt * 3.2);
        e.px += Math.sin(e.yaw) * sp * dt; e.pz += Math.cos(e.yaw) * sp * dt;
        g.rotation.y = e.yaw; g.position.set(e.px, -SINK * e.big, e.pz); g.visible = e.px < 1.15 && e.pz < -0.5;
      } else if (arriving) { const info = onPath(); e.yaw += (info.yaw * (1 - info.last) - e.yaw) * Math.min(1, dt * 5); g.rotation.y = e.yaw; if (info.last > 0) clearDoor(x, g, e, dt); }
      else if (lv) {                   // se ne va: l'umano scende le scale; il mimic no
        const k = lv.k; onPath(); if (lv.kind === 'walk' && v.t - e.lt < 1.1) clearDoor(x, g, e, dt); else if (e.over) { e.over = Math.max(0, e.over - dt * 0.5); g.position.z -= e.over; }
        if (lv.kind === 'drop') { const q = c01((k - 0.5) / 0.1); g.position.y -= q * q * 2.2; g.rotation.z = q * 0.25; g.visible = q < 1; }
        else if (lv.kind === 'still') g.visible = k < 0.8;         // resta immobile... poi la luce salta e non c'è più
        else if (lv.kind === 'back') g.visible = k < 0.9;
      } else {                         // alla porta
        onPath(); clearDoor(x, g, e, dt);
        e.shadow.visible = tell !== 'noshadow'; e.shadow.userData.wrong.visible = tell === 'shadow';
        castShadow(e, x, mShadowOut);
        e.shadow.position.set(g.position.x - 0.42, -0.42, ZS + 0.09); e.shadow.scale.setScalar(e.shadow.userData.k * 1.36);
        if (tell !== 'breath') {      // il fiato appanna il vetro
          const mp = anchor(x, 'mouth'), p = 0.5 + 0.5 * Math.sin(v.t * 2.4 + e.seed), cz = -L + 0.03, kx = (cz - camera.position.z) / (mp.z - camera.position.z);
          fog.position.set(camera.position.x + (mp.x - camera.position.x) * kx, camera.position.y + (mp.y - 0.075 - camera.position.y) * kx, cz);
          const s = 0.11 + p * 0.09; fog.scale.set(s * 1.35, s * 0.9, 1); mFog.uniforms.uOpacity.value = (0.12 + p * 0.26) * (0.45 + 0.55 * l);
        }
        out.zones = { head: proj(anchor(x, 'head'), 0.25), hand: proj(anchor(x, 'hand'), 0.2), mouth: proj(anchor(x, 'mouth').add(tmpV.set(-0.13, -0.06, 0.2)), 0.2), shadow: proj(tmpW.set(e.shadow.position.x, 1.62, ZS + 0.09).clone(), 0.42) };
      }
    }
    // il mimic nascosto, fermo nel posto sbagliato (solo per un attimo)
    if (st.lurker && !st.inside) {
      const m = st.lurker, e = entry(m), x = pickVariant(m, e, false, false), g = x.fig.group, k0 = x.fig.opts.height / 1.76;
      if (!e.lk || st.atmo.t < 0.2) { e.lk = 1; e.lx = -1.25; e.lyaw = 1.5; } const go = e.lx < -0.62; x.floor = 'stepIn';      // arriva coi suoi passi, si ferma, ti guarda
      play(x, go ? 'walkOld' : null, { fade: 0.35, speed: 1 }); if (go) e.lx += x.fig.motionSpeed('walkOld', 1) * dt; else e.lyaw += (0.3 - e.lyaw) * Math.min(1, dt * 3);
      x.fig.lookAt(CAMP); animate(x, e, t); g.scale.setScalar(k0); g.rotation.set(0, e.lyaw, 0); g.position.set(e.lx, 0, -2.05); e.shadow.visible = false;
    }
    // sospetto dentro casa (controllo nel rifugio)
    const ins = st.inside;
    // chi è già stato guardato esce a sinistra mentre il prossimo entra da destra
    const sideWalk = (p, e, x, dir, from) => {           // dir 0 = entra da destra fino al centro, 1 = esce a sinistra
      const f = x.fig, sp = speedOf(x, 'walkHurry'); if (e.sx == null) { e.sx = from; e.yaw = dir ? 0 : -1.45; } x.floor = 'stepIn';
      if (dir) { play(x, 'walkHurry', { fade: 0.2 }); e.yaw += (-1.5 - e.yaw) * Math.min(1, dt * 7); e.sx += Math.sin(e.yaw) * sp * dt; }
      else if (e.sx > 0.3) { play(x, 'walkHurry'); e.sx -= sp * dt; }
      else { play(x, null, { fade: 0.35 }); e.yaw += (0 - e.yaw) * Math.min(1, dt * 8); e.sx += (0 - e.sx) * Math.min(1, dt * 6); }
      f.lookAt(dir || e.sx > 0.3 ? null : CAMP); animate(x, e, p.t); f.group.scale.setScalar(f.opts.height / 1.76); f.group.rotation.set(0, e.yaw, 0); f.group.position.set(e.sx, 0, -1.62 - (dir ? 0.25 : 0));
    };
    const pv = st.insidePrev;
    if (pv && pv !== ins) { const e = entry(pv), x = pickVariant(pv, e, false, false); e.shadow.visible = false; if ((e.sx || 0) > -1.1) sideWalk(pv, e, x, 1, 0); else x.fig.group.visible = false; }
    if (ins) {
      const e = entry(ins), out1 = ins.appear != null && ins.appear < 0, x = pickVariant(ins, e, ins.tellOn, false), g = x.fig.group, k0 = x.fig.opts.height / 1.76;
      sideWalk(ins, e, x, out1 && !ins.reveal ? 1 : 0, 0.95); const ap = ins.reveal ? c01(1 + (ins.appear || 0)) : Math.abs(e.sx) < 0.08 && !out1 ? 1 : 0;
      const mo = ins.reveal ? monsterOf(ins, e) : null;
      if (mo) {              // scoperto: mostra la vera forma, poi se ne va coi suoi passi
        const mg = walkFree(mo), gt = MON.lib.MONSTERS[mo.m.id].gait, q = ins.appear < -0.01 && e.mx != null ? 1 : 0; g.visible = false; mg.scale.setScalar(1);
        if (!q) { e.mx = 0; e.my = 0; } else { e.my += (1.35 - e.my) * Math.min(1, dt * 5); e.mx += Math.sin(e.my) * Math.max(1.5, gt.runSpeed) * dt; }
        mg.rotation.set(0, e.my, 0); mg.position.set(e.mx, 0, -1.72); if (e.mx < 1.9) showMonster(mo, q ? 'run' : 'reveal', ins.t); else mg.visible = false;
      }
      const tell = ins.mimic && ins.tellOn ? ins.tell : '';
      e.shadow.visible = tell !== 'noshadow' && ap > 0.9; e.shadow.userData.wrong.visible = tell === 'shadow';
      castShadow(e, x, mShadowIn);
      e.shadow.position.set(g.position.x - 0.62, 0.0, -L + 0.085); e.shadow.scale.setScalar(e.shadow.userData.k * 1.12);
      if (tell !== 'breath' && ap === 1 && !mo) {      // nuvolette di fiato nell'aria fredda
        const mp = anchor(x, 'mouth'), p = (ins.t * 0.55 + e.seed) % 1;
        if (p < 0.7) { const q = p / 0.7; fog.position.set(mp.x - 0.05 - q * 0.06, mp.y - 0.03 + q * 0.1, mp.z + 0.06 + q * 0.12); const s = 0.07 + q * 0.13; fog.scale.set(s, s, 1); mFog.uniforms.uOpacity.value = 0.8 * (1 - q); }
      }
      out.inside = { head: proj(anchor(x, 'head'), 0.23), hand: proj(anchor(x, 'hand'), 0.19), mouth: proj(anchor(x, 'mouth').add(tmpV.set(-0.05, 0.02, 0.1)), 0.2), shadow: proj(tmpW.set(e.shadow.position.x - 0.05, 1.55, -L + 0.085).clone(), 0.34) };
    }
    for (const [k, e] of people) if (!e.seen) { for (const n in e.vars) { e.vars[n].fig.dispose(); for (const m of e.vars[n].mats) m.dispose(); } if (e.mon) { e.mon.m.group.visible = false; e.mon.state = null; } root.remove(e.shadow); people.delete(k); }
    { let n = 0; for (const q of grounds) q.position.y = -60; for (const h of chars.children) { const mon = h.userData.mon, o = mon && h.position.z === 0 ? mon : h; if ((mon || h).visible && n < 2 && Math.abs(o.position.y) < 0.02) { const q = grounds[n++]; const b = mon && h.userData.rig.bodies[0], w = b && b.Pw && b.Pw[0]; q.position.set(o.position.x + (w && o === h ? w.x : 0), 0.006 + n * 0.002, o.position.z + (w && o === h ? w.z : 0)); } } }
    leaf.updateWorldMatrix(true, true);
    out.handle = proj(handle, 0.3); out.bar = proj(tmpW.set(-0.62, 0.9, -L + 0.1).clone(), 0.3);
    out.name = ins && out.inside ? [out.inside.head[0], Math.min(RH - 60, out.inside.head[1] + out.inside.head[2] * 3.6)] : proj(tmpW.set(0, GY0 - 0.075, -L + 0.03).clone(), 0);
    out.souls = proj(tmpW.set(-0.7, 1.83, -L + 0.03).clone(), 0);
    { const p0 = proj(tmpW.set(-GW / 2, GY1, -L).clone(), 0), p1 = proj(tmpW.set(GW / 2, GY0, -L).clone(), 0); out.glass = [p0[0], p0[1], p1[0] - p0[0], p1[1] - p0[1]]; }

    out.plain = hide.hall; if (SX) { out.name = [RW / 2, RH * 0.655]; out.handle = [RW * 0.84, RH * 0.55, 60]; out.bar = [RW * 0.16, RH * 0.55, 60]; }
    VScene.rig.draw(a, t);
    if (MON.lib && st.visitor && st.visitor.form && !cast.has(st.visitor.form.id) && !st.scare) { getMonster(st.visitor.form.id, MOB); Q.busy = 3; }      // mai durante lo spavento: si costruisce mentre è ancora sulle scale
    if (MOB) {
      if (MON.lib && st.prep && !cast.has(st.prep)) { getMonster(st.prep, true); Q.busy = 3; }
      for (const mo of cast.values()) if (mo.jobs && !st.scare) { paintSlice(mo, 5); break; }
      if (st.quiet && MON.lib && cast.size < 3 && t > 0.6 && t - (render.pb || 0) > 1.2 && ![...cast.values()].some((q) => q.jobs)) { render.pb = t; const id = ['mani', 'tre', 'torto'].find((k) => !cast.has(k)); if (id) { getMonster(id, true); Q.busy = 3; } }
    } else if (st.quiet && MON.lib && t - (render.pb || 0) > 0.12) { render.pb = t; if (prebuild()) { frames = 0; fpsT0 = fpsMark = performance.now(); slow = 0; } }
    frames++; const now = performance.now();
    if (now - fpsT0 >= 1000) { fps = frames * 1000 / (now - fpsT0); frames = 0; fpsT0 = now; }
    out.fps = fps;
    if (MOB) autoQ(now, st);
    else if (fps > 0 && now - fpsMark >= 1000) {       // qualità automatica
      fpsMark = now; slow = fps < 24 ? slow + 1 : 0;
      if (!LOW && LOWQ === null && slow >= 4) { try { localStorage.setItem(LOWKEY, '1'); } catch (e) { slow = -1e9; } if (st.title && slow > 0) location.reload(); }
    }
    return out;
  }

  window.VScene = { pickMonster, get cast() { return cast.size; }, dbg: { land, world, people, chars }, monsterId(v) { return v.look.monster || null; }, get monsters() { return !!MON.lib; }, get monsterIds() { return MON.lib ? Object.keys(MON.lib.MONSTERS) : []; }, low: LOW, monsterReveal: MON.REVEAL, render, get RW() { return RW; }, get RH() { return RH; }, setView: MOB ? setView : null, get lost() { return glLost; }, quality: Q, pipe, rig: { draw }, get fps() { return fps; }, info: () => pipe.renderer.info.render };
}
