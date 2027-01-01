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

const arg = process.argv[2];
if (!arg) {
  console.log('Uso:  node server.js <username_tiktok>   oppure   node server.js --demo');
  process.exit(1);
}

// ---------- WebSocket verso i giochi ----------
const wss = new WebSocketServer({ port: WS_PORT });
wss.on('connection', () => console.log(`[ponte] gioco collegato (${wss.clients.size})`));
function send(evt) {
  const msg = JSON.stringify(evt);
  for (const c of wss.clients) if (c.readyState === 1) c.send(msg);
}
console.log(`[ponte] WebSocket su ws://localhost:${WS_PORT}`);

// ---------- Server statico per i giochi ----------
const MIME = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8', '.json': 'application/json', '.png': 'image/png',
  '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.mp3': 'audio/mpeg', '.wav': 'audio/wav',
};
http.createServer((req, res) => {
  let rel = decodeURIComponent(req.url.split('?')[0]);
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
}).listen(HTTP_PORT, () => {
  console.log(`[ponte] La Veglia:      http://localhost:${HTTP_PORT}/la-veglia/`);
  console.log(`[ponte] Corridoio 404:  http://localhost:${HTTP_PORT}/corridoio-404/`);
});

// ---------- Normalizzazione utente ----------
function toUser(u) {
  u = u || {};
  const pic = u.avatarThumb || u.profilePicture || {};
  const urls = pic.urlList || pic.urls || pic.url || [];
  return {
    id: String(u.id || u.userId || u.displayId || u.uniqueId || 'anon'),
    name: String(u.nickname || u.displayId || u.uniqueId || 'anonimo'),
    avatar: (Array.isArray(urls) ? urls[0] : urls) || '',
  };
}

// ---------- Modalita' demo ----------
function startDemo() {
  console.log('[ponte] modalita DEMO: eventi finti');
  const names = ['Giulia_xo', 'marco.rossi', 'LucaGamer99', 'sofi.ia', 'Fra_Tok', 'alessia.b',
    'ilTeo', 'chiaretta_', 'DavideFN', 'martina.love', 'Pietro_07', 'noemi.exe'];
  const words = ['apri', 'chiudi', '1', '2', '3', 'sbarra', 'fammi entrare', 'aiuto', 'ahah', 'apri apri'];
  const gifts = [['Rosa', 1], ['TikTok', 1], ['Cuore con le dita', 5], ['Profumo', 20],
    ['Ciambella', 30], ['Cappello', 99], ['Cigno', 699]];
  const pick = (a) => a[Math.floor(Math.random() * a.length)];
  const user = () => { const n = pick(names); return { id: n, name: n, avatar: '' }; };
  setInterval(() => send({ type: 'comment', user: user(), text: pick(words) }), 900);
  setInterval(() => send({ type: 'like', user: user(), count: 1 + Math.floor(Math.random() * 15) }), 700);
  setInterval(() => {
    const r = Math.random();
    const g = r < 0.6 ? pick(gifts.slice(0, 3)) : r < 0.88 ? pick(gifts.slice(3, 5)) : r < 0.97 ? gifts[5] : gifts[6];
    send({ type: 'gift', user: user(), giftName: g[0], diamonds: g[1], count: 1 });
  }, 9000);
  setInterval(() => send({ type: Math.random() < 0.5 ? 'follow' : 'share', user: user() }), 25000);
}

// ---------- Live vera ----------
async function startLive(username) {
  const { TikTokLiveConnection, WebcastEvent } = require('tiktok-live-connector');
  const E = WebcastEvent || {};
  const conn = new TikTokLiveConnection(username, { enableExtendedGiftInfo: true });

  conn.on(E.CHAT || 'chat', (d) => {
    const text = d.comment || d.content || '';
    if (text) send({ type: 'comment', user: toUser(d.user), text: String(text) });
  });
  conn.on(E.LIKE || 'like', (d) => {
    send({ type: 'like', user: toUser(d.user), count: Number(d.likeCount || d.count || 1) });
  });
  conn.on(E.GIFT || 'gift', (d) => {
    const g = d.giftDetails || d.gift || d.extendedGiftInfo || {};
    const type = Number(g.giftType || g.type || d.giftType || 0);
    // I regali "a serie" (tipo 1) arrivano piu' volte: contiamo solo la fine della serie.
    if (type === 1 && !d.repeatEnd) return;
    const each = Number(g.diamondCount || g.diamond_count || d.diamondCount || 1);
    const count = Number(d.repeatCount || 1);
    send({
      type: 'gift', user: toUser(d.user),
      giftName: String(g.giftName || g.name || d.giftName || 'Regalo'),
      diamonds: each * count, count,
    });
  });
  conn.on(E.FOLLOW || 'follow', (d) => send({ type: 'follow', user: toUser(d.user) }));
  conn.on(E.SHARE || 'share', (d) => send({ type: 'share', user: toUser(d.user) }));
  conn.on(E.STREAM_END || 'streamEnd', () => console.log('[ponte] la live e terminata'));

  let retry = null;
  const later = (ms) => { if (!retry) retry = setTimeout(() => { retry = null; connect(); }, ms); };
  const connect = async () => {
    try {
      const state = await conn.connect();
      console.log(`[ponte] collegato alla live di @${username} (stanza ${state.roomId})`);
    } catch (err) {
      console.log(`[ponte] collegamento fallito: ${err && err.message ? err.message : err}`);
      console.log('[ponte] riprovo tra 15 secondi (la live deve essere attiva)');
      later(15000);
    }
  };
  conn.on('disconnected', () => {
    console.log('[ponte] disconnesso, riprovo tra poco');
    later(10000);
  });
  connect();
}

if (arg === '--demo') startDemo();
else startLive(arg.replace(/^@/, ''));
