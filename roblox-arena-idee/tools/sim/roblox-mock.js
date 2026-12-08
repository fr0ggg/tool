// Roblox "finto": abbastanza motore da far girare la scena, con i nomi di classi,
// proprieta', metodi ed enum CONTROLLATI contro le definizioni ufficiali
// (globalTypes.d.luau di luau-lsp). Un nome sbagliato qui fa errore come in Studio.
'use strict';
const fs = require('fs');
const { LuaTable, LuaError, tostr, first } = require('./luavm.js');
const dt = require('./datatypes.js');
const { Vector3, Vector2, CFrame, Color3, UDim, UDim2, Struct } = dt;

// ------------------------------------------------------------------ definizioni
function parseDefs(path) {
  const classes = new Map(); // nome -> { parent, members: Map(nome -> {kind, type, deprecated}) }
  const enums = new Map(); // nome -> [items]
  const lines = fs.readFileSync(path, 'utf8').split('\n');
  let cur = null;
  let curEnum = null;
  let deprecated = false;
  for (const raw of lines) {
    const head = raw.match(/^declare extern type (\w+) extends (\w+) with(?:\s+end)?\s*$/) || raw.match(/^declare extern type (\w+) with\s*$/);
    if (head) {
      const name = head[1];
      const parent = head[2] || null;
      cur = null;
      curEnum = null;
      if (raw.trim().endsWith('with end')) {
        if (!name.startsWith('Enum')) classes.set(name, { parent, members: new Map() });
        continue;
      }
      if (name.startsWith('Enum') && name.endsWith('_INTERNAL')) {
        curEnum = [];
        enums.set(name.slice(4, -9), curEnum);
      } else {
        cur = { parent, members: new Map() };
        classes.set(name, cur);
      }
      deprecated = false;
      continue;
    }
    if (/^end\s*$/.test(raw)) {
      cur = null;
      curEnum = null;
      continue;
    }
    const line = raw.trim();
    if (!line) continue;
    if (line.startsWith('@')) {
      deprecated = true;
      continue;
    }
    if (curEnum) {
      const m = line.match(/^(\w+): Enum\w+$/);
      if (m) curEnum.push(m[1]);
      deprecated = false;
      continue;
    }
    if (cur) {
      let m = line.match(/^function (\w+)\(/);
      if (m) {
        if (!cur.members.has(m[1]) || !deprecated) cur.members.set(m[1], { kind: 'method', type: line, deprecated });
      } else {
        m = line.match(/^(\w+): (.+)$/);
        if (m) {
          const type = m[2];
          const kind = type.startsWith('RBXScriptSignal') ? 'event' : 'prop';
          cur.members.set(m[1], { kind, type, deprecated });
        }
      }
      deprecated = false;
    }
  }
  return { classes, enums };
}

// ------------------------------------------------------------------ segnali
class Signal {
  constructor(env, name) {
    this.env = env;
    this.name = name;
    this.conns = [];
  }
  get luaType() {
    return 'RBXScriptSignal';
  }
  fire(...args) {
    for (const c of this.conns.slice()) {
      if (!c.connected) continue;
      if (c.once) c.connected = false;
      this.env.vm.call(c.fn, args);
    }
    this.conns = this.conns.filter((c) => c.connected);
  }
  luaIndex(k, vm) {
    const make = (once) => (a) => {
      if (!(a[0] instanceof Signal)) vm.error(`${k}: usa ':' e non '.'`);
      if (typeof a[1] !== 'function') vm.error(`${this.name}:${k}: attesa una funzione`);
      const conn = { fn: a[1], connected: true, once };
      this.conns.push(conn);
      return [new Struct('RBXScriptConnection', {
        Connected: true,
        Disconnect: (b) => {
          conn.connected = false;
        },
      }, true)];
    };
    if (k === 'Connect') return make(false);
    if (k === 'Once') return make(true);
    if (k === 'Wait') return () => vm.error(`${this.name}:Wait() mette in pausa lo script: non supportato nel simulatore`);
    vm.error(`${k} is not a valid member of RBXScriptSignal`);
  }
}

class EnumItem {
  constructor(enumName, name, value) {
    this.enumName = enumName;
    this.name = name;
    this.value = value;
  }
  get luaType() {
    return 'EnumItem';
  }
  luaIndex(k, vm) {
    if (k === 'Name') return this.name;
    if (k === 'Value') return this.value;
    if (k === 'EnumType') return this.enumName;
    vm.error(`${k} is not a valid member of EnumItem`);
  }
  luaEq(o) {
    return o === this;
  }
  luaToString() {
    return `Enum.${this.enumName}.${this.name}`;
  }
}

const ENUM_VALUES = { 'RenderPriority.First': 0, 'RenderPriority.Input': 100, 'RenderPriority.Camera': 200, 'RenderPriority.Character': 300, 'RenderPriority.Last': 2000 };

// ------------------------------------------------------------------ istanze
const PROP_DEFAULTS = {
  Enabled: true, Visible: true, Archivable: true, CanCollide: true, CanQuery: true, CanTouch: true, CastShadow: true,
  ResetOnSpawn: true, AutoRotate: true, BreakJointsOnDeath: true, FaceCamera: false,
  'Camera.FieldOfView': 70, 'Humanoid.Health': 100, 'Humanoid.MaxHealth': 100, 'Humanoid.HipHeight': 2,
  'BasePart.Size': new Vector3(4, 1, 2), 'Sound.Volume': 0.5, 'Sound.PlaybackSpeed': 1, 'Beam.Segments': 10,
  'Beam.Width0': 1, 'Beam.Width1': 1, 'GuiObject.BackgroundTransparency': 0, 'GuiObject.Size': new UDim2(), 'GuiObject.Position': new UDim2(),
  'GuiObject.AnchorPoint': new Vector2(0, 0), 'GuiObject.BackgroundColor3': new Color3(0.64, 0.64, 0.65), 'Camera.ViewportSize': new Vector2(1280, 720),
  'GuiObject.ZIndex': 1, 'Light.Brightness': 1, 'PointLight.Range': 8, 'GuiObject.Rotation': 0,
  'ParticleEmitter.Rate': 20, 'ParticleEmitter.Lifetime': new dt.NumberRange(5, 10), 'ParticleEmitter.Speed': new dt.NumberRange(5, 5),
  'ParticleEmitter.Drag': 0, 'ParticleEmitter.LightEmission': 0, 'Trail.Lifetime': 2, 'TextLabel.TextTransparency': 0,
  'ColorCorrectionEffect.TintColor': new Color3(1, 1, 1), 'Highlight.FillTransparency': 0.5, 'Highlight.OutlineTransparency': 0,
  'Highlight.FillColor': new Color3(1, 0, 0), 'Highlight.OutlineColor': new Color3(1, 1, 1),
};
// valore iniziale degli enum quando non e' il primo della lista
const ENUM_DEFAULTS = { CameraType: 'Custom', PartType: 'Block', Material: 'Plastic', ZIndexBehavior: 'Global', HumanoidRigType: 'R6', NormalId: 'Top', Font: 'SourceSans' };

class Instance {
  constructor(env, className) {
    this.env = env;
    this.className = className;
    this.name = className;
    this.props = new Map();
    this.children = [];
    this.parent = null;
    this.attrs = new Map();
    this.signals = new Map();
    this.destroyed = false;
    this.id = ++env.instanceCounter;
    if (env.isA(className, 'BasePart')) this.cf = new CFrame();
    if (className === 'Attachment') this.cf = new CFrame();
    if (className === 'Camera') this.cf = new CFrame(new Vector3(0, 10, 20));
  }
  get luaType() {
    return 'Instance';
  }
  luaToString() {
    return this.name;
  }
  luaEq(o) {
    return o === this;
  }
  isA(cls) {
    return this.env.isA(this.className, cls);
  }
  fullName() {
    const parts = [];
    for (let i = this; i && i.className !== 'DataModel'; i = i.parent) parts.unshift(i.name);
    return parts.join('.');
  }
  child(name) {
    return this.children.find((c) => c.name === name);
  }
  descendants(out = []) {
    for (const c of this.children) {
      out.push(c);
      c.descendants(out);
    }
    return out;
  }
  isDescendantOf(a) {
    for (let i = this.parent; i; i = i.parent) if (i === a) return true;
    return false;
  }
  signal(name) {
    let s = this.signals.get(name);
    if (!s) {
      s = new Signal(this.env, `${this.className}.${name}`);
      this.signals.set(name, s);
    }
    return s;
  }
  setParent(p) {
    if (this.parent === p) return;
    if (p) for (let i = p; i; i = i.parent) if (i === this) this.env.vm.error(`Attempt to set parent of ${this.name} to ${p.name} would result in circular reference`);
    if (this.parent) this.parent.children = this.parent.children.filter((c) => c !== this);
    this.parent = p || null;
    if (p) p.children.push(this);
  }
  destroy() {
    if (this.destroyed) return;
    for (const c of this.children.slice()) c.destroy();
    this.setParent(null);
    this.destroyed = true;
    for (const s of this.signals.values()) s.conns = [];
  }
  get(prop) {
    return this.luaIndex(prop, this.env.vm);
  }

  luaIndex(key, vm) {
    const env = this.env;
    if (key === 'Parent') return this.parent || undefined;
    if (key === 'Name') return this.name;
    if (key === 'ClassName') return this.className;
    const m = env.member(this.className, key);
    if (!m) {
      const c = this.child(key);
      if (c) return c;
      vm.error(`${key} is not a valid member of ${this.className} "${this.fullName()}"`);
    }
    if (m.deprecated) env.notes.add(`deprecato: ${this.className}.${key} (${vm.where})`);
    if (m.kind === 'method') {
      const impl = env.findMethod(this.className, key);
      if (!impl) {
        env.unimplemented.add(`${this.className}:${key} (${vm.where})`);
        return () => undefined;
      }
      return (a) => {
        if (!(a[0] instanceof Instance)) vm.error(`Expected ':' not '.' calling member function ${key}`);
        return impl(env, a[0], a.slice(1), vm);
      };
    }
    if (m.kind === 'event') return this.signal(key);
    const getter = env.findAccessor(this.className, key, 'get');
    if (getter) return getter(this, vm);
    if (this.props.has(key)) return this.props.get(key);
    return env.defaultFor(this.className, key, m.type);
  }

  luaNewIndex(key, value, vm) {
    const env = this.env;
    if (key === 'Parent') {
      if (value !== undefined && !(value instanceof Instance)) vm.error(`Parent: attesa un'istanza, trovato ${tostr(value)}`);
      if (this.destroyed && value) vm.error(`The Parent property of ${this.name} is locked, current parent: NULL, new parent ${value.name}`);
      if (value && value.destroyed) vm.error(`Parent: ${value.name} e' stato distrutto`);
      this.setParent(value || null);
      return;
    }
    if (key === 'Name') {
      if (typeof value !== 'string') vm.error('Name: attesa una stringa');
      this.name = value;
      return;
    }
    const m = env.member(this.className, key);
    if (!m) vm.error(`${key} is not a valid member of ${this.className} "${this.fullName()}"`);
    if (m.kind !== 'prop') vm.error(`${key} non e' una proprieta' assegnabile di ${this.className} (${m.kind})`);
    if (m.deprecated) env.notes.add(`deprecato: ${this.className}.${key} (${vm.where})`);
    env.checkType(m.type, value, `${this.className}.${key}`, vm);
    const setter = env.findAccessor(this.className, key, 'set');
    if (setter) {
      setter(this, value, vm);
      return;
    }
    this.props.set(key, value);
  }
}

// ------------------------------------------------------------------ ambiente
class Env {
  constructor(vm, defsPath) {
    this.vm = vm;
    const defs = parseDefs(defsPath);
    this.classes = defs.classes;
    this.enumDefs = defs.enums;
    this.instanceCounter = 0;
    this.notes = new Set();
    this.unimplemented = new Set();
    this.clock = 0;
    this.tasks = [];
    this.renderSteps = [];
    this.actions = new Map();
    this.log = [];
    this.sounds = [];
    this.emits = [];
    this.healthLog = [];
    this.memberCache = new Map();
    this.enumCache = new Map();
    this.methods = {};
    this.accessors = {};
    this.installMethods();
    this.installGlobals();
  }

  isA(cls, base) {
    for (let c = cls; c; c = this.classes.get(c) ? this.classes.get(c).parent : null) if (c === base) return true;
    return false;
  }
  member(cls, key) {
    const ck = cls + '.' + key;
    if (this.memberCache.has(ck)) return this.memberCache.get(ck);
    let found = null;
    for (let c = cls; c; ) {
      const def = this.classes.get(c);
      if (!def) break;
      if (def.members.has(key)) {
        found = def.members.get(key);
        break;
      }
      c = def.parent;
    }
    this.memberCache.set(ck, found);
    return found;
  }
  findMethod(cls, key) {
    for (let c = cls; c; c = this.classes.get(c) ? this.classes.get(c).parent : null) {
      const f = this.methods[c + '.' + key];
      if (f) return f;
    }
    return null;
  }
  findAccessor(cls, key, kind) {
    for (let c = cls; c; c = this.classes.get(c) ? this.classes.get(c).parent : null) {
      const a = this.accessors[c + '.' + key];
      if (a && a[kind]) return a[kind];
    }
    return null;
  }
  enumItem(enumName, item) {
    const k = enumName + '.' + item;
    let e = this.enumCache.get(k);
    if (!e) {
      const items = this.enumDefs.get(enumName);
      if (!items || !items.includes(item)) return null;
      e = new EnumItem(enumName, item, k in ENUM_VALUES ? ENUM_VALUES[k] : items.indexOf(item));
      this.enumCache.set(k, e);
    }
    return e;
  }
  defaultFor(cls, key, type) {
    for (let c = cls; c; c = this.classes.get(c) ? this.classes.get(c).parent : null) {
      const k = c + '.' + key;
      if (k in PROP_DEFAULTS) return PROP_DEFAULTS[k];
    }
    if (key in PROP_DEFAULTS) return PROP_DEFAULTS[key];
    const t = type.replace(/\?$/, '').trim();
    if (t === 'number') return 0;
    if (t === 'boolean') return false;
    if (t === 'string' || t === 'ContentId') return '';
    if (t === 'Vector3') return new Vector3();
    if (t === 'Vector2') return new Vector2();
    if (t === 'CFrame') return new CFrame();
    if (t === 'Color3') return new Color3(1, 1, 1);
    if (t === 'UDim2') return new UDim2();
    if (t === 'UDim') return new UDim();
    if (t.startsWith('Enum')) {
      const items = this.enumDefs.get(t.slice(4));
      if (items && items.length) return this.enumItem(t.slice(4), ENUM_DEFAULTS[t.slice(4)] || items[0]);
    }
    return undefined;
  }
  checkType(type, value, what, vm) {
    const alts = type.split('|').map((s) => s.trim());
    const optional = alts.some((a) => a === 'nil' || a.endsWith('?'));
    if (value === undefined || value === null) {
      const refLike = alts.some((a) => this.classes.has(a.replace(/\?$/, '')) && !a.startsWith('Enum'));
      if (optional || refLike) return;
      vm.error(`${what}: nil non e' valido (atteso ${type})`);
    }
    for (let a of alts) {
      a = a.replace(/\?$/, '');
      if (a === 'any' || a === 'unknown') return;
      if (a === 'number' && typeof value === 'number') {
        if (Number.isNaN(value)) vm.error(`${what}: NaN`);
        return;
      }
      if (a === 'boolean' && typeof value === 'boolean') return;
      if ((a === 'string' || a === 'ContentId') && typeof value === 'string') return;
      if (a.startsWith('Enum') && value instanceof EnumItem && value.enumName === a.slice(4)) return;
      if (value instanceof Instance && this.classes.has(a) && value.isA(a)) return;
      if (value && value.luaType === a) {
        if (a === 'CFrame' && !value.isFinite()) vm.error(`${what}: CFrame con valori non finiti (NaN/inf)`);
        if (a === 'Vector3' && !(Number.isFinite(value.x) && Number.isFinite(value.y) && Number.isFinite(value.z))) vm.error(`${what}: Vector3 con valori non finiti (NaN/inf)`);
        return;
      }
      if (a.startsWith('{') && value instanceof LuaTable) return;
    }
    const got = value instanceof Instance ? value.className : value && value.luaType ? (value.luaType === 'EnumItem' ? value.luaToString() : value.luaType) : typeof value;
    vm.error(`${what}: tipo sbagliato, atteso ${type} ma ricevuto ${got}`);
  }

  create(className, props, parent) {
    const i = new Instance(this, className);
    if (props) for (const k of Object.keys(props)) i.luaNewIndex(k, props[k], this.vm);
    if (parent) i.setParent(parent);
    return i;
  }

  schedule(delay, fn, args) {
    this.tasks.push({ time: this.clock + Math.max(0, delay), fn, args: args || [], seq: this.tasks.length });
  }
  runTasks() {
    let guard = 0;
    while (true) {
      const due = this.tasks.filter((t) => t.time <= this.clock + 1e-9);
      if (!due.length) break;
      due.sort((a, b) => a.time - b.time || a.seq - b.seq);
      this.tasks = this.tasks.filter((t) => !due.includes(t));
      for (const t of due) {
        if (typeof t.fn === 'function' && t.fn.length === 0 && t.native) t.fn();
        else this.vm.call(t.fn, t.args);
      }
      if (++guard > 1000) throw new Error('scheduler: troppi task a tempo zero');
    }
  }

  // --------------------------------------------------------------- globali
  installGlobals() {
    const vm = this.vm;
    const G = vm.G;
    const env = this;
    dt.installDatatypes(vm);

    const enumRoot = {
      luaType: 'Enums',
      luaIndex(name) {
        const items = env.enumDefs.get(name);
        if (!items) vm.error(`${name} is not a valid member of "Enum"`);
        return {
          luaType: 'Enum',
          luaIndex(item) {
            const e = env.enumItem(name, item);
            if (!e) vm.error(`${tostr(item)} is not a valid member of "Enum.${name}"`);
            return e;
          },
        };
      },
    };
    G.Enum = enumRoot;

    G.Instance = LuaTable.fromObject({
      new: (a) => {
        const cls = a[0];
        if (typeof cls !== 'string' || !env.classes.has(cls)) vm.error(`Unable to create an Instance of type "${tostr(cls)}"`);
        const i = new Instance(env, cls);
        if (a[1] !== undefined) {
          if (!(a[1] instanceof Instance)) vm.error('Instance.new: il parent deve essere una Instance');
          i.setParent(a[1]);
        }
        return [i];
      },
    });

    this.game = new Instance(this, 'DataModel');
    this.game.name = 'game';
    this.services = {};
    for (const s of ['Workspace', 'Players', 'Lighting', 'ReplicatedStorage', 'ServerScriptService', 'StarterPlayer', 'StarterGui', 'RunService', 'ContextActionService', 'Debris', 'TweenService', 'SoundService', 'UserInputService', 'ReplicatedFirst', 'ServerStorage', 'HttpService', 'CollectionService', 'Teams', 'TextChatService', 'PhysicsService', 'StarterPack', 'GuiService', 'TextService', 'DataStoreService']) {
      const inst = new Instance(this, s);
      inst.setParent(this.game);
      this.services[s] = inst;
    }
    this.workspace = this.services.Workspace;
    const sps = new Instance(this, 'StarterPlayerScripts');
    sps.setParent(this.services.StarterPlayer);
    const camera = new Instance(this, 'Camera');
    camera.setParent(this.workspace);
    this.workspace.props.set('CurrentCamera', camera);
    this.camera = camera;

    G.TweenInfo = LuaTable.fromObject({
      new: (a) => [new Struct('TweenInfo', {
        Time: a[0] === undefined ? 1 : a[0],
        EasingStyle: a[1] || env.enumItem('EasingStyle', 'Quad'),
        EasingDirection: a[2] || env.enumItem('EasingDirection', 'Out'),
        RepeatCount: a[3] || 0,
        Reverses: !!a[4],
        DelayTime: a[5] || 0,
      }, true)],
    });
    G.game = this.game;
    G.workspace = this.workspace;
    G.task = LuaTable.fromObject({
      spawn: (a) => {
        vm.call(a[0], a.slice(1));
      },
      defer: (a) => {
        env.schedule(0, a[0], a.slice(1));
      },
      delay: (a) => {
        if (typeof a[0] !== 'number') vm.error('task.delay: atteso un numero di secondi');
        if (typeof a[1] !== 'function') vm.error('task.delay: attesa una funzione');
        env.schedule(a[0], a[1], a.slice(2));
      },
      wait: () => vm.error('task.wait() mette in pausa lo script: non supportato nel simulatore'),
    });
    G.wait = () => vm.error('wait() non supportato nel simulatore');
    for (const k of ['Enum', 'Instance', 'game', 'workspace', 'task', 'wait', 'script']) vm.knownGlobals.add(k);
  }

  // --------------------------------------------------------------- metodi e accessor
  installMethods() {
    const M = this.methods;
    const A = this.accessors;
    const str = (v, what, vm) => {
      if (typeof v !== 'string') vm.error(`${what}: attesa una stringa, trovato ${tostr(v)}`);
      return v;
    };
    const cls = (env, v, what, vm) => {
      str(v, what, vm);
      if (!env.classes.has(v)) vm.error(`${what}: "${v}" non e' una classe valida`);
      return v;
    };

    M['Instance.FindFirstChild'] = (env, s, a, vm) => {
      str(a[0], 'FindFirstChild', vm);
      if (a[1]) return [s.descendants().find((d) => d.name === a[0])];
      return [s.child(a[0])];
    };
    M['Instance.WaitForChild'] = (env, s, a, vm) => {
      str(a[0], 'WaitForChild', vm);
      const c = s.child(a[0]);
      if (c) return [c];
      if (a[1] !== undefined) return [undefined];
      vm.error(`Infinite yield possible on '${s.fullName()}:WaitForChild("${a[0]}")'`);
    };
    M['Instance.FindFirstChildOfClass'] = (env, s, a, vm) => [s.children.find((c) => c.className === cls(env, a[0], 'FindFirstChildOfClass', vm))];
    M['Instance.FindFirstChildWhichIsA'] = (env, s, a, vm) => {
      cls(env, a[0], 'FindFirstChildWhichIsA', vm);
      const list = a[1] ? s.descendants() : s.children;
      return [list.find((c) => c.isA(a[0]))];
    };
    M['Instance.FindFirstAncestorOfClass'] = (env, s, a, vm) => {
      for (let i = s.parent; i; i = i.parent) if (i.className === a[0]) return [i];
      return [undefined];
    };
    M['Instance.GetChildren'] = (env, s) => [LuaTable.fromArray(s.children)];
    M['Instance.GetDescendants'] = (env, s) => [LuaTable.fromArray(s.descendants())];
    M['Instance.IsA'] = (env, s, a, vm) => [s.isA(cls(env, a[0], 'IsA', vm))];
    M['Instance.IsDescendantOf'] = (env, s, a) => [s.isDescendantOf(a[0])];
    M['Instance.GetFullName'] = (env, s) => [s.fullName()];
    M['Instance.Destroy'] = (env, s) => {
      s.destroy();
    };
    M['Instance.ClearAllChildren'] = (env, s) => {
      for (const c of s.children.slice()) c.destroy();
    };
    M['Instance.GetAttribute'] = (env, s, a, vm) => [s.attrs.get(str(a[0], 'GetAttribute', vm))];
    M['Instance.SetAttribute'] = (env, s, a, vm) => {
      const key = str(a[0], 'SetAttribute', vm);
      const old = s.attrs.get(key);
      s.attrs.set(key, a[1]);
      if (old !== a[1]) {
        s.signal('AttributeChanged').fire(key);
        if (s.signals.has('attr:' + key)) s.signals.get('attr:' + key).fire();
      }
    };
    M['Instance.GetAttributeChangedSignal'] = (env, s, a, vm) => [s.signal('attr:' + str(a[0], 'GetAttributeChangedSignal', vm))];
    M['Instance.GetPropertyChangedSignal'] = (env, s, a, vm) => [s.signal('prop:' + str(a[0], 'GetPropertyChangedSignal', vm))];
    M['Instance.Clone'] = (env, s) => [env.clone(s)];

    M['ServiceProvider.GetService'] = (env, s, a, vm) => {
      const svc = env.services[a[0]];
      if (!svc) vm.error(`GetService: servizio "${tostr(a[0])}" non disponibile nel simulatore`);
      return [svc];
    };

    // BasePart / Attachment / Camera
    A['BasePart.CFrame'] = { get: (s) => s.cf, set: (s, v) => { s.cf = v; } };
    A['BasePart.Position'] = { get: (s) => s.cf.p, set: (s, v) => { s.cf = new CFrame(v, s.cf.m); } };
    A['Attachment.CFrame'] = { get: (s) => s.cf, set: (s, v) => { s.cf = v; } };
    A['Attachment.Position'] = { get: (s) => s.cf.p, set: (s, v) => { s.cf = new CFrame(v, s.cf.m); } };
    const attWorld = (s) => (s.parent && s.parent.cf ? s.parent.cf.mulCF(s.cf) : s.cf);
    A['Attachment.WorldCFrame'] = { get: attWorld, set: (s, v) => { s.cf = s.parent && s.parent.cf ? s.parent.cf.inverse().mulCF(v) : v; } };
    A['Attachment.WorldPosition'] = { get: (s) => attWorld(s).p, set: (s, v) => { s.cf = new CFrame(s.parent && s.parent.cf ? s.parent.cf.inverse().mulV(v) : v, s.cf.m); } };
    A['Camera.CFrame'] = { get: (s) => s.cf, set: (s, v) => { s.cf = v; } };
    A['Humanoid.Health'] = {
      set: (s, v) => {
        const max = s.props.has('MaxHealth') ? s.props.get('MaxHealth') : 100;
        const before = s.props.has('Health') ? s.props.get('Health') : 100;
        const now = Math.max(0, Math.min(max, v));
        s.props.set('Health', now);
        s.env.healthLog.push({ t: s.env.clock, who: s.parent ? s.parent.name : '?', health: now });
        if (before > 0 && now <= 0) s.signal('Died').fire();
      },
    };
    M['Humanoid.TakeDamage'] = (env, s, a, vm) => {
      const shielded = s.parent && s.parent.children.some((c) => c.className === 'ForceField');
      if (!shielded) s.luaNewIndex('Health', s.get('Health') - a[0], vm);
    };
    M['Camera.WorldToViewportPoint'] = (env, s, a, vm) => {
      if (!(a[0] instanceof Vector3)) vm.error('WorldToViewportPoint: atteso Vector3');
      const p = env.project(a[0]);
      return [new Vector3(p.x, p.y, p.depth), p.depth > 0 && p.x >= 0 && p.x <= 1280 && p.y >= 0 && p.y <= 720];
    };

    const viewRay = (env, s, a, vm) => {
      if (typeof a[0] !== 'number' || typeof a[1] !== 'number') vm.error('ViewportPointToRay: attesi due numeri');
      const cf = s.cf;
      const fov = s.get('FieldOfView');
      const f = 360 / Math.tan((fov * Math.PI) / 360);
      const local = new Vector3((a[0] - 640) / f, -(a[1] - 360) / f, -1);
      const dir = cf.mulV(local).sub(cf.p).unit();
      return [new Struct('Ray', { Origin: cf.p, Direction: dir, Unit: undefined }, true)];
    };
    M['Camera.ViewportPointToRay'] = viewRay;
    M['Camera.ScreenPointToRay'] = (env, s, a, vm) => viewRay(env, s, [a[0], a[1] + 36], vm);
    M['TweenService.Create'] = (env, s, a, vm) => {
      const inst = a[0];
      const info = a[1];
      const goal = a[2];
      if (!(inst instanceof Instance)) vm.error('TweenService:Create: atteso un oggetto');
      if (!info || info.kind !== 'TweenInfo') vm.error('TweenService:Create: atteso un TweenInfo');
      if (!(goal instanceof LuaTable)) vm.error('TweenService:Create: attesa una tabella di proprieta');
      for (const [k, v] of goal.hash) {
        const m = env.member(inst.className, k);
        if (!m || m.kind !== 'prop') vm.error(`TweenService:Create: ${k} non e' una proprieta' di ${inst.className}`);
        env.checkType(m.type, v, `${inst.className}.${k}`, vm);
      }
      const completed = new Signal(env, 'Tween.Completed');
      let cancelled = false;
      return [new Struct('Tween', {
        Play: () => {
          env.schedule(info.fields.Time, () => {
            if (cancelled || inst.destroyed) return;
            for (const [k, v] of goal.hash) inst.luaNewIndex(k, v, vm);
            completed.fire(env.enumItem('PlaybackState', 'Completed'));
          }, [], true);
          env.tasks[env.tasks.length - 1].native = true;
        },
        Cancel: () => { cancelled = true; },
        Pause: () => { cancelled = true; },
        Destroy: () => { cancelled = true; },
        Completed: completed,
        PlaybackState: env.enumItem('PlaybackState', 'Playing'),
      }, true)];
    };
    M['UserInputService.GetMouseLocation'] = () => [new Vector2(640, 360)];
    M['GuiService.GetGuiInset'] = () => [new Vector2(0, 36), new Vector2(0, 0)];
    // DataStore in memoria (copie profonde, come il vero: niente riferimenti condivisi)
    const dsCopy = (v) => {
      if (!(v instanceof LuaTable)) return v;
      const t = new LuaTable();
      for (let i = 0; i < v.arr.length; i++) t.arr.push(dsCopy(v.arr[i]));
      for (const [k, x] of v.hash) t.hash.set(k, dsCopy(x));
      return t;
    };
    M['DataStoreService.GetDataStore'] = (env, s, a) => {
      env.dataStores = env.dataStores || {};
      const name = String(a[0]);
      if (!env.dataStores[name]) {
        const ds = new Instance(env, 'DataStore');
        ds.name = name;
        ds.data = new Map();
        env.dataStores[name] = ds;
      }
      return [env.dataStores[name]];
    };
    M['DataStoreService.GetOrderedDataStore'] = (env, s, a) => {
      env.dataStores = env.dataStores || {};
      const name = 'ordered:' + String(a[0]);
      if (!env.dataStores[name]) {
        const ds = new Instance(env, 'OrderedDataStore');
        ds.name = String(a[0]);
        ds.data = new Map();
        env.dataStores[name] = ds;
      }
      return [env.dataStores[name]];
    };
    M['DataStore.GetAsync'] = (env, s, a) => [dsCopy(s.data.get(String(a[0])))];
    M['DataStore.SetAsync'] = (env, s, a) => { s.data.set(String(a[0]), dsCopy(a[1])); return []; };
    M['DataStore.RemoveAsync'] = (env, s, a) => { const o = s.data.get(String(a[0])); s.data.delete(String(a[0])); return [o]; };
    M['DataStore.IncrementAsync'] = (env, s, a) => { const v = (s.data.get(String(a[0])) || 0) + (a[1] || 1); s.data.set(String(a[0]), v); return [v]; };
    M['DataStore.UpdateAsync'] = (env, s, a, vm) => {
      const key = String(a[0]);
      const res = vm.call(a[1], [dsCopy(s.data.get(key))]);
      const v = Array.isArray(res) ? res[0] : res;
      if (v !== undefined) s.data.set(key, dsCopy(v));
      return [dsCopy(v === undefined ? s.data.get(key) : v)];
    };
    M['DataStore.GetSortedAsync'] = (env, s, a) => {
      const asc = !!a[0], size = a[1] || 50;
      const rows = [...s.data].filter(([, v]) => typeof v === 'number').sort((x, y) => (asc ? x[1] - y[1] : y[1] - x[1])).slice(0, size);
      const pages = new Instance(env, 'DataStorePages');
      pages.rows = rows;
      return [pages];
    };
    for (const k of ['GetAsync', 'SetAsync', 'RemoveAsync', 'IncrementAsync', 'UpdateAsync', 'GetSortedAsync']) M['OrderedDataStore.' + k] = M['DataStore.' + k];
    M['DataStorePages.GetCurrentPage'] = (env, s) => [LuaTable.fromArray(s.rows.map(([k, v]) => { const t = new LuaTable(); t.set('key', k); t.set('value', v); return t; }))];
    M['UserInputService.IsKeyDown'] = () => [false];
    M['UserInputService.GetFocusedTextBox'] = () => [undefined];
    A['Players.LocalPlayer'] = { get: (s) => s.env.localPlayer };

    // Model
    M['PVInstance.GetPivot'] = (env, s) => {
      if (s.cf) return [s.cf];
      const pp = s.props.get('PrimaryPart') || s.child('HumanoidRootPart') || s.descendants().find((d) => d.cf && d.isA('BasePart'));
      return [pp ? pp.cf : new CFrame()];
    };
    M['Model.GetBoundingBox'] = (env, s) => {
      let lo = null, hi = null;
      for (const d of s.descendants()) {
        if (!d.cf || !d.isA('BasePart')) continue;
        const sz = d.props.get('Size') || new Vector3(1, 1, 1);
        for (const sx of [-0.5, 0.5]) for (const sy of [-0.5, 0.5]) for (const sz2 of [-0.5, 0.5]) {
          const w = d.cf.mulV(new Vector3(sz.x * sx, sz.y * sy, sz.z * sz2));
          lo = lo ? new Vector3(Math.min(lo.x, w.x), Math.min(lo.y, w.y), Math.min(lo.z, w.z)) : w;
          hi = hi ? new Vector3(Math.max(hi.x, w.x), Math.max(hi.y, w.y), Math.max(hi.z, w.z)) : w;
        }
      }
      if (!lo) return [new CFrame(), new Vector3()];
      return [new CFrame(lo.add(hi).mul(0.5)), hi.sub(lo)];
    };
    M['PVInstance.PivotTo'] = (env, s, a, vm) => {
      if (!(a[0] instanceof CFrame)) vm.error('PivotTo: atteso CFrame');
      if (s.cf && s.isA('BasePart')) {
        s.cf = a[0];
        return;
      }
      const pp = s.props.get('PrimaryPart') || s.child('HumanoidRootPart') || s.descendants().find((d) => d.isA('BasePart'));
      if (!pp) return;
      const delta = a[0].mulCF(pp.cf.inverse());
      for (const d of s.descendants()) if (d.isA('BasePart')) d.cf = delta.mulCF(d.cf);
    };

    // Workspace
    M['WorldRoot.Raycast'] = (env, s, a, vm) => {
      const o = a[0];
      const d = a[1];
      if (!(o instanceof Vector3) || !(d instanceof Vector3)) vm.error('Raycast: attesi Vector3 (origine, direzione)');
      if (a[2] !== undefined && !(a[2] instanceof Struct && a[2].kind === 'RaycastParams')) vm.error('Raycast: il terzo argomento deve essere RaycastParams');
      if (a[2]) {
        const ft = a[2].fields.FilterType;
        if (ft !== undefined && (!(ft instanceof EnumItem) || ft.enumName !== 'RaycastFilterType')) vm.error('RaycastParams.FilterType non valido');
        if (!(a[2].fields.FilterDescendantsInstances instanceof LuaTable)) vm.error('RaycastParams.FilterDescendantsInstances deve essere una tabella');
      }
      // l'unico ostacolo del mondo finto e' il pavimento a y = env.floorY (0 se non detto)
      const fy = env.floorY || 0;
      if (o.y > fy && d.y < 0 && o.y + d.y <= fy) {
        const t = (o.y - fy) / -d.y;
        const hit = new Vector3(o.x + d.x * t, fy, o.z + d.z * t);
        return [new Struct('RaycastResult', { Position: hit, Normal: new Vector3(0, 1, 0), Instance: env.baseplate, Material: env.enumItem('Material', 'Slate'), Distance: d.mag() * t }, true)];
      }
      return [undefined];
    };
    M['WorldRoot.GetPartBoundsInRadius'] = (env, s, a, vm) => {
      if (!(a[0] instanceof Vector3) || typeof a[1] !== 'number') vm.error('GetPartBoundsInRadius: attesi (Vector3, numero)');
      return [LuaTable.fromArray(env.workspace.descendants().filter((d) => d.isA('BasePart') && d.cf.p.sub(a[0]).mag() <= a[1]))];
    };
    M['Workspace.GetServerTimeNow'] = (env) => [env.clock + 5000];

    // Players
    M['Players.GetPlayerByUserId'] = (env, s, a) => [env.services.Players.children.find((c) => c.className === 'Player' && c.props.get('UserId') === a[0])];
    M['Players.GetPlayers'] = (env) => [LuaTable.fromArray(env.services.Players.children.filter((c) => c.className === 'Player'))];
    M['Players.GetPlayerFromCharacter'] = (env, s, a) => [env.services.Players.children.find((p) => p.className === 'Player' && p.props.get('Character') === a[0])];
    M['Players.CreateHumanoidModelFromDescriptionAsync'] = (env, s, a, vm) => {
      if (!(a[0] instanceof Instance) || a[0].className !== 'HumanoidDescription') vm.error('CreateHumanoidModelFromDescriptionAsync: attesa una HumanoidDescription');
      if (!(a[1] instanceof EnumItem) || a[1].enumName !== 'HumanoidRigType') vm.error('CreateHumanoidModelFromDescriptionAsync: atteso Enum.HumanoidRigType');
      return [env.buildRig('Rig', new CFrame(new Vector3(0, 3, 0)))];
    };

    // RunService
    M['RunService.BindToRenderStep'] = (env, s, a, vm) => {
      if (typeof a[0] !== 'string' || typeof a[1] !== 'number' || typeof a[2] !== 'function') vm.error('BindToRenderStep: attesi (nome, priorita\', funzione)');
      if (env.renderSteps.some((r) => r.name === a[0])) vm.error(`BindToRenderStep: "${a[0]}" esiste gia'`);
      env.renderSteps.push({ name: a[0], priority: a[1], fn: a[2] });
    };
    M['RunService.UnbindFromRenderStep'] = (env, s, a, vm) => {
      if (!env.renderSteps.some((r) => r.name === a[0])) vm.error(`UnbindFromRenderStep: "${tostr(a[0])}" non esiste`);
      env.renderSteps = env.renderSteps.filter((r) => r.name !== a[0]);
    };
    M['RunService.IsClient'] = () => [true];
    M['RunService.IsServer'] = () => [true];
    M['RunService.IsStudio'] = () => [true];

    // ContextActionService
    M['ContextActionService.BindAction'] = (env, s, a, vm) => {
      if (typeof a[0] !== 'string' || typeof a[1] !== 'function' || typeof a[2] !== 'boolean') vm.error('BindAction: attesi (nome, funzione, bottoneTouch, tasti...)');
      for (const k of a.slice(3)) if (!(k instanceof EnumItem) || !['KeyCode', 'UserInputType'].includes(k.enumName)) vm.error('BindAction: i tasti devono essere Enum.KeyCode / Enum.UserInputType');
      env.actions.set(a[0], { fn: a[1], title: '', inputs: a.slice(3) });
    };
    M['ContextActionService.SetTitle'] = (env, s, a, vm) => {
      if (!env.actions.has(a[0])) vm.error('SetTitle: azione non registrata');
      if (typeof a[1] !== 'string') vm.error('SetTitle: attesa una stringa');
      env.actions.get(a[0]).title = a[1];
    };
    M['ContextActionService.SetPosition'] = (env, s, a, vm) => {
      if (!env.actions.has(a[0])) vm.error('SetPosition: azione non registrata');
      if (!(a[1] instanceof UDim2)) vm.error('SetPosition: atteso UDim2');
    };
    M['ContextActionService.UnbindAction'] = (env, s, a) => {
      env.actions.delete(a[0]);
    };

    // Remote
    const copyArg = (v) => {
      if (!(v instanceof LuaTable)) return v;
      const t = new LuaTable();
      v.arr.forEach((x, i) => t.set(i + 1, copyArg(x)));
      for (const [k, x] of v.hash) t.set(k, copyArg(x));
      return t;
    };
    M['RemoteEvent.FireServer'] = (env, s, a) => {
      const args = a.map(copyArg);
      env.schedule(0, () => s.signal('OnServerEvent').fire(env.localPlayer, ...args), [], true);
      env.tasks[env.tasks.length - 1].native = true;
    };
    M['RemoteEvent.FireAllClients'] = (env, s, a) => {
      const args = a.map(copyArg);
      env.schedule(0, () => s.signal('OnClientEvent').fire(...args), []);
      env.tasks[env.tasks.length - 1].native = true;
    };
    M['RemoteEvent.FireClient'] = (env, s, a) => {
      const args = a.slice(1).map(copyArg);
      env.schedule(0, () => s.signal('OnClientEvent').fire(...args), []);
      env.tasks[env.tasks.length - 1].native = true;
    };

    // effetti
    M['ParticleEmitter.Emit'] = (env, s, a, vm) => {
      if (a[0] !== undefined && typeof a[0] !== 'number') vm.error('Emit: atteso un numero');
      env.emits.push({ emitter: s, count: a[0] === undefined ? 16 : a[0] });
    };
    M['ParticleEmitter.Clear'] = () => undefined;
    M['Trail.Clear'] = () => undefined;
    M['Sound.Play'] = (env, s) => {
      env.sounds.push({ t: env.clock, id: s.props.get('SoundId'), volume: s.get('Volume'), pitch: s.get('PlaybackSpeed') });
    };
    M['Sound.Stop'] = () => undefined;
    M['Debris.AddItem'] = (env, s, a) => {
      const inst = a[0];
      env.schedule(a[1] === undefined ? 10 : a[1], () => inst.destroy(), []);
      env.tasks[env.tasks.length - 1].native = true;
    };
  }

  clone(src) {
    const map = new Map();
    const copy = (s) => {
      const c = new Instance(this, s.className);
      c.name = s.name;
      for (const [k, v] of s.props) c.props.set(k, v);
      for (const [k, v] of s.attrs) c.attrs.set(k, v);
      if (s.cf) c.cf = s.cf;
      if (s.source !== undefined) {
        c.source = s.source;
        c.chunkName = s.chunkName;
      }
      map.set(s, c);
      for (const ch of s.children) copy(ch).setParent(c);
      return c;
    };
    const out = copy(src);
    for (const c of map.values()) for (const [k, v] of c.props) if (v instanceof Instance && map.has(v)) c.props.set(k, map.get(v));
    return out;
  }

  // proiezione prospettica della camera corrente -> pixel (viewport 1280x720)
  project(v, cam) {
    const cf = cam ? cam.cf : this.camera.cf;
    const fov = cam ? cam.fov : this.camera.get('FieldOfView');
    const local = cf.inverse().mulV(v);
    const depth = -local.z;
    const f = 360 / Math.tan((fov * Math.PI) / 360);
    const d = Math.abs(depth) < 1e-6 ? 1e-6 : depth;
    return { x: 640 + (local.x * f) / d, y: 360 - (local.y * f) / d, depth };
  }

  // --------------------------------------------------------------- rig R15 a blocchi
  buildRig(name, hrpCF) {
    const model = this.create('Model', { Name: name });
    const skin = new Color3(0.8, 0.8, 0.82);
    const mk = (pname, size, color) => {
      const p = this.create('Part', { Name: pname, Size: new Vector3(...size), Color: color || skin, CanCollide: false }, model);
      return p;
    };
    const hrp = mk('HumanoidRootPart', [2, 2, 1]);
    hrp.props.set('Transparency', 1);
    hrp.cf = hrpCF;
    const lt = mk('LowerTorso', [2, 0.4, 1]);
    const ut = mk('UpperTorso', [2, 1.6, 1]);
    const head = mk('Head', [1.2, 1.2, 1.2]);
    const joint = (jname, p0, p1, c0, c1) => {
      this.create('Motor6D', { Name: jname, Part0: p0, Part1: p1, C0: new CFrame(new Vector3(...c0)), C1: new CFrame(new Vector3(...c1)) }, p1);
    };
    joint('Root', hrp, lt, [0, -1, 0], [0, -0.2, 0]);
    joint('Waist', lt, ut, [0, 0.2, 0], [0, -0.8, 0]);
    joint('Neck', ut, head, [0, 0.8, 0], [0, -0.6, 0]);
    for (const [side, sx] of [['Right', 1], ['Left', -1]]) {
      const ua = mk(side + 'UpperArm', [1, 1.169, 1]);
      const la = mk(side + 'LowerArm', [1, 1.052, 1]);
      const hand = mk(side + 'Hand', [1, 0.3, 1]);
      joint(side + 'Shoulder', ut, ua, [sx * 1, 0.563, 0], [sx * -0.5, 0.394, 0]);
      joint(side + 'Elbow', ua, la, [0, -0.334, 0], [0, 0.259, 0]);
      joint(side + 'Wrist', la, hand, [0, -0.501, 0], [0, 0.125, 0]);
      const ul = mk(side + 'UpperLeg', [1, 1.217, 1]);
      const ll = mk(side + 'LowerLeg', [1, 1.193, 1]);
      const foot = mk(side + 'Foot', [1, 0.3, 1]);
      joint(side + 'Hip', lt, ul, [sx * 0.5, -0.2, 0], [0, 0.421, 0]);
      joint(side + 'Knee', ul, ll, [0, -0.401, 0], [0, 0.379, 0]);
      joint(side + 'Ankle', ll, foot, [0, -0.547, 0], [0, 0.101, 0]);
    }
    const hum = this.create('Humanoid', { RigType: this.enumItem('HumanoidRigType', 'R15') }, model);
    hum.props.set('Health', 100);
    model.props.set('PrimaryPart', hrp);
    this.solveFrom(hrp, model);
    return model;
  }

  // cinematica diretta: propaga i CFrame lungo Motor6D / Weld partendo da una parte
  solveFrom(rootPart, scope) {
    const joints = scope.descendants().filter((d) => (d.className === 'Motor6D' || d.className === 'Weld') && d.props.get('Part0') && d.props.get('Part1'));
    this.propagate([rootPart], joints);
  }
  propagate(roots, joints) {
    const byPart = new Map();
    for (const j of joints) {
      const p0 = j.props.get('Part0');
      const p1 = j.props.get('Part1');
      if (!byPart.has(p0)) byPart.set(p0, []);
      if (!byPart.has(p1)) byPart.set(p1, []);
      byPart.get(p0).push(j);
      byPart.get(p1).push(j);
    }
    const seen = new Set(roots);
    const queue = roots.slice();
    const ID = new CFrame();
    while (queue.length) {
      const part = queue.shift();
      for (const j of byPart.get(part) || []) {
        const p0 = j.props.get('Part0');
        const p1 = j.props.get('Part1');
        const c0 = j.props.get('C0') || ID;
        const c1 = j.props.get('C1') || ID;
        const tr = (j.className === 'Motor6D' && j.props.get('Transform')) || ID;
        if (part === p0 && !seen.has(p1)) {
          p1.cf = p0.cf.mulCF(c0).mulCF(tr).mulCF(c1.inverse());
          seen.add(p1);
          queue.push(p1);
        } else if (part === p1 && !seen.has(p0)) {
          p0.cf = p1.cf.mulCF(c1).mulCF(tr.inverse()).mulCF(c0.inverse());
          seen.add(p0);
          queue.push(p0);
        }
      }
    }
  }
  // "fisica" del mondo finto: solo i giunti attaccati a parti ancorate
  physicsStep() {
    const all = this.workspace.descendants();
    const joints = all.filter((d) => (d.className === 'Motor6D' || d.className === 'Weld') && d.props.get('Part0') && d.props.get('Part1') && !d.props.get('Part0').destroyed && !d.props.get('Part1').destroyed);
    const anchored = all.filter((d) => d.isA('BasePart') && d.props.get('Anchored') === true);
    this.propagate(anchored, joints);
  }

  // un frame: RenderStepped -> (snapshot) -> Stepped -> fisica -> Heartbeat
  frame(dtime, onRendered) {
    this.clock += dtime;
    this.runTasks();
    const rs = this.services.RunService;
    for (const r of this.renderSteps.slice().sort((a, b) => a.priority - b.priority)) this.vm.call(r.fn, [dtime]);
    rs.signal('RenderStepped').fire(dtime);
    if (onRendered) onRendered();
    rs.signal('Stepped').fire(this.clock, dtime);
    rs.signal('PreSimulation').fire(dtime);
    this.physicsStep();
    rs.signal('Heartbeat').fire(dtime);
    rs.signal('PostSimulation').fire(dtime);
  }
}

module.exports = { Env, Instance, Signal, EnumItem, parseDefs };
