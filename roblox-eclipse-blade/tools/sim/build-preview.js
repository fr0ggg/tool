// Incolla una o piu' registrazioni (compresse) dentro preview-template.html.
//   node build-preview.js rec.json out.html                      una mossa sola
//   node build-preview.js --out out.html Id=Nome=rec.json ...    piu' mosse, con il menu
'use strict';
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const args = process.argv.slice(2);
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
const blocks = items.map((it) => {
  const packed = zlib.deflateSync(fs.readFileSync(it.file), { level: 9 }).toString('base64');
  return `<script class="data" data-id="${esc(it.id)}" data-name="${esc(it.name)}" type="application/octet-stream">${packed}</script>`;
});
fs.writeFileSync(outPath, template.replace('/*DATA*/', () => blocks.join('\n')));
console.log(`${outPath}: ${(fs.statSync(outPath).size / 1024).toFixed(0)} kB, ${items.length} mosse`);
