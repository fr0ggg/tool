// Esporta i dati del Laboratorio delle idee (anteprima web) usando il simulatore di tools/sim.
//   node tools/web/laboratorio/export.js
// Scrive in data/:
//   entries.json   una voce dell'archivio per riga (nome, comportamento, danno, ricarica, nomi, modello...)
//   lexicon.json   modificatori, ultimate, schemi, comportamenti, indice dei nomi (per il parser della pagina)
//   models-N.json  le geometrie dei modelli (pezzi), senza doppioni
// Ogni modello e' costruito dal Kit vero (Lua) nel Roblox finto, come fa tools/sim/gallery.js.
//
// Un pezzo e' [forma, sx, sy, sz, px, py, pz, qx, qy, qz, qw, colore, materiale, trasparenza, neon]
//   forma: 0 blocco, 1 sfera, 2 cilindro (asse X, come Roblox), 3 cuneo, 4 cuneo d'angolo
//   posizione e rotazione (quaternione) nello spazio del modello (Root nell'origine, +Y su, -Z davanti)
//   colore: 1, 2, 3 = colore della tavolozza della voce (cosi' "d'oro" puo' ritingere), oppure "#rrggbb" fisso
//   materiale: indice in mats[]
'use strict';
const fs = require('fs');
const path = require('path');
const boot = require(path.resolve(__dirname, '../../sim/boot.js'));

const OUT = path.join(__dirname, 'data');
const MAX_FILE = 7.5 * 1024 * 1024;

const t0 = Date.now();
const B = boot({ quiet: true });
const { LuaTable, toJS } = B;
const Archivio = B.require(B.find('Shared/Archivio'));
B.call(Archivio.get('load'));
const Kit = B.require(B.find('Shared/Modelli/Kit'));
const Elenco = toJS(B.require(B.find('Shared/Modelli/Elenco')), 3);
const Tipi = B.require(B.find('Shared/Tipi'));
const Normalize = B.require(B.find('Shared/Normalize'));
const Parser = B.require(B.find('Shared/Parser'));
const build = Kit.get('build');
const has = Kit.get('has');
const palette = Kit.get('palette');

const r3 = (v) => Math.round(v * 1000) / 1000;
const r2 = (v) => Math.round(v * 100) / 100;
const colorInt = (c) => (Math.max(0, Math.min(255, Math.round(c.r * 255))) << 16) | (Math.max(0, Math.min(255, Math.round(c.g * 255))) << 8) | Math.max(0, Math.min(255, Math.round(c.b * 255)));
const hex = (n) => '#' + n.toString(16).padStart(6, '0');
const jsArr = (t) => (t instanceof LuaTable ? t.arr.slice() : []);
const get = (t, k) => (t instanceof LuaTable ? t.get(k) : undefined);

// ------------------------------------------------------------------ modelli
const MATS = [];
const matIndex = (name) => { let i = MATS.indexOf(name); if (i < 0) { i = MATS.length; MATS.push(name); } return i; };
function shapeOf(p) {
  if (p.className === 'WedgePart') return 3;
  if (p.className === 'CornerWedgePart') return 4;
  if (p.className === 'Part') {
    const s = p.get('Shape').name;
    if (s === 'Ball') return 1;
    if (s === 'Cylinder') return 2;
  }
  return 0;
}
// colorFn(int) -> valore da scrivere nel campo colore
function partsOf(model, colorFn) {
  const out = [];
  for (const d of model.descendants()) {
    if (!d.isA('BasePart')) continue;
    const tr = d.get('Transparency');
    if (tr >= 0.99) continue;
    const s = d.get('Size');
    let q = d.cf.toQuat();
    if (q[3] < 0) q = q.map((v) => -v);
    const mat = d.get('Material').name;
    out.push([shapeOf(d), r3(s.x), r3(s.y), r3(s.z), r3(d.cf.p.x), r3(d.cf.p.y), r3(d.cf.p.z), r3(q[0]), r3(q[1]), r3(q[2]), r3(q[3]),
      colorFn(colorInt(d.get('Color'))), matIndex(mat), r2(tr), mat === 'Neon' ? 1 : 0]);
  }
  return out;
}
function splitModel(m) {
  if (typeof m !== 'string') return ['box', ''];
  const mm = /^([A-Za-z0-9_]+):([A-Za-z0-9_]+)$/.exec(m);
  return mm ? [mm[1], mm[2]] : [m, ''];
}
const heightOf = (recipe) => (Elenco[recipe] ? Number(Elenco[recipe][1]) || 4 : 4);

const SENT = [0x010203, 0x040506, 0x070809];
const SENT_STR = SENT.map(hex).join(',');
const GEO = []; // geometrie uniche
const geoByJson = new Map();
const geoByKey = new Map(); // "ricetta:variante" -> indice (con colori a tavolozza)
const problems = [];
function addGeo(parts) {
  const j = JSON.stringify(parts);
  let i = geoByJson.get(j);
  if (i === undefined) { i = GEO.length; GEO.push(parts); geoByJson.set(j, i); }
  return i;
}
function fallbackParts(height) {
  // come Models.fallback: un blocco del colore principale
  return [[0, r3(height * 0.6), r3(height), r3(height * 0.6), 0, r3(height / 2), 0, 0, 0, 0, 1, 1, matIndex('SmoothPlastic'), 0, 0]];
}
function buildModel(recipe, variant, colors) {
  B.out.warns.length = 0;
  const model = B.call(build, recipe, variant, colors, 1);
  for (const w of B.out.warns) problems.push(`${recipe}:${variant}: ${w}`);
  return model;
}
function geoForKey(m) {
  const [recipe, variant] = splitModel(m);
  const key = recipe + ':' + variant;
  if (geoByKey.has(key)) return geoByKey.get(key);
  let parts;
  if (!B.call(has, recipe)) {
    problems.push(`${key}: ricetta che non c'e' (blocco di riserva)`);
    parts = fallbackParts(heightOf(recipe));
  } else {
    const model = buildModel(recipe, variant, SENT_STR);
    parts = partsOf(model, (c) => { const k = SENT.indexOf(c); return k >= 0 ? k + 1 : hex(c); });
    model.destroy();
  }
  const i = addGeo(parts);
  geoByKey.set(key, i);
  return i;
}
function palHex(c) {
  const p = B.call(palette, c === undefined ? null : c);
  return p.arr.slice(0, 3).map((col) => hex(colorInt(col)));
}
// controlla che geometria + tavolozza diano gli stessi colori della costruzione vera
let overrides = 0;
function geoForEntry(m, c, pal) {
  const gi = geoForKey(m);
  const [recipe, variant] = splitModel(m);
  if (!B.call(has, recipe)) return gi;
  const model = buildModel(recipe, variant, c === undefined ? null : c);
  const real = partsOf(model, hex);
  model.destroy();
  const geo = GEO[gi];
  let same = real.length === geo.length;
  for (let i = 0; same && i < real.length; i++) {
    const col = typeof geo[i][11] === 'number' ? pal[geo[i][11] - 1] : geo[i][11];
    if (col !== real[i][11]) same = false;
    for (let k = 0; same && k < 11; k++) if (geo[i][k] !== real[i][k]) same = false;
  }
  if (same) return gi;
  overrides++;
  return addGeo(real);
}

// ------------------------------------------------------------------ voci dell'archivio
const splitNames = Archivio.get('splitNames');
const entries = [];
for (const e of jsArr(Archivio.get('Items'))) {
  const id = e.get('id');
  const c = e.get('c');
  const pal = palHex(c);
  const m = e.get('m');
  const [recipe] = splitModel(m);
  const x = e.get('x');
  const rec = {
    id,
    l: e.get('name'),
    cat: e.get('cat'),
    k: e.get('k'),
    d: r2(Number(e.get('d')) || 0),
    cd: r2(Number(e.get('cd')) || 0),
  };
  if (e.get('s') !== undefined && e.get('s') !== null && e.get('s') !== 1) rec.s = r3(e.get('s'));
  if (e.get('desc')) rec.desc = e.get('desc');
  const fx = e.get('fx');
  if (fx) rec.fx = String(fx).split(/[,\s]+/).filter(Boolean);
  rec.n = jsArr(B.call(splitNames, e.get('n')));
  if (x instanceof LuaTable) rec.x = toJS(x, 2);
  rec.m = typeof m === 'string' ? m : 'box';
  rec.h = heightOf(recipe);
  rec.pal = pal;
  rec.g = geoForEntry(m, c, pal);
  entries.push(rec);
}

// ------------------------------------------------------------------ modificatori, ultimate, schemi
const MOD_FIELDS = ['size', 'dmg', 'cd', 'speed', 'time', 'hp', 'count', 'fx', 'tint', 'mat', 'glow', 'ghost'];
const mods = jsArr(Archivio.get('Mods')).map((m) => {
  const o = { id: m.get('id'), a: m.get('a'), n: jsArr(B.call(splitNames, m.get('n'))) };
  for (const f of MOD_FIELDS) { const v = m.get(f); if (v !== undefined && v !== null) o[f] = v; }
  if (o.tint) o.tintHex = palHex(o.tint)[0];
  if (o.fx) o.fx = String(o.fx).split(/[,\s]+/).filter(Boolean);
  return o;
});

// ultimate senza modello: un modello solo per l'anteprima (nel gioco sono effetti, non oggetti)
const ULT_PREVIEW = {
  terremoto: 'terrain:crater', buco_nero: 'orb:blackhole', atomica: 'bomb:nuke', temporale: 'cloud:storm',
  glaciazione: 'crystal_cluster:ice', laser_orbitale: 'tech:satellite', cloni: 'biped:human', santuario: 'orb:bubble',
  tempo: 'clock:hourglass', supernova: 'orb:sun', ascensione: 'biped:superhero',
};
const ults = jsArr(Archivio.get('Ults')).map((u) => {
  const o = { id: u.get('id'), l: u.get('name'), u: u.get('u'), n: jsArr(B.call(splitNames, u.get('n'))) };
  if (u.get('desc')) o.desc = u.get('desc');
  if (u.get('fx')) o.fx = String(u.get('fx')).split(/[,\s]+/).filter(Boolean);
  if (u.get('item')) o.item = u.get('item');
  const c = u.get('c');
  o.pal = palHex(c);
  const m = u.get('m') || (o.item ? null : ULT_PREVIEW[o.id]);
  if (m) {
    o.m = m;
    o.h = heightOf(splitModel(m)[0]);
    o.g = geoForKey(m);
    if (!u.get('m')) o.preview = true;
  }
  return o;
});
const templates = jsArr(Archivio.get('Templates')).map((t) => ({ id: t.get('id'), l: t.get('name'), u: t.get('u'), n: jsArr(B.call(splitNames, t.get('n'))) }));
const ultTypes = toJS(Archivio.get('UltTypes'), 1);

// modelli dell'idea misteriosa (stesse liste di Shared/Parser.luau)
const MYSTERY_MODELS = ['rock:crystal', 'ball:disco', 'orb:soul', 'symbol:question', 'gem:amethyst', 'toy:dice', 'club:bone', 'staff:crystal', 'wand:star', 'glove:hand',
  'blaster:toy', 'wand:wand', 'pistol:raygun', 'blob:slime', 'blob:spirit', 'monster:eyeball', 'blob:wisp', 'monster:blob_eye', 'symbol:exclamation', 'orb:eye',
  'bomb:cherry', 'orb:atom', 'gem:ruby', 'trap_obj:marbles', 'slime_puddle:ink', 'trap_obj:spikes', 'flame:green'];
const MYSTERY_COLORS = ['magia', 'neon_rosa', 'neon_verde', 'ciano', 'oro', 'arcobaleno', 'viola', 'lime', 'corallo', 'turchese'];
const mysteryColors = {};
for (const c of MYSTERY_COLORS) mysteryColors[c] = palHex(c)[0];
const modelKeys = {};
for (const m of MYSTERY_MODELS) modelKeys[m] = { g: geoForKey(m), h: heightOf(splitModel(m)[0]) };

// comportamenti (Tipi)
const kinds = {};
for (const [k, t] of Tipi.get('List').hash) {
  kinds[k] = { d: t.get('d'), cd: t.get('cd'), desc: t.get('desc'), x: toJS(t.get('x'), 1) };
}
const fxNames = toJS(Tipi.get('Fx'), 1);

// indice dei nomi, nello stesso ordine del gioco (conta per la ricerca "simile")
const index = {};
for (const kind of ['item', 'mod', 'ult', 'tpl']) {
  const keys = jsArr(Archivio.get('Keys').get(kind));
  const idx = Archivio.get('Index').get(kind);
  index[kind] = keys.map((k) => [k, idx.get(k).get('id')]);
}

// normalizzazione
const stop = [...Normalize.get('Stop').hash.keys()].sort();
const numbers = toJS(Normalize.get('Numbers'), 1);
const ultWords = [...Parser.get('UltWords').hash.keys()];
const categories = jsArr(Archivio.get('Categories')).map((c) => ({ cat: c.get('cat'), count: c.get('count') }));

// ------------------------------------------------------------------ scrittura
fs.mkdirSync(OUT, { recursive: true });
for (const f of fs.readdirSync(OUT)) if (/^models-\d+\.json$/.test(f)) fs.unlinkSync(path.join(OUT, f));

// geometrie divise in file sotto MAX_FILE
const files = [];
let cur = [], curSize = 0, start = 0;
GEO.forEach((g, i) => {
  const s = JSON.stringify(g).length + 2;
  if (cur.length && curSize + s > MAX_FILE) { files.push({ start, list: cur }); start = i; cur = []; curSize = 0; }
  cur.push(g); curSize += s;
});
if (cur.length) files.push({ start, list: cur });
const modelFiles = files.map((f, n) => {
  const name = `models-${n + 1}.json`;
  const body = '{"start":' + f.start + ',"geo":[\n' + f.list.map((g) => JSON.stringify(g)).join(',\n') + '\n]}\n';
  fs.writeFileSync(path.join(OUT, name), body);
  return { file: name, start: f.start, count: f.list.length, bytes: Buffer.byteLength(body) };
});

fs.writeFileSync(path.join(OUT, 'entries.json'), '[\n' + entries.map((e) => JSON.stringify(e)).join(',\n') + '\n]\n');

const totalNames = entries.reduce((a, e) => a + e.n.length, 0);
const lexicon = {
  version: 1,
  made: new Date().toISOString().slice(0, 10),
  totals: { entries: entries.length, names: totalNames, keys: index.item.length, categories: categories.length, models: GEO.length, mods: mods.length, ults: ults.length, templates: templates.length },
  mats: MATS,
  modelFiles: modelFiles.map(({ file, start, count, bytes }) => ({ file, start, count, bytes })),
  categories, mods, ults, templates, ultTypes, kinds, fx: fxNames, modelKeys, mysteryColors,
  norm: { stop, numbers, ultWords },
  index,
};
fs.writeFileSync(path.join(OUT, 'lexicon.json'), JSON.stringify(lexicon));

const size = (f) => (fs.statSync(path.join(OUT, f)).size / 1024).toFixed(0) + ' KB';
console.log(`voci ${entries.length}, nomi ${totalNames}, chiavi ${index.item.length}, categorie ${categories.length}`);
console.log(`geometrie uniche ${GEO.length} (da ${geoByKey.size} modelli; ${overrides} voci con colori propri)`);
console.log(`modificatori ${mods.length}, ultimate ${ults.length}, schemi ${templates.length}`);
console.log('file:');
for (const f of ['entries.json', 'lexicon.json', ...modelFiles.map((m) => m.file)]) console.log(`  data/${f}  ${size(f)}`);
if (problems.length) {
  console.log(`avvisi (${problems.length}):`);
  for (const p of [...new Set(problems)].slice(0, 30)) console.log('  ' + p);
}
console.log(`fatto in ${((Date.now() - t0) / 1000).toFixed(1)} s`);
