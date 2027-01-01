// quick look: node tools/one.js OUTDIR name::query [name::query ...]
const { chromium } = require('playwright');
(async () => { const b = await chromium.launch(); const out = process.argv[2];
  await Promise.all(process.argv.slice(3).map(async (spec) => { const [name, query] = spec.split('::'); const p = await b.newPage({ viewport: { width: 540, height: 960 } });
    p.on('console', (m) => { if (m.type() === 'error' && !/ReadPixels/.test(m.text())) console.log('ERR', name, m.text().slice(0, 300)); }); p.on('pageerror', (e) => console.log('PAGEERR', name, e.message.slice(0, 400)));
    await p.goto(`http://localhost:8123/index.html?style=8&label=0&door=open&${query}`); await p.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 5, null, { timeout: 15000 }).catch(() => console.log('no frames', name));
    await p.waitForTimeout(300); await p.screenshot({ path: `${out}/${name}.png` }); await p.close(); }));
  await b.close(); })();
