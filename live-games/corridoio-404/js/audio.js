'use strict';
// Audio interamente procedurale (WebAudio). Parte solo dopo il primo gesto dell'utente.
const AudioSys = {
  ctx: null, muted: false, master: null, nb: null, buzzG: null, droneF: null,

  init() {
    if (this.ctx) { if (this.ctx.state === 'suspended') this.ctx.resume(); return; }
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    try {
      const c = this.ctx = new AC();
      this.master = c.createGain();
      this.master.gain.value = this.muted ? 0 : 0.8;
      const comp = c.createDynamicsCompressor();
      this.master.connect(comp); comp.connect(c.destination);
      const len = c.sampleRate * 2, b = c.createBuffer(1, len, c.sampleRate), d = b.getChannelData(0);
      for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
      this.nb = b;
      this.startDrone();
    } catch (e) { this.ctx = null; }
  },

  toggleMute() {
    this.muted = !this.muted;
    if (this.master) this.master.gain.value = this.muted ? 0 : 0.8;
  },

  out(pan) {
    const c = this.ctx;
    if (pan && c.createStereoPanner) {
      const p = c.createStereoPanner(); p.pan.value = pan; p.connect(this.master); return p;
    }
    return this.master;
  },

  tone(f, dur, o) {
    if (!this.ctx) return;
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
    lp.connect(g); g.connect(this.master);
    this.droneF = lp;
    // vento
    const s = c.createBufferSource(); s.buffer = this.nb; s.loop = true;
    const bp = c.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 320; bp.Q.value = 0.6;
    const wg = c.createGain(); wg.gain.value = 0.035;
    const lfo = c.createOscillator(); lfo.frequency.value = 0.09;
    const lg = c.createGain(); lg.gain.value = 180;
    lfo.connect(lg); lg.connect(bp.frequency); lfo.start();
    s.connect(bp); bp.connect(wg); wg.connect(this.master); s.start();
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
    this.buzzG.gain.setTargetAtTime(on ? 0.05 : 0, this.ctx.currentTime, 0.2);
  },
  setTension(x) { // 0..1, apre il filtro del drone
    if (!this.ctx || !this.droneF) return;
    this.droneF.frequency.setTargetAtTime(170 + x * 500, this.ctx.currentTime, 0.3);
  },

  step() { this.noise(0.12, { f: 220, vol: 0.5 }); this.tone(70, 0.1, { vol: 0.25, to: 45 }); },
  creak() {
    this.tone(180, 0.75, { type: 'sawtooth', vol: 0.09, to: 420, att: 0.1 });
    this.tone(187, 0.75, { type: 'square', vol: 0.04, to: 395, att: 0.15 });
    this.noise(0.7, { ft: 'bandpass', f: 700, fto: 1600, q: 6, vol: 0.12, att: 0.1 });
  },
  knock(pan) {
    this.tone(120, 0.16, { vol: 0.8, to: 55, pan: pan });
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
  chaseBeat(i) {
    const f = [55, 55, 65.4, 55, 49, 55, 73.4, 61.7][i % 8];
    this.tone(f, 0.16, { type: 'sawtooth', vol: 0.22 });
    if (i % 2 === 0) this.noise(0.05, { ft: 'highpass', f: 5000, vol: 0.08 });
    if (i % 4 === 0) this.tone(90, 0.12, { vol: 0.5, to: 40 });
  },
  thunder() { this.noise(0.9, { f: 500, fto: 90, vol: 0.5 }); }
};
