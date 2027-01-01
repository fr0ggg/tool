// One 3D scene shared by styles 2-7. All meshes use a single custom material whose
// "retro" behaviour (vertex snapping, affine textures, vertex lighting, toon steps, fog)
// is driven by global uniforms, so switching style never rebuilds the scene.
import * as THREE from '../vendor/three.module.js';
import { HW, H, L, Z0, CAM_Y, FOV, DOOR, SIDE, LAMP_Z, FIG_Z, LANTERN } from './layout.js';
import { buildFigure as buildFigureRaw, FIGURE_PRESETS } from './figure.js';

const LIGHT_GLSL = /* glsl */`
uniform vec3 uL1Pos, uL1Col, uL2Pos, uL2Col, uAmbient, uDownVS;
uniform float uL2Spot;
vec3 lightAt(vec3 p, vec3 n){
  vec3 d1 = uL1Pos - p; float r1 = length(d1);
  vec3 d2 = uL2Pos - p; float r2 = length(d2);
  float a = max(dot(n, d1 / r1), 0.0) * 0.65 + 0.35;
  float b = max(dot(n, d2 / r2), 0.0) * 0.75 + 0.25;
  // optional downward spot shape for the ceiling lamp (gives a pool of light on the floor)
  float sp = mix(1.0, max(smoothstep(0.3, 0.85, dot(-d2 / r2, uDownVS)), 0.07), uL2Spot);
  return uAmbient + uL1Col * a / (1.0 + 0.16 * r1 * r1) + uL2Col * b * sp / (1.0 + 0.9 * r2 * r2);
}`;

const VERT = /* glsl */`
uniform vec2 uSnap;
varying vec2 vUv; varying vec3 vUvA; varying vec3 vN; varying vec3 vP; varying vec3 vL; varying vec3 vW; varying vec3 vNW;
${LIGHT_GLSL}
void main(){
  vW = (modelMatrix * vec4(position, 1.0)).xyz;
  vNW = mat3(modelMatrix) * normal;
  vec4 mv = modelViewMatrix * vec4(position, 1.0);
  vP = mv.xyz;
  vN = normalize(normalMatrix * normal);
  gl_Position = projectionMatrix * mv;
  if (uSnap.x > 0.0) {            // PS1: snap vertices to a coarse screen grid
    vec3 ndc = gl_Position.xyz / gl_Position.w;
    ndc.xy = floor(ndc.xy * uSnap * 0.5 + 0.5) / (uSnap * 0.5);
    gl_Position.xyz = ndc * gl_Position.w;
  }
  vUv = uv;
  vUvA = vec3(uv * gl_Position.w, gl_Position.w);   // for affine (non perspective-correct) mapping
  vL = lightAt(vP, vN);
}`;

const FRAG = /* glsl */`
uniform sampler2D map;
uniform vec3 uColor, uEmissive, uFogCol;
uniform float uMul, uOpacity, uAffine, uVertexLit, uSteps, uFogDen, uFar, uFogMul;
uniform int uPass, uCharOnly;
uniform float uAO, uIsChar, uTone;
uniform vec3 uRoom;
varying vec2 vUv; varying vec3 vUvA; varying vec3 vN; varying vec3 vP; varying vec3 vL; varying vec3 vW; varying vec3 vNW;
// fake ambient occlusion for a box-shaped room (half width, height, length): darkens
// every surface near the junction with another one. Pure maths, no extra pass.
float roomAO(vec3 w, vec3 nw){
  float ao = 1.0, d;
  vec3 an = abs(nw);                      // a surface is never darkened by the wall it lies on
  if (an.x < 0.7) { d = uRoom.x - abs(w.x); if (d > 0.0) ao *= mix(1.0 - uAO, 1.0, smoothstep(0.0, 0.34, d)); }
  if (an.y < 0.7) { d = w.y;            if (d > 0.0) ao *= mix(1.0 - uAO, 1.0, smoothstep(0.0, 0.26, d));
                    d = uRoom.y - w.y;  if (d > 0.0) ao *= mix(1.0 - uAO * 0.8, 1.0, smoothstep(0.0, 0.3, d)); }
  if (an.z < 0.7) { d = w.z + uRoom.z;  if (d > 0.0) ao *= mix(1.0 - uAO, 1.0, smoothstep(0.0, 0.34, d)); }
  return ao;
}
${LIGHT_GLSL}
void main(){
  vec3 n = normalize(vN);
  if (uPass == 1) {               // normal + packed linear depth, used for outlines / haze
    float d = clamp(-vP.z / uFar, 0.0, 0.999);
    vec2 nn = n.xy * 0.5 + 0.5;
    if (uCharOnly == 1 && uIsChar < 0.5) nn = vec2(0.0);   // rg = 0 marks "not a character"
    gl_FragColor = vec4(nn, floor(d * 255.0) / 255.0, fract(d * 255.0));
    return;
  }
  vec2 uv = mix(vUv, vUvA.xy / vUvA.z, uAffine);
  vec4 tex = texture2D(map, uv);
  vec3 light = mix(lightAt(vP, n), vL, uVertexLit);
  if (uAO > 0.0) light *= roomAO(vW, normalize(vNW));
  if (uSteps > 0.0) {             // stepped / toon shading
    float l = max(light.r, max(light.g, light.b));
    float q = (floor(min(l, 1.2) * uSteps) + 0.5) / uSteps;
    light *= q / max(l, 1e-4);
  }
  vec3 c = tex.rgb * (uColor * light + uEmissive) * uMul;
  if (uTone > 0.0) c = 1.0 - exp(-c * uTone);     // soft highlight roll-off so close lights do not clip
  float dist = length(vP);
  float f = 1.0 - exp(-pow(uFogDen * dist, 2.0));
  c = mix(c, uFogCol, f * uFogMul);
  gl_FragColor = vec4(c, tex.a * uOpacity);
}`;

export function createScene(T) {
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(FOV, 9 / 16, 0.08, 14);
  scene.add(camera);

  // uniforms shared by every material
  const G = {
    uSnap: { value: new THREE.Vector2(0, 0) }, uAffine: { value: 0 }, uVertexLit: { value: 0 },
    uSteps: { value: 0 }, uFogDen: { value: 0.1 }, uFogCol: { value: new THREE.Color(0, 0, 0) },
    uFar: { value: 12 }, uPass: { value: 0 }, uFigMul: { value: 1 },
    uTone: { value: 0 }, uAO: { value: 0 }, uRoom: { value: new THREE.Vector3(HW, H, L) }, uCharOnly: { value: 0 },
    uL2Spot: { value: 0 }, uDownVS: { value: new THREE.Vector3(0, -1, 0) },
    uL1Pos: { value: new THREE.Vector3() }, uL1Col: { value: new THREE.Color() },
    uL2Pos: { value: new THREE.Vector3() }, uL2Col: { value: new THREE.Color() },
    uAmbient: { value: new THREE.Color() },
  };
  const mats = [];
  function M(tex, color = 0xffffff, o = {}) {
    const m = new THREE.ShaderMaterial({
      vertexShader: VERT, fragmentShader: FRAG,
      uniforms: {
        ...G,
        map: { value: T[tex].low },
        uColor: { value: new THREE.Color(color) },
        uEmissive: { value: new THREE.Color(o.emissive || 0) },
        uOpacity: { value: o.opacity ?? 1 },
        uFogMul: { value: o.fog ?? 1 },
        uMul: o.fig ? G.uFigMul : { value: 1 },
        uIsChar: { value: o.char ? 1 : 0 },
      },
      transparent: !!o.transparent, depthWrite: !o.transparent, side: o.side ?? THREE.FrontSide,
    });
    m.userData.tex = tex;
    mats.push(m);
    return m;
  }
  const col = (r, g, b) => new THREE.Color().setRGB(r, g, b);

  const mt = {
    wall: M('wall'), carpet: M('carpet'), ceiling: M('ceiling'),
    wood: M('wood'), frame: M('wood', col(0.55, 0.5, 0.45)), doorA: M('doorA'), doorB: M('doorB'),
    endDoor: M('wood', col(0.8, 0.86, 0.8)),
    brass: M('white', col(0.75, 0.6, 0.3)),
    glass: M('frost', 0xffffff, { transparent: true, opacity: 1, emissive: col(0.16, 0.18, 0.17) }),
    backdrop: M('backdrop', 0x000000, { emissive: col(1, 1, 1), fog: 0.25 }),
    exit: M('exit', col(0.3, 0.3, 0.3), { emissive: col(0.8, 0.95, 0.8), fog: 0.3 }),
    exitBox: M('white', col(0.1, 0.25, 0.14)),
    lampDome: M('white', col(0.5, 0.5, 0.45), { emissive: col(0.8, 0.85, 0.72), fog: 0.3 }),
    lampBase: M('white', col(0.35, 0.33, 0.28)),
    red: M('white', col(0.75, 0.1, 0.08)), black: M('white', col(0.06, 0.06, 0.06)),
    radiator: M('white', col(0.72, 0.7, 0.62)),
    cloth: M('cloth', col(0.36, 0.42, 0.5), { emissive: col(0.05, 0.06, 0.075), fig: true, char: true }), trousers: M('cloth', col(0.2, 0.19, 0.2)),
    skin: M('white', col(0.8, 0.66, 0.58), { emissive: col(0.2, 0.16, 0.14), fig: true, char: true }), hair: M('white', col(0.1, 0.08, 0.07), { fig: true, char: true }),
    eye: M('white', col(0.1, 0.1, 0.1), { emissive: col(0.62, 0.66, 0.6) }),
    mouth: M('white', col(0.12, 0.06, 0.06)),
    metal: M('white', col(0.1, 0.09, 0.08), { emissive: col(0.035, 0.03, 0.025) }),
    flame: M('white', 0x000000, { emissive: col(1.5, 1.05, 0.5), fog: 0 }),
    concrete: M('ceiling', col(0.55, 0.58, 0.56)), mat: M('cloth', col(0.36, 0.33, 0.24)),
    pot: M('white', col(0.45, 0.25, 0.16)), leaf: M('white', col(0.2, 0.3, 0.16)), cream: M('white', col(0.7, 0.68, 0.58)),
    led: M('white', 0x000000, { emissive: col(1.2, 0.12, 0.08), fog: 0.2 }), hanger: M('white', col(0.6, 0.12, 0.1)),
    picture: M('backdrop', col(0.35, 0.4, 0.32)), shoe: M('white', col(0.09, 0.07, 0.06)),
  };

  function build(lod) {
    const hi = lod === 'hi';
    const RS = hi ? 20 : 6;           // radial segments
    const g = new THREE.Group();
    const finish = (geo) => {
      if (!hi) { geo = geo.toNonIndexed(); geo.computeVertexNormals(); }   // faceted low-poly
      return geo;
    };
    const add = (geo, mat, parent = g) => { const m = new THREE.Mesh(finish(geo), mat); parent.add(m); return m; };
    const seg = (len) => Math.max(1, Math.round(len / 0.45));
    // rectangle in a plane; uv taken from world metres via fn(a,b)
    function rect(axis, c, a0, a1, b0, b1, mat, uvfn) {
      const w = a1 - a0, h = b1 - b0;
      const geo = new THREE.PlaneGeometry(w, h, seg(w), seg(h));
      const p = geo.attributes.position, uv = geo.attributes.uv;
      for (let i = 0; i < p.count; i++) {
        const a = p.getX(i) + (a0 + a1) / 2, b = p.getY(i) + (b0 + b1) / 2;
        const [u, v] = uvfn(a, b); uv.setXY(i, u, v);
      }
      const m = add(geo, mat);
      if (axis === 'z') m.position.set((a0 + a1) / 2, (b0 + b1) / 2, c);                    // faces +z, a=x b=y
      if (axis === 'xl') { m.rotation.y = Math.PI / 2; m.position.set(c, (b0 + b1) / 2, -(a0 + a1) / 2); }   // left wall, a=dist
      if (axis === 'xr') { m.rotation.y = -Math.PI / 2; m.position.set(c, (b0 + b1) / 2, -(a0 + a1) / 2); }  // right wall
      if (axis === 'yf') { m.rotation.x = -Math.PI / 2; m.position.set((a0 + a1) / 2, c, -(b0 + b1) / 2); }  // floor, a=x b=dist
      if (axis === 'yc') { m.rotation.x = Math.PI / 2; m.position.set((a0 + a1) / 2, c, -(b0 + b1) / 2); }   // ceiling
      return m;
    }
    const box = (w, h, d, x, y, z, mat, parent = g) => { const m = add(new THREE.BoxGeometry(w, h, d), mat, parent); m.position.set(x, y, z); return m; };
    const wallUV = (a, b) => [a, b / H];
    const woodUV = (a, b) => [a * 1.3, b * 0.6];

    // ---- corridor shell
    rect('yf', 0, -HW, HW, Z0, L, mt.carpet, (a, b) => [(a + HW) / (2 * HW), b / (2 * HW)]);
    rect('yc', H, -HW, HW, Z0, L, mt.ceiling, (a, b) => [a + HW, b]);
    rect('xl', -HW, Z0, L, 0, H, mt.wall, (a, b) => [-a, b / H]);
    rect('xr', HW, Z0, L, 0, H, mt.wall, wallUV);
    // end wall around the door
    rect('z', -L, -HW, -DOOR.hw, 0, H, mt.wall, wallUV);
    rect('z', -L, DOOR.hw, HW, 0, H, mt.wall, wallUV);
    rect('z', -L, -DOOR.hw, DOOR.hw, DOOR.h, H, mt.wall, wallUV);

    // ---- end door (stairwell fire door) with frosted wired-glass window
    const D = DOOR, zd = -L + 0.005;
    const leafStart = g.children.length;
    rect('z', zd, -D.hw, -D.winHW, 0, D.h, mt.endDoor, woodUV);
    rect('z', zd, D.winHW, D.hw, 0, D.h, mt.endDoor, woodUV);
    rect('z', zd, -D.winHW, D.winHW, 0, D.winY0, mt.endDoor, woodUV);
    rect('z', zd, -D.winHW, D.winHW, D.winY1, D.h, mt.endDoor, woodUV);
    // architrave
    box(0.08, D.h + 0.08, 0.06, -D.hw - 0.04, (D.h + 0.08) / 2, -L + 0.03, mt.frame).userData.fixed = true;
    box(0.08, D.h + 0.08, 0.06, D.hw + 0.04, (D.h + 0.08) / 2, -L + 0.03, mt.frame).userData.fixed = true;
    box(2 * D.hw + 0.16, 0.08, 0.06, 0, D.h + 0.04, -L + 0.03, mt.frame).userData.fixed = true;
    // window beading
    const bw = 0.03;
    box(bw, D.winY1 - D.winY0, 0.03, -D.winHW, (D.winY0 + D.winY1) / 2, -L + 0.02, mt.frame);
    box(bw, D.winY1 - D.winY0, 0.03, D.winHW, (D.winY0 + D.winY1) / 2, -L + 0.02, mt.frame);
    box(2 * D.winHW + bw, bw, 0.03, 0, D.winY0, -L + 0.02, mt.frame);
    box(2 * D.winHW + bw, bw, 0.03, 0, D.winY1, -L + 0.02, mt.frame);
    // kick plate + lever handle
    box(2 * D.hw - 0.12, 0.22, 0.01, 0, 0.14, -L + 0.012, mt.brass);
    box(0.045, 0.16, 0.012, D.hw - 0.075, 0.93, -L + 0.014, mt.brass);
    box(0.13, 0.024, 0.024, D.hw - 0.12, 0.95, -L + 0.05, mt.brass);
    // glass + lit stairwell behind it
    const glass = rect('z', -L - 0.02, -D.winHW, D.winHW, D.winY0, D.winY1, mt.glass, (a, b) => [a * 2.2, b * 2.2]);
    glass.userData.noND = true;
    glass.renderOrder = 5;
    // everything that swings with the door goes into a group hinged on the left jamb
    const leaf = new THREE.Group(); leaf.position.set(-D.hw, 0, -L); g.add(leaf);
    for (const m of g.children.slice(leafStart)) if (m !== leaf && !m.userData.fixed) leaf.attach(m);
    // stairwell landing behind the door
    rect('yf', -0.002, -1.6, 1.6, L, L + 1.4, mt.concrete, (a, b) => [a, b]);
    rect('z', -L - 1.4, -2.2, 2.2, -0.4, 3.4, mt.backdrop, (a, b) => [(a + 2.2) / 4.4, (b + 0.4) / 3.8]);

    // ---- exit sign above the end door (pictogram only)
    box(0.42, 0.2, 0.05, 0, 2.37, -L + 0.06, mt.exitBox);
    rect('z', -L + 0.087, -0.2, 0.2, 2.28, 2.46, mt.exit, (a, b) => [(a + 0.2) / 0.4, (b - 2.28) / 0.18 * 0.82 + 0.09]);

    // ---- side doors with number plates
    function sideDoor(side, zc, mat) {
      const s = side === 'l' ? -1 : 1, x = s * (HW - 0.012), z0 = zc - SIDE.w / 2, z1 = zc + SIDE.w / 2;
      rect(side === 'l' ? 'xl' : 'xr', x, z0, z1, 0, SIDE.h, mat,
        (a, b) => [s < 0 ? 1 - (a - z0) / SIDE.w : (a - z0) / SIDE.w, b / SIDE.h]);
      const fx = s * (HW - 0.025);
      box(0.05, SIDE.h + 0.07, 0.07, fx, (SIDE.h + 0.07) / 2, -z0 + 0.035, mt.frame);
      box(0.05, SIDE.h + 0.07, 0.07, fx, (SIDE.h + 0.07) / 2, -z1 - 0.035, mt.frame);
      box(0.05, 0.07, SIDE.w + 0.14, fx, SIDE.h + 0.035, -zc, mt.frame);
      const k = add(new THREE.SphereGeometry(0.035, hi ? 12 : 5, hi ? 8 : 4), mt.brass);
      k.position.set(s * (HW - 0.06), 1.0, -(z1 - 0.09));
    }
    sideDoor('l', SIDE.leftZ, mt.doorA);
    sideDoor('r', SIDE.rightZ, mt.doorB);

    // ---- ceiling lamp (flush dome)
    const base = add(new THREE.CylinderGeometry(0.19, 0.19, 0.03, hi ? 24 : 8), mt.lampBase);
    base.position.set(0, H - 0.015, -LAMP_Z);
    const dome = add(new THREE.SphereGeometry(0.17, hi ? 24 : 8, hi ? 10 : 3, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2), mt.lampDome);
    dome.scale.y = 0.5; dome.position.set(0, H - 0.03, -LAMP_Z);

    // ---- fire extinguisher on the right wall
    const ex = new THREE.Group(); ex.position.set(HW - 0.1, 0, -2.45); g.add(ex);
    const cyl = add(new THREE.CylinderGeometry(0.075, 0.075, 0.42, RS), mt.red, ex); cyl.position.y = 0.98;
    const top = add(new THREE.SphereGeometry(0.075, RS, hi ? 8 : 3, 0, Math.PI * 2, 0, Math.PI / 2), mt.red, ex); top.position.y = 1.19;
    box(0.05, 0.07, 0.05, 0, 1.29, 0, mt.black, ex);
    box(0.03, 0.02, 0.13, 0, 1.33, 0.03, mt.black, ex);
    box(0.02, 0.26, 0.02, -0.05, 1.12, 0.085, mt.black, ex);
    box(0.02, 0.12, 0.17, 0.085, 0.98, 0, mt.black, ex);   // wall bracket

    // ---- radiator on the left wall, past the left door
    const rad = new THREE.Group(); rad.position.set(-HW + 0.06, 0, -3.72); g.add(rad);
    for (let i = 0; i < 8; i++) box(0.09, 0.55, 0.055, 0, 0.47, -0.28 + i * 0.08, mt.radiator, rad);
    box(0.03, 0.03, 0.78, 0, 0.16, 0, mt.radiator, rad);
    box(0.03, 0.03, 0.14, 0, 0.72, 0.42, mt.radiator, rad);

    // ---- lived-in details
    box(0.42, 0.014, 0.6, -HW + 0.26, 0.007, -SIDE.leftZ, mt.mat);                       // doormat
    for (const dz of [0, 0.13]) {                                                       // shoes left outside a room
      const sh = box(0.26, 0.07, 0.095, HW - 0.2, 0.035, -SIDE.rightZ + 0.2 + dz, mt.shoe); sh.rotation.y = 0.12 - dz;
      box(0.1, 0.05, 0.09, HW - 0.13, 0.085, -SIDE.rightZ + 0.2 + dz, mt.shoe).rotation.y = 0.12 - dz;
    }
    const hg = box(0.012, 0.2, 0.08, -HW + 0.075, 0.9, -(SIDE.leftZ + SIDE.w / 2 - 0.09), mt.hanger); hg.rotation.x = 0.06;   // door hanger
    const pot = add(new THREE.CylinderGeometry(0.1, 0.075, 0.2, hi ? 16 : 6), mt.pot); pot.position.set(HW - 0.14, 0.1, -L + 0.16);
    for (let i = 0; i < 7; i++) {                                                       // tired plant
      const lf = add(new THREE.ConeGeometry(0.035, 0.5 + (i % 3) * 0.12, hi ? 6 : 4), mt.leaf);
      const a = i * 0.9; lf.position.set(HW - 0.14 + Math.cos(a) * 0.06, 0.42 + (i % 3) * 0.05, -L + 0.16 + Math.sin(a) * 0.06);
      lf.rotation.set(Math.sin(a) * 0.35, 0, -Math.cos(a) * 0.35);
    }
    box(0.075, 0.075, 0.012, HW - 0.12, 1.2, -L + 0.006, mt.cream);                      // light switch
    box(0.02, 0.03, 0.008, HW - 0.12, 1.2, -L + 0.016, mt.lampBase);
    box(0.2, 0.28, 0.02, -HW + 0.125, 1.5, -L + 0.01, mt.frame);                         // small framed print
    rect('z', -L + 0.022, -HW + 0.045, -HW + 0.205, 1.38, 1.62, mt.picture, (a, b) => [a * 2.0, b * 0.8]);
    const sd = add(new THREE.CylinderGeometry(0.065, 0.075, 0.035, hi ? 16 : 6), mt.cream); sd.position.set(0.25, H - 0.018, -3.55);   // smoke detector
    box(0.012, 0.012, 0.012, 0.25, H - 0.04, -3.5, mt.led);

    // ---- the person behind the glass: ordinary clothes, slightly wrong proportions
    const fig = new THREE.Group(); fig.position.set(-0.03, 0, -L - FIG_Z); g.add(fig);
    const V = (x, y, z) => new THREE.Vector3(x, y, z);
    const limb = (a, b, r, mat, parent) => {
      const d = b.clone().sub(a);
      const m = add(new THREE.CylinderGeometry(r * 0.9, r, d.length(), RS), mat, parent);
      m.position.copy(a).addScaledVector(d, 0.5);
      m.quaternion.setFromUnitVectors(V(0, 1, 0), d.clone().normalize());
      return m;
    };
    const ball = (p, r, mat, parent, sx = 1, sy = 1, sz = 1) => {
      const m = add(new THREE.SphereGeometry(r, hi ? 20 : 7, hi ? 14 : 5), mat, parent);
      m.position.copy(p); m.scale.set(sx, sy, sz); return m;
    };
    const chest = new THREE.Group(); fig.add(chest);
    const torso = add(new THREE.CylinderGeometry(0.195, 0.16, 0.62, hi ? 20 : 7), mt.cloth, chest);
    torso.position.y = 1.13; torso.scale.set(1.3, 1, 0.62);
    ball(V(0.2, 1.385, 0), 0.082, mt.cloth, chest); ball(V(-0.2, 1.385, 0), 0.082, mt.cloth, chest);
    const legs = add(new THREE.CylinderGeometry(0.15, 0.13, 0.84, RS), mt.trousers, fig);
    legs.position.y = 0.42; legs.scale.set(1.25, 1, 0.6);
    // head: pivots at the base of a neck that is a little too long
    const neck = new THREE.Group(); neck.position.set(0, 1.43, 0); chest.add(neck);
    limb(V(0, -0.03, 0), V(0, 0.15, 0), 0.056, mt.skin, neck);
    ball(V(0, 0.245, 0), 0.118, mt.skin, neck, 0.9, 1.15, 0.98);
    const hair = add(new THREE.SphereGeometry(0.126, hi ? 20 : 7, hi ? 10 : 4, 0, Math.PI * 2, 0, Math.PI * 0.5), mt.hair, neck);
    hair.position.set(0, 0.275, -0.028); hair.scale.set(0.93, 1.0, 1.02); hair.rotation.x = -0.5;
    const eyes = [ball(V(0.04, 0.255, 0.1), 0.015, mt.eye, neck), ball(V(-0.04, 0.255, 0.1), 0.015, mt.eye, neck)];
    box(0.08, 0.008, 0.012, 0, 0.178, 0.108, mt.mouth, neck);   // mouth, a touch too wide
    // raised arm (knocking) - forearm pivots at the elbow
    const S = V(0.22, 1.4, 0), E = V(0.37, 1.17, 0.1);
    limb(S, E, 0.055, mt.cloth, chest); ball(E, 0.055, mt.cloth, chest);
    const fore = new THREE.Group(); fore.position.copy(E); chest.add(fore);
    limb(V(0, 0, 0), V(-0.06, 0.5, 0.13), 0.048, mt.cloth, fore);
    limb(V(-0.06, 0.5, 0.13), V(-0.065, 0.56, 0.14), 0.034, mt.skin, fore);
    ball(V(-0.068, 0.61, 0.15), 0.052, mt.skin, fore, 1, 1.1, 0.9);
    // hanging arm, slightly too long
    limb(V(-0.22, 1.4, 0), V(-0.28, 1.06, 0.02), 0.055, mt.cloth, chest);
    limb(V(-0.28, 1.06, 0.02), V(-0.27, 0.66, 0.05), 0.048, mt.cloth, chest);
    ball(V(-0.27, 0.6, 0.05), 0.05, mt.skin, chest);

    // ---- hand lantern, attached to the camera
    const lan = new THREE.Group(); lan.position.set(...LANTERN);
    const ladd = (geo, mat, y) => { const m = add(geo, mat, lan); m.position.y = y; return m; };
    ladd(new THREE.CylinderGeometry(0.06, 0.07, 0.035, hi ? 20 : 6), mt.metal, 0);
    ladd(new THREE.CylinderGeometry(0.043, 0.048, 0.12, hi ? 20 : 6), mt.flame, 0.075);
    ladd(new THREE.ConeGeometry(0.068, 0.055, hi ? 20 : 6), mt.metal, 0.162);
    for (let i = 0; i < 4; i++) {
      const a = i * Math.PI / 2 + 0.4;
      box(0.008, 0.125, 0.008, Math.cos(a) * 0.054, 0.077, Math.sin(a) * 0.054, mt.metal, lan);
    }
    const ring = ladd(new THREE.TorusGeometry(0.05, 0.006, hi ? 8 : 4, hi ? 24 : 8), mt.metal, 0.225);
    ring.rotation.y = 0.5;
    camera.add(lan);

    return { group: g, lantern: lan, fig, chest, neck, fore, eyes, glass, leaf };
  }

  const lods = { low: build('low'), hi: build('hi') };
  scene.add(lods.low.group, lods.hi.group);
  const lampWorld = new THREE.Vector3(0, H - 0.22, -LAMP_Z);

  function setLod(lod) {
    for (const k in lods) { lods[k].group.visible = k === lod; lods[k].lantern.visible = k === lod; }
  }
  function setTex(lod) { for (const m of mats) { const t = T[m.userData.tex]; if (t) m.uniforms.map.value = t[lod] || t.low; } }
  const noND = [];                       // extra objects hidden in the normal/depth pass (shadow decals...)
  function setNDPass(on) {
    G.uPass.value = on ? 1 : 0;
    for (const k in lods) lods[k].glass.visible = !on;
    for (const m of noND) m.visible = !on;
    fx.visible = !on && fxOn;
  }

  // ---- v2 additions (style 8 "PSX ibrido") -------------------------------------------------
  // light cone + drifting dust under the ceiling lamp (additive, cheap)
  const fx = new THREE.Group(); fx.visible = false; scene.add(fx);
  let fxOn = false;
  const fxU = { uInt: { value: 1 }, uTime: { value: 0 } };
  const cone = new THREE.Mesh(new THREE.CylinderGeometry(0.1, 0.95, 2.45, 24, 1, true), new THREE.ShaderMaterial({
    uniforms: fxU, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
    vertexShader: 'varying vec2 vUv; varying float vF; void main(){ vUv = uv; vec4 mv = modelViewMatrix * vec4(position, 1.0); vec3 n = normalize(normalMatrix * normal); vF = abs(dot(n, normalize(-mv.xyz))); gl_Position = projectionMatrix * mv; }',
    fragmentShader: 'uniform float uInt; varying vec2 vUv; varying float vF; void main(){ float a = pow(vUv.y, 1.6) * pow(vF, 2.0) * 0.14 * uInt; gl_FragColor = vec4(vec3(1.0, 0.93, 0.72) * a, 1.0); }',
  }));
  cone.position.set(0, H - 0.06 - 1.225, -LAMP_Z); fx.add(cone);
  { const N = 90, pos = new Float32Array(N * 3), seed = new Float32Array(N);
    for (let i = 0; i < N; i++) {
      const r = Math.sqrt(((i * 0.618) % 1)) * 0.8, an = i * 2.399;
      pos[i * 3] = Math.cos(an) * r; pos[i * 3 + 1] = ((i * 0.377) % 1) * 2.3; pos[i * 3 + 2] = Math.sin(an) * r; seed[i] = (i * 0.7548) % 1;
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3)); geo.setAttribute('aSeed', new THREE.BufferAttribute(seed, 1));
    const dust = new THREE.Points(geo, new THREE.ShaderMaterial({
      uniforms: fxU, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
      vertexShader: `attribute float aSeed; uniform float uTime; varying float vA;
        void main(){ vec3 p = position;
          p.x += sin(uTime * 0.21 + aSeed * 40.0) * 0.07; p.z += cos(uTime * 0.17 + aSeed * 60.0) * 0.07;
          p.y = mod(position.y - uTime * 0.02 * (0.4 + aSeed), 2.3) + 0.1;
          float coneR = mix(0.9, 0.12, p.y / 2.5);
          vA = smoothstep(coneR, coneR * 0.55, length(p.xz)) * (0.45 + 0.55 * sin(uTime * (0.6 + aSeed) + aSeed * 90.0));
          gl_PointSize = aSeed > 0.8 ? 2.0 : 1.0;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0); }`,
      fragmentShader: 'uniform float uInt; varying float vA; void main(){ gl_FragColor = vec4(vec3(1.0, 0.92, 0.7) * max(vA, 0.0) * 0.55 * uInt, 1.0); }',
    }));
    dust.position.set(0, 0, -LAMP_Z); dust.frustumCulled = false; fx.add(dust); }
  // fake shadows for the fixed props (decals); figures bring their own
  const decals = new THREE.Group(); decals.visible = false; scene.add(decals);
  function addBlobShadow(x, y, z, w, d, opacity = 0.6, axis = 'floor') {
    const m = M('shadow', 0x000000, { transparent: true, opacity, fog: 0.3 });
    m.polygonOffset = true; m.polygonOffsetFactor = -2; m.polygonOffsetUnits = -2;
    const q = new THREE.Mesh(new THREE.PlaneGeometry(w, d), m);
    if (axis === 'floor') q.rotation.x = -Math.PI / 2; else if (axis === 'xl') q.rotation.y = Math.PI / 2; else if (axis === 'xr') q.rotation.y = -Math.PI / 2;
    q.position.set(x, y, z); q.renderOrder = 2; noND.push(q); decals.add(q);
    return q;
  }
  addBlobShadow(-HW + 0.2, 0.004, -3.72, 0.5, 1.05, 0.7);                      // under the radiator
  addBlobShadow(HW - 0.004, 0.93, -2.4, 0.5, 0.75, 0.55, 'xr');                // extinguisher on the wall
  addBlobShadow(HW - 0.16, 0.004, -L + 0.18, 0.5, 0.5, 0.7);                   // plant pot
  addBlobShadow(HW - 0.2, 0.004, -SIDE.rightZ + 0.27, 0.5, 0.4, 0.6);          // shoes
  addBlobShadow(0, 0.004, -L + 0.12, 2 * DOOR.hw + 0.3, 0.42, 0.55);           // door threshold

  // parametric people: world.buildFigure(opts) -> { group, update(idle), ... }
  const buildFigure = (opts) => buildFigureRaw(opts, { M, T, noND });
  let figure2 = null, doorOpen = false, fig2On = false;
  function setFigure(opts) {
    if (figure2) figure2.dispose();
    figure2 = buildFigure(opts);
    scene.add(figure2.group);
    placeFigure();
    setTex(currentTex);
    return figure2;
  }
  function placeFigure() {
    if (!figure2) return;
    figure2.group.position.set(-0.03, 0, doorOpen ? -L - 0.16 : -L - FIG_Z);
    if (figure2.parts.shadow) figure2.parts.shadow.visible = doorOpen;   // a closed door blocks the stairwell light
  }
  function setDoorOpen(open) {
    doorOpen = !!open;
    for (const k in lods) lods[k].leaf.rotation.y = doorOpen ? 1.72 : 0;
    placeFigure();
  }
  let currentTex = 'low';
  const _setTex = setTex;
  const setTex2 = (lod) => { currentTex = lod; _setTex(lod); };
  // one call to apply a whole look (see STYLES in pipeline.js)
  function applyLook(cfg) {
    setLod(cfg.lod || 'hi'); setTex2(cfg.tex || 'low');
    G.uSnap.value.set(...(cfg.snap || [0, 0]));
    G.uAffine.value = cfg.affine || 0; G.uVertexLit.value = cfg.vlit || 0; G.uSteps.value = cfg.steps || 0;
    G.uFogDen.value = cfg.fog[0]; G.uFogCol.value.setRGB(cfg.fog[1], cfg.fog[2], cfg.fog[3]);
    G.uAmbient.value.setRGB(...cfg.amb);
    G.uFigMul.value = cfg.fig ?? 1;
    G.uTone.value = cfg.tone || 0; G.uAO.value = cfg.ao || 0; G.uL2Spot.value = cfg.spot || 0; G.uCharOnly.value = cfg.charOutline ? 1 : 0;
    fxOn = !!cfg.fx; fx.visible = fxOn; decals.visible = !!cfg.shadows;
    fig2On = !!cfg.figure2;
    if (fig2On && !figure2) setFigure(FIGURE_PRESETS.collo);
    if (figure2) figure2.group.visible = fig2On;
    for (const k in lods) lods[k].fig.visible = !fig2On;
  }
  const _down = new THREE.Vector3();

  function update(a, cfg) {
    const cz = cfg.camZ ?? 0;
    camera.position.set(a.camX, CAM_Y + a.camY + (cfg.camDY ?? 0), cz);
    camera.rotation.set(cfg.camPitch ?? 0, a.camYaw, a.camRoll);
    camera.updateMatrixWorld();
    const li = cfg.light ?? 1;
    G.uL1Pos.value.set(LANTERN[0], LANTERN[1] + 0.09, LANTERN[2]);
    G.uL1Col.value.setRGB(1.5 * a.flick * li, 1.02 * a.flick * li, 0.58 * a.flick * li);
    G.uL2Pos.value.copy(lampWorld).applyMatrix4(camera.matrixWorldInverse);
    const l2 = cfg.lamp ?? [0.5, 0.6, 0.5];
    G.uL2Col.value.setRGB(l2[0] * a.lamp * li, l2[1] * a.lamp * li, l2[2] * a.lamp * li);
    G.uDownVS.value.copy(_down.set(0, -1, 0).transformDirection(camera.matrixWorldInverse));
    fxU.uInt.value = a.lamp; fxU.uTime.value = a.time ?? 0;
    if (figure2 && fig2On) figure2.update(a);
    mt.flame.uniforms.uEmissive.value.setRGB(1.5 * a.flick, 1.05 * a.flick, 0.5 * a.flick);
    const dm = cfg.dome ?? [0.8, 0.86, 0.72];
    mt.lampDome.uniforms.uEmissive.value.setRGB(dm[0] * a.lamp, dm[1] * a.lamp, dm[2] * a.lamp);
    const bd = (0.95 + 0.05 * a.lamp) * (cfg.backdrop ?? 1);
    mt.backdrop.uniforms.uEmissive.value.setRGB(bd, bd, bd);
    for (const k in lods) {
      const o = lods[k];
      o.chest.scale.set(1 + a.breathe * 0.012, 1 + a.breathe * 0.01, 1 + a.breathe * 0.03);
      o.fig.rotation.z = a.sway * 0.014;
      o.fig.position.x = -0.03 + a.sway * 0.012;
      o.neck.rotation.z = a.tilt;
      o.neck.rotation.x = 0.06;
      o.fore.rotation.x = a.knock * 0.16;
      for (const e of o.eyes) e.scale.y = a.blink;
    }
  }

  return {
    scene, camera, G, mats, mt, setLod, setTex: setTex2, setNDPass, update,
    // v2 additions
    M, T, noND, fx, decals, lods, buildFigure, setFigure, getFigure: () => figure2, setDoorOpen, addBlobShadow, applyLook,
  };
}
