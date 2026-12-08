// Tipi di dato Roblox (Vector3, CFrame, Color3, ...) con matematica vera,
// esposti all'interprete Lua tramite luaIndex / luaArith.
'use strict';
const { LuaTable, LuaError } = require('./luavm.js');

const fn = (f) => f; // marcatore di leggibilita'

function fail(vm, msg) {
  if (vm) vm.error(msg);
  throw new LuaError(msg);
}

function isNum(v) {
  return typeof v === 'number';
}

// ------------------------------------------------------------------ Vector3
class Vector3 {
  constructor(x = 0, y = 0, z = 0) {
    this.x = x;
    this.y = y;
    this.z = z;
  }
  get luaType() {
    return 'Vector3';
  }
  add(o) {
    return new Vector3(this.x + o.x, this.y + o.y, this.z + o.z);
  }
  sub(o) {
    return new Vector3(this.x - o.x, this.y - o.y, this.z - o.z);
  }
  mul(s) {
    return new Vector3(this.x * s, this.y * s, this.z * s);
  }
  dot(o) {
    return this.x * o.x + this.y * o.y + this.z * o.z;
  }
  cross(o) {
    return new Vector3(this.y * o.z - this.z * o.y, this.z * o.x - this.x * o.z, this.x * o.y - this.y * o.x);
  }
  mag() {
    return Math.sqrt(this.dot(this));
  }
  unit() {
    const m = this.mag();
    return m === 0 ? new Vector3(NaN, NaN, NaN) : this.mul(1 / m);
  }
  lerp(o, a) {
    return new Vector3(this.x + (o.x - this.x) * a, this.y + (o.y - this.y) * a, this.z + (o.z - this.z) * a);
  }
  luaIndex(k, vm) {
    switch (k) {
      case 'X': return this.x;
      case 'Y': return this.y;
      case 'Z': return this.z;
      case 'Magnitude': return this.mag();
      case 'Unit': return this.unit();
      case 'Dot': return (a) => [need(a[0], Vector3, 'Dot', vm).dot(need(a[1], Vector3, 'Dot', vm))];
      case 'Cross': return (a) => [need(a[0], Vector3, 'Cross', vm).cross(need(a[1], Vector3, 'Cross', vm))];
      case 'Lerp': return (a) => [need(a[0], Vector3, 'Lerp', vm).lerp(need(a[1], Vector3, 'Lerp', vm), num(a[2], 'Lerp', vm))];
      case 'FuzzyEq': return (a) => [a[0].sub(a[1]).mag() < (a[2] || 1e-5)];
    }
    fail(vm, `${k} is not a valid member of Vector3`);
  }
  luaNewIndex(k, v, vm) {
    fail(vm, `${k} cannot be assigned to (Vector3 e' immutabile)`);
  }
  luaArith(op, o, selfLeft) {
    if (op === '+' && o instanceof Vector3) return this.add(o);
    if (op === '-' && o instanceof Vector3) return selfLeft ? this.sub(o) : o.sub(this);
    if (op === '*') {
      if (isNum(o)) return this.mul(o);
      if (o instanceof Vector3) return new Vector3(this.x * o.x, this.y * o.y, this.z * o.z);
    }
    if (op === '/') {
      if (isNum(o)) return selfLeft ? this.mul(1 / o) : new Vector3(o / this.x, o / this.y, o / this.z);
      if (o instanceof Vector3) return selfLeft ? new Vector3(this.x / o.x, this.y / o.y, this.z / o.z) : new Vector3(o.x / this.x, o.y / this.y, o.z / this.z);
    }
    return undefined;
  }
  luaUnm() {
    return this.mul(-1);
  }
  luaEq(o) {
    return o instanceof Vector3 && o.x === this.x && o.y === this.y && o.z === this.z;
  }
  luaToString() {
    return `${this.x}, ${this.y}, ${this.z}`;
  }
}

function need(v, cls, what, vm) {
  if (!(v instanceof cls)) fail(vm, `${what}: atteso ${cls.name}, trovato ${v === undefined ? 'nil' : v.luaType || typeof v}`);
  return v;
}
function num(v, what, vm) {
  if (typeof v !== 'number' || Number.isNaN(v)) fail(vm, `${what}: atteso un numero, trovato ${v === undefined ? 'nil' : Number.isNaN(v) ? 'NaN' : v.luaType || typeof v}`);
  return v;
}

// ------------------------------------------------------------------ Vector2
class Vector2 {
  constructor(x = 0, y = 0) {
    this.x = x;
    this.y = y;
  }
  get luaType() {
    return 'Vector2';
  }
  luaIndex(k, vm) {
    if (k === 'X') return this.x;
    if (k === 'Y') return this.y;
    if (k === 'Magnitude') return Math.hypot(this.x, this.y);
    fail(vm, `${k} is not a valid member of Vector2`);
  }
  luaArith(op, o, selfLeft) {
    if (o instanceof Vector2) {
      if (op === '+') return new Vector2(this.x + o.x, this.y + o.y);
      if (op === '-') return selfLeft ? new Vector2(this.x - o.x, this.y - o.y) : new Vector2(o.x - this.x, o.y - this.y);
    }
    if (isNum(o) && op === '*') return new Vector2(this.x * o, this.y * o);
    if (isNum(o) && op === '/' && selfLeft) return new Vector2(this.x / o, this.y / o);
    return undefined;
  }
  luaEq(o) {
    return o instanceof Vector2 && o.x === this.x && o.y === this.y;
  }
  luaToString() {
    return `${this.x}, ${this.y}`;
  }
}

// ------------------------------------------------------------------ CFrame
// m = matrice di rotazione per righe [r00 r01 r02 r10 r11 r12 r20 r21 r22], p = posizione
class CFrame {
  constructor(p, m) {
    this.p = p || new Vector3();
    this.m = m || [1, 0, 0, 0, 1, 0, 0, 0, 1];
  }
  get luaType() {
    return 'CFrame';
  }
  static rotX(a) {
    const c = Math.cos(a);
    const s = Math.sin(a);
    return [1, 0, 0, 0, c, -s, 0, s, c];
  }
  static rotY(a) {
    const c = Math.cos(a);
    const s = Math.sin(a);
    return [c, 0, s, 0, 1, 0, -s, 0, c];
  }
  static rotZ(a) {
    const c = Math.cos(a);
    const s = Math.sin(a);
    return [c, -s, 0, s, c, 0, 0, 0, 1];
  }
  static mm(a, b) {
    const o = new Array(9);
    for (let r = 0; r < 3; r++) for (let c = 0; c < 3; c++) o[r * 3 + c] = a[r * 3] * b[c] + a[r * 3 + 1] * b[3 + c] + a[r * 3 + 2] * b[6 + c];
    return o;
  }
  static fromXYZ(x, y, z) {
    return new CFrame(new Vector3(), CFrame.mm(CFrame.mm(CFrame.rotX(x), CFrame.rotY(y)), CFrame.rotZ(z)));
  }
  static fromYXZ(x, y, z) {
    return new CFrame(new Vector3(), CFrame.mm(CFrame.mm(CFrame.rotY(y), CFrame.rotX(x)), CFrame.rotZ(z)));
  }
  static fromAxisAngle(axis, angle) {
    const u = axis.unit();
    const c = Math.cos(angle);
    const s = Math.sin(angle);
    const t = 1 - c;
    const { x, y, z } = u;
    return new CFrame(new Vector3(), [t * x * x + c, t * x * y - s * z, t * x * z + s * y, t * x * y + s * z, t * y * y + c, t * y * z - s * x, t * x * z - s * y, t * y * z + s * x, t * z * z + c]);
  }
  static fromColumns(p, vx, vy, vz) {
    return new CFrame(p, [vx.x, vy.x, vz.x, vx.y, vy.y, vz.y, vx.z, vy.z, vz.z]);
  }
  static lookAt(at, target, up) {
    up = up || new Vector3(0, 1, 0);
    let look = target.sub(at);
    if (look.mag() < 1e-9) return new CFrame(at);
    look = look.unit();
    let right = look.cross(up);
    if (right.mag() < 1e-6) {
      // guarda dritto in su o in giu': Roblox sceglie un asse stabile
      right = look.y > 0 ? new Vector3(1, 0, 0) : new Vector3(1, 0, 0);
      const up2 = right.cross(look).unit();
      return CFrame.fromColumns(at, right, up2, look.mul(-1));
    }
    right = right.unit();
    const up2 = right.cross(look);
    return CFrame.fromColumns(at, right, up2, look.mul(-1));
  }
  col(i) {
    return new Vector3(this.m[i], this.m[3 + i], this.m[6 + i]);
  }
  rotate(v) {
    const m = this.m;
    return new Vector3(m[0] * v.x + m[1] * v.y + m[2] * v.z, m[3] * v.x + m[4] * v.y + m[5] * v.z, m[6] * v.x + m[7] * v.y + m[8] * v.z);
  }
  mulCF(o) {
    return new CFrame(this.rotate(o.p).add(this.p), CFrame.mm(this.m, o.m));
  }
  mulV(v) {
    return this.rotate(v).add(this.p);
  }
  inverse() {
    const m = this.m;
    const t = [m[0], m[3], m[6], m[1], m[4], m[7], m[2], m[5], m[8]];
    const inv = new CFrame(new Vector3(), t);
    inv.p = inv.rotate(this.p).mul(-1);
    return inv;
  }
  toQuat() {
    const m = this.m;
    const tr = m[0] + m[4] + m[8];
    let x, y, z, w;
    if (tr > 0) {
      const s = Math.sqrt(tr + 1) * 2;
      w = s / 4;
      x = (m[7] - m[5]) / s;
      y = (m[2] - m[6]) / s;
      z = (m[3] - m[1]) / s;
    } else if (m[0] > m[4] && m[0] > m[8]) {
      const s = Math.sqrt(1 + m[0] - m[4] - m[8]) * 2;
      w = (m[7] - m[5]) / s;
      x = s / 4;
      y = (m[1] + m[3]) / s;
      z = (m[2] + m[6]) / s;
    } else if (m[4] > m[8]) {
      const s = Math.sqrt(1 + m[4] - m[0] - m[8]) * 2;
      w = (m[2] - m[6]) / s;
      x = (m[1] + m[3]) / s;
      y = s / 4;
      z = (m[5] + m[7]) / s;
    } else {
      const s = Math.sqrt(1 + m[8] - m[0] - m[4]) * 2;
      w = (m[3] - m[1]) / s;
      x = (m[2] + m[6]) / s;
      y = (m[5] + m[7]) / s;
      z = s / 4;
    }
    return [x, y, z, w];
  }
  static fromQuat(p, q) {
    let [x, y, z, w] = q;
    const n = Math.hypot(x, y, z, w) || 1;
    x /= n;
    y /= n;
    z /= n;
    w /= n;
    return new CFrame(p, [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]);
  }
  lerp(o, a) {
    const q0 = this.toQuat();
    let q1 = o.toQuat();
    let d = q0[0] * q1[0] + q0[1] * q1[1] + q0[2] * q1[2] + q0[3] * q1[3];
    if (d < 0) {
      q1 = q1.map((v) => -v);
      d = -d;
    }
    let q;
    if (d > 0.9995) q = q0.map((v, i) => v + (q1[i] - v) * a);
    else {
      const th = Math.acos(d);
      const s0 = Math.sin((1 - a) * th) / Math.sin(th);
      const s1 = Math.sin(a * th) / Math.sin(th);
      q = q0.map((v, i) => v * s0 + q1[i] * s1);
    }
    return CFrame.fromQuat(this.p.lerp(o.p, a), q);
  }
  luaIndex(k, vm) {
    switch (k) {
      case 'Position': case 'p': return this.p;
      case 'X': return this.p.x;
      case 'Y': return this.p.y;
      case 'Z': return this.p.z;
      case 'Rotation': return new CFrame(new Vector3(), this.m);
      case 'LookVector': return this.col(2).mul(-1);
      case 'RightVector': case 'XVector': return this.col(0);
      case 'UpVector': case 'YVector': return this.col(1);
      case 'ZVector': return this.col(2);
      case 'Inverse': return (a) => [need(a[0], CFrame, 'Inverse', vm).inverse()];
      case 'Lerp': return (a) => [need(a[0], CFrame, 'Lerp', vm).lerp(need(a[1], CFrame, 'Lerp', vm), num(a[2], 'Lerp', vm))];
      case 'ToWorldSpace': return (a) => [need(a[0], CFrame, 'ToWorldSpace', vm).mulCF(need(a[1], CFrame, 'ToWorldSpace', vm))];
      case 'ToObjectSpace': return (a) => [need(a[0], CFrame, 'ToObjectSpace', vm).inverse().mulCF(need(a[1], CFrame, 'ToObjectSpace', vm))];
      case 'PointToWorldSpace': return (a) => [need(a[0], CFrame, 'PointToWorldSpace', vm).mulV(need(a[1], Vector3, 'PointToWorldSpace', vm))];
      case 'PointToObjectSpace': return (a) => [need(a[0], CFrame, 'PointToObjectSpace', vm).inverse().mulV(need(a[1], Vector3, 'PointToObjectSpace', vm))];
      case 'VectorToWorldSpace': return (a) => [need(a[0], CFrame, 'VectorToWorldSpace', vm).rotate(need(a[1], Vector3, 'VectorToWorldSpace', vm))];
      case 'VectorToObjectSpace': return (a) => [need(a[0], CFrame, 'VectorToObjectSpace', vm).inverse().rotate(need(a[1], Vector3, 'VectorToObjectSpace', vm))];
      case 'GetComponents': case 'components': return (a) => [a[0].p.x, a[0].p.y, a[0].p.z, ...a[0].m];
    }
    fail(vm, `${k} is not a valid member of CFrame`);
  }
  luaNewIndex(k, v, vm) {
    fail(vm, `${k} cannot be assigned to (CFrame e' immutabile)`);
  }
  luaArith(op, o, selfLeft) {
    if (op === '*' && selfLeft) {
      if (o instanceof CFrame) return this.mulCF(o);
      if (o instanceof Vector3) return this.mulV(o);
    }
    if (op === '+' && selfLeft && o instanceof Vector3) return new CFrame(this.p.add(o), this.m);
    if (op === '-' && selfLeft && o instanceof Vector3) return new CFrame(this.p.sub(o), this.m);
    return undefined;
  }
  luaEq(o) {
    return o instanceof CFrame && o.p.luaEq(this.p) && o.m.every((v, i) => v === this.m[i]);
  }
  luaToString() {
    return `CFrame(${this.p.luaToString()})`;
  }
  isFinite() {
    return [this.p.x, this.p.y, this.p.z, ...this.m].every((v) => Number.isFinite(v));
  }
}

// ------------------------------------------------------------------ Color3
class Color3 {
  constructor(r = 0, g = 0, b = 0) {
    this.r = r;
    this.g = g;
    this.b = b;
  }
  get luaType() {
    return 'Color3';
  }
  hex() {
    const h = (v) => Math.max(0, Math.min(255, Math.round(v * 255))).toString(16).padStart(2, '0');
    return h(this.r) + h(this.g) + h(this.b);
  }
  luaIndex(k, vm) {
    if (k === 'R') return this.r;
    if (k === 'G') return this.g;
    if (k === 'B') return this.b;
    if (k === 'Lerp') return (a) => {
      const s = need(a[0], Color3, 'Lerp', vm);
      const o = need(a[1], Color3, 'Lerp', vm);
      const x = num(a[2], 'Lerp', vm);
      return [new Color3(s.r + (o.r - s.r) * x, s.g + (o.g - s.g) * x, s.b + (o.b - s.b) * x)];
    };
    if (k === 'ToHex') return (a) => [a[0].hex()];
    if (k === 'ToHSV') return (a) => {
      const c = need(a[0], Color3, 'ToHSV', vm);
      const mx = Math.max(c.r, c.g, c.b);
      const mn = Math.min(c.r, c.g, c.b);
      const d = mx - mn;
      let h = 0;
      if (d > 0) {
        if (mx === c.r) h = ((c.g - c.b) / d) % 6;
        else if (mx === c.g) h = (c.b - c.r) / d + 2;
        else h = (c.r - c.g) / d + 4;
        h /= 6;
        if (h < 0) h += 1;
      }
      return [h, mx === 0 ? 0 : d / mx, mx];
    };
    fail(vm, `${k} is not a valid member of Color3`);
  }
  luaEq(o) {
    return o instanceof Color3 && o.r === this.r && o.g === this.g && o.b === this.b;
  }
  luaToString() {
    return `${this.r}, ${this.g}, ${this.b}`;
  }
}

class UDim {
  constructor(s = 0, o = 0) {
    this.s = s;
    this.o = o;
  }
  get luaType() {
    return 'UDim';
  }
  luaIndex(k, vm) {
    if (k === 'Scale') return this.s;
    if (k === 'Offset') return this.o;
    fail(vm, `${k} is not a valid member of UDim`);
  }
}

class UDim2 {
  constructor(xs = 0, xo = 0, ys = 0, yo = 0) {
    this.x = new UDim(xs, xo);
    this.y = new UDim(ys, yo);
  }
  get luaType() {
    return 'UDim2';
  }
  luaIndex(k, vm) {
    if (k === 'X' || k === 'Width') return this.x;
    if (k === 'Y' || k === 'Height') return this.y;
    fail(vm, `${k} is not a valid member of UDim2`);
  }
  luaArith(op, o, selfLeft) {
    if (!(o instanceof UDim2) || (op !== '+' && op !== '-')) return undefined;
    const a = selfLeft ? this : o;
    const b = selfLeft ? o : this;
    const k = op === '+' ? 1 : -1;
    return new UDim2(a.x.s + k * b.x.s, a.x.o + k * b.x.o, a.y.s + k * b.y.s, a.y.o + k * b.y.o);
  }
}

class NumberRange {
  constructor(a, b) {
    this.min = a;
    this.max = b === undefined ? a : b;
  }
  get luaType() {
    return 'NumberRange';
  }
  luaIndex(k, vm) {
    if (k === 'Min') return this.min;
    if (k === 'Max') return this.max;
    fail(vm, `${k} is not a valid member of NumberRange`);
  }
}

class Keypoint {
  constructor(kind, time, value) {
    this.kind = kind;
    this.time = time;
    this.value = value;
  }
  get luaType() {
    return this.kind;
  }
  luaIndex(k, vm) {
    if (k === 'Time') return this.time;
    if (k === 'Value') return this.value;
    fail(vm, `${k} is not a valid member of ${this.kind}`);
  }
}

class Sequence {
  constructor(kind, keys) {
    this.kind = kind;
    this.keys = keys;
  }
  get luaType() {
    return this.kind;
  }
  luaIndex(k, vm) {
    if (k === 'Keypoints') return LuaTable.fromArray(this.keys);
    fail(vm, `${k} is not a valid member of ${this.kind}`);
  }
}

function makeSequence(kind, kpKind, valueOk, a, vm) {
  const what = `${kind}.new`;
  if (a[0] instanceof LuaTable) {
    const keys = a[0].arr;
    if (keys.length < 2) fail(vm, `${what}: servono almeno 2 keypoint`);
    if (keys.length > 20) fail(vm, `${what}: massimo 20 keypoint`);
    keys.forEach((k) => {
      if (!(k instanceof Keypoint) || k.kind !== kpKind) fail(vm, `${what}: atteso ${kpKind}`);
    });
    if (keys[0].time !== 0) fail(vm, `${what}: il primo keypoint deve avere Time = 0`);
    if (Math.abs(keys[keys.length - 1].time - 1) > 1e-9) fail(vm, `${what}: l'ultimo keypoint deve avere Time = 1`);
    for (let i = 1; i < keys.length; i++) if (keys[i].time < keys[i - 1].time) fail(vm, `${what}: i keypoint devono essere in ordine di tempo`);
    return new Sequence(kind, keys.slice());
  }
  if (!valueOk(a[0])) fail(vm, `${what}: argomento non valido (${a[0] === undefined ? 'nil' : a[0].luaType || typeof a[0]})`);
  const v1 = a[1] === undefined ? a[0] : a[1];
  if (!valueOk(v1)) fail(vm, `${what}: secondo argomento non valido`);
  return new Sequence(kind, [new Keypoint(kpKind, 0, a[0]), new Keypoint(kpKind, 1, v1)]);
}

class RandomGen {
  constructor(seed) {
    this.s = (seed === undefined ? 1 : Math.floor(seed)) >>> 0 || 1;
  }
  get luaType() {
    return 'Random';
  }
  next() {
    // mulberry32
    this.s = (this.s + 0x6d2b79f5) >>> 0;
    let t = this.s;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  }
  luaIndex(k, vm) {
    if (k === 'NextNumber') return (a) => {
      const r = need(a[0], RandomGen, 'NextNumber', vm).next();
      if (a.length === 1) return [r];
      const lo = num(a[1], 'NextNumber', vm);
      const hi = num(a[2], 'NextNumber', vm);
      return [lo + (hi - lo) * r];
    };
    if (k === 'NextInteger') return (a) => {
      const lo = num(a[1], 'NextInteger', vm);
      const hi = num(a[2], 'NextInteger', vm);
      return [lo + Math.floor(need(a[0], RandomGen, 'NextInteger', vm).next() * (hi - lo + 1))];
    };
    if (k === 'NextUnitVector') return (a) => {
      const g = need(a[0], RandomGen, 'NextUnitVector', vm);
      const z = g.next() * 2 - 1;
      const t = g.next() * Math.PI * 2;
      const r = Math.sqrt(1 - z * z);
      return [new Vector3(r * Math.cos(t), r * Math.sin(t), z)];
    };
    fail(vm, `${k} is not a valid member of Random`);
  }
}

// oggetto "struct" con campi controllati (RaycastParams, OverlapParams, RaycastResult)
class Struct {
  constructor(kind, fields, readOnly) {
    this.kind = kind;
    this.fields = fields;
    this.readOnly = !!readOnly;
  }
  get luaType() {
    return this.kind;
  }
  luaIndex(k, vm) {
    if (!(k in this.fields)) fail(vm, `${k} is not a valid member of ${this.kind}`);
    return this.fields[k];
  }
  luaNewIndex(k, v, vm) {
    if (this.readOnly || !(k in this.fields)) fail(vm, `${k} is not a valid member of ${this.kind}`);
    this.fields[k] = v;
  }
}

function installDatatypes(vm) {
  const G = vm.G;
  const T = (o) => LuaTable.fromObject(o);
  const n = (v, what) => num(v, what, vm);

  G.Vector3 = T({
    new: (a) => [new Vector3(a[0] === undefined ? 0 : n(a[0], 'Vector3.new'), a[1] === undefined ? 0 : n(a[1], 'Vector3.new'), a[2] === undefined ? 0 : n(a[2], 'Vector3.new'))],
    zero: new Vector3(0, 0, 0),
    one: new Vector3(1, 1, 1),
    xAxis: new Vector3(1, 0, 0),
    yAxis: new Vector3(0, 1, 0),
    zAxis: new Vector3(0, 0, 1),
  });
  G.Vector2 = T({
    new: (a) => [new Vector2(a[0] === undefined ? 0 : n(a[0], 'Vector2.new'), a[1] === undefined ? 0 : n(a[1], 'Vector2.new'))],
    zero: new Vector2(0, 0),
    one: new Vector2(1, 1),
  });
  G.CFrame = T({
    new: (a) => {
      if (a.length === 0) return [new CFrame()];
      if (a[0] instanceof Vector3) {
        if (a[1] instanceof Vector3) return [CFrame.lookAt(a[0], a[1])];
        if (a.length > 1 && a[1] !== undefined) fail(vm, 'CFrame.new: secondo argomento non valido');
        return [new CFrame(a[0])];
      }
      if (a.length === 3) return [new CFrame(new Vector3(n(a[0], 'CFrame.new'), n(a[1], 'CFrame.new'), n(a[2], 'CFrame.new')))];
      if (a.length === 12) {
        a.forEach((v) => n(v, 'CFrame.new'));
        return [new CFrame(new Vector3(a[0], a[1], a[2]), a.slice(3))];
      }
      fail(vm, `CFrame.new: combinazione di argomenti non valida (${a.length} argomenti)`);
    },
    Angles: (a) => [CFrame.fromXYZ(n(a[0], 'CFrame.Angles'), n(a[1], 'CFrame.Angles'), n(a[2], 'CFrame.Angles'))],
    fromEulerAnglesXYZ: (a) => [CFrame.fromXYZ(n(a[0], 'fromEulerAnglesXYZ'), n(a[1], 'fromEulerAnglesXYZ'), n(a[2], 'fromEulerAnglesXYZ'))],
    fromEulerAnglesYXZ: (a) => [CFrame.fromYXZ(n(a[0], 'fromEulerAnglesYXZ'), n(a[1], 'fromEulerAnglesYXZ'), n(a[2], 'fromEulerAnglesYXZ'))],
    fromOrientation: (a) => [CFrame.fromYXZ(n(a[0], 'fromOrientation'), n(a[1], 'fromOrientation'), n(a[2], 'fromOrientation'))],
    fromAxisAngle: (a) => [CFrame.fromAxisAngle(need(a[0], Vector3, 'fromAxisAngle', vm), n(a[1], 'fromAxisAngle'))],
    fromMatrix: (a) => {
      const p = need(a[0], Vector3, 'fromMatrix', vm);
      const vx = need(a[1], Vector3, 'fromMatrix', vm);
      const vy = need(a[2], Vector3, 'fromMatrix', vm);
      const vz = a[3] === undefined ? vx.cross(vy).unit() : need(a[3], Vector3, 'fromMatrix', vm);
      return [CFrame.fromColumns(p, vx, vy, vz)];
    },
    lookAt: (a) => [CFrame.lookAt(need(a[0], Vector3, 'CFrame.lookAt', vm), need(a[1], Vector3, 'CFrame.lookAt', vm), a[2])],
    identity: new CFrame(),
  });
  G.Color3 = T({
    new: (a) => [new Color3(a[0] === undefined ? 0 : n(a[0], 'Color3.new'), a[1] === undefined ? 0 : n(a[1], 'Color3.new'), a[2] === undefined ? 0 : n(a[2], 'Color3.new'))],
    fromRGB: (a) => [new Color3(n(a[0], 'Color3.fromRGB') / 255, n(a[1], 'Color3.fromRGB') / 255, n(a[2], 'Color3.fromRGB') / 255)],
    toHSV: (a) => G.Color3.get('new') && Color3.prototype.luaIndex.call(need(a[0], Color3, 'toHSV', vm), 'ToHSV', vm)([a[0]]),
    fromHSV: (a) => {
      const h = n(a[0], 'fromHSV');
      const s = n(a[1], 'fromHSV');
      const v = n(a[2], 'fromHSV');
      const f = (k) => {
        const kk = (k + h * 6) % 6;
        return v - v * s * Math.max(0, Math.min(kk, 4 - kk, 1));
      };
      return [new Color3(f(5), f(3), f(1))];
    },
  });
  G.UDim = T({ new: (a) => [new UDim(a[0] === undefined ? 0 : n(a[0], 'UDim.new'), a[1] === undefined ? 0 : n(a[1], 'UDim.new'))] });
  G.UDim2 = T({
    new: (a) => {
      if (a.length === 0) return [new UDim2()];
      if (a[0] instanceof UDim) {
        const u = new UDim2();
        u.x = a[0];
        u.y = need(a[1], UDim, 'UDim2.new', vm);
        return [u];
      }
      return [new UDim2(n(a[0], 'UDim2.new'), n(a[1], 'UDim2.new'), n(a[2], 'UDim2.new'), n(a[3], 'UDim2.new'))];
    },
    fromScale: (a) => [new UDim2(n(a[0], 'UDim2.fromScale'), 0, n(a[1], 'UDim2.fromScale'), 0)],
    fromOffset: (a) => [new UDim2(0, n(a[0], 'UDim2.fromOffset'), 0, n(a[1], 'UDim2.fromOffset'))],
  });
  G.NumberRange = T({
    new: (a) => {
      n(a[0], 'NumberRange.new');
      if (a[1] !== undefined) {
        n(a[1], 'NumberRange.new');
        if (a[1] < a[0]) fail(vm, 'NumberRange.new: il massimo deve essere >= del minimo');
      }
      return [new NumberRange(a[0], a[1])];
    },
  });
  G.NumberSequenceKeypoint = T({
    new: (a) => {
      const t = n(a[0], 'NumberSequenceKeypoint.new');
      if (t < 0 || t > 1) fail(vm, 'NumberSequenceKeypoint.new: Time deve stare tra 0 e 1');
      return [new Keypoint('NumberSequenceKeypoint', t, n(a[1], 'NumberSequenceKeypoint.new'))];
    },
  });
  G.ColorSequenceKeypoint = T({
    new: (a) => {
      const t = n(a[0], 'ColorSequenceKeypoint.new');
      if (t < 0 || t > 1) fail(vm, 'ColorSequenceKeypoint.new: Time deve stare tra 0 e 1');
      return [new Keypoint('ColorSequenceKeypoint', t, need(a[1], Color3, 'ColorSequenceKeypoint.new', vm))];
    },
  });
  G.NumberSequence = T({ new: (a) => [makeSequence('NumberSequence', 'NumberSequenceKeypoint', (v) => typeof v === 'number', a, vm)] });
  G.ColorSequence = T({ new: (a) => [makeSequence('ColorSequence', 'ColorSequenceKeypoint', (v) => v instanceof Color3, a, vm)] });
  G.Random = T({ new: (a) => [new RandomGen(a[0])] });
  G.RaycastParams = T({ new: () => [new Struct('RaycastParams', { FilterType: undefined, FilterDescendantsInstances: new LuaTable(), IgnoreWater: false, RespectCanCollide: false, CollisionGroup: 'Default' })] });
  G.OverlapParams = T({ new: () => [new Struct('OverlapParams', { FilterType: undefined, FilterDescendantsInstances: new LuaTable(), MaxParts: 0, RespectCanCollide: false, CollisionGroup: 'Default' })] });
  for (const k of ['Vector3', 'Vector2', 'CFrame', 'Color3', 'UDim', 'UDim2', 'NumberRange', 'NumberSequenceKeypoint', 'ColorSequenceKeypoint', 'NumberSequence', 'ColorSequence', 'Random', 'RaycastParams', 'OverlapParams']) vm.knownGlobals.add(k);
}

module.exports = { Vector3, Vector2, CFrame, Color3, UDim, UDim2, NumberRange, Keypoint, Sequence, RandomGen, Struct, installDatatypes };
