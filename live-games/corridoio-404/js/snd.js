'use strict';
// Ponte verso l'audio. Il gioco chiama solo Snd.*: se js/audio.js espone la nuova interfaccia
// (AudioSys.play / loop / monster / scare / ambience) la usa, altrimenti ripiega sui vecchi suoni o tace.
const Snd = {
  has(n) { return typeof AudioSys !== 'undefined' && AudioSys && typeof AudioSys[n] === 'function'; },
  play(name, o) {
    try {
      if (this.has('play')) return AudioSys.play(name, o || {});
      o = o || {};
      if (/^step/.test(name)) { if (this.has('step')) AudioSys.step(); }
      else if (name === 'doorOpen' || name === 'doorCreak') { if (this.has('creak')) AudioSys.creak(); }
      else if (name === 'knock' || name === 'knockHard' || name === 'doorShake') { if (this.has('knock')) AudioSys.knock(o.pan || 0); }
      else if (name === 'thunder' || name === 'doorSlam') { if (this.has('thunder')) AudioSys.thunder(); }
      else if (name === 'heart') { if (this.has('heart')) AudioSys.heart(o.vol == null ? 0.6 : o.vol); }
      else if (name === 'boom') { if (this.has('sting')) AudioSys.sting(); }
    } catch (e) { /* l'audio non deve mai fermare il gioco */ }
    return null;
  },
  loop(name, o) {
    try { if (this.has('loop')) { const h = AudioSys.loop(name, o || {}); if (h && h.stop) return h; } } catch (e) { /* */ }
    return { set() {}, stop() {} };
  },
  monster(id, ev, o) { try { if (this.has('monster')) AudioSys.monster(id, ev, o || {}); } catch (e) { /* */ } },
  // con { lead: true } l'audio fa prima il silenzio/inspiro e dice tra quanto arriva il colpo
  scare(kind, o) { try { if (this.has('scare')) return AudioSys.scare(kind, o); if (!o || !o.lead) this.play('boom'); } catch (e) { /* */ } return null; },
  ambience(theme) { try { if (this.has('ambience')) AudioSys.ambience(theme); } catch (e) { /* */ } },
  call(n, a, b) { try { if (this.has(n)) AudioSys[n](a, b); } catch (e) { /* */ } }
};
