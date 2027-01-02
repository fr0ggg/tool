// La Veglia — collegamento al bridge WebSocket, modalità demo, pannello debug.
(function () {
  'use strict';
  if (window.MOBILE) return;             // sul telefono si gioca da soli: niente rete, spettatori finti o pannello debug
  const C = window.CONFIG, V = window.Veglia;
  const params = new URLSearchParams(location.search);

  // ---------- WebSocket (riconnessione silenziosa) ----------
  const wsUrl = params.get('ws') || C.wsUrl;
  let ws = null, wsState = 'off';
  function connect() {
    try {
      ws = new WebSocket(wsUrl); wsState = 'connessione…';
      ws.onopen = () => { wsState = 'connesso'; };
      ws.onmessage = (m) => {
        let data; try { data = JSON.parse(m.data); } catch (e) { return; }
        if (Array.isArray(data)) data.forEach(V.handleLiveEvent); else V.handleLiveEvent(data);
      };
      ws.onerror = () => { /* silenzioso */ };
      ws.onclose = () => { wsState = 'non connesso'; setTimeout(connect, C.wsRetryMs); };
    } catch (e) { wsState = 'non connesso'; setTimeout(connect, C.wsRetryMs); }
  }
  if (params.get('ws') !== 'off') connect();

  // ---------- spettatori finti ----------
  const FAKE = ['giulia.tok', 'matteo_99', 'sara.dreams', 'ste_fano', 'kekko.live', 'marty_na', 'lucaa_x', 'viola.m', 'jacopo_ttk',
    'bea_trix', 'ema.nuele', 'robi_one', 'ludo.vica', 'andre_ax', 'carlotta.s', 'mirko_zz', 'asia.rm', 'davidone', 'fede.rica', 'gio_vanni'];
  function fakeAvatar(name) {
    // avatar colorato generato al volo (data URL) per provare il percorso "immagine"
    const c = document.createElement('canvas'); c.width = c.height = 96; const x = c.getContext('2d');
    const h = window.VArt.hash(name) % 360;
    x.fillStyle = `hsl(${h},70%,45%)`; x.fillRect(0, 0, 96, 96);
    x.fillStyle = `hsl(${(h + 150) % 360},80%,70%)`; x.beginPath(); x.arc(48, 40, 22, 0, 7); x.fill();
    x.beginPath(); x.ellipse(48, 96, 36, 34, 0, 0, 7); x.fill();
    x.fillStyle = `hsl(${(h + 60) % 360},90%,60%)`; x.fillRect(0, 0, 96, 14);
    return c.toDataURL('image/png');
  }
  const fakeUsers = FAKE.map((n, i) => ({ id: 'demo:' + n, name: n, avatar: i % 3 === 2 ? null : fakeAvatar(n) }));
  const anyUser = () => fakeUsers[Math.floor(Math.random() * fakeUsers.length)];
  const PHRASES = ['ciao a tutti', 'che ansia', 'io entro!', 'fammi entrare', 'aiuto', 'bellissimo', 'ho paura', 'chi è quello??', 'guarda la mano', 'nooo'];

  function demoTick() {
    const p = V.peek(), r = Math.random(), u = anyUser();
    if (r < 0.5) {
      let text = PHRASES[Math.floor(Math.random() * PHRASES.length)];
      if (p.visitor && Math.random() < 0.6) {
        const right = p.visitor.mimic ? 'chiudi!!' : 'apri apri';
        const wrong = p.visitor.mimic ? 'apri dai' : 'sbarra subito';
        text = Math.random() < 0.68 ? right : wrong;
      }
      V.handleLiveEvent({ type: 'comment', user: u, text });
    } else if (r < 0.86) V.handleLiveEvent({ type: 'like', user: u, count: 1 + Math.floor(Math.random() * 14) });
    else if (r < 0.92) V.handleLiveEvent({ type: 'gift', user: u, giftName: 'Rosa', diamonds: 1, count: 1 + Math.floor(Math.random() * 4) });
    else if (r < 0.95) V.handleLiveEvent({ type: 'gift', user: u, giftName: 'Ciambella', diamonds: 30, count: 1 });
    else if (r < 0.972) V.handleLiveEvent({ type: 'gift', user: u, giftName: 'Cappello', diamonds: 99, count: 1 });
    else if (r < 0.98) V.handleLiveEvent({ type: 'gift', user: u, giftName: 'Galassia', diamonds: 1000, count: 1 });
    else V.handleLiveEvent({ type: Math.random() < 0.5 ? 'follow' : 'share', user: u });
    setTimeout(demoTick, (350 + Math.random() * 1100) / V.SPEED);
  }
  if (V.DEMO) setTimeout(demoTick, 800);

  // ---------- pannello debug (tasto D) ----------
  const el = document.getElementById('debug');
  const gift = (name, d, n) => () => V.handleLiveEvent({ type: 'gift', user: anyUser(), giftName: name, diamonds: d, count: n || 1 });
  const sab = (kind) => () => { V.debug.sabotage(kind); gift('Cappello', 99)(); };
  const BUTTONS = [
    ['commento', () => V.handleLiveEvent({ type: 'comment', user: anyUser(), text: 'ciao!' })],
    ['commento "apri"', () => V.handleLiveEvent({ type: 'comment', user: anyUser(), text: 'APRI!!' })],
    ['commento "chiudi"', () => V.handleLiveEvent({ type: 'comment', user: anyUser(), text: 'chiudi chiudi' })],
    ['like x10', () => V.handleLiveEvent({ type: 'like', user: anyUser(), count: 10 })],
    ['like x100', () => V.handleLiveEvent({ type: 'like', user: anyUser(), count: 100 })],
    ['regalo 1◆ (olio)', gift('Rosa', 1)],
    ['regalo 30◆ (lampo)', gift('Ciambella', 30)],
    ['regalo 99◆ (sabotaggio a caso)', gift('Cappello', 99)],
    ['sabotaggio: folata', sab('gust')],
    ['sabotaggio: tempo dimezzato', sab('halve')],
    ['sabotaggio: doppio colpo', sab('double')],
    ['regalo 1000◆ (BOSS)', gift('Galassia', 1000)],
    ['follow', () => V.handleLiveEvent({ type: 'follow', user: anyUser() })],
    ['share', () => V.handleLiveEvent({ type: 'share', user: anyUser() })],
    ['prossimo = mimic', () => V.debug.force('mimic')],
    ['prossimo = umano', () => V.debug.force('human')],
    ['salta un\'ora', () => V.debug.skipHour()],
    ['-1 candela', () => V.debug.loseLife()],
    ['lanterna a 0', () => V.debug.setLantern(0)],
    ['azzera record', () => V.debug.resetStore()]
  ];
  const h = document.createElement('h4'); h.textContent = 'DEBUG · La Veglia'; el.appendChild(h);
  BUTTONS.forEach(([label, fn]) => { const b = document.createElement('button'); b.textContent = label; b.dataset.dbg = label; b.addEventListener('click', fn); el.appendChild(b); });
  const sel = document.createElement('div');
  Object.keys(V.TELLS).filter(k => k !== 'boss').forEach(k => { const b = document.createElement('button'); b.textContent = 'segno: ' + k; b.dataset.dbg = 'tell:' + k; b.addEventListener('click', () => V.debug.forceTell(k)); sel.appendChild(b); });
  el.appendChild(sel);
  const pre = document.createElement('pre'); el.appendChild(pre);
  let open = false;
  window.addEventListener('keydown', (e) => {
    if (e.key.toLowerCase() === 'd' && !e.ctrlKey && !e.metaKey && !e.altKey) { open = !open; el.style.display = open ? 'block' : 'none'; }
  });
  setInterval(() => {
    if (!open) return;
    const p = V.peek();
    pre.textContent = `ws: ${wsState} (${wsUrl})\nfase: ${p.phase}  ora: ${p.clock}  notte: ${p.night}\ncandele: ${p.lives}  anime: ${p.souls}  mimic nascosti: ${p.hiddenMimics}\nlanterna: ${p.lantern}  coda: ${p.queue}  speciali: ${p.special}\n` +
      (p.visitor ? `visitatore: ${p.visitor.name} → ${p.visitor.mimic ? 'MIMIC (' + p.visitor.tell + ')' : 'umano'}` : 'visitatore: —');
  }, 250);
})();
