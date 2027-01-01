// Parametric human figure: an ordinary person, optionally with exactly one wrong detail.
//
//   const fig = buildFigure({ clothing: 'coat', bag: 'shoulder', hair: 'long',
//                             anomalies: { wideSmile: true } }, { M, T });
//   scene.add(fig.group);            // origin at the feet, facing +z
//   fig.update(idle(t));             // every frame (breathing, sway, blink, knock)
//
// kit.M   = material factory from createScene() (world.M), so figures follow every style
// kit.T   = texture table from makeTextures()
// kit.noND (optional array) receives objects that must be hidden in the normal/depth pass
import * as THREE from '../vendor/three.module.js';
import { canvasTexture } from './textures.js';

export const FIGURE_DEFAULTS = {
  clothing: 'cardigan',      // 'cardigan' | 'coat' | 'hoodie' | 'shirt'
  bag: null,                 // null | 'shoulder' | 'backpack'
  height: 1.72,              // metres
  skin: '#c89a7c',
  hair: 'short',             // 'short' | 'long' | 'bun' | 'bald'
  hairColor: '#2a1c14',
  clothColor: null,          // null = default for the clothing type
  trouserColor: '#2a2a33',
  pose: 'stand',             // 'stand' | 'knock' (palm raised against a door) | 'wave'
  shadow: true,              // blob + cast shadow decal on the floor
  shadowDir: [0, 1],         // floor direction (x, z) the cast shadow falls towards
  anomalies: {
    neckTilt: 0,             // radians; ~0.5 is "tilted too far"
    armLength: 1,            // 1.25 = arms reach the knees
    extraEye: false,
    wideSmile: false,
    noShadow: false,
    noBreath: false,
    fingers: 5,              // per hand, thumb included (6 = one too many)
  },
};

// Ready-made people for tests and close-ups.
export const FIGURE_PRESETS = {
  normale: { clothing: 'coat', bag: 'shoulder', hair: 'short', clothColor: '#4a4238' },
  sorriso: { clothing: 'hoodie', hair: 'short', hairColor: '#5a4630', skin: '#d3a88c', clothColor: '#6b3030', anomalies: { wideSmile: true } },
  dita: { clothing: 'shirt', hair: 'long', hairColor: '#3a2418', skin: '#c79274', pose: 'wave', anomalies: { fingers: 6 } },
  occhio: { clothing: 'cardigan', hair: 'bun', hairColor: '#6a6560', skin: '#d0a890', anomalies: { extraEye: true } },
  collo: { clothing: 'cardigan', hair: 'short', pose: 'knock', anomalies: { neckTilt: 0.52 } },
  braccia: { clothing: 'hoodie', hair: 'bald', clothColor: '#3f4a3c', anomalies: { armLength: 1.3 } },
};

const CLOTH_DEFAULT = { cardigan: '#5b6a80', coat: '#4a4238', hoodie: '#55604f', shirt: '#9aa3a0' };
let uid = 0;

const raw = (hex) => {
  if (Array.isArray(hex)) return new THREE.Color().setRGB(hex[0], hex[1], hex[2]);
  const n = parseInt(hex.slice(1), 16);
  return new THREE.Color().setRGB(((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255);
};
const css = (c, k = 1) => `rgb(${Math.min(255, c.r * 255 * k) | 0},${Math.min(255, c.g * 255 * k) | 0},${Math.min(255, c.b * 255 * k) | 0})`;

// 128x64 pixel-art head texture: u wraps around the head (front of the face at x = 32),
// v runs crown (top) to chin.
function drawFace(c, o, an, blink) {
  const skin = raw(o.skin), hair = raw(o.hairColor);
  const S = css(skin), SD = css(skin, 0.8), SDD = css(skin, 0.62), SL = css(skin, 1.1);
  const HC = css(hair), HD = css(hair, 0.65);
  const R = (x, y, w, h, col) => { c.fillStyle = col; c.fillRect(x, y, w, h); };
  R(0, 0, 128, 64, S);
  // soft modelling: darker temples / jaw, lighter forehead and cheekbones
  for (let y = 14; y < 64; y++) for (let x = 6; x < 58; x++) {
    const side = Math.abs(x - 32);
    if (side > 15 && ((x + y) & 1) === 0) R(x, y, 1, 1, SD);
    if (side > 19) R(x, y, 1, 1, SD);
    if (y > 50 && ((x + y) & 1)) R(x, y, 1, 1, SD);
  }
  R(27, 18, 10, 3, SL); R(20, 34, 4, 2, SL); R(40, 34, 4, 2, SL);
  // hair painted under the hair mesh so no scalp shows through
  if (o.hair !== 'bald') {
    R(0, 0, 128, 15, HC);
    R(56, 0, 72, o.hair === 'short' ? 40 : 60, HC); R(0, 0, 8, o.hair === 'short' ? 40 : 60, HC);
    for (let x = 12; x < 53; x++) R(x, 15, 1, 1 + ((x * 7) % 3), HC);          // ragged fringe
    R(8, 15, 4, 16, HC); R(52, 15, 4, 16, HC);                                  // sideburns
    for (let x = 0; x < 128; x += 3) R(x, 2 + (x * 5) % 9, 1, 3, HD);           // strands
  } else {
    R(0, 0, 128, 10, SL);
  }
  const eye = (ex, ey, open) => {
    if (open) {
      R(ex - 3, ey - 1, 7, 3, '#e6dfd0'); R(ex - 3, ey - 1, 1, 1, SD); R(ex + 3, ey - 1, 1, 1, SD);
      R(ex - 1, ey - 1, 3, 3, '#3a2c22'); R(ex, ey - 1, 1, 2, '#0e0a08'); R(ex - 1, ey - 1, 1, 1, '#f4f0e6');
      R(ex - 3, ey - 2, 7, 1, SDD);               // upper lid
      R(ex - 3, ey + 2, 7, 1, SD);                // tired lower lid
    } else {
      R(ex - 3, ey - 1, 7, 2, SD); R(ex - 3, ey + 1, 7, 1, SDD);
    }
  };
  eye(25, 31, !blink); eye(39, 31, !blink);
  // brows
  R(21, 26, 7, 1, HD); R(21, 27, 2, 1, HD); R(37, 26, 7, 1, HD); R(42, 27, 2, 1, HD);
  if (o.hair === 'bald') { R(21, 26, 7, 1, SDD); R(37, 26, 7, 1, SDD); }
  // nose shadow + nostrils (a small nose mesh sits on top)
  R(34, 30, 1, 7, SD); R(30, 38, 1, 1, SDD); R(34, 38, 1, 1, SDD); R(31, 39, 3, 1, SD);
  // mouth
  if (an.wideSmile) {
    // reaches almost ear to ear, corners hooked up; closed teeth, nothing gory
    const pts = [];
    for (let x = 13; x <= 51; x++) { const k = Math.abs(x - 32) / 19; pts.push([x, Math.round(44 - k * k * k * 7)]); }
    for (const [x, y] of pts) { R(x, y, 1, 1, '#3a1416'); }
    for (const [x, y] of pts) if (Math.abs(x - 32) < 15) { R(x, y + 1, 1, 2, '#e4dccb'); R(x, y + 3, 1, 1, '#3a1416'); if (x % 3 === 0) R(x, y + 1, 1, 2, '#b9b09c'); }
    R(12, 36, 1, 2, SDD); R(52, 36, 1, 2, SDD);   // creases at the corners
  } else {
    R(27, 43, 11, 1, '#5e2b28'); R(28, 44, 9, 1, css(skin, 0.86)); R(29, 45, 7, 1, SD); R(26, 42, 1, 1, SD); R(38, 42, 1, 1, SD);
  }
  R(29, 50, 7, 1, SD);                            // chin
  if (an.extraEye) { eye(35, 21, true); R(32, 19, 7, 1, SDD); }   // never blinks
}

export function buildFigure(opts = {}, kit) {
  const o = { ...FIGURE_DEFAULTS, ...opts, anomalies: undefined };
  const an = { ...FIGURE_DEFAULTS.anomalies, ...(opts.anomalies || {}) };
  o.anomalies = an;
  const { M, T } = kit;
  const id = ++uid;
  const skinC = raw(o.skin), hairC = raw(o.hairColor), clothC = raw(o.clothColor || CLOTH_DEFAULT[o.clothing] || '#5b6a80');
  const trouserC = raw(o.trouserColor);
  const glow = (c, k) => c.clone().multiplyScalar(k);
  const FO = { fig: true, char: true };
  // per-figure face textures (open / blink)
  const kOpen = `face${id}`, kBlink = `face${id}b`;
  for (const [k, b] of [[kOpen, false], [kBlink, true]]) {
    const t = canvasTexture(128, (c) => drawFace(c, o, an, b), 64);
    T[k] = { low: t, hi: t, px: t };
  }
  const mt = {
    cloth: M('cloth', clothC, { ...FO, emissive: glow(clothC, 0.1) }),
    cloth2: M('white', glow(clothC, 0.62), { ...FO, emissive: glow(clothC, 0.06) }),
    shirt: M('white', raw('#b9b7a8'), { ...FO, emissive: raw('#1a1a18') }),
    trousers: M('white', trouserC, { ...FO, emissive: glow(trouserC, 0.08) }),
    shoes: M('white', raw('#17130f'), FO),
    skin: M('white', skinC, { ...FO, emissive: glow(skinC, 0.14) }),
    head: M(kOpen, raw('#ffffff'), { ...FO, emissive: raw('#242220') }),
    hair: M('white', hairC, { ...FO, emissive: glow(hairC, 0.1) }),
    bag: M('white', raw('#5a3a22'), { ...FO, emissive: raw('#0c0805') }),
    dark: M('white', raw('#1c1a1a'), FO),
  };

  const root = new THREE.Group();
  root.scale.setScalar(o.height / 1.72);
  const V = (x, y, z) => new THREE.Vector3(x, y, z);
  const mesh = (geo, mat, parent, x = 0, y = 0, z = 0) => { const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); parent.add(m); return m; };
  const ball = (r, mat, parent, x, y, z, sx = 1, sy = 1, sz = 1, ws = 16, hs = 12) => { const m = mesh(new THREE.SphereGeometry(r, ws, hs), mat, parent, x, y, z); m.scale.set(sx, sy, sz); return m; };
  // tapered cylinder hanging down from the local origin
  const seg = (r0, r1, len, mat, parent, rs = 14) => { const g = new THREE.CylinderGeometry(r0, r1, len, rs); g.translate(0, -len / 2, 0); return mesh(g, mat, parent); };
  const lathe = (pts, mat, parent, sx, sz, uvx = 5, uvy = 4) => {
    const g = new THREE.LatheGeometry(pts.map((p) => new THREE.Vector2(p[0], p[1])), 24);
    const uv = g.attributes.uv; for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) * uvx, uv.getY(i) * uvy);
    const m = mesh(g, mat, parent); m.scale.set(sx, 1, sz); return m;
  };

  // ---- legs, shoes, hips
  for (const s of [-1, 1]) {
    const leg = seg(0.078, 0.052, 0.86, mt.trousers, root); leg.position.set(s * 0.088, 0.93, 0);
    const shoe = ball(0.06, mt.shoes, root, s * 0.092, 0.045, 0.045, 0.85, 0.75, 2.0);
    shoe.rotation.y = s * 0.12;
  }
  ball(0.145, mt.trousers, root, 0, 0.93, 0, 1.0, 0.6, 0.66);

  // ---- chest: everything that moves with breathing
  const chest = new THREE.Group(); root.add(chest);
  lathe([[0.0, 0.9], [0.124, 0.92], [0.128, 1.04], [0.141, 1.2], [0.15, 1.3], [0.146, 1.36], [0.12, 1.41], [0.072, 1.452], [0.046, 1.47], [0.0, 1.474]],
    mt.cloth, chest, 1.17, 0.68);
  const frontZ = (y) => (y > 1.32 ? 0.105 : 0.088 + (y - 0.92) * 0.045) + 0.004;   // torso surface at the front
  const btn = (y, x = 0, zOff = 0.004, r = 0.009) => ball(r, mt.dark, chest, x, y, frontZ(y) + zOff, 1, 1, 0.5, 8, 6);
  if (o.clothing === 'cardigan') {
    const sh = mesh(new THREE.BoxGeometry(0.07, 0.46, 0.012), mt.shirt, chest, 0, 1.2, 0.098); sh.rotation.x = -0.055;
    for (const y of [1.0, 1.1, 1.2, 1.3]) btn(y, 0.045, 0.002, 0.008);
    for (const s of [-1, 1]) { const c = mesh(new THREE.BoxGeometry(0.05, 0.02, 0.012), mt.shirt, chest, s * 0.035, 1.437, 0.066); c.rotation.z = s * 0.5; }
    mesh(new THREE.TorusGeometry(0.16, 0.014, 6, 24), mt.cloth2, chest, 0, 0.925, 0).rotation.x = Math.PI / 2;
    chest.children[chest.children.length - 1].scale.set(1.0, 0.66, 1);
  } else if (o.clothing === 'coat') {
    lathe([[0.0, 0.52], [0.18, 0.52], [0.17, 0.8], [0.145, 1.04], [0.153, 1.2], [0.162, 1.3], [0.158, 1.365], [0.13, 1.415], [0.08, 1.456], [0.05, 1.474], [0.0, 1.478]],
      mt.cloth, chest, 1.17, 0.7, 5, 6);
    for (const s of [-1, 1]) {          // lapels, a V of shirt, two rows down the front
      const lap = mesh(new THREE.BoxGeometry(0.06, 0.2, 0.012), mt.cloth2, chest, s * 0.045, 1.33, 0.118); lap.rotation.z = -s * 0.32; lap.rotation.x = -0.1;
    }
    mesh(new THREE.BoxGeometry(0.04, 0.12, 0.01), mt.shirt, chest, 0, 1.39, 0.108);
    mesh(new THREE.BoxGeometry(0.008, 0.68, 0.006), mt.dark, chest, 0, 0.88, 0.124).rotation.x = 0.02;
    for (const y of [0.98, 1.1, 1.22]) ball(0.011, mt.dark, chest, 0.035, y, 0.124 - (y - 0.98) * 0.02, 1, 1, 0.5, 8, 6);
    const col = mesh(new THREE.TorusGeometry(0.075, 0.02, 6, 20), mt.cloth2, chest, 0, 1.455, -0.005); col.rotation.x = Math.PI / 2 - 0.25; col.scale.set(1.15, 0.9, 1);
  } else if (o.clothing === 'hoodie') {
    ball(0.1, mt.cloth, chest, 0, 1.43, -0.075, 1.35, 0.85, 0.85);                       // hood lying on the back
    const ring = mesh(new THREE.TorusGeometry(0.078, 0.022, 6, 20), mt.cloth, chest, 0, 1.452, 0.0); ring.rotation.x = Math.PI / 2 - 0.3; ring.scale.set(1.15, 0.95, 1);
    const pocket = mesh(new THREE.BoxGeometry(0.21, 0.1, 0.014), mt.cloth2, chest, 0, 1.03, 0.1); pocket.rotation.x = -0.05;
    for (const s of [-1, 1]) { const st = seg(0.005, 0.005, 0.15, mt.shirt, chest, 6); st.position.set(s * 0.03, 1.4, 0.112); st.rotation.x = 0.1; ball(0.008, mt.shirt, chest, s * 0.03, 1.245, 0.1); }
    const hem = mesh(new THREE.TorusGeometry(0.147, 0.017, 6, 24), mt.cloth, chest, 0, 0.93, 0); hem.rotation.x = Math.PI / 2; hem.scale.set(1.02, 0.67, 1);
  } else {                               // shirt
    mesh(new THREE.BoxGeometry(0.022, 0.5, 0.008), mt.cloth2, chest, 0, 1.18, 0.1).rotation.x = -0.055;
    for (const y of [1.0, 1.1, 1.2, 1.3, 1.38]) btn(y, 0, 0.004, 0.006);
    for (const s of [-1, 1]) { const c = mesh(new THREE.BoxGeometry(0.06, 0.024, 0.012), mt.cloth2, chest, s * 0.04, 1.44, 0.064); c.rotation.z = s * 0.55; }
    const pk = mesh(new THREE.BoxGeometry(0.06, 0.06, 0.006), mt.cloth2, chest, -0.09, 1.3, 0.104); pk.rotation.y = -0.3;
  }
  if (o.bag === 'shoulder') {
    const strap = mesh(new THREE.BoxGeometry(0.03, 0.66, 0.008), mt.bag, chest, 0.005, 1.17, 0.125); strap.rotation.z = -0.56; strap.rotation.x = -0.04;
    const body = mesh(new THREE.BoxGeometry(0.25, 0.19, 0.085), mt.bag, chest, -0.225, 0.86, 0.045); body.rotation.y = 0.25;
    const flap = mesh(new THREE.BoxGeometry(0.255, 0.09, 0.09), mt.dark, chest, -0.225, 0.915, 0.047); flap.rotation.y = 0.25;
    ball(0.012, mt.shirt, chest, -0.21, 0.875, 0.098, 1, 1, 0.5, 8, 6);
  } else if (o.bag === 'backpack') {
    for (const s of [-1, 1]) { const st = mesh(new THREE.BoxGeometry(0.035, 0.36, 0.01), mt.bag, chest, s * 0.115, 1.27, 0.108); st.rotation.x = -0.1; }
    mesh(new THREE.BoxGeometry(0.3, 0.42, 0.14), mt.bag, chest, 0, 1.2, -0.16);
    mesh(new THREE.BoxGeometry(0.31, 0.03, 0.05), mt.bag, chest, 0, 1.455, -0.06);
  }

  // ---- arms: shoulder -> elbow -> hand groups, aimed by world directions
  const AL = an.armLength, U = 0.285 * AL, F = 0.255 * AL;
  const nF = Math.max(1, Math.round(an.fingers) - 1);       // fingers without the thumb
  function arm(s) {
    const sh = new THREE.Group(); sh.position.set(s * 0.162, 1.372, 0); chest.add(sh);
    ball(0.05, mt.cloth, sh, 0, 0, 0);
    seg(0.052, 0.043, U, mt.cloth, sh);
    const el = new THREE.Group(); el.position.set(0, -U, 0); sh.add(el);
    ball(0.046, mt.cloth, el, 0, 0, 0);
    seg(0.045, 0.036, F, mt.cloth, el);
    mesh(new THREE.CylinderGeometry(0.039, 0.039, 0.022, 12), mt.cloth2, el, 0, -F + 0.012, 0);   // cuff
    const hand = new THREE.Group(); hand.position.set(0, -F, 0); el.add(hand);
    seg(0.024, 0.026, 0.035, mt.skin, hand, 8);
    const palmW = 0.056 + nF * 0.006;
    mesh(new THREE.BoxGeometry(palmW + 0.016, 0.078, 0.022), mt.skin, hand, 0, -0.072, 0);
    ball(0.05, mt.skin, hand, 0, -0.07, 0, (palmW + 0.014) / 0.1, 0.86, 0.27, 12, 10);
    const lens = [0.062, 0.072, 0.068, 0.054];
    for (let i = 0; i < nF; i++) {
      const k = nF === 1 ? 0.5 : i / (nF - 1), x = (k - 0.5) * palmW;
      const len = nF <= 4 ? lens[i + (4 - nF >> 1)] : 0.056 + 0.018 * Math.sin(k * Math.PI);
      const f = seg(Math.min(0.0105, palmW / nF * 0.47), Math.min(0.0088, palmW / nF * 0.4), len, mt.skin, hand, 6); f.position.set(x, -0.106, 0); f.rotation.z = (k - 0.5) * 0.24;
      ball(0.0088, mt.skin, f, 0, -len, 0, 1, 1, 1, 6, 5);
    }
    const ts = (o.pose !== 'stand' && s > 0) ? -s : s;     // a raised palm shows its thumb on the inside
    const th = seg(0.0125, 0.0105, 0.042, mt.skin, hand, 6); th.position.set(-ts * (palmW / 2 + 0.004), -0.055, 0.004); th.rotation.z = -ts * 0.95;
    ball(0.0105, mt.skin, th, 0, -0.042, 0, 1, 1, 1, 6, 5);
    return { sh, el, hand, s, baseEl: new THREE.Quaternion() };
  }
  const arms = { l: arm(-1), r: arm(1) };
  const _m = new THREE.Matrix4();
  // aim a joint so its -y axis follows dir (world space) and its +z faces `front` as far as possible
  function orient(g, parentQ, dir, front = V(0, 0, 1)) {
    const y = dir.clone().normalize().negate();
    let z = front.clone().addScaledVector(y, -front.dot(y));
    if (z.lengthSq() < 1e-4) z = V(0, 1, 0).addScaledVector(y, -y.y);
    z.normalize();
    const x = y.clone().cross(z);
    const qW = new THREE.Quaternion().setFromRotationMatrix(_m.makeBasis(x, y, z));
    g.quaternion.copy(parentQ.clone().invert().multiply(qW));
    return qW;
  }
  const POSES = {
    stand: (s) => [V(s * 0.07, -1, 0.02), V(s * 0.03, -1, 0.16), V(s * 0.02, -1, 0.12)],
    knock: (s) => [V(s * 0.52, -0.78, 0.36), V(-s * 0.16, 0.8, 0.58), V(-s * 0.05, 1, 0.04)],
    wave: (s) => [V(s * 0.75, -0.62, 0.2), V(s * 0.1, 1, 0.22), V(s * 0.06, 1, 0.02)],
  };
  function setPose(name) {
    o.pose = POSES[name] ? name : 'stand';
    const q0 = new THREE.Quaternion();
    for (const a of [arms.l, arms.r]) {
      const raised = o.pose !== 'stand' && a.s > 0;
      const [d1, d2, d3] = POSES[raised ? o.pose : 'stand'](a.s);
      const q1 = orient(a.sh, q0, d1);
      const q2 = orient(a.el, q1, d2);
      orient(a.hand, q2, d3);
      a.baseEl.copy(a.el.quaternion);
    }
  }
  setPose(o.pose);

  // ---- neck + head
  const neck = new THREE.Group(); neck.position.set(0, 1.445, 0); chest.add(neck);
  const nk = seg(0.048, 0.053, 0.12, mt.skin, neck, 12); nk.position.y = 0.085;
  const head = new THREE.Group(); head.position.set(0, 0.052, 0.01); neck.add(head);
  const hg = new THREE.SphereGeometry(0.108, 28, 20);
  { const p = hg.attributes.position;
    for (let i = 0; i < p.count; i++) {        // narrow the jaw, push the chin forward a little
      const y = p.getY(i); if (y < 0) { const k = Math.pow(-y / 0.108, 1.4); p.setX(i, p.getX(i) * (1 - 0.22 * k)); p.setZ(i, p.getZ(i) * (1 - 0.2 * k) + 0.012 * k); }
    }
    hg.computeVertexNormals(); }
  const skull = mesh(hg, mt.head, head, 0, 0.118, 0); skull.scale.set(0.87, 1.13, 0.97);
  for (const s of [-1, 1]) ball(0.024, mt.skin, head, s * 0.094, 0.118, -0.004, 0.45, 1, 0.7, 8, 8);
  const nose = ball(0.014, mt.skin, head, 0, 0.102, 0.106, 0.85, 1.5, 1, 8, 6); nose.rotation.x = -0.25;
  if (o.hair !== 'bald') {
    const cap = mesh(new THREE.SphereGeometry(0.116, 24, 10, 0, Math.PI * 2, 0, Math.PI * 0.5), mt.hair, head, 0, 0.13, -0.012);
    cap.scale.set(0.89, 1.1, 0.99); cap.rotation.x = -0.36;
    if (o.hair === 'long') {
      ball(0.11, mt.hair, head, 0, 0.045, -0.05, 0.98, 1.45, 0.62);
      for (const s of [-1, 1]) ball(0.05, mt.hair, head, s * 0.088, 0.045, -0.008, 0.42, 2.3, 0.85, 8, 8);
    } else if (o.hair === 'bun') {
      ball(0.05, mt.hair, head, 0, 0.215, -0.075, 1, 0.9, 1, 10, 8);
      ball(0.1, mt.hair, head, 0, 0.1, -0.03, 0.9, 1.0, 0.75);
    } else {
      ball(0.1, mt.hair, head, 0, 0.125, -0.028, 0.9, 0.95, 0.8);
    }
  }

  // ---- fake shadows (decals): contact blob + long cast shadow
  let shadow = null;
  if (o.shadow && !an.noShadow && T.shadow) {
    shadow = new THREE.Group(); root.add(shadow);
    const sm = M('shadow', 0x000000, { transparent: true, opacity: 0.78, fog: 0.3 });
    sm.polygonOffset = true; sm.polygonOffsetFactor = -2; sm.polygonOffsetUnits = -2;
    const blob = mesh(new THREE.PlaneGeometry(0.72, 0.5), sm, shadow, 0, 0.006, 0.02); blob.rotation.x = -Math.PI / 2;
    const sm2 = M('shadow', 0x000000, { transparent: true, opacity: 0.72, fog: 0.3 });
    sm2.polygonOffset = true; sm2.polygonOffsetFactor = -1; sm2.polygonOffsetUnits = -1;
    const cast = mesh(new THREE.PlaneGeometry(0.62, 2.0), sm2, shadow, 0, 0.004, 0); cast.rotation.x = -Math.PI / 2;
    const ang = Math.atan2(o.shadowDir[0], o.shadowDir[1]);
    cast.rotation.z = ang; cast.position.set(Math.sin(ang) * 0.85, 0.004, Math.cos(ang) * 0.85);
    for (const m of [blob, cast]) { m.userData.noND = true; m.renderOrder = 2; if (kit.noND) kit.noND.push(m); }
  }

  const qk = new THREE.Quaternion(), X = V(1, 0, 0);
  function update(a = {}) {
    const br = an.noBreath ? 0 : (a.breathe ?? 0);
    chest.scale.set(1 + br * 0.008, 1 + br * 0.006, 1 + br * 0.035);
    arms.l.sh.position.y = arms.r.sh.position.y = 1.372 + br * 0.004;
    const sway = an.noBreath ? 0 : (a.sway ?? 0);
    chest.rotation.z = sway * 0.012;
    neck.rotation.z = an.neckTilt + (an.neckTilt ? (a.tilt !== undefined ? (a.tilt - 0.52) : 0) : sway * 0.02);
    neck.rotation.x = an.neckTilt ? 0.05 : 0;
    head.rotation.y = an.neckTilt ? 0 : Math.sin(sway * 1.3) * 0.06;
    mt.head.uniforms.map.value = (T[(a.blink ?? 1) < 0.5 ? kBlink : kOpen].px);
    if (o.pose === 'knock') arms.r.el.quaternion.copy(arms.r.baseEl).multiply(qk.setFromAxisAngle(X, -(a.knock ?? 0) * 0.16));
    if (o.pose === 'wave') arms.r.el.quaternion.copy(arms.r.baseEl).multiply(qk.setFromAxisAngle(V(0, 0, 1), sway * 0.12));
  }
  function dispose() {
    root.removeFromParent();
    root.traverse((m) => { if (m.geometry) m.geometry.dispose(); });
    for (const k of [kOpen, kBlink]) { T[k].px.dispose(); delete T[k]; }
  }
  update({});
  return { group: root, update, setPose, dispose, opts: o, anomalies: an, parts: { chest, neck, head, arms, shadow }, materials: mt };
}
