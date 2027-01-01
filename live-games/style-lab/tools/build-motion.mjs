// Builds src/motion-data.js: CMU motion-capture clips (assets/cmu-mocap/, free for any use, see
// assets/CREDITS.md) retargeted to the figure skeleton of src/human-base.js.
// World-space rotation deltas from the BVH T-pose frame drive spine, head and arms; the legs are
// re-solved with IK on the scaled ankle trajectories so the feet keep the captured ground contact.
// Walks are cut to one gait cycle, made to loop, turned to face +z and played in place; the
// forward speed is stored so a game can move the group without foot sliding.
// Usage: node tools/build-motion.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import * as THREE from '../vendor/three.module.js';
import { HUMAN_BASE as HB } from '../src/human-base.js';

const DIR = path.dirname(fileURLToPath(import.meta.url));
const SRC = path.join(DIR, '..', 'assets', 'cmu-mocap');
const FPS = 30;
const V = (a) => new THREE.Vector3(a[0], a[1], a[2]);
const BI = {}; HB.bones.forEach((b, i) => { BI[b.name] = i; });
const H = (n) => V(HB.bones[BI[n]].head);
const OUT_BONES = ['root', 'spine05', 'spine03', 'spine01', 'neck01', 'neck02', 'head',
  'clavicle.L', 'upperarm01.L', 'lowerarm01.L', 'wrist.L', 'clavicle.R', 'upperarm01.R', 'lowerarm01.R', 'wrist.R',
  'upperleg01.L', 'lowerleg01.L', 'foot.L', 'upperleg01.R', 'lowerleg01.R', 'foot.R'];
const MAP = { root: 'Hips', spine05: 'LowerBack', spine03: 'Spine', spine01: 'Spine1', neck01: 'Neck', neck02: 'Neck1', head: 'Head' };
for (const [s, S] of [['L', 'Left'], ['R', 'Right']]) Object.assign(MAP, { [`clavicle.${s}`]: `${S}Shoulder`, [`upperarm01.${s}`]: `${S}Arm`, [`lowerarm01.${s}`]: `${S}ForeArm`, [`wrist.${s}`]: `${S}Hand`, [`upperleg01.${s}`]: `${S}UpLeg`, [`lowerleg01.${s}`]: `${S}Leg`, [`foot.${s}`]: `${S}Foot` });
const PARENT_OUT = OUT_BONES.map((n) => { let p = HB.bones[BI[n]].parent; while (p >= 0 && !OUT_BONES.includes(HB.bones[p].name)) p = HB.bones[p].parent; return p < 0 ? -1 : OUT_BONES.indexOf(HB.bones[p].name); });
const restDir = {}, CHILD = { upperarm01: 'lowerarm01', lowerarm01: 'wrist', wrist: 'finger3-1', upperleg01: 'lowerleg01', lowerleg01: 'foot' };
const BCHILD = { Arm: 'ForeArm', ForeArm: 'Hand', Hand: 'FingerBase', UpLeg: 'Leg', Leg: 'Foot' };
for (const s of ['L', 'R']) for (const [a, b] of Object.entries(CHILD)) restDir[`${a}.${s}`] = H(`${b}.${s}`).sub(H(`${a}.${s}`)).normalize();
const MY = { L1: H('lowerleg01.L').distanceTo(H('upperleg01.L')), L2: H('foot.L').distanceTo(H('lowerleg01.L')), ankleY: H('foot.L').y, hipMid: H('upperleg01.L').add(H('upperleg01.R')).multiplyScalar(0.5), rootHead: H('root') };

function parseBVH(file) {
  const tok = fs.readFileSync(path.join(SRC, file), 'latin1').split(/\s+/).filter(Boolean);
  let i = 0; const joints = [], stack = [];
  while (tok[i] !== 'MOTION') {
    const t = tok[i++];
    if (t === 'ROOT' || t === 'JOINT') { joints.push({ name: tok[i++], parent: stack.length ? stack[stack.length - 1] : -1, off: null, ch: [] }); stack.push(joints.length - 1); }
    else if (t === 'End') { i++; stack.push(-2); }
    else if (t === 'OFFSET') { const o = [+tok[i], +tok[i + 1], +tok[i + 2]]; i += 3; const top = stack[stack.length - 1]; if (top >= 0) joints[top].off = V(o); }
    else if (t === 'CHANNELS') { const n = +tok[i++]; const j = joints[stack[stack.length - 1]]; for (let k = 0; k < n; k++) j.ch.push(tok[i++]); }
    else if (t === '}') stack.pop();
  }
  const nF = +tok[i + 2], dt = +tok[i + 5]; i += 6;
  const nC = joints.reduce((s, j) => s + j.ch.length, 0), data = new Float32Array(nF * nC);
  for (let k = 0; k < nF * nC; k++) data[k] = +tok[i + k];
  const idx = {}; joints.forEach((j, k) => { idx[j.name] = k; });
  return { joints, idx, nF, dt, nC, data };
}
const AX = { X: new THREE.Vector3(1, 0, 0), Y: new THREE.Vector3(0, 1, 0), Z: new THREE.Vector3(0, 0, 1) };
function fkBVH(bvh, f) {            // world rotation and position of every joint at (fractional) frame f
  const f0 = Math.max(0, Math.min(bvh.nF - 1, Math.round(f))), row = f0 * bvh.nC; let c = 0;
  const R = [], P = [], q = new THREE.Quaternion();
  bvh.joints.forEach((j, k) => {
    const lq = new THREE.Quaternion(), lp = j.off.clone();
    for (const ch of j.ch) { const v = bvh.data[row + c++]; if (ch.endsWith('position')) { if (j.parent < 0) lp[ch[0].toLowerCase()] = v; } else lq.multiply(q.setFromAxisAngle(AX[ch[0]], v * Math.PI / 180)); }
    if (j.parent < 0) { R[k] = lq; P[k] = lp; } else { R[k] = R[j.parent].clone().multiply(lq); P[k] = lp.applyQuaternion(R[j.parent]).add(P[j.parent]); }
  });
  return { R, P };
}
const yawOf = (qq) => { const f = new THREE.Vector3(0, 0, 1).applyQuaternion(qq); return Math.atan2(f.x, f.z); };
const YQ = (a) => new THREE.Quaternion().setFromAxisAngle(AX.Y, a);

// foot lock: while a foot carries weight the point it stands on (heel, sole or ball, whichever is lower) must not
// move over the ground. The ankle path is rebuilt by rolling the captured foot rotation over that point; in the air the
// correction is blended from one stance to the next, so nothing pops. Returns [stance frames L, R].
const HEEL = new THREE.Vector3(0, -0.07, -0.05), BALL = new THREE.Vector3(0, -0.07, 0.13);
function lockFeet(frames, speed, dtF, loop) {
  const n = frames.length, ground = MY.ankleY - 0.07, rep = [], idx = (k) => (loop ? ((k % n) + n) % n : Math.max(0, Math.min(n - 1, k)));
  for (const s of ['L', 'R']) {
    const hl = frames.map((fr) => HEEL.clone().applyQuaternion(fr.Qw[`foot.${s}`])), bl = frames.map((fr) => BALL.clone().applyQuaternion(fr.Qw[`foot.${s}`]));
    const A = frames.map((fr) => fr.ank[s]);
    // blend between heel (0) and ball (1) as the supporting point, by which one is lower
    const beta = frames.map((_, k) => { const d = (hl[k].y - bl[k].y) / 0.03; const u = Math.max(0, Math.min(1, d * 0.5 + 0.5)); return u * u * (3 - 2 * u); });
    const low = frames.map((_, k) => A[k].y + Math.min(hl[k].y, bl[k].y));
    const roll = (k) => { const j = idx(k + 1), b = (beta[k] + beta[j]) / 2; const o0 = hl[k].clone().lerp(bl[k], b), o1 = hl[j].clone().lerp(bl[j], b); return o0.sub(o1); };      // ankle step that keeps the support still
    const step = (k) => { const j = idx(k + 1); const d = A[j].clone().sub(A[k]); d.z += speed * dtF; return d; };
    const floorY = low.slice().sort((x, y) => x - y)[Math.floor(n * 0.15)];
    const vel = frames.map((_, k) => { const e = step(k).sub(roll(k)); return Math.hypot(e.x, e.z) / dtF; });
    const lim = Math.max(0.35, Math.abs(speed) * 0.42);
    let st = frames.map((_, k) => low[k] < floorY + 0.03 && Math.min(vel[k], vel[idx(k - 1)]) < lim);
    const fill = (val, len) => { const out = st.slice(); for (let k = 0; k < n; k++) if (st[k] === val && (loop || k > 0) && st[idx(k - 1)] !== val) { let m = 0; while (m < n && st[idx(k + m)] === val && (loop || k + m < n)) m++; if (m <= len && (loop || k + m < n)) for (let q2 = 0; q2 < m; q2++) out[idx(k + q2)] = !val; } st = out; };
    fill(false, 3); fill(true, 2);
    rep.push(st.filter(Boolean).length);
    const off = frames.map(() => null), ends = [];
    const starts = []; for (let k = 0; k < n; k++) if (st[k] && ((loop && !st[idx(k - 1)]) || (!loop && (k === 0 || !st[k - 1])))) starts.push(k);
    if (!starts.length && st[0]) starts.push(0);
    for (const k0 of starts) {
      let len = 1; while (len < n && st[idx(k0 + len)] && (loop || k0 + len < n)) len++;
      const e = [new THREE.Vector3()]; for (let m = 1; m < len; m++) { const k = idx(k0 + m - 1); e.push(e[m - 1].clone().add(roll(k).sub(step(k)).setY(0))); }
      const mean = new THREE.Vector3(); let wS = 0; e.forEach((v, m) => { const w = Math.sin(Math.PI * (m + 0.5) / len); mean.addScaledVector(v, w); wS += w; }); mean.multiplyScalar(1 / wS);
      if (loop && len === n) { const gap = e[n - 1].clone().multiplyScalar(-1 / (n - 1)); e.forEach((v, m) => v.addScaledVector(gap, m)); }
      e.forEach((v, m) => { const k = idx(k0 + m); off[k] = v.clone().sub(mean); off[k].y = ground - low[k]; });
      ends.push([k0, len]);
    }
    for (let k = 0; k < n; k++) if (!off[k]) {      // airborne: ease from the correction of the last stance to the next one
      let a = 1; while (a < n && !off[idx(k - a)] && (loop || k - a > 0)) a++; let b = 1; while (b < n && !off[idx(k + b)] && (loop || k + b < n - 1)) b++;
      const P0 = st[idx(k - a)] ? off[idx(k - a)] : null, P1 = st[idx(k + b)] ? off[idx(k + b)] : null; if (!P0 && !P1) { continue; }
      const u0 = a / (a + b), u = u0 * u0 * (3 - 2 * u0); frames[k].offS = frames[k].offS || {}; frames[k].offS[s] = (P0 || P1).clone().lerp(P1 || P0, u);
    }
    for (let k = 0; k < n; k++) { const o = off[k] || (frames[k].offS && frames[k].offS[s]); if (!o) continue; A[k].add(o); frames[k].hint[s].addScaledVector(o, 0.5); const lw = A[k].y + Math.min(hl[k].y, bl[k].y); if (lw < ground) A[k].y += ground - lw; }
  }
  // a leg that cannot reach its planted foot would drag it: lower the pelvis a little around those frames instead
  const need = frames.map((fr) => { let q2 = 0; for (const s of ['L', 'R']) { const hip = H(`upperleg01.${s}`).sub(MY.rootHead).applyQuaternion(fr.Qw.root).add(fr.p), d = fr.ank[s].clone().sub(hip), R = (MY.L1 + MY.L2) * 0.998, h2 = Math.hypot(d.x, d.z); if (h2 < R) q2 = Math.max(q2, -d.y - Math.sqrt(R * R - h2 * h2)); } return q2; });
  const wide = need.map((_, k) => { let m = 0; for (let q2 = -2; q2 <= 2; q2++) m = Math.max(m, need[idx(k + q2)]); return m; });
  frames.forEach((fr, k) => { let v = 0, w = 0; for (let q2 = -2; q2 <= 2; q2++) { const g = 3 - Math.abs(q2); v += wide[idx(k + q2)] * g; w += g; } fr.p.y -= v / w; });
  return rep.join('/') + ' of ' + n + ', pelvis lowered at most ' + (Math.max(...wide) * 100).toFixed(1) + ' cm';
}
// posture: every actor carries a habitual bend and the capture's T-pose is never exactly neutral. The average
// orientation of pelvis, trunk and head is moved to the posture asked for (degrees of forward pitch); all the motion
// around that average is kept. post = [pelvis, low back, chest, head]; k = how much of the actor's own average to remove.
function setPosture(frames, post, k = 1) {
  const TB = { root: post[0], spine05: post[1], spine03: (post[1] + post[2]) / 2, spine01: post[2], neck01: (post[2] + post[3]) / 2, neck02: (post[2] + 2 * post[3]) / 3, head: post[3] }, fx = {};
  for (const nme of Object.keys(TB)) {
    const m = [0, 0, 0, 0], r0 = frames[0].Qw[nme]; for (const fr of frames) { const g = fr.Qw[nme], sg = g.dot(r0) < 0 ? -1 : 1; m[0] += g.x * sg; m[1] += g.y * sg; m[2] += g.z * sg; m[3] += g.w * sg; }
    const M = new THREE.Quaternion(...m).normalize(), t = new THREE.Quaternion().setFromAxisAngle(AX.X, TB[nme] * Math.PI / 180).multiply(M.invert());
    fx[nme] = new THREE.Quaternion().slerp(t, k);
  }
  for (const fr of frames) for (const nme of OUT_BONES) { if (/^(clav|upperarm|lowerarm|wrist)/.test(nme)) fr.Qw[nme].premultiply(fx.spine01); else if (fx[nme]) fr.Qw[nme].premultiply(fx[nme]); }
}
// stance: put the feet side by side under the body (the captured upper body and hip sway stay)
function setStance(frames, width = 0.1, crouch = 0) {
  const n = frames.length, mp = new THREE.Vector3(); for (const fr of frames) mp.add(fr.p); mp.multiplyScalar(1 / n);
  for (const fr of frames) {
    fr.p.sub(mp).multiply(new THREE.Vector3(0.8, 0.8, 0.8)).add(new THREE.Vector3(MY.rootHead.x, MY.rootHead.y - 0.006 - crouch, MY.rootHead.z));
    for (const [s, sg] of [['L', 1], ['R', -1]]) { fr.ank[s] = new THREE.Vector3(sg * width, MY.ankleY, H('foot.L').z + (sg > 0 ? 0.035 : -0.01)); fr.hint[s] = new THREE.Vector3(sg * (width + 0.05), 0.5, 1); fr.Qw[`foot.${s}`] = YQ(sg * (sg > 0 ? 0.28 : 0.14)); }
  }
}

function retarget(name, file, pick, mirror = false, adj = {}) {
  const bvh = parseBVH(file), J = bvh.idx, T = fkBVH(bvh, 0);
  const scale = (MY.L1 + MY.L2) / (bvh.joints[J.LeftLeg].off.length() + bvh.joints[J.LeftFoot].off.length());
  const Rinv0 = T.R.map((r) => r.clone().invert());
  const C = {};
  for (const [s, S] of [['L', 'Left'], ['R', 'Right']]) for (const [a, b] of Object.entries(BCHILD)) {
    const my = { Arm: 'upperarm01', ForeArm: 'lowerarm01', Hand: 'wrist', UpLeg: 'upperleg01', Leg: 'lowerleg01' }[a] + '.' + s;
    let kid = J[`${S}${b}`]; if (kid === undefined || T.P[kid].distanceTo(T.P[J[`${S}${a}`]]) < 1e-4) kid = J[`${S}HandIndex1`];
    C[my] = new THREE.Quaternion().setFromUnitVectors(restDir[my], T.P[kid].clone().sub(T.P[J[`${S}${a}`]]).normalize());
  }
  // per source frame: facing, hips, ankles (metres)
  const src = [];
  for (let f = 1; f < bvh.nF; f++) { const k = fkBVH(bvh, f); const D = k.R[J.Hips].clone().multiply(Rinv0[J.Hips]); src.push({ f, yaw: yawOf(D), hip: k.P[J.LeftUpLeg].clone().add(k.P[J.RightUpLeg]).multiplyScalar(0.5 * scale), aL: k.P[J.LeftFoot].clone().multiplyScalar(scale), aR: k.P[J.RightFoot].clone().multiplyScalar(scale) }); }
  for (let k = 1; k < src.length; k++) { while (src[k].yaw - src[k - 1].yaw > Math.PI) src[k].yaw -= 2 * Math.PI; while (src[k].yaw - src[k - 1].yaw < -Math.PI) src[k].yaw += 2 * Math.PI; }
  const sps = 1 / bvh.dt;
  const sel = pick(src, sps);                      // { a, b, loop, turn }
  const { a, b } = sel, dur = (b - a) / sps, n = Math.max(2, Math.round(dur * FPS));
  const ys = []; for (let k = a; k <= b; k++) ys.push(Math.min(src[k].aL.y, src[k].aR.y)); ys.sort((x, y) => x - y);
  const dy = MY.ankleY - ys[Math.floor(ys.length * 0.1)];
  const drift = src[b].hip.clone().sub(src[a].hip); drift.y = 0;
  const facing = src[a].yaw, travel = Math.atan2(drift.x, drift.z), dist = drift.length();
  let speed = dist / dur, heading = facing, dYaw = sel.turn ? src[b].yaw - src[a].yaw : 0;
  if (!sel.turn && speed > 0.25) { const back = Math.cos(travel - facing) < 0; heading = back ? travel + Math.PI : travel; if (back) speed = -speed; } else if (!sel.loop && !sel.turn) speed = 0;
  if (sel.turn || Math.abs(speed) < 0.25) speed = 0;
  const frames = [];
  for (let k = 0; k <= n; k++) {
    const u = k / n, fr = src[Math.round(a + u * (b - a))], K = fkBVH(bvh, fr.f);
    const rot = YQ(-(heading + dYaw * u)), pivot = src[a].hip.clone().addScaledVector(drift, speed !== 0 || sel.loop ? u : 0); pivot.y = -dy;
    const toLocal = (p) => p.clone().multiplyScalar(scale).sub(pivot).applyQuaternion(rot);
    const Dw = (j) => rot.clone().multiply(K.R[J[j]]).multiply(Rinv0[J[j]]);
    const Qw = {};
    for (const nme of OUT_BONES) { Qw[nme] = Dw(MAP[nme]); if (C[nme]) Qw[nme].multiply(C[nme]); if (nme.startsWith('clav')) Qw[nme].premultiply(new THREE.Quaternion().setFromAxisAngle(AX.Z, nme.endsWith('L') ? -0.11 : 0.11)); }   // the T-pose lifts the shoulders: let them drop
    const rootPos = toLocal(K.P[J.LeftUpLeg].clone().add(K.P[J.RightUpLeg]).multiplyScalar(0.5)).sub(MY.hipMid.clone().sub(MY.rootHead).applyQuaternion(Qw.root));
    rootPos.y += adj.raise || 0; rootPos.z += adj.fwd || 0;
    const ank = {}, hint = {};
    for (const [s, S] of [['L', 'Left'], ['R', 'Right']]) { ank[s] = toLocal(K.P[J[`${S}Foot`]]); hint[s] = toLocal(K.P[J[`${S}Leg`]]); }
    frames.push({ Qw, p: rootPos, ank, hint });
  }
  if (sel.loop) {
    // close the loop. Rotations and the root: spread the end/start mismatch over the cycle.
    // Feet: spread it only while that foot is in the air, so a planted foot never moves.
    const last = frames[n], I = new THREE.Quaternion(), dp = frames[0].p.clone().sub(last.p);
    const dq = {}; for (const nme of OUT_BONES) dq[nme] = frames[0].Qw[nme].clone().multiply(last.Qw[nme].clone().invert());
    const corr = {};
    for (const s of ['L', 'R']) {
      const w = [0]; for (let k = 1; k <= n; k++) { const d = frames[k].ank[s].clone().sub(frames[k - 1].ank[s]); d.z += speed / FPS * (dur * FPS / n); d.y = 0; w.push(Math.max(0, d.length() * n / dur - Math.max(0.3, Math.abs(speed) * 0.5))); }
      const tot = w.reduce((x, y) => x + y, 0); let acc = 0; corr[s] = w.map((x, k) => { acc += x; return tot > 1e-6 ? acc / tot : k / n; });
    }
    for (let k = 0; k <= n; k++) {
      const u = k / n, fr = frames[k];
      for (const nme of OUT_BONES) fr.Qw[nme].premultiply(I.clone().slerp(dq[nme], u));
      fr.p.addScaledVector(dp, u);
      for (const s of ['L', 'R']) { const d = frames[0].ank[s].clone().sub(last.ank[s]).multiplyScalar(corr[s][k]); if (k < n) { fr.ank[s].add(d); fr.hint[s].add(d); } }
    }
    frames.pop();
  }
  if (adj.post) setPosture(frames, adj.post, adj.k ?? 1);
  if (adj.armIn) for (const fr of frames) for (const s of ['L', 'R']) for (const b of ['upperarm01', 'lowerarm01', 'wrist']) fr.Qw[`${b}.${s}`].premultiply(new THREE.Quaternion().setFromAxisAngle(AX.Z, (s === 'L' ? -1 : 1) * adj.armIn));      // arms closer to the body
  if (adj.stance) setStance(frames, ...adj.stance);
  const spin = (sg) => frames.forEach((fr, k) => { const Y = YQ(sg * dYaw * k / n); for (const nme of OUT_BONES) fr.Qw[nme].premultiply(Y); for (const v of [fr.p, fr.ank.L, fr.ank.R, fr.hint.L, fr.hint.R]) v.applyQuaternion(Y); });
  if (sel.turn) spin(1);                          // turns are locked in the room's frame, then put back in the turning one
  const lockInfo = lockFeet(frames, speed, dur / n, !!sel.loop);
  if (sel.turn) spin(-1);
  for (const fr of frames) {                      // legs: two-bone IK to the ankle, knee towards the captured knee
    const Qw = fr.Qw;
    for (const s of ['L', 'R']) {
      const up = `upperleg01.${s}`, lo = `lowerleg01.${s}`;
      const hip = H(up).sub(MY.rootHead).applyQuaternion(Qw.root).add(fr.p), target = fr.ank[s];
      const d = target.clone().sub(hip), L = Math.min(d.length(), MY.L1 + MY.L2 - 0.001); d.normalize();
      const ca = (MY.L1 * MY.L1 + L * L - MY.L2 * MY.L2) / (2 * MY.L1 * L), sa = Math.sqrt(Math.max(0, 1 - ca * ca));
      const bend = fr.hint[s].clone().sub(hip); bend.addScaledVector(d, -bend.dot(d)); if (bend.lengthSq() < 1e-6) bend.set(0, 0, 1); bend.normalize();
      const knee = hip.clone().addScaledVector(d, MY.L1 * ca).addScaledVector(bend, MY.L1 * sa), foot = hip.clone().addScaledVector(d, L);
      const fix = (nme, dir) => { const cur = restDir[nme].clone().applyQuaternion(Qw[nme]); Qw[nme].premultiply(new THREE.Quaternion().setFromUnitVectors(cur, dir.clone().normalize())); };
      fix(up, knee.clone().sub(hip)); fix(lo, foot.clone().sub(knee));
      fr.ank[s] = foot;
    }
    fr.q = OUT_BONES.map((nme, i) => (PARENT_OUT[i] < 0 ? Qw[nme].clone() : Qw[OUT_BONES[PARENT_OUT[i]]].clone().invert().multiply(Qw[nme])));
  }
  if (mirror) {                                   // left/right mirror image of the clip
    const sw = OUT_BONES.map((nme) => OUT_BONES.indexOf(nme.endsWith('.L') ? nme.replace('.L', '.R') : nme.endsWith('.R') ? nme.replace('.R', '.L') : nme));
    for (const fr of frames) { fr.q = sw.map((i) => { const qq = fr.q[i]; return new THREE.Quaternion(qq.x, -qq.y, -qq.z, qq.w); }); fr.p.x = -fr.p.x; fr.ank = { L: fr.ank.R.clone().setX(-fr.ank.R.x), R: fr.ank.L.clone().setX(-fr.ank.L.x) }; }
    dYaw = -dYaw;
  }
  // events: heel strike = the foot is furthest along the travel direction; report the stance slide
  const events = []; let slide = 0;
  if (speed !== 0) for (const s of ['L', 'R']) {
    let best = 0; frames.forEach((fr, k) => { if (fr.ank[s].z * Math.sign(speed) > frames[best].ank[s].z * Math.sign(speed)) best = k; });
    events.push([best, 'step', s === 'L' ? 1 : -1]);
    const lowY = Math.min(...frames.map((fr) => fr.ank[s].y)); let lo = 9, hi = -9;
    frames.forEach((fr, k) => { const kk = (k - best + frames.length) % frames.length; if (kk > frames.length * 0.1 && kk < frames.length * 0.45 && fr.ank[s].y < lowY + 0.03) { const w = fr.ank[s].z + speed * kk / FPS; lo = Math.min(lo, w); hi = Math.max(hi, w); } });
    slide = Math.max(slide, hi - lo);
  }
  events.sort((x, y) => x[0] - y[0]);
  // how far the slower ankle travels over the ground per step: in the capture itself, and after retargeting and looping
  let capSlide = 0, outSlide = 0;
  if (speed !== 0) {
    const hd = (p, q2) => Math.hypot(p.x - q2.x, p.z - q2.z);
    for (let k = a + 4; k <= b; k += 4) capSlide += Math.min(hd(src[k].aL, src[k - 4].aL), hd(src[k].aR, src[k - 4].aR));
    const wp = (k, s) => { const kk = ((k % frames.length) + frames.length) % frames.length; return { x: frames[kk].ank[s].x, z: frames[kk].ank[s].z + speed * k / FPS }; };
    for (let k = 1; k <= frames.length; k++) outSlide += Math.min(hd(wp(k, 'L'), wp(k - 1, 'L')), hd(wp(k, 'R'), wp(k - 1, 'R')));
    capSlide /= 2; outSlide /= 2;
  }
  const Q = new Int16Array(frames.length * OUT_BONES.length * 4), Pq = new Int16Array(frames.length * 3);
  frames.forEach((fr, k) => { fr.q.forEach((qq, i) => { qq.normalize(); if (k > 0 && qq.dot(frames[k - 1].q[i]) < 0) qq.set(-qq.x, -qq.y, -qq.z, -qq.w); Q.set([qq.x, qq.y, qq.z, qq.w].map((v) => Math.round(v * 32767)), (k * OUT_BONES.length + i) * 4); }); Pq.set([fr.p.x, fr.p.y, fr.p.z].map((v) => Math.round(v * 10000)), k * 3); });
  const b64 = (arr) => Buffer.from(arr.buffer).toString('base64');
  console.log(name.padEnd(10), file, `src ${a}-${b}`, `${frames.length} fr`, `${dur.toFixed(2)} s`, `speed ${speed.toFixed(2)} m/s`, `turn ${(dYaw * 180 / Math.PI).toFixed(0)} deg`, `mid-stance drift ${(slide * 100).toFixed(1)} cm`, `slower-ankle travel per step: capture ${(capSlide * 100).toFixed(1)} cm, clip ${(outSlide * 100).toFixed(1)} cm`, `stance ${lockInfo}`);
  return `  ${JSON.stringify(name)}: { n: ${frames.length}, loop: ${!!sel.loop}, speed: ${+speed.toFixed(4)}, turn: ${+(dYaw / dur).toFixed(4)}, events: ${JSON.stringify(events)}, source: ${JSON.stringify('CMU ' + file.replace('.bvh', ''))}, q: '${b64(Q)}', p: '${b64(Pq)}' },\n`;
}

// ---- segment pickers
const smooth = (arr, w) => arr.map((_, i) => { let s = 0, c = 0; for (let k = Math.max(0, i - w); k <= Math.min(arr.length - 1, i + w); k++) { s += arr[k]; c++; } return s / c; });
// one gait cycle: two consecutive "left foot furthest ahead" peaks near `where` (0..1 through the clip)
const gait = (where = 0.5, from = 0, to = 1, backward = false) => (src, sps) => {
  const i0 = Math.floor(from * (src.length - 1)), i1 = Math.floor(to * (src.length - 1));
  const tr = src[i1].hip.clone().sub(src[i0].hip); tr.y = 0; tr.normalize();
  const sig = smooth(src.map((s) => s.aL.clone().sub(s.aR).dot(tr)), Math.round(sps * 0.05));
  let peaks = []; const w = Math.round(sps * 0.25);
  for (const sgn of [1, -1]) { const pk = []; for (let i = i0 + w; i < i1 - w; i++) { let ok = sig[i] * sgn > 0.05; for (let k = i - w; k <= i + w && ok; k++) if (sig[k] * sgn > sig[i] * sgn) ok = false; if (ok && (!pk.length || i - pk[pk.length - 1] > w)) pk.push(i); } if (pk.length > peaks.length) peaks = pk; }
  if (peaks.length < 2) throw new Error('no gait cycle found, peaks ' + peaks);
  const mid = i0 + where * (i1 - i0); let best = 0; for (let k = 0; k < peaks.length - 1; k++) if (Math.abs((peaks[k] + peaks[k + 1]) / 2 - mid) < Math.abs((peaks[best] + peaks[best + 1]) / 2 - mid)) best = k;
  return { a: peaks[best], b: peaks[best + 1], loop: true };
};
const straight = (seconds) => (src, sps) => {          // the stretch of the clip that covers the most ground in a straight line
  const W = Math.min(src.length - 1, Math.round(seconds * sps)); let best = 0, bd = -1;
  for (let i = 0; i + W < src.length; i += 4) { const v = src[i + W].hip.clone().sub(src[i].hip); v.y = 0; if (v.length() > bd) { bd = v.length(); best = i; } }
  return gait(0.5, best / (src.length - 1), (best + W) / (src.length - 1))(src, sps);
};
const backwardRun = (src, sps) => {                 // longest stretch walking against the facing direction
  const st = Math.round(sps * 0.2); let run = null, best = null;
  for (let i = 0; i + st < src.length; i++) { const v = src[i + st].hip.clone().sub(src[i].hip); v.y = 0; const sp = v.length() / 0.2, f = new THREE.Vector3(Math.sin(src[i].yaw), 0, Math.cos(src[i].yaw));
    if (sp > 0.35 && v.normalize().dot(f) < -0.6) { run = run || { a: i }; run.b = i; } else { if (run && (!best || run.b - run.a > best.b - best.a)) best = run; run = null; } }
  if (run && (!best || run.b - run.a > best.b - best.a)) best = run;
  if (!best) throw new Error('no backward run');
  return gait(0.5, best.a / (src.length - 1), best.b / (src.length - 1))(src, sps);
};
const turn = (src, sps) => {                         // first clear turn in place, with a little lead-in and settle
  const w = Math.round(sps * 0.25), rate = smooth(src.map((s, i) => (src[Math.min(src.length - 1, i + 1)].yaw - s.yaw) * sps), w);
  let a = rate.findIndex((r) => Math.abs(r) > 0.5); let b = a; while (b < rate.length - 1 && Math.abs(rate[b]) > 0.3 && Math.sign(rate[b]) === Math.sign(rate[a])) b++;
  return { a: Math.max(0, a - Math.round(sps * 0.2)), b: Math.min(src.length - 1, b + Math.round(sps * 0.2)), turn: true };
};
const range = (t0, t1, loop = false) => (src, sps) => ({ a: Math.round(t0 * sps), b: Math.min(src.length - 1, Math.round(t1 * sps)), loop });
const still = (seconds) => (src, sps) => { const len = Math.round(seconds * sps), a = Math.max(0, Math.floor((src.length - len) / 2)); return { a, b: Math.min(src.length - 1, a + len), loop: true }; };

if (process.argv[2] === 'probe') {                 // node tools/build-motion.mjs probe FILE: what happens when
  const bvh = parseBVH(process.argv[3]), J = bvh.idx, st = Math.round(0.5 / bvh.dt); let prev = null; const out = [];
  for (let f = 1; f < bvh.nF; f += st) { const k = fkBVH(bvh, f), h = k.P[J.Hips], sc = 1 / (bvh.joints[J.LeftLeg].off.length() + bvh.joints[J.LeftFoot].off.length()) * 0.85;
    const rel = (j) => ((k.P[J[j]].y - h.y) * sc).toFixed(2); const sp = prev ? (Math.hypot(h.x - prev.x, h.z - prev.z) * sc / 0.5).toFixed(1) : '0.0'; prev = h.clone();
    out.push(`${(f * bvh.dt).toFixed(1)}s L${rel('LeftHand')} R${rel('RightHand')} v${sp} y${(yawOf(k.R[J.Hips]) * 57.3).toFixed(0)}`); }
  console.log(process.argv[3], (bvh.nF * bvh.dt).toFixed(1) + ' s\n' + out.join(' | ')); process.exit(0);
}
let body = '';
body += retarget('walk', '07_01.bvh', gait(0.5), false, { post: [3, 3, 4, 2] });
body += retarget('walkHurry', '07_12.bvh', gait(0.5), false, { post: [5, 6, 8, 3] });
body += retarget('walkOld', '91_14.bvh', straight(3.5), false, { post: [4, 9, 17, 14] });
body += retarget('walkHunched', '137_33.bvh', gait(0.5, 3 / 25.5, 7.5 / 25.5), false, { post: [8, 18, 30, 14], raise: 0.085, fwd: 0.03, armIn: 0.1 });
body += retarget('limp', '91_24.bvh', straight(3.5), false, { post: [6, 9, 12, 8] });
body += retarget('stepBack', '40_02.bvh', backwardRun, false, { post: [0, 2, 4, 5] });
const t1 = retarget('turnA', '69_16.bvh', turn), t2 = retarget('turnA', '69_16.bvh', turn, true);
const rateOf = (s) => +/turn: (-?[\d.]+)/.exec(s)[1];
body += t1.replace('"turnA"', rateOf(t1) > 0 ? '"turnL"' : '"turnR"') + t2.replace('"turnA"', rateOf(t2) > 0 ? '"turnL"' : '"turnR"');
body += retarget('idle', '113_21.bvh', range(0.5, 10.9, true), false, { post: [0, 2, 3, 3] });
body += retarget('idleSway', '77_02.bvh', range(0.6, 7.3, true), false, { post: [0, 2, 4, 5] });
body += retarget('idleOld', '137_32.bvh', range(22.6, 27.6, true), false, { post: [3, 10, 20, 9], stance: [0.1, 0.012], armIn: 0.16 });
body += retarget('look', '40_10.bvh', range(0.6, 4.6), false, { post: [0, 4, 7, 4], k: 0.7 });
body += retarget('wave', '113_27.bvh', range(0.1, 2.9), false, { post: [0, 1, 2, 2], stance: [0.1] });
body += retarget('cold', '79_68.bvh', range(3, 8.5, true), false, { post: [3, 10, 18, 14], stance: [0.085, 0.015] });
body += retarget('scared', '79_73.bvh', range(0.3, 7), false, { post: [2, 7, 10, 4], k: 0.7 });
const js = `// GENERATED by tools/build-motion.mjs, do not edit.
// Motion-capture clips from the CMU Graphics Lab Motion Capture Database (mocap.cs.cmu.edu, created with
// funding from NSF EIA-0196217; free for any use), via the cgspeed BVH conversion by B. Hahne.
// Retargeted to the skeleton of human-base.js, ${FPS} fps, in place, facing +z. See assets/CREDITS.md.
const dec = (s) => { const b = atob(s), u = new Uint8Array(b.length); for (let i = 0; i < b.length; i++) u[i] = b.charCodeAt(i); return new Int16Array(u.buffer); };
export const MOTION_FPS = ${FPS};
export const MOTION_BONES = ${JSON.stringify(OUT_BONES)};
const RAW = {\n${body}};
// name -> { n frames, loop, speed (m/s along +z for a 1.76 m figure), turn (rad/s about y), events [[frame, name, data]],
//           q Int16Array (n * bones * 4, unit quaternion * 32767, local), p Int16Array (n * 3, root position * 10000) }
export const MOTION_CLIPS = Object.fromEntries(Object.entries(RAW).map(([k, c]) => [k, { ...c, q: dec(c.q), p: dec(c.p) }]));
`;
fs.writeFileSync(path.join(DIR, '..', 'src', 'motion-data.js'), js);
console.log('motion-data.js', js.length, 'bytes');
