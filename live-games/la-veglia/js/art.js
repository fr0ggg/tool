// La Veglia — piccoli aiuti 2D per lo strato sopra la scena 3D: avatar, icone a pixel, aspetto casuale delle persone.
'use strict';
(function () {
  const MONO = '"Courier New","DejaVu Sans Mono","Liberation Mono",monospace';
  const PAL = {
    ink: '#0c0a09', paper: '#d9c89a', open: '#4f7a3f', openHi: '#f0c860', bar: '#8a3324', barHi: '#e08a5a',
    led: '#ff6a2a', warm: '#ffb54a', pale: '#f3e2b4', wood: '#6a4527', dim: '#6b5a45', ui: '#1a1512'
  };

  function mk(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; const x = c.getContext('2d', { willReadFrequently: true }); x.imageSmoothingEnabled = false; return [c, x]; }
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

  window.VArt = { PAL, MONO, hash, rnd, icon, iconC, iconSize, drawAvatar, randomLook };
})();
