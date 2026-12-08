// Fa una "tavola" di fotogrammi dell'anteprima (serve a controllare a occhio la scena).
//   node shots.js preview.html out.png "t1,t2,..." [cine|orbit] [cols] [cellW] [yaw] [pitch] [dist] [focus]
'use strict';
const { chromium } = require('playwright');
const path = require('path');

(async () => {
  const [html, out, timesArg, mode = 'cine', colsArg = '4', cellArg = '480', yaw = '0.9', pitch = '0.28', dist = '30', focus = 'M'] = process.argv.slice(2);
  const times = timesArg.split(',');
  const cols = Number(colsArg);
  const cw = Number(cellArg);
  const ch = Math.round((cw * 9) / 16);
  const rows = Math.ceil(times.length / cols);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: cols * cw, height: rows * ch }, deviceScaleFactor: 1 });
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  await page.goto('file://' + path.resolve(html));
  await page.evaluate(() => window.EB.ready);
  await page.evaluate(({ times, cols, cw, ch, mode, yaw, pitch, dist, focus }) => {
    const EB = window.EB;
    EB.view.mode = mode;
    EB.view.overlay = false;
    EB.view.yaw = yaw; EB.view.pitch = pitch; EB.view.dist = dist; EB.view.focus = focus;
    const sheet = document.createElement('canvas');
    sheet.width = cols * cw;
    sheet.height = Math.ceil(times.length / cols) * ch;
    const g = sheet.getContext('2d');
    const fr = EB.rec.frames;
    const t0 = fr[EB.player.first].t;
    times.forEach((t, i) => {
      // t in secondi dall'inizio dell'anteprima; valori >= 1000 sono indici di fotogramma relativi
      // "2.5" = secondi di anteprima, "c2.07" = tempo di coreografia, "c2.07+3" = 3 fotogrammi dopo, "f120" = fotogramma
      let fi;
      const m = String(t).match(/^([cf]?)([\d.]+)(?:\+(\d+))?$/);
      const v = Number(m[2]);
      if (m[1] === 'f') fi = EB.player.first + v;
      else if (m[1] === 'c') fi = fr.findIndex((f) => f.ct >= v - 1e-6);
      else fi = fr.findIndex((f) => f.t - t0 >= v - 1e-6);
      if (fi < 0) fi = fr.length - 1;
      fi = Math.min(fr.length - 1, fi + Number(m[3] || 0));
      EB.show(fi);
      const x = (i % cols) * cw, y = Math.floor(i / cols) * ch;
      g.drawImage(EB.canvas, x, y, cw, ch);
      g.font = 'bold 15px sans-serif';
      g.fillStyle = 'rgba(0,0,0,0.6)'; g.fillRect(x, y, 150, 22);
      g.fillStyle = '#fff'; g.fillText(`c${fr[fi].ct.toFixed(2)} f${fi - EB.player.first}`, x + 5, y + 16);
    });
    document.body.innerHTML = '';
    document.body.style.margin = '0';
    document.body.appendChild(sheet);
  }, { times, cols, cw, ch, mode, yaw: Number(yaw), pitch: Number(pitch), dist: Number(dist), focus });
  await page.screenshot({ path: out });
  await browser.close();
  if (errors.length) {
    console.log('ERRORI PAGINA:\n' + errors.join('\n'));
    process.exit(1);
  }
  console.log('ok', out);
})();
