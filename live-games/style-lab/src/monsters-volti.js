// Seven different adults. VOLTI[name] = { forma(p, f) for cfg.sculpt, tinte for outfit(), custom(s) to call first in outfit.custom }.
// Canonical head of the base mesh: eyes (±0.0335, 1.634), brow 1.655, nose tip 1.592, mouth 1.565, chin 1.51.
import { clamp, ss, lerp, noise, hash, ramp, tone } from './monsters-rig.js';
import { F } from './monsters-anim.js';
import { gola } from './monsters-posa.js';

const G = (ax, y, x, yy, rx, ry) => Math.exp(-(((ax - x) / rx) ** 2) - ((y - yy) / ry) ** 2);
// shape: all in metres, 0 = the base mesh
const forma = (o) => (p, f) => {
  if (f.hw < 0.5) { if (o.collo && f.cls === 1) { p.x *= 1 + o.collo; p.z = 0.01 + (p.z - 0.01) * (1 + o.collo); } return; }
  const B = F.bulge, ax = Math.abs(p.x);
  if (o.largo) p.x *= 1 + o.largo * ss(1.5, 1.56, p.y);
  if (o.cranio) F.skull(p, f, o.cranio);
  if (o.mascella) F.jaw(p, f, o.mascella);
  if (o.guance) { F.both(p, 0.052, 1.57, 0.11, 0.045, o.guance, 0, o.guance * 0.9); }
  if (o.zigomi) F.both(p, 0.056, 1.604, 0.12, 0.024, o.zigomi, 0.002, o.zigomi * 0.8);
  if (o.fronte) F.both(p, 0.026, 1.656, 0.145, 0.03, 0, -0.002, o.fronte);
  if (o.stempiata) B(p, 0, 1.71, 0.12, 0.06, 0, 0.004, o.stempiata);
  if (o.orbite) F.eyes(p, f, o.orbite);
  if (o.distanza) F.both(p, 0.0335, 1.634, 0.14, 0.03, o.distanza, 0, 0);
  if (o.naso) { B(p, 0, 1.592, 0.17, 0.024, 0, o.nasoY || 0, o.naso); if (o.gobba) B(p, 0, 1.616, 0.16, 0.016, 0, 0, o.gobba); }
  if (o.nari && ax < 0.03 && p.z > 0.13) { const k = o.nari * ss(0.022, 0.004, Math.abs(p.y - 1.588)); p.x *= 1 + k; }
  if (o.labbra) B(p, 0, 1.564, 0.155, 0.026, 0, 0, o.labbra);
  if (o.bocca && Math.abs(p.y - 1.564) < 0.02 && p.z > 0.11) p.x *= 1 + o.bocca * ss(0.02, 0.008, Math.abs(p.y - 1.564));
  if (o.mento) B(p, 0, 1.516, 0.13, 0.035, 0, -Math.abs(o.mento) * 0.4, o.mento);
  if (o.pappagorgia) B(p, 0, 1.512, 0.075, 0.055, 0, -o.pappagorgia, o.pappagorgia * 0.5);
  if (o.lungo) F.long(p, f, o.lungo);
};
const pittura = (o) => {
  const C = (h) => (h ? ramp(h) : null), P = C(o.peli), I = o.iride || [52, 50, 46], W = o.bianco || [104, 98, 86];
  const pelo = (s, ax, d) => hash(s.px * 5.3 + s.py * 17.9) < d;
  return {
    custom(s) {
      if (gola(s)) return [11, 9, 7];
      if (s.w[2] < 0.5) return null; const ax = Math.abs(s.x), y = s.y;
      if (s.eye > 0.5) { const d = Math.hypot(ax - 0.0335, y - 1.6345), r = o.pupilla || 0.003; return d < r ? [9, 8, 7] : d < 0.0066 ? I : d < 0.0076 ? [24, 22, 20] : ((ax - 0.0335) / 0.0135) ** 2 + ((y - 1.634) / 0.0085) ** 2 < 1 ? W : [34, 26, 23]; }
      if (s.z < 0.05 || !P) return null;
      if (o.sopracc) { const k = (ax - 0.014) / 0.044, yb = 1.6525 + (o.arco || 0.005) * Math.sin(clamp(k) * 2.4), w = o.sopracc * (1 - 0.55 * clamp(k)); if (k > -0.05 && k < 1 && Math.abs(y - yb) < w && pelo(s, ax, 1.5 - 0.8 * (Math.abs(y - yb) / w))) return tone(P, 0.72 + 0.12 * noise(s.x * 300, 3), s.px, s.py); }
      if (o.baffi && y > 1.5695 && y < 1.5695 + o.baffi * (1 - 0.5 * clamp(ax / 0.036)) && ax < 0.036 && s.z > 0.12) return tone(P, 0.6 + 0.2 * noise(s.x * 400, 5), s.px, s.py);
      if (o.barba > 0.5) { const m = Math.max(ss(1.575, 1.55, y) * (G(ax, y, 0, 1.564, 0.026, 0.007) > 0.4 ? 0 : 1), ss(0.05, 0.066, ax) * ss(1.63, 1.6, y)) * ss(1.5, 1.52, y); if (pelo(s, ax, o.barba * m)) return tone(P, 0.55, s.px, s.py); }
      return null;
    },
    viso(s, ax) {      // age, painted: never full-width lines
      const y = s.y, e = o.eta; let v = 0;
      v -= e * (0.3 * G(ax, y, 0.033, 1.613, 0.02, 0.0035) + 0.16 * G(ax, y, 0.036, 1.604, 0.02, 0.003)) + (o.smunto || 0) * 0.34 * G(ax, y, 0.062, 1.58, 0.017, 0.026) + 0.12 * (o.smunto || 0) * G(ax, y, 0.08, 1.665, 0.014, 0.02);
      const t = clamp((1.6 - y) / 0.045); if (y < 1.602 && y > 1.55) v -= e * 0.28 * Math.exp(-(((ax - lerp(0.019, 0.037, t)) / 0.004) ** 2));
      v -= 0.1 * e * ss(0.25, 0.6, noise(s.x * 30, 41) + 0.2) * Math.exp(-(((y - 1.69 - 0.05 * Math.abs(s.x) - 0.004 * noise(s.x * 40, 9)) / 0.0022) ** 2));      // one broken crease on the forehead
      if (o.barba && o.barba <= 0.5) v -= 0.75 * o.barba * Math.max(ss(1.575, 1.55, y), ss(0.05, 0.066, ax) * ss(1.63, 1.6, y), G(ax, y, 0, 1.577, 0.03, 0.006)) * (0.8 + 0.4 * noise(s.x * 400, 3) * noise(y * 400, 4));
      if (o.labbro) v -= o.labbro * G(ax, y, 0, 1.564, 0.024, 0.006);
      if (o.rossore) v -= o.rossore * G(ax, y, 0.05, 1.59, 0.02, 0.018);
      v -= (o.macchie || 0) * ss(0.25, 0.45, noise(s.x * 95 + 7, 13) * noise(y * 110, 17) * 2);
      return v;
    },
  };
};
const V7 = {
  // gaunt old woman, white hair, hooked nose, pale eyes
  colonna: { skin: '#77716a', hair: '#8f8b83', hairline: 0.004, eta: 1.2, smunto: 1.1, socket: 0.5, lips: 0.12, f: { guance: -0.014, zigomi: 0.007, naso: 0.011, nasoY: -0.006, gobba: 0.006, mento: 0.009, mascella: -0.1, lungo: 0.1, orbite: 0.008, labbra: -0.005 }, p: { peli: '#8f8b83', sopracc: 0.0016, iride: [112, 122, 124], pupilla: 0.0022, macchie: 0.14 } },
  // heavy man with a moustache and a wide jaw
  sedia: { skin: '#75604f', hair: '#1a1411', hairline: 0.034, eta: 0.6, smunto: 0, socket: 0.28, lips: 0.2, f: { largo: 0.08, guance: 0.014, mascella: 0.22, pappagorgia: 0.018, collo: 0.35, naso: 0.006, nari: 0.35, fronte: 0.005, orbite: 0.002 }, p: { peli: '#1a1411', sopracc: 0.005, arco: 0.002, baffi: 0.014, barba: 0.28, iride: [44, 30, 20], rossore: 0.12 } },
  // man of thirty, smooth, thick low hair, straight heavy brows
  sfasato: { skin: '#7c7063', hair: '#120f0e', hairline: -0.014, eta: 0.15, smunto: 0.25, socket: 0.3, lips: 0.22, f: { fronte: 0.006, naso: 0.007, zigomi: 0.003, mascella: 0.06, mento: 0.004, orbite: 0.003 }, p: { peli: '#120f0e', sopracc: 0.0046, arco: 0.003, iride: [58, 44, 28], barba: 0.1, labbro: 0.08 } },
  // no hair at all, no brows, wide light eyes, tiny mouth, bluish skin
  valigia: { skin: '#71757a', hair: null, eta: 0.75, smunto: 1.2, socket: 0.45, lips: 0.32, f: { cranio: 0.05, distanza: 0.005, mascella: -0.06, naso: 0.005, nari: -0.15, bocca: -0.2, mento: 0.003, lungo: 0.13, guance: -0.012, orbite: 0.001, zigomi: 0.003 }, p: { iride: [128, 130, 122], pupilla: 0.0018, bianco: [136, 134, 124] } },
  // woman, high cheekbones, cropped dark hair, full lips, black eyes with a point of light
  tre: { skin: '#6a5443', hair: '#15110f', hairline: -0.004, eta: 0.25, smunto: 0.45, socket: 0.5, lips: 0.34, f: { zigomi: 0.009, guance: -0.007, mascella: -0.1, labbra: 0.006, naso: -0.003, nari: 0.15, mento: -0.002, orbite: 0.008, lungo: 0.04 }, p: { peli: '#15110f', sopracc: 0.0026, arco: 0.008, labbro: 0.16 } },
  // the butler: long face, aquiline nose, thin grey moustache, heavy lids
  portatesta: { skin: '#7d7770', hair: null, eta: 0.8, smunto: 0.6, socket: 0.45, lips: 0.2, f: { lungo: 0.24, naso: 0.013, gobba: 0.009, mascella: -0.05, mento: 0.006, guance: -0.007, orbite: 0.007, fronte: 0.003 }, p: { peli: '#5d5a55', sopracc: 0.003, arco: 0.01, baffi: 0.008, iride: [70, 80, 72] } },
  // broad dark face, flat nose, short white beard; no eyes
  cappotto: { skin: '#4f3c30', hair: '#77736b', hairline: 0.03, eta: 0.9, smunto: 0, socket: 0.3, lips: 0.18, f: { largo: 0.05, naso: -0.002, nari: 0.5, labbra: 0.006, zigomi: 0.005, guance: 0.005, mento: 0.004, mascella: 0.1, orbite: 0.008, fronte: 0.006 }, p: { peli: '#8a867c', sopracc: 0.004, barba: 0.75 } },
};
export const VOLTI = {};
for (const k in V7) { const v = V7[k], P = pittura({ eta: v.eta, smunto: v.smunto, ...v.p }); VOLTI[k] = { forma: forma(v.f), custom: P.custom, tinte: { skin: v.skin, hair: v.hair, hairline: v.hairline || 0, socket: v.socket, lips: v.lips, age: 0.25 * v.eta, face: P.viso } }; }
