// Legenda dei doni e cartellino di chi dona, sopra al gioco. Solo per le live: immagini vere di TikTok servite dal ponte (/doni/<id>).
// Dono, una o due parole in inglese su cosa fa, prezzo. Ambra = aiuta, rosso = spaventa. Tasto L = mostra o nasconde la legenda.
(function () {
  'use strict';
  const P = new URLSearchParams(location.search), game = document.currentScript.dataset.gioco;
  let canvas = null, list = [], strip = null, card = null, dot = null, bar = null, call = null, tag = null, queue = [], busy = false, visible = P.get('legenda') !== 'no';
  const TXT = { luce: 'LIGHT', olio: 'LIGHT', occhio: 'SAFE DOOR', lampo: 'REVEAL', amuleto: 'EXTRA LIFE', candela: 'EXTRA LIFE', sabotaggio: 'HARDER', raro: 'RARE EVENT',
    caccia: 'MONSTER CHASE', boss: 'BOSS FIGHT', padrone: game === 'la-veglia' ? 'SECRET EVENT' : 'SECRET MONSTER' };
  const BAD = { sabotaggio: 1, caccia: 1, boss: 1, padrone: 1, raro: 1 };
  const GIFT = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"><path d="M4 11h16v10H4zM3 7h18v4H3zM12 7v14M12 7C9 7 7 6 7 4.3S10 2 12 7c2-5 5-4.4 5-2.7S15 7 12 7z"/></svg>';
  const el = (tag, cls, parent) => { const e = document.createElement(tag); e.className = cls; if (parent) parent.appendChild(e); return e; };
  const num = (n) => (n >= 10000 ? Math.round(n / 1000) + 'k' : String(n));

  function pic(src, parent, fallback) {       // l'immagine vera, oppure un simbolo neutro finche' non c'e'
    const b = el('span', 'dl-pic', parent); b.innerHTML = fallback;
    if (!src) return b;
    const i = new Image(); i.referrerPolicy = 'no-referrer'; i.alt = ''; i.onload = () => { b.textContent = ''; b.appendChild(i); }; i.src = src; return b;
  }
  // quanto e' viva la chat nell'ultimo minuto: serve a dare alla sfida una forza giusta per 10 o per 10000 spettatori
  const bucket = new Array(12).fill(0), voci = new Map(); let bNow = 0;
  setInterval(() => { bNow = (bNow + 1) % 12; bucket[bNow] = 0; const t = Date.now(); for (const [k, v] of voci) if (t - v > 60000) voci.delete(k); }, 5000);
  let regole = {}, stato = '', off = false, tagT = 0;
  const goal = { n: 0, max: 500, t0: Date.now() };
  const clou = { on: false, hp: 0, max: 1, last: Date.now() };

  // ---- chi ha donato di piu' stasera (vale per tutti e due i giochi; si azzera dopo 4 ore di pausa)
  let sera = { t: 0, u: {} }, lead = '', topAt = 0;
  try { const s = JSON.parse(localStorage.getItem('live.serata')); if (s && s.u && Date.now() - s.t < 4 * 3600e3) sera = s; } catch (_) { /* prima volta */ }
  function addTop(u, n) {
    const o = sera.u[u.uid] = sera.u[u.uid] || { n: 0 }; o.n += n; o.name = u.name; o.avatar = u.avatar; sera.t = Date.now();
    const b = best(); if (b && b.uid !== lead) { lead = b.uid; topAt = Date.now() + 1500; }
    if (stato === 'live') try { localStorage.setItem('live.serata', JSON.stringify(sera)); } catch (_) { /* pieno */ }
  }
  function best() { let b = null; for (const k in sera.u) if (!b || sera.u[k].n > b.n) b = Object.assign({ uid: k }, sera.u[k]); return b; }
  function topTick() {         // ogni tanto, e solo se il posto e' libero
    if (regole.migliore === false || busy || queue.length || off || clou.on || Date.now() - tagT < 2000 || Date.now() < topAt) return;
    const b = best(); if (!b) return; topAt = Date.now() + 45000;
    show({ tipo: 'top', uid: b.uid, gid: 'top', name: b.name, avatar: b.avatar, n: 1, txt: 'TOP GIFTER', dur: 5 });
  }

  function paint() {
    if (!bar) return; const c = clou.on; bar.className = 'dl dl-bar' + (c ? ' clou' : '');
    bar.firstChild.firstChild.style.width = Math.max(0, Math.min(1, c ? clou.hp / clou.max : goal.n / goal.max)) * 100 + '%';
    document.body.classList.toggle('dl-clou', c); document.body.classList.toggle('dl-off', off);
  }
  const serie = new Map();     // voti giusti di fila
  function vote(u, ok) {
    const id = String(u.id), n = ok ? (serie.get(id) || 0) + 1 : 0; serie.set(id, n); if (serie.size > 3000) serie.delete(serie.keys().next().value);
    return n === 3 || (n && n % 5 === 0) ? n : 0;
  }
  const safe = (a) => (/^https:\/\//.test(a || '') ? a : '');

  function place() {
    if (!canvas) return; const r = canvas.getBoundingClientRect(), w = r.width;
    for (const e of [strip, card, bar, call]) { e.style.left = r.left + 'px'; e.style.width = w + 'px'; e.style.fontSize = w / (e === card ? 118 : 100) + 'px'; }
    // sotto la testata di TikTok e sopra la chat: la fascia che negli schermi verticali resta libera
    strip.style.top = r.top + r.height * 0.1 + 'px'; card.style.top = r.top + r.height * (visible && list.length ? 0.221 : 0.118) + 'px';
    bar.style.top = r.top + r.height * (clou.on ? 0.115 : visible && list.length ? 0.207 : 0.1) + 'px'; call.style.top = r.top + r.height * 0.13 + 'px';
    dot.style.left = r.left + w * 0.5 + 'px'; dot.style.top = r.top + r.height * 0.985 + 'px';
  }
  function start() {
    if (strip) return;
    const st = document.createElement('style');
    st.textContent = `.dl{position:fixed;z-index:5;pointer-events:none;font-family:system-ui,-apple-system,"Segoe UI",sans-serif;color:#eadfc6;box-sizing:border-box}
.dl-strip{display:flex;justify-content:center;gap:1em;transition:opacity .5s}
.dl-row{width:12.4em;display:flex;flex-direction:column;align-items:center;gap:.5em;padding:.9em 0 .8em;border-radius:1.8em;background:rgba(8,7,6,.5);transition:background .3s,transform .3s}
.dl-row.on{transform:scale(1.14);background:rgba(8,7,6,.85)}
.dl-pic{display:block;width:8em;height:8em}.dl-pic img{width:100%;height:100%;object-fit:contain;display:block}.dl-pic svg{width:100%;height:100%;opacity:.55}
.dl-txt{padding:0 .25em;font-size:2.15em;font-weight:700;line-height:1.08;height:2.2em;display:flex;align-items:center;text-align:center;color:#f4cf80}.dl-what{font-size:3.1em;font-weight:700;color:#f4cf80;line-height:1.05;max-width:5.5em}.dl .dl-bad{color:#ff8f78}
.dl-eur{font-size:2.3em;font-weight:500;line-height:1;opacity:.85}.dl-eur::before{content:'';display:inline-block;width:.62em;height:.62em;border-radius:50%;background:#e9b53c;margin-right:.28em}
.dl-card{display:flex;justify-content:center;opacity:0;transform:translateY(-1.5em);transition:opacity .25s,transform .25s}.dl-card.on{opacity:1;transform:none}
.dl-in{display:flex;align-items:center;gap:1.6em;max-width:88em;padding:1em 2.4em 1em 1em;border-radius:6em;background:rgba(8,7,6,.78)}
.dl-in .dl-av{width:8.4em;height:8.4em;border-radius:50%;overflow:hidden;background:#3a3128;flex:none;display:grid;place-items:center}.dl-av img{object-fit:cover}.dl-av i{font:600 4.4em system-ui;font-style:normal}
.dl-in .dl-name{font-size:4.3em;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:10.5em}.dl-in>.dl-pic{width:8.4em;height:8.4em;flex:none}.dl-in .dl-n{font-size:4.3em;font-weight:700}
.dl-dot{width:7px;height:7px;margin:-3px;border-radius:50%;background:#777}.dl-dot.live{background:#4fae62}.dl-dot.prova{background:#d9a441}.dl-dot.attesa{background:#c4513f}`;
    st.textContent += `
.dl-bar{display:flex;justify-content:center;transition:opacity .4s}.dl-bar>i{width:92.8em;height:.75em;border-radius:1em;background:rgba(8,7,6,.5);overflow:hidden}.dl-bar>i>i{display:block;height:100%;width:0;border-radius:1em;background:#f0788a;transition:width .35s}
.dl-bar.clou>i{width:80em;height:2.2em;background:rgba(8,7,6,.75)}.dl-bar.clou>i>i{background:#d3321f}
.dl-call{text-align:center;opacity:0;transition:opacity .4s}.dl-call b{font-size:5em;font-weight:800;letter-spacing:.03em;color:#fff;text-shadow:0 0 .5em #000,0 0 .2em #000}
.dl .dl-una{white-space:nowrap;max-width:none}
.dl-clou .dl-strip{opacity:0!important}.dl-clou .dl-call{opacity:1}.dl-off .dl-strip,.dl-off .dl-card,.dl-off .dl-bar,.dl-off .dl-call,.dl-off .dl-tag{opacity:0!important}
.dl-tag{display:flex;align-items:center;gap:.35em;transform:translate(-50%,-50%);transition:opacity .2s;opacity:0;white-space:nowrap;text-shadow:0 0 .4em #000,0 0 .15em #000}.dl-tag .dl-av{width:1.9em;height:1.9em;border-radius:50%;overflow:hidden;background:#3a1a14;border:.1em solid #ff8f78;display:grid;place-items:center}.dl-tag .dl-av i{font-size:1em}.dl-tag b{font-weight:700;color:#ffd9cf}`;
    document.head.appendChild(st);
    strip = el('div', 'dl dl-strip', document.body); card = el('div', 'dl dl-card', document.body); dot = el('div', 'dl dl-dot', document.body);
    bar = el('div', 'dl dl-bar', document.body); el('i', '', el('i', '', bar)); call = el('div', 'dl dl-call', document.body); el('b', '', call); tag = el('div', 'dl dl-tag', document.body);
    setInterval(() => { topTick(); if (Date.now() - tagT > 120) tag.style.opacity = 0; }, 200); setInterval(paint, 250);
    window.addEventListener('resize', place); setInterval(place, 1000);
    window.addEventListener('keydown', (e) => { if ((e.key === 'l' || e.key === 'L') && !e.ctrlKey && !e.metaKey) { visible = !visible; strip.style.opacity = visible ? 1 : 0; place(); } });
  }
  function setup(d) {
    canvas = document.getElementById('c') || document.getElementById('game'); start();
    regole = d.regole || {}; stato = d.stato; if (!goal.ok) { goal.ok = true; goal.max = Math.max(20, Number(regole.like_obiettivo) || 500); }
    list = ((d.legenda || {})[game] || []).slice(0, 7); strip.textContent = ''; strip.style.opacity = visible ? 1 : 0;
    for (const r of list) {
      const e = el('div', 'dl-row', strip); e.dataset.id = r.id; pic(r.img, e, GIFT);
      el('div', 'dl-txt' + (BAD[r.effetto] ? ' dl-bad' : ''), e).textContent = TXT[r.effetto] || ''; el('div', 'dl-eur', e).textContent = num(r.monete);
    }
    dot.className = 'dl dl-dot ' + (/^(live|prova|attesa)$/.test(d.stato) ? d.stato : ''); place();
  }
  function face(g, b) { const av = pic(g.avatar, b, ''); av.classList.add('dl-av'); if (!av.firstChild) el('i', '', av).textContent = (g.name.replace('@', '')[0] || '?').toUpperCase(); }
  // i doni a raffica della stessa persona si sommano in un solo cartellino
  let cur = null;
  function show(g) {
    for (const c of [cur].concat(queue)) if (c && c.uid === g.uid && c.gid === g.gid) { c.n += g.n; if (c === cur && c.out) { c.out.textContent = '×' + c.n; c.t = 0; } return; }
    queue.push(g); if (queue.length > 8) queue.splice(0, queue.length - 8); next();
  }
  function next() {
    if (busy || !queue.length) return; busy = true; const g = cur = queue.shift(); g.t = 0; card.textContent = '';
    const b = el('div', 'dl-in', card); face(g, b);
    el('span', 'dl-name', b).textContent = g.name; if (!g.tipo) { pic(g.img, b, GIFT); g.out = el('span', 'dl-n', b); g.out.textContent = g.n > 1 ? '×' + g.n : ''; }
    el('span', 'dl-what' + (g.tipo ? ' dl-una' : '') + (BAD[g.fx] ? ' dl-bad' : ''), b).textContent = g.txt || TXT[g.fx] || '';
    const row = [...strip.children].find((r) => r.dataset.id === g.gid); if (row) row.classList.add('on'); card.classList.add('on');
    const tick = setInterval(() => { if (off) return; g.t += 0.1; if (g.t < (queue.length > 2 ? 1.3 : g.tipo && queue.length ? 1.8 : g.dur || 2.8)) return; clearInterval(tick); card.classList.remove('on'); if (row) row.classList.remove('on'); cur = null; setTimeout(() => { busy = false; next(); }, 260); }, 100);
  }
  window.DoniLive = {
    setup,
    // restituisce l'effetto per questo gioco ('' se il dono non arriva dal ponte) e mostra chi l'ha mandato
    gift(evt) {
      const fx = evt.effetti && evt.effetti[game]; if (!fx) return '';
      const u = evt.user || {}; start();
      addTop({ uid: String(u.id), name: String(u.name || '').slice(0, 30), avatar: safe(u.avatar) }, Math.max(1, evt.diamonds | 0) * Math.max(1, evt.count | 0));
      if (canvas) show({ uid: String(u.id), gid: String(evt.giftId), name: String(u.name || '').slice(0, 30), avatar: /^https:\/\//.test(u.avatar || '') ? u.avatar : '', img: evt.img, n: Math.max(1, evt.count | 0), fx });
      return fx;
    },
    // like: riempiono la linea. Vero quando e' piena: il gioco fa succedere qualcosa di raro
    like(n) {
      if (!canvas) return false; bucket[bNow] += n; if (clou.on) { clou.hp -= n; return false; }
      goal.n += n; if (goal.n < goal.max) return false;
      const s = (Date.now() - goal.t0) / 1000, base = Math.max(20, Number(regole.like_obiettivo) || 500);      // si adatta: circa uno ogni 2-5 minuti
      goal.max = Math.round(Math.max(base * 0.5, goal.max * (s < 40 ? 3 : s < 120 ? 1.6 : s > 300 ? 0.75 : 1))); goal.n = 0; goal.t0 = Date.now(); return true;
    },
    voice(u) { voci.set(String(u.id), Date.now()); },
    // esito dei voti di un turno: [{u, ok}]. Il premio si vede dopo, per non svelare la porta
    votes(l) {
      let b = null; for (const v of l) { const n = vote(v.u, v.ok); if (n && (!b || n > b.n)) b = { u: v.u, n }; }
      if (b && canvas) setTimeout(() => show({ tipo: 'serie', uid: String(b.u.id), gid: 'serie', name: String(b.u.name).slice(0, 30), avatar: safe(b.u.avatar), n: 1, txt: b.n + ' RIGHT IN A ROW' }), 4200);
    },
    buio(x) { if (off !== !!x) { off = !!x; paint(); } },          // durante gli spaventi lo schermo resta pulito
    // nome e foto addosso a un mostro; x, y da 0 a 1, k = grandezza. Va richiamata a ogni fotogramma
    tag(u, x, y, k) {
      if (!canvas || !tag) return; const r = canvas.getBoundingClientRect(); tagT = Date.now();
      if (tag.dataset.id !== String(u.id)) { tag.dataset.id = String(u.id); tag.textContent = ''; face({ avatar: safe(u.avatar), name: String(u.name) }, tag); el('b', '', tag).textContent = String(u.name).slice(0, 26); }
      tag.style.left = r.left + r.width * Math.max(0.24, Math.min(0.76, x)) + 'px'; tag.style.top = r.top + r.height * y + 'px'; tag.style.fontSize = r.width * 0.036 * k + 'px'; tag.style.opacity = 1;
    },
    // la sfida di tutta la chat
    clou: {
      get on() { return clou.on; }, get hp() { return clou.hp; }, get max() { return clou.max; },
      due() { const m = P.has('clou') ? Number(P.get('clou')) / 60 : Number(regole.minuti_boss == null ? 10 : regole.minuti_boss); return !!canvas && m > 0 && Date.now() - clou.last > m * 60000; },
      start(txt) {
        const l = bucket.reduce((a, b) => a + b, 0); clou.max = clou.hp = Math.round(Math.max(40, Math.min(20000, l * 0.5 + voci.size * 5)));
        clou.on = true; call.firstChild.textContent = txt; paint(); place();
      },
      hit(n) { clou.hp -= n; }, pct(p) { clou.hp -= clou.max * p; },
      end() { if (!clou.on) return; clou.on = false; clou.last = Date.now(); paint(); place(); },
    },
  };
})();
