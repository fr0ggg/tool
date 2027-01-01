// Copia engine.js + manifest.json dentro i due js/audio.js (fra i segni INIZIO/FINE).
const fs = require('fs'), path = require('path'), H = __dirname;
const man = fs.readFileSync(path.join(H, 'manifest.json'), 'utf8').replace(/"(\w+)":/g, '$1:').slice(1, -1);
const eng = fs.readFileSync(path.join(H, 'engine.js'), 'utf8').replace('/*MANIFEST*/', () => man).trimEnd();
for (const g of ['corridoio-404', 'la-veglia']) {
  const f = path.join(H, '..', g, 'js', 'audio.js'), s = fs.readFileSync(f, 'utf8');
  const a = '/* ==== MOTORE CAMPIONI: INIZIO ==== */', b = '/* ==== MOTORE CAMPIONI: FINE ==== */', i = s.indexOf(a), j = s.indexOf(b);
  if (i < 0 || j < 0) throw new Error('segni mancanti in ' + f);
  fs.writeFileSync(f, s.slice(0, i) + a + '\n' + eng + '\n' + s.slice(j)); console.log('aggiornato', f);
}
