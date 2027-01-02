'use strict';
// CORRIDOIO 404 - logica di gioco: due porte, due pulsanti, quasi zero testo.

// ---------- utilita' ----------
function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function rnd(a, b) { return b === undefined ? Math.random() * a : a + Math.random() * (b - a); }
function rint(n) { return Math.floor(Math.random() * n); }
function pick(a) { return a[rint(a.length)]; }
function shuffle(a) { for (let i = a.length - 1; i > 0; i--) { const j = rint(i + 1); const t = a[i]; a[i] = a[j]; a[j] = t; } return a; }

const Q = new URLSearchParams(location.search);
const OPT = {
  speed: clamp(parseFloat(Q.get('speed')) || 1, 0.1, 40),
  demo: Q.get('demo') === '1',
  autoplay: Q.get('autoplay') === '1',
  skill: Q.has('skill') ? clamp(parseFloat(Q.get('skill')) || 0, 0, 1) : 0.8,
  startRoom: Math.max(1, parseInt(Q.get('room'), 10) || 1),
  ws: Q.get('ws') || CONFIG.ws,
  scena: Q.get('scena') || '', raro: Q.get('raro') || '',      // prove: ?scena=<id> / ?raro=<id> in ogni stanza, 'no' = mai
  scare: Q.get('scare') || '', door: Q.get('door') || '', safe: Q.get('safe') || ''      // solo per le prove
};

if (window.MOB) { OPT.ws = 'off'; OPT.demo = false; }      // telefono: si gioca da soli, nessun collegamento

const Store = {
  get(k, d) { try { const v = localStorage.getItem('c404_' + k); return v == null ? d : JSON.parse(v); } catch (e) { return d; } },
  set(k, v) { try { localStorage.setItem('c404_' + k, JSON.stringify(v)); } catch (e) { /* storage non disponibile */ } }
};

// ---------- geometria condivisa ----------
const W = 1080, H = 1920;
const DOOR_X = [270, 810], DW = 300, DH = 700, DT = 520, DB = DT + DH;
const SCENE_Y = 300, SCENE_H = 1100;
const BTN = [{ x: 48, y: 1470, w: 452, h: 210 }, { x: 580, y: 1470, w: 452, h: 210 }];
const DUR = { walk: 1.7, reveal: 0.8, revealBad: 1.5, safe: 1.0, scare: 2.1, bossend: 1.6, bossIntro: 2.0 };

// ---------- indizi ----------
// Tutti indicano la porta della creatura, tranne 'calda' (luce calda sotto la porta = porta sicura).
const DANGER = ['liquido', 'graffi', 'luce', 'colpi', 'mosche', 'respiro', 'gelo', 'ombra', 'targa'];
const SABOTAGES = ['blackout', 'shuffle', 'timer', 'fake'];

// ---------- temi (ambienti credibili, palette naturale) ----------
const THEMES = [
  { nome: 'HOTEL', hue: 28, sat: 24, wall: 'carta', door: 'pannelli', floor: 'tappeto', prop: 'quadro', accent: '#d8a24a' },
  { nome: 'OSPEDALE', hue: 150, sat: 10, wall: 'piastrelle', door: 'oblo', floor: 'linoleum', prop: 'orologio', accent: '#7fd1b9' },
  { nome: 'SCUOLA', hue: 48, sat: 18, wall: 'zoccolo', door: 'vetro', floor: 'scacchi', prop: 'armadietti', accent: '#e0c060' },
  { nome: 'CANTINA', hue: 18, sat: 22, wall: 'mattoni', door: 'assi', floor: 'cemento', prop: 'quadroElettrico', accent: '#d98a4a' },
  { nome: 'ARCHIVIO', hue: 215, sat: 10, wall: 'metallo', door: 'metallo', floor: 'cemento', prop: 'estintore', accent: '#8fb0d8' },
  { nome: 'CONDOMINIO', hue: 35, sat: 12, wall: 'zoccolo', door: 'pannelli', floor: 'scacchi', prop: 'termosifone', accent: '#d8b080' },
  { nome: 'UFFICI', hue: 200, sat: 8, wall: 'carta', door: 'vetro', floor: 'linoleum', prop: 'estintore', accent: '#9cc0c8' },
  { nome: 'LAVANDERIA', hue: 170, sat: 12, wall: 'piastrelle', door: 'metallo', floor: 'scacchi', prop: 'termosifone', accent: '#88c8c0' }
];
const PROPS = ['quadro', 'orologio', 'armadietti', 'quadroElettrico', 'estintore', 'termosifone'];
function hsl(h, s, l, a) { return 'hsla(' + ((h % 360 + 360) % 360) + ',' + s + '%,' + l + '%,' + (a === undefined ? 1 : a) + ')'; }
function themeFor(n) {
  const idx = Math.floor((n - 1) / CONFIG.themeEvery);
  const b = THEMES[idx % THEMES.length], cyc = Math.floor(idx / THEMES.length);
  const h = b.hue + cyc * 23, s = b.sat;
  const wood = b.door === 'pannelli' || b.door === 'assi' || b.door === 'vetro';
  const dh = wood ? 24 + cyc * 9 : h, ds = wood ? 32 : b.door === 'oblo' ? 12 : 8, dl = wood ? 30 : b.door === 'oblo' ? 50 : 36;
  return {
    idx: idx, nome: b.nome, piano: idx + 1, hue: h, accent: b.accent,
    wall: b.wall, door: b.door, floor: b.floor, prop: cyc ? PROPS[(PROPS.indexOf(b.prop) + cyc) % PROPS.length] : b.prop,
    cWall: hsl(h, s, 33), cWallD: hsl(h, s, 19), cWall2: hsl(h, s + 4, 24), cCeil: hsl(h, s * 0.6, 10),
    cFloor: hsl(h, s * 0.7, 25), cFloorD: hsl(h, s * 0.7, 10),
    cDoor: hsl(dh, ds, dl), cDoorD: hsl(dh, ds, dl * 0.62), cFrame: hsl(dh, ds * 0.8, dl * 0.4),
    cMetal: hsl(h, 6, 66)
  };
}

// ---------- stato ----------
const S = {
  state: 'title', t: 0, time: 0,
  record: Store.get('record', 0),
  lb: Store.get('lb2', { votes: {}, gifts: {} }),
  banners: [], anime: [], hearts: [], pendingGifts: [], rariDono: [], avatars: {},
  games: 0, btnFlash: [0, 0]
};
function resetRun() {
  Object.assign(S, {
    roomN: OPT.startRoom - 1, lives: CONFIG.lives, light: CONFIG.light.start, amulets: 0,
    room: null, theme: null, votes: {}, voteCounts: [0, 0], timer: 0, timerMax: 1,
    caccia: { left: 0, name: '', fresh: false }, nextScena: undefined, cacciaDopo: null, pendingSab: [], pendingReveal: false,
    chosen: -1, scare: null, shake: 0, flash: 0, amuletFx: 0,
    heartAcc: 0, stepAcc: 0, beatAcc: 0, beatI: 0, knockAcc: 0, newRecord: false, ai: null
  });
}
function setState(s) { S.state = s; S.t = 0; }

// ---------- banner (avatar + nome + icona) ----------
function banner(u, icon, kind) {
  S.banners.push({ u: u, icon: icon, kind: kind || 'ok', t: 0 });
  if (S.banners.length > 6) S.banners.splice(1, S.banners.length - 6);
}

// ---------- classifiche ----------
function lbAdd(kind, u, n) {
  const m = S.lb[kind]; if (!m[u.id]) m[u.id] = { id: u.id, name: u.name, avatar: u.avatar, n: 0 };
  m[u.id].name = u.name; m[u.id].avatar = u.avatar; m[u.id].n += n;
}
function lbTop(kind, k) {
  return Object.keys(S.lb[kind]).map(id => S.lb[kind][id]).sort((a, b) => b.n - a.n).slice(0, k || 5);
}
function lbSave() {
  ['votes', 'gifts'].forEach(kind => {
    const ids = Object.keys(S.lb[kind]);
    if (ids.length > 200) ids.sort((a, b) => S.lb[kind][b].n - S.lb[kind][a].n).slice(100).forEach(id => { delete S.lb[kind][id]; });
  });
  Store.set('lb2', S.lb);
}

// ---------- generazione stanze ----------
function newDoors() {
  return [0, 1].map(i => ({ creature: false, clues: [], x: DOOR_X[i], item: null, seed: rnd(1000) }));
}
function baseRoom(n) {
  const piano = Math.floor((n - 1) / CONFIG.themeEvery) + 1, base = piano * 100 + ((n - 1) % 10) * 2 + 1;
  return {
    n: n, t: 0, boss: null, mode: 'strong', flick: null, brief: false, blackout: false, shuffleAt: -1, shuf: null,
    glow: 0, dark: Math.min(0.28, n * 0.005), plates: [base, base + 1], doors: newDoors()
  };
}
function roomTimer(n) {
  let t = Math.max(CONFIG.timer.min, CONFIG.timer.start - (n - 1) * CONFIG.timer.perRoom);
  if (S.caccia.left > 0) t = Math.max(2.5, t * CONFIG.timer.cacciaMul);
  return t;
}
function unlockedTypes(n, only) { if (only) return only; return DANGER.slice(0, Math.min(DANGER.length, 3 + Math.floor((n - 1) / 2))); }
function addClue(door, type, weak, fake) { door.clues.push({ type: type, ph: rnd(10), weak: !!weak, fake: !!fake }); }
function fillDoors(room, mode) {
  const ci = rint(2), cr = room.doors[ci], sf = room.doors[1 - ci];
  cr.creature = true;
  const types = unlockedTypes(room.n, room.only);
  room.mode = mode;
  if (mode === 'safe') addClue(sf, 'calda');
  else if (mode === 'brief') { room.brief = true; if (Math.random() < 0.3) addClue(sf, 'calda'); else addClue(cr, pick(types)); }
  else if (mode === 'weak') {
    const a = pick(types);
    addClue(cr, a, true);
    if (Math.random() < 0.5) addClue(sf, 'calda', true);
    else { let b = pick(types), g = 0; while (b === a && g++ < 8) b = pick(types); if (b !== a) addClue(cr, b, true); }
  } else {
    addClue(cr, pick(types));
    if (mode === 'flicker') room.flick = { on: 0.6, per: 1.7 };
  }
  return sf;
}
function genRoom(n) {
  const room = baseRoom(n);
  let mode = 'strong';
  if (n >= 6) {
    const pool = ['strong', 'safe', 'brief'];
    if (n >= 12) pool.push('weak', 'flicker');
    if (n >= 25) pool.push('weak', 'flicker', 'brief');
    mode = pick(pool);
  }
  const sf = fillDoors(room, mode);
  const r = Math.random();
  sf.item = r < CONFIG.amulet.dropChance ? 'amuleto' : r < CONFIG.amulet.dropChance + CONFIG.lightDropChance ? 'luce' : null;
  return room;
}
// Boss senza parole: 'rito' = le due porte lampeggiano in sequenza, ripetila;
// 'fuga' = la creatura e' alle tue spalle: scegli giusto piu' volte di fila con pochissimo tempo.
function genBoss(n) {
  const bi = Math.round(n / CONFIG.boss.every), type = bi % 2 === 1 ? 'rito' : 'fuga', lvl = Math.floor((bi - 1) / 2);
  const room = baseRoom(n);
  const b = { type: type, lvl: lvl, phase: 'intro', pt: 0, time: 1, timeMax: 1, lit: -1, litT: 0, bonus: 0 };
  if (type === 'rito') {
    b.seq = []; for (let i = 0; i < Math.min(8, 4 + lvl); i++) b.seq.push(rint(2));
    b.i = 0; b.input = 0; b.total = b.seq.length;
  } else {
    b.total = Math.min(5, 3 + lvl); b.r = 0; b.win = Math.max(window.MOB ? 2.5 : 1.8, (CONFIG.boss.fugaWin || 2.8) - lvl * 0.25);
    fillDoors(room, 'strong');
  }
  room.boss = b;
  return room;
}

// La sfida di tutta la chat: lui ti corre dietro e si ferma solo se like e voti giusti svuotano la barra in tempo.
function genClou(n) {
  const room = baseRoom(n); fillDoors(room, 'strong');
  room.boss = { type: 'fuga', clou: true, lvl: 0, phase: 'intro', pt: 0, time: CONFIG.boss.clouTime, timeMax: CONFIG.boss.clouTime, turno: 0, lit: -1, litT: 0, bonus: 0, total: 1, r: 0 };
  return room;
}
function clouDoors() {
  const b = S.room.boss; S.votes = {}; S.voteCounts = [0, 0]; S.chosen = -1; b.turno = 0;
  S.room.doors = newDoors(); S.room.glow = 0; fillDoors(S.room, 'strong');
}
function clouKey(pos) {        // il giocatore aiuta: porta giusta = un colpo, sbagliata = meno tempo
  const b = S.room.boss; if (b.phase !== 'pick') return; S.btnFlash[pos] = 1;
  if (S.room.doors[pos].creature) { b.time -= 3; S.shake = Math.max(S.shake, 0.6); Snd.play('thunder', { vol: 0.5 }); }
  else { DoniLive.clou.pct(0.06); Snd.play('doorClose', { vol: 0.7 }); }
  bossPhase(b, 'gap');
}
function updateClou(b, dt) {
  const C = DoniLive.clou;
  if (b.phase === 'gap') { if (b.pt > 0.45) { clouDoors(); bossPhase(b, 'pick'); } }
  else if (b.phase === 'pick') { b.turno += dt; if (b.turno > 8) bossPhase(b, 'gap'); }
  b.time -= dt;
  if (C.hp <= 0) { C.end(); S.amulets = CONFIG.amulet.max; S.lives = Math.min(CONFIG.lives, S.lives + 1); bossEnd(true); }
  else if (b.time <= 0) { C.end(); S.chosen = -1; bossEnd(false); }
}

// ---------- flusso ----------
function startGame() {
  resetRun();
  S.games++;
  const pg = S.pendingGifts; S.pendingGifts = [];
  nextRoom();
  pg.forEach(g => (g.fx ? applyDono(g.u, g.fx, g.count) : applyGift(g.u, g.total)));
}
function nextRoom() {
  if (S.caccia.left > 0 && S.room) {
    if (S.caccia.fresh) S.caccia.fresh = false; else { S.caccia.left--; const q = S.caccia.coda; if (q && q.length > 1 && --q[0].n <= 0) q.shift(); }
  }
  if (S.cacciaDopo) { S.caccia = S.cacciaDopo; S.cacciaDopo = null; }
  S.roomN++;
  if (S.roomN > S.record) { S.record = S.roomN; S.newRecord = true; Store.set('record', S.record); }
  S.theme = themeFor(S.roomN);
  const clou = window.DoniLive && !window.MOB && !(S.caccia.left > 0) && DoniLive.clou.due();
  S.room = clou ? genClou(S.roomN) : S.roomN % CONFIG.boss.every === 0 ? genBoss(S.roomN) : genRoom(S.roomN);
  S.votes = {}; S.voteCounts = [0, 0]; S.chosen = -1; S.scare = null; S.ai = null; S.plan = makePlan(-1, true);
  S.stepAcc = 0; S.knockAcc = 0;
  setState('walk');
  if (window.MOB) MOB.onRoom();
  dressRoom(S.room);
}
function beginRoom() {
  const room = S.room;
  room.t = 0;
  if (room.boss) { room.boss.phase = 'intro'; room.boss.pt = 0; setState('boss'); Snd.play('thunder', { vol: 0.7 }); return; }
  S.timerMax = S.timer = roomTimer(room.n) + (room.scena ? CONFIG.scene.extraTime : 0);
  setState('room');
  if (S.pendingReveal) { S.pendingReveal = false; room.glow = CONFIG.revealSecs; }
  if (S.pendingSab.length && !room.scena && !room.raro) applySab(S.pendingSab.shift(), true);
}
function timerFrac() {
  if (S.state === 'room') return clamp(S.timer / S.timerMax, 0, 1);
  if (S.state === 'boss') {
    const b = S.room.boss;
    if (b.phase === 'input' || b.phase === 'pick') return clamp(b.time / b.timeMax, 0, 1);
    return 1;
  }
  return S.state === 'walk' ? 1 : 0;
}
function topVoted() {
  if (window.MOB) return S.room.doors.findIndex(d => d.creature);      // da soli: se il tempo finisce, ti trova lui
  if (S.voteCounts[0] === S.voteCounts[1]) return rint(2);
  return S.voteCounts[0] > S.voteCounts[1] ? 0 : 1;
}
function creditVotes() {
  let any = false;
  if (window.DoniLive) DoniLive.votes(Object.values(S.votes).map(v => ({ u: v.u, ok: !S.room.doors[v.pos].creature })));
  Object.keys(S.votes).forEach(id => {
    const v = S.votes[id];
    if (!S.room.doors[v.pos].creature) { lbAdd('votes', v.u, 1); any = true; }
  });
  if (any) lbSave();
  S.votes = {}; S.voteCounts = [0, 0];
}
// ---------- il "copione" di ogni porta aperta ----------
// Come si apre la porta NON dipende da cosa c'e' dietro: stessa attesa per la porta giusta e per quella sbagliata
// (ogni tanto un'attesa lunga anche su quella giusta). I tempi sono qui, la messa in scena e' in js3d/.
// ---------- scenari unici ed eventi rari ----------
function dressRoom(room) {      // dopo che si sa se c'e' la caccia
  const C = CONFIG.scene, n = S.roomN;
  if (room.boss || S.caccia.left > 0) return;
  raroDono(room, false); if (room.raro) return;
  if (S.nextScena === undefined) S.nextScena = n - 1 + C.first[0] + rint(C.first[1] - C.first[0] + 1);
  let id = C.ids.includes(OPT.scena) ? OPT.scena : '';
  if (!id && !OPT.scena && n >= S.nextScena && !OPT.raro) {
    let seen = Store.get('scene', []); if (!Array.isArray(seen)) seen = [];
    let left = C.ids.filter(x => !seen.includes(x));
    if (!left.length) { const last = seen[seen.length - 1]; seen = []; left = C.ids.filter(x => x !== last); }
    id = pick(left); seen.push(id); Store.set('scene', seen);
  }
  if (id) {
    S.nextScena = n + C.every[0] + rint(C.every[1] - C.every[0] + 1);
    const item = room.doors.map(d => d.item).find(x => x) || null;
    room.scena = id; room.flick = null; room.brief = false; room.only = C.clues[id] || null; room.doors = newDoors();
    fillDoors(room, 'strong').item = item; return;
  }
  const R = CONFIG.rari, all = [].concat(R.ids.comune, R.ids.raro, R.ids.unico);
  if (all.includes(OPT.raro)) { room.raro = OPT.raro; return; }
  if (n < R.from || OPT.raro) return;
  const r = Math.random(), c = R.chance, tier = r < c.unico ? 'unico' : r < c.unico + c.raro ? 'raro' : r < c.unico + c.raro + c.comune ? 'comune' : '';
  if (tier) room.raro = pickRaro(tier);
}
function pickRaro(tier, easy) {      // prima quelli visti meno volte
  const m = Store.get('rari', {}) || {}, can = window.Scene3D ? Scene3D.rari.can : () => false;
  const l = CONFIG.rari.ids[tier].filter(id => can(id, easy)); if (!l.length) return null;
  const k = Math.min(...l.map(id => m[id] || 0)); return pick(l.filter(id => (m[id] || 0) === k));
}
function seenRaro(id) { const m = Store.get('rari', {}) || {}; m[id] = (m[id] || 0) + 1; Store.set('rari', m); }

const DOOR_KINDS = { normal: { d: 1.7, w: 40 }, creak: { d: 2.7, w: 20 }, stuck: { d: 2.6, w: 15 }, pushed: { d: 1.6, w: 10 }, long: { d: 3.5, w: 15 } };
// Quale spavento e quanto dura lo decide js3d/scares.js insieme al mostro (S.plan.scareDur si aggiorna quando comincia).
function makePlan(pos, quick) {
  let door = 'normal';
  if (DOOR_KINDS[OPT.door]) door = OPT.door;
  else if (quick) door = 'pushed';
  else { let r = Math.random() * 100; for (const k in DOOR_KINDS) { r -= DOOR_KINDS[k].w; if (r < 0) { door = k; break; } } }
  const bad = pos >= 0 && S.room.doors[pos].creature;
  // falso spavento: ogni tanto, oltre la porta giusta, qualcosa c'e'... e se ne va
  const fake = !bad && pos >= 0 && !quick && (OPT.safe === 'false' || (!OPT.safe && S.roomN >= 3 && Math.random() < 0.12));
  return { door: door, reveal: quick ? 0 : DOOR_KINDS[door].d, scare: '', scareDur: 4.5, safe: fake ? 'false' : 'walk', safeDur: fake ? 3.6 : 1.7 };
}
function walkDur() { return S.caccia.left > 0 ? 2.6 : DUR.walk; }
function choose(pos) {
  if (S.state !== 'room' || pos < 0 || pos > 1) return;
  S.chosen = pos; S.btnFlash[pos] = 1;
  creditVotes();
  S.plan = makePlan(pos, false);
  setState('reveal');
}
function revealDur() { return S.plan ? S.plan.reveal : DUR.reveal; }
function startScare() {
  const saved = S.amulets > 0;
  if (window.MOB) S.light = Math.max(0.12, S.light - CONFIG.light.hit);
  if (saved) { S.amulets--; S.amuletFx = 1; } else S.lives--;
  S.scare = { saved: saved, name: S.caccia.left > 0 ? S.caccia.name : '' };
  if (S.state !== 'reveal') S.plan = makePlan(S.chosen, true);      // prove: nessuna attesa davanti alla porta
  setState('scare');
}
function gameOver() {
  lbSave();
  S.caccia.left = 0;
  Snd.call('setBuzz', false);
  setState('gameover');
}

// ---------- sabotaggi ----------
function applySab(kind, fromQueue) {
  const room = S.room;
  if (S.state !== 'room' || !room || room.boss) { S.pendingSab.push(kind); return false; }
  if (kind === 'blackout') { room.blackout = true; Snd.play('powerDown'); }
  else if (kind === 'shuffle') room.shuffleAt = room.t + (fromQueue ? 2.2 : 0.6);
  else if (kind === 'timer') S.timer *= CONFIG.timer.sabotageMul;
  else if (kind === 'fake') {
    const d = room.doors.filter(x => !x.creature)[0];
    const has = {}; room.doors.forEach(x => x.clues.forEach(cl => { has[cl.type] = 1; }));
    const pool = unlockedTypes(room.n).filter(t => !has[t]);
    if (pool.length) addClue(d, pick(pool), false, true);
  }
  return true;
}
function doShuffle(room) {
  const t = room.doors[0]; room.doors[0] = room.doors[1]; room.doors[1] = t;
  room.shuf = { t: 0 };
  Snd.play('wind', { vol: 0.6 });
}

// ---------- boss ----------
function bossPhase(b, ph) { b.phase = ph; b.pt = 0; }
function bossFlash(b, pos) { b.lit = pos; b.litT = 0.45; Snd.play('switch', { pan: pos ? 0.7 : -0.7, rate: pos ? 1.2 : 0.85 }); }
function bossEnd(win) {
  const b = S.room.boss;
  b.phase = 'done';
  if (win) {
    S.light = 1;
    if (S.amulets < CONFIG.amulet.max) S.amulets++;
    Snd.play('matchLight');
    setState('bossend');
  } else startScare();
}
function fugaRound(b) {
  const room = S.room;
  room.doors = newDoors(); room.t = 0; room.glow = 0;
  fillDoors(room, 'strong');
  b.timeMax = b.time = b.win + b.bonus;
  bossPhase(b, 'pick');
}
function bossKey(pos) {
  const b = S.room.boss;
  if (b.clou) return clouKey(pos);
  if (b.type === 'rito' && b.phase === 'input') {
    S.btnFlash[pos] = 1;
    bossFlash(b, pos);
    if (pos === b.seq[b.input]) { b.input++; if (b.input >= b.seq.length) bossEnd(true); }
    else bossEnd(false);
  } else if (b.type === 'fuga' && b.phase === 'pick') {
    S.btnFlash[pos] = 1; S.chosen = pos;
    creditVotes();
    if (S.room.doors[pos].creature) { bossEnd(false); return; }
    b.r++; if (window.MOB) S.light = Math.min(1, S.light + CONFIG.light.correct); Snd.play('doorClose', { vol: 0.7 });
    S.chosen = -1;
    if (b.r >= b.total) bossEnd(true); else bossPhase(b, 'gap');
  }
}
function updateBoss(dt) {
  const room = S.room, b = room.boss;
  b.pt += dt; room.t += dt;
  if (b.litT > 0) { b.litT -= dt; if (b.litT <= 0) b.lit = -1; }
  if (b.phase === 'intro') {
    if (b.pt > DUR.bossIntro) { if (b.clou) { DoniLive.clou.start('LIKE + TYPE 1 OR 2'); bossPhase(b, 'pick'); } else if (b.type === 'rito') bossPhase(b, 'show'); else fugaRound(b); }
    return;
  }
  if (b.clou) return updateClou(b, dt);
  if (b.type === 'rito') {
    if (b.phase === 'show') {
      const step = 0.75;
      if (b.i < b.seq.length && b.pt >= 0.4 + b.i * step) { bossFlash(b, b.seq[b.i]); b.i++; }
      if (b.pt >= 0.4 + b.seq.length * step) { bossPhase(b, 'input'); b.timeMax = b.time = 2 * b.seq.length + 2; }
    } else if (b.phase === 'input') {
      b.time -= dt; if (b.time <= 0) bossEnd(false);
    }
  } else if (b.phase === 'pick') {
    b.time -= dt;
    if (b.time <= 0) bossKey(topVoted());
  } else if (b.phase === 'gap') {
    if (b.pt > 0.45) fugaRound(b);
  }
}

// ---------- input del giocatore (solo due pulsanti) ----------
function onButton(pos) {
  AudioSys.init();
  if (S.state === 'title') { startGame(); return; }
  if (S.state === 'room') choose(pos);
  else if (S.state === 'boss') bossKey(pos);
}

// ---------- eventi LIVE ----------
function normUser(u) {
  u = u && typeof u === 'object' ? u : {};
  const name = String(u.name || u.id || 'guest').slice(0, 26);
  return { id: String(u.id || name), name: name, avatar: typeof u.avatar === 'string' && /^(https?:|data:image)/.test(u.avatar) ? u.avatar : '' };
}
function avatarOf(u) {
  let a = S.avatars[u.id];
  if (!a) {
    let h = 0; for (let i = 0; i < u.id.length; i++) h = (h * 31 + u.id.charCodeAt(i)) % 360;
    a = S.avatars[u.id] = { hue: h, img: null, url: '' };
  }
  if (u.avatar && a.url !== u.avatar) {
    a.url = u.avatar;
    const im = new Image();
    im.onload = () => { a.img = im; };
    im.onerror = () => { a.img = null; };
    im.src = u.avatar;
  }
  return a;
}
function touchUser(u) {
  avatarOf(u);
  let a = null;
  for (let i = 0; i < S.anime.length; i++) if (S.anime[i].id === u.id) { a = S.anime.splice(i, 1)[0]; break; }
  if (!a) a = { id: u.id, name: u.name, avatar: u.avatar, born: S.time };
  a.name = u.name; a.avatar = u.avatar;
  S.anime.push(a);
  while (S.anime.length > CONFIG.animeMax) S.anime.shift();
}
function parseVote(text) {
  const t = text.trim().toLowerCase().replace(/[!.\s]+$/, '');
  if (t.length > 14) return -1;
  if (/^(1|sx|sinistra|a sinistra|left|l|s|<|⬅️?|←)$/.test(t) || /^1\b/.test(t) || /^(porta\s*)?(1|sinistra|sx)$/.test(t)) return 0;
  if (/^(2|dx|destra|a destra|right|r|d|>|➡️?|→)$/.test(t) || /^2\b/.test(t) || /^(porta\s*)?(2|destra|dx)$/.test(t)) return 1;
  return -1;
}
function onComment(u, text) {
  const v = parseVote(text);
  if (v < 0) return;
  const b = S.state === 'boss' ? S.room.boss : null;
  const votable = S.state === 'room' || S.state === 'walk' || (b && b.type === 'fuga' && b.phase !== 'done');
  if (!votable) return;
  const prev = S.votes[u.id];
  if (prev) S.voteCounts[prev.pos]--;
  if (b && b.clou && !prev && !S.room.doors[v].creature) DoniLive.clou.hit(5);
  if (window.DoniLive) DoniLive.voice(u);
  S.votes[u.id] = { pos: v, u: u };
  S.voteCounts[v]++;
}
function onLike(u, count) {
  count = clamp(count | 0, 1, 500);
  if (window.DoniLive && DoniLive.like(count) && S.rariDono.length < 2) { S.rariDono.push('raro'); if (S.state === 'room' && S.timer > 3) raroDono(S.room, true); Snd.play('gift'); }
  S.light = clamp(S.light + CONFIG.light.perLike * count, 0, 1);
  for (let i = 0; i < Math.min(6, count); i++) S.hearts.push({ x: rnd(900, 1000), y: rnd(1722, 1748), vy: rnd(-12, 12), t: 0 });
  if (S.hearts.length > 60) S.hearts.splice(0, S.hearts.length - 60);
  if (S.state === 'boss') {
    const b = S.room.boss;
    if (b.phase === 'input') b.time = Math.min(b.timeMax * 1.5, b.time + count * CONFIG.boss.likeTime);
    b.bonus = Math.min(0.8, b.bonus + count * 0.005);
  }
}
function giftTier(total) {
  const g = CONFIG.gifts;
  return total <= g.cheapMax ? 'cheap' : total <= g.lowMax ? 'low' : total <= g.midMax ? 'mid' : 'big';
}
function applyGift(u, total) {
  const tier = giftTier(total);
  if (tier === 'cheap') {
    S.light = clamp(S.light + CONFIG.light.cheapGift, 0, 1);
    banner(u, 'luce', 'ok');
  } else if (tier === 'low') {
    if (S.amulets < CONFIG.amulet.max && Math.random() < 0.5) { S.amulets++; banner(u, 'amuleto', 'ok'); }
    else {
      if (S.state === 'room') S.room.glow = CONFIG.revealSecs; else S.pendingReveal = true;
      banner(u, 'occhio', 'ok');
    }
  } else if (tier === 'mid') {
    const kind = pick(SABOTAGES);
    applySab(kind, false);
    banner(u, kind, 'bad');
    S.shake = Math.max(S.shake, 0.4);
  } else {
    const hunt = { left: CONFIG.caccia.rooms, name: u.name, fresh: true };
    // ogni tanto un regalo grande fa succedere subito qualcosa di raro, e la caccia parte dalla stanza dopo
    const r = S.state === 'room' && !S.room.scena && !S.room.raro && !(S.caccia.left > 0) && Math.random() < CONFIG.rari.bigGift ? pickRaro(Math.random() < 0.5 ? 'raro' : 'comune', true) : null;
    if (r) { S.room.raro = r; S.room.raroNow = true; hunt.fresh = false; S.cacciaDopo = hunt; } else S.caccia = hunt;
    banner(u, 'caccia', 'bad');
    S.shake = 1; Snd.play('riser');
  }
  if (tier !== 'big') Snd.play('gift');
  return tier;
}
// Doni collegati a un effetto preciso (doni.json, tramite il ponte). Il cartellino con chi l'ha mandato lo mostra live-kit/doni.js.
function applyDono(u, fx, count) {
  if (fx === 'luce') { S.light = clamp(S.light + CONFIG.light.cheapGift * count, 0, 1); Snd.play('gift'); }
  else if (fx === 'amuleto' && S.amulets < CONFIG.amulet.max) { S.amulets = Math.min(CONFIG.amulet.max, S.amulets + count); Snd.play('gift'); }
  else if (fx === 'occhio' || fx === 'amuleto') { if (S.state === 'room') S.room.glow = CONFIG.revealSecs; else S.pendingReveal = true; Snd.play('gift'); }
  else if (fx === 'sabotaggio') { for (let i = 0; i < Math.min(3, count); i++) applySab(pick(SABOTAGES), false); S.shake = Math.max(S.shake, 0.4); Snd.play('gift'); }
  else if (fx === 'raro' || fx === 'padrone') {
    for (let i = 0; i < Math.min(3, count); i++) S.rariDono.push(fx);
    if (S.state === 'room' && S.timer > 3) raroDono(S.room, true);
    S.shake = Math.max(S.shake, 0.3); Snd.play('gift');
  } else {                                                // caccia: chi la manda da' il nome all'inseguitore; un'altra la allunga
    const c = S.caccia, more = c.left > 0, n = Math.min(15, (more ? 3 : CONFIG.caccia.rooms) + CONFIG.caccia.rooms * (count - 1));      // ognuno ha il suo turno: nome e foto addosso al mostro
    if (!more) S.caccia = { left: n, name: u.name, fresh: true, coda: [{ u: u, n: n }] };
    else if (c.left < 40) { c.left += n; (c.coda = c.coda || []).push({ u: u, n: n }); }
    S.shake = 1; Snd.play('riser');
  }
}
// l'evento raro pagato con un dono: subito se la stanza lo permette, altrimenti nella prima stanza adatta
function raroDono(room, now) {
  if (!S.rariDono.length || !room || room.boss || room.scena || room.raro || S.caccia.left > 0) return;
  const id = S.rariDono[0] === 'padrone' ? pickRaro('unico', now) : pickRaro(Math.random() < 0.6 ? 'raro' : 'comune', now) || pickRaro('comune', now);
  if (!id) return;
  S.rariDono.shift(); room.raro = id; if (now) room.raroNow = true;
}
function onGift(u, name, diamonds, count, fx) {
  count = Math.max(1, count | 0); diamonds = Math.max(1, diamonds | 0);
  const total = diamonds * count;
  lbAdd('gifts', u, total); lbSave();
  if (S.state === 'title' || S.state === 'gameover') {
    S.pendingGifts.push({ u: u, total: total, fx: fx, count: count }); if (S.pendingGifts.length > 40) S.pendingGifts.shift();
    if (!fx) banner(u, 'regalo', 'ok');
    return;
  }
  if (fx) return applyDono(u, fx, count);
  applyGift(u, total);
}
function handleLiveEvent(evt) {
  if (!evt || typeof evt !== 'object') return;
  if (Array.isArray(evt)) { evt.forEach(handleLiveEvent); return; }
  if (evt.type === 'setup') { if (window.DoniLive) DoniLive.setup(evt); return; }
  const u = normUser(evt.user);
  touchUser(u);
  switch (evt.type) {
    case 'comment': onComment(u, String(evt.text == null ? '' : evt.text)); break;
    case 'like': onLike(u, evt.count); break;
    case 'gift': onGift(u, evt.giftName, evt.diamonds, evt.count, window.DoniLive ? DoniLive.gift(evt) : ''); break;
    case 'follow':
      S.light = clamp(S.light + CONFIG.light.follow, 0, 1); banner(u, 'luce', 'ok'); break;
    case 'share':
      S.light = clamp(S.light + CONFIG.light.share, 0, 1); banner(u, 'luce', 'ok'); break;
    default: break;
  }
}
window.handleLiveEvent = handleLiveEvent;

// ---------- update ----------
function update(dt) {
  S.time += dt; S.t += dt;
  if (window.DoniLive) { DoniLive.buio(S.state === 'scare'); if (DoniLive.clou.on && S.state !== 'boss') DoniLive.clou.end(); }
  if (S.shake > 0) S.shake = Math.max(0, S.shake - dt * 1.6);
  if (S.flash > 0) S.flash = Math.max(0, S.flash - dt * 5);
  if (S.amuletFx > 0) S.amuletFx = Math.max(0, S.amuletFx - dt * 0.7);
  S.btnFlash[0] = Math.max(0, S.btnFlash[0] - dt * 4); S.btnFlash[1] = Math.max(0, S.btnFlash[1] - dt * 4);
  if (S.banners.length) {
    const b = S.banners[0]; b.t += dt;
    if (b.t > (S.banners.length > 2 ? 1.3 : 2.6)) S.banners.shift();
  }
  for (let i = S.hearts.length - 1; i >= 0; i--) {
    const h = S.hearts[i]; h.t += dt; h.y -= h.vy * dt; h.x -= dt * 260; if (h.t > 1) S.hearts.splice(i, 1);
  }
  const room = S.room;
  if (S.state === 'room' || S.state === 'boss') S.light = Math.max(0, S.light - CONFIG.light.decayPerSec * dt);
  if (room && room.glow > 0) room.glow -= dt;

  // musica della caccia
  if (S.caccia.left > 0 && S.state !== 'gameover' && S.state !== 'title') {
    S.beatAcc += dt;
    if (S.beatAcc >= 0.2) { S.beatAcc = 0; Snd.call('chaseBeat', S.beatI++); }
  }

  switch (S.state) {
    case 'walk':
      if (S.t >= walkDur()) beginRoom();
      break;
    case 'room': {
      room.t += dt;
      const mul = S.light <= 0 ? CONFIG.timer.zeroLightSpeed : 1, cue = window.MOB ? MOB.slow() : 1;
      S.timer -= dt * mul * cue * (room.slow || 1);      // uno scenario o un evento raro rallenta il tempo mentre ti fa voltare
      if (room.shuffleAt >= 0 && room.t >= room.shuffleAt) { room.shuffleAt = -1; doShuffle(room); }
      S.knockAcc -= dt;
      if (S.knockAcc <= 0) {
        S.knockAcc = 2.4;
        room.doors.forEach((d, i) => {
          if (d.clues.some(c => c.type === 'colpi')) [0, 0.25, 0.5].forEach(o => Snd.play('knock', { pan: i ? 0.85 : -0.85, delay: o, dist: 4 }));
        });
      }
      const fr = timerFrac();
      if (fr < 0.6) {
        S.heartAcc -= dt;
        if (S.heartAcc <= 0) { S.heartAcc = 0.38 + fr * 1.1; Snd.play('heart', { vol: 1 - fr * 0.8 }); if (window.MOB) MOB.vib(fr < 0.3 ? 28 : 16); }
      }
      Snd.call('setTension', 1 - fr);
      if (S.timer <= 0) choose(topVoted());
      break;
    }
    case 'boss':
      updateBoss(dt);
      break;
    case 'reveal':
      room.t += dt;
      if (S.t >= revealDur()) {
        const d = room.doors[S.chosen];
        if (d.creature) startScare();
        else {
          setState('safe');
          if (window.MOB) S.light = Math.min(1, S.light + CONFIG.light.correct);
          if (d.item === 'amuleto' && S.amulets < CONFIG.amulet.max) S.amulets++;
          else if (d.item) S.light = clamp(S.light + CONFIG.light.found, 0, 1);
        }
      }
      break;
    case 'safe':
      if (S.t >= S.plan.safeDur) nextRoom();
      break;
    case 'scare':
      if (S.t >= S.plan.scareDur) { if (S.lives <= 0) gameOver(); else nextRoom(); }
      break;
    case 'bossend':
      if (S.t >= DUR.bossend) nextRoom();
      break;
    case 'gameover':
      if (S.t >= CONFIG.restartDelay) startGame();
      break;
    default: break;
  }
  if (room && room.shuf) { room.shuf.t += dt; if (room.shuf.t >= 0.7) room.shuf = null; }
  if (room) {
    room.doors.forEach((d, i) => { d.x += (DOOR_X[i] - d.x) * Math.min(1, dt * 9); });
    const flies = (S.state === 'room' || S.state === 'boss') && room.doors.some(d => d.clues.some(c => c.type === 'mosche'));
    if (flies !== S.buzzOn) { S.buzzOn = flies; Snd.call('setBuzz', flies); }
  }
  if (window.MOB) MOB.tick(dt);
  if (typeof liveUpdate === 'function') liveUpdate(dt);
}

// stato iniziale (schermata titolo)
resetRun();
S.theme = themeFor(1);
S.room = genRoom(1);
S.plan = makePlan(-1, true);
setState('title');
