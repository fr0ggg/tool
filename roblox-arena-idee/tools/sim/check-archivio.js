// Controlla l'archivio: ogni voce ha campi validi, nomi non doppi, modelli e colori esistenti.
//   node check-archivio.js                 tutto l'archivio
//   node check-archivio.js --file Animali  solo un file (gli altri servono per i doppioni)
//   node check-archivio.js --stats         conteggi per categoria e comportamento
'use strict';
const boot = require('./boot.js');

const args = process.argv.slice(2);
const opt = (n, d) => { const i = args.indexOf(n); return i >= 0 ? args[i + 1] : d; };
const onlyFile = opt('--file', null);
const stats = args.includes('--stats');

const B = boot({ quiet: true });
const { LuaTable, toJS } = B;
const errors = [];
const warns = [];

let Archivio;
try {
  Archivio = B.require(B.find('Shared/Archivio'));
  B.call(Archivio.get('load'));
} catch (e) {
  console.log('ERRORE nel caricare l\'archivio:', e.message || e);
  process.exit(1);
}
const Tipi = B.require(B.find('Shared/Tipi'));
const Elenco = toJS(B.require(B.find('Shared/Modelli/Elenco')), 3);
const Colori = toJS(B.require(B.find('Shared/Colori')), 2);
const kinds = Tipi.get('List');
const fxList = Tipi.get('Fx');

const ALLOWED = new Set(['id', 'nameIt', 'n', 'k', 'm', 'c', 's', 'd', 'cd', 'fx', 'x', 'desc', 'cat', 'name', 'p']);

function checkColors(where, c) {
  if (c === undefined) return;
  if (typeof c !== 'string') return errors.push(`${where}: c deve essere una stringa`);
  const parts = c.split(',').map((s) => s.trim());
  if (parts.length > 3) errors.push(`${where}: al massimo 3 colori`);
  for (const p of parts) {
    if (/^#[0-9a-fA-F]{6}$/.test(p)) continue;
    if (!Colori[p]) errors.push(`${where}: colore "${p}" non esiste (vedi Shared/Colori)`);
  }
}

function checkModel(where, m) {
  if (typeof m !== 'string') return errors.push(`${where}: manca m (il modello)`);
  const [name, variant] = m.split(':');
  const r = Elenco[name];
  if (!r) return errors.push(`${where}: modello "${name}" non esiste (vedi Shared/Modelli/Elenco)`);
  if (variant !== undefined) {
    const vs = String(r[2] || '').split('/').filter(Boolean);
    if (!vs.includes(variant)) errors.push(`${where}: il modello "${name}" non ha la variante "${variant}" (varianti: ${vs.join(', ') || 'nessuna'})`);
  }
}

function checkFx(where, fx) {
  if (fx === undefined) return;
  if (typeof fx !== 'string') return errors.push(`${where}: fx deve essere una stringa`);
  for (const f of fx.split(',').map((s) => s.trim())) if (!fxList.get(f)) errors.push(`${where}: effetto "${f}" non esiste (vedi Tipi.Fx)`);
}

const items = Archivio.get('Items').arr;
const perCat = new Map();
const perKind = new Map();
const perModel = new Map();
for (const e of items) {
  const id = e.get('id');
  const cat = e.get('cat');
  if (onlyFile && cat !== onlyFile && !String(cat).includes(onlyFile)) continue;
  const where = `[${cat}] ${id}`;
  perCat.set(cat, (perCat.get(cat) || 0) + 1);
  for (const k of e.hash.keys()) if (!ALLOWED.has(k)) errors.push(`${where}: campo sconosciuto "${k}"`);
  if (!/^[a-z0-9_]+$/.test(id)) errors.push(`${where}: l'id puo' avere solo lettere minuscole, numeri e _`);
  const n = e.get('n');
  if (typeof n !== 'string' || !n.trim()) errors.push(`${where}: manca n (i nomi)`);
  else if (!n.includes('|')) warns.push(`${where}: nessun nome inglese (dopo la |)`);
  const k = e.get('k');
  const kind = kinds.get(k);
  if (!kind) errors.push(`${where}: comportamento k="${k}" non esiste (vedi Tipi)`);
  perKind.set(k, (perKind.get(k) || 0) + 1);
  checkModel(where, e.get('m'));
  perModel.set(String(e.get('m')).split(':')[0], (perModel.get(String(e.get('m')).split(':')[0]) || 0) + 1);
  checkColors(where, e.get('c'));
  checkFx(where, e.get('fx'));
  for (const [f, lo, hi] of [['s', 0.03, 12], ['d', 0, 600], ['cd', 0, 120]]) {
    const v = e.get(f);
    if (v !== undefined && (typeof v !== 'number' || v < lo || v > hi)) errors.push(`${where}: ${f} deve essere un numero tra ${lo} e ${hi}`);
  }
  const desc = e.get('desc');
  if (desc !== undefined && (typeof desc !== 'string' || desc.length > 90)) errors.push(`${where}: desc deve essere un testo breve (max 90 caratteri)`);
  const x = e.get('x');
  if (x !== undefined) {
    if (!(x instanceof LuaTable)) errors.push(`${where}: x deve essere una tabella`);
    else if (kind) {
      const params = kind.get('x');
      for (const [pk, pv] of x.hash) {
        const def = params.get(pk);
        if (def === undefined) { errors.push(`${where}: il comportamento ${k} non ha il parametro x.${pk} (ha: ${[...params.hash.keys()].join(', ')})`); continue; }
        if (typeof def === 'string') {
          const choices = def.split('/');
          if (!choices.includes(pv)) errors.push(`${where}: x.${pk}="${pv}" non valido (scelte: ${choices.join(', ')})`);
        } else if (typeof def !== typeof pv) errors.push(`${where}: x.${pk} deve essere ${typeof def === 'number' ? 'un numero' : 'true/false'}`);
      }
      if (x.arr.length) errors.push(`${where}: x deve avere solo parametri con nome`);
    }
  }
}

// doppioni (nomi e id), modificatori e ultimate
for (const p of Archivio.get('Problems').arr) {
  if (onlyFile && !String(p).includes(onlyFile)) continue;
  (String(p).includes('gia\' di') ? warns : errors).push(String(p));
}
for (const m of Archivio.get('Mods').arr) checkFx(`[modificatore] ${m.get('id')}`, m.get('fx')), checkColors(`[modificatore] ${m.get('id')}`, m.get('tint'));
for (const u of Archivio.get('Ults').arr) {
  checkFx(`[ultimate] ${u.get('id')}`, u.get('fx'));
  checkColors(`[ultimate] ${u.get('id')}`, u.get('c'));
  if (!Archivio.get('UltTypes').get(u.get('u'))) errors.push(`[ultimate] ${u.get('id')}: tipo u="${u.get('u')}" non esiste`);
}

const total = items.length;
console.log(`voci: ${total} in ${Archivio.get('Categories').arr.length} file, modificatori: ${Archivio.get('Mods').arr.length}, ultimate: ${Archivio.get('Ults').arr.length}, nomi riconosciuti: ${Archivio.get('Keys').get('item').arr.length}`);
if (stats) {
  console.log('\nper categoria:');
  for (const c of Archivio.get('Categories').arr) console.log(`  ${String(c.get('cat')).padEnd(28)} ${c.get('count')}`);
  console.log('\nper comportamento:');
  for (const [k, v] of [...perKind].sort((a, b) => b[1] - a[1])) console.log(`  ${String(k).padEnd(10)} ${v}`);
  console.log('\nmodelli piu\' usati:');
  for (const [k, v] of [...perModel].sort((a, b) => b[1] - a[1]).slice(0, 25)) console.log(`  ${String(k).padEnd(16)} ${v}`);
  const unused = Object.keys(Elenco).filter((m) => !perModel.has(m));
  console.log(`\nmodelli mai usati (${unused.length}): ${unused.join(', ')}`);
}
if (warns.length) {
  console.log(`\navvisi (${warns.length}):`);
  for (const w of warns.slice(0, 80)) console.log('  ' + w);
  if (warns.length > 80) console.log(`  ... e altri ${warns.length - 80}`);
}
if (errors.length) {
  console.log(`\nERRORI (${errors.length}):`);
  for (const e of errors.slice(0, 150)) console.log('  ' + e);
  if (errors.length > 150) console.log(`  ... e altri ${errors.length - 150}`);
  process.exit(1);
}
console.log('OK: nessun errore.');
