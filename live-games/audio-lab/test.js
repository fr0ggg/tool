// Prova nel browser: node audio-lab/test.js [vecchio_corridoio.js vecchia_veglia.js]
//  1) musica: rende 12 s di fondo con la vecchia e la nuova versione e confronta campione per campione
//  2) picchi: rende fuori linea gli spaventi e una scena affollata e controlla che non superi 0 dB
//  3) giochi veri: chiama ogni nome e ogni metodo, conta errori e file mancanti
const http = require('http'), fs = require('fs'), path = require('path'), { chromium } = require('playwright');
const ROOT = path.join(__dirname, '..'), OLD = process.argv.slice(2), miss = [];
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.ogg': 'audio/ogg', '.png': 'image/png' };
const srv = http.createServer((q, r) => {
  const u = decodeURIComponent(q.url.split('?')[0]); let f = path.join(ROOT, u); if (u === '/old0.js') f = OLD[0]; if (u === '/old1.js') f = OLD[1];
  if (u === '/blank') { r.writeHead(200, { 'Content-Type': 'text/html' }); return r.end('<!doctype html><title>x</title>'); }
  if (f && fs.existsSync(f) && fs.statSync(f).isDirectory()) f = path.join(f, 'index.html');
  fs.readFile(f || '', (e, b) => { if (e) { if (!/favicon/.test(u)) miss.push(u); r.writeHead(404); return r.end(); } r.writeHead(200, { 'Content-Type': TYPES[path.extname(f)] || 'application/octet-stream' }); r.end(b); });
});
const GAMES = [['corridoio-404', 'AudioSys'], ['la-veglia', 'VAudio']];
srv.listen(0, '127.0.0.1', async () => {
  const base = 'http://127.0.0.1:' + srv.address().port, b = await chromium.launch(); let bad = 0;
  const offline = async (src, name, secs, body) => {
    const p = await b.newPage(); await p.goto(base + '/blank');
    await p.evaluate(s => { let x = 1234567; Math.random = () => { x = (x * 1103515245 + 12345) % 2147483648; return x / 2147483648; }; window.AudioContext = function () { return (window.OC = new OfflineAudioContext(2, 44100 * s, 44100)); }; }, secs);
    await p.addScriptTag({ url: base + src });
    const res = await p.evaluate(async ([name, body]) => {
      const A = name === 'AudioSys' ? AudioSys : VAudio; A.theme = 'x'; A.init();
      if (body) { A.sfx.force = true; await A.sfx.loadAll(); await new Function('A', body)(A); }
      const r = await OC.startRendering(), d = r.getChannelData(0), e = r.getChannelData(1); let pk = 0, sq = 0;
      for (let i = 0; i < d.length; i++) { pk = Math.max(pk, Math.abs(d[i]), Math.abs(e[i])); sq += d[i] * d[i]; }
      window.R = d; const w = []; for (let i = 0; i + 22050 <= d.length; i += 22050) { let s = 0; for (let k = i; k < i + 22050; k++) s += d[k] * d[k]; w.push(Math.round(200 * Math.log10(Math.sqrt(s / 22050) + 1e-9)) / 10); }
      return { pk: pk, rms: Math.sqrt(sq / d.length), w, data: body ? null : Array.from(d) };
    }, [name, body]);
    await p.close(); return res;
  };
  for (const [i, [g, n]] of GAMES.entries()) {
    const nu = '/' + g + '/js/audio.js';
    if (OLD[i]) {
      const a = await offline('/old' + i + '.js', n, 12, ''), c = await offline(nu, n, 12, ''); let m = 0; a.data.forEach((v, k) => { m = Math.max(m, Math.abs(v - c.data[k])); });
      console.log(g, 'musica: rms', a.rms.toFixed(5), 'vs', c.rms.toFixed(5), '| differenza massima', m.toExponential(2)); if (m > 1e-4) bad++;
    }
    for (const k of ['rush', 'still', 'crawl', 'top']) { const r = await offline(nu, n, 5, 'A.scare("' + k + '")'); console.log(g, 'spavento', k, 'picco', r.pk.toFixed(3), 'rms/0.5s', r.w.join(' ')); if (r.pk > 0.98) bad++; }
    for (const m of ['compasso', 'colonna', 'groviglio', 'sfasato', 'cappotto', 'sedia', 'padrone']) { const r = await offline(nu, n, 5, 'A.monster("' + m + '","attack",{st:"lunge2"});A.scare("rush",{mon:"' + m + '",st:"lunge2"});A.monster("' + m + '","hold",{st:"lunge2"})'); console.log(g, m, 'picco', r.pk.toFixed(3), 'rms/0.5s', r.w.join(' ')); if (r.pk > 0.98) bad++; }
    const r = await offline(nu, n, 4, 'A.scare("rush");A.monster("mani","attack");A.monster("lungo","attack");A.play("doorSlam");A.play("thunder");A.play("boom");A.play("knockHard");A.play("step",{delay:3})'); console.log(g, 'folla: picco', r.pk.toFixed(3)); if (r.pk > 0.98) bad++;
    const s = await offline(nu, n, 4, '["step","knock","heart","whisper","breath","doorCreak","v_dry_idle"].forEach((x,i)=>A.play(x,{delay:i*0.5}))'); console.log(g, 'sequenza normale rms/0.5s', s.w.join(' '));
  }
  for (const [g, n] of GAMES) {
    const p = await b.newPage({ viewport: { width: 360, height: 640 } }), err = []; p.on('pageerror', e => err.push('pagina: ' + e.message)); p.on('console', m => { if (m.type() === 'error') err.push('console: ' + m.text()); });
    await p.goto(base + '/' + g + '/?ws=off'); await p.waitForTimeout(1500); await p.mouse.click(180, 400); await p.keyboard.press('ArrowLeft'); await p.waitForTimeout(3000);
    const r = await p.evaluate(async n => {
      const A = n === 'AudioSys' ? AudioSys : VAudio, E = [], T = (k, f) => { try { f(); } catch (e) { E.push(k + ': ' + e.message); } }; A.init(); await A.sfx.loadAll();
      const need = 'step stepRun stepWood stepStone doorOpen doorClose doorCreak doorSlam doorShake handle lock chain switch flicker buzz powerDown powerUp knock knockHard scratch drip clock wind thunder cloth crack drag breath breathClose whisper heart boardHit boardDrop glassTap glassHand candleOut matchLight charmBreak gift riser boom reverse crawl stairs'.split(' '), have = A.sfx.names();
      need.filter(x => !have.includes(x)).forEach(x => E.push('manca ' + x));
      const w = ms => new Promise(r => setTimeout(r, ms)); let silent = [];
      for (const x of have) { let h; T(x, () => { h = A.play(x, { pan: 0.5, vol: 0.5, rate: 1.1, delay: 0.01, dist: 3 }); }); if (!h || !(h.dur > 0)) silent.push(x); await w(25); if (h) h.stop(0.02); }
      const L = []; T('loop', () => { ['breath', 'buzz', 'clock', 'wind', 'flies', 'drag'].forEach(x => { const h = A.loop(x, { vol: 0.4, pan: 0 }); h.set({ vol: 0.2, pan: 0.5, rate: 0.9 }); L.push(h); }); }); await w(200); L.forEach(h => h.stop(0.1));
      for (const id of ['lungo', 'piegato', 'doppio', 'bocca', 'tremito', 'inventato', undefined, ...A.sfx.own]) for (const ev of ['step', 'hand', 'drag', 'crack', 'breath', 'cloth', 'windup', 'beat', 'attack', 'hold', 'exit', 'retreat', 'idle', 'reveal', 'boh']) { T('monster ' + ev, () => A.monster(id, ev, { pan: -0.3, dist: 2, st: 'lunge', wait: 0.5 })); await w(4); }
      await w(500); for (const k of ['rush', 'still', 'crawl', 'top', undefined]) { T('scare', () => A.scare(k)); await w(380); } T('scare lead', () => A.scare('still', { lead: true }));
      for (const t of ['hotel', 'ospedale', 'scuola', 'cantina', 'casa', 'scale', 'UFFICI', null, 'hotel']) { T('amb', () => A.ambience(t)); if (t) T('amb1', () => A.sfx.ambienceOnce()); await w(40); }
      const legacy = n === 'AudioSys' ? { step: [], creak: [], knock: [-0.8], heart: [0.7], sting: [], buzzErr: [], chime: [], note: [2], gift: [], tick: [], chaseBeat: [4], thunder: [], setTension: [0.5], tone: [120, 0.16, { vol: 0.8, to: 55, pan: 0.85, at: 0.25 }], noise: [0.5, { ft: 'bandpass', f: 400, fto: 1200, vol: 0.3 }], setBuzz: [true] }
        : { setBreath: [1], setTension: [0.5], knock: [3, true], heartbeat: [0.8], chime: [], creak: [], slam: [], sting: [], scare: [], blip: [], gust: [], flash: [], boom: [], tick: [], dawn: [] };
      for (const k in legacy) { T(k, () => A[k](...legacy[k])); await w(30); } await w(300); if (A.setBuzz) A.setBuzz(false); else A.setBreath(0);
      const before = A.master.gain.value; T('mute', () => (A.toggleMute ? A.toggleMute() : A.setMuted(true))); await w(500); const m = A.master.gain.value; T('unmute', () => (A.toggleMute ? A.toggleMute() : A.setMuted(false)));
      return { E, silent, mute: [before, m], ctx: A.ctx.state, st: A.sfx.state() };
    }, n);
    console.log(g, 'dal vivo:', JSON.stringify(r), '| errori', JSON.stringify(err.slice(0, 5))); if (r.E.length || r.silent.length || err.length || r.st.errors.length || r.mute[1] > 0.01) bad++;
    await p.close();
  }
  if (fs.existsSync(path.join(__dirname, 'index.html'))) { const p = await b.newPage({ viewport: { width: 900, height: 900 } }), err = []; p.on('pageerror', e => err.push(e.message)); await p.goto(base + '/audio-lab/'); await p.waitForTimeout(800); const k = await p.evaluate(async () => { const q = [...document.querySelectorAll('button')]; for (const x of q) { x.click(); await new Promise(r => setTimeout(r, 15)); } return q.length; }); await p.waitForTimeout(800); if (process.env.SHOT) await p.screenshot({ path: process.env.SHOT }); console.log('pagina di ascolto: pulsanti', k, 'errori', err.length, err[0] || ''); if (err.length) bad++; }
  console.log('file mancanti:', miss.length, [...new Set(miss)].slice(0, 6).join(' ')); console.log(bad ? 'PROBLEMI: ' + bad : 'TUTTO OK'); await b.close(); srv.close();
});
