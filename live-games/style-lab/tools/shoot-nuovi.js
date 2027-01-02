// Contact sheets and measurements of the new monsters. One browser page.
//   node tools/shoot-nuovi.js <id[,id]> <studio|scena|misura|finale> [out.png] ['json list or js expression'] ['json options']
// The list is a JS expression; S(state, t0, t1, n, extra) makes a strip of n frames.
const path = require('path'), http = require('http'), fs = require('fs');
let pw; try { pw = require('playwright'); } catch { pw = require('/opt/node-tools/node_modules/playwright'); }
const ROOT = path.join(__dirname, '..'), TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.png': 'image/png' };
const S = (st, a, b, n, x = {}) => Array.from({ length: n }, (_, i) => ({ st, t: +(a + (b - a) * (n > 1 ? i / (n - 1) : 0)).toFixed(3), ...x }));
(async () => {
  const [ids, mode, out, list, opts] = process.argv.slice(2);
  const srv = http.createServer((q, r) => { const f = path.join(ROOT, decodeURIComponent(q.url.split('?')[0])); if (!f.startsWith(ROOT) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) { r.writeHead(404); return r.end(); } r.writeHead(200, { 'content-type': TYPES[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(r); });
  await new Promise((ok) => srv.listen(0, ok));
  const br = await pw.chromium.launch(), page = await br.newPage({ viewport: { width: 200, height: 360 } }), errs = new Set();
  page.on('console', (m) => { if ((m.type() === 'error' || m.type() === 'warning') && !/GPU stall|favicon|404/.test(m.text())) errs.add(m.text().slice(0, 300)); });
  page.on('pageerror', (e) => errs.add('pageerror: ' + (e.stack || e.message).split('\n').slice(0, 4).join(' | ')));
  try {
    await page.goto(`http://localhost:${srv.address().port}/monsters-nuovi.html`);
    await page.waitForFunction(() => window.banco, null, { timeout: 20000 });
    const save = (f, u) => { fs.writeFileSync(f, Buffer.from(u.split(',')[1], 'base64')); console.log(f); };
    const all = ids === 'tutti' ? await page.evaluate(() => banco.ids) : ids.split(',');
    for (const id of all) {
      if (mode === 'misura') { console.log(id, JSON.stringify(await page.evaluate((i) => banco.misura(i), id), null, 1)); continue; }
      if (mode === 'valuta') { console.log(JSON.stringify(await page.evaluate(out))); continue; }
      if (mode === 'striscia') {   // every lunge: 11 frames in the corridor, and the same from the side
        const M0 = await page.evaluate((i) => ({ d: banco.MONSTERS[i].durations, t: banco.MONSTERS[i].tempi }), id), L = [], f = list ? Number(list) : 11;
        for (const st of ['lunge', 'lunge2']) { const t = M0.t[st], q = f === 11 ? [0.25, t.windup, (t.windup + t.beat) / 2, t.beat, t.attack, (t.attack + t.hold) / 2, t.hold + 0.05, (t.hold + t.exit) / 2, t.exit - 0.05, (t.exit + t.end) / 2, t.end - 0.1] : S(st, 0.1, M0.d[st] - 0.1, f).map((x) => x.t); for (const x of q) L.push({ st, t: x }); }
        const f1 = out.replace('%', id); save(f1, await page.evaluate(([i, l, o]) => banco.scena(i, l, o), [id, L, { cols: f, scale: 0.4, gain: 1.3 }]));
        if (!opts) save(f1.replace('.jpg', '-lato.jpg'), await page.evaluate(([i, l, o]) => banco.studio(i, l, o), [id, L.map((x) => ({ ...x, yaw: -68, abs: 0.5 })), { cols: f, w: 144, h: 200, span: 2.9, cy: 1.2 }])); continue;
      }
      if (mode === 'corpo') {   // design sheet: front/side in the studio, walk and entrances in the corridor
        const g = await page.evaluate((i) => banco.MONSTERS[i].gait.speed, id), f1 = out.replace('%', id), C = { cam: 'corridoio', z: -1.9, move: false }, A = { abs: 0 };
        save(f1, await page.evaluate(([i, l, o]) => banco.studio(i, l, o), [id, [{ st: 'idle', t: 1, yaw: 0 }, { st: 'idle', t: 1, yaw: 45 }, { st: 'idle', t: 1, yaw: 90 }, { st: 'idle', t: 1, yaw: 180 }, ...S('walk', 1, 1 + 1.1 / g, 6, { yaw: 60 }), ...S('unfold', 0.2, 2.7, 5, { yaw: 25 }), ...S('turn', 0.3, 2.3, 3, { yaw: 25 }), { st: 'reveal', t: 1.6, yaw: 15 }, { st: 'run', t: 0.6, yaw: 60 }], { cols: 10, w: 158, h: 210, span: 2.9, cy: 1.2 }]));
        save(f1.replace('.jpg', '-s.jpg'), await page.evaluate(([i, l, o]) => banco.scena(i, l, o), [id, [...S('walk', 0.6, 2.6 / g, 6), { st: 'reveal', t: 1.8 }, { st: 'peek', t: 1.5 }, { st: 'unfold', t: 1.3 }], { cols: 9, scale: 0.48, gain: 1.3 }])); continue;
      }
      if (mode === 'finale') {
        const d = await page.evaluate((i) => banco.MONSTERS[i].durations, id), sh = path.join(ROOT, 'shots', `mostri-nuovi-${id}`);
        const C = { cam: 'porta' }, w = [...S('idle', 0.5, 0.5, 1, C), ...S('walk', 0.4, Math.min(6, 1.9 / (await page.evaluate((i) => banco.MONSTERS[i].gait.speed, id))), 7)];
        save(`${sh}-cammina.jpg`, await page.evaluate(([i, l, o]) => banco.scena(i, l, o), [id, w, { cols: 8, scale: 0.5, gain: 1.35 }]));
        save(`${sh}-scatto.jpg`, await page.evaluate(([i, l, o]) => banco.scena(i, l, o), [id, [...S('lunge', 0.3, d.lunge - 0.15, 8), ...S('lunge2', 0.3, d.lunge2 - 0.15, 8)], { cols: 8, scale: 0.5, gain: 1.35 }]));
        continue;
      }
      save(out.replace('%', id), await page.evaluate(([i, l, o, m]) => banco[m](i, l, o), [id, eval(list), opts ? eval(`(${opts})`) : {}, mode]));
    }
  } catch (e) { errs.add(String(e).slice(0, 600)); }
  await br.close(); srv.close(); console.log(errs.size ? 'ERRORI:\n' + [...errs].join('\n') : 'ok');
})();
