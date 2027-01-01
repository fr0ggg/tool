// Camminata in prima persona: non una carrellata. I passi nascono dai metri percorsi davvero,
// quindi rallentano e si fermano insieme alla camera; a ogni appoggio del tallone c'e' un piccolo colpo e un suono.
export function createWalker(onStep) {
  let ph = 0, amp = 0, dip = 0, side = 1;
  const o = { x: 0, y: 0, roll: 0, pitch: 0, hx: 0, hy: 0, amp: 0 };
  return {
    o,
    update(dt, dist, run) {
      const speed = dist / Math.max(dt, 1e-3), stride = run ? 0.95 : 0.7;
      amp += (Math.min(1.35, speed / 1.25) - amp) * (1 - Math.exp(-dt * 7));
      const prev = ph; ph += dist / stride * Math.PI;
      if (Math.floor(ph / Math.PI) !== Math.floor(prev / Math.PI)) { side = -side; dip = 1; if (amp > 0.12) onStep(side, Math.min(1, amp), run); }
      dip *= Math.exp(-dt * 10);
      const s = Math.sin(ph), a = Math.min(1, amp) * (run ? 1.5 : 1);
      o.y = 0.034 * a * (Math.abs(s) - 0.55) - 0.02 * dip * a;      // su a meta' passo, giu' all'appoggio
      o.x = 0.024 * a * s;                                           // il peso passa da un piede all'altro
      o.roll = -0.011 * a * s;
      o.pitch = 0.006 * a * Math.cos(2 * ph) - 0.012 * dip * a;
      o.hx = 0.05 * a * Math.sin(ph - 0.6); o.hy = 0.035 * a * Math.abs(Math.sin(ph - 0.4));      // la mano con la torcia arriva un attimo dopo
      o.amp = amp;
    }
  };
}
