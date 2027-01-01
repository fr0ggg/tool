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
  box(root, mt.red, 0.70, 1.44, -L + 0.064, 0.03, 0.03, 0.01); box(root, mt.black, 0.70, 1.395, -L + 0.064, 0.03, 0.02, 0.01);
  box(root, mt.black, 0.615, 1.25, -L + 0.04, 0.008, 0.26, 0.008);
  world.addBlobShadow(0.69, 1.44, -L + 0.004, 0.42, 0.5, 0.5, 'z');
  // interruttore, attaccapanni (un cappotto per ogni persona salvata) e la spranga appoggiata al muro (a sinistra)
  box(root, mt.cream, -0.72, 1.02, -L + 0.012, 0.08, 0.08, 0.024); box(root, mt.lampBase, -0.72, 1.02, -L + 0.028, 0.022, 0.036, 0.012);
  box(root, mt.wood, -0.7, 1.74, -L + 0.015, 0.3, 0.05, 0.03);
  const COATN = 6, coats = [];
  for (let i = 0; i < COATN; i++) {
    const x = -0.625 - i * 0.04, z = -L + 0.11 - i * 0.012, m = M('cloth', col(0.4, 0.4, 0.4)), g = new THREE.Group();
    box(root, mt.brass, x, 1.72, -L + 0.045, 0.012, 0.012, 0.05);
    box(g, m, 0, 1.635, 0, 0.17, 0.09, 0.05); box(g, m, 0, 1.36, 0, 0.14, 0.5, 0.045); box(g, m, -0.04, 1.1, 0.002, 0.05, 0.08, 0.04);
    g.position.set(x, 0, z); g.rotation.z = (i % 2 ? 1 : -1) * 0.025; g.visible = false; root.add(g); coats.push({ g, m });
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
    box(root, mt.black, x, 1.0125 + hgt + 0.008, z, 0.004, 0.016, 0.004);
    const fl = new THREE.Mesh(CONE, mFlame); fl.position.set(x, 1.0125 + hgt + 0.04, z); fl.scale.set(0.024, 0.055, 0.024); root.add(fl);
    const halo = new THREE.Mesh(new THREE.PlaneGeometry(0.3, 0.3), M('fogdot', 0x000000, { transparent: true, emissive: col(1.0, 0.62, 0.22), fog: 0, opacity: 0.11 }));
    halo.material.blending = THREE.AdditiveBlending; halo.position.set(x, 1.0125 + hgt + 0.04, z + 0.02); halo.renderOrder = 3; root.add(halo); world.noND.push(halo);
    candles.push({ wax, fl, halo, hgt, x, z });
  }
  const clock = new THREE.Group(); clock.position.set(0.66, 2.08, -L + 0.02); root.add(clock);
  { const rim = new THREE.Mesh(CYL, mt.frame); rim.rotation.x = Math.PI / 2; rim.scale.set(0.3, 0.03, 0.3); clock.add(rim);
    const face = new THREE.Mesh(CYL, M('white', col(0.8, 0.78, 0.66))); face.rotation.x = Math.PI / 2; face.scale.set(0.26, 0.034, 0.26); clock.add(face);
    for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; box(clock, mt.black, Math.sin(a) * 0.108, Math.cos(a) * 0.108, 0.019, i % 3 ? 0.006 : 0.012, i % 3 ? 0.014 : 0.024, 0.004).rotation.z = -a; } }
  const hourHand = new THREE.Group(), minHand = new THREE.Group(); clock.add(hourHand, minHand);
  box(hourHand, mt.black, 0, 0.032, 0.022, 0.014, 0.075, 0.004); box(minHand, mt.black, 0, 0.048, 0.026, 0.008, 0.108, 0.004); box(clock, mt.brass, 0, 0, 0.03, 0.016, 0.016, 0.006);
  world.addBlobShadow(0.67, 2.06, -L + 0.004, 0.44, 0.44, 0.45, 'z');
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
  box(leaf, mt.brass, cx + 0.4, 0.93, TH / 2 + 0.012, 0.045, 0.16, 0.024); box(leaf, mt.brass, cx + 0.355, 0.95, TH / 2 + 0.045, 0.13, 0.024, 0.024);   // maniglia
  box(leaf, mt.brass, cx, 0.1, TH / 2 + 0.006, 0.3, 0.045, 0.012); box(leaf, mt.black, cx, 0.1, TH / 2 + 0.013, 0.24, 0.012, 0.004);                    // buca lettere
  for (const y of [0.22, 1.0, 1.78]) box(leaf, mt.brass, 0.012, y, TH / 2 + 0.006, 0.03, 0.11, 0.012);                                               // cerniere
  box(leaf, mt.brass, cx + 0.4, 0.78, TH / 2 + 0.008, 0.04, 0.09, 0.014); box(leaf, mt.black, cx + 0.4, 0.775, TH / 2 + 0.016, 0.008, 0.026, 0.004);   // serratura
  { const kn = new THREE.Mesh(SPH, mt.brass); kn.position.set(cx + 0.4, 1.09, TH / 2 + 0.018); kn.scale.set(0.05, 0.05, 0.03); leaf.add(kn); box(leaf, mt.brass, cx + 0.4, 1.09, TH / 2 + 0.036, 0.012, 0.04, 0.01); }   // chiavistello
  const handle = new THREE.Vector3(0.4, 0.95, -L + 0.06);
  // catenella
  const chain = new THREE.Group(); root.add(chain);
  box(chain, mt.brass, DW / 2 + 0.03, 1.2, -L + 0.075, 0.03, 0.05, 0.02); box(chain, mt.brass, 0.37, 1.2, -L + 0.045, 0.12, 0.03, 0.012);
  const mChain = M('white', col(0.62, 0.6, 0.55));
  for (let i = 0; i < 9; i++) { const k = i / 8; box(chain, mChain, DW / 2 + 0.03 - k * 0.14, 1.2 - Math.sin(k * Math.PI) * 0.055, -L + 0.08 - k * 0.02, 0.018, 0.018, 0.012).rotation.z = i % 2 ? 0.7 : -0.2; }
  // assi
  const mPlank = M('wood', col(1.5, 1.25, 0.95)), planks = [];
  for (let i = 0; i < 3; i++) {
    const p = new THREE.Group(); rect(p, mPlank, 'z', 0.018, -0.66, 0.66, -0.065, 0.065, (a, b) => [a * 0.7, b * 0.5 + i * 0.3]); box(p, mt.frame, 0, 0, 0, 1.32, 0.13, 0.034);
    for (const s of [-1, 1]) for (const q of [-1, 1]) box(p, mt.black, s * 0.6, q * 0.035, 0.02, 0.018, 0.018, 0.006);
    p.visible = false; root.add(p); planks.push(p);
  }

  // ---------- pianerottolo ----------
  rect(root, mt.concrete, 'yf', -0.002, -1.6, 1.6, L, L + 1.4, (a, b) => [a, b]);
  rect(root, mt.backdrop, 'z', -L - 1.4, -2.2, 2.2, -0.4, 3.4, (a, b) => [(a + 2.2) / 4.4, (b + 0.4) / 3.8]);
  const LAMP = new THREE.Vector3(-0.15, 2.45, -L - 0.1);

  const mFog = M('fogdot', 0x000000, { transparent: true, emissive: col(0.86, 0.9, 0.88), fog: 0, opacity: 0.8 });
  const fog = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), mFog); fog.renderOrder = 6; fog.visible = false; root.add(fog); world.noND.push(fog);
  const mShadowOut = M('white', 0x000000, { emissive: col(0.17, 0.2, 0.19), fog: 0 }), mShadowIn = M('white', 0x000000, { emissive: col(0.012, 0.014, 0.016), fog: 0 });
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
    if (!x.fixed && pose && f.opts.pose !== pose) f.setPose(pose);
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
  let frameSt = null;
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
    const fl = st.flash || 0, am = s.amb, k = 0.75 + 0.25 * st.lantern, dw = st.dawn || 0;
    G.uAmbient.value.setRGB(am[0] * k + fl + dw * 0.34, am[1] * k + fl + dw * 0.25, am[2] * k + fl * 0.9 + dw * 0.14);
  };

  let doorAng = 0, lastT = 0, frames = 0, fpsT0 = performance.now(), fps = 0, fpsMark = performance.now() + 1500, slow = 0, monScare = false, bossShow = false;
  const out = { handle: [354, 430, 80], bar: [64, 444, 80], name: [240, 560], souls: [40, 180], glass: [126, 153, 228, 262], zones: null, inside: null, fps: 0 };
  const BIG = 1.12, SINK = 0.2;       // alla porta la persona è resa più grande (e affondata) per leggere bene il volto

  function render(st) {
    const t = st.time, dt = Math.min(0.1, Math.max(0, t - lastT)); lastT = t; frameSt = st;
    for (const e of people.values()) e.seen = false;
    const a = idle(t); a.time = t;
    // lanterna (like) e lampada delle scale
    const l = st.lantern, dk = 1 - l;
    let flick = a.flick; if (l < 0.25) flick *= 0.8 + 0.2 * Math.sin(t * 31);
    a.flick = flick * (0.1 + 0.9 * l) * (st.scare && MON.lib ? 0.3 : 1);       // lanterna bassa durante lo spavento: il mostro vicino non brucia
    let lamp = 1 - dk * 0.4; const lh = hsh(Math.floor(t * 6) + 40.5);
    if (dk > 0.55 && lh > 0.78) lamp *= 0.5; else if (lh > 0.94) lamp *= 0.75;
    const ur = st.urgency || 0;       // il tempo che scade si vede: la luce delle scale trema sempre di più
    if (ur > 0.35 && hsh(Math.floor(t * (7 + ur * 12)) + 3.3) < (ur - 0.35) * 0.75) lamp *= 0.3;
    if (st.scare) lamp = 0.25;
    if (bossShow) lamp = 2.1; bossShow = false;
    const dw = st.dawn || 0; lamp = lamp * (1 - dw) + 1.9 * dw;
    a.lamp = lamp;
    // candele = vite, cappotti = persone salvate, lancette = ora
    for (let i = 0; i < 3; i++) {
      const c = candles[i], on = i < st.lives, hgt = on ? c.hgt : c.hgt * 0.45;
      c.wax.scale.y = hgt; c.wax.position.y = 1.0125 + hgt / 2; c.fl.visible = on; c.halo.position.y = on ? 1.0125 + hgt + 0.04 : -60;
      if (on) { const f = 0.85 + 0.25 * Math.sin(t * (9 + i) + i * 2.1) + (hsh(Math.floor(t * 11) + i) > 0.85 ? 0.2 : 0); c.fl.scale.set(0.024, 0.05 * f, 0.024); c.fl.position.y = 1.0125 + hgt + 0.018 + 0.025 * f; }
    }
    const cs = st.coats || [];
    for (let i = 0; i < COATN; i++) { const k = cs.length - COATN + i, cc = cs[k < 0 ? i : k], o = coats[i]; o.g.visible = i < cs.length; if (cc && o.hex !== cc) { o.hex = cc; const n = parseInt(cc.slice(1), 16); o.m.uniforms.uColor.value.setRGB(((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255); } }
    const mins = st.clock || 0; minHand.rotation.z = -(mins % 60) / 60 * Math.PI * 2; hourHand.rotation.z = -(mins / 720) * Math.PI * 2;
    // camera e matrici servono già ora per i punti di ancoraggio: stesso calcolo di world.update
    camera.position.set(a.camX * 0.4, CAMY + a.camY * 0.5, 0); camera.rotation.set(0, a.camYaw * 0.5, a.camRoll * 0.6);
    camera.updateMatrixWorld(); camera.matrixWorldInverse.copy(camera.matrixWorld).invert();
    // porta e assi
    doorAng += ((st.doorOpen ? 1.22 : 0) - doorAng) * Math.min(1, dt * 9);
    leaf.rotation.y = -doorAng; chain.visible = doorAng < 0.03;
    for (let i = 0; i < planks.length; i++) {
      const p = st.planks && st.planks[i], m = planks[i];
      if (!p || p.t < 0) { m.visible = false; continue; }
      m.visible = true; const k = ease(p.t / 0.18);
      m.position.set(-(1 - k) * 1.7, p.h || 1.25, -L + 0.07); m.rotation.z = (i % 2 ? -1 : 1) * 0.03 + (p.h ? 0 : 0.03);
    }
    out.zones = null; out.inside = null; fog.position.set(0, -50, 0);   // (la libreria riaccende .visible a ogni frame)

    // visitatore alla porta
    const v = st.visitor;
    if (v) {
      const e = entry(v), ap = v.appear == null ? 1 : v.appear;
      const x = pickVariant(v, e, v.tellOn, !!st.scare), g = x.fig.group, k0 = x.fig.opts.height / 1.76;
      animate(x, e, v.t, st.knock || 0);
      const tell = v.mimic && v.tellOn ? v.tell : '';
      const back = x.fig.opts.pose === 'lean' && !x.fixed ? 0.56 : 0;      // chi si appoggia al vetro sta un passo più indietro
      const mo = (st.scare || v.boss) ? monsterOf(v, e) : null;
      if (mo && st.scare) {  // la vera forma: si rivela sulla soglia, poi ti arriva addosso
        const ts = st.scareT || 0, mg = mo.m.group;
        g.visible = false; e.shadow.visible = false;
        const adv = ADV[mo.m.id] || [0, 0], ka = ease((ts - MON.REVEAL) / 0.3);
        mg.scale.setScalar(1); mg.position.set(0, adv[1] * ka, -L - 0.14 + adv[0] * ka); mg.rotation.set(0, 0, 0);
        { const fr = FRAME[mo.m.id] || [0, 0, 0]; mo.m.setTarget(fr[0], CAMY - 0.05 + fr[1] - adv[1], L + 0.14 - 0.35 + fr[2] - adv[0]); }
        monScare = true;
        showMonster(mo, ts < MON.REVEAL ? 'reveal' : 'lunge', v.t, ts < MON.REVEAL ? null : v.t - (ts - MON.REVEAL));
      } else if (mo && v.boss) {   // il boss è un mostro fin dall'inizio, contro il vetro
        const mg = mo.m.group;
        g.visible = false; e.shadow.visible = false;
        mg.scale.setScalar(BIG); mg.rotation.set(0, 0, 0); mg.position.set(-(1 - ap) * 1.15, -SINK, -L - 0.3 - (1 - ap) * 0.2);
        if (ap > 0.01) showMonster(mo, v.tellOn ? 'reveal' : 'idle', v.t);       // nel momento buono mostra la faccia (e la luce delle scale si alza)
        bossShow = v.tellOn && !st.bossCalm;
        out.zones = { head: proj(tmpW.set(0, 1.5, -L - 0.3).clone(), 0.3), hand: null, mouth: null, shadow: null };
      } else if (st.scare) {        // il mimic è entrato: ti arriva addosso
        const k = ease(st.scare);
        g.scale.setScalar(k0); g.position.set(0, 0, 0); g.rotation.set(0, 0, 0);
        const hy = anchor(x, 'head').y;
        g.position.set((Math.random() - 0.5) * 0.015, CAMY - hy - 0.025 + (Math.random() - 0.5) * 0.015, -1.5 + k * 1.08);
        e.shadow.visible = false;
      } else if (v.walkIn != null) {   // umano accolto: entra e passa oltre
        const k = v.walkIn, q = Math.min(1, k * 2.5), sc = BIG + (1 - BIG) * q;
        g.scale.setScalar(k0 * sc); g.position.set(-0.03 + k * k * 0.9, -SINK * (1 - q), -L - 0.24 - back * (1 - q) + k * 2.5); g.rotation.set(0, 0, 0);
        g.visible = k < 0.97; e.shadow.visible = false;
      } else {
        g.scale.setScalar(k0 * BIG); g.visible = ap > 0.01; g.rotation.set(0, 0, 0);
        g.position.set(-0.03 - (1 - ap) * 1.15, -SINK, -L - 0.24 - back - (1 - ap) * 0.2);
        e.shadow.visible = ap > 0.5 && tell !== 'noshadow'; e.shadow.userData.wrong.visible = tell === 'shadow';
        e.shadow.traverse(o => { if (o.isMesh) o.material = mShadowOut; });
        e.shadow.position.set(g.position.x - 0.36, -0.38, -L - 1.385); e.shadow.scale.setScalar(e.shadow.userData.k * 1.32);
        if (ap > 0.85 && tell !== 'breath') {      // il fiato appanna il vetro
          const mp = anchor(x, 'mouth'), p = 0.5 + 0.5 * Math.sin(v.t * 2.4 + e.seed), cz = -L + 0.03, kx = (cz - camera.position.z) / (mp.z - camera.position.z);
                    fog.position.set(camera.position.x + (mp.x - 0.13 - camera.position.x) * kx, camera.position.y + (mp.y - 0.06 - camera.position.y) * kx, cz);
          const s = 0.13 + p * 0.1; fog.scale.set(s * 1.25, s, 1); mFog.uniforms.uOpacity.value = 0.6 + p * 0.4;
        }
        out.zones = { head: proj(anchor(x, 'head'), 0.25), hand: proj(anchor(x, 'hand'), 0.2), mouth: proj(anchor(x, 'mouth').add(tmpV.set(-0.13, -0.06, 0.2)), 0.2), shadow: proj(tmpW.set(e.shadow.position.x, 1.62, -L - 1.385).clone(), 0.42) };
      }
    }
    // sospetto dentro casa (controllo nel rifugio)
    const ins = st.inside;
    if (ins) {
      const e = entry(ins), ap = ins.appear == null ? 1 : ins.appear;
      const x = pickVariant(ins, e, ins.tellOn, false), g = x.fig.group, k0 = x.fig.opts.height / 1.76;
      animate(x, e, ins.t, 0, 'stand');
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

  window.VScene = { get monsters() { return !!MON.lib; }, get monsterIds() { return MON.lib ? Object.keys(MON.lib.MONSTERS) : []; }, low: LOW, monsterReveal: MON.REVEAL, render, RW, RH, pipe, get fps() { return fps; }, info: () => pipe.renderer.info.render };
}
