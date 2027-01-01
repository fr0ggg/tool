// Single full-screen post-process shader. uStyle selects the look (2..7).
// Inputs: tColor (lit scene), tND (view normal.xy + 16-bit packed linear depth).
import * as THREE from '../vendor/three.module.js';

const FRAG = /* glsl */`
uniform sampler2D tColor, tND, tBloom;
uniform vec2 uRes, uOut;
uniform float uTime;
uniform int uStyle;
uniform vec3 uPal[16];
uniform vec3 uTone[4];
uniform vec3 uInk, uBone;
varying vec2 vUv;

float hash(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vnoise(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
float bayer4(vec2 p){
  const float m[16] = float[16](0., 8., 2., 10., 12., 4., 14., 6., 3., 11., 1., 9., 15., 7., 13., 5.);
  ivec2 i = ivec2(mod(p, 4.0));
  return (m[i.x + i.y * 4] + 0.5) / 16.0;
}
float lum(vec3 c){ return dot(c, vec3(0.299, 0.587, 0.114)); }
float depthAt(vec2 uv){ vec4 s = texture2D(tND, uv); return s.b + s.a / 255.0; }
vec3 normalAt(vec2 uv){ vec2 n = texture2D(tND, uv).rg * 2.0 - 1.0; return vec3(n, sqrt(max(0.0, 1.0 - dot(n, n)))); }

// 1px outline: depth discontinuities (drawn on the far side) + normal creases
float edge(vec2 uv){
  vec2 px = 1.0 / uRes;
  float d = depthAt(uv);
  float e = 0.0;
  float thr = 0.012 + d * 0.03;
  e = max(e, step(thr, d - depthAt(uv + vec2(px.x, 0.0))));
  e = max(e, step(thr, d - depthAt(uv - vec2(px.x, 0.0))));
  e = max(e, step(thr, d - depthAt(uv + vec2(0.0, px.y))));
  e = max(e, step(thr, d - depthAt(uv - vec2(0.0, px.y))));
  vec3 n = normalAt(uv);
  float dn = min(dot(n, normalAt(uv + vec2(px.x, 0.0))), dot(n, normalAt(uv + vec2(0.0, px.y))));
  float sameSurface = step(abs(d - depthAt(uv + vec2(px.x, 0.0))) + abs(d - depthAt(uv + vec2(0.0, px.y))), 0.02);
  e = max(e, step(dn, 0.72) * sameSurface);
  return e * step(d, 0.95);
}

// style 8: outline only where a CHARACTER pixel (tND.rg != 0) is in front of this pixel,
// so silhouettes and overlapping limbs get a 1px line and the environment stays clean
float charEdge(vec2 uv){
  vec2 px = 1.0 / uRes;
  float d = depthAt(uv);
  float e = 0.0;
  for (int i = 0; i < 4; i++) {
    vec2 o = i == 0 ? vec2(px.x, 0.0) : i == 1 ? vec2(-px.x, 0.0) : i == 2 ? vec2(0.0, px.y) : vec2(0.0, -px.y);
    vec4 s = texture2D(tND, uv + o);
    float sd = s.b + s.a / 255.0;
    if (s.r + s.g > 0.02 && sd < d - 0.0035) e = 1.0;
  }
  return e;
}

void main(){
  vec2 uv = vUv;
  vec2 fc = gl_FragCoord.xy;
  vec3 c;

  if (uStyle == 2) {                       // PS1: 15-bit colour with ordered dither
    c = texture2D(tColor, uv).rgb;
    c = floor(c * 31.0 + bayer4(fc) - 0.5 + 0.5) / 31.0;
  }
  else if (uStyle == 3) {                  // 3D pixel art: fixed palette + outlines
    c = texture2D(tColor, uv).rgb;
    c = pow(c, vec3(0.85)) * 1.08;
    float best = 1e9; vec3 pick = uPal[0];
    for (int i = 0; i < 16; i++) {
      vec3 d = (c - uPal[i]) * vec3(0.9, 1.1, 0.8);
      float dd = dot(d, d);
      if (dd < best) { best = dd; pick = uPal[i]; }
    }
    c = pick;
    float e = edge(uv);
    c = mix(c, lum(c) > 0.09 ? uPal[0] : uPal[2], e);
  }
  else if (uStyle == 4) {                  // 1-bit
    float l = lum(texture2D(tColor, uv).rgb);
    l = pow(clamp(l * 1.25, 0.0, 1.0), 0.85);
    float on = step(bayer4(fc), l * 1.04 - 0.02);
    float e = edge(uv);
    // lines are ink on lit surfaces and bone in the dark, so shapes never vanish
    on = mix(on, step(l, 0.42), e);
    c = mix(uInk, uBone, on);
  }
  else if (uStyle == 5) {                  // VHS
    float t = uTime;
    float line = floor(uv.y * 240.0);
    float wob = sin(uv.y * 14.0 + t * 1.7) * 0.0012 + (hash(vec2(line, floor(t * 30.0))) - 0.5) * 0.002;
    float bandY = 1.0 - fract(t * 0.09 + 0.55);
    float band = smoothstep(0.045, 0.0, abs(uv.y - bandY));
    float hs = smoothstep(0.035, 0.0, uv.y);               // head-switching noise at the bottom
    uv.x += wob + band * (0.012 * sin(uv.y * 260.0 + t * 31.0) + (hash(vec2(line, t)) - 0.5) * 0.03)
          + hs * (0.04 * sin(t * 9.0 + uv.y * 180.0) + 0.02);
    float px = 1.0 / uRes.x;
    vec3 a = texture2D(tColor, uv).rgb;
    float Y = lum(a) * 0.5 + lum(texture2D(tColor, uv + vec2(px * 1.5, 0.0)).rgb) * 0.25
            + lum(texture2D(tColor, uv - vec2(px * 1.5, 0.0)).rgb) * 0.25;
    vec3 cr = vec3(0.0);
    for (int i = 0; i < 6; i++) cr += texture2D(tColor, uv - vec2(px * (2.0 + float(i) * 2.5), 0.0)).rgb;
    cr /= 6.0;
    vec3 cb = texture2D(tColor, uv + vec2(px * 5.0, 0.0)).rgb;
    vec3 chroma = cr - lum(cr);
    chroma.b = (cb - lum(cb)).b;
    c = vec3(Y) + chroma * 0.72;
    c = c * 0.92 + vec3(0.035, 0.038, 0.05);                // lifted, bluish blacks
    c *= 0.84 + 0.16 * step(1.0, mod(fc.y, 2.0));           // scanlines
    float n = hash(fc + fract(t) * 91.7);
    c += (n - 0.5) * 0.085;
    c += band * (0.1 + 0.5 * step(0.82, hash(vec2(floor(uv.x * 120.0), line + floor(t * 60.0)))));
    c += hs * (hash(vec2(floor(uv.x * 90.0), t)) - 0.3) * 0.5;
    // sparse dropouts
    c += step(0.9985, hash(vec2(floor(uv.x * 40.0), line + floor(t * 24.0)))) * 0.5;
    vec2 v = vUv - 0.5; c *= 1.0 - dot(v, v) * 0.7;
  }
  else if (uStyle == 6) {                  // Game Boy: 4 tones
    float l = lum(texture2D(tColor, uv).rgb);
    l = pow(clamp(l * 1.2, 0.0, 1.0), 0.7);
    float e = edge(uv);
    l = l * 3.0 + (bayer4(fc) - 0.5) * 0.42;
    int idx = int(clamp(floor(l + 0.35), 0.0, 3.0));
    if (e > 0.5) idx = idx > 1 ? 0 : (idx == 0 ? 1 : 0);
    c = idx == 0 ? uTone[0] : idx == 1 ? uTone[1] : idx == 2 ? uTone[2] : uTone[3];
  }
  else if (uStyle == 8) {                  // PSX ibrido: PS2 atmosphere + PS1 colour depth + pixel-art outlines
    c = texture2D(tColor, uv).rgb;
    float d = depthAt(uv) * 12.0;
    float drift = vnoise(uv * vec2(2.5, 4.0) + vec2(uTime * 0.03, -uTime * 0.02)) * 0.6
                + vnoise(uv * vec2(6.0, 9.0) - vec2(uTime * 0.05, 0.0)) * 0.4;
    float fog = (1.0 - exp(-d * 0.18)) * (0.3 + 0.7 * drift);
    c = mix(c, vec3(0.15, 0.19, 0.17), fog * 0.3);            // slow drifting haze on top of the depth fog
    c += texture2D(tBloom, uv).rgb * 1.15;                    // soft bloom (separable blur, quarter res)
    float e = charEdge(uv);
    c = mix(c, c * 0.1 + vec3(0.012, 0.014, 0.018), e * 0.92);
    float l = lum(c);
    c = mix(c, l * vec3(0.84, 0.97, 0.87), 0.3);              // grade towards green-grey...
    c += (l - 0.35) * vec3(0.055, 0.015, -0.055);             // ...but keep highlights warm
    c = (c - 0.5) * 1.08 + 0.5;
    c += (hash(fc + fract(uTime) * 57.3) - 0.5) * 0.045;      // film grain
    vec2 v = vUv - 0.5; c *= 1.0 - dot(v, v) * 0.42;
    c = floor(clamp(c, 0.0, 1.0) * 31.0 + (bayer4(fc) - 0.5) * 0.6 + 0.5) / 31.0;   // 15-bit, gentle dither
  }
  else {                                   // PS2: haze, bloom, grain, green-grey grade
    c = texture2D(tColor, uv).rgb;
    float asp = uOut.x / uOut.y;
    vec3 bloom = vec3(0.0);
    for (int i = 0; i < 28; i++) {
      float ang = float(i) * 2.39996 + hash(fc) * 6.283;
      float r = sqrt((float(i) + 0.5) / 28.0) * 0.075;
      vec3 s = texture2D(tColor, uv + vec2(cos(ang), sin(ang) * asp) * r).rgb;
      bloom += max(s - 0.5, 0.0);
    }
    float d = depthAt(uv) * 12.0;
    float drift = vnoise(uv * vec2(2.5, 4.0) + vec2(uTime * 0.03, -uTime * 0.02)) * 0.6
                + vnoise(uv * vec2(6.0, 9.0) - vec2(uTime * 0.05, 0.0)) * 0.4;
    float fog = (1.0 - exp(-d * 0.2)) * (0.3 + 0.7 * drift);
    c = mix(c, vec3(0.2, 0.25, 0.22), fog * 0.5);
    c += bloom / 28.0 * 2.6;
    float l = lum(c);
    c = mix(c, l * vec3(0.8, 0.96, 0.84), 0.42);
    c = (c - 0.5) * 1.06 + 0.5 + vec3(0.0, 0.012, 0.004);
    c += (hash(fc + fract(uTime) * 57.3) - 0.5) * 0.075;
    vec2 v = vUv - 0.5; c *= 1.0 - dot(v, v) * 0.55;
  }
  gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}`;

export function createPost() {
  const hex = (s) => new THREE.Color(s);
  // display-referred colours: keep three.js from converting them to linear
  const raw = (s) => { const c = new THREE.Color(); c.setHex(parseInt(s.slice(1), 16), THREE.NoColorSpace); return c; };
  void hex;
  const PAL16 = ['#0b0a0f', '#1a1620', '#2d2530', '#43343a', '#5e4436', '#7d5a3a', '#a57c45', '#d6a858',
    '#f4dc8e', '#25332f', '#41584f', '#6d877a', '#a9bfae', '#e2ead9', '#4c2224', '#83332c'].map(raw);
  const GB = {
    verde: ['#0f380f', '#306230', '#8bac0f', '#9bbc0f'].map(raw),
    freddo: ['#141a26', '#44546c', '#8fa3b8', '#e2ebf2'].map(raw),
  };
  const mat = new THREE.ShaderMaterial({
    vertexShader: 'varying vec2 vUv; void main(){ vUv = position.xy * 0.5 + 0.5; gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: FRAG,
    uniforms: {
      tColor: { value: null }, tND: { value: null }, tBloom: { value: null },
      uRes: { value: new THREE.Vector2() }, uOut: { value: new THREE.Vector2() },
      uTime: { value: 0 }, uStyle: { value: 2 },
      uPal: { value: PAL16 }, uTone: { value: GB.verde },
      uInk: { value: raw('#0e0c0b') }, uBone: { value: raw('#ead7a6') },
    },
    depthTest: false, depthWrite: false,
  });
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(new Float32Array([-1, -1, 0, 3, -1, 0, -1, 3, 0]), 3));
  const mesh = new THREE.Mesh(geo, mat);
  mesh.frustumCulled = false;
  const scene = new THREE.Scene(); scene.add(mesh);
  const camera = new THREE.Camera();
  return { scene, camera, u: mat.uniforms, GB };
}

// Soft bloom: bright-pass downsample to quarter resolution, then two separable blur rounds.
// const bloom = createBloom(); post.u.tBloom.value = bloom.texture; bloom.render(renderer, sceneTexture, w, h)
export function createBloom() {
  const vs = 'varying vec2 vUv; void main(){ vUv = position.xy * 0.5 + 0.5; gl_Position = vec4(position.xy, 0.0, 1.0); }';
  const opt = { depthBuffer: false, generateMipmaps: false, magFilter: THREE.LinearFilter, minFilter: THREE.LinearFilter };
  const a = new THREE.WebGLRenderTarget(4, 4, opt), b = new THREE.WebGLRenderTarget(4, 4, opt);
  const bright = new THREE.ShaderMaterial({
    vertexShader: vs, depthTest: false, depthWrite: false,
    uniforms: { tSrc: { value: null }, uPx: { value: new THREE.Vector2() }, uThr: { value: 0.58 } },
    fragmentShader: `uniform sampler2D tSrc; uniform vec2 uPx; uniform float uThr; varying vec2 vUv;
      void main(){ vec3 s = vec3(0.0);
        for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++) s += texture2D(tSrc, vUv + (vec2(float(x), float(y)) * 2.0 - 1.0) * uPx).rgb;
        s *= 0.25; float l = max(s.r, max(s.g, s.b));
        gl_FragColor = vec4(s * smoothstep(uThr, uThr + 0.35, l), 1.0); }`,
  });
  const blur = new THREE.ShaderMaterial({
    vertexShader: vs, depthTest: false, depthWrite: false,
    uniforms: { tSrc: { value: null }, uDir: { value: new THREE.Vector2() } },
    fragmentShader: `uniform sampler2D tSrc; uniform vec2 uDir; varying vec2 vUv;
      void main(){ vec3 s = texture2D(tSrc, vUv).rgb * 0.227;
        s += (texture2D(tSrc, vUv + uDir * 1.385).rgb + texture2D(tSrc, vUv - uDir * 1.385).rgb) * 0.316;
        s += (texture2D(tSrc, vUv + uDir * 3.231).rgb + texture2D(tSrc, vUv - uDir * 3.231).rgb) * 0.0703;
        gl_FragColor = vec4(s, 1.0); }`,
  });
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(new Float32Array([-1, -1, 0, 3, -1, 0, -1, 3, 0]), 3));
  const mesh = new THREE.Mesh(geo, bright); mesh.frustumCulled = false;
  const scene = new THREE.Scene(); scene.add(mesh);
  const camera = new THREE.Camera();
  function render(renderer, srcTexture, w, h) {
    const bw = Math.max(2, Math.round(w / 4)), bh = Math.max(2, Math.round(h / 4));
    if (a.width !== bw || a.height !== bh) { a.setSize(bw, bh); b.setSize(bw, bh); }
    mesh.material = bright; bright.uniforms.tSrc.value = srcTexture; bright.uniforms.uPx.value.set(1 / w, 1 / h);
    renderer.setRenderTarget(a); renderer.render(scene, camera);
    mesh.material = blur;
    for (const spread of [1, 2.2]) {
      blur.uniforms.tSrc.value = a.texture; blur.uniforms.uDir.value.set(spread / bw, 0);
      renderer.setRenderTarget(b); renderer.render(scene, camera);
      blur.uniforms.tSrc.value = b.texture; blur.uniforms.uDir.value.set(0, spread / bh);
      renderer.setRenderTarget(a); renderer.render(scene, camera);
    }
    renderer.setRenderTarget(null);
  }
  return { render, texture: a.texture, bright: bright.uniforms };
}
