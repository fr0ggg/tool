// Prepara la versione per telefono dei due giochi: node mobile/build.js  ->  mobile/dist/<gioco>/
// Copia solo cio' che serve per giocare, converte i suoni in MP3 (gli OGG non vanno su molti iPhone) e accende window.MOBILE.
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const ROOT = path.join(__dirname, '..'), DIST = path.join(__dirname, 'dist'), CACHE = path.join(__dirname, 'cache');
const GAMES = {
  'corridoio-404': { dirs: ['js', 'js3d', 'retro', 'vendor'], search: 'Gioco horror per telefono in 3D stile PS1. Scegli una di due porte leggendo gli indizi, a ogni stanza il corridoio diventa piu strano e dietro la porta sbagliata c\'e un mostro. Si gioca toccando la parte sinistra o destra dello schermo.' },
  'la-veglia': { dirs: ['js', 'lab/src', 'lab/vendor', 'lab/assets'], search: 'Gioco horror per telefono in 3D stile PS1. Di notte qualcuno bussa alla porta: guarda dal vetro e decidi se aprire o sbarrare, perche alcuni visitatori non sono persone. Si gioca toccando la parte sinistra o destra dello schermo.' }
};
fs.mkdirSync(CACHE, { recursive: true });
const src = path.join(ROOT, 'corridoio-404/sfx');
for (const f of fs.readdirSync(src).filter(f => f.endsWith('.ogg'))) {
  const o = path.join(CACHE, f.replace('.ogg', '.mp3')), i = path.join(src, f);
  if (!fs.existsSync(o) || fs.statSync(o).mtimeMs < fs.statSync(i).mtimeMs)
    execFileSync('ffmpeg', ['-v', 'error', '-y', '-i', i, '-map_metadata', '-1', '-c:a', 'libmp3lame', '-q:a', '4', o]);
}
// Tutti i suoni uno dietro l'altro in un solo MP3; TAB dice dove comincia e quanto e' lungo ciascuno (in byte).
const TAB = {}, parts = []; let pos = 0;
for (const f of fs.readdirSync(src).filter(f => f.endsWith('.ogg')).sort()) { const n = f.slice(0, -4), b = fs.readFileSync(path.join(CACHE, n + '.mp3')); TAB[n] = [pos, b.length]; pos += b.length; parts.push(b); }
const PACK = "(r => r || (window.__sfx = fetch(cfg.base + 'suoni.mp3').then(r => { if (!r.ok) throw new Error(r.status); return r.arrayBuffer(); })))(window.__sfx).then(b => { const [o, n] = TAB[f]; return b.slice(o, o + n); })";
for (const [g, c] of Object.entries(GAMES)) {
  const from = path.join(ROOT, g), to = path.join(DIST, g);
  fs.rmSync(to, { recursive: true, force: true }); fs.mkdirSync(to, { recursive: true });
  for (const d of c.dirs) fs.cpSync(path.join(from, d), path.join(to, d), { recursive: true, filter: f => fs.statSync(f).isDirectory() || (f.endsWith('.js') && !/monsters-demo|[\\/]src[\\/]main\.js/.test(f)) || /\.(png|jpe?g|webp)$/.test(f) });
  const a = path.join(to, 'js/audio.js'), s = fs.readFileSync(a, 'utf8');
  const old = "fetch(cfg.base + f + '.ogg').then(r => { if (!r.ok) throw new Error(r.status); return r.arrayBuffer(); })";
  if (!s.includes(old)) throw new Error('motore audio cambiato: ' + g);
  fs.writeFileSync(a, 'const TAB = ' + JSON.stringify(TAB) + ';\n' + s.replace(old, () => PACK));
  fs.mkdirSync(path.join(to, 'sfx')); fs.writeFileSync(path.join(to, 'sfx/suoni.mp3'), Buffer.concat(parts));
  let h = fs.readFileSync(path.join(from, 'index.html'), 'utf8');
  h = h.replace(/<script src="\.\.\/live-kit[^\n]*\n/g, '');        // la legenda dei doni serve solo in live
  h = h.replace('</title>', '</title>\n<meta name="claude:search" content="' + c.search + '">\n<script>window.MOBILE = true;</script>');
  fs.writeFileSync(path.join(to, 'index.html'), h);
  const list = []; (function w(d) { for (const e of fs.readdirSync(d, { withFileTypes: true })) { const p = path.join(d, e.name); e.isDirectory() ? w(p) : list.push(p); } })(to);
  console.log(g, list.length, 'file', (list.reduce((n, f) => n + fs.statSync(f).size, 0) / 1e6).toFixed(1), 'MB');
}
