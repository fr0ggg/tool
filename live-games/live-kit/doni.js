// Legenda dei doni e cartellino di chi dona, sopra al gioco. Solo per le live: immagini vere di TikTok servite dal ponte (/doni/<id>).
// Nessuna frase: dono + prezzo + simbolo dell'effetto. Ambra = aiuta, rosso = spaventa. Tasto L = mostra o nasconde la legenda.
(function () {
  'use strict';
  const P = new URLSearchParams(location.search), game = document.currentScript.dataset.gioco;
  let canvas = null, list = [], strip = null, card = null, dot = null, queue = [], busy = false, visible = P.get('legenda') !== 'no';
  const S = (d, x) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">${d.split('|').map((p) => `<path d="${p}"/>`).join('')}${x || ''}</svg>`;
  const ICO = {
    luce: S('M12 2c4 5 6 7.5 6 11.500a6 6 0 0 1-12 0C6 10 9 8.5 12 2z|M12 20a3 3 0 0 1-3-3c0-2 2-2.5 3-5 1 2.5 3 3 3 5a3 3 0 0 1-3 3z'),
    occhio: S('M2 12c3-5 6.5-7 10-7s7 2 10 7c-3 5-6.5 7-10 7s-7-2-10-7z', '<circle cx="12" cy="12" r="3.2"/>'),
    amuleto: S('M7 2l5 7 5-7|M12 9l5 6-5 7-5-7z|M12 9v13'),
    candela: S('M9 11h6v11H9z|M12 11V9|M12 2c2 2.5 2.5 3.5 2.5 4.700a2.5 2.5 0 0 1-5 0C9.5 5.5 10.5 4.5 12 2z'),
    sabotaggio: S('M13 2L5 14h6l-1 8 9-13h-7z'),
    raro: S('M12 2l2.6 6.900L22 9.300l-5.7 4.6 2 7.300L12 17l-6.3 4.2 2-7.300L2 9.300l7.4-.4z'),
    caccia: S('M12 2c5 0 8 4 8 9 0 4-2 6-3 7l-1 4H8l-1-4c-1-1-3-3-3-7 0-5 3-9 8-9z|M10 17c0-3 4-3 4 0', '<circle cx="8.7" cy="11" r="1.7"/><circle cx="15.3" cy="11" r="1.7"/>'),
  };
  ICO.olio = ICO.luce; ICO.lampo = ICO.occhio; ICO.boss = ICO.caccia; ICO.padrone = ICO.caccia;
  const BAD = { sabotaggio: 1, caccia: 1, boss: 1, padrone: 1, raro: 1 };
  const GIFT = S('M4 11h16v10H4z|M3 7h18v4H3z|M12 7v14|M12 7C9 7 7 6 7 4.300S10 2 12 7c2-5 5-4.4 5-2.700S15 7 12 7z');
  const el = (tag, cls, parent) => { const e = document.createElement(tag); e.className = cls; if (parent) parent.appendChild(e); return e; };
  const num = (n) => (n >= 10000 ? Math.round(n / 1000) + 'k' : String(n));

  function pic(src, parent, fallback) {       // l'immagine vera, oppure un simbolo neutro finche' non c'e'
    const b = el('span', 'dl-pic', parent); b.innerHTML = fallback;
    if (!src) return b;
    const i = new Image(); i.referrerPolicy = 'no-referrer'; i.alt = ''; i.onload = () => { b.textContent = ''; b.appendChild(i); }; i.src = src; return b;
  }
  function place() {
    if (!canvas) return; const r = canvas.getBoundingClientRect(), w = r.width;
    for (const e of [strip, card]) { e.style.left = r.left + 'px'; e.style.width = w + 'px'; e.style.fontSize = w / (e === card ? 118 : 100) + 'px'; }
    // sotto la testata di TikTok e sopra la chat: la fascia che negli schermi verticali resta libera
    strip.style.top = r.top + r.height * 0.1 + 'px'; card.style.top = r.top + r.height * (visible && list.length ? 0.187 : 0.1) + 'px';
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
.dl-fx{display:flex;align-items:center;gap:.35em;color:#f0c674}.dl-bad{color:#e07a66}.dl-fx svg{width:3.9em;height:3.9em;display:block}.dl-fx b{font-size:2.7em;font-weight:600;color:#eadfc6;line-height:1}
.dl-card{display:flex;justify-content:center;opacity:0;transform:translateY(-1.5em);transition:opacity .25s,transform .25s}.dl-card.on{opacity:1;transform:none}
.dl-in{display:flex;align-items:center;gap:1.6em;max-width:88em;padding:1em 2.4em 1em 1em;border-radius:6em;background:rgba(8,7,6,.78)}
.dl-in .dl-av{width:8.4em;height:8.4em;border-radius:50%;overflow:hidden;background:#3a3128;flex:none;display:grid;place-items:center}.dl-av img{object-fit:cover}.dl-av i{font:600 4.4em system-ui;font-style:normal}
.dl-in .dl-name{font-size:4.3em;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:10.5em}.dl-in>.dl-pic{width:8.4em;height:8.4em;flex:none}.dl-in .dl-n{font-size:4.3em;font-weight:700}.dl-in .dl-fx svg{width:6em;height:6em}
.dl-dot{width:7px;height:7px;margin:-3px;border-radius:50%;background:#777}.dl-dot.live{background:#4fae62}.dl-dot.prova{background:#d9a441}.dl-dot.attesa{background:#c4513f}`;
    document.head.appendChild(st);
    strip = el('div', 'dl dl-strip', document.body); card = el('div', 'dl dl-card', document.body); dot = el('div', 'dl dl-dot', document.body);
    window.addEventListener('resize', place); setInterval(place, 1000);
    window.addEventListener('keydown', (e) => { if ((e.key === 'l' || e.key === 'L') && !e.ctrlKey && !e.metaKey) { visible = !visible; strip.style.opacity = visible ? 1 : 0; place(); } });
  }
  function setup(d) {
    canvas = document.getElementById('c') || document.getElementById('game'); start();
    list = ((d.legenda || {})[game] || []).slice(0, 7); strip.textContent = ''; strip.style.opacity = visible ? 1 : 0;
    for (const r of list) {
      const e = el('div', 'dl-row', strip); e.dataset.id = r.id; pic(r.img, e, GIFT);
      const f = el('div', 'dl-fx' + (BAD[r.effetto] ? ' dl-bad' : ''), e); f.innerHTML = ICO[r.effetto] || ICO.raro; el('b', '', f).textContent = num(r.monete);
    }
    dot.className = 'dl dl-dot ' + (/^(live|prova|attesa)$/.test(d.stato) ? d.stato : ''); place();
  }
  // i doni a raffica della stessa persona si sommano in un solo cartellino
  let cur = null;
  function show(g) {
    for (const c of [cur].concat(queue)) if (c && c.uid === g.uid && c.gid === g.gid) { c.n += g.n; if (c === cur && c.out) { c.out.textContent = '×' + c.n; c.t = 0; } return; }
    queue.push(g); if (queue.length > 8) queue.splice(0, queue.length - 8); next();
  }
  function next() {
    if (busy || !queue.length) return; busy = true; const g = cur = queue.shift(); g.t = 0; card.textContent = '';
    const b = el('div', 'dl-in', card), av = pic(g.avatar, b, ''); av.classList.add('dl-av'); if (!av.firstChild) el('i', '', av).textContent = (g.name.replace('@', '')[0] || '?').toUpperCase();
    el('span', 'dl-name', b).textContent = g.name; pic(g.img, b, GIFT); g.out = el('span', 'dl-n', b); g.out.textContent = g.n > 1 ? '×' + g.n : '';
    const f = el('span', 'dl-fx' + (BAD[g.fx] ? ' dl-bad' : ''), b); f.innerHTML = ICO[g.fx] || ICO.raro;
    const row = [...strip.children].find((r) => r.dataset.id === g.gid); if (row) row.classList.add('on'); card.classList.add('on');
    const tick = setInterval(() => { g.t += 0.1; if (g.t < (queue.length > 2 ? 1.3 : 2.8)) return; clearInterval(tick); card.classList.remove('on'); if (row) row.classList.remove('on'); cur = null; setTimeout(() => { busy = false; next(); }, 260); }, 100);
  }
  window.DoniLive = {
    setup,
    // restituisce l'effetto per questo gioco ('' se il dono non arriva dal ponte) e mostra chi l'ha mandato
    gift(evt) {
      const fx = evt.effetti && evt.effetti[game]; if (!fx) return '';
      const u = evt.user || {}; start();
      if (canvas) show({ uid: String(u.id), gid: String(evt.giftId), name: String(u.name || '').slice(0, 30), avatar: /^https:\/\//.test(u.avatar || '') ? u.avatar : '', img: evt.img, n: Math.max(1, evt.count | 0), fx });
      return fx;
    },
  };
})();
