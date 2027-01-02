// La Veglia — logica di gioco, stato e i pochi segni 2D sopra la scena 3D.
(function () {
  'use strict';
  const C = window.CONFIG, Art = window.VArt, Au = window.VAudio, VE = window.VEventi;
  // ---------- telefono: la pagina imposta window.MOBILE prima degli script. Una persona sola, a tutto schermo, niente diretta ----------
  const MOB = !!window.MOBILE;
  const W = C.W; let H = C.H;
  const MV = { scale: 1, oy: 0, top: 0, ratio: C.H / C.W, sat: 0, sab: 0, css: 1, dirty: true, paused: false, lastTap: -1e9 };      // oy = quanto scende la scena (unità 2D) sugli schermi alti
  if (MOB) {
    Object.assign(C.lantern, { start: 85, decayPerSec: 0.8, correctBonus: 14, gust: 22, wrong: 6, floor: 12 });
    Object.assign(C.timer, { base: 10, perHour: 0.55, perNight: 0.6, min: 4.5, boss: 14, lineup: 4.6, doubleFactor: 0.65 });
  }
  const buzz = (p) => { if (MOB) try { if (navigator.vibrate) navigator.vibrate(p); } catch (e) { /* non supportato */ } };
  const canvas = document.getElementById('game'), ctx = canvas.getContext('2d');
  const params = new URLSearchParams((() => { try { return MOB ? '' : location.search; } catch (e) { return ''; } })());
  const SPEED = Math.min(20, Math.max(0.25, parseFloat(params.get('speed')) || 1));
  const AUTOPLAY = params.get('autoplay') === '1';
  const DEMO = params.get('demo') === '1';
  if (params.get('mute') === '1') opt('setMuted', true);

  const rnd = (a, b) => a + Math.random() * (b - a);
  const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const ease = (x) => { x = clamp(x, 0, 1); return 1 - Math.pow(1 - x, 3); };

  // ---------- segni dei mimic (tutti visivi; "typo" è un extra raro) ----------
  const TELLS = {
    fingers: { label: 'troppe dita', hour: 0, zone: 'hand' },
    smile: { label: 'sorriso troppo largo', hour: 0, zone: 'head' },
    tilt: { label: 'collo piegato troppo', hour: 0, zone: 'head' },
    third: { label: 'un occhio di troppo', hour: 0, zone: 'head' },
    arm: { label: 'braccio troppo lungo', hour: 1, zone: 'hand' },
    neck: { label: 'collo troppo lungo', hour: 1, zone: 'head' },
    eyes: { label: 'occhi che sbattono di lato, a turno', hour: 2, zone: 'head' },
    breath: { label: 'il fiato non appanna il vetro', hour: 3, zone: 'mouth' },
    noshadow: { label: 'nessuna ombra', hour: 4, zone: 'shadow' },
    shadow: { label: "l'ombra non combacia", hour: 5, zone: 'shadow' },
    boss: { label: 'mostra il vero volto', hour: 999, zone: 'head' }
  };
  function tellPool(hour, night) {
    return Object.keys(TELLS).filter(k => k !== 'boss' && !TELLS[k].off && (night > 1 || TELLS[k].hour <= hour));
  }

  const POOL = ['luna_ferrari', 'giggi.roma', 'sofi_bianchi', 'il_marchetto', 'nonna.pina', 'fede_conti', 'toto_esposito',
    'chiaretta98', 'ale.greco', 'ginevra_m', 'peppe_russo', 'la_vale', 'ricky.gallo', 'marti_colombo', 'dario_fontana',
    'bea.moretti', 'tommy_rizzo', 'elisa.dp', 'nico_barbieri', 'fra_lombardi', 'gaia.serra', 'lollo_marini', 'anto_vitale',
    'cate_ferri', 'samu.costa', 'zia_carmela', 'edo_galli', 'noemi.b', 'pietro_leone', 'ila_martini', 'gabri.sala',
    'vitto_pace', 'mati_donati', 'checco_brt', 'aurora.neri', 'lele_caruso', 'simo_villa', 'rebi.fabbri', 'ciccio_amato', 'dani_orlando'];

  // ---------- persistenza ----------
  let store = { record: { souls: 0, night: 1, clock: '00:00' }, saved: {}, gifters: {}, scn: {}, rare: {} };
  try {
    const raw = JSON.parse(localStorage.getItem(C.storageKey) || 'null');
    if (raw && typeof raw === 'object') {
      if (raw.record && typeof raw.record.souls === 'number') store.record = raw.record;
      if (typeof raw.best === 'number') store.best = raw.best;
      if (raw.saved && typeof raw.saved === 'object') store.saved = raw.saved;
      if (raw.gifters && typeof raw.gifters === 'object') store.gifters = raw.gifters;
      for (const k of ['scn', 'rare']) if (raw[k] && typeof raw[k] === 'object') store[k] = raw[k];
    }
  } catch (e) { /* storage non disponibile */ }
  let saveDirty = false;
  function persist() { saveDirty = true; }
  function flushStore() {
    if (!saveDirty) return; saveDirty = false;
    for (const key of ['saved', 'gifters']) {
      const ent = Object.entries(store[key]);
      if (ent.length > 300) store[key] = Object.fromEntries(ent.sort((a, b) => b[1].n - a[1].n).slice(0, 200));
    }
    try { localStorage.setItem(C.storageKey, JSON.stringify(store)); } catch (e) { /* ignora */ }
  }
  setInterval(flushStore, 2000);
  // classifiche: nome -> {n, avatar}
  function bump(map, user, n) {
    const e = map[user.name] && typeof map[user.name] === 'object' ? map[user.name] : { n: 0, avatar: null };
    e.n += n; if (user.avatar && user.avatar.length < 600) e.avatar = user.avatar; map[user.name] = e; persist();
  }
  function top5(map) {
    return Object.entries(map).filter(e => e[1] && typeof e[1].n === 'number').sort((a, b) => b[1].n - a[1].n).slice(0, 5)
      .map(e => ({ user: { name: e[0], avatar: e[1].avatar }, n: e[1].n }));
  }

  // ---------- stato ----------
  const S = {
    phase: 'title', pt: 0, pdur: 0, time: 0, frame: 0,
    night: 1, done: 0, lives: C.lives, roster: [], lantern: C.lantern.start,
    visitor: null, timer: 0, timerMax: 1, seq: 0, hourShown: -1,
    queue: [], special: [], rariDono: [], banners: [], bannerQueue: [], votes: { a: 0, c: 0, users: new Set() },
    flashT: 0, halveNext: false, shake: 0, history: [], lastTell: null,
    lineup: null, scareVar: {}, result: null, cues: [], act: null, atmo: null, atmoNext: 20, scare: null, crack: 0, force: null, forceSabotage: null, likePulse: 0, planks: [], openFx: 0,
    ai: null, hbNext: 0, runSaved: 0, runs: 0, over: null, hourInfo: null, early: 0
  };

  // ---------- audio: oggetto nuovo (campioni veri) se c'è, altrimenti i vecchi effetti ----------
  function NEWAU() { return typeof Au.play === 'function'; }
  function opt(fn, a, b) { try { if (typeof Au[fn] === 'function') return Au[fn](a, b); } catch (e) { /* audio mai bloccante */ } }
  function sfx(name, o, old) { try { if (NEWAU()) Au.play(name, o || {}); else if (old && typeof Au[old] === 'function') Au[old](); } catch (e) { /* ignora */ } }
  function knockAt(v, heavy) { if (window.VScene && !v.boss) { v.knockN = (v.knockN || 0) + 1; v.knockHard = !!heavy; } else knocks(v.boss ? 3 : 2, heavy); }      // il suono parte quando il pugno tocca la porta
  function knocks(n, heavy) {
    buzz(heavy ? [45, 120, 45, 120, 45].slice(0, n * 2 - 1) : [20, 110, 20].slice(0, n * 2 - 1));
    if (NEWAU()) { for (let i = 0; i < n; i++) sfx(heavy ? 'knockHard' : 'knock', { delay: i * (heavy ? 0.24 : 0.19), pan: -0.05, dist: 1, rate: 0.96 + Math.random() * 0.08 }); }
    else opt('knock', n, heavy);
  }
  function auScare(kind) { const v = S.visitor, id = window.VScene && window.VScene.monsterId && v ? window.VScene.monsterId(v) : null; try { if (typeof Au.scare === 'function') Au.scare({ rush: 'rush', glass: 'still', empty: 'still', morph: 'crawl', inside: 'top' }[kind] || 'rush', { mon: id, st: S.scare && S.scare.var }); } catch (e) { /* ignora */ } }
  function auMon(ev, o) { const v = S.visitor, id = window.VScene && window.VScene.monsterId && v ? window.VScene.monsterId(v) : null; try { if (id && typeof Au.monster === 'function') Au.monster(id, ev, o || {}); } catch (e) { /* ignora */ } }
  // azioni ritardate (coreografie, colpi di martello)
  function later(sec, fn) { S.cues.push({ at: S.time + sec, fn, run: S.runs, seq: S.seq }); }
  function setPhase(p, dur) { S.phase = p; S.pt = 0; S.pdur = dur || 0; }
  function souls() { return S.roster.filter(m => !m.mimic).length; }
  function clockStr() {
    const m = Math.min(S.done, C.hours * C.visitorsPerHour) * (60 / C.visitorsPerHour);
    return String(Math.floor(m / 60)).padStart(2, '0') + ':' + String(Math.round(m % 60)).padStart(2, '0');
  }
  function curHour() { return Math.min(C.hours - 1, Math.floor(S.done / C.visitorsPerHour)); }

  // banner: avatar + nome + icone (niente frasi)
  function banner(user, icons, kind) {
    if (MOB) return;
    S.bannerQueue.push({ user, icons, kind: kind || 'info', t: 0 });
    if (S.bannerQueue.length > 10) S.bannerQueue.shift();
  }

  function resetRun() {
    S.night = 1; S.done = 0; S.lives = C.lives; S.roster = []; S.lantern = C.lantern.start;
    S.special = []; S.seq = 0; S.hourShown = -1; S.visitor = null; S.flashT = 0; S.halveNext = false;
    S.history = []; S.lineup = null; S.planks = []; S.runSaved = 0; S.over = null; S.cues = []; S.act = null; S.atmo = null; S.atmoNext = S.time + rnd(12, 18); S.scare = null; S.crack = 0; S.lulled = false; S.rare = null; S.veil = 0; S.checks = 0; S.streak = 0; S.rareSeq = -1; beds(null);
  }
  function startRun() { resetRun(); S.runs++; planScenari(); if (MOB) soloPlan(); for (const g of donoPend.splice(0)) applyDono(g.u, g.fx, g.n); nextStep(); }
  const donoPend = [];          // doni arrivati sul titolo o a fine partita: valgono dalla partita dopo

  // ---------- da soli: la notte ha un suo copione (sabotaggi, qualcuno di troppo in casa, il boss), con tempi sempre diversi ----------
  function soloPlan() {
    const n = S.night, j = (a, b) => Math.floor(rnd(a, b + 1)); S.pendingLineup = null;
    S.plan = { sab: [j(4, 6), j(9, 11), j(15, 17), j(20, 22)], sneak: [j(7, 9)].concat(n > 1 ? [j(17, 19)] : []), boss: (n > 1 ? [j(5, 8)] : []).concat([j(13, 14), j(21, 22)]) };
  }
  function soloStep() {         // vero = il passo è già stato preso
    if (S.pendingLineup) { const m = S.pendingLineup; S.pendingLineup = null; if (S.roster.includes(m) && souls() >= 1 && S.checks < 3) { startLineup(m); return true; } S.roster = S.roster.filter((x) => x !== m); }
    if (!S.plan) soloPlan();
    const P = S.plan, due = (l) => l.length && l[0] <= S.done && l.shift() != null;
    if (S.special.length) return false;
    if (due(P.boss)) {          // prima il silenzio, poi sale qualcosa di pesante
      S.special.push({ boss: true }); S.visitor = null; S.lulled = true; startAtmo('upstairs'); setPhase('lull', 4.4);
      later(2.9, () => { sfx('boom', { vol: 0.55, rate: 0.8 }); S.shake = 0.35; buzz(60); }); return true;
    }
    if (souls() >= 2 && !S.roster.some((m) => m.mimic) && due(P.sneak)) {       // va via la luce, la porta cigola, e in casa c'è una persona in più
      const v = makeVisitor({ forcedMimic: true }), m = member(v); S.history.pop(); m.seq = S.seq - 9; S.roster.push(m); S.pendingLineup = m; S.visitor = null; S.lulled = true;
      startAtmo('power'); setPhase('lull', 5.9); later(1.1, () => sfx('handle', { vol: 0.8 })); later(1.7, () => sfx('doorCreak', { vol: 0.7 })); for (let i = 0; i < 4; i++) later(2.7 + i * 0.55, () => { sfx('stepWood', { pan: -0.1 - i * 0.2, vol: 0.5 + i * 0.1 }); buzz(12); });
      later(5.0, () => sfx('breathClose', { vol: 0.5, pan: -0.6 })); return true;
    }
    if (due(P.sab)) { let k = pick(['gust', 'halve', 'double'].filter((x) => x !== S.lastSab)); S.lastSab = k; applySabotage(k); if (k !== 'double') { S.visitor = null; S.lulled = true; startAtmo(k === 'gust' ? 'candle' : 'clock'); setPhase('lull', 2.6); return true; } }
    return false;
  }

  // ---------- scenari unici ed eventi rari (copione in js/eventi.js, scena in js/scenari.js) ----------
  const FORCE = { scn: (params.get('scenario') || '').split(',').filter((k) => VE.SCN[k]), rare: (params.get('evento') || '').split(',').filter((k) => VE.RARE[k]) };      // ?scenario=acqua,campo  ?evento=occhio
  let bedL = [];
  function beds(list) { for (const b of bedL) try { b.stop(0.6); } catch (e) { /* ignora */ } bedL = []; if (list && typeof Au.loop === 'function') for (const [n, vol, rate] of list) try { bedL.push(Au.loop(n, { vol, rate })); } catch (e) { /* audio non critico */ } }
  const play1 = (n, o) => sfx(n, o || {});
  function planScenari() {        // uno ogni ora, a volte due; mai i primissimi della prima notte
    S.scnAt = []; const n = C.visitorsPerHour; S.checks = 0;
    for (let h = 0; h < C.hours; h++) { const lo = h || S.night > 1 ? 0 : 2, a = h * n + lo + Math.floor(Math.random() * (n - lo)); S.scnAt.push(a); if (h && Math.random() < 0.4) { const b = h * n + Math.floor(Math.random() * n); if (Math.abs(b - a) > 1) S.scnAt.push(b); } }
  }
  const sceneReady = () => !!(window.VScene && window.VScene.monsters);
  function spawnNext() {
    const forced = FORCE.scn.length > 0, i = S.scnAt ? S.scnAt.indexOf(S.done) : -1;
    if (sceneReady() && (forced || i >= 0)) {
      if (i >= 0) S.scnAt.splice(i, 1); let id = null;
      if (forced) { id = FORCE.scn[0]; FORCE.scn.push(FORCE.scn.shift()); } else id = VE.least(Object.keys(VE.SCN).filter((k) => !VE.SCN[k].need || souls() >= VE.SCN[k].need), store.scn, S.lastScn);
      if (id && VE.SCN[id].need && souls() < VE.SCN[id].need) id = null;
      if (id) return spawn({ scn: id });
    }
    spawn(null);
  }
  function dressScenario(v) {     // chi altro c'è in scena
    const D = VE.SCN[v.scn]; store.scn[v.scn] = (store.scn[v.scn] || 0) + 1; S.lastScn = v.scn; persist();
    if (v.scn === 'coppia') v.twin = { look: v.mimic ? Object.assign({}, v.look) : Object.assign(Art.randomLook(), { h: -18 }), mimic: false, tell: null, t: v.t, user: poolUser() };
    if (v.scn === 'ritorno') {    // due uguali: quello col dettaglio sbagliato è il falso, dentro o fuori
      const m = pick(S.roster.filter((x) => !x.mimic)); v.of = m; v.user = m.user; v.cardName = m.cardName; const tell = pick(['smile', 'third', 'neck', 'tilt']), look = m.look || v.look;
      if (v.mimic) v.tell = tell; v.look = Object.assign({}, look, { monster: null }); v.twin = { look: Object.assign({}, look, { monster: null }), mimic: !v.mimic, tell, tellOn: true, t: 0, user: m.user };
    }
    if (sceneReady() && (v.mimic || D.twoSided)) { v.form = window.VScene.pickMonster(v.scn === 'ritorno' ? (v.mimic ? v.tell : v.twin.tell) : v.tell, S.forceMon, D.mon && v.scn, D.mon); v.look.monster = v.form.id; }
  }
  function rareDue() {
    if (!sceneReady() || S.rareSeq === S.seq || S.special.length) return null; S.rareSeq = S.seq;
    if (FORCE.rare.length) { const id = FORCE.rare[0]; FORCE.rare.push(FORCE.rare.shift()); return id; }
    if (!S.wantRare && !S.rariDono.length && S.runs < 2 && S.night === 1 && S.done < 3) return null;
    if (S.rariDono.length) { const k = S.rariDono.shift(), id = VE.least(Object.keys(VE.RARE).filter((q) => VE.RARE[q].tier === (k === 'padrone' ? 'u' : Math.random() < 0.6 ? 'r' : 'c')), store.rare, S.lastRare); if (id) return id; }
    const r = Math.random(), R = VE.RATE, t = r < R.u ? 'u' : r < R.u + R.r ? 'r' : r < R.u + R.r + R.c ? 'c' : S.wantRare ? (Math.random() < 0.3 ? 'r' : 'c') : null; S.wantRare = false;
    return t && VE.least(Object.keys(VE.RARE).filter((k) => VE.RARE[k].tier === t), store.rare, S.lastRare);
  }
  function startRare(id) {
    const D = VE.RARE[id]; store.rare[id] = (store.rare[id] || 0) + 1; S.lastRare = id; persist(); S.visitor = null; S.atmo = null; S.planks = []; S.act = null;
    S.rare = { id, t: 0, dur: D.dur, run: S.time, pressed: null }; opt('setBreath', 0); setPhase('rare', D.dur); D.go(play1);
  }
  function endRare() {
    const r = S.rare, D = VE.RARE[r.id]; S.rare = null; if (D.cut || r.id === 'rara') S.veil = 1;
    if (D.fx) D.fx({ candle(n) { const a = S.lives; S.lives = clamp(S.lives + n, 1, C.lives); if (S.lives < a) sfx('candleOut', { pan: 0.5 }); else if (S.lives > a) sfx('matchLight', { pan: 0.5 }); }, light(n) { S.lantern = clamp(S.lantern + n, MOB ? C.lantern.floor : 0, 100); } }, r.pressed != null);
    nextStep();
  }
  function rareTick(dt) {
    const r = S.rare; r.t += dt; if (r.pressed != null) { r.pressed += dt; if (r.pressed > 1.1) return endRare(); } if (r.t >= r.dur) endRare();
  }

  // ---------- visitatori ----------
  function inRoster(id) { return S.roster.some(m => m.user.id === id); }
  function poolUser() {
    for (let i = 0; i < 30; i++) {
      const n = pick(POOL), id = 'bot:' + n;
      if (!inRoster(id) && !(S.visitor && S.visitor.user.id === id)) return { id, name: n, avatar: null, real: false };
    }
    const n = pick(POOL) + Math.floor(rnd(2, 99)); return { id: 'bot:' + n, name: n, avatar: null, real: false };
  }
  function typo(name) {
    const idx = [];
    for (let i = 1; i < name.length - 2; i++) if (/[a-z]/i.test(name[i]) && /[a-z]/i.test(name[i + 1]) && name[i].toLowerCase() !== name[i + 1].toLowerCase()) idx.push(i);
    if (idx.length) { const i = pick(idx); return name.slice(0, i) + name[i + 1] + name[i] + name.slice(i + 2); }
    const j = Math.min(name.length - 1, 1); return name.slice(0, j + 1) + name[j] + name.slice(j + 1);
  }
  function mimicRatio() {
    return Math.min(C.mimic.max, C.mimic.base + C.mimic.perHour * curHour() + C.mimic.perNight * (S.night - 1));
  }
  function makeVisitor(spec) {
    spec = spec || {};
    let user = spec.user;
    while (!user && S.queue.length) { const u = S.queue.shift(); if (!inRoster(u.id)) user = u; }
    if (!user) user = poolUser();
    let mimic;
    if (MOB && S.night === 1 && !spec.boss && !spec.forcedMimic && !spec.double && !S.force && S.done < 2 && !store.record.souls) {      // la primissima volta: prima una persona vera, poi un mimic evidente
      S.force = S.done ? 'mimic' : 'human'; if (S.done) spec = { tell: pick(['smile', 'tilt', 'neck']) };
    }
    if (spec.forcedMimic) S.force = 'mimic';
    if (spec.boss) mimic = true;
    else {
      mimic = Math.random() < mimicRatio();
      const h = S.history.slice(-3);
      if (h.length === 3 && h.every(x => !x)) mimic = true;
      if (h.length >= 2 && h.slice(-2).every(x => x)) mimic = false;
      if (S.force === 'mimic') mimic = true; if (S.force === 'human') mimic = false;
      S.force = null;
      S.history.push(mimic);
    }
    const v = { user, mimic, boss: !!spec.boss, clou: !!spec.clou, dono: !!spec.boss && !!user.real, extra: !!spec.boss || !!spec.double || !!spec.forcedMimic, double: !!spec.double, tell: null,
      look: Art.randomLook(), t: 0, cardName: user.name, seq: S.seq, zones: null, hits: 0, slipAt: 1.3, slipDur: 0, knockAnim: 1 };
    if (S.forceMon) v.look.monster = S.forceMon; if (spec.scn) v.scn = spec.scn;
    if (v.boss) { v.tell = 'boss'; v.look.hat = 1; v.look.coat = '#2a2026'; v.look.bw = 235; v.look.headR = 128; v.look.h = 20; v.look.scarf = '#7a1e1e'; }
    else if (mimic) {
      let pool = tellPool(curHour(), S.night);
      if (spec.tell && TELLS[spec.tell] && spec.tell !== 'boss') pool = [spec.tell];
      if (pool.length > 1) pool = pool.filter(k => k !== S.lastTell);
      if (user.name.length < 4) pool = pool.filter(k => k !== 'typo');
      v.tell = pick(pool.length ? pool : ['smile']); S.lastTell = v.tell;
      if (v.tell === 'typo') v.cardName = typo(user.name);
      if (v.tell === 'tilt' && Math.abs(v.look.tilt) < 0.03) v.look.tilt = 0.05;
      if (v.tell === 'third') { if (v.look.hat === 2 || v.look.hat === 3) v.look.hat = 0; if (v.look.hair === 0) v.look.hair = 1; }
    }
    const sc = window.VScene && window.VScene.monsters ? window.VScene : null;
    if (v.scn) dressScenario(v);
    else if (sc && mimic) { v.form = sc.pickMonster(v.tell, v.look.monster); v.look.monster = v.form.id; if (!v.boss) v.look.coat = v.form.cloth; }
    else if (sc && Math.random() < 0.5) v.look.coat = pick(['#35353c', '#415258', '#3c4845', '#484d43', '#4c5054', '#33414d', '#4d4240', '#635f54']);      // anche gli umani vestono così: il colore non è un indizio
    return v;
  }
  function baseTimer() {
    return Math.max(C.timer.min, C.timer.base - C.timer.perHour * curHour() - C.timer.perNight * (S.night - 1));
  }
  function spawn(spec) {
    const v = makeVisitor(spec); S.visitor = v; S.result = null; S.planks = []; S.openFx = 0;
    S.votes = { a: 0, c: 0, users: new Set() };
    const sd = v.look.seed || 0, old = (sd * 7.3) % 1 < 0.2;
    const mg = Math.random(); v.gait = v.boss ? 'walk' : v.double ? 'walkHurry' : v.mimic && mg < 0.16 ? 'limp' : v.mimic && mg < 0.26 ? 'walkHunched' : old ? 'walkOld' : Math.random() < 0.25 ? 'walkHurry' : 'walk';
    S.crack = 0; S.scare = null;
    v.arrived = false; setPhase('arrive', v.scn ? VE.SCN[v.scn].arrive : 3); S.atmo = v.scn ? null : S.atmo;
    if (v.scn) { const D = VE.SCN[v.scn]; D.start(play1); later(D.cut, () => beds(D.beds)); }
    if (v.boss) { sfx('boom', { vol: 0.8 }, 'boom'); S.shake = 0.6; if (!v.clou && !v.dono) banner(v.user, ['boss'], 'boss'); }
  }
  function scnKnock(v, heavy) { v.knockN = (v.knockN || 0) + 1; v.knockHard = heavy; S.scnKn = 1; buzz(heavy ? [40, 90, 40] : [18, 110, 18]); VE.SCN[v.scn].knock(play1, heavy); S.shake = Math.max(S.shake, heavy ? 0.12 : 0.05); }
  function beginKnock() {
    const v = S.visitor;
    if (v.boss) { setPhase('knock', 1.5); knocks(3, true); S.shake = 1; }
    else if (v.scn) { setPhase('knock', 1.1); scnKnock(v, false); }
    else { setPhase('knock', v.double ? 0.7 : 1.1); knockAt(v, v.double); }
  }
  function beginDecide() {
    const v = S.visitor;
    let tm = v.clou ? 32 : v.boss ? C.timer.boss : baseTimer(); if (v.clou) window.DoniLive.clou.start('LIKE + TYPE CLOSE');
    if (v.double) tm = Math.max(3, tm * C.timer.doubleFactor);
    if (S.halveNext && !v.boss) { tm = Math.max(2.5, tm / 2); S.halveNext = false; v.halved = true; }
    if (v.scn) tm += VE.SCN[v.scn].extra * (S.night > 1 ? 0.7 : 1);
    S.timer = S.timerMax = tm; S.hbNext = 0; S.knockNext = 3.0;
    v.slipDur = Math.max(0.6, 0.95 - 0.06 * S.night);
    setPhase('decide', 0); opt('setBreath', 1);
    if (AUTOPLAY) {
      if (v.boss) S.ai = { boss: true, pressAt: -1, handled: -1 };
      else {
        const r = Math.random(), right = v.mimic ? 'sbarra' : 'apri', wrong = v.mimic ? 'apri' : 'sbarra';
        S.ai = { at: r < 0.06 ? Infinity : rnd(0.9, Math.min(3.2, tm * 0.7)), action: Math.random() < 0.78 ? right : wrong };
      }
    }
  }
  function slipActive(v) { return v.boss && S.phase === 'decide' && S.pt >= v.slipAt && S.pt < v.slipAt + v.slipDur; }

  function nextStep() {
    flushStore();
    if (S.lives <= 0) return gameOver();
    if (!S.lulled && lullDue()) return;
    S.lulled = false;
    if (MOB && S.lives > 0 && soloStep()) return;
    if (!MOB && window.DoniLive && window.DoniLive.clou.due()) return spawn({ boss: true, clou: true, user: { id: 'clou', name: 'clou', avatar: null, real: false } });      // la sfida di tutta la chat
    if (S.special.length) return spawn(S.special.shift());
    { const id = S.done < C.hours * C.visitorsPerHour ? rareDue() : null; if (id) return startRare(id); }
    if (S.done >= C.hours * C.visitorsPerHour) return dawn();
    const hour = Math.floor(S.done / C.visitorsPerHour);
    if (S.done % C.visitorsPerHour === 0 && S.hourShown !== hour) { S.hourShown = hour; return hourIntro(hour); }
    spawnNext();
  }
  function hourIntro(hour) {
    S.visitor = null; opt('setBreath', 0); S.hourInfo = { hour };
    setPhase('hour', 1.6); sfx('clock', { vol: 0.7 }, 'tick'); opt('ambience', 'casa');
  }

  // ---------- atmosfera: un evento alla volta, rado, più fitto quando la tensione sale ----------
  const ATMO = { power: 5.5, timer: 4.2, upstairs: 4.6, intercom: 2.4, clock: 4, candle: 2.6, thunder: 2.6, coats: 3.4, lurker: 2.8, handle: 4.4, slot: 4.2, shadow: 3.4 };
  const EMPTY_ONLY = ['handle', 'slot', 'shadow'];
  function tension() { return clamp(curHour() / 5 * 0.6 + (S.night - 1) * 0.2 + (C.lives - S.lives) * 0.1, 0, 1); }
  function startAtmo(kind) {
    const a = S.atmo = { kind, t: 0, dur: ATMO[kind], seed: Math.random(), m0: Math.min(S.done, C.hours * C.visitorsPerHour) * (60 / C.visitorsPerHour) };
    S.lastAtmo = kind; const d = a.dur;
    if (kind === 'power') { sfx('flicker', {}); later(0.36, () => sfx('powerDown', {})); later(d - 0.12, () => sfx('powerUp', {})); }
    if (kind === 'timer') { later(d * 0.1, () => sfx('switch', { pan: 0.1, dist: 2 })); later(d * 0.86, () => sfx('switch', { pan: 0.1, dist: 2, rate: 1.1 })); }
    if (kind === 'upstairs') for (let i = 0; i < 7; i++) later(i / 1.7, () => { sfx('stepWood', { pan: -0.7 + i * 0.23, vol: 0.55, dist: 3, rate: 0.85 }); S.shake = Math.max(S.shake, 0.08); });
    if (kind === 'intercom') sfx('buzz', { pan: 0.5 });
    if (kind === 'clock') { sfx('clock', { rate: 0.6 }); later(1.2, () => sfx('clock', { rate: 0.45, vol: 0.8 })); }
    if (kind === 'candle') later(d * 0.4, () => sfx('candleOut', { pan: 0.5, vol: 0.5 }));
    if (kind === 'thunder') sfx('thunder', { delay: 0.5 });
    if (kind === 'coats') { sfx('cloth', { pan: -0.6, vol: 0.5 }); later(1.4, () => sfx('cloth', { pan: -0.6, vol: 0.4, rate: 0.9 })); }
    if (kind === 'lurker') later(0.5, () => sfx('breath', { pan: -0.7, vol: 0.5 }));
    if (kind === 'slot') { sfx('doorCreak', { rate: 1.5, vol: 0.45 }); later(1.2, () => sfx('scratch', { vol: 0.5 })); }
  }
  function atmoPool(empty) {
    let pool = empty ? ['slot', 'shadow'] : ['power', 'timer', 'upstairs', 'intercom', 'clock', 'candle', 'thunder', 'thunder'];
    if (empty && (curHour() >= 3 || S.night > 1)) pool.push('handle', 'handle');           // dalle tre in poi la maniglia prova da sola
    if (!empty && souls() > 0) pool.push('coats');
    if (!empty && S.roster.some(m => m.mimic)) pool.push('lurker', 'lurker', 'lurker');      // c'è qualcuno di troppo in casa
    pool = pool.filter(k => k !== S.lastAtmo);
    return pool;
  }
  function atmoDone() { S.atmo = null; S.atmoNext = S.time + (24 - 13 * tension()) * rnd(0.8, 1.3); }
  function lullDue() {         // una pausa a pianerottolo vuoto, ogni tanto
    let kind = S.forceAtmo && EMPTY_ONLY.includes(S.forceAtmo) ? S.forceAtmo : null;
    if (!kind && (S.atmo || S.time < S.atmoNext - 3 || Math.random() > 0.55 || S.special.length)) return false;
    if (!kind) kind = pick(atmoPool(true)); else S.forceAtmo = null;
    S.visitor = null; S.lulled = true; startAtmo(kind); setPhase('lull', ATMO[kind] + 0.7); return true;
  }
  function atmoTick(dt) {
    if (S.atmo) { S.atmo.t += dt; if (S.atmo.t >= S.atmo.dur) atmoDone(); return; }
    const v = S.visitor; if (v && v.scn) return;
    const ok = (S.phase === 'decide' && v && !v.boss && S.pt > 0.8 && S.timer > 3.2) || (S.phase === 'arrive' && v && !v.boss);
    if (!ok) return;
    if (S.forceAtmo && !EMPTY_ONLY.includes(S.forceAtmo) && ATMO[S.forceAtmo]) { const k = S.forceAtmo; S.forceAtmo = null; return startAtmo(k); }
    if (S.time >= S.atmoNext) { const pool = atmoPool(false); if (pool.length) startAtmo(pick(pool)); }
  }

  // ---------- decisioni ----------
  function act(kind) {
    if (S.phase === 'lineup') return lineupAct(kind);
    if (S.phase === 'rare' && S.rare.pressed == null && VE.RARE[S.rare.id].key && S.pt > 0.6 && S.pt < S.pdur - 1.2) { S.rare.pressed = 0; buzz(50); sfx('boardHit', {}, 'slam'); sfx('crack', { delay: 0.05, rate: 1.3 }); S.shake = 0.5; return; }
    if (S.phase !== 'decide' || S.pt < 0.12) return;
    const v = S.visitor;
    if (v.boss) {
      if (kind === 'apri') return resolve('apri');
      if (slipActive(v)) {
        v.hits++; buzz([35, 60, 35]); sfx('boardHit', {}, 'slam'); sfx('boardHit', { delay: 0.18, vol: 0.8 }); S.shake = 0.6; S.hitFx = 0.35; auMon('retreat');
        v.slipAt = S.pt + rnd(0.9, 1.6);
        if (v.hits <= 3) S.planks.push({ t: 0, h: [1.1, 1.3, 1.87][(v.hits - 1) % 3] });
        if (v.clou) window.DoniLive.clou.pct(0.05); else if (v.hits >= C.bossHits) resolve('sbarra');
      } else { S.timer = Math.max(0.05, S.timer - 1.2); S.early = 0.6; sfx('doorShake', { vol: 0.8 }, 'tick'); S.shake = 0.25; }
      return;
    }
    resolve(kind);
  }
  function member(v) { return { user: v.user, mimic: v.mimic, seq: v.seq, boss: v.boss, tell: v.tell, look: v.look, cardName: v.cardName }; }

  function barDoor() {        // asse sollevata, appoggiata, inchiodata
    S.planks.push({ t: 0 }); S.act = { kind: 'sbarra', t: 0 };
    if (NEWAU()) { sfx('cloth', { vol: 0.4 }); sfx('boardDrop', { delay: 0.42 }); sfx('boardHit', { delay: 0.64 }); sfx('boardHit', { delay: 0.86, rate: 0.94 }); } else opt('slam');
    later(0.42, () => { S.shake = Math.max(S.shake, 0.35); }); later(0.64, () => { buzz(30); S.shake = Math.max(S.shake, 0.5); }); later(0.86, () => { buzz(30); S.shake = Math.max(S.shake, 0.55); });
  }
  function openDoor() {       // maniglia, catenella, anta
    S.act = { kind: 'apri', t: 0 }; later(0.25, () => opt('ambience', 'scale'));
    if (NEWAU()) { sfx('lock', { vol: 0.7 }); sfx('handle', { delay: 0.05 }); sfx('chain', { delay: 0.1 }); sfx('doorOpen', { delay: 0.22 }); } else opt('creak');
  }
  // cinque coreografie di spavento: attesa/silenzio, colpo, tenuta viva, buio
  const SCARES = { rush: 1, empty: 1, glass: 1, morph: 1, inside: 1 };
  const SCAREMAX = 4.1, scareClock = (sc) => (sc.L0 > 0 && sc.k < 1 ? (S.pt < sc.lead ? S.pt / sc.k : S.pt - sc.lead + sc.L0) : S.pt);      // la messa in scena legge questo orologio: l'attesa si accorcia, lo scatto resta a velocità vera
  function startScare(v, timeout) {
    const mon = !!(window.VScene && window.VScene.monsters);
    let pool = timeout ? ['glass', 'rush', 'glass'] : ['rush', 'empty', 'morph', 'inside'];
    if (pool.length > 1) pool = pool.filter(k => k !== S.lastScare);
    let kind = mon ? pick(pool) : 'rush';
    if (S.forceScare && SCARES[S.forceScare] && mon) kind = S.forceScare;
    if (v.scn && mon) kind = 'scn'; else S.lastScare = kind;
    const f = v.form || { id: '' }, seen = S.scareVar[f.id];      // i due scatti di ogni mostro si alternano; chi si affaccia preferisce il secondo (di lato, dal basso, dall'alto)
    const vi = S.forceVar != null ? S.forceVar : seen == null ? (kind === 'empty' || kind === 'inside' ? 1 : Math.random() < 0.5 ? 1 : 0) : 1 - seen; S.scareVar[f.id] = vi;
    // tutto si misura sulla recita del mostro (tempi della libreria): attesa prima dello scatto + scatto + presenza al viso, mai oltre 4 s
    // chi si è già fatto vedere (porta vuota, trasformazione, dentro casa, vetro) salta il momento in cui ti nota
    const T = (f.tempi && f.tempi[vi]) || { windup: 0.35, beat: 0.7, attack: 0.9, hold: 1.1, exit: 2.2 }, skip = kind === 'rush' || kind === 'scn' ? 0 : T.windup, att = T.hold - skip, tail0 = T.exit - T.hold + 0.2;
    const leadOf = (k) => ({ rush: Math.max(0.95 - att, 0.45), empty: 2.35, glass: 1.4 - att, morph: 2.33, inside: 2.2, scn: v.scn ? VE.SCN[v.scn].lead : 0 }[k]);
    const room = (tail) => SCAREMAX - att - tail; if (mon && kind !== 'scn' && !S.forceScare && leadOf(kind) > 0 && room(0.9) < leadOf(kind) * 0.55) kind = S.lastScare = timeout ? 'glass' : 'rush';
    const L0 = mon ? leadOf(kind) : 0, tail = Math.max(Math.min(tail0, 0.9), Math.min(tail0, SCAREMAX - att - L0 * 0.8)), lead = L0 > 0 ? clamp(room(tail), Math.min(0.28, L0), L0) : L0, hit = mon ? lead + att : 0.1;
    const sc = S.scare = { kind, hit, att, lead, k: L0 > 0 ? lead / L0 : 1, L0, var: vi ? 'lunge2' : 'lunge', skip, dur: mon ? hit + tail : 0.95, timeout, mon, beat: mon ? { start: Math.max(0, L0), windup: L0 + T.windup - skip, beat: L0 + T.beat - skip, attack: L0 + T.attack - skip } : null };
    setPhase('scare', sc.dur); S.atmo = null;
    if (v.scn) S.act = null; else if (!timeout) openDoor(); else sfx('doorShake', { vol: 0.9 });
    const hitFx = () => { buzz([90, 40, 220]); auScare(kind); S.shake = 1.2; S.hitFx = 0.3; if (!((Au.sfx && Au.sfx.own) || []).includes(f.id)) later(0.7, () => sfx('breathClose', { vol: 0.7 })); };
    if (!mon) { opt('scare'); S.shake = 1.2; return; }
    S.shake = 0.3;
    if (kind === 'scn') { sfx('reverse', { vol: 0.6, rate: 0.85 }); later(Math.max(0, sc.hit - sc.att - 0.3), () => { sfx('doorSlam', { vol: 0.7 }, 'slam'); auMon('reveal'); S.shake = Math.max(S.shake, 0.3); }); }
    if (kind === 'rush') { sfx('reverse', { vol: 0.7 }); if (timeout) later(Math.max(0, sc.hit - sc.att - 0.05), () => sfx('doorSlam', {}, 'slam')); }
    if (kind === 'empty') { later(0.9 * sc.k, () => sfx('wind', { vol: 0.35 })); later(Math.max(0.1, sc.hit - sc.att - 1.3 * sc.k), () => { sfx('whisper', { pan: 0.6 }); auMon('breath', { pan: 0.6 }); }); }
    if (kind === 'glass') { later(0.1, () => { sfx('glassHand', {}); sfx('crack', { delay: 0.05 }); S.shake = 0.6; }); later(0.75, () => sfx('crack', { rate: 1.2, vol: 0.7 })); later(sc.hit - 0.12, () => sfx('doorSlam', {}, 'slam')); }
    if (kind === 'morph') { for (const d of [0.95, 1.3, 1.62, 1.85]) later(d * sc.k, () => { sfx('crack', { rate: 0.7 + Math.random() * 0.3, vol: 0.7 }); S.shake = Math.max(S.shake, 0.2); }); later(1.15 * sc.k, () => sfx('breathClose', { vol: 0.5, rate: 0.7 })); later(sc.hit - sc.att, () => auMon('reveal')); }
    if (kind === 'inside') { later(0.9 * sc.k, () => sfx('wind', { vol: 0.3 })); later(1.3 * sc.k, () => sfx('doorClose', {})); later(1.75 * sc.k, () => sfx('lock', {})); later(sc.hit - sc.att - 0.2, () => sfx('breathClose', { vol: 0.6, pan: -0.4 })); }
    later(sc.hit, hitFx);
  }

  function resolve(kind) {
    const v = S.visitor; let r;
    opt('setBreath', 0); opt('setTension', 0);
    v.leaveT0 = v.t; if (v.scn) beds(null);
    if (v.clou) { window.DoniLive.clou.end(); if (kind === 'sbarra') { S.lives = C.lives; S.lantern = 100; } }
    else if (!v.boss && window.DoniLive && S.votes.pick) window.DoniLive.votes(S.votes.pick.map((p) => ({ u: p.u, ok: p.a === !v.mimic })));
    if (v.scn === 'ritorno' && !v.mimic) {       // il falso era quello in casa
      S.roster = S.roster.filter((m) => m !== v.of);
      if (kind === 'apri') { S.roster.push(v.of); S.lives = Math.min(C.lives, S.lives + 1); S.lantern = clamp(S.lantern + 25, 0, 100); openDoor(); later(0.55, () => { auMon('reveal'); S.shake = 0.3; }); later(1.9, () => { sfx('doorClose', {}); opt('ambience', 'casa'); }); S.result = { type: 'saved', who: 'heart', good: true }; v.outcome = 'saved'; return setPhase('result', 3.3); }
      S.lives--; if (MOB) S.lantern = clamp(S.lantern - C.lantern.wrong, 0, 100); S.result = { type: 'breach', who: 'mask', good: false, timeout: kind === 'timeout' }; v.outcome = 'breach'; return startScare(v, kind === 'timeout');
    }
    if (v.mimic) {
      if (kind === 'sbarra') {
        r = { type: 'repelled', who: 'mask', good: true };
        if (!v.boss) barDoor(); else if (MOB) { S.lantern = clamp(S.lantern + 20, 0, 100); S.lives = Math.min(C.lives, S.lives + 1); }      // respinto il boss: una candela torna accesa
        v.leaveKind = v.boss ? 'back' : pick(['still', 'back', 'drop', 'walk', 'back', 'drop']);
        if (S.forceLeave && !v.boss) v.leaveKind = S.forceLeave; if (v.scn) v.leaveKind = 'still';
        S.lantern = clamp(S.lantern + C.lantern.correctBonus, 0, 100);
        if (v.leaveKind === 'drop') later(1.75, () => sfx('drag', { vol: 0.6 }));
        if (v.leaveKind === 'still' || v.leaveKind === 'back') later(2.75, () => sfx('switch', { vol: 0.7 }));
      } else {
        r = { type: 'breach', who: 'mask', good: false, timeout: kind === 'timeout' };
        S.lives--; if (!v.clou) S.roster.push(member(v)); if (MOB) S.lantern = clamp(S.lantern - C.lantern.wrong, 0, 100);
        S.result = r; v.outcome = r.type; startScare(v, kind === 'timeout'); return;
      }
    } else {
      if (kind === 'apri') {
        r = { type: 'saved', who: 'heart', good: true };
        S.roster.push(member(v)); S.runSaved++; if (v.scn === 'coppia') { S.roster.push(member(Object.assign({}, v, { user: v.twin.user, look: v.twin.look, cardName: v.twin.user.name }))); S.runSaved++; }
        S.openFx = 1; openDoor(); S.lantern = clamp(S.lantern + C.lantern.correctBonus, 0, 100);
        later(1.75, () => { sfx('doorClose', {}); opt('ambience', 'casa'); }); later(1.6, () => sfx('cloth', { pan: -0.5 }));
        if (v.user.real) bump(store.saved, v.user, 1);
        if (souls() > store.record.souls) { store.record = { souls: souls(), night: S.night, clock: clockStr() }; persist(); }
      } else {
        r = { type: kind === 'timeout' ? 'left' : 'lost', who: 'broken', good: false, timeout: kind === 'timeout' };
        if (kind === 'sbarra') barDoor();
        v.leaveKind = v.scn ? 'still' : 'walk';
        if (MOB) S.lantern = clamp(S.lantern - C.lantern.wrong, 0, 100);
        S.lives--; later(kind === 'sbarra' ? 1.0 : 0.2, () => sfx('candleOut', {}, 'sting')); S.shake = 0.5;
      }
    }
    v.outcome = r.type; S.result = r; setPhase('result', r.type === 'saved' ? (v.scn === 'coppia' ? 3.9 : v.scn ? 3.3 : 2.9) : v.leaveKind === 'walk' ? 6 : 3.6);
  }

  function endRound() {
    const v = S.visitor;
    if (MOB && v && S.result) { S.streak = S.result.good ? (S.streak || 0) + 1 : 0; if (S.streak >= (S.night === 1 ? 4 : 8 + 2 * S.night)) { S.streak = 0; if (S.lives < C.lives && S.lives > 0) { S.lives++; sfx('matchLight', { pan: 0.5 }); } } }      // da soli: una bella serie di scelte giuste riaccende una candela
    if (v && !v.extra) S.done++; if (v && v.scn) { S.veil = 1; beds(null); }
    S.seq++; S.visitor = null; S.planks = []; S.crack = 0; S.scare = null;
    if (S.lives <= 0) return gameOver();
    const hidden = S.roster.find(m => m.mimic && m.seq <= S.seq - 2);
    if (hidden) { if (S.checks < 3) return startLineup(hidden); S.roster = S.roster.filter((m) => m !== hidden); }
    nextStep();
  }

  // ---------- controllo nel rifugio: i sospetti sfilano uno alla volta, stessi due tasti ----------
  // APRI = resta dentro, SBARRA = buttato fuori. Un solo tentativo: si chiude al primo "fuori".
  function startLineup(m) {
    S.checks = (S.checks || 0) + 1;
    const humans = S.roster.filter(x => !x.mimic).sort(() => Math.random() - 0.5).slice(0, 2);
    const suspects = humans.concat([m]).sort(() => Math.random() - 0.5);
    S.lineup = { mimic: m, suspects, i: -1, res: null, fig: null, victim: null };
    sfx('doorCreak', { vol: 0.5 }); nextSuspect();
  }
  function nextSuspect() {
    const Lp = S.lineup; Lp.prev = Lp.fig; Lp.i++;
    if (Lp.i >= Lp.suspects.length) return lineupResolve(null);
    const m = Lp.suspects[Lp.i];
    Lp.fig = { user: m.user, mimic: m.mimic, tell: m.tell, look: m.look || Art.randomLook(), cardName: m.cardName || m.user.name, boss: m.boss, t: rnd(0, 5), zones: null };
    Lp.glitchAt = rnd(1.15, 1.6); Lp.glitchDur = Math.max(0.55, 0.85 - 0.06 * S.night);
    S.timer = S.timerMax = C.timer.lineup + 0.8; setPhase('lineup', 0);
    if (AUTOPLAY) S.ai = { at: rnd(1.9, 3), action: Math.random() < 0.75 ? (m.mimic ? 'sbarra' : 'apri') : (m.mimic ? 'apri' : 'sbarra') };
  }
  function lineupGlitch() { const Lp = S.lineup; return !!Lp && S.phase === 'lineup' && S.pt >= Lp.glitchAt && S.pt < Lp.glitchAt + Lp.glitchDur; }
  function lineupAct(kind) {
    if (S.phase !== 'lineup' || S.pt < 0.25) return;
    if (kind === 'sbarra') { sfx('doorSlam', {}, 'slam'); lineupResolve(S.lineup.suspects[S.lineup.i]); }
    else { sfx('clock', { vol: 0.7 }, 'tick'); nextSuspect(); }
  }
  function lineupResolve(thrown) {
    const Lp = S.lineup;
    if (thrown && thrown === Lp.mimic) {
      S.roster = S.roster.filter(x => x !== Lp.mimic);
      Lp.res = { ok: true, who: 'mask', user: Lp.mimic.user }; sfx('lock', { vol: 0.5 }, 'chime'); S.lantern = clamp(S.lantern + 10, 0, 100);
    } else {
      let victim = thrown;
      if (!victim) { const humans = S.roster.filter(x => !x.mimic); victim = humans.length ? pick(humans) : null; }
      if (victim) { S.roster = S.roster.filter(x => x !== victim); Lp.victim = victim; Lp.res = { ok: false, who: 'broken', user: victim.user }; }
      else { S.lives--; Lp.res = { ok: false, who: 'broken', user: null, candle: true }; }
      sfx('candleOut', {}, 'sting'); S.shake = 0.5;
    }
    Lp.res.thrown = !!thrown;
    setPhase('lineupResult', Lp.res.ok && window.VScene && window.VScene.monsters ? 3.1 : 2.2);
  }

  // ---------- fine notte / fine partita ----------
  function dawn() {
    S.visitor = null; opt('setBreath', 0); opt('dawn'); opt('ambience', 'casa');
    if (souls() > store.record.souls) { store.record = { souls: souls(), night: S.night, clock: '06:00' }; persist(); }
    setPhase('dawn', C.dawnSec);
  }
  function gameOver() {
    S.over = { clock: clockStr(), night: S.night, souls: souls(), saved: S.runSaved };
    if (MOB && S.runSaved > (store.best || 0)) { store.best = S.runSaved; persist(); }
    S.visitor = null; S.lineup = null; opt('setBreath', 0); opt('setTension', 0); sfx('candleOut', {}, 'sting');
    flushStore(); setPhase('gameover', C.restartSec);
  }

  // ---------- eventi live ----------
  function cleanUser(u) {
    u = u && typeof u === 'object' ? u : {};
    let name = String(u.name == null ? '' : u.name).replace(/[\u0000-\u001f\u007f]/g, '').trim().slice(0, 26);
    if (!name) name = 'guest';
    const avatar = typeof u.avatar === 'string' && /^(https?:\/\/|data:image\/)/i.test(u.avatar) ? u.avatar : null;
    return { id: String(u.id == null ? name : u.id).slice(0, 64), name, avatar, real: true };
  }
  function enqueue(u) {
    if (S.queue.length >= C.queueMax || inRoster(u.id)) return;
    if (S.queue.some(q => q.id === u.id) || (S.visitor && S.visitor.user.id === u.id)) return;
    S.queue.push(u);
  }
  function applySabotage(kind) {
    if (kind === 'gust') { S.lantern = clamp(S.lantern - C.lantern.gust, 0, 100); sfx('wind', {}, 'gust'); S.shake = 0.4; return 'wind'; }
    if (kind === 'halve') {
      if (S.phase === 'decide' && S.visitor && !S.visitor.boss) { S.timer = Math.max(1.2, S.timer / 2); S.visitor.halved = true; }
      else S.halveNext = true;
      sfx('clock', { vol: 0.7 }, 'tick'); return 'hourglass';
    }
    S.special.push({ double: true }); knocks(2); return 'double';
  }
  // doni collegati a un effetto preciso (doni.json, tramite il ponte); il cartellino con chi l'ha mandato lo mostra live-kit/doni.js
  function applyDono(u, fx, n) {
    if (fx === 'candela' && S.lives < C.lives) { S.lives = Math.min(C.lives, S.lives + n); sfx('matchLight', { pan: 0.5 }, 'blip'); }
    else if (fx === 'olio' || fx === 'candela') { S.lantern = clamp(S.lantern + C.lantern.oil * n, 0, 100); sfx('gift', { vol: 0.6 }, 'blip'); }
    else if (fx === 'lampo') { S.flashT = C.flashSec; sfx('switch', {}, 'flash'); }
    else if (fx === 'sabotaggio') { applySabotage(S.forceSabotage || pick(['gust', 'halve', 'double'])); S.forceSabotage = null; }
    else if (fx === 'raro' || fx === 'padrone') { for (let i = 0; i < Math.min(3, n); i++) S.rariDono.push(fx); S.rareSeq = -1; S.shake = Math.max(S.shake, 0.3); sfx('gift', { vol: 0.6 }, 'blip'); }
    else { S.special.unshift({ boss: true, user: u }); if (S.special.length > 12) S.special.length = 12; sfx('boom', {}, 'boom'); }
  }
  function handleLiveEvent(evt) {
    if (MOB) return;
    try {
      if (!evt || typeof evt !== 'object' || typeof evt.type !== 'string') return;
      if (evt.type === 'setup') { if (window.DoniLive) window.DoniLive.setup(evt); return; }
      const u = cleanUser(evt.user);
      switch (evt.type) {
        case 'comment': {
          enqueue(u);
          const text = String(evt.text || '').toLowerCase();
          if (window.DoniLive) window.DoniLive.voice(u);
          if (S.phase === 'decide' && S.visitor && S.visitor.clou) {      // nella sfida ogni 'close' e' un colpo, al massimo uno ogni 2 secondi a testa
            const m = S.visitor.colpi = S.visitor.colpi || {};
            if (/chiud|sbarr|\bclose\b|\block\b/.test(text) && !(S.time - m[u.id] < 2)) { m[u.id] = S.time; window.DoniLive.clou.hit(5); S.shake = Math.max(S.shake, 0.12); }
          } else if (S.phase === 'decide' && !S.votes.users.has(u.id)) {
            const a = /\bapr[ia]|\bopen\b/.test(text), c = /chiud|sbarr|\bclose\b|\block\b/.test(text);
            if (a !== c) { S.votes.users.add(u.id); (S.votes.pick = S.votes.pick || []).push({ u, a }); if (a) S.votes.a++; else S.votes.c++; }
          }
          break;
        }
        case 'like': {
          const n = clamp(Number(evt.count) || 1, 1, 100000);
          S.lantern = clamp(S.lantern + Math.min(C.lantern.maxPerLikeEvent, n * C.lantern.perLike), 0, 100);
          S.likePulse = 1;
          if (window.DoniLive && window.DoniLive.like(n) && S.rariDono.length < 2) { S.rariDono.push('raro'); S.rareSeq = -1; sfx('gift', { vol: 0.6 }, 'blip'); }
          break;
        }
        case 'gift': {
          const total = clamp(Math.round((Number(evt.diamonds) || 0) * (Number(evt.count) || 1)), 0, 1e7);
          if (total < C.gifts.oilMin) break;
          bump(store.gifters, u, total);
          const dono = window.DoniLive ? window.DoniLive.gift(evt) : '', n = Math.max(1, Number(evt.count) | 0);
          if (dono) { if (S.phase === 'title' || S.phase === 'gameover') { donoPend.push({ u, fx: dono, n }); if (donoPend.length > 40) donoPend.shift(); } else applyDono(u, dono, n); break; }
          let fx, kind = 'gift';
          if (total >= C.gifts.bossMin) { S.special.unshift({ boss: true, user: u }); fx = 'boss'; kind = 'boss'; sfx('boom', {}, 'boom'); }
          else if (total >= C.gifts.sabotageMin) { fx = applySabotage(S.forceSabotage || pick(['gust', 'halve', 'double'])); kind = 'boss'; }
          else if (total >= C.gifts.flashMin) { S.flashT = C.flashSec; fx = 'bolt'; sfx('switch', {}, 'flash'); }
          else { S.lantern = clamp(S.lantern + C.lantern.oil, 0, 100); fx = 'drop'; sfx('gift', { vol: 0.6 }, 'blip'); }
          if (total >= (C.gifts.rareMin || 100) && Math.random() < 0.5) S.wantRare = true;       // un regalo grande può far succedere qualcosa di raro
          S.forceSabotage = null;
          banner(u, ['gift', fx], kind);
          break;
        }
        case 'follow': case 'share':
          S.lantern = clamp(S.lantern + C.lantern[evt.type], 0, 100);
          banner(u, [evt.type === 'follow' ? 'plus' : 'share', 'flame'], 'info'); sfx('gift', { vol: 0.6 }, 'blip'); break;
        default: break;
      }
    } catch (e) { /* un evento malformato non deve fermare il gioco */ }
  }

  // ---------- update ----------
  function update(dt) {
    S.time += dt; S.pt += dt;
    if (window.DoniLive && !MOB) {
      const D = window.DoniLive, b = S.visitor; D.buio(/^(scare|hour|dawn|gameover)$/.test(S.phase));      // spaventi e orologio a schermo pulito
      
      if (D.clou.on && S.phase !== 'decide') D.clou.end();
      if (b && b.dono && /^(knock|decide)$/.test(S.phase)) D.tag(b.user, 0.5 + Math.sin(b.t * 1.25) * 0.03, 0.455, 1.25);      // il boss porta nome e foto di chi l'ha mandato
    }
    const fast = S.bannerQueue.length > 0;                 // al massimo 2 banner; se altri aspettano durano meno
    for (const b of S.banners) { b.t += dt; if (fast && b.t > 2.0 && b.t < 4.2) b.t = 4.2; }
    S.banners = S.banners.filter(b => b.t < 3.2);
    while (S.banners.length < 1 && S.bannerQueue.length) S.banners.push(S.bannerQueue.shift());
    S.shake = Math.max(0, S.shake - dt * 2.2); S.likePulse = Math.max(0, S.likePulse - dt * 2); S.early = Math.max(0, S.early - dt); S.hitFx = Math.max(0, (S.hitFx || 0) - dt); S.knockFx = Math.max(0, (S.knockFx || 0) - dt * 1.6);
    S.flashT = Math.max(0, S.flashT - dt); S.openFx = Math.max(0, S.openFx - dt * 0.8);
    for (const k in pressFx) pressFx[k] = Math.max(0, pressFx[k] - dt * 2.6);
    for (const p of S.planks) p.t += dt; S.veil = Math.max(0, (S.veil || 0) - dt / 0.5); S.scnKn = Math.max(0, (S.scnKn || 0) - dt * 1.4);
    if (S.act) S.act.t += dt;
    if (S.cues.length) { const due = S.cues.filter(c => c.at <= S.time); if (due.length) { S.cues = S.cues.filter(c => c.at > S.time); for (const c of due) if (c.run === S.runs && c.seq === S.seq) c.fn(); } }
    atmoTick(dt);
    const active = ['arrive', 'lull', 'knock', 'decide', 'result', 'lineup', 'lineupResult', 'hour', 'scare', 'rare'].includes(S.phase);
    if (active) S.lantern = clamp(S.lantern - C.lantern.decayPerSec * (MOB ? 1 + 0.1 * curHour() + 0.12 * (S.night - 1) : 1) * dt, MOB ? C.lantern.floor : 0, 100);
    const v = S.visitor;
    if (v) { v.t += dt; if (v.twin) v.twin.t += dt; }
    if (S.lineup && S.lineup.fig) { S.lineup.fig.t += dt; if (S.lineup.prev) S.lineup.prev.t += dt; }

    switch (S.phase) {
      case 'title': if ((AUTOPLAY || DEMO) && S.pt > 1.5) startRun(); break;
      case 'hour': if (S.pt >= S.pdur) spawnNext(); break;
      case 'rare': rareTick(dt); break;
      case 'arrive': if (v.scn ? S.pt >= S.pdur : v.arrived || S.pt >= (window.VScene ? 9 : S.pdur)) beginKnock(); break;      // finisce quando i passi sono arrivati alla porta
      case 'lull': if (S.pt >= S.pdur) nextStep(); break;
      case 'knock': v.knockAnim = Math.max(0, 1 - S.pt / S.pdur); if (S.pt >= S.pdur) beginDecide(); break;
      case 'decide': {
        S.timer -= dt; if (v.clou && window.DoniLive.clou.hp <= 0) { resolve('sbarra'); break; }
        const f = 1 - S.timer / S.timerMax; opt('setTension', f);
        if (f > 0.3 && S.time >= S.hbNext) { sfx('heart', { vol: 0.35 + 0.65 * f }, null); if (!NEWAU()) opt('heartbeat', f); S.hbNext = S.time + (1.05 - 0.72 * f); }
        if (!v.boss && S.pt >= S.knockNext) { if (v.scn) scnKnock(v, f > 0.7); else knockAt(v, f > 0.7); S.knockNext = S.pt + (4.6 - 2.2 * f); }
        if (v.boss && S.pt >= v.slipAt + v.slipDur) v.slipAt = S.pt + rnd(0.8, 1.7);
        if (v.mimic && !v.boss && !v.whisp && S.pt > 2.2 && Math.random() < dt * 0.25) { v.whisp = true; sfx(Math.random() < 0.5 ? 'scratch' : 'whisper', { dist: 1.5, vol: 0.5, pan: -0.1 }); }
        if (v.boss) S.crack = clamp(f * 1.15 - v.hits * 0.12, 0, 1);
        if (AUTOPLAY && S.ai) {
          if (S.ai.boss) {
            if (slipActive(v) && S.ai.handled !== v.slipAt) { S.ai.handled = v.slipAt; S.ai.pressAt = Math.random() < 0.78 ? S.pt + rnd(0.12, 0.3) : -1; }
            if (S.ai.pressAt > 0 && S.pt >= S.ai.pressAt) { S.ai.pressAt = -1; press('sbarra'); }
            else if (Math.random() < dt * 0.12) press('sbarra');
          } else if (S.pt >= S.ai.at) { const a = S.ai.action; S.ai = null; press(a); }
        }
        if (S.phase === 'decide' && S.timer <= 0) resolve('timeout');
        break;
      }
      case 'scare':
        if (S.scare && S.scare.kind === 'glass') S.crack = clamp(S.pt < 0.1 ? 0 : 0.55 + S.pt * 0.4, 0, 1);
        if (S.pt >= S.pdur) { setPhase('result', 2.6); sfx('candleOut', {}, 'sting'); opt('ambience', 'casa'); } break;
      case 'result': if (S.pt >= S.pdur || (v && v.gone && S.pt > 2.6)) endRound(); break;
      case 'lineup': {
        S.timer -= dt; const Lp = S.lineup;
        if (S.pt >= Lp.glitchAt + Lp.glitchDur) Lp.glitchAt = S.pt + rnd(0.5, 0.9);
        if (AUTOPLAY && S.ai && S.pt >= S.ai.at) { const a = S.ai.action; S.ai = null; press(a); }
        if (S.phase === 'lineup' && S.lineup === Lp && S.timer <= 0) nextSuspect();   // tempo scaduto = resta dentro
        break;
      }
      case 'lineupResult': if (S.pt >= S.pdur) { S.lineup = null; nextStep(); } break;
      case 'dawn':
        if (S.pt >= S.pdur) { S.night++; S.done = 0; S.hourShown = -1; S.lives = Math.min(C.lives, S.lives + 1); S.history = []; planScenari(); if (MOB) soloPlan(); nextStep(); }
        break;
      case 'gameover': if (S.pt >= S.pdur && !MOB) startRun(); break;
    }
  }

  // ================= RENDERING =================
  // Lo schermo è quasi solo la scena 3D (canvas WebGL sotto). Qui sopra, sul canvas 2D 1080x1920, restano
  // pochissimi segni sottili e poco opachi: il nome di chi bussa, una riga per i regali, due glifi di aiuto
  // che spariscono dopo i primi turni, un numero piccolo per le anime. Niente barre, cornici o pannelli.
  const FONT = '"Helvetica Neue","Arial Narrow","Liberation Sans Narrow","Nimbus Sans Narrow",Arial,sans-serif';
  const INK = '#e8e2d0';
  const pressFx = { apri: 0, sbarra: 0 };
  let hintDecide = 3, hintLineup = 1, hintA = 0;
  let A = null, K = W / 480, darkNow = 0;
  const DEF = { handle: [354, 430, 80], bar: [64, 444, 80], name: [240, 560], souls: [40, 180] };
  function txt(s, x, y, size, alpha, align, color, maxW) {
    if (alpha <= 0.005) return 0;
    ctx.save(); ctx.globalAlpha = Math.min(1, alpha); ctx.font = `300 ${size}px ${FONT}`;
    let w = ctx.measureText(s).width * 0.9;
    if (maxW && w > maxW) { size = Math.max(14, Math.floor(size * maxW / w)); ctx.font = `300 ${size}px ${FONT}`; w = ctx.measureText(s).width * 0.9; }
    ctx.textAlign = align || 'center'; ctx.textBaseline = 'middle'; ctx.fillStyle = color || INK;
    ctx.shadowColor = 'rgba(0,0,0,0.7)'; ctx.shadowBlur = 8;
    ctx.translate(x, y); ctx.scale(0.9, 1); ctx.fillText(s, 0, 0); ctx.restore();
    return w;
  }
  function avatar(user, x, y, r, alpha, o) { ctx.save(); ctx.globalAlpha = alpha; Art.drawAvatar(ctx, user, x, y, r, Object.assign({ ring: 'rgba(0,0,0,0)' }, o || {})); ctx.restore(); }
  function line(pts, alpha, w, color) {
    ctx.save(); ctx.globalAlpha = alpha; ctx.strokeStyle = color || INK; ctx.lineWidth = w || 3; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
    ctx.beginPath(); pts.forEach((p, i) => i ? ctx.lineTo(p[0], p[1]) : ctx.moveTo(p[0], p[1])); ctx.stroke(); ctx.restore();
  }
  function glowAt(p, r, rgb, a) {
    if (a <= 0.004) return;
    const x = p[0] * K, y = p[1] * K, g = ctx.createRadialGradient(x, y, 4, x, y, r);
    g.addColorStop(0, `rgba(${rgb},${a})`); g.addColorStop(1, `rgba(${rgb},0)`);
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = g; ctx.fillRect(x - r, y - r, r * 2, r * 2); ctx.restore();
  }
  function darkness() { return 1 - S.lantern / 100; }
  function currentFigure() { return S.lineup && S.lineup.fig && (S.phase === 'lineup' || S.phase === 'lineupResult') ? S.lineup.fig : null; }
  function urgency() { return S.phase === 'decide' || S.phase === 'lineup' ? clamp(1 - S.timer / S.timerMax, 0, 1) : 0; }

  // Stato passato alla scena 3D; in cambio arrivano i punti proiettati (maniglia, spranga, nome, zone dei segni).
  function renderScene() {
    const v = S.visitor, insp = currentFigure(), sc = window.VScene;
    let appear = 0, tellOn = true;
    if (v) {
      const res = S.phase === 'result';
      if (v.boss) tellOn = slipActive(v) || res || S.phase === 'scare';
      v.appear = 1; v.tellOn = tellOn; v.hidden = res && v.outcome === 'breach';
      v.arr = S.phase === 'arrive' ? clamp(S.pt / S.pdur, 0, 1) : null;
      v.walkIn = res && v.outcome === 'saved' ? clamp((S.pt - 0.5) / 1.15, 0, 1) : null;
      v.leave = res && v.leaveKind ? { kind: v.leaveKind, k: clamp((S.pt - 0.75) / (S.pdur - 0.95), 0, 1), t0: v.leaveT0 } : null;
    }
    if (insp) { insp.tellOn = lineupGlitch() || (S.phase === 'lineupResult' && S.lineup.res.ok); const mon = !!sc && sc.monsters && S.phase === 'lineupResult' && S.lineup.res.ok;
      insp.reveal = mon; insp.appear = S.phase === 'lineup' || !(S.lineup.res && S.lineup.res.thrown) ? 1 : mon ? -clamp((S.pt - 1.35) / 0.7, 0.001, 1) : -1; }
    if (!sc) { A = null; return; }
    K = W / sc.RW;
    let flash = S.hitFx > 0 ? S.hitFx * 1.2 : 0;
    if (S.flashT > C.flashSec - 0.3) flash = Math.max(flash, (S.flashT - (C.flashSec - 0.3)) / 0.3 * 0.7);
    const SC = S.phase === 'scare' ? S.scare : null, breachRes = S.phase === 'result' && v && v.outcome === 'breach';      // un solo lampo per spavento (mai più di 3 al secondo)
    let dark = 0; darkNow = 0;
    if (SC && SC.mon) dark = clamp((S.pt - (SC.dur - 0.3)) / 0.25, 0, 1); else if (breachRes) dark = clamp(1 - (S.pt - 0.25) / 0.6, 0, 1);
    if (S.atmo && S.atmo.kind === 'lurker' && (S.atmo.t < 0.13 || S.atmo.dur - S.atmo.t < 0.13)) dark = 1;
    const D = v && v.scn && !breachRes ? VE.SCN[v.scn] : null, sOn = !!D && (S.phase !== 'arrive' || S.pt >= D.cut), rr = S.rare;
    if (D) { if (S.phase === 'arrive') dark = Math.max(dark, S.pt < D.cut ? Math.pow(clamp((S.pt - 0.15) / (D.cut - 0.25), 0, 1), 1.6) : clamp(1 - (S.pt - D.cut) / 0.5, 0, 1)); if (S.phase === 'result') dark = Math.max(dark, clamp((S.pt - (S.pdur - 0.4)) / 0.35, 0, 1)); }
    if (rr && VE.RARE[rr.id].cut) dark = Math.max(dark, clamp(1 - Math.abs(rr.t - 0.16) / 0.2, 0, 1), clamp((rr.t - rr.dur + 0.3) / 0.25, 0, 1));
    dark = Math.max(dark, S.veil || 0);
    darkNow = dark; const lv = v && v.leave, still = lv && !D && (lv.kind === 'still' || lv.kind === 'back') && lv.k > 0.74 && lv.k < 0.9;
    const kn = S.phase === 'knock' ? Math.abs(Math.sin(S.pt * 9)) * (v ? v.knockAnim : 0) : Math.abs(Math.sin((S.knockFx || 0) * 10)) * (S.knockFx || 0);
    const falseDawn = rr && rr.id === 'alba' ? clamp((rr.t - 0.5) / 2.4, 0, 1) * clamp((7.9 - rr.t) / 0.4, 0, 1) : 0;
    const mins = S.phase === 'dawn' ? 360 : falseDawn ? 360 : Math.min(S.done, C.hours * C.visitorsPerHour) * (60 / C.visitorsPerHour);
    A = sc.render({
      time: S.time, lantern: S.flashT > 0 ? 1 : S.lantern / 100, flash, shake: S.shake,
      visitor: S.phase === 'dawn' ? null : v, inside: insp, insidePrev: insp && S.lineup.prev, knock: kn, urgency: S.phase === 'decide' ? urgency() : 0,
      doorOpen: !!v && !breachRes && ((S.phase === 'result' && v.outcome === 'saved' && S.pt < 1.8) || (!!SC && (!SC.mon || (SC.kind === 'inside' ? S.pt < 1.25 * SC.k : SC.kind === 'glass' ? S.pt >= SC.hit - 0.14 : SC.kind === 'scn' ? (v.scn !== 'ritorno' || v.mimic) && S.pt >= SC.hit - SC.att - 0.3 : SC.timeout ? S.pt >= SC.hit - SC.att - 0.05 : true)))),
      doorSlam: !!SC && (SC.timeout || SC.kind === 'glass'), doorShake: SC && SC.timeout && S.pt < (SC.kind === 'glass' ? SC.hit - 0.14 : SC.hit - SC.att - 0.05) ? 1 : (v && v.boss && S.phase === 'decide' ? 0.25 : 0),
      planks: S.planks, scare: SC ? clamp(S.pt / 0.28, 0.01, 1) : 0, scareT: SC ? scareClock(SC) : 0, scareBeat: SC ? SC.beat : null, scareSkip: SC ? SC.skip : 0, scareKind: SC ? SC.kind : null, scareShut: !!SC && (SC.timeout || SC.kind === 'glass'), scareHit: SC ? (SC.mon ? SC.L0 + SC.att : SC.hit) : 0, scareAtt: SC ? SC.att : 0, scareVar: SC ? SC.var : null, quiet: ['title', 'hour', 'gameover', 'dawn'].includes(S.phase),
      scareLamp: SC && S.pt < SC.hit ? ({ empty: 0.8, morph: 0.6, glass: 0.45, inside: 0.75, scn: 0.7 }[SC.kind] || 0.55) : 0.5,
      prep: MOB ? ((S.lineup && S.lineup.mimic) || S.pendingLineup || { look: {} }).look.monster : null,
      act: S.act, atmo: S.atmo, dark, lampOff: !!still, crack: S.crack,
      lurker: S.atmo && S.atmo.kind === 'lurker' && S.atmo.t > 0.12 && S.atmo.dur - S.atmo.t > 0.12 ? S.roster.find(m => m.mimic) : null,
      coatNew: S.phase === 'result' && v && v.outcome === 'saved' ? S.pt - 1.6 : null,
      lives: S.lives + (SC && SC.mon ? 1 : 0), coats: S.roster.filter(m => !m.mimic).slice(0, S.phase === 'result' && v && v.outcome === 'saved' && S.pt < 1.6 ? -1 : undefined).map(m => (m.look && m.look.coat) || '#55565c'), clock: mins,
      dawn: S.phase === 'dawn' ? ease(S.pt / 3) : falseDawn,
      scn: sOn ? { id: v.scn, on: true, s: v.t - D.cut, ph: S.phase, pt: S.pt, knock: S.scnKn || 0, out: S.phase === 'result' ? (v.outcome === 'saved' ? 'saved' : v.outcome === 'repelled' ? 'repelled' : 'lost') : null, k: S.phase === 'result' ? clamp(S.pt / (S.pdur - 0.3), 0, 1) : 0 } : null, rare: rr, title: S.phase === 'title', bossCalm: S.phase !== 'decide'
    });
    for (const ev of A.ev || []) {          // cose che succedono nella scena e fanno rumore
      if (ev.mon) { try { if (typeof Au.monster === 'function') Au.monster(ev.mon, ev.n, { pan: 0, dist: S.phase === 'scare' ? 1 : 1.6, rate: ev.d && ev.d.heavy ? 0.9 : 1, st: ev.st, wait: ev.wait }); } catch (e) { /* audio non critico */ } if ((ev.n === 'hand' || ev.n === 'step') && v && v.boss) S.shake = Math.max(S.shake, ev.n === 'hand' ? 0.16 : 0.1); continue; }
      const far = v && v.arr != null ? 1 - v.arr : 0.5;
      if (ev === 'stair') sfx('stairs', { pan: 0.25, dist: 2 + far * 3, vol: 0.7 }); else if (ev === 'step') sfx('stepStone', { pan: 0.1, dist: 1 + far * 2, vol: 0.7 });
      else if (ev === 'stepIn') sfx('stepWood', { pan: 0.2, vol: 0.7 }); else if (ev === 'knock' || ev === 'knockHard') { buzz(ev === 'knock' ? 18 : 40); sfx(ev, { pan: -0.05, dist: 1, rate: 0.96 + Math.random() * 0.08 }); S.shake = Math.max(S.shake, ev === 'knock' ? 0.04 : 0.12); } else if (ev === 'hand') { sfx('glassHand', { pan: (Math.random() - 0.5) * 0.6 }); auMon('hand'); S.shake = Math.max(S.shake, 0.16); }
      else if (ev === 'handle') { sfx('handle', {}); sfx('doorShake', { delay: 0.12, vol: 0.5 }); } else if (ev === 'shut') sfx('doorClose', { vol: 0.5 }); else if (ev === 'bang') sfx('doorSlam', { vol: 0.5 });
    }
    const r3 = (z) => z && [z[0] * K, z[1] * K, z[2] * K];
    if (v && A.zones) v.zones = { head: r3(A.zones.head), hand: r3(A.zones.hand), mouth: r3(A.zones.mouth), shadow: r3(A.zones.shadow) };
    if (insp && A.inside) insp.zones = { head: r3(A.inside.head), hand: r3(A.inside.hand), mouth: r3(A.inside.mouth), shadow: r3(A.inside.shadow) };
  }
  function zoneOf(f) { if (!f.mimic || !TELLS[f.tell]) return null; return f.zones && f.zones[TELLS[f.tell].zone]; }
  function ring(z) {     // cerchio sottile attorno al dettaglio sbagliato (lampo / rivelazione)
    if (!z) return;
    ctx.save(); ctx.globalAlpha = 0.65; ctx.strokeStyle = INK; ctx.lineWidth = 3; ctx.setLineDash([18, 14]); ctx.lineDashOffset = -S.time * 40;
    ctx.beginPath(); ctx.arc(z[0], z[1], z[2] * (1 + Math.sin(S.time * 8) * 0.04), 0, Math.PI * 2); ctx.stroke(); ctx.restore();
  }
  function mark(x, y, ok, alpha) {
    if (ok) line([[x - 14, y], [x - 4, y + 11], [x + 16, y - 13]], alpha, 3);
    else { line([[x - 12, y - 12], [x + 12, y + 12]], alpha, 3, '#e0b4a4'); line([[x + 12, y - 12], [x - 12, y + 12]], alpha, 3, '#e0b4a4'); }
  }
  function nameLine(user, label, alpha, res) {
    if (S.visitor && !S.lineup && (S.visitor.clou || S.visitor.dono)) return;      // il boss porta gia' il nome addosso
    const p = (A && A.name) || DEF.name, x = p[0] * K, y = p[1] * K;
    if (MOB) { if (res != null) { ctx.save(); ctx.translate(x, y); ctx.scale(1.7, 1.7); mark(0, 0, res, alpha * 0.85); ctx.restore(); } return; }      // niente nomi finti: resta solo l'esito
    ctx.save(); ctx.font = `300 40px ${FONT}`; const w = Math.min(520, ctx.measureText(label).width * 0.9); ctx.restore();
    const tot = 44 + 14 + w, x0 = x - tot / 2;
    avatar(user, x0 + 22, y, 22, alpha * 0.9);
    txt(label, x0 + 58, y + 2, 40, alpha * 0.86, 'left', INK, 520);
    if (res != null) mark(x0 + tot + 34, y, res, alpha * 0.8);
  }
  const vig = document.getElementById('vig'); let vigO = '';
  function vignette(extra) {
    const o = clamp(0.3 + extra, 0, 0.92).toFixed(2); if (vig && o !== vigO) { vigO = o; vig.style.opacity = o; }      // livello CSS: niente da ridisegnare a ogni fotogramma
  }
  // telefono: i due glifi restano sempre, tenui; le prime volte si illuminano a turno con un cerchio che si allarga, come un dito che tocca
  function glyph(kind, x, y, k, a) {
    const P = kind === 'sbarra' ? [[[-22, -36], [22, -36], [22, 36], [-22, 36], [-22, -36]], [[-38, -12], [38, -12]], [[-38, 14], [38, 14]]] : [[[-22, -36], [22, -36], [22, 36], [-22, 36], [-22, -36]], [[-22, -36], [4, -24], [4, 48], [-22, 36]], [[-4, 6], [-4, 14]]];
    for (const dark of [1, 0]) P.forEach((l, i) => line(l.map((p) => [x + p[0] * k, y + p[1] * k]), a * (dark ? 0.5 : 1), (i && kind === 'sbarra' ? 5 : 3) * k + (dark ? 7 : 0), dark ? '#000' : INK));
  }
  const tapRing = (x, y, p, a) => { ctx.save(); ctx.strokeStyle = INK; ctx.lineWidth = 4; ctx.globalAlpha = Math.max(0, a * (1 - p)); ctx.beginPath(); ctx.arc(x, y, 60 + p * 90, 0, Math.PI * 2); ctx.stroke(); ctx.restore(); };
  function touchHints() {
    const boss = S.phase === 'decide' && S.visitor && S.visitor.boss, rk = S.phase === 'rare' && VE.RARE[S.rare.id].key && S.pt > 0.6 && S.rare.pressed == null, on = S.phase === 'decide' || S.phase === 'lineup' || rk;
    hintA += ((on ? 1 : 0) - hintA) * 0.12; if (hintA < 0.02 || darkNow > 0.2) return;
    const y = H - 165 - MV.sab, learn = S.phase === 'lineup' ? hintLineup > 0 : hintDecide > 0 && !boss, cyc = S.pt / 0.95, turn = Math.floor(cyc) % 2, p = cyc % 1;
    let L = 0.5, Rr = 0.5; if (learn) { L = turn ? 0.5 : 1; Rr = turn ? 1 : 0.5; } if (boss) { Rr = 0.12; L = slipActive(S.visitor) ? 1 : 0.34; } if (rk) { L = 1; Rr = 0.12; }
    glyph('sbarra', 180, y, 1.75, L * hintA * 0.95); glyph('apri', W - 180, y, 1.75, Rr * hintA * 0.95);
    if (learn && on) tapRing(turn ? W - 180 : 180, y, p, 0.8 * hintA); if (boss && slipActive(S.visitor)) tapRing(180, y, ((S.pt - S.visitor.slipAt) / 0.45) % 1, 0.9);
  }
  function muteSpot() { return [100, 96 + MV.sat]; }
  function drawMute() {       // altoparlante piccolo, solo nel titolo
    const [x, y] = muteSpot(), a = 0.62; line([[x - 30, y - 11], [x - 16, y - 11], [x + 2, y - 27], [x + 2, y + 27], [x - 16, y + 11], [x - 30, y + 11], [x - 30, y - 11]], a, 4);
    if (Au.muted) { line([[x + 15, y - 11], [x + 35, y + 11]], a, 4); line([[x + 35, y - 11], [x + 15, y + 11]], a, 4); }
    else { ctx.save(); ctx.globalAlpha = a; ctx.strokeStyle = INK; ctx.lineWidth = 4; ctx.lineCap = 'round'; for (const r of [14, 27]) { ctx.beginPath(); ctx.arc(x + 6, y, r, -0.85, 0.85); ctx.stroke(); } ctx.restore(); }
  }
  function hints() {      // due glifi piccoli, senza cornice, solo nei primi turni
    if (MOB) return touchHints();
    const act = (S.phase === 'rare' && VE.RARE[S.rare.id].key && S.rare.pressed == null) || (S.phase === 'decide' && hintDecide > 0) || (S.phase === 'lineup' && hintLineup > 0) || (S.phase === 'decide' && S.visitor && S.visitor.boss && S.visitor.hits === 0);
    hintA += ((act ? 0.42 : 0) - hintA) * 0.08;
    if (hintA < 0.01 || darkNow > 0.2) return;
    const y = H - 170;
    ctx.save(); ctx.translate(0, y); ctx.scale(1.35, 1.35); ctx.translate(0, -y);
    let x = 150 / 1.35;      // sinistra: sbarra
    line([[x - 22, y - 36], [x + 22, y - 36], [x + 22, y + 36], [x - 22, y + 36], [x - 22, y - 36]], hintA, 3);
    line([[x - 38, y - 12], [x + 38, y - 12]], hintA, 5); line([[x - 38, y + 14], [x + 38, y + 14]], hintA, 5);
    x = (W - 150) / 1.35;      // destra: apri
    line([[x - 22, y - 36], [x + 22, y - 36], [x + 22, y + 36], [x - 22, y + 36], [x - 22, y - 36]], hintA, 3);
    line([[x - 22, y - 36], [x + 4, y - 24], [x + 4, y + 48], [x - 22, y + 36]], hintA, 3); line([[x - 4, y + 6], [x - 4, y + 14]], hintA, 3);
    ctx.restore();
  }
  function drawWorldMarks() {
    const v = S.visitor, Lp = S.lineup, han = (A && A.handle) || DEF.handle, bar = (A && A.bar) || DEF.bar;
    // consiglio della chat: un alone tenue dal lato della maniglia (apri) o della spranga (sbarra)
    const tot = S.votes.a + S.votes.c;
    if (tot > 0 && S.phase === 'decide') { const pa = S.votes.a / tot, k = Math.min(1, 0.5 + tot / 12); glowAt(han, 320, '255,214,150', 0.42 * pa * k); glowAt(bar, 320, '255,214,150', 0.42 * (1 - pa) * k); }
    // lampo (regalo): cerchia il dettaglio sbagliato, oppure illumina il lato giusto
    if (v && S.phase === 'decide' && S.flashT > 0 && !v.boss) { const a = 0.3 + 0.12 * Math.sin(S.time * 7); if (v.mimic) { ring(zoneOf(v)); glowAt(bar, 320, '255,230,180', a); } else glowAt(han, 320, '255,230,180', a); }
    if (v && S.phase === 'result' && v.outcome === 'repelled' && !v.boss && !v.scn && S.pt < 1.5) ring(zoneOf(v));
    if (Lp && S.phase === 'lineupResult' && Lp.res.ok && S.pt < 1.5 && !Lp.fig.reveal) ring(zoneOf(Lp.fig));
    // risposta al tocco
    for (const key of ['apri', 'sbarra']) { const f = pressFx[key]; if (f > 0.01) glowAt(key === 'apri' ? han : bar, 180 + (1 - f) * 160, '255,236,200', 0.35 * f); }
  }
  function drawNames() {
    const v = S.visitor, insp = currentFigure();
    if (v && ['knock', 'decide', 'result'].includes(S.phase) && !(S.phase === 'result' && v.outcome === 'breach')) {
      const a = S.phase === 'knock' ? ease(S.pt / S.pdur) : (S.phase === 'result' ? clamp(((v.outcome === 'saved' ? 0.9 : v.leaveKind === 'walk' ? 2.6 : S.pdur) - S.pt) / 0.4, 0, 1) : 1);
      nameLine(v.user, v.user.name, a * (1 - darkness() * 0.25), S.phase === 'result' && S.result ? S.result.good : null);
    }
    if (insp && S.phase === 'lineup') nameLine(insp.user, insp.user.name, ease((S.pt - 0.5) / 0.3), null);
    if (MOB) { const no = S.phase === 'result' && v && v.outcome === 'breach', r = S.phase === 'lineupResult' && S.lineup && S.lineup.res; if (no || r) { ctx.save(); ctx.translate(W / 2, H * 0.5); ctx.scale(2, 2); mark(0, 0, !no && r.ok, 0.8); ctx.restore(); } }
    else if (S.phase === 'lineupResult' && S.lineup && S.lineup.res && S.lineup.res.user) { const r = S.lineup.res, y = H * 0.5; avatar(r.user, W / 2 - 40, y, 26, 0.75, { invert: r.ok, flip: r.ok }); mark(W / 2 + 30, y, r.ok, 0.8); }
    if (!MOB && S.phase === 'result' && v && v.outcome === 'breach') { avatar(v.user, W / 2 - 40, H * 0.5, 26, 0.75, { invert: true, flip: true }); mark(W / 2 + 30, H * 0.5, false, 0.8); }
    const n = souls(), sp = (A && A.souls) || DEF.souls;
    if (n > 0 && !(A && A.plain) && !S.rare && !(v && v.scn && S.phase !== 'arrive')) txt(String(n), sp[0] * K, sp[1] * K, MOB ? 50 : 34, MOB ? 0.62 : 0.42);
  }
  function drawNotices() {      // regali, follow, share: una riga piccola che svanisce in un angolo; l'effetto si vede nel mondo
    S.banners.forEach((b, i) => {
      const a = Math.min(ease(b.t / 0.3), ease((3.2 - b.t) / 0.8)), y = 70 + i * 60;
      avatar(b.user, 58, y, 20, a * 0.8);
      txt(b.user.name, 92, y + 2, 34, a * 0.66, 'left', b.kind === 'boss' ? '#e6c4b4' : INK, 420);
    });
  }
  function dimAll(a) { ctx.fillStyle = `rgba(4,4,5,${a})`; ctx.fillRect(0, 0, W, H + 4); }
  function spaced(s, x, y, size, alpha, sp) { ctx.save(); try { ctx.letterSpacing = sp + 'px'; } catch (e) { /* non supportato */ } txt(s, x, y, size, alpha); ctx.restore(); }
  function ico(name, x, y, s, alpha) { ctx.save(); ctx.globalAlpha = alpha; Art.iconC(ctx, name, x, y, s, INK); ctx.restore(); }
  function drawTitle() {
    dimAll(0.35);
    spaced('THE VIGIL', W / 2 + 10, 560 + MV.oy, MOB ? 92 : 84, 0.78, 20); if (MOB) drawMute();
    const p = (S.time * 0.8) % 1, ty = MOB ? H - 300 - MV.sab : 1560;
    ctx.save(); ctx.strokeStyle = INK; ctx.lineWidth = 2.5; ctx.globalAlpha = 0.5 * (1 - p); ctx.beginPath(); ctx.arc(W / 2, ty, 22 + p * 46, 0, Math.PI * 2); ctx.stroke();
    ctx.globalAlpha = 0.5; ctx.beginPath(); ctx.arc(W / 2, ty, 9, 0, Math.PI * 2); ctx.fillStyle = INK; ctx.fill(); ctx.restore();
  }
  function drawHour() {
    const a = Math.min(ease(S.pt / 0.3), ease((S.pdur - S.pt) / 0.4));
    spaced(String(S.hourInfo.hour).padStart(2, '0') + ':00', W / 2 + 5, 400 + MV.oy, 120, a * 0.62, 10);
    for (let i = 0; i < Math.min(S.night, 9); i++) { ctx.save(); ctx.globalAlpha = a * 0.45; ctx.fillStyle = INK; ctx.beginPath(); ctx.arc(W / 2 - (Math.min(S.night, 9) - 1) * 14 + i * 28, 500 + MV.oy, 5, 0, Math.PI * 2); ctx.fill(); ctx.restore(); }
  }
  function drawGameOver() {
    const o = S.over, a = ease(S.pt / 0.8); dimAll(0.8 * a);
    if (MOB) {       // tempo resistito, persone salvate, record: nient'altro. Un tocco e si ricomincia
      const y = H * 0.36, n = Math.min(o.night - 1, 9); spaced(o.clock, W / 2 + 6, y, 190, 0.85 * a, 12);
      for (let i = 0; i < n; i++) ico('moon', W / 2 - (n - 1) * 40 + i * 80, y - 180, 4, 0.5 * a);
      [['heart', o.saved], ['crown', Math.max(o.saved, store.best || 0)]].forEach((r, i) => { const x = W / 2 + (i ? 150 : -210); ico(r[0], x, y + 230, 5, 0.55 * a); txt(String(r[1]), x + 62, y + 233, 78, 0.78 * a, 'left'); });
      if (S.pt > 1.3) { const q = (S.pt * 0.8) % 1, yy = H - 300 - MV.sab; ctx.save(); ctx.fillStyle = INK; ctx.globalAlpha = 0.5; ctx.beginPath(); ctx.arc(W / 2, yy, 9, 0, Math.PI * 2); ctx.fill(); ctx.restore(); tapRing(W / 2, yy, q, 0.5); }
      return;
    }
    spaced(o.clock, W / 2 + 6, 400, 150, 0.8 * a, 12);
    const row = [['moon', o.night], ['heart', o.souls], ['crown', store.record.souls]];
    row.forEach((r, i) => { const x = 270 + i * 270; ico(r[0], x - 44, 580, 4, 0.5 * a); txt(String(r[1]), x + 4, 582, 56, 0.72 * a, 'left'); });
    const cols = [top5(store.saved), top5(store.gifters)];
    cols.forEach((list, k) => {
      const x0 = 80 + k * 500;
      if (list.length) ico(k ? 'gift' : 'heart', x0 + 22, 760, 3, 0.4 * a);
      list.forEach((e, i) => { const y = 850 + i * 84; avatar(e.user, x0 + 24, y, 24, 0.75 * a); txt(e.user.name, x0 + 66, y + 2, 34, 0.66 * a, 'left', INK, 270); txt(String(e.n), x0 + 430, y + 2, 34, 0.6 * a, 'right'); });
    });
    const f = clamp(1 - S.pt / S.pdur, 0, 1); line([[W / 2 - 160 * f, 1760], [W / 2 + 160 * f, 1760]], 0.4 * a, 2);
  }
  function drawDawn() {
    const a = Math.min(ease((S.pt - 0.6) / 1.2), ease((S.pdur - S.pt) / 0.6));
    spaced('06:00', W / 2 + 5, 400 + MV.oy, 130, 0.7 * a, 10);
    ico('heart', W / 2 - 50, 560 + MV.oy, 4, 0.5 * a); txt(String(souls()), W / 2 + 4, 562 + MV.oy, 60, 0.72 * a, 'left');
  }

  function draw() {
    ctx.setTransform(MV.scale, 0, 0, MV.scale, 0, 0); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; ctx.clearRect(0, 0, W, H + 4);
    if (MOB && window.VScene && window.VScene.setView) { if (window.VScene.lost) { ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, H + 4); return; } window.VScene.setView(MV.ratio, MV.top); }
    renderScene();                                   // scena 3D (canvas WebGL sotto)
    if (!A) { ctx.fillStyle = '#0b0a09'; ctx.fillRect(0, 0, W, H + 4); }
    if (darkNow > 0) { ctx.fillStyle = `rgba(0,0,0,${darkNow})`; ctx.fillRect(0, 0, W, H + 4); }
    if (S.phase === 'scare') return vignette(-0.3);
    const u = urgency();
    vignette(u * u * 0.5 + (S.early > 0 ? S.early * 0.5 : 0));
    if (S.phase === 'dawn') { drawDawn(); drawNotices(); return; }
    drawWorldMarks(); drawNames(); hints();
    if (S.phase === 'hour') drawHour();
    if (S.phase === 'title') drawTitle();
    if (S.phase === 'gameover') drawGameOver();
    drawNotices();
  }

  // ---------- loop ----------
  // 30 disegni al secondo: bastano per lo stile, per la diretta (30 fps) e dimezzano il lavoro sugli schermi a 60 Hz. ?fps=60 toglie il limite
  const STEP = 1000 / (Number(params.get('fps')) || 30) - 6;
  let last = performance.now(); MV.looping = true;
  function loop(nowMs) {
    if (MV.paused) { MV.looping = false; return; }
    if (MV.dirty && MOB) fitPhone();
    if (nowMs - last < STEP) return requestAnimationFrame(loop);
    let dt = Math.min(0.1, (nowMs - last) / 1000) * SPEED; last = nowMs;
    if (MOB && window.VScene && window.VScene.lost) dt = 0;
    while (dt > 0) { const st = Math.min(0.04, dt); update(st); dt -= st; }
    S.frame++; draw();
    requestAnimationFrame(loop);
  }

  // ---------- input: due soli comandi ----------
  function fit() {
    const sw = window.innerWidth, sh = window.innerHeight, k = Math.min(sw / W, sh / H);
    const wrap = canvas.parentNode; wrap.style.width = Math.floor(W * k) + 'px'; wrap.style.height = Math.floor(H * k) + 'px';
  }
  if (MOB) phonePage(); else { window.addEventListener('resize', fit); fit(); }

  // ---------- telefono: pagina, misure, pausa ----------
  function phonePage() {
    const st = document.createElement('style'), stage = document.getElementById('stage') || canvas.parentNode.parentNode;
    st.textContent = 'html,body{position:fixed;inset:0;width:100%;height:100%;overflow:hidden;overscroll-behavior:none;touch-action:none;background:#000}' +
      '*{-webkit-user-select:none;user-select:none;-webkit-touch-callout:none;-webkit-tap-highlight-color:transparent;touch-action:none}' +
      '#stage{position:fixed;left:0;top:0;right:auto;bottom:auto;width:100%;height:100%;overflow:hidden}#wrap{overflow:hidden;flex:none}#game{image-rendering:auto}#debug{display:none!important}' +
      '#safe{position:fixed;left:0;top:0;width:0;height:0;visibility:hidden;padding:env(safe-area-inset-top,0px) 0 env(safe-area-inset-bottom,0px) 0}';
    document.head.appendChild(st);
    const sp = document.createElement('div'); sp.id = 'safe'; document.body.appendChild(sp); MV.safe = sp; MV.stage = stage;
    let m = document.querySelector('meta[name=viewport]'); if (!m) { m = document.createElement('meta'); m.name = 'viewport'; document.head.appendChild(m); }
    m.content = 'width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover';
    const d = () => { MV.dirty = true; }; window.addEventListener('resize', d); window.addEventListener('orientationchange', () => { d(); setTimeout(d, 350); });
    if (window.visualViewport) window.visualViewport.addEventListener('resize', d); try { new ResizeObserver(d).observe(stage); } catch (e) { /* basta resize */ }
    fitPhone();
    try { if (localStorage.getItem('laVeglia.mute') === '1') opt('setMuted', true); } catch (e) { /* ignora */ }
    const no = (e) => { if (e.cancelable) e.preventDefault(); };
    for (const t of ['contextmenu', 'selectstart', 'dragstart', 'gesturestart', 'gesturechange', 'dblclick']) document.addEventListener(t, no);
    document.addEventListener('touchmove', no, { passive: false });
    // l'audio si sblocca solo dentro un gesto completo (iOS: alla fine del tocco)
    const wake = () => { opt('init'); audioOn(); }; for (const t of ['pointerup', 'touchend', 'click']) document.addEventListener(t, wake, { passive: true });
    window.addEventListener('pointerdown', (e) => { if (e.isPrimary === false || e.button > 0) return; pointer(e); });
    const sleep = () => { MV.paused = true; buzz(0); try { if (Au.ctx && Au.ctx.state === 'running') Au.ctx.suspend().catch(() => {}); } catch (e) { /* ignora */ } };
    const rise = () => { if (document.hidden || !MV.paused) return; MV.paused = false; MV.dirty = true; last = performance.now(); audioOn(); if (!MV.looping) { MV.looping = true; requestAnimationFrame(loop); } };
    document.addEventListener('visibilitychange', () => (document.hidden ? sleep() : rise())); window.addEventListener('pagehide', sleep); window.addEventListener('pageshow', rise);
  }
  function audioOn() { try { const c = Au.ctx; if (c && c.state !== 'running' && c.state !== 'closed' && !MV.paused) c.resume().catch(() => {}); } catch (e) { /* ignora */ } }
  function fitPhone() {
    MV.dirty = false; const vv = window.visualViewport, st = MV.stage; let sw = window.innerWidth || st.clientWidth, sh = window.innerHeight || st.clientHeight;
    if (vv && Math.abs(vv.scale - 1) < 0.02 && vv.height > 50) { sw = Math.min(sw, vv.width); sh = Math.min(sh, vv.height); } if (!(sw > 20 && sh > 20)) { MV.dirty = true; return; }
    st.style.height = sh + 'px'; st.style.width = sw + 'px';
    const r = sh / sw, q = r < 1 ? 16 / 9 : clamp(r, 1.25, 2.5), w = Math.min(sw, sh / q), h = w * q, wrap = canvas.parentNode;
    wrap.style.width = (r >= 1.25 && r <= 2.5 ? sw : w) + 'px'; wrap.style.height = (r >= 1.25 && r <= 2.5 ? sh : h) + 'px';
    const extra = 480 * q - 854; MV.top = Math.round(extra > 0 ? extra * 0.42 : extra * 0.19); MV.oy = MV.top * W / 480; MV.ratio = q; MV.css = w / W;
    H = Math.round(W * q); const cw = Math.round(Math.min(W, Math.max(540, w * Math.min(2, window.devicePixelRatio || 1)))); MV.scale = cw / W; const ch = Math.round(H * MV.scale);
    if (canvas.width !== cw || canvas.height !== ch) { canvas.width = cw; canvas.height = ch; }
    const cs = getComputedStyle(MV.safe), full = h >= sh - 1; MV.sat = full ? (parseFloat(cs.paddingTop) || 0) / MV.css : 0; MV.sab = full ? (parseFloat(cs.paddingBottom) || 0) / MV.css : 0;
  }

  function press(kind) {
    pressFx[kind] = 1;
    if (S.phase === 'decide' && S.pt >= 0.12) hintDecide--; else if (S.phase === 'lineup' && S.pt >= 0.25) hintLineup--;
    act(kind);
  }
  function pointer(e) {
    opt('init');
    const r = canvas.getBoundingClientRect();
    const x = (e.clientX - r.left) / r.width;
    if (MOB) {          // un dito alla volta; un doppio tocco involontario conta come uno solo
      const now = performance.now(); if (now - MV.lastTap < 320) return; MV.lastTap = now;
      if (S.phase === 'title') { const [mx, my] = muteSpot(), k = MV.css, half = Math.max(26, 60 * k); if (Math.abs(e.clientX - r.left - mx * k) < half && Math.abs(e.clientY - r.top - my * k) < half) { opt('setMuted', !Au.muted); try { localStorage.setItem('laVeglia.mute', Au.muted ? '1' : '0'); } catch (q) { /* ignora */ } return; } return startRun(); }
      if (S.phase === 'gameover') { if (S.pt > 1.3) startRun(); return; }
      if (S.phase === 'lineup' && S.pt < 0.45) return;
      return press(x >= 0.5 ? 'apri' : 'sbarra');
    }
    if (S.phase === 'title') return startRun();
    press(x >= 0.5 ? 'apri' : 'sbarra');     // il mondo è il comando: lato maniglia = apri, lato spranga = sbarra
  }
  if (!MOB) canvas.addEventListener('pointerdown', (e) => { e.preventDefault(); pointer(e); });
  window.addEventListener('keydown', (e) => {
    if (MOB && !e.key) return;
    if (e.repeat || e.ctrlKey || e.metaKey || e.altKey) return;
    const k = e.key.toLowerCase();
    if (k === 'd') return;                       // gestito dal pannello debug
    opt('init');
    if (k === 'm') return opt('setMuted', !Au.muted);
    if (S.phase === 'title' && (k === ' ' || k === 'enter' || k === 'a' || k === 's' || k === 'arrowleft' || k === 'arrowright')) { e.preventDefault(); return startRun(); }
    if (k === 'a' || k === 'arrowleft') press('apri');
    else if (k === 's' || k === 'arrowright') press('sbarra');
  });

  // ---------- API pubblica ----------
  window.handleLiveEvent = handleLiveEvent;
  window.Veglia = {
    handleLiveEvent, TELLS, SPEED, DEMO, AUTOPLAY,
    peek() {
      const v = S.visitor, Lp = S.lineup;
      return {
        phase: S.phase, pt: S.pt, scn: v && v.scn || null, rare: S.rare ? S.rare.id : null, checks: S.checks || 0, atmo: S.atmo ? S.atmo.kind : null, scare: S.scare ? S.scare.kind : null, leave: v && v.leaveKind || null, night: S.night, clock: clockStr(), lives: S.lives, souls: souls(), roster: S.roster.length,
        hiddenMimics: S.roster.filter(m => m.mimic).length, lantern: Math.round(S.lantern), queue: S.queue.length, special: S.special.length,
        timer: +S.timer.toFixed(2), runs: S.runs, record: store.record.souls, flash: S.flashT > 0, halveNext: S.halveNext,
        votes: { a: S.votes.a, c: S.votes.c }, banners: S.banners.concat(S.bannerQueue).map(b => b.user.name + ':' + b.icons.join('+')).reverse(),
        visitor: v ? { name: v.user.name, cardName: v.cardName, mimic: v.mimic, tell: v.tell, boss: v.boss, double: v.double, slip: slipActive(v), hits: v.hits } : null,
        lineup: Lp ? { n: Lp.suspects.length, i: Lp.i, currentIsMimic: Lp.suspects[Lp.i] === Lp.mimic, tell: Lp.mimic.tell, glitch: lineupGlitch(), res: Lp.res ? Lp.res.ok : null } : null,
        fps: window.VScene ? Math.round(window.VScene.fps) : 0,
        top: { saved: top5(store.saved).map(e => e.user.name + ':' + e.n), gifters: top5(store.gifters).map(e => e.user.name + ':' + e.n) }
      };
    },
    debug: {
      scenario(id, kind) { if (!id) S.scnAt = []; FORCE.scn = id ? [].concat(id).filter((k) => VE.SCN[k]) : []; if (kind) S.force = kind; }, evento(id) { FORCE.rare = id ? [].concat(id).filter((k) => VE.RARE[k]) : []; }, seen: () => ({ scn: store.scn, rare: store.rare }),
      plan(p) { if (p) S.plan = p; return S.plan; }, size: () => Object.assign({ H }, MV, { safe: null, stage: null }),
      force(kind) { S.force = kind; },
      forceMonster(id) { S.forceMon = id || null; },
      forceVar(n) { S.forceVar = n; },
      forceScare(kind) { S.forceScare = kind || null; },
      atmo(kind) { if (ATMO[kind]) S.forceAtmo = kind; },
      humanOpen() { act('apri'); }, bar() { act('sbarra'); },
      setLives(n) { S.lives = n; },
      forceLeave(k) { S.forceLeave = k || null; },
      timeout() { if (S.phase === 'decide') S.timer = 0.01; },
      forceTell(tell) { S.special.push({ tell, forcedMimic: true }); },
      sabotage(kind) { S.forceSabotage = kind; },
      setLantern(n) { S.lantern = clamp(n, 0, 100); },
      skipHour() { S.done = Math.min(C.hours * C.visitorsPerHour, (Math.floor(S.done / C.visitorsPerHour) + 1) * C.visitorsPerHour); },
      loseLife() { S.lives = Math.max(0, S.lives - 1); },
      start() { if (S.phase === 'title') startRun(); },
      resetStore() { store = { record: { souls: 0, night: 1, clock: '00:00' }, saved: {}, gifters: {}, scn: {}, rare: {} }; try { localStorage.removeItem(C.storageKey); } catch (e) { /* ignora */ } }
    }
  };

  requestAnimationFrame(loop);
})();
