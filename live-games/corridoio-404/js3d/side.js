// Cose ferme che si muovono poco: i due passaggi laterali chiusi da una tenda, la porta alle tue spalle, la pianta.
// Chi attraversa il corridoio esce da una tenda ed entra nell'altra (mai attraverso i muri).
const sm = (p) => { p = Math.max(0, Math.min(1, p)); return p * p * (3 - 2 * p); };

export const SIDE = { a0: 5.05, a1: 5.85, h: 2.05, deep: 1.9, mid: 5.45 };      // apertura nelle pareti (a = metri davanti alla camera, cioe' -z)
export const BACKDOOR_Z = 3.2;

// Tremolio delle luci: irregolare ma mai piu' di tre cali al secondo (celle da 0,4 s, al massimo un calo per cella).
export function dip(T, often = 0.7) {
  const c = Math.floor(T / 0.4), h = (k) => { const s = Math.sin(c * 12.9898 + k * 78.233) * 43758.5453; return s - Math.floor(s); };
  if (h(1) > often) return false;
  const f = T / 0.4 - c, a = 0.1 + h(2) * 0.4, w = 0.18 + h(3) * 0.28;
  return f > a && f < a + w;
}

// ombra dei piedi sotto la porta: piena vicino alla fessura, sfuma verso di te
export function makeFeetTex(THREE) {
  const W = 32, H = 64, c = document.createElement('canvas'); c.width = W; c.height = H;
  const x = c.getContext('2d'), im = x.createImageData(W, H);
  for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
    const v = j / (H - 1), u = Math.abs(i / (W - 1) * 2 - 1), e = 0.55 - 0.4 * v;      // il bordo si fa piu' morbido lontano dalla porta
    const k = (j * W + i) * 4; im.data[k] = im.data[k + 1] = im.data[k + 2] = 255;
    im.data[k + 3] = 255 * sm((1 - u) / (1 - e)) * Math.pow(1 - v, 0.8);
  }
  x.putImageData(im, 0, 0); return new THREE.CanvasTexture(c);
}

// macchia d'umido: alone irregolare, orlo appena piu' scuro, centro quasi trasparente (mai una chiazza nera)
export function makeStainTex(THREE, full = 0.5) {
  const N = 128, c = document.createElement('canvas'); c.width = c.height = N; const x = c.getContext('2d'), im = x.createImageData(N, N);
  for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) {
    const u = i / (N - 1) * 2 - 1, v = j / (N - 1) * 2 - 1, a = Math.atan2(v, u), r = Math.hypot(u, v);
    const R = 0.72 + 0.09 * Math.sin(a * 3 + 1) + 0.06 * Math.sin(a * 5 + 2.3) + 0.03 * Math.sin(a * 11), q = r / R;
    const g = Math.sin(i * 127.1 + j * 311.7) * 43758.5453, n = g - Math.floor(g), rim = Math.exp(-Math.pow((q - 0.93) / 0.06, 2)), body = sm((1.02 - q) / 0.14);
    const k = (j * N + i) * 4; im.data[k] = im.data[k + 1] = im.data[k + 2] = 215 + 40 * n; im.data[k + 3] = 255 * Math.min(1, body * (full + 0.12 * Math.sin(u * 7 + v * 5) + 0.1 * n) + 0.35 * rim);
  }
  x.putImageData(im, 0, 0); return new THREE.CanvasTexture(c);
}

function clothTex(THREE) {
  const W = 64, H = 128, c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'), im = x.createImageData(W, H);
  for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
    const n = Math.sin(i * 127.1 + j * 311.7) * 43758.5453, r = n - Math.floor(n);
    let l = 0.72 + 0.1 * r + 0.07 * Math.sin(i * 0.9) + 0.08 * Math.sin(i * 0.31 + 2);
    l *= 1 - 0.35 * sm((j - 84) / 44) * (0.6 + 0.4 * Math.sin(i * 0.5 + Math.sin(j * 0.2)));       // orlo sporco
    if ((j & 1) && (i & 1)) l *= 0.9;
    const k = (j * W + i) * 4; im.data[k] = 255 * l; im.data[k + 1] = 250 * l; im.data[k + 2] = 240 * l; im.data[k + 3] = 255;
  }
  x.putImageData(im, 0, 0); return new THREE.CanvasTexture(c);
}

export function createSide({ THREE, M, box, rect, plane, K }) {
  const { HW, HH, DHm, BACK, L } = K, cloth = clothTex(THREE);
  const CLOTH = [[0.62, 0.2, 0.17], [0.62, 0.76, 0.69], [0.56, 0.5, 0.3], [0.42, 0.37, 0.29]];
  let A = null;

  // pareti laterali con l'apertura; restituisce niente, i pezzi finiscono in g e vengono uniti agli altri
  function walls(g, mWall, mFloor, mCeil, mTrim, mDark, L1, uvL, uvR, uvF) {
    const { a0, a1, h, deep } = SIDE;
    [['xl', -1, uvL], ['xr', 1, uvR]].forEach(([ax, s, uv]) => {
      rect(g, ax, s * HW, -BACK, a0, 0, HH, mWall, uv); rect(g, ax, s * HW, a1, L1, 0, HH, mWall, uv); rect(g, ax, s * HW, a0, a1, h, HH, mWall, uv);
      const x0 = s < 0 ? -HW - deep : HW, x1 = s < 0 ? -HW : HW + deep;
      rect(g, 'z', -a1, x0, x1, 0, HH, mWall, (a, b) => [a, b / HH]); rect(g, 'z', -a0, x0, x1, 0, HH, mWall, (a, b) => [a, b / HH]).rotation.y = Math.PI;
      rect(g, 'yf', 0, x0, x1, a0, a1, mFloor, uvF); rect(g, 'yc', HH, x0, x1, a0, a1, mCeil, (a, b) => [a + HW, b]);
      rect(g, ax, s * (HW + deep), a0, a1, 0, HH, mDark, uv);
      box(g, 0.05, h + 0.05, 0.05, s * HW, (h + 0.05) / 2, -a0 + 0.02, mTrim); box(g, 0.05, h + 0.05, 0.05, s * HW, (h + 0.05) / 2, -a1 - 0.02, mTrim);
      box(g, 0.05, 0.05, a1 - a0 + 0.09, s * HW, h + 0.025, -SIDE.mid, mTrim);
    });
  }

  function build(g, ti, th, mWall, mTrim, lampMat) {
    const { a0, a1, h } = SIDE, W = a1 - a0 - 0.02, kind = ti % 4;
    const mC = M(cloth, CLOTH[kind], { side: THREE.DoubleSide, vlit: true });
    const curtains = [-1, 1].map(s => {
      const geo = new THREE.PlaneGeometry(W, h - 0.05, 18, 10), m = new THREE.Mesh(geo, mC);
      m.position.set(s * (HW - 0.015), 0, -SIDE.mid); g.add(m);
      const p = geo.attributes.position, uvs = []; for (let i = 0; i < p.count; i++) uvs.push([p.getX(i) / W + 0.5, p.getY(i) / (h - 0.05) + 0.5]);
      return { s, m, geo, uvs, open: 0, blow: 0, sway: 0, vel: 0 };
    });
    // una seconda lampada, alle spalle
    if (th.ceil !== 'ceilCellar') box(g, 0.44, 0.03, 0.1, 0, HH - 0.05, 0.4, lampMat);
    // porta da cui sei entrato
    const b = new THREE.Group(); b.position.z = BACKDOOR_Z; b.rotation.y = Math.PI; g.add(b);
    const E = 0.44, uv = (a, c) => [a, c / HH];
    rect(b, 'z', 0, -HW, -E, 0, HH, mWall, uv); rect(b, 'z', 0, E, HW, 0, HH, mWall, uv); rect(b, 'z', 0, -E, E, DHm, HH, mWall, uv);
    box(b, 0.07, DHm + 0.07, 0.1, -E - 0.035, (DHm + 0.07) / 2, 0.02, mTrim); box(b, 0.07, DHm + 0.07, 0.1, E + 0.035, (DHm + 0.07) / 2, 0.02, mTrim); box(b, 1.02, 0.07, 0.1, 0, DHm + 0.035, 0.02, mTrim);
    const pivot = new THREE.Group(); pivot.position.set(-E, 0, -0.01); b.add(pivot);
    const leaf = new THREE.Mesh(new THREE.PlaneGeometry(2 * E, DHm, 6, 10), M(th.door, [1, 1, 1], { side: THREE.DoubleSide, vlit: true })); leaf.position.set(E, DHm / 2, 0); pivot.add(leaf);
    const brass = M('white', [0.75, 0.6, 0.3]); box(pivot, 0.14, 0.028, 0.03, 2 * E - 0.16, 1.02, 0.045, brass); box(pivot, 0.05, 0.16, 0.02, 2 * E - 0.1, 1.0, 0.012, brass);
    // pianta secca in un angolo (hotel, scuola): si muove solo quando passa aria
    let plant = null;
    if (kind === 0 || kind === 2) {
      const s = kind === 0 ? -1 : 1, pg = new THREE.Group(); pg.position.set(s * (HW - 0.17), 0, -4.72); g.add(pg);
      const pot = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.085, 0.26, 9), M('white', [0.3, 0.17, 0.11], { vlit: true })); pot.position.y = 0.13; pg.add(pot);
      const mL = M('white', [0.17, 0.19, 0.08], { side: THREE.DoubleSide, vlit: true });
      plant = [0, 1, 2].map(k => {
        const P = [], N = [], U = [], lg = new THREE.Group(); lg.position.y = 0.25; pg.add(lg);
        for (let l = 0; l < 5; l++) {
          const an = (l * 3 + k) * 2.399, len = 0.55 + ((l * 7 + k * 3) % 5) * 0.09, out = 0.16 + ((l * 5 + k) % 4) * 0.035, ca = Math.cos(an), sa = Math.sin(an);
          const pt = (q, e) => { const r = out * q * q * 1.15, y = len * (q - 0.42 * q * q * q), wd = 0.026 * Math.sin(Math.PI * Math.min(1, 0.12 + q * 0.88)) * e; return [ca * r - sa * wd, y, sa * r + ca * wd]; };
          for (let q = 0; q < 6; q++) { const A0 = pt(q / 6, -1), B0 = pt(q / 6, 1), A1 = pt((q + 1) / 6, -1), B1 = pt((q + 1) / 6, 1); [A0, B0, A1, B0, B1, A1].forEach(v => { P.push(...v); N.push(ca * 0.6, 0.6, sa * 0.6 + 0.4); U.push(0.5, 0.5); }); }
        }
        const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); geo.setAttribute('normal', new THREE.Float32BufferAttribute(N, 3)); geo.setAttribute('uv', new THREE.Float32BufferAttribute(U, 2));
        lg.add(new THREE.Mesh(geo, mL)); return lg;
      });
    }
    A = { curtains, back: b, pivot, plant, ang: 0, frame: 0 };
    return A;
  }

  // wind 0..1 = spiffero;  cross = { x, dir } chi sta attraversando (o null);  back = { show, ang }
  function update(T, dt, wind, cross, back) {
    if (!A) return;
    A.back.visible = back.show; if (back.show) A.pivot.rotation.y = back.ang;
    if (A.plant) A.plant.forEach((l, i) => { const k = 0.012 + 0.2 * wind; l.rotation.set(k * Math.sin(T * (2.1 + 2.5 * wind) + i * 1.7) + 0.14 * wind, 0, k * Math.cos(T * (1.7 + 2 * wind) + i * 2.3)); });
    A.frame++;
    A.curtains.forEach((c, n) => {
      const near = cross ? Math.abs(cross.x - c.s * HW) : 9;
      const wantO = near < 0.62 ? 1 : 0, wantB = wind * (0.75 + 0.25 * Math.sin(T * 3.1 + n * 2));
      c.open += (wantO - c.open) * (1 - Math.exp(-dt * (wantO ? 11 : 4.5)));
      c.blow += (wantB - c.blow) * (1 - Math.exp(-dt * 3.5));
      const kick = cross && near < 0.62 ? cross.dir * 0.5 : 0;                       // chi passa se la trascina dietro, poi ondeggia
      c.vel += ((kick - c.sway) * 30 - c.vel * 2.6) * dt; c.sway += c.vel * dt;
      const still = c.open < 0.01 && c.blow < 0.01 && Math.abs(c.sway) < 0.01;
      if (still && (A.frame + n) % 4) return;
      const p = c.geo.attributes.position, H = SIDE.h - 0.05, W = SIDE.a1 - SIDE.a0 - 0.02;
      for (let i = 0; i < p.count; i++) {
        const u = c.uvs[i][0], v = c.uvs[i][1], low = 1 - v;                         // u lungo z (0 = lato lontano), v dal basso
        const z = (0.5 - u * (1 - 0.66 * c.open * (0.75 + 0.25 * low)) ) * W;
        const fold = (0.032 + 0.03 * c.open) * Math.sin(u * 31 + Math.sin(v * 2 + n) * 0.5) + 0.006 * low * Math.sin(T * 1.1 + u * 4 + n);
        const bulge = c.blow * 0.42 * low * low * (0.75 + 0.25 * Math.sin(u * 5 - T * 4)) * (0.6 + 0.4 * u) + 0;
        const x = -c.s * (fold + bulge) + c.sway * 0.35 * low * u;
        p.setXYZ(i, x, H * v + 0.02 + bulge * 0.35, z * -1);
      }
      p.needsUpdate = true; c.geo.computeVertexNormals();
    });
  }
  return { walls, build, update, get cur() { return A; } };
}
