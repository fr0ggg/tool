// Spaventi: la messa in scena. Ogni mostro ha i suoi due scatti (lunge / lunge2, a turno); qui si decide da dove arriva,
// con quale passo, e come si muove la camera (oggetto mod). Entrata -> nota -> carica -> tempo falso -> attacco -> faccia -> uscita:
// i tempi sono quelli della libreria (c.tempi), qui ci si aggancia e basta.
// Il mostro "salta" gli ultimi metri durante l'attacco e si ferma sempre a 1,25 m dagli occhi: e' la distanza per cui gli scatti sono disegnati.
// Un solo lampo per spavento; i "buio/luce" sono al massimo 3 in due secondi.
import { dip } from './side.js';
// quando comincia lo scatto (secondi) e quanta della sua parte iniziale ("ti nota") e' gia' recitata dall'entrata (0..1)
const START = { rush: [0.55, 0.3], case: [0.6, 0], behind: [0.75, 0], backrun: [1.25, 0.8], blink: [0.75, 0], drop: [0.55, 0], sprint: [1.3, 0.8], grab: [0.6, 0.3], corridor: [0.7, 0.8] };
const LEAD = { rush: 0.35, still: 0.75, crawl: 0.55, top: 0.45 };
const MAX = 4.3, FAST = 1.3;      // durata massima di tutto lo spavento; se serve lo scatto si recita un po' piu' in fretta (mai oltre FAST)
const LOW = ['piegato', 'strascico', 'tre', 'valigia', 'compasso', 'groviglio', 'sedia'];
const sm = (p) => { p = Math.max(0, Math.min(1, p)); return p * p * (3 - 2 * p); };
const clamp01 = (p) => Math.max(0, Math.min(1, p));

export function createScares({ THREE, creatures, K, mod, cam }) {
  const { L, DXm, HH } = K, forced = new URLSearchParams(location.search);
  let FS = forced.get('scare'), FV = forced.get('var');
  let kind = '', cur = null, stName = '', fired = {}, doorI = -1, hitSeen = false, fake = null, fakeSt = '', flip = false, next = null, v = 0, hT = 2, tL = 1, lead = 0, offT = 0, dur = 4, rate = 1, tp = null, tA = 1, tB = 1, tX = 2, T0 = 0;
  const P = new THREE.Vector3(), F = new THREE.Vector3(), E = new THREE.Vector3(), used = [];
  const once = (k, fn) => { if (!fired[k]) { fired[k] = 1; fn(); } };
  const snd = (n, o) => { if (typeof Snd !== 'undefined') Snd.play(n, o); };
  const pan = () => (doorI < 0 ? 0 : doorI ? 0.45 : -0.45);
  const has = (s) => cur.states.includes(s);
  function st(name, T, ahead) { if (stName !== name) { stName = name; cur.setState(name, T - (ahead || 0)); if (/^lunge/.test(name)) T0 = T; } }

  // ---- scelta fatta all'inizio della stanza, cosi' il mostro si costruisce mentre lo schermo e' nero
  const LARGE = ['behind', 'backrun', 'corridor', 'drop'];      // usano il corridoio intero
  function prepare(S, room, def) {
    flip = !!(def && def.flip);
    const n = Math.max(1, S.roomN), boss = !!room.boss, rito = boss && room.boss.type === 'rito';
    const id = def ? creatures.pickFrom(def.mons, n, def.id) : creatures.pickId(n, { boss, dim: room.mode === 'weak' || room.mode === 'flicker' });
    const bad = room.doors ? room.doors.findIndex(d => d.creature) : -1, side = bad < 0 ? (Math.random() < 0.5 ? -1 : 1) : bad ? -1 : 1;      // sbircia dal lato opposto ai cardini
    let list = creatures.kindsOf(id); if (rito) list = list.filter(k => LARGE.includes(k)).concat('corridor');
    if (def) { const l = list.filter(k => def.kinds.includes(k)); list = l.length ? l : ['blink']; }
    if (FS && (START[FS])) list = [FS];
    list = list.slice().sort((a, b) => used.lastIndexOf(a) - used.lastIndexOf(b));      // prima quelli che non si vedono da piu' tempo
    const k = list[Math.random() < 0.7 ? 0 : Math.min(1, list.length - 1)];
    next = { id, kind: k, side, wide: LARGE.includes(k) };
    creatures.want(id, side, next.wide);
    return next;
  }

  function begin(S, room, boss, T, keep) {
    fired = {}; stName = ''; hitSeen = false; doorI = S.chosen; offT = 0;
    if (!next) prepare(S, room);
    let { id, side, wide } = next; kind = next.kind;
    if (doorI < 0 && !LARGE.includes(kind)) kind = 'corridor';
    if (doorI >= 0 && kind === 'corridor') kind = creatures.kindsOf(id).find(k => LARGE.includes(k)) || 'behind';
    if (kind === 'rush' && doorI >= 0) side = doorI ? -1 : 1;      // sbircia dalla parte del pilastro centrale, lontano dall'anta
    if (kind === 'grab' && doorI >= 0) side = doorI ? -1 : 1;
    if (!creatures.cached(id, side, wide)) {      // porte scambiate all'ultimo: dal lato dei cardini bucherebbe l'anta, quindi arriva dal fondo
      side = next.side; if (kind === 'rush' || kind === 'grab') kind = creatures.kindsOf(id).includes('sprint') ? 'sprint' : 'blink';
    }
    cur = creatures.get(id, side, keep, wide);
    v = FV ? +FV - 1 : kind === 'drop' ? (id === 'mani' ? 1 : creatures.variant(id)) : creatures.variant(id);
    tp = cur.tempi[v]; [tL, lead] = START[kind]; lead *= tp.windup;
    const need = Math.min(tp.end, tp.exit + 0.5) - lead; rate = Math.max(1, Math.min(FAST, need / (MAX - tL)));
    const at = (x) => tL + (x - lead) / rate; tB = at(tp.beat); tA = at(tp.attack); hT = at(tp.hold); tX = at(tp.exit); dur = tL + need / rate;
    S.plan.scare = kind; S.plan.scareDur = dur;
    creatures.note(id); used.push(kind); if (used.length > 12) used.shift();
    return cur;
  }

  // t = secondi dall'inizio dello spavento, T = tempo di gioco
  function update(S, t, _dur, T, dt) {
    const c = cur, dx = doorI >= 0 ? DXm[doorI] : 0, doorZ = -L + c.doorZ, fr = c.frame, g = c.gait;
    const lungeName = v && has('lunge2') ? 'lunge2' : 'lunge';
    let vis = true, look = 0, rot = 0, sx = dx, sz = doorZ;
    if (kind === 'rush' || kind === 'grab') { const p = has('peek') ? 1 - sm((t - tL) / 0.35) : 0; sz -= 0.24 * p; sx -= c.side * 0.1 * p; }      // sbircia stando dentro il vano: niente deve bucare il muro
    const wallX = c.id === 'parete' ? 0 : cam.bx * 0.85;      // chi striscia sul muro resta al muro
    const lunge = () => st(lungeName, T, lead);
    switch (kind) {
      case 'rush': {                 // sbircia dallo stipite, poi ti viene addosso
        mod.dz = -0.3 * sm(t / 0.8);
        if (t < tL) st(has('peek') ? 'peek' : 'idle', T, 0.25); else lunge();
        break;
      }
      case 'case': {                 // una valigia sulla soglia. Delle dita. Si apre.
        mod.dz = -0.35 * sm(t / 1.2); mod.pitch -= 0.2 * sm(t / 0.5) * (1 - sm((t - tB) / 0.5)); sz = -L - 0.5;
        once('br', () => snd('scratch', { vol: 0.5, pan: pan(), dist: 2 }));
        if (t < tL) st('idle', T); else lunge();
        break;
      }
      case 'behind': {               // dentro non c'e' niente. Un respiro alle spalle. Ti volti.
        mod.dz = -0.35 * sm(t / 1.1);
        once('dr', () => snd('cloth', { vol: 0.7, dist: 2 })); once('br', () => snd('breathClose', { delay: 0.12, vol: 0.9 }));
        mod.yaw = Math.PI * sm((t - 0.42) / 0.42); mod.glance = 0.9 * sm((t - 0.5) / 0.25); mod.glowFig = 0.12;
        vis = t > 0.3; rot = Math.PI; mod.backAng = 0.5; sx = wallX; sz = cam.bz + mod.dz + 2.15;
        if (t < tL) st('idle', T); else lunge();
        break;
      }
      case 'backrun': {              // passi che corrono, alle spalle: ti volti e sta arrivando
        mod.dz = -0.3 * sm(t / 1.0); rot = Math.PI; sx = wallX; vis = t > 0.25;
        mod.yaw = Math.PI * sm((t - 0.35) / 0.38); mod.glance = 0.9 * sm((t - 0.42) / 0.25); mod.glowFig = 0.12; mod.backAng = 1.25;
        for (let i = 0; i < 3; i++) once('p' + i, () => { if (typeof Snd !== 'undefined') Snd.monster(c.id, 'step', { delay: i * 0.2, dist: 6 - i * 0.8 }); });
        sz = cam.bz + mod.dz + 2.1 + Math.max(0, tL - t) * g.runSpeed;
        if (t < tL) st('run', T); else lunge();
        break;
      }
      case 'blink': {                // buio. luce: e' piu' vicino. tre volte.
        const B = [[0.45, 0.7], [Math.max(1.15, tB - 0.25), Math.max(1.4, tB)], [tA - 0.06, Math.max(tA + 0.1, hT - 0.05)]];
        let d = 4.4; B.forEach((b, i) => { if (t >= b[0]) d = [2.4, 0.9, 0][i]; if (t >= b[0] && t < b[1]) mod.black = 1; });
        B.forEach((b, i) => { if (t >= b[0]) once('d' + i, () => snd('powerDown', { vol: 0.7 })); if (t >= b[1]) once('u' + i, () => snd(i < 2 ? 'flicker' : 'powerUp', { vol: 0.7 })); });
        sz = doorZ - d; mod.glowFig = 0.25; mod.dz = -0.25 * sm(t / 1.5);
        if (t < tL) st('idle', T); else lunge();
        break;
      }
      case 'drop': {                 // ti sporgi: niente. Viene dall'alto, da questa parte della porta.
        mod.dz = 0.45 * sm(t / 0.5); mod.glowFig = 0.25;
        once('c1', () => { snd('mHand', { vol: 0.7, dist: 2 }); snd('mHand', { delay: 0.25, vol: 0.9, dist: 1.4 }); }); if (t > 0.45) once('cr', () => snd('crack', { vol: 0.9 }));
        mod.pitch = 0.42 * sm((t - 0.35) / 0.3) * (1 - sm((t - tA) / 0.3));
        vis = t > 0.25; sx = cam.bx; sz = cam.bz + mod.dz - 1.45;
        if (t < tL) st('idle', T); else lunge();
        break;
      }
      case 'sprint': {               // in fondo, lento, col suo passo. Si ferma. Poi corre.
        const t1 = 0.45, t2 = 0.62, run = (tL - t2) * g.runSpeed;
        let d = 0.35 + run; if (t < t1) { d += (t1 - t) * g.speed; st('walk', T); } else if (t < t2) st(has('reveal') ? 'reveal' : 'idle', T, 0.5); else if (t < tL) { d = 0.35 + (tL - t) * g.runSpeed; st('run', T); } else { d = 0.35; lunge(); }
        sz = doorZ - d; mod.glowFig = 0.3 * (1 - sm((t - tL) / 0.6)); mod.dz = -0.25 * sm(t / 1.5);
        break;
      }
      case 'grab': {                 // entri. Qualcosa gira intorno allo stipite, a un palmo.
        mod.dz = -0.6 * sm(t / 0.7); vis = t > 0.2;
        once('c1', () => snd('cloth', { vol: 0.7, pan: pan(), dist: 1.2 }));
        mod.yaw = -c.side * 0.16 * sm((t - 0.3) / 0.35) * (1 - sm((t - tB) / 0.4));
        if (t < tL) st('peek', T, 0.1); else lunge();
        break;
      }
      default: {                     // nessuna porta scelta: la luce cala un attimo ed e' davanti a te
        if (t < 0.32) mod.black = 1; once('d0', () => snd('powerDown', { vol: 0.8 }));
        sx = 0; sz = cam.bz - 2.3 - Math.max(0, tL - t) * g.speed; mod.glowFig = 0.15;
        if (t < tL) st('walk', T); else lunge();
      }
    }
    // la carica: trattieni il fiato, la luce si stringe su di lui; sul tempo falso sembra che non succeda piu' niente
    if (t > tL && t < hT) { const w = sm((t - tL) / 0.5), b = sm((t - tB) / 0.25) * (1 - sm((t - tA) / 0.1)); mod.dz += 0.14 * w * (1 - sm((t - tA) / 0.2)); mod.lamp = Math.min(mod.lamp, 1 - 0.35 * w - 0.2 * b); mod.shake = Math.max(mod.shake, 0.05 * w); if (t > tB) once('bt', () => snd('heart', { vol: 1 })); }
    // l'ultimo salto: dal punto di partenza al punto in cui la faccia arriva a un palmo
    const q = sm((t - tA) / Math.max(0.12, hT - tA)), ez = cam.bz + mod.dz, sgn = rot ? 1 : -1, back = 1.25 + fr.back;
    const fx = cam.bx, fz = ez + sgn * back;
    P.set(sx + (fx - sx) * q, 0, sz + (fz - sz) * q);
    c.group.position.copy(P); c.group.rotation.set(0, rot, flip ? Math.PI : 0, 'YXZ'); c.group.visible = vis;
    if (flip) { c.group.position.y = HH; c.aim(-fr.side, HH - 1.5 - fr.up, 1.25); } else c.aim(fr.side, 1.5 + fr.up, 1.25);      // gli occhi di chi guarda nel punto d'arrivo
    c.dist = Math.max(0.5, Math.abs(P.z - ez)); c.pan = pan(); c.rate = rate;
    c.update(t >= tL && /^lunge/.test(stName) ? T0 + (T - T0) * rate : T);
    c.face(F); if (fr.aim && t > tA) F.set(fx - sgn * fr.aim[0], 1.5 + fr.aim[1], fz - sgn * 1.0); mod.glowFig += 0.62 * sm((t - tA) / 0.35) * (1 - 0.5 * sm((t - tX) / 0.4));
    // suono di spavento: l'audio fa il vuoto prima del colpo, quindi parte in anticipo
    const sType = kind === 'drop' ? 'top' : kind === 'blink' || kind === 'behind' ? 'still' : LOW.includes(c.id) ? 'crawl' : 'rush';
    if (t >= hT - LEAD[sType]) once('lead', () => { if (typeof Snd !== 'undefined') Snd.scare(sType, { lead: true, mon: c.id, st: v ? 'lunge2' : 'lunge' }); });
    // se per mezzo secondo non si vede niente, qualcosa si deve sentire
    const seenNow = vis && !mod.black && K.inView(F);
    offT = seenNow ? 0 : offT + dt;
    if (offT > 0.45 && t < hT - 0.55) { offT = -0.35; if (typeof Snd !== 'undefined') Snd.monster(c.id, LOW.includes(c.id) ? 'drag' : 'hand', { vol: 0.85, pan: pan(), dist: 1.6, rate: 0.9 }); }
    look = 0.3 * sm((t - tL) / 0.5); if (LOW.includes(c.id) && kind !== 'case') look = Math.max(look, 0.6 * sm((t - 0.5) / 0.5));
    if (rot) look = Math.max(look, (c.id === 'parete' ? 0.8 : 0.45) * sm((t - 0.75) / 0.3));
    if (t > tA) look = Math.max(look, 0.3 + 0.6 * sm((t - tA) / Math.max(0.15, hT - tA)));
    if (t >= hT) {
      if (!hitSeen) { hitSeen = true; mod.hit = 1; }
      mod.shake = Math.exp(-(t - hT) * 4.5);
      const tb = dur - 0.62, e = sm((t - tb) / 0.32);
      mod.torch = fr.torch * (1 - 0.25 * sm((t - tX) / 0.3));
      if (t > tb) {                  // la camera cade indietro, la torcia salta, buio
        once('af', () => snd('breath', { vol: 0.9 }));
        mod.back = 0.6 * e; mod.pitch += 0.3 * e; mod.roll = 0.13 * e * (doorI === 1 ? -1 : 1);
        mod.torch *= dip(T, 1) ? 0.2 : 1;
        look *= 1 - e;
      }
      mod.dark = sm((t - (dur - 0.3)) / 0.3);
    } else if (kind === 'sprint' || kind === 'blink') mod.torch = 1.8;
    mod.look = look; mod.lookAt = E.copy(F);
    mod.hitDone = hitSeen;
  }

  // falso spavento oltre la porta giusta: c'e' qualcuno, buio, e' piu' vicino, buio... non c'e' piu'.
  function updateFalse(S, t, T, keep) {
    if (t < 0.05 || !fake) { fake = creatures.get(next && next.fakeId || creatures.walkerId(S.roomN), 1, keep); creatures.note(fake.id); fakeSt = ''; fired = {}; }
    const dx = DXm[S.chosen], B = [[0.8, 1.08], [1.6, 1.9]];
    let d = 3.4; const vis = t < B[1][0];
    if (t >= B[0][0]) d = 1.5;
    B.forEach((b, i) => { if (t >= b[0] && t < b[1]) mod.black = 1; if (t >= b[0]) once('fd' + i, () => snd('powerDown', { vol: 0.6 })); if (t >= b[1]) once('fu' + i, () => snd(i ? 'powerUp' : 'flicker', { vol: 0.6 })); });
    const stn = t < B[0][0] ? 'idle' : 'reveal';
    if (fakeSt !== stn) { fakeSt = stn; fake.setState(stn, T); }
    fake.group.position.set(dx, flip ? HH : 0, -L - 0.2 - d); fake.group.rotation.set(0, 0, flip ? Math.PI : 0); fake.group.visible = vis; mod.glowFig = 0.25;
    if (vis) { fake.dist = d + 2; fake.update(T); }
    mod.dz = -0.2 * sm(t / 0.7) + 0.35 * sm((t - 1.08) / 0.2) * (1 - sm((t - 1.9) / 0.4));      // un passo indietro quando riappare vicino
    return fake;
  }
  return { force(k, n) { FS = k; FV = n; }, prepare, begin, update, updateFalse, get cur() { return cur; }, get kind() { return kind; }, get next() { return next; }, get info() { return { kind, v: v + 1, tL, tB, tA, hT, tX, dur, rate, id: cur && cur.id }; }, hideFake() { if (fake) fake.group.visible = false; } };
}
