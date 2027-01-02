// Crea tools/studio/modelli-da-cercare.tsv: per ogni voce dell'archivio, cosa cercare nella Toolbox.
// uso: node tools/web/laboratorio/export.js && node tools/studio/lista.js
const fs = require('fs'), path = require('path');
const src = path.join(__dirname, '..', 'web', 'laboratorio', 'data', 'entries.json');
const rows = JSON.parse(fs.readFileSync(src, 'utf8'));
// primo nome inglese di ogni voce (dopo la | nel file dell'archivio)
const EN = {};
const dir = path.join(__dirname, '..', '..', 'src', 'ArenaIdee', 'Shared', 'Archivio', 'Oggetti');
for (const f of fs.readdirSync(dir)) for (const m of fs.readFileSync(path.join(dir, f), 'utf8').matchAll(/id = "([^"]+)", n = "[^"|]*\|([^",]+)/g)) EN[m[1]] = m[2].trim();
// prima le voci che si vedono di piu' (oggetti grandi, cavalcature, creature), poi le armi tenute in mano
const pri = { uproot: 1, mount: 1, summon: 1, build: 2, transform: 2, melee: 3, shoot: 3, throw: 3, bomb: 3, shield: 3 };
const it = rows.filter(r => !/^mistero/.test(r.id)).map((r, i) => {
  const en = EN[r.id] || r.n[0];
  const h = Math.round((r.h || 3) * (r.s || 1) * 10) / 10;
  return { id: r.id, l: r.l, cat: r.cat, k: r.k, q: en + ' low poly', h, p: (r.cat === 'Base' ? 0 : (pri[r.k] || 4)), i };
});
function isEnglish(r, x) { const idx = r.n.indexOf(x); return r.ne === undefined ? idx >= r.n.length - Math.max(1, Math.floor(r.n.length / 3)) : idx >= r.ne; }
it.sort((a, b) => a.p - b.p || a.i - b.i);
const out = ['priorita\tid\tnome\tcategoria\tcomportamento\taltezza_studs\tcerca_nella_toolbox'];
for (const r of it) out.push([r.p, r.id, r.l, r.cat, r.k, r.h, r.q].join('\t'));
fs.writeFileSync(path.join(__dirname, 'modelli-da-cercare.tsv'), out.join('\n') + '\n');
console.log(it.length + ' voci -> tools/studio/modelli-da-cercare.tsv');
