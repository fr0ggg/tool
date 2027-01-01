import { dip } from './side.js';
// Spaventi: sei coreografie diverse (piu' quella del corridoio e il falso spavento), ognuna con
// attesa in silenzio -> colpo -> tenuta -> dopo (camera buttata indietro, torcia che salta, respiro).
// Qui non si disegna niente: si decide dove sta il mostro, in che stato e' e come si muove la camera (oggetto mod).
// Niente lampi ripetuti: un solo lampo al colpo; i "buio/luce" sono al massimo 3 in due secondi.
export const HIT = { rush: 1.4, behind: 1.85, blink: 2.95, drop: 1.5, sprint: 2.9, grab: 1.75, corridor: 0.85 };
const LEAD = { rush: 0.35, still: 0.75, crawl: 0.55, top: 0.45 };
const sm = (p) => { p = Math.max(0, Math.min(1, p)); return p * p * (3 - 2 * p); };

export function createScares({ THREE, creatures, K, mod, cam }) {
  const { L, DXm, DEEP } = K;
  let kind = '', cur = null, stName = '', fired = {}, doorI = -1, rot = 0, hitSeen = false, fake = null, fakeSt = '';
  const P = new THREE.Vector3(), V = new THREE.Vector3(), F = new THREE.Vector3();
  const once = (k, fn) => { if (!fired[k]) { fired[k] = 1; fn(); } };
  const snd = (n, o) => { if (typeof Snd !== 'undefined') Snd.play(n, o); };
  const pan = () => (doorI < 0 ? 0 : doorI ? 0.45 : -0.45);
  const has = (s) => cur.states.includes(s);
  function st(name, T, lead) { if (stName !== name) { stName = name; cur.setState(name, T - (lead || 0)); voice(name); } }
  // se il mostro non segnala da solo i suoi rumori, la voce segue lo stato
  const VOICE = { peek: 'breath', idle: 'idle', reveal: 'reveal', unfold: 'crack', lunge: 'attack', lunge2: 'attack' };
  function voice(name) { if (!cur.ev && VOICE[name] && typeof Snd !== 'undefined') Snd.monster(cur.id, VOICE[name], { pan: pan(), dist: name === 'idle' || name === 'peek' ? 4 : 1.5 }); }
  function place(x, z, r) { P.set(x, 0, z); rot = r; cur.group.position.copy(P); cur.group.rotation.y = r; }
  // bersaglio dello scatto = gli occhi di chi guarda, nello spazio del mostro
  function aim(eye) {
    V.copy(eye).sub(P); const c = Math.cos(-rot), s = Math.sin(-rot), f = cur.frame;
    const lx = V.x * c + V.z * s, lz = -V.x * s + V.z * c;
    cur.aim(lx + (f.side || 0), eye.y + f.up, lz - f.back);
    // dove guardare: la faccia (se il mostro la dichiara) oppure mezzo metro prima del bersaglio
    if (cur.face && cur.face(F)) return F;
    const tx = lx, tz = lz - f.back - 0.45, c2 = Math.cos(rot), s2 = Math.sin(rot);
    return F.set(P.x + tx * c2 + tz * s2, eye.y + f.up - 0.03, P.z - tx * s2 + tz * c2);
  }

  function begin(S, room, boss, T, keep) {
    fired = {}; stName = ''; hitSeen = false; kind = S.plan.scare; doorI = S.chosen;
    const n = Math.max(1, S.roomN), atDoor = doorI >= 0;
    if (!atDoor && kind !== 'behind') kind = 'corridor';
    let id = null;
    if (kind === 'drop') { if (creatures.has('soffitto')) id = 'soffitto'; else kind = 'rush'; }      // solo lui scende dal soffitto
    if (!id) id = (!atDoor && S.caccia.left > 0) ? creatures.chaseId(n)
      : creatures.pickId(n, { boss: !!boss, dim: room.mode === 'weak' || room.mode === 'flicker' || room.blackout || room.dark > 0.2 });
    cur = creatures.get(id, doorI === 1 ? -1 : 1, keep);
    if (kind === 'grab' && !has('peek')) kind = 'rush';
    creatures.note(id, n);
    return cur;
  }

  // t = secondi dall'inizio dello spavento, dur = durata totale (la decide js/game.js)
  function update(S, t, dur, T, dt) {
    const c = cur, hT = HIT[kind], dx = doorI >= 0 ? DXm[doorI] : 0, doorZ = -L + c.doorZ;
    let vis = true, look = 0;
    switch (kind) {
      case 'rush': {                 // sbircia dallo stipite, si mostra, ti viene addosso
        mod.dz = -0.25 * sm(t / 0.9);
        { const sd = doorI === 1 ? -1 : 1, q = has('peek') ? 1 - sm((t - 0.75) / 0.3) : 0; place(dx - sd * 0.24 * q, doorZ - 0.22 * q, 0); }      // sbircia stando dentro il vano: la testa non deve bucare il muro
        if (t < 0.95) st(has('peek') ? 'peek' : 'idle', T, 0.35); else if (t < hT) st('reveal', T); else st('lunge', T);
        break;
      }
      case 'behind': {               // dentro non c'e' niente. Poi ti volti.
        mod.dz = -0.7 * sm(t / 1.1);
        once('br', () => snd('breathClose', { delay: 1.0, vol: 0.9 }));
        mod.yaw = Math.PI * sm((t - 1.38) / 0.4);
        mod.glance = 0.75 * sm((t - 1.5) / 0.25);                      // la torcia e la lampada lo illuminano in faccia
        vis = t > 1.25;
        mod.backAng = 0.5; place(cam.bx * 0.6, cam.bz - 0.7 + 1.75, Math.PI);      // la porta da cui sei entrato ora e' socchiusa
        if (t < hT) st(has('unfold') ? 'unfold' : 'reveal', T, 0.3); else st('lunge', T);
        break;
      }
      case 'blink': {                // buio. luce: e' piu' vicino. tre volte.
        const B = [[0.9, 1.2], [1.78, 2.08], [2.65, 2.95]];
        let d = 5.2; B.forEach((b, i) => { if (t >= b[0]) d = [3.1, 1.4, 0][i]; if (t >= b[0] && t < b[1]) mod.black = 1; });
        B.forEach((b, i) => { if (t >= b[0]) once('d' + i, () => snd('powerDown', { vol: 0.7 })); if (t >= b[1]) once('u' + i, () => snd(i < 2 ? 'flicker' : 'powerUp', { vol: 0.7 })); });
        place(dx, doorZ - d, 0);
        if (t < B[1][0]) st('idle', T); else if (t < B[2][0]) st('reveal', T); else st('lunge', T, 0.1);
        break;
      }
      case 'drop': {                 // un passo dentro, niente. Viene dall'alto.
        mod.dz = -0.95 * sm(t / 1.1);
        if (t > 1.15) once('cr', () => snd('crack', { vol: 0.9 }));
        mod.pitch = 0.5 * sm((t - 1.28) / 0.24) * (1 - 0.6 * sm((t - hT - 0.5) / 0.5));
        vis = t > 1.2;
        place(cam.bx, cam.bz - 0.95 - 1.15, 0);
        if (t < hT) st(has('unfold') ? 'unfold' : 'reveal', T); else st('lunge', T);
        break;
      }
      case 'sprint': {               // in fondo, lento. Si ferma. Poi corre.
        let d;
        if (t < 1.8) { d = 6.4 - 0.55 * t; st(has('walk') ? 'walk' : 'approach', T); }
        else if (t < 2.25) { d = 6.4 - 0.55 * 1.8; st('idle', T); }
        else if (t < hT) { const p = (t - 2.25) / (hT - 2.25); d = (6.4 - 0.99) * (1 - p * p); st(has('run') ? 'run' : 'approach', T); once('run', () => [0, 0.14, 0.28, 0.42, 0.54].forEach(o => snd('stepRun', { delay: o, dist: 5 - o * 8, pan: pan() }))); }
        else { d = 0; st('lunge', T, 0.1); }
        place(dx, doorZ - d, 0);
        break;
      }
      case 'grab': {                 // entri. Qualcosa gira intorno allo stipite, a un palmo.
        mod.dz = -1.3 * sm(t / 1.0);
        vis = t > 0.7;
        place(dx, doorZ, 0);
        const sd = doorI === 1 ? -1 : 1;
        mod.yaw = -sd * 0.26 * sm((t - 1.25) / 0.3) * (1 - sm((t - hT) / 0.2));
        if (t < hT) st('peek', T, 0.55); else st(has('lunge2') ? 'lunge2' : 'lunge', T);
        break;
      }
      default: {                     // nessuna porta scelta: arriva dal corridoio
        const p = sm(t / hT);
        place(cam.bx * 0.5, cam.bz - 4.4 + 2.0 * p, 0);
        if (t < hT) st(has('run') ? 'run' : 'approach', T); else st('lunge', T);
      }
    }
    c.group.visible = vis;
    // il colpo, la tenuta, il dopo
    const face = aim(cam.eye);
    const sType = kind === 'drop' ? 'top' : kind === 'blink' || kind === 'behind' ? 'still' : c.place === 'corridoio' || c.id === 'piegato' ? 'crawl' : 'rush';
    const newAudio = typeof Snd !== 'undefined' && Snd.has('scare');
    // l'audio nuovo fa il vuoto prima del colpo: parte in anticipo cosi' il colpo cade sull'immagine
    if (newAudio && t >= hT - LEAD[sType]) once('lead', () => Snd.scare(sType, { lead: true }));
    if (t >= hT) {
      if (!hitSeen) { hitSeen = true; mod.hit = 1; if (!newAudio && typeof Snd !== 'undefined') Snd.play('boom'); }
      look = sm((t - hT) / 0.18) * 0.75;
      mod.shake = Math.exp(-(t - hT) * 4.5);
      mod.torch = c.frame.torch;
      const tb = dur - 0.8, e = sm((t - tb) / 0.32);
      if (t > tb) {
        once('af', () => snd('breath', { vol: 0.9 }));
        mod.back = 0.6 * e; mod.pitch += 0.3 * e; mod.roll = 0.13 * e * (doorI === 1 ? -1 : 1);
        mod.torch *= dip(T, 1) ? 0.2 : 1;
        look *= 1 - e;
      }
      mod.dark = sm((t - (dur - 0.3)) / 0.3);
    } else if (kind === 'sprint' || kind === 'blink') { look = 0.35; mod.torch = 1.8; }
    c.dist = c.group.position.distanceTo(cam.eye); c.pan = pan();
    c.update(T);
    mod.look = look; mod.lookAt = face;
    mod.hitDone = hitSeen;
  }

  // falso spavento oltre la porta giusta: c'e' qualcuno, buio, e' piu' vicino, buio... non c'e' piu'.
  function updateFalse(S, t, T, keep) {
    if (t < 0.05 || !fake) { fake = creatures.get(creatures.chaseId(S.roomN >> 1), 1, keep); fakeSt = ''; fired = {}; }
    const dx = DXm[S.chosen], B = [[0.8, 1.08], [1.6, 1.9]];
    let d = 3.4, vis = t < B[1][0];
    if (t >= B[0][0]) d = 1.7;
    B.forEach((b, i) => { if (t >= b[0] && t < b[1]) mod.black = 1; if (t >= b[0]) once('fd' + i, () => snd('powerDown', { vol: 0.6 })); if (t >= b[1]) once('fu' + i, () => snd(i ? 'powerUp' : 'flicker', { vol: 0.6 })); });
    const stn = t < B[0][0] ? 'idle' : (fake.states.includes('reveal') ? 'reveal' : 'idle');
    if (fakeSt !== stn) { fakeSt = stn; fake.setState(stn, T); }
    fake.group.position.set(dx, 0, -L - 0.2 - d); fake.group.rotation.y = 0; fake.group.visible = vis;
    if (vis) fake.update(T);
    mod.dz = -0.2 * sm(t / 0.7) + 0.35 * sm((t - 1.08) / 0.2) * (1 - sm((t - 1.9) / 0.4));      // un passo indietro quando riappare vicino
    return fake;
  }
  return { begin, update, updateFalse, get cur() { return cur; }, get kind() { return kind; }, hideFake() { if (fake) fake.group.visible = false; } };
}
