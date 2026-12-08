// Galleria dei modelli: costruisce ogni ricetta (e ogni variante) con il Kit vero, nel Roblox finto,
// e la disegna in una pagina HTML (o in un'immagine PNG per controllarla a occhio).
//   node gallery.js                        out/galleria.html con tutte le ricette
//   node gallery.js --only quad,bird       solo alcune ricette
//   node gallery.js --only house --png out/house.png [--cell 220] [--cols 6]
//   node gallery.js --family Creature --png out/creature.png
'use strict';
const fs = require('fs');
const path = require('path');
const boot = require('./boot.js');

const args = process.argv.slice(2);
const opt = (n, d) => { const i = args.indexOf(n); return i >= 0 ? args[i + 1] : d; };
const only = opt('--only', null) ? opt('--only').split(',') : null;
const family = opt('--family', null);
const png = opt('--png', null);
const cell = Number(opt('--cell', '220'));
const cols = Number(opt('--cols', '6'));
const outHtml = opt('--out', path.join(__dirname, 'out', 'galleria.html'));

const B = boot({ quiet: true });
const { LuaTable, toJS } = B;
const Kit = B.require(B.find('Shared/Modelli/Kit'));
const Elenco = toJS(B.require(B.find('Shared/Modelli/Elenco')), 3);
const build = Kit.get('build');
const has = Kit.get('has');

// colori: quelli di una voce dell'archivio che usa quel modello, altrimenti di base per famiglia
const colorsFor = new Map();
try {
  const Archivio = B.require(B.find('Shared/Archivio'));
  B.call(Archivio.get('load'));
  for (const e of Archivio.get('Items').arr) {
    const m = e.get('m');
    if (typeof m !== 'string') continue;
    const [name, v] = m.split(':');
    const key = name + ':' + (v || '');
    if (!colorsFor.has(key) && e.get('c')) colorsFor.set(key, e.get('c'));
  }
} catch (e) { /* archivio non indispensabile */ }
const FAMILY_COLORS = { Armi: 'acciaio,legno,oro', Oggetti: 'rosso,bianco,giallo', Grandi: 'mattone,bianco,grigio_scuro', Creature: 'pelo_marrone,pelo_chiaro,nero' };

const colorInt = (c) => (Math.max(0, Math.min(255, Math.round(c.r * 255))) << 16) | (Math.max(0, Math.min(255, Math.round(c.g * 255))) << 8) | Math.max(0, Math.min(255, Math.round(c.b * 255)));
const r3 = (v) => Math.round(v * 1000) / 1000;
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
function partsOf(model) {
  const out = [];
  for (const d of model.descendants()) {
    if (!d.isA('BasePart')) continue;
    const tr = d.get('Transparency');
    if (tr >= 0.99) continue;
    const s = d.get('Size');
    const q = d.cf.toQuat();
    out.push([shapeOf(d), r3(s.x), r3(s.y), r3(s.z), r3(d.cf.p.x), r3(d.cf.p.y), r3(d.cf.p.z), r3(q[0]), r3(q[1]), r3(q[2]), r3(q[3]), colorInt(d.get('Color')), r3(1 - tr), d.get('Material').name === 'Neon' ? 1 : 0]);
  }
  return out;
}

const cards = [];
const problems = [];
for (const [name, info] of Object.entries(Elenco)) {
  if (only && !only.includes(name)) continue;
  if (family && info[0] !== family) continue;
  const variants = String(info[2] || '').split('/').filter(Boolean);
  if (!variants.length) variants.push('');
  if (!B.call(has, name)) { problems.push(`${name}: ricetta non ancora scritta`); continue; }
  for (const v of variants) {
    const colors = colorsFor.get(name + ':' + v) || colorsFor.get(name + ':') || FAMILY_COLORS[info[0]] || 'grigio';
    B.out.warns.length = 0;
    let model;
    try {
      model = B.call(build, name, v, colors, 1);
    } catch (e) {
      problems.push(`${name}:${v}: ERRORE ${e.message || e}`);
      continue;
    }
    for (const w of B.out.warns) problems.push(`${name}:${v}: ${w}`);
    const parts = partsOf(model);
    // misure: altezza reale vs altezza indicativa nell'elenco
    let lo = Infinity, hi = -Infinity;
    for (const p of parts) { const r = Math.max(p[1], p[2], p[3]) / 2; lo = Math.min(lo, p[5] - r); hi = Math.max(hi, p[5] + r); }
    const h = parts.length ? hi - lo : 0;
    const want = Number(info[1]) || 0;
    if (want && parts.length && (h > want * 2.2 || h < want * 0.35)) problems.push(`${name}:${v}: alto ${h.toFixed(1)} studs, l'elenco dice circa ${want}`);
    if (parts.length > 120) problems.push(`${name}:${v}: ${parts.length} pezzi (troppi, tieni sotto 80)`);
    cards.push({ name, v, fam: info[0], n: parts.length, h: Math.round(h * 10) / 10, parts });
    model.destroy();
  }
}

fs.mkdirSync(path.dirname(outHtml), { recursive: true });
const html = `<!DOCTYPE html><html lang="it"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Galleria modelli</title><style>
body{margin:0;background:#11131a;color:#ddd;font:13px system-ui,sans-serif}
#grid{display:grid;grid-template-columns:repeat(${cols},${cell}px);gap:6px;padding:6px}
.c{background:#1b1d26;border-radius:6px;overflow:hidden;position:relative}
.c b{position:absolute;left:6px;top:4px;font-size:12px;color:#fff;text-shadow:0 1px 2px #000}
.c i{position:absolute;left:6px;bottom:4px;font-size:11px;color:#aaa;font-style:normal}
canvas{display:block}
</style></head><body><div id="grid"></div>
<script>${fs.readFileSync(path.join(__dirname, 'render3d.js'), 'utf8')}</script>
<script>
const CARDS = ${JSON.stringify(cards)};
const grid = document.getElementById('grid');
for (const c of CARDS) {
  const d = document.createElement('div'); d.className = 'c';
  const cv = document.createElement('canvas'); cv.width = ${cell}; cv.height = ${cell};
  d.appendChild(cv);
  d.insertAdjacentHTML('beforeend', '<b>' + c.name + (c.v ? ':' + c.v : '') + '</b><i>' + c.n + ' pezzi, h ' + c.h + '</i>');
  grid.appendChild(d);
  const R = Render3D.makeRenderer(cv);
  let yaw = 0.75;
  R.frame(c.parts, yaw, 0.32);
  cv.onclick = () => { yaw += 0.8; R.frame(c.parts, yaw, 0.32); };
}
window.DONE = true;
</script></body></html>`;
fs.writeFileSync(outHtml, html);
console.log(`${cards.length} modelli -> ${path.relative(process.cwd(), outHtml)}`);
if (problems.length) {
  console.log(`\nda guardare (${problems.length}):`);
  for (const p of problems.slice(0, 120)) console.log('  ' + p);
}

if (png) {
  (async () => {
    const { chromium } = require('playwright');
    const browser = await chromium.launch();
    const rows = Math.ceil(cards.length / cols);
    const page = await browser.newPage({ viewport: { width: cols * (cell + 6) + 6, height: Math.max(100, rows * (cell + 6) + 6) }, deviceScaleFactor: 1 });
    await page.goto('file://' + path.resolve(outHtml));
    await page.waitForFunction(() => window.DONE === true);
    await page.screenshot({ path: png, fullPage: true });
    await browser.close();
    console.log('immagine: ' + png);
  })();
}
