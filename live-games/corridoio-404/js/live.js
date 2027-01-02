'use strict';
// CORRIDOIO 404 - collegamento LIVE (WebSocket), demo, autoplay, pannello debug, input, ciclo principale

// ---------- WebSocket ----------
let wsOK = false;
function connectWS() {
  if (OPT.ws === 'off' || !window.WebSocket) return;
  let ws;
  const retry = () => { wsOK = false; setTimeout(connectWS, CONFIG.wsRetryMs); };
  try { ws = new WebSocket(OPT.ws); } catch (e) { retry(); return; }
  ws.onopen = () => { wsOK = true; };
  ws.onmessage = m => {
    let d; try { d = JSON.parse(m.data); } catch (e) { return; }
    try { handleLiveEvent(d); } catch (e) { /* evento malformato: ignorato */ }
  };
  ws.onerror = () => {};
  ws.onclose = retry;
}

// ---------- demo: spettatori finti ----------
const DEMO_NAMES = ['giulia_xo', 'MarcoR', 'la_fede', 'tommy.99', 'NottePiena', 'ale_bz', 'sara.luna', 'ilCapo', 'chiaretta', 'dario_v', 'Pippo88', 'martina.m', 'lollo', 'ValeNero', 'kekko_7'];
const DEMO_CHAT = ['aiuto', 'che paura', 'ahahah', 'vai vai', 'nooo', 'oddio', 'sinistra', 'destra', 'sx', 'dx'];
const DEMO_GIFTS = [['Rosa', 1], ['Cuore', 5], ['Ciambella', 30], ['Cappello', 99], ['Leone', 500], ['Profumo', 20], ['Corgi', 299], ['Mano', 150]];
const demo = { c: 0, l: 0, g: 6, f: 9 };
function demoUser() { const n = pick(DEMO_NAMES); return { id: 'demo_' + n, name: n, avatar: '' }; }
function demoUpdate(dt) {
  demo.c -= dt; demo.l -= dt; demo.g -= dt; demo.f -= dt;
  if (demo.c <= 0) {
    demo.c = rnd(0.25, 1.1);
    let text = pick(DEMO_CHAT);
    if (Math.random() < 0.65 && S.room) {
      const good = S.room.doors.findIndex(d => !d.creature);
      text = String((Math.random() < 0.65 ? good : rint(2)) + 1);
    }
    handleLiveEvent({ type: 'comment', user: demoUser(), text: text });
  }
  if (demo.l <= 0) { demo.l = rnd(0.5, 2.2); handleLiveEvent({ type: 'like', user: demoUser(), count: 1 + rint(14) }); }
  if (demo.g <= 0) {
    demo.g = rnd(9, 20);
    const r = Math.random();
    const g = r < 0.45 ? DEMO_GIFTS[rint(2)] : r < 0.72 ? pick([DEMO_GIFTS[2], DEMO_GIFTS[5]]) : r < 0.92 ? pick([DEMO_GIFTS[3], DEMO_GIFTS[7]]) : pick([DEMO_GIFTS[4], DEMO_GIFTS[6]]);
    handleLiveEvent({ type: 'gift', user: demoUser(), giftName: g[0], diamonds: g[1], count: 1 });
  }
  if (demo.f <= 0) { demo.f = rnd(14, 30); handleLiveEvent({ type: Math.random() < 0.6 ? 'follow' : 'share', user: demoUser() }); }
}

// ---------- autoplay: IA che legge gli indizi in modo imperfetto ----------
function aiPick(room) {
  const score = [0, 0];
  const hard = room.brief || room.flick || room.blackout ? 0.12 : 0;
  room.doors.forEach((d, i) => {
    if (room.glow > 0 && !d.creature) score[i] -= 5;
    d.clues.forEach(c => {
      if (Math.random() > OPT.skill + 0.1 - hard - (c.weak ? 0.12 : 0)) return;   // indizio non visto
      score[i] += c.type === 'calda' ? -2 : 3;
    });
  });
  if (score[0] === score[1]) return rint(2);
  return score[0] < score[1] ? 0 : 1;
}
function aiUpdate(dt) {
  if (S.state === 'title') { if (S.t > 1) startGame(); return; }
  const p = 0.5 + 0.5 * OPT.skill;
  if (S.state === 'room') {
    if (!S.ai) S.ai = { at: Math.min(S.timerMax * 0.7, rnd(1.2, 3.2)) };
    if (S.room.t >= S.ai.at) choose(aiPick(S.room));
  } else if (S.state === 'boss') {
    const b = S.room.boss;
    if (!S.ai) S.ai = { cd: 0.6 };
    if (b.type === 'rito' && b.phase === 'input') {
      S.ai.cd -= dt;
      if (S.ai.cd <= 0) { S.ai.cd = 0.5; bossKey(Math.random() < p ? b.seq[b.input] : rint(2)); }
    } else if (b.type === 'fuga' && b.phase === 'pick') {
      if (b.pt > 0.7) bossKey(Math.random() < p ? S.room.doors.findIndex(d => !d.creature) : rint(2));
    }
  }
}
function liveUpdate(dt) {
  if (OPT.demo) demoUpdate(dt);
  if (OPT.autoplay) aiUpdate(dt);
}

// ---------- pannello debug (tasto ` oppure F2) ----------
const dbg = document.getElementById('dbg');
let dbgUser = 0;
function dbgU() { const n = DEMO_NAMES[dbgUser++ % DEMO_NAMES.length]; return { id: 'dbg_' + n, name: n, avatar: '' }; }
function buildDebug() {
  const gift = (n, d) => [n + ' ' + d, () => handleLiveEvent({ type: 'gift', user: dbgU(), giftName: n, diamonds: d, count: 1 })];
  const groups = [
    ['Commenti', [['vota 1 (sx)', () => handleLiveEvent({ type: 'comment', user: dbgU(), text: '1' })],
      ['vota 2 (dx)', () => handleLiveEvent({ type: 'comment', user: dbgU(), text: '2' })],
      ['"sinistra"', () => handleLiveEvent({ type: 'comment', user: dbgU(), text: 'sinistra' })],
      ['testo', () => handleLiveEvent({ type: 'comment', user: dbgU(), text: 'che paura' })]]],
    ['Like / follow', [['like x10', () => handleLiveEvent({ type: 'like', user: dbgU(), count: 10 })],
      ['like x50', () => handleLiveEvent({ type: 'like', user: dbgU(), count: 50 })],
      ['follow', () => handleLiveEvent({ type: 'follow', user: dbgU() })],
      ['share', () => handleLiveEvent({ type: 'share', user: dbgU() })]]],
    ['Regali (diamanti)', [gift('Rosa', 1), gift('Ciambella', 30), gift('Cappello', 99), gift('Leone', 500)]],
    ['Sabotaggi', SABOTAGES.map(k => [k, () => { applySab(k, false); }])],
    ['Gioco', [['luce 0', () => { S.light = 0; }], ['luce max', () => { S.light = 1; }],
      ['+amuleto', () => { if (S.amulets < CONFIG.amulet.max) S.amulets++; }],
      ['porta sicura', () => { if (S.state === 'room') S.room.glow = CONFIG.revealSecs; }],
      ['+5 stanze', () => { S.roomN += 4; nextRoom(); }], ['al boss', () => { S.roomN = Math.floor(S.roomN / 10) * 10 + 9; nextRoom(); }],
      ['-1 vita', () => { if (S.state === 'room' || S.state === 'boss') startScare(); }],
      ['azzera record', () => { S.record = 0; S.lb = { votes: {}, gifts: {} }; Store.set('record', 0); lbSave(); }]]]
  ];
  groups.forEach(g => {
    const h = document.createElement('h4'); h.textContent = g[0]; dbg.appendChild(h);
    g[1].forEach(b => {
      const el = document.createElement('button'); el.textContent = b[0];
      el.addEventListener('click', e => { e.stopPropagation(); AudioSys.init(); b[1](); el.blur(); });
      dbg.appendChild(el);
    });
  });
  const pre = document.createElement('pre'); pre.id = 'dbgInfo'; dbg.appendChild(pre);
}
if (!window.MOB) buildDebug();
function dbgInfo() {
  if (window.MOB || !dbg.classList.contains('on')) return;
  const r = S.room;
  document.getElementById('dbgInfo').textContent =
    'stato: ' + S.state + '  stanza: ' + S.roomN + '  tema: ' + S.theme.nome +
    '\nWS: ' + (OPT.ws === 'off' ? 'off' : (wsOK ? 'connesso' : 'non connesso')) + ' ' + OPT.ws +
    '\ncreatura: ' + (r ? (r.doors[0].creature ? 'SINISTRA' : 'DESTRA') : '-') + '  modo: ' + (r ? r.mode : '') +
    '\nindizi: ' + (r ? r.doors.map(d => d.clues.map(c => c.type + (c.weak ? '~' : '') + (c.fake ? '*' : '')).join('+') || '-').join(' | ') : '');
}

// ---------- input: due pulsanti ----------
function canvasPos(e) {
  const r = cv.getBoundingClientRect();
  return { x: (e.clientX - r.left) / r.width * W, y: (e.clientY - r.top) / r.height * H };
}
if (window.MOB) MOB.attach();
else cv.addEventListener('pointerdown', e => {
  e.preventDefault();
  const p = canvasPos(e);
  if (S.state === 'title') { onButton(0); return; }
  // pulsanti, oppure tocco diretto sulla porta
  if (p.y >= SCENE_Y) onButton(p.x < W / 2 ? 0 : 1);
});
window.addEventListener('keydown', e => {
  if (e.repeat || e.ctrlKey || e.metaKey || e.altKey) return;
  const k = e.key.toLowerCase();
  if (window.MOB && (S.state === 'title' || S.state === 'gameover') && (k === ' ' || k === 'enter')) { MOB.unlock(); if (window.Scene3D) startGame(); return; }
  if (!window.MOB) if (k === '`' || k === '\\' || k === 'f2') { dbg.classList.toggle('on'); e.preventDefault(); return; }
  if (k === 'm') { AudioSys.toggleMute(); return; }
  if (k === 'arrowleft' || k === 'a' || k === '1') { onButton(0); e.preventDefault(); return; }
  if (k === 'arrowright' || k === 'd' || k === '2') { onButton(1); e.preventDefault(); return; }
  if ((k === ' ' || k === 'enter') && S.state === 'title') { onButton(0); e.preventDefault(); }
});

// ---------- ciclo principale ----------
let lastT = performance.now(), dbgAcc = 0;
function frame(now) {
  if (window.MOB && MOB.skip(now)) { if (MOB.held) { lastT = now; MOB.held = false; } requestAnimationFrame(frame); return; }
  const real = Math.min(0.1, Math.max(0, (now - lastT) / 1000)); lastT = now;
  let g = real * OPT.speed;
  while (g > 1e-6) { const st = Math.min(0.04, g); update(st); g -= st; }
  render();
  dbgAcc += real; if (dbgAcc > 0.25) { dbgAcc = 0; dbgInfo(); }
  requestAnimationFrame(frame);
}
window.__c404 = { S: S, CONFIG: CONFIG, OPT: OPT, handleLiveEvent: handleLiveEvent };
connectWS();
requestAnimationFrame(frame);
