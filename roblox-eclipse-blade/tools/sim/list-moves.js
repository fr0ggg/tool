// Elenca le mosse attive (Config.Moves) con nome e durata:  node list-moves.js <globalTypes.d.luau>
'use strict';
const path = require('path');
const { VM, installStdlib } = require('./luavm.js');
const { Env } = require('./roblox-mock.js');
const tree = require('./tree.js');

const vm = new VM();
installStdlib(vm, { print: console.log, warn: (...a) => console.error(...a), clock: () => 0 });
const env = new Env(vm, process.argv[2]);
const SRC = path.resolve(__dirname, '../../src');
const root = tree.buildTree(env, SRC, path.join(SRC, 'EclipseBlade'), 'EclipseBlade');
root.setParent(env.services.ServerScriptService);
const req = tree.makeRequire(vm, new Map());
const list = req([root.child('Shared').child('MoveList')])[0];
const ids = vm.call(list.get('ids'), [])[0].arr;
for (const id of ids) {
  const move = vm.call(list.get('get'), [id])[0];
  if (!move) { console.error(`mossa ${id}: non si carica`); process.exitCode = 1; continue; }
  console.log([id, move.get('Name'), move.get('Duration').toFixed(2), move.get('RealDuration').toFixed(2), move.get('Events').arr.length, move.get('Holds').arr.length].join('\t'));
}
