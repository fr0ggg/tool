// Suoni continui: ronzio della lampada, orologio, vento, respiro di chi gioca. Le mosche le accende js/game.js (setBuzz).
// Ogni suono segue una cosa che si vede; durante lo spavento tacciono tutti (il silenzio fa parte del colpo).
export function createLoops() {
  const H = {}, V = {}; let next = 0;
  const want = (name, vol, o) => {
    if (vol > 0.01 && !H[name]) H[name] = Snd.loop(name, Object.assign({ vol }, o));
    if (!H[name]) return;
    if (Math.abs((V[name] || 0) - vol) > 0.01 || (o && o.rate)) { V[name] = vol; H[name].set({ vol, rate: o && o.rate ? o.rate : 1 }); }
  };
  // i = { st, t, hit, theme, hum 0..1, tf 1..0, chase, wind 0..1, depth 0..1, light 0..1 }
  function update(i) {
    const now = performance.now(); if (now < next || typeof Snd === 'undefined') return; next = now + 100;
    const off = i.st === 'title' || i.st === 'gameover' || document.hidden, scare = i.st === 'scare', mute = off || scare;
    want('buzz', mute || i.theme === 3 ? 0 : 0.2 * Math.min(1, i.hum));
    want('clock', mute || i.theme !== 1 || i.hum < 0.1 ? 0 : 0.5, { pan: -0.6, dist: 3 });
    want('wind', off ? 0 : scare ? 0 : (i.theme === 3 ? 0.16 : 0.07) + 0.1 * i.depth + 0.75 * i.wind + (i.st === 'safe' ? 0.15 : 0));
    if (i.bed) { want('buzz', mute ? 0 : (i.bed.buzz || 0)); want('clock', mute ? 0 : (i.bed.clock || 0), { pan: 0.3, dist: 2, rate: i.bed.clockRate }); want('wind', off || scare ? 0 : (i.bed.wind || 0), { rate: i.bed.windRate }); }
    if (i.hush) { want('buzz', 0); want('clock', 0); want('wind', 0.1 * (1 - i.hush)); }
    const u = i.st === 'room' || i.st === 'boss' ? Math.max(0, 0.55 - i.tf) / 0.55 : 0;
    const b = off ? 0 : scare ? (i.hit && i.t > 0.6 ? 0.6 : 0) : Math.max(0.55 * u, i.chase ? 0.35 : 0, 0.2 * (1 - i.light));
    want('breath', b, { rate: 1 + 0.35 * Math.max(u, i.chase ? 0.6 : 0) });
  }
  if (typeof document !== 'undefined') document.addEventListener('visibilitychange', () => { next = 0; if (document.hidden) for (const k in H) { V[k] = 0; H[k].set({ vol: 0 }); } });
  return { update, get vol() { return V; } };
}
