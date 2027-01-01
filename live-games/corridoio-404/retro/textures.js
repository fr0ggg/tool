// Procedural textures drawn on canvas (no external images).
// Every draw function works in a 64x64 unit space; the canvas is scaled so the
// same drawing yields a tiny PS1 texture (64px) or a smoother one (256px).
import * as THREE from '../vendor/three.module.js';

function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a |= 0; a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function speckle(c, r, n, colors, alpha, size = 1) {
  for (let i = 0; i < n; i++) {
    c.globalAlpha = alpha * (0.4 + r() * 0.6);
    c.fillStyle = colors[(r() * colors.length) | 0];
    c.fillRect(r() * 64, r() * 64, size, size);
  }
  c.globalAlpha = 1;
}

function blotch(c, r, x, y, rad, color, alpha) {
  for (let i = 0; i < 14; i++) {
    c.globalAlpha = alpha * r();
    c.fillStyle = color;
    c.beginPath();
    c.ellipse(x + (r() - 0.5) * rad, y + (r() - 0.5) * rad, rad * (0.3 + r() * 0.6), rad * (0.3 + r() * 0.7), 0, 0, 7);
    c.fill();
  }
  c.globalAlpha = 1;
}

const DRAW = {
  // u: 1 m of wall (two wallpaper strips, seams at 0 and 32). v: full wall height 2.6 m.
  wall(c, r, k) {
    c.fillStyle = '#9c8a62'; c.fillRect(0, 0, 64, 64);
    // pinstripes + small motif
    for (let x = 0; x < 64; x += 4) { c.fillStyle = x % 8 ? '#94825a' : '#a6946c'; c.fillRect(x, 0, 1, 42); }
    c.fillStyle = '#7f7350';
    for (let y = 3; y < 40; y += 8) for (let x = 6; x < 64; x += 16) {
      const ox = (y / 8 | 0) % 2 ? 8 : 0;
      c.fillRect((x + ox) % 64, y, 2, 1); c.fillRect((x + ox) % 64 - 0, y + 1, 1, 2); c.fillRect((x + ox + 1) % 64, y - 1, 1, 1);
    }
    // wallpaper seams
    c.fillStyle = '#6e6243'; c.fillRect(0, 0, 1, 42); c.fillRect(32, 0, 1, 42);
    c.fillStyle = '#b3a279'; c.fillRect(1, 0, 1, 42); c.fillRect(33, 0, 1, 42);
    // water stains from the ceiling
    for (let i = 0; i < 5; i++) {
      const x = r() * 64, h = 4 + r() * 16;
      const g = c.createLinearGradient(0, 0, 0, h);
      g.addColorStop(0, 'rgba(58,48,30,0.55)'); g.addColorStop(1, 'rgba(58,48,30,0)');
      c.fillStyle = g; c.fillRect(x, 0, 2 + r() * 7, h);
    }
    blotch(c, r, 20, 26, 7, '#5c5034', 0.12);
    blotch(c, r, 50, 14, 5, '#5c5034', 0.12);
    // dado rail + dark wood panelling below (0.9 m), skirting board
    c.fillStyle = '#4a3222'; c.fillRect(0, 42, 64, 22);
    for (let x = 0; x < 64; x += 16) {
      c.fillStyle = '#3a2619'; c.fillRect(x, 44, 1, 18);
      c.fillStyle = '#573b28'; c.fillRect(x + 3, 46, 10, 13);
      c.fillStyle = '#4d3423'; c.fillRect(x + 4, 47, 8, 11);
    }
    c.fillStyle = '#6b4a31'; c.fillRect(0, 41, 64, 2);
    c.fillStyle = '#2c1c12'; c.fillRect(0, 43, 64, 1);
    c.fillStyle = '#2a1b12'; c.fillRect(0, 61, 64, 3);
    speckle(c, r, 260 * k, ['#3c3220', '#b8a880', '#6a5c3c'], 0.25);
  },
  // hotel carpet, 1 m tile
  carpet(c, r, k) {
    c.fillStyle = '#5a1f22'; c.fillRect(0, 0, 64, 64);
    c.fillStyle = '#6d2a28';
    for (let y = 0; y < 64; y += 16) for (let x = 0; x < 64; x += 16) {
      c.beginPath(); c.moveTo(x + 8, y + 1); c.lineTo(x + 15, y + 8); c.lineTo(x + 8, y + 15); c.lineTo(x + 1, y + 8); c.fill();
    }
    c.fillStyle = '#a07a3a';
    for (let y = 0; y < 64; y += 16) for (let x = 0; x < 64; x += 16) {
      c.fillRect(x + 7, y + 7, 2, 2); c.fillRect(x, y, 1, 1); c.fillRect(x + 15, y + 15, 1, 1);
      c.fillRect(x + 7, y + 2, 2, 1); c.fillRect(x + 7, y + 13, 2, 1); c.fillRect(x + 2, y + 7, 1, 2); c.fillRect(x + 13, y + 7, 1, 2);
    }
    // worn walking lane down the middle + grime
    const g = c.createLinearGradient(0, 0, 64, 0);
    g.addColorStop(0, 'rgba(20,8,8,0.35)'); g.addColorStop(0.35, 'rgba(120,90,70,0.16)');
    g.addColorStop(0.65, 'rgba(120,90,70,0.16)'); g.addColorStop(1, 'rgba(20,8,8,0.35)');
    c.fillStyle = g; c.fillRect(0, 0, 64, 64);
    blotch(c, r, 40, 30, 6, '#1f0c0c', 0.14);
    speckle(c, r, 500 * k, ['#3c1416', '#7a3a34', '#2a0e10'], 0.35);
  },
  // suspended ceiling tiles (0.5 m), 1 m texture
  ceiling(c, r, k) {
    c.fillStyle = '#9a9684'; c.fillRect(0, 0, 64, 64);
    c.fillStyle = '#6f6b5c';
    c.fillRect(0, 0, 64, 1); c.fillRect(0, 32, 64, 1); c.fillRect(0, 0, 1, 64); c.fillRect(32, 0, 1, 64);
    c.fillStyle = '#aaa694';
    c.fillRect(1, 1, 31, 1); c.fillRect(33, 33, 31, 1); c.fillRect(1, 33, 31, 1); c.fillRect(33, 1, 31, 1);
    blotch(c, r, 46, 16, 8, '#6a5a38', 0.16);
    blotch(c, r, 12, 50, 5, '#6a5a38', 0.14);
    speckle(c, r, 380 * k, ['#7d7968', '#b4b09e', '#66614f'], 0.4);
  },
  wood(c, r, k) {
    c.fillStyle = '#5e3f29'; c.fillRect(0, 0, 64, 64);
    for (let i = 0; i < 40; i++) {
      c.globalAlpha = 0.25; c.fillStyle = r() > 0.5 ? '#4a301f' : '#6f4c32';
      c.fillRect(r() * 64, 0, 1, 64);
    }
    c.globalAlpha = 1;
    speckle(c, r, 120 * k, ['#3a2416', '#7a5638'], 0.3);
  },
  // flat room door: two recessed panels, brass number plate, peephole. 64x64 maps onto 0.85 x 2.05 m
  door(c, r, k, num) {
    DRAW.wood(c, r, k);
    const panel = (x, y, w, h) => {
      c.fillStyle = '#33200f'; c.fillRect(x, y, w, h);
      c.fillStyle = '#553823'; c.fillRect(x + 2, y + 1, w - 4, h - 2);
      c.fillStyle = '#6a482e'; c.fillRect(x + 2, y + h - 2, w - 4, 1);
    };
    panel(9, 14, 46, 18); panel(9, 36, 46, 24);
    // number plate (numerals only: no words anywhere in the scene)
    c.fillStyle = '#2a1a0e'; c.fillRect(24, 3, 16, 8);
    c.fillStyle = '#b9924a'; c.fillRect(25, 4, 14, 6);
    c.fillStyle = '#2a1a0e';
    c.font = 'bold 6px monospace'; c.textAlign = 'center'; c.textBaseline = 'middle';
    c.fillText(String(num), 32, 7.4);
    // peephole
    c.fillStyle = '#1a120a'; c.fillRect(31, 11.5, 2, 1.5);
    // grubby hand-height wear
    blotch(c, r, 52, 34, 4, '#2a1a0e', 0.16);
  },
  frost(c, r, k) {
    c.clearRect(0, 0, 64, 64);
    c.fillStyle = 'rgba(214,226,220,0.30)'; c.fillRect(0, 0, 64, 64);
    for (let i = 0; i < 900 * k; i++) {
      c.fillStyle = r() > 0.5 ? `rgba(240,248,244,${0.1 + r() * 0.25})` : `rgba(90,110,104,${0.05 + r() * 0.2})`;
      c.fillRect(r() * 64, r() * 64, 1, 1);
    }
    // wired-glass grid, typical of stairwell fire doors
    c.fillStyle = 'rgba(40,52,50,0.28)';
    for (let i = 0; i < 64; i += 8) { c.fillRect(i, 0, 0.5, 64); c.fillRect(0, i, 64, 0.5); }
  },
  backdrop(c) {
    const g = c.createLinearGradient(0, 0, 0, 64);
    g.addColorStop(0, '#c9d6cc'); g.addColorStop(0.55, '#a9bab2'); g.addColorStop(1, '#5f706c');
    c.fillStyle = g; c.fillRect(0, 0, 64, 64);
    // stair railing shadow, very vague
    c.fillStyle = 'rgba(60,76,72,0.35)'; c.fillRect(0, 40, 64, 2);
    for (let x = 4; x < 64; x += 8) c.fillRect(x, 42, 1, 22);
  },
  // emergency exit pictogram (no words): running figure + arrow on green
  exit(c) {
    c.fillStyle = '#0f7a3c'; c.fillRect(0, 0, 64, 64);
    c.fillStyle = '#eafff0';
    c.fillRect(2, 6, 60, 52); c.fillStyle = '#12893f'; c.fillRect(4, 10, 56, 44);
    c.fillStyle = '#eafff0';
    // doorway
    c.fillRect(40, 14, 16, 36);
    // arrow
    c.fillRect(8, 29, 14, 6);
    c.beginPath(); c.moveTo(8, 22); c.lineTo(8, 42); c.lineTo(3, 32); c.fill();
    // figure
    c.fillStyle = '#12893f';
    c.beginPath(); c.arc(47, 20, 3.5, 0, 7); c.fill();
    c.lineWidth = 3.5; c.strokeStyle = '#12893f'; c.lineCap = 'round';
    c.beginPath(); c.moveTo(47, 25); c.lineTo(45, 36); c.lineTo(50, 42); c.lineTo(49, 48);
    c.moveTo(45, 36); c.lineTo(41, 41); c.lineTo(37, 41);
    c.moveTo(46, 28); c.lineTo(41, 31); c.moveTo(47, 28); c.lineTo(52, 32); c.stroke();
  },
  white(c) { c.fillStyle = '#fff'; c.fillRect(0, 0, 64, 64); },
  // knitted cardigan-ish cloth
  cloth(c, r, k) {
    c.fillStyle = '#fff'; c.fillRect(0, 0, 64, 64);
    c.fillStyle = 'rgba(0,0,0,0.12)';
    for (let x = 0; x < 64; x += 4) c.fillRect(x, 0, 1, 64);
    speckle(c, r, 200 * k, ['#000'], 0.12);
  },
};


// ---------------------------------------------------------------------------------
// Pixel-art texture set ("px", 128x128, unfiltered). Drawn pixel by pixel with solid
// colours from one small palette: no alpha blending, no gradients, ordered-dither fades.
// ---------------------------------------------------------------------------------
export const PX_PALETTE = {
  ink: '#14100f', woodDD: '#2b1b12', woodD: '#3d281a', wood: '#523624', woodL: '#684630', woodLL: '#83603f',
  sageDD: '#3c4436', sageD: '#505a47', sage: '#667159', sageL: '#7a8569', cream: '#a9a77f', nicotine: '#737554',
  wineDD: '#2f1015', wineD: '#4a1a1f', wine: '#642329', wineL: '#7d3335', gold: '#9a7a3c', goldL: '#caa85a', goldLL: '#ead28a',
  plasterD: '#5c5b4e', plasterM: '#737260', plaster: '#8a8976', plasterL: '#9d9c88', damp: '#6e6443', dampL: '#7e7756',
  knitL: '#ececec', knit: '#d2d2d2', knitD: '#b4b4b4', knitDD: '#989898',
};
const B4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
const dz = (x, y) => (B4[(x & 3) + (y & 3) * 4] + 0.5) / 16;
const DIGITS = { 0: '111101101101111', 1: '010110010010111', 2: '111001111100111', 3: '111001111001111', 4: '101101111001001',
  5: '111100111001111', 6: '111100111101111', 7: '111001010010010', 8: '111101111101111', 9: '111101111001111' };

function pxWood(c, r, P, x0, y0, w, h) {
  // flat veneer with sparse, long grain strokes: stays calm when a door is seen at a grazing angle
  c.fillStyle = P.wood; c.fillRect(x0, y0, w, h);
  for (let i = 0; i < w * h / 150; i++) {
    let x = x0 + (r() * w | 0), y = y0 + (r() * h | 0);
    const len = 14 + r() * 50 | 0;
    c.fillStyle = r() < 0.72 ? P.woodD : P.woodL;
    for (let k = 0; k < len && y < y0 + h; k++, y++) {
      if (r() < 0.04) x += r() < 0.5 ? -1 : 1;
      if (x >= x0 && x < x0 + w) c.fillRect(x, y, 1, 1);
    }
  }
  for (let i = 0; i < w * h / 4000; i++) {            // knots
    const kx = x0 + 4 + r() * (w - 8) | 0, ky = y0 + 4 + r() * (h - 8) | 0;
    c.fillStyle = P.woodD; c.fillRect(kx - 1, ky - 2, 3, 5); c.fillStyle = P.woodDD; c.fillRect(kx, ky - 1, 1, 3);
  }
}
// recessed panel with a 1px bevel
function pxPanel(c, P, x, y, w, h) {
  c.fillStyle = P.woodDD; c.fillRect(x, y, w, h);
  c.fillStyle = P.woodD; c.fillRect(x + 1, y + 1, w - 2, h - 2);
  c.fillStyle = P.wood; c.fillRect(x + 3, y + 3, w - 6, h - 6);
  c.fillStyle = P.woodLL; c.fillRect(x + 1, y + h - 2, w - 2, 1); c.fillRect(x + w - 2, y + 1, 1, h - 2);
  c.fillStyle = P.woodL; c.fillRect(x + 3, y + 3, w - 6, 1); c.fillRect(x + 3, y + 3, 1, h - 6);
}
// irregular stain with a dithered edge and a darker tide line
function pxStain(c, r, cx, cy, rx, ry, fill, ring, clip) {
  const ph = r() * 6.28, ph2 = r() * 6.28;
  for (let y = Math.floor(cy - ry - 2); y <= cy + ry + 2; y++) for (let x = Math.floor(cx - rx - 2); x <= cx + rx + 2; x++) {
    if (clip && !clip(x, y)) continue;
    const a = Math.atan2(y - cy, x - cx);
    const wob = 1 + 0.16 * Math.sin(a * 3 + ph) + 0.1 * Math.sin(a * 7 + ph2);
    const d = Math.hypot((x - cx) / rx, (y - cy) / ry) / wob;
    const X = ((x % 128) + 128) % 128, Y = ((y % 128) + 128) % 128;
    if (d < 0.78) { if (dz(x, y) < 0.8 - d * 0.5) { c.fillStyle = fill; c.fillRect(X, Y, 1, 1); } }
    else if (d < 1) { if (dz(x, y) < 0.72) { c.fillStyle = ring; c.fillRect(X, Y, 1, 1); } }
  }
}

const DRAWPX = {
  // 128 px = 1 m wide (two wallpaper drops, seams at 0 and 64) x 2.6 m tall
  wall(c, r, P) {
    const PAPER = 83;
    c.fillStyle = P.sage; c.fillRect(0, 0, 128, PAPER);
    for (let x = 0; x < 128; x++) {
      const drop = x < 64 ? 0 : 3;                        // pattern does not line up across the seam
      const sx = x % 16;
      if (sx === 0 || sx === 15) { c.fillStyle = P.sageL; c.fillRect(x, 0, 1, PAPER); }
      if (sx === 7 || sx === 8) { c.fillStyle = P.sageD; for (let y = 0; y < PAPER; y++) if ((y + drop) % 4 < 2) c.fillRect(x, y, 1, 1); }
    }
    const motif = ['..X..', '.XXX.', 'XX.XX', '.XXX.', '..X..', '..X..', '.X.X.'];
    c.fillStyle = P.cream;
    for (let gy = -1; gy < 6; gy++) for (let gx = 0; gx < 8; gx++) {
      const drop = gx >= 4 ? 3 : 0, ox = gx * 16 + 1 + (gy & 1 ? 8 : 0), oy = gy * 16 + 5 + drop;
      motif.forEach((row, j) => [...row].forEach((ch, i) => { const y = oy + j; if (ch === 'X' && y >= 0 && y < PAPER) c.fillRect((ox + i) % 128, y, 1, 1); }));
    }
    // seams: dark gap, lifted light edge, a little peeling at the top
    for (const sx of [0, 64]) {
      c.fillStyle = P.sageDD; c.fillRect(sx, 0, 1, PAPER); c.fillStyle = P.sageL; c.fillRect(sx + 1, 0, 1, PAPER);
      c.fillStyle = P.sageDD; c.fillRect(sx + 1, 0, 1, 5 + r() * 6 | 0); c.fillStyle = P.cream; c.fillRect(sx + 2, 0, 1, 3 + r() * 4 | 0);
    }
    // water running down from the ceiling
    for (let i = 0; i < 6; i++) {
      const x0 = r() * 128 | 0, w = 3 + r() * 8 | 0, len = 10 + r() * 38 | 0;
      for (let y = 0; y < len; y++) for (let x = 0; x < w; x++) {
        const edge = x === 0 || x === w - 1, fade = y / len;
        const wv = Math.round(Math.sin(y * 0.3 + i) * 1.2);
        if (dz(x + x0, y) > fade * fade) { c.fillStyle = edge ? P.sageDD : P.sageD; c.fillRect((x0 + x + wv + 128) % 128, y, 1, 1); }
      }
    }
    const inPaper = (x, y) => y >= 0 && y < PAPER;
    pxStain(c, r, 40, 52, 11, 8, P.nicotine, P.sageD, inPaper);
    pxStain(c, r, 100, 30, 8, 10, P.nicotine, P.sageD, inPaper);
    pxStain(c, r, 84, 70, 6, 5, P.sageD, P.sageDD, inPaper);
    // dado rail, wood panelling, skirting
    pxWood(c, r, P, 0, PAPER, 128, 128 - PAPER);
    for (let x = 0; x < 128; x += 32) pxPanel(c, P, x + 3, PAPER + 7, 26, 30);
    c.fillStyle = P.woodLL; c.fillRect(0, PAPER - 1, 128, 1);
    c.fillStyle = P.woodL; c.fillRect(0, PAPER, 128, 2);
    c.fillStyle = P.woodDD; c.fillRect(0, PAPER + 2, 128, 1);
    c.fillStyle = P.woodL; c.fillRect(0, 121, 128, 1);
    c.fillStyle = P.woodD; c.fillRect(0, 122, 128, 6);
    c.fillStyle = P.woodDD; c.fillRect(0, 126, 128, 2);
    for (let i = 0; i < 26; i++) { c.fillStyle = r() > 0.5 ? P.woodL : P.ink; c.fillRect(r() * 128 | 0, 118 + r() * 9 | 0, 1 + r() * 3 | 0, 1); }   // scuffs
  },
  // one tile spans the corridor width: borders along both edges, diamond lattice between
  carpet(c, r, P) {
    c.fillStyle = P.wine; c.fillRect(0, 0, 128, 128);
    for (let y = 0; y < 128; y++) for (let x = 0; x < 128; x++) {
      const u = (x + y) % 32, v = (x - y + 128) % 32;
      if (u === 0 || v === 0) { c.fillStyle = P.gold; c.fillRect(x, y, 1, 1); }
      else if (u === 1 || v === 1 || u === 31 || v === 31) { c.fillStyle = P.wineD; c.fillRect(x, y, 1, 1); }
    }
    for (let gy = 0; gy < 8; gy++) for (let gx = 0; gx < 8; gx++) {
      const x = gx * 16, y = gy * 16;
      if ((gx + gy) % 2 === 0) {           // rosette on lattice crossings
        c.fillStyle = P.gold; c.fillRect(x - 2, y - 1, 5, 3); c.fillRect(x - 1, y - 2, 3, 5);
        c.fillStyle = P.goldL; c.fillRect(x - 1, y - 1, 3, 3); c.fillStyle = P.wineD; c.fillRect(x, y, 1, 1);
        if (x === 0) { c.fillStyle = P.gold; c.fillRect(126, y - 1, 2, 3); c.fillStyle = P.goldL; c.fillRect(127, y - 1, 1, 3); }
        if (y === 0) { c.fillStyle = P.gold; c.fillRect(x - 1, 126, 3, 2); c.fillStyle = P.goldL; c.fillRect(x - 1, 127, 3, 1); }
      } else {                             // small flower inside each diamond
        c.fillStyle = P.wineL; c.fillRect(x - 2, y - 1, 5, 3); c.fillRect(x - 1, y - 2, 3, 5);
        c.fillStyle = P.wineD; c.fillRect(x, y, 1, 1);
      }
    }
    // border bands
    for (const [x0, flip] of [[0, 1], [117, -1]]) {
      c.fillStyle = P.wineD; c.fillRect(x0, 0, 11, 128);
      const gx = flip > 0 ? 9 : 118, ix = flip > 0 ? 4 : 123;
      c.fillStyle = P.gold; c.fillRect(gx, 0, 1, 128); c.fillStyle = P.wineDD; c.fillRect(gx - flip, 0, 1, 128);
      c.fillStyle = P.gold; for (let y = 2; y < 128; y += 8) { c.fillRect(ix - 1, y, 3, 1); c.fillRect(ix, y - 1, 1, 3); }
    }
    // worn walking lane + dark stains
    for (let y = 0; y < 128; y++) for (let x = 30; x < 98; x++) {
      const k = 1 - Math.abs(x - 64) / 34;
      if (r() < k * 0.16 && dz(x, y) < 0.5) { c.fillStyle = P.wineL; c.fillRect(x, y, 1, 1); }
    }
    pxStain(c, r, 78, 40, 10, 7, P.wineD, P.wineDD);
    pxStain(c, r, 36, 96, 7, 9, P.wineD, P.wineDD);
    for (let i = 0; i < 160; i++) { c.fillStyle = r() > 0.5 ? P.wineD : P.wineDD; c.fillRect(r() * 128 | 0, r() * 128 | 0, 1, 1); }
  },
  // 2 x 2 mineral-fibre tiles
  ceiling(c, r, P) {
    c.fillStyle = P.plaster; c.fillRect(0, 0, 128, 128);
    for (let i = 0; i < 620; i++) { c.fillStyle = r() > 0.35 ? P.plasterM : P.plasterL; c.fillRect(r() * 128 | 0, r() * 128 | 0, 1, 1); }
    for (let i = 0; i < 90; i++) { c.fillStyle = P.plasterD; c.fillRect(r() * 128 | 0, r() * 128 | 0, 1, 1); }
    pxStain(c, r, 92, 34, 17, 12, P.dampL, P.damp);
    pxStain(c, r, 99, 38, 7, 5, P.damp, P.plasterD);
    pxStain(c, r, 26, 98, 10, 9, P.dampL, P.damp);
    for (const o of [0, 64]) {
      c.fillStyle = P.plasterD; c.fillRect(o, 0, 1, 128); c.fillRect(0, o, 128, 1);
      c.fillStyle = P.plasterL; c.fillRect(o + 1, 0, 1, 128); c.fillRect(0, o + 1, 128, 1);
      c.fillStyle = P.plasterM; c.fillRect((o + 127) % 128, 0, 1, 128); c.fillRect(0, (o + 127) % 128, 128, 1);
    }
  },
  wood(c, r, P) { pxWood(c, r, P, 0, 0, 128, 128); },
  // room door 0.85 x 2.05 m with brass number plate (numerals only)
  door(c, r, P, num) {
    pxWood(c, r, P, 0, 0, 128, 128);
    pxPanel(c, P, 16, 30, 96, 34); pxPanel(c, P, 16, 72, 96, 48);
    c.fillStyle = P.woodDD; c.fillRect(0, 0, 1, 128); c.fillRect(127, 0, 1, 128);
    // plate
    c.fillStyle = P.woodDD; c.fillRect(50, 8, 28, 14);
    c.fillStyle = P.gold; c.fillRect(51, 9, 26, 12);
    c.fillStyle = P.goldL; c.fillRect(52, 10, 24, 10);
    c.fillStyle = P.goldLL; c.fillRect(52, 10, 24, 1); c.fillRect(52, 10, 1, 10);
    c.fillStyle = P.ink; c.fillRect(53, 11, 1, 1); c.fillRect(74, 11, 1, 1); c.fillRect(53, 18, 1, 1); c.fillRect(74, 18, 1, 1);
    const str = String(num), x0 = 64 - str.length * 4 + 0;
    [...str].forEach((ch, k) => [...DIGITS[ch]].forEach((b, i) => { if (b === '1') c.fillRect(x0 + k * 8 + (i % 3) * 2, 11 + ((i / 3) | 0) * 1.6 | 0, 2, 2); }));
    // peephole
    c.fillStyle = P.ink; c.fillRect(62, 24, 4, 3); c.fillStyle = P.goldL; c.fillRect(63, 24, 2, 1);
    // hand grime by the handle side (solid smudge, no dither: it is seen at grazing angles), kick scuffs at the bottom
    c.fillStyle = P.woodD; c.fillRect(116, 60, 9, 16); c.fillRect(114, 64, 2, 8);
    c.fillStyle = P.woodDD; c.fillRect(119, 64, 5, 8);
    for (let i = 0; i < 22; i++) { c.fillStyle = r() > 0.4 ? P.woodLL : P.woodDD; c.fillRect(8 + r() * 110 | 0, 121 + r() * 6 | 0, 2 + r() * 6 | 0, 1); }
  },
  // knit, kept near-white so materials can tint it
  cloth(c, r, P) {
    c.fillStyle = P.knitL; c.fillRect(0, 0, 128, 128);
    for (let y = 0; y < 128; y++) for (let x = 0; x < 128; x++) {
      const cx = x % 8, cy = y % 8;
      const v = cx < 4 ? (cx + cy) % 8 : (7 - cx + cy) % 8;
      if (v === 0) { c.fillStyle = P.knitD; c.fillRect(x, y, 1, 1); } else if (v === 1) { c.fillStyle = P.knit; c.fillRect(x, y, 1, 1); }
      if (cx === 0 && cy % 2) { c.fillStyle = P.knitDD; c.fillRect(x, y, 1, 1); }
    }
  },
  // soft round blob with ordered-dither falloff, for fake contact shadows
  shadow(c) {
    c.clearRect(0, 0, 128, 128);
    const img = c.getImageData(0, 0, 128, 128);
    for (let y = 0; y < 128; y++) for (let x = 0; x < 128; x++) {
      const d = Math.hypot(x - 63.5, y - 63.5) / 63;
      const a = Math.max(0, 1 - d); const i = (y * 128 + x) * 4;
      img.data[i + 3] = Math.round(255 * Math.min(1, a * a * 1.6));
    }
    c.putImageData(img, 0, 0);
  },
};

// Any canvas drawing -> unfiltered repeating texture (also used for per-figure face textures).
export function canvasTexture(size, draw, height = size) {
  const cv = document.createElement('canvas');
  cv.width = size; cv.height = height;
  const c = cv.getContext('2d', { willReadFrequently: true });
  c.imageSmoothingEnabled = false;
  draw(c, cv);
  const t = new THREE.CanvasTexture(cv);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  // crisp pixels up close, mip-mapped far away so grazing walls do not shimmer on stream
  t.magFilter = THREE.NearestFilter; t.minFilter = THREE.LinearMipmapLinearFilter; t.generateMipmaps = true;
  return t;
}

export function makeTextures() {
  const T = {};
  const defs = {
    wall: ['wall', 11], carpet: ['carpet', 23], ceiling: ['ceiling', 31], wood: ['wood', 47],
    doorA: ['door', 53, 12], doorB: ['door', 59, 14], frost: ['frost', 61], backdrop: ['backdrop', 1],
    exit: ['exit', 1], white: ['white', 1], cloth: ['cloth', 71],
  };
  for (const key in defs) {
    const [fn, seed, arg] = defs[key];
    T[key] = {};
    for (const [lod, size] of [['low', 64], ['hi', 256]]) {
      const cv = document.createElement('canvas');
      cv.width = cv.height = size;
      const c = cv.getContext('2d');
      c.imageSmoothingEnabled = false;
      c.scale(size / 64, size / 64);
      DRAW[fn](c, rng(seed), size / 64, arg);
      const t = new THREE.CanvasTexture(cv);
      t.wrapS = t.wrapT = THREE.RepeatWrapping;
      if (lod === 'low') { t.magFilter = t.minFilter = THREE.NearestFilter; t.generateMipmaps = false; }
      else { t.magFilter = THREE.LinearFilter; t.minFilter = THREE.LinearMipmapLinearFilter; t.anisotropy = 4; }
      T[key][lod] = t;
    }
    T[key].px = T[key].low;          // overridden below where a pixel-art version exists
  }
  // "px" lod: hand-pixelled 128 px textures with a limited palette (used by style 8)
  const pxDefs = { wall: ['wall', 111], carpet: ['carpet', 123], ceiling: ['ceiling', 131], wood: ['wood', 147],
    doorA: ['door', 153, 12], doorB: ['door', 159, 14], cloth: ['cloth', 171], shadow: ['shadow', 1] };
  for (const key in pxDefs) {
    const [fn, seed, arg] = pxDefs[key];
    const t = canvasTexture(128, (c) => DRAWPX[fn](c, rng(seed), PX_PALETTE, arg));
    if (!T[key]) T[key] = { low: t, hi: t };
    T[key].px = t;
  }
  return T;
}
