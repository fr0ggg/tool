// Controllo delle pose: applica una posa al manichino a blocchi e stampa dove
// finiscono mani, piedi e spada. Scrive anche una "galleria" per l'anteprima.
//   node posecheck.js <globalTypes.d.luau> <out.json> "A:iai" "A:iai|G=-100,0,20;RS=40,60,0" "T:lying" ...
'use strict';
const fs = require('fs');
const path = require('path');
const { VM, LuaTable, installStdlib } = require('./luavm.js');
const { Env } = require('./roblox-mock.js');
const dt = require('./datatypes.js');
const { Vector3, CFrame, Color3 } = dt;

const [defsPath, outPath, ...specs] = process.argv.slice(2);
const vm = new VM();
installStdlib(vm, { print: console.log, warn: console.log, clock: () => 0 });
const env = new Env(vm, defsPath);
const src = fs.readFileSync(path.resolve(__dirname, '../../src/EclipseBlade/Shared/Choreography.luau'), 'utf8');
const CH = vm.load(src, 'Choreography.luau', {})([])[0];

const MOTORS = { W: 'Waist', N: 'Neck', RS: 'RightShoulder', RE: 'RightElbow', RW: 'RightWrist', LS: 'LeftShoulder', LE: 'LeftElbow', LW: 'LeftWrist', RH: 'RightHip', RK: 'RightKnee', RA: 'RightAnkle', LH: 'LeftHip', LK: 'LeftKnee', LA: 'LeftAnkle' };
const rad = (d) => (d * Math.PI) / 180;
const eul = (v) => CFrame.fromYXZ(rad(v[0]), rad(v[1]), rad(v[2]));

const rig = env.buildRig('Rig', new CFrame(new Vector3(0, 3, 0)));
rig.setParent(env.workspace);
const hrp = rig.child('HumanoidRootPart');
hrp.props.set('Anchored', true);
for (const d of rig.descendants()) if (d.isA('BasePart')) d.props.set('Color', /Arm|Hand|Head/.test(d.name) ? new Color3(0.86, 0.72, 0.6) : /Torso/.test(d.name) ? new Color3(0.13, 0.13, 0.2) : new Color3(0.2, 0.2, 0.3));
// spada segnaposto: impugnatura + lama lungo -Z, filo verso -Y (come SwordBuilder)
const handle = env.create('Part', { Name: 'Handle', Size: new Vector3(0.24, 0.3, 1.5), Color: new Color3(0.1, 0.1, 0.12) }, rig);
const blade = env.create('Part', { Name: 'Blade', Size: new Vector3(0.14, 0.78, 5.6), Color: new Color3(0.55, 0.4, 1) }, rig);
env.create('Weld', { Part0: handle, Part1: blade, C0: new CFrame(new Vector3(0, 0, -3.7)) }, handle);
const grip = env.create('Motor6D', { Name: 'EclipseGrip', Part0: rig.child('RightHand'), Part1: handle, C0: new CFrame(new Vector3(0, -0.05, 0)) }, rig.child('RightHand'));
const motors = {};
for (const d of rig.descendants()) if (d.className === 'Motor6D') motors[d.name] = d;

const { create } = require('./record.js');
const recorder = create(env, { character: rig, getDummy: () => null, playerGui: env.create('PlayerGui', null, null), choreoTime: () => 0 });

function tableToPose(t) {
  const pose = {};
  for (const [k, v] of t.hash) pose[k] = v.arr.slice();
  return pose;
}
const f1 = (v) => v.toFixed(1);
let frame = 0;
for (const spec of specs) {
  const [head, over] = spec.split('|');
  const [who, name] = head.split(':');
  const poses = CH.get('PoseLibrary').get(who === 'T' ? 'T' : 'A');
  const pt = poses.get(name);
  if (!pt) {
    console.log(`posa sconosciuta: ${head}`);
    continue;
  }
  const pose = tableToPose(pt);
  let aim = null;
  let rot = [0, 0, 0];
  if (over) for (const part of over.split(';')) {
    const [k, v] = part.split('=');
    if (k === 'aim') aim = v.split(',').map(Number);
    else if (k === 'rot') rot = v.split(',').map(Number);
    else pose[k] = v.split(',').map(Number);
  }
  const off = pose.Off || [0, 0, 0];
  hrp.cf = new CFrame(new Vector3(off[0], 3 + off[1], off[2]), eul(rot).m);
  motors.Root.props.set('Transform', eul(pose.Ro || [0, 0, 0]));
  for (const k of Object.keys(MOTORS)) motors[MOTORS[k]].props.set('Transform', eul(pose[k] || [0, 0, 0]));
  grip.props.set('Transform', eul(pose.G || [0, 0, 0]));
  env.physicsStep();
  if (aim) {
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
    const h = rig.child('RightHand').cf.m;
    const g = [0, 1, 2].flatMap((r) => [0, 1, 2].map((c) => h[0 + r] * want[c] + h[3 + r] * want[3 + c] + h[6 + r] * want[6 + c]));
    const deg = (v) => Math.round((v * 180) / Math.PI);
    pose.G = [deg(Math.asin(Math.max(-1, Math.min(1, -g[5])))), deg(Math.atan2(g[2], g[8])), deg(Math.atan2(g[3], g[4]))];
    grip.props.set('Transform', eul(pose.G));
    env.physicsStep();
    console.log(`   -> G = { ${pose.G.join(', ')} }`);
  }
  const P = (n) => rig.child(n).cf.p;
  const hcf = handle.cf;
  const dir = [-hcf.m[2], -hcf.m[5], -hcf.m[8]];
  const edge = [-hcf.m[1], -hcf.m[4], -hcf.m[7]];
  const tip = [hcf.p.x + dir[0] * 6.5, hcf.p.y + dir[1] * 6.5, hcf.p.z + dir[2] * 6.5];
  const lowest = Math.min(...['RightFoot', 'LeftFoot', 'RightLowerLeg', 'LeftLowerLeg', 'RightUpperLeg', 'LeftUpperLeg', 'RightHand', 'LeftHand', 'RightLowerArm', 'LeftLowerArm', 'LowerTorso', 'UpperTorso', 'Head'].map((n) => {
    const p = rig.child(n);
    const s = p.get('Size');
    // punto piu' basso del blocco ruotato
    return p.cf.p.y - (Math.abs(p.cf.m[3]) * s.x + Math.abs(p.cf.m[4]) * s.y + Math.abs(p.cf.m[5]) * s.z) / 2;
  }));
  const v = (p) => `${f1(p.x)},${f1(p.y)},${f1(p.z)}`;
  if (process.env.FIX) {
    console.log(`FIX ${who}.${name} Off.y ${(off[1] - lowest - 0.03).toFixed(2)}${aim ? ' G ' + pose.G.join(',') : ''} tipY ${tip[1].toFixed(1)}`);
    frame++;
    continue;
  }
  console.log(`${spec}\n   testa ${v(P('Head'))}  manoD ${v(P('RightHand'))}  manoS ${v(P('LeftHand'))}  piedeD ${v(P('RightFoot'))}  piedeS ${v(P('LeftFoot'))}\n   lama dir ${dir.map(f1).join(',')} (x destra, y su, z indietro)  filo ${edge.map(f1).join(',')}  punta ${tip.map(f1).join(',')}  punto piu' basso y=${lowest.toFixed(2)}`);
  recorder.capture(frame * 2 + 1);
  recorder.capture(frame * 2 + 2);
  frame++;
}
if (outPath && outPath !== '-') fs.writeFileSync(outPath, JSON.stringify(recorder.finish()));
