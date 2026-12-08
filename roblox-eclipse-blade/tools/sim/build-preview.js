// Incolla una o piu' registrazioni (compresse) dentro preview-template.html.
//   node build-preview.js rec.json out.html                      una mossa sola
//   node build-preview.js --out out.html Id=Nome=rec.json ...    piu' mosse, con il menu
//   node build-preview.js --split --out dir/index.html ...        i dati in dir/data/<Id>.txt, scaricati
//                                                                  quando si sceglie la mossa (serve un server web)
'use strict';
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const args = process.argv.slice(2);
const split = args[0] === '--split';
if (split) args.shift();
let outPath;
let items = [];
if (args[0] === '--out') {
  outPath = args[1];
  items = args.slice(2).map((a) => {
    const [id, name, file] = a.split('=');
    return { id, name, file };
  });
} else {
  outPath = args[1];
  items = [{ id: 'scena', name: 'Scena', file: args[0] }];
}
if (!outPath || !items.length || items.some((i) => !i.file)) {
  console.error('uso: node build-preview.js rec.json out.html   |   node build-preview.js --out out.html Id=Nome=rec.json ...');
  process.exit(2);
}
const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;');
const template = fs.readFileSync(path.join(__dirname, 'preview-template.html'), 'utf8');
// Le parti (13 numeri l'una: id, misura x3, posizione x3, rotazione x4, colore, opacita') cambiano
// poco da un fotogramma all'altro: di ognuna scrivo solo i gruppi cambiati rispetto al fotogramma
// prima. Formato: id, maschera (1 misura, 2 posizione, 4 rotazione, 8 colore+opacita'), valori.
// L'anteprima li riespande al caricamento (vedi unpackParts in preview-template.html).
const GROUPS = [[1, 4], [4, 7], [7, 11], [11, 13]];
function pack(file) {
  const rec = JSON.parse(fs.readFileSync(file, 'utf8'));
  let prevP = null;
  let prevIdx = new Map();
  for (const f of rec.frames) {
    if (!f.parts) continue;
    const P = f.parts;
    const out = [];
    const idx = new Map();
    for (let i = 0; i < P.length; i += 13) {
      const id = P[i];
      const o = prevIdx.get(id);
      let mask = 0;
      const vals = [];
      GROUPS.forEach(([a, b], g) => {
        let same = o !== undefined;
        if (same) for (let k = a; k < b; k++) if (P[i + k] !== prevP[o + k]) { same = false; break; }
        if (!same) { mask |= 1 << g; for (let k = a; k < b; k++) vals.push(P[i + k]); }
      });
      out.push(id, mask, ...vals);
      idx.set(id, i);
    }
    delete f.parts;
    f.pp = out;
    prevP = P;
    prevIdx = idx;
  }
  return Buffer.from(JSON.stringify(rec));
}

const blocks = items.map((it) => {
  const packed = zlib.deflateSync(pack(it.file), { level: 9 }).toString('base64');
  if (split) {
    const dir = path.join(path.dirname(outPath), 'data');
    fs.mkdirSync(dir, { recursive: true });
    fs.writeFileSync(path.join(dir, `${it.id}.txt`), packed);
    return `<script class="data" data-id="${esc(it.id)}" data-name="${esc(it.name)}" data-src="data/${esc(it.id)}.txt" type="application/octet-stream"></script>`;
  }
  return `<script class="data" data-id="${esc(it.id)}" data-name="${esc(it.name)}" type="application/octet-stream">${packed}</script>`;
});
fs.writeFileSync(outPath, template.replace('/*DATA*/', () => blocks.join('\n')));
console.log(`${outPath}: ${(fs.statSync(outPath).size / 1024).toFixed(0)} kB, ${items.length} mosse`);
