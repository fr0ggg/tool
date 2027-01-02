'use strict';
// CORRIDOIO 404 - modo telefono, da soli: si accende solo con window.MOBILE = true (oppure ?mobile=1 per provarlo).
// Senza, window.MOB non esiste e il resto del gioco resta quello della LIVE su PC.
// Qui: misure dello schermo, tocco, pausa, audio sbloccato dal dito, vibrazione, e il "regista" che da solo fa arrivare caccia e sabotaggi.
if (window.MOBILE || /[?&]mobile=1/.test(String(location.search || ''))) window.MOB = (() => {
  // ---------- regole del gioco in solitaria: nessuno manda like, la luce si riguadagna scegliendo bene
  const L = CONFIG.light; L.decayPerSec = 1 / 35; L.correct = 0.05; L.hit = 0.1;
  CONFIG.timer.min = 4.5; CONFIG.timer.cacciaMul = 0.6;
  CONFIG.lightDropChance = 0.18; CONFIG.amulet.dropChance = 0.12;
  CONFIG.boss.fugaWin = 3.6;
  CONFIG.restartDelay = 1e9;                    // si riparte con un tocco

  const M = { w: 360, h: 640, ratio: 9 / 16, left: 0, top: 0, ver: 0, safe: { t: 0, r: 0, b: 0, l: 0 }, paused: false, lost: false, taps: [], cue: false, cueT: 0 };
  const mem = (k, v) => { try { if (v === undefined) return localStorage.getItem('c404_' + k); localStorage.setItem('c404_' + k, v); } catch (e) { /* senza memoria va bene lo stesso */ } return null; };
  const seen = { door: mem('cue') === '1', rito: mem('cueRito') === '1' };
  const MUTE = { s: 44 };                       // bersaglio dell'icona, in px veri

  // ---------- pagina: niente scorrimento, zoom, menu o selezione
  let vp = document.querySelector('meta[name=viewport]');
  if (!vp) { vp = document.createElement('meta'); vp.name = 'viewport'; document.head.appendChild(vp); }
  vp.content = 'width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover';
  const css = document.createElement('style');
  css.textContent = 'html,body{margin:0;padding:0;width:100%;height:100%;overflow:hidden;overscroll-behavior:none;background:#000;touch-action:none;-webkit-touch-callout:none;-webkit-text-size-adjust:100%;user-select:none;-webkit-user-select:none;-webkit-tap-highlight-color:transparent}' +
    '#c,#gl{position:fixed!important;transform:none!important;touch-action:none;outline:none}#dbg{display:none!important}' +
    '#mobBox{position:fixed;inset:0;visibility:hidden;pointer-events:none;box-sizing:border-box;padding:env(safe-area-inset-top,0px) env(safe-area-inset-right,0px) env(safe-area-inset-bottom,0px) env(safe-area-inset-left,0px)}';
  document.head.appendChild(css);
  const probe = document.createElement('div'); probe.id = 'mobBox'; document.body.appendChild(probe);
  const stop = e => { if (e.cancelable) e.preventDefault(); };
  ['contextmenu', 'selectstart', 'dragstart', 'gesturestart', 'gesturechange', 'dblclick'].forEach(n => document.addEventListener(n, stop));
  document.addEventListener('touchmove', stop, { passive: false });

  // ---------- misure: riempie tutto da 3:4 a 9:22,5 circa; di traverso resta il riquadro verticale al centro
  M.measure = () => {
    const r = probe.getBoundingClientRect(), vv = window.visualViewport;
    let ww = r.width || window.innerWidth, wh = r.height || window.innerHeight;
    if (vv && Math.abs(vv.scale - 1) < 0.01 && vv.width > 50 && vv.height > 50) { ww = Math.min(ww, vv.width); wh = Math.min(wh, vv.height); }
    ww = Math.max(1, ww); wh = Math.max(1, wh);
    let a = ww / wh; a = a > 0.9 ? 9 / 16 : Math.min(0.78, Math.max(0.4, a));
    let w = Math.min(ww, wh * a), h = w / a;
    if (Math.abs(ww - w) < 1.5) w = ww; if (Math.abs(wh - h) < 1.5) h = wh;
    const st = getComputedStyle(probe), px = k => parseFloat(st[k]) || 0;
    M.safe = { t: px('paddingTop'), r: px('paddingRight'), b: px('paddingBottom'), l: px('paddingLeft') };
    const left = (ww - w) / 2, top = (wh - h) / 2, ch = w !== M.w || h !== M.h || left !== M.left || top !== M.top;
    Object.assign(M, { w, h, left, top, ratio: w / h, ww });
    if (ch) M.ver++;
    return M;
  };
  const again = () => { if (typeof resize === 'function') resize(); };
  const relay = () => { again(); setTimeout(again, 120); setTimeout(again, 500); };      // dopo una rotazione le misure arrivano tardi
  window.addEventListener('resize', relay); window.addEventListener('orientationchange', relay);
  if (window.visualViewport) window.visualViewport.addEventListener('resize', relay);
  if (window.ResizeObserver) new ResizeObserver(again).observe(probe);

  // ---------- vibrazione e suono
  M.vib = p => { try { if (navigator.vibrate && !M.paused) navigator.vibrate(p); } catch (e) { /* */ } };
  M.unlock = () => {                            // sui telefoni l'audio parte solo quando il dito si alza
    try { if (navigator.audioSession) navigator.audioSession.type = 'playback'; } catch (e) { /* solo iOS recenti */ }
    try { AudioSys.init(); const c = AudioSys.ctx; if (c && c.state !== 'running' && !M.paused) { const p = c.resume(); if (p && p.catch) p.catch(() => {}); } } catch (e) { /* */ }
  };
  if (mem('muto') === '1') { try { AudioSys.toggleMute(); } catch (e) { /* */ } }

  // ---------- pausa quando la pagina non si vede
  function pause(on) {
    if (M.paused === on) return; M.paused = on;
    try { const c = AudioSys.ctx; if (c) { const p = on ? c.suspend() : c.resume(); if (p && p.catch) p.catch(() => {}); } } catch (e) { /* */ }
    if (on) { try { if (navigator.vibrate) navigator.vibrate(0); } catch (e) { /* */ } } else relay();
  }
  document.addEventListener('visibilitychange', () => pause(!!document.hidden));
  window.addEventListener('pagehide', () => pause(true));
  window.addEventListener('pageshow', () => pause(!!document.hidden));

  // ---------- 30 fotogrammi al secondo, fermo in pausa. true = salta questo giro
  let lastF = -1e9;
  M.skip = now => { if (M.paused || M.lost) { M.held = true; return true; } if (now - lastF < 28) return true; lastF = now; return false; };

  // ---------- tocco: meta' sinistra, meta' destra
  let lastTap = -1e9, lastPos = -1;
  M.muteRect = () => ({ x: M.left + M.w - MUTE.s - 8 - M.safe.r, y: M.top + 8 + M.safe.t, s: MUTE.s });
  const onMute = (x, y) => { const r = M.muteRect(); return x >= r.x && x <= r.x + r.s && y >= r.y && y <= r.y + r.s; };
  M.attach = () => {
    const down = e => {
      stop(e);
      if (e.pointerType === 'mouse' && e.button) return;
      const now = performance.now(), pos = e.clientX < M.left + M.w / 2 ? 0 : 1, st = S.state;
      if (st === 'title' || st === 'gameover') return;      // questi si decidono quando il dito si alza (serve per l'audio)
      if (now - lastTap < (pos === lastPos ? 180 : 90)) return;      // doppio tocco involontario, due dita insieme
      if (st === 'room' && S.room.t < 0.25) return;
      const ok = st === 'room' || (st === 'boss' && /input|pick/.test(S.room.boss.phase) && S.room.boss.pt > 0.12);
      lastTap = now; lastPos = pos;
      M.taps.push({ x: (e.clientX - M.left) / M.w * W, y: (e.clientY - M.top) / M.w * W, t: 0, ok }); if (M.taps.length > 4) M.taps.shift();
      if (!ok) return;
      M.vib(12);
      M.cue = false;
      if (st === 'room') { if (!seen.door) { seen.door = true; mem('cue', '1'); } } else if (S.room.boss.type === 'rito' && !seen.rito) { seen.rito = true; mem('cueRito', '1'); }
      onButton(pos);
    };
    const up = e => {
      M.unlock();
      if (S.state !== 'title' && S.state !== 'gameover') return;
      if (S.state === 'title' && onMute(e.clientX, e.clientY)) { AudioSys.toggleMute(); mem('muto', AudioSys.muted ? '1' : '0'); return; }
      if (M.start() && performance.now() - lastTap > 400) { lastTap = performance.now(); startGame(); }
    };
    document.addEventListener('pointerdown', down); document.addEventListener('pointerup', up);      // tutto lo schermo, anche fuori dal riquadro
    ['touchend', 'click'].forEach(n => document.addEventListener(n, M.unlock, { passive: true }));
  };

  // ---------- il regista: chiamato a ogni stanza nuova
  const D = { nextHunt: 0, sab: 0 };
  M.onRoom = () => {
    const n = S.roomN, k = n % CONFIG.boss.every, first = n <= OPT.startRoom;
    if (first) { D.nextHunt = n + 5 + rint(3); D.sab = 0; }
    M.cue = false; M.cueT = 0;
    if (k === 0) return;
    if (S.caccia.left > 0) return;
    if (n >= D.nextHunt && k >= 1 && k <= CONFIG.boss.every - 3) {      // tre stanze di caccia, mai a cavallo di una prova
      S.caccia = { left: 3, name: '', fresh: false }; D.nextHunt = n + 9 + rint(5);
      S.shake = 0.6; Snd.play('riser'); M.vib([30, 60, 30]); return;
    }
    D.sab++;
    if (n >= 5 && D.sab >= 2 && Math.random() < 0.1 + 0.07 * D.sab) {      // i sabotaggi che di solito manda la chat
      const pool = ['blackout']; if (n >= 8) pool.push('shuffle'); if (n >= 13) pool.push('fake');
      S.pendingSab.push(pick(pool)); D.sab = 0;
    } else if (n >= 5 && S.lives === 1 && !S.amulets && Math.random() < 0.1) S.pendingReveal = true;      // un po' di pieta': la porta giusta si illumina
  };
  // primo contatto senza parole: due tocchi che pulsano sulle porte, solo la prima volta
  M.tick = dt => {
    for (let i = M.taps.length - 1; i >= 0; i--) if ((M.taps[i].t += dt) > 0.45) M.taps.splice(i, 1);
    const b = S.state === 'boss' ? S.room.boss : null;
    if (!seen.door && S.state === 'room' && S.room.t > 1.2) M.cue = true;
    else if (!seen.rito && b && b.type === 'rito' && b.phase === 'input' && b.input === 0 && b.pt > 1) M.cue = true;
    else if (S.state !== 'room' && S.state !== 'boss') M.cue = false;
    M.cueT = M.cue ? M.cueT + dt : 0;
  };
  M.start = () => !!window.Scene3D && (S.state === 'title' ? S.t > 0.3 : S.state === 'gameover' && S.t > 1.6);      // si puo' (ri)cominciare
  M.slow = () => (M.cue ? 0.35 : 1);

  // ---------- disegno sopra la scena (ctx gia' in unita' da 1080 di larghezza)
  const ring = (c, x, y, r, a, lw) => { c.beginPath(); c.arc(x, y, r, 0, 7); c.lineWidth = lw || 3; c.strokeStyle = 'rgba(232,226,210,' + a + ')'; c.stroke(); };
  M.draw = (c, VH) => {
    const u = W / M.w;
    M.taps.forEach(p => { const q = p.t / 0.45; ring(c, p.x, p.y, 40 + 90 * q, (p.ok ? 0.42 : 0.16) * (1 - q), 5); });
    if (M.start()) {                            // titolo e fine: un tocco che pulsa
      const k = (S.time * 0.6) % 1, y = VH * 0.84; ring(c, 540, y, 22 + k * 52, 0.6 * (1 - k), 4); c.beginPath(); c.arc(540, y, 13, 0, 7); c.fillStyle = 'rgba(232,226,210,.5)'; c.fill();
    }
    if (M.cue && Math.abs(Scene3D.mod.yaw) < 0.08) [320, 760].forEach((x, i) => {
      const p = ((M.cueT + i * 0.9) % 1.8) / 1.8, y = VH / 2 + 50, a = Math.min(1, M.cueT / 0.6);
      const g = c.createRadialGradient(x, y, 0, x, y, 150); g.addColorStop(0, 'rgba(255,232,190,' + 0.2 * a * (1 - p) + ')'); g.addColorStop(1, 'rgba(255,232,190,0)');
      c.fillStyle = g; c.fillRect(x - 150, y - 150, 300, 300);
      ring(c, x, y, 26 + 74 * p, 0.55 * a * (1 - p), 5);
      c.beginPath(); c.arc(x, y, 15 - 4 * Math.min(1, p * 4) * (p < 0.3 ? 1 : 0), 0, 7); c.fillStyle = 'rgba(232,226,210,' + 0.5 * a + ')'; c.fill();
    });
    if (S.state === 'title') {                  // altoparlante piccolo; barrato = muto
      const r = M.muteRect(), x = (r.x - M.left + r.s / 2) * u, y = (r.y - M.top + r.s / 2) * u, k = u * 0.9;
      c.save(); c.translate(x, y); c.scale(k, k); c.globalAlpha = 0.45; c.fillStyle = c.strokeStyle = 'rgb(232,226,210)'; c.lineWidth = 1.5; c.lineCap = 'round';
      c.beginPath(); c.moveTo(-8, -3); c.lineTo(-4, -3); c.lineTo(1, -7); c.lineTo(1, 7); c.lineTo(-4, 3); c.lineTo(-8, 3); c.closePath(); c.fill();
      c.beginPath(); if (AudioSys.muted) { c.moveTo(5, -4); c.lineTo(12, 4); c.moveTo(12, -4); c.lineTo(5, 4); } else { c.arc(1, 0, 6, -0.8, 0.8); c.moveTo(1 + 10 * Math.cos(0.8), -10 * Math.sin(0.8)); c.arc(1, 0, 10, -0.8, 0.8); } c.stroke(); c.restore();
    }
  };

  // ---------- qualita': si parte da 360 di larghezza; scende se fatica, sale (una volta, al buio) se regge bene
  const RES = [300, 360, 480]; let lv = 1, slow = 0, good = 0, secs = 0, top = 2;
  M.resW = () => RES[lv];
  M.tune = (fps, dark) => {                     // una volta al secondo; '' | 'res' | 'vlit'
    if (++secs < 4) return '';
    slow = fps < 22 ? slow + 1 : 0; good = fps > 28.5 ? good + 1 : 0;
    if (slow >= 3) { slow = 0; if (lv === 2) { lv = 1; top = 1; return 'res'; } top = Math.min(top, lv); if (!M.vlit) { M.vlit = true; return 'vlit'; } if (lv > 0) { lv--; top = lv; return 'res'; } }
    if (good >= 12 && lv < top && dark) { good = 0; lv++; return 'res'; }
    return '';
  };

  // ---------- il telefono puo' togliere la scheda video alla pagina
  M.watch = gl => {
    let to = 0;
    gl.addEventListener('webglcontextlost', e => { e.preventDefault(); M.lost = true; clearTimeout(to); to = setTimeout(() => { if (M.lost && !document.hidden) try { location.reload(); } catch (x) { /* */ } }, 4000); });
    gl.addEventListener('webglcontextrestored', () => { clearTimeout(to); M.lost = false; M.ver++; });
  };
  return M;
})();
