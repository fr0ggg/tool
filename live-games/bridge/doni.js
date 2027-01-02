// Doni: elenco vero di TikTok (nomi, prezzi, immagini), legenda dei giochi ed effetto di ogni dono.
// Le immagini vengono scaricate dai server di TikTok la prima volta e tenute in bridge/cache/, cosi' ci sono anche tra una live e l'altra.
const fs = require('fs');
const path = require('path');

const CACHE = path.join(__dirname, 'cache');
const LIST = path.join(CACHE, 'doni-tiktok.json');
const TYPES = { 'image/webp': 'webp', 'image/png': 'png', 'image/jpeg': 'jpg', 'image/gif': 'gif' };
const GAMES = ['corridoio-404', 'la-veglia'];
const isTikTok = (u) => { try { const x = new URL(u); return x.protocol === 'https:' && /(^|\.)(tiktokcdn(-[a-z]+)?|ttwstatic|ibyteimg|byteimg|tiktok)\.com$/i.test(x.hostname); } catch (_) { return false; } };
const firstUrl = (i) => { const l = i && (i.urlList || i.url_list || i.url || i.urls || i.giftPictureUrl) || []; return (Array.isArray(l) ? l : [l]).find(isTikTok) || ''; };

function clean(g) {          // dallo schema del collegamento, di qualunque versione, a { id, nome, monete, url }
  if (!g) return null;
  const id = String(g.id || g.giftId || ''), monete = Number(g.diamond_count || g.diamondCount || 0);
  return /^\d+$/.test(id) ? { id, nome: String(g.name || g.giftName || ''), monete, url: firstUrl(g.image || g.giftImage) || firstUrl(g.icon) } : null;
}

const PUBBLICO = 'https://webcast.tiktok.com/webcast/gift/list/?aid=1988&app_language=it-IT&app_name=tiktok_web&browser_language=it&browser_platform=Win32&device_platform=web_pc&region=IT&webcast_language=it-IT';

module.exports = function createDoni(file, log) {
  let conf = {}, list = new Map(), legend = {};
  try { conf = JSON.parse(fs.readFileSync(file, 'utf8')); } catch (e) { log(`doni.json non leggibile: ${e.message}`); }
  try { for (const g of JSON.parse(fs.readFileSync(LIST, 'utf8'))) list.set(g.id, g); } catch (_) { /* prima volta */ }

  function build() {
    const all = [...list.values()].filter((g) => g.monete > 0);
    for (const game of GAMES) {
      const used = new Set(), rows = Array.isArray(conf[game]) ? conf[game] : [], far = (g, r) => Math.abs(Math.log(g.monete / r.monete));
      const take = (g) => { if (g) used.add(g.id); return g; };
      // prima i doni giusti (id, poi nome), poi per chi manca il piu' vicino di prezzo, mai oltre il triplo o un terzo
      const found = rows.map((r) => { const g = list.get(String(r.id)); return take(g && g.monete === Number(r.monete) ? g
        : all.find((x) => !used.has(x.id) && x.monete === Number(r.monete) && x.nome.toLowerCase() === String(r.nome).toLowerCase())); });
      legend[game] = rows.map((r, k) => {
        const g = found[k] || take(all.filter((x) => !used.has(x.id) && x.url && far(x, r) < 1.1).sort((a, b) => far(a, r) - far(b, r))[0]);
        return { id: g ? g.id : String(r.id), nome: g ? g.nome : r.nome, monete: g ? g.monete : Number(r.monete), img: g && g.url ? `/doni/${g.id}` : '', effetto: r.effetto };
      }).sort((a, b) => a.monete - b.monete);
    }
  }
  build();

  async function image(id) {
    if (!/^\d+$/.test(id)) return null;
    for (const [type, ext] of Object.entries(TYPES)) { try { return { type, data: fs.readFileSync(path.join(CACHE, `${id}.${ext}`)) }; } catch (_) { /* non c'e' */ } }
    const g = list.get(id); if (!g || !isTikTok(g.url)) return null;
    try {
      const r = await fetch(g.url, { signal: AbortSignal.timeout(10000) }), type = (r.headers.get('content-type') || '').split(';')[0];
      if (!r.ok || !TYPES[type]) throw new Error(`${r.status} ${type}`);
      const data = Buffer.from(await r.arrayBuffer());
      fs.mkdirSync(CACHE, { recursive: true }); fs.writeFileSync(path.join(CACHE, `${id}.${TYPES[type]}`), data);
      return { type, data };
    } catch (e) { log(`immagine del dono ${id} non scaricata: ${e.message}`); return null; }
  }

  function load(gifts) {       // true se la legenda e' cambiata
    const l = (gifts || []).map(clean).filter(Boolean); if (!l.length) return false;
    const before = JSON.stringify(legend); list = new Map(l.map((g) => [g.id, g])); build();
    try { fs.mkdirSync(CACHE, { recursive: true }); fs.writeFileSync(LIST, JSON.stringify(l)); } catch (e) { log(`elenco doni non salvato: ${e.message}`); }
    for (const game of GAMES) for (const r of legend[game]) image(r.id);        // pronte prima che servano
    return before !== JSON.stringify(legend);
  }

  return {
    load,
    // elenco pubblico di TikTok: c'e' anche senza una live in corso
    async refresh() {
      try {
        const r = await fetch(PUBBLICO, { signal: AbortSignal.timeout(20000), headers: { 'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/130 Safari/537.36' } });
        const ok = load((await r.json()).data.gifts); log(`${list.size} doni veri di TikTok`); return ok;
      } catch (e) { log(`elenco doni non scaricato: ${e.message}`); return false; }
    },
    get legend() { return legend; },
    get regole() { return conf.regole || {}; },
    get size() { return list.size; },
    image,
    // un dono visto passare: serve se l'elenco non e' arrivato
    learn(raw) { const g = clean(raw); if (!g || !g.url) return; const o = list.get(g.id); if (!o || !o.url) { list.set(g.id, g); } },
    has: (id) => !!(list.get(String(id)) || {}).url,
    // effetto in ogni gioco: la riga della legenda, oppure la piu' alta che il dono puo' permettersi
    effects(id, each, total) {
      const out = {}, s = conf.segreto;
      for (const game of GAMES) {
        const L = legend[game], row = L.find((r) => r.id === String(id));
        if (row) out[game] = row.effetto;
        else if (s && each >= Number(s.monete)) out[game] = s.effetto;
        else out[game] = (L.filter((r) => r.monete <= Math.max(1, total)).pop() || {}).effetto;
      }
      return out;
    },
  };
};
