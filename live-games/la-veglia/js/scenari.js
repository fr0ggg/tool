// La Veglia — messa in scena 3D degli scenari unici e degli eventi rari (i dati e i suoni sono in js/eventi.js).
// Tutto poggia sulla stessa apertura della porta (larga DW, alta DH, sul piano z = -L): così assi, spaventi e ingressi combaciano.
// scene3d.js passa gli attrezzi in H; ogni scenario si costruisce alla prima occorrenza e poi si riusa.
export function createScenari(H) {
  const { THREE, M, mt, T, world, root, box, rect, canvasTexture, mergeStatic, G, FX, DW, DH, GW, GY0, GY1, L, HW, RHGT, CAMY, BIG, SINK, c01, ease, lerp, hsh, sst } = H;
  const col = (r, g, b) => new THREE.Color().setRGB(r, g, b), V3 = (x, y, z) => new THREE.Vector3(x, y, z), SPH = new THREE.SphereGeometry(0.5, 16, 12), CYL = new THREE.CylinderGeometry(0.5, 0.5, 1, 10), PL = new THREE.PlaneGeometry(1, 1);
  const tex = (name, size, draw, h) => { const t = canvasTexture(size, draw, h); T[name] = { low: t, hi: t, px: t }; return name; };
  const mesh = (p, g, m, x, y, z, sx, sy, sz) => { const o = new THREE.Mesh(g, m); o.position.set(x || 0, y || 0, z || 0); o.scale.set(sx == null ? 1 : sx, sy == null ? 1 : sy, sz == null ? 1 : sz); p.add(o); return o; };
  const em = (m, r, g, b) => m.uniforms.uEmissive.value.setRGB(r, g, b);
  const sets = {}, grp = (id, fn) => { let s = sets[id]; if (!s) { s = sets[id] = { g: new THREE.Group() }; root.add(s.g); fn(s.g, s); world.setTex('px'); } s.g.visible = true; s.used = true; return s; };
  const DB = THREE.DoubleSide;
  // scarpe vere, per quando si vedono solo quelle
  function shoes(g) { const m = M('cloth', col(0.5, 0.34, 0.22), { emissive: col(0.02, 0.014, 0.01) }), so = M('white', col(0.07, 0.06, 0.05)), la = M('white', col(0.75, 0.7, 0.6)); return [0, 1].map(() => { const q = new THREE.Group(); g.add(q); mesh(q, SPH, m, 0, 0.05, 0.13, 0.118, 0.1, 0.19); mesh(q, SPH, m, 0, 0.062, 0.04, 0.11, 0.13, 0.25); mesh(q, CYL, m, 0, 0.115, -0.025, 0.112, 0.12, 0.13); box(q, so, 0, 0.011, 0.075, 0.1, 0.022, 0.25); mesh(q, CYL, so, 0, 0.011, 0.185, 0.104, 0.022, 0.09); for (let i = 0; i < 3; i++) box(q, la, 0, 0.105 - i * 0.012, 0.055 + i * 0.03, 0.055, 0.006, 0.008).rotation.x = 0.4; return q; }); }
  const mMoon = (r, g, b, k) => M('white', col(r, g, b), { emissive: col(r * k, g * k, b * k) });
  const cam = FX.cam, base = { x: 0, y: 0, z: 0, yaw: 0, pitch: 0, roll: 0, zoom: 1 };
  const setCam = (o, k) => { for (const q in base) cam[q] = lerp(base[q], o[q] == null ? base[q] : o[q], k == null ? 1 : k); };

  // ---------- attrezzi comuni ----------
  // pioggia o polvere: punti piccoli, mai nel passaggio dei contorni
  function points(n, size, color, fn) {
    const g = new THREE.BufferGeometry(), p = new Float32Array(n * 3); for (let i = 0; i < n; i++) fn(p, i); g.setAttribute('position', new THREE.BufferAttribute(p, 3));
    const m = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, uniforms: { uS: { value: size }, uC: { value: new THREE.Color(...color) }, uLong: { value: 1 } },
      vertexShader: 'uniform float uS; void main(){ vec4 mv = modelViewMatrix * vec4(position, 1.0); gl_Position = projectionMatrix * mv; gl_PointSize = clamp(uS / max(0.3, -mv.z), 1.0, 14.0); }',
      fragmentShader: 'uniform vec3 uC; uniform float uLong; void main(){ vec2 q = gl_PointCoord - 0.5; if (abs(q.x) > 0.5 / uLong || (uLong < 1.5 && dot(q, q) > 0.25)) discard; gl_FragColor = vec4(uC, 1.0); }' });
    const o = new THREE.Points(g, m); o.frustumCulled = false; o.renderOrder = 4; o.p = p; return o;
  }
  const px = (o, s) => { o.material.uniforms.uS.value = s * G.uSnap.value.x / 480; };
  // una persona intera: stessa figura del gioco, posata dove serve
  function person(v, tell) { const e = H.entry(v), x = H.pickVariant(v, e, !!tell, false), g = x.fig.group; x.quiet = true; e.shadow.visible = false; g.visible = true; g.rotation.set(0, 0, 0); return { v, e, x, g, k0: x.fig.opts.height / 1.76 }; }
  function put(p, o) { const g = p.g; if (o.motion !== undefined) H.play(p.x, o.motion, o.mo || { fade: 0.35 }); p.x.fig.lookAt(o.look || null); H.animate(p.x, p.e, o.t == null ? p.v.t : o.t); g.scale.setScalar(p.k0 * (o.s || 1)); g.position.set(o.x || 0, o.y || 0, o.z); g.rotation.set(o.rx || 0, o.yaw || 0, o.rz || 0); return p; }
  const EYE = V3(0, 1.5, 0);
  function gest(p, c, tell) { const n = H.gesture(p.v, p.e, p.x, c.st, tell || ''); return n; }
  function atDoor(p, x, back, s, c) { const g = p.g; g.scale.setScalar(p.k0 * BIG * (s || 1)); g.position.set(x, -SINK * (s || 1), -L - 0.1 - back); g.rotation.set(0, 0, 0); H.clearDoor(p.x, g, p.e, c.dt); }
  const headOf = (p) => H.proj(H.anchor(p.x, 'head'), 0.25);
  function walkIn(p, c, t, x0) {      // varca la soglia, piega a destra, esce di lato
    const e = p.e; if (e.wx == null) { e.wx = x0; e.wz = p.g.position.z; e.wy = 0; } H.play(p.x, 'walk', { fade: 0.25 }); const sp = H.speedOf(p.x, 'walk') * c01(t / 0.3);
    e.wy += ((e.wz > -L + 0.3 ? 1.05 : 0.06) - e.wy) * Math.min(1, c.dt * 3.2); e.wx += Math.sin(e.wy) * sp * c.dt; e.wz += Math.cos(e.wy) * sp * c.dt;
    p.x.fig.lookAt(null); H.animate(p.x, e, p.v.t); p.g.scale.setScalar(p.k0); p.g.position.set(e.wx, 0, e.wz); p.g.rotation.set(0, e.wy, 0); p.g.visible = e.wx < 1.15 && e.wz < -0.5;
  }
  // il mostro dello scenario, già messo in posa nel suo posto (prima dello scatto)
  function mon(c, state, o) {
    const mo = H.monsterOf(c.v, H.entry(c.v)); if (!mo) return null; const mg = o.walk ? H.walkFree(mo) : H.place(mo); mg.visible = true;
    const S = mo.m.states, s = (Array.isArray(state) ? state : [state]).find((q) => S.includes(q)) || 'idle'; mg.scale.setScalar(o.s || 1); mg.position.set(o.x || 0, o.y || 0, o.z); mg.rotation.set(0, o.yaw || 0, 0); H.showMonster(mo, s, c.v.t); return { mo, mg };
  }
  const bodies = (mo) => mo.m.rig.geo;
  // stanza di ricambio: stessa pianta, altra carta e altro pavimento, con l'apertura al posto della porta
  function shell(g, wallCol, floorMat, low) {
    const w = M('wall', wallCol), uv = (a, b) => [a, b / RHGT];
    rect(g, floorMat, 'yf', 0, -HW, HW, -0.8, L, (a, b) => [(a + HW) / 1.2, b / 1.2]); rect(g, mt.ceiling, 'yc', RHGT, -HW, HW, -0.8, L, (a, b) => [a + HW, b]);
    rect(g, w, 'xl', -HW, -0.8, L, 0, RHGT, (a, b) => [-a, b / RHGT]); rect(g, w, 'xr', HW, -0.8, L, 0, RHGT, uv);
    rect(g, w, 'z', -L, -HW, -DW / 2, 0, RHGT, uv); rect(g, w, 'z', -L, DW / 2, HW, 0, RHGT, uv); rect(g, w, 'z', -L, -DW / 2, DW / 2, DH, RHGT, uv);
    for (const s of [-1, 1]) box(g, low || mt.frame, s * (DW + 0.16) / 2 - s * 0.035, DH / 2 + 0.04, -L + 0.04, 0.09, DH + 0.08, 0.09); box(g, low || mt.frame, 0, DH + 0.05, -L + 0.05, DW + 0.22, 0.1, 0.12);
    for (const s of [-1, 1]) box(g, mt.frame, s * (HW - 0.01), 0.06, -L / 2, 0.02, 0.12, L); box(g, mt.frame, -(HW + DW / 2 + 0.08) / 2, 0.06, -L + 0.01, HW - DW / 2 - 0.08, 0.12, 0.02); box(g, mt.frame, (HW + DW / 2 + 0.08) / 2, 0.06, -L + 0.01, HW - DW / 2 - 0.08, 0.12, 0.02);
  }
  const mBlack = M('white', 0x000000, { fog: 0 });
  const mInk = M('white', 0x000000, { emissive: col(0.012, 0.011, 0.01), fog: 0 });
  // chiazza di luce sul pavimento (da una porta o una finestra)
  tex('alone', 128, (c) => { const q = c.createImageData(128, 128); for (let y = 0; y < 128; y++) for (let x = 0; x < 128; x++) { const r = Math.min(1, Math.hypot(x - 63.5, y - 63.5) / 63), i = (y * 128 + x) * 4; q.data[i] = q.data[i + 1] = q.data[i + 2] = 255; q.data[i + 3] = 255 * Math.pow(1 - r, 2.2); } c.putImageData(q, 0, 0); });      // alone morbido, senza retino
  const mPatch = M('alone', 0x000000, { transparent: true, emissive: col(1, 0.8, 0.5), fog: 0, opacity: 0.4 }); mPatch.blending = THREE.AdditiveBlending;
  const patch = new THREE.Mesh(PL, mPatch); patch.rotation.x = -Math.PI / 2; patch.renderOrder = 3; patch.visible = false; root.add(patch);
  function floorLight(r, g, b, k, w, d) { patch.visible = true; em(mPatch, r, g, b); mPatch.uniforms.uOpacity.value = k; patch.position.set(0, 0.014, -L + 0.1 + d * 0.3); patch.scale.set(w || 1.5, d || 2.2, 1); }
  // mani vere, color cera
  const mWaxy = M('white', col(0.5, 0.46, 0.4), { emissive: col(0.06, 0.058, 0.05) });
  const handMesh = (p, sx) => { const h = new THREE.Group(); mesh(h, H.handGeo(sx), mWaxy); p.add(h); return h; };
  const lanternCopy = (p) => { const q = H.lan.clone(true); q.position.set(0, 0, 0); q.rotation.set(0, 0, 0); q.visible = true; q.traverse((o) => { o.visible = true; }); const gg = new THREE.Group(); gg.add(q); const ha = mesh(gg, PL, mHaloW, 0, 0.08, 0.1, 0.6, 0.6); ha.renderOrder = 4; p.add(gg); return gg; };
  const mHaloW = M('alone', 0x000000, { transparent: true, emissive: col(1.0, 0.62, 0.25), fog: 0, opacity: 0.3 }); mHaloW.blending = THREE.AdditiveBlending;
  const mCoat = ['#3a3430', '#2c3238', '#433a30', '#30362e', '#3c2e30'].map((h) => { const m = M('cloth', new THREE.Color(h)); m.side = DB; return m; });
  const GLASS0 = { o: mt.glass.uniforms.uOpacity.value, e: mt.glass.uniforms.uEmissive.value.clone() };
  const glass = (o, r, g, b) => { mt.glass.uniforms.uOpacity.value = o; if (r != null) mt.glass.uniforms.uEmissive.value.setRGB(r, g, b); };

  // ---------- SCENARI ----------
  // f(c): c.s = secondi da quando la scena è visibile; c.ph/c.pt fase; c.rel = 0..1 quanto la camera è tornata al suo posto
  const SC = {
    fessura: {
      build(g, s) {
        const y0 = 0.25, y1 = 0.45, hw = 0.2, z = 0.0225, uv = (a, b) => [a * 1.3, b * 0.6]; s.leaf = new THREE.Group(); s.leaf.position.z = -L; g.add(s.leaf);
        rect(s.leaf, mt.endDoor, 'z', z, -DW / 2, DW / 2, 0, y0, uv); rect(s.leaf, mt.endDoor, 'z', z, -DW / 2, DW / 2, y1, 1.3, uv); rect(s.leaf, mt.endDoor, 'z', z, -DW / 2, -hw, y0, y1, uv); rect(s.leaf, mt.endDoor, 'z', z, hw, DW / 2, y0, y1, uv);
        for (const q of [-1, 1]) { box(s.leaf, mt.brass, 0, q > 0 ? y1 + 0.012 : y0 - 0.012, z + 0.008, hw * 2 + 0.07, 0.03, 0.022); box(s.leaf, mt.brass, q * (hw + 0.014), (y0 + y1) / 2, z + 0.008, 0.03, y1 - y0, 0.022); box(s.leaf, mt.black, q * hw, (y0 + y1) / 2, -0.01, 0.004, y1 - y0, 0.06); }
        box(s.leaf, mt.black, 0, y1, -0.01, hw * 2, 0.004, 0.06); box(s.leaf, mt.frame, 0, y0, -0.01, hw * 2, 0.004, 0.06); box(s.leaf, mt.frame, 0, 0.62, z + 0.006, 0.72, 0.04, 0.014); box(s.leaf, mt.frame, 0, 0.14, z + 0.006, 0.72, 0.04, 0.014);
        s.shoes = shoes(g); mergeStatic(s.leaf); s.flap = new THREE.Group(); s.flap.position.set(0, y1 - 0.004, z + 0.012); s.leaf.add(s.flap); box(s.flap, mt.brass, 0, -0.099, 0, hw * 2 - 0.004, 0.194, 0.006); box(s.flap, mt.metal, 0, -0.18, 0.006, 0.09, 0.012, 0.01);
      },
      f(c, s) {
        const open = ease((c.s - 0.9) / 0.6), down = c.rel; s.flap.rotation.x = -2.9 * open + 0.05 * Math.sin(c.t * 9) * open * (c.near ? 1 : 0.2);
        const swap = down > 0.55; s.g.visible = !swap; H.leaf.visible = swap; H.hide.bar = true;
        setCam({ x: 0.015 * Math.sin(c.t * 0.9), y: 0.54 - CAMY + 0.008 * Math.sin(c.t * 1.7), z: -L + 0.5, pitch: -0.1, roll: 0.02 * Math.sin(c.t * 0.5) }, 1 - down);
        FX.flick = 0.55; FX.lampK = swap ? 1 : 1.35; FX.l2 = V3(0.25, 1.1, -L - 1.3); FX.ambK = 0.5; H.hide.low = true;
        if (c.mimic) { const k = ease((c.s - 1.2) / 2.2); s.shoes.forEach((q) => { q.visible = false; }); if (!c.scare || c.ts < c.t0) { const r = mon(c, 'idle', { z: -L - (1.55 - 0.55 * k) + (c.out ? -0.6 * c.k : 0), x: 0.02 }); if (c.out === 'repelled' && c.k > 0.5 && r) r.mg.visible = false; } }
        else if (!c.free) { const p = person(c.v); gest(p, c); put(p, { x: -0.02, z: -L - 0.72 - (1 - ease(c.s / 2.6)) * 0.5 - (c.out ? c.k * 0.7 : 0), look: EYE }); if (c.out && c.k > 0.6) p.g.visible = false; s.shoes.forEach((q, i) => { const j = p.x.fig.jointWorld(i ? 'foot.R' : 'foot.L'); q.visible = p.g.visible; q.position.set(j.x, Math.max(0, j.y - 0.09), j.z - 0.02); q.rotation.y = i ? -0.14 : 0.14; }); } else s.shoes.forEach((q) => { q.visible = false; });
      }
    },
    armadio: {
      build(g, s) {
        shell(g, col(0.72, 0.78, 0.92), M('wood', col(0.62, 0.5, 0.42)), M('wood', col(0.85, 0.66, 0.5)));
        const mIn = M('wood', col(0.22, 0.17, 0.14)), mD = M('wood', col(1.15, 0.85, 0.62)), mP = M('wood', col(0.85, 0.62, 0.45)), dz = 0.75;
        rect(g, mIn, 'z', -L - dz, -DW / 2, DW / 2, 0, DH, (a, b) => [a, b]); rect(g, mIn, 'xl', -DW / 2, L, L + dz, 0, DH, (a, b) => [a, b]); rect(g, mIn, 'xr', DW / 2, L, L + dz, 0, DH, (a, b) => [a, b]); rect(g, mIn, 'yf', 0.02, -DW / 2, DW / 2, L, L + dz, (a, b) => [a, b]); rect(g, mIn, 'yc', DH, -DW / 2, DW / 2, L, L + dz, (a, b) => [a, b]);
        box(g, mD, 0, DH + 0.15, -L + 0.07, DW + 0.34, 0.12, 0.2); box(g, mD, 0, DH + 0.23, -L + 0.09, DW + 0.42, 0.05, 0.25);                       // cornice alta
        box(g, M('white', col(0.3, 0.26, 0.2)), -0.83, 1.55, -L + 0.015, 0.32, 0.42, 0.02); box(g, M('backdrop', col(0.35, 0.33, 0.3)), -0.83, 1.55, -L + 0.027, 0.26, 0.36, 0.006);
        box(g, mP, 0.86, 0.3, -L + 0.17, 0.34, 0.6, 0.32); box(g, mt.cream, 0.84, 0.68, -L + 0.16, 0.1, 0.16, 0.1); { const sh = mesh(g, new THREE.ConeGeometry(0.11, 0.16, 12, 1, true), M('cloth', col(0.5, 0.45, 0.36)), 0.84, 0.83, -L + 0.16); sh.material.side = DB; }
        mergeStatic(g); const rail = mesh(g, CYL, mt.metal, 0, 1.84, -L - 0.38, 0.02, DW, 0.02); rail.rotation.z = Math.PI / 2;
        s.coats = [-0.38, -0.27, 0.3, 0.4].map((x, i) => { const o = mesh(g, H.coatG, mCoat[i], x, 1.83, -L - 0.38 - (i % 2) * 0.05, 1.15, 1.25, 1.3); o.rotation.y = 1.2; return o; });
        s.dr = [-1, 1].map((q) => { const d = new THREE.Group(), w = DW / 2 - 0.004; d.position.set(q * DW / 2, 0, -L + 0.03); g.add(d); const X = -q; box(d, mD, X * w / 2, DH / 2, 0, w, DH - 0.02, 0.03); for (const y of [0.52, 1.42]) { box(d, mP, X * w / 2, y, 0.018, w - 0.13, y < 1 ? 0.72 : 0.84, 0.012); box(d, mD, X * w / 2, y, 0.026, w - 0.19, y < 1 ? 0.66 : 0.78, 0.008); } const k = mesh(d, SPH, mt.brass, X * (w - 0.045), 1.0, 0.035, 0.035, 0.035, 0.035); k.renderOrder = 0; return d; });
      },
      f(c, s) {
        H.hide.hall = H.hide.land = true; FX.flick = 0.7; FX.lampK = 0.26; FX.l2 = V3(0.1, 1.5, -2.0); FX.ambK = 1;
        setCam({ z: -0.95 * ease(c.s / 2.4), x: 0.05, y: 0.02, yaw: 0.0, pitch: 0 }, 1 - c.rel);
        const kn = c.knock * (hsh(Math.floor(c.t * 24)) - 0.5) * 0.09, sl = 0.16 + 0.9 * ease((c.s - 2.9) / 2.8), a1 = Math.max(c.door * 1.5, c.out === 'repelled' || c.out === 'lost' ? sl * (1 - ease(c.pt / 0.16)) : sl) + kn, a0 = c.door * 1.5 + kn * 0.6;
        s.dr[0].rotation.y = -a0; s.dr[1].rotation.y = a1; s.coats.forEach((o, i) => { o.rotation.z = Math.sin(c.t * 1.3 + i) * 0.03 + kn * 0.6; o.position.x = [-0.38, -0.27, 0.3, 0.4][i] * (1 + 0.15 * c01(c.door)); });
        if (c.scare && c.ts >= c.t0) return; const hid = c.out && c.out !== 'saved' && c.pt > 0.3;
        if (c.mimic) { if (!hid) mon(c, 'idle', { x: 0.1, z: -L - 0.3, yaw: -0.05 }); }
        else if (c.out === 'saved') { const p = person(c.v); if (c.pt < 0.45) put(p, { motion: null, x: 0.1, z: -L - 0.34, look: EYE }); else walkIn(p, c, c.pt - 0.45, 0.1); }
        else if (!hid) { const p = person(c.v); put(p, { motion: 'scared', mo: { fade: 0.4, loop: true }, x: 0.13, z: -L - 0.36, yaw: -0.1, look: EYE }); }
      }
    },
    coppia: {
      build() {},
      f(c) {
        const a = c.v, b = c.v.twin; FX.l2 = V3(-0.1 + Math.sin(c.t * 1.5) * 0.45, 2.3, -L - 0.35); FX.lampK = 1.15;      // la lampada delle scale dondola
        setCam({ z: -0.28, y: 0.03 }, ease(c.s / 2) * (1 - c.rel));
        if (c.scare && c.ts >= 0.24) return;
        const gone = (c.out === 'repelled' || c.out === 'lost') && c.k > 0.72; if (c.free) { if (b) { const q = person(b); if (c.pt < 0.95) { put(q, { motion: null, x: 0, z: -L - 1 }); atDoor(q, 0.2, 0.42, 0.97, c); q.g.visible = c.pt > 0.1; } else walkIn(q, c, c.pt - 0.95, 0.2); } return; }
        [a, b].forEach((v, i) => { if (!v) return; const p = person(v); v.knockN = c.v.knockN; v.knockHard = c.v.knockHard;
          if (c.mimic) { if (!c.out) gest(p, { st: c.st }); else H.play(p.x, null, { fade: 0.2 }); } else H.play(p.x, i ? 'shiver' : 'scared', { fade: 0.4, loop: true });
          p.x.fig.lookAt(c.mimic ? EYE : i ? V3(-0.25, 1.35, -L - 0.5) : EYE); H.animate(p.x, p.e, a.t); atDoor(p, (i ? 1 : -1) * (c.mimic ? 0.2 : 0.165), (c.mimic ? 0.5 : 0.36 + i * 0.1), 0.95, c); p.g.rotation.y = c.mimic ? 0 : (i ? -0.35 : 0.2); p.g.visible = !gone; c.head = headOf(p); });
      }
    },
    ritorno: {
      build() {},
      f(c) {
        const b = c.v.twin; FX.lampK = 1.05; setCam({ x: 0.0, z: -0.1, yaw: 0.02 }, 1 - c.rel); if (!b) return;
        // fuori
        if (!c.free && !(c.scare && c.ts >= 0.24 && c.mimic)) { const p = person(c.v, c.mimic); if (!c.out && !c.scare) gest(p, c, c.mimic ? c.v.tell : ''); else H.play(p.x, null, { fade: 0.2 }); p.x.fig.lookAt(EYE); H.animate(p.x, p.e, c.v.t); atDoor(p, 0.15, 0.3, 0.98, c); p.g.visible = !(c.out && c.k > 0.72); c.head = headOf(p); }
        // dentro, accanto a te: la stessa persona
        const q = person(b, b.mimic), un = b.mimic && (c.out === 'saved' ? c.pt > 0.55 : c.scare && c.ts >= Math.max(0.3, c.t0 - 0.35)), xs = -0.47;
        if (!un) { const k = ease((c.s - 0.9) / 1.9); put(q, { motion: k < 0.97 ? 'walkOld' : b.mimic ? null : 'scared', mo: { fade: 0.3, loop: true }, x: lerp(-1.35, xs, k), z: -2.0, yaw: lerp(1.5, 0.42, c01(k * 1.4 - 0.4)), look: k > 0.8 ? (b.mimic || Math.sin(c.t * 1.1) > 0 ? EYE : V3(0.3, 1.5, -L - 0.4)) : null }); if (!c.out && b.mimic) c.head = headOf(q); }
        else { q.g.visible = false; if (c.out === 'saved') { const s2 = c.pt - 0.55, r = mon(c, s2 < 0.5 ? 'reveal' : 'run', { walk: true, x: xs - Math.max(0, s2 - 0.5) * 2.4, z: -2.0, yaw: s2 < 0.5 ? 0.3 : -1.5 }); if (r && r.mg.position.x < -2.2) r.mg.visible = false; } }
      }
    },
    spioncino: {
      build(g, s) {
        tex('iride', 256, (c) => { irisTex(c, '#8d9a86', '#2c382e'); }, 128); s.eye = mesh(g, SPH, M('iride', col(0.25, 0.24, 0.22), { emissive: col(0.5, 0.48, 0.43), fog: 0 }), 0, CAMY, -L - 0.62, 0.9, 0.9, 0.9); s.eye.visible = false;
      },
      f(c, s) {
        const close = c.out || c.scare ? c01(c.pt / 0.24) : 0, inside = !(c.out || c.scare) || c.pt < 0.24; s.eye.visible = false;
        if (inside) {
          H.hide.hall = true; H.hide.lan = true; FX.lens = 1; FX.iris = 0.985 * (1 - close) * ease((c.s + 0.1) / 0.5); FX.zoom = 1; setCam({ x: 0.06 * Math.sin(c.t * 0.7), y: 0.02, z: -L - 0.06, yaw: 0.03 * Math.sin(c.t * 0.43), pitch: 0.37, zoom: 0.46 });
          FX.flick = 0.12; FX.lampK = 1.1; FX.l2 = V3(-0.1, 2.2, -L - 0.75); FX.ambK = 1.1; H.hide.low = true;
          const blink = c.near && hsh(Math.floor(c.t * 3)) > 0.93; if (blink) FX.lampK = 0.5;
        } else H.leaf.visible = true;
        if (c.scare) { if (c.ts < 0.24) { s.eye.visible = true; s.eye.rotation.y = Math.sin(c.ts * 30) * 0.1; } if (c.ts < c.t0) return; return; }
        if (c.free || !inside) return;
        const p = person(c.v); gest(p, c); const step = ease((c.s - 0.4) / 2.2); put(p, { x: 0.24, z: -L - 1.0 - (1 - step) * 0.45, yaw: -0.12, look: EYE }); H.clearDoor(p.x, p.g, p.e, c.dt); c.head = [240, 300, 120].map((q) => q * G.uSnap.value.x / 480);
        if (c.mimic) {        // il visitatore è una persona normale: è quello che ha dietro
          const id = c.v.look.monster, u = c01((c.s - 2.2) / 6), wall = id === 'parete', ceil = id === 'soffitto';
          mon(c, 'idle', { x: ceil ? -0.18 : -0.42, z: -L - 1.35 + u * 0.3, yaw: ceil ? 0.1 : 0.25, y: 0 });
        }
      }
    },
    acqua: {
      build(g, s) {
        s.geo = new THREE.PlaneGeometry(3, 2.2, 18, 14); s.surf = mesh(g, s.geo, M('ceiling', col(0.1, 0.16, 0.15), { emissive: col(0.05, 0.1, 0.092) }), 0, 1.5, -L - 1.16); s.surf.rotation.x = -Math.PI / 2;
        s.murk = mesh(g, PL, M('frost', col(0.05, 0.12, 0.1), { transparent: true, opacity: 0.62, emissive: col(0.035, 0.085, 0.07) }), 0, 0.75, -L - 0.08, 1.2, 1.5, 1); s.murk.renderOrder = 4;
        s.deep = mesh(g, PL, M('white', col(0.03, 0.06, 0.055), { emissive: col(0.012, 0.035, 0.03) }), 0, 0.75, -L - 1.3, 3, 1.5, 1);
        s.line = mesh(g, PL, M('white', 0x000000, { emissive: col(0.35, 0.5, 0.45), fog: 0, transparent: true, opacity: 0.6 }), 0, 1.5, -L - 0.07, 1.2, 0.007, 1); s.line.renderOrder = 4;
        s.pool = mesh(g, new THREE.CircleGeometry(0.5, 28), M('white', col(0.05, 0.07, 0.07), { transparent: true, opacity: 0.72, emissive: col(0.012, 0.028, 0.026) }), 0, 0.03, -L + 0.3); s.pool.rotation.x = -Math.PI / 2; s.pool.renderOrder = 3;
        s.fl = mesh(g, new THREE.PlaneGeometry(2.3, 2.5, 14, 12), M('ceiling', col(0.1, 0.17, 0.16), { transparent: true, opacity: 0.86, emissive: col(0.03, 0.06, 0.055) }), 0, -1, -L + 1.3); s.fl.rotation.x = -Math.PI / 2; s.fl.renderOrder = 3;
        s.bub = points(36, 9, [0.25, 0.4, 0.36], (p, i) => { p[i * 3] = (hsh(i) - 0.5) * 0.7; p[i * 3 + 1] = 1 + hsh(i + 9) * 0.5; p[i * 3 + 2] = -L - 0.12 - hsh(i + 3) * 0.3; }); g.add(s.bub);
      },
      f(c, s) {
        const t = c.t, fl = c.door > 0.03 || (c.scare && c.ts > 0.2) ? (s.ft = (s.ft || 0) + c.dt) : (s.ft = 0), lv = lerp(1.5, 0.12, ease(fl / 0.9)) + Math.sin(t * 0.8) * 0.018;
        const wave = (o, k) => { const a = o.geometry.attributes.position; for (let i = 0; i < a.count; i++) a.setZ(i, k * (Math.sin(a.getX(i) * 5 + t * 1.9) + Math.sin(a.getY(i) * 7 - t * 2.3 + a.getX(i) * 2))); a.needsUpdate = true; };
        s.surf.position.y = lv; wave(s.surf, 0.012 + 0.03 * c01(fl * 2) * Math.exp(-fl)); s.murk.visible = s.line.visible = s.deep.visible = fl < 0.25; s.murk.scale.y = lv; s.murk.position.y = lv / 2; s.line.position.y = lv; s.line.scale.y = 0.007 + 0.003 * Math.sin(t * 3);
        const seep = ease(c.s / 7); s.pool.visible = !fl; s.pool.scale.set(0.3 + seep * 1.5, 0.2 + seep * 1.1, 1); s.pool.material.uniforms.uOpacity.value = 0.72;
        s.fl.visible = fl > 0; s.fl.position.y = -0.1 + 0.34 * Math.sin(Math.min(1, fl / 2.4) * Math.PI * 0.8); wave(s.fl, 0.016);
        px(s.bub, 9); s.bub.visible = !c.mimic && fl < 0.1; { const p = s.bub.p; for (let i = 0; i < 36; i++) { p[i * 3 + 1] += c.dt * (0.25 + hsh(i) * 0.3); if (p[i * 3 + 1] > lv - 0.02) { p[i * 3 + 1] = 0.98; } } s.bub.geometry.attributes.position.needsUpdate = true; }
        glass(0.55, 0.05, 0.085, 0.08); FX.lampK = 0.95; FX.ambTint = [0.75, 1.12, 1.15]; FX.flick = 0.8; H.hide.noLow = true;
        setCam({ roll: 0.018 * Math.sin(t * 0.7), y: 0.012 * Math.sin(t * 1.1), z: -0.35 }, ease(c.s / 2) * (1 - c.rel));
        if (c.free || (c.scare && c.ts >= Math.max(0.24, c.t0 * 0.5))) return;
        const p = person(c.v), up = ease((c.s - 0.6) / 1.6), sink = c.out && c.out !== 'saved' ? ease(c.k * 1.4) * 0.9 : 0;
        if (c.mimic) { H.play(p.x, null, { fade: 0.3 }); p.x.fig.lookAt(EYE); H.animate(p.x, p.e, 0.4); }        // sotto, immobile, senza una bolla
        else { H.play(p.x, 'wave', { fade: 0.3, loop: true }); p.x.fig.lookAt(EYE); H.animate(p.x, p.e, c.v.t); }
        const hy = H.anchorLocalHead(p.x) * p.k0, want = c.mimic ? 1.19 + 0.012 * Math.sin(t * 0.8) : 1.72 + 0.03 * Math.sin(t * 1.7); p.g.scale.setScalar(p.k0 * 1.02); p.g.position.set(c.mimic ? 0.03 : 0.02 + Math.sin(t * 0.9) * 0.03, want - hy - (1 - up) * (c.mimic ? 0.35 : 0.7) - sink, -L - 0.42); p.g.rotation.set(c.mimic ? -0.12 : 0.05 * Math.sin(t * 1.3), 0, c.mimic ? 0 : 0.05 * Math.sin(t * 1.1)); H.clearDoor(p.x, p.g, p.e, c.dt); c.head = headOf(p);
      }
    },
    campo: {
      build(g, s) {
        tex('cielo', 256, (c) => { const k = c.createLinearGradient(0, 0, 0, 256); k.addColorStop(0, '#0c121c'); k.addColorStop(0.62, '#2a3a48'); k.addColorStop(0.8, '#50646a'); c.fillStyle = k; c.fillRect(0, 0, 256, 256);
          for (let i = 0; i < 90; i++) { c.fillStyle = `rgba(220,230,240,${0.2 + hsh(i) * 0.6})`; c.fillRect(Math.floor(hsh(i + 1) * 256), Math.floor(hsh(i + 2) * 150), 1, 1); }
          const m = c.createRadialGradient(150, 86, 6, 150, 86, 46); m.addColorStop(0, 'rgba(215,225,215,0.5)'); m.addColorStop(1, 'rgba(215,225,215,0)'); c.fillStyle = m; c.fillRect(100, 36, 100, 100); c.fillStyle = '#e6e6d2'; c.beginPath(); c.arc(150, 86, 10, 0, 7); c.fill(); c.fillStyle = 'rgba(120,125,110,0.35)'; c.fillRect(146, 82, 4, 3); c.fillRect(152, 88, 3, 4);
          c.fillStyle = '#10171a'; for (let x = 0; x < 256; x++) { const h = 10 + 7 * hsh(Math.floor(x / 5)) + 5 * hsh(x) + 5 * Math.sin(x * 0.05); c.fillRect(x, 205 - h, 1, 60); } });
        s.sky = mesh(g, PL, M('cielo', 0x000000, { emissive: col(0.95, 1, 1.05), fog: 0 }), 0, 4.9, -36, 30, 26);
        const mG = M('carpet', col(0, 0, 0)), gr = M('ceiling', col(0.1, 0.13, 0.09), { emissive: col(0.05, 0.072, 0.06), fog: 0.3 }); mG.dispose(); rect(g, gr, 'yf', -0.03, -14, 14, L + 0.03, 35, (a, b) => [a * 0.7, b * 0.7]);
        s.mB = M('white', col(0.1, 0.14, 0.08), { emissive: col(0.055, 0.08, 0.062), fog: 0.3 }); s.mB.side = DB; s.bl = [0, 1, 2].map((q) => { const P = [], N = []; for (let i = 0; i < 620; i++) { const u = hsh(i * 1.7 + q * 99), z = -L - 0.35 - Math.pow(u, 1.5) * 15, x = (hsh(i * 2.3 + q * 7) - 0.5) * (1.6 + -z * 0.9), h = 0.22 + hsh(i + q) * 0.42, a = hsh(i * 3.1) * 3, w = 0.011 + 0.002 * -z, lx = (hsh(i * 5.3) - 0.5) * 0.25; P.push(x - Math.cos(a) * w, -0.03, z - Math.sin(a) * w, x + Math.cos(a) * w, -0.03, z + Math.sin(a) * w, x + lx, h, z); N.push(0, 1, 0, 0, 1, 0, 0, 1, 0); }
          const ge = new THREE.BufferGeometry(); ge.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); ge.setAttribute('normal', new THREE.Float32BufferAttribute(N, 3)); ge.setAttribute('uv', new THREE.Float32BufferAttribute(new Float32Array(P.length / 3 * 2), 2)); return mesh(g, ge, s.mB); });
        for (let i = 0; i < 7; i++) { const z = -7 - i * 2.2; box(g, mInk, -1.5 - i * 0.55, 0.5, z, 0.07, 1.1, 0.07).rotation.z = (hsh(i) - 0.5) * 0.2; }     // vecchia staccionata
        s.lamp = lanternCopy(g);
      },
      f(c, s) {
        H.hide.land = true; cam.far = 60; FX.fog = 0.028; glass(0.1, 0.02, 0.03, 0.035); FX.flick = 0.62; FX.l2 = V3(1.5, 5, -5); FX.l2col = [0.6, 0.8, 1]; FX.lampK = 1.2; FX.ambTint = [0.85, 1, 1.15]; s.bl.forEach((b, i) => { b.position.x = Math.sin(c.t * (0.9 + i * 0.3) + i) * 0.04; b.scale.y = 1 + 0.06 * Math.sin(c.t * 1.3 + i * 2); });
        setCam({ z: -1.12 * ease(c.s / 2.2), y: -0.0, pitch: 0 }, 1 - c.rel); s.lamp.visible = false; let cloud = 1;
        if (!c.mimic) {
          if (c.free) { s.lamp.visible = false; return; } const p = person(c.v), e = p.e, goal = -L - 0.75; if (e.fz == null) e.fz = -15.5; const g1 = e.fz < goal - 0.05 && !c.out; if (g1) e.fz = Math.min(goal, e.fz + 2.15 * c.dt); if (c.out && c.out !== 'saved') e.fz -= 1.2 * c.dt * c01(c.pt);
          put(p, { motion: g1 || c.out ? 'walkHurry' : null, mo: { fade: 0.3, loop: true, speed: 1.25 }, x: 0.05 - (e.fz + L) * 0.03, z: e.fz, yaw: c.out ? 3.0 : 0, look: c.out ? null : EYE });
          s.lamp.visible = true; { const h = H.anchor(p.x, 'hand'); s.lamp.position.set(h.x + 0.02, h.y - 0.3, h.z + 0.05); } s.lamp.rotation.z = Math.sin(c.t * 5) * 0.08; FX.l2 = V3(p.g.position.x + 0.45, 1.0, e.fz + 0.6); FX.l2col = [1.5, 1, 0.55]; FX.lampK = 0.42; c.head = headOf(p);
        } else {                // la luna va dietro le nuvole; quando torna, è più vicino. Non lo si vede mai camminare
          const P = 1.3, n = Math.floor(c.s / P), u = c.s / P - n, D = [12, 9, 6.6, 4.8, 3.5, 2.5, 1.75, 1.3, 1.05], d = D[Math.min(D.length - 1, n)]; cloud = n < 1 ? 1 : u < 0.1 ? u / 0.1 : u > 0.82 ? (1 - u) / 0.18 : 1; cloud = 0.06 + 0.94 * c01(cloud);
          if (!(c.scare && c.ts >= c.t0)) { const r = mon(c, 'idle', { x: 0.12 * Math.sin(n * 2.1), z: -L - d, yaw: 0.1 * Math.sin(n) }); if (r && c.out && c.k > 0.35) r.mg.visible = false; if (r) c.head = H.proj(V3(r.mg.position.x, Math.min(2, r.mo.m.height) * 0.88, r.mg.position.z), 0.3); } else cloud = 0.5;
        }
        em(s.sky.material, 0.95 * cloud, cloud, 1.05 * cloud); em(s.mB, 0.055 * cloud, 0.08 * cloud, 0.062 * cloud); if (c.mimic) FX.lampK *= cloud;
      }
    },
    copia: {
      build(g, s) {
        s.c = [1, 2, 3].map((n) => { const q = H.hallStatic(n === 3); q.position.z = -3.4 * n; g.add(q); return q; }); s.lamp = lanternCopy(g);
      },
      f(c, s) {
        H.hide.land = true; cam.far = 24; FX.fog = 0.07; c.wantDoor = c.out === 'repelled' || c.out === 'lost' ? 0 : 1; H.chain.visible = false;
        setCam({ z: -0.5, x: Math.sin(c.t * 0.5) * 0.06 }, ease(c.s / 2) * (1 - c.rel)); s.lamp.visible = false; FX.flick = 0.85; const cold = c.mimic;
        if (!cold) {          // sei tu, di spalle, con la tua lanterna, che bussi alla tua porta
          const p = person(c.v), e = p.e; if (e.cz == null) { e.cz = -4.9; e.cy = Math.PI; }
          if (c.out === 'saved') { const k = c.pt - 0.5; e.cy += ((k > 0 ? 0 : Math.PI) - e.cy) * Math.min(1, c.dt * 4); H.play(p.x, k > 0.6 ? 'walkHurry' : null, { fade: 0.25 }); if (k > 0.7) e.cz += H.speedOf(p.x, 'walkHurry') * c.dt * c01((k - 0.7) / 0.3); } else if (!c.out) gest(p, { st: c.st });
          p.x.fig.lookAt(c.out === 'saved' ? EYE : null); H.animate(p.x, e, c.v.t); p.g.scale.setScalar(p.k0); p.g.position.set(-0.08, 0, e.cz); p.g.rotation.set(0, e.cy, 0);
          s.lamp.visible = true; const sd = Math.cos(e.cy) * -1; s.lamp.position.set(-0.08 + 0.33, 0.74 + 0.01 * Math.sin(c.t * 2), e.cz - 0.12 * sd); s.lamp.rotation.z = Math.sin(c.t * 1.7) * 0.05; FX.l2 = V3(0.28, 1.3, e.cz + 0.15); FX.l2col = [1.5, 1, 0.55]; FX.lampK = 1.9; c.head = headOf(p);
        } else {              // uguale a te, ma guarda da questa parte. E non ha la lanterna
          const P = 1.5, n = Math.floor(Math.max(0, c.s - 1.6) / P), u = Math.max(0, c.s - 1.6) / P - n, d = [5.6, 5.15, 4.7, 4.3, 3.95, 3.65, 3.45][Math.min(6, n)], dark = n > 0 && u < 0.12 ? 0.1 : 1; FX.l2 = V3(0.3, 2.2, -d - 0.5); FX.l2col = [0.5, 0.85, 0.8]; FX.lampK = 1.7 * dark;
          if (!(c.scare && c.ts >= c.t0)) { const r = mon(c, 'idle', { x: -0.05, z: -d }); if (r) { r.mg.visible = !(c.out && c.door < 0.05); c.head = H.proj(V3(-0.05, 1.6, -d), 0.25); } }
        }
        s.c.forEach((q, i) => { if (q.userData.min) { q.userData.min.rotation.z = cold ? c.t * (2 + i) : -c.t * 0.1; q.userData.hour.rotation.z = cold ? c.t * 0.3 : -1; } });
      }
    },
    controluce: {
      build(g, s) {
        s.mL = M('fogdot', 0x000000, { emissive: col(2.1, 2.2, 2.0), fog: 0 }); tex('bianco', 32, (c) => { const k = c.createRadialGradient(16, 16, 2, 16, 16, 22); k.addColorStop(0, '#ffffff'); k.addColorStop(0.45, '#b9c2ae'); k.addColorStop(1, '#3c463e'); c.fillStyle = k; c.fillRect(0, 0, 32, 32); });
        s.mW = M('bianco', 0x000000, { emissive: col(1, 1, 1), fog: 0 }); s.back = mesh(g, PL, s.mW, 0, 1.3, -L - 0.9, 3, 3.2, 1);
        s.sh = mesh(g, PL, mBlack, 0, 0, -L - 0.12); s.sh.frustumCulled = false; s.mo = mesh(g, PL, mBlack, 0, 0, -L - 0.13); s.mo.frustumCulled = false;
        s.slit = mesh(g, PL, s.mW, 0, 0.012, -L + 0.012, DW, 0.014, 1); s.dust = points(60, 3, [0.3, 0.32, 0.28], (p, i) => { p[i * 3] = (hsh(i) - 0.5) * 1.2; p[i * 3 + 1] = 0.3 + hsh(i + 5) * 1.7; p[i * 3 + 2] = -L + 0.2 + hsh(i + 8) * 1.3; }); g.add(s.dust);
      },
      f(c, s) {
        H.hide.land = true; FX.flick = c.scare && c.ts >= c.t0 ? 0.75 : 0.16; FX.ambK = 0.42; FX.l2 = V3(0, 1.4, -L + 0.35); FX.l2col = [0.75, 0.85, 0.78]; glass(0.28, 0.12, 0.13, 0.12);
        const P = 1.9, u = ((c.s - 2.2) / P) % 1, dip = c.s > 2.2 && u > 0 && u < 0.22 && !c.out, lvl = c.scare && c.ts > c.t0 - 0.1 ? 0.25 : dip ? 0.6 : 1; em(s.mW, 0.74 * lvl, 0.8 * lvl, 0.6 * lvl); FX.lampK = 1.6 * lvl;
        floorLight(0.5, 0.56, 0.5, 0.4 * lvl, 1.3, 2.4); px(s.dust, 3); s.dust.position.y = Math.sin(c.t * 0.3) * 0.1; s.dust.position.x = Math.sin(c.t * 0.21) * 0.1; setCam({ z: -0.4 }, ease(c.s / 3) * (1 - c.rel)); s.slit.visible = c.door < 0.03; s.sh.visible = s.mo.visible = false;
        s.back.position.z = -L - 0.9 - c01(c.door) * 1.2;
        if (c.free || (c.scare && c.ts >= Math.max(0.24, c.t0))) return; const away = c.out ? ease(c.k * 1.2) : 0, p = person(c.v); gest(p, c); p.x.fig.lookAt(EYE); H.animate(p.x, p.e, c.v.t); p.g.visible = false; const arr = ease(c.s / 2.4), sz = p.k0 * (1.12 + (1 - arr) * 0.5) * (1 + 0.04 * Math.sin(c.t * 0.9)), xo = 0.03 * Math.sin(c.t * 0.9) + (1 - arr) * 0.5;
        s.sh.geometry = p.x.fig.parts.mesh.geometry; s.sh.visible = away < 0.95; s.sh.scale.set(sz * (1 - away * 0.3), sz * (1 - away * 0.3), 0.01); s.sh.position.set(xo, -0.16 * sz, -L - 0.12); c.head = H.proj(V3(xo, 1.5, -L), 0.3);
        const show = c.mimic && (dip || c.scare || (c.out && c.k < 0.3)); if (show) { const mo = H.monsterOf(c.v, p.e); if (mo) { H.place(mo); H.showMonster(mo, 'idle', c.v.t); mo.m.group.visible = false; s.mo.geometry = bodies(mo); s.mo.visible = true; const ms = mo.m.height < 1.3 ? 1.45 : 1.15; s.mo.scale.set(ms, ms, 0.01); s.mo.position.set(0, mo.m.height < 1.3 ? 0.35 : -0.15, -L - 0.11); s.sh.visible = false; } }
        else if (c.mimic && !c.scare && H.monsterOf(c.v, p.e)) { const mo = H.monsterOf(c.v, p.e); mo.m.group.visible = false; }
      }
    },
    finestra: {
      build(g, s) {
        shell(g, col(0.9, 0.72, 0.62), M('wood', col(0.7, 0.55, 0.42)), M('white', col(0.5, 0.48, 0.42)));
        tex('citta', 256, (c) => { const k = c.createLinearGradient(0, 0, 0, 256); k.addColorStop(0, '#0a0e16'); k.addColorStop(0.7, '#26323c'); c.fillStyle = k; c.fillRect(0, 0, 256, 256); for (let l = 0; l < 3; l++) for (let i = 0; i < 15; i++) { const w = 14 + hsh(i + l * 31) * 22, x = (i * 19 + l * 7) % 256, h = 50 + l * -6 + hsh(i * 3 + l) * 90 - l * 22, y = 256 - h - (2 - l) * 18; c.fillStyle = ['#161d26', '#10161d', '#0a0e13'][l]; c.fillRect(x, y, w, 256); for (let yy = y + 5; yy < 250; yy += 7) for (let xx = x + 3; xx < x + w - 3; xx += 5) if (hsh(xx * 7.1 + yy * 3.3 + l) > 0.84) { c.fillStyle = hsh(xx + yy) > 0.5 ? '#d8a04a' : '#9ab0a8'; c.fillRect(xx, yy, 2, 3); } } });
        mesh(g, PL, M('citta', 0x000000, { emissive: col(0.95, 1, 1.05), fog: 0 }), 0, 0.6, -12, 14, 14); const mR = M('white', col(0.12, 0.13, 0.13), { emissive: col(0.02, 0.022, 0.025) });
        rect(g, M('ceiling', col(0.3, 0.32, 0.32), { emissive: col(0.03, 0.035, 0.04) }), 'yf', -0.02, -1.6, 1.6, L, L + 1.15, (a, b) => [a, b]); for (let i = 0; i < 17; i++) box(g, mR, -0.96 + i * 0.12, 0.5, -L - 1.1, 0.016, 1.0, 0.016); box(g, mR, 0, 1.02, -L - 1.1, 2.1, 0.04, 0.04); for (const q of [-1, 1]) box(g, mR, 0.35 + q * 0.17, 1.6, -L - 1.05, 0.025, 3.4, 0.025); for (let i = 0; i < 11; i++) box(g, mR, 0.35, 0.1 + i * 0.3, -L - 1.05, 0.34, 0.02, 0.02);
        box(g, M('wood', col(0.8, 0.6, 0.45)), 0, 2.24, -L + 0.14, 1.75, 0.045, 0.045);
        { const r = mesh(g, CYL, mt.radiator, -0.9, 0.35, -L + 0.12, 0.3, 0.7, 0.16); r.material = mt.pot; for (let i = 0; i < 9; i++) { const a = i * 0.7, o = mesh(g, new THREE.ConeGeometry(0.03, 0.5, 4), mt.leaf, -0.9 + Math.cos(a) * 0.1, 0.92, -L + 0.14 + Math.sin(a) * 0.06); o.rotation.z = -Math.cos(a) * 0.5; o.rotation.x = Math.sin(a) * 0.4; } } mergeStatic(g);
        s.w = [-1, 1].map((q) => { const d = new THREE.Group(), w = DW / 2, X = -q, mF = mt.cream; d.position.set(q * DW / 2, 0, -L + 0.0); g.add(d); for (const x of [0.03, w - 0.025]) box(d, mF, X * x, DH / 2, 0, 0.05, DH, 0.04); for (const [y, h] of [[0.16, 0.32], [1.06, 0.035], [DH - 0.03, 0.06]]) box(d, mF, X * w / 2, y, 0, w, h, 0.036); const gl = mesh(d, PL, M('frost', col(0.2, 0.24, 0.26), { transparent: true, opacity: 0.16, emissive: col(0.02, 0.03, 0.035) }), X * w / 2, DH / 2 + 0.1, 0, w, DH - 0.3, 1); gl.renderOrder = 5; if (q > 0) box(d, mt.brass, X * (w - 0.03), 1.02, 0.03, 0.02, 0.12, 0.03); return d; });
        const mC = M('cloth', col(0.46, 0.3, 0.27)); mC.side = DB; s.cur = [-1, 1].map((q) => { const ge = new THREE.PlaneGeometry(0.42, 2.14, 14, 10); const o = mesh(g, ge, mC, q * 0.6, 1.16, -L + 0.16); o.userData.q = q; o.userData.b = ge.attributes.position.array.slice(); return o; });
        s.rain = points(260, 16, [0.16, 0.19, 0.22], (p, i) => { p[i * 3] = (hsh(i) - 0.5) * 2.4; p[i * 3 + 1] = hsh(i + 7) * 3; p[i * 3 + 2] = -L - 0.15 - hsh(i + 3) * 2.6; }); s.rain.material.uniforms.uLong.value = 9; g.add(s.rain);
      },
      f(c, s) {
        H.hide.hall = H.hide.land = true; cam.far = 24; FX.fog = 0.05; FX.flick = 0.75; FX.l2 = V3(0.2, 2.6, -L - 0.7); FX.l2col = [0.6, 0.78, 0.95]; FX.lampK = 1.25;
        setCam({ z: -0.5 * ease(c.s / 2.5), y: 0.02 }, 1 - c.rel); px(s.rain, 16); { const p = s.rain.p; for (let i = 0; i < 260; i++) { p[i * 3 + 1] -= c.dt * 6.5; p[i * 3] += c.dt * 0.5; if (p[i * 3 + 1] < 0) { p[i * 3 + 1] += 3; p[i * 3] = (hsh(i + Math.floor(c.t)) - 0.5) * 2.4; } } s.rain.geometry.attributes.position.needsUpdate = true; }
        const kn = c.knock * (hsh(Math.floor(c.t * 24)) - 0.5) * 0.05; s.w[0].rotation.y = -c.door * 1.25 + kn; s.w[1].rotation.y = c.door * 1.25 + kn;
        for (const o of s.cur) { const a = o.geometry.attributes.position.array, b = o.userData.b, w = 0.25 + c01(c.door) * 1.6; for (let i = 0; i < a.length; i += 3) { const d = 0.5 - b[i + 1] / 2.14; a[i] = b[i]; a[i + 2] = Math.sin(b[i] * 44) * 0.022 + d * d * 0.11 * w * (1 + Math.sin(c.t * 1.6 + o.userData.q + b[i] * 3)); } o.geometry.attributes.position.needsUpdate = true; o.geometry.computeVertexNormals(); }
        if (c.scare && c.ts >= 0.24) return; const p = person(c.v), gone = c.out && c.out !== 'saved' && c.pt > 1.2 && c.k > 0.55;
        if (c.out === 'saved') { if (c.pt < 0.5) put(p, { motion: null, x: 0.02, z: -L - 0.5, look: EYE }); else walkIn(p, c, c.pt - 0.5, 0.02); }
        else if (c.mimic) {     // viene giù dal tetto a testa in giù, e resta lì a guardare
          const d = ease((c.s - 0.8) / 2.2), hh = H.anchorLocalHead(p.x) * p.k0; H.play(p.x, null, { fade: 0.2 }); p.x.fig.lookAt(null); H.animate(p.x, p.e, c.v.t * 0.3); p.g.scale.setScalar(p.k0); p.g.rotation.set(0, 0, Math.PI + 0.05 * Math.sin(c.t * 0.9)); p.g.position.set(-0.235 + 0.03 * Math.sin(c.t * 0.9), 1.5 + hh + (1 - d) * 1.3 + (c.out ? ease(c.k * 2) * 1.8 : 0), -L - 0.42); }
        else { if (!c.out) gest(p, c); put(p, { x: -0.235, z: -L - 0.56 - (1 - ease(c.s / 2)) * 0.3, look: EYE, motion: c.out ? 'scared' : undefined }); H.clearDoor(p.x, p.g, p.e, c.dt); }
        p.g.visible = p.g.visible && !gone; c.head = headOf(p);
      }
    }
  };
  function irisTex(c, a, b) { const W = c.canvas.width, h = c.canvas.height, X = W * 0.25, Y = h * 0.5; c.fillStyle = '#cfc8b4'; c.fillRect(0, 0, W, h); for (let i = 0; i < 46; i++) { const an = hsh(i) * 6.28; let x = X + Math.cos(an) * 52, y = Y + Math.sin(an) * 52; c.strokeStyle = `rgba(122,62,48,${0.12 + 0.3 * hsh(i + 3)})`; c.beginPath(); c.moveTo(x, y); for (let k = 0; k < 4; k++) { x -= Math.cos(an) * 7 + (hsh(i * k) - 0.5) * 6; y -= Math.sin(an) * 7 + (hsh(i + k * 3) - 0.5) * 6; c.lineTo(x, y); } c.stroke(); }
    const R = 23; c.fillStyle = b; c.beginPath(); c.arc(X, Y, R + 1.5, 0, 7); c.fill(); c.fillStyle = a; c.beginPath(); c.arc(X, Y, R - 1, 0, 7); c.fill(); for (let i = 0; i < 60; i++) { const q = i / 60 * 6.28; c.strokeStyle = hsh(i) > 0.5 ? b : '#c0b890'; c.globalAlpha = 0.55; c.beginPath(); c.moveTo(X + Math.cos(q) * 9, Y + Math.sin(q) * 9); c.lineTo(X + Math.cos(q) * (R - 2 - hsh(i) * 6), Y + Math.sin(q) * (R - 2 - hsh(i) * 6)); c.stroke(); } c.globalAlpha = 1; c.fillStyle = '#050504'; c.beginPath(); c.arc(X, Y, 9, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,0.8)'; c.fillRect(X - 9, Y - 10, 4, 4); }

  // ---------- EVENTI RARI ---------- f(s, t, k, c): t = secondi, k = 0..1, c = { dt, st, pressed (secondi dal tocco o -1), v }
  const env = (t, a, b, fi, fo) => c01((t - a) / (fi || 0.5)) * (1 - c01((t - b) / (fo || 0.5)));
  const RR = {
    biglia: {
      build(g, s) { s.b = mesh(g, SPH, M('white', col(0.12, 0.3, 0.28), { emissive: col(0.05, 0.13, 0.12) }), 0, 0.055, 0, 0.11, 0.11, 0.11); s.i = mesh(s.b, SPH, M('white', col(0.9, 0.5, 0.15), { emissive: col(0.4, 0.2, 0.05) }), 0, 0, 0.16, 0.5, 0.95, 0.75); s.h = mesh(s.b, SPH, M('white', 0x000000, { emissive: col(1.4, 1.4, 1.3) }), -0.2, 0.3, 0.3, 0.14, 0.14, 0.14); },
      f(s, t) { setCam({ pitch: -0.27, z: -0.1 }, env(t, 0, 5.4, 0.7, 0.7)); const z = t < 2.6 ? lerp(-L + 0.02, -1.5, ease(t / 2.6)) : t < 3.9 ? -1.5 + 0.0 : lerp(-1.5, -L - 0.12, Math.pow(c01((t - 3.9) / 1.6), 1.6)), x = 0.1 * Math.sin((z + L) * 2.4); s.b.position.set(x, 0.07 + (t < 0.6 ? Math.abs(Math.sin(t * 14)) * 0.05 * (1 - t / 0.6) : 0), z); s.b.rotation.x = (z + L) / 0.055; s.b.visible = z > -L + 0.03 || t < 1; s.h.visible = true; }
    },
    sedia: {
      build(g, s) { const w = M('wood', col(0.85, 0.62, 0.45)), q = s.q = new THREE.Group(); g.add(q); box(q, w, 0, 0.44, 0, 0.4, 0.035, 0.38); for (const x of [-0.17, 0.17]) for (const z of [-0.16, 0.16]) box(q, w, x, 0.22, z, 0.035, 0.44, 0.035); for (const x of [-0.17, 0.17]) box(q, w, x, 0.68, -0.17, 0.035, 0.5, 0.03); for (const y of [0.62, 0.75, 0.89]) box(q, w, 0, y, -0.17, 0.34, 0.055, 0.02); mergeStatic(q); },
      f(s, t) { const j = (a) => ease((t - a) / 0.75); const k = (j(0.5) + j(1.9) + j(3.3)) / 3, sit = t > 5.1 ? Math.exp(-(t - 5.1) * 7) * Math.sin((t - 5.1) * 40) * 0.02 : 0; setCam({ pitch: -0.14 }, env(t, 0.2, 6.2, 0.8, 0.7)); s.q.position.set(lerp(-1.35, -0.02, k), 0, lerp(-1.75, -1.95, k)); s.q.rotation.set(sit, lerp(1.1, Math.PI, k) + (t > 4.2 ? ease((t - 4.6) / 0.5) * Math.PI : 0), sit); }        // arriva, guarda la porta, poi si gira verso di te
    },
    falena: {
      build(g, s) {
        tex('ala', 64, (c) => { c.clearRect(0, 0, 64, 64); c.fillStyle = '#6e5c46'; c.beginPath(); c.moveTo(2, 34); c.bezierCurveTo(14, 4, 44, -2, 62, 8); c.bezierCurveTo(60, 26, 48, 34, 38, 36); c.bezierCurveTo(48, 44, 40, 60, 26, 60); c.bezierCurveTo(14, 60, 6, 48, 2, 34); c.fill(); c.globalCompositeOperation = 'source-atop'; for (let i = 0; i < 260; i++) { c.fillStyle = ['#8a7456', '#50412f', '#3a3024'][i % 3]; c.fillRect(Math.floor(hsh(i) * 64), Math.floor(hsh(i + 4) * 64), 2, 1); } c.strokeStyle = '#2c241b'; for (let i = 0; i < 6; i++) { c.beginPath(); c.moveTo(2, 34); c.lineTo(20 + i * 9, 4 + i * 10); c.stroke(); } c.fillStyle = '#1b1510'; c.beginPath(); c.arc(33, 20, 8, 0, 7); c.fill(); });
        tex('occhietto', 32, (c) => { c.fillStyle = '#d8cfb6'; c.fillRect(0, 0, 32, 32); c.fillStyle = '#5a7048'; c.beginPath(); c.arc(16, 16, 9, 0, 7); c.fill(); c.fillStyle = '#060504'; c.beginPath(); c.arc(16, 16, 4.5, 0, 7); c.fill(); c.fillStyle = '#fff'; c.fillRect(12, 11, 3, 3); });
        s.q = new THREE.Group(); g.add(s.q); const mA = M('ala', col(1, 1, 1), { transparent: true, emissive: col(0.1, 0.09, 0.08) }); mA.side = DB; const mE = M('occhietto', col(0.5, 0.5, 0.5), { emissive: col(0.5, 0.48, 0.42), fog: 0 }); mE.side = DB; s.w = [-1, 1].map((q) => { const a = new THREE.Group(); s.q.add(a); const o = mesh(a, PL, mA, q * 0.17, 0, 0, q * 0.34, 0.34, 1); o.renderOrder = 7; const e = mesh(a, SPH, mE, q * 0.178, 0.062, 0.004, 0.072, 0.05, 0.01); e.geometry = new THREE.CircleGeometry(0.5, 18); e.renderOrder = 8; a.userData.e = e; return a; });
        const b = M('cloth', col(0.5, 0.42, 0.32)); mesh(s.q, SPH, b, 0, -0.02, 0.01, 0.045, 0.17, 0.045); mesh(s.q, SPH, b, 0, 0.08, 0.014, 0.05, 0.06, 0.05); for (const q of [-1, 1]) { const o = mesh(s.q, CYL, b, q * 0.03, 0.14, 0.02, 0.006, 0.08, 0.006); o.rotation.z = -q * 0.5; }
      },
      f(s, t) { const land = ease((t - 2.9) / 0.8), fly = 1 - land, off = c01((t - 6.6) / 0.8), a = t * 2.6; const x = lerp(0.42 * Math.sin(a) + 0.1, 0, land), y = lerp(1.45 + 0.28 * Math.sin(a * 1.7), 1.5, land) + off * 1.4, z = lerp(-1.25 + 0.35 * Math.cos(a), -L + 0.09, land) + off * 1.3; s.q.position.set(x, y, z); s.q.rotation.set(fly * 0.5 * Math.sin(a * 2), fly * Math.sin(a) * 0.6, fly * 0.5 * Math.cos(a) + 0.04); const fl = (fly > 0.02 || off > 0) ? Math.sin(t * 34) * 1.0 : 0.12 * Math.sin(t * 2); s.w[0].rotation.y = fl; s.w[1].rotation.y = -fl; const op = ease((t - 4.5) / 0.35) * (1 - ease((t - 6.3) / 0.25)), bl = t > 5.45 && t < 5.57 ? 0.05 : 1; for (const w of s.w) { w.userData.e.scale.y = 0.001 + 0.052 * op * bl; w.userData.e.visible = op > 0.03; } const S = 1.45; s.q.scale.setScalar(S); setCam({ z: -0.95 }, env(t, 3.0, 6.2, 1.2, 0.8)); FX.flick = 1 - 0.3 * fly * Math.abs(Math.sin(t * 17)); }
    },
    candela: {
      build(g, s) { s.h = new THREE.Group(); g.add(s.h); s.hh = handMesh(s.h, 1); s.arm = mesh(s.h, CYL, mWaxy, 0, -0.3, 0.02, 0.052, 0.5, 0.046); s.c = new THREE.Group(); g.add(s.c); mesh(s.c, CYL, M('white', col(0.86, 0.82, 0.7), { emissive: col(0.14, 0.12, 0.08) }), 0, 0.08, 0, 0.05, 0.16, 0.05); s.fl = mesh(s.c, new THREE.ConeGeometry(0.5, 1, 8), M('white', 0x000000, { emissive: col(1.6, 1.1, 0.45), fog: 0 }), 0, 0.2, 0, 0.032, 0.075, 0.032); s.ha = mesh(s.c, PL, mHaloW, 0, 0.2, 0.03, 0.7, 0.7); s.ha.renderOrder = 5; },
      f(s, t, k, c) { setCam({ pitch: -0.24, z: -0.95, y: -0.35 }, env(t, 0, 5.2, 0.9, 0.7)); H.hide.flap = env(t, 0.3, 4.6, 0.4, 0.3); const out = ease((t - 0.9) / 1.2) - ease((t - 3.2) / 0.9), z = -L + 0.0 + out * 0.3, put2 = ease((t - 2.3) / 0.5), lit = t > 1.4; s.h.visible = out > 0.02; s.h.position.set(0.0, 0.105 - put2 * 0.02, z); s.h.rotation.set(Math.PI / 2 - 0.1, 0, 0); s.hh.scale.setScalar(0.9); s.c.visible = out > 0.15 || t > 2; s.c.position.set(0.035, t < 2.6 ? 0.1 - put2 * 0.072 : 0.028, t < 2.6 ? z + 0.1 : -L + 0.4); s.fl.visible = s.ha.visible = lit; s.fl.scale.y = 0.075 * (0.9 + 0.2 * Math.sin(c.t * 13)); FX.l2 = V3(0.05, 0.45, -L + 0.5); FX.l2col = [1.5, 0.95, 0.45]; FX.lampK = lit ? 1.1 : 0.3; }
    },
    corteo: {
      build(g, s) {
        const n0 = world.mats.length, f = s.f = world.buildFigure({ clothing: 'hoodie', hair: 'bald', height: 1.78, build: 'slim', age: 'adult', shadow: false, seed: 5.1, pose: 'stand', anomalies: {} }); for (const m of world.mats.splice(n0)) { m.uniforms.uColor.value.setRGB(0.1, 0.1, 0.11); m.uniforms.uEmissive.value.setRGB(0.012, 0.013, 0.016); }
        g.add(f.group); s.cl = []; for (let i = 0; i < 6; i++) { const q = f.group.clone(true); g.add(q); s.cl.push(q); } s.src = []; f.group.traverse((o) => s.src.push(o)); s.dst = s.cl.map((q) => { const a = []; q.traverse((o) => a.push(o)); return a; });
        const mFl = M('white', 0x000000, { emissive: col(1.8, 1.15, 0.45), fog: 0 }); s.fl = [0, 1, 2, 3, 4, 5, 6].map(() => { const q = new THREE.Group(); g.add(q); mesh(q, CYL, M('white', col(0.5, 0.48, 0.4), { emissive: col(0.1, 0.09, 0.06) }), 0, -0.08, 0, 0.03, 0.14, 0.03); mesh(q, new THREE.ConeGeometry(0.5, 1, 8), mFl, 0, 0.03, 0, 0.032, 0.085, 0.032); const h = mesh(q, PL, mHaloW, 0, 0.03, 0.04, 0.62, 0.62); h.renderOrder = 5; return q; }); order(g);
      },
      f(s, t, k, c) {
        glass(0.55, 0.05, 0.055, 0.055); FX.lampK = 0.5; FX.l2 = V3(0, 1.3, -L - 0.25); FX.l2col = [1.2, 0.75, 0.35]; FX.flick = 0.55; H.hide.bulb = true; setCam({ z: -0.95 }, env(t, 0.2, 8.2, 1.5, 0.7)); const sp = s.f.motionSpeed('walkOld', 1.0); if (c.first) { s.x = -0.9; s.stop = 0; s.f.setMotion('walkOld', { speed: 1, fade: 0 }); }
        const last = s.x - 6 * 0.78, hold = last > -0.06; if (!hold) s.x += (sp || 0.5) * 1.35 * c.dt; else { s.stop += c.dt; if (s.stop < 0.05) s.f.setMotion(null, { fade: 0.3 }); }
        s.f.update({ time: t }); s.dst.forEach((a) => a.forEach((o, i) => { if (!o.matrixAutoUpdate) { o.matrix.copy(s.src[i].matrix); o.matrixWorldNeedsUpdate = true; } })); const turn = hold ? ease((s.stop - 0.5) / 0.9) : 0;
        [s.f.group, ...s.cl].forEach((q, i) => { const lastOne = i === 6, x = s.x - i * 0.78 + (hold && !lastOne ? s.stop * 0.9 : 0); q.visible = x > -1.45 && x < 1.45; q.position.set(x, 0, -L - 0.66 + (lastOne ? turn * 0.14 : 0)); q.rotation.y = Math.PI / 2 * (1 - (lastOne ? turn : 0)); const f = s.fl[i]; f.visible = q.visible; const a = q.rotation.y; f.position.set(x + Math.sin(a) * 0.26, 1.2 + 0.01 * Math.sin(t * 5 + i), q.position.z + Math.cos(a) * 0.26 + 0.02); f.children[1].scale.y = 0.085 * (0.85 + 0.2 * Math.sin(t * 11 + i * 2)); if (lastOne && turn > 0.95 && t > 8.3) f.children[1].visible = f.children[2].visible = false; else f.children[1].visible = f.children[2].visible = true; });
      }
    },
    pioggia: {
      build(g, s) { s.p = points(420, 11, [0.5, 0.62, 0.66], (p, i) => { p[i * 3] = (hsh(i) - 0.5) * 2.2; p[i * 3 + 1] = -hsh(i + 7) * 2.7; p[i * 3 + 2] = -0.5 - hsh(i + 3) * 2.05; }); s.b = s.p.p.slice(); g.add(s.p); },
      f(s, t) { px(s.p, 11); const up = t < 3.6 ? t * 0.95 : 3.42 + Math.sin(t * 2) * 0.004, fall = t > 6.3 ? (t - 6.3) * (t - 6.3) * 9 : 0, a = s.p.p; for (let i = 0; i < 420; i++) { let y = s.b[i * 3 + 1] + up * (0.8 + hsh(i) * 0.4); if (y > 0) y = y % 2.7; a[i * 3 + 1] = Math.max(y <= 0 ? -1 : 0.012, y - fall); } s.p.geometry.attributes.position.needsUpdate = true; setCam({ roll: 0.05, y: 0.06 }, env(t, 0.5, 6.2, 2.5, 0.25)); FX.ambTint = [0.85, 1.05, 1.15]; FX.flick = 1.0; }
    },
    lontano: {
      build() {},
      f(s, t) { const k = ease((t - 0.3) / 4.2) * (1 - c01((t - 6.55) / 0.16)); setCam({ zoom: 0.3, z: 0.55, roll: 0.05 * Math.sin(t * 1.2), x: 0.05 * Math.sin(t * 0.9) }, k); FX.flick = 1 - 0.35 * k * (0.5 + 0.5 * Math.sin(t * 7.5)); FX.lampK = 1 + k * 0.5; }
    },
    occhio: {
      build(g, s) {
        if (!T.iride) tex('iride', 256, (c) => irisTex(c, '#8d9a86', '#2c382e'), 128); const sg = new THREE.SphereGeometry(0.5, 32, 22); s.e = mesh(g, sg, M('iride', col(0.3, 0.29, 0.26), { emissive: col(0.42, 0.4, 0.34), fog: 0 }), 0, 1.46, -L - 0.72, 1.25, 1.25, 1.25); const mS = M('ceiling', col(0.46, 0.36, 0.3), { emissive: col(0.13, 0.09, 0.075), fog: 0 }); mS.side = DB; const hs = new THREE.SphereGeometry(0.5, 30, 10, 0, Math.PI * 2, 0, Math.PI / 2);
        s.up = mesh(g, hs, mS, 0, 1.46, -L - 0.72, 1.33, 1.33, 1.33); s.dn = mesh(g, hs, mS, 0, 1.46, -L - 0.72, 1.33, 1.33, 1.33); mesh(g, PL, mS, 0, 1.46, -L - 1.0, 4, 4, 1);
      },
      f(s, t, k, c) { H.hide.land = true; glass(0.3, 0.05, 0.05, 0.045); setCam({ z: -0.9 }, env(t, 0.1, 6.6, 1.2, 0.6)); const bl = (a) => Math.max(0, 1 - Math.abs(t - a) / 0.13), open = ease((t - 0.7) / 0.9) * (1 - Math.max(bl(3.0), bl(4.7))) * (1 - ease((t - 6.6) / 0.5)); s.up.rotation.x = lerp(0.24, -0.5, open); s.dn.rotation.x = Math.PI + lerp(0.22, 0.52, open); const sac = t < 1.9 ? [0.5, 0.05] : t < 2.5 ? [-0.55, -0.12] : t < 3.1 ? [0.2, 0.3] : [0, -0.06]; s.l = s.l || [0, 0]; for (let i = 0; i < 2; i++) s.l[i] += (sac[i] - s.l[i]) * Math.min(1, c.dt * 16); s.e.rotation.set(s.l[1] + 0.012 * Math.sin(t * 23), s.l[0] + 0.01 * Math.sin(t * 31), 0); FX.lampK = 0.4; FX.flick = 0.8 - 0.3 * c01((t - 3.2) / 2); }
    },
    portina: {
      build(g, s) {
        const y = 0.17, z = -L + 0.045, w = 0.24, h = 0.4; box(g, mt.frame, 0, y + h / 2, z, w + 0.05, h + 0.05, 0.016); s.in = mesh(g, PL, M('bianco2', 0x000000, { emissive: col(1.5, 1.0, 0.45), fog: 0 }), 0, y + h / 2, z + 0.0095, w, h, 1); s.q = new THREE.Group(); s.q.position.set(-w / 2, y, z + 0.016); g.add(s.q); box(s.q, mt.endDoor, w / 2, h / 2, 0, w, h, 0.012); for (const yy of [0.11, 0.28]) box(s.q, mt.frame, w / 2, yy, 0.008, w - 0.08, 0.12, 0.006); mesh(s.q, SPH, mt.brass, w - 0.025, h / 2, 0.014, 0.02, 0.02, 0.02); s.m = mesh(g, PL, mBlack, 0, y, z + 0.011); s.m.frustumCulled = false;
        const n0 = world.mats.length; s.f = world.buildFigure({ clothing: 'coat', hair: 'bun', height: 1.7, build: 'average', age: 'old', shadow: false, seed: 2.2, pose: 'stand', anomalies: {} }); world.mats.splice(n0); s.m.geometry = s.f.parts.mesh.geometry;
      },
      f(s, t, k, c) { setCam({ pitch: -0.2, z: -1.25, y: -0.62 }, env(t, 0, 7.1, 1.2, 0.7)); const o = ease((t - 1.0) / 0.9) * (1 - ease((t - 6.9) / 0.22)); s.q.rotation.y = -o * 1.75; if (c.first) { s.f.setMotion('walkOld', { speed: 1, fade: 0 }); s.md = 0; } const md = t < 2.2 ? 0 : t < 3.5 ? 1 : t < 5.6 ? 2 : 3; if (md !== s.md) { s.md = md; s.f.setMotion(md === 2 ? 'wave' : 'walkOld', { fade: 0.25, loop: true }); } s.f.update({ time: t }); const x = md < 1 ? -0.3 : md === 1 ? lerp(-0.22, 0, c01((t - 2.2) / 1.3)) : md === 2 ? 0 : lerp(0, 0.24, c01((t - 5.6) / 1.2)); s.m.visible = Math.abs(x) < 0.15; s.m.position.x = x; s.m.scale.set(0.185, 0.185, 0.001); FX.l2 = V3(0, 0.45, -L + 0.45); FX.l2col = [1.5, 0.95, 0.4]; FX.lampK = 0.2 + o * 1.0; FX.flick = 0.62; }
    },
    braccio: {
      build(g, s) { s.seg = [0, 1].map((i) => mesh(g, new THREE.CylinderGeometry(i ? 0.024 : 0.034, i ? 0.034 : 0.044, 1, 9), mWaxy)); s.el = mesh(g, SPH, mWaxy, 0, 0, 0, 0.078, 0.078, 0.078); s.h = new THREE.Group(); g.add(s.h); s.hh = handMesh(s.h, 1); s.hole = mesh(g, new THREE.CircleGeometry(0.5, 16), mBlack, 0.2, RHGT - 0.012, -1.75, 0.5, 0.5, 1); s.hole.rotation.x = Math.PI / 2; },
      f(s, t, k, c) { const st = (a) => ease((t - a) / 0.28); let d = (st(0.5) + st(1.5) + st(2.6) + st(3.7) + st(4.9)) / 5; if (c.pressed >= 0) { if (s.pd == null) s.pd = d; d = s.pd * (1 - ease(c.pressed / 0.35)); } else s.pd = null; const lit = Math.max(0, Math.min(2, (c.st.lives || 1) - 1)), T1 = V3(0.58 + lit * 0.075, 1.27, -L + 0.11), A0 = V3(0.2, RHGT, -1.75), W = V3(0.12, RHGT + 0.35, -1.75).lerp(T1, d); W.x += Math.sin(t * 3) * 0.01; const E = A0.clone().lerp(W, 0.5); E.x -= 0.32 * d; E.y += 0.06; E.z += 0.16 * d;
        const seg = (o, a, b) => { const q = b.clone().sub(a), l = q.length(); o.position.copy(a).addScaledVector(q, 0.5); o.scale.set(1, l, 1); o.quaternion.setFromUnitVectors(V3(0, 1, 0), q.divideScalar(l || 1)); o.visible = d > 0.02; }; seg(s.seg[0], A0, E); seg(s.seg[1], E, W); s.el.position.copy(E); s.el.visible = d > 0.1; const dir = W.clone().sub(E).normalize(); s.h.position.copy(W); s.h.quaternion.setFromUnitVectors(V3(0, 1, 0), dir.lerp(V3(0.3, -1, 0), 0.4).normalize()); s.h.rotateY(0.9); s.hh.scale.setScalar(1.15); s.h.visible = d > 0.02; setCam({ x: 0.3, z: -0.75, y: 0.06 }, env(t, 0.3, 6.3, 1.5, 0.5)); FX.flick = 0.85; }
    },
    lanterna: {
      build(g, s) { s.q = new THREE.Group(); g.add(s.q); s.l = lanternCopy(s.q); s.h = new THREE.Group(); s.q.add(s.h); s.hh = handMesh(s.h, -1); s.arm = mesh(s.h, new THREE.CylinderGeometry(0.03, 0.05, 1.5, 9), mWaxy, 0, -0.75, 0); },
      f(s, t) { H.hide.lan = true; const on = t > 2.0, k = ease((t - 1.0) / 4.6), e = sst(0, 1, c01((t - 1.0) / 4.7)), x = lerp(-0.34, 0.275, e), y = lerp(0.72, CAMY - 0.5, e) + 0.02 * Math.sin(t * 5) * (1 - e), z = lerp(-2.25, -0.9, e); s.q.position.set(x, y, z); s.l.rotation.z = Math.sin(t * 2.6) * 0.1 * (1 - e); s.l.visible = on; const bye = ease((t - 5.95) / 0.6); s.h.position.set(-0.115 - bye * 1.1, 0.3 + bye * 0.1, 0.02); s.h.rotation.set(0.15, 0, -1.25); s.h.visible = on && bye < 0.98; FX.l1 = V3(x, y + 0.09, z); FX.flick = on ? 0.7 + 0.5 * k : 0.015; FX.lampK = 0.22; FX.ambK = on ? 0.55 : 0.2; if (t > 6.9) { s.q.visible = false; H.hide.lan = false; FX.l1 = null; } else s.q.visible = true; }
    },
    alba: { build() {}, f(s, t) { const k = env(t, 0.5, 7.6, 2.2, 0.35); floorLight(1.1, 0.72, 0.36, 0.7 * k, 2.2, 4); glass(lerp(0.3, 0.6, k), lerp(0.05, 0.85, k), lerp(0.055, 0.56, k), lerp(0.05, 0.27, k)); FX.l2 = V3(0, 1.7, -L - 0.5); FX.l2col = [1 + 0.5 * k, 0.95, 0.9 - 0.4 * k]; FX.lampK = 1 + 1.1 * k; FX.ambTint = [1 + 0.9 * k, 1 + 0.45 * k, 1]; setCam({ z: -0.3 }, k); if (t > 8.2) { FX.flick = 0.15; FX.lampK = 0.05; FX.ambK = 0.4; } } },
    rara: {        // la creatura rarissima della libreria (meta.rara): attraversa la casa, ti guarda, e se ne va senza farti niente
      build() {},
      f(s, t, k, c) {
        const a = ease((t - 2.2) / 2.6), lk = t < 0.4 ? 1 - t / 0.4 : t < 2.0 ? 0 : a * 0.9; FX.flick = Math.max(0.02, t > 9.2 ? 0.9 : lk * 0.75 * (0.9 + 0.1 * Math.sin(t * 9))); FX.lampK = t > 7.4 ? 0.9 : 0.12; FX.ambK = 0.25 + 0.45 * a; c.wantDoor = t > 6.6 && t < 9.0 ? 1 : 0; setCam({ z: 0.12, y: 0.02 }, env(t, 2, 8, 2, 0.8));
        const id = H.raraId(), mo = id && H.getMonster(id); if (!mo) return; if (t < 1.2 || t > 9.1) { mo.m.group.visible = false; return; } const back = Math.max(0, t - 7.2), mg = H.walkFree(mo), st = mo.m.states, z = -1.95 - back * 0.75; mg.visible = true; mg.scale.setScalar(Math.min(1, 2.1 / mo.m.height)); mg.position.set(0, 0, z); mg.rotation.set(0, 0, 0); H.showMonster(mo, back > 0 && st.includes('retreat') ? 'retreat' : t > 4.6 && t < 6.4 && st.includes('reveal') ? 'reveal' : 'idle', t); mg.visible = true;
      }
    }
  };
  tex('bianco2', 32, (c) => { const k = c.createRadialGradient(16, 20, 2, 16, 18, 20); k.addColorStop(0, '#fff6d8'); k.addColorStop(1, '#a86a28'); c.fillStyle = k; c.fillRect(0, 0, 32, 32); });
  const order = (g) => g.traverse((m) => { if (m.isMesh && !m.renderOrder && !(m.material && m.material.transparent)) m.renderOrder = -6; });

  // ---------- ogni fotogramma ----------
  const api = { ids: Object.keys(SC), rare: Object.keys(RR), c: null,
    // prima della porta e del visitatore: sceglie cosa c'è in scena, luci e camera
    frame(st, t, dt, door, lives) {
      for (const k in sets) { sets[k].g.visible = false; sets[k].used = false; } patch.visible = false;
      if (api.dirty) { mt.glass.uniforms.uOpacity.value = GLASS0.o; mt.glass.uniforms.uEmissive.value.copy(GLASS0.e); api.dirty = false; }
      const v = st.visitor, q = st.scn, r = st.rare; api.c = null;
      if (v && q && q.on && SC[v.scn]) {
        api.dirty = true; const scare = !!st.scare, out = q.out, c = api.c = { st, v, t, dt, s: q.s, ph: q.ph, pt: q.pt, mimic: !!v.mimic, scare, ts: st.scareT || 0, t0: (st.scareHit || 0) - (st.scareAtt || 0), out, k: q.k, door: c01(door), near: (st.urgency || 0) > 0.5, knock: q.knock || 0, head: null, free: out === 'saved' && !['armadio', 'finestra', 'copia'].includes(v.scn), rel: scare ? ease(q.pt / 0.45) : out ? ease((q.pt - (out === 'saved' ? 0.0 : 0.05)) / (out === 'saved' ? 0.7 : 1)) * (out === 'saved' ? 1 : 0.35) : 0, wantDoor: null };
        const s = grp('s:' + v.scn, SC[v.scn].build); SC[v.scn].f(c, s);
      } else if (r && RR[r.id]) { api.dirty = true; const s = grp('r:' + r.id, RR[r.id].build), c = { st, t, dt, pressed: r.pressed == null ? -1 : r.pressed, first: s.run !== r.run, wantDoor: null }; s.run = r.run; if (c.first) order(s.g); RR[r.id].f(s, r.t, r.t / r.dur, c); api.r = c; } else api.r = null;
    },
    wantDoor() { return api.c && api.c.wantDoor != null ? api.c.wantDoor : api.r && api.r.wantDoor != null ? api.r.wantDoor : null; }
  };
  return api;
}
