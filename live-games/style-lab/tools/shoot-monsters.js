// Monster library check and contact sheets (one page, no reloads).
//   python3 -m http.server 8411          (in style-lab/)
//   node tools/shoot-monsters.js http://localhost:8411 [id,id,...] [check|walk|scare|idle|all]
// check: every state of every monster must run without errors or NaN; prints triangles, CPU ms per animation tick,
//        and the worst slide (cm) of a planted foot/hand while the group moves at gait.speed.
// walk / scare / idle: shots/mostri-camminata-<first id>.png, mostri-scatto-<first id>.png, mostri-tutti.png (6 monsters per sheet).
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');
const base = process.argv[2] || 'http://localhost:8411', only = process.argv[3] && process.argv[3] !== 'tutti' ? process.argv[3].split(',') : null, what = process.argv[4] || 'all';
const shots = path.join(__dirname, '..', 'shots'), run = (k) => what === 'all' || what === k;

(async () => {
  const browser = await chromium.launch(), page = await browser.newPage({ viewport: { width: 360, height: 640 } }), errors = [];
  page.on('console', (m) => { if ((m.type() === 'error' || m.type() === 'warning') && !/GPU stall due to ReadPixels|favicon/.test(m.text())) errors.push(`${m.type()}: ${m.text().slice(0, 300)}`); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + e.message));
  await page.goto(`${base}/monsters.html?label=0&t=0`);
  await page.waitForFunction(() => window.__mostri && window.__mostri.frames > 1, null, { timeout: 20000 });
  const all = await page.evaluate(() => Object.fromEntries(Object.entries(window.__lib.MONSTERS).map(([k, m]) => [k, { nome: m.nome, stati: m.stati, durations: m.durations }])));
  const ids = Object.keys(all).filter((id) => !only || only.includes(id));

  if (run('check')) for (const id of ids) {
    const r = await page.evaluate((id) => {
      const { MONSTERS, buildMonster, kit } = window.__lib, M = MONSTERS[id], t0 = performance.now(), m = buildMonster(id, kit, {}), out = { id, triangoli: m.triangles(), build: Math.round(performance.now() - t0), err: [] };
      let sum = 0, n = 0, worst = 0, who = '';
      for (const st of M.stati) {
        const sp = st === 'run' ? M.gait.runSpeed : st === 'retreat' ? -M.gait.speed : /walk|approach/.test(st) ? M.gait.speed : 0, start = {};
        m.group.position.set(0, 0, 0); m.setState(st, 100);
        for (let i = 0; i < 300; i++) {
          m.group.position.z = sp * i / 60; const a = performance.now();
          try { m.update({ time: 100 + i / 60 }); } catch (e) { out.err.push(`${st}: ${e.message}`); break; }
          const d = performance.now() - a; if (d > 0.25) { sum += d; n++; }
          if (sp && i > 30) for (const c of m.contacts()) { if (!c.planted) { start[c.name] = null; continue; } if (!start[c.name]) { start[c.name] = c.p; continue; } const s = 100 * Math.hypot(c.p[0] - start[c.name][0], c.p[2] - start[c.name][2]); if (s > worst) { worst = s; who = `${st}/${c.name}`; } }
          if (i % 25 === 0 && !m.rig.pos.every(Number.isFinite)) { out.err.push(st + ': NaN'); break; }
        }
      }
      m.dispose(); return { ...out, ms: +(sum / n).toFixed(2), scivolata: +worst.toFixed(1), who };
    }, id);
    if (r.err.length) errors.push(`${id}: ${r.err.join('; ')}`);
    if (r.scivolata >= 2) errors.push(`${id}: planted contact slides ${r.scivolata} cm (${r.who})`);
    console.log(id.padEnd(11), `tri ${r.triangoli}`.padEnd(10), `ms/tick ${r.ms}`.padEnd(14), `slide ${r.scivolata} cm`.padEnd(15), `build ${r.build} ms`, all[id].stati.join('/'));
  }

  const sheet = async (file, rows, scale = 0.5) => {
    const data = await page.evaluate(async ({ rows, scale }) => {
      const w = Math.round(360 * scale), h = Math.round(640 * scale), n = Math.max(...rows.map((r) => r.cells.length)), c = document.createElement('canvas');
      c.width = n * (w + 2); c.height = rows.length * (h + 18); const g = c.getContext('2d'); g.fillStyle = '#0c0c0e'; g.fillRect(0, 0, c.width, c.height); g.font = '600 12px system-ui, sans-serif';
      for (let j = 0; j < rows.length; j++) for (let i = 0; i < rows[j].cells.length; i++) {
        const im = new Image(); im.src = window.__cell(rows[j].cells[i][0]); await im.decode(); const x = i * (w + 2), y = j * (h + 18);
        g.drawImage(im, x, y, w, h); g.fillStyle = '#ddd'; g.fillText(rows[j].cells[i][1], x + 3, y + h + 13); await new Promise((r) => setTimeout(r));
      }
      return c.toDataURL('image/png');
    }, { rows, scale });
    fs.writeFileSync(path.join(shots, file), Buffer.from(data.split(',')[1], 'base64')); console.log('shots/' + file);
  };
  const groups = []; for (let i = 0; i < ids.length; i += 6) groups.push(ids.slice(i, i + 6));
  const tag = only ? '-' + ids[0] : '';   // a partial run names its sheets after the first id
  if (run('walk')) for (let k = 0; k < groups.length; k++) await sheet(`mostri-camminata-${groups[k][0]}.png`, groups[k].map((id) => { const q = all[id].durations.walk / 4; return { cells: [...[0, 1, 2, 3, 4, 5].map((i) => [`m=${id}&state=walk&t=${(1.2 + i * q).toFixed(2)}`, i ? `${(1.2 + i * q).toFixed(1)} s` : all[id].nome]), ...[0, 1, 2, 3].map((i) => [`m=${id}&state=walk&move=0&yaw=90&t=${(1.2 + i * q).toFixed(2)}`, 'profilo'])] }; }));
  if (run('scare')) for (let k = 0; k < groups.length; k++) await sheet(`mostri-scatto-${groups[k][0]}.png`, groups[k].map((id) => ({ cells: ['lunge', 'lunge2'].flatMap((st) => [0.14, 0.27, 0.34, 0.52, 0.9].map((f, i) => [`m=${id}&state=${st}&cam=vicino&t=${(f * all[id].durations[st]).toFixed(2)}`, `${i ? '' : all[id].nome + ' '}${st} ${(f * all[id].durations[st]).toFixed(1)} s`])) })));
  if (run('idle')) { const rows = []; for (let i = 0; i < ids.length; i += 6) rows.push({ cells: ids.slice(i, i + 6).map((id) => [`m=${id}&state=idle&t=2.3`, all[id].nome]) }); await sheet(`mostri-tutti${tag}.png`, rows, 0.75); }
  await browser.close();
  console.log(errors.length ? 'FAILED\n' + [...new Set(errors)].join('\n') : 'ALL OK: zero console/page errors'); process.exit(errors.length ? 1 : 0);
})();
