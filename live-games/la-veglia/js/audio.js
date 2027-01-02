// La Veglia — musica di fondo procedurale (WebAudio, invariata) + effetti da registrazioni vere (sfx/, CC0).
// Parte dopo il primo gesto dell'utente. I vecchi effetti sintetici restano solo come ripiego se un file manca.
(function () {
  'use strict';
/* ==== MOTORE CAMPIONI: INIZIO ==== */
// Motore dei campioni: registrazioni CC0 in sfx/ (vedi sfx/CREDITS.md).
// Blocco generato da audio-lab/engine.js + manifest.json con "node audio-lab/inject.js": modificare la', non qui.
function makeSfx(cfg) {
  const MAN = {step:{n:6},stepRun:{n:5},stepWood:{n:6},stepStone:{n:6},stairs:{n:4},doorCreak:{n:6},doorOpen:{n:3},doorClose:{n:3},doorSlam:{n:3},doorShake:{n:3},handle:{n:3},lock:{n:3},chain:{n:3},switch:{n:3},flicker:{n:4},buzz:{n:1,loop:1},powerDown:{n:2},powerUp:{n:2},knock:{n:6},knockHard:{n:4},scratch:{n:4},boardHit:{n:4},boardDrop:{n:3},glassTap:{n:4},glassHand:{n:3},charmBreak:{n:2},drip:{n:5},clock:{n:4,loop:1},wind:{n:3,loop:1},thunder:{n:3},cloth:{n:5},crack:{n:7},drag:{n:3},breath:{n:5,loop:1},breathClose:{n:4},whisper:{n:6},heart:{n:3},candleOut:{n:2},matchLight:{n:3},gift:{n:2},riser:{n:2},boom:{n:3},reverse:{n:3},crawl:{n:3},pipe:{n:4},metal:{n:3},flies:{n:1,loop:1},dawn:{n:1},mStep:{n:4},mHand:{n:4},v_dry_breath:{n:3},v_dry_idle:{n:3},v_dry_reveal:{n:1},v_dry_attack:{n:2},v_dry_hold:{n:1},v_breath_breath:{n:3},v_breath_idle:{n:3},v_breath_reveal:{n:1},v_breath_attack:{n:2},v_breath_hold:{n:1},v_low_breath:{n:3},v_low_idle:{n:3},v_low_reveal:{n:1},v_low_attack:{n:2},v_low_hold:{n:1},v_whisper_breath:{n:3},v_whisper_idle:{n:3},v_whisper_reveal:{n:1},v_whisper_attack:{n:2},v_whisper_hold:{n:1},v_many_breath:{n:2},v_many_idle:{n:2},v_many_reveal:{n:1},v_many_attack:{n:2},v_many_hold:{n:1},scareRushPre:{n:1},scareRush:{n:1},scareStillPre:{n:1},scareStill:{n:1},scareCrawlPre:{n:1},scareCrawl:{n:1},scareTopPre:{n:1},scareTop:{n:1},a_compasso_step:{n:3},a_compasso_hand:{n:2},a_compasso_crack:{n:4},a_compasso_breath:{n:2},a_compasso_reveal:{n:1},a_compasso_windup:{n:2},a_compasso_attack:{n:1},a_compasso_hit:{n:2},a_compasso_hold:{n:1},a_compasso_exit:{n:1},a_colonna_breath:{n:3},a_colonna_cloth:{n:3},a_colonna_crack:{n:3},a_colonna_hand:{n:2},a_colonna_reveal:{n:1},a_colonna_windup:{n:1},a_colonna_attack:{n:1},a_colonna_hit:{n:2},a_colonna_hold:{n:1},a_colonna_exit:{n:1},a_groviglio_hand:{n:4},a_groviglio_cloth:{n:4},a_groviglio_crack:{n:2},a_groviglio_breath:{n:2},a_groviglio_windup:{n:1},a_groviglio_attack:{n:1},a_groviglio_hit:{n:2},a_groviglio_hold:{n:1},a_groviglio_eye:{n:2},a_groviglio_exit:{n:1},a_sfasato_step:{n:4},a_sfasato_hand:{n:2},a_sfasato_crack:{n:2},a_sfasato_breath:{n:2},a_sfasato_windup:{n:1},a_sfasato_attack:{n:1},a_sfasato_hit:{n:2},a_sfasato_hold:{n:1},a_sfasato_exit:{n:1},a_cappotto_breath:{n:4},a_cappotto_step:{n:3},a_cappotto_cloth:{n:3},a_cappotto_crack:{n:3},a_cappotto_hand:{n:1},a_cappotto_reveal:{n:1},a_cappotto_windup:{n:1},a_cappotto_attack:{n:1},a_cappotto_hit:{n:2},a_cappotto_hold:{n:1},a_cappotto_exit:{n:1},a_sedia_step:{n:4},a_sedia_drag:{n:4},a_sedia_crack:{n:4},a_sedia_hand:{n:1},a_sedia_breath:{n:2},a_sedia_reveal:{n:1},a_sedia_windup:{n:1},a_sedia_attack:{n:1},a_sedia_hit:{n:2},a_sedia_hold:{n:1},a_sedia_exit:{n:1},a_padrone_breath:{n:2},a_padrone_cloth:{n:2},a_padrone_crack:{n:2},a_padrone_hand:{n:2},a_padrone_step:{n:2},a_padrone_reveal:{n:1},a_padrone_windup:{n:1},a_padrone_attack:{n:1},a_padrone_hit:{n:1},a_padrone_hold:{n:1},a_padrone_eye:{n:1},a_padrone_exit:{n:1}};
  const X = { ready: false, force: false, errors: [], scareLead: { rush: 0.35, still: 0.75, crawl: 0.55, top: 0.45 } };
  let c = null, bus = null, wetIn = null, conv = null, out = null, music = null, muted = false, t0 = 0;
  const bufs = {}, bytes = {}, pend = {}, last = {}, busy = {}, waitLoops = [], live = new Set();
  const rnd = (a, b) => a + Math.random() * (b - a), clamp = (x, a, b) => Math.min(b, Math.max(a, x)), num = (x, d) => (Number.isFinite(x) ? x : d);

  // ---- caricamento: i byte si scaricano appena la pagina e' tranquilla, la decodifica parte al primo gesto
  const FIRST = ['step', 'doorOpen', 'doorClose', 'knock', 'knockHard', 'heart', 'scareRush', 'scareStill', 'scareCrawl', 'scareTop', 'doorSlam', 'thunder', 'boom'];
  const files = n => { const m = MAN[n], a = []; for (let i = 1; i <= m.n; i++) a.push(n + '_' + i); if (m.loop) a.push(n + '_loop'); return a; };
  const all = () => { const k = Object.keys(MAN), o = FIRST.filter(n => MAN[n]).concat(k.filter(n => !FIRST.includes(n))); return [].concat(...o.map(files)); };
  function grab(f) {
    return bytes[f] || (bytes[f] = fetch(cfg.base + f + '.ogg').then(r => { if (!r.ok) throw new Error(r.status); return r.arrayBuffer(); })
      .catch(e => { X.errors.push(f + ': ' + e.message); return null; }));
  }
  function need(f) {
    if (bufs[f] || !c) return Promise.resolve(bufs[f] || null);
    return pend[f] || (pend[f] = grab(f).then(b => (b ? c.decodeAudioData(b.slice(0)) : null)).then(b => { bufs[f] = b; bytes[f] = Promise.resolve(null); return b; })
      .catch(e => { X.errors.push(f + ': ' + (e && e.message)); return null; }));
  }
  function pool(list, fn, k) { let i = 0; const go = () => (i < list.length ? fn(list[i++]).then(go) : null); return Promise.all(Array.from({ length: k }, go)); }
  X.loadAll = () => pool(all(), need, 6);
  if (typeof window !== 'undefined' && typeof fetch === 'function' && /^http/.test(cfg.base)) {
    const pre = () => setTimeout(() => pool(all(), grab, 4), 400);
    if (document.readyState === 'complete') pre(); else window.addEventListener('load', pre, { once: true });
  }

  // ---- catena: effetti -> limitatore -> muto -> tetto morbido finale (mai sopra 0 dB). La musica passa di lato, intatta.
  X.attach = function (ctx, musicGain, isMuted) {
    c = ctx; music = musicGain; muted = !!isMuted; t0 = Date.now();
    bus = c.createGain(); bus.gain.value = cfg.level || 1;
    const lim = c.createDynamicsCompressor();
    lim.threshold.value = -4; lim.knee.value = 2; lim.ratio.value = 20; lim.attack.value = 0.002; lim.release.value = 0.16;
    const back = c.createGain(); back.gain.value = 0.86;            // toglie il guadagno automatico del compressore
    out = c.createGain(); out.gain.value = muted ? 0 : 1;
    bus.connect(lim); lim.connect(back); back.connect(out); out.connect(X.sum);
    wetIn = c.createGain(); X.room(cfg.room);
    X.ready = true;
    waitLoops.splice(0).forEach(f => f());
    X.loadAll();
  };
  // nodo finale comune (anche per la musica): lineare fino a 0.8, poi curva dolce che si ferma a 0.97
  X.makeSum = function (ctx) {
    const pre = ctx.createGain(), sh = ctx.createWaveShaper(), N = 8193, cv = new Float32Array(N); pre.gain.value = 0.25;
    for (let i = 0; i < N; i++) { const x = (i / (N - 1) * 2 - 1) * 4, a = Math.abs(x); cv[i] = a <= 0.8 ? x : Math.sign(x) * (0.8 + 0.17 * Math.tanh((a - 0.8) / 0.17)); }
    sh.curve = cv; pre.connect(sh); sh.connect(ctx.destination); X.sum = pre; return pre;
  };
  X.mute = m => { muted = m; if (out) out.gain.setTargetAtTime(m ? 0 : 1, c.currentTime, 0.02); };

  // ---- stanza: [durata, secondi prima del primo riflesso, taglio acuti, quantita']
  const ROOMS = { hotel: [0.9, 0.012, 2400, 0.16], ospedale: [1.7, 0.02, 4200, 0.24], scuola: [1.6, 0.022, 3800, 0.24], cantina: [1.9, 0.016, 2000, 0.28], casa: [0.42, 0.006, 2600, 0.12], scale: [2.3, 0.024, 3600, 0.3] };
  X.room = function (name) {
    if (!c) { cfg.room = name; return; }
    const r = ROOMS[name] || ROOMS[cfg.room] || ROOMS.hotel, sr = c.sampleRate, L = Math.ceil(r[0] * sr), b = c.createBuffer(2, L, sr), p = Math.floor(r[1] * sr);
    for (let ch = 0; ch < 2; ch++) {
      const d = b.getChannelData(ch); let y = 0, e = 0;
      for (let i = p; i < L; i++) { const k = (i - p) / (L - p), a = clamp(r[2] * 6.28 * (1 - 0.6 * k) / sr, 0, 1); y += a * (Math.random() * 2 - 1 - y); d[i] = y * Math.exp(-6.5 * k); }
      for (let j = 0; j < 5; j++) { const q = p + Math.floor((0.004 + 0.011 * j + Math.random() * 0.006) * sr); if (q < L) d[q] += (j % 2 ? -0.5 : 0.5) / (1 + j); }
      for (let i = 0; i < L; i++) e += d[i] * d[i];
      e = 1 / Math.sqrt(e || 1); for (let i = 0; i < L; i++) d[i] *= e;
    }
    const n = c.createConvolver(), g = c.createGain(), old = conv; n.normalize = false; n.buffer = b; g.gain.value = 1;
    wetIn.connect(n); n.connect(g); g.connect(bus); conv = { n, g, wet: r[3] };
    if (old) { old.g.gain.setTargetAtTime(0, c.currentTime, 0.4); setTimeout(() => { wetIn.disconnect(old.n); old.g.disconnect(); }, 2500); }
  };

  // ---- abbassa la musica per uno spavento e poi la fa rientrare
  X.duck = function (to, hold, back) {
    if (!music) return; const g = music.gain, t = c.currentTime;
    g.cancelScheduledValues(t); g.setTargetAtTime(to, t, 0.03); g.setTargetAtTime(1, t + hold, (back || 2) / 3);
  };

  const canPlay = () => X.ready && (X.force || c.state === 'running' || Date.now() - t0 < 600);
  function choose(n) {                                                   // a caso, mai due volte di fila la stessa
    const m = MAN[n].n; if (m === 1) return 1; let i; do i = 1 + Math.floor(Math.random() * m); while (i === last[n] || (m > 4 && i === last[n + '2']));
    last[n + '2'] = last[n]; last[n] = i; return i;
  }
  const FIXED = { gift: 1, buzz: 1, clock: 1, dawn: 1, flies: 1, heart: 1 };
  function strip(o) {                                                    // volume, distanza, posizione, riverbero
    const g = c.createGain(), d = Math.max(0, num(o.dist, 0)), send = c.createGain(), nodes = [g, send]; let end = g;
    const near = 1 / (1 + Math.pow(d / 5, 1.35));
    if (d > 0.5) { const f = c.createBiquadFilter(); f.type = 'lowpass'; f.Q.value = 0.3; f.frequency.value = Math.max(420, 19000 * Math.exp(-d / 5.5)); g.connect(f); end = f; nodes.push(f); }
    let p = null;
    if (c.createStereoPanner) { p = c.createStereoPanner(); p.pan.value = clamp(num(o.pan, 0), -1, 1) * 0.9; end.connect(p); p.connect(bus); nodes.push(p); } else end.connect(bus);
    const w = clamp((conv ? conv.wet : 0.15) * (1 + d * 0.16), 0, 0.75) * (o.dry ? 0.3 : 1);
    send.gain.value = w; end.connect(send); send.connect(wetIn);
    g.gain.value = Math.max(0, num(o.vol, 1)) * near;
    return { g, p, near, free() { nodes.forEach(x => x.disconnect()); } };
  }
  function start(name, b, o, late) {
    const s = c.createBufferSource(), st = strip(o), jit = FIXED[name] || o.fixed ? 0 : 0.045;
    s.buffer = b; s.playbackRate.value = clamp(num(o.rate, 1) * (1 + rnd(-jit, jit)), 0.1, 4);
    st.g.gain.value *= 1 + rnd(-0.12, 0.06) * (o.fixed ? 0 : 1);
    s.connect(st.g); const at = c.currentTime + Math.max(0, num(o.delay, 0) - (late || 0));
    s.start(at); live.add(s);
    s.onended = () => { live.delete(s); st.free(); };
    return { dur: b.duration / s.playbackRate.value, stop(f) { f = num(f, 0.1); const t = c.currentTime; st.g.gain.setTargetAtTime(0, t, f / 3 + 0.001); try { s.stop(t + f + 0.05); } catch (e) { /* gia' finito */ } } };
  }
  const NONE = { dur: 0, stop() {} };
  X.play = function (name, o) {
    o = o || {};
    if (!MAN[name] || !canPlay() || (live.size > 44 && !o.top)) return NONE;
    const f = name + '_' + choose(name), b = bufs[f];
    if (b) return start(name, b, o);
    // non ancora pronto: aspetta un attimo, poi ripiega sul vecchio suono sintetico
    const t1 = Date.now(); let h = null, dead = false, done = false;
    const go = x => { if (done || dead) return; done = true; if (x) h = start(name, x, o, (Date.now() - t1) / 1000); else if (cfg.synth && (!/^a_/.test(name) || /_hit$/.test(name) && !/padrone/.test(name))) { try { cfg.synth(name.replace(/^a_.*/, 'scareRush'), o); } catch (e) { /* audio non critico */ } } };
    need(f).then(go); setTimeout(go, 350);
    return { dur: 0, stop(x) { dead = true; if (h) h.stop(x); } };
  };
  X.loop = function (name, o) {
    o = Object.assign({ vol: 1, pan: 0 }, o); let s = null, st = null, dead = false;
    const h = {
      set(n) { Object.assign(o, n || {}); if (!st) return h; const t = c.currentTime;
        st.g.gain.setTargetAtTime(Math.max(0, num(o.vol, 1)) * st.near, t, 0.12); if (st.p) st.p.pan.setTargetAtTime(clamp(num(o.pan, 0), -1, 1) * 0.9, t, 0.08);
        s.playbackRate.setTargetAtTime(clamp(num(o.rate, 1), 0.1, 4), t, 0.1); return h; },
      stop(f) { if (dead) return; dead = true; if (!s) return; f = num(f, 0.3); const t = c.currentTime; st.g.gain.cancelScheduledValues(t); st.g.gain.setTargetAtTime(0, t, f / 3 + 0.001); s.stop(t + f + 0.1); }
    };
    if (!MAN[name]) return h;
    const run = () => need(MAN[name].loop ? name + '_loop' : name + '_1').then(b => {
      if (dead || !b) return; s = c.createBufferSource(); s.buffer = b; s.loop = true; st = strip(o); const v = st.g.gain.value; st.g.gain.value = 0;
      st.g.gain.setTargetAtTime(v, c.currentTime, 0.1); s.playbackRate.value = clamp(num(o.rate, 1), 0.1, 4); s.connect(st.g); s.start(c.currentTime, Math.random() * b.duration); const q = st; s.onended = () => q.free();
    });
    if (X.ready) run(); else waitLoops.push(run);
    return h;
  };

  // ---- mostri: ogni id ha una famiglia di voce e una sua intonazione fissa
  const FAM = { lungo: 'low', senzavolto: 'breath', piegato: 'dry', doppio: 'many', bocca: 'breath', cucito: 'dry', mani: 'many', stirato: 'low', soffitto: 'dry', lenzuolo: 'many', tremito: 'whisper', torto: 'dry', rovescio: 'breath', portatesta: 'whisper', parete: 'low', strascico: 'breath', valigia: 'dry', tre: 'many' };
  const FAMS = ['dry', 'breath', 'low', 'whisper', 'many'], BODY = { dry: [1.12, 0.8], breath: [1, 0.9], low: [0.8, 1.15], whisper: [1.08, 0.55], many: [0.95, 1] };
  function hash(s) { let h = 2166136261; s = String(s); for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619); return h >>> 0; }
  X.family = id => (OWN[id] ? id : FAM[id] || FAMS[hash(id) % 5]);
  // chi ha campioni tutti suoi (a_<id>_<evento>): millisecondi minimi tra due suoni uguali e sostituti per gli eventi senza campione
  const OWN = {
    compasso: { gap: {}, as: { drag: 'crack', cloth: 'crack' } },
    colonna: { gap: { cloth: 330 }, as: { step: 'hand', drag: 'cloth' } },
    groviglio: { gap: { cloth: 150 }, as: { step: 'hand', drag: 'cloth' } },
    sfasato: { gap: { step: 130 }, as: { drag: 'crack', cloth: 'crack' } },
    cappotto: { gap: { breath: 620 }, as: { drag: 'cloth' } },
    sedia: { gap: { drag: 330, step: 70 }, as: { cloth: 'crack' } },
    padrone: { gap: { breath: 2600, cloth: 1500 }, as: { drag: 'cloth' } }
  };
  const GAP = { step: 90, hand: 60, drag: 600, crack: 150, cloth: 300, breath: 900, reveal: 1200, idle: 2500 }, VOICE = { breath: 1, idle: 1, reveal: 1, windup: 1, hold: 1, eye: 1, exit: 1 };
  const say = {}, phase = {};                                              // la voce in corso e l'ultima fase della recita, per ogni mostro
  const hush = (id, f) => { if (say[id]) { say[id].stop(f); say[id] = null; } };
  // o.st = stato ('lunge', 'lunge2', 'reveal'...), o.wait = secondi tra attack e hold: li passano i giochi
  function own(id, ev, o) {
    const W = OWN[id], now = Date.now(), K = id + ev, ph = phase[id] || { n: '', t: 0 }, since = now - ph.t, lunge = /^lunge/.test(o.st || '');
    if (ev === 'retreat') ev = 'exit'; if (ev === 'idle') ev = 'breath';
    if (ev === 'windup' || ev === 'beat' || ev === 'attack' || ev === 'hold' || ev === 'exit') phase[id] = { n: ev, t: now };
    if (ev === 'beat') { hush(id, 0.22); return NONE; }                       // il tempo falso: smette perfino di respirare
    if (ev === 'breath') {
      if (ph.n === 'windup' && since < 700 || ph.n === 'beat' && since < 900 || ph.n === 'attack' && since < 900 || ph.n === 'exit' && since < 1200) return NONE;      // la carica ha gia' il suo fiato
      // groviglio e padrone: quel "breath" e' il momento in cui si apre l'occhio
      if (id === 'groviglio' && (o.st === 'reveal' || ph.n === 'hold' && since < 1400) || id === 'padrone' && o.st === 'lunge' && ph.n === 'hold' && since < 1600) ev = 'eye';
      else if (ph.n === 'hold' && since < 1200) return NONE;
    }
    let n = 'a_' + id + '_' + ev; if (!MAN[n]) n = 'a_' + id + '_' + (W.as[ev] || 'breath');
    if (ev === 'hold' && (id === 'groviglio' && o.st === 'lunge2')) { ev = 'eye'; n = 'a_groviglio_eye'; o.delay = num(o.delay, 0) + 0.16; }      // qui gli occhi sono gia' aperti quando arriva
    else if (ev === 'hold') o.delay = num(o.delay, 0) + (id === 'padrone' ? 0 : id === 'groviglio' ? 0.06 : 0.3);
    if (ev === 'hold' && id === 'padrone' && o.st === 'lunge2') return NONE;
    const at = now + num(o.delay, 0) * 1000; if (at < (busy[K] || 0)) return NONE; busy[K] = at + num(W.gap[ev], GAP[ev] || 400);
    if (ev === 'attack') { hush(id, 0.1); X.duck(id === 'padrone' ? 0.05 : 0.15, num(o.wait, 0.3) + 0.9, 2.6); o.top = 1; }
    if (VOICE[ev]) hush(id, ev === 'eye' ? 0.04 : 0.15);
    const pre = lunge || ev === 'eye' ? 1 : 0, h = X.play(n, Object.assign({}, o, pre ? { top: 1 } : null));
    if (VOICE[ev]) say[id] = h; return h;
  }
  X.monster = function (id, ev, o) {
    o = Object.assign({}, o); if (!canPlay()) return NONE;
    // la musica resta com'e' durante la carica (richiesta esplicita): si abbassa solo sul colpo. I versi della carica salgono un po' per farsi sentire.
    if (/^lunge/.test(o.st || '') && ev === 'windup') o.vol = num(o.vol, 1) * ({ sfasato: 2.5, groviglio: 2, compasso: 2 }[id] || 1.5);
    if (OWN[id]) return own(id, ev, o);
    const f = X.family(id), b = BODY[f], mine = 0.93 + (hash(id + '#') % 100) / 100 * 0.14, r = num(o.rate, 1), v = num(o.vol, 1), P = (n, vol, rate, x) => X.play(n, Object.assign({}, o, { vol: v * vol, rate: r * rate }, x));
    const now = Date.now() + num(o.delay, 0) * 1000, K = id + ev, wait = num(o.wait, 0);
    if (now < (busy[K] || 0)) return NONE;                                // niente voci accavallate dello stesso mostro
    switch (ev) {
      case 'step': busy[K] = now + 90; if (f === 'dry' && Math.random() < 0.35) P('crack', 0.35, 1.1, { delay: num(o.delay, 0) + 0.04 }); if (f === 'many') P('mStep', 0.55, b[0] * 1.1, { delay: num(o.delay, 0) + rnd(0.05, 0.12) }); return P('mStep', b[1], b[0] * mine);
      case 'hand': busy[K] = now + 60; return P('mHand', 0.9 * b[1], b[0] * mine);
      case 'drag': busy[K] = now + 700; return P('drag', 0.9, b[0] * mine);
      case 'crack': busy[K] = now + 70; return P('crack', f === 'dry' ? 1 : 0.75, mine * (f === 'low' ? 0.8 : 1));
      case 'cloth': busy[K] = now + 250; return P('cloth', 0.9, mine);
      // la recita lunga: carica (prende fiato di nuovo), tempo falso (silenzio), scatto, arrivo, uscita
      case 'windup': busy[K] = now + 500; busy[id + 'breath'] = 0; hush(id, 0.12); return P('cloth', 0.55, 0.85 * mine);
      case 'beat': hush(id, 0.2); busy[id + 'breath'] = now + 400; return NONE;
      // scatto lento: l'urlo aspetta che arrivi addosso, prima si sente solo il corpo che parte
      case 'attack': busy[K] = now + 500; hush(id, 0.1); X.duck(0.12, 0.9 + wait, 2.4); if (wait > 0.42) { P('cloth', 1.2, 0.75 * mine); P('drag', 0.6, 1.25); } return P('v_' + f + '_attack', 1, mine, { top: 1, delay: wait > 0.42 ? wait - 0.08 : 0 });
      case 'exit': case 'retreat': busy[K] = now + 800; hush(id, 0.35); P('cloth', 0.6, 0.8 * mine); return NONE;
      case 'hold': case 'reveal': { const h = P('v_' + f + '_' + ev, 1, mine); say[id] = h; busy[K] = now + Math.max(600, h.dur * 700); return h; }
      case 'breath': case 'idle': { const h = P('v_' + f + '_' + ev, 0.9, mine); say[id] = h; busy[K] = now + Math.max(500, h.dur * 900); return h; }
      default: return NONE;
    }
  };

  // ---- spaventi. Il colpo parte SUBITO (allineato all'immagine). Con {lead:true} prima c'e' il vuoto: il colpo arriva dopo .hit secondi.
  const SC = { rush: 'scareRush', still: 'scareStill', crawl: 'scareCrawl', top: 'scareTop' }; let scareT = 0;
  X.scare = function (kind, o) {
    o = o || {}; if (!SC[kind]) kind = Object.keys(SC)[Math.floor(Math.random() * 4)];
    const hit = o.lead ? X.scareLead[kind] : 0, now = Date.now();
    if (!canPlay() || now - scareT < 350) return { hit, kind }; scareT = now;
    // {mon, st}: chi ha una voce sua colpisce con il suo corpo, non con l'urlo generico. Il padrone che apre l'occhio arriva nel silenzio.
    if (OWN[o.mon]) {
      const shy = o.mon === 'padrone' && o.st !== 'lunge2'; X.duck(0.02, hit + (o.mon === 'padrone' ? 2.6 : 1.3), 3.2);
      if (!shy) X.play('a_' + o.mon + '_hit', { vol: num(o.vol, 1) * 1.05, pan: num(o.pan, 0) * 0.4, delay: hit, fixed: 1, top: 1, dry: 1 });
      return { hit, kind };
    }
    X.duck(0.02, hit + 1.1, 3.2);
    if (hit) X.play(SC[kind] + 'Pre', { vol: 1, fixed: 1, top: 1 });
    X.play(SC[kind], { vol: num(o.vol, 1) * 1.05, pan: num(o.pan, 0) * 0.4, delay: hit, fixed: 1, top: 1, dry: 1 });
    if (kind === 'still' || kind === 'top') X.play('heart', { vol: 0.5, delay: hit + 2.2 }), X.play('heart', { vol: 0.4, delay: hit + 3 });
    return { hit, kind };
  };

  // ---- ambiente: pochi rumori lontani, a caso. [nome, peso, volume, distanza min, max, velocita']
  const AMB = {
    hotel: [['doorClose', 3, 0.9, 9, 16, 0.95], ['pipe', 2, 0.8, 4, 10, 1], ['step', 2, 1.3, 8, 13, 0.92], ['doorCreak', 2, 0.7, 7, 14, 0.9], ['flicker', 2, 0.5, 2, 6, 1], ['wind', 1, 0.5, 4, 8, 0.9], ['knock', 1, 0.8, 9, 14, 0.9], ['handle', 1, 0.8, 5, 9, 0.9]],
    ospedale: [['flicker', 3, 0.7, 1, 5, 1], ['metal', 3, 0.9, 8, 15, 0.9], ['stepStone', 2, 1.3, 9, 15, 0.95], ['drip', 2, 0.9, 3, 8, 1], ['doorClose', 2, 0.9, 10, 16, 0.85], ['breath', 1, 0.6, 7, 11, 0.9], ['pipe', 1, 0.8, 5, 10, 1]],
    scuola: [['doorClose', 3, 1, 10, 17, 0.9], ['stepStone', 3, 1.3, 9, 15, 1], ['flicker', 2, 0.5, 2, 6, 1], ['metal', 2, 0.8, 9, 15, 1.1], ['clock', 2, 1, 2, 5, 1], ['wind', 1, 0.6, 5, 9, 1], ['boardDrop', 1, 0.7, 11, 16, 0.9]],
    cantina: [['drip', 4, 1, 2, 8, 0.9], ['pipe', 4, 1, 3, 9, 0.85], ['chain', 1, 0.9, 7, 12, 0.85], ['metal', 2, 0.9, 7, 14, 0.8], ['stairs', 1, 1, 7, 12, 0.9], ['drag', 1, 0.7, 10, 15, 0.8], ['scratch', 1, 0.6, 6, 11, 0.8]],
    casa: [['pipe', 2, 0.8, 4, 9, 1], ['stairs', 3, 0.9, 6, 11, 0.9], ['wind', 3, 0.6, 3, 7, 0.95], ['doorCreak', 2, 0.6, 7, 12, 0.9], ['clock', 1, 0.9, 2, 4, 1], ['drip', 2, 0.8, 4, 9, 1], ['stepWood', 2, 1, 8, 12, 0.9], ['doorClose', 1, 0.8, 11, 16, 0.9]],
    scale: [['stairs', 3, 1.1, 7, 14, 0.9], ['stepStone', 3, 1.2, 10, 17, 0.95], ['doorSlam', 1, 0.7, 14, 20, 0.85], ['pipe', 2, 0.9, 5, 11, 0.9], ['wind', 2, 0.6, 4, 9, 0.9], ['handle', 1, 0.9, 8, 13, 0.9]]
  };
  const ALIAS = { archivio: 'cantina', condominio: 'scale', uffici: 'scuola', lavanderia: 'ospedale', corridoio: 'hotel', soffitta: 'casa', appartamento: 'casa' };
  let amb = null, ambTimer = 0;
  X.ambience = function (theme) {
    const k = theme == null || theme === false ? '' : String(theme).toLowerCase(), t = k && (AMB[k] ? k : ALIAS[k] || cfg.theme);
    if (t === amb) return t; amb = t; clearTimeout(ambTimer); X.room(t || cfg.room);
    if (t) ambTimer = setTimeout(tick, rnd(4000, 9000)); return t;
  };
  X.ambienceOnce = function () {
    const l = AMB[amb] || AMB[cfg.theme]; let w = Math.random() * l.reduce((a, x) => a + x[1], 0), e = l[0];
    for (const x of l) { w -= x[1]; if (w <= 0) { e = x; break; } }
    if (e[0] === last.amb) e = l[(l.indexOf(e) + 1) % l.length]; last.amb = e[0];
    const pan = rnd(-0.9, 0.9), dist = rnd(e[3], e[4]), o = { vol: e[2] * 0.8, rate: e[5], pan, dist };
    if (/^st/.test(e[0])) for (let i = 0, k = 3 + Math.floor(Math.random() * 3); i < k; i++) X.play(e[0], Object.assign({}, o, { dist: dist + i * 0.9, delay: i * rnd(0.62, 0.74) }));
    else if (e[0] === 'clock') for (let i = 0; i < 5; i++) X.play('clock', Object.assign({}, o, { delay: i * 0.74 }));
    else if (e[0] === 'drip') for (let i = 0; i < 3; i++) X.play('drip', Object.assign({}, o, { delay: i * rnd(0.9, 1.3), vol: o.vol * (1 - i * 0.2) }));
    else X.play(e[0], o);
  };
  function tick() {
    if (canPlay() && !muted && !document.hidden && Date.now() - scareT > 5000) X.ambienceOnce();
    ambTimer = setTimeout(tick, rnd(7000, 19000));
  }
  X.own = Object.keys(OWN); X.names = () => Object.keys(MAN);
  X.state = () => ({ loaded: Object.keys(bufs).filter(k => bufs[k]).length, total: all().length, live: live.size, errors: X.errors.slice() });
  return X;
}
/* ==== MOTORE CAMPIONI: FINE ==== */

  const S = {};                                        // ripieghi sintetici
  const X = makeSfx({
    base: new URL('../sfx/', document.currentScript ? document.currentScript.src : location.href).href, room: 'casa', theme: 'casa', level: 1.5,
    synth(name, o) {
      if (/^(knock|doorShake|glassHand)/.test(name)) S.knock(1, name !== 'knock'); else if (/^door(Open|Creak)/.test(name)) S.creak();
      else if (/^(doorSlam|doorClose|board)/.test(name)) S.slam(); else if (name === 'heart') S.heartbeat(o.vol == null ? 0.6 : o.vol * 0.7);
      else if (/^scare[A-Z][a-z]+$/.test(name) || /_attack$/.test(name)) S.scare(); else if (/^(boom|thunder)$/.test(name)) S.boom(); else if (name === 'wind') S.gust();
    }
  });
  const A = { ctx: null, master: null, muted: false, ready: false };
  let noiseBuf = null, breathGain = null, droneGain = null, music = null, breathL = null, lastLight = 0;

  function now() { return A.ctx.currentTime; }

  A.init = function () {
    if (A.ready) { if (A.ctx.state === 'suspended') A.ctx.resume().catch(() => {}); return; }
    try {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return;
      A.ctx = new AC();
      A.master = A.ctx.createGain();
      A.master.gain.value = A.muted ? 0 : 0.8;
      const comp = A.ctx.createDynamicsCompressor();
      A.master.connect(comp); comp.connect(X.makeSum(A.ctx));
      music = A.ctx.createGain(); music.connect(A.master);   // solo per abbassare il fondo durante gli spaventi
      noiseBuf = A.ctx.createBuffer(1, A.ctx.sampleRate * 2, A.ctx.sampleRate);
      const d = noiseBuf.getChannelData(0);
      for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
      startDrone(); startBreath();
      X.attach(A.ctx, music, A.muted);
      A.ready = true;
      if (!A.theme) A.ambience('casa');
      if (A.ctx.state === 'suspended') A.ctx.resume().catch(() => {});
    } catch (e) { A.ready = false; }
  };

  A.setMuted = function (m) {
    A.muted = m;
    if (A.ready) { A.master.gain.setTargetAtTime(m ? 0 : 0.8, now(), 0.05); X.mute(m); }
  };

  function noise(loop) {
    const s = A.ctx.createBufferSource(); s.buffer = noiseBuf; s.loop = !!loop; return s;
  }
  function env(g, t, peak, attack, decay) {
    g.gain.cancelScheduledValues(t);
    g.gain.setValueAtTime(0.0001, t);
    g.gain.linearRampToValueAtTime(peak, t + attack);
    g.gain.exponentialRampToValueAtTime(0.0001, t + attack + decay);
  }
  function tone(type, f0, f1, t, dur, peak, attack) {
    const o = A.ctx.createOscillator(), g = A.ctx.createGain();
    o.type = type; o.frequency.setValueAtTime(f0, t);
    if (f1 !== f0) o.frequency.exponentialRampToValueAtTime(Math.max(1, f1), t + dur);
    env(g, t, peak, attack || 0.005, dur);
    o.connect(g); g.connect(A.master); o.start(t); o.stop(t + dur + 0.1);
  }
  function burst(t, dur, peak, freq, q, type) {
    const s = noise(), f = A.ctx.createBiquadFilter(), g = A.ctx.createGain();
    f.type = type || 'lowpass'; f.frequency.value = freq; f.Q.value = q || 0.7;
    env(g, t, peak, 0.004, dur);
    s.connect(f); f.connect(g); g.connect(A.master);
    s.start(t, Math.random()); s.stop(t + dur + 0.1);
  }

  function startDrone() {
    droneGain = A.ctx.createGain(); droneGain.gain.value = 0.11;
    const f = A.ctx.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = 180;
    [41.2, 41.9, 61.7].forEach((hz, i) => {
      const o = A.ctx.createOscillator(); o.type = i === 2 ? 'triangle' : 'sawtooth';
      o.frequency.value = hz; o.connect(f); o.start();
    });
    const lfo = A.ctx.createOscillator(), lg = A.ctx.createGain();
    lfo.frequency.value = 0.07; lg.gain.value = 60; lfo.connect(lg); lg.connect(f.frequency); lfo.start();
    f.connect(droneGain); droneGain.connect(music);
  }
  function startBreath() {
    breathGain = A.ctx.createGain(); breathGain.gain.value = 0;
    const s = noise(true), f = A.ctx.createBiquadFilter(), am = A.ctx.createGain();
    f.type = 'bandpass'; f.frequency.value = 700; f.Q.value = 0.8;
    am.gain.value = 0.5;
    const lfo = A.ctx.createOscillator(), lg = A.ctx.createGain();
    lfo.frequency.value = 0.42; lg.gain.value = 0.5; lfo.connect(lg); lg.connect(am.gain); lfo.start();
    s.connect(f); f.connect(am); am.connect(breathGain); breathGain.connect(A.master); s.start();
  }

  function guard(fn) {
    return function () {
      if (!A.ready || A.ctx.state !== 'running') return;
      try { fn.apply(null, arguments); } catch (e) { /* audio non critico */ }
    };
  }

  // ---------- interfaccia comune (identica in Corridoio 404). dist e' in metri, pan -1..1 ----------
  A.play = (name, o) => X.play(name, o);
  A.loop = (name, o) => X.loop(name, o);
  A.monster = (id, event, o) => X.monster(id, event, o);
  A.scare = (kind, o) => X.scare(kind, o);
  A.ambience = theme => (A.theme = X.ambience(theme));

  // ---------- vecchi nomi, ora su registrazioni ----------
  A.setBreath = guard(function (level) {                // qualcuno respira dietro la porta
    if (level > 0) { if (!breathL) breathL = A.loop('breath', { vol: 0 }); breathL.set({ vol: level * 1.3 }); }
    else if (breathL) { breathL.stop(0.8); breathL = null; }
  });
  A.setTension = guard(function (level) { droneGain.gain.setTargetAtTime(0.11 + level * 0.1, now(), 0.4); });

  A.knock = guard(function (n, heavy) {                 // nocche: ritmo umano, mai uguale
    let t = 0;
    for (let i = 0; i < (n || 3); i++) { A.play(heavy ? 'knockHard' : 'knock', { delay: t, vol: 0.85 + Math.random() * 0.2, rate: heavy ? 0.95 : 1 }); t += (heavy ? 0.36 : 0.23) * (0.9 + Math.random() * 0.25); }
  });
  A.heartbeat = guard(function (strength) { A.play('heart', { vol: 0.35 + 0.65 * strength }); });
  A.chime = guard(function () { A.play('lock', { vol: 0.8, delay: 0.25 }); light(0.8, 0.5); });
  A.creak = guard(function () { A.play('doorOpen'); });
  A.slam = guard(function () { A.play('boardHit'); A.play('doorSlam', { vol: 0.55 }); });
  A.sting = guard(function () { A.play('boom', { vol: 0.75 }); A.play('reverse', { vol: 0.5, rate: 0.9 }); X.duck(0.3, 0.8, 2); });
  A.blip = guard(function () { light(1, 0); });
  A.gust = guard(function () { A.play('wind', { rate: 1.25, vol: 1.3 }); A.play('candleOut', { delay: 0.5, vol: 0.9 }); });
  A.flash = guard(function () { A.play('thunder', { vol: 0.9 }); A.play('flicker', { vol: 0.5 }); });
  A.boom = guard(function () { A.play('boom'); });
  A.tick = guard(function () { A.play('clock', { vol: 1.5 }); });
  A.dawn = guard(function () { A.play('dawn'); });
  function light(vol, delay) { const t = Date.now(); if (t - lastLight < 300) return; lastLight = t; A.play('matchLight', { vol: vol, delay: delay }); }

  // ---------- ripieghi sintetici (solo se un file non si carica) ----------
  S.knock = guard(function (n, heavy) {
    const t = now();
    for (let i = 0; i < (n || 3); i++) {
      const tt = t + i * (heavy ? 0.34 : 0.22);
      tone('sine', heavy ? 95 : 130, 50, tt, 0.16, heavy ? 0.9 : 0.6);
      burst(tt, 0.07, heavy ? 0.5 : 0.35, 900, 1);
    }
  });
  S.heartbeat = guard(function (strength) {
    const t = now(), p = 0.25 + 0.5 * strength;
    tone('sine', 62, 38, t, 0.14, p); tone('sine', 56, 34, t + 0.17, 0.16, p * 0.75);
  });
  S.chime = guard(function () {
    const t = now();
    tone('triangle', 330, 330, t, 0.5, 0.22, 0.01); tone('triangle', 494, 494, t + 0.12, 0.7, 0.2, 0.01);
  });
  S.creak = guard(function () {
    const t = now(), o = A.ctx.createOscillator(), f = A.ctx.createBiquadFilter(), g = A.ctx.createGain();
    o.type = 'sawtooth'; o.frequency.setValueAtTime(70, t); o.frequency.linearRampToValueAtTime(140, t + 0.5);
    f.type = 'bandpass'; f.frequency.setValueAtTime(500, t); f.frequency.linearRampToValueAtTime(1400, t + 0.5); f.Q.value = 6;
    env(g, t, 0.28, 0.05, 0.5); o.connect(f); f.connect(g); g.connect(A.master); o.start(t); o.stop(t + 0.7);
  });
  S.slam = guard(function () {
    const t = now(); tone('sine', 110, 36, t, 0.3, 1); burst(t, 0.18, 0.7, 500, 0.8); burst(t + 0.02, 0.05, 0.4, 3000, 1, 'highpass');
  });
  S.sting = guard(function () {
    const t = now();
    [233, 247, 349].forEach((hz, i) => tone('sawtooth', hz, hz * 0.5, t + i * 0.02, 1.1, 0.16, 0.01));
    tone('sine', 70, 30, t, 0.9, 0.6);
  });
  S.scare = guard(function () {
    const t = now();
    burst(t, 0.9, 0.9, 2400, 0.5, 'bandpass');
    tone('sawtooth', 180, 1400, t, 0.35, 0.4, 0.01);
    tone('square', 1480, 160, t + 0.3, 0.6, 0.22, 0.01);
    tone('sine', 50, 28, t, 1.0, 1);
  });
  S.blip = guard(function () {
    const t = now(); tone('square', 660, 660, t, 0.08, 0.1); tone('square', 990, 990, t + 0.08, 0.12, 0.1);
  });
  S.gust = guard(function () {
    const t = now(), s = noise(), f = A.ctx.createBiquadFilter(), g = A.ctx.createGain();
    f.type = 'bandpass'; f.Q.value = 1.5; f.frequency.setValueAtTime(300, t);
    f.frequency.exponentialRampToValueAtTime(1800, t + 0.5); f.frequency.exponentialRampToValueAtTime(250, t + 1.2);
    env(g, t, 0.55, 0.35, 0.9); s.connect(f); f.connect(g); g.connect(A.master); s.start(t); s.stop(t + 1.5);
  });
  S.flash = guard(function () {
    const t = now(); burst(t, 0.25, 0.5, 5000, 0.7, 'highpass'); tone('sine', 1760, 880, t, 0.5, 0.18);
  });
  S.boom = guard(function () {
    const t = now(); tone('sine', 80, 22, t, 1.8, 1, 0.01); burst(t, 1.2, 0.6, 220, 0.7);
    tone('sawtooth', 55, 110, t + 0.3, 1.6, 0.25, 0.6);
  });
  S.tick = guard(function () { tone('square', 1200, 1200, now(), 0.03, 0.06); });
  S.dawn = guard(function () {
    const t = now();
    [262, 330, 392, 523].forEach((hz, i) => tone('triangle', hz, hz, t + i * 0.22, 1.6, 0.2, 0.05));
  });

  A.sfx = X;
  window.VAudio = A;
})();
