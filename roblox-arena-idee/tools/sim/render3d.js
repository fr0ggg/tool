// Piccolo disegnatore 3D su canvas 2D (senza WebGL): blocchi, sfere, cilindri, cunei.
// Usato dalla galleria dei modelli e dal laboratorio. Funziona sia nel browser sia come testo da incollare.
// Una parte e' [forma, sx, sy, sz, px, py, pz, qx, qy, qz, qw, colore(int), opacita', neon]
//   forma: 0 blocco, 1 sfera, 2 cilindro (asse X), 3 cuneo, 4 cuneo d'angolo
'use strict';
(function (root) {
  const NEAR = 0.2;
  function quatMat(x, y, z, w) {
    return [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)];
  }
  function lookMat(from, to) {
    let bx = from[0] - to[0], by = from[1] - to[1], bz = from[2] - to[2];
    const bl = Math.hypot(bx, by, bz) || 1; bx /= bl; by /= bl; bz /= bl;
    let rx = bz, rz = -bx;
    const rl = Math.hypot(rx, rz) || 1; rx /= rl; rz /= rl;
    const ux = by * rz, uy = bz * rx - bx * rz, uz = -by * rx;
    return [rx, ux, bx, 0, uy, by, rz, uz, bz];
  }
  const LIGHT = (() => { const v = [0.45, 0.8, 0.38]; const l = Math.hypot(...v); return v.map((k) => k / l); })();
  const BOX = [[[0, 2, 6, 4], 0, -1], [[1, 5, 7, 3], 0, 1], [[0, 4, 5, 1], 1, -1], [[2, 3, 7, 6], 1, 1], [[0, 1, 3, 2], 2, -1], [[4, 6, 7, 5], 2, 1]];
  const rgbOf = (c) => [(c >> 16) & 255, (c >> 8) & 255, c & 255];

  function makeRenderer(canvas) {
    const g = canvas.getContext('2d');
    const cam = { p: [0, 5, 10], m: [1, 0, 0, 0, 1, 0, 0, 0, 1], f: 500, W: canvas.width, H: canvas.height };
    function setCamera(pos, target, fov) {
      cam.W = canvas.width; cam.H = canvas.height;
      cam.p = pos; cam.m = lookMat(pos, target);
      cam.f = (cam.H / 2) / Math.tan(((fov || 40) * Math.PI) / 360);
    }
    function toCam(x, y, z) {
      const dx = x - cam.p[0], dy = y - cam.p[1], dz = z - cam.p[2], m = cam.m;
      return [m[0] * dx + m[3] * dy + m[6] * dz, m[1] * dx + m[4] * dy + m[7] * dz, -(m[2] * dx + m[5] * dy + m[8] * dz)];
    }
    function clip(poly) {
      if (poly.every((p) => p[2] >= NEAR)) return poly;
      const out = [];
      for (let i = 0; i < poly.length; i++) {
        const a = poly[i], b = poly[(i + 1) % poly.length];
        const ain = a[2] >= NEAR, bin = b[2] >= NEAR;
        if (ain) out.push(a);
        if (ain !== bin) { const t = (NEAR - a[2]) / (b[2] - a[2]); out.push([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, NEAR]); }
      }
      return out;
    }
    const sx = (c) => cam.W / 2 + (c[0] * cam.f) / c[2];
    const sy = (c) => cam.H / 2 - (c[1] * cam.f) / c[2];

    function faces(P, out) {
      const [shape, X, Y, Z, px, py, pz, qx, qy, qz, qw, color, alpha, neon] = P;
      const hx = X / 2, hy = Y / 2, hz = Z / 2;
      const m = quatMat(qx, qy, qz, qw);
      const world = (lx, ly, lz) => [px + m[0] * lx + m[1] * ly + m[2] * lz, py + m[3] * lx + m[4] * ly + m[5] * lz, pz + m[6] * lx + m[7] * ly + m[8] * lz];
      const push = (pts, nx, ny, nz) => {
        let cx = 0, cy = 0, cz = 0;
        for (const p of pts) { cx += p[0]; cy += p[1]; cz += p[2]; }
        cx /= pts.length; cy /= pts.length; cz /= pts.length;
        if ((cx - cam.p[0]) * nx + (cy - cam.p[1]) * ny + (cz - cam.p[2]) * nz >= 0) return;
        let poly = clip(pts.map((p) => toCam(p[0], p[1], p[2])));
        if (poly.length < 3) return;
        let depth = 0;
        for (const p of poly) depth = Math.max(depth, p[2]);
        let avg = 0; for (const p of poly) avg += p[2]; avg /= poly.length;
        const shade = neon ? 1 : 0.45 + 0.55 * Math.max(0, nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]);
        out.push({ k: 0, poly, depth: avg * 0.7 + depth * 0.3, color, alpha, shade, neon });
      };
      if (shape === 1) {
        const c = toCam(px, py, pz);
        if (c[2] < NEAR) return;
        out.push({ k: 1, c, r: Math.min(hx, hy, hz), depth: c[2], color, alpha, neon });
        return;
      }
      if (shape === 2) {
        const r = Math.min(hy, hz), N = 14, A = [], B = [];
        for (let s = 0; s < N; s++) { const a = (s / N) * Math.PI * 2; A.push(world(-hx, Math.cos(a) * r, Math.sin(a) * r)); B.push(world(hx, Math.cos(a) * r, Math.sin(a) * r)); }
        push(A.slice().reverse(), -m[0], -m[3], -m[6]);
        push(B, m[0], m[3], m[6]);
        for (let s = 0; s < N; s++) {
          const n = (s + 1) % N, a = ((s + 0.5) / N) * Math.PI * 2, ny = Math.cos(a), nz = Math.sin(a);
          push([A[s], B[s], B[n], A[n]], m[1] * ny + m[2] * nz, m[4] * ny + m[5] * nz, m[7] * ny + m[8] * nz);
        }
        return;
      }
      const v = [];
      for (let k = 0; k < 8; k++) v.push(world(k & 1 ? hx : -hx, k & 2 ? hy : -hy, k & 4 ? hz : -hz));
      if (shape === 3) {
        push([v[0], v[4], v[5], v[1]], -m[1], -m[4], -m[7]);
        push([v[4], v[6], v[7], v[5]], m[2], m[5], m[8]);
        const sl = Math.hypot(hy, hz) || 1, ny = hz / sl, nz = -hy / sl;
        push([v[0], v[1], v[7], v[6]], m[1] * ny + m[2] * nz, m[4] * ny + m[5] * nz, m[7] * ny + m[8] * nz);
        push([v[0], v[6], v[4]], -m[0], -m[3], -m[6]);
        push([v[1], v[5], v[7]], m[0], m[3], m[6]);
        return;
      }
      if (shape === 4) {
        // cuneo d'angolo: piramide con la punta in (+x, +y, -z)
        const top = world(hx, hy, -hz);
        const tri = (a, b, c) => {
          const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], w = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];
          let n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
          const l = Math.hypot(...n) || 1;
          const fc = [(a[0] + b[0] + c[0]) / 3 - px, (a[1] + b[1] + c[1]) / 3 - py, (a[2] + b[2] + c[2]) / 3 - pz];
          const sgn = n[0] * fc[0] + n[1] * fc[1] + n[2] * fc[2] < 0 ? -1 : 1;
          push([a, b, c], (sgn * n[0]) / l, (sgn * n[1]) / l, (sgn * n[2]) / l);
        };
        push([v[0], v[4], v[5], v[1]], -m[1], -m[4], -m[7]);
        tri(v[0], top, v[1]); tri(v[1], top, v[5]); tri(v[5], top, v[4]); tri(v[4], top, v[0]);
        return;
      }
      for (const [idx, axis, sign] of BOX) push(idx.map((k) => v[k]), m[axis] * sign, m[3 + axis] * sign, m[6 + axis] * sign);
    }

    function drawGround(y, size, col) {
      g.strokeStyle = col || 'rgba(255,255,255,0.08)';
      g.lineWidth = 1;
      for (let i = -size; i <= size; i += Math.max(1, size / 8)) {
        for (const [a, b] of [[[i, y, -size], [i, y, size]], [[-size, y, i], [size, y, i]]]) {
          let p = clip([toCam(...a), toCam(...b), toCam(...b)]);
          if (p.length < 2) continue;
          g.beginPath(); g.moveTo(sx(p[0]), sy(p[0])); g.lineTo(sx(p[1]), sy(p[1])); g.stroke();
        }
      }
    }

    function draw(parts, opts = {}) {
      cam.W = canvas.width; cam.H = canvas.height;
      g.fillStyle = opts.bg || '#1b1d26';
      g.fillRect(0, 0, cam.W, cam.H);
      if (opts.ground !== false) drawGround(opts.groundY || 0, opts.groundSize || 10);
      const out = [];
      for (const P of parts) faces(P, out);
      out.sort((a, b) => b.depth - a.depth);
      for (const f of out) {
        const [r, gg, b] = rgbOf(f.color);
        if (f.k === 1) {
          const R = (f.r * cam.f) / f.c[2];
          const x = sx(f.c), y = sy(f.c);
          const grad = g.createRadialGradient(x - R * 0.35, y - R * 0.35, R * 0.1, x, y, R);
          const hi = f.neon ? 1 : 1.15, lo = f.neon ? 1 : 0.55;
          grad.addColorStop(0, `rgba(${Math.min(255, r * hi + 25)},${Math.min(255, gg * hi + 25)},${Math.min(255, b * hi + 25)},${f.alpha})`);
          grad.addColorStop(1, `rgba(${r * lo | 0},${gg * lo | 0},${b * lo | 0},${f.alpha})`);
          g.fillStyle = grad;
          g.beginPath(); g.arc(x, y, Math.max(0.5, R), 0, Math.PI * 2); g.fill();
          continue;
        }
        g.fillStyle = `rgba(${(r * f.shade) | 0},${(gg * f.shade) | 0},${(b * f.shade) | 0},${f.alpha})`;
        g.beginPath();
        g.moveTo(sx(f.poly[0]), sy(f.poly[0]));
        for (let i = 1; i < f.poly.length; i++) g.lineTo(sx(f.poly[i]), sy(f.poly[i]));
        g.closePath();
        g.fill();
        if (opts.edges !== false && f.alpha > 0.6) { g.strokeStyle = 'rgba(0,0,0,0.18)'; g.lineWidth = 0.6; g.stroke(); }
      }
    }

    // inquadra le parti: ritorna {center, radius}
    function bounds(parts) {
      let lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
      for (const P of parts) {
        const r = Math.hypot(P[1], P[2], P[3]) / 2;
        for (let k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], P[4 + k] - r * 0.7); hi[k] = Math.max(hi[k], P[4 + k] + r * 0.7); }
      }
      if (!parts.length) return { center: [0, 1, 0], radius: 2, lo: [0, 0, 0], hi: [0, 0, 0] };
      const center = lo.map((v, k) => (v + hi[k]) / 2);
      const radius = Math.max(0.5, Math.hypot(hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2]) / 2);
      return { center, radius, lo, hi };
    }

    function frame(parts, yaw, pitch, opts = {}) {
      const b = bounds(parts);
      const d = b.radius / Math.tan((20 * Math.PI) / 180) * 1.05;
      const pos = [b.center[0] + Math.sin(yaw) * Math.cos(pitch) * d, b.center[1] + Math.sin(pitch) * d, b.center[2] - Math.cos(yaw) * Math.cos(pitch) * d]; // camera sul lato -Z: si vede il davanti
      setCamera(pos, b.center, 40);
      draw(parts, Object.assign({ groundY: 0, groundSize: Math.max(4, Math.ceil(b.radius * 1.5)) }, opts));
      return b;
    }

    return { setCamera, draw, frame, bounds, cam };
  }
  root.Render3D = { makeRenderer };
  if (typeof module !== 'undefined') module.exports = root.Render3D;
})(typeof window !== 'undefined' ? window : globalThis);
