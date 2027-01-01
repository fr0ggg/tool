// Numeric checks of the motion layer: cross-fade continuity, cost, triangles, mimic sync, events.
// Usage: node tools/check-motion.js   (server on http://localhost:8123)
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(), page = await b.newPage({ viewport: { width: 270, height: 480 } }); let bad = 0;
  page.on('pageerror', (e) => { bad++; console.log('PAGEERR', e.message.slice(0, 300)); });
  await page.goto('http://localhost:8123/index.html?style=8&label=0&door=open&fig=normale&t=10');
  await page.waitForFunction(() => window.__styleLab && window.__styleLab.frames > 3);
  const r = await page.evaluate(() => {
    const w = window.__world, out = {}; const V = w.getFigure().group.position.constructor;
    // cross-fades: largest jump of the wrist and head between two 60 fps frames through a chain of motions
    const f = w.getFigure(); let t = 50, worst = 0; const prev = {}, prev2 = {}; const names = ['wrist.L', 'wrist.R', 'head', 'foot.L'];
    const seq = [[0, 'walk'], [1.5, 'idle'], [3, 'knock'], [3.8, 'walkHurry'], [5, 'turnL'], [6, 'peekGlass'], [8, 'stepBack'], [9, null], [10, 'wave'], [11, 'startle']];
    for (let k = 0; k < 13 * 60; k++) { const tau = k / 60; for (const s of seq) if (Math.abs(s[0] - tau) < 1e-6) f.setMotion(s[1], { fade: 0.3 }); t += 1 / 60; f.update({ time: t });
      for (const n of names) { const p = f.jointWorld(n, new V()); if (prev[n] && prev2[n] && seq.some((s) => tau - s[0] >= 0 && tau - s[0] < 0.05)) worst = Math.max(worst, p.clone().sub(prev[n]).sub(prev[n].clone().sub(prev2[n])).length()); prev2[n] = prev[n]; prev[n] = p; } }
    out.maxVelocityStepAtSwitchCm = +(worst * 100).toFixed(1);
    // cost and triangles
    const tri = {}, ms = {};
    for (const p of ['normale', 'pendolare', 'studente', 'anziano', 'vicina', 'turista']) { w.setFigure({ ...window.__presets[p] }); const g = w.getFigure(); tri[p] = g.triangles(); g.setMotion('walk'); const t0 = performance.now(); for (let k = 0; k < 300; k++) g.update({ time: 20 + k / 60 }); ms[p] = +((performance.now() - t0) / 300).toFixed(3); }
    out.triangles = tri; out.updateMs = ms;
    // mimic sync: two plays of the same gesture are identical; a normal person varies
    const twice = (mimic) => { w.setFigure({ mimic }); const g = w.getFigure(); const run = (t0) => { g.setMotion('knock', { fade: 0 }); const a = []; for (let k = 0; k < 80; k++) { g.update({ time: t0 + k / 30 }); a.push(g.jointWorld('wrist.L', new V()).y); } return a; }; const A = run(1000), B = run(2000); return +(Math.max(...A.map((v, i) => Math.abs(v - B[i]))) * 100).toFixed(2); };
    out.repeatDiffCm = { normal: twice(null), sync: twice('sync'), still: twice('still') };
    // events of one knock + 3 s of walking
    const ev = []; w.setFigure({ onEvent: (n, d) => ev.push(n + (typeof d === 'number' ? ':' + d : '')) }); const g = w.getFigure(); g.setMotion('walk', { fade: 0 }); for (let k = 0; k < 66; k++) g.update({ time: 30 + k / 30 }); g.setMotion('knock'); for (let k = 0; k < 70; k++) g.update({ time: 33 + k / 30 });
    out.events = ev.join(' '); out.motions = g.motions.join(',');
    out.speeds = Object.fromEntries(['walk', 'walkHurry', 'walkOld', 'walkHunched', 'limp', 'stepBack'].map((n) => [n, +g.motionSpeed(n).toFixed(2)]));
    return out; });
  console.log(JSON.stringify(r, null, 1)); await b.close(); console.log(bad ? 'FAILED' : 'OK');
})();
