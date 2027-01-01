// Style lab controller: keys 1-8 (or ?style=N, or tap) switch style, G toggles the
// Game Boy palette, ?label=0 hides the label, ?t=SECONDS freezes the animation clock.
// Style 8 demo extras: ?fig=normale|sorriso|dita|occhio|collo|braccia  ?door=open  ?cam=close  ?hud=1
import { createPipeline, STYLES as STYLES3D } from './pipeline.js';
import { createPixel2D } from './pixel2d.js';
import { idle, L } from './layout.js';
import { FIGURE_PRESETS } from './figure.js';
import { drawIcon } from './icons.js';

const STYLES = { 1: { name: 'Pixel art sporco 2.5D', kind: '2d' }, ...STYLES3D };
const N = 8;
const q = new URLSearchParams(location.search);
const stage = document.getElementById('stage');
const glCanvas = document.getElementById('gl');
const c2d = document.getElementById('c2d');
const label = document.getElementById('label');
const rec = document.getElementById('rec'), stamp = document.getElementById('stamp'), hud = document.getElementById('hud');
if (q.get('label') === '0') label.style.display = 'none';
let freeze = q.has('t') ? parseFloat(q.get('t')) : null;
window.__setT = (t) => { freeze = t; };            // tests: move the frozen clock

const pipe = createPipeline(glCanvas);
const pixel = createPixel2D(c2d);
pipe.gb = q.get('gb') === 'freddo' ? 'freddo' : 'verde';

// demo options for the house style
const demo = {};
if (q.get('cam') === 'close') { demo.camZ = -(L + 0.16) + 1.28; demo.camDY = -0.02; }
if (q.get('cam') === 'mid') { demo.camZ = -1.1; }
if (q.get('cam') === 'porta') { demo.camZ = -(L + 0.16) + 2.7; }
if (q.get('cam') === 'ombra') { demo.camZ = -(L + 0.16) + 2.3; demo.camDY = 0.55; demo.camPitch = -0.5; }
if (q.get('cam') === 'chart') { demo.camZ = -(L + 0.16) + 3.3; demo.camDY = -0.6; }
if (q.get('cam') === 'strip') { demo.camZ = -(L + 0.16) + 3.6; demo.camDY = -0.55; }
if (q.get('cam') === 'viso') { demo.camZ = -(L + 0.16) + 0.62; demo.camDY = 0.12; }
if (FIGURE_PRESETS[q.get('fig')] || q.get('fo')) pipe.world.setFigure({ ...(FIGURE_PRESETS[q.get('fig')] || {}), ...(q.get('fo') ? JSON.parse(q.get('fo')) : {}) });   // ?fo={"build":"heavy"}: extra figure options
window.__presets = FIGURE_PRESETS;
if (q.get('door') === 'open') pipe.world.setDoorOpen(true);
if (q.get('pose') && pipe.world.getFigure()) pipe.world.getFigure().setPose(q.get('pose'), true);
if (q.get('rot') && pipe.world.getFigure()) pipe.world.getFigure().group.rotation.y = +q.get('rot') * Math.PI / 180;
if (q.get('motion') && pipe.world.getFigure()) pipe.world.getFigure().setMotion(q.get('motion'), { fade: 0, at: +(q.get('mt') || 0) });
window.__world = pipe.world;
if (q.get('hud') === '1') for (const name of ['porta', 'lanterna']) hud.appendChild(drawIcon(name, 4));

let style = 0;
function setStyle(n) {
  if (!STYLES[n]) return;
  style = n;
  const s = STYLES[n];
  const is2d = s.kind === '2d';
  glCanvas.style.display = is2d ? 'none' : 'block';
  c2d.style.display = is2d ? 'block' : 'none';
  rec.style.display = stamp.style.display = n === 5 ? 'block' : 'none';
  hud.style.display = n === 8 ? 'flex' : 'none';
  label.textContent = `${n} · ${s.name}` + (n === 6 ? ` (${pipe.gb})` : '');
  if (!is2d) pipe.setStyle(n, demo);
}

addEventListener('keydown', (e) => {
  if (e.key >= '1' && e.key <= String(N)) setStyle(+e.key);
  if (e.key === 'g' || e.key === 'G') { pipe.gb = pipe.gb === 'verde' ? 'freddo' : 'verde'; setStyle(style); }
});
stage.addEventListener('pointerdown', () => setStyle(style % N + 1));
const fit = () => stage.style.setProperty('--sw', stage.clientWidth + 'px');
addEventListener('resize', fit); fit();

const pad = (n) => String(n).padStart(2, '0');
let frames = 0;
function frame(now) {
  const t = freeze ?? now / 1000;
  const a = idle(t);
  if (STYLES[style].kind === '2d') {
    pixel.render(a, t);
  } else {
    pipe.render(a, t);
    if (style === 5) {
      const sec = Math.floor(t) + 3 * 3600 + 14 * 60 + 7;
      stamp.textContent = `${pad(Math.floor(sec / 3600) % 24)}:${pad(Math.floor(sec / 60) % 60)}:${pad(sec % 60)}`;
      rec.style.opacity = (t % 1.2) < 0.9 ? 1 : 0.15;
    }
  }
  frames++;
  window.__styleLab = { style, frames, gb: pipe.gb };
  requestAnimationFrame(frame);
}
setStyle(Math.min(N, Math.max(1, parseInt(q.get('style') || '1', 10) || 1)));
requestAnimationFrame(frame);
