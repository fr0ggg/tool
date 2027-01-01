// Style 1: "Pixel art sporco 2.5D". Not the 3D scene: flat shapes painted back-to-front
// on a 270x480 canvas (end wall+figure / corridor shell / props / lantern foreground),
// shifted by a tiny camera offset for parallax, then snapped to a 24-colour grimy
// palette with a coarse 2x2 checker dither.
import { HW, H, L, CAM_Y, FOV, DOOR, SIDE, LAMP_Z, FIG_Z, LANTERN } from './layout.js';

const W = 270, HH = 480;
const PAL = ['#07060a', '#14111a', '#221b22', '#34262a', '#4a3228', '#63432e', '#80593a', '#a07848', '#c69a58', '#e8c678', '#fff0b0',
  '#3a1517', '#5a1f22', '#7d2e2a', '#b03a28',
  '#26322e', '#3f544c', '#66806f', '#96ad9c', '#c9d6c4', '#eef4e6',
  '#1f5a36', '#38b06a', '#6b6450'].map((h) => [parseInt(h.slice(1, 3), 16), parseInt(h.slice(3, 5), 16), parseInt(h.slice(5, 7), 16)]);

function buildLUT() {
  const lut = new Uint8Array(32768);
  for (let r = 0; r < 32; r++) for (let g = 0; g < 32; g++) for (let b = 0; b < 32; b++) {
    const R = r * 8 + 4, G = g * 8 + 4, B = b * 8 + 4;
    let best = 1e9, bi = 0;
    for (let i = 0; i < PAL.length; i++) {
      const dr = R - PAL[i][0], dg = G - PAL[i][1], db = B - PAL[i][2];
      const d = dr * dr * 0.9 + dg * dg * 1.2 + db * db * 0.7;
      if (d < best) { best = d; bi = i; }
    }
    lut[(r << 10) | (g << 5) | b] = bi;
  }
  return lut;
}

export function createPixel2D(canvas) {
  canvas.width = W; canvas.height = HH;
  const out = canvas.getContext('2d');
  const off = document.createElement('canvas'); off.width = W; off.height = HH;
  const c = off.getContext('2d', { willReadFrequently: true });
  const lut = buildLUT();
  const f = (HH / 2) / Math.tan(FOV / 2 * Math.PI / 180);
  const hsh = (n) => { const s = Math.sin(n * 91.7) * 43758.5453; return s - Math.floor(s); };
  let cx = 0, cy = 0, A = null;

  const P = (x, y, d) => [W / 2 + (x - cx) / d * f, HH / 2 - (y - CAM_Y - cy) / d * f];
  // light at a world point (same falloff as the 3D material)
  function light(x, y, d, k = 0.75) {
    const lx = LANTERN[0] + cx, ly = CAM_Y + LANTERN[1] + 0.09, ld = -LANTERN[2];
    const r1 = (x - lx) ** 2 + (y - ly) ** 2 + (d - ld) ** 2;
    const r2 = x ** 2 + (y - (H - 0.22)) ** 2 + (d - LAMP_Z) ** 2;
    const a = k * A.flick / (1 + 0.16 * r1), b = 0.6 * A.lamp / (1 + 0.9 * r2);
    return [0.055 + 1.5 * a + 0.5 * b, 0.06 + 1.02 * a + 0.6 * b, 0.08 + 0.58 * a + 0.5 * b];
  }
  const shade = (rgb, l) => `rgb(${Math.min(255, rgb[0] * l[0]) | 0},${Math.min(255, rgb[1] * l[1]) | 0},${Math.min(255, rgb[2] * l[2]) | 0})`;
  function poly(pts, rgb, k) {
    let mx = 0, my = 0, md = 0;
    for (const p of pts) { mx += p[0]; my += p[1]; md += p[2]; }
    const n = pts.length;
    c.fillStyle = typeof rgb === 'string' ? rgb : shade(rgb, light(mx / n, my / n, md / n, k));
    c.beginPath();
    pts.forEach((p, i) => { const s = P(p[0], p[1], p[2]); i ? c.lineTo(s[0], s[1]) : c.moveTo(s[0], s[1]); });
    c.fill();
  }
  // quads on: end plane (constant d), side wall (constant x), floor/ceiling (constant y)
  const qz = (x0, x1, y0, y1, d, rgb, k) => poly([[x0, y0, d], [x1, y0, d], [x1, y1, d], [x0, y1, d]], rgb, k);
  const qx = (x, d0, d1, y0, y1, rgb, k) => poly([[x, y0, d0], [x, y0, d1], [x, y1, d1], [x, y1, d0]], rgb, k);
  const qy = (y, x0, x1, d0, d1, rgb, k) => poly([[x0, y, d0], [x1, y, d0], [x1, y, d1], [x0, y, d1]], rgb, k);

  const C = {
    paperA: [160, 142, 100], paperB: [150, 132, 92], seam: [100, 88, 60], stain: [96, 82, 52],
    dado: [78, 52, 35], dadoIn: [88, 60, 40], rail: [112, 78, 52], skirt: [44, 28, 19],
    carpetA: [92, 32, 35], carpetB: [112, 44, 42], gold: [168, 128, 62],
    ceilA: [156, 152, 134], ceilB: [144, 140, 122], ceilStain: [128, 122, 100],
    frame: [52, 38, 30], door: [98, 66, 43], panel: [74, 48, 30], brass: [196, 156, 80],
    endDoor: [80, 64, 44], red: [196, 38, 28], black: [18, 16, 16], radiator: [190, 185, 164],
  };

  function endWall(t) {
    const D = DOOR, d = L;
    qz(-HW, HW, 0.9, H, d, C.paperA); qz(-HW, HW, 0, 0.9, d, C.dado); qz(-HW, HW, 0.86, 0.93, d, C.rail);
    qz(-D.hw - 0.08, D.hw + 0.08, 0, D.h + 0.08, d, C.frame);
    qz(-D.hw, D.hw, 0, D.h, d, C.endDoor);
    // lit stairwell through the glass, in flat bands
    const bands = [[201, 214, 204], [178, 194, 184], [150, 168, 160], [116, 134, 128]];
    const wh = D.winY1 - D.winY0;
    bands.forEach((b, i) => qz(-D.winHW, D.winHW, D.winY1 - wh * (i + 1) / 4, D.winY1 - wh * i / 4, d,
      `rgb(${b.map((v) => v * (0.8 + 0.04 * A.lamp) | 0)})`));
    // the person, clipped to the window
    const a = P(-D.winHW, D.winY1, d), b = P(D.winHW, D.winY0, d);
    c.save();
    c.beginPath(); c.rect(a[0], a[1], b[0] - a[0], b[1] - a[1]); c.clip();
    const fd = L + FIG_Z, s = f / fd;
    c.setTransform(s, 0, 0, -s, W / 2 - cx * s + (-0.03 + A.sway * 0.012) * s, HH / 2 + (CAM_Y + cy) * s);
    const dim = 0.27 + 0.06 * A.flick;
    const col = (r, g, bb) => `rgb(${r * dim | 0},${g * dim | 0},${bb * dim | 0})`;
    const cloth = col(100, 116, 138), clothD = col(78, 92, 112), skin = col(300, 240, 205), hair = col(30, 24, 22);
    const br = 1 + A.breathe * 0.012;
    c.lineCap = 'round'; c.lineJoin = 'round';
    // hanging arm (a bit too long)
    c.strokeStyle = clothD; c.lineWidth = 0.1;
    c.beginPath(); c.moveTo(-0.24, 1.4); c.lineTo(-0.3, 1.06); c.lineTo(-0.29, 0.7); c.stroke();
    // torso
    c.fillStyle = cloth;
    c.beginPath(); c.moveTo(-0.24 * br, 0.8); c.lineTo(0.24 * br, 0.8); c.lineTo(0.28 * br, 1.38); c.lineTo(0.2, 1.47 * br);
    c.lineTo(-0.2, 1.47 * br); c.lineTo(-0.28 * br, 1.38); c.fill();
    c.fillStyle = clothD; c.fillRect(-0.012, 0.8, 0.024, 0.6);
    // neck + head, tilted too far
    c.save(); c.translate(0, 1.43 * br); c.rotate(A.tilt);
    c.fillStyle = col(176, 142, 124); c.fillRect(-0.055, -0.03, 0.11, 0.2);
    c.fillStyle = skin; c.beginPath(); c.ellipse(0, 0.245, 0.106, 0.135, 0, 0, 7); c.fill();
    c.fillStyle = hair; c.beginPath(); c.ellipse(0, 0.325, 0.112, 0.07, 0, 0, 7); c.fill();
    c.fillRect(-0.112, 0.26, 0.024, 0.07); c.fillRect(0.088, 0.26, 0.024, 0.07);
    c.fillStyle = `rgb(${[225, 235, 210].map((v) => v * (0.8 + 0.1 * A.flick) | 0)})`;
    const eh = 0.028 * A.blink;
    c.fillRect(-0.055, 0.236, 0.03, eh); c.fillRect(0.025, 0.236, 0.03, eh);
    c.fillStyle = col(50, 24, 24); c.fillRect(-0.043, 0.162, 0.086, 0.015);
    c.restore();
    // raised, knocking arm
    const kx = -A.knock * 0.012, ky = A.knock * 0.02;
    c.strokeStyle = clothD; c.lineWidth = 0.115;
    c.beginPath(); c.moveTo(0.23, 1.4); c.lineTo(0.37, 1.17); c.stroke();
    c.strokeStyle = cloth; c.lineWidth = 0.1;
    c.beginPath(); c.moveTo(0.37, 1.17); c.lineTo(0.315 + kx, 1.66 + ky); c.stroke();
    c.fillStyle = skin; c.beginPath(); c.ellipse(0.305 + kx, 1.775 + ky, 0.056, 0.062, 0, 0, 7); c.fill();
    c.fillStyle = col(160, 128, 112); c.fillRect(0.262 + kx, 1.75 + ky, 0.086, 0.012);
    c.restore();
    // frosted wired glass over everything behind it
    c.fillStyle = 'rgba(206,220,212,0.26)'; c.fillRect(a[0], a[1], b[0] - a[0], b[1] - a[1]);
    c.fillStyle = 'rgba(30,44,40,0.22)';
    for (let x = -D.winHW + 0.1; x < D.winHW; x += 0.1) { const p = P(x, 0, d); c.fillRect(Math.round(p[0]), a[1], 1, b[1] - a[1]); }
    for (let y = D.winY0 + 0.1; y < D.winY1; y += 0.1) { const p = P(0, y, d); c.fillRect(a[0], Math.round(p[1]), b[0] - a[0], 1); }
    for (let i = 0; i < 90; i++) {           // frost grain, fixed to the glass
      const p = P(-D.winHW + hsh(i) * 2 * D.winHW, D.winY0 + hsh(i + 200.5) * wh, d);
      c.fillStyle = i % 2 ? 'rgba(240,248,240,0.35)' : 'rgba(40,56,52,0.25)';
      c.fillRect(p[0] | 0, p[1] | 0, 1, 1);
    }
    // beading
    const fr = 0.022;
    qz(-D.winHW - fr, -D.winHW + fr, D.winY0, D.winY1, d, C.frame); qz(D.winHW - fr, D.winHW + fr, D.winY0, D.winY1, d, C.frame);
    qz(-D.winHW - fr, D.winHW + fr, D.winY0 - fr, D.winY0 + fr, d, C.frame); qz(-D.winHW - fr, D.winHW + fr, D.winY1 - fr, D.winY1 + fr, d, C.frame);
    // kick plate, handle
    qz(-D.hw + 0.06, D.hw - 0.06, 0.03, 0.25, d, C.brass, 0.6);
    qz(D.hw - 0.1, D.hw - 0.05, 0.85, 1.01, d, C.brass); qz(D.hw - 0.19, D.hw - 0.05, 0.935, 0.965, d, C.brass, 1.1);
    // exit pictogram sign
    qz(-0.22, 0.22, 2.26, 2.48, d, 'rgb(20,70,40)');
    const g = 0.85 + 0.15 * Math.sin(t * 3);
    qz(-0.2, 0.2, 2.28, 2.46, d, `rgb(${40 * g | 0},${190 * g | 0},${105 * g | 0})`);
    qz(0.06, 0.16, 2.3, 2.44, d, 'rgb(236,248,232)');
    qz(-0.13, 0.0, 2.355, 2.385, d, 'rgb(236,248,232)');
    poly([[-0.17, 2.37, d], [-0.12, 2.42, d], [-0.12, 2.32, d]], 'rgb(236,248,232)');
    qz(0.1, 0.125, 2.33, 2.41, d, 'rgb(30,120,66)');
  }

  function shell() {
    const step = 0.4;
    // carpet
    for (let d = L - step; d > 1.2; d -= step) for (let i = 0; i < 4; i++) {
      const x0 = -HW + i * step, odd = (Math.round(d / step) + i) % 2;
      qy(0, x0, x0 + step, d, d + step, odd ? C.carpetA : C.carpetB, 0.9);
      qy(0, x0 + 0.15, x0 + 0.25, d + 0.15, d + 0.25, C.gold, 1.5);
    }
    qy(0, -HW, -HW + 0.1, 1.2, L, [50, 18, 20], 0.6); qy(0, HW - 0.1, HW, 1.2, L, [50, 18, 20], 0.6);
    // ceiling tiles
    for (let d = L - step; d > 1.2; d -= step) for (let i = 0; i < 4; i++) {
      const x0 = -HW + i * step, id = Math.round(d / step) * 4 + i;
      qy(H, x0, x0 + step, d, d + step, id % 3 ? C.ceilA : C.ceilB, 0.8);
      if (hsh(id + 3.3) > 0.72) qy(H, x0 + 0.08, x0 + 0.3, d + 0.1, d + 0.32, C.ceilStain, 0.8);
      qy(H, x0, x0 + 0.02, d, d + step, [96, 92, 80], 0.8);
    }
    // ceiling lamp
    const lp = P(0, H - 0.05, LAMP_Z), lr = 0.17 * f / LAMP_Z;
    c.fillStyle = 'rgb(70,66,56)'; c.beginPath(); c.ellipse(lp[0], lp[1] - 1, lr * 1.12, lr * 0.5, 0, 0, 7); c.fill();
    const lv = 0.45 + 0.55 * A.lamp;
    c.fillStyle = `rgb(${225 * lv | 0},${232 * lv | 0},${196 * lv | 0})`;
    c.beginPath(); c.ellipse(lp[0], lp[1] + 1, lr, lr * 0.42, 0, 0, 7); c.fill();
    // walls: wallpaper strips with seams and water stains, wood dado below
    const ws = 0.265;
    for (const sgn of [-1, 1]) {
      const x = sgn * HW;
      for (let d = L - ws; d > 1.2; d -= ws) {
        const id = Math.round(d / ws) + (sgn > 0 ? 50 : 0);
        qx(x, d, d + ws, 0.9, H, id % 2 ? C.paperA : C.paperB, 0.62);
        if (id % 2 === 0) qx(x, d, d + 0.018, 0.9, H, C.seam, 0.62);
        if (hsh(id) > 0.55) qx(x, d + 0.03, d + 0.03 + 0.2 * hsh(id + 1.5), H - 0.15 - 0.7 * hsh(id + 7.7), H, C.stain, 0.62);
        qx(x, d, d + ws, 0.1, 0.88, C.dado, 0.62);
        qx(x, d + 0.045, d + ws - 0.045, 0.2, 0.78, C.dadoIn, 0.62);
        qx(x, d, d + ws, 0.86, 0.93, C.rail, 0.7);
        qx(x, d, d + ws, 0, 0.1, C.skirt, 0.62);
      }
    }
  }

  function sideDoor(sgn, zc, plateSeed) {
    const x = sgn * (HW - 0.004), z0 = zc - SIDE.w / 2, z1 = zc + SIDE.w / 2;
    qx(x, z0 - 0.07, z1 + 0.07, 0, SIDE.h + 0.08, C.frame, 0.6);
    qx(x, z0, z1, 0, SIDE.h, C.door, 0.68);
    qx(x, z0 + 0.12, z1 - 0.12, 0.16, 0.86, C.panel, 0.68);
    qx(x, z0 + 0.12, z1 - 0.12, 1.0, 1.6, C.panel, 0.68);
    qx(x, zc - 0.11, zc + 0.11, 1.74, 1.88, C.brass, 0.8);           // number plate
    qx(x, zc - 0.07, zc - 0.03, 1.77, 1.85, C.frame, 0.5);           // two dark "digits", unreadable on purpose
    qx(x, zc + 0.02 + 0.01 * plateSeed, zc + 0.07, 1.77, 1.85, C.frame, 0.5);
    qx(x - sgn * 0.03, z1 - 0.13, z1 - 0.07, 0.96, 1.04, C.brass, 1.0);   // knob
  }

  function props() {
    sideDoor(-1, SIDE.leftZ, 0); sideDoor(1, SIDE.rightZ, 1);
    // radiator (left wall, far)
    const rx = -HW + 0.05;
    qx(rx, 3.42, 4.02, 0.2, 0.75, C.radiator, 0.7);
    for (let d = 3.42; d < 4.02; d += 0.085) qx(rx, d, d + 0.022, 0.2, 0.75, [110, 106, 94], 0.7);
    qx(rx, 3.4, 4.04, 0.14, 0.2, [120, 116, 100], 0.7);
    // fire extinguisher (right wall, near)
    const ex = HW - 0.1, ed = 2.45;
    qz(ex - 0.02, ex + 0.1, 0.9, 1.06, ed, C.black);
    qz(ex - 0.075, ex + 0.075, 0.77, 1.2, ed, C.red, 0.9);
    qz(ex - 0.05, ex + 0.05, 1.2, 1.24, ed, C.red, 0.9);
    qz(ex - 0.075, ex - 0.04, 0.77, 1.2, ed, [240, 90, 60], 0.9);
    qz(ex - 0.03, ex + 0.03, 1.24, 1.33, ed, C.black);
    qz(ex - 0.09, ex + 0.03, 1.31, 1.345, ed, C.black);
    qz(ex - 0.075, ex + 0.075, 0.9, 1.0, ed, [220, 200, 170], 0.8);   // blank label band
  }

  function lantern(t) {
    const s = f / -LANTERN[2];
    const bx = W / 2 + LANTERN[0] * s - cx * 90 + Math.sin(t * 0.9) * 0.8, by = HH / 2 - LANTERN[1] * s + cy * 90;
    const R = (x, y, w, h, col) => { c.fillStyle = col; c.fillRect(Math.round(bx + x * s), Math.round(by - (y + h) * s), Math.round(w * s), Math.round(h * s)); };
    const fl = A.flick;
    // warm glow
    const g = c.createRadialGradient(bx, by - 0.075 * s, 2, bx, by - 0.075 * s, 120);
    g.addColorStop(0, `rgba(255,180,80,${0.42 * fl})`); g.addColorStop(0.4, `rgba(255,140,50,${0.12 * fl})`); g.addColorStop(1, 'rgba(255,120,40,0)');
    c.globalCompositeOperation = 'lighter'; c.fillStyle = g; c.fillRect(0, 0, W, HH); c.globalCompositeOperation = 'source-over';
    R(-0.07, -0.02, 0.14, 0.04, 'rgb(26,20,18)');
    R(-0.047, 0.015, 0.094, 0.12, `rgb(${255 * fl | 0},${205 * fl | 0},${110 * fl | 0})`);
    R(-0.02, 0.03, 0.04, 0.075, `rgb(255,${246 * fl | 0},${190 * fl | 0})`);
    R(-0.056, 0.015, 0.012, 0.12, 'rgb(26,20,18)'); R(0.044, 0.015, 0.012, 0.12, 'rgb(26,20,18)');
    R(-0.068, 0.135, 0.136, 0.022, 'rgb(34,26,22)'); R(-0.045, 0.157, 0.09, 0.022, 'rgb(26,20,18)'); R(-0.02, 0.179, 0.04, 0.016, 'rgb(26,20,18)');
    c.strokeStyle = 'rgb(40,32,28)'; c.lineWidth = 2;
    c.beginPath(); c.ellipse(bx, by - 0.235 * s, 0.045 * s, 0.05 * s, 0, 0, 7); c.stroke();
  }

  const B2 = [0, 2, 3, 1];
  function quantize() {
    const img = c.getImageData(0, 0, W, HH), d = img.data;
    for (let y = 0, i = 0; y < HH; y++) for (let x = 0; x < W; x++, i += 4) {
      const o = (B2[(x & 1) + (y & 1) * 2] - 1.5) * 9;
      let r = d[i] + o, g = d[i + 1] + o, b = d[i + 2] + o;
      r = r < 0 ? 0 : r > 255 ? 255 : r; g = g < 0 ? 0 : g > 255 ? 255 : g; b = b < 0 ? 0 : b > 255 ? 255 : b;
      const p = PAL[lut[((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3)]];
      d[i] = p[0]; d[i + 1] = p[1]; d[i + 2] = p[2]; d[i + 3] = 255;
    }
    out.putImageData(img, 0, 0);
  }

  function render(a, t) {
    A = a; cx = a.camX; cy = a.camY;
    c.setTransform(1, 0, 0, 1, 0, 0);
    c.fillStyle = '#07060a'; c.fillRect(0, 0, W, HH);
    endWall(t);
    shell();
    props();
    // vignette: darkness closing in from the screen edges
    const v = c.createRadialGradient(W / 2, HH * 0.46, 70, W / 2, HH * 0.46, 300);
    v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,0.78)');
    c.fillStyle = v; c.fillRect(0, 0, W, HH);
    lantern(t);
    quantize();
  }
  return { render };
}
