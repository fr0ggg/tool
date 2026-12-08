// Controllo delle pose: applica una posa al manichino a blocchi e stampa dove
// finiscono mani, piedi e spada. Scrive anche una "galleria" per l'anteprima.
//
//   node posecheck.js <globalTypes.d.luau> <out.json|-> [--move Id] "A:iai" "A:iai|G=-100,0,20;RS=40,60,0" "T:lying" ...
//   node posecheck.js <globalTypes.d.luau> - --move Id --all        tutte le pose della mossa, una riga l'una
//
// Dopo "|" si possono ritoccare i giunti (RS=40,60,0), ruotare il corpo (rot=beccheggio,imbardata,rollio)
// e chiedere l'impugnatura giusta: aim=dx,dy,dz[,ex,ey,ez] trova G in modo che la lama punti in (dx,dy,dz)
// con il filo verso (ex,ey,ez); aim2=... fa lo stesso per la seconda spada (G2).
// lh=0.7 (presa a due mani): trova LS e LE in modo che la mano sinistra stia sull'elsa, 0.7 studs
// dietro la destra (verso il pomolo). Va usato insieme ad aim, o con una G gia' giusta.
// Direzioni nello spazio del manichino NON ruotato: x = alla sua destra, y = su, z = dietro di lui.
// Con la variabile FIX=1 stampa solo la correzione di Off.y che appoggia la posa a terra.
'use strict';
const fs = require('fs');
const path = require('path');
const { VM, installStdlib } = require('./luavm.js');
const { Env } = require('./roblox-mock.js');
const dt = require('./datatypes.js');
const { Vector3, CFrame, Color3 } = dt;
const tree = require('./tree.js');

const argv = process.argv.slice(2);
const defsPath = argv[0];
const outPath = argv[1];
let moveId = 'Eclipse';
let all = false;
const specs = [];
for (let i = 2; i < argv.length; i++) {
  if (argv[i] === '--move') moveId = argv[++i];
  else if (argv[i] === '--all') all = true;
  else specs.push(argv[i]);
}

const vm = new VM();
installStdlib(vm, { print: console.log, warn: console.log, clock: () => 0 });
const env = new Env(vm, defsPath);
const SRC = path.resolve(__dirname, '../../src');
const root = tree.buildTree(env, SRC, path.join(SRC, 'EclipseBlade'), 'EclipseBlade');
root.setParent(env.services.ServerScriptService);
const moveModule = root.child('Shared').child('Moves').child(moveId);
if (!moveModule) {
  console.error(`mossa sconosciuta: ${moveId}`);
  process.exit(2);
}
const MOVE = tree.makeRequire(vm, new Map())([moveModule])[0];
const bladeLen = 6.5; // segnaposto: lunghezza tipica dall'impugnatura alla punta

const MOTORS = { W: 'Waist', N: 'Neck', RS: 'RightShoulder', RE: 'RightElbow', RW: 'RightWrist', LS: 'LeftShoulder', LE: 'LeftElbow', LW: 'LeftWrist', RH: 'RightHip', RK: 'RightKnee', RA: 'RightAnkle', LH: 'LeftHip', LK: 'LeftKnee', LA: 'LeftAnkle' };
const rad = (d) => (d * Math.PI) / 180;
const eul = (v) => CFrame.fromYXZ(rad(v[0]), rad(v[1]), rad(v[2]));

const rig = env.buildRig('Rig', new CFrame(new Vector3(0, 3, 0)));
rig.setParent(env.workspace);
const hrp = rig.child('HumanoidRootPart');
hrp.props.set('Anchored', true);
for (const d of rig.descendants()) if (d.isA('BasePart')) d.props.set('Color', /Arm|Hand|Head/.test(d.name) ? new Color3(0.86, 0.72, 0.6) : /Torso/.test(d.name) ? new Color3(0.13, 0.13, 0.2) : new Color3(0.2, 0.2, 0.3));
// spade segnaposto: impugnatura + lama lungo -Z, filo verso -Y (come SwordBuilder)
function placeholder(handName, gripName, color) {
  const handle = env.create('Part', { Name: 'Handle', Size: new Vector3(0.24, 0.3, 1.5), Color: new Color3(0.1, 0.1, 0.12) }, rig);
  const blade = env.create('Part', { Name: 'Blade', Size: new Vector3(0.14, 0.78, 5.6), Color: color }, rig);
  env.create('Weld', { Part0: handle, Part1: blade, C0: new CFrame(new Vector3(0, 0, -3.7)) }, handle);
  const grip = env.create('Motor6D', { Name: gripName, Part0: rig.child(handName), Part1: handle, C0: new CFrame(new Vector3(0, -0.05, 0)) }, rig.child(handName));
  return { handle, blade, grip };
}
const sword1 = placeholder('RightHand', 'EclipseGrip', new Color3(0.55, 0.4, 1));
const hasSecond = MOVE.get('Sword2') !== undefined;
const sword2 = hasSecond ? placeholder('LeftHand', 'EclipseGrip2', new Color3(1, 0.5, 0.4)) : null;
const motors = {};
for (const d of rig.descendants()) if (d.className === 'Motor6D') motors[d.name] = d;

const { create } = require('./record.js');
const recorder = create(env, { character: rig, getDummy: () => null, playerGui: env.create('PlayerGui', null, null), choreoTime: () => 0 });

function tableToPose(t) {
  const pose = {};
  for (const [k, v] of t.hash) pose[k] = v.arr.slice();
  return pose;
}
const lib = MOVE.get('PoseLibrary');
if (all) {
  for (const who of ['A', 'T']) for (const [k] of lib.get(who).hash) specs.push(`${who}:${k}`);
  specs.sort();
}

function solveGrip(handName, aim) {
  // trova G in modo che la lama punti in "aim" (dx,dy,dz) con il filo verso (ex,ey,ez)
  const nrm = (v) => { const l = Math.hypot(...v) || 1; return v.map((k) => k / l); };
  const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
  const d = nrm(aim.slice(0, 3));
  let e = aim.length >= 6 ? aim.slice(3, 6) : [0, -1, 0];
  const dot = e[0] * d[0] + e[1] * d[1] + e[2] * d[2];
  e = nrm(e.map((k, i) => k - d[i] * dot));
  const zc = d.map((k) => -k); // asse Z = -direzione lama
  const yc = e.map((k) => -k); // asse Y = -filo
  const xc = cross(yc, zc);
  const want = [xc[0], yc[0], zc[0], xc[1], yc[1], zc[1], xc[2], yc[2], zc[2]];
  const h = rig.child(handName).cf.m;
  const g = [0, 1, 2].flatMap((r) => [0, 1, 2].map((c) => h[0 + r] * want[c] + h[3 + r] * want[3 + c] + h[6 + r] * want[6 + c]));
  const deg = (v) => Math.round((v * 180) / Math.PI);
  return [deg(Math.asin(Math.max(-1, Math.min(1, -g[5])))), deg(Math.atan2(g[2], g[8])), deg(Math.atan2(g[3], g[4]))];
}

const f1 = (v) => v.toFixed(1);
let frame = 0;
for (const spec of specs) {
  const [head, over] = spec.split('|');
  const [who, name] = head.split(':');
  const poses = lib.get(who === 'T' ? 'T' : 'A');
  const pt = poses.get(name);
  if (!pt) {
    console.log(`posa sconosciuta: ${head}`);
    continue;
  }
  const pose = tableToPose(pt);
  let aim = null;
  let aim2 = null;
  let lh = null;
  let rot = [0, 0, 0];
  if (over) for (const part of over.split(';')) {
    const [k, v] = part.split('=');
    if (k === 'aim') aim = v.split(',').map(Number);
    else if (k === 'aim2') aim2 = v.split(',').map(Number);
    else if (k === 'rot') rot = v.split(',').map(Number);
    else if (k === 'lh') lh = Number(v);
    else pose[k] = v.split(',').map(Number);
  }
  const off = pose.Off || [0, 0, 0];
  hrp.cf = new CFrame(new Vector3(off[0], 3 + off[1], off[2]), eul(rot).m);
  motors.Root.props.set('Transform', eul(pose.Ro || [0, 0, 0]));
  for (const k of Object.keys(MOTORS)) motors[MOTORS[k]].props.set('Transform', eul(pose[k] || [0, 0, 0]));
  sword1.grip.props.set('Transform', eul(pose.G || [0, 0, 0]));
  if (sword2) sword2.grip.props.set('Transform', eul(pose.G2 || [0, 0, 0]));
  env.physicsStep();
  if (aim) {
    pose.G = solveGrip('RightHand', aim);
    sword1.grip.props.set('Transform', eul(pose.G));
    env.physicsStep();
  }
  if (aim2 && sword2) {
    pose.G2 = solveGrip('LeftHand', aim2);
    sword2.grip.props.set('Transform', eul(pose.G2));
    env.physicsStep();
  }
  if (lh !== null) {
    // presa a due mani: cerca LS / LE che portano la mano sinistra sull'elsa
    const hcf = sword1.handle.cf;
    const rh = rig.child('RightHand').cf.p;
    const target = [rh.x + hcf.m[2] * lh, rh.y + hcf.m[5] * lh, rh.z + hcf.m[8] * lh];
    let cur = [...(pose.LS || [0, 0, 0]), (pose.LE || [0, 0, 0])[0]];
    const start = cur.slice();
    const cost = (c) => {
      motors.LeftShoulder.props.set('Transform', eul([c[0], c[1], c[2]]));
      motors.LeftElbow.props.set('Transform', eul([c[3], 0, 0]));
      env.physicsStep();
      const p = rig.child('LeftHand').cf.p;
      const d2 = (p.x - target[0]) ** 2 + (p.y - target[1]) ** 2 + (p.z - target[2]) ** 2;
      return d2 + 0.00002 * c.reduce((acc, k, i) => acc + (k - start[i]) ** 2, 0);
    };
    let best = cost(cur);
    let seed = 12345;
    const rnd = () => ((seed = (seed * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff) * 2 - 1;
    for (let it = 0; it < 900; it++) {
      const step = it < 300 ? 30 : it < 600 ? 10 : 3;
      const c = cur.map((k) => k + rnd() * step);
      c[3] = Math.max(0, Math.min(140, c[3]));
      c[0] = Math.max(-80, Math.min(200, c[0]));
      c[1] = Math.max(-100, Math.min(100, c[1]));
      c[2] = Math.max(-150, Math.min(60, c[2]));
      const v = cost(c);
      if (v < best) { best = v; cur = c; }
    }
    pose.LS = cur.slice(0, 3).map(Math.round);
    pose.LE = [Math.round(cur[3]), 0, 0];
    motors.LeftShoulder.props.set('Transform', eul(pose.LS));
    motors.LeftElbow.props.set('Transform', eul(pose.LE));
    env.physicsStep();
    const p = rig.child('LeftHand').cf.p;
    pose.lhMiss = Math.hypot(p.x - target[0], p.y - target[1], p.z - target[2]);
  }
  const P = (n) => rig.child(n).cf.p;
  const swordInfo = (sw) => {
    const hcf = sw.handle.cf;
    const dir = [-hcf.m[2], -hcf.m[5], -hcf.m[8]];
    const edge = [-hcf.m[1], -hcf.m[4], -hcf.m[7]];
    const tip = [hcf.p.x + dir[0] * bladeLen, hcf.p.y + dir[1] * bladeLen, hcf.p.z + dir[2] * bladeLen];
    return { dir, edge, tip };
  };
  const s1 = swordInfo(sword1);
  const s2 = sword2 ? swordInfo(sword2) : null;
  const lowest = Math.min(...['RightFoot', 'LeftFoot', 'RightLowerLeg', 'LeftLowerLeg', 'RightUpperLeg', 'LeftUpperLeg', 'RightHand', 'LeftHand', 'RightLowerArm', 'LeftLowerArm', 'LowerTorso', 'UpperTorso', 'Head'].map((n) => {
    const p = rig.child(n);
    const s = p.get('Size');
    // punto piu' basso del blocco ruotato
    return p.cf.p.y - (Math.abs(p.cf.m[3]) * s.x + Math.abs(p.cf.m[4]) * s.y + Math.abs(p.cf.m[5]) * s.z) / 2;
  }));
  const v = (p) => `${f1(p.x)},${f1(p.y)},${f1(p.z)}`;
  const gTxt = `${aim ? ` G = { ${pose.G.join(', ')} }` : ''}${aim2 && sword2 ? ` G2 = { ${pose.G2.join(', ')} }` : ''}${lh !== null ? ` LS = { ${pose.LS.join(', ')} }, LE = { ${pose.LE.join(', ')} } (mano sinistra a ${pose.lhMiss.toFixed(2)} dal punto)` : ''}`;
  if (process.env.FIX || all) {
    console.log(`${who}.${name}: punto piu' basso ${lowest.toFixed(2)} -> per appoggiarla a terra Off.y = ${(off[1] - lowest + 0.03).toFixed(2)} (ora ${off[1]})  punta spada y=${s1.tip[1].toFixed(1)}${s2 ? ` / ${s2.tip[1].toFixed(1)}` : ''}${gTxt}`);
    frame++;
    continue;
  }
  console.log(`${spec}${gTxt ? '\n   ->' + gTxt : ''}\n   testa ${v(P('Head'))}  manoD ${v(P('RightHand'))}  manoS ${v(P('LeftHand'))}  piedeD ${v(P('RightFoot'))}  piedeS ${v(P('LeftFoot'))}\n   lama dir ${s1.dir.map(f1).join(',')} (x destra, y su, z indietro)  filo ${s1.edge.map(f1).join(',')}  punta ${s1.tip.map(f1).join(',')}${s2 ? `\n   lama2 dir ${s2.dir.map(f1).join(',')}  filo ${s2.edge.map(f1).join(',')}  punta ${s2.tip.map(f1).join(',')}` : ''}\n   punto piu' basso y=${lowest.toFixed(2)}`);
  recorder.capture(frame * 2 + 1);
  recorder.capture(frame * 2 + 2);
  frame++;
}
if (outPath && outPath !== '-') fs.writeFileSync(outPath, JSON.stringify(recorder.finish()));
