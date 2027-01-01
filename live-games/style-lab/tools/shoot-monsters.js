// Monster library check: every monster in every state must render with zero console/page
// errors; saves door-distance and close-up shots, a motion strip per monster and a contact sheet.
// Usage: node tools/shoot-monsters.js http://localhost:PORT [id,id,...]
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');
const base = process.argv[2] || 'http://localhost:8411';
const only = process.argv[3] ? process.argv[3].split(',') : null;
const shots = path.join(__dirname, '..', 'shots');
const STATO = { idle: 'fermo', approach: 'si avvicina', reveal: 'ti vede', lunge: 'scatto', peek: 'sbircia' };

(async () => {
  const browser = await chromium.launch();
  let bad = 0;
  const page = await browser.newPage({ viewport: { width: 540, height: 960 } });
  let errors = [];
  page.on('console', (m) => { if ((m.type() === 'error' || m.type() === 'warning') && !/GPU stall due to ReadPixels/.test(m.text())) errors.push(`${m.type()}: ${m.text().slice(0, 300)}`); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + e.message));
  page.on('requestfailed', (r) => errors.push('requestfailed: ' + r.url()));
  const shoot = async (query, file) => {
    errors = [];
    await page.goto(`${base}/monsters.html?label=0&${query}`);
    await page.waitForFunction(() => window.__mostri && window.__mostri.frames > 4, null, { timeout: 20000 }).catch(() => errors.push('no frames rendered'));
    await page.waitForTimeout(120);
    const st = await page.evaluate(() => window.__mostri || {});
    for (const e of st.errors || []) errors.push('build: ' + e.slice(0, 300));
    if (file) await page.screenshot({ path: path.join(shots, file) });
    if (errors.length) { console.log('  ERRORS', query, '\n   ' + errors.join('\n   ')); bad += errors.length; }
    return st;
  };
  await page.goto(`${base}/monsters.html?label=0`);
  await page.waitForFunction(() => window.__mostri, null, { timeout: 20000 });
  const M = await page.evaluate(async () => (await import('./src/monsters.js')).MONSTERS);
  const ids = Object.keys(M).filter((id) => !only || only.includes(id));
  const tmp = [];
  const sheet = async (file, cells, cw, ch, cols, title) => {
    const rows = Math.ceil(cells.length / cols);
    const p2 = await browser.newPage({ viewport: { width: cols * (cw + 12) + 12, height: rows * (ch + 50) + (title ? 62 : 12) } });
    await p2.setContent(`<style>body{margin:0;background:#0c0c0e;font-family:system-ui,sans-serif;color:#fff}
      h1{font-size:28px;margin:12px 14px 4px} .g{display:flex;flex-wrap:wrap;gap:12px;padding:6px 12px}
      figure{margin:0;width:${cw}px} img{width:${cw}px;height:${ch}px;display:block;image-rendering:pixelated;border:1px solid #333}
      figcaption{font-size:21px;font-weight:600;padding:7px 0;text-align:center;white-space:nowrap}</style>
      ${title ? `<h1>${title}</h1>` : ''}<div class="g">${cells.map(([f, cap]) => `<figure><img src="${base}/shots/${f}"><figcaption>${cap}</figcaption></figure>`).join('')}</div>`);
    await p2.waitForFunction(() => [...document.images].every((i) => i.complete && i.naturalWidth > 0));
    await p2.screenshot({ path: path.join(shots, file) }); await p2.close();
  };
  for (const id of ids) {
    const m = M[id];
    // every state at three moments: must not throw
    for (const st of m.stati) for (const t of [0, 0.3, 2.4]) await shoot(`m=${id}&state=${st}&t=${t}`, null);
    const a = await shoot(`m=${id}&state=idle&cam=porta&t=2.3`, `mostri-${id}.png`);
    await shoot(`m=${id}&state=lunge&cam=vicino&t=0.7`, `mostri-${id}-vicino.png`);
    const strip = [['idle', 1.0, 'porta'], ['approach', 0.5, 'porta'], ['approach', 0.75, 'porta'], ['reveal', 1.2, 'porta'], ['lunge', 0.25, 'vicino'], [m.stati.includes('peek') ? 'peek' : 'lunge', m.stati.includes('peek') ? 2.2 : 0.7, m.stati.includes('peek') ? 'porta' : 'vicino']];
    const cells = [];
    for (let i = 0; i < strip.length; i++) { const [st, t, cam] = strip[i], f = `tmp-mostri-${id}-${i}.png`; await shoot(`m=${id}&state=${st}&cam=${cam}&t=${t}`, f); tmp.push(f); cells.push([f, `${STATO[st]} · ${t.toFixed(2)} s`]); }
    await sheet(`mostri-${id}-movimento.png`, cells, 270, 480, 6, `${m.nome}: fermo, avvicinamento, rivelazione, scatto, sbirciata`);
    console.log(id.padEnd(11), `triangles ${a.triangles}`, 'stati', m.stati.join('/'));
  }
  if (!only) await sheet('mostri-tutti.png', ids.map((id) => [`mostri-${id}.png`, M[id].nome]), 270, 480, 6, 'Mostri: le aberrazioni alla distanza della porta');
  for (const f of tmp) fs.unlinkSync(path.join(shots, f));
  await browser.close();
  console.log(bad ? `FAILED: ${bad} error(s)` : 'ALL OK: zero console/page errors');
  process.exit(bad ? 1 : 0);
})();
