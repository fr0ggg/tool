// Verifies all 7 styles (no console/page errors, animation frames advance) and saves
// one 540x960 screenshot per style plus the contact sheet shots/confronto.png.
// Usage: node tools/shoot.js http://localhost:PORT
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');

const base = process.argv[2] || 'http://localhost:8123';
const shots = path.join(__dirname, '..', 'shots');
const NAMES = {
  1: ['pixel-art-sporco-2.5d', 'Pixel art sporco 2.5D'], 2: ['ps1', 'PS1'], 3: ['3d-pixel-art', '3D pixel art'],
  4: ['1-bit-dither', '1-bit dither'], 5: ['vhs', 'VHS'], 6: ['game-boy-4-colori', 'Game Boy 4 colori'], 7: ['ps2', 'PS2'], 8: ['psx-ibrido', 'PSX ibrido'],
};

(async () => {
  fs.mkdirSync(shots, { recursive: true });
  const browser = await chromium.launch({ args: (process.env.GLARGS || '').split(' ').filter(Boolean) });
  let bad = 0;
  const shoot = async (url, file) => {
    const page = await browser.newPage({ viewport: { width: 540, height: 960 } });
    const errors = [];
    page.on('console', (m) => { if ((m.type() === 'error' || m.type() === 'warning') && !/GPU stall due to ReadPixels/.test(m.text())) errors.push(`${m.type()}: ${m.text()}`); });
    page.on('pageerror', (e) => errors.push('pageerror: ' + e.message));
    page.on('requestfailed', (r) => errors.push('requestfailed: ' + r.url()));
    await page.goto(url);
    await page.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 5, null, { timeout: 15000 }).catch(() => errors.push('no frames rendered'));
    await page.waitForTimeout(300);
    await page.screenshot({ path: file });
    const st = await page.evaluate(() => window.__styleLab);
    console.log(path.basename(file), JSON.stringify(st), errors.length ? 'ERRORS:\n  ' + errors.join('\n  ') : 'ok (0 errors)');
    bad += errors.length;
    await page.close();
  };
  for (let n = 1; n <= 8; n++) await shoot(`${base}/index.html?style=${n}&t=2.0&label=0`, path.join(shots, `stile-${n}-${NAMES[n][0]}.png`));
  await shoot(`${base}/index.html?style=6&gb=freddo&t=2.0&label=0`, path.join(shots, 'stile-6b-game-boy-freddo.png'));

  // style 8 extras: three people close up (one normal, two with one anomaly each), open door, HUD icons
  await shoot(`${base}/index.html?style=8&t=2.0&label=0&door=open&cam=close&fig=normale`, path.join(shots, 'stile-8-figura-normale.png'));
  await shoot(`${base}/index.html?style=8&t=2.0&label=0&door=open&cam=close&fig=sorriso`, path.join(shots, 'stile-8-figura-sorriso.png'));
  await shoot(`${base}/index.html?style=8&t=2.0&label=0&door=open&cam=close&fig=dita`, path.join(shots, 'stile-8-figura-dita.png'));
  await shoot(`${base}/index.html?style=8&t=2.0&label=0&door=open&cam=close&fig=occhio`, path.join(shots, 'stile-8-figura-occhio.png'));
  await shoot(`${base}/index.html?style=8&t=2.0&label=0&door=open&fig=braccia&hud=1`, path.join(shots, 'stile-8-porta-aperta.png'));

  // live run: switch styles with the keyboard, unfrozen clock, label visible
  {
    const page = await browser.newPage({ viewport: { width: 540, height: 960 } });
    const errors = [];
    page.on('console', (m) => { if ((m.type() === 'error' || m.type() === 'warning') && !/GPU stall due to ReadPixels/.test(m.text())) errors.push(m.text()); });
    page.on('pageerror', (e) => errors.push(e.message));
    await page.goto(`${base}/index.html`);
    for (let n = 1; n <= 8; n++) {
      await page.keyboard.press(String(n));
      await page.waitForTimeout(500);
      const st = await page.evaluate(() => ({ ...window.__styleLab, label: document.getElementById('label').textContent }));
      if (st.style !== n) errors.push(`key ${n} did not switch (style=${st.style})`);
      if (n === 6) { await page.keyboard.press('g'); await page.waitForTimeout(200); st.afterG = await page.evaluate(() => document.getElementById('label').textContent); }
      console.log('key', n, JSON.stringify(st));
    }
    await page.screenshot({ path: path.join(shots, 'live-con-etichetta.png') });
    console.log('live keyboard run:', errors.length ? 'ERRORS ' + errors.join(' | ') : 'ok (0 errors)');
    bad += errors.length;
    await page.close();
  }

  // contact sheet: the two favourites and the house style built from them
  const page = await browser.newPage({ viewport: { width: 1780, height: 1110 } });
  const cell = (n) => `<figure><img src="${base}/shots/stile-${n}-${NAMES[n][0]}.png"><figcaption><b>${n}</b> ${NAMES[n][1]}</figcaption></figure>`;
  await page.setContent(`<style>
    body{margin:0;background:#101012;font-family:system-ui,sans-serif;color:#fff}
    .row{display:flex;justify-content:center;gap:40px;padding:30px 0 0}
    figure{margin:0;width:540px} img{width:540px;height:960px;display:block;image-rendering:pixelated;border:2px solid #333}
    figcaption{font-size:44px;font-weight:600;padding:14px 0 8px;text-align:center;white-space:nowrap}
    b{display:inline-block;background:#f2c14e;color:#000;border-radius:10px;padding:0 16px;margin-right:10px}
  </style><div class="row">${[2, 7, 8].map(cell).join('')}</div>`);
  await page.waitForFunction(() => [...document.images].every((i) => i.complete && i.naturalWidth > 0));
  await page.screenshot({ path: path.join(shots, 'confronto.png') });
  await browser.close();
  console.log(bad ? `FAILED: ${bad} error(s)` : 'ALL OK');
  process.exit(bad ? 1 : 0);
})();
