// Test bench of the new monsters (used by tools/shoot-nuovi.js): contact sheets rendered in one page.
//   await banco.studio(id, [{ st, t, yaw, el, move }], { w, h, cols, span })   neutral light, follows the monster
//   await banco.scena(id, [{ st, t, cam, move, z }], { scale, cols, gain })     corridor, house pipeline
//   banco.misura(id, st)   contact slide, distance, events
import * as THREE from '../vendor/three.module.js';
import { createPipeline } from './pipeline.js';
import { idle, L } from './layout.js';
import { MONSTERS, buildMonster } from './monsters-core.js';
import { NUOVI } from './monsters-nuovi.js';

const LOCO = { walk: 1, approach: 1, run: 1, retreat: -1 }, B = { ids: Object.keys(MONSTERS), MONSTERS, errors: [] };
const sheet = (n, w, h, cols) => { const c = document.createElement('canvas'), rows = Math.ceil(n / cols); c.width = cols * w; c.height = rows * (h + 12); const x = c.getContext('2d'); x.fillStyle = '#000'; x.fillRect(0, 0, c.width, c.height); x.font = '10px monospace'; x.fillStyle = '#fff'; return [c, x]; };
const kitS = { T: {}, M(key, col, o) { const m = new THREE.MeshStandardMaterial({ map: kitS.T[key] && kitS.T[key].low, roughness: 1, side: THREE.DoubleSide }); return m; } };
const speed = (id, st) => (LOCO[st] || 0) * (st === 'run' ? MONSTERS[id].gait.runSpeed : MONSTERS[id].gait.speed);
// play from t = 0 so that verlet parts, blends and events are the real ones
function play(m, id, st, t, move, z0 = 0, from = 0, yaw = 0) { for (let q = from; q < t; q += 1 / 30) { m.group.position.z = z0 + (move ? speed(id, st) * q : 0); m.update({ time: q }); } m.group.position.z = z0 + (move ? speed(id, st) * t : 0); m.update({ time: t }); }
let R = null;
B.studio = (id, list, o = {}) => {
  const w = o.w || 190, h = o.h || 250, span = o.span || 2.5, cy = o.cy == null ? 1.1 : o.cy; R = R || new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true }); R.setSize(w, h);
  const sc = new THREE.Scene(); sc.background = new THREE.Color(0x6b7078); sc.add(new THREE.HemisphereLight(0xffffff, 0x50505a, 1.6)); const dl = new THREE.DirectionalLight(0xffffff, 2.2); sc.add(dl);
  const gr = new THREE.GridHelper(40, 400, 0x333333, 0x565b62); sc.add(gr); const fl = new THREE.Mesh(new THREE.PlaneGeometry(40, 40), new THREE.MeshBasicMaterial({ color: 0x5d626a })); fl.rotation.x = -Math.PI / 2; fl.position.y = -0.003; sc.add(fl);
  for (const s of [1, -1]) { if (o.wall !== s) continue; const wl = new THREE.Mesh(new THREE.PlaneGeometry(40, 2.6), new THREE.MeshBasicMaterial({ color: 0x59534c })); wl.rotation.y = -s * Math.PI / 2; wl.position.set(s * 0.8, 1.3, 0); sc.add(wl); }
  if (o.door) for (const s of [1, -1]) { const wl = new THREE.Mesh(new THREE.BoxGeometry(0.6, 2.6, 0.02), new THREE.MeshBasicMaterial({ color: 0x59534c })); wl.position.set(s * 0.85, 1.3, 0.11); sc.add(wl); }
  const cam = new THREE.PerspectiveCamera(20, w / h, 0.1, 60), [c, x] = sheet(list.length, w, h, o.cols || 8); let m = null, last = null, lt = 0;
  list.forEach((f, i) => {
    const key = f.st + (f.move === false ? 0 : 1) + (f.side || 1);
    if (!m || key !== last || f.t < lt) { if (m) m.dispose(); m = buildMonster(id, kitS, { shadow: false, side: f.side || 1, onEvent() {} }); sc.add(m.group); m.setState(f.st, 0); lt = 0; last = key; }
    play(m, id, f.st, f.t, f.move !== false, 0, lt); lt = f.t;
    const a = (f.yaw || 0) * Math.PI / 180, e = (f.el == null ? 6 : f.el) * Math.PI / 180, d = span / 2 / Math.tan(Math.PI / 18), q = m.group.position, sy = f.cy == null ? cy : f.cy;
    const k = f.zoom || 1, fp = f.zoom ? m.facePoint() : new THREE.Vector3(q.x, sy, f.abs != null ? f.abs : q.z); cam.position.set(fp.x + Math.sin(a) * Math.cos(e) * d / k, fp.y + Math.sin(e) * d / k, fp.z + Math.cos(a) * Math.cos(e) * d / k); cam.lookAt(fp);
    dl.position.copy(cam.position).add(new THREE.Vector3(2, 5, 1)); dl.target.position.copy(fp); dl.target.updateMatrixWorld();
    R.render(sc, cam); const X = (i % (o.cols || 8)) * w, Y = Math.floor(i / (o.cols || 8)) * (h + 12); x.drawImage(R.domElement, X, Y); x.fillText(`${f.st} t${f.t.toFixed(2)} y${f.yaw || 0}`, X + 2, Y + h + 9);
  });
  if (m) m.dispose(); return c.toDataURL(o.png ? 'image/png' : 'image/jpeg', 0.82);
};
let pipe = null, kit = null; const gl = document.getElementById('gl');
B.scena = (id, list, o = {}) => {
  if (!pipe) { pipe = createPipeline(gl); kit = { M: pipe.world.M, T: pipe.world.T, noND: pipe.world.noND, mats: pipe.world.mats }; pipe.world.setDoorOpen(true); }
  const w = Math.round(360 * (o.scale || 0.5)), h = Math.round(640 * (o.scale || 0.5)), [c, x] = sheet(list.length, w, h, o.cols || 8); let m = null, last = null, lt = 0;
  list.forEach((f, i) => {
    const st = f.st, meta = MONSTERS[id], lo = LOCO[st] && f.move !== false; let z = st === 'peek' || meta.posto === 'porta' ? -L - 0.12 : -L + 0.75, camZ = (f.cam || (/^lunge/.test(st) ? 'vicino' : 'porta')) === 'vicino' ? z + 1.25 : z + 2.7;
    if (lo) { z = LOCO[st] > 0 ? -L + 0.1 : -L + 2.4; camZ = 0; } if (f.cam === 'corridoio') camZ = 0; if (f.camZ != null) camZ = f.camZ; if (f.z != null) z = f.z;
    const key = st + (f.side || 1) + z;
    if (!m || key !== last || f.t < lt) { if (m) m.dispose(); m = buildMonster(id, kit, { side: f.side || 1 }); pipe.world.scene.add(m.group); pipe.setStyle(8, { figure2: false, camZ }); for (const k in pipe.world.lods) pipe.world.lods[k].fig.visible = false; pipe.world.setTex('px'); m.setState(st, 0); lt = 0; last = key; }
    else pipe.setStyle(8, { figure2: false, camZ });
    for (const k in pipe.world.lods) pipe.world.lods[k].fig.visible = false;
    play(m, id, st, f.t, lo, z, lt); lt = f.t; const a = idle(f.t); a.flick = Math.max(a.flick, 0.9); pipe.render(a, f.t);
    const X = (i % (o.cols || 8)) * w, Y = Math.floor(i / (o.cols || 8)) * (h + 12); x.filter = `brightness(${o.gain || 1})`; x.drawImage(gl, X, Y, w, h); x.filter = 'none'; x.fillText(`${st} ${f.t.toFixed(2)}${f.side ? ' s' + f.side : ''}`, X + 2, Y + h + 9);
  });
  if (m) m.dispose(); return c.toDataURL(o.png ? 'image/png' : 'image/jpeg', 0.82);
};
B.misura = (id, solo) => {
  const out = {}, M0 = MONSTERS[id];
  for (const st of solo ? M0.stati.filter((x) => solo.test(x)) : M0.stati) {
    const ev = {}, m = buildMonster(id, kitS, { shadow: false, onEvent: (n) => { ev[n] = (ev[n] || 0) + 1; } }); out.tri = m.triangles(); m.setState(st, 0);
    const T = LOCO[st] ? 3 * M0.durations[st] : M0.durations[st], anchor = {}; let slide = 0, who = '', pen = 0, worst = 0, ms = 0, n = 0, bad = false;
    for (let t = 0; t < T; t += 1 / 60) {
      m.group.position.z = speed(id, st) * t; const a = performance.now(); m.update({ time: t }); ms += performance.now() - a; n++;
      for (const p of m.contacts()) { const A = anchor[p.name]; if (!p.planted || t < 0.45) { anchor[p.name] = null; continue; } if (!A) { anchor[p.name] = p.p.slice(); continue; } const d = Math.hypot(p.p[0] - A[0], p.p[1] - A[1], p.p[2] - A[2]); if (d > slide) { slide = d; who = p.name + '@' + t.toFixed(2); } }
      const P = m.rig.pos; for (let i = 0; i < P.length; i += 97 * 3) if (!(Math.abs(P[i]) < 50)) bad = true;
    }
    out[st] = `slide ${(slide * 100).toFixed(1)}cm ${who} ${(ms / n).toFixed(1)}ms ${JSON.stringify(ev)}${bad ? ' NaN!' : ''}`; m.dispose();
  }
  return out;
};
window.banco = B;
B.ossa = (id, st, ts, side = 1) => { const m = buildMonster(id, kitS, { shadow: false, side }), o = []; m.setState(st, 0); for (const t of ts) { play(m, id, st, t, true, 0, 0); o.push([t, m.rig.bodies[0].Pw[0].toArray().map((v) => +v.toFixed(2)), m.rig.bodies[0].Pw[5].toArray().map((v) => +v.toFixed(2)), m.contacts().map((c) => c.name + (c.planted ? '*' : '') + c.p.map((v) => v.toFixed(2)).join(','))]); } m.dispose(); return o; };
