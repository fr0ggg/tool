// Texture pixel-art del gioco (64x64 o meno, palette limitata, filtro nearest), disegnate su canvas.
// Le texture dell'hotel (parete, moquette, soffitto, legno, uscita) arrivano da retro/textures.js.
import * as THREE from '../vendor/three.module.js';

function rng(seed) {
  let a = seed >>> 0;
  return () => { a |= 0; a = (a + 0x6d2b79f5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}
function speck(c, r, n, cols, a, w, h) {
  for (let i = 0; i < n; i++) { c.globalAlpha = a * (0.4 + r() * 0.6); c.fillStyle = cols[(r() * cols.length) | 0]; c.fillRect((r() * (w || 64)) | 0, (r() * (h || 64)) | 0, 1, 1); }
  c.globalAlpha = 1;
}
function stain(c, r, x, y, rad, col, a) {
  for (let i = 0; i < 40; i++) { c.globalAlpha = a * r(); c.fillStyle = col; c.fillRect((x + (r() - 0.5) * rad * 2) | 0, (y + (r() - 0.5) * rad * 2) | 0, 1 + (r() * 3 | 0), 1 + (r() * 3 | 0)); }
  c.globalAlpha = 1;
}
const P = (c, col, x, y, w, h) => { c.fillStyle = col; c.fillRect(x, y, w, h); };

const DRAW = {
  // ---------- porte (64x64 su 0.88 x 2.05 m) ----------
  doorHotel(c, r) {
    P(c, '#5e3f29', 0, 0, 64, 64);
    for (let i = 0; i < 40; i++) { c.globalAlpha = 0.25; P(c, r() > 0.5 ? '#4a301f' : '#6f4c32', (r() * 64) | 0, 0, 1, 64); }
    c.globalAlpha = 1;
    const panel = (x, y, w, h) => { P(c, '#33200f', x, y, w, h); P(c, '#553823', x + 2, y + 1, w - 4, h - 2); P(c, '#6a482e', x + 2, y + h - 2, w - 4, 1); };
    panel(9, 15, 46, 18); panel(9, 37, 46, 23);
    P(c, '#1a120a', 31, 12, 2, 2);
    stain(c, r, 52, 34, 4, '#2a1a0e', 0.3);
    speck(c, r, 120, ['#3a2416', '#7a5638'], 0.3);
  },
  doorHosp(c, r) {
    P(c, '#9aa89e', 0, 0, 64, 64);
    P(c, '#86948a', 0, 0, 2, 64); P(c, '#86948a', 62, 0, 2, 64);
    for (let y = -9; y <= 9; y++) for (let x = -9; x <= 9; x++) { const d = x * x * 4 + y * y; if (d <= 100) P(c, d > 64 ? '#cfd8d0' : '#101614', 32 + x, 22 + (y >> 1) * 1 + 0, 1, 1); }
    P(c, '#101614', 25, 17, 14, 10); P(c, '#cfd8d0', 24, 16, 16, 1); P(c, '#cfd8d0', 24, 27, 16, 1); P(c, '#cfd8d0', 24, 16, 1, 12); P(c, '#cfd8d0', 39, 16, 1, 12);
    P(c, '#2a3430', 27, 19, 3, 1);
    P(c, '#7c867e', 0, 52, 64, 12); P(c, '#b8c2ba', 0, 52, 64, 1);
    P(c, '#b8c2ba', 50, 28, 6, 12); P(c, '#6c766e', 50, 40, 6, 1);
    stain(c, r, 30, 56, 10, '#4a4a3a', 0.25);
    speck(c, r, 200, ['#7c8a80', '#b4c0b6'], 0.3);
  },
  doorSchool(c, r) {
    P(c, '#6a4a2c', 0, 0, 64, 64);
    for (let i = 0; i < 30; i++) { c.globalAlpha = 0.25; P(c, r() > 0.5 ? '#553a22' : '#7a5838', (r() * 64) | 0, 0, 1, 64); }
    c.globalAlpha = 1;
    P(c, '#3a2614', 12, 13, 40, 20); P(c, '#10181a', 14, 14, 36, 18);
    P(c, '#3a2614', 31, 14, 2, 18); P(c, '#3a2614', 14, 22, 36, 2);
    P(c, '#25343a', 16, 15, 5, 1); P(c, '#25343a', 35, 15, 4, 1);
    P(c, '#3a2614', 10, 38, 44, 22); P(c, '#5c3f25', 12, 39, 40, 20);
    P(c, '#8a8a7a', 0, 58, 64, 6);
    stain(c, r, 50, 36, 5, '#2a1a0e', 0.3);
    speck(c, r, 140, ['#3a2416', '#7a5638'], 0.3);
  },
  doorCellar(c, r) {
    for (let x = 0; x < 64; x += 8) { P(c, ['#4c3a28', '#574330', '#463524', '#503d2a'][(x / 8) % 4], x, 0, 8, 64); P(c, '#241a10', x, 0, 1, 64); }
    P(c, '#2a2826', 0, 14, 64, 4); P(c, '#2a2826', 0, 50, 64, 4); P(c, '#44423e', 0, 14, 64, 1); P(c, '#44423e', 0, 50, 64, 1);
    for (let x = 4; x < 64; x += 8) { P(c, '#6a6862', x, 15, 1, 1); P(c, '#6a6862', x, 51, 1, 1); }
    P(c, '#2a2826', 50, 26, 8, 10);
    stain(c, r, 20, 58, 12, '#1a140c', 0.35); stain(c, r, 44, 6, 8, '#1a140c', 0.25);
    speck(c, r, 260, ['#2a1e12', '#6a5238'], 0.35);
  },
  // ---------- pareti (u = 1 m, v = altezza intera 2.6 m) ----------
  wallHosp(c, r) {
    P(c, '#92a296', 0, 0, 64, 36);
    P(c, '#5f8074', 0, 36, 64, 3);
    P(c, '#b9c2b6', 0, 39, 64, 25);
    for (let x = 0; x < 64; x += 8) P(c, '#8e988e', x, 39, 1, 25);
    for (let y = 39; y < 64; y += 8) P(c, '#8e988e', 0, y, 64, 1);
    P(c, '#9aa298', 16, 47, 8, 8); P(c, '#a4ad9f', 40, 55, 8, 8);
    for (let i = 0; i < 4; i++) { const x = (r() * 60) | 0, h = 5 + (r() * 14 | 0); c.globalAlpha = 0.3; P(c, '#5a6450', x, 0, 2 + (r() * 4 | 0), h); c.globalAlpha = 1; }
    P(c, '#4a524a', 0, 61, 64, 3);
    stain(c, r, 10, 58, 8, '#4a4a38', 0.3);
    speck(c, r, 260, ['#6c7a70', '#aab6aa'], 0.25);
  },
  wallSchool(c, r) {
    P(c, '#b0a47c', 0, 0, 64, 38);
    P(c, '#3f5a4a', 0, 38, 64, 26); P(c, '#58745f', 0, 38, 64, 2); P(c, '#2a3e32', 0, 40, 64, 1);
    P(c, '#243428', 0, 61, 64, 3);
    for (let i = 0; i < 5; i++) stain(c, r, r() * 64, 44 + r() * 14, 4, '#2a3a2e', 0.3);
    stain(c, r, 40, 10, 8, '#8a7e58', 0.3);
    P(c, '#a0946c', 20, 6, 1, 20); P(c, '#a0946c', 21, 18, 6, 1);
    speck(c, r, 260, ['#8a8060', '#c4b890', '#34483a'], 0.25);
  },
  wallCellar(c, r) {
    P(c, '#2e211b', 0, 0, 64, 64);
    const cols = ['#6b4434', '#5e3b2d', '#74503c', '#553528', '#664232'];
    for (let y = 0, row = 0; y < 64; y += 8, row++) for (let x = -8; x < 64; x += 16) {
      const ox = x + (row % 2) * 8;
      P(c, cols[(r() * cols.length) | 0], ox + 1, y + 1, 15, 7);
      if (r() > 0.7) P(c, '#3e2a20', ox + 3 + (r() * 8 | 0), y + 2, 3, 2);
    }
    const g = c.createLinearGradient(0, 40, 0, 64); g.addColorStop(0, 'rgba(10,14,10,0)'); g.addColorStop(1, 'rgba(10,14,10,0.6)');
    c.fillStyle = g; c.fillRect(0, 40, 64, 24);
    stain(c, r, 14, 20, 8, '#1a1410', 0.3);
    speck(c, r, 300, ['#2a1c16', '#8a6450'], 0.3);
  },
  // ---------- pavimenti (tile di 2.6 m) ----------
  floorHosp(c, r) {
    P(c, '#6e7e74', 0, 0, 64, 64);
    P(c, '#3f6c5c', 28, 0, 8, 64); P(c, '#5a8a78', 28, 0, 1, 64);
    for (let y = 0; y < 64; y += 16) P(c, '#5e6e64', 0, y, 64, 1);
    stain(c, r, 14, 30, 8, '#3a443e', 0.25); stain(c, r, 50, 50, 6, '#3a443e', 0.25);
    speck(c, r, 500, ['#56645c', '#8a988e', '#48544c'], 0.35);
  },
  floorSchool(c, r) {
    for (let y = 0; y < 64; y += 8) for (let x = 0; x < 64; x += 8) P(c, ((x + y) / 8) % 2 ? '#7c7666' : '#4e4a40', x, y, 8, 8);
    stain(c, r, 32, 32, 14, '#2a2822', 0.2);
    speck(c, r, 500, ['#3a362e', '#948c7a'], 0.3);
  },
  floorCellar(c, r) {
    P(c, '#4c4a46', 0, 0, 64, 64);
    c.strokeStyle = '#1e1c1a'; c.lineWidth = 1; c.beginPath(); c.moveTo(6, 4); c.lineTo(18, 20); c.lineTo(14, 34); c.lineTo(30, 50); c.moveTo(44, 10); c.lineTo(52, 26); c.lineTo(48, 40); c.stroke();
    stain(c, r, 40, 44, 10, '#1a1c1a', 0.4); stain(c, r, 12, 52, 7, '#1a1c1a', 0.35);
    speck(c, r, 700, ['#3a3834', '#66645e', '#2a2826'], 0.4);
  },
  ceilCellar(c, r) {
    P(c, '#3a3834', 0, 0, 64, 64);
    P(c, '#241e18', 0, 0, 64, 6); P(c, '#241e18', 0, 32, 64, 6); P(c, '#4a3c2c', 0, 6, 64, 1); P(c, '#4a3c2c', 0, 38, 64, 1);
    speck(c, r, 400, ['#2a2826', '#56544e'], 0.4);
  },
  // ---------- decal degli indizi (con alpha) ----------
  scratch(c, r) {      // solchi scavati nel legno: fondo scuro, bordo di legno vivo, schegge
    for (let i = 0; i < 4; i++) {
      let x = 11 + i * 11 + (r() * 3 | 0);
      const y0 = 5 + (r() * 8 | 0), y1 = 52 + (r() * 8 | 0);
      for (let y = y0; y < y1; y++) {
        if (r() > 0.7) x += r() > 0.35 ? 1 : -1;
        const w = y < y0 + 5 || y > y1 - 7 ? 1 : 2 + (r() > 0.8 ? 1 : 0);
        c.globalAlpha = 0.55; P(c, '#b08a58', x - 1, y, w + 2, 1);
        c.globalAlpha = 0.95; P(c, '#120904', x, y, w, 1);
        c.globalAlpha = 0.7; if (r() > 0.86) P(c, '#c9a674', x + w + 1, y, 1 + (r() * 2 | 0), 1);
      }
      c.globalAlpha = 0.6; for (let q = 0; q < 6; q++) P(c, '#c9a674', x - 2 + (r() * 6 | 0), y1 + (r() * 4 | 0), 1, 1);
    }
    c.globalAlpha = 1;
  },
  frost(c, r) {
    for (let i = 0; i < 700; i++) {
      const a = r() * 6.283, d = Math.pow(r(), 0.7) * 30;
      c.globalAlpha = Math.max(0, 1 - d / 30) * 0.9; P(c, r() > 0.4 ? '#ffffff' : '#9fd8ff', (32 + Math.cos(a) * d) | 0, (32 + Math.sin(a) * d) | 0, 1, 1);
    }
    c.globalAlpha = 1;
    for (let k = 0; k < 8; k++) {
      const a = k * Math.PI / 4 + 0.2;
      for (let d = 0; d < 28; d++) {
        P(c, '#ffffff', (32 + Math.cos(a) * d) | 0, (32 + Math.sin(a) * d) | 0, 1, 1);
        if (d === 12 || d === 19) for (let q = 1; q < 6; q++) { P(c, '#e4f6ff', (32 + Math.cos(a) * d + Math.cos(a + 0.9) * q) | 0, (32 + Math.sin(a) * d + Math.sin(a + 0.9) * q) | 0, 1, 1); P(c, '#e4f6ff', (32 + Math.cos(a) * d + Math.cos(a - 0.9) * q) | 0, (32 + Math.sin(a) * d + Math.sin(a - 0.9) * q) | 0, 1, 1); }
      }
    }
  },
  puddle(c, r) {
    const edge = [];
    for (let i = 0; i < 64; i++) edge.push(0.72 + 0.2 * Math.sin(i * 0.5 + 1) * Math.sin(i * 0.17) + r() * 0.06);
    for (let y = 0; y < 64; y++) for (let x = 0; x < 64; x++) {
      const dx = (x - 32) / 31, dy = (y - 30) / 26, d = Math.hypot(dx, dy);
      const e = edge[((Math.atan2(dy, dx) / 6.283 + 0.5) * 64) | 0 % 64] || 0.8;
      if (d < e) P(c, d > e - 0.07 ? '#3a2c5c' : '#050308', x, y, 1, 1);
    }
    [[14, 52, 4, 10], [30, 54, 5, 9], [46, 50, 4, 12]].forEach(t => { P(c, '#050308', t[0], t[1] - 6, t[2], t[3]); });
    P(c, '#8a78c8', 18, 14, 10, 1); P(c, '#8a78c8', 22, 16, 5, 1); P(c, '#6a5aa8', 40, 20, 6, 1);
  },
  glow(c) {      // luce che esce da sotto la porta, sul pavimento (bianca: il colore lo da' il materiale)
    for (let y = 0; y < 32; y++) for (let x = 0; x < 32; x++) {
      const w = 12 + y * 0.28, a = Math.max(0, 1 - y / 30) * (Math.abs(x - 16) < w ? 1 : 0);
      if (a > 0 && ((x + y) % 2 === 0 || a > 0.5)) { c.globalAlpha = Math.min(1, a * 1.1); P(c, '#ffffff', x, y, 1, 1); }
    }
    c.globalAlpha = 1;
  },
  fly(c) {
    P(c, '#e8e8e8', 0, 1, 3, 2); P(c, '#e8e8e8', 5, 1, 3, 2); P(c, '#000000', 2, 2, 4, 4); P(c, '#000000', 3, 6, 2, 1);
  },
  human(c) {     // ombra di una persona alle tue spalle
    c.fillStyle = 'rgba(0,0,0,0.85)';
    c.beginPath(); c.ellipse(16, 12, 6, 8, 0, 0, 7); c.fill();
    c.beginPath(); c.moveTo(4, 26); c.quadraticCurveTo(16, 18, 28, 26); c.lineTo(31, 64); c.lineTo(1, 64); c.fill();
  },
  painting(c, r) {
    P(c, '#3a2a16', 0, 0, 32, 32); P(c, '#6a5a3a', 2, 2, 28, 28);
    const g = c.createLinearGradient(0, 4, 0, 28); g.addColorStop(0, '#5c6a66'); g.addColorStop(1, '#1c2420');
    c.fillStyle = g; c.fillRect(4, 4, 24, 24);
    P(c, '#10130f', 4, 20, 24, 8); P(c, '#10130f', 8, 17, 8, 4); P(c, '#10130f', 18, 18, 7, 3);
    speck(c, r, 40, ['#2a3430'], 0.5, 32, 32);
  },
  clock(c) {
    c.fillStyle = '#d8d4c4'; c.beginPath(); c.arc(16, 16, 14, 0, 7); c.fill();
    c.strokeStyle = '#1a1a1a'; c.lineWidth = 2; c.beginPath(); c.arc(16, 16, 14, 0, 7); c.stroke();
    c.beginPath(); c.moveTo(16, 16); c.lineTo(16, 7); c.moveTo(16, 16); c.lineTo(22, 19); c.stroke();
    for (let i = 0; i < 12; i++) P(c, '#1a1a1a', (16 + Math.sin(i * 0.5236) * 11) | 0, (16 - Math.cos(i * 0.5236) * 11) | 0, 1, 1);
  },
  locker(c, r) {
    P(c, '#46627a', 0, 0, 32, 64); P(c, '#2c4256', 0, 0, 1, 64); P(c, '#2c4256', 31, 0, 1, 64); P(c, '#2c4256', 15, 0, 2, 64);
    [0, 16].forEach(x => { for (let k = 0; k < 4; k++) P(c, '#1e2e3c', x + 4, 6 + k * 3, 8, 1); P(c, '#c8ccd0', x + 12, 30, 1, 5); });
    stain(c, r, 8, 50, 6, '#2a3a4a', 0.4); speck(c, r, 80, ['#34495c', '#5a7890'], 0.4, 32, 64);
  }
};

const DEFS = {
  doorHotel: [64, 53], doorHosp: [64, 54], doorSchool: [64, 55], doorCellar: [64, 56],
  wallHosp: [64, 12], wallSchool: [64, 13], wallCellar: [64, 14],
  floorHosp: [64, 24], floorSchool: [64, 25], floorCellar: [64, 26], ceilCellar: [64, 33],
  scratch: [64, 3], frost: [64, 4], puddle: [64, 5], glow: [32, 1],
  fly: [8, 1], human: [[32, 64], 1], painting: [32, 7], clock: [32, 1], locker: [[32, 64], 8]
};
function finish(cv, smooth) {
  const t = new THREE.CanvasTexture(cv);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  if (smooth) { t.magFilter = THREE.LinearFilter; t.minFilter = THREE.LinearMipmapLinearFilter; t.generateMipmaps = true; }
  else { t.magFilter = t.minFilter = THREE.NearestFilter; t.generateMipmaps = false; }
  return t;
}
const SURF = { doorHotel: 1, doorHosp: 1, doorSchool: 1, doorCellar: 1, wallHosp: 1, wallSchool: 1, wallCellar: 1, floorHosp: 1, floorSchool: 1, floorCellar: 1, ceilCellar: 1, locker: 1, painting: 1 };
export function makeGameTextures() {
  const T = {}, K = 4;       // disegnate a 64 px logici, rasterizzate a 256 e poi sporcate a grana fine
  for (const k in DEFS) {
    const [size, seed] = DEFS[k], w = Array.isArray(size) ? size[0] : size, h = Array.isArray(size) ? size[1] : size;
    const cv = document.createElement('canvas'); cv.width = w * K; cv.height = h * K;
    const c = cv.getContext('2d'); c.imageSmoothingEnabled = false;
    c.scale(K, K);
    DRAW[k](c, rng(seed));
    if (SURF[k]) {           // usura credibile: grana, graffi fini, colature, battiscopa consumato
      c.setTransform(1, 0, 0, 1, 0, 0);
      const r = rng(seed + 900), W2 = w * K, H2 = h * K;
      for (let i = 0; i < W2 * H2 * 0.35; i++) { c.globalAlpha = 0.05 + r() * 0.07; c.fillStyle = r() > 0.5 ? '#000' : '#fff'; c.fillRect((r() * W2) | 0, (r() * H2) | 0, 1, 1); }
      for (let i = 0; i < 26; i++) { c.globalAlpha = 0.06 + r() * 0.1; c.fillStyle = '#0a0806'; const x = (r() * W2) | 0, y = (r() * H2) | 0; c.fillRect(x, y, 1, 6 + (r() * 40 | 0)); }
      for (let i = 0; i < 60; i++) { c.globalAlpha = 0.1 + r() * 0.14; c.fillStyle = r() > 0.6 ? '#d8d0bc' : '#0a0806'; c.fillRect((r() * W2) | 0, H2 - 1 - (r() * H2 * 0.12 | 0), 2 + (r() * 14 | 0), 1); }
      const g = c.createLinearGradient(0, H2 * 0.8, 0, H2); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,0.22)');
      c.globalAlpha = 1; c.fillStyle = g; c.fillRect(0, H2 * 0.8, W2, H2 * 0.2);
    }
    T[k] = finish(cv, true);
  }
  return T;
}

// targhetta con il numero della stanza (solo cifre, font a pixel 3x5)
const DIG = ['111101101101111', '010110010010111', '111001111100111', '111001111001111', '101101111001001', '111100111001111', '111100111101111', '111001001001001', '111101111101111', '111101111001111'];
export function makePlate() {
  const cv = document.createElement('canvas'); cv.width = 32; cv.height = 16;
  const c = cv.getContext('2d'), tex = finish(cv);
  return {
    tex,
    set(num) {
      P(c, '#6a5020', 0, 0, 32, 16); P(c, '#b9924a', 1, 1, 30, 14); P(c, '#1c140a', 2, 2, 28, 12);
      const s = String(num).slice(-3), x0 = 16 - (s.length * 8 - 2) / 2;
      for (let i = 0; i < s.length; i++) { const d = DIG[+s[i]] || DIG[0]; for (let p = 0; p < 15; p++) if (d[p] === '1') P(c, '#ecd9a0', x0 + i * 8 + (p % 3) * 2, 3 + ((p / 3) | 0) * 2, 2, 2); }
      tex.needsUpdate = true;
    }
  };
}
