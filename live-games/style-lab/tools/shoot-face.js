// Face check: gaze targets, blink frames, jaw, mimic 'late'. Writes shots/figure-v4-viso.png.
// Usage: node tools/shoot-face.js http://localhost:PORT
const { chromium } = require('playwright');
const path = require('path'), fs = require('fs');
const base = process.argv[2] || 'http://localhost:8123', shots = path.join(__dirname, '..', 'shots');
(async () => {
  const browser = await chromium.launch(); let bad = 0; const files = [];
  const page = await browser.newPage({ viewport: { width: 360, height: 640 } });
  page.on('console', (m) => { if (m.type() === 'error' && !/ReadPixels/.test(m.text())) { bad++; console.log('ERR', m.text().slice(0, 200)); } });
  page.on('pageerror', (e) => { bad++; console.log('PAGEERR', e.message.slice(0, 300)); });
  await page.goto(`${base}/index.html?style=8&label=0&door=open&fig=normale&cam=viso&t=10&hud=0`);
  await page.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 3);
  const snap = async (name, fn, arg) => { const r = await page.evaluate(fn, arg); await page.evaluate(() => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)))); const f = `tmp-face-${files.length}.png`; await page.screenshot({ path: path.join(shots, f), clip: { x: 60, y: 250, width: 240, height: 240 } }); files.push([f, name + (r ? ' ' + r : '')]); };
  // settle() runs the figure for 2 s so that the head has finished following the eyes
  await page.evaluate(() => { window.__f = window.__world.getFigure(); window.__V = window.__f.group.position.constructor; window.__tt = 300;
    window.__settle = (sec = 2) => { for (let k = 0; k < sec * 30; k++) { window.__tt += 1 / 30; window.__f.update({ time: window.__tt }); } window.__setT(window.__tt); }; window.__setT(window.__tt);
    window.__tgt = (dx, dy) => { const g = window.__f.group.position; return new window.__V(g.x + dx, g.y + 1.55 + dy, g.z + 1.2); }; });
  await snap('avanti', () => { window.__f.lookAt(window.__tgt(0, 0)); window.__settle(); });
  await snap('occhi a sinistra (subito)', () => { window.__f.lookAt(window.__tgt(1.2, 0)); window.__settle(0.12); });
  await snap('testa segue', () => { window.__settle(1.5); });
  await snap('destra', () => { window.__f.lookAt(window.__tgt(-1.2, 0)); window.__settle(0.12); });
  await snap('su', () => { window.__f.lookAt(window.__tgt(0, 0.7)); window.__settle(0.12); });
  await snap('giu', () => { window.__f.lookAt(window.__tgt(0, -0.8)); window.__settle(0.12); });
  await snap('palpebre', () => { const f = window.__f; f.lookAt(null); window.__settle(1); let n = 0; for (let k = 0; k < 2000; k++) { window.__tt += 1 / 120; f.update({ time: window.__tt }); if (f.state.blink) { n++; if (n === 2) break; } } window.__setT(window.__tt); return 'blink=' + f.state.blink; });
  await snap('chiuse', () => { const f = window.__f; for (let k = 0; k < 40; k++) { window.__tt += 1 / 120; f.update({ time: window.__tt }); if (f.materials.head.uniforms.map.value === null) break; } window.__tt += 0.03; window.__setT(window.__tt); });
  await snap('parla', () => { const f = window.__f; f.talk(1); let best = 0, bt = 0; for (let k = 0; k < 240; k++) { window.__tt += 1 / 60; f.update({ time: window.__tt }); if (!f.state.blink && f.state.jaw > best) { best = f.state.jaw; bt = window.__tt; } } window.__tt = bt; window.__setT(bt); f.update({ time: bt }); return 'jaw=' + best.toFixed(3); });
  // numbers: blink rate and the delay of a 'late' mimic
  const nums = await page.evaluate(() => { const f = window.__f; f.talk(0); let blinks = 0, was = false; for (let k = 0; k < 60 * 60; k++) { window.__tt += 1 / 60; f.update({ time: window.__tt }); if (f.state.blink && !was) blinks++; was = f.state.blink; }
    const lag = (mimic) => { const w = window.__world; w.setFigure({ mimic }); const g = w.getFigure(); let t = 500; g.lookAt(new window.__V(g.group.position.x, 1.5, g.group.position.z + 2)); for (let k = 0; k < 90; k++) { t += 1 / 60; g.update({ time: t }); }
      g.lookAt(new window.__V(g.group.position.x + 2, 1.5, g.group.position.z + 1)); for (let k = 1; k < 240; k++) { t += 1 / 60; g.update({ time: t }); if (Math.abs(g.state.gaze.x) > 0.2) return k / 60; } return -1; };
    return { blinksPerMinute: blinks, reactNormal: lag(null), reactLate: lag('late') }; });
  console.log(JSON.stringify(nums));
  const sheet = await browser.newPage({ viewport: { width: files.length * 242 + 8, height: 280 } });
  await sheet.setContent(`<style>body{margin:0;background:#101012;font:15px system-ui;color:#fff;display:flex;gap:2px;padding:4px} img{width:240px;height:240px;display:block;image-rendering:pixelated}</style>` + files.map(([f, n]) => `<div><img src="${base}/shots/${f}">${n}</div>`).join(''));
  await sheet.waitForFunction(() => [...document.images].every((i) => i.complete && i.naturalWidth > 0));
  await sheet.screenshot({ path: path.join(shots, 'figure-v4-viso.png') });
  for (const [f] of files) fs.unlinkSync(path.join(shots, f));
  await browser.close(); console.log(bad ? `FAILED: ${bad}` : 'ALL OK'); process.exit(bad ? 1 : 0);
})();
