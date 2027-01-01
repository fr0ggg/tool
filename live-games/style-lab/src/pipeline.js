// Drop-in renderer for the 3D styles (2-8): one scene, one material set, one post shader.
//
//   import { createPipeline } from './pipeline.js';
//   import { idle } from './layout.js';
//   const pipe = createPipeline(canvas);          // canvas gets class "px" for pixelated looks
//   pipe.setStyle(8);                             // house style "PSX ibrido"
//   function frame(ms) { pipe.render(idle(ms / 1000), ms / 1000); requestAnimationFrame(frame); }
//
// pipe.world is the createScene() object (world.buildFigure, world.setDoorOpen, world.M ...).
import * as THREE from '../vendor/three.module.js';
import { makeTextures } from './textures.js';
import { createScene } from './scene3d.js';
import { createPost, createBloom } from './post.js';

export const STYLES = {
  2: { name: 'PS1', w: 240, h: 426, lod: 'low', tex: 'low', snap: [160, 284], affine: 1, vlit: 1,
       fog: [0.19, 0.03, 0.03, 0.055], amb: [0.05, 0.055, 0.075], nd: false },
  3: { name: '3D pixel art', w: 270, h: 480, lod: 'hi', tex: 'low', steps: 5,
       fog: [0.08, 0.04, 0.035, 0.06], amb: [0.07, 0.07, 0.09], nd: true },
  4: { name: '1-bit dither', w: 270, h: 480, lod: 'hi', tex: 'low',
       fog: [0.05, 0, 0, 0], amb: [0.05, 0.05, 0.05], nd: true, fig: 0.3 },
  5: { name: 'VHS', w: 480, h: 854, lod: 'hi', tex: 'hi', display: true,
       fog: [0.1, 0.03, 0.035, 0.05], amb: [0.06, 0.065, 0.08], nd: false },
  6: { name: 'Game Boy 4 colori', w: 160, h: 284, lod: 'hi', tex: 'low',
       fog: [0.04, 0, 0, 0], amb: [0.06, 0.06, 0.06], nd: true, fig: 0.4 },
  7: { name: 'PS2', w: 480, h: 854, lod: 'hi', tex: 'hi', display: true,
       fog: [0.12, 0.13, 0.17, 0.15], amb: [0.06, 0.075, 0.07], nd: true },
  // House style. PS2: depth fog + haze, grain, bloom, smooth characters, green-grey grade, warm lamp.
  // PS1: 128 px unfiltered textures, 15-bit dither, vertex snap only to the pixel grid, 6% affine.
  // Pixel art: hand-pixelled limited-palette textures, 1px outline on characters only.
  8: { name: 'PSX ibrido', w: 360, h: 640, lod: 'hi', tex: 'px', snap: [360, 640], affine: 0.06,
       fog: [0.115, 0.08, 0.105, 0.095], amb: [0.085, 0.1, 0.095], light: 1.3, tone: 1.35, backdrop: 0.75, nd: true,
       charOutline: true, bloom: true, ao: 0.55, spot: 1, lamp: [2.6, 2.15, 1.4], dome: [1.0, 0.92, 0.66],
       fx: true, shadows: true, figure2: true },
};
export const PSX_IBRIDO = STYLES[8];

export function createPipeline(canvas, { outW = 540, outH = 960 } = {}) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, alpha: false, powerPreference: 'high-performance' });
  renderer.setPixelRatio(1);
  const T = makeTextures();
  const world = createScene(T);
  const post = createPost();
  const bloom = createBloom();
  post.u.tBloom.value = bloom.texture;
  const rtOpts = { depthBuffer: true, generateMipmaps: false };
  const rtColor = new THREE.WebGLRenderTarget(4, 4, rtOpts);
  const rtND = new THREE.WebGLRenderTarget(4, 4, { ...rtOpts, magFilter: THREE.NearestFilter, minFilter: THREE.NearestFilter });
  post.u.tColor.value = rtColor.texture;
  post.u.tND.value = rtND.texture;
  const ndClear = new THREE.Color();
  const pipe = { renderer, T, world, post, bloom, STYLES, style: 0, cfg: null, gb: 'verde' };

  // n: style number, or a config object shaped like STYLES[n]; extra: per-game overrides
  pipe.setStyle = (n, extra = {}) => {
    const base = typeof n === 'object' ? n : STYLES[n];
    if (!base) return null;
    const s = { ...base, ...extra };
    pipe.style = typeof n === 'object' ? (n.id || 8) : n; pipe.cfg = s;
    rtColor.setSize(s.w, s.h); rtND.setSize(s.w, s.h);
    rtColor.texture.magFilter = rtColor.texture.minFilter = s.display ? THREE.LinearFilter : THREE.NearestFilter;
    rtColor.texture.needsUpdate = true;
    renderer.setSize(s.display ? outW : s.w, s.display ? outH : s.h, false);
    canvas.classList.toggle('px', !s.display);
    world.applyLook(s);
    post.u.uStyle.value = pipe.style;
    post.u.uRes.value.set(s.w, s.h);
    post.u.uOut.value.set(s.display ? outW : s.w, s.display ? outH : s.h);
    post.u.uTone.value = post.GB[pipe.gb];
    return s;
  };
  pipe.setGB = (name) => { pipe.gb = name; post.u.uTone.value = post.GB[name]; };

  // a: idle(t) (or any object with the same fields); t: seconds
  pipe.render = (a, t) => {
    const s = pipe.cfg;
    world.update(a, s);
    world.setNDPass(false);
    renderer.setRenderTarget(rtColor);
    renderer.setClearColor(0x000000, 1);
    renderer.render(world.scene, world.camera);
    if (s.nd) {
      world.setNDPass(true);
      renderer.setRenderTarget(rtND);
      renderer.setClearColor(s.charOutline ? ndClear.setRGB(0, 0, 1) : ndClear.setRGB(0.5, 0.5, 1), 0);
      renderer.render(world.scene, world.camera);
      world.setNDPass(false);
    }
    if (s.bloom) bloom.render(renderer, rtColor.texture, s.w, s.h);
    post.u.uTime.value = t;
    renderer.setRenderTarget(null);
    renderer.render(post.scene, post.camera);
  };
  return pipe;
}
