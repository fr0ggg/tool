// Avvia il Lua finto + il Roblox finto e costruisce l'albero degli script di src/ArenaIdee.
//   const B = require('./boot.js')({ quiet: true });  B.require(B.find('Shared/Parser'))
'use strict';
const path = require('path');
const fs = require('fs');
const { VM, LuaTable, LuaError, installStdlib, tostr } = require('./luavm.js');
const { Env, Instance } = require('./roblox-mock.js');
const tree = require('./tree.js');

const DEFS = path.join(__dirname, 'globalTypes.d.luau');

module.exports = function boot(opts = {}) {
  if (!fs.existsSync(DEFS)) {
    console.error('manca tools/sim/globalTypes.d.luau (le definizioni ufficiali dell\'API di Roblox, dal progetto luau-lsp)');
    process.exit(2);
  }
  const SRC = path.resolve(__dirname, '../../src');
  const vm = new VM();
  const out = { prints: [], warns: [] };
  let env = null;
  installStdlib(vm, {
    print: (s) => { out.prints.push(s); if (!opts.quiet) console.log('[print]', s); },
    warn: (s) => { out.warns.push(s); if (!opts.quiet) console.log('[warn]', s); },
    clock: () => (env ? env.clock + 1000 : 0),
  });
  env = new Env(vm, DEFS);
  const root = tree.buildTree(env, SRC, path.join(SRC, 'ArenaIdee'), 'ArenaIdee');
  const cache = new Map();
  const req = tree.makeRequire(vm, cache, opts.onLoad);
  function find(rel) {
    let cur = root;
    for (const part of rel.split('/')) {
      cur = cur.children.find((c) => c.name === part);
      if (!cur) throw new Error('non trovo ' + rel);
    }
    return cur;
  }
  return {
    vm, env, root, out, LuaTable, LuaError, tostr, Instance,
    find,
    require: (inst) => req([inst])[0],
    // chiama una funzione Lua e ritorna il primo risultato
    call: (fn, ...args) => (fn(args) || [])[0],
    // da tabella Lua a oggetto JS (copia superficiale o profonda)
    toJS: function toJS(v, depth = 4) {
      if (!(v instanceof LuaTable) || depth < 0) return v;
      if (v.arr.length && v.hash.size === 0) return v.arr.map((x) => toJS(x, depth - 1));
      const o = {};
      v.arr.forEach((x, i) => { o[i + 1] = toJS(x, depth - 1); });
      for (const [k, x] of v.hash) o[k] = toJS(x, depth - 1);
      return o;
    },
  };
};
