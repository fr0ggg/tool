// Fa girare TUTTA la scena (script del server + script del giocatore) dentro il
// Roblox finto, dall'inizio alla fine, e controlla che non ci siano errori.
//   node run-sim.js <globalTypes.d.luau> [--record out.json] [--rig-distance N]
'use strict';
const fs = require('fs');
const path = require('path');
const { VM, LuaTable, LuaError, installStdlib, tostr } = require('./luavm.js');
const { Env, Instance } = require('./roblox-mock.js');
const dt = require('./datatypes.js');
const { Vector3, CFrame, Color3 } = dt;

const args = process.argv.slice(2);
const defsPath = args[0];
if (!defsPath) {
  console.error('uso: node run-sim.js <globalTypes.d.luau> [--record out.json]');
  process.exit(2);
}
const opt = (name, def) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : def;
};
const recordPath = opt('--record', null);
const quiet = args.includes('--quiet');
const useR6 = args.includes('--r6'); // attaccante con rig R6 (solo movimento del corpo intero)
const twice = args.includes('--twice'); // usa la mossa due volte di fila (pulizia + ricarica)
const configOverride = JSON.parse(opt('--config', '{}')); // es. --config '{"ReducedFlashing":true}'


const SRC = opt('--src', null) ? path.resolve(opt('--src', null)) : path.resolve(__dirname, '../../src');
const problems = [];
const warnings = [];

const vm = new VM();
let env = null;
installStdlib(vm, {
  print: (s) => {
    if (!quiet) console.log('[print]', s);
  },
  warn: (s) => {
    warnings.push(`t=${env ? env.clock.toFixed(3) : '?'} ${s}`);
  },
  clock: () => (env ? env.clock + 1000 : 0),
});
env = new Env(vm, defsPath);

// ------------------------------------------------------------------ albero dei sorgenti (regole di Rojo)
function buildTree(dir, name) {
  const entries = fs.readdirSync(dir).sort();
  let inst;
  const initFile = entries.find((e) => /^init(\.server|\.client)?\.luau$/.test(e));
  if (initFile) {
    const cls = initFile === 'init.server.luau' ? 'Script' : initFile === 'init.client.luau' ? 'LocalScript' : 'ModuleScript';
    inst = new Instance(env, cls);
    inst.source = fs.readFileSync(path.join(dir, initFile), 'utf8');
    inst.chunkName = path.relative(SRC, path.join(dir, initFile));
  } else {
    inst = new Instance(env, 'Folder');
  }
  inst.name = name;
  for (const e of entries) {
    if (e === initFile) continue;
    const full = path.join(dir, e);
    if (fs.statSync(full).isDirectory()) buildTree(full, e).setParent(inst);
    else if (e.endsWith('.luau')) {
      const m = new Instance(env, 'ModuleScript');
      m.name = e.replace(/\.luau$/, '');
      m.source = fs.readFileSync(full, 'utf8');
      m.chunkName = path.relative(SRC, full);
      m.setParent(inst);
    }
  }
  return inst;
}

// ------------------------------------------------------------------ require / avvio script
function makeRequire(cache) {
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
    return [r[0]];
  };
  return req;
}
function runScript(inst, cache) {
  const fn = vm.load(inst.source, inst.chunkName, { script: inst, require: makeRequire(cache) });
  fn([]);
}

// ------------------------------------------------------------------ mondo
const ws = env.workspace;
env.baseplate = env.create('Part', { Name: 'Baseplate', Size: new Vector3(512, 20, 512), Anchored: true, Color: new Color3(0.36, 0.38, 0.42), Material: env.enumItem('Material', 'Slate') }, ws);
env.baseplate.cf = new CFrame(new Vector3(0, -10, 0));

const player = new Instance(env, 'Player');
player.name = 'Tester';
player.setParent(env.services.Players);
env.localPlayer = player;
env.services.Players.props.set('LocalPlayer', player);
const playerGui = new Instance(env, 'PlayerGui');
playerGui.setParent(player);
const playerScripts = new Instance(env, 'PlayerScripts');
playerScripts.setParent(player);

// personaggio del giocatore: fuori asse, ruotato a caso, cosi' si prova anche lo "spazio scena"
const startCF = CFrame.fromYXZ(0, 2.1, 0);
function buildR6(name, hrpCF) {
  const model = env.create('Model', { Name: name });
  const mk = (pname, size) => env.create('Part', { Name: pname, Size: new Vector3(...size), CanCollide: false }, model);
  const hrp = mk('HumanoidRootPart', [2, 2, 1]);
  hrp.props.set('Transparency', 1);
  hrp.cf = hrpCF;
  const torso = mk('Torso', [2, 2, 1]);
  const rotRoot = [-1, 0, 0, 0, 0, 1, 0, 1, 0];
  const rotRight = [0, 0, 1, 0, 1, 0, -1, 0, 0];
  const rotLeft = [0, 0, -1, 0, 1, 0, 1, 0, 0];
  const joint = (jname, p1, c0, c1, rot) => env.create('Motor6D', { Name: jname, Part0: jname === 'RootJoint' ? hrp : torso, Part1: p1, C0: new CFrame(new Vector3(...c0), rot), C1: new CFrame(new Vector3(...c1), rot) }, jname === 'RootJoint' ? hrp : torso);
  joint('RootJoint', torso, [0, 0, 0], [0, 0, 0], rotRoot);
  joint('Neck', mk('Head', [2, 1, 1]), [0, 1, 0], [0, -0.5, 0], rotRoot);
  joint('Right Shoulder', mk('Right Arm', [1, 2, 1]), [1, 0.5, 0], [-0.5, 0.5, 0], rotRight);
  joint('Left Shoulder', mk('Left Arm', [1, 2, 1]), [-1, 0.5, 0], [0.5, 0.5, 0], rotLeft);
  joint('Right Hip', mk('Right Leg', [1, 2, 1]), [1, -1, 0], [0.5, 1, 0], rotRight);
  joint('Left Hip', mk('Left Leg', [1, 2, 1]), [-1, -1, 0], [-0.5, 1, 0], rotLeft);
  const hum = env.create('Humanoid', { RigType: env.enumItem('HumanoidRigType', 'R6') }, model);
  hum.props.set('Health', 100);
  model.props.set('PrimaryPart', hrp);
  env.solveFrom(hrp, model);
  return model;
}
const character = useR6 ? buildR6('Tester', new CFrame(new Vector3(31, 3, 18), startCF.m)) : env.buildRig('Tester', new CFrame(new Vector3(31, 3, 18), startCF.m));
for (const d of character.descendants()) if (d.isA('BasePart')) d.props.set('Color', /Arm|Hand|Head/.test(d.name) ? new Color3(0.86, 0.72, 0.6) : /Torso/.test(d.name) ? new Color3(0.13, 0.13, 0.2) : new Color3(0.2, 0.2, 0.3));
character.setParent(ws);
player.props.set('Character', character);
env.camera.cf = CFrame.lookAt(new Vector3(45, 12, 30), new Vector3(0, 3, 0));

// ------------------------------------------------------------------ esecuzione
const serverScript = buildTree(path.join(SRC, 'EclipseBlade'), 'EclipseBlade');
serverScript.setParent(env.services.ServerScriptService);

function guard(label, fn) {
  try {
    fn();
    return true;
  } catch (e) {
    if (e instanceof LuaError) problems.push(`${label}: ${e.luaMessage}`);
    else problems.push(`${label}: errore del simulatore: ${e.stack}`);
    return false;
  }
}

const serverCache = new Map();
const clientCache = new Map();
guard('server', () => runScript(serverScript, serverCache));
guard('server (task iniziali)', () => env.runTasks());

// il manichino creato dal server: appoggialo a terra come farebbe la fisica
const dummy = ws.child('Manichino');
if (!dummy) problems.push('il server non ha creato il Manichino in Workspace');
else {
  const drop = dummy.child('HumanoidRootPart').cf.p.y - 3;
  for (const d of dummy.descendants()) if (d.isA('BasePart')) d.cf = new CFrame(new Vector3(d.cf.p.x, d.cf.p.y - drop, d.cf.p.z), d.cf.m);
}

// copia "da StarterPlayerScripts" + copia nella PlayerGui (per provare l'anti-doppione)
for (const s of env.services.StarterPlayer.child('StarterPlayerScripts').children) env.clone(s).setParent(playerScripts);
const localScripts = player.descendants().filter((d) => d.className === 'LocalScript');
if (localScripts.length !== 2) problems.push(`attese 2 copie dello script del giocatore, trovate ${localScripts.length}`);
for (const ls of localScripts) guard(`client (${ls.fullName()})`, () => runScript(ls, clientCache));
if (env.actions.size !== 1) problems.push(`attesa 1 azione registrata, trovate ${env.actions.size}`);

for (const cache of [serverCache, clientCache]) {
  for (const [mod, value] of cache) {
    if (mod.name === 'Config' && value instanceof LuaTable) for (const k of Object.keys(configOverride)) {
      if (value.get(k) === undefined) problems.push(`--config: "${k}" non esiste in Config`);
      value.set(k, configOverride[k]);
    }
  }
}

// tempo di coreografia (quello dei keyframe) per ogni fotogramma registrato
let sceneT0 = null;
let holds = null;
let toChoreo = null;
for (const [mod, value] of clientCache) {
  if (mod.name === 'Shared' && value instanceof LuaTable) {
    const TL = value.get('Timeline');
    const CH = value.get('Choreography');
    const IF = value.get('ImpactFrameData');
    if (TL && CH && IF) {
      holds = vm.call(CH.get('buildHolds'), [IF])[0];
      toChoreo = TL.get('toChoreo');
    }
  }
}
const choreoTime = () => {
  if (sceneT0 === null || !toChoreo) return -1;
  return vm.call(toChoreo, [holds, Math.max(0, env.clock - sceneT0)])[0];
};
const recorder = recordPath ? require('./record.js').create(env, { character, getDummy: () => ws.child('Manichino'), playerGui, choreoTime }) : null;

const DT = 1 / 60;
let frames = 0;
let triggered = false;
let sceneSeen = false;
let sceneEndedAt = null;
let fatal = false;
let scenesDone = 0;
let secondTriggered = false;
const sceneActive = () => ws.descendants().some((d) => d.name === 'EclipseBladeSword') || env.renderSteps.length > 0;
const peak = { instances: 0, parts: 0 };

while (!fatal) {
  frames++;
  const ok = guard(`frame ${frames} (t=${(env.clock + DT).toFixed(3)})`, () => {
    env.frame(DT, recorder ? () => recorder.capture(frames) : null);
  });
  if (!ok) fatal = true;
  if (!triggered && env.clock >= 0.5) {
    triggered = true;
    guard('pressione del tasto', () => {
      const action = env.actions.get('EclipseBlade');
      if (!action) throw new LuaError('azione EclipseBlade non registrata');
      vm.call(action.fn, ['EclipseBlade', env.enumItem('UserInputState', 'Begin'), undefined]);
    });
  }
  // "gravita'" del mondo finto: un manichino appena creato cade a terra
  for (const m of ws.children) {
    const h = m.className === 'Model' && m !== character ? m.child('HumanoidRootPart') : null;
    if (h && h.props.get('Anchored') !== true && h.cf.p.y > 3.001) {
      const drop = h.cf.p.y - 3;
      for (const d of m.descendants()) if (d.isA('BasePart')) d.cf = new CFrame(new Vector3(d.cf.p.x, d.cf.p.y - drop, d.cf.p.z), d.cf.m);
    }
  }
  const active = sceneActive();
  if (active && !sceneSeen) sceneT0 = env.clock + 0.25 - DT;
  if (active) sceneSeen = true;
  if (sceneSeen && !active && sceneEndedAt === null) {
    sceneEndedAt = env.clock;
    scenesDone++;
  }
  if (twice && scenesDone === 1 && env.clock >= 19.5 && !secondTriggered) {
    secondTriggered = true;
    sceneSeen = false;
    sceneEndedAt = null;
    guard('seconda pressione del tasto', () => vm.call(env.actions.get('EclipseBlade').fn, ['EclipseBlade', env.enumItem('UserInputState', 'Begin'), undefined]));
  }
  if (twice && scenesDone === 1 && sceneEndedAt !== null) continue;
  if (frames % 6 === 0) {
    const all = ws.descendants();
    peak.instances = Math.max(peak.instances, all.length);
    peak.parts = Math.max(peak.parts, all.filter((d) => d.isA('BasePart')).length);
  }
  if (sceneEndedAt !== null && env.clock > sceneEndedAt + 1.5) break;
  if (env.clock > (twice ? 60 : 30)) {
    problems.push(sceneSeen ? 'la scena non e\' mai finita (30 s)' : 'la scena non e\' mai partita');
    break;
  }
}

// ------------------------------------------------------------------ controlli finali
const report = [];
if (twice && scenesDone !== 2) problems.push(`attese 2 scene complete, viste ${scenesDone}`);
report.push(`frame simulati: ${frames} (${env.clock.toFixed(2)} s), scena finita a t=${sceneEndedAt === null ? '—' : sceneEndedAt.toFixed(2)}`);
report.push(`picco istanze in Workspace: ${peak.instances} (parti: ${peak.parts})`);
report.push(`emissioni di particelle: ${env.emits.length} chiamate, ${env.emits.reduce((s, e) => s + e.count, 0)} particelle; suoni: ${env.sounds.length}`);

if (!fatal && sceneEndedAt !== null) {
  const leftovers = [];
  const all = env.game.descendants();
  for (const d of all) {
    if (/^EclipseBlade(Sword|Fx|Impact|ImpactCC|Grade|Silhouette|Shield|Grip)/.test(d.name)) leftovers.push(`${d.className} ${d.fullName()}`);
  }
  for (const d of env.services.Lighting.children) leftovers.push(`Lighting: ${d.className} ${d.name}`);
  const expectedWs = new Set(['Camera', 'Baseplate', 'Tester', 'Manichino']);
  for (const d of ws.children) if (!expectedWs.has(d.name)) leftovers.push(`Workspace: ${d.className} ${d.name} (${d.descendants().length} discendenti)`);
  for (const d of playerGui.children) if (d.name !== 'EclipseBladeLoader') leftovers.push(`PlayerGui: ${d.className} ${d.name}`);
  if (leftovers.length) problems.push('cose rimaste in giro dopo la scena:\n    ' + leftovers.join('\n    '));
  if (env.renderSteps.length) problems.push('render step ancora collegati: ' + env.renderSteps.map((r) => r.name).join(', '));
  const camType = env.camera.get('CameraType');
  if (camType.name !== 'Custom') problems.push(`camera lasciata in modalita' ${camType.name}`);
  for (const model of [character, ws.child('Manichino')]) {
    if (!model) continue;
    const hrp = model.child('HumanoidRootPart');
    if (hrp && hrp.props.get('Anchored') === true) problems.push(`${model.name}: HumanoidRootPart ancora ancorata`);
    for (const d of model.descendants()) {
      if (d.className === 'Motor6D') {
        const tr = d.props.get('Transform');
        if (tr && (tr.p.mag() > 1e-4 || Math.abs(tr.m[0] - 1) > 1e-4 || Math.abs(tr.m[4] - 1) > 1e-4)) problems.push(`${model.name}: giunto ${d.name} non riportato a riposo`);
      }
      if (d.isA('BasePart') && d.get('Transparency') !== (d.name === 'HumanoidRootPart' ? 1 : 0)) problems.push(`${model.name}: ${d.name} con trasparenza ${d.get('Transparency')}`);
    }
  }
  const stepped = env.services.RunService.signal('Stepped').conns.length;
  if (stepped) problems.push(`connessioni Stepped rimaste: ${stepped}`);
}

report.push('salute nel tempo: ' + env.healthLog.map((h) => `${h.who}@${h.t.toFixed(2)}=${Math.round(h.health)}`).join('  '));
if (env.sounds.length) report.push('suoni: ' + env.sounds.map((s) => `${s.t.toFixed(2)}`).join(' '));

const undef = [...vm.undefinedGlobals].filter(([k]) => !vm.knownGlobals.has(k));
if (undef.length) problems.push('variabili globali mai definite: ' + undef.map(([k, w]) => `${k} (${w})`).join(', '));
if (vm.globalWrites.size) problems.push('scritture su variabili globali (manca "local"?): ' + [...vm.globalWrites].map(([k, w]) => `${k} (${w})`).join(', '));
if (env.unimplemented.size) problems.push('metodi non simulati (comportamento non verificato): ' + [...env.unimplemented].join(', '));
if (env.notes.size) problems.push('note: ' + [...env.notes].join('; '));
if (warnings.length) problems.push(`warn() chiamato ${warnings.length} volte:\n    ` + warnings.slice(0, 12).join('\n    '));

if (recorder) {
  const out = recorder.finish();
  fs.writeFileSync(recordPath, JSON.stringify(out));
  report.push(`registrazione: ${recordPath} (${(fs.statSync(recordPath).size / 1024).toFixed(0)} kB, ${out.frames.length} fotogrammi)`);
}

console.log(report.join('\n'));
if (problems.length) {
  console.log(`\nPROBLEMI (${problems.length}):`);
  for (const p of problems) console.log('  - ' + p);
  process.exit(1);
}
console.log('\nOK: nessun problema.');
