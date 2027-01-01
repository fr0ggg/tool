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
      if (mode === 'finale') {
        const d = await page.evaluate((i) => banco.MONSTERS[i].durations, id), sh = path.join(ROOT, 'shots', `mostri-nuovi-${id}`);
        const C = { cam: 'porta' }, w = [...S('idle', 0.5, 0.5, 1, C), ...S('walk', 0.4, Math.min(6, 1.9 / (await page.evaluate((i) => banco.MONSTERS[i].gait.speed, id))), 7)];
        save(`${sh}-cammina.png`, await page.evaluate(([i, l, o]) => banco.scena(i, l, o), [id, w, { cols: 8, scale: 0.5, gain: 1.35 }]));
        save(`${sh}-scatto.png`, await page.evaluate(([i, l, o]) => banco.scena(i, l, o), [id, [...S('lunge', 0.3, d.lunge - 0.15, 8), ...S('lunge2', 0.3, d.lunge2 - 0.15, 8)], { cols: 8, scale: 0.5, gain: 1.35 }]));
        continue;
      }
      save(out.replace('%', id), await page.evaluate(([i, l, o, m]) => banco[m](i, l, o), [id, eval(list), opts ? eval(`(${opts})`) : {}, mode]));
    }
  } catch (e) { errs.add(String(e).slice(0, 600)); }
  await br.close(); srv.close(); console.log(errs.size ? 'ERRORI:\n' + [...errs].join('\n') : 'ok');
})();
