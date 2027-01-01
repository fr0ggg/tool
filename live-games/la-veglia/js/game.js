// La Veglia — logica di gioco, stato e i pochi segni 2D sopra la scena 3D.
(function () {
  'use strict';
  const C = window.CONFIG, Art = window.VArt, Au = window.VAudio;
  const W = C.W, H = C.H;
  const canvas = document.getElementById('game'), ctx = canvas.getContext('2d');
  const params = new URLSearchParams(location.search);
  const SPEED = Math.min(20, Math.max(0.25, parseFloat(params.get('speed')) || 1));
  const AUTOPLAY = params.get('autoplay') === '1';
  const DEMO = params.get('demo') === '1';
  if (params.get('mute') === '1') Au.setMuted(true);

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
  let store = { record: { souls: 0, night: 1, clock: '00:00' }, saved: {}, gifters: {} };
  try {
    const raw = JSON.parse(localStorage.getItem(C.storageKey) || 'null');
    if (raw && typeof raw === 'object') {
      if (raw.record && typeof raw.record.souls === 'number') store.record = raw.record;
      if (raw.saved && typeof raw.saved === 'object') store.saved = raw.saved;
      if (raw.gifters && typeof raw.gifters === 'object') store.gifters = raw.gifters;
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
    queue: [], special: [], banners: [], bannerQueue: [], votes: { a: 0, c: 0, users: new Set() },
    flashT: 0, halveNext: false, shake: 0, history: [], lastTell: null,
    lineup: null, result: null, force: null, forceSabotage: null, likePulse: 0, planks: [], openFx: 0,
    ai: null, hbNext: 0, runSaved: 0, runs: 0, over: null, hourInfo: null, early: 0
  };

  function setPhase(p, dur) { S.phase = p; S.pt = 0; S.pdur = dur || 0; }
  function souls() { return S.roster.filter(m => !m.mimic).length; }
  function clockStr() {
    const m = Math.min(S.done, C.hours * C.visitorsPerHour) * (60 / C.visitorsPerHour);
    return String(Math.floor(m / 60)).padStart(2, '0') + ':' + String(Math.round(m % 60)).padStart(2, '0');
  }
  function curHour() { return Math.min(C.hours - 1, Math.floor(S.done / C.visitorsPerHour)); }

  // banner: avatar + nome + icone (niente frasi)
  function banner(user, icons, kind) {
    S.bannerQueue.push({ user, icons, kind: kind || 'info', t: 0 });
    if (S.bannerQueue.length > 10) S.bannerQueue.shift();
  }

  function resetRun() {
    S.night = 1; S.done = 0; S.lives = C.lives; S.roster = []; S.lantern = C.lantern.start;
    S.special = []; S.seq = 0; S.hourShown = -1; S.visitor = null; S.flashT = 0; S.halveNext = false;
    S.history = []; S.lineup = null; S.planks = []; S.runSaved = 0; S.over = null;
  }
  function startRun() { resetRun(); S.runs++; nextStep(); }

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
    const v = { user, mimic, boss: !!spec.boss, extra: !!spec.boss || !!spec.double || !!spec.forcedMimic, double: !!spec.double, tell: null,
      look: Art.randomLook(), t: 0, cardName: user.name, seq: S.seq, zones: null, hits: 0, slipAt: 1.3, slipDur: 0, knockAnim: 1 };
    if (S.forceMon) v.look.monster = S.forceMon;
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
    return v;
  }
  function baseTimer() {
    return Math.max(C.timer.min, C.timer.base - C.timer.perHour * curHour() - C.timer.perNight * (S.night - 1));
  }
  function spawn(spec) {
    const v = makeVisitor(spec); S.visitor = v; S.result = null; S.planks = []; S.openFx = 0;
    S.votes = { a: 0, c: 0, users: new Set() };
    if (v.boss) { setPhase('knock', 2.6); Au.boom(); Au.knock(3, true); S.shake = 1; banner(v.user, ['boss'], 'boss'); }
    else { setPhase('knock', v.double ? 0.7 : 1.15); Au.knock(v.double ? 2 : 3); }
  }
  function beginDecide() {
    const v = S.visitor;
    let tm = v.boss ? C.timer.boss : baseTimer();
    if (v.double) tm = Math.max(3, tm * C.timer.doubleFactor);
    if (S.halveNext && !v.boss) { tm = Math.max(2.5, tm / 2); S.halveNext = false; v.halved = true; }
    S.timer = S.timerMax = tm; S.hbNext = 0; S.knockNext = 1.6;
    v.slipDur = Math.max(0.6, 0.95 - 0.06 * S.night);
    setPhase('decide', 0); Au.setBreath(1);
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
    if (S.special.length) return spawn(S.special.shift());
    if (S.done >= C.hours * C.visitorsPerHour) return dawn();
    const hour = Math.floor(S.done / C.visitorsPerHour);
    if (S.done % C.visitorsPerHour === 0 && S.hourShown !== hour) { S.hourShown = hour; return hourIntro(hour); }
    spawn(null);
  }
  function hourIntro(hour) {
    S.visitor = null; Au.setBreath(0); S.hourInfo = { hour };
    setPhase('hour', 1.6); Au.tick();
  }

  // ---------- decisioni ----------
  function act(kind) {
    if (S.phase === 'lineup') return lineupAct(kind);
    if (S.phase !== 'decide' || S.pt < 0.12) return;
    const v = S.visitor;
    if (v.boss) {
      if (kind === 'apri') return resolve('apri');
      if (slipActive(v)) {
        v.hits++; Au.slam(); S.shake = 0.6; S.hitFx = 0.35;
        v.slipAt = S.pt + rnd(0.9, 1.6);
        S.planks.push({ t: 0, h: [1.1, 1.3, 1.87][(v.hits - 1) % 3] });
        if (v.hits >= C.bossHits) resolve('sbarra');
      } else { S.timer = Math.max(0.05, S.timer - 1.2); S.early = 0.6; Au.tick(); S.shake = 0.25; }
      return;
    }
    resolve(kind);
  }
  function member(v) { return { user: v.user, mimic: v.mimic, seq: v.seq, boss: v.boss, tell: v.tell, look: v.look, cardName: v.cardName }; }

  function resolve(kind) {
    const v = S.visitor; let r;
    Au.setBreath(0); Au.setTension(0);
    if (v.mimic) {
      if (kind === 'sbarra') {
        r = { type: 'repelled', who: 'mask', good: true };
        if (!v.boss) { S.planks.push({ t: 0 }); Au.slam(); }
        Au.chime(); S.lantern = clamp(S.lantern + C.lantern.correctBonus, 0, 100);
      } else {
        r = { type: 'breach', who: 'mask', good: false, timeout: kind === 'timeout' };
        S.lives--; S.roster.push(member(v));
        const mon = !!(window.VScene && window.VScene.monsters); S.lunged = !mon;
        if (mon) { Au.sting(); S.shake = 0.35; } else { Au.scare(); S.shake = 1.2; }
        S.result = r; v.outcome = r.type; setPhase('scare', mon ? 2.2 : 0.95); return;
      }
    } else {
      if (kind === 'apri') {
        r = { type: 'saved', who: 'heart', good: true };
        S.roster.push(member(v)); S.runSaved++;
        S.openFx = 1; Au.creak(); Au.chime(); S.lantern = clamp(S.lantern + C.lantern.correctBonus, 0, 100);
        if (v.user.real) bump(store.saved, v.user, 1);
        if (souls() > store.record.souls) { store.record = { souls: souls(), night: S.night, clock: clockStr() }; persist(); }
      } else {
        r = { type: kind === 'timeout' ? 'left' : 'lost', who: 'broken', good: false, timeout: kind === 'timeout' };
        if (kind === 'sbarra') { S.planks.push({ t: 0 }); Au.slam(); }
        S.lives--; Au.sting(); S.shake = 0.5;
      }
    }
    v.outcome = r.type; S.result = r; setPhase('result', r.good ? 1.7 : 2.4);
  }

  function endRound() {
    const v = S.visitor;
    if (v && !v.extra) S.done++;
    S.seq++; S.visitor = null; S.planks = [];
    if (S.lives <= 0) return gameOver();
    const hidden = S.roster.find(m => m.mimic && m.seq <= S.seq - 2);
    if (hidden) return startLineup(hidden);
    nextStep();
  }

  // ---------- controllo nel rifugio: i sospetti sfilano uno alla volta, stessi due tasti ----------
  // APRI = resta dentro, SBARRA = buttato fuori. Un solo tentativo: si chiude al primo "fuori".
  function startLineup(m) {
    const humans = S.roster.filter(x => !x.mimic).sort(() => Math.random() - 0.5).slice(0, 2);
    const suspects = humans.concat([m]).sort(() => Math.random() - 0.5);
    S.lineup = { mimic: m, suspects, i: -1, res: null, fig: null, victim: null };
    Au.knock(1, true); nextSuspect();
  }
  function nextSuspect() {
    const Lp = S.lineup; Lp.i++;
    if (Lp.i >= Lp.suspects.length) return lineupResolve(null);
    const m = Lp.suspects[Lp.i];
    Lp.fig = { user: m.user, mimic: m.mimic, tell: m.tell, look: m.look || Art.randomLook(), cardName: m.cardName || m.user.name, boss: m.boss, t: rnd(0, 5), zones: null };
    Lp.glitchAt = rnd(0.45, 0.9); Lp.glitchDur = Math.max(0.55, 0.85 - 0.06 * S.night);
    S.timer = S.timerMax = C.timer.lineup; setPhase('lineup', 0);
    if (AUTOPLAY) S.ai = { at: rnd(1.3, 2.4), action: Math.random() < 0.75 ? (m.mimic ? 'sbarra' : 'apri') : (m.mimic ? 'apri' : 'sbarra') };
  }
  function lineupGlitch() { const Lp = S.lineup; return !!Lp && S.phase === 'lineup' && S.pt >= Lp.glitchAt && S.pt < Lp.glitchAt + Lp.glitchDur; }
  function lineupAct(kind) {
    if (S.phase !== 'lineup' || S.pt < 0.25) return;
    if (kind === 'sbarra') { Au.slam(); lineupResolve(S.lineup.suspects[S.lineup.i]); }
    else { Au.tick(); nextSuspect(); }
  }
  function lineupResolve(thrown) {
    const Lp = S.lineup;
    if (thrown && thrown === Lp.mimic) {
      S.roster = S.roster.filter(x => x !== Lp.mimic);
      Lp.res = { ok: true, who: 'mask', user: Lp.mimic.user }; Au.chime(); S.lantern = clamp(S.lantern + 10, 0, 100);
    } else {
      let victim = thrown;
      if (!victim) { const humans = S.roster.filter(x => !x.mimic); victim = humans.length ? pick(humans) : null; }
      if (victim) { S.roster = S.roster.filter(x => x !== victim); Lp.victim = victim; Lp.res = { ok: false, who: 'broken', user: victim.user }; }
      else { S.lives--; Lp.res = { ok: false, who: 'broken', user: null, candle: true }; }
      Au.sting(); S.shake = 0.5;
    }
    Lp.res.thrown = !!thrown;
    setPhase('lineupResult', 2.2);
  }

  // ---------- fine notte / fine partita ----------
  function dawn() {
    S.visitor = null; Au.setBreath(0); Au.dawn();
    if (souls() > store.record.souls) { store.record = { souls: souls(), night: S.night, clock: '06:00' }; persist(); }
    setPhase('dawn', C.dawnSec);
  }
  function gameOver() {
    S.over = { clock: clockStr(), night: S.night, souls: souls(), saved: S.runSaved };
    S.visitor = null; S.lineup = null; Au.setBreath(0); Au.setTension(0); Au.sting();
    flushStore(); setPhase('gameover', C.restartSec);
  }

  // ---------- eventi live ----------
  function cleanUser(u) {
    u = u && typeof u === 'object' ? u : {};
    let name = String(u.name == null ? '' : u.name).replace(/[\u0000-\u001f\u007f]/g, '').trim().slice(0, 16);
    if (!name) name = 'anonimo';
    const avatar = typeof u.avatar === 'string' && /^(https?:\/\/|data:image\/)/i.test(u.avatar) ? u.avatar : null;
    return { id: String(u.id == null ? name : u.id).slice(0, 64), name, avatar, real: true };
  }
  function enqueue(u) {
    if (S.queue.length >= C.queueMax || inRoster(u.id)) return;
    if (S.queue.some(q => q.id === u.id) || (S.visitor && S.visitor.user.id === u.id)) return;
    S.queue.push(u);
  }
  function applySabotage(kind) {
    if (kind === 'gust') { S.lantern = clamp(S.lantern - C.lantern.gust, 0, 100); Au.gust(); S.shake = 0.4; return 'wind'; }
    if (kind === 'halve') {
      if (S.phase === 'decide' && S.visitor && !S.visitor.boss) { S.timer = Math.max(1.2, S.timer / 2); S.visitor.halved = true; }
      else S.halveNext = true;
      Au.tick(); return 'hourglass';
    }
    S.special.push({ double: true }); Au.knock(2); return 'double';
  }
  function handleLiveEvent(evt) {
    try {
      if (!evt || typeof evt !== 'object' || typeof evt.type !== 'string') return;
      const u = cleanUser(evt.user);
      switch (evt.type) {
        case 'comment': {
          enqueue(u);
          const text = String(evt.text || '').toLowerCase();
          if (S.phase === 'decide' && !S.votes.users.has(u.id)) {
            const a = /\bapr[ia]/.test(text), c = /chiud|sbarr/.test(text);
            if (a !== c) { S.votes.users.add(u.id); if (a) S.votes.a++; else S.votes.c++; }
          }
          break;
        }
        case 'like': {
          const n = clamp(Number(evt.count) || 1, 1, 100000);
          S.lantern = clamp(S.lantern + Math.min(C.lantern.maxPerLikeEvent, n * C.lantern.perLike), 0, 100);
          S.likePulse = 1; break;
        }
        case 'gift': {
          const total = clamp(Math.round((Number(evt.diamonds) || 0) * (Number(evt.count) || 1)), 0, 1e7);
          if (total < C.gifts.oilMin) break;
          bump(store.gifters, u, total);
          let fx, kind = 'gift';
          if (total >= C.gifts.bossMin) { S.special.unshift({ boss: true, user: u }); fx = 'boss'; kind = 'boss'; Au.boom(); }
          else if (total >= C.gifts.sabotageMin) { fx = applySabotage(S.forceSabotage || pick(['gust', 'halve', 'double'])); kind = 'boss'; }
          else if (total >= C.gifts.flashMin) { S.flashT = C.flashSec; fx = 'bolt'; Au.flash(); }
          else { S.lantern = clamp(S.lantern + C.lantern.oil, 0, 100); fx = 'drop'; Au.blip(); }
          S.forceSabotage = null;
          banner(u, ['gift', fx], kind);
          break;
        }
        case 'follow': case 'share':
          S.lantern = clamp(S.lantern + C.lantern[evt.type], 0, 100);
          banner(u, [evt.type === 'follow' ? 'plus' : 'share', 'flame'], 'info'); Au.blip(); break;
        default: break;
      }
    } catch (e) { /* un evento malformato non deve fermare il gioco */ }
  }

  // ---------- update ----------
  function update(dt) {
    S.time += dt; S.pt += dt;
    const fast = S.bannerQueue.length > 0;                 // al massimo 2 banner; se altri aspettano durano meno
    for (const b of S.banners) { b.t += dt; if (fast && b.t > 2.0 && b.t < 4.2) b.t = 4.2; }
    S.banners = S.banners.filter(b => b.t < 3.2);
    while (S.banners.length < 1 && S.bannerQueue.length) S.banners.push(S.bannerQueue.shift());
    S.shake = Math.max(0, S.shake - dt * 2.2); S.likePulse = Math.max(0, S.likePulse - dt * 2); S.early = Math.max(0, S.early - dt); S.hitFx = Math.max(0, (S.hitFx || 0) - dt); S.knockFx = Math.max(0, (S.knockFx || 0) - dt * 1.6);
    S.flashT = Math.max(0, S.flashT - dt); S.openFx = Math.max(0, S.openFx - dt * 0.8);
    for (const p of S.planks) p.t += dt;
    const active = ['knock', 'decide', 'result', 'lineup', 'lineupResult', 'hour', 'scare'].includes(S.phase);
    if (active) S.lantern = clamp(S.lantern - C.lantern.decayPerSec * dt, 0, 100);
    const v = S.visitor;
    if (v) v.t += dt;
    if (S.lineup && S.lineup.fig) S.lineup.fig.t += dt;

    switch (S.phase) {
      case 'title': if ((AUTOPLAY || DEMO) && S.pt > 1.5) startRun(); break;
      case 'hour': if (S.pt >= S.pdur) spawn(null); break;
      case 'knock': v.knockAnim = Math.max(0, 1 - S.pt / S.pdur); if (S.pt >= S.pdur) beginDecide(); break;
      case 'decide': {
        S.timer -= dt;
        const f = 1 - S.timer / S.timerMax; Au.setTension(f);
        if (f > 0.3 && S.time >= S.hbNext) { Au.heartbeat(f); S.hbNext = S.time + (1.05 - 0.72 * f); }
        if (!v.boss && S.pt >= S.knockNext) { Au.knock(f > 0.6 ? 3 : 2, f > 0.8); S.knockFx = 1; S.knockNext = S.pt + (3.0 - 2.2 * f); }
        if (v.boss && S.pt >= v.slipAt + v.slipDur) v.slipAt = S.pt + rnd(0.8, 1.7);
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
        if (!S.lunged && S.pt >= window.VScene.monsterReveal) { S.lunged = true; Au.scare(); S.shake = 1.2; }      // lo scatto
        if (S.pt >= S.pdur) setPhase('result', 2.6); break;
      case 'result': if (S.pt >= S.pdur) endRound(); break;
      case 'lineup': {
        S.timer -= dt; const Lp = S.lineup;
        if (S.pt >= Lp.glitchAt + Lp.glitchDur) Lp.glitchAt = S.pt + rnd(0.5, 0.9);
        if (AUTOPLAY && S.ai && S.pt >= S.ai.at) { const a = S.ai.action; S.ai = null; press(a); }
        if (S.phase === 'lineup' && S.lineup === Lp && S.timer <= 0) nextSuspect();   // tempo scaduto = resta dentro
        break;
      }
      case 'lineupResult': if (S.pt >= S.pdur) { S.lineup = null; nextStep(); } break;
      case 'dawn':
        if (S.pt >= S.pdur) { S.night++; S.done = 0; S.hourShown = -1; S.lives = Math.min(C.lives, S.lives + 1); S.history = []; nextStep(); }
        break;
      case 'gameover': if (S.pt >= S.pdur) startRun(); break;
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
  let A = null, K = W / 480;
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
      if (S.phase === 'knock') appear = ease(S.pt / S.pdur);
      else if (S.phase === 'decide' || S.phase === 'scare') appear = 1;
      else if (S.phase === 'result') appear = v.outcome === 'breach' ? 0 : (v.outcome === 'saved' ? 1 : clamp(1 - (S.pt - 1.0) / 0.8, 0, 1));
      if (v.boss) tellOn = slipActive(v) || S.phase === 'result' || S.phase === 'scare';
      v.appear = appear; v.tellOn = tellOn;
      v.walkIn = S.phase === 'result' && v.outcome === 'saved' ? clamp((S.pt - 0.3) / 1.0, 0, 1) : null;
    }
    if (insp) { insp.tellOn = lineupGlitch() || (S.phase === 'lineupResult' && S.lineup.res.ok); const mon = !!sc && sc.monsters && S.phase === 'lineupResult' && S.lineup.res.ok;
      insp.reveal = mon; insp.appear = S.phase === 'lineup' ? ease(S.pt / 0.25) : (S.lineup.res && S.lineup.res.thrown ? clamp(1 - (S.pt - (mon ? 0.9 : 0)) / (mon ? 0.7 : 0.5), 0, 1) : 1); }
    if (!sc) { A = null; return; }
    K = W / sc.RW;
    let flash = S.hitFx > 0 ? S.hitFx * 1.2 : 0;
    if (S.flashT > C.flashSec - 0.3) flash = Math.max(flash, (S.flashT - (C.flashSec - 0.3)) / 0.3 * 0.7);
    if (S.phase === 'scare' && Math.floor(S.pt * 24) % 2 && !(sc.monsters && S.pt < sc.monsterReveal)) flash = Math.max(flash, 0.16);
    const kn = S.phase === 'knock' ? Math.abs(Math.sin(S.pt * 9)) * (v ? v.knockAnim : 0) : Math.abs(Math.sin((S.knockFx || 0) * 10)) * (S.knockFx || 0);
    const mins = S.phase === 'dawn' ? 360 : Math.min(S.done, C.hours * C.visitorsPerHour) * (60 / C.visitorsPerHour);
    A = sc.render({
      time: S.time, lantern: S.flashT > 0 ? 1 : S.lantern / 100, flash, shake: S.shake,
      visitor: S.phase === 'dawn' ? null : v, inside: insp, knock: kn, urgency: S.phase === 'decide' ? urgency() : 0,
      doorOpen: !!v && ((S.phase === 'result' && ((v.outcome === 'saved' && S.pt < 1.35) || (v.outcome === 'breach' && S.pt < 0.5))) || S.phase === 'scare'),
      planks: S.planks, scare: S.phase === 'scare' ? clamp(S.pt / 0.28, 0.01, 1) : 0, scareT: S.pt,
      lives: S.lives, coats: S.roster.filter(m => !m.mimic).map(m => (m.look && m.look.coat) || '#55565c'), clock: mins,
      dawn: S.phase === 'dawn' ? ease(S.pt / 3) : 0, title: S.phase === 'title', bossCalm: S.phase !== 'decide'
    });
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
    const p = (A && A.name) || DEF.name, x = p[0] * K, y = p[1] * K;
    ctx.save(); ctx.font = `300 40px ${FONT}`; const w = Math.min(520, ctx.measureText(label).width * 0.9); ctx.restore();
    const tot = 44 + 14 + w, x0 = x - tot / 2;
    avatar(user, x0 + 22, y, 22, alpha * 0.9);
    txt(label, x0 + 58, y + 2, 40, alpha * 0.86, 'left', INK, 520);
    if (res != null) mark(x0 + tot + 34, y, res, alpha * 0.8);
  }
  function vignette(extra) {
    const g = ctx.createRadialGradient(W / 2, H * 0.42, H * 0.2, W / 2, H * 0.42, H * 0.72);
    g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, `rgba(0,0,0,${clamp(0.3 + extra, 0, 0.92)})`);
    ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  }
  function hints() {      // due glifi piccoli, senza cornice, solo nei primi turni
    const act = (S.phase === 'decide' && hintDecide > 0) || (S.phase === 'lineup' && hintLineup > 0) || (S.phase === 'decide' && S.visitor && S.visitor.boss && S.visitor.hits === 0);
    hintA += ((act ? 0.42 : 0) - hintA) * 0.08;
    if (hintA < 0.01) return;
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
    if (v && S.phase === 'result' && v.outcome === 'repelled' && !v.boss && S.pt < 1.5) ring(zoneOf(v));
    if (Lp && S.phase === 'lineupResult' && Lp.res.ok && S.pt < 1.5 && !Lp.fig.reveal) ring(zoneOf(Lp.fig));
    // risposta al tocco
    for (const key of ['apri', 'sbarra']) { const f = pressFx[key]; if (f > 0.01) { glowAt(key === 'apri' ? han : bar, 180 + (1 - f) * 160, '255,236,200', 0.35 * f); pressFx[key] = f - 0.05; } }
  }
  function drawNames() {
    const v = S.visitor, insp = currentFigure();
    if (v && ['knock', 'decide', 'result'].includes(S.phase) && !(S.phase === 'result' && v.outcome === 'breach')) {
      const a = S.phase === 'knock' ? ease(S.pt / S.pdur) : (S.phase === 'result' ? clamp((S.pdur - S.pt) / 0.4, 0, 1) : 1);
      nameLine(v.user, v.user.name, a * (1 - darkness() * 0.25), S.phase === 'result' && S.result ? S.result.good : null);
    }
    if (insp) nameLine(insp.user, insp.user.name, S.phase === 'lineup' ? ease(S.pt / 0.3) : 1, null);
    if (S.phase === 'lineupResult' && S.lineup && S.lineup.res && S.lineup.res.user) { const r = S.lineup.res, y = H * 0.5; avatar(r.user, W / 2 - 40, y, 26, 0.75, { invert: r.ok, flip: r.ok }); mark(W / 2 + 30, y, r.ok, 0.8); }
    if (S.phase === 'result' && v && v.outcome === 'breach') { avatar(v.user, W / 2 - 40, H * 0.5, 26, 0.75, { invert: true, flip: true }); mark(W / 2 + 30, H * 0.5, false, 0.8); }
    const n = souls(), sp = (A && A.souls) || DEF.souls;
    if (n > 0) txt(String(n), sp[0] * K, sp[1] * K, 34, 0.42);
  }
  function drawNotices() {      // regali, follow, share: una riga piccola che svanisce in un angolo; l'effetto si vede nel mondo
    S.banners.forEach((b, i) => {
      const a = Math.min(ease(b.t / 0.3), ease((3.2 - b.t) / 0.8)), y = 70 + i * 60;
      avatar(b.user, 58, y, 20, a * 0.8);
      txt(b.user.name, 92, y + 2, 34, a * 0.66, 'left', b.kind === 'boss' ? '#e6c4b4' : INK, 420);
    });
  }
  function dimAll(a) { ctx.fillStyle = `rgba(4,4,5,${a})`; ctx.fillRect(0, 0, W, H); }
  function spaced(s, x, y, size, alpha, sp) { ctx.save(); try { ctx.letterSpacing = sp + 'px'; } catch (e) { /* non supportato */ } txt(s, x, y, size, alpha); ctx.restore(); }
  function ico(name, x, y, s, alpha) { ctx.save(); ctx.globalAlpha = alpha; Art.iconC(ctx, name, x, y, s, INK); ctx.restore(); }
  function drawTitle() {
    dimAll(0.35);
    spaced('LA VEGLIA', W / 2 + 10, 560, 84, 0.78, 20);
    const p = (S.time * 0.8) % 1;
    ctx.save(); ctx.strokeStyle = INK; ctx.lineWidth = 2.5; ctx.globalAlpha = 0.5 * (1 - p); ctx.beginPath(); ctx.arc(W / 2, 1560, 22 + p * 46, 0, Math.PI * 2); ctx.stroke();
    ctx.globalAlpha = 0.5; ctx.beginPath(); ctx.arc(W / 2, 1560, 9, 0, Math.PI * 2); ctx.fillStyle = INK; ctx.fill(); ctx.restore();
  }
  function drawHour() {
    const a = Math.min(ease(S.pt / 0.3), ease((S.pdur - S.pt) / 0.4));
    spaced(String(S.hourInfo.hour).padStart(2, '0') + ':00', W / 2 + 5, 400, 120, a * 0.62, 10);
    for (let i = 0; i < Math.min(S.night, 9); i++) { ctx.save(); ctx.globalAlpha = a * 0.45; ctx.fillStyle = INK; ctx.beginPath(); ctx.arc(W / 2 - (Math.min(S.night, 9) - 1) * 14 + i * 28, 500, 5, 0, Math.PI * 2); ctx.fill(); ctx.restore(); }
  }
  function drawGameOver() {
    const o = S.over, a = ease(S.pt / 0.8); dimAll(0.8 * a);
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
    spaced('06:00', W / 2 + 5, 400, 130, 0.7 * a, 10);
    ico('heart', W / 2 - 50, 560, 4, 0.5 * a); txt(String(souls()), W / 2 + 4, 562, 60, 0.72 * a, 'left');
  }

  function draw() {
    ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; ctx.clearRect(0, 0, W, H);
    renderScene();                                   // scena 3D (canvas WebGL sotto)
    if (!A) { ctx.fillStyle = '#0b0a09'; ctx.fillRect(0, 0, W, H); }
    if (S.phase === 'scare') return;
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
  let last = performance.now();
  function loop(nowMs) {
    let dt = Math.min(0.1, (nowMs - last) / 1000) * SPEED; last = nowMs;
    while (dt > 0) { const st = Math.min(0.04, dt); update(st); dt -= st; }
    S.frame++; draw();
    requestAnimationFrame(loop);
  }

  // ---------- input: due soli comandi ----------
  function fit() {
    const sw = window.innerWidth, sh = window.innerHeight, k = Math.min(sw / W, sh / H);
    const wrap = canvas.parentNode; wrap.style.width = Math.floor(W * k) + 'px'; wrap.style.height = Math.floor(H * k) + 'px';
  }
  window.addEventListener('resize', fit); fit();

  function press(kind) {
    pressFx[kind] = 1;
    if (S.phase === 'decide' && S.pt >= 0.12) hintDecide--; else if (S.phase === 'lineup' && S.pt >= 0.25) hintLineup--;
    act(kind);
  }
  function pointer(e) {
    Au.init();
    const r = canvas.getBoundingClientRect();
    const x = (e.clientX - r.left) / r.width;
    if (S.phase === 'title') return startRun();
    press(x >= 0.5 ? 'apri' : 'sbarra');     // il mondo è il comando: lato maniglia = apri, lato spranga = sbarra
  }
  canvas.addEventListener('pointerdown', (e) => { e.preventDefault(); pointer(e); });
  window.addEventListener('keydown', (e) => {
    if (e.repeat || e.ctrlKey || e.metaKey || e.altKey) return;
    const k = e.key.toLowerCase();
    if (k === 'd') return;                       // gestito dal pannello debug
    Au.init();
    if (k === 'm') return Au.setMuted(!Au.muted);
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
        phase: S.phase, pt: S.pt, night: S.night, clock: clockStr(), lives: S.lives, souls: souls(), roster: S.roster.length,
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
      force(kind) { S.force = kind; },
      forceMonster(id) { S.forceMon = id || null; },
      forceTell(tell) { S.special.push({ tell, forcedMimic: true }); },
      sabotage(kind) { S.forceSabotage = kind; },
      setLantern(n) { S.lantern = clamp(n, 0, 100); },
      skipHour() { S.done = Math.min(C.hours * C.visitorsPerHour, (Math.floor(S.done / C.visitorsPerHour) + 1) * C.visitorsPerHour); },
      loseLife() { S.lives = Math.max(0, S.lives - 1); },
      start() { if (S.phase === 'title') startRun(); },
      resetStore() { store = { record: { souls: 0, night: 1, clock: '00:00' }, saved: {}, gifters: {} }; try { localStorage.removeItem(C.storageKey); } catch (e) { /* ignora */ } }
    }
  };

  requestAnimationFrame(loop);
})();
