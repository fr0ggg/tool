// Scenari unici: stanze che rompono la routine "due porte in fondo al corridoio" ma si giocano nello stesso modo (sinistra o destra).
// Ognuno ha forme, luci, suoni suoi e un mostro messo in scena apposta (lo stesso che ti aspetta dietro la porta sbagliata).
// Come funziona: il gruppo del corridoio (seg.group) resta la casa di porte, indizi e candele; lo scenario nasconde i pezzi che non gli servono,
// aggiunge i suoi e sposta le porte dove vuole. Quando scegli, tutto il gruppo scivola finche' la porta scelta non torna al posto di sempre:
// da li' in poi apertura, spavento e passaggio sono quelli del gioco normale.
import { dip } from './side.js';
const sm = (p) => { p = Math.max(0, Math.min(1, p)); return p * p * (3 - 2 * p); };
const cl = (v, a, b) => Math.max(a, Math.min(b, v));
const bump = (t, a, b, e) => sm((t - a) / e) * (1 - sm((t - b) / e));
const hash = (n) => { const s = Math.sin(n * 91.7 + 13.1) * 43758.5453; return s - Math.floor(s); };
const UOMINI = ['senzavolto', 'torto', 'tremito', 'bocca'], STRETTI = ['rush', 'blink', 'sprint', 'grab', 'case'];

export function createScenari(kit) {
  const { THREE, M, box, rect, plane, noND, mergeStatic, texOf, makePlate, setEm, mod, creatures, scene, G, side, K } = kit;
  const { HW, HH, L, DXm, DEEP, DWm, DHm, E, CAM_Y, CAM_Z } = K;
  const AO = G.uAO.value;
  let cur = null, X = null, actor = null, on = false, every = {};
  const snd = (n, o) => { if (typeof Snd !== 'undefined') Snd.play(n, o); };
  const mon = (id, ev, o) => { if (typeof Snd !== 'undefined') Snd.monster(id, ev, o); };

  // ---------- trame proprie (una volta sola)
  const canvas = (w, h, f) => { const c = document.createElement('canvas'); c.width = w; c.height = h; f(c.getContext('2d'), w, h); return new THREE.CanvasTexture(c); };
  let TX = null;
  const tex = () => TX || (TX = {
    ring: canvas(64, 64, (x) => { const g = x.createRadialGradient(32, 32, 0, 32, 32, 31); [[0, 0], [0.6, 0], [0.72, 0.35], [0.8, 0.05], [0.88, 0.8], [0.95, 0.15], [1, 0]].forEach(a => g.addColorStop(a[0], 'rgba(255,255,255,' + a[1] + ')')); x.fillStyle = g; x.fillRect(0, 0, 64, 64); }),
    soft: canvas(64, 64, (x) => { const g = x.createRadialGradient(32, 32, 1, 32, 32, 31); g.addColorStop(0, 'rgba(255,255,255,1)'); g.addColorStop(0.35, 'rgba(255,255,255,.45)'); g.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = g; x.fillRect(0, 0, 64, 64); }),
    streak: canvas(32, 128, (x, w, h) => { const im = x.createImageData(w, h); for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const v = j / h, u = (i + 2.2 * Math.sin(j * 0.55) + 1.5 * Math.sin(j * 0.21 + 2)) / w * 2 - 1, k = (j * w + i) * 4; im.data[k] = im.data[k + 1] = im.data[k + 2] = 255; im.data[k + 3] = 255 * Math.max(0, 1 - Math.abs(u) * 1.7) * Math.pow(1 - v, 1.4) * (0.55 + 0.45 * Math.sin(j * 0.9 + Math.sin(j * 0.13) * 4)); } x.putImageData(im, 0, 0); }),
    skin: canvas(32, 32, (x) => { for (let j = 0; j < 32; j++) for (let i = 0; i < 32; i++) { const l = 150 + 30 * hash(i * 7.1 + j * 13.7) - (j % 9 === 0 ? 34 : 0); x.fillStyle = 'rgb(' + l + ',' + l * 0.94 + ',' + l * 0.86 + ')'; x.fillRect(i, j, 1, 1); } }),
    linen: canvas(128, 128, (x, w, h) => { const im = x.createImageData(w, h); for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const r = hash(i * 1.3 + j * 57.1), f = 0.5 + 0.5 * Math.sin(i * 0.16 + Math.sin(j * 0.07) * 2.2 + 1.2 * Math.sin(j * 0.031 + i * 0.05)), l = 205 + 22 * r - 46 * Math.pow(f, 3), k = (j * w + i) * 4; im.data[k] = l; im.data[k + 1] = l * 0.985; im.data[k + 2] = l * 0.93; im.data[k + 3] = 255; } x.putImageData(im, 0, 0); }),
    steel: canvas(64, 64, (x, w, h) => { const im = x.createImageData(w, h); for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const l = 150 + 30 * hash(i * 7.7) + 12 * hash(i + j * 64), s = hash(Math.floor(i / 9) * 3.1 + Math.floor(j / 21)) > 0.86 ? 0.8 : 1, k = (j * w + i) * 4; im.data[k] = l * 0.98 * s; im.data[k + 1] = l * s; im.data[k + 2] = l * 0.96 * s; im.data[k + 3] = 255; } x.putImageData(im, 0, 0); const t = texOf; }),
    panel: canvas(64, 128, (x, w, h) => { x.fillStyle = '#8d918c'; x.fillRect(0, 0, w, h); for (let j = 0; j < h; j++) { x.fillStyle = 'rgba(0,0,0,' + 0.09 * hash(j) + ')'; x.fillRect(0, j, w, 1); } x.strokeStyle = '#4b4e4b'; x.lineWidth = 2; x.strokeRect(5, 5, w - 10, h - 10); x.strokeStyle = '#b9bdb6'; x.lineWidth = 1; x.strokeRect(7, 7, w - 14, h - 14); [0.3, 0.55, 0.8].forEach((q, n) => { x.strokeStyle = 'rgba(40,40,38,.35)'; x.beginPath(); x.moveTo(10 + n * 12, h * q); x.lineTo(30 + n * 9, h * (q + 0.1)); x.stroke(); }); })
  });
  const glowM = (c, o) => M(tex().soft, [0, 0, 0], Object.assign({ transparent: true, emissive: c, fog: 0.1 }, o || {}));
  const soft = (g, w, h, x, y, z, mat, floor) => { const m = plane(g, w, h, x, y, z, mat, floor); m.userData.dyn = true; m.renderOrder = 3; noND.push(m); return m; };
  const cut = (v) => v.visible = false;

  // ---------- pezzi comuni
  // passaggio dietro una porta, lungo quanto serve per attraversarla al buio; g ha l'origine sulla soglia
  function tunnel(g, x, z, mw, mf, mc, half = 0.6, top = HH) {
    const y0 = 0;
    const a = -z, b = a + DEEP, q = (u, v) => [u, v / HH], dk = M('white', [0.05, 0.05, 0.05]);
    rect(g, 'xl', x - half, a, b, y0, top, mw, q); rect(g, 'xr', x + half, a, b, y0, top, mw, q);
    rect(g, 'yf', y0, x - half, x + half, a, b, mf, (u, v) => [u, v]); rect(g, 'yc', top, x - half, x + half, a, b, mc, (u, v) => [u, v]); rect(g, 'z', -b, x - half, x + half, y0, top, dk, q);
  }
  // parete con due vani (xs = centri), alta hh, larga hw
  function wall(g, z, hw, hh, xs, mat, uv) {
    uv = uv || ((a, b) => [a, b / HH]);
    rect(g, 'z', z, -hw, xs[0] - E, 0, hh, mat, uv); rect(g, 'z', z, xs[0] + E, xs[1] - E, 0, hh, mat, uv); rect(g, 'z', z, xs[1] + E, hw, 0, hh, mat, uv);
    xs.forEach(x => rect(g, 'z', z, x - E, x + E, DHm, hh, mat, uv));
  }
  // il tratto oltre le porte quando si tiene la parete del gioco ma non il resto del corridoio
  function beyond(g, mw, mf, mc) { const a = L, b = L + DEEP, q = (u, v) => [u, v / HH]; rect(g, 'xl', -HW, a, b, 0, HH, mw, q); rect(g, 'xr', HW, a, b, 0, HH, mw, q); rect(g, 'yf', 0, -HW, HW, a, b, mf, (u, v) => [u * 0.77, v * 0.77]); rect(g, 'yc', HH, -HW, HW, a, b, mc, (u, v) => [u, v]); }
  function frame(g, x, z, mat, t = 0.07) {
    box(g, t, DHm + t, 0.1, x - E - t / 2, (DHm + t) / 2, z + 0.03, mat); box(g, t, DHm + t, 0.1, x + E + t / 2, (DHm + t) / 2, z + 0.03, mat); box(g, DWm + 2 * t, t, 0.1, x, DHm + t / 2, z + 0.03, mat);
  }
  function room(g, hw, hh, z0, z1, mw, mf, mc) {      // stanza rettangolare: z0 davanti (metri avanti), z1 dietro
    const q = (u, v) => [-u, v / HH];
    rect(g, 'xl', -hw, -z1, z0, 0, hh, mw, q); rect(g, 'xr', hw, -z1, z0, 0, hh, mw, q);
    rect(g, 'yf', 0, -hw, hw, -z1, z0, mf, (u, v) => [u * 0.75, v * 0.75]); if (mc) rect(g, 'yc', hh, -hw, hw, -z1, z0, mc, (u, v) => [u, v]);
    rect(g, 'z', z1, -hw, hw, 0, hh, mw, (u, v) => [u, v / HH]).rotation.y = Math.PI;
  }
  // un lenzuolo steso: griglia che segue una funzione d'altezza
  function cloth(g, w, d, x, z, mat, nx = 22, nz = 40) {
    const geo = new THREE.PlaneGeometry(w, d, nx, nz); geo.rotateX(-Math.PI / 2); const m = new THREE.Mesh(geo, mat); m.position.set(x, 0, z); m.userData.dyn = true; g.add(m);
    m.shape = (f) => { const p = geo.attributes.position; for (let i = 0; i < p.count; i++) p.setY(i, f(p.getX(i) / w * 2, p.getZ(i) / d * 2)); p.needsUpdate = true; geo.computeVertexNormals(); };
    return m;
  }
  // chi si e' tirato su sotto la coperta: testa, spalle, e la stoffa che scende (x, z in metri dal centro)
  function seduto(x, z) { const sh = 0.5 * sm((0.36 - Math.abs(x)) / 0.07) * sm((0.2 - Math.abs(z + 0.02)) / 0.1) - 0.5 * Math.max(0, Math.abs(x) - 0.17) * 0.5, q = Math.hypot(x, z + 0.02) / 0.15, hd = q < 1 ? 0.1 + 0.19 * Math.sqrt(1 - q * q) : 0, lap = 0.17 * sm((0.42 - Math.hypot(x * 1.2, (z - 0.25) * 0.8)) / 0.3); return Math.max(sh, lap, 0) + hd; }
  // copie ferme di un mostro: stessa geometria, quindi si muovono tutte insieme, identiche
  function copies(n, c) { const out = []; for (let i = 0; i < n; i++) { const k = c.group.clone(true); k.visible = false; k.userData.shared = true; k.rotation.set(0, 0, 0); scene.add(k); out.push(k); } return out; }
  function who(f) { const n = f.next; if (!actor || actor.id !== n.id) { actor = creatures.get(n.id, n.side, f.keep, n.wide); actor.stN = ''; } return actor; }
  function show(c, st, T, x, y, z, ry, rz) { if (c.stN !== st) { c.stN = st; c.setState(st, T); } c.group.position.set(x, y, z); c.group.rotation.set(0, ry, rz || 0, 'YXZ'); c.group.visible = true; c.dist = Math.max(0.8, Math.hypot(x, z - CAM_Z)); c.pan = cl(x * 0.5, -0.8, 0.8); c.update(T); on = true; }
  const rep = (k, T, per, fn) => { const c = Math.floor(T / per); if (every[k] === undefined) every[k] = c; else if (every[k] !== c) { every[k] = c; fn(c); } };

  // ============================================================ gli scenari
  const D = {
    // ---------- corridoio allagato: acqua nera e ferma, e qualcosa che ci nuota sotto
    acqua: { mons: ['strascico', 'piegato', 'tre', 'compasso', 'groviglio'], kinds: ['sprint', 'behind', 'blink', 'backrun'], shell: true, wall: true, bed: { wind: 0.1 }, fog: [0.035, 0.06, 0.062], lamp: [0.62, 0.9, 0.84],
      build(g, seg, o) {
        const Y = o.Y = 0.2; seg.floorG.visible = false;
        seg.doors.forEach(d => { d.front.position.y = Y + 0.004; d.front.children[0].visible = true; });
        // il riflesso: lo stesso corridoio capovolto sotto il pelo dell'acqua
        const mir = new THREE.Group(); mir.scale.y = -1; mir.position.y = 2 * Y; mir.userData.shared = true; g.add(mir); o.mir = mir;
        [seg.shell, seg.wallG].forEach(q => { const k = q.clone(true); mir.add(k); });
        o.ml = seg.doors.map((d, i) => { const m = new THREE.Mesh(d.leaf.geometry, d.leafMat); m.position.set(DXm[i], DHm / 2, -L + 0.012); mir.add(m); return m; });
        o.w = rect(g, 'yf', Y, -HW - 1.9, HW + 1.9, -7.4, L + DEEP, M('white', [0.05, 0.065, 0.065], { transparent: true, opacity: 0.56, emissive: [0.003, 0.005, 0.005], fog: 1 }), (a, b) => [a, b]); o.w.userData.dyn = true; o.w.renderOrder = 1; noND.push(o.w);
        o.st = DXm.map(x => soft(g, 0.5, 2.6, x, Y + 0.004, -L + 1.34, M(tex().streak, [0, 0, 0], { transparent: true, opacity: 0.55, emissive: [0.62, 0.45, 0.24], fog: 0.3 }), true));
        o.st.push(soft(g, 0.7, 2.4, 0, Y + 0.003, -3.3, M(tex().streak, [0, 0, 0], { transparent: true, opacity: 0.5, emissive: [0.42, 0.55, 0.5], fog: 0.3 }), true));
        o.rings = []; for (let i = 0; i < 16; i++) { const r = soft(g, 1, 1, 0, Y + 0.006, -3, M(tex().ring, [0, 0, 0], { transparent: true, opacity: 0, emissive: [0.34, 0.42, 0.4], fog: 0.4 }), true); r.visible = false; r.renderOrder = 4; r.t = 9; o.rings.push(r); }
        o.drop = (x, z, k) => { const r = o.rings.find(q => q.t > 1.9) || o.rings[0]; r.t = 0; r.k = k; r.position.x = x; r.position.z = z; };
        o.gone = 0;
      },
      update(f, o, t) {
        const { T, dt, st } = f, Y = o.Y;
        o.mir.position.x = 0.012 * Math.sin(T * 1.3); o.mir.scale.y = -1 - 0.01 * Math.sin(T * 0.9); o.mir.position.y = Y * (1 - o.mir.scale.y);
        o.ml.forEach((m, i) => { m.visible = f.seg.doors[i].open < 0.05; });
        o.rings.forEach(r => { r.t += dt; const v = r.t / 1.9; r.visible = v < 1; if (r.visible) { r.scale.setScalar((0.15 + 1.5 * v) * r.k); r.material.uniforms.uOpacity.value = 0.75 * (1 - v) * (1 - v); } });
        rep('goccia', T, 1.7, (c) => { const x = (hash(c) - 0.5) * 1.6, z = -2.8 - hash(c + 5) * 2.6; o.drop(x, z, 0.5); snd('drip', { pan: x * 0.6, dist: 2.5, vol: 0.8 }); });
        if (st === 'walk') rep('passo', T, 0.55, (c) => { o.drop((c % 2 ? 0.2 : -0.2), CAM_Z - 1.0, 0.9); snd('crawl', { vol: 0.35, rate: 0.7, dist: 1.5 }); });
        // viene avanti a serpentina, affiora la schiena, e a due metri da te sparisce sotto
        if (st === 'room' && t > 0.5 && t < 7.2) {
          const c = who(f), u = (t - 0.5) / 4.6, h = c.height, x = 0.62 * Math.sin(u * 7.2) * (1 - 0.5 * u), z = -5.5 + 3.35 * Math.min(1, u), up = bump(u, 0.02, 0.86, 0.14);
          const dx = 0.62 * 7.2 * Math.cos(u * 7.2), yaw = Math.atan2(dx * 0.5, 3.35);
          show(c, 'walk', T, x, Y - h + (c.id === 'strascico' ? 0.34 : 0.42) * up - 0.03, z, yaw); if (u > 1.1) c.group.visible = false;
          if (u < 1.05) rep('scia', T, 0.24, () => { o.drop(x, z - 0.1, 0.85 + 0.5 * up); }); rep('sciab', T, 0.9, () => { if (u < 1) snd('drag', { dist: 4.5 - 2.5 * u, pan: x * 0.6, rate: 0.6, vol: 0.55 }); });
          if (u > 0.9 && !o.gone) { o.gone = 1; snd('breathClose', { vol: 0.5, dist: 1.5 }); [0.3, 0.7, 1.1].forEach((k, i) => o.drop(x * 0.6, z - 0.1 * i, 1 + k)); }
          mod.lamp = 1 - 0.55 * bump(t, 0.6, 5.2, 0.5) - (dip(T, 0.5) ? 0.15 : 0); mod.pitch -= 0.13 * bump(t, 0.9, 5.0, 0.7); mod.glowFig = 0.5; mod.slow = 0.55;
        }
      } },

    // ---------- il corridoio si rovescia: la moquette e' sopra di te, le lampade sotto, e qualcuno ci cammina
    sottosopra: { mons: ['senzavolto', 'bocca', 'tremito', 'lenzuolo', 'rovescio'], kinds: ['blink', 'sprint', 'behind'], shell: true, wall: true, floor: true, flip: true, bed: { buzz: 0.28, wind: 0.05 },
      build(g, seg, o) { seg.group.scale.y = -1; seg.group.position.y = HH; seg.doors.forEach(d => { d.plateG.scale.y = -1; }); },
      leave(seg) { seg.group.scale.y = 1; seg.group.position.y = 0; seg.doors.forEach(d => { d.plateG.scale.y = 1; }); },
      update(f, o, t) {
        const { T, st } = f;
        if (st === 'walk') { const p = f.S.t / walkDur(); mod.roll += Math.PI * (1 - sm((p - 0.34) / 0.5)); mod.shake = Math.max(mod.shake, 0.3 * bump(p, 0.4, 0.8, 0.15)); if (p > 0.34 && !o.g) { o.g = 1; snd('reverse', { vol: 0.7 }); snd('metal', { delay: 0.5, vol: 0.6, dist: 3 }); } }
        if (st === 'room' && t < 6) {
          const c = who(f), z = -5.45 + Math.min(1.75, Math.max(0, t - 1.0) * c.gait.speed * 0.62), vis = t < 4.6;
          const off = (t > 4.45 && t < 4.75); mod.lamp = off ? 0 : dip(T, 0.35) ? 0.5 : 1; if (off) { mod.black = 0.9; if (!o.k) { o.k = 1; snd('powerDown', { vol: 0.7 }); } }
          if (vis) { show(c, t > 1.0 && t < 3.9 ? 'walk' : 'idle', T, 0, HH, z, 0, Math.PI); mod.glowFig = 0.25; }
          mod.pitch += 0.05 * bump(t, 0.3, 4.3, 0.5); mod.slow = 0.6;
        }
      } },

    // ---------- cabina d'ascensore: scende, si ferma, e si puo' aprire da due lati
    ascensore: { mons: UOMINI.concat('stirato', 'cucito'), kinds: STRETTI, doors: [[-0.52, -4.35, 0.72], [0.52, -4.35, -0.72]], bed: { buzz: 0.34, wind: 0.16, windRate: 0.6 }, fog: [0.07, 0.085, 0.07], lamp: [0.86, 1, 0.78], lampPos: [0, HH - 0.2, -2.7],
      build(g, seg, o) {
        const st = M(tex().steel, [0.62, 0.66, 0.6]), fl = M('floorCellar', [0.5, 0.5, 0.5]), ce = M(tex().steel, [0.4, 0.42, 0.4]), tr = M(tex().steel, [0.34, 0.35, 0.33]), dk = M('white', [0.03, 0.03, 0.03]), W = 1.36;
        const q = (a, b) => [a * 1.2, b * 1.2];
        rect(g, 'xl', -W, -0.9, 3.55, 0, HH, st, q); rect(g, 'xr', W, -0.9, 3.55, 0, HH, st, q); rect(g, 'yf', 0, -W, W, -0.9, 5.1, fl, (a, b) => [a * 0.8, b * 0.8]); rect(g, 'yc', HH, -W, W, -0.9, 5.1, ce, q);
        rect(g, 'z', 0.9, -W, W, 0, HH, st, q).rotation.y = Math.PI;
        for (const s of [-1, 1]) { box(g, 0.03, 0.06, 4.2, s * (W - 0.06), 0.95, -1.4, tr); for (let k = 0; k < 4; k++) box(g, 0.02, HH, 0.04, s * (W - 0.01), HH / 2, -0.2 - k * 1.05, tr); }
        o.px = []; seg.doors.forEach((d, i) => {      // ogni porta ha il suo pannello obliquo e un pianerottolo buio dietro
          const r = new THREE.Group(); r.position.copy(d.root.position); r.rotation.copy(d.root.rotation); g.add(r); const s = d.dir, y = (a, b) => [a * 1.2, b * 1.2];
          const mw = M('wallCellar', [0.8, 0.8, 0.8]);
          rect(r, 'z', 0, -E - (s > 0 ? 0.55 : 0.16), -E, 0, HH, st, y); rect(r, 'z', 0, E, E + (s > 0 ? 0.16 : 0.55), 0, HH, st, y); rect(r, 'z', 0, -E, E, DHm, HH, st, y);
          frame(r, 0, 0, tr, 0.05); tunnel(r, 0, -0.06, mw, M('floorCellar', [1, 1, 1]), M('ceilCellar', [1, 1, 1])); rect(r, 'z', -0.06, -0.6, -E, 0, HH, mw, y); rect(r, 'z', -0.06, E, 0.6, 0, HH, mw, y); mergeStatic(r);
          d.slide = true; d.leafMat.uniforms.map.value = tex().panel; d.lever.visible = false;
        });
        box(g, 0.13, HH, 0.13, 0, HH / 2, -4.72, tr).rotation.y = Math.PI / 4;
        box(g, 0.3, 0.2, 0.05, 0, 2.3, -4.6, dk); o.num = makePlate(); o.numM = M(o.num.tex, [1, 1, 1], { emissive: [0.7, 0.42, 0.16], fog: 0.1 }); plane(g, 0.24, 0.12, 0, 2.3, -4.57, o.numM).userData.dyn = true; o.last = -1;
        box(g, 0.66, 0.03, 0.6, 0, HH - 0.02, -3.35, tr); const hz = -3.35; o.hole = plane(g, 0.56, 0.5, 0, HH - 0.037, hz, M('white', [0.004, 0.004, 0.004], { fog: 0 })); o.hole.rotation.x = Math.PI / 2; o.hole.userData.dyn = true;
        o.hatch = new THREE.Group(); o.hatch.position.set(0, HH - 0.05, hz); g.add(o.hatch); const hm = M(tex().steel, [0.62, 0.64, 0.58], { emissive: [0.045, 0.05, 0.042] }); box(o.hatch, 0.56, 0.02, 0.5, 0, 0, 0, hm); box(o.hatch, 0.14, 0.02, 0.03, 0, -0.018, 0.17, tr);
        const sk = M(tex().skin, [0.72, 0.68, 0.6], { emissive: [0.03, 0.028, 0.024], vlit: true }); o.fing = new THREE.Group(); o.fing.position.set(-0.27, HH - 0.05, hz + 0.02); g.add(o.fing);
        for (let k = 0; k < 4; k++) { const f = new THREE.Group(); f.position.z = -0.085 + k * 0.058; f.rotation.y = (k - 1.5) * 0.07; o.fing.add(f); const a = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.016, 0.15 + 0.02 * (k % 3), 7), sk); a.rotation.z = 1.35; a.position.set(-0.06, 0.004, 0); f.add(a); const b = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.009, 0.13 + 0.02 * (k % 2), 7), sk); b.rotation.z = -0.25; b.position.set(-0.145, -0.06, 0); f.add(b); }
        o.lm = M('white', [0.5, 0.5, 0.5], { emissive: [0.9, 1, 0.8], fog: 0.1 }); for (const s of [-1, 1]) box(g, 0.1, 0.02, 1.3, s * 0.72, HH - 0.02, -2.9, o.lm);
        o.band = [0, 1, 2].map(k => { const m = soft(g, 2.6, 0.5, 0, 0, -4.1, glowM([0.34, 0.3, 0.2], { opacity: 0.4 })); return m; });
        seg.livesG.position.set(0, 0, 1.36); o.livesZ = 1.36; this.n0 = 9;
      },
      leave(seg) { seg.doors.forEach(d => { d.slide = false; d.lever.visible = true; d.leafG.position.x = d.dir * E; }); },
      update(f, o, t) {
        const { T, st, S } = f, rt = st === 'walk' ? S.t - walkDur() : st === 'room' ? t : 99, run = rt < 2.3;      // scende ancora un po', poi si ferma di colpo
        setEm(o.lm, [0.9, 1, 0.8], 0.25 + 0.75 * mod.lamp);
        const fl = run ? Math.max(1, Math.ceil((2.3 - rt) / 0.55) + 1) : 1; if (fl !== o.last) { o.last = fl; o.num.set(fl); if (rt < 2.2) snd('switch', { vol: 0.35, dist: 2 }); }
        o.band.forEach((m, k) => { const v = ((T * 0.85 + k / 3) % 1); m.visible = run; m.position.y = -0.2 + v * 3; m.material.uniforms.uOpacity.value = 0.42 * Math.sin(v * Math.PI); });
        if (run && st !== 'title') { mod.shake = Math.max(mod.shake, 0.06); rep('fune', T, 1.3, () => snd('chain', { vol: 0.35, dist: 3 })); }
        if (st === 'room') {
          if (rt > 2.3 && !o.b1) { o.b1 = 1; snd('doorSlam', { vol: 0.8, rate: 0.7, dist: 2 }); snd('metal', { vol: 0.8 }); }
          mod.shake = Math.max(mod.shake, 0.9 * Math.exp(-Math.max(0, rt - 2.3) * 5) * (rt > 2.3 ? 1 : 0)); mod.dy -= 0.05 * Math.exp(-Math.max(0, rt - 2.3) * 4) * (rt > 2.3 ? Math.cos((rt - 2.3) * 18) : 0);
          // qualcuno cammina sul tetto, e solleva la botola
          [3.3, 3.95, 4.6].forEach((a, k) => { if (rt > a && !o['s' + k]) { o['s' + k] = 1; snd('boardHit', { vol: 0.55 + 0.15 * k, pan: [-0.6, -0.2, 0.05][k], dist: 2, rate: 0.7 }); } if (rt > a) mod.shake = Math.max(mod.shake, 0.35 * Math.exp(-(rt - a) * 8)); });
          const h = bump(rt, 5.1, 6.9, 0.35); o.hatch.position.x = 0.36 * h; o.hatch.rotation.y = -0.16 * h; o.fing.visible = h > 0.25; o.fing.position.x = -0.42 + 0.17 * sm((h - 0.3) / 0.6); o.fing.children.forEach((q, k) => { q.rotation.x = 0.1 * Math.sin(T * 3.1 + k * 1.3); q.rotation.z = 0.12 * Math.max(0, Math.sin(T * 2.3 + k * 0.9)); });
          if (rt > 5.1 && !o.h) { o.h = 1; snd('drag', { dist: 1.5, vol: 0.9 }); } if (rt > 7.1 && !o.h2) { o.h2 = 1; snd('metal', { vol: 0.7, dist: 1.5 }); }
          mod.pitch += 0.34 * bump(rt, 3.35, 6.9, 0.45); mod.lamp = rt > 3.3 && rt < 7.1 ? (dip(T, 0.6) ? 0.35 : 0.8) : 1; if (rt > 2.3 && rt < 7.2) mod.slow = 0.4;
        }
      } },

    // ---------- un pozzo di porte, piano su piano: si aprono una fila alla volta, scendendo verso di te
    torre: { mons: ['senzavolto', 'bocca', 'lenzuolo', 'tremito', 'torto', 'rovescio', 'sfasato'], kinds: ['rush', 'blink', 'sprint', 'grab'], wall: true, ao: [1.9, 20, L], bed: { wind: 0.4, windRate: 0.7 }, lampPos: [0, 2.35, -3.2], fog: [0.06, 0.075, 0.085], lamp: [0.95, 0.86, 0.66],
      build(g, seg, o) {
        const th = seg.th, N = o.N = 5, H = o.H = 2.75, mw = M(th.wall, [0.95, 0.95, 0.95]), mf = M(th.floor, [0.9, 0.9, 0.9]), tr = M('wood', th.trim.map(v => v * 1.5)), dk = M('white', [0.012, 0.012, 0.014], { fog: 1 }), rl = M('white', [0.12, 0.12, 0.12]), W = 1.9, top = HH + N * H + 1.5;
        const q = (a, b) => [a, b / HH];
        rect(g, 'xl', -W, -1.6, L, 0, top, mw, q); rect(g, 'xr', W, -1.6, L, 0, top, mw, q); rect(g, 'yf', 0, -W, W, -1.6, L, mf, (a, b) => [a * 0.75, b * 0.75]); rect(g, 'z', 1.6, -W, W, 0, top, mw, q).rotation.y = Math.PI;
        for (const s of [-1, 1]) rect(g, 'z', -L, s < 0 ? -W : HW, s < 0 ? -HW : W, 0, HH, mw, q);
        beyond(g, mw, mf, M(th.ceil, [0.9, 0.9, 0.9])); rect(g, 'z', -L, -W, W, HH, HH + 0.15, tr, q); rect(g, 'yc', top, -W, W, -1.6, L, dk, q);
        o.dm = []; for (let r = 0; r < N; r++) o.dm.push(M('white', [0.01, 0.01, 0.01], { emissive: [0, 0, 0], fog: 0.35 })); o.bm = M('white', [0.1, 0.1, 0.1], { emissive: [0.7, 0.5, 0.26], fog: 0.3 }); o.leaf = []; const lm = M(th.door, [0.9, 0.9, 0.9], { side: THREE.DoubleSide, vlit: true }); o.glow = [];
        for (let r = 1; r <= N; r++) {
          const y = HH + 0.15 + (r - 1) * H;
          rect(g, 'z', -L, -W, W, y, y + H, mw, q);
          box(g, 2 * W, 0.09, 0.62, 0, y - 0.045, -L + 0.31, tr); box(g, 2 * W, 0.03, 0.03, 0, y + 0.82, -L + 0.6, rl); for (let k = -7; k <= 7; k++) box(g, 0.014, 0.82, 0.014, k * 0.26, y + 0.41, -L + 0.6, rl);      // ballatoio con ringhiera
          DXm.forEach((x, i) => {
            plane(g, DWm, DHm, x, y + DHm / 2, -L + 0.006, o.dm[r - 1]); frame(g, x, -L - 0.01, M('wood', th.trim.map(v => v * 1.2))); g.children.slice(-3).forEach(c => { c.position.y += y; });
            const pv = new THREE.Group(); pv.position.set(x - (i ? -1 : 1) * E, y, -L + 0.02); g.add(pv); const m = new THREE.Mesh(new THREE.PlaneGeometry(DWm, DHm, 2, 4), lm); m.position.set((i ? -1 : 1) * E, DHm / 2, 0); pv.add(m);
            o.leaf.push({ pv, r, s: i ? -1 : 1, a: 0, v: 0 });
          });
          DXm.forEach(x => box(g, 0.13, 0.05, 0.08, x, y + 2.28, -L + 0.07, o.bm)); const gm = soft(g, 2.8, 1.5, 0, y + 0.006, -L + 0.5, glowM([0.6, 0.4, 0.18], { opacity: 0 }), true); o.glow.push(gm);
        }
      },
      update(f, o, t) {
        const { T, dt, st } = f, step = 0.62, at = (r) => 0.7 + (o.N - r) * step;
        o.leaf.forEach((l, i) => { const open = st !== 'walk' && t > at(l.r) + (i % 2) * 0.07; if (open && !l.f) { l.f = 1; if (!(i % 2)) snd(l.r === 1 ? 'doorSlam' : 'doorOpen', { dist: 1.5 + l.r * 1.1, vol: 0.9, pan: l.s * -0.3, rate: 1.1 - l.r * 0.05 }); } l.v += ((open ? 1.75 : 0) - l.a) * 60 * dt - l.v * 7 * dt; l.a = cl(l.a + l.v * dt, 0, 1.9); l.pv.rotation.y = l.s * l.a; });
        o.glow.forEach((m, i) => { const r = i + 1, e = t - at(r), v = st === 'walk' ? 0 : sm(e / 0.25) * (1 - 0.8 * sm((e - 0.75) / 0.6)); m.material.uniforms.uOpacity.value = 0.5 * v; m.visible = v > 0.01; setEm(o.dm[i], [0.95, 0.62, 0.28], v); });
        const end = at(1), k = bump(t, 0.25, end + 0.25, 0.5);
        if (st === 'room') {
          const row = cl(o.N - (t - 0.95) / step, 1, o.N); mod.pitch += cl(Math.atan2(HH + (row - 1) * o.H + 0.6 - CAM_Y, 4.5), 0, 1) * k; mod.slow = t < end + 0.6 ? 0.35 : 1; mod.fog = 1 - 0.55 * k; mod.amb = 0.2 * k; mod.torch = 1 + 0.9 * k;
        }
        // chi si affaccia a ogni piano, sempre piu' in basso
        if (t > at(4) + 0.28 && st !== 'walk' && st !== 'scare' && st !== 'safe') { const r = cl(Math.floor(o.N - (t - 0.98) / step) + 1, 1, 4), y = HH + 0.15 + (r - 1) * o.H, s = r % 2 ? 1 : 0; const e = f.seg.group.position; show(who(f), 'idle', T, DXm[s] + e.x, y + e.y, -L + 0.34 + e.z, 0); mod.glowFig = 0.15; if (t > end + 1.1) { const c = actor; if (c.h !== r) c.h = r; } }
      } },

    // ---------- corsia d'ospedale senza corrente: si vede solo quando passa la torcia
    corsia: { mons: ['lenzuolo'], kinds: ['blink', 'sprint', 'behind', 'rush'], ao: [1.75, HH, L], bed: { clock: 0.55, wind: 0.05 }, fog: [0.035, 0.05, 0.055], lamp: [0.7, 0.9, 1], lampPos: [0, HH - 0.25, -3.4], tunnels: true,
      build(g, seg, o) {
        const mw = M('wallHosp', [0.95, 1, 1]), mf = M('floorHosp', [0.9, 0.95, 0.95]), mc = M('ceiling', [0.7, 0.75, 0.75]), ir = M('white', [0.5, 0.52, 0.5]), tr = M('wood', [0.8, 0.86, 0.82]);
        room(g, 1.75, HH, L, 3.4, mw, mf, mc); wall(g, -L, 1.75, HH, DXm, mw); DXm.forEach(x => { frame(g, x, -L, tr); tunnel(g, x, -L, mw, mf, mc); });
        o.sheet = []; const lin = M(tex().linen, [0.86, 0.9, 0.88], { side: THREE.DoubleSide });
        for (const s of [-1, 1]) for (let k = 0; k < 2; k++) {
          const x = s * 1.0, z = -2.55 - k * 2.1, hw = 0.4, hl = 0.92;
          [-1, 1].forEach(a => { [-1, 1].forEach(b => box(g, 0.03, a < 0 ? 1.0 : 0.72, 0.03, x + b * hw, (a < 0 ? 1.0 : 0.72) / 2, z + a * hl, ir)); box(g, 2 * hw, 0.03, 0.03, x, a < 0 ? 0.98 : 0.7, z + a * hl, ir); for (let q = -2; q <= 2; q++) box(g, 0.014, a < 0 ? 0.5 : 0.24, 0.014, x + q * 0.13, a < 0 ? 0.74 : 0.58, z + a * hl, ir); });
          box(g, 2 * hw, 0.12, 2 * hl, x, 0.44, z, M('white', [0.5, 0.52, 0.5]));
          const c = cloth(g, 2 * hw + 0.1, 2 * hl, x, z, lin); c.b = { s, k }; o.sheet.push(c);
        }
        o.body = (c, amt, sit) => c.shape((u, v) => { const r = Math.max(0, Math.abs(u) - 0.8) / 0.2, edge = -0.26 * r * r; const tor = Math.exp(-u * u * 4.5) * (0.17 * Math.exp(-Math.pow((v + 0.3) * 2.2, 2)) + 0.16 * Math.exp(-Math.pow((v + 0.74) * 7, 2) - u * u * 5) + 0.12 * Math.exp(-Math.pow((v - 0.2) * 1.5, 2)) + 0.14 * Math.exp(-Math.pow((v - 0.72) * 9, 2))); const up = sit ? seduto(u * 0.45, (v + 0.45) * 0.92) : 0; return 0.52 + edge + 0.01 * Math.sin(u * 9 + v * 5) + tor * amt + up; });
        o.sheet.forEach(c => o.body(c, 1)); o.stage = 0;
        const iv = -0.0; box(g, 0.02, 1.9, 0.02, iv, 0.95, -5.6, ir); box(g, 0.3, 0.015, 0.015, iv, 1.9, -5.6, ir); box(g, 0.1, 0.2, 0.04, iv + 0.12, 1.77, -5.6, M('white', [0.55, 0.6, 0.55]));
        seg.livesG.position.set(0, 0, 0);
      },
      update(f, o, t) {
        const { T, st } = f, per = 1.9, room = st === 'room' && t < per * 5, u = (t % per) / per, n = Math.floor(t / per);
        mod.lamp = 0.015; mod.sc = [0.05, 0.05]; mod.fog = 0.8;
        if (room) { const a = u < 0.66 ? sm(u / 0.07) * (1 - sm((u - 0.6) / 0.06)) : 0; mod.torch = 0.02 + 2.1 * a; mod.sweep = (n % 2 ? 1 : -1) * (0.52 - 1.04 * sm(u / 0.66)); mod.yaw -= mod.sweep * 0.16; if (a < 0.01) mod.black = 0.6; rep('click', T - (T - t) % per, per, () => {}); mod.slow = 0.6; }
        else mod.torch = 1.9;
        // a ogni passata qualcosa e' cambiato: sdraiati; uno seduto; letto vuoto e lui in piedi; piu' vicino; nessuno
        const stage = st === 'walk' ? 0 : Math.min(4, n + (u > 0.7 ? 1 : 0));
        if (stage !== o.stage) { o.stage = stage; const c = o.sheet.find(q => q.b.s > 0 && q.b.k === 1); if (stage === 1) o.body(c, 1, true); if (stage >= 2) o.body(c, 0); snd(stage < 4 ? 'switch' : 'breathClose', { vol: 0.5, dist: 1 }); if (stage === 1 || stage === 2) snd('cloth', { pan: 0.5, dist: 3, vol: 0.9 }); if (stage === 3) snd('mStep', { dist: 2, vol: 0.9 }); }
        if (room && (stage === 2 || stage === 3)) { show(who(f), 'idle', T, stage === 2 ? 0.34 : -0.02, 0, stage === 2 ? -5.25 : -3.75, stage === 2 ? -0.15 : 0); mod.glowFig = 0.25; }
      } },

    // ---------- camera d'albergo: le due porte sono due armadi, e sotto le coperte c'e' qualcuno
    armadi: { mons: ['cappotto', 'stirato', 'bocca', 'cucito', 'torto', 'tremito'], kinds: ['rush', 'grab', 'blink'], doors: [[-0.8, -L, 0], [0.8, -L, 0]], ao: [2.1, HH, 6.75], bed: { clock: 0.35, wind: 0.12 }, lampPos: [0, 1.5, -6.1], lamp: [1.1, 0.72, 0.4], fog: [0.085, 0.06, 0.045],
      build(g, seg, o) {
        const mw = M('wall', [0.95, 0.72, 0.66]), mf = M('carpet', [0.8, 0.7, 0.7]), mc = M('ceiling', [0.75, 0.7, 0.62]), wd = M('wood', [0.62, 0.36, 0.22]), wd2 = M('wood', [0.42, 0.24, 0.15]), dk = M('white', [0.05, 0.035, 0.03]), W = 2.1, B = 6.75, xs = [-0.8, 0.8];
        room(g, W, HH, B, 2.6, mw, mf, mc); rect(g, 'z', -B, -0.27, 0.27, 0, HH, mw, (a, b) => [a, b / HH]); rect(g, 'z', -B, -W, -1.33, 0, HH, mw, (a, b) => [a, b / HH]); rect(g, 'z', -B, 1.33, W, 0, HH, mw, (a, b) => [a, b / HH]); rect(g, 'z', -B, -1.34, 1.34, 2.25, HH, mw, (a, b) => [a, b / HH]);
        xs.forEach(x => {      // l'armadio: fianchi, cappello, zoccolo; dentro e' piu' profondo di quanto dovrebbe
          for (const s of [-1, 1]) { box(g, 0.09, 2.2, 0.8, x + s * (E + 0.045), 1.1, -L - 0.39, wd); }
          box(g, 1.14, 0.14, 0.86, x, DHm + 0.11, -L - 0.38, wd2); box(g, 1.2, 0.05, 0.92, x, DHm + 0.2, -L - 0.36, wd); box(g, 0.9, 0.03, 0.1, x, 0.012, -L - 0.02, wd2);
          const q = new THREE.Group(); q.position.set(x, 0.014, -L - 0.02); g.add(q); tunnel(q, 0, 0, dk, dk, dk, 0.52, 2.16); mergeStatic(q);
          for (let k = 0; k < 6; k++) { const s = k % 2 ? 1 : -1, c = box(g, 0.06, 0.95 + hash(k) * 0.3, 0.34, x + s * (0.3 + 0.05 * (k >> 1)), 1.32, -L - 0.3 - (k >> 1) * 0.16, M(tex().linen, [[0.3, 0.16, 0.14], [0.2, 0.22, 0.26], [0.34, 0.3, 0.22]][k % 3])); c.rotation.z = s * 0.05; }      // vestiti appesi ai lati
        });
        const dr = seg.doors; dr.forEach(d => { d.leafMat.uniforms.map.value = texOf('wood'); d.leafMat.uniforms.uColor.value.setRGB(0.95, 0.56, 0.35); d.front.children[0].position.y = d.front.children[1].position.y = 9; });
        o.pan = []; dr.forEach(d => { [[0.5, 0.62], [1.42, 0.78]].forEach(([y, h]) => { const m = plane(d.leafG, 0.62, h, 0, y, 0.004, wd2), n = plane(d.leafG, 0.52, h - 0.1, 0, y, 0.008, wd); o.pan.push(m, n); }); });
        // letto
        box(g, 1.24, 0.3, 2.1, 0, 0.2, -3.3, wd2); box(g, 1.3, 0.62, 0.07, 0, 0.31, -4.38, wd); box(g, 1.1, 0.2, 2.0, 0, 0.42, -3.3, M(tex().linen, [0.8, 0.74, 0.66]));
        o.sh = cloth(g, 1.3, 2.0, 0, -3.3, M(tex().linen, [0.72, 0.52, 0.42], { side: THREE.DoubleSide }), 26, 42);
        // comodino con l'abat-jour tra i due armadi
        box(g, 0.34, 0.5, 0.3, 0, 0.25, -6.5, wd2); const s1 = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.13, 0.17, 12, 1, true), o.sm = M(tex().linen, [0.8, 0.6, 0.4], { side: THREE.DoubleSide, emissive: [1.1, 0.68, 0.3], fog: 0.2 })); s1.position.set(0, 1.0, -6.5); g.add(s1); box(g, 0.03, 0.4, 0.03, 0, 0.7, -6.5, wd); o.hl = soft(g, 1.3, 1.3, 0, 1.05, -6.45, glowM([0.5, 0.28, 0.1], { opacity: 0.6 }));
        plane(g, 0.42, 0.42, 0, 1.75, -B + 0.02, M('painting', [1, 1, 1]));
        seg.livesG.position.set(0, -0.6, -0.42); o.livesP = [0, -0.6, -0.42]; o.st = -1;
      },
      leave(seg, o) { o.pan.forEach(m => { m.parent.remove(m); m.geometry.dispose(); }); seg.doors.forEach(d => { d.leafMat.uniforms.uColor.value.setRGB(1, 1, 1); d.front.children[0].position.y = 2.3; d.front.children[1].position.y = 2.235; }); },
      update(f, o, t) {
        const { T, st } = f, k = mod.lamp, bad = f.room.doors[0].creature ? 0 : 1, on2 = f.seg.doors[bad];
        // sotto la coperta qualcuno respira; la luce manca: e' seduto; manca ancora: il letto e' vuoto e un'anta si muove
        const A = 2.1, B = 3.9, off = st === 'room' && ((t > A && t < A + 0.35) || (t > B && t < B + 0.45)), stage = st !== 'room' ? (st === 'walk' ? 0 : 2) : t > B + 0.1 ? 2 : t > A + 0.1 ? 1 : 0;
        mod.lamp = off ? 0 : dip(T, 0.15) ? 0.7 : 1; if (off) mod.black = 0.75; setEm(o.sm, [1.1, 0.68, 0.3], off ? 0.02 : mod.lamp); o.hl.material.uniforms.uOpacity.value = off ? 0 : 0.6 * mod.lamp;
        [[A, 'a', 'powerDown'], [A + 0.35, 'b', 'flicker'], [B, 'c', 'powerDown'], [B + 0.45, 'd', 'flicker']].forEach(([a, n, s]) => { if (st === 'room' && t > a && !o[n]) { o[n] = 1; snd(s, { vol: 0.6 }); if (n === 'c') snd('cloth', { vol: 1, dist: 2 }); } });
        const br = 0.5 + 0.5 * Math.sin(T * 1.9); if (stage < 2 && st !== 'title') rep('fiato', T, 3.3, () => snd('breathClose', { vol: 0.35, dist: 2.6 }));
        if (stage < 2 || o.st !== 2) { o.st = stage; o.sh.shape((u, v) => { const r = Math.max(0, Math.abs(u) - 0.82) / 0.18, edge = -0.25 * r * r, rn = 0.012 * Math.sin(u * 7 + v * 9) + 0.01 * Math.sin(v * 17 - u * 4); if (stage === 2) return 0.575 + edge + rn - 0.02 * Math.exp(-u * u * 6); const lump = Math.exp(-Math.pow(u * 1.7 + 0.25 * Math.sin(v * 3), 2)) * (0.2 + 0.035 * br) * (Math.exp(-Math.pow((v + 0.1) * 1.3, 2)) + 0.25 * Math.exp(-Math.pow((v - 0.55) * 4, 2))); const sit = stage === 1 ? seduto(u * 0.65, (v + 0.3) * 1.0) : 0; return 0.55 + edge + rn + lump + sit; }); }
        on2.atmoAng = st === 'room' ? 0.34 * bump(t, B + 0.7, B + 2.2, 0.5) : 0; if (st === 'room' && t > B + 0.7 && !o.e) { o.e = 1; snd('doorCreak', { pan: bad ? 0.5 : -0.5, dist: 3.5, vol: 0.8 }); }
        if (st === 'room' && t < B + 2.4) { mod.slow = 0.5; mod.pitch -= 0.07 * bump(t, 0.5, B + 0.4, 0.5); }
      } },

    // ---------- il corridoio si allunga quando lo guardi: le porte si allontanano, qualcuno in mezzo no
    allunga: { mons: ['lungo', 'rovescio', 'senzavolto', 'bocca', 'piegato', 'groviglio', 'colonna', 'compasso'], kinds: ['sprint', 'blink', 'rush', 'backrun', 'behind'], wall: true, far: 34, bed: { buzz: 0.3, wind: 0.12 }, lampPos: [0, HH - 0.25, -3.4], ao: [HW, HH, 60],
      build(g, seg, o) {
        const th = seg.th, q = (a, b) => [-a, b / HH], mw = M(th.wall, [1, 1, 1]), mf = M(th.floor, [1, 1, 1]), mc = M(th.ceil, [0.9, 0.9, 0.9]), tr = M('wood', th.trim.map(v => v * 1.7)), lg = o.lg = new THREE.Group(); g.add(lg);
        rect(lg, 'xl', -HW, -5, L, 0, HH, mw, q); rect(lg, 'xr', HW, -5, L, 0, HH, mw, q); rect(lg, 'yf', 0, -HW, HW, -5, L, mf, (a, b) => [a, b * 0.77]); rect(lg, 'yc', HH, -HW, HW, -5, L, mc, (a, b) => [a, b]); rect(lg, 'z', 5, -HW, HW, 0, HH, mw, q).rotation.y = Math.PI;
        o.lm = M('white', [0.5, 0.5, 0.45], { emissive: [0.9, 0.85, 0.7], fog: 0.25 });
        for (let k = 0; k < 9; k++) { const z = 1.2 - k * 0.86; box(lg, 0.07, HH, 0.05, -HW + 0.035, HH / 2, z, tr); box(lg, 0.07, HH, 0.05, HW - 0.035, HH / 2, z, tr); box(lg, 2 * HW, 0.07, 0.05, 0, HH - 0.035, z, tr); if (k % 2) box(lg, 0.44, 0.03, 0.06, 0, HH - 0.02, z + 0.43, o.lm); if (k > 1) for (const s of [-1, 1]) box(lg, 0.03, 2.0, 0.4, s * (HW - 0.012), 1.0, z + 0.43, M(th.door, [0.75, 0.75, 0.75])); }
        for (const s of [-1, 1]) box(lg, 0.03, 0.12, 9, s * (HW - 0.015), 0.06, -1.5, tr); mergeStatic(lg); o.by = new THREE.Group(); g.add(o.by); beyond(o.by, mw, mf, mc);
        o.k = 1; o.v = 0;
      },
      update(f, o, t) {
        const { T, dt, st, S } = f; let want = 1, per = 6.4, u = t % per;
        if (st === 'room' && t > 0.9 && u > 0.9 && u < 4.6) want = 3.1;
        if (st === 'walk') o.k = 1;
        const was = o.k; o.v += ((want - o.k) * (want > o.k ? 5 : 70) - o.v * (want > 1 ? 4.2 : 15)) * dt; o.k = Math.max(0.97, o.k + o.v * dt); if (st !== 'room' && st !== 'walk') { o.k += (1 - o.k) * (1 - Math.exp(-dt * 9)); o.v = 0; }
        const k = o.k, dz = -(k - 1) * (L + CAM_Z), c = f.seg; o.lg.scale.z = k; o.lg.position.z = CAM_Z * (1 - k);
        o.dz = dz; c.wallG.position.z = dz; o.by.position.z = dz; c.livesG.position.z = dz; c.doors.forEach(d => { d.root.position.z = -L + dz; }); mod.fov = 1 + 0.05 * (k - 1); mod.fog = 1 / (0.45 + 0.55 * k); setEm(o.lm, [0.9 * c.th.lamp[0], 0.9 * c.th.lamp[1], 0.9 * c.th.lamp[2]], mod.lamp);
        mod.lampZ = -3.4 - (k - 1) * 1.1;
        if (st === 'room') {
          if (want > 1 && !o.w) { o.w = 1; snd('reverse', { vol: 0.6 }); snd('pipe', { vol: 0.7, dist: 3, rate: 0.6 }); } if (want === 1 && o.w) { o.w = 0; snd('wind', { vol: 0.9 }); snd('boom', { vol: 0.35 }); }
          mod.roll += 0.02 * (k - 1) * Math.sin(T * 0.9); mod.slow = k > 1.2 ? 0.45 : 1;
          // in mezzo c'e' qualcuno, di spalle al fondo: cammina verso di te mentre tutto si allontana
          const e = u - 1.9; if (e > 0 && want > 1) { const a = who(f); const far = -11.2; show(a, 'walk', T, 0, 0, Math.min(-4.6, far + e * a.gait.speed * 1.5), 0); mod.glowFig = 0.8; }
          if (u > 4.55 && u < 4.9) { mod.black = 0.85; if (!o.p) { o.p = 1; snd('powerDown', { vol: 0.7 }); } } else if (u < 4) o.p = 0;
        }
      } },

    // ---------- uno specchio tra le due porte: quello che ci vedi dentro non fa quello che fai tu
    specchio: { mons: ['senzavolto', 'bocca', 'rovescio', 'torto', 'tremito', 'sfasato'], kinds: STRETTI, doors: [[-1.02, -L, 0], [1.02, -L, 0]], ao: [2.0, HH, L], bed: { buzz: 0.3 }, fog: [0.07, 0.105, 0.1], lamp: [0.55, 0.69, 0.62], lampPos: [0, HH - 0.2, -5.75],
      build(g, seg, o) {
        const mw = M('wallHosp', [0.95, 1, 0.98]), mf = M('floorHosp', [0.85, 0.9, 0.88]), mc = M('ceiling', [0.8, 0.84, 0.82]), tr = M('wood', [0.5, 0.42, 0.34]), W = 2.0, xs = [-1.02, 1.02], q = (a, b) => [a, b / HH], wh = M('white', [0.5, 0.52, 0.49]), x0 = 0.47, y0 = 0.98, y1 = 2.28;
        room(g, W, HH, L, 3, mw, mf, mc); rect(g, 'z', -L, -W, xs[0] - E, 0, HH, mw, q); rect(g, 'z', -L, xs[1] + E, W, 0, HH, mw, q); xs.forEach(x => { rect(g, 'z', -L, x - E, x + E, DHm, HH, mw, q); frame(g, x, -L, tr); });
        rect(g, 'z', -L, xs[0] + E, -x0, 0, HH, mw, q); rect(g, 'z', -L, x0, xs[1] - E, 0, HH, mw, q); rect(g, 'z', -L, -x0, x0, 0, y0, mw, q); rect(g, 'z', -L, -x0, x0, y1, HH, mw, q);
        const gd = M('wood', [0.9, 0.66, 0.34]); [[-x0, (y0 + y1) / 2, 0.06, y1 - y0 + 0.06], [x0, (y0 + y1) / 2, 0.06, y1 - y0 + 0.06]].forEach(a => box(g, a[2], a[3], 0.05, a[0], a[1], -L + 0.02, gd)); box(g, 2 * x0 + 0.06, 0.06, 0.05, 0, y0, -L + 0.02, gd); box(g, 2 * x0 + 0.06, 0.06, 0.05, 0, y1, -L + 0.02, gd);
        // lavabo
        box(g, 0.56, 0.13, 0.38, 0, 0.8, -L + 0.19, wh); box(g, 0.4, 0.02, 0.24, 0, 0.872, -L + 0.2, M('white', [0.3, 0.32, 0.31])); box(g, 0.12, 0.74, 0.12, 0, 0.37, -L + 0.14, wh); box(g, 0.03, 0.12, 0.03, 0, 0.92, -L + 0.06, M('white', [0.5, 0.5, 0.46])); box(g, 0.03, 0.025, 0.14, 0, 0.97, -L + 0.11, M('white', [0.5, 0.5, 0.46]));
        // la stanza dall'altra parte del vetro (capovolta avanti/indietro), e i passaggi veri che la sostituiscono appena scegli
        const mi = o.mi = new THREE.Group(); g.add(mi); const mw2 = M('wallHosp', [0.8, 0.88, 0.86], { emissive: [0.13, 0.155, 0.145] }), a0 = L + 0.02, a1 = L + 9;
        rect(mi, 'xl', -W, a0, a1, 0, HH, mw2, q); rect(mi, 'xr', W, a0, a1, 0, HH, mw2, q); rect(mi, 'yf', 0, -W, W, a0, a1, M('floorHosp', [0.6, 0.68, 0.66], { emissive: [0.05, 0.06, 0.056] }), (a, b) => [a * 0.75, b * 0.75]); rect(mi, 'yc', HH, -W, W, a0, a1, M('ceiling', [0.5, 0.56, 0.54], { emissive: [0.07, 0.085, 0.08] }), (a, b) => [a, b]); rect(mi, 'z', -a1, -W, W, 0, HH, mw2, q); box(mi, 0.5, 0.03, 0.12, 0, HH - 0.03, -L - 2.6, M('white', [0.5, 0.5, 0.5], { emissive: [0.75, 0.95, 0.85], fog: 0.2 }));
        mergeStatic(mi);
        const tu = o.tu = new THREE.Group(); g.add(tu); xs.forEach(x => tunnel(tu, x, -L - 0.02, mw, mf, mc, 0.54)); rect(tu, 'z', -L - 0.02, -x0, x0, y0, y1, M('white', [0.015, 0.02, 0.02]), q); mergeStatic(tu);
        o.gl = soft(g, 2 * x0, y1 - y0, 0, (y0 + y1) / 2, -L - 0.01, M('frost', [0.5, 0.55, 0.52], { transparent: true, opacity: 0.1, emissive: [0.03, 0.04, 0.04], fog: 0.3 })); o.gl.renderOrder = 2;
        o.tor = soft(g, 0.55, 0.55, 0.16, 1.2, -L - 4.3, glowM([1.5, 1.1, 0.7], { opacity: 0.85 })); o.hal = soft(g, 2.2, 2.2, 0.16, 1.2, -L - 4.3, glowM([0.3, 0.22, 0.13], { opacity: 0.5 }));
        seg.livesG.position.set(-0.19, -0.145, 0.24);
      },
      update(f, o, t) {
        const { T, st } = f, inR = st === 'room' || st === 'walk'; o.mi.visible = inR; o.tu.visible = !inR; o.gl.material.uniforms.uOpacity.value = inR ? 0.035 : 0.45;
        o.tor.visible = o.hal.visible = false; if (!inR) return;
        // 0-2 fa quello che fai tu; 2-3,4 si gira di spalle; poi viene avanti fino al vetro, senza torcia
        const c = who(f), w = st === 'walk', turn = w ? 0 : Math.PI * sm((t - 1.9) / 0.9) * (1 - sm((t - 3.5) / 0.7)), go = w ? 0 : Math.max(0, t - 4.0), z0 = -L - (w ? 4.5 + 3.1 * (1 - sm(f.S.t / walkDur())) : 4.5), z = Math.min(-L - 0.5, z0 + go * c.gait.speed * 1.25), near = z > -L - 0.58;
        const gone = t > 7.6; if (!gone) show(c, go > 0 && !near ? 'walk' : 'idle', T, 0, 0, z, turn); mod.glowFig = 1.3; mod.fog = 0.55; if (!w) mod.torch = 1.7;
        const a = sm(1 - (t - 1.5) / 0.5) * (w ? 1 : 1); o.tor.visible = o.hal.visible = t < 2 || w; const sx = 0.02 * Math.sin(T * 1.7); o.tor.position.set(0.17 + sx, 1.17, z + 0.45); o.hal.position.set(0.17 + sx, 1.17, z + 0.44); o.tor.material.uniforms.uOpacity.value = 0.85 * a; o.hal.material.uniforms.uOpacity.value = 0.5 * a;
        if (!w) {
          mod.slow = t < 7.8 ? 0.45 : 1; { const zm = bump(t, 1.0, 7.3, 1.1); mod.fov = 1 - 0.36 * zm; mod.pitch += 0.045 * zm; } if (t > 1.9 && !o.a) { o.a = 1; snd('whisper', { vol: 0.6, dist: 2 }); } if (near && !o.b) { o.b = 1; snd('glassHand', { vol: 1, dist: 2 }); } if (near) mod.shake = Math.max(mod.shake, 0);
          const off = t > 7.4 && t < 7.8; if (off) { mod.black = 0.9; mod.lamp = 0; if (!o.c) { o.c = 1; snd('powerDown', { vol: 0.7 }); } } else mod.lamp = near && dip(T, 0.5) ? 0.6 : 1;
        }
      } },

    // ---------- a tavola: sono tutti seduti, fermi, uguali. Quello a capotavola si volta.
    tavola: { mons: ['senzavolto'], kinds: ['rush', 'sprint', 'grab', 'blink'], doors: [[-1.06, -6.7, 0], [1.06, -6.7, 0]], ao: [2.3, HH, 6.7], dy: 0.34, bed: { clock: 0.7, clockRate: 0.85 }, fog: [0.07, 0.05, 0.04], lamp: [1.15, 0.74, 0.4], lampPos: [0, 1.75, -4.9], candles: [0, -0.35, 1.1],
      build(g, seg, o) {
        const mw = M('wall', [0.62, 0.5, 0.42]), mf = M('floorSchool', [0.62, 0.46, 0.36]), mc = M('ceiling', [0.6, 0.52, 0.44]), wd = M('wood', [0.5, 0.3, 0.19]), xs = [-1.06, 1.06], Z = -6.7, lin = M(tex().linen, [0.82, 0.78, 0.7]);
        room(g, 2.3, HH, 6.7, 2.4, mw, mf, mc); wall(g, Z, 2.3, HH, xs, mw); xs.forEach(x => { frame(g, x, Z, wd); tunnel(g, x, Z, mw, mf, mc); });
        // tavolo con la tovaglia fino a terra
        box(g, 0.74, 0.74, 1.9, 0, 0.37, -4.85, lin); box(g, 0.8, 0.02, 1.96, 0, 0.75, -4.85, lin);
        const pl = M('white', [0.62, 0.6, 0.55]), gl = M('white', [0.3, 0.1, 0.09]);
        [[-0.25, -4.35], [0.25, -4.35], [-0.25, -5.15], [0.25, -5.15], [0, -5.62]].forEach(([x, z]) => { const c = new THREE.Mesh(new THREE.CylinderGeometry(0.1, 0.07, 0.016, 12), pl); c.position.set(x, 0.77, z); g.add(c); const b = new THREE.Mesh(new THREE.CylinderGeometry(0.025, 0.015, 0.1, 8), gl); b.position.set(x * 0.5 + 0.08, 0.81, z - 0.12); g.add(b); });
        o.seats = [[-0.62, -4.4, Math.PI / 2], [0.62, -4.4, -Math.PI / 2], [-0.62, -5.25, Math.PI / 2], [0.62, -5.25, -Math.PI / 2], [0, -6.12, Math.PI]];
        o.seats.forEach(([x, z, r]) => { const c = new THREE.Group(); c.position.set(x, 0, z); c.rotation.y = r; g.add(c); box(c, 0.44, 0.05, 0.42, 0, 0.45, -0.04, wd); for (const s of [-1, 1]) { box(c, 0.04, 1.12, 0.04, s * 0.19, 0.56, -0.24, wd); box(c, 0.04, 0.45, 0.04, s * 0.19, 0.22, 0.15, wd); } for (let k = 0; k < 3; k++) box(c, 0.38, 0.05, 0.025, 0, 0.72 + k * 0.16, -0.25, wd); mergeStatic(c); });
        // lampadario basso sul tavolo
        const lp = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.26, 0.2, 14, 1, true), o.lm = M(tex().linen, [0.7, 0.4, 0.24], { side: THREE.DoubleSide, emissive: [0.62, 0.33, 0.13], fog: 0.2 })); lp.position.set(0, 2.22, -4.9); g.add(lp); box(g, 0.01, 0.4, 0.01, 0, HH - 0.16, -4.9, M('white', [0.05, 0.05, 0.05]));
        o.bl = soft(g, 0.9, 0.9, 0, 2.12, -4.9, glowM([0.55, 0.33, 0.14], { opacity: 0.6 }));
        seg.livesG.position.set(0, -0.355, 1.2); o.livesP = [0, -0.355, 1.2]; o.turn = [0, 0, 0, 0, 0];
      },
      update(f, o, t) {
        const { T, dt, st, S } = f, c = who(f), e = f.seg.group.position, sit = -0.47;
        if (!o.cp) { c.setState('idle', T); o.cp = copies(5, c); }
        if (st !== 'scare') { c.stN = 'idle'; c.group.position.set(0, -30, 0); c.update(T * 0.25); }      // respirano appena, tutti insieme
        // il capotavola si volta (scatto, pausa, scatto); quando scegli, si voltano tutti
        const all = st === 'reveal' || st === 'safe' || st === 'scare'; const t5 = st === 'room' ? 0.16 * sm((t - 1.5) / 0.2) + 0.3 * sm((t - 2.5) / 0.25) + 0.54 * sm((t - 3.3) / 0.9) : all ? 1 : 0;
        if (st === 'room') { [[1.5, 'a'], [2.5, 'b'], [3.3, 'c']].forEach(([a, n]) => { if (t > a && !o[n]) { o[n] = 1; snd('crack', { vol: 0.7, dist: 3.5, rate: n === 'c' ? 0.75 : 1 }); } }); mod.slow = t < 4.6 ? 0.5 : 1; mod.lamp = 1 - 0.4 * bump(t, 3.2, 4.0, 0.15); mod.fov = 1 - 0.3 * bump(t, 1.1, 5.2, 0.9); mod.pitch += 0.03 * bump(t, 1.1, 5.2, 0.9); mod.glowFig = 0.5; }
        else if (all && !o.d) { o.d = 1; snd('cloth', { vol: 1, dist: 1.5 }); snd('crack', { vol: 0.8, dist: 2, delay: 0.12 }); }
        setEm(o.lm, [0.62, 0.33, 0.13], mod.lamp); o.bl.material.uniforms.uOpacity.value = 0.6 * mod.lamp;
        o.cp.forEach((m, i) => {
          const s = o.seats[i]; m.visible = true; on = true; m.position.set(s[0] + e.x, sit + (i === 1 ? -0.03 : 0), s[1] + e.z);
          let r = s[2]; const want = i === 4 ? t5 : all ? 1 : 0; o.turn[i] += (want - o.turn[i]) * (i === 4 ? 1 - Math.exp(-dt * 30) : 1 - Math.exp(-dt * (5 + i)));
          const cx = (st === 'room' || st === 'walk' ? 0 : mod.camX || 0) - m.position.x, cz = (mod.camZ === undefined ? CAM_Z : mod.camZ) - m.position.z, to = Math.atan2(cx, cz); let d = (to - r) % (Math.PI * 2); if (d > Math.PI) d -= Math.PI * 2; if (d < -Math.PI) d += Math.PI * 2;
          m.rotation.y = r + d * o.turn[i] * (i === 4 ? 1 : 0.8);
        });
        mod.glowFig = Math.max(mod.glowFig, 0.3);
      } }
  };

  // ============================================================ entrata, uscita, aggiornamento
  function enter(S, rm, seg, next) {
    const d = D[rm.scena]; if (!d) return;
    every = {}; actor = null; on = false; X = {};
    const g = new THREE.Group(); seg.group.add(g);
    cur = { id: rm.scena, room: rm, g, flip: !!d.flip, shellKept: !!d.shell, lamp: d.lamp, fog: d.fog, bed: d.bed, next, lampAt(v) { v.set(...(d.lampPos || [0, HH - 0.25, -3.4])); if (mod.lampZ !== undefined) v.z = mod.lampZ; return v.applyMatrix4(seg.group.matrixWorld); } };
    seg.shell.visible = !!d.shell; seg.floorG.visible = !!d.floor; seg.wallG.visible = !!d.wall; seg.atmoG.visible = false; seg.charmsG.visible = !!(d.shell || d.wall);
    seg.doors.forEach((q, i) => { const p = d.doors ? d.doors[i] : [DXm[i], -L, 0]; q.root.position.set(p[0], 0, p[1]); q.root.rotation.y = p[2]; });
    const fo = d.flip ? null : 1; if (d.ao) G.uRoom.value.set(...d.ao);
    if (['ascensore'].includes(rm.scena)) G.uAO.value = 0;
    d.build(g, seg, X); mergeStatic(g); g.traverse(o => { if (o.isMesh && o.frustumCulled && o.userData.dyn) o.frustumCulled = false; });
    seg.group.updateMatrixWorld(true);
  }
  function leave(seg) {
    if (!cur) return; const d = D[cur.id];
    if (d.leave) d.leave(seg, X);
    if (X.cp) X.cp.forEach(k => scene.remove(k));
    seg.group.remove(cur.g); const mats = new Set();
    (function w(o) { if (o.userData.shared) return; if (o.geometry) o.geometry.dispose(); if (o.material) mats.add(o.material); o.children.forEach(w); })(cur.g); mats.forEach(m => m.dispose()); if (X.num) X.num.tex.dispose();
    const mine = new Set(); cur.g.traverse(o => mine.add(o)); for (let i = noND.length - 1; i >= 0; i--) if (mine.has(noND[i])) noND.splice(i, 1);
    seg.shell.visible = seg.floorG.visible = seg.wallG.visible = seg.atmoG.visible = seg.charmsG.visible = true;
    seg.group.position.set(0, 0, 0); seg.group.rotation.set(0, 0, 0); seg.group.scale.set(1, 1, 1); seg.wallG.position.set(0, 0, 0); seg.livesG.position.set(0, 0, 0);
    seg.doors.forEach((q, i) => { q.root.position.set(DXm[i], 0, -L); q.root.rotation.set(0, 0, 0); q.front.position.y = 0; q.atmoAng = 0; q.leafMat.uniforms.map.value = texOf(seg.th.door); });
    G.uRoom.value.set(HW, HH, L); G.uAO.value = AO; cur = null; X = null; actor = null; on = false; mod.lampZ = undefined; mod.camX = mod.camZ = undefined;
  }
  function update(f) {
    const d = D[cur.id], g = f.seg.group, q = f.q; on = false;
    if (d.doors && f.S.chosen >= 0) {      // la porta scelta scivola nel posto di sempre (e con lei tutta la stanza)
      const p = d.doors[f.S.chosen], a = -p[2], c = Math.cos(a), s = Math.sin(a), x = p[0] * c + p[1] * s, z = -p[0] * s + p[1] * c;
      // l'angolo si chiude insieme alla posizione, attorno a chi guarda
      const aq = a * q, c2 = Math.cos(aq), s2 = Math.sin(aq), wx = p[0] + (DXm[f.S.chosen] - p[0]) * q, wz = p[1] + (-L - p[1]) * q;
      g.rotation.y = aq; g.position.x = wx - (p[0] * c2 + p[1] * s2); g.position.z = wz - (-p[0] * s2 + p[1] * c2);
    } else if (!d.flip) { g.position.set(0, 0, 0); g.rotation.y = 0; }
    if (d.ao) G.uAO.value = AO * (1 - Math.min(1, q * 3) * (d.doors ? 1 : 0));
    if (d.dy) mod.dy = d.dy * (1 - q) * (f.st === 'walk' ? sm(f.S.t / walkDur() * 1.4) : 1), mod.pitch -= 0.06 * (1 - q);
    if (f.st === 'reveal' || f.st === 'scare' || f.st === 'safe') { mod.camX = DXm[f.S.chosen] * 0.8 * q; mod.camZ = CAM_Z + (-3.7 - CAM_Z) * q; } else { mod.camX = 0; mod.camZ = CAM_Z; }
    d.update(f, X, f.st === 'walk' ? -0.001 : f.room.t);
    if (f.st === 'scare' || f.st === 'safe') { if (actor && f.st === 'scare') actor.stN = ''; }
  }
  return { ids: Object.keys(D), def(rm) { const d = rm.scena && D[rm.scena]; return d ? Object.assign({ id: rm.scena }, d) : null; }, enter, leave, update, get cur() { return cur; }, get actor() { return actor; }, get on() { return on; }, get X() { return X; } };
}
