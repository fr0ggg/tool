// Pellicola: fotografa il Roblox finto durante pvp.js --all e scrive una pagina HTML (e un PNG) con i fotogrammi.
//   node pvp.js --all --only virus_informatico,bomba --per 4 --bh --film out/film.html [--png out/film.png]
// Si vedono le parti (modelli, effetti, coriandoli...) e le scritte (etichette, fumetti, conti alla rovescia,
// righe degli schermi), il lampo sullo schermo. Non si vedono: luci, particelle, scossa della telecamera.
'use strict';
const fs = require('fs');
const path = require('path');

const colorInt = (c) => (Math.max(0, Math.min(255, Math.round(c.r * 255))) << 16) | (Math.max(0, Math.min(255, Math.round(c.g * 255))) << 8) | Math.max(0, Math.min(255, Math.round(c.b * 255)));
const r2 = (v) => Math.round(v * 100) / 100;
const hex = (c) => '#' + colorInt(c).toString(16).padStart(6, '0');

function shapeOf(p) {
  if (p.className === 'WedgePart') return 3;
  if (p.className === 'CornerWedgePart') return 4;
  if (p.className === 'Part') {
    const s = p.get('Shape').name;
    if (s === 'Ball') return 1;
    if (s === 'Cylinder') return 2;
  }
  return 0;
}

function safe(fn, d) {
  try { return fn(); } catch (e) { return d; }
}

module.exports = function makeFilm(env) {
  const scenes = []; // { title, frames: [{ t, parts, texts, flash }] }
  let cur = null;

  function start(title) {
    cur = { title, frames: [] };
    scenes.push(cur);
  }

  function texts(center, R) {
    const out = [];
    for (const d of env.workspace.descendants()) {
      if (d.className === 'BillboardGui') {
        const ad = safe(() => d.get('Adornee'), null) || d.parent;
        if (!ad || !ad.cf) continue;
        const p = ad.cf.p;
        if (Math.hypot(p.x - center.x, p.z - center.z) > R) continue;
        const labels = d.descendants().filter((x) => x.className === 'TextLabel');
        const txt = labels.map((l) => String(safe(() => l.get('Text'), '') || '')).filter((s) => s && s.trim()).join(' ');
        if (!txt) continue;
        const l0 = labels.find((l) => safe(() => l.get('Text'), ''));
        const tr = safe(() => l0.get('TextTransparency'), 0) || 0;
        if (tr > 0.9) continue;
        const bubble = d.descendants().some((x) => x.className === 'Frame' && safe(() => x.get('BackgroundTransparency'), 1) < 0.5);
        const sz = safe(() => d.get('Size'), null);
        const h = sz && sz.y ? sz.y.o || 60 : 60;
        out.push({ k: bubble ? 'b' : 'l', x: r2(p.x), y: r2(p.y), z: r2(p.z), s: txt.slice(0, 60), c: hex(safe(() => l0.get('TextColor3'), { r: 1, g: 1, b: 1 })), h, a: r2(1 - tr) });
      } else if (d.className === 'SurfaceGui') {
        const ad = safe(() => d.get('Adornee'), null) || d.parent;
        if (!ad || !ad.cf) continue;
        const p = ad.cf.p;
        if (Math.hypot(p.x - center.x, p.z - center.z) > R) continue;
        const labels = d.descendants().filter((x) => x.className === 'TextLabel');
        const lines = labels.map((l) => String(safe(() => l.get('Text'), '') || '')).filter((s) => s.trim());
        if (!lines.length) continue;
        out.push({ k: 's', x: r2(p.x), y: r2(p.y), z: r2(p.z), s: lines.slice(-6).join('\n').slice(0, 220), c: hex(safe(() => labels[labels.length - 1].get('TextColor3'), { r: 0, g: 1, b: 0 })) });
      }
    }
    return out;
  }

  function snap(t, center) {
    if (!cur || !center) return;
    const R = 34;
    const parts = [];
    for (const d of env.workspace.descendants()) {
      if (!d.isA || !d.isA('BasePart')) continue;
      const tr = safe(() => d.get('Transparency'), 0);
      if (tr >= 0.97) continue;
      const s = d.get('Size');
      if (s.x > 50 || s.z > 50) continue; // pavimento e mappa
      const p = d.cf.p;
      if (Math.hypot(p.x - center.x, p.z - center.z) > R || p.y > center.y + 40) continue;
      const q = d.cf.toQuat();
      parts.push([shapeOf(d), r2(s.x), r2(s.y), r2(s.z), r2(p.x - center.x), r2(p.y - center.y + 3), r2(p.z - center.z), r2(q[0]), r2(q[1]), r2(q[2]), r2(q[3]), colorInt(d.get('Color')), r2(1 - tr), safe(() => d.get('Material').name, '') === 'Neon' ? 1 : 0]);
    }
    const tx = texts(center, R).map((o) => Object.assign(o, { x: r2(o.x - center.x), y: r2(o.y - center.y + 3), z: r2(o.z - center.z) }));
    let flash = null;
    const L = env.services && env.services.Lighting;
    if (L) {
      for (const c of L.children || []) {
        if (c.className === 'ColorCorrectionEffect' && c.name === 'ScenaFlash') {
          const b = safe(() => c.get('Brightness'), 0);
          if (b > 0.03) flash = { c: hex(safe(() => c.get('TintColor'), { r: 1, g: 1, b: 1 })), a: r2(Math.min(0.6, b * 1.6)) };
        }
      }
    }
    cur.frames.push({ t: r2(t), parts, texts: tx, flash });
  }

  function write(outHtml, opts = {}) {
    const W = opts.w || 360, H = opts.h || 270, cols = opts.cols || 6;
    fs.mkdirSync(path.dirname(outHtml), { recursive: true });
    const r3d = fs.readFileSync(path.join(__dirname, 'render3d.js'), 'utf8');
    const data = scenes.map((s) => ({ title: s.title, frames: s.frames.filter((_, i) => i % (opts.every || 1) === 0).slice(0, opts.max || 12) }));
    const html = `<!DOCTYPE html><html lang="it"><head><meta charset="utf-8"><title>Pellicola</title><style>
body{margin:0;background:#0d0f15;color:#ddd;font:13px system-ui,sans-serif}
h2{margin:14px 8px 4px;font-size:16px;color:#fff}
.row{display:grid;grid-template-columns:repeat(${cols},${W}px);gap:4px;padding:0 8px}
.c{position:relative;width:${W}px;height:${H}px;background:#1b1d26;border-radius:4px;overflow:hidden}
.c canvas{position:absolute;left:0;top:0}
.t{position:absolute;left:4px;bottom:2px;font-size:11px;color:#9aa}
.lab{position:absolute;transform:translate(-50%,-100%);font:900 15px system-ui;white-space:nowrap;text-shadow:0 0 3px #000,0 0 2px #000}
.bub{position:absolute;transform:translate(-30%,-100%);background:#fff;color:#222;font:700 11px system-ui;padding:3px 7px;border-radius:10px;border:2px solid;max-width:200px;white-space:normal}
.scr{position:absolute;transform:translate(-50%,-100%);background:#020606ee;font:10px monospace;padding:3px 5px;border:1px solid;white-space:pre;line-height:11px}
.fl{position:absolute;inset:0}
</style></head><body>
<script>${r3d}</script>
<div id="root"></div>
<script>
const SC = ${JSON.stringify(data)};
const root = document.getElementById('root');
for (const s of SC) {
  root.insertAdjacentHTML('beforeend', '<h2>' + s.title + '</h2>');
  const row = document.createElement('div'); row.className = 'row'; root.appendChild(row);
  for (const f of s.frames) {
    const c = document.createElement('div'); c.className = 'c'; row.appendChild(c);
    const cv = document.createElement('canvas'); cv.width = ${W}; cv.height = ${H}; c.appendChild(cv);
    const R = Render3D.makeRenderer(cv);
    const camPos = [10, 13, -26], tgt = [0, 3, -9];
    R.setCamera(camPos, tgt, 52);
    R.draw(f.parts, { groundY: 0, groundSize: 30 });
    const cam = R.cam;
    function proj(x, y, z) {
      const dx = x - cam.p[0], dy = y - cam.p[1], dz = z - cam.p[2], m = cam.m;
      const X = m[0] * dx + m[3] * dy + m[6] * dz, Y = m[1] * dx + m[4] * dy + m[7] * dz, Z = -(m[2] * dx + m[5] * dy + m[8] * dz);
      if (Z < 0.3) return null;
      return [cam.W / 2 + (X * cam.f) / Z, cam.H / 2 - (Y * cam.f) / Z];
    }
    for (const o of f.texts) {
      const p = proj(o.x, o.y, o.z); if (!p) continue;
      const e = document.createElement('div');
      e.className = o.k === 'b' ? 'bub' : o.k === 's' ? 'scr' : 'lab';
      e.textContent = o.s;
      e.style.left = p[0] + 'px'; e.style.top = p[1] + 'px';
      if (o.k === 'b') e.style.borderColor = o.c; else { e.style.color = o.c; if (o.k === 's') e.style.borderColor = o.c; }
      if (o.k === 'l') { e.style.fontSize = Math.max(10, Math.min(28, (o.h || 60) / 4)) + 'px'; e.style.opacity = o.a; }
      c.appendChild(e);
    }
    if (f.flash) { const e = document.createElement('div'); e.className = 'fl'; e.style.background = f.flash.c; e.style.opacity = f.flash.a; c.appendChild(e); }
    c.insertAdjacentHTML('beforeend', '<div class="t">' + f.t.toFixed(1) + ' s</div>');
  }
}
window.DONE = true;
</script></body></html>`;
    fs.writeFileSync(outHtml, html);
    return html;
  }

  return { start, snap, write, scenes };
};
