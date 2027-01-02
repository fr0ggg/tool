// Costruisce l'albero degli script a partire dai sorgenti (stesse regole di Rojo)
// e fornisce il "require" del Roblox finto.
'use strict';
const fs = require('fs');
const path = require('path');
const { tostr } = require('./luavm.js');
const { Instance } = require('./roblox-mock.js');

function buildTree(env, srcRoot, dir, name) {
  const entries = fs.readdirSync(dir).sort();
  let inst;
  const initFile = entries.find((e) => /^init(\.server|\.client)?\.luau$/.test(e));
  if (initFile) {
    const cls = initFile === 'init.server.luau' ? 'Script' : initFile === 'init.client.luau' ? 'LocalScript' : 'ModuleScript';
    inst = new Instance(env, cls);
    inst.source = fs.readFileSync(path.join(dir, initFile), 'utf8');
    inst.chunkName = path.relative(srcRoot, path.join(dir, initFile));
  } else {
    inst = new Instance(env, 'Folder');
  }
  inst.name = name;
  for (const e of entries) {
    if (e === initFile) continue;
    const full = path.join(dir, e);
    if (fs.statSync(full).isDirectory()) buildTree(env, srcRoot, full, e).setParent(inst);
    else if (e.endsWith('.luau')) {
      const m = new Instance(env, 'ModuleScript');
      m.name = e.replace(/\.luau$/, '');
      m.source = fs.readFileSync(full, 'utf8');
      m.chunkName = path.relative(srcRoot, full);
      m.setParent(inst);
    }
  }
  return inst;
}

// onLoad(mod, value): chiamato la prima volta che un modulo viene caricato
function makeRequire(vm, cache, onLoad) {
  const req = (a) => {
    const mod = a[0];
    if (!(mod instanceof Instance) || mod.className !== 'ModuleScript') vm.error(`require: atteso un ModuleScript, trovato ${tostr(mod)}`);
    if (cache.has(mod)) return [cache.get(mod)];
    const where = vm.where;
    const fn = vm.load(mod.source, mod.chunkName, { script: mod, require: req });
    const r = fn([]);
    vm.where = where;
    if (!r || r[0] === undefined) vm.error(`Module code did not return exactly one value (${mod.fullName()})`);
    cache.set(mod, r[0]);
    if (onLoad) onLoad(mod, r[0]);
    return [r[0]];
  };
  return req;
}

module.exports = { buildTree, makeRequire };
