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
const moveId = opt('--move', 'Eclipse'); // quale mossa provare
const soloOff = args.includes('--all-moves'); // lascia attive tutte le mosse di Config.Moves
const doCheck = args.includes('--check'); // controlli "a occhio" automatici: piedi, camera, inquadratura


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

// ------------------------------------------------------------------ albero dei sorgenti / require
const tree = require('./tree.js');
const buildTree = (dir, name) => tree.buildTree(env, SRC, dir, name);
function makeRequire(cache) {
  return tree.makeRequire(vm, cache, (mod, value) => {
    if (mod.name === 'Config' && value instanceof LuaTable) {
      for (const k of Object.keys(configOverride)) {
        if (value.get(k) === undefined) problems.push(`--config: "${k}" non esiste in Config`);
        value.set(k, configOverride[k]);
      }
      // la mossa in prova deve essere tra quelle attive
      // (con --move diverso da Eclipse restano attive solo quella e l'Eclissi: cosi' una mossa
      //  ancora in lavorazione non disturba la prova delle altre)
      const moves = value.get('Moves');
      if (moves instanceof LuaTable) {
        if (moveId !== 'Eclipse' && !soloOff) moves.arr.splice(0, moves.arr.length, moveId, 'Eclipse');
        else if (!moves.arr.includes(moveId)) moves.arr.push(moveId);
      }
    }
  });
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
// il manichino arriva dopo 2 s (se il gioco non e' dentro Arena delle Idee)
env.clock += 2.1;
guard('server (manichino)', () => env.runTasks());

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
if (env.actions.size !== 3) problems.push(`attese 3 azioni registrate (usa, precedente, successiva), trovate ${env.actions.size}`);

// tempo di coreografia (quello dei keyframe) per ogni fotogramma registrato
let sceneT0 = null;
let holds = null;
let toChoreo = null;
let moveTable = null;
let sampleVec = null;
for (const [mod, value] of clientCache) {
  if (mod.name === 'Shared' && value instanceof LuaTable) {
    const TL = value.get('Timeline');
    const MV = value.get('Moves');
    if (TL && MV) {
      const move = vm.call(MV.get('get'), [moveId])[0];
      if (!move) problems.push(`la mossa "${moveId}" non esiste o non si carica`);
      else {
        holds = move.get('Holds');
        moveTable = move;
      }
      toChoreo = TL.get('toChoreo');
      sampleVec = TL.get('sampleVec');
    }
  }
}
const choreoTime = () => {
  if (sceneT0 === null || !toChoreo) return -1;
  return vm.call(toChoreo, [holds, Math.max(0, env.clock - sceneT0)])[0];
};
const recorder = recordPath ? require('./record.js').create(env, { character, getDummy: () => ws.child('Manichino'), playerGui, choreoTime }) : null;

// ------------------------------------------------------------------ controlli automatici (--check)
const checkNotes = new Map(); // messaggio -> [{ ct, v }]
function noteCheck(key, ct, v) {
  if (!checkNotes.has(key)) checkNotes.set(key, []);
  checkNotes.get(key).push({ ct, v });
}
function lowestOf(model, skip) {
  let low = Infinity;
  for (const d of model.descendants()) {
    if (!d.isA('BasePart') || d.name === 'HumanoidRootPart' || /^Energy/.test(d.name) || d.get('Transparency') >= 0.99) continue;
    if (skip && skip.some((m) => d === m || d.isDescendantOf(m))) continue;
    const sz = d.get('Size');
    const y = d.cf.p.y - (Math.abs(d.cf.m[3]) * sz.x + Math.abs(d.cf.m[4]) * sz.y + Math.abs(d.cf.m[5]) * sz.z) / 2;
    if (y < low) low = y;
  }
  return low;
}
function trackY(name, ct) {
  const out = new LuaTable();
  vm.call(sampleVec, [moveTable.get(name), ct, 'pos', out]);
  return out.arr[1];
}
function runChecks() {
  if (!moveTable || sceneT0 === null) return;
  const ct = choreoTime();
  const duration = moveTable.get('Duration');
  if (!(ct > 0.02) || ct >= duration - 0.02) return;
  if (env.camera.get('CameraType').name !== 'Scriptable') return;
  const dummyNow = ws.child('Manichino');
  const who = [['A', character, 'AttackerRoot'], ['T', dummyNow, 'TargetRoot']];
  const cam = env.camera.cf;
  const fov = env.camera.get('FieldOfView');
  const tanV = Math.tan((fov * Math.PI) / 360);
  const tanH = tanV * (16 / 9);
  const inside = {};
  for (const [tag, model, track] of who) {
    if (!model) continue;
    const swords = model.children.filter((c) => /^EclipseBladeSword/.test(c.name));
    const low = lowestOf(model, swords);
    const rootY = trackY(track, ct);
    if (low < -0.25) noteCheck(`${tag}: corpo sotto terra`, ct, low);
    if (rootY <= 0.02 && low > 0.3 && low !== Infinity) noteCheck(`${tag}: sospeso ma la traccia dice "a terra"`, ct, low);
    for (const sw of swords) {
      if (!sw.descendants().some((d) => d.isA('BasePart') && /Blade|Tip/.test(d.name) && d.get('Transparency') < 0.5)) continue;
      const lowS = lowestOf(sw, null);
      if (lowS < -0.35) noteCheck(`${tag}: ${sw.name === 'EclipseBladeSword2' ? 'seconda spada' : 'spada'} dentro il terreno`, ct, lowS);
    }
    const torso = model.child('UpperTorso') || model.child('Torso');
    if (!torso) continue;
    const dx = torso.cf.p.x - cam.p.x, dy = torso.cf.p.y - cam.p.y, dz = torso.cf.p.z - cam.p.z;
    const dist = Math.hypot(dx, dy, dz);
    if (dist < 2.2) noteCheck(`camera troppo vicina a ${tag}`, ct, dist);
    const cx = cam.m[0] * dx + cam.m[3] * dy + cam.m[6] * dz;
    const cy = cam.m[1] * dx + cam.m[4] * dy + cam.m[7] * dz;
    const cz = -(cam.m[2] * dx + cam.m[5] * dy + cam.m[8] * dz);
    inside[tag] = cz > 0.5 && Math.abs(cx / cz) < tanH * 1.0 && Math.abs(cy / cz) < tanV * 1.0;
    if (!inside[tag]) noteCheck(`${tag} fuori inquadratura`, ct, 0);
  }
  if (inside.A === false && inside.T === false) noteCheck('NESSUNO dei due in inquadratura', ct, 0);
  if (cam.p.y < 0.35) noteCheck('camera sotto terra', ct, cam.p.y);
}
function checkReport() {
  const lines = [];
  for (const [key, list] of checkNotes) {
    const minDur = /inquadratura/.test(key) ? 0.3 : 0.1;
    let start = 0;
    const flush = (a, b) => {
      const seg = list.slice(a, b + 1);
      const dur = seg[seg.length - 1].ct - seg[0].ct;
      if (dur < minDur && seg.length < 8) return;
      const worst = /sospeso/.test(key) ? Math.max(...seg.map((e) => e.v)) : Math.min(...seg.map((e) => e.v));
      lines.push([seg[0].ct, `  c${seg[0].ct.toFixed(2)}–${seg[seg.length - 1].ct.toFixed(2)}  ${key}${/inquadratura/.test(key) ? '' : ` (${worst.toFixed(2)})`}`]);
    };
    for (let i = 1; i <= list.length; i++) {
      if (i === list.length || list[i].ct - list[i - 1].ct > 0.06) {
        flush(start, i - 1);
        start = i;
      }
    }
  }
  lines.sort((a, b) => a[0] - b[0]);
  return lines.map((l) => l[1]);
}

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
  if (doCheck && ok) runChecks();
  if (!triggered && env.clock >= 0.5) {
    triggered = true;
    guard('pressione del tasto', () => {
      // scelta della mossa: prima con il tasto "successiva", poi (se serve) con l'attributo
      const nextAction = env.actions.get('EclipseBladeNext');
      if (nextAction) vm.call(nextAction.fn, ['EclipseBladeNext', env.enumItem('UserInputState', 'Begin'), undefined]);
      env.methods['Instance.SetAttribute'](env, player, ['EclipseBladeMove', moveId], vm);
      if (player.attrs.get('EclipseBladeMove') !== moveId) throw new LuaError('la mossa scelta non e\' ' + moveId);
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
  for (const d of playerGui.children) if (d.name !== 'EclipseBladeLoader' && d.name !== 'EclipseBladeHud') leftovers.push(`PlayerGui: ${d.className} ${d.name}`);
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
if (doCheck) {
  const lines = checkReport();
  console.log(lines.length ? `\nCONTROLLI (${lines.length} avvisi, tempi di coreografia):\n` + lines.join('\n') : '\nCONTROLLI: niente da segnalare.');
}
if (problems.length) {
  console.log(`\nPROBLEMI (${problems.length}):`);
  for (const p of problems) console.log('  - ' + p);
  process.exit(1);
}
console.log('\nOK: nessun problema.');
