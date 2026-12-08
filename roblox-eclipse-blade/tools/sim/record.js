// Registra cio' che la scena mette nel mondo finto, fotogramma per fotogramma,
// in un formato compatto che l'anteprima (preview.html) sa ridisegnare.
'use strict';
const { Instance } = require('./roblox-mock.js');

const r2 = (v) => Math.round(v * 100) / 100;
const r3 = (v) => Math.round(v * 1000) / 1000;
const colorInt = (c) => (Math.max(0, Math.min(255, Math.round(c.r * 255))) << 16) | (Math.max(0, Math.min(255, Math.round(c.g * 255))) << 8) | Math.max(0, Math.min(255, Math.round(c.b * 255)));

function sampleNum(seq, t) {
  if (typeof seq === 'number') return seq;
  if (!seq || !seq.keys) return 0;
  const k = seq.keys;
  if (t <= k[0].time) return k[0].value;
  for (let i = 1; i < k.length; i++) {
    if (t <= k[i].time) {
      const a = (t - k[i - 1].time) / Math.max(1e-9, k[i].time - k[i - 1].time);
      return k[i - 1].value + (k[i].value - k[i - 1].value) * a;
    }
  }
  return k[k.length - 1].value;
}
function sampleCol(seq, t) {
  if (!seq || !seq.keys) return 0xffffff;
  const k = seq.keys;
  if (t <= k[0].time) return colorInt(k[0].value);
  for (let i = 1; i < k.length; i++) {
    if (t <= k[i].time) {
      const a = (t - k[i - 1].time) / Math.max(1e-9, k[i].time - k[i - 1].time);
      const c0 = k[i - 1].value;
      const c1 = k[i].value;
      return colorInt({ r: c0.r + (c1.r - c0.r) * a, g: c0.g + (c1.g - c0.g) * a, b: c0.b + (c1.b - c0.b) * a });
    }
  }
  return colorInt(k[k.length - 1].value);
}

function create(env, ctx) {
  const frames = [];
  const partDefs = {};
  const emitterRemainder = new Map();
  let emitCursor = 0;

  const worldCF = (inst) => {
    if (inst.className === 'Attachment') return inst.parent && inst.parent.cf ? inst.parent.cf.mulCF(inst.cf) : inst.cf;
    return inst.cf;
  };

  function shapeOf(p) {
    if (p.className === 'WedgePart') return 3;
    if (p.className === 'Part') {
      const s = p.get('Shape').name;
      if (s === 'Ball') return 1;
      if (s === 'Cylinder') return 2;
    }
    return 0;
  }

  function emitterInfo(e, count) {
    const host = e.parent;
    if (!host || !(host.cf || host.className === 'Attachment')) return null;
    const cf = worldCF(host);
    const up = [cf.m[1], cf.m[4], cf.m[7]]; // EmissionDirection = Top -> asse Y dell'host
    const life = e.get('Lifetime');
    const speed = e.get('Speed');
    const spread = e.get('SpreadAngle');
    const acc = e.get('Acceleration');
    const size = e.get('Size');
    const tr = e.get('Transparency');
    const col = e.get('Color');
    const ext = host.isA && host.isA('BasePart') ? host.get('Size') : null;
    return [
      r2(cf.p.x), r2(cf.p.y), r2(cf.p.z), r3(up[0]), r3(up[1]), r3(up[2]), Math.round(count),
      r2(life.min), r2(life.max), r2(speed.min), r2(speed.max), Math.round(Math.max(spread.x, spread.y)),
      r2(acc.x), r2(acc.y), r2(acc.z), r2(e.get('Drag')),
      r2(sampleNum(size, 0)), r2(sampleNum(size, 0.5)), r2(sampleNum(size, 1)),
      r2(sampleNum(tr, 0)), r2(sampleNum(tr, 0.5)), r2(sampleNum(tr, 1)),
      sampleCol(col, 0), sampleCol(col, 1), r2(e.get('LightEmission')),
      ext ? r2(Math.max(ext.x, ext.y, ext.z) / 2) : 0,
    ];
  }

  function guiTree(out) {
    const vw = 1280;
    const vh = 720;
    const walk = (inst, px, py, pw, ph) => {
      for (const c of inst.children) {
        if (!c.isA('GuiObject')) continue;
        if (c.get('Visible') === false) continue;
        const size = c.get('Size');
        const pos = c.get('Position');
        const anchor = c.get('AnchorPoint');
        const w = pw * size.x.s + size.x.o;
        const h = ph * size.y.s + size.y.o;
        const x = px + pw * pos.x.s + pos.x.o - anchor.x * w;
        const y = py + ph * pos.y.s + pos.y.o - anchor.y * h;
        const alpha = 1 - c.get('BackgroundTransparency');
        const corner = c.children.find((k) => k.className === 'UICorner');
        const grad = c.children.find((k) => k.className === 'UIGradient');
        const isText = c.className === 'TextLabel' && c.get('Text') !== '';
        if ((alpha > 0.003 && w > 0.2 && h > 0.2) || isText) {
          const rec = [r2(x + w / 2), r2(y + h / 2), r2(w), r2(h), r2(c.get('Rotation')), colorInt(c.get('BackgroundColor3')), r3(alpha), corner ? 1 : 0, c.get('ZIndex')];
          rec.push(grad ? grad.get('Transparency').keys.map((k) => [r2(k.time), r2(k.value)]) : 0);
          if (isText) rec.push(c.get('Text'), colorInt(c.get('TextColor3')), r3(1 - c.get('TextTransparency')));
          out.push(rec);
        }
        walk(c, x, y, w, h);
      }
    };
    for (const g of ctx.playerGui.children) {
      if (g.className !== 'ScreenGui' || g.name !== 'EclipseBladeImpact' || g.get('Enabled') === false) continue;
      walk(g, 0, 0, vw, vh);
    }
    out.sort((a, b) => a[8] - b[8]);
  }

  function capture(index) {
    const cam = env.camera;
    const q = cam.cf.toQuat();
    const f = { t: r3(env.clock), ct: r3(ctx.choreoTime()), cam: [r3(cam.cf.p.x), r3(cam.cf.p.y), r3(cam.cf.p.z), ...q.map((v) => Math.round(v * 1e5) / 1e5), r2(cam.get('FieldOfView'))] };

    // --- sovrapposizioni (ogni fotogramma)
    const gui = [];
    guiTree(gui);
    if (gui.length) f.gui = gui;
    const cc = [];
    for (const e of env.services.Lighting.children) {
      if (e.className === 'ColorCorrectionEffect' && e.get('Enabled') !== false) cc.push([r3(e.get('Brightness')), r3(e.get('Contrast')), r3(e.get('Saturation')), colorInt(e.get('TintColor'))]);
    }
    if (cc.length) f.cc = cc;

    const all = env.workspace.descendants();
    const hl = [];
    for (const h of all) {
      if (h.className !== 'Highlight' || h.get('Enabled') === false) continue;
      const target = h.props.get('Adornee') || h.parent;
      if (!target) continue;
      const ids = target.descendants().filter((d) => d.isA('BasePart') && d.get('Transparency') < 0.99).map((d) => d.id);
      hl.push([colorInt(h.get('FillColor')), r2(1 - h.get('FillTransparency')), colorInt(h.get('OutlineColor')), r2(1 - h.get('OutlineTransparency')), ids]);
    }
    if (hl.length) f.hl = hl;

    // --- particelle: emissioni a raffica + emettitori continui
    const emits = [];
    for (; emitCursor < env.emits.length; emitCursor++) {
      const e = env.emits[emitCursor];
      if (e.emitter.destroyed || e.count <= 0) continue;
      const info = emitterInfo(e.emitter, e.count);
      if (info) emits.push(info);
    }
    for (const e of all) {
      if (e.className !== 'ParticleEmitter' || e.get('Enabled') === false) continue;
      const rate = e.get('Rate');
      if (!(rate > 0)) continue;
      const acc = (emitterRemainder.get(e) || 0) + rate / 60;
      const n = Math.floor(acc);
      emitterRemainder.set(e, acc - n);
      if (n > 0) {
        const info = emitterInfo(e, n);
        if (info) emits.push(info);
      }
    }
    if (emits.length) f.em = emits;

    // --- mondo (un fotogramma si' e uno no: 30 al secondo)
    if (index % 2 === 1) {
      const parts = [];
      const beams = [];
      const trails = [];
      for (const d of all) {
        if (d.isA('BasePart')) {
          if (d === env.baseplate) continue;
          const tr = d.get('Transparency');
          if (tr >= 0.99) continue;
          if (!partDefs[d.id]) {
            let tag = '';
            if (d.isDescendantOf(ctx.character)) tag = 'A';
            else if (ctx.getDummy() && d.isDescendantOf(ctx.getDummy())) tag = 'T';
            partDefs[d.id] = [shapeOf(d), d.get('Material').name === 'Neon' ? 1 : 0, tag, d.name];
          }
          const s = d.get('Size');
          const qq = d.cf.toQuat();
          parts.push(d.id, r2(s.x), r2(s.y), r2(s.z), r2(d.cf.p.x), r2(d.cf.p.y), r2(d.cf.p.z), r3(qq[0]), r3(qq[1]), r3(qq[2]), r3(qq[3]), colorInt(d.get('Color')), r2(1 - tr));
        } else if (d.className === 'Beam') {
          if (d.get('Enabled') === false) continue;
          const a0 = d.props.get('Attachment0');
          const a1 = d.props.get('Attachment1');
          if (!a0 || !a1 || a0.destroyed || a1.destroyed) continue;
          const c0 = worldCF(a0);
          const c1 = worldCF(a1);
          const k0 = d.get('CurveSize0');
          const k1 = d.get('CurveSize1');
          const tr = d.get('Transparency');
          const col = d.get('Color');
          beams.push([
            r2(c0.p.x), r2(c0.p.y), r2(c0.p.z), r2(c0.p.x + c0.m[0] * k0), r2(c0.p.y + c0.m[3] * k0), r2(c0.p.z + c0.m[6] * k0),
            r2(c1.p.x - c1.m[0] * k1), r2(c1.p.y - c1.m[3] * k1), r2(c1.p.z - c1.m[6] * k1), r2(c1.p.x), r2(c1.p.y), r2(c1.p.z),
            r2(d.get('Width0')), r2(d.get('Width1')), sampleCol(col, 0), sampleCol(col, 0.5), sampleCol(col, 1),
            [0, 0.25, 0.5, 0.75, 1].map((t) => r2(1 - sampleNum(tr, t))),
          ]);
        } else if (d.className === 'Trail') {
          const a0 = d.props.get('Attachment0');
          const a1 = d.props.get('Attachment1');
          if (!a0 || !a1) continue;
          const p0 = worldCF(a0).p;
          const p1 = worldCF(a1).p;
          trails.push([d.id, d.get('Enabled') === false ? 0 : 1, r2(p0.x), r2(p0.y), r2(p0.z), r2(p1.x), r2(p1.y), r2(p1.z), sampleCol(d.get('Color'), 0), sampleCol(d.get('Color'), 1), r2(d.get('Lifetime'))]);
        }
      }
      f.parts = parts;
      if (beams.length) f.beams = beams;
      if (trails.length) f.trails = trails;
    }
    frames.push(f);
  }

  function finish() {
    return { fps: 60, viewport: [1280, 720], partDefs, frames, sounds: env.sounds.map((s) => r3(s.t)), health: env.healthLog.map((h) => [r3(h.t), h.who, Math.round(h.health)]) };
  }

  return { capture, finish };
}

module.exports = { create };
