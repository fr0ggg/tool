// La Veglia — audio interamente procedurale (WebAudio). Parte dopo il primo gesto dell'utente.
(function () {
  'use strict';
  const A = { ctx: null, master: null, muted: false, ready: false };
  let noiseBuf = null, breathGain = null, droneGain = null;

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
      A.master.connect(comp); comp.connect(A.ctx.destination);
      noiseBuf = A.ctx.createBuffer(1, A.ctx.sampleRate * 2, A.ctx.sampleRate);
      const d = noiseBuf.getChannelData(0);
      for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
      startDrone(); startBreath();
      A.ready = true;
      if (A.ctx.state === 'suspended') A.ctx.resume().catch(() => {});
    } catch (e) { A.ready = false; }
  };

  A.setMuted = function (m) {
    A.muted = m;
    if (A.ready) A.master.gain.setTargetAtTime(m ? 0 : 0.8, now(), 0.05);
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
    f.connect(droneGain); droneGain.connect(A.master);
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

  A.setBreath = guard(function (level) { breathGain.gain.setTargetAtTime(level * 0.16, now(), 0.3); });
  A.setTension = guard(function (level) { droneGain.gain.setTargetAtTime(0.11 + level * 0.1, now(), 0.4); });

  A.knock = guard(function (n, heavy) {
    const t = now();
    for (let i = 0; i < (n || 3); i++) {
      const tt = t + i * (heavy ? 0.34 : 0.22);
      tone('sine', heavy ? 95 : 130, 50, tt, 0.16, heavy ? 0.9 : 0.6);
      burst(tt, 0.07, heavy ? 0.5 : 0.35, 900, 1);
    }
  });
  A.heartbeat = guard(function (strength) {
    const t = now(), p = 0.25 + 0.5 * strength;
    tone('sine', 62, 38, t, 0.14, p); tone('sine', 56, 34, t + 0.17, 0.16, p * 0.75);
  });
  A.chime = guard(function () {
    const t = now();
    tone('triangle', 330, 330, t, 0.5, 0.22, 0.01); tone('triangle', 494, 494, t + 0.12, 0.7, 0.2, 0.01);
  });
  A.creak = guard(function () {
    const t = now(), o = A.ctx.createOscillator(), f = A.ctx.createBiquadFilter(), g = A.ctx.createGain();
    o.type = 'sawtooth'; o.frequency.setValueAtTime(70, t); o.frequency.linearRampToValueAtTime(140, t + 0.5);
    f.type = 'bandpass'; f.frequency.setValueAtTime(500, t); f.frequency.linearRampToValueAtTime(1400, t + 0.5); f.Q.value = 6;
    env(g, t, 0.28, 0.05, 0.5); o.connect(f); f.connect(g); g.connect(A.master); o.start(t); o.stop(t + 0.7);
  });
  A.slam = guard(function () {
    const t = now(); tone('sine', 110, 36, t, 0.3, 1); burst(t, 0.18, 0.7, 500, 0.8); burst(t + 0.02, 0.05, 0.4, 3000, 1, 'highpass');
  });
  A.sting = guard(function () {
    const t = now();
    [233, 247, 349].forEach((hz, i) => tone('sawtooth', hz, hz * 0.5, t + i * 0.02, 1.1, 0.16, 0.01));
    tone('sine', 70, 30, t, 0.9, 0.6);
  });
  A.scare = guard(function () {
    const t = now();
    burst(t, 0.9, 0.9, 2400, 0.5, 'bandpass');
    tone('sawtooth', 180, 1400, t, 0.35, 0.4, 0.01);
    tone('square', 1480, 160, t + 0.3, 0.6, 0.22, 0.01);
    tone('sine', 50, 28, t, 1.0, 1);
  });
  A.blip = guard(function () {
    const t = now(); tone('square', 660, 660, t, 0.08, 0.1); tone('square', 990, 990, t + 0.08, 0.12, 0.1);
  });
  A.gust = guard(function () {
    const t = now(), s = noise(), f = A.ctx.createBiquadFilter(), g = A.ctx.createGain();
    f.type = 'bandpass'; f.Q.value = 1.5; f.frequency.setValueAtTime(300, t);
    f.frequency.exponentialRampToValueAtTime(1800, t + 0.5); f.frequency.exponentialRampToValueAtTime(250, t + 1.2);
    env(g, t, 0.55, 0.35, 0.9); s.connect(f); f.connect(g); g.connect(A.master); s.start(t); s.stop(t + 1.5);
  });
  A.flash = guard(function () {
    const t = now(); burst(t, 0.25, 0.5, 5000, 0.7, 'highpass'); tone('sine', 1760, 880, t, 0.5, 0.18);
  });
  A.boom = guard(function () {
    const t = now(); tone('sine', 80, 22, t, 1.8, 1, 0.01); burst(t, 1.2, 0.6, 220, 0.7);
    tone('sawtooth', 55, 110, t + 0.3, 1.6, 0.25, 0.6);
  });
  A.tick = guard(function () { tone('square', 1200, 1200, now(), 0.03, 0.06); });
  A.dawn = guard(function () {
    const t = now();
    [262, 330, 392, 523].forEach((hz, i) => tone('triangle', hz, hz, t + i * 0.22, 1.6, 0.2, 0.05));
  });

  window.VAudio = A;
})();
