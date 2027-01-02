import { dip, SIDE, BACKDOOR_Z } from './side.js';
// Atmosfera: cose rare e diverse, una sola alla volta, e molte stanze del tutto ferme.
// Ogni evento dura pochi secondi, succede solo mentre si sceglie la porta e non cambia le regole del gioco.
// In piu', sempre: pulviscolo nel fascio della torcia, falene intorno alla lampada (alcune stanze), macchie che crescono con la profondita'.
const sm = (p) => { p = Math.max(0, Math.min(1, p)); return p * p * (3 - 2 * p); };
const bump = (t, a, b, e) => sm((t - a) / e) * (1 - sm((t - b) / e));
const hash = (n) => { const s = Math.sin(n * 91.7 + 13.1) * 43758.5453; return s - Math.floor(s); };
export const EVENTS = {
  lampDie: 4.2, lightsToward: 3.6, handleTry: 2.2, doorBehind: 2.9, crossing: 3.9, underDoor: 2.4,
  pictureFall: 2.0, tile: 3.0, draught: 3.4, mist: 3.2, thunder: 2.2
};

export function createAtmo({ THREE, M, box, plane, K, mod, creatures, noND }) {
  const { HW, HH, L, DXm } = K;
  const forced = new URLSearchParams(location.search).get('atmo') || '';
  let A = null, ev = null, bag = [], lastRoom = null, walker = null, still = 0;
  // una macchia morbida (fiato): alfa radiale con un po' di grana
  const cv = document.createElement('canvas'); cv.width = cv.height = 64;
  { const c = cv.getContext('2d'), gr = c.createRadialGradient(32, 32, 2, 32, 32, 31); gr.addColorStop(0, 'rgba(255,255,255,0.55)'); gr.addColorStop(0.5, 'rgba(255,255,255,0.2)'); gr.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = gr; c.fillRect(0, 0, 64, 64); }
  const softTex = new THREE.CanvasTexture(cv);
  const snd = (n, o) => { if (typeof Snd !== 'undefined') Snd.play(n, o); };
  const once = (k, at, fn) => { if (ev.t >= at && !ev.f[k]) { ev.f[k] = 1; fn(); } };

  // oggetti dell'atmosfera, ricostruiti insieme al tratto di corridoio
  function build(g, th, mCeil, camera) {
    const a = { th };
    a.gap = plane(g, 0.6, 0.6, 0.45, HH - 0.004, -4.4, M('white', [0, 0, 0], { fog: 0 })); a.gap.rotation.x = Math.PI / 2;
    a.tile = plane(g, 0.62, 0.62, 0.45, HH - 0.012, -4.4, mCeil); a.tile.rotation.x = Math.PI / 2;
    const pm = () => M('white', [0.85, 0.8, 0.68], { transparent: true, opacity: 0.5, fog: 0.4 });
    a.motes = []; for (let i = 0; i < 14; i++) { const q = plane(g, 0.008, 0.008, 0, 1, 0, pm()); noND.push(q); a.motes.push(q); }
    a.dust = []; for (let i = 0; i < 8; i++) { const q = plane(g, 0.014, 0.014, 0, 1, 0, pm()); q.visible = false; noND.push(q); a.dust.push(q); }
    a.moths = []; for (let i = 0; i < 2; i++) { const q = plane(g, 0.013, 0.011, 0, 2, -3.4, M('white', [0.5, 0.46, 0.38], { transparent: true, opacity: 0.8, emissive: [0.35, 0.32, 0.24], fog: 0.3 })); noND.push(q); a.moths.push(q); }
    a.stains = [];
    for (let i = 0; i < 8; i++) {
      const onFloor = i % 3 === 0, sd = i % 2 ? 1 : -1, z = -2.3 - hash(i * 3.1) * (onFloor ? 3.1 : 2.0);      // mai accanto alla camera: voltandosi si vedrebbero i pixel
      const q = plane(g, 0.7 + hash(i) * 0.6, 0.6 + hash(i + 9) * 0.7, onFloor ? sd * hash(i + 4) * 0.8 : sd * (HW - 0.006), onFloor ? 0.006 : 0.5 + hash(i + 2) * 1.6, z,
        M(K.stain, [0.3, 0.26, 0.2], { transparent: true, opacity: 0.3, fog: 1 }), onFloor);
      if (!onFloor) q.rotation.y = -sd * Math.PI / 2;
      q.visible = false; q.renderOrder = 1; noND.push(q); a.stains.push(q);
    }
    a.mist = plane(camera, 0.5, 0.36, 0, -0.13, -0.5, M(softTex, [0, 0, 0], { transparent: true, opacity: 0, emissive: [0.5, 0.55, 0.6], fog: 0 })); a.mist.visible = false; noND.push(a.mist);
    a.tile.visible = a.gap.visible = false;
    A = a; return a;
  }
  function dispose(camera) { if (A && A.mist) { camera.remove(A.mist); A.mist.geometry.dispose(); A.mist.material.dispose(); } A = null; }

  function eligible(name, seg, room) {
    if (name === 'pictureFall') return !!seg.painting && !seg.pictureDown;
    if (name === 'thunder') return seg.themeIdx % 4 === 0 || seg.themeIdx % 4 === 2;
    if (name === 'crossing') return creatures.hasMonsters && room.n >= 5;
    if (name === 'mist') return room.n >= 3;
    return true;
  }
  function schedule(S, room, seg) {
    ev = null; still = 0;
    if (room.boss) return;
    if (EVENTS[forced]) { ev = { name: forced, at: 0.8, t: -1, f: {}, door: room.doors[0].creature ? 0 : 1, r: Math.random() }; return; }
    const tension = Math.min(1, room.n / 40 + (3 - S.lives) * 0.12 + (S.caccia.left > 0 ? 0.3 : 0));
    if (Math.random() < 0.55 - 0.25 * tension) { still = 1; return; }                 // stanza ferma
    if (!bag.length) { bag = Object.keys(EVENTS); for (let i = bag.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); const t = bag[i]; bag[i] = bag[j]; bag[j] = t; } }
    const k = bag.findIndex(n => eligible(n, seg, room)); if (k < 0) return;
    const name = bag.splice(k, 1)[0];
    ev = { name, at: 1.0 + Math.random() * 2.2, t: -1, f: {}, door: room.doors[0].creature ? 0 : 1, r: Math.random() };
  }

  function ambient(S, room, seg, T, dt, cx, cz) {
    const a = A, n = room.n;
    a.motes.forEach((q, i) => {
      const sp = 0.03 + (i % 5) * 0.012, ph = i * 2.39;
      const zz = ((i * 0.37 + T * sp * 0.4) % 1) * 3.2;
      q.position.set(cx + Math.sin(ph) * 0.9 + Math.sin(T * 0.21 + ph) * 0.15 + (ev && ev.name === 'draught' && ev.t > 0 ? Math.sin(ev.t * 2) * 0.5 : 0), 0.7 + ((i * 0.61 + T * sp) % 1) * 1.4, cz - 0.7 - zz);
      q.material.uniforms.uOpacity.value = (0.18 + 0.22 * Math.min(1, n / 30)) * (0.5 + 0.5 * Math.sin(T * 0.7 + ph));
    });
    const moths = hash(n * 1.7) < 0.28;
    a.moths.forEach((q, i) => {
      q.visible = moths;
      const w = 3.1 + i * 0.9, ph = i * 1.9;
      if (moths) q.position.set(Math.cos(T * w + ph) * (0.16 + 0.05 * i), HH - 0.2 - 0.07 * i + Math.sin(T * w * 1.7 + ph) * 0.05, -3.4 + Math.sin(T * w + ph) * 0.14);
    });
    const ns = Math.min(a.stains.length, Math.floor(n / 5));
    a.stains.forEach((q, i) => { q.visible = ((i * 5 + Math.floor(n / 3)) % a.stains.length) < ns; });
    if (seg.painting && !seg.pictureDown) seg.painting.rotation.x = n > 14 ? 0.1 : 0;
  }

  // st = stato del gioco, cx/cz = camera base
  function update(S, room, seg, st, T, dt, cx, cz, keep) {
    if (!A) return;
    if (room !== lastRoom) {
      lastRoom = room; ev = null;
      if (seg.painting && seg.pictureDown) { seg.painting.position.y = 1.55; seg.painting.rotation.set(0, -Math.PI / 2, 0); seg.pictureDown = false; }
      A.tile.position.x = 0.45; A.tile.rotation.y = 0; A.tile.visible = A.gap.visible = false;
      room.atmoPending = true;
    }
    if (room.atmoPending) {      // si decide subito: se serve qualcuno, si costruisce mentre e' buio
      room.atmoPending = false; schedule(S, room, seg);
      if (ev && creatures.hasMonsters && (ev.name === 'crossing' || (ev.name === 'doorBehind' && room.n >= 6 && (ev.r * 10) % 1 < 0.6))) { ev.who = creatures.walkerId(room.n); ev.run = (ev.r * 7) % 1 < 0.4; creatures.want(ev.who, 1, false); }
    }
    ambient(S, room, seg, T, dt, cx, cz);
    const doors = seg.doors;
    doors.forEach(d => { d.atmoLev = 0; d.atmoJolt = 0; d.atmoSh = null; });
    A.mist.visible = false; A.dust.forEach(q => { q.visible = false; });
    if (!(ev && (ev.name === 'crossing' || ev.name === 'doorBehind') && ev.t >= 0)) walker = null;      // ha finito: da qui lo stesso mostro puo' servire ad altri
    if (!ev || st !== 'room') { if (ev && ev.t >= 0) ev = null; return; }
    if (ev.t < 0) { if (room.t < ev.at) return; ev.t = 0; } else ev.t += dt;
    const t = ev.t, dur = ev.dur || EVENTS[ev.name];
    if (t > dur) { ev = null; return; }
    switch (ev.name) {
      case 'lampDie': {              // la lampada muore, resta il buio, poi riparte a fatica
        once('a', 0, () => snd('flicker'));
        const fl = dip(T, 1) ? 0.25 : 1;
        if (t < 0.9) mod.lamp = fl; else if (t < 2.9) { mod.lamp = 0.02; once('b', 0.9, () => snd('powerDown')); }
        else if (t < 3.7) { mod.lamp = fl * 0.7; once('c', 2.9, () => snd('buzz', { vol: 0.5 })); } else once('d', 3.7, () => snd('powerUp', { vol: 0.6 }));
        break;
      }
      case 'lightsToward': {         // si spengono una alla volta, venendo verso di te
        once('a', 0, () => snd('switch', { pan: -0.5, dist: 5 })); once('b', 0.55, () => snd('switch', { pan: 0.5, dist: 5 })); once('c', 1.1, () => snd('switch', { dist: 2 }));
        if (t < 2.9) { mod.sc[0] = 0; if (t > 0.55) mod.sc[1] = 0; if (t > 1.1) mod.lamp = 0.02; } else once('d', 2.9, () => snd('powerUp'));
        break;
      }
      case 'handleTry': {            // una maniglia si muove da sola
        const d = doors[ev.door], j = bump(t, 0.1, 0.32, 0.1) + bump(t, 0.55, 0.77, 0.1) + bump(t, 1.2, 1.7, 0.12);
        d.atmoLev = j; d.atmoJolt = 0.012 * bump(t, 1.3, 1.6, 0.08) * Math.sin(t * 60);
        const pan = ev.door ? 0.6 : -0.6;
        once('a', 0.1, () => snd('handle', { pan, dist: 4 })); once('b', 0.55, () => snd('handle', { pan, dist: 4 })); once('c', 1.2, () => snd('doorShake', { pan, dist: 4 }));
        break;
      }
      case 'doorBehind': {           // un cigolio alle spalle: ti volti e la porta da cui sei entrato si sta chiudendo
        once('a', 0.02, () => snd('doorCreak', { vol: 0.9, dist: 4 })); once('b', 1.52, () => snd('doorSlam', { vol: 0.8, dist: 4 }));
        const sd = ev.r < 0.5 ? 1 : -1, g = bump(t, 0.22, 2.2, 0.42), c = Math.max(0, (t - 0.25) / 1.27);
        mod.backAng = t < 1.52 ? 0.02 + 1.15 * (1 - c * c) : 0.02 + 0.035 * Math.exp(-(t - 1.52) * 9) * Math.abs(Math.sin((t - 1.52) * 26));
        mod.yaw += sd * Math.PI * 0.985 * g; mod.pitch += 0.03 * g; mod.torch = 1 + 0.9 * g;
        if (t > 1.52) mod.shake = Math.max(mod.shake, 0.3 * Math.exp(-(t - 1.52) * 7));
        // piu' avanti, nello spiraglio c'e' qualcuno
        if (ev.who) {
          if (!ev.f.w) { ev.f.w = 1; walker = creatures.get(ev.who, 1, keep); creatures.note(ev.who); walker.setState('idle', T); }
          walker.group.visible = t > 0.3 && t < 1.53; walker.group.position.set(-0.16, 0, BACKDOOR_Z + 1.05); walker.group.rotation.y = Math.PI;
          if (walker.group.visible) { walker.dist = 5; walker.update(T); }
        }
        break;
      }
      case 'crossing': {             // la luce cala: qualcosa esce da una tenda laterale ed entra nell'altra
        if (!ev.f.w) { ev.f.w = 1; walker = creatures.get(ev.who, 1, keep); creatures.note(ev.who); ev.v = ev.run ? walker.gait.runSpeed * 0.9 : walker.gait.speed * 1.7; ev.dur = 1.0 + 3.9 / ev.v; walker.setState(ev.run ? 'run' : 'walk', T); snd('powerDown', { vol: 0.5 }); }
        const end = ev.dur - 0.4, k = bump(t, 0.0, end, 0.3), dir = ev.r < 0.5 ? 1 : -1, x = dir * (-1.95 + ev.v * (t - 0.4));      // col suo passo
        mod.lamp = 1 - 0.62 * k; mod.torch = 1 - 0.25 * k; mod.glowFig = 0.35 * k;
        mod.yaw += -x * 0.075 * k;                                  // lo segui con gli occhi
        once('c1', 0.4 + 0.25 / ev.v, () => snd('cloth', { pan: -dir * 0.8, dist: 4 })); once('c2', 0.4 + 2.75 / ev.v, () => snd('cloth', { pan: dir * 0.8, dist: 4 }));
        walker.group.visible = Math.abs(x) < 1.97;
        walker.group.position.set(x, 0, -SIDE.mid); walker.group.rotation.y = dir * Math.PI / 2;
        mod.cross = { x, dir };
        if (walker.group.visible) { walker.dist = 4.2; walker.pan = Math.max(-0.8, Math.min(0.8, x * 0.5)); walker.update(T); }
        once('z', end, () => snd('powerUp', { vol: 0.5 }));
        break;
      }
      case 'underDoor': {            // un'ombra passa sotto la porta sbagliata
        doors[ev.door].atmoSh = { x: -0.27 + 0.54 * sm((t - 0.3) / 1.8), a: bump(t, 0.1, 2.2, 0.25) };
        once('a', 0.3, () => snd('drag', { pan: ev.door ? 0.6 : -0.6, dist: 5, vol: 0.6 }));
        break;
      }
      case 'pictureFall': {          // il quadro cade
        mod.yaw -= 0.62 * bump(t, 0.25, 1.65, 0.3);      // il quadro e' sulla parete di destra: ti giri a guardare
        const q = seg.painting, tf = Math.max(0, t - 0.5), y = Math.max(0.36, 1.55 - 4.9 * tf * tf);
        q.position.y = y; q.rotation.x = Math.min(0.35, tf * 0.9) * (y > 0.36 ? 1 : 0.6);
        if (y <= 0.36) { seg.pictureDown = true; once('a', 0, () => snd('crack', { pan: 0.7, dist: 3 })); mod.shake = Math.max(mod.shake, 0.12 * Math.exp(-(tf - 0.49) * 8)); }
        break;
      }
      case 'tile': {                 // un pannello del soffitto si sposta, cade polvere
        const e = sm((t - 0.4) / 1.4); A.tile.visible = A.gap.visible = true;
        A.tile.position.x = 0.45 + 0.3 * e; A.tile.rotation.y = 0.05 * e;
        once('a', 0.4, () => snd('drag', { pan: 0.3, dist: 2.5 }));
        A.dust.forEach((q, i) => { const tt = t - 0.5 - i * 0.16; q.visible = tt > 0 && tt < 1.3; if (q.visible) { q.position.set(0.2 + hash(i) * 0.3, HH - 0.03 - tt * tt * 1.5, -4.4 + (hash(i + 5) - 0.5) * 0.5); q.material.uniforms.uOpacity.value = 0.7 * (1 - tt / 1.3); } });
        mod.pitch += 0.13 * bump(t, 0.5, 2.4, 0.4);
        break;
      }
      case 'draught': {              // uno spiffero: le candele si piegano, la lampada esita
        once('a', 0, () => snd('wind', { vol: 0.8 }));
        const k = bump(t, 0.2, 2.8, 0.5);
        mod.wind = k;
        seg.candles.forEach((c, n) => { c.rotation.z = 0.7 * k * (0.7 + 0.3 * Math.sin(T * 13 + n)); c.scale.y *= 1 - 0.55 * k; });
        seg.charms.forEach((c, n) => { c.rotation.z += 0.3 * k * Math.sin(T * 3 + n); });
        mod.lamp = 1 - 0.55 * k * (0.5 + 0.5 * Math.sin(T * 9));
        break;
      }
      case 'mist': {                 // il fiato si vede
        const c = (t % 1.05) / 1.05, a = Math.sin(Math.min(1, c * 1.6) * Math.PI) * 0.55;
        A.mist.visible = true; A.mist.material.uniforms.uOpacity.value = a;
        A.mist.position.set(0, -0.14 + c * 0.05, -0.45 - c * 0.25); A.mist.scale.setScalar(0.7 + c * 0.9);
        once('a', 0, () => snd('breath', { vol: 0.7 })); once('b', 1.05, () => snd('breath', { vol: 0.6 })); once('c', 2.1, () => snd('breath', { vol: 0.5 }));
        break;
      }
      case 'thunder': {              // un lampo da fuori (due soli bagliori), il tuono arriva dopo
        mod.amb = 0.5 * bump(t, 0.0, 0.09, 0.03) + 0.32 * bump(t, 0.45, 0.6, 0.05);
        once('a', 0.9, () => snd('thunder', { vol: 0.8 }));
        break;
      }
    }
  }
  function idle(seg) { ev = null; walker = null; lastRoom = null; if (A) { A.mist.visible = false; A.tile.visible = A.gap.visible = false; } seg.doors.forEach(d => { d.atmoLev = 0; d.atmoJolt = 0; d.atmoSh = null; }); }      // negli scenari e durante un evento raro qui non succede niente
  return { build, dispose, update, idle, get event() { return ev && ev.t >= 0 ? ev.name : ''; }, get still() { return still; }, get walkerOn() { return !!walker && walker.group.visible; } };
}
