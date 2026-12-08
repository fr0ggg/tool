// Mini interprete Lua 5.1 (il sottoinsieme usato da Eclipse Blade), scritto per
// poter ESEGUIRE gli script fuori da Roblox e controllarli.
// Valori: nil = undefined, tabelle = LuaTable, funzioni = (args[]) => array | undefined,
// "userdata" = oggetti JS con luaIndex / luaNewIndex / luaArith / luaEq.
'use strict';

class LuaError extends Error {
  constructor(message, where) {
    super(where ? `${where}: ${message}` : message);
    this.luaMessage = where ? `${where}: ${message}` : message;
  }
}

class LuaTable {
  constructor() {
    this.arr = [];
    this.hash = new Map();
    this.mt = null;
  }
  get(k) {
    if (typeof k === 'number' && k >= 1 && k <= this.arr.length && Number.isInteger(k)) return this.arr[k - 1];
    return this.hash.get(k);
  }
  set(k, v) {
    if (typeof k === 'number' && Number.isInteger(k) && k >= 1) {
      const n = this.arr.length;
      if (k <= n) {
        this.arr[k - 1] = v;
        if (v === undefined && k === n) {
          while (this.arr.length && this.arr[this.arr.length - 1] === undefined) this.arr.pop();
        }
        return;
      }
      if (k === n + 1 && v !== undefined) {
        this.arr.push(v);
        this.hash.delete(k);
        let next = this.arr.length + 1;
        while (this.hash.has(next)) {
          this.arr.push(this.hash.get(next));
          this.hash.delete(next);
          next++;
        }
        return;
      }
    }
    if (v === undefined) this.hash.delete(k);
    else this.hash.set(k, v);
  }
  length() {
    return this.arr.length;
  }
  static fromArray(a) {
    const t = new LuaTable();
    t.arr = a.slice();
    return t;
  }
  static fromObject(o) {
    const t = new LuaTable();
    for (const k of Object.keys(o)) t.set(k, o[k]);
    return t;
  }
}

// ---------------------------------------------------------------- lexer
const KEYWORDS = new Set(['and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function', 'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return', 'then', 'true', 'until', 'while']);

function lex(src, chunk) {
  const toks = [];
  let i = 0;
  let line = 1;
  const n = src.length;
  const err = (m) => {
    throw new LuaError(m, `${chunk}:${line}`);
  };
  const longBracket = (start) => {
    // src[start] === '[' ; ritorna livello oppure -1
    let j = start + 1;
    let level = 0;
    while (src[j] === '=') {
      level++;
      j++;
    }
    return src[j] === '[' ? level : -1;
  };
  const readLong = (level) => {
    // i punta dopo l'apertura
    const close = ']' + '='.repeat(level) + ']';
    const end = src.indexOf(close, i);
    if (end < 0) err('stringa/commento lungo non chiuso');
    let text = src.slice(i, end);
    for (const ch of text) if (ch === '\n') line++;
    i = end + close.length;
    if (text[0] === '\n') text = text.slice(1);
    return text;
  };
  while (i < n) {
    const c = src[i];
    if (c === '\n') {
      line++;
      i++;
      continue;
    }
    if (c === ' ' || c === '\t' || c === '\r') {
      i++;
      continue;
    }
    if (c === '-' && src[i + 1] === '-') {
      i += 2;
      if (src[i] === '[') {
        const level = longBracket(i);
        if (level >= 0) {
          i += level + 2;
          readLong(level);
          continue;
        }
      }
      while (i < n && src[i] !== '\n') i++;
      continue;
    }
    if (/[A-Za-z_]/.test(c)) {
      let j = i + 1;
      while (j < n && /[A-Za-z0-9_]/.test(src[j])) j++;
      const word = src.slice(i, j);
      toks.push({ t: KEYWORDS.has(word) ? word : 'name', v: word, line });
      i = j;
      continue;
    }
    if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(src[i + 1] || ''))) {
      let j = i;
      if (c === '0' && (src[i + 1] === 'x' || src[i + 1] === 'X')) {
        j = i + 2;
        while (j < n && /[0-9a-fA-F]/.test(src[j])) j++;
        toks.push({ t: 'number', v: parseInt(src.slice(i + 2, j), 16), line });
      } else {
        while (j < n && /[0-9_]/.test(src[j])) j++;
        if (src[j] === '.') {
          j++;
          while (j < n && /[0-9]/.test(src[j])) j++;
        }
        if (src[j] === 'e' || src[j] === 'E') {
          j++;
          if (src[j] === '+' || src[j] === '-') j++;
          while (j < n && /[0-9]/.test(src[j])) j++;
        }
        toks.push({ t: 'number', v: parseFloat(src.slice(i, j).replace(/_/g, '')), line });
      }
      i = j;
      continue;
    }
    if (c === '"' || c === "'") {
      let j = i + 1;
      let out = '';
      while (j < n && src[j] !== c) {
        if (src[j] === '\n') err('stringa non chiusa');
        if (src[j] === '\\') {
          j++;
          const e = src[j];
          if (e === 'n') out += '\n';
          else if (e === 't') out += '\t';
          else if (e === 'r') out += '\r';
          else if (e === '\\' || e === '"' || e === "'") out += e;
          else if (/[0-9]/.test(e)) {
            let d = e;
            while (d.length < 3 && /[0-9]/.test(src[j + 1])) d += src[++j];
            out += String.fromCharCode(parseInt(d, 10));
          } else err('escape non supportato \\' + e);
          j++;
        } else out += src[j++];
      }
      if (j >= n) err('stringa non chiusa');
      toks.push({ t: 'string', v: out, line });
      i = j + 1;
      continue;
    }
    if (c === '[') {
      const level = longBracket(i);
      if (level >= 0) {
        i += level + 2;
        const startLine = line;
        toks.push({ t: 'string', v: readLong(level), line: startLine });
        continue;
      }
    }
    const three = src.slice(i, i + 3);
    const two = src.slice(i, i + 2);
    if (three === '...') {
      toks.push({ t: '...', line });
      i += 3;
      continue;
    }
    if (['==', '~=', '<=', '>=', '..'].includes(two)) {
      toks.push({ t: two, line });
      i += 2;
      continue;
    }
    if ('+-*/%^#<>=(){}[];:,.'.includes(c)) {
      toks.push({ t: c, line });
      i++;
      continue;
    }
    err(`carattere inatteso '${c}'`);
  }
  toks.push({ t: 'eof', line });
  return toks;
}

// ---------------------------------------------------------------- runtime helpers
const BREAK = { brk: true };

function typeName(v) {
  if (v === undefined || v === null) return 'nil';
  if (typeof v === 'boolean') return 'boolean';
  if (typeof v === 'number') return 'number';
  if (typeof v === 'string') return 'string';
  if (typeof v === 'function') return 'function';
  if (v instanceof LuaTable) return 'table';
  return 'userdata';
}

function tostr(v) {
  if (v === undefined || v === null) return 'nil';
  if (typeof v === 'number') {
    if (Number.isInteger(v)) return String(v);
    if (v === Infinity) return 'inf';
    if (v === -Infinity) return '-inf';
    return String(parseFloat(v.toPrecision(14)));
  }
  if (typeof v === 'string') return v;
  if (typeof v === 'boolean') return String(v);
  if (typeof v === 'function') return 'function';
  if (v instanceof LuaTable) return 'table';
  if (v.luaToString) return v.luaToString();
  return 'userdata';
}

class VM {
  constructor() {
    this.G = Object.create(null);
    this.stringLib = null;
    this.where = '?';
    this.undefinedGlobals = new Map(); // nome -> prima posizione
    this.globalWrites = new Map();
    this.knownGlobals = new Set();
  }

  error(msg) {
    throw new LuaError(msg, this.where);
  }

  index(o, k) {
    if (o instanceof LuaTable) {
      const v = o.get(k);
      if (v !== undefined || !o.mt) return v;
      const h = o.mt.get('__index');
      if (h === undefined) return undefined;
      if (typeof h === 'function') return first(h([o, k]));
      return this.index(h, k);
    }
    if (typeof o === 'string') return this.stringLib.get(k);
    if (o !== undefined && o !== null && typeof o === 'object' && o.luaIndex) return o.luaIndex(k, this);
    this.error(`attempt to index ${typeName(o)} with '${tostr(k)}'`);
  }

  setindex(o, k, v) {
    if (o instanceof LuaTable) {
      if (k === undefined) this.error('table index is nil');
      o.set(k, v);
      return;
    }
    if (o !== undefined && o !== null && typeof o === 'object' && o.luaNewIndex) {
      o.luaNewIndex(k, v, this);
      return;
    }
    this.error(`attempt to index ${typeName(o)} with '${tostr(k)}' (assignment)`);
  }

  call(f, args) {
    if (typeof f === 'function') return f(args);
    if (f instanceof LuaTable && f.mt) {
      const h = f.mt.get('__call');
      if (h) return h([f, ...args]);
    }
    this.error(`attempt to call a ${typeName(f)} value`);
  }

  arith(op, a, b) {
    if (typeof a === 'number' && typeof b === 'number') {
      switch (op) {
        case '+': return a + b;
        case '-': return a - b;
        case '*': return a * b;
        case '/': return a / b;
        case '%': return b === 0 ? NaN : a - Math.floor(a / b) * b;
        case '^': return Math.pow(a, b);
      }
    }
    if (a !== undefined && a !== null && typeof a === 'object' && a.luaArith) {
      const r = a.luaArith(op, b, true);
      if (r !== undefined) return r;
    }
    if (b !== undefined && b !== null && typeof b === 'object' && b.luaArith) {
      const r = b.luaArith(op, a, false);
      if (r !== undefined) return r;
    }
    this.error(`attempt to perform arithmetic (${op}) on ${describe(a)} and ${describe(b)}`);
  }

  eq(a, b) {
    if (a === b) return true;
    if (a === undefined || a === null) return b === undefined || b === null;
    if (typeof a === 'object' && a.luaEq) return a.luaEq(b);
    return false;
  }

  lt(a, b) {
    if (typeof a === 'number' && typeof b === 'number') return a < b;
    if (typeof a === 'string' && typeof b === 'string') return a < b;
    this.error(`attempt to compare ${describe(a)} < ${describe(b)}`);
  }

  le(a, b) {
    if (typeof a === 'number' && typeof b === 'number') return a <= b;
    if (typeof a === 'string' && typeof b === 'string') return a <= b;
    this.error(`attempt to compare ${describe(a)} <= ${describe(b)}`);
  }

  concat(a, b) {
    const ok = (v) => typeof v === 'string' || typeof v === 'number';
    if (!ok(a) || !ok(b)) this.error(`attempt to concatenate ${describe(a)} with ${describe(b)}`);
    return tostr(a) + tostr(b);
  }

  len(v) {
    if (typeof v === 'string') return v.length;
    if (v instanceof LuaTable) return v.length();
    this.error(`attempt to get length of a ${typeName(v)} value`);
  }

  // Compila un chunk. Ritorna una funzione (args) => array.
  load(src, chunk, extraLocals) {
    const toks = lex(src, chunk);
    const p = new Parser(this, toks, chunk);
    return p.parseChunk(extraLocals || {});
  }
}

function describe(v) {
  const t = typeName(v);
  if (t === 'userdata' && v.luaType) return v.luaType;
  return t;
}

function first(r) {
  return r === undefined ? undefined : r[0];
}

function truthy(v) {
  return v !== undefined && v !== null && v !== false;
}

// ---------------------------------------------------------------- parser -> closure
// Gli scope a runtime sono oggetti { v: {nome: valore}, p: padre }.
// A compile-time teniamo solo i nomi dichiarati, per risolvere "quanti livelli salire".

const BINPRI = {
  or: [1, 1], and: [2, 2],
  '<': [3, 3], '>': [3, 3], '<=': [3, 3], '>=': [3, 3], '~=': [3, 3], '==': [3, 3],
  '..': [5, 4], '+': [6, 6], '-': [6, 6], '*': [7, 7], '/': [7, 7], '%': [7, 7], '^': [10, 9],
};
const UNARY_PRI = 8;

class Parser {
  constructor(vm, toks, chunk) {
    this.vm = vm;
    this.toks = toks;
    this.pos = 0;
    this.chunk = chunk;
    this.scope = null; // compile-time: { names: Set, parent, fn: bool }
    this.fnDepth = 0;
  }

  get tok() {
    return this.toks[this.pos];
  }
  err(m) {
    throw new LuaError(m, `${this.chunk}:${this.tok.line}`);
  }
  check(t) {
    return this.tok.t === t;
  }
  accept(t) {
    if (this.tok.t === t) {
      this.pos++;
      return true;
    }
    return false;
  }
  expect(t) {
    if (this.tok.t !== t) this.err(`atteso '${t}' ma trovato '${this.tok.t}${this.tok.v !== undefined ? ' ' + this.tok.v : ''}'`);
    return this.toks[this.pos++];
  }
  name() {
    return this.expect('name').v;
  }

  pushScope() {
    this.scope = { names: new Set(), parent: this.scope };
  }
  popScope() {
    this.scope = this.scope.parent;
  }
  declare(n) {
    this.scope.names.add(n);
  }
  // ritorna la profondita' (0 = scope corrente) oppure -1 se globale
  resolve(n) {
    let d = 0;
    for (let s = this.scope; s; s = s.parent) {
      if (s.names.has(n)) return d;
      d++;
    }
    return -1;
  }

  parseChunk(extraLocals) {
    this.pushScope();
    for (const k of Object.keys(extraLocals)) this.declare(k);
    const hasVararg = true;
    const body = this.block(false);
    this.expect('eof');
    this.popScope();
    const vm = this.vm;
    return (args) => {
      const scope = { v: Object.assign(Object.create(null), extraLocals), p: null, va: args || [] };
      const r = body(scope);
      if (r !== undefined && r !== BREAK) return r.ret;
      return undefined;
    };
  }

  // block: compila le istruzioni nello scope corrente (il chiamante gestisce push/pop)
  block(untilUntil) {
    const stmts = [];
    while (true) {
      const t = this.tok.t;
      if (t === 'eof' || t === 'end' || t === 'else' || t === 'elseif' || t === 'until') break;
      if (t === 'return') {
        stmts.push(this.returnStat());
        break;
      }
      const s = this.statement();
      if (s) stmts.push(s);
    }
    const n = stmts.length;
    if (n === 0) return () => undefined;
    if (n === 1) return stmts[0];
    return (sc) => {
      for (let i = 0; i < n; i++) {
        const r = stmts[i](sc);
        if (r !== undefined) return r;
      }
      return undefined;
    };
  }

  // esegue un blocco in un nuovo scope runtime
  scopedBlock() {
    this.pushScope();
    const body = this.block();
    this.popScope();
    return (sc) => body({ v: Object.create(null), p: sc, va: sc.va });
  }

  returnStat() {
    const line = this.tok.line;
    this.expect('return');
    let list = null;
    const t = this.tok.t;
    if (!(t === 'eof' || t === 'end' || t === 'else' || t === 'elseif' || t === 'until' || t === ';')) list = this.exprList();
    this.accept(';');
    const multi = list ? this.multiEval(list) : null;
    return (sc) => ({ ret: multi ? multi(sc) : [] });
  }

  statement() {
    const line = this.tok.line;
    const where = `${this.chunk}:${line}`;
    const vm = this.vm;
    const wrap = (f) => (sc) => {
      vm.where = where;
      return f(sc);
    };
    switch (this.tok.t) {
      case ';':
        this.pos++;
        return null;
      case 'if':
        return wrap(this.ifStat());
      case 'while': {
        this.pos++;
        const cond = this.expr();
        this.expect('do');
        const body = this.scopedBlock();
        this.expect('end');
        return wrap((sc) => {
          while (truthy(cond(sc))) {
            const r = body(sc);
            if (r !== undefined) {
              if (r === BREAK) break;
              return r;
            }
          }
          return undefined;
        });
      }
      case 'do': {
        this.pos++;
        const body = this.scopedBlock();
        this.expect('end');
        return body;
      }
      case 'for':
        return wrap(this.forStat());
      case 'repeat': {
        this.pos++;
        this.pushScope();
        const body = this.block();
        this.expect('until');
        const cond = this.expr();
        this.popScope();
        return wrap((sc) => {
          while (true) {
            const inner = { v: Object.create(null), p: sc, va: sc.va };
            const r = body(inner);
            if (r !== undefined) {
              if (r === BREAK) break;
              return r;
            }
            if (truthy(cond(inner))) break;
          }
          return undefined;
        });
      }
      case 'function': {
        this.pos++;
        // function a.b.c:m(...)
        let n = this.name();
        let target = this.varRef(n);
        let isMethod = false;
        let fullName = n;
        while (this.check('.') || this.check(':')) {
          const colon = this.tok.t === ':';
          this.pos++;
          const key = this.name();
          fullName += (colon ? ':' : '.') + key;
          const obj = target.get;
          target = {
            get: (sc) => vm.index(obj(sc), key),
            set: (sc, v) => vm.setindex(obj(sc), key, v),
          };
          if (colon) {
            isMethod = true;
            break;
          }
        }
        const fn = this.funcBody(isMethod, fullName);
        const set = target.set;
        return wrap((sc) => {
          set(sc, fn(sc));
          return undefined;
        });
      }
      case 'local': {
        this.pos++;
        if (this.accept('function')) {
          const n = this.name();
          this.declare(n);
          const fn = this.funcBody(false, n);
          return wrap((sc) => {
            sc.v[n] = fn(sc);
            return undefined;
          });
        }
        const names = [this.name()];
        while (this.accept(',')) names.push(this.name());
        let multi = null;
        if (this.accept('=')) multi = this.multiEval(this.exprList());
        for (const n of names) this.declare(n);
        if (names.length === 1 && multi && multi.single) {
          const n = names[0];
          const single = multi.single;
          return wrap((sc) => {
            sc.v[n] = single(sc);
            return undefined;
          });
        }
        return wrap((sc) => {
          const vals = multi ? multi(sc) : [];
          for (let i = 0; i < names.length; i++) sc.v[names[i]] = vals[i];
          return undefined;
        });
      }
      case 'break':
        this.pos++;
        return () => BREAK;
      default:
        return wrap(this.exprStat());
    }
  }

  ifStat() {
    const clauses = [];
    let elseBody = null;
    this.expect('if');
    let cond = this.expr();
    this.expect('then');
    clauses.push([cond, this.scopedBlock()]);
    while (true) {
      if (this.accept('elseif')) {
        cond = this.expr();
        this.expect('then');
        clauses.push([cond, this.scopedBlock()]);
      } else if (this.accept('else')) {
        elseBody = this.scopedBlock();
        this.expect('end');
        break;
      } else {
        this.expect('end');
        break;
      }
    }
    const n = clauses.length;
    return (sc) => {
      for (let i = 0; i < n; i++) {
        if (truthy(clauses[i][0](sc))) return clauses[i][1](sc);
      }
      return elseBody ? elseBody(sc) : undefined;
    };
  }

  forStat() {
    const vm = this.vm;
    this.expect('for');
    const n1 = this.name();
    if (this.accept('=')) {
      const start = this.expr();
      this.expect(',');
      const limit = this.expr();
      const step = this.accept(',') ? this.expr() : null;
      this.expect('do');
      this.pushScope();
      this.declare(n1);
      const body = this.block();
      this.popScope();
      this.expect('end');
      return (sc) => {
        const a = start(sc);
        const b = limit(sc);
        const c = step ? step(sc) : 1;
        if (typeof a !== 'number' || typeof b !== 'number' || typeof c !== 'number') vm.error("'for' richiede numeri");
        for (let i = a; c > 0 ? i <= b : i >= b; i += c) {
          const inner = { v: Object.create(null), p: sc, va: sc.va };
          inner.v[n1] = i;
          const r = body(inner);
          if (r !== undefined) {
            if (r === BREAK) break;
            return r;
          }
        }
        return undefined;
      };
    }
    const names = [n1];
    while (this.accept(',')) names.push(this.name());
    this.expect('in');
    const multi = this.multiEval(this.exprList());
    this.expect('do');
    this.pushScope();
    for (const n of names) this.declare(n);
    const body = this.block();
    this.popScope();
    this.expect('end');
    return (sc) => {
      const init = multi(sc);
      const f = init[0];
      const s = init[1];
      let ctl = init[2];
      while (true) {
        const rs = vm.call(f, [s, ctl]) || [];
        if (rs[0] === undefined || rs[0] === null) break;
        ctl = rs[0];
        const inner = { v: Object.create(null), p: sc, va: sc.va };
        for (let i = 0; i < names.length; i++) inner.v[names[i]] = rs[i];
        const r = body(inner);
        if (r !== undefined) {
          if (r === BREAK) break;
          return r;
        }
      }
      return undefined;
    };
  }

  exprStat() {
    const vm = this.vm;
    const e = this.suffixedExpr();
    if (this.check('=') || this.check(',')) {
      const targets = [e];
      while (this.accept(',')) targets.push(this.suffixedExpr());
      this.expect('=');
      const multi = this.multiEval(this.exprList());
      for (const t of targets) if (!t.set) this.err('non si puo assegnare a questa espressione');
      if (targets.length === 1 && multi.single) {
        const set = targets[0].set;
        const single = multi.single;
        return (sc) => {
          set(sc, single(sc));
          return undefined;
        };
      }
      return (sc) => {
        const vals = multi(sc);
        for (let i = 0; i < targets.length; i++) targets[i].set(sc, vals[i]);
        return undefined;
      };
    }
    if (!e.isCall) this.err('istruzione non valida (attesa una chiamata o un assegnamento)');
    const m = e.multi;
    return (sc) => {
      m(sc);
      return undefined;
    };
  }

  // lista di espressioni
  exprList() {
    const list = [this.exprNode()];
    while (this.accept(',')) list.push(this.exprNode());
    return list;
  }

  // (sc) => array di valori, con l'ultima espressione espansa se multi-valore
  multiEval(list) {
    const n = list.length;
    const last = list[n - 1];
    const singles = list.map((e) => e.get);
    if (!last.multi) {
      if (n === 1) {
        const g = singles[0];
        const f = (sc) => [g(sc)];
        f.single = g;
        return f;
      }
      return (sc) => {
        const out = new Array(n);
        for (let i = 0; i < n; i++) out[i] = singles[i](sc);
        return out;
      };
    }
    const lm = last.multi;
    if (n === 1) return (sc) => lm(sc) || [];
    return (sc) => {
      const out = [];
      for (let i = 0; i < n - 1; i++) out.push(singles[i](sc));
      const rest = lm(sc);
      if (rest) for (let i = 0; i < rest.length; i++) out.push(rest[i]);
      return out;
    };
  }

  expr() {
    return this.exprNode().get;
  }

  exprNode(limit = 0) {
    const vm = this.vm;
    let left;
    const t = this.tok.t;
    if (t === 'not') {
      this.pos++;
      const e = this.exprNode(UNARY_PRI).get;
      left = { get: (sc) => !truthy(e(sc)) };
    } else if (t === '-') {
      this.pos++;
      const e = this.exprNode(UNARY_PRI).get;
      left = {
        get: (sc) => {
          const v = e(sc);
          if (typeof v === 'number') return -v;
          if (v !== undefined && v !== null && typeof v === 'object' && v.luaUnm) return v.luaUnm();
          vm.error(`attempt to perform arithmetic (unm) on ${describe(v)}`);
        },
      };
    } else if (t === '#') {
      this.pos++;
      const e = this.exprNode(UNARY_PRI).get;
      left = { get: (sc) => vm.len(e(sc)) };
    } else left = this.simpleExpr();

    while (true) {
      const op = this.tok.t;
      const pri = BINPRI[op];
      if (!pri || pri[0] <= limit) break;
      this.pos++;
      const right = this.exprNode(pri[1]).get;
      const l = left.get;
      let get;
      switch (op) {
        case 'and':
          get = (sc) => {
            const a = l(sc);
            return truthy(a) ? right(sc) : a;
          };
          break;
        case 'or':
          get = (sc) => {
            const a = l(sc);
            return truthy(a) ? a : right(sc);
          };
          break;
        case '==': get = (sc) => vm.eq(l(sc), right(sc)); break;
        case '~=': get = (sc) => !vm.eq(l(sc), right(sc)); break;
        case '<': get = (sc) => vm.lt(l(sc), right(sc)); break;
        case '>': get = (sc) => { const a = l(sc); return vm.lt(right(sc), a); }; break;
        case '<=': get = (sc) => vm.le(l(sc), right(sc)); break;
        case '>=': get = (sc) => { const a = l(sc); return vm.le(right(sc), a); }; break;
        case '..': get = (sc) => { const a = l(sc); return vm.concat(a, right(sc)); }; break;
        default:
          get = (sc) => {
            const a = l(sc);
            const b = right(sc);
            if (typeof a === 'number' && typeof b === 'number') {
              switch (op) {
                case '+': return a + b;
                case '-': return a - b;
                case '*': return a * b;
                case '/': return a / b;
              }
            }
            return vm.arith(op, a, b);
          };
      }
      left = { get };
    }
    return left;
  }

  simpleExpr() {
    const vm = this.vm;
    const t = this.tok;
    switch (t.t) {
      case 'number':
      case 'string': {
        this.pos++;
        const v = t.v;
        return { get: () => v };
      }
      case 'nil':
        this.pos++;
        return { get: () => undefined };
      case 'true':
        this.pos++;
        return { get: () => true };
      case 'false':
        this.pos++;
        return { get: () => false };
      case '...': {
        this.pos++;
        return { get: (sc) => sc.va[0], multi: (sc) => sc.va };
      }
      case '{':
        return { get: this.tableConstructor() };
      case 'function': {
        this.pos++;
        const fn = this.funcBody(false, 'anonymous');
        return { get: fn };
      }
      default:
        return this.suffixedExpr();
    }
  }

  varRef(n) {
    const vm = this.vm;
    const depth = this.resolve(n);
    const where = `${this.chunk}:${this.tok.line}`;
    if (depth < 0) {
      return {
        get: () => {
          const v = vm.G[n];
          if (v === undefined && !vm.knownGlobals.has(n) && !vm.undefinedGlobals.has(n)) vm.undefinedGlobals.set(n, where);
          return v;
        },
        set: (sc, v) => {
          if (!vm.globalWrites.has(n)) vm.globalWrites.set(n, where);
          vm.G[n] = v;
        },
      };
    }
    if (depth === 0) return { get: (sc) => sc.v[n], set: (sc, v) => { sc.v[n] = v; } };
    if (depth === 1) return { get: (sc) => sc.p.v[n], set: (sc, v) => { sc.p.v[n] = v; } };
    return {
      get: (sc) => {
        let s = sc;
        for (let i = 0; i < depth; i++) s = s.p;
        return s.v[n];
      },
      set: (sc, v) => {
        let s = sc;
        for (let i = 0; i < depth; i++) s = s.p;
        s.v[n] = v;
      },
    };
  }

  primaryExpr() {
    if (this.check('name')) return this.varRef(this.name());
    if (this.accept('(')) {
      const e = this.exprNode().get;
      this.expect(')');
      return { get: e };
    }
    this.err(`simbolo inatteso '${this.tok.t}'`);
  }

  suffixedExpr() {
    const vm = this.vm;
    let e = this.primaryExpr();
    while (true) {
      const t = this.tok.t;
      const line = this.tok.line;
      const where = `${this.chunk}:${line}`;
      if (t === '.') {
        this.pos++;
        const key = this.name();
        const obj = e.get;
        e = {
          get: (sc) => { const o = obj(sc); vm.where = where; return vm.index(o, key); },
          set: (sc, v) => { const o = obj(sc); vm.where = where; vm.setindex(o, key, v); },
        };
      } else if (t === '[') {
        this.pos++;
        const keyE = this.expr();
        this.expect(']');
        const obj = e.get;
        e = {
          get: (sc) => { const o = obj(sc); const k = keyE(sc); vm.where = where; return vm.index(o, k); },
          set: (sc, v) => { const o = obj(sc); const k = keyE(sc); vm.where = where; vm.setindex(o, k, v); },
        };
      } else if (t === ':') {
        this.pos++;
        const key = this.name();
        const args = this.callArgs();
        const obj = e.get;
        const multi = (sc) => {
          const o = obj(sc);
          vm.where = where;
          const f = vm.index(o, key);
          if (f === undefined) vm.error(`attempt to call missing method '${key}' of ${describe(o)}`);
          const a = [o, ...args(sc)];
          vm.where = where;
          const r = vm.call(f, a);
          vm.where = where;
          return r;
        };
        e = { get: (sc) => first(multi(sc)), multi, isCall: true };
      } else if (t === '(' || t === 'string' || t === '{') {
        const args = this.callArgs();
        const fnE = e.get;
        const multi = (sc) => {
          const f = fnE(sc);
          const a = args(sc);
          vm.where = where;
          const r = vm.call(f, a);
          vm.where = where;
          return r;
        };
        e = { get: (sc) => first(multi(sc)), multi, isCall: true };
      } else break;
    }
    return e;
  }

  callArgs() {
    if (this.check('string')) {
      const v = this.tok.v;
      this.pos++;
      return () => [v];
    }
    if (this.check('{')) {
      const tc = this.tableConstructor();
      return (sc) => [tc(sc)];
    }
    this.expect('(');
    if (this.accept(')')) return () => [];
    const multi = this.multiEval(this.exprList());
    this.expect(')');
    return multi;
  }

  tableConstructor() {
    const vm = this.vm;
    this.expect('{');
    const items = []; // {kind:'pos'|'named'|'expr', key, val}
    while (!this.check('}')) {
      if (this.check('name') && this.toks[this.pos + 1].t === '=') {
        const key = this.name();
        this.pos++;
        items.push({ kind: 'named', key, val: this.expr() });
      } else if (this.check('[')) {
        this.pos++;
        const k = this.expr();
        this.expect(']');
        this.expect('=');
        items.push({ kind: 'expr', key: k, val: this.expr() });
      } else {
        items.push({ kind: 'pos', node: this.exprNode() });
      }
      if (!this.accept(',') && !this.accept(';')) break;
    }
    this.expect('}');
    const n = items.length;
    return (sc) => {
      const t = new LuaTable();
      let idx = 1;
      for (let i = 0; i < n; i++) {
        const it = items[i];
        if (it.kind === 'named') {
          const v = it.val(sc);
          if (v !== undefined) t.hash.set(it.key, v);
        } else if (it.kind === 'expr') {
          const k = it.key(sc);
          if (k === undefined) vm.error('table index is nil');
          t.set(k, it.val(sc));
        } else if (i === n - 1 && it.node.multi) {
          const vals = it.node.multi(sc) || [];
          for (let j = 0; j < vals.length; j++) t.set(idx++, vals[j]);
        } else {
          t.set(idx++, it.node.get(sc));
        }
      }
      return t;
    };
  }

  funcBody(isMethod, fname) {
    const vm = this.vm;
    const chunk = this.chunk;
    const line = this.tok.line;
    this.expect('(');
    const params = [];
    let vararg = false;
    if (isMethod) params.push('self');
    while (!this.check(')')) {
      if (this.accept('...')) {
        vararg = true;
        break;
      }
      params.push(this.name());
      if (!this.accept(',')) break;
    }
    this.expect(')');
    this.pushScope();
    for (const p of params) this.declare(p);
    const body = this.block();
    this.popScope();
    this.expect('end');
    const np = params.length;
    return (defScope) => {
      const f = (args) => {
        const v = Object.create(null);
        for (let i = 0; i < np; i++) v[params[i]] = args[i];
        const scope = { v, p: defScope, va: vararg ? args.slice(np) : EMPTY };
        const r = body(scope);
        if (r !== undefined && r !== BREAK) return r.ret;
        return undefined;
      };
      f.luaName = `${fname} (${chunk}:${line})`;
      return f;
    };
  }
}

const EMPTY = [];

// ---------------------------------------------------------------- libreria standard
function installStdlib(vm, host) {
  const G = vm.G;
  const T = (o) => LuaTable.fromObject(o);

  G.print = (a) => {
    host.print(a.map(tostr).join(' '));
  };
  G.warn = (a) => {
    host.warn(a.map(tostr).join(' '));
  };
  G.error = (a) => {
    throw new LuaError(tostr(a[0]), a[1] === 0 ? null : vm.where);
  };
  G.assert = (a) => {
    if (!truthy(a[0])) throw new LuaError(a[1] !== undefined ? tostr(a[1]) : 'assertion failed!', vm.where);
    return a;
  };
  G._G = new LuaTable(); // in Roblox _G e' una tabella condivisa tra gli script dello stesso lato
  G.pcall = (a) => {
    const where = vm.where;
    try {
      const r = vm.call(a[0], a.slice(1)) || [];
      return [true, ...r];
    } catch (e) {
      vm.where = where;
      if (e instanceof LuaError) return [false, e.luaMessage];
      if (e instanceof RangeError) throw e;
      return [false, 'JS: ' + (e && e.stack ? e.stack : String(e))];
    }
  };
  G.type = (a) => {
    const t = typeName(a[0]);
    return [t];
  };
  G.typeof = (a) => {
    const v = a[0];
    const t = typeName(v);
    if (t === 'userdata' && v.luaType) return [v.luaType];
    return [t];
  };
  G.tostring = (a) => [tostr(a[0])];
  G.tonumber = (a) => {
    const v = a[0];
    if (a[1] !== undefined && a[1] !== null) {
      const base = Number(a[1]);
      if (typeof v !== 'string' && typeof v !== 'number') return [undefined];
      const str = String(v).trim().toLowerCase();
      const digits = '0123456789abcdefghijklmnopqrstuvwxyz'.slice(0, base);
      if (!str || ![...str].every((ch) => digits.includes(ch))) return [undefined];
      return [parseInt(str, base)];
    }
    if (typeof v === 'number') return [v];
    if (typeof v === 'string' && v.trim() !== '' && !isNaN(Number(v))) return [Number(v)];
    return [undefined];
  };
  G.select = (a) => {
    if (a[0] === '#') return [a.length - 1];
    return a.slice(a[0]);
  };
  G.rawget = (a) => [a[0].get(a[1])];
  G.rawset = (a) => {
    a[0].set(a[1], a[2]);
    return [a[0]];
  };
  G.rawequal = (a) => [a[0] === a[1]];
  G.setmetatable = (a) => {
    a[0].mt = a[1] || null;
    return [a[0]];
  };
  G.getmetatable = (a) => [a[0] instanceof LuaTable ? a[0].mt || undefined : undefined];
  const nextFn = (a) => {
    const t = a[0];
    const keys = [];
    for (let i = 0; i < t.arr.length; i++) if (t.arr[i] !== undefined) keys.push(i + 1);
    for (const k of t.hash.keys()) keys.push(k);
    if (a[1] === undefined) return keys.length ? [keys[0], t.get(keys[0])] : [undefined];
    const i = keys.indexOf(a[1]);
    if (i < 0 || i + 1 >= keys.length) return [undefined];
    return [keys[i + 1], t.get(keys[i + 1])];
  };
  G.next = nextFn;
  G.pairs = (a) => {
    const t = a[0];
    if (!(t instanceof LuaTable)) vm.error(`pairs: attesa una tabella, trovato ${describe(t)}`);
    const keys = [];
    for (let i = 0; i < t.arr.length; i++) keys.push(i + 1);
    for (const k of t.hash.keys()) keys.push(k);
    let i = 0;
    const iter = () => {
      while (i < keys.length) {
        const k = keys[i++];
        const v = t.get(k);
        if (v !== undefined) return [k, v];
      }
      return [undefined];
    };
    return [iter, t, undefined];
  };
  const ipairsIter = (a) => {
    const i = a[1] + 1;
    const v = a[0].get(i);
    if (v === undefined) return [undefined];
    return [i, v];
  };
  G.ipairs = (a) => {
    if (!(a[0] instanceof LuaTable)) vm.error(`ipairs: attesa una tabella, trovato ${describe(a[0])}`);
    return [ipairsIter, a[0], 0];
  };
  G.unpack = (a) => {
    const t = a[0];
    const out = [];
    const from = a[1] || 1;
    const to = a[2] === undefined ? t.length() : a[2];
    for (let i = from; i <= to; i++) out.push(t.get(i));
    return out;
  };

  // math
  let seed = 12345;
  const rnd = () => {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return seed / 0x7fffffff;
  };
  const num = (fname, v) => {
    if (typeof v !== 'number') vm.error(`math.${fname}: atteso un numero, trovato ${describe(v)}`);
    return v;
  };
  const m1 = (fname, f) => (a) => [f(num(fname, a[0]))];
  const hash2 = (x, y) => {
    const s = Math.sin(x * 127.1 + y * 311.7) * 43758.5453;
    return s - Math.floor(s);
  };
  const noise2 = (x, y) => {
    const xi = Math.floor(x);
    const yi = Math.floor(y);
    const xf = x - xi;
    const yf = y - yi;
    const u = xf * xf * (3 - 2 * xf);
    const v = yf * yf * (3 - 2 * yf);
    const a = hash2(xi, yi);
    const b = hash2(xi + 1, yi);
    const c = hash2(xi, yi + 1);
    const d = hash2(xi + 1, yi + 1);
    return (a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v) - 0.5;
  };
  G.math = T({
    pi: Math.PI,
    huge: Infinity,
    floor: m1('floor', Math.floor),
    ceil: m1('ceil', Math.ceil),
    abs: m1('abs', Math.abs),
    sqrt: m1('sqrt', Math.sqrt),
    sin: m1('sin', Math.sin),
    cos: m1('cos', Math.cos),
    tan: m1('tan', Math.tan),
    asin: m1('asin', Math.asin),
    acos: m1('acos', Math.acos),
    atan: m1('atan', Math.atan),
    atan2: (a) => [Math.atan2(num('atan2', a[0]), num('atan2', a[1]))],
    exp: m1('exp', Math.exp),
    log: m1('log', Math.log),
    deg: m1('deg', (x) => (x * 180) / Math.PI),
    rad: m1('rad', (x) => (x * Math.PI) / 180),
    sign: m1('sign', Math.sign),
    round: m1('round', (x) => Math.floor(x + 0.5)),
    pow: (a) => [Math.pow(num('pow', a[0]), num('pow', a[1]))],
    fmod: (a) => [num('fmod', a[0]) % num('fmod', a[1])],
    min: (a) => {
      a.forEach((v) => num('min', v));
      return [Math.min(...a)];
    },
    max: (a) => {
      a.forEach((v) => num('max', v));
      return [Math.max(...a)];
    },
    clamp: (a) => {
      num('clamp', a[0]);
      num('clamp', a[1]);
      num('clamp', a[2]);
      if (a[1] > a[2]) vm.error('math.clamp: max deve essere >= min');
      return [Math.min(Math.max(a[0], a[1]), a[2])];
    },
    noise: (a) => [noise2(num('noise', a[0]), a[1] === undefined ? 0 : num('noise', a[1]))],
    random: (a) => {
      if (a.length === 0) return [rnd()];
      const lo = a.length === 1 ? 1 : num('random', a[0]);
      const hi = a.length === 1 ? num('random', a[0]) : num('random', a[1]);
      return [lo + Math.floor(rnd() * (hi - lo + 1))];
    },
    randomseed: (a) => {
      seed = a[0] | 0;
    },
  });

  // table
  const tbl = (fname, v) => {
    if (!(v instanceof LuaTable)) vm.error(`table.${fname}: attesa una tabella, trovato ${describe(v)}`);
    return v;
  };
  G.table = T({
    insert: (a) => {
      const t = tbl('insert', a[0]);
      if (a.length === 2) {
        t.set(t.length() + 1, a[1]);
      } else {
        const pos = a[1];
        if (typeof pos !== 'number') vm.error('table.insert: posizione non valida');
        t.arr.splice(pos - 1, 0, a[2]);
      }
    },
    remove: (a) => {
      const t = tbl('remove', a[0]);
      const n = t.length();
      if (n === 0) return [undefined];
      const pos = a[1] === undefined ? n : a[1];
      const v = t.arr.splice(pos - 1, 1)[0];
      return [v];
    },
    sort: (a) => {
      const t = tbl('sort', a[0]);
      const cmp = a[1];
      t.arr.sort((x, y) => {
        if (cmp) {
          if (truthy(first(cmp([x, y])))) return -1;
          if (truthy(first(cmp([y, x])))) return 1;
          return 0;
        }
        return x < y ? -1 : x > y ? 1 : 0;
      });
    },
    concat: (a) => [tbl('concat', a[0]).arr.map(tostr).join(a[1] === undefined ? '' : a[1])],
    clear: (a) => {
      const t = tbl('clear', a[0]);
      t.arr.length = 0;
      t.hash.clear();
    },
    find: (a) => {
      const t = tbl('find', a[0]);
      for (let i = 0; i < t.arr.length; i++) if (vm.eq(t.arr[i], a[1])) return [i + 1];
      return [undefined];
    },
    create: (a) => {
      const t = new LuaTable();
      if (a[1] !== undefined) for (let i = 0; i < a[0]; i++) t.arr.push(a[1]);
      return [t];
    },
    unpack: G.unpack,
  });

  // string
  const fmt = (a) => {
    let idx = 1;
    const s = a[0];
    return [
      s.replace(/%(-?\d*)(?:\.(\d+))?([dsfgxi%])/g, (mm, width, prec, conv) => {
        if (conv === '%') return '%';
        const v = a[idx++];
        let out;
        if (conv === 'd' || conv === 'i') out = String(Math.trunc(v));
        else if (conv === 'f') out = Number(v).toFixed(prec === undefined ? 6 : Number(prec));
        else if (conv === 'g') out = String(Number(v));
        else if (conv === 'x') out = Math.trunc(v).toString(16);
        else out = tostr(v);
        const w = Math.abs(Number(width) || 0);
        if (out.length < w) out = width.startsWith('-') ? out.padEnd(w) : out.padStart(w);
        return out;
      }),
    ];
  };
  vm.stringLib = T({
    format: fmt,
    len: (a) => [a[0].length],
    sub: (a) => {
      const s = a[0];
      let i = a[1] === undefined ? 1 : a[1];
      let j = a[2] === undefined ? -1 : a[2];
      if (i < 0) i = Math.max(s.length + i + 1, 1);
      if (i < 1) i = 1;
      if (j < 0) j = s.length + j + 1;
      if (j > s.length) j = s.length;
      return [i > j ? '' : s.slice(i - 1, j)];
    },
    rep: (a) => [a[0].repeat(Math.max(0, a[1]))],
    lower: (a) => [a[0].toLowerCase()],
    upper: (a) => [a[0].toUpperCase()],
    byte: (a) => [a[0].charCodeAt((a[1] || 1) - 1)],
    char: (a) => [String.fromCharCode(...a)],
    find: (a) => {
      const i = a[0].indexOf(a[1], (a[2] || 1) - 1);
      return i < 0 ? [undefined] : [i + 1, i + a[1].length];
    },
    split: (a) => [LuaTable.fromArray(a[0].split(a[1] === undefined ? ',' : a[1]))],
  });
  {
    const pat = require('./luapat.js').makeLib(vm, { LuaTable, tostr, first, truthy });
    for (const k of Object.keys(pat)) vm.stringLib.set(k, pat[k]);
  }
  G.string = vm.stringLib;

  G.os = T({
    clock: () => [host.clock()],
    time: () => [Math.floor(host.clock()) + 1700000000],
  });
  G.tick = () => [host.clock() + 1700000000];
  G.time = () => [host.clock()];
  for (const k of Object.keys(G)) vm.knownGlobals.add(k);
}

module.exports = { VM, LuaTable, LuaError, installStdlib, tostr, typeName, truthy, first };
