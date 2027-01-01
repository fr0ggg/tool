// Figure v3 check: proportion chart against the 8-head canon, close-up + door-distance sheets,
// idle-motion montage, v2/v3 sheet, and numeric checks for the anomalies that do not show in a still.
// Usage: node tools/shoot-figure.js http://localhost:PORT
const { chromium } = require('playwright');
const path = require('path'), fs = require('fs');
const base = process.argv[2] || 'http://localhost:8123';
const shots = path.join(__dirname, '..', 'shots');
const PEOPLE = ['normale', 'pendolare', 'studente', 'anziano', 'vicina', 'turista', 'occhio', 'braccia', 'sorriso', 'dita'];
(async () => {
  const browser = await chromium.launch();
  let bad = 0; const tmp = [];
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
  const shoot = async (query, file, keep = true) => {
    const page = await open(query);
    await page.screenshot({ path: path.join(shots, file) });
    const tri = await page.evaluate(() => window.__world.getFigure().triangles());
    console.log(file, 'triangles', tri, page.errors.length ? 'ERRORS ' + page.errors.join(' | ') : 'ok');
    bad += page.errors.length; await page.close(); if (!keep) tmp.push(file);
  };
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

  // ---- proportion chart: 8-head canon lines (left) against the landmarks measured on the mesh (right)
  for (const [p, file] of [['pendolare', 'tmp-chart-a.png'], ['turista', 'tmp-chart-b.png'], ['anziano', 'tmp-chart-c.png']]) {
    const page = await open(`fig=${p}&cam=chart&t=0&hud=0`, 720, 1280);
    const info = await page.evaluate(() => {
      const w = window.__world, f = w.getFigure(), m = f.measure(), cam = w.camera, sc = f.group.scale.y, gp = f.group.position;
      const cv = document.querySelector('#gl').getBoundingClientRect();
      const V3 = cam.position.constructor;
      const toY = (y) => { const v = new V3(gp.x, y * sc, gp.z).project(cam); return cv.top + (1 - (v.y * 0.5 + 0.5)) * cv.height; };
      const toX = (x) => { const v = new V3(gp.x + x * sc, 0.9, gp.z).project(cam); return cv.left + (v.x * 0.5 + 0.5) * cv.width; };
      const H = m.top, add = (html) => document.body.insertAdjacentHTML('beforeend', html);
      const canon = ['sommità', '1 mento', '2 capezzoli', '3 ombelico', '4 cavallo', '5 metà coscia', '6 ginocchio', '7 metà tibia', '8 pianta'];
      const x0 = toX(-0.62), x1 = toX(0.62), xc = toX(0);
      canon.forEach((n, k) => { const y = toY(H * (1 - k / 8)); add(`<div style="position:fixed;left:${x0}px;width:${xc - x0 + 60}px;top:${y}px;border-top:2px solid rgba(255,255,255,.85);z-index:9"></div><div style="position:fixed;left:${x0}px;top:${y - 24}px;font:600 18px system-ui;color:#fff;z-index:9;text-shadow:0 0 4px #000">${n}</div>`); });
      const q = m.posed; const marks = [['mento', m.chin], ['spalla', q.shoulder], ['gomito', q.elbow], ['polso', q.wrist], ['cavallo', m.crotch - 0.012], ['punta dita', q.fingertip], ['ginocchio', q.knee], ['caviglia', m.ankle]];
      marks.forEach(([n, yv]) => { const y = toY(yv); add(`<div style="position:fixed;left:${xc + 70}px;width:${x1 - xc - 70}px;top:${y}px;border-top:2px solid #ffd54a;z-index:9"></div><div style="position:fixed;left:${xc + 150}px;top:${y - 24}px;font:600 18px system-ui;color:#ffd54a;z-index:9;text-shadow:0 0 4px #000">${n} ${((H - yv) / (H / 8)).toFixed(2)}</div>`); });
      return { heads: +(H / (H - m.chin)).toFixed(2), m, tri: f.triangles() };
    });
    console.log('proportions', p, JSON.stringify(info));
    await page.waitForTimeout(150);
    await page.screenshot({ path: path.join(shots, file) }); bad += page.errors.length; await page.close(); tmp.push(file);
  }
  await sheet('figure-v3-proporzioni.png', [['tmp-chart-a.png', 'pendolare'], ['tmp-chart-b.png', 'turista'], ['tmp-chart-c.png', 'anziano (corporatura pesante)']], 540, 960, 3, 'Proporzioni: canone a 8 teste (bianco) e punti misurati sulla mesh, in teste dalla sommità (giallo)');

  for (const p of PEOPLE) {
    await shoot(`fig=${p}&cam=close&t=3.1`, `figure-v3-${p}-vicino.png`);
    await shoot(`fig=${p}&cam=porta&t=3.1`, `figure-v3-${p}-porta.png`);
  }
  await shoot('fig=pendolare&cam=viso&t=3.1', 'figure-v3-pendolare-viso.png');
  await shoot('fig=occhio&cam=viso&t=3.1', 'figure-v3-occhio-viso.png');
  await shoot('fig=sorriso&cam=viso&t=3.1', 'figure-v3-sorriso-viso.png');
  await shoot('fig=senzaombra&cam=porta&t=3.1', 'figure-v3-senzaombra-porta.png');
  await shoot('fig=studente&cam=porta&t=3.1&rot=90', 'figure-v3-profilo.png');
  await shoot('fig=pendolare&cam=porta&t=3.1&rot=180', 'figure-v3-schiena.png');
  for (const pose of ['lean', 'lookback', 'shiver', 'knock', 'wave']) await shoot(`fig=pendolare&cam=porta&pose=${pose}&t=3.1`, `figure-v3-posa-${pose}.png`);
  { const page = await browser.newPage({ viewport: { width: 540, height: 960 } });            // behind the frosted glass, door closed
    await page.goto(`${base}/index.html?style=8&label=0&fig=occhio&pose=lean&t=3.1`); await page.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 5);
    await page.waitForTimeout(250); await page.screenshot({ path: path.join(shots, 'figure-v3-dietro-vetro.png') }); await page.close(); }

  // ---- numeric checks over 12 s: breathing, blinking, weight shift; cost of one update
  for (const p of ['pendolare', 'senzarespiro']) {
    const page = await open(`fig=${p}&cam=close&t=0`);
    const r = await page.evaluate(() => {
      const f = window.__world.getFigure(); let bmin = 9, bmax = -9, wmin = 9, wmax = -9, blinks = 0, last = false, zmin = 9, zmax = -9;
      const pos = f.parts.mesh.geometry.attributes.position, chestV = (() => { let best = 0, bz = -9; for (let i = 0; i < pos.count; i++) { const y = pos.getY(i); if (y > 1.25 && y < 1.32 && Math.abs(pos.getX(i)) < 0.05 && pos.getZ(i) > bz) { bz = pos.getZ(i); best = i; } } return best; })();
      const back = (() => { let best = 0, bz = 9; for (let i = 0; i < pos.count; i++) { const y = pos.getY(i); if (y > 1.25 && y < 1.32 && Math.abs(pos.getX(i)) < 0.05 && pos.getZ(i) < bz) { bz = pos.getZ(i); best = i; } } return best; })();
      for (let t = 0; t < 12; t += 1 / 30) { f.update({ time: t }); const s = f.state; bmin = Math.min(bmin, s.breath); bmax = Math.max(bmax, s.breath); wmin = Math.min(wmin, s.weight); wmax = Math.max(wmax, s.weight);
        const d = pos.getZ(chestV) - pos.getZ(back); zmin = Math.min(zmin, d); zmax = Math.max(zmax, d); if (s.blink && !last) blinks++; last = s.blink; }
      const t0 = performance.now(); for (let i = 0; i < 300; i++) f.update({ time: i / 30 }); const ms = (performance.now() - t0) / 300;
      return { chestDepthMm: [(zmin * 1000).toFixed(1), (zmax * 1000).toFixed(1)], breath: [bmin.toFixed(2), bmax.toFixed(2)], weight: [wmin.toFixed(2), wmax.toFixed(2)], blinksIn12s: blinks, hasShadow: !!f.parts.shadow, updateMs: +ms.toFixed(3) };
    });
    console.log('idle check', p, JSON.stringify(r)); bad += page.errors.length; await page.close();
  }
  { const page = await open('fig=senzaombra&cam=porta&t=0'); console.log('senzaombra hasShadow:', await page.evaluate(() => !!window.__world.getFigure().parts.shadow)); await page.close(); }

  const frames = [];
  for (let i = 0; i < 6; i++) { const f = `tmp-mov-${i}.png`; await shoot(`fig=normale&cam=close&t=${(6.4 + i * 0.6).toFixed(2)}`, f, false); frames.push(f); }
  await shoot('fig=normale&cam=ombra&t=3.1', 'tmp-ombra-si.png', false); await shoot('fig=senzaombra&cam=ombra&t=3.1', 'tmp-ombra-no.png', false);
  await sheet('figure-v3-movimento.png', frames.map((f, i) => [f, `t + ${(i * 0.6).toFixed(1)} s`]), 360, 640, 6, 'Movimento a riposo: 6 fotogrammi in 3 secondi');
  await sheet('figure-v3-prima-dopo.png', [['figure-v2-normale-vicino.png', 'v2 · normale'], ['figure-v3-normale-vicino.png', 'v3 · normale'], ['figure-v2-sorriso-vicino.png', 'v2 · sorriso'], ['figure-v3-sorriso-vicino.png', 'v3 · sorriso'],
    ['figure-v2-pendolare-porta.png', 'v2 · alla porta'], ['figure-v3-pendolare-porta.png', 'v3 · alla porta'], ['figure-v2-braccia-porta.png', 'v2 · braccia lunghe'], ['figure-v3-braccia-porta.png', 'v3 · braccia lunghe']], 405, 720, 4);
  await sheet('figure-v3-persone.png', [...PEOPLE.slice(0, 6).map((p) => [`figure-v3-${p}-vicino.png`, p]), ...PEOPLE.slice(0, 6).map((p) => [`figure-v3-${p}-porta.png`, p + ' · alla porta'])], 360, 640, 6, 'Figure v3: sei persone, da vicino e alla distanza della porta');
  await sheet('figure-v3-anomalie.png', [['figure-v3-occhio-viso.png', 'terzo occhio'], ['figure-v3-sorriso-viso.png', 'sorriso largo'], ['figure-v3-dita-vicino.png', 'sei dita'], ['figure-v3-braccia-porta.png', 'braccia lunghe'], ['tmp-ombra-si.png', 'normale: ombra'], ['tmp-ombra-no.png', 'senza ombra']], 360, 640, 6, 'Anomalie');
  await sheet('figure-v3-pose.png', [['figure-v3-profilo.png', 'profilo'], ['figure-v3-schiena.png', 'schiena'], ...['lean', 'lookback', 'shiver', 'knock', 'wave'].map((p) => [`figure-v3-posa-${p}.png`, 'posa: ' + p]), ['figure-v3-dietro-vetro.png', 'dietro il vetro']], 360, 640, 8, 'Profilo, schiena e pose');
  for (const f of tmp) fs.unlinkSync(path.join(shots, f));
  await browser.close();
  console.log(bad ? `FAILED: ${bad} error(s)` : 'ALL OK');
  process.exit(bad ? 1 : 0);
})();
