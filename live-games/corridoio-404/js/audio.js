'use strict';
// Musica di fondo procedurale (WebAudio, invariata) + effetti da registrazioni vere (sfx/, CC0).
// Parte solo dopo il primo gesto dell'utente. I vecchi effetti sintetici restano solo come ripiego se un file manca.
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

const Sfx404 = makeSfx({
  base: new URL('../sfx/', document.currentScript ? document.currentScript.src : location.href).href, room: 'hotel', theme: 'hotel', level: 1.5,
  synth(name, o) {                                     // ripiego: il suono sintetico piu' vicino, oppure niente
    const A = AudioSys, S = A.old;
    if (/^(step|stairs|mStep)/.test(name)) S.step.call(A); else if (/^door(Open|Creak)/.test(name)) S.creak.call(A);
    else if (/^(knock|doorShake|boardHit|doorClose)/.test(name)) S.knock.call(A, o.pan); else if (name === 'heart') S.heart.call(A, o.vol == null ? 1 : o.vol);
    else if (/^scare[A-Z][a-z]+$/.test(name) || /_attack$/.test(name)) S.sting.call(A); else if (/^(thunder|boom|doorSlam)$/.test(name)) S.thunder.call(A);
  }
});
const AudioSys = {
  sfx: Sfx404,
  ctx: null, muted: false, master: null, music: null, nb: null, buzzG: null, droneF: null,

  init() {
    if (this.ctx) { if (this.ctx.state === 'suspended') this.ctx.resume(); return; }
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    try {
      const c = this.ctx = new AC();
      this.master = c.createGain();
      this.master.gain.value = this.muted ? 0 : 0.8;
      const comp = c.createDynamicsCompressor();
      this.master.connect(comp); comp.connect(Sfx404.makeSum(c));
      this.music = c.createGain(); this.music.connect(this.master);   // solo per abbassare il fondo durante gli spaventi
      const len = c.sampleRate * 2, b = c.createBuffer(1, len, c.sampleRate), d = b.getChannelData(0);
      for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
      this.nb = b;
      this.startDrone();
      Sfx404.attach(c, this.music, this.muted);
      if (!this.theme) this.ambience('hotel');
    } catch (e) { this.ctx = null; }
  },

  toggleMute() {
    this.muted = !this.muted;
    if (this.master) this.master.gain.value = this.muted ? 0 : 0.8;
    Sfx404.mute(this.muted);
  },

  out(pan) {
    const c = this.ctx;
    if (pan && c.createStereoPanner) {
      const p = c.createStereoPanner(); p.pan.value = pan; p.connect(this.master); return p;
    }
    return this.master;
  },

  // tone/noise grezzi: usati dalla musica della caccia. Le due chiamate dirette del gioco (colpi, scambio porte) diventano suoni veri.
  tone(f, dur, o) {
    if (!this.ctx) return;
    if (f === 120 && o && o.to === 55 && o.vol === 0.8 && !o.raw) { this.play('knock', { pan: o.pan, delay: o.at }); return; }
    o = o || {};
    const c = this.ctx, t = c.currentTime + (o.at || 0);
    const os = c.createOscillator(), g = c.createGain();
    os.type = o.type || 'sine';
    os.frequency.setValueAtTime(f, t);
    if (o.to) os.frequency.exponentialRampToValueAtTime(o.to, t + dur);
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(o.vol || 0.3, t + (o.att || 0.01));
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    os.connect(g); g.connect(this.out(o.pan));
    os.start(t); os.stop(t + dur + 0.05);
  },

  noise(dur, o) {
    if (!this.ctx) return;
    if (o && o.fto === 1200 && o.f === 400 && !o.raw) { this.play('drag', { rate: 1.3 }); this.play('doorShake', { vol: 0.6 }); return; }
    o = o || {};
    const c = this.ctx, t = c.currentTime + (o.at || 0);
    const s = c.createBufferSource(); s.buffer = this.nb; s.loop = true;
    const f = c.createBiquadFilter(); f.type = o.ft || 'lowpass';
    f.frequency.setValueAtTime(o.f || 800, t);
    if (o.fto) f.frequency.exponentialRampToValueAtTime(o.fto, t + dur);
    f.Q.value = o.q || 0.7;
    const g = c.createGain();
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(o.vol || 0.3, t + (o.att || 0.005));
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    s.connect(f); f.connect(g); g.connect(this.out(o.pan));
    s.start(t, Math.random()); s.stop(t + dur + 0.05);
  },

  startDrone() {
    const c = this.ctx;
    const lp = c.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 170;
    const g = c.createGain(); g.gain.value = 0.16;
    [55, 55.6, 82.1].forEach((f, i) => {
      const o = c.createOscillator(); o.type = i === 2 ? 'triangle' : 'sawtooth'; o.frequency.value = f;
      o.connect(lp); o.start();
    });
    lp.connect(g); g.connect(this.music);
    this.droneF = lp;
    // vento
    const s = c.createBufferSource(); s.buffer = this.nb; s.loop = true;
    const bp = c.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 320; bp.Q.value = 0.6;
    const wg = c.createGain(); wg.gain.value = 0.035;
    const lfo = c.createOscillator(); lfo.frequency.value = 0.09;
    const lg = c.createGain(); lg.gain.value = 180;
    lfo.connect(lg); lg.connect(bp.frequency); lfo.start();
    s.connect(bp); bp.connect(wg); wg.connect(this.music); s.start();
    // ronzio delle mosche (spento di default)
    const bo = c.createOscillator(); bo.type = 'sawtooth'; bo.frequency.value = 190;
    const bl = c.createOscillator(); bl.frequency.value = 27;
    const blg = c.createGain(); blg.gain.value = 30; bl.connect(blg); blg.connect(bo.frequency); bl.start();
    const bf = c.createBiquadFilter(); bf.type = 'bandpass'; bf.frequency.value = 900; bf.Q.value = 2;
    this.buzzG = c.createGain(); this.buzzG.gain.value = 0;
    bo.connect(bf); bf.connect(this.buzzG); this.buzzG.connect(this.master); bo.start();
  },

  setBuzz(on) {
    if (!this.ctx || !this.buzzG) return;
    // mosche vere; il vecchio ronzio elettronico resta muto
    if (on && !this.fliesL) this.fliesL = this.loop('flies', { vol: 0.9 });
    else if (!on && this.fliesL) { this.fliesL.stop(0.6); this.fliesL = null; }
  },
  setTension(x) { // 0..1, apre il filtro del drone
    if (!this.ctx || !this.droneF) return;
    this.droneF.frequency.setTargetAtTime(170 + x * 500, this.ctx.currentTime, 0.3);
  },

  // ---------- interfaccia comune (identica in La Veglia). dist e' in metri, pan -1..1 ----------
  play(name, o) { return Sfx404.play(name, o); },
  loop(name, o) { return Sfx404.loop(name, o); },
  monster(id, event, o) { return Sfx404.monster(id, event, o); },
  scare(kind, o) { return Sfx404.scare(kind, o); },
  ambience(theme) { this.theme = Sfx404.ambience(theme); return this.theme; },

  // ---------- vecchi nomi, ora su registrazioni ----------
  step() { this.play('step'); },
  creak() { this.play('doorOpen'); },
  knock(pan) { this.play('knock', { pan: pan }); },
  heart(v) { this.play('heart', { vol: v == null ? 1 : v }); },
  sting() { this.scare(); },
  buzzErr() { this.play('handle'); },
  chime() { this.play('doorClose', { vol: 0.7, dist: 2 }); },
  note(i) { this.play('knock', { pan: [-0.8, 0, 0.8][i] || 0, rate: [0.82, 1, 1.22][i] || 1, fixed: 1, vol: 1.2 }); },
  gift() { this.play('gift'); },
  tick() { this.play('clock'); },
  chaseBeat(i) {
    const f = [55, 55, 65.4, 55, 49, 55, 73.4, 61.7][i % 8];
    this.tone(f, 0.16, { type: 'sawtooth', vol: 0.22 });
    if (i % 2 === 0) this.noise(0.05, { ft: 'highpass', f: 5000, vol: 0.08 });
    if (i % 4 === 0) this.tone(90, 0.12, { vol: 0.5, to: 40 });
  },
  thunder() { this.play('thunder'); },

  // ---------- ripieghi sintetici (solo se un file non si carica) ----------
  old: {
    step() { this.noise(0.12, { f: 220, vol: 0.5 }); this.tone(70, 0.1, { vol: 0.25, to: 45 }); },
    creak() {
      this.tone(180, 0.75, { type: 'sawtooth', vol: 0.09, to: 420, att: 0.1 });
      this.tone(187, 0.75, { type: 'square', vol: 0.04, to: 395, att: 0.15 });
      this.noise(0.7, { ft: 'bandpass', f: 700, fto: 1600, q: 6, vol: 0.12, att: 0.1 });
    },
    knock(pan) {
      this.tone(120, 0.16, { vol: 0.8, to: 55, pan: pan, raw: 1 });
      this.noise(0.05, { f: 1500, vol: 0.35, pan: pan });
    },
    heart(v) {
      this.tone(62, 0.14, { vol: 0.5 * v, to: 38 });
      this.tone(55, 0.16, { vol: 0.4 * v, to: 34, at: 0.17 });
    },
    sting() {
      [196, 207.6, 277.2, 293.7, 415.3].forEach(f => this.tone(f, 1.3, { type: 'sawtooth', vol: 0.13, to: f * 0.8 }));
      this.noise(1.1, { ft: 'highpass', f: 1800, vol: 0.28 });
      this.tone(48, 1.2, { vol: 0.7, to: 28 });
    },
    buzzErr() { this.tone(110, 0.3, { type: 'square', vol: 0.18, to: 70 }); },
    chime() { this.tone(523, 0.5, { vol: 0.16 }); this.tone(784, 0.7, { vol: 0.13, at: 0.1 }); },
    note(i) { this.tone([262, 330, 392][i] || 440, 0.4, { type: 'triangle', vol: 0.3 }); },
    gift() { [659, 784, 988, 1319].forEach((f, i) => this.tone(f, 0.28, { type: 'triangle', vol: 0.14, at: i * 0.07 })); },
    tick() { this.tone(1100, 0.04, { type: 'square', vol: 0.05 }); },
    thunder() { this.noise(0.9, { f: 500, fto: 90, vol: 0.5 }); }
  }
};
