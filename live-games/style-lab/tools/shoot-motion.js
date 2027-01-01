// Motion check: for every motion an 8-frame strip from the side (the group is moved at motionSpeed, so the
// positions are the real ones) and from the front (in place), plus the measured foot slide during stance.
// Usage: node tools/shoot-motion.js http://localhost:PORT [motion ...]
const { chromium } = require('playwright');
const path = require('path'), fs = require('fs');
const base = process.argv[2] || 'http://localhost:8123';
const shots = path.join(__dirname, '..', 'shots');
const ALL = [['walk', 'pendolare'], ['walkHurry', 'studente'], ['walkOld', 'anziano'], ['walkHunched', 'anziano'], ['limp', 'normale'], ['scared', 'turista'], ['stepBack', 'turista'], ['turnL', 'pendolare'], ['turnR', 'vicina'], ['idle', 'normale'], ['idleSway', 'studente'], ['idleOld', 'anziano'],
  ['look', 'pendolare'], ['lookAround', 'vicina'], ['knock', 'studente'], ['knockHard', 'pendolare'], ['wave', 'turista'], ['peekGlass', 'occhio'], ['shiver', 'vicina'], ['cold', 'vicina'], ['checkWatch', 'anziano'], ['adjustBag', 'normale'], ['startle', 'studente']];
const want = process.argv.slice(3);
const LIST = want.length ? ALL.filter((m) => want.includes(m[0])) : ALL;
const W = 270, H = 480, CLIP = { x: 0, y: 96, width: 270, height: 340 };
(async () => {
  const browser = await chromium.launch();
  let bad = 0; const tmp = [], rows = [];
  const work = async ([motion, fig]) => {
    const page = await browser.newPage({ viewport: { width: W, height: H } });
    page.on('console', (m) => { if (m.type() === 'error' && !/ReadPixels/.test(m.text())) { bad++; console.log('ERR', motion, m.text().slice(0, 200)); } });
    page.on('pageerror', (e) => { bad++; console.log('PAGEERR', motion, e.message.slice(0, 300)); });
    await page.goto(`${base}/index.html?style=8&label=0&door=open&fig=${fig}&cam=strip&t=10&hud=0`);
    await page.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 3, null, { timeout: 15000 });
    const info = await page.evaluate((motion) => {
      const f = window.__world.getFigure(), g = f.group; window.__z0 = -3.75; window.__ev = [];
      f.opts.onEvent = (n, d) => window.__ev.push(n);
      const sp = f.motionSpeed(motion), tr = f.motionTurn(motion), dur = f.motionDuration(motion);
      // foot slide: advance the group like a game would and watch the planted foot
      f.setMotion(motion, { fade: 0 }); f.update({ time: 100 });
      let slide = 0; const st = {};
      const n = Math.round(Math.min(2.2 * dur, 8) * 60), V = g.position.constructor;
      const P = [], HEEL = new V(0, -0.07, -0.05), BALL = new V(0, -0.07, 0.13);
      for (let k = 0; k <= n; k++) { const tau = k / 60; g.position.set(0, 0, window.__z0 + sp * tau); g.rotation.y = tr * Math.min(tau, tr ? dur : 1e9); f.update({ time: 100 + tau }); P.push({ L: [f.jointWorld('foot.L', new V(), HEEL), f.jointWorld('foot.L', new V(), BALL)], R: [f.jointWorld('foot.R', new V(), HEEL), f.jointWorld('foot.R', new V(), BALL)] }); }
      // threshold-free: at every instant some part of one foot (heel or ball) is planted, so the slowest of the four
      // contact points should not move at all. slide = distance it covers, per step for gaits (2 steps a cycle), per second otherwise
      const m = Math.min(n, Math.round(dur * 60)); let acc = 0; const dd = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);
      for (let k = 1; k <= m; k++) acc += Math.min(dd(P[k].L[0], P[k - 1].L[0]), dd(P[k].L[1], P[k - 1].L[1]), dd(P[k].R[0], P[k - 1].R[0]), dd(P[k].R[1], P[k - 1].R[1]));
      slide = sp ? acc / 2 : acc / dur;
      return { sp, tr, dur, slide, events: [...new Set(window.__ev)].join(',') + ' x' + window.__ev.length };
    }, motion);
    console.log(motion.padEnd(11), `dur ${info.dur.toFixed(2)} s  speed ${info.sp.toFixed(2)} m/s  turn ${(info.tr * 57.3).toFixed(0)} deg/s  planted-foot slide ${(info.slide * 100).toFixed(1)} cm  events ${info.events}`);
    const span = Math.min(info.dur, 6.4);
    for (const view of ['lato', 'fronte']) for (let k = 0; k < 8; k++) {
      const tau = span * k / 8, file = `tmp-m-${motion}-${view}-${k}.png`;
      await page.evaluate(([motion, tau, view, sp, tr]) => {
        const f = window.__world.getFigure(), g = f.group; window.__setT(200);
        if (view === 'lato') { g.rotation.y = Math.PI / 2 + tr * tau; g.position.set(-0.62 * Math.sign(sp || 0) + sp * tau * (Math.abs(sp) > 1.6 ? 0.7 : 1), 0, window.__z0); }
        else { g.rotation.y = tr * tau; g.position.set(0, 0, window.__z0); }
        f.setMotion(motion, { fade: 0, at: tau }); f.update({ time: 200 });
        return new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
      }, [motion, tau, view, info.sp, info.tr]);
      await page.screenshot({ path: path.join(shots, file), clip: CLIP }); tmp.push(file);
    }
    rows.push({ motion, fig, info });
    await page.close();
  };
  const queue = LIST.slice();
  await Promise.all([0, 1].map(async () => { while (queue.length) await work(queue.shift()); }));
  rows.sort((a, b) => LIST.findIndex((m) => m[0] === a.motion) - LIST.findIndex((m) => m[0] === b.motion));
  const per = 3;
  for (let s = 0; s * per < rows.length; s++) {
    const part = rows.slice(s * per, s * per + per);
    const page = await browser.newPage({ viewport: { width: 8 * 182 + 16, height: part.length * (2 * 232 + 44) + 10 } });
    await page.setContent(`<style>body{margin:0;background:#101012;font-family:system-ui,sans-serif;color:#fff} h2{font-size:22px;margin:8px 10px 4px} .r{display:flex;gap:2px;padding:0 8px 2px} img{width:180px;height:227px;display:block;image-rendering:pixelated}</style>` +
      part.map((r) => `<h2>${r.motion} · ${r.fig} · ${r.info.dur.toFixed(2)} s · ${r.info.sp.toFixed(2)} m/s · scivolamento ${(r.info.slide * 100).toFixed(1)} cm</h2>` + ['lato', 'fronte'].map((v) => `<div class="r">${[0, 1, 2, 3, 4, 5, 6, 7].map((k) => `<img src="${base}/shots/tmp-m-${r.motion}-${v}-${k}.png">`).join('')}</div>`).join('')).join(''));
    await page.waitForFunction(() => [...document.images].every((i) => i.complete && i.naturalWidth > 0));
    await page.screenshot({ path: path.join(shots, want.length ? `tmp-motion-${s + 1}.png` : `figure-v4-moti-${s + 1}.png`) }); await page.close();
  }
  for (const f of tmp) fs.unlinkSync(path.join(shots, f));
  await browser.close();
  console.log(bad ? `FAILED: ${bad} error(s)` : 'ALL OK');
  process.exit(bad ? 1 : 0);
})();
