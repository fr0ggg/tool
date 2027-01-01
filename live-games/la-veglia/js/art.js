// La Veglia — disegno procedurale in bassa risoluzione (360x640, ingrandita x3 senza filtro):
// pianerottolo dietro il vetro smerigliato, porta di casa, persone comuni, icone a pixel.
(function () {
  'use strict';
  const LW = 360, LH = 640, S = 3;                 // scena low-res e fattore di scala
  const GLX = 55, GLY = 96, GLW = 250, GLH = 272;  // vetro in coordinate low-res
  const FS = 0.32;                                 // scala figura: coordinate locali 780x850 -> vetro
  const GX = GLX * S, GY = GLY * S, GW = GLW * S, GH = GLH * S; // in coordinate schermo (1080x1920)
  const MONO = '"Courier New","DejaVu Sans Mono","Liberation Mono",monospace';
  const PAL = {
    ink: '#0c0a09', paper: '#d9c89a', open: '#4f7a3f', openHi: '#f0c860', bar: '#8a3324', barHi: '#e08a5a',
    led: '#ff6a2a', warm: '#ffb54a', pale: '#f3e2b4', wood: '#6a4527', dim: '#6b5a45', ui: '#1a1512'
  };

  function mk(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; const x = c.getContext('2d', { willReadFrequently: true }); x.imageSmoothingEnabled = false; return [c, x]; }
  const [lowCv, L] = mk(LW, LH);
  const [glCv, gl] = mk(GLW, GLH);
  const [figCv, fg] = mk(GLW, GLH + 40);
  const [shCv, sh] = mk(GLW, GLH + 40);
  const [avCv, av] = mk(24, 24);

  function rnd(a, b) { return a + Math.random() * (b - a); }
  function pick(a) { return a[Math.floor(Math.random() * a.length)]; }
  function hash(s) { let h = 2166136261; s = String(s); for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; }
  // generatore deterministico per le texture statiche
  let seed = 12345; function sr() { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; }

  // ---------- icone a pixel ----------
  const ICONS = {
    heart: ['.##.##.', '#######', '#######', '#######', '.#####.', '..###..', '...#...'],
    broken: ['.##.##.', '###.###', '##.####', '###.###', '.##.##.', '..#.#..', '...#...'],
    crown: ['#...#...#', '#..###..#', '##.###.##', '#########', '#########', '.#######.'],
    moon: ['..###..', '.###...', '###....', '###....', '###....', '.###..#', '..####.'],
    sun: ['....#....', '.#.....#.', '...###...', '..#####..', '#.#####.#', '..#####..', '...###...', '.#.....#.', '....#....'],
    drop: ['...#...', '...#...', '..###..', '..###..', '.#####.', '#######', '#######', '#######', '.#####.'],
    bolt: ['...###.', '..###..', '.###...', '######.', '..###..', '.###...', '.##....', '##.....', '#......'],
    wind: ['.....##..', '.......#.', '#######..', '.........', '########.', '........#', '......##.'],
    hourglass: ['#######', '#.....#', '.#####.', '..###..', '...#...', '..#.#..', '.#.#.#.', '#######', '#######'],
    person: ['.###.', '.###.', '..#..', '#####', '.###.', '.###.', '.#.#.'],
    mask: ['.#######.', '#########', '##.###.##', '##.###.##', '#########', '#.#.#.#.#', '##.#.#.##', '.#######.'],
    boss: ['#.......#', '##.....##', '.#######.', '#########', '##.###.##', '#########', '#.#.#.#.#', '.#######.'],
    check: ['........#', '.......##', '#.....##.', '##...##..', '.##.##...', '..###....', '...#.....'],
    cross: ['#.....#', '##...##', '.##.##.', '..###..', '.##.##.', '##...##', '#.....#'],
    hand: ['...##....', '...##....', '...##....', '...##.#..', '...#####.', '.#.######', '.########', '.########', '..#######', '..######.', '...#####.'],
    gift: ['.##...##.', '#..#.#..#', '.##.#.##.', '#########', '#########', '.###.###.', '.###.###.', '.###.###.', '.###.###.'],
    eye: ['..#####..', '.#..#..#.', '#..###..#', '.#..#..#.', '..#####..'],
    share: ['....#....', '...###...', '..#####..', '....#....', '....#....', '#...#...#', '#.......#', '#########'],
    plus: ['..#..', '..#..', '#####', '..#..', '..#..'],
    flame: ['..#..', '..#..', '.##..', '.###.', '#####', '#####', '.###.']
  };
  // x,y = angolo in alto a sinistra; s = lato del pixel
  function icon(c, name, x, y, s, col) {
    const rows = ICONS[name]; if (!rows) return;
    c.fillStyle = col;
    for (let j = 0; j < rows.length; j++) for (let i = 0; i < rows[j].length; i++) if (rows[j][i] === '#') c.fillRect(Math.round(x + i * s), Math.round(y + j * s), Math.ceil(s), Math.ceil(s));
  }
  function iconSize(name, s) { const r = ICONS[name]; return [r[0].length * s, r.length * s]; }
  function iconC(c, name, cx, cy, s, col) { const z = iconSize(name, s); icon(c, name, cx - z[0] / 2, cy - z[1] / 2, s, col); }

  // cifre 3x5
  const DIG = {
    '0': '111101101101111', '1': '010110010010111', '2': '111001111100111', '3': '111001111001111', '4': '101101111001001',
    '5': '111100111001111', '6': '111100111101111', '7': '111001001001001', '8': '111101111101111', '9': '111101111001111',
    ':': '000010000010000', '+': '000010111010000', '-': '000000111000000', ' ': '000000000000000'
  };
  function digits(c, str, x, y, s, col, align) {
    str = String(str); const w = str.length * 4 * s - s;
    if (align === 'center') x -= w / 2; else if (align === 'right') x -= w;
    c.fillStyle = col;
    for (let k = 0; k < str.length; k++) {
      const d = DIG[str[k]] || DIG[' '];
      for (let i = 0; i < 15; i++) if (d[i] === '1') c.fillRect(Math.round(x + k * 4 * s + (i % 3) * s), Math.round(y + Math.floor(i / 3) * s), Math.ceil(s), Math.ceil(s));
    }
    return w;
  }

  // ---------- avatar (pixelati) ----------
  const avCache = new Map();
  function getImg(url) {
    if (!url) return null;
    let e = avCache.get(url);
    if (!e) {
      if (avCache.size > 400) avCache.delete(avCache.keys().next().value);
      e = { img: new Image(), ok: false };
      e.img.onload = () => { e.ok = true; }; e.img.onerror = () => { e.ok = false; };
      e.img.referrerPolicy = 'no-referrer'; e.img.src = url; avCache.set(url, e);
    }
    return e.ok && e.img.naturalWidth > 0 ? e.img : null;
  }
  function drawAvatar(c, user, x, y, r, o) {
    o = o || {};
    av.save(); av.setTransform(1, 0, 0, 1, 0, 0); av.globalCompositeOperation = 'source-over'; av.imageSmoothingEnabled = true;
    const img = getImg(user.avatar);
    let drawn = false;
    if (img) { try { av.drawImage(img, 0, 0, 24, 24); drawn = true; } catch (e) { drawn = false; } }
    if (!drawn) {
      const h = hash(user.name);
      av.fillStyle = `hsl(${h % 360},38%,${30 + (h >> 9) % 14}%)`; av.fillRect(0, 0, 24, 24);
      av.fillStyle = `hsl(${h % 360},30%,78%)`; av.font = `bold 19px ${MONO}`; av.textAlign = 'center'; av.textBaseline = 'middle';
      av.fillText((String(user.name).replace(/[^A-Za-z0-9À-ÿ]/g, '')[0] || '?').toUpperCase(), 12, 13);
    }
    if (o.invert) { av.globalCompositeOperation = 'difference'; av.fillStyle = '#fff'; av.fillRect(0, 0, 24, 24); }
    av.restore();
    c.save(); c.translate(x, y); if (o.flip) c.rotate(Math.PI);
    c.imageSmoothingEnabled = false;
    c.fillStyle = o.ring || PAL.ink; c.fillRect(-r - 4, -r - 4, r * 2 + 8, r * 2 + 8);
    if (o.alpha != null) c.globalAlpha = o.alpha;
    c.drawImage(avCv, -r, -r, r * 2, r * 2);
    c.restore();
  }

  // ---------- aspetto casuale: persone comuni ----------
  const COATS = ['#4a5a3c', '#34405c', '#6b2f33', '#8a6a2c', '#55565c', '#5a4030', '#2f5a58', '#7a4a5e'];
  const SKINS = ['#e3b894', '#c99670', '#a8744e', '#f0cdb0', '#8a5a3c'];
  const HAIRS = ['#2a1c14', '#5a3a1e', '#8a6a3a', '#1a1a1e', '#9a9a96', '#6e2e1c'];
  function randomLook() {
    const coat = pick(COATS);
    return {
      coat, skin: pick(SKINS), hairCol: pick(HAIRS), hair: Math.floor(Math.random() * 4),   // 0 rasato, 1 corto, 2 lungo, 3 chignon
      hat: pick([0, 0, 1, 2, 3]), hatCol: pick(COATS),                                       // 1 cappuccio, 2 berretto, 3 cappellino
      scarf: Math.random() < 0.3 ? pick(COATS) : null, glasses: Math.random() < 0.28,
      bag: Math.random() < 0.35, umbrella: Math.random() < 0.25,
      mouth: Math.floor(Math.random() * 3),
      bw: rnd(175, 225), headR: rnd(112, 128), h: rnd(-25, 25),
      tilt: rnd(-0.1, 0.1), blinkP: rnd(2.3, 4.2), seed: Math.random() * 10
    };
  }
  function shade(hex, f) {
    const n = parseInt(hex.slice(1), 16), r = (n >> 16) & 255, g = (n >> 8) & 255, b = n & 255;
    const q = (v) => Math.max(0, Math.min(255, Math.round(v * f)));
    return `rgb(${q(r)},${q(g)},${q(b)})`;
  }
  function has(v, tellOn, name) { return tellOn && v.mimic && (v.tell === name || (v.tell === 'boss' && (name === 'smile' || name === 'third' || name === 'eyes'))); }

  // Disegna la persona in coordinate locali 780x850 (il contesto è già scalato). shadow = sagoma piatta.
  function figure(c, v, t, shadow, tellOn) {
    const Lk = v.look, cx = 370, shoulderY = 560 - Lk.h, R = Lk.headR, BOT = 1000;
    let neckExtra = 0;
    if (has(v, tellOn, 'neck')) neckExtra = 185 + Math.sin(t * 2.2) * 8;
    const headCy = shoulderY - R - 12 - neckExtra;
    const SH = '#1c140c';
    const col = (x) => shadow ? SH : x;
    c.lineCap = 'round'; c.lineJoin = 'round';

    // ombrello chiuso (lato destro)
    if (Lk.umbrella && !shadow) {
      c.strokeStyle = '#1e1e24'; c.lineWidth = 22; c.beginPath(); c.moveTo(cx + Lk.bw + 26, shoulderY + 90); c.lineTo(cx + Lk.bw + 26, BOT); c.stroke();
      c.strokeStyle = '#8a6a3a'; c.lineWidth = 10; c.beginPath(); c.arc(cx + Lk.bw + 10, shoulderY + 80, 18, Math.PI, Math.PI * 2); c.stroke();
    }
    // corpo (cappotto / felpa)
    c.fillStyle = col(Lk.coat);
    c.beginPath();
    c.moveTo(cx - Lk.bw, BOT); c.lineTo(cx - Lk.bw, shoulderY + 70);
    c.quadraticCurveTo(cx - Lk.bw, shoulderY, cx - Lk.bw * 0.5, shoulderY);
    c.lineTo(cx + Lk.bw * 0.5, shoulderY);
    c.quadraticCurveTo(cx + Lk.bw, shoulderY, cx + Lk.bw, shoulderY + 70);
    c.lineTo(cx + Lk.bw, BOT); c.closePath(); c.fill();
    if (!shadow) {
      // cerniera, colletto, tracolla
      c.strokeStyle = shade(Lk.coat, 0.62); c.lineWidth = 8; c.beginPath(); c.moveTo(cx, shoulderY + 30); c.lineTo(cx, BOT); c.stroke();
      c.fillStyle = shade(Lk.coat, 0.75);
      c.beginPath(); c.moveTo(cx - 70, shoulderY); c.lineTo(cx, shoulderY + 80); c.lineTo(cx + 70, shoulderY); c.closePath(); c.fill();
      if (Lk.bag) { c.strokeStyle = '#2a2018'; c.lineWidth = 24; c.beginPath(); c.moveTo(cx + Lk.bw * 0.55, shoulderY + 6); c.lineTo(cx - Lk.bw * 0.8, BOT - 150); c.stroke(); }
    }
    if (Lk.scarf) { c.fillStyle = col(Lk.scarf); c.beginPath(); c.ellipse(cx, shoulderY + 4, Lk.bw * 0.5, 36, 0, 0, Math.PI * 2); c.fill(); }

    // collo
    c.fillStyle = col(shade(Lk.skin, 0.82)); c.strokeStyle = c.fillStyle;
    if (neckExtra) {
      c.lineWidth = 56; c.beginPath(); c.moveTo(cx, shoulderY + 10);
      c.quadraticCurveTo(cx + Math.sin(t * 2.2) * 26, (shoulderY + headCy) / 2, cx, headCy + R * 0.6); c.stroke();
    } else c.fillRect(cx - 38, headCy, 76, shoulderY - headCy + 12);

    // braccio alzato + mano contro il vetro
    const longArm = has(v, tellOn, 'arm');
    const hx = longArm ? 150 + Math.sin(t * 1.4) * 14 : 118, hy = (longArm ? 150 : 410) - Lk.h * 0.4;
    const kn = v.knockAnim ? Math.sin(t * 22) * 10 * v.knockAnim : 0;
    if (!shadow) {
      c.strokeStyle = shade(Lk.coat, 0.86); c.lineWidth = 64; c.beginPath(); c.moveTo(cx - Lk.bw * 0.72, shoulderY + 70);
      if (longArm) { c.lineTo(40, shoulderY + 40); c.lineTo(95, 400); c.lineTo(hx, hy + 70 + kn); }
      else c.quadraticCurveTo(hx - 40, shoulderY + 120, hx, hy + 50 + kn);
      c.stroke();
      const many = has(v, tellOn, 'fingers');
      const n = many ? 8 : 5, spread = many ? 2.7 : 1.75, len = many ? 150 : 84;
      c.fillStyle = Lk.skin; c.strokeStyle = Lk.skin;
      c.beginPath(); c.arc(hx, hy + kn, many ? 58 : 52, 0, Math.PI * 2); c.fill();
      c.lineWidth = many ? 21 : 24;
      for (let i = 0; i < n; i++) {
        const k = i / (n - 1) - 0.5;
        let a = -Math.PI / 2 + k * spread, ln = len * (1 - Math.abs(k) * 0.35);
        if (many) { a += Math.sin(t * 3 + i * 1.3) * 0.07; ln += Math.sin(t * 2 + i) * 10; }
        c.beginPath(); c.moveTo(hx + Math.cos(a) * 30, hy + kn + Math.sin(a) * 30);
        c.lineTo(hx + Math.cos(a) * (40 + ln), hy + kn + Math.sin(a) * (40 + ln)); c.stroke();
      }
    }
    // ombra che non combacia: corna e braccio artigliato
    const wrongSh = shadow && has(v, tellOn, 'shadow');
    if (wrongSh) {
      c.strokeStyle = SH; c.fillStyle = SH;
      const ax = cx + Lk.bw + 40, ay = headCy - R - 40 + Math.sin(t * 3) * 14;
      c.lineWidth = 50; c.beginPath(); c.moveTo(cx + Lk.bw * 0.7, shoulderY + 60); c.quadraticCurveTo(cx + Lk.bw + 90, shoulderY - 40, ax, ay); c.stroke();
      c.lineWidth = 16;
      for (let i = 0; i < 4; i++) { const a = -Math.PI / 2 + (i - 1.5) * 0.45; c.beginPath(); c.moveTo(ax, ay); c.lineTo(ax + Math.cos(a) * 95, ay + Math.sin(a) * 95); c.stroke(); }
    }

    // testa
    let tilt = Lk.tilt + Math.sin(t * 0.9 + Lk.seed) * 0.03;
    if (has(v, tellOn, 'tilt')) tilt = (Lk.tilt >= 0 ? 1 : -1) * 1.25 * Math.pow(Math.max(0, Math.sin(t * 1.7 + 0.7)), 0.5);
    c.save(); c.translate(cx, headCy + R * 0.85); c.rotate(tilt); c.translate(0, -R * 0.85);
    if (Lk.hat === 1) { c.fillStyle = col(Lk.coat); c.beginPath(); c.ellipse(0, -R * 0.05, R * 1.16, R * 1.22, 0, 0, Math.PI * 2); c.fill(); }
    if (Lk.hair === 2 && Lk.hat !== 1) { c.fillStyle = col(Lk.hairCol); c.beginPath(); c.roundRect(-R * 1.02, -R * 0.7, R * 2.04, R * 1.9, R * 0.5); c.fill(); }
    c.fillStyle = col(Lk.skin); c.beginPath(); c.ellipse(0, 0, R * 0.88, R, 0, 0, Math.PI * 2); c.fill();
    if (!shadow) { c.fillStyle = shade(Lk.skin, 0.9); c.beginPath(); c.ellipse(-R * 0.86, R * 0.05, R * 0.1, R * 0.2, 0, 0, Math.PI * 2); c.ellipse(R * 0.86, R * 0.05, R * 0.1, R * 0.2, 0, 0, Math.PI * 2); c.fill(); }
    // capelli / cappello
    if (Lk.hat !== 1 && Lk.hair > 0) {
      c.fillStyle = col(Lk.hairCol); c.beginPath(); c.ellipse(0, -R * 0.12, R * 0.93, R * 0.93, 0, Math.PI * 1.02, Math.PI * 1.98); c.closePath(); c.fill();
      if (Lk.hair === 3 && Lk.hat === 0) { c.beginPath(); c.arc(0, -R * 1.05, R * 0.34, 0, Math.PI * 2); c.fill(); }
    }
    if (Lk.hat === 2) { c.fillStyle = col(Lk.hatCol); c.beginPath(); c.ellipse(0, -R * 0.38, R * 0.98, R * 0.8, 0, Math.PI, Math.PI * 2); c.fill(); c.fillStyle = col(shade(Lk.hatCol, 0.75)); c.fillRect(-R * 0.98, -R * 0.5, R * 1.96, R * 0.24); }
    else if (Lk.hat === 3) { c.fillStyle = col(Lk.hatCol); c.beginPath(); c.ellipse(0, -R * 0.4, R * 0.95, R * 0.72, 0, Math.PI, Math.PI * 2); c.fill(); c.beginPath(); c.ellipse(R * 0.25, -R * 0.42, R * 1.2, R * 0.13, 0, 0, Math.PI * 2); c.fill(); }
    else if (Lk.hat === 1 && !shadow) { c.fillStyle = Lk.coat; c.beginPath(); c.ellipse(0, -R * 0.2, R * 0.98, R * 0.95, 0, Math.PI * 1.04, Math.PI * 1.96); c.closePath(); c.fill(); }
    if (wrongSh) {
      c.fillStyle = SH;
      for (const sg of [-1, 1]) { c.beginPath(); c.moveTo(sg * R * 0.35, -R * 0.8); c.quadraticCurveTo(sg * R * 1.3, -R * 1.5, sg * R * 0.75, -R * 2.25); c.quadraticCurveTo(sg * R * 0.8, -R * 1.4, sg * R * 0.05, -R * 0.9); c.closePath(); c.fill(); }
    }
    if (!shadow) {
      const eyeY = R * 0.02, eyeX = R * 0.38, side = has(v, tellOn, 'eyes');
      const closed = ((t + Lk.seed) % Lk.blinkP) < 0.15;
      for (const sg of [-1, 1]) {
        let rx = R * 0.18, ry = R * 0.125;
        if (side) { rx = R * 0.27 * Math.max(0.05, Math.abs(Math.sin(t * 3.2 + (sg > 0 ? Math.PI / 2 : 0)))); ry = R * 0.3; }
        if (closed && !side) { c.strokeStyle = shade(Lk.skin, 0.45); c.lineWidth = 7; c.beginPath(); c.moveTo(sg * eyeX - rx, eyeY); c.lineTo(sg * eyeX + rx, eyeY); c.stroke(); }
        else {
          c.fillStyle = side ? '#fff6c8' : '#f4f0e6'; c.beginPath(); c.ellipse(sg * eyeX, eyeY, rx, ry, 0, 0, Math.PI * 2); c.fill();
          c.fillStyle = '#140c08'; c.beginPath();
          if (side) c.ellipse(sg * eyeX, eyeY, Math.min(rx * 0.5, R * 0.05), ry * 0.85, 0, 0, Math.PI * 2); else c.arc(sg * eyeX, eyeY, R * 0.075, 0, Math.PI * 2);
          c.fill();
        }
        if (!side) { c.strokeStyle = shade(Lk.hairCol, 0.8); c.lineWidth = 8; c.beginPath(); c.moveTo(sg * eyeX - R * 0.17, eyeY - R * 0.24); c.lineTo(sg * eyeX + R * 0.17, eyeY - R * 0.26); c.stroke(); }
        if (Lk.glasses) { c.strokeStyle = '#1a1614'; c.lineWidth = 7; c.beginPath(); c.arc(sg * eyeX, eyeY, R * 0.27, 0, Math.PI * 2); c.stroke(); }
      }
      if (Lk.glasses) { c.strokeStyle = '#1a1614'; c.lineWidth = 7; c.beginPath(); c.moveTo(-R * 0.11, eyeY); c.lineTo(R * 0.11, eyeY); c.stroke(); }
      // naso
      c.strokeStyle = shade(Lk.skin, 0.7); c.lineWidth = 7; c.beginPath(); c.moveTo(0, eyeY + R * 0.12); c.lineTo(-R * 0.06, eyeY + R * 0.32); c.lineTo(R * 0.04, eyeY + R * 0.34); c.stroke();
      if (has(v, tellOn, 'third')) {
        const b = Math.abs(Math.sin(t * 1.9)) > 0.12 ? 1 : 0.1;
        c.fillStyle = '#fff6c8'; c.beginPath(); c.ellipse(0, -R * 0.42, R * 0.21, R * 0.18 * b, 0, 0, Math.PI * 2); c.fill();
        c.fillStyle = '#140c08'; c.beginPath(); c.arc(Math.sin(t * 2.4) * R * 0.07, -R * 0.42, R * 0.08 * b, 0, Math.PI * 2); c.fill();
      }
      if (has(v, tellOn, 'smile')) {
        const a0 = Math.PI * 0.1, a1 = Math.PI * 0.9, rr = R * 1.22, my = -R * 0.1;
        c.lineCap = 'butt';
        c.strokeStyle = '#1a0a08'; c.lineWidth = 40; c.beginPath(); c.arc(0, my, rr, a0, a1); c.stroke();
        c.strokeStyle = '#f6efd8'; c.lineWidth = 24; c.beginPath(); c.arc(0, my, rr, a0 + 0.02, a1 - 0.02); c.stroke();
        c.strokeStyle = '#1a0a08'; c.lineWidth = 5;
        for (let i = 1; i < 11; i++) { const a = a0 + (a1 - a0) * i / 11; c.beginPath(); c.moveTo(Math.cos(a) * (rr - 12), my + Math.sin(a) * (rr - 12)); c.lineTo(Math.cos(a) * (rr + 12), my + Math.sin(a) * (rr + 12)); c.stroke(); }
        c.lineCap = 'round';
      } else {
        c.strokeStyle = '#5a2620'; c.fillStyle = '#5a2620'; c.lineWidth = 9; const my = R * 0.58;
        c.beginPath();
        if (Lk.mouth === 0) { c.moveTo(-R * 0.2, my); c.lineTo(R * 0.2, my); c.stroke(); }
        else if (Lk.mouth === 1) { c.arc(0, my - R * 0.25, R * 0.32, Math.PI * 0.3, Math.PI * 0.7); c.stroke(); }
        else { c.ellipse(0, my, R * 0.1, R * 0.08, 0, 0, Math.PI * 2); c.fill(); }
      }
    }
    c.restore();
    if (!shadow) v._geo = { cx, shoulderY, headCy, R, hx, hy };
  }

  // ---------- texture statiche ----------
  const [landCv, ld] = mk(GLW, GLH);
  (function buildLanding() {
    const c = ld;
    const g0 = c.createRadialGradient(125, 0, 10, 125, 40, 300);
    g0.addColorStop(0, '#fff0b8'); g0.addColorStop(0.25, '#d8c488'); g0.addColorStop(0.6, '#94865c'); g0.addColorStop(1, '#4c4632');
    c.fillStyle = g0; c.fillRect(0, 0, GLW, GLH);
    // fascia di vernice più scura in basso, come nelle scale dei condomini
    c.fillStyle = 'rgba(52,70,58,0.55)'; c.fillRect(0, 150, GLW, 122);
    c.fillStyle = 'rgba(30,36,30,0.6)'; c.fillRect(0, 149, GLW, 2);
    // porta del vicino
    c.fillStyle = 'rgba(58,40,26,0.8)'; c.fillRect(6, 52, 52, 200); c.fillStyle = 'rgba(30,20,12,0.8)'; c.fillRect(6, 52, 52, 3); c.fillRect(56, 52, 2, 200);
    c.fillStyle = '#c8b070'; c.fillRect(28, 96, 8, 5); c.fillRect(50, 150, 3, 8);
    // ringhiera delle scale
    c.strokeStyle = 'rgba(24,22,20,0.85)'; c.lineWidth = 3; c.beginPath(); c.moveTo(168, 176); c.lineTo(250, 128); c.stroke();
    c.lineWidth = 1.5; for (let i = 0; i < 7; i++) { const x = 176 + i * 12, y = 171 - i * 7; c.beginPath(); c.moveTo(x, y); c.lineTo(x, y + 70); c.stroke(); }
    c.lineWidth = 3; c.beginPath(); c.moveTo(168, 176); c.lineTo(168, 252); c.stroke();
    // pavimento
    c.fillStyle = '#3a342a'; c.fillRect(0, 250, GLW, 22); c.fillStyle = '#2a261e'; c.fillRect(0, 250, GLW, 2);
    // plafoniera
    c.fillStyle = '#3a3428'; c.fillRect(105, 0, 40, 4); c.fillStyle = '#fff6d0'; c.fillRect(110, 4, 30, 6);
    for (let i = 0; i < 260; i++) { c.fillStyle = `rgba(20,16,10,${0.03 + sr() * 0.06})`; c.fillRect(sr() * GLW, sr() * GLH, 1 + sr() * 2, 1 + sr() * 3); }
  })();

  const [roomCv, rm] = mk(LW, LH);
  (function buildRoom() {
    const c = rm;
    // parete
    c.fillStyle = '#6b6f58'; c.fillRect(0, 0, LW, 470);
    c.fillStyle = '#4a5646'; c.fillRect(0, 330, LW, 140); c.fillStyle = '#343c30'; c.fillRect(0, 328, LW, 3);
    for (let i = 0; i < 2600; i++) { c.fillStyle = sr() < 0.5 ? `rgba(20,22,14,${0.03 + sr() * 0.07})` : `rgba(210,205,170,${0.02 + sr() * 0.05})`; c.fillRect(sr() * LW, sr() * 470, 1, 1 + sr() * 2); }
    // macchie di umidità e colature
    for (let i = 0; i < 9; i++) { const x = sr() * LW, y = sr() * 90, r = 14 + sr() * 26; const g = c.createRadialGradient(x, y, 2, x, y, r); g.addColorStop(0, 'rgba(40,38,22,0.35)'); g.addColorStop(1, 'rgba(40,38,22,0)'); c.fillStyle = g; c.fillRect(x - r, y - r, r * 2, r * 2); }
    for (let i = 0; i < 14; i++) { const x = sr() * LW; c.fillStyle = 'rgba(34,32,20,0.16)'; c.fillRect(x, 0, 1 + sr() * 2, 30 + sr() * 120); }
    // vernice scrostata: intonaco chiaro con bordo scuro
    const peel = (x, y, n, r) => { for (let i = 0; i < n; i++) { const px = x + (sr() - 0.5) * r * 2, py = y + (sr() - 0.5) * r * 1.4, w = 3 + sr() * 9, h = 2 + sr() * 7; c.fillStyle = '#3e4232'; c.fillRect(px - 1, py - 1, w + 2, h + 2); c.fillStyle = sr() < 0.5 ? '#b9b39a' : '#a39c82'; c.fillRect(px, py, w, h); } };
    peel(18, 150, 12, 14); peel(340, 110, 10, 12); peel(346, 400, 9, 10); peel(12, 420, 10, 10); peel(200, 74, 4, 16);
    // crepa
    c.strokeStyle = 'rgba(24,24,16,0.7)'; c.lineWidth = 1; c.beginPath(); c.moveTo(330, 64); c.lineTo(336, 90); c.lineTo(331, 120); c.lineTo(339, 168); c.stroke();
    // tubo a sinistra
    c.fillStyle = '#5a3a26'; c.fillRect(2, 80, 6, 390); c.fillStyle = '#7a5236'; c.fillRect(3, 80, 2, 390); c.fillStyle = '#2a1c12'; c.fillRect(0, 210, 10, 5); c.fillRect(0, 380, 10, 5);
    // interruttore
    c.fillStyle = '#c9c2a6'; c.fillRect(16, 286, 14, 20); c.fillStyle = '#8a846e'; c.fillRect(20, 291, 6, 10); c.fillStyle = '#efe8cc'; c.fillRect(20, 291, 6, 4);
    // citofono
    c.fillStyle = '#2a2a28'; c.fillRect(327, 196, 28, 52); c.fillStyle = '#b8b4a4'; c.fillRect(329, 198, 24, 48);
    c.fillStyle = '#4a4a46'; for (let j = 0; j < 5; j++) for (let i = 0; i < 5; i++) c.fillRect(333 + i * 4, 203 + j * 4, 2, 2);
    c.fillStyle = '#6a6a62'; c.fillRect(334, 228, 14, 6); c.fillStyle = '#8a2a1e'; c.fillRect(339, 238, 4, 4);
    c.strokeStyle = '#1e1e1c'; c.lineWidth = 2; c.beginPath(); c.moveTo(341, 248); c.quadraticCurveTo(350, 300, 344, 330); c.stroke();
    // battiscopa
    c.fillStyle = '#2a2a22'; c.fillRect(0, 460, LW, 10);
    // mensola in alto
    c.fillStyle = '#3a2818'; c.fillRect(96, 60, 262, 4); c.fillStyle = '#20160c'; c.fillRect(96, 64, 262, 1); c.fillRect(110, 64, 3, 8); c.fillRect(340, 64, 3, 8);
    // radiosveglia
    c.fillStyle = '#1c1a18'; c.fillRect(106, 14, 148, 46); c.fillStyle = '#2c2a26'; c.fillRect(106, 14, 148, 3); c.fillStyle = '#0a0606'; c.fillRect(112, 21, 136, 31);
    c.fillStyle = '#3a3630'; c.fillRect(116, 55, 10, 3); c.fillRect(130, 55, 10, 3);
    // telaio e porta
    c.fillStyle = '#2b1d12'; c.fillRect(34, 82, 292, 388);
    c.fillStyle = '#6a4527'; c.fillRect(42, 90, 276, 380);
    for (let i = 0; i < 70; i++) { const x = 42 + sr() * 276; c.fillStyle = sr() < 0.6 ? `rgba(40,22,10,${0.1 + sr() * 0.18})` : `rgba(150,105,60,${0.08 + sr() * 0.1})`; c.fillRect(x, 90 + sr() * 200, 1, 40 + sr() * 180); }
    for (let i = 0; i < 40; i++) { c.fillStyle = `rgba(30,18,10,${0.15 + sr() * 0.2})`; c.fillRect(46 + sr() * 268, 440 + sr() * 28, 2 + sr() * 8, 1); }
    // cornice del vetro
    c.fillStyle = '#3c2614'; c.fillRect(GLX - 5, GLY - 5, GLW + 10, GLH + 10); c.fillStyle = '#86603a'; c.fillRect(GLX - 5, GLY - 5, GLW + 10, 1);
    // pannello inferiore
    c.fillStyle = '#573720'; c.fillRect(54, 378, 252, 80); c.fillStyle = '#3c2614'; c.fillRect(54, 378, 252, 2); c.fillRect(54, 378, 2, 80); c.fillStyle = '#86603a'; c.fillRect(54, 456, 252, 2); c.fillRect(304, 378, 2, 80);
    // cerniere
    for (const y of [120, 300, 440]) { c.fillStyle = '#8a8474'; c.fillRect(40, y, 5, 14); c.fillStyle = '#4a463c'; c.fillRect(40, y + 6, 5, 1); }
    // maniglia e serratura
    c.fillStyle = '#9a8a5a'; c.fillRect(294, 388, 10, 34); c.fillStyle = '#c8b878'; c.fillRect(280, 394, 22, 5); c.fillStyle = '#1a120a'; c.fillRect(298, 410, 3, 6);
    // buca delle lettere
    c.fillStyle = '#9a8a5a'; c.fillRect(150, 442, 60, 10); c.fillStyle = '#2a1c10'; c.fillRect(154, 446, 52, 2);
    // pavimento
    c.fillStyle = '#241c16'; c.fillRect(0, 470, LW, 170);
    for (let y = 470; y < 640; y += 17) { c.fillStyle = '#18120e'; c.fillRect(0, y, LW, 1); for (let i = 0; i < 4; i++) c.fillRect((hash('p' + y + i) % LW), y, 1, 17); }
    for (let i = 0; i < 700; i++) { c.fillStyle = `rgba(90,70,50,${0.03 + sr() * 0.06})`; c.fillRect(sr() * LW, 470 + sr() * 170, 2 + sr() * 5, 1); }
    // zerbino
    c.fillStyle = '#5a3424'; c.fillRect(84, 468, 192, 7); c.fillStyle = '#7a4a30'; for (let x = 86; x < 274; x += 6) c.fillRect(x, 469, 3, 5);
  })();

  // ---------- composizione ----------
  function paintFigure(ctx2, cv, v, t, shadow, tellOn, appear) {
    ctx2.setTransform(1, 0, 0, 1, 0, 0); ctx2.globalCompositeOperation = 'source-over'; ctx2.globalAlpha = 1; ctx2.clearRect(0, 0, cv.width, cv.height);
    const sc = 0.84 + 0.16 * appear;
    ctx2.setTransform(FS, 0, 0, FS, 0, 0);
    ctx2.translate(370, 850); ctx2.scale(sc, sc); ctx2.translate(-370, -850);
    if (shadow) { ctx2.translate(205, 18); ctx2.translate(370, 850); ctx2.scale(1.1, 1.1); ctx2.translate(-370, -850); }
    figure(ctx2, v, t, shadow, tellOn);
    ctx2.setTransform(1, 0, 0, 1, 0, 0);
  }
  function fogAt(c, x, y, r, p) {
    const f = c.createRadialGradient(x, y, 1, x, y, r);
    f.addColorStop(0, `rgba(240,240,232,${0.6 + p * 0.25})`); f.addColorStop(0.6, `rgba(232,232,222,${0.3 + p * 0.15})`); f.addColorStop(1, 'rgba(232,232,222,0)');
    c.fillStyle = f; c.beginPath(); c.arc(x, y, r, 0, Math.PI * 2); c.fill();
  }

  // Vetro smerigliato con il pianerottolo e, se c'è, il visitatore. o: {appear, tellOn, flick}
  function drawGlass(v, t, o) {
    gl.setTransform(1, 0, 0, 1, 0, 0); gl.globalAlpha = 1;
    gl.drawImage(landCv, 0, 0);
    if (o.flick) { gl.fillStyle = `rgba(0,0,0,${o.flick})`; gl.fillRect(0, 0, GLW, GLH); }
    if (v && o.appear > 0) {
      const a = Math.min(1, o.appear * 1.25);
      if (!(o.tellOn && v.mimic && v.tell === 'noshadow')) { paintFigure(sh, shCv, v, t, true, o.tellOn, o.appear); gl.globalAlpha = 0.5 * a; gl.drawImage(shCv, 0, 0); }
      paintFigure(fg, figCv, v, t, false, o.tellOn, o.appear);
      // controluce: più scuro in basso, bordo caldo in alto
      fg.globalCompositeOperation = 'source-atop';
      const sg = fg.createLinearGradient(0, 40, 0, GLH); sg.addColorStop(0, 'rgba(255,214,140,0.10)'); sg.addColorStop(0.35, 'rgba(12,10,18,0.22)'); sg.addColorStop(1, 'rgba(8,6,12,0.55)');
      fg.fillStyle = sg; fg.fillRect(0, 0, GLW, GLH + 40); fg.globalCompositeOperation = 'source-over';
      gl.globalAlpha = a; gl.drawImage(figCv, 0, 0); gl.globalAlpha = 1;
      if (!(o.tellOn && v.mimic && v.tell === 'breath') && v._geo && o.appear > 0.8) {
        const ge = v._geo, p = 0.5 + 0.5 * Math.sin(t * 2.5 + v.look.seed);
        fogAt(gl, (ge.cx + 24) * FS, (ge.shoulderY + 58) * FS, (46 + p * 46) * FS, p);
      }
    }
    // vetro rigato: strisce verticali sfalsate + velatura
    for (let x = 0; x < GLW; x += 2) { const q = (x >> 1) & 3, off = q === 1 ? 1 : (q === 3 ? -1 : 0); L.drawImage(glCv, Math.max(0, Math.min(GLW - 2, x + off)), 0, 2, GLH, GLX + x, GLY, 2, GLH); }
    L.fillStyle = 'rgba(214,214,196,0.10)'; L.fillRect(GLX, GLY, GLW, GLH);
    L.fillStyle = 'rgba(255,255,240,0.05)'; for (let x = 0; x < GLW; x += 8) L.fillRect(GLX + x, GLY, 1, GLH);
    L.fillStyle = 'rgba(255,255,240,0.07)'; L.beginPath(); L.moveTo(GLX + 40, GLY); L.lineTo(GLX + 70, GLY); L.lineTo(GLX + 10, GLY + GLH); L.lineTo(GLX, GLY + GLH); L.lineTo(GLX, GLY + 170); L.closePath(); L.fill();
    if (v && v._geo) setZones(v, GLX, GLY, 1);
  }
  // Sospetto dentro casa, davanti alla porta (nessun vetro in mezzo). o: {tellOn, appear}
  const IN = { x: 40, y: 150, s: 1.12 };
  function drawInside(v, t, o) {
    const a = Math.min(1, o.appear * 1.4);
    const put = (cv, alpha) => { L.globalAlpha = alpha; L.drawImage(cv, 0, 0, GLW, GLH + 40, IN.x, IN.y, GLW * IN.s, (GLH + 40) * IN.s); L.globalAlpha = 1; };
    if (!(o.tellOn && v.mimic && v.tell === 'noshadow')) { paintFigure(sh, shCv, v, t, true, o.tellOn, 1); put(shCv, 0.42 * a); }
    paintFigure(fg, figCv, v, t, false, o.tellOn, 1);
    fg.globalCompositeOperation = 'source-atop';
    const sg = fg.createLinearGradient(0, 0, GLW, 0); sg.addColorStop(0, 'rgba(255,170,70,0.20)'); sg.addColorStop(1, 'rgba(6,4,10,0.45)');
    fg.fillStyle = sg; fg.fillRect(0, 0, GLW, GLH + 40); fg.globalCompositeOperation = 'source-over';
    put(figCv, a);
    if (!(o.tellOn && v.mimic && v.tell === 'breath') && v._geo) {
      const ge = v._geo, p = (t * 0.55 + v.look.seed) % 1;
      L.globalAlpha = (1 - p) * a;
      fogAt(L, IN.x + (ge.cx + 60 + p * 90) * FS * IN.s, IN.y + (ge.headCy + ge.R * 0.55 - p * 40) * FS * IN.s, (30 + p * 60) * FS * IN.s, 0.6);
      L.globalAlpha = 1;
    }
    if (v._geo) setZones(v, IN.x, IN.y, IN.s);
  }
  function setZones(v, ox, oy, s) {
    const ge = v._geo, P = (lx, ly, r) => [(ox + lx * FS * s) * S, (oy + ly * FS * s) * S, r * FS * s * S];
    v.zones = { hand: P(ge.hx, ge.hy - 60, 175), head: P(ge.cx, ge.headCy, ge.R * 1.75), mouth: P(ge.cx + 20, ge.shoulderY + 30, 130), shadow: P(650, ge.headCy + 30, 170) };
  }

  // ---------- post-produzione: tavolozza ridotta con retino ----------
  const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
  function post() {
    let im;
    try { im = L.getImageData(0, 0, LW, LH); } catch (e) { return; }
    const d = im.data, STEP = 22;
    for (let y = 0, i = 0; y < LH; y++) {
      for (let x = 0; x < LW; x++, i += 4) {
        const b = (BAYER[(y & 3) * 4 + (x & 3)] - 7.5) * 1.5;
        d[i] = Math.round((d[i] + b) / STEP) * STEP; d[i + 1] = Math.round((d[i + 1] + b) / STEP) * STEP; d[i + 2] = Math.round((d[i + 2] + b) / STEP) * STEP;
      }
    }
    L.putImageData(im, 0, 0);
  }
  function present(ctx) { ctx.imageSmoothingEnabled = false; ctx.drawImage(lowCv, 0, 0, LW * S, LH * S); }

  window.VArt = {
    L, LW, LH, S, GLX, GLY, GLW, GLH, GX, GY, GW, GH, PAL, MONO, roomCv, IN, FS,
    hash, rnd, shade, icon, iconC, iconSize, digits, drawAvatar, randomLook, drawGlass, drawInside, post, present
  };
})();
