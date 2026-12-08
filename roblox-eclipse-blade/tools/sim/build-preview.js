// Incolla la registrazione (compressa) dentro preview-template.html.
//   node build-preview.js rec.json out.html
'use strict';
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const [recPath, outPath] = process.argv.slice(2);
if (!recPath || !outPath) {
  console.error('uso: node build-preview.js rec.json out.html');
  process.exit(2);
}
const template = fs.readFileSync(path.join(__dirname, 'preview-template.html'), 'utf8');
const packed = zlib.deflateSync(fs.readFileSync(recPath), { level: 9 }).toString('base64');
fs.writeFileSync(outPath, template.replace('/*DATA*/', () => packed));
console.log(`${outPath}: ${(fs.statSync(outPath).size / 1024).toFixed(0)} kB`);
