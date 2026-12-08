// Pattern di Lua (string.find / match / gmatch / gsub), tradotti da lstrlib.c.
// Lavorano carattere per carattere sulle stringhe JS.
'use strict';

const CAP_UNFINISHED = -1;
const CAP_POSITION = -2;
const SPECIALS = /[\^$*+?.()[\]%-]/;

function makeLib(vm, helpers) {
  const { LuaTable, tostr, first, truthy } = helpers;
  const err = (m) => vm.error(m);

  function classEnd(ms, p) {
    const pat = ms.pat;
    if (p >= pat.length) err('malformed pattern (ends with %)');
    const c = pat[p++];
    if (c === '%') {
      if (p >= pat.length) err('malformed pattern (ends with %)');
      return p + 1;
    }
    if (c === '[') {
      if (pat[p] === '^') p++;
      do {
        if (p >= pat.length) err('malformed pattern (missing ])');
        const cc = pat[p++];
        if (cc === '%' && p < pat.length) p++;
      } while (pat[p] !== ']');
      return p + 1;
    }
    return p;
  }

  function matchClass(c, cl) {
    const code = c.charCodeAt(0);
    let res;
    switch (cl.toLowerCase()) {
      case 'a': res = (code >= 65 && code <= 90) || (code >= 97 && code <= 122); break;
      case 'c': res = code < 32 || code === 127; break;
      case 'd': res = code >= 48 && code <= 57; break;
      case 'g': res = code > 32 && code < 127; break;
      case 'l': res = code >= 97 && code <= 122; break;
      case 'p': res = (code >= 33 && code <= 47) || (code >= 58 && code <= 64) || (code >= 91 && code <= 96) || (code >= 123 && code <= 126); break;
      case 's': res = code === 32 || (code >= 9 && code <= 13); break;
      case 'u': res = code >= 65 && code <= 90; break;
      case 'w': res = (code >= 48 && code <= 57) || (code >= 65 && code <= 90) || (code >= 97 && code <= 122); break;
      case 'x': res = (code >= 48 && code <= 57) || (code >= 65 && code <= 70) || (code >= 97 && code <= 102); break;
      default: return cl === c;
    }
    if (cl >= 'A' && cl <= 'Z') return !res;
    return res;
  }

  function matchBracketClass(ms, c, p, ec) {
    const pat = ms.pat;
    let sig = true;
    if (pat[p + 1] === '^') {
      sig = false;
      p++;
    }
    while (++p < ec) {
      if (pat[p] === '%') {
        p++;
        if (matchClass(c, pat[p])) return sig;
      } else if (pat[p + 1] === '-' && p + 2 < ec) {
        p += 2;
        if (pat[p - 2] <= c && c <= pat[p]) return sig;
      } else if (pat[p] === c) return sig;
    }
    return !sig;
  }

  function singleMatch(ms, s, p, ep) {
    if (s >= ms.src.length) return false;
    const c = ms.src[s];
    switch (ms.pat[p]) {
      case '.': return true;
      case '%': return matchClass(c, ms.pat[p + 1]);
      case '[': return matchBracketClass(ms, c, p, ep - 1);
      default: return ms.pat[p] === c;
    }
  }

  function matchBalance(ms, s, p) {
    if (p + 1 >= ms.pat.length) err('malformed pattern (missing arguments to %b)');
    if (s >= ms.src.length || ms.src[s] !== ms.pat[p]) return -1;
    const b = ms.pat[p];
    const e = ms.pat[p + 1];
    let cont = 1;
    for (let i = s + 1; i < ms.src.length; i++) {
      const c = ms.src[i];
      if (c === e) {
        if (--cont === 0) return i + 1;
      } else if (c === b) cont++;
    }
    return -1;
  }

  function maxExpand(ms, s, p, ep) {
    let i = 0;
    while (singleMatch(ms, s + i, p, ep)) i++;
    while (i >= 0) {
      const r = doMatch(ms, s + i, ep + 1);
      if (r !== -1) return r;
      i--;
    }
    return -1;
  }

  function minExpand(ms, s, p, ep) {
    for (;;) {
      const r = doMatch(ms, s, ep + 1);
      if (r !== -1) return r;
      if (singleMatch(ms, s, p, ep)) s++;
      else return -1;
    }
  }

  function startCapture(ms, s, p, what) {
    ms.capture[ms.level] = { init: s, len: what };
    ms.level++;
    const r = doMatch(ms, s, p);
    if (r === -1) ms.level--;
    return r;
  }

  function endCapture(ms, s, p) {
    let l = -1;
    for (let level = ms.level - 1; level >= 0; level--) {
      if (ms.capture[level].len === CAP_UNFINISHED) {
        l = level;
        break;
      }
    }
    if (l < 0) err('invalid pattern capture');
    ms.capture[l].len = s - ms.capture[l].init;
    const r = doMatch(ms, s, p);
    if (r === -1) ms.capture[l].len = CAP_UNFINISHED;
    return r;
  }

  function matchCapture(ms, s, ch) {
    const l = ch.charCodeAt(0) - 49;
    if (l < 0 || l >= ms.level || ms.capture[l].len === CAP_UNFINISHED) err('invalid capture index');
    const cap = ms.src.substr(ms.capture[l].init, ms.capture[l].len);
    if (ms.src.startsWith(cap, s)) return s + cap.length;
    return -1;
  }

  function doMatch(ms, s, p) {
    if (++ms.depth > 200) err('pattern too complex');
    try {
      const pat = ms.pat;
      for (;;) {
        if (p >= pat.length) return s;
        const pc = pat[p];
        if (pc === '(') {
          if (pat[p + 1] === ')') return startCapture(ms, s, p + 2, CAP_POSITION);
          return startCapture(ms, s, p + 1, CAP_UNFINISHED);
        }
        if (pc === ')') return endCapture(ms, s, p + 1);
        if (pc === '$' && p + 1 === pat.length) return s === ms.src.length ? s : -1;
        if (pc === '%') {
          const nc = pat[p + 1];
          if (nc === 'b') {
            s = matchBalance(ms, s, p + 2);
            if (s === -1) return -1;
            p += 4;
            continue;
          }
          if (nc === 'f') {
            p += 2;
            if (pat[p] !== '[') err("missing '[' after '%f' in pattern");
            const ep = classEnd(ms, p);
            const prev = s === 0 ? '\0' : ms.src[s - 1];
            const cur = s < ms.src.length ? ms.src[s] : '\0';
            if (!matchBracketClass(ms, prev, p, ep - 1) && matchBracketClass(ms, cur, p, ep - 1)) {
              p = ep;
              continue;
            }
            return -1;
          }
          if (nc >= '0' && nc <= '9') {
            s = matchCapture(ms, s, nc);
            if (s === -1) return -1;
            p += 2;
            continue;
          }
        }
        const ep = classEnd(ms, p);
        const epc = pat[ep];
        if (!singleMatch(ms, s, p, ep)) {
          if (epc === '*' || epc === '?' || epc === '-') {
            p = ep + 1;
            continue;
          }
          return -1;
        }
        if (epc === '?') {
          const r = doMatch(ms, s + 1, ep + 1);
          if (r !== -1) return r;
          p = ep + 1;
          continue;
        }
        if (epc === '+') return maxExpand(ms, s + 1, p, ep);
        if (epc === '*') return maxExpand(ms, s, p, ep);
        if (epc === '-') return minExpand(ms, s, p, ep);
        s++;
        p = ep;
      }
    } finally {
      ms.depth--;
    }
  }

  function getCapture(ms, i, s, e) {
    if (i >= ms.level) {
      if (i === 0) return ms.src.slice(s, e);
      err('invalid capture index');
    }
    const c = ms.capture[i];
    if (c.len === CAP_UNFINISHED) err('unfinished capture');
    if (c.len === CAP_POSITION) return c.init + 1;
    return ms.src.substr(c.init, c.len);
  }

  function captures(ms, s, e, wholeIfNone) {
    const n = ms.level === 0 && wholeIfNone ? 1 : ms.level;
    const out = [];
    for (let i = 0; i < n; i++) out.push(getCapture(ms, i, s, e));
    return out;
  }

  const newState = (src, pat) => ({ src, pat, level: 0, capture: [], depth: 0 });
  const checkStr = (v, fn, n) => {
    if (typeof v === 'number') return tostr(v);
    if (typeof v !== 'string') err(`bad argument #${n} to '${fn}' (string expected, got ${v === undefined ? 'nil' : typeof v})`);
    return v;
  };
  const startIndex = (init, len) => {
    if (init === undefined) return 0;
    if (init < 0) init = len + init + 1;
    if (init < 1) init = 1;
    return init - 1;
  };

  function strFindAux(a, find) {
    const s = checkStr(a[0], find ? 'find' : 'match', 1);
    const pat = checkStr(a[1], find ? 'find' : 'match', 2);
    let init = startIndex(a[2], s.length);
    if (init > s.length) return [undefined];
    if (find && (truthy(a[3]) || !SPECIALS.test(pat))) {
      const i = s.indexOf(pat, init);
      return i < 0 ? [undefined] : [i + 1, i + pat.length];
    }
    let p = 0;
    const anchor = pat[0] === '^';
    if (anchor) p = 1;
    let s1 = init;
    do {
      const ms = newState(s, pat);
      const e = doMatch(ms, s1, p);
      if (e !== -1) {
        if (find) return [s1 + 1, e, ...captures(ms, null, null, false)];
        return captures(ms, s1, e, true);
      }
      s1++;
    } while (s1 <= s.length && !anchor);
    return [undefined];
  }

  function gmatch(a) {
    const s = checkStr(a[0], 'gmatch', 1);
    const pat = checkStr(a[1], 'gmatch', 2);
    let src = 0;
    let lastMatch = -1;
    return [
      () => {
        while (src <= s.length) {
          const ms = newState(s, pat);
          const e = doMatch(ms, src, 0);
          if (e !== -1 && e !== lastMatch) {
            const start = src;
            src = lastMatch = e;
            if (e === start) src++;
            return captures(ms, start, e, true);
          }
          src++;
        }
        return [undefined];
      },
    ];
  }

  function gsub(a) {
    const src = checkStr(a[0], 'gsub', 1);
    const pat = checkStr(a[1], 'gsub', 2);
    const repl = a[2];
    const tr = typeof repl;
    if (!(tr === 'string' || tr === 'number' || tr === 'function' || repl instanceof LuaTable)) {
      err("bad argument #3 to 'gsub' (string/function/table expected)");
    }
    const maxN = a[3] === undefined ? Infinity : a[3];
    let p = 0;
    const anchor = pat[0] === '^';
    if (anchor) p = 1;
    let s = 0;
    let n = 0;
    let out = '';
    while (n < maxN) {
      const ms = newState(src, pat);
      const e = doMatch(ms, s, p);
      if (e !== -1) {
        n++;
        const whole = src.slice(s, e);
        let value;
        if (tr === 'string' || tr === 'number') {
          const r = String(repl);
          let res = '';
          for (let i = 0; i < r.length; i++) {
            const c = r[i];
            if (c !== '%') {
              res += c;
              continue;
            }
            i++;
            const d = r[i];
            if (d === '%') res += '%';
            else if (d >= '0' && d <= '9') {
              if (d === '0') res += whole;
              else res += tostr(getCapture(ms, d.charCodeAt(0) - 49, s, e));
            } else err("invalid use of '%' in replacement string");
          }
          value = res;
        } else {
          const caps = captures(ms, s, e, true);
          if (tr === 'function') value = first(repl(caps));
          else value = vm.index(repl, caps[0]);
          if (value === undefined || value === false || value === null) value = whole;
          else if (typeof value === 'number') value = tostr(value);
          else if (typeof value !== 'string') err('invalid replacement value (a ' + (typeof value) + ')');
        }
        out += value;
      }
      if (e !== -1 && e > s) s = e;
      else if (s < src.length) out += src[s++];
      else break;
      if (anchor) break;
    }
    out += src.slice(s);
    return [out, n];
  }

  return {
    find: (a) => strFindAux(a, true),
    match: (a) => strFindAux(a, false),
    gmatch,
    gsub,
    reverse: (a) => [checkStr(a[0], 'reverse', 1).split('').reverse().join('')],
  };
}

module.exports = { makeLib };
