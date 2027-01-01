// Builds src/human-base.js from the MakeHuman CC0 base mesh, default skeleton and weights
// (assets/makehuman/, see assets/CREDITS.md): decimates the body to PS2-era density with
// meshoptimizer, merges the 163-bone rig down to the bones the figure animates, keeps 4 weights/vertex.
// Usage: node tools/build-body.js
const fs = require('fs'), path = require('path');
const { MeshoptSimplifier } = require('meshoptimizer');
const A = path.join(__dirname, '..', 'assets', 'makehuman');
const BUDGET = { head: 1350, handL: 430, handR: 430, footL: 110, footR: 110, body: 1900, eye: 36 };

(async () => {
  await MeshoptSimplifier.ready;
  // ---- OBJ
  const V = [], faces = { body: [], eyeL: [], eyeR: [] };
  let g = '';
  for (const line of fs.readFileSync(path.join(A, 'base.obj'), 'utf8').split('\n')) {
    if (line.startsWith('v ')) { const p = line.split(/\s+/); V.push([+p[1], +p[2], +p[3]]); }
    else if (line.startsWith('g ')) g = line.slice(2).trim();
    else if (line.startsWith('f ')) {
      const key = g === 'body' ? 'body' : g === 'helper-l-eye' ? 'eyeL' : g === 'helper-r-eye' ? 'eyeR' : null;
      if (!key) continue;
      const ix = line.trim().split(/\s+/).slice(1).map((s) => parseInt(s) - 1);
      for (let i = 1; i < ix.length - 1; i++) faces[key].push(ix[0], ix[i], ix[i + 1]);
    }
  }
  // ---- skeleton
  const sk = JSON.parse(fs.readFileSync(path.join(A, 'default.mhskel'), 'utf8'));
  const W = JSON.parse(fs.readFileSync(path.join(A, 'default_weights.mhw'), 'utf8')).weights;
  const joint = (n) => { const ids = sk.joints[n]; const c = [0, 0, 0]; for (const i of ids) for (let k = 0; k < 3; k++) c[k] += V[i][k] / ids.length; return c; };
  const KEEP = ['root', 'spine05', 'spine04', 'spine03', 'spine02', 'spine01', 'neck01', 'neck02', 'head'];
  for (const s of ['L', 'R']) {
    KEEP.push(`clavicle.${s}`, `upperarm01.${s}`, `lowerarm01.${s}`, `wrist.${s}`, `upperleg01.${s}`, `lowerleg01.${s}`, `foot.${s}`);
    for (let f = 1; f <= 5; f++) for (let j = 1; j <= 3; j++) KEEP.push(`finger${f}-${j}.${s}`);
  }
  KEEP.push('jaw');                                  // appended last so the older bone indices stay the same
  const keepIdx = new Map(KEEP.map((n, i) => [n, i]));
  const mapTo = (n) => { while (!keepIdx.has(n)) n = sk.bones[n].parent; return n; };
  const bones = KEEP.map((n) => { const b = sk.bones[n]; return { name: n, parent: b.parent ? keepIdx.get(mapTo(b.parent)) : -1, head: joint(b.head), tail: joint(b.tail) }; });
  const marks = {};
  for (const n of ['eye.L', 'eye.R', 'jaw', 'head', 'oris01', 'oris02', 'oris05', 'oris06', 'oris03.L', 'oris03.R', 'oris07.L', 'oris07.R', 'special03', 'neck01', 'toe1-1.L', 'toe1-1.R', 'lowerarm02.L', 'upperarm02.L', 'upperleg02.L', 'lowerleg02.L'])
    if (sk.bones[n]) marks[n] = { head: joint(sk.bones[n].head), tail: joint(sk.bones[n].tail) };
  // ---- weights merged onto kept bones
  const vw = V.map(() => new Map());
  for (const [bn, list] of Object.entries(W)) { if (!sk.bones[bn]) continue; const k = keepIdx.get(mapTo(bn)); for (const [vi, w] of list) vw[vi].set(k, (vw[vi].get(k) || 0) + w); }
  const headB = keepIdx.get('head');
  for (const key of ['eyeL', 'eyeR']) for (const i of faces[key]) vw[i] = new Map([[headB, 1]]);
  const grp = (k) => { const n = KEEP[k]; return n === 'head' || n === 'jaw' ? 'head' : /^(wrist|finger)/.test(n) ? 'hand' + n.slice(-1) : /^foot/.test(n) ? 'foot' + n.slice(-1) : 'body'; };
  const region = V.map((_, i) => { const acc = {}; for (const [k, w] of vw[i]) acc[grp(k)] = (acc[grp(k)] || 0) + w; let best = 'body', bw = 0; for (const r in acc) if (acc[r] > bw) { bw = acc[r]; best = r; } return best; });
  // ---- decimate per region with locked borders so the pieces still join
  const pos = new Float32Array(V.length * 3); V.forEach((p, i) => pos.set(p, i * 3));
  const parts = {};
  for (let i = 0; i < faces.body.length; i += 3) { const t = faces.body.slice(i, i + 3); const cnt = {}; for (const v of t) cnt[region[v]] = (cnt[region[v]] || 0) + 1; const r = Object.keys(cnt).sort((a, b) => cnt[b] - cnt[a])[0]; (parts[r] = parts[r] || []).push(...t); }
  parts.eyeL = faces.eyeL; parts.eyeR = faces.eyeR;
  let out = [];
  for (const [r, idx] of Object.entries(parts)) {
    const target = (BUDGET[r] || BUDGET.eye) * 3;
    const [res] = MeshoptSimplifier.simplify(new Uint32Array(idx), pos, 3, target, 1.0, ['LockBorder']);
    console.log(r.padEnd(6), idx.length / 3, '->', res.length / 3);
    out.push(...res);
  }
  // ---- compact, normalise (feet on y=0, 1.76 m tall, facing +z)
  const used = [...new Set(out)], remap = new Map(used.map((v, i) => [v, i]));
  let y0 = 1e9, y1 = -1e9; for (const v of used) { y0 = Math.min(y0, V[v][1]); y1 = Math.max(y1, V[v][1]); }
  const S = 1.76 / (y1 - y0), N = (p) => [p[0] * S, (p[1] - y0) * S, p[2] * S];
  const P = new Float32Array(used.length * 3), BI = new Uint8Array(used.length * 4), BW = new Float32Array(used.length * 4);
  used.forEach((v, i) => {
    P.set(N(V[v]), i * 3);
    const top = [...vw[v]].sort((a, b) => b[1] - a[1]).slice(0, 4); const sum = top.reduce((s, x) => s + x[1], 0) || 1;
    if (!top.length) top.push([0, 1]);
    top.forEach(([k, w], j) => { BI[i * 4 + j] = k; BW[i * 4 + j] = w / sum; });
  });
  const I = new Uint16Array(out.map((v) => remap.get(v)));
  const eyeSet = { L: new Set(faces.eyeL), R: new Set(faces.eyeR) };
  const EYEF = new Int8Array(used.map((v) => (eyeSet.L.has(v) ? 1 : eyeSet.R.has(v) ? -1 : 0)));
  const b64 = (a) => Buffer.from(a.buffer, a.byteOffset, a.byteLength).toString('base64');
  const r4 = (p) => N(p).map((x) => +x.toFixed(4));
  const data = { bones: bones.map((b) => ({ name: b.name, parent: b.parent, head: r4(b.head), tail: r4(b.tail) })), marks: Object.fromEntries(Object.entries(marks).map(([k, m]) => [k, { head: r4(m.head), tail: r4(m.tail) }])) };
  const js = `// GENERATED by tools/build-body.js, do not edit.
// Human base mesh derived from the MakeHuman base mesh, default skeleton and weights.
// (c) 2020-2021 Data Collection AB, Joel Palmius, Jonas Hauquier. Released under CC0 1.0 Universal.
// Decimated to ${I.length / 3} triangles / ${used.length} vertices, ${bones.length} bones. See assets/CREDITS.md.
const dec = (s, T) => { const b = atob(s), u = new Uint8Array(b.length); for (let i = 0; i < b.length; i++) u[i] = b.charCodeAt(i); return new T(u.buffer); };
export const HUMAN_BASE = {
  bones: ${JSON.stringify(data.bones)},
  marks: ${JSON.stringify(data.marks)},
  positions: dec('${b64(P)}', Float32Array),
  indices: dec('${b64(I)}', Uint16Array),
  boneIndex: dec('${b64(BI)}', Uint8Array),
  boneWeight: dec('${b64(BW)}', Float32Array),
  eye: dec('${b64(EYEF)}', Int8Array),      // +1 / -1 on the vertices of the left / right eyeball
};
`;
  fs.writeFileSync(path.join(__dirname, '..', 'src', 'human-base.js'), js);
  console.log('triangles', I.length / 3, 'verts', used.length, 'bones', bones.length, 'bytes', js.length);
  const B = (n) => data.bones.find((b) => b.name === n);
  for (const n of ['root', 'spine05', 'spine01', 'neck01', 'head', 'clavicle.L', 'upperarm01.L', 'lowerarm01.L', 'wrist.L', 'finger3-1.L', 'upperleg01.L', 'lowerleg01.L', 'foot.L']) console.log(n, JSON.stringify(B(n).head), JSON.stringify(B(n).tail));
  console.log(JSON.stringify(data.marks));
})();
