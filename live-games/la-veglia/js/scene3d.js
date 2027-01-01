// La Veglia — scena 3D nello stile "PSX ibrido" (stile 8 di style-lab, copiato in ../lab senza modifiche).
// Da lab/ arrivano: pipeline di render + post (nebbia, grana, bloom, 15 bit con retino, contorno solo sui
// personaggi), materiali, texture in pixel art e il costruttore di persone world.buildFigure().
// Qui c'è solo ciò che è specifico del gioco: l'ingresso dell'appartamento, la porta, il pianerottolo,
// il legame con lo stato di gioco e i dettagli sbagliati che la libreria non ha (collo lungo, occhi, ombra...).
// game.js chiama VScene.render(stato) a ogni frame e riceve i punti proiettati per l'interfaccia 2D.
import * as THREE from '../lab/vendor/three.module.js';
import { createPipeline } from '../lab/src/pipeline.js';
import { idle } from '../lab/src/layout.js';
import { canvasTexture } from '../lab/src/textures.js';
import { HUMAN_BASE } from '../lab/src/human-base.js';

// ?low=1: 360x640 per computer lenti; ?low=0: sempre 480x854. Senza parametro decide il gioco: se sulla schermata
// iniziale gli fps restano sotto 24 lo ricorda (localStorage) e riparte a 360x640.
const QSP = new URLSearchParams(location.search), LOWQ = QSP.get('low'), LOWKEY = 'laVeglia.low';
let lowStored = null; try { lowStored = localStorage.getItem(LOWKEY); } catch (e) { /* ignora */ }
const LOW = LOWQ === '1' || (LOWQ !== '0' && lowStored === '1');
const RW = LOW ? 360 : 480, RH = LOW ? 640 : 854;          // lato PS2 dell'ibrido: più risoluzione, grana più fine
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
  const QS = RW / 480, FULL_H = 1140 * QS, F = 741 * QS, PPY = 287 * QS;          // F = focale in pixel -> 285 px per metro sulla porta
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
  const ident = (a, b) => [a, b];
  const landLow = new THREE.Group(); land.add(landLow);
  const mLFloor = M('ceiling', col(0.5, 0.52, 0.5)), mNDoor = M('wood', col(0.62, 0.5, 0.4));
  const LANDM = [[mPlaster, 0.2, 0.2, 0.15], [mDado, 0.07, 0.1, 0.08], [mStep, 0.13, 0.13, 0.11], [mRail, 0.1, 0.07, 0.04], [mLFloor, 0.12, 0.12, 0.1], [mNDoor, 0.12, 0.09, 0.06]];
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
  box(land, mt.lampBase, -0.09, 2.08, ZS + 0.03, 0.09, 0.05, 0.06); const bulb = new THREE.Mesh(SPH, mBulb); bulb.position.set(-0.09, 2.0, ZS + 0.07); bulb.scale.set(0.12, 0.13, 0.1); land.add(bulb);
  // vano scale: pareti, rampe, corrimano, muro in fondo con la finestra
  rect(land, mPlaster, 'xl', SX0, -ZS, -ZF, -NST * RISE - 0.2, RHGT + 0.05, ident); rect(land, mPlaster, 'xr', SX1, -ZS, -ZF, -NST * RISE - 0.2, RHGT + 0.05, ident);
  for (let i = 0; i < NST; i++) {
    const zc = ZS - (i + 0.5) * RUN;
    box(landLow, mStep, (SX0 + SXM) / 2, -(i + 1) * RISE - 0.4, zc, SXM - SX0, 0.8 + RISE, RUN);             // scende
    box(land, mStep, (SXM + SX1) / 2, (i + 1) * RISE - 0.4, zc, SX1 - SXM, 0.8 + RISE, RUN);              // sale
  }
  box(landLow, mStep, (SX0 + SXM) / 2, -NST * RISE - 0.1, ZF + 0.45, SXM - SX0, 0.2, 0.9);                    // pianerottolo di sotto
  { const len = Math.hypot(NST * RUN, NST * RISE), ang = Math.atan2(NST * RISE, NST * RUN);
    const r1 = box(land, mRail, SXM, 0.92 - NST * RISE / 2, ZS - NST * RUN / 2, 0.05, 0.05, len); r1.rotation.x = -ang;
    const r2 = box(land, mRail, SXM, 0.92 + NST * RISE / 2, ZS - NST * RUN / 2, 0.05, 0.05, len); r2.rotation.x = ang;
    const w1 = box(land, mDado, SXM, 0.42 - NST * RISE / 2, ZS - NST * RUN / 2, 0.03, 0.95, len); w1.rotation.x = -ang;
    box(land, mRail, SXM, 0.5, ZS + 0.03, 0.075, 1.0, 0.075); box(land, mRail, SXM, 1.02, ZS + 0.03, 0.1, 0.04, 0.1); }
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
  function pathAt(k, end, outV) {      // k 0..1 lungo PATH + punto finale davanti alla porta
    const pts = PATH.concat([end]); let tot = 0; const len = [];
    for (let i = 0; i < pts.length - 1; i++) { const d = Math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1], pts[i + 1][2] - pts[i][2]); len.push(d); tot += d; }
    let d = Math.max(0, Math.min(1, k)) * tot, i = 0; while (i < len.length - 1 && d > len[i]) { d -= len[i]; i++; }
    const f = Math.min(1, d / len[i]), a = pts[i], b = pts[i + 1];
    outV.set(a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f);
    return { yaw: Math.atan2(b[0] - a[0], b[2] - a[2]), seg: i, f, last: i === len.length - 1 ? f : 0, tot };
  }
  const LAMP = new THREE.Vector3(-0.15, 2.45, -L - 0.1);

  // ombra che attraversa il pianerottolo; mani che sbattono sul vetro (boss)
  const mDark = M('white', 0x000000, { emissive: col(0.012, 0.014, 0.016), fog: 0 });
  const ghost = new THREE.Group(); ghost.visible = false; root.add(ghost);
  { const h = new THREE.Mesh(SPH, mDark); h.position.y = 1.66; h.scale.set(0.2, 0.25, 0.2); ghost.add(h); box(ghost, mDark, 0, 1.47, 0, 0.09, 0.1, 0.09);
    const sh = new THREE.Mesh(SPH, mDark); sh.position.y = 1.32; sh.scale.set(0.5, 0.3, 0.24); ghost.add(sh); box(ghost, mDark, 0, 0.75, 0, 0.42, 1.2, 0.2); }
  const mPale = M('white', col(0.66, 0.64, 0.58), { emissive: col(0.1, 0.1, 0.09) });
  const slapHands = [];
  for (const sx of [-1, 1]) {
    const h = new THREE.Group(); box(h, mPale, 0, 0, 0, 0.1, 0.11, 0.02);
    for (let i = 0; i < 4; i++) { const f = box(h, mPale, (i - 1.5) * 0.027, 0.125 + (i === 1 || i === 2 ? 0.012 : 0), 0, 0.02, 0.15, 0.016); f.rotation.z = -(i - 1.5) * 0.1; }
    const th = box(h, mPale, sx * 0.075, 0.02, 0, 0.022, 0.09, 0.016); th.rotation.z = -sx * 0.9;
    box(h, mPale, 0, -0.16, -0.03, 0.07, 0.22, 0.05);
    h.visible = false; root.add(h); slapHands.push({ g: h, sx, at: -9, x: 0, y: 0, rz: 0 });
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
  const mShadowOut = M('white', 0x000000, { emissive: col(0.035, 0.045, 0.04), fog: 0 }), mShadowIn = M('white', 0x000000, { emissive: col(0.012, 0.014, 0.016), fog: 0 });
  world.setTex('px');

  // ---------- persone ----------
  // persone comuni, tutte diverse: corporatura, età, capelli, barba, sciarpa, berretto, borsa, posa, ritmo dei gesti
  const CLOTHES = ['coat', 'cardigan', 'shirt', 'jacket', 'hoodie', 'coat', 'jacket'], HAIRS = [['bald', 'short'], ['short', 'fringe', 'sidepart'], ['long', 'long', 'fringe'], ['bun', 'sidepart']];
  const BUILDS = ['average', 'slim', 'heavy', 'average'], POSES = ['knock', 'lean', 'knock', 'shiver', 'lean', 'knock'];      // ('wave' esce dal vetro)
  const ANOM = { fingers: { fingers: 7 }, smile: { wideSmile: true }, tilt: { neckTilt: 0.62 }, breath: { noBreath: true }, third: { extraEye: true }, monster: { wideSmile: true, extraEye: true } };
  function optsOf(v, kind) {
    const Lk = v.look, sd = Lk.seed || 0, r = (i) => hsh(sd * 13.7 + i * 3.1), pk = (arr, i) => arr[Math.floor(r(i) * arr.length) % arr.length];
    const age = r(1) < 0.22 ? 'old' : r(1) < 0.45 ? 'young' : 'adult', hs = HAIRS[Lk.hair | 0] || HAIRS[1];
    let hgt = 1.72 + (Lk.h || 0) * 0.0044 + (age === 'old' ? -0.04 : 0) + (v.boss ? 0.04 : 0);
    if (kind === 'neck' || kind === 'arm') hgt = Math.min(hgt, 1.68);
    const eyeTell = kind === 'third' || kind === 'monster';
    let pose = pk(POSES, 7);
    if (kind === 'fingers') pose = 'lean';            // tutte e due le mani aperte contro il vetro
    return {
      clothing: Lk.hat === 1 ? 'hoodie' : pk(CLOTHES, 2), bag: Lk.bag ? 'shoulder' : (Lk.umbrella ? 'backpack' : null),
      height: hgt, skin: Lk.skin, hairColor: age === 'old' ? pk(['#9a968e', '#b4b0a6', '#6e6a64'], 3) : Lk.hairCol, clothColor: Lk.coat,
      hair: eyeTell && (Lk.hair | 0) === 2 ? 'long' : pk(hs, 4), build: pk(BUILDS, 5), age, beard: (Lk.hair | 0) < 2 && r(6) < 0.4 ? (r(6) < 0.2 ? 'beard' : 'stubble') : null,
      scarf: Lk.scarf || null, cap: !eyeTell && Lk.hat >= 2 ? Lk.hatCol : null, trouserColor: pk(['#2a2a33', '#33302a', '#1f2530', '#3a3f35'], 8), eyeColor: pk(['#3b2a1e', '#2a3a44', '#3a4030', '#1e1712'], 9),
      seed: sd + 0.37, pose, bust: (Lk.hair | 0) >= 2 ? 0.45 + r(10) * 0.5 : r(10) * 0.35, shadow: false, anomalies: Object.assign({}, ANOM[kind] || {})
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
    if (kind === 'smile' || kind === 'monster') {       // sorriso da orecchio a orecchio, in rilievo: denti chiusi, niente sangue
      const R = ms.headWidth * 0.5 + 0.004, g = new THREE.Group(); g.position.set(0, hy(ms.mouth) + 0.004, eyeZ + 0.018 - R); head.add(g);
      const mD = M('white', col(0.16, 0.05, 0.05), FO), mT = M('white', col(0.92, 0.89, 0.8), { ...FO, emissive: col(0.4, 0.38, 0.33) });
      for (let i = -3; i <= 3; i++) {
        const a = i * 0.3, y = Math.abs(i) * Math.abs(i) * 0.0045, seg = new THREE.Group();
        seg.position.set(Math.sin(a) * R, y, Math.cos(a) * R); seg.rotation.y = a; seg.rotation.z = -i * 0.16; g.add(seg);
        box(seg, mD, 0, 0, 0, 0.029, 0.028, 0.008); if (Math.abs(i) < 3) { box(seg, mT, -0.0065, 0, 0.004, 0.01, 0.019, 0.008); box(seg, mT, 0.0065, 0, 0.004, 0.01, 0.019, 0.008); }
      }
    }
    if (kind === 'third' || kind === 'monster') {       // sporge dalla fronte
      const g = new THREE.Group(); g.position.set(0, hy(ms.eyes) + 0.043, eyeZ + 0.016); g.rotation.x = -0.25; head.add(g);
      box(g, M('white', col(0.05, 0.04, 0.04), FO), 0, 0, 0, 0.06, 0.04, 0.012);
      box(g, M('white', col(0.9, 0.88, 0.8), { ...FO, emissive: col(0.5, 0.48, 0.42) }), 0, 0, 0.005, 0.048, 0.028, 0.012);
      box(g, M('white', col(0.03, 0.02, 0.02), FO), 0, 0, 0.01, 0.016, 0.028, 0.01);
      x.third = g;
    }
    if (kind === 'eyes' || kind === 'monster') {        // occhi gialli con pupilla a fessura: sbattono di lato, uno alla volta
      x.slits = [];
      for (const s of [-1, 1]) {
        const g = new THREE.Group(); g.position.set(s * eyeX, hy(ms.eyes), eyeZ + 0.014); g.rotation.y = s * 0.22; head.add(g);
        box(g, M('white', col(0.05, 0.04, 0.03), FO), 0, 0, 0, 0.04, 0.028, 0.008);
        box(g, M('white', col(0.95, 0.85, 0.3), { ...FO, emissive: col(0.75, 0.62, 0.15) }), 0, 0, 0.004, 0.032, 0.02, 0.008);
        box(g, M('white', col(0.02, 0.02, 0.02), FO), 0, 0, 0.008, 0.007, 0.02, 0.008);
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
      x.fixed = true; x.armDir = f; x.foreLen = ms.forearm;
    }
    world.setTex('px');
    x.mats = world.mats.splice(n0);          // i materiali della persona non restano nell'elenco globale
    fig.group.visible = false; root.add(fig.group);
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
      const W = _a.setFromMatrixPosition(P.arms.r.hand.matrix), d = x.armDir, L = x.foreLen, S = L * 1.15;
      const ex = W.x - d.x * L, ey = W.y - d.y * L, ez = W.z - d.z * L;
      for (let i = 0; i < n; i++) {
        const px = arr[i * 3] - ex, py = arr[i * 3 + 1] - ey, pz = arr[i * 3 + 2] - ez, tt = px * d.x + py * d.y + pz * d.z;
        if (tt < 0.02 || tt > L + 0.3) continue;
        const rx = px - d.x * tt, ry = py - d.y * tt, rz = pz - d.z * tt; if (rx * rx + ry * ry + rz * rz > 0.013) continue;
        const k = S * sst(0.02, L, tt); arr[i * 3] += d.x * k; arr[i * 3 + 1] += d.y * k; arr[i * 3 + 2] += d.z * k;
      }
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
  function buildShadow(hgt) {
    const g = new THREE.Group(), k = hgt / 1.72, SY = 1.4;
    const flat = (geo, x, y, w, h, rz, par) => { const o = new THREE.Mesh(geo, mShadowOut); o.position.set(x, y, 0); o.scale.set(w, h, 0.004); o.rotation.z = rz || 0; (par || g).add(o); return o; };
    flat(BOX, 0, SY - 0.42, 0.4, 0.84, 0); flat(SPH, 0, SY - 0.03, 0.47, 0.2, 0); flat(BOX, 0, SY + 0.05, 0.1, 0.14, 0);
    flat(SPH, 0, SY + 0.2, 0.22, 0.27, 0); flat(BOX, 0, (SY - 0.8) / 2, 0.3, SY - 0.8, 0); flat(BOX, 0.27, SY - 0.14, 0.09, 0.34, -0.5);
    const wrong = new THREE.Group(); g.add(wrong);
    for (const s of [-1, 1]) { flat(BOX, s * 0.095, SY + 0.41, 0.06, 0.3, -s * 0.38, wrong); flat(BOX, s * 0.18, SY + 0.56, 0.04, 0.18, -s * 0.9, wrong); }
    flat(BOX, -0.36, SY + 0.1, 0.075, 0.6, 0.75, wrong);
    for (let i = 0; i < 4; i++) flat(BOX, -0.58 - i * 0.03, SY + 0.4 + i * 0.01, 0.02, 0.2, 0.5 + i * 0.32, wrong);
    g.userData.wrong = wrong; g.userData.k = k; root.add(g); return g;
  }
  // ---------- mostri: adattatore per lab/src/monsters.js ----------
  // Alla porta il mimic resta una persona con un solo dettaglio sbagliato; la vera forma si vede quando entra
  // (reveal -> lunge), quando viene buttato fuori dal controllo, e sempre per il boss. Se la libreria manca o
  // è spenta (MON.on = false) resta lo spavento di prima. Per accenderla di default basta cambiare MON.on.
  const MON = { on: QSP.get('monsters') !== '0', lib: null, REVEAL: 0.95 };      // ?monsters=0 torna allo spavento semplice
  // il dettaglio sbagliato era un indizio vero: la forma finale gli somiglia
  const TRUE_FORM = { neck: ['stirato'], smile: ['bocca'], arm: ['mani', 'lungo'], fingers: ['mani', 'cucito'], noshadow: ['tremito', 'lenzuolo'], breath: ['senzavolto'],
    eyes: ['doppio', 'senzavolto'], third: ['cucito', 'doppio'], tilt: ['piegato'], shadow: ['lenzuolo', 'tremito', 'piegato', 'doppio'], boss: ['mani'] };
  // inquadratura dello scatto: dove finisce il mostro rispetto alla camera [x, y, z] perché la faccia (o la cosa peggiore) riempia lo schermo
  const FRAME = {};
  // chi nello scatto resta sulla soglia viene portato avanti dal gioco: [metri verso la camera, spostamento in altezza]
  const ADV = { mani: [1.5, -0.22], lenzuolo: [0.8, -0.1], tremito: [1.5, -0.5], senzavolto: [0.45, 0] };
  if (MON.on) import('../lab/src/monsters.js').then((m) => { MON.lib = m; }).catch((e) => console.warn('mostri non disponibili', e));
  function monsterOf(v, e) {
    if (!MON.lib) return null;
    if (!e.mon) {
      const all = MON.lib.MONSTERS, pool = (TRUE_FORM[v.boss ? 'boss' : v.tell] || []).filter((id) => all[id]);
      const ids = pool.length ? pool : Object.keys(all).filter((id) => all[id].posto === 'porta');
      let id = ids[Math.floor(hsh((v.look.seed || 0) * 3.3 + 1) * ids.length) % ids.length];
      if (v.look.monster && all[v.look.monster]) id = v.look.monster;
      const m = MON.lib.buildMonster(id, { M, T: world.T, noND: world.noND, mats: world.mats }, { shadow: false, seed: v.look.seed, door: { hw: DW / 2, h: DH, z: 0.14 }, room: { hw: HW, h: RHGT } });
      world.setTex('px');
      m.group.visible = false; root.add(m.group); e.mon = { m, state: null };
    }
    return e.mon;
  }
  function showMonster(mo, state, t, at) {
    if (mo.state !== state) { mo.state = state; mo.m.setState(state, at == null ? t : at); }
    mo.m.group.visible = true; mo.m.update({ time: t });
  }
  const people = new Map();
  function entry(v) {
    let e = people.get(v);
    if (!e) { e = { vars: {}, cur: null, shadow: buildShadow(optsOf(v, '').height), seed: v.look.seed || 0 }; people.set(v, e); }
    e.seen = true; if (e.mon) e.mon.m.group.visible = false; return e;
  }
  // trasformazione a vista: il collo si allunga, le braccia scendono
  function morph(x, k, t) {
    const P = x.fig.parts, pos = P.mesh.geometry.attributes.position, arr = pos.array, n = pos.count;
    const y0 = P.neck.matrix.elements[13] + 0.005, D = (x.kind === 'neck' ? 0.12 : 0.3) * k * (1 + 0.06 * Math.sin(t * 23)), ySh = y0 - 0.07, A = 0.6 * k;
    for (let i = 0; i < n; i++) {
      const y = arr[i * 3 + 1], ax = Math.abs(arr[i * 3]);
      if (y > y0) arr[i * 3 + 1] = y + D * sst(y0, y0 + 0.085, y);
      else if (ax > 0.19 && y < ySh) arr[i * 3 + 1] = ySh - (ySh - y) * (1 + A * sst(0.19, 0.26, ax));
    }
    for (const o of P.head.children) o.matrixWorldNeedsUpdate = true;
    P.head.matrix.elements[13] += D; P.head.matrixWorldNeedsUpdate = true; pos.needsUpdate = true;
  }
  // movimento: con la libreria nuova (setMotion) sono clip veri, altrimenti le pose base + passo procedurale
  const POSE_OF = { idle: 'stand', walk: 'stand', walkOld: 'stand', walkHurry: 'stand', limp: 'stand', look: 'lookback', shiver: 'shiver', checkWatch: 'stand', adjustBag: 'stand', peekGlass: 'lean', knock: 'knock', knockHard: 'knock', startle: 'lookback', stepBack: 'stand', wave: 'wave' };
  function motion(x, name) {
    const f = x.fig; if (x.fixed) return;
    if (f.setMotion) { if (x.motion !== name) { x.motion = name; try { f.setMotion(name, { fade: 0.25, loop: !/startle|stepBack|turn/.test(name) }); } catch (e) { const p = POSE_OF[name] || 'stand'; if (f.opts.pose !== p) f.setPose(p); } } }
    else { const p = POSE_OF[name] || 'stand'; if (f.opts.pose !== p) f.setPose(p); }
  }
  const WAITS = ['idle', 'look', 'shiver', 'checkWatch', 'peekGlass', 'adjustBag', 'idle', 'look'];
  function gesture(v, e, st, tell) {
    if ((st.knock || 0) > 0.05) return v.boss ? 'knockHard' : 'knock';
    if (tell === 'fingers') return 'peekGlass';
    const i = Math.floor((v.t + e.seed * 3) / 2.7), g = WAITS[Math.floor(hsh(i * 7.7 + e.seed * 31) * WAITS.length) % WAITS.length];
    if (v.mimic && hsh(e.seed * 5.1) < 0.6) return i % 3 ? 'idle' : 'peekGlass';        // certi mimic restano fermi troppo a lungo
    return g;
  }
  // le mani non attraversano mai la porta chiusa: se un gesto le porta avanti, il corpo arretra di quanto serve
  function clearDoor(x, g) {
    const A = x.fig.parts.arms; g.updateWorldMatrix(true, true); let mz = -99;
    for (const a of [A.l, A.r]) { tmpV.copy(a.dH).multiplyScalar(0.19); a.hand.localToWorld(tmpV); if (tmpV.z > mz) mz = tmpV.z; tmpV.set(0, 0, 0); a.hand.localToWorld(tmpV); if (tmpV.z > mz) mz = tmpV.z; }
    const over = mz - (-L - 0.035); if (over > 0) { g.position.z -= over; g.updateWorldMatrix(true, true); }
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
  function animate(x, e, t, knock, pose) {
    const f = x.fig, s = e.seed;
    if (pose) motion(x, pose);
    f.update({ time: t + s * 7, knock: knock > 0.02 ? knock * 1.6 : undefined, tilt: 0.52 + 0.04 * Math.sin(t * 0.8) });
    stretch(x, t);
    if (x.third) x.third.scale.y = ((t * 1.3 + s) % 2.3) < 0.12 ? 0.15 : 1;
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

  // dopo l'aggiornamento della libreria (camera, luci) si applicano i valori del gioco
  const NDCFG = !!pipe.cfg.nd && QSP.get('nd') !== '1';
  let frameSt = null; const FX = { amb: 1, bolt: 0, swing: 0, sv: 0 };
  const baseUpdate = world.update;
  world.update = (a, s) => {
    baseUpdate(a, s);
    const st = frameSt, sh = st.shake || 0;
    camera.position.set(a.camX * 0.4 + (Math.random() - 0.5) * sh * 0.05, CAMY + a.camY * 0.5 + (Math.random() - 0.5) * sh * 0.05, 0);
    camera.rotation.set(0, a.camYaw * 0.5, a.camRoll * 0.6 + (Math.random() - 0.5) * sh * 0.02);
    camera.updateMatrixWorld(); camera.matrixWorldInverse.copy(camera.matrixWorld).invert();
    G.uL1Pos.value.set(LAN[0], LAN[1] + 0.09, LAN[2]);
    G.uL2Pos.value.copy(LAMP).applyMatrix4(camera.matrixWorldInverse);
    G.uDownVS.value.set(0, -1, 0).transformDirection(camera.matrixWorldInverse);
    const fl = st.flash || 0, am = s.amb, k = (0.75 + 0.25 * st.lantern) * FX.amb, dw = st.dawn || 0, bo = FX.bolt;
    G.uAmbient.value.setRGB(am[0] * k + fl + dw * 0.34 + bo * 0.5, am[1] * k + fl + dw * 0.25 + bo * 0.58, am[2] * k + fl * 0.9 + dw * 0.14 + bo * 0.8);
    lan.rotation.z = FX.swing; lan.rotation.x = FX.swing * 0.4;
  };

  let doorAng = 0, doorVel = 0, lastT = 0, frames = 0, fpsT0 = performance.now(), fps = 0, fpsMark = performance.now() + 1500, slow = 0, monScare = false, bossShow = false, ndTick = 0, prevShake = 0, prevTry = -1, stepN = -1;
  const out = { handle: [354, 430, 80], bar: [64, 444, 80], name: [240, 560], souls: [40, 180], glass: [126, 153, 228, 262], zones: null, inside: null, fps: 0, ev: [] };
  const BIG = 1.12, SINK = 0.2;       // alla porta la persona è resa più grande (e affondata) per leggere bene il volto
  const P3 = new THREE.Vector3(), lerp = (a, b, k) => a + (b - a) * k, c01 = (x) => Math.max(0, Math.min(1, x));
  const NIGHT = col(0.1, 0.13, 0.2), DAWNC = col(1.25, 0.8, 0.45), BULBC = col(1.2, 1.05, 0.7);

  // lo scatto: il mostro arriva alla camera e poi resta VIVO (respira, trema, si avvicina ancora)
  function lungeAt(mo, th, t, skip) {
    const mg = mo.m.group, id = mo.m.id, adv = ADV[id] || [0.55, 0], ka = skip ? 1 : ease(th / 0.2);       // subito oltre la soglia: niente arti che attraversano lo stipite
    const br = Math.sin(t * 5.3), tw = hsh(Math.floor(t * 7) + id.length) > 0.78 ? 1 : 0, creep = Math.min(0.14, Math.max(0, th - 0.3) * 0.09);
    mg.scale.set(1, 1 + br * 0.008, 1);
    mg.position.set(Math.sin(t * 2.1) * 0.014 + tw * Math.sin(t * 47) * 0.008, adv[1] * ka + br * 0.01, -L - 0.14 + adv[0] * ka + creep);
    mg.rotation.set(br * 0.012, Math.sin(t * 0.9) * 0.03, Math.sin(t * 1.7) * 0.025 + tw * 0.02 * Math.sin(t * 40));
    const fr = FRAME[id] || [0, 0, 0]; mo.m.setTarget(fr[0], CAMY - 0.05 + fr[1] - adv[1], L + 0.14 - 0.35 + fr[2] - adv[0]);
    const st2 = mo.m.states && mo.m.states.includes && mo.m.states.includes('lunge2') && th > 0.9 ? 'lunge2' : 'lunge';
    showMonster(mo, st2, t, st2 === 'lunge' ? t - th - (skip ? 1.2 : 0) : t - (th - 0.9));
  }

  function render(st) {
    const t = st.time, dt = Math.min(0.1, Math.max(0, t - lastT)); lastT = t; frameSt = st; out.ev.length = 0;
    for (const e of people.values()) e.seen = false;
    const a = idle(t); a.time = t;
    const at = st.atmo, ak = at ? at.kind : '', atT = at ? at.t : 0, atK = at ? at.t / at.dur : 0, dark = st.dark || 0;
    // lanterna (like) e lampada delle scale
    const l = st.lantern, dk = 1 - l;
    let flick = a.flick; if (l < 0.25) flick *= 0.8 + 0.2 * Math.sin(t * 31);
    a.flick = flick * (0.1 + 0.9 * l) * (st.scare && MON.lib ? 0.3 : 1) * (1 - dark);       // lanterna bassa durante lo spavento: il mostro vicino non brucia
    let lamp = 1 - dk * 0.4; const lh = hsh(Math.floor(t * 6) + 40.5);
    if (dk > 0.55 && lh > 0.78) lamp *= 0.5; else if (lh > 0.94) lamp *= 0.75;
    const ur = st.urgency || 0;       // il tempo che scade si vede: la luce delle scale trema sempre di più
    if (ur > 0.35 && hsh(Math.floor(t * (7 + ur * 12)) + 3.3) < (ur - 0.35) * 0.75) lamp *= 0.3;
    if (st.scare) lamp = st.scareLamp == null ? 0.25 : st.scareLamp;
    if (bossShow) lamp = 2.1; bossShow = false;
    let amb = 1, bolt = 0, bulbOn = 1;
    if (ak === 'power') { const on = atT < 0.12 ? 1 : atT < 0.24 ? 0 : atT < 0.36 ? 1 : (at.dur - atT < 0.12 ? 1 : 0); lamp *= on; bulbOn = on; amb = 0.28 + 0.72 * on; }
    if (ak === 'timer') { const on = atK < 0.1 || atK > 0.86 ? 1 : 0; lamp *= on * 0.9 + 0.1; bulbOn = on; }
    if (ak === 'thunder') bolt = atT < 0.1 ? 1 : atT < 0.42 ? 0 : atT < 0.55 ? 0.7 : Math.max(0, 0.25 - (atT - 0.55) * 0.5);
    if (ak === 'upstairs' && ((atT * 1.7) % 1) < 0.12) lamp *= 0.8;
    if (st.lampOff) { lamp *= 0.08; bulbOn = 0; }
    const dw = st.dawn || 0; lamp = lamp * (1 - dw) + 1.9 * dw;
    a.lamp = lamp * (1 - dark); FX.amb = amb * (1 - dark * 0.85); FX.bolt = bolt;
    const mins = st.clock || 0, day = Math.max(dw, c01((mins - 285) / 75) * 0.8);
    mBulb.uniforms.uEmissive.value.copy(BULBC).multiplyScalar(bulbOn * (st.scare ? 0.5 : 1) * (1 - dark));
    { const LL = (0.2 + 1.5 * bulbOn * Math.min(1.3, lamp)) * (1 - dark) * (st.scare && lamp < 0.4 ? 1.6 : 1) + day * 0.5 + bolt * 1.5; for (const m of LANDM) m[0].uniforms.uEmissive.value.setRGB(m[1] * LL, m[2] * LL, m[3] * LL + bolt * 0.04); }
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
    camera.position.set(a.camX * 0.4, CAMY + a.camY * 0.5, 0); camera.rotation.set(0, a.camYaw * 0.5, a.camRoll * 0.6);
    camera.updateMatrixWorld(); camera.matrixWorldInverse.copy(camera.matrixWorld).invert();
    // ---- porta: maniglia, catenella, anta con inerzia ----
    const act = st.act, aT = act ? act.t : 9, apri = !!act && act.kind === 'apri';
    const wantOpen = st.doorOpen && !(apri && aT < 0.2), tgt = wantOpen ? 1.22 : 0;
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
    bar.visible = !flying;
    // ---- atmosfera: buca delle lettere, ombra sul pianerottolo ----
    { const open = ak === 'slot' ? sst(0, 0.2, atK) * (1 - sst(0.82, 1, atK)) : 0;
      flap.rotation.x = -1.45 * open; slotEyes.visible = open > 0.6 && at.seed < 0.5; slotFingers.visible = open > 0.45 && at.seed >= 0.5;
      if (slotEyes.visible) { slotEyes.position.x = cx + Math.sin(atT * 2.2) * 0.03; slotEyes.scale.y = ((atT * 0.9) % 1) < 0.06 ? 0.1 : 1; }
      if (slotFingers.visible) slotFingers.children.forEach((f, i) => { f.rotation.x = 0.5 + Math.sin(atT * 5 + i * 1.3) * 0.25; }); }
    ghost.visible = ak === 'shadow';
    if (ghost.visible) { const d = at.seed < 0.5 ? 1 : -1, q = atK + 0.1 * Math.sin(atK * Math.PI * 2); ghost.position.set(d * (-1.05 + 2.1 * q), -SINK + Math.abs(Math.sin(atT * 3.6)) * 0.02, -L - 0.5); ghost.scale.setScalar(BIG); ghost.rotation.z = Math.sin(atT * 3.6) * 0.02; }
    landLow.visible = doorAng > 0.01;
    // lanterna che reagisce ai colpi
    { const sh = st.shake || 0; if (sh > prevShake + 0.05) FX.sv += (sh - prevShake) * 1.4 * (hsh(t) > 0.5 ? 1 : -1); prevShake = sh;
      FX.sv += (-FX.swing * 34 - FX.sv * 2.2) * dt; FX.swing = Math.max(-0.5, Math.min(0.5, FX.swing + FX.sv * dt)); }
    for (const h of slapHands) h.g.visible = false;
    mCrack.uniforms.uOpacity.value = c01(st.crack || 0); crack.position.y = (st.crack || 0) > 0.02 ? (GY0 + GY1) / 2 : -60;
    out.zones = null; out.inside = null; fog.position.set(0, -50, 0);   // (la libreria riaccende .visible a ogni frame)

    // ---- visitatore ----
    const v = st.visitor && !st.visitor.hidden ? st.visitor : null;
    if (v) {
      const e = entry(v), ts = st.scareT || 0, HT = st.scareHit || MON.REVEAL, kind = st.scareKind || 'rush';
      const x = pickVariant(v, e, v.tellOn, !!st.scare && (kind !== 'morph' || ts > HT * 0.45) && kind !== 'glass'), f = x.fig, g = f.group, k0 = f.opts.height / 1.76;
      const tell = v.mimic && v.tellOn ? v.tell : '', lv = v.leave, arr = v.arr == null ? 1 : v.arr;
      const mo = (st.scare || v.boss) ? monsterOf(v, e) : null;
      let name = 'idle', tm = v.t;
      if (arr < 1) name = v.gait || 'walk'; else if (lv) name = lv.kind === 'walk' ? (lv.k < 0.14 ? 'startle' : (v.gait || 'walk')) : 'idle'; else if (v.walkIn != null) name = 'walk'; else if (!st.scare) name = gesture(v, e, st, tell);
      if (st.scare) name = kind === 'glass' ? 'peekGlass' : 'idle';
      if (lv && (lv.kind === 'still' || lv.kind === 'drop')) tm = lv.t0;               // immobile: nemmeno respira
      if (!x.fixed) motion(x, name);
      f.update({ time: tm + e.seed * 7, knock: (st.knock || 0) > 0.02 ? st.knock * 1.6 : undefined, tilt: 0.52 + 0.04 * Math.sin(tm * 0.8) });
      stretch(x, tm);
      if (x.third) x.third.scale.y = ((tm * 1.3 + e.seed) % 2.3) < 0.12 ? 0.15 : 1;
      if (x.slits) { const ph = Math.floor(tm * 2.4) % 4; x.slits[0].scale.x = ph === 0 ? 0.12 : 1; x.slits[1].scale.x = ph === 2 ? 0.12 : 1; }
      const wantBack = x.fixed ? 0 : f.opts.pose === 'lean' ? 0.56 : f.opts.pose === 'knock' || name === 'knock' ? 0.2 : 0.04;      // chi si appoggia al vetro sta un passo più indietro
      e.back = e.back == null ? wantBack : e.back + (wantBack - e.back) * Math.min(1, dt * (wantBack > e.back ? 14 : 2.2)); const back = e.back;
      const DX = -0.03, DZ = -L - 0.24 - back;
      g.rotation.set(0, 0, 0); g.visible = true; e.shadow.visible = false;
      const walkTo = (k, yawAdd, bob) => {           // lungo le scale e il pianerottolo; gli ultimi passi portano alla scala "da porta"
        const info = pathAt(k, [DX, 0, DZ], P3), q = ease(info.last), d = k * info.tot, ph = d / 0.62;
        g.scale.setScalar(k0 * lerp(1, BIG, q)); g.position.copy(P3); g.position.y -= SINK * q;
        if (bob && !f.setMotion) { g.position.y -= Math.abs(Math.sin(ph * Math.PI)) * 0.03; g.rotation.z = Math.sin(ph * Math.PI) * 0.035; }
        g.rotation.y = yawAdd;
        const n = Math.floor(ph); if (bob && n !== stepN) { stepN = n; out.ev.push(info.seg === 0 ? 'stair' : 'step'); }
        return q;
      };
      if (st.scare && mo) {                 // ---- la vera forma: cinque coreografie ----
        const mg = mo.m.group, hit = ts >= HT, th = ts - HT; monScare = true; g.visible = false;
        mg.scale.setScalar(1); mg.rotation.set(0, 0, 0);
        if (hit) lungeAt(mo, th, v.t, kind === 'inside');
        if (kind === 'inside') {            // la soglia era vuota, la porta si è richiusa... è già dentro
          if (hit) { const up = ease(th / 0.16); mg.position.y -= (1 - up) * 1.0; mg.position.z -= (1 - up) * 0.25; }
        } else if (kind === 'empty') {      // apri: nessuno. Poi si affaccia dallo stipite
          if (!hit && ts > HT - 0.75) { const q = ease((ts - (HT - 0.75)) / 0.3); mg.position.set(0.78 - q * 0.34, -0.12, -L - 0.26); mg.rotation.set(0, -0.25, -0.3 + q * 0.08 + Math.sin(v.t * 9) * 0.01); showMonster(mo, mo.m.states && mo.m.states.includes('peek') ? 'peek' : 'reveal', v.t); }
        } else if (kind === 'glass') {      // la faccia di colpo contro il vetro
          if (!hit) { g.visible = true; const j = hsh(Math.floor(v.t * 13)) - 0.5; g.scale.setScalar(k0 * 1.3); const hy = 1.6 * k0 * 1.3;
            g.position.set(DX + 0.02 + j * 0.006, 1.5 - hy + j * 0.004, -L - 0.1 - 0.56); g.rotation.z = -0.06 + Math.sin(v.t * 2) * 0.02; }
        } else if (kind === 'morph') {      // si trasforma davanti a te
          if (!hit) { g.visible = true; const q = c01(ts / (HT - 0.08)), j = (hsh(Math.floor(v.t * 15)) - 0.5) * q; morph(x, q * q * (3 - 2 * q), v.t);
            g.scale.setScalar(k0 * BIG); g.position.set(DX + j * 0.02, -SINK + j * 0.008, DZ + q * 0.1); g.rotation.z = j * 0.05 + q * 0.12 * Math.sin(v.t * 3.3); }
        } else if (!hit) {                   // 'rush': si rivela sulla soglia (o dietro il vetro), poi ti arriva addosso
          mg.position.set(0, 0, -L - 0.14); mg.rotation.z = Math.sin(v.t * 2.3) * 0.02; showMonster(mo, 'reveal', v.t);
        }
      } else if (mo && v.boss) {   // ---- il boss: preme sul vetro, batte le mani, cerca uno spiraglio; quando si scopre si tira indietro ----
        const mg = mo.m.group, slip = v.tellOn && !st.bossCalm; g.visible = false;
        e.slipK = (e.slipK || 0) + ((slip ? 1 : 0) - (e.slipK || 0)) * Math.min(1, dt * 11); const sk = e.slipK, press = 1 - sk;
        const q = arr < 1 ? walkTo(arr, 0, true) : 1; g.visible = false;
        const sx = Math.sin(v.t * 1.25) * 0.17 + Math.sin(v.t * 2.9) * 0.05;
        if (arr < 1) { mg.scale.setScalar(lerp(1, BIG, q)); mg.position.copy(g.position); mg.rotation.set(0, 0, g.rotation.z); }
        else { mg.scale.setScalar(BIG * (1 + sk * 0.06)); mg.position.set(sx * press, -SINK + sk * 0.1 + Math.abs(Math.sin(v.t * 2.2)) * 0.02 * press, -L - 0.3 - sk * 0.42); mg.rotation.set(-sk * 0.16, sx * 0.5 * press, Math.sin(v.t * 0.83) * 0.09 * press); }
        showMonster(mo, slip ? 'reveal' : (arr < 1 && mo.m.states && mo.m.states.includes('walk') ? 'walk' : 'idle'), v.t);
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
      } else if (v.walkIn != null) {   // umano accolto: entra, ti passa accanto
        const k = v.walkIn, q = Math.min(1, k * 2.2), sc = BIG + (1 - BIG) * q, ph = k * 5;
        g.scale.setScalar(k0 * sc); g.position.set(DX + k * k * 0.95, -SINK * (1 - q) - (f.setMotion ? 0 : Math.abs(Math.sin(ph * Math.PI)) * 0.03), DZ + back * q + k * 2.6); g.rotation.set(0, k * 0.35, f.setMotion ? 0 : Math.sin(ph * Math.PI) * 0.03);
        const n = Math.floor(ph); if (n !== stepN) { stepN = n; out.ev.push('stepIn'); }
        g.visible = k < 0.97;
      } else if (arr < 1) {            // sale le scale, attraversa il pianerottolo
        if (walkTo(arr, 0, true) > 0.3) clearDoor(x, g);
      } else if (lv) {                 // se ne va: l'umano scende le scale; il mimic no
        const k = lv.k;
        if (lv.kind === 'walk') { const kt = c01((k - 0.14) / 0.2); walkTo(1 - c01((k - 0.2) / 0.8), Math.PI * ease(kt) * (e.seed > 0.5 ? 1 : -1), k > 0.2); }
        else if (lv.kind === 'back') walkTo(1 - c01((k - 0.25) / 0.75) * 0.8, 0, false);                 // arretra senza voltarsi, senza un passo
        else if (lv.kind === 'drop') { g.scale.setScalar(k0 * BIG); const q = c01((k - 0.6) / 0.1); g.position.set(DX, -SINK - q * q * 2.2, DZ); g.visible = q < 1; }
        else { g.scale.setScalar(k0 * BIG); g.position.set(DX, -SINK, DZ); g.visible = k < 0.8; }         // resta immobile... poi la luce salta e non c'è più
      } else {                         // alla porta
        g.scale.setScalar(k0 * BIG); g.position.set(DX, -SINK, DZ); if (!x.fixed) clearDoor(x, g);
        e.shadow.visible = tell !== 'noshadow'; e.shadow.userData.wrong.visible = tell === 'shadow';
        e.shadow.traverse(o => { if (o.isMesh) o.material = mShadowOut; });
        e.shadow.position.set(g.position.x - 0.42, -0.42, ZS + 0.09); e.shadow.scale.setScalar(e.shadow.userData.k * 1.36);
        if (tell !== 'breath') {      // il fiato appanna il vetro
          const mp = anchor(x, 'mouth'), p = 0.5 + 0.5 * Math.sin(v.t * 2.4 + e.seed), cz = -L + 0.03, kx = (cz - camera.position.z) / (mp.z - camera.position.z);
          fog.position.set(camera.position.x + (mp.x - camera.position.x) * kx, camera.position.y + (mp.y - 0.035 - camera.position.y) * kx, cz);
          const s = 0.07 + p * 0.07; fog.scale.set(s * 1.25, s, 1); mFog.uniforms.uOpacity.value = 0.6 + p * 0.4;
        }
        out.zones = { head: proj(anchor(x, 'head'), 0.25), hand: proj(anchor(x, 'hand'), 0.2), mouth: proj(anchor(x, 'mouth').add(tmpV.set(-0.13, -0.06, 0.2)), 0.2), shadow: proj(tmpW.set(e.shadow.position.x, 1.62, ZS + 0.09).clone(), 0.42) };
      }
    }
    // il mimic nascosto, fermo nel posto sbagliato (solo per un attimo)
    if (st.lurker && !st.inside) {
      const m = st.lurker, e = entry(m), x = pickVariant(m, e, false, false), g = x.fig.group, k0 = x.fig.opts.height / 1.76;
      motion(x, 'idle'); x.fig.update({ time: t * 0.15 + e.seed * 7, tilt: 0.5 }); stretch(x, 3);
      g.scale.setScalar(k0); g.rotation.set(0, 0.5, 0.03); g.position.set(-0.55, 0, -2.12); e.shadow.visible = false;
    }
    // sospetto dentro casa (controllo nel rifugio)
    const ins = st.inside;
    if (ins) {
      const e = entry(ins), ap = ins.appear == null ? 1 : ins.appear;
      const x = pickVariant(ins, e, ins.tellOn, false), g = x.fig.group, k0 = x.fig.opts.height / 1.76;
      animate(x, e, ins.t, 0, 'idle');
      g.scale.setScalar(k0); g.rotation.set(0, 0, 0); g.position.set((1 - ap) * 1.3, 0, -1.62);
      const mo = ins.reveal ? monsterOf(ins, e) : null;
      if (mo) {              // scoperto: mostra la vera forma mentre se ne va
        g.visible = false; mo.m.group.scale.setScalar(1); mo.m.group.rotation.set(0, 0.5 * (1 - ap), 0); mo.m.group.position.copy(g.position);
        showMonster(mo, 'reveal', ins.t);
      }
      const tell = ins.mimic && ins.tellOn ? ins.tell : '';
      e.shadow.visible = tell !== 'noshadow' && ap > 0.9; e.shadow.userData.wrong.visible = tell === 'shadow';
      e.shadow.traverse(o => { if (o.isMesh) o.material = mShadowIn; });
      e.shadow.position.set(g.position.x - 0.62, 0.0, -L + 0.085); e.shadow.scale.setScalar(e.shadow.userData.k * 1.12);
      if (tell !== 'breath') {      // nuvolette di fiato nell'aria fredda
        const mp = anchor(x, 'mouth'), p = (ins.t * 0.55 + e.seed) % 1;
        if (p < 0.7) { const q = p / 0.7; fog.position.set(mp.x - 0.05 - q * 0.06, mp.y - 0.03 + q * 0.1, mp.z + 0.06 + q * 0.12); const s = 0.07 + q * 0.13; fog.scale.set(s, s, 1); mFog.uniforms.uOpacity.value = 0.8 * (1 - q); }
      }
      out.inside = { head: proj(anchor(x, 'head'), 0.23), hand: proj(anchor(x, 'hand'), 0.19), mouth: proj(anchor(x, 'mouth').add(tmpV.set(-0.05, 0.02, 0.1)), 0.2), shadow: proj(tmpW.set(e.shadow.position.x - 0.05, 1.55, -L + 0.085).clone(), 0.34) };
    }
    for (const [k, e] of people) if (!e.seen) { for (const n in e.vars) { e.vars[n].fig.dispose(); for (const m of e.vars[n].mats) m.dispose(); } if (e.mon) e.mon.m.dispose(); root.remove(e.shadow); people.delete(k); }
    leaf.updateWorldMatrix(true, true);
    out.handle = proj(handle, 0.3); out.bar = proj(tmpW.set(-0.62, 0.9, -L + 0.1).clone(), 0.3);
    out.name = ins && out.inside ? [out.inside.head[0], Math.min(RH - 60, out.inside.head[1] + out.inside.head[2] * 3.6)] : proj(tmpW.set(0, GY0 - 0.075, -L + 0.03).clone(), 0);
    out.souls = proj(tmpW.set(-0.7, 1.83, -L + 0.03).clone(), 0);
    { const p0 = proj(tmpW.set(-GW / 2, GY1, -L).clone(), 0), p1 = proj(tmpW.set(GW / 2, GY0, -L).clone(), 0); out.glass = [p0[0], p0[1], p1[0] - p0[0], p1[1] - p0[1]]; }

    // il secondo passaggio (contorni) si rifà un fotogramma sì e uno no: nessuno se ne accorge, e costa la metà
    if (NDCFG) { ndTick++; pipe.cfg.nd = !!(st.scare || (ndTick & 1)); }
    pipe.render(a, t);
    frames++; const now = performance.now();
    if (now - fpsT0 >= 1000) { fps = frames * 1000 / (now - fpsT0); frames = 0; fpsT0 = now; }
    out.fps = fps;
    if (fps > 0 && now - fpsMark >= 1000) {       // qualità automatica
      fpsMark = now; slow = fps < 24 ? slow + 1 : 0;
      if (!LOW && LOWQ === null && slow >= 4) { try { localStorage.setItem(LOWKEY, '1'); } catch (e) { slow = -1e9; } if (st.title && slow > 0) location.reload(); }
    }
    return out;
  }

  window.VScene = { dbg: { land, world, people }, monsterId(v) { const e = people.get(v); return e && e.mon ? e.mon.m.id : null; }, get monsters() { return !!MON.lib; }, get monsterIds() { return MON.lib ? Object.keys(MON.lib.MONSTERS) : []; }, low: LOW, monsterReveal: MON.REVEAL, render, RW, RH, pipe, get fps() { return fps; }, info: () => pipe.renderer.info.render };
}
