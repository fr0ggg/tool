#!/usr/bin/env node
// Ponte TikTok LIVE -> giochi.
// Legge commenti, like, regali, follow e condivisioni di una live e li inoltra
// ai giochi via WebSocket (ws://localhost:8787). Serve anche i giochi su
// http://localhost:8080 cosi' basta un solo comando.
//
//   node server.js <username_tiktok>     collega una live vera
//   node server.js --demo                eventi finti, per provare senza live

const http = require('http');
const fs = require('fs');
const path = require('path');
const { WebSocketServer } = require('ws');

const WS_PORT = Number(process.env.WS_PORT || 8787);
const HTTP_PORT = Number(process.env.HTTP_PORT || 8080);
const GAMES_DIR = path.resolve(__dirname, '..');
const doni = require('./doni')(path.join(GAMES_DIR, 'doni.json'), (m) => console.log(`[doni] ${m}`));
let stato = 'attesa';          // attesa | live | prova

const arg = process.argv[2];
if (!arg) {
  console.log('Uso:  node server.js <username_tiktok>   oppure   node server.js --demo');
  process.exit(1);
}

// ---------- WebSocket verso i giochi ----------
const wss = new WebSocketServer({ port: WS_PORT, host: '127.0.0.1' });
wss.on('connection', (c) => {
  console.log(`[ponte] gioco collegato (${wss.clients.size})`);
  c.send(JSON.stringify(setup()));
});
function setup() { return { type: 'setup', stato, legenda: doni.legend, regole: doni.regole }; }
doni.refresh().then((nuova) => { if (nuova && stato !== 'live') send(setup()); });
function setStato(s) { if (s !== stato) { stato = s; send(setup()); } }
function send(evt) {
  const msg = JSON.stringify(evt);
  for (const c of wss.clients) if (c.readyState === 1) c.send(msg);
}
console.log(`[ponte] WebSocket su ws://localhost:${WS_PORT}`);

// ---------- Server statico per i giochi ----------
const MIME = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8', '.json': 'application/json', '.png': 'image/png',
  '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.mp3': 'audio/mpeg', '.ogg': 'audio/ogg', '.webp': 'image/webp', '.wav': 'audio/wav',
};
http.createServer((req, res) => {
  let rel; try { rel = decodeURIComponent(req.url.split('?')[0]); } catch (_) { res.writeHead(400); return res.end(); }
  const dono = rel.match(/^\/doni\/(\d+)$/);
  if (dono) {
    return doni.image(dono[1]).then((i) => {
      if (!i) { res.writeHead(404); return res.end(); }
      res.writeHead(200, { 'Content-Type': i.type, 'Cache-Control': 'max-age=3600' }); res.end(i.data);
    });
  }
  if (rel.endsWith('/')) rel += 'index.html';
  const file = path.join(GAMES_DIR, rel);
  const blocked = !file.startsWith(GAMES_DIR + path.sep) ||
    rel.startsWith('/bridge/') || rel.includes('node_modules');
  if (blocked) { res.writeHead(403); return res.end('vietato'); }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); return res.end('non trovato'); }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(file)] || 'application/octet-stream' });
    res.end(data);
  });
}).listen(HTTP_PORT, '127.0.0.1', () => {
  console.log(`[ponte] La Veglia:      http://localhost:${HTTP_PORT}/la-veglia/`);
  console.log(`[ponte] Corridoio 404:  http://localhost:${HTTP_PORT}/corridoio-404/`);
});

// ---------- Normalizzazione utente ----------
// name e' l'id TikTok (@nome_utente), quello che si vede nel gioco; il nickname e' solo un ripiego.
function toUser(u) {
  u = u || {};
  const pic = u.avatarThumb || u.profilePicture || {};
  const urls = pic.urlList || pic.urls || pic.url || [];
  const handle = String(u.displayId || u.uniqueId || '').replace(/^@/, '');
  return {
    id: String(u.id || u.userId || handle || 'anon'),
    name: handle ? `@${handle}` : String(u.nickname || 'guest'),
    avatar: (Array.isArray(urls) ? urls[0] : urls) || '',
  };
}

// ---------- Doni ----------
// diamonds = monete di UN dono, count = quanti ne sono arrivati adesso.
function sendGift(user, id, nome, each, count) {
  send({
    type: 'gift', user, giftId: String(id), giftName: nome, diamonds: each, count,
    img: doni.has(id) ? `/doni/${id}` : '', effetti: doni.effects(id, each, each * count),
  });
}
// I doni a raffica (tipo 1) arrivano con un contatore che sale: si manda subito la differenza, senza aspettare la fine.
const serie = new Map();
function nuovi(d, tipo, chi) {
  const n = Math.max(1, Number(d.repeatCount || 1));
  if (tipo !== 1) return n;
  const k = `${chi}|${d.giftId}|${d.groupId || ''}`, prima = serie.get(k) || { n: 0 };
  serie.set(k, { n: Math.max(n, prima.n), t: Date.now(), fine: !!d.repeatEnd });
  if (serie.size > 500) for (const [q, v] of serie) if (Date.now() - v.t > 120000) serie.delete(q);
  // senza groupId una serie nuova riparte da capo
  return !d.groupId && prima.fine && !d.repeatEnd ? n : Math.max(0, n - prima.n);
}

// ---------- Modalita' demo ----------
function startDemo() {
  console.log('[ponte] modalita DEMO: eventi finti');
  const names = ['Giulia_xo', 'marco.rossi', 'LucaGamer99', 'sofi.ia', 'Fra_Tok', 'alessia.b',
    'ilTeo', 'chiaretta_', 'DavideFN', 'martina.love', 'Pietro_07', 'noemi.exe'];
  const words = ['apri', 'chiudi', '1', '2', '3', 'sbarra', 'fammi entrare', 'aiuto', 'ahah', 'apri apri'];
  const gifts = doni.legend['corridoio-404'];
  stato = 'prova';
  const pick = (a) => a[Math.floor(Math.random() * a.length)];
  const user = () => { const n = pick(names); return { id: n, name: `@${n.toLowerCase()}`, avatar: '' }; };
  setInterval(() => send({ type: 'comment', user: user(), text: pick(words) }), 900);
  setInterval(() => send({ type: 'like', user: user(), count: 1 + Math.floor(Math.random() * 15) }), 700);
  setInterval(() => {
    if (!gifts.length) return;
    const g = gifts[Math.min(gifts.length - 1, Math.floor(Math.random() ** 1.6 * gifts.length))];
    sendGift(user(), g.id, g.nome, g.monete, 1);
  }, 9000);
  setInterval(() => send({ type: Math.random() < 0.5 ? 'follow' : 'share', user: user() }), 25000);
}

// ---------- Live vera ----------
async function startLive(username) {
  const { TikTokLiveConnection, WebcastEvent } = require('tiktok-live-connector');
  const E = WebcastEvent || {};
  const conn = new TikTokLiveConnection(username, { enableExtendedGiftInfo: true, processInitialData: false });

  conn.on(E.CHAT || 'chat', (d) => {
    const text = d.comment || d.content || '';
    if (text) send({ type: 'comment', user: toUser(d.user), text: String(text) });
  });
  conn.on(E.LIKE || 'like', (d) => {
    send({ type: 'like', user: toUser(d.user), count: Number(d.likeCount || d.count || 1) });
  });
  conn.on(E.GIFT || 'gift', (d) => {
    const g = d.gift || d.giftDetails || {}, x = d.extendedGiftInfo || {};
    const id = String(d.giftId || g.id || x.id || ''), user = toUser(d.user);
    const count = nuovi(d, Number(g.type || g.giftType || x.type || d.giftType || 0), user.id);
    if (!count) return;
    doni.learn(g.id ? g : { ...g, id }); doni.learn(x);
    const each = Number(g.diamondCount || x.diamond_count || x.diamondCount || 1);
    sendGift(user, id, String(g.name || g.giftName || x.name || 'Dono'), each, count);
  });
  conn.on(E.FOLLOW || 'follow', (d) => send({ type: 'follow', user: toUser(d.user) }));
  conn.on(E.SHARE || 'share', (d) => send({ type: 'share', user: toUser(d.user) }));
  conn.on(E.STREAM_END || 'streamEnd', () => { console.log('[ponte] la live e terminata'); setStato('attesa'); });
  conn.on('error', (e) => console.log(`[ponte] avviso: ${(e && (e.info || e.message)) || e}`));

  let retry = null;
  const later = (ms) => { if (!retry) retry = setTimeout(() => { retry = null; connect(); }, ms); };
  const connect = async () => {
    try {
      const state = await conn.connect();
      console.log(`[ponte] collegato alla live di @${username} (stanza ${state.roomId})`);
      doni.load(conn.availableGifts);
      console.log(doni.size ? `[doni] ${doni.size} doni veri di TikTok` : '[doni] elenco non ricevuto: uso gli ultimi salvati');
      stato = 'live'; send(setup());
    } catch (err) {
      console.log(`[ponte] collegamento fallito: ${err && err.message ? err.message : err}`);
      console.log('[ponte] riprovo tra 15 secondi (la live deve essere attiva)');
      later(15000);
    }
  };
  conn.on('disconnected', () => {
    console.log('[ponte] disconnesso, riprovo tra poco');
    setStato('attesa');
    later(10000);
  });
  connect();
}

if (arg === '--demo') startDemo();
else startLive(arg.replace(/^@/, ''));
