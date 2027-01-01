// Ten different people (face shape, age, build, hair) in close-up: shots/figure-v5-volti.png
// Usage: node tools/shoot-people.js [http://localhost:PORT]
const { chromium } = require('playwright'); const path = require('path');
const base = process.argv[2] || 'http://localhost:8123';
const P = [['normale', { seed: 3 }], ['pendolare', { seed: 8 }], ['studente', { seed: 5, age: 'adult', cap: null }], ['anziano', { seed: 2 }], ['vicina', { seed: 4 }], ['turista', { seed: 6 }],
  ['', { clothing: 'shirt', hair: 'short', hairColor: '#8a8378', age: 'old', skin: '#a87858', seed: 11, clothColor: '#4f5f6c' }], ['', { clothing: 'jacket', hair: 'bun', hairColor: '#6a3a22', skin: '#dcb49a', seed: 12, bust: 0.7, clothColor: '#5a3440' }],
  ['', { clothing: 'hoodie', hair: 'bald', beard: 'beard', hairColor: '#20160f', skin: '#6e4a34', build: 'heavy', seed: 13, clothColor: '#3c4a44' }], ['', { clothing: 'coat', hair: 'sidepart', hairColor: '#b09a6a', beard: 'stubble', skin: '#d8ab90', seed: 14, clothColor: '#39404c' }]];
(async () => { const b = await chromium.launch(); let bad = 0; const im = [];
  const p = await b.newPage({ viewport: { width: 540, height: 960 } }); p.on('pageerror', (e) => { bad++; console.log(e.message); });
  for (const [fig, fo] of P) { await p.goto(`${base}/index.html?style=8&label=0&door=open&hud=0&fig=${fig}&fo=${encodeURIComponent(JSON.stringify(fo))}&cam=viso&t=0`); await p.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 4);
    await p.evaluate(() => { const f = window.__world.getFigure(), V = f.group.position.constructor; const c = window.__world.camera; f.lookAt(c.getWorldPosition(new V())); window.__setT(3); return new Promise((r) => setTimeout(r, 350)); });
    im.push((await p.screenshot({ clip: { x: 0, y: 300, width: 540, height: 620 } })).toString('base64')); }
  await p.setViewportSize({ width: 5 * 380, height: 2 * 436 }); await p.setContent(`<body style="margin:0;background:#101012;display:flex;flex-wrap:wrap">${im.map((d) => `<img style="width:380px;height:436px" src="data:image/png;base64,${d}">`).join('')}`);
  await p.screenshot({ path: path.join(__dirname, '..', 'shots', 'figure-v5-volti.png') }); await b.close(); console.log(bad ? 'FAILED' : 'ALL OK'); })();
