// Banco di prova di Arena delle Idee: avvia lo Script del server nel Roblox finto, fa entrare
// un giocatore, gli fa scrivere idee e usare gli oggetti contro i nemici, e riassume gli errori.
//
//   node play.js                       idee di prova (una per comportamento) + qualche ultimate
//   node play.js casa "drago di fuoco"  solo queste idee
//   node play.js --all [--from N] [--limit N] [--cat "Armi"]   ogni voce dell'archivio, una alla volta
//   node play.js --ults                ogni ultimate
//   opzioni: --seconds S (durata per idea, 3)  --verbose (stampa print/warn)  --players N
'use strict';
const boot = require('./boot.js');
const { Vector3, CFrame } = require('./datatypes.js');
const { LuaTable, LuaError } = require('./luavm.js');
const { Env } = require('./roblox-mock.js');

const argv = process.argv.slice(2);
const opt = (name, def) => {
  const i = argv.indexOf(name);
  if (i < 0) return def;
  const v = argv[i + 1];
  argv.splice(i, 2);
  return v;
};
const flag = (name) => {
  const i = argv.indexOf(name);
  if (i < 0) return false;
  argv.splice(i, 1);
  return true;
};
const ALL = flag('--all');
const ULTS = flag('--ults');
const VERBOSE = flag('--verbose');
const FROM = Number(opt('--from', 0));
const LIMIT = Number(opt('--limit', 1e9));
const CAT = opt('--cat', null);
const SECONDS = Number(opt('--seconds', 3));
const NPLAYERS = Number(opt('--players', 1));
const VIA_SERVER = flag('--server'); // senza --server le idee passano dall'interfaccia del giocatore

const B = boot({ quiet: !VERBOSE });
const { env, vm } = B;
const DT = 1 / 30;

// ------------------------------------------------------------ errori
const errors = new Map(); // messaggio -> { n, ctx }
let context = 'avvio';
function record(msg) {
  msg = String(msg).replace(/\s+/g, ' ').slice(0, 400);
  const e = errors.get(msg);
  if (e) {
    e.n++;
    if (e.ctx.length < 4 && !e.ctx.includes(context)) e.ctx.push(context);
  } else errors.set(msg, { n: 1, ctx: [context] });
}
function guard(fn) {
  try {
    fn();
  } catch (e) {
    if (e instanceof LuaError) record(e.luaMessage);
    else record('JS: ' + (e && e.stack ? e.stack.split('\n').slice(0, 3).join(' | ') : e));
  }
}
// in Roblox un errore in una connessione non ferma le altre: lo stesso qui
const SignalProto = Object.getPrototypeOf(env.workspace.signal('ChildAdded'));
SignalProto.fire = function (...args) {
  for (const c of this.conns.slice()) {
    if (!c.connected) continue;
    if (c.once) c.connected = false;
    guard(() => this.env.vm.call(c.fn, args));
  }
  this.conns = this.conns.filter((c) => c.connected);
};
env.runTasks = function () {
  let n = 0;
  while (true) {
    const due = this.tasks.filter((t) => t.time <= this.clock + 1e-9);
    if (!due.length) break;
    due.sort((a, b) => a.time - b.time || a.seq - b.seq);
    this.tasks = this.tasks.filter((t) => !due.includes(t));
    for (const t of due) guard(() => (t.native ? t.fn() : this.vm.call(t.fn, t.args)));
    if (++n > 1000) {
      record('scheduler: troppi task a tempo zero');
      break;
    }
  }
};

// ------------------------------------------------------------ avvio dello Script
const script = B.root;
script.setParent(env.services.ServerScriptService);
const requireFn = (a) => [B.require(a[0])];
guard(() => {
  const fn = vm.load(script.source, script.chunkName, { script, require: requireFn });
  fn([]);
});
const Core = B.find('Server/Core');
const G = B.require(Core);
const g = (k) => G.get(k);

// ------------------------------------------------------------ cosa succede (per ogni idea)
let tally = { dmg: 0, hits: 0, fx: new Map() };
const resetTally = () => { tally = { dmg: 0, hits: 0, fx: new Map() }; };
const origDamage = g('damage');
G.set('damage', (a) => {
  const src = a[0];
  if (src instanceof LuaTable && src.get('team') !== 'enemies' && typeof a[2] === 'number') {
    tally.dmg += a[2];
    tally.hits++;
  }
  return origDamage(a);
});
function tallyText() {
  const fx = [...tally.fx].filter(([k]) => k !== 'use' && k !== 'hit').map(([k, n]) => (n > 1 ? `${k}x${n}` : k)).join(' ');
  return `danno ${Math.round(tally.dmg)} (${tally.hits} colpi)  fx: ${fx}`;
}

// ------------------------------------------------------------ giocatori
const players = [];
function addPlayer(i) {
  const p = env.create('Player', {});
  p.name = 'Prova' + (i + 1);
  p.props.set('UserId', 1000 + i);
  p.props.set('DisplayName', 'Prova' + (i + 1));
  env.create('PlayerGui', {}, p).name = 'PlayerGui';
  env.create('Backpack', {}, p).name = 'Backpack';
  p.setParent(env.services.Players);
  if (!env.localPlayer) env.localPlayer = p;
  env.services.Players.signal('PlayerAdded').fire(p);
  const char = env.buildRig(p.name, new CFrame(new Vector3(i * 6, 3, 0)));
  char.setParent(env.workspace);
  p.props.set('Character', char);
  p.signal('CharacterAdded').fire(char);
  players.push(p);
  return p;
}
context = 'ingresso';
for (let i = 0; i < NPLAYERS; i++) addPlayer(i);
const me = players[0];

// script del giocatore: la copia che lo Script del server ha messo in StarterPlayerScripts
context = 'script del giocatore';
let clientOk = false;
guard(() => {
  const sps = env.services.StarterPlayer.child('StarterPlayerScripts');
  const ls = sps && sps.child('ArenaIdeeClient');
  if (!ls) throw new LuaError('manca ArenaIdeeClient in StarterPlayerScripts');
  const fn = vm.load(ls.source, ls.chunkName, { script: ls, require: requireFn });
  fn([]);
  clientOk = true;
  // gli effetti nascondono i propri errori (pcall): qui li vogliamo vedere
  const fxm = ls.child('Fx');
  if (fxm) B.require(fxm).set('debug', true);
});

function hookFx() {
  remote('Fx').signal('OnClientEvent').conns.push({ connected: true, fn: (a) => { tally.fx.set(a[0], (tally.fx.get(a[0]) || 0) + 1); return []; } });
}
hookFx();
if (process.env.DEBUGAIM) remote('Use').signal('OnServerEvent').conns.push({ connected: true, fn: (a) => { const hrp = me.props.get('Character').child('HumanoidRootPart'); console.log('   USE slot', a[1], 'aim', a[2] && a[2].luaToString(), 'me', hrp.cf.p.luaToString(), 'nemico', aimPoint().luaToString(), 'cam', env.camera.cf.p.luaToString()); return []; } });
function remote(name) {
  return env.services.ReplicatedStorage.child('ArenaIdee').child('Remotes').child(name);
}
function fireServer(name, ...args) {
  remote(name).signal('OnServerEvent').fire(me, ...args);
}
function run(seconds) {
  const n = Math.round(seconds / DT);
  for (let i = 0; i < n; i++) {
    guard(() => env.frame(DT));
    keepAlive();
    if (process.env.DEBUGNPC && i % 15 === 0) {
      const npcs = g('npcs');
      if (npcs) for (const u of npcs.arr) console.log('   npc', env.clock.toFixed(2), u.get('model').name, String(u.get('pos').luaToString()), u.get('thinkIn'), u.get('goal') && String(u.get('goal').luaToString()));
    }
  }
}
// mira: il nemico piu' vicino o un punto davanti
function nearestEnemy() {
  const hrp = me.props.get('Character') && me.props.get('Character').child('HumanoidRootPart');
  const from = hrp ? hrp.cf.p : new Vector3(0, 3, 0);
  let best = null;
  let bd = 1e9;
  for (const u of g('units').arr) {
    if (!(u instanceof LuaTable) || !u.get('alive') || u.get('team') !== 'enemies') continue;
    const p = B.call(g('pos'), u);
    const d = p.sub(from).mag();
    if (d < bd) { bd = d; best = p; }
  }
  return { pos: best, dist: bd, from };
}
function aimPoint() {
  const n = nearestEnemy();
  return n.pos ? n.pos.add(new Vector3(0, 2, 0)) : n.from.add(new Vector3(0, 0, -25));
}
// si mette a 12 passi dal nemico piu' vicino, girato verso di lui (cosi' anche le armi corte arrivano)
function approach() {
  const n = nearestEnemy();
  const hrp = me.props.get('Character') && me.props.get('Character').child('HumanoidRootPart');
  if (!n.pos || !hrp || n.dist < 14) return;
  const flat = new Vector3(n.pos.x - n.from.x, 0, n.pos.z - n.from.z).unit();
  const at = new Vector3(n.pos.x, 3, n.pos.z).sub(flat.mul(10));
  hrp.cf = CFrame.lookAt(at, new Vector3(n.pos.x, 3, n.pos.z));
  env.solveFrom(hrp, me.props.get('Character'));
}
function psOf(p) {
  return g('players').get(p);
}
function slotsInfo() {
  const ps = psOf(me);
  if (!ps) return [];
  const slots = ps.get('slots');
  const out = [];
  for (let i = 1; i <= 5; i++) {
    const it = slots.get(i);
    if (it) out.push(`${i}:${it.get('id')}(${it.get('kind')})`);
  }
  return out;
}
function clearSlots() {
  const ps = psOf(me);
  if (!ps) return;
  ps.set('slots', new LuaTable());
  ps.set('selected', 0);
}
let deaths = 0;
function keepAlive() {
  for (const p of players) {
    const char = p.props.get('Character');
    const hum = char && char.child('Humanoid');
    const ps = psOf(p);
    const dead = !hum || hum.props.get('Health') <= 0 || !ps || !ps.get('unit') || !ps.get('unit').get('alive');
    if (dead) {
      deaths++;
      if (char) char.destroy();
      const nc = env.buildRig(p.name, new CFrame(new Vector3(0, 3, 0)));
      nc.setParent(env.workspace);
      p.props.set('Character', nc);
      p.signal('CharacterAdded').fire(nc);
    } else if (hum.props.get('Health') < hum.get('MaxHealth') * 0.5) hum.props.set('Health', hum.get('MaxHealth'));
  }
}
function heal() {
  const char = me.props.get('Character');
  const hum = char && char.child('Humanoid');
  if (hum) hum.props.set('Health', hum.get('MaxHealth'));
}

// ------------------------------------------------------------ prove
const Archivio = B.require(env.services.ReplicatedStorage.child('ArenaIdee').child('Shared').child('Archivio'));
const counts = { ideas: 0, given: 0, used: 0 };

// finto input del giocatore
function input(kind, key) {
  const io = env.create('InputObject', {});
  io.props.set('UserInputType', env.enumItem('UserInputType', kind));
  io.props.set('KeyCode', env.enumItem('KeyCode', key || 'Unknown'));
  io.props.set('UserInputState', env.enumItem('UserInputState', 'Begin'));
  env.services.UserInputService.signal('InputBegan').fire(io, false);
  io.props.set('UserInputState', env.enumItem('UserInputState', 'End'));
  env.services.UserInputService.signal('InputEnded').fire(io, false);
}
function typeIdea(text) {
  const box = me.child('PlayerGui').child('ArenaIdeeUI').child('Idea').child('Box');
  box.signal('Focused').fire();
  box.props.set('Text', text);
  box.signal('FocusLost').fire(true);
}
function tryIdea(text, uses = 3) {
  context = `"${text}"`;
  resetTally();
  const before = slotsInfo().join(' ');
  if (VIA_SERVER || !clientOk) fireServer('Idea', text);
  else typeIdea(text);
  run(0.1);
  counts.ideas++;
  const ps = psOf(me);
  const sel = ps && ps.get('selected');
  const item = sel ? ps.get('slots').get(sel) : null;
  if (item && slotsInfo().join(' ') !== before) counts.given++;
  for (let k = 0; k < uses; k++) {
    approach();
    if (VIA_SERVER || !clientOk) {
      fireServer('Aim', aimPoint());
      fireServer('Use', sel, aimPoint());
    } else {
      // la camera guarda il nemico, il mouse e' al centro dello schermo
      const hrp = me.props.get('Character').child('HumanoidRootPart');
      env.camera.cf = CFrame.lookAt(hrp.cf.p.add(new Vector3(0, 6, 0)).sub(aimPoint().sub(hrp.cf.p).unit().mul(10)), aimPoint());
      input('MouseButton1');
    }
    counts.used++;
    run(SECONDS / uses);
  }
  if (process.env.DEBUG) {
    const hrp = me.props.get('Character').child('HumanoidRootPart');
    console.log('  me', hrp.cf.p.luaToString ? hrp.cf.p.luaToString() : hrp.cf.p, 'aim', String(aimPoint().luaToString()));
    for (let i = 1; i <= g('units').arr.length; i++) { const u = g('units').get(i); console.log('   unit', u.get('model') && u.get('model').name, JSON.stringify(B.toJS(u.get('status')||null,1)), u.get('goal') && String(u.get('goal').luaToString()), u.get('target') ? 'T' : '-', 'upos', u.get('pos') && String(u.get('pos').luaToString()), u.get('root') && u.get('root').name, u.get('root') && u.get('root').parent && u.get('root').parent.name, u.get('dash')?'D':'', u.get('speed'), u.get('mods') && u.get('mods').get('speed'), u.get('vel') && String(u.get('vel').luaToString()), u.get('atk'), u.get('team'), u.get('hp'), u.get('alive'), u.get('isNpc'), String(B.call(g('pos'), u).luaToString())); }
  }
  console.log(`  ${text.padEnd(24)} ${(item ? item.get('id') + ' (' + item.get('kind') + ')' : '-').padEnd(28)} ${tallyText()}`);
  heal();
}
function tryEntry(entry) {
  const Stats = g('Stats');
  context = entry.get('id') + ' (' + entry.get('k') + ')';
  resetTally();
  guard(() => {
    const item = B.call(Stats.get('make'), entry, new LuaTable(), 0, entry.get('id'));
    B.call(g('give'), me, item);
    counts.given++;
  });
  run(0.25);
  const ps = psOf(me);
  const sel = ps && ps.get('selected');
  for (let k = 0; k < 2; k++) {
    approach();
    fireServer('Aim', aimPoint());
    fireServer('Use', sel, aimPoint());
    counts.used++;
    run(SECONDS / 2);
  }
  // scende da eventuali veicoli e libera
  if (ps && ps.get('ride')) {
    fireServer('Use', sel, aimPoint());
    run(0.3);
  }
  clearSlots();
  heal();
  if (process.env.DEBUG) { const u = ps.get('unit'); console.log('  ', entry.get('id'), tallyText(), 'sel', sel, 'disabled', B.call(g('disabled'), u), 'ride', !!ps.get('ride'), 'status', JSON.stringify(B.toJS(u.get('status'), 1)), 'now', B.call(g('now'))); }
  quiet.push({ id: entry.get('id'), k: entry.get('k'), dmg: tally.dmg, fx: [...tally.fx.keys()].filter((k) => !NOISE.has(k)).length, text: tallyText() });
}
const quiet = [];
const NOISE = new Set(['use', 'hit', 'status', 'bite', 'spawn', 'quake', 'poof', 'coins', 'heal', 'shieldhit']);

// prova del pulsante dei suggerimenti
if (clientOk) {
  context = 'suggerimenti';
  guard(() => {
    const ui = me.child('PlayerGui').child('ArenaIdeeUI');
    ui.child('Idea').child('Tips').signal('Activated').fire();
    const panel = ui.child('Suggerimenti');
    const tips = panel ? panel.child('List').children.filter((c) => c.className === 'TextButton').map((b) => String(b.props.get('Text')).trim()) : [];
    console.log('suggerimenti:', tips.join(' | '));
  });
}
context = 'attesa prima ondata';
run(9);

const t0 = Date.now();
if (ALL) {
  let list = Archivio.get('Items').arr;
  if (CAT) list = list.filter((e) => String(e.get('cat')).toLowerCase().includes(CAT.toLowerCase()));
  list = list.slice(FROM, FROM + LIMIT);
  list.forEach((e, i) => {
    tryEntry(e);
    if ((i + 1) % 50 === 0) console.log(`  ${i + 1}/${list.length}  (${((Date.now() - t0) / 1000).toFixed(0)}s, errori diversi: ${errors.size})`);
  });
} else if (ULTS) {
  for (const u of Archivio.get('Ults').arr) {
    const name = String(u.get('n') || u.get('id')).split(/[,|]/)[0];
    context = 'ulti ' + u.get('id');
    resetTally();
    fireServer('Idea', 'ulti ' + name);
    run(0.1);
    me.SetAttribute;
    const ps = psOf(me);
    if (ps) ps.set('charge', 100);
    approach();
    fireServer('Ulti', aimPoint());
    run(SECONDS + 3);
    const cur = psOf(me) && psOf(me).get('ult');
    console.log(`  ulti ${String(name).padEnd(16)} -> ${(cur ? cur.get('label') + ' [' + cur.get('type') + ']' : '?').padEnd(30)} ${tallyText()}`);
    heal();
  }
} else {
  const ideas = argv.length ? argv : [
    'spada', 'pistola', 'mattone', 'bomba', 'casa', 'drago', 'cavallo', 'scudo', 'torretta', 'trappola per orsi',
    'pozione', 'laser', 'aura di fuoco', 'fulmine', 'jetpack', 'gigante', 'magnete', 'spada di fuoco gigante',
    'tre bombe', 'albero', 'macchina', 'muro', 'banana', 'ape', 'ulti tsunami',
  ];
  for (const t of ideas) tryIdea(t);
  context = 'ultimate';
  const ps = psOf(me);
  if (ps) ps.set('charge', 100);
  if (VIA_SERVER || !clientOk) fireServer('Ulti', aimPoint());
  else input('Keyboard', 'Q');
  run(6);
}
if (ALL) {
  const byK = new Map();
  for (const q of quiet) {
    const b = byK.get(q.k) || { n: 0, dmg: 0, zero: [] };
    b.n++; b.dmg += q.dmg;
    if (q.dmg === 0 && q.fx === 0) b.zero.push(q.id);
    byK.set(q.k, b);
  }
  console.log('\nper comportamento: voci, danno medio, voci senza danno ne effetti');
  for (const [k, b] of [...byK].sort()) console.log(`  ${k.padEnd(10)} ${String(b.n).padStart(4)}  ${String(Math.round(b.dmg / b.n)).padStart(5)}  ${b.zero.length ? b.zero.length + ': ' + b.zero.slice(0, 12).join(' ') : ''}`);
}
context = 'fine';
run(2);

// ------------------------------------------------------------ riassunto
const ws = env.workspace.child('ArenaIdee');
const cnt = (n) => (ws && ws.child(n) ? ws.child(n).children.length : 0);
console.log(`\nidee ${counts.ideas}, oggetti dati ${counts.given}, usi ${counts.used}, tempo di gioco ${env.clock.toFixed(0)}s, reale ${((Date.now() - t0) / 1000).toFixed(1)}s`);
console.log(`ondata ${env.workspace.attrs.get('Wave')}, npc ${cnt('Npcs')}, oggetti ${cnt('Objects')}, effetti ${cnt('Effects')}, proiettili ${cnt('Projectiles')}, istanze ${env.workspace.descendants().length}`);
console.log(`slot: ${slotsInfo().join(' ')}   morti del giocatore: ${deaths}   client: ${clientOk ? 'ok' : 'NON partito'}`);
{
  const pg = me.child('PlayerGui');
  const ui = pg && pg.child('ArenaIdeeUI');
  if (ui) {
    const slotsF = ui.child('Slots');
    const names = slotsF ? slotsF.children.filter((c) => c.name.startsWith('Slot')).map((b) => b.child('Name').props.get('Text') || '-') : [];
    const notes = ui.child('Notifiche') ? ui.child('Notifiche').children.filter((c) => c.className === 'TextLabel').map((l) => String(l.props.get('Text')).trim()) : [];
    console.log(`interfaccia: slot [${names.join(' | ')}]  ondata "${ui.child('Ondata').props.get('Text') || ''}"  vita "${ui.child('Vita').child('Text').props.get('Text') || ''}"`);
    console.log(`notifiche: ${notes.slice(-5).join('  //  ')}`);
  }
}
const warns = B.out.warns.filter((w) => w.includes('[ArenaIdee]') || w.includes('[Fx]'));
const wmap = new Map();
for (const w of warns) {
  const k = w.replace(/\s+/g, ' ').slice(0, 300);
  wmap.set(k, (wmap.get(k) || 0) + 1);
}
console.log(`\nERRORI non catturati: ${errors.size}`);
for (const [m, e] of [...errors].sort((a, b) => b[1].n - a[1].n)) console.log(`  x${e.n} ${m}\n      in: ${e.ctx.join(', ')}`);
console.log(`\nERRORI segnalati dal gioco ([ArenaIdee]): ${wmap.size}`);
for (const [m, n] of [...wmap].sort((a, b) => b[1] - a[1])) console.log(`  x${n} ${m}`);
const unimpl = [...env.unimplemented].map((s) => s.replace(/ \(.*/, ''));
console.log(`\nmetodi non simulati: ${[...new Set(unimpl)].join(', ') || 'nessuno'}`);
if (env.notes.size) console.log(`note: ${[...env.notes].slice(0, 10).join('; ')}`);
process.exit(errors.size || wmap.size ? 1 : 0);
