// Figure v2 check: close-up + door-distance shots of varied people, idle-motion montage,
// before/after sheet, and numeric checks for the anomalies that do not show in a still.
// Usage: node tools/shoot-figure.js http://localhost:PORT
const { chromium } = require('playwright');
const path = require('path');
const base = process.argv[2] || 'http://localhost:8123';
const shots = path.join(__dirname, '..', 'shots');
const PEOPLE = ['normale', 'pendolare', 'studente', 'anziano', 'vicina', 'turista', 'occhio', 'braccia', 'sorriso', 'dita'];
(async () => {
  const browser = await chromium.launch();
  let bad = 0;
  const open = async (query, w = 540, h = 960) => {
    const page = await browser.newPage({ viewport: { width: w, height: h } });
    page.errors = [];
    page.on('console', (m) => { if ((m.type() === 'error' || m.type() === 'warning') && !/GPU stall due to ReadPixels/.test(m.text())) page.errors.push(m.text().slice(0, 300)); });
    page.on('pageerror', (e) => page.errors.push('pageerror: ' + e.message));
    await page.goto(`${base}/index.html?style=8&label=0&door=open&${query}`);
    await page.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 5, null, { timeout: 15000 }).catch(() => page.errors.push('no frames'));
    await page.waitForTimeout(250);
    return page;
  };
  const shoot = async (query, file) => {
    const page = await open(query);
    await page.screenshot({ path: path.join(shots, file) });
    const tri = await page.evaluate(() => window.__world.getFigure().triangles());
    console.log(file, 'triangles', tri, page.errors.length ? 'ERRORS ' + page.errors.join(' | ') : 'ok');
    bad += page.errors.length; await page.close();
  };
  for (const p of PEOPLE) {
    await shoot(`fig=${p}&cam=close&t=3.1`, `figure-v2-${p}-vicino.png`);
    await shoot(`fig=${p}&cam=porta&t=3.1`, `figure-v2-${p}-porta.png`);
  }
  await shoot('fig=normale&cam=viso&t=3.1', 'figure-v2-normale-viso.png');
  await shoot('fig=occhio&cam=viso&t=3.1', 'figure-v2-occhio-viso.png');
  await shoot('fig=senzaombra&cam=porta&t=3.1', 'figure-v2-senzaombra-porta.png');
  await shoot('fig=normale&cam=ombra&t=3.1', 'tmp-ombra-si.png');
  await shoot('fig=senzaombra&cam=ombra&t=3.1', 'tmp-ombra-no.png');
  for (const pose of ['lean', 'lookback', 'shiver', 'knock']) await shoot(`fig=pendolare&cam=porta&pose=${pose}&t=3.1`, `figure-v2-posa-${pose}.png`);
  // behind the frosted glass, as in the corridor game (door closed)
  { const page = await browser.newPage({ viewport: { width: 540, height: 960 } });
    await page.goto(`${base}/index.html?style=8&label=0&fig=occhio&pose=lean&t=3.1`); await page.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 5);
    await page.waitForTimeout(250); await page.screenshot({ path: path.join(shots, 'figure-v2-dietro-vetro.png') }); await page.close(); }

  // numeric checks: breathing, blinking, weight shift over 12 s for a normal person vs noBreath
  for (const p of ['pendolare', 'senzarespiro']) {
    const page = await open(`fig=${p}&cam=close&t=0`);
    const r = await page.evaluate(() => {
      const f = window.__world.getFigure(); let bmin = 9, bmax = -9, wmin = 9, wmax = -9, blinks = 0, last = false, smin = 9, smax = -9;
      for (let t = 0; t < 12; t += 1 / 30) { f.update({ time: t }); const s = f.state; bmin = Math.min(bmin, s.breath); bmax = Math.max(bmax, s.breath); wmin = Math.min(wmin, s.weight); wmax = Math.max(wmax, s.weight);
        smin = Math.min(smin, f.parts.spine.scale.z); smax = Math.max(smax, f.parts.spine.scale.z); if (s.blink && !last) blinks++; last = s.blink; }
      return { chestScaleZ: [smin.toFixed(4), smax.toFixed(4)], breath: [bmin.toFixed(2), bmax.toFixed(2)], weight: [wmin.toFixed(2), wmax.toFixed(2)], blinksIn12s: blinks, hasShadow: !!f.parts.shadow };
    });
    console.log('idle check', p, JSON.stringify(r)); bad += page.errors.length; await page.close();
  }
  { const page = await open('fig=senzaombra&cam=porta&t=0'); console.log('senzaombra hasShadow:', await page.evaluate(() => !!window.__world.getFigure().parts.shadow)); await page.close(); }

  // idle motion: 6 frames over 3 s, cropped to the figure
  const frames = [];
  for (let i = 0; i < 6; i++) { const f = `tmp-mov-${i}.png`; const page = await open(`fig=normale&cam=close&t=${(6.4 + i * 0.6).toFixed(2)}`); await page.screenshot({ path: path.join(shots, f) }); await page.close(); frames.push(f); }
  const sheet = async (file, cells, cw, ch, cols, title) => {
    const rows = Math.ceil(cells.length / cols);
    const page = await browser.newPage({ viewport: { width: cols * (cw + 16) + 16, height: rows * (ch + 62) + (title ? 70 : 16) } });
    await page.setContent(`<style>body{margin:0;background:#101012;font-family:system-ui,sans-serif;color:#fff}
      h1{font-size:34px;margin:14px 16px 6px} .g{display:flex;flex-wrap:wrap;gap:16px;padding:8px 16px}
      figure{margin:0;width:${cw}px} img{width:${cw}px;height:${ch}px;display:block;image-rendering:pixelated;border:1px solid #333}
      figcaption{font-size:26px;font-weight:600;padding:8px 0;text-align:center;white-space:nowrap}</style>
      ${title ? `<h1>${title}</h1>` : ''}<div class="g">${cells.map(([f, cap]) => `<figure><img src="${base}/shots/${f}"><figcaption>${cap}</figcaption></figure>`).join('')}</div>`);
    await page.waitForFunction(() => [...document.images].every((i) => i.complete && i.naturalWidth > 0));
    await page.screenshot({ path: path.join(shots, file) }); await page.close();
  };
  await sheet('figure-v2-movimento.png', frames.map((f, i) => [f, `t + ${(i * 0.6).toFixed(1)} s`]), 360, 640, 6, 'Movimento a riposo: 6 fotogrammi in 3 secondi');
  await sheet('figure-prima-dopo.png', [['figure-v1-normale.png', 'PRIMA · normale'], ['figure-v2-normale-vicino.png', 'DOPO · normale'], ['figure-v1-sorriso.png', 'PRIMA · sorriso'], ['figure-v2-sorriso-vicino.png', 'DOPO · sorriso'],
    ['figure-v1-dita.png', 'PRIMA · sei dita'], ['figure-v2-dita-vicino.png', 'DOPO · sei dita'], ['figure-v1-porta.png', 'PRIMA · alla porta'], ['figure-v2-braccia-porta.png', 'DOPO · braccia lunghe']], 405, 720, 4);
  await sheet('figure-v2-persone.png', PEOPLE.slice(0, 8).map((p) => [`figure-v2-${p}-vicino.png`, p]), 405, 720, 4, 'Figure v2: 6 normali, 2 con un dettaglio sbagliato (occhio, braccia)');
  await sheet('figure-v2-porta.png', [...PEOPLE.slice(0, 8).map((p) => [`figure-v2-${p}-porta.png`, p]), ['figure-v2-senzaombra-porta.png', 'senza ombra'], ['figure-v2-posa-lean.png', 'posa: lean'], ['figure-v2-posa-lookback.png', 'posa: lookback'], ['figure-v2-posa-shiver.png', 'posa: shiver']], 360, 640, 6, 'Alla distanza della porta');
  await sheet('figure-v2-ombra.png', [['tmp-ombra-si.png', 'normale: ombra a terra'], ['tmp-ombra-no.png', 'anomalia: nessuna ombra']], 405, 720, 2);
  frames.push('tmp-ombra-si.png', 'tmp-ombra-no.png');
  const fs = require('fs'); for (const f of frames) fs.unlinkSync(path.join(shots, f));
  await browser.close();
  console.log(bad ? `FAILED: ${bad} error(s)` : 'ALL OK');
  process.exit(bad ? 1 : 0);
})();
