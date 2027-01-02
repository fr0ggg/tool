// Materiale "retro" condiviso da tutta la scena 3D.
// E' lo shader di retro/scene3d.js (style-lab, stile 8 "PSX ibrido": snap dei vertici, texture affini,
// nebbia, roll-off delle alte luci, finta ambient occlusion della stanza, passata normali+profondita'
// con i soli personaggi marcati per il contorno) esteso a 4 luci: torcia a cono + lampada + 2 applique.
import * as THREE from '../vendor/three.module.js';

const LIGHT_GLSL = /* glsl */`
uniform vec3 uLPos[4]; uniform vec3 uLCol[4]; uniform vec3 uAmbient, uDownVS, uTorchDir;
vec3 lightAt(vec3 p, vec3 n){
  vec3 s = uAmbient;
  for (int i = 0; i < 4; i++) {
    vec3 d = uLPos[i] - p; float r = length(d); vec3 dn = d / r;
    float a = max(dot(n, dn), 0.0) * 0.7 + 0.3;
    float k = i == 0 ? 0.10 : (i == 1 ? 0.45 : 1.5);
    if (i == 0) {                                                       // torcia: cono in avanti, da vicino non brucia
      a *= smoothstep(0.72, 0.95, dot(-dn, uTorchDir)) * 0.9 + 0.1;
      a *= mix(0.18, 1.0, smoothstep(1.0, 4.5, r));
    }
    if (i == 1) a *= max(smoothstep(0.25, 0.85, dot(-dn, uDownVS)), 0.16);   // lampada: una pozza di luce sul pavimento
    s += uLCol[i] * a / (1.0 + k * r * r);
  }
  return s;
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
  if (uSnap.x > 0.0) {
    vec3 ndc = gl_Position.xyz / gl_Position.w;
    ndc.xy = floor(ndc.xy * uSnap * 0.5 + 0.5) / (uSnap * 0.5);
    gl_Position.xyz = ndc * gl_Position.w;
  }
  vUv = uv;
  vUvA = vec3(uv * gl_Position.w, gl_Position.w);
  vL = lightAt(vP, vN);
}`;

const FRAG = /* glsl */`
uniform sampler2D map;
uniform vec3 uColor, uEmissive, uFogCol, uRoom;
uniform float uMul, uOpacity, uAffine, uVertexLit, uFogDen, uFar, uFogMul, uAO, uIsChar, uTone;
uniform int uPass, uCharOnly;
varying vec2 vUv; varying vec3 vUvA; varying vec3 vN; varying vec3 vP; varying vec3 vL; varying vec3 vW; varying vec3 vNW;
float roomAO(vec3 w, vec3 nw){
  float ao = 1.0, d;
  vec3 an = abs(nw);
  if (an.x < 0.7) { d = uRoom.x - abs(w.x); if (d > 0.0) ao *= mix(1.0 - uAO, 1.0, smoothstep(0.0, 0.34, d)); }
  if (an.y < 0.7) { d = w.y;            if (d > 0.0) ao *= mix(1.0 - uAO, 1.0, smoothstep(0.0, 0.26, d));
                    d = uRoom.y - w.y;  if (d > 0.0) ao *= mix(1.0 - uAO * 0.8, 1.0, smoothstep(0.0, 0.3, d)); }
  if (an.z < 0.7) { d = w.z + uRoom.z;  if (d > 0.0) ao *= mix(1.0 - uAO, 1.0, smoothstep(0.0, 0.34, d)); }
  return ao;
}
${LIGHT_GLSL}
void main(){
  vec3 n = normalize(vN);
  if (!gl_FrontFacing) n = -n;
  if (uPass == 1) {
    float d = clamp(-vP.z / uFar, 0.0, 0.999);
    vec2 nn = n.xy * 0.5 + 0.5;
    if (uCharOnly == 1 && uIsChar < 0.5) nn = vec2(0.0);
    gl_FragColor = vec4(nn, floor(d * 255.0) / 255.0, fract(d * 255.0));
    return;
  }
  vec2 uv = mix(vUv, vUvA.xy / vUvA.z, uAffine);
  vec4 tex = texture2D(map, uv);
  if (tex.a * uOpacity < 0.02) discard;
  #ifdef VLIT
  vec3 light = vL;
  #else
  vec3 light = mix(lightAt(vP, n), vL, uVertexLit);
  #endif
  if (uAO > 0.0) light *= roomAO(vW, normalize(vNW));
  if (uIsChar > 0.5) {                                                   // pelle vicino alle lampade: la luce si comprime, il rilievo del viso resta
    light *= uMul; float m = max(light.r, max(light.g, light.b)) + 1e-4, lim = mix(0.74, 1.0, smoothstep(0.7, 2.6, length(vP)));
    if (m > lim * 0.6) light *= (lim * 0.6 + (lim * 0.4) * (1.0 - exp(-(m - lim * 0.6) / (lim * 0.8)))) / m;
    light /= max(uMul, 0.001);
  }
  vec3 c = tex.rgb * (uColor * light + uEmissive) * uMul;
  if (uTone > 0.0) c = 1.0 - exp(-c * uTone);
  float dist = length(vP);
  float f = 1.0 - exp(-pow(uFogDen * dist, 2.0));
  c = mix(c, uFogCol, f * uFogMul);
  gl_FragColor = vec4(c, tex.a * uOpacity);
}`;

export const quality = { vlit: new URLSearchParams(location.search).get('vlit') === '1' };      // vlit = tutte le luci per vertice (macchine lente)
export function createMaterials(texOf) {
  const G = {
    uSnap: { value: new THREE.Vector2(0, 0) }, uAffine: { value: 0 }, uVertexLit: { value: 0 },
    uFogDen: { value: 0.1 }, uFogCol: { value: new THREE.Color().setRGB(0, 0, 0) },
    uFar: { value: 12 }, uPass: { value: 0 }, uCharOnly: { value: 1 },
    uTone: { value: 0 }, uAO: { value: 0 }, uRoom: { value: new THREE.Vector3(1, 2.6, 6) },
    uLPos: { value: [0, 1, 2, 3].map(() => new THREE.Vector3()) },
    uLCol: { value: [0, 1, 2, 3].map(() => new THREE.Color().setRGB(0, 0, 0)) },
    uAmbient: { value: new THREE.Color().setRGB(0, 0, 0) }, uTorchDir: { value: new THREE.Vector3(0, 0, -1) }, uDownVS: { value: new THREE.Vector3(0, -1, 0) }
  };
  const col = (c) => (c && c.isColor) ? c.clone() : Array.isArray(c) ? new THREE.Color().setRGB(c[0], c[1], c[2]) : new THREE.Color(c == null ? 0xffffff : c);
  // firma compatibile con world.M di style-lab: M(tex, colore, { emissive, opacity, transparent, fog, side, char, fig })
  function M(tex, color, o) {
    o = o || {};
    return new THREE.ShaderMaterial({
      vertexShader: VERT, fragmentShader: FRAG, defines: (o.vlit || quality.vlit) ? { VLIT: 1 } : {},
      uniforms: Object.assign({}, G, {
        map: { value: texOf(tex) },
        uColor: { value: col(color) },
        uEmissive: { value: col(o.emissive || [0, 0, 0]) },
        uOpacity: { value: o.opacity == null ? 1 : o.opacity },
        uFogMul: { value: o.fog == null ? 1 : o.fog },
        uMul: { value: 1 },
        uIsChar: { value: o.char ? 1 : 0 }
      }),
      transparent: !!o.transparent, depthWrite: !o.transparent,
      side: o.side == null ? THREE.FrontSide : o.side,
      polygonOffset: !!o.decal, polygonOffsetFactor: -2, polygonOffsetUnits: -2
    });
  }
  return { G, M };
}
