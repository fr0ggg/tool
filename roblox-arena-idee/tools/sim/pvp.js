// Banco di prova del PvP: avvia lo Script del server nel Roblox finto, fa entrare N giocatori finti,
// i bot riempiono la partita, e fa girare turni interi (lobby -> 3-2-1 -> partita -> risultati).
//
//   node pvp.js                     1 giocatore + bot, un turno intero
//   node pvp.js --players 2 --rounds 2 --verbose
//   node pvp.js --map               solo il controllo della mappa (facce complanari sovrapposte)
//   opzioni: --seconds S (tempo di gioco totale, se no quanto serve per --rounds)
'use strict';
const boot = require('./boot.js');
const { Vector3, CFrame } = require('./datatypes.js');
const { LuaTable, LuaError } = require('./luavm.js');

const argv = process.argv.slice(2);
const opt = (n, d) => { const i = argv.indexOf(n); if (i < 0) return d; const v = argv[i + 1]; argv.splice(i, 2); return v; };
const flag = (n) => { const i = argv.indexOf(n); if (i < 0) return false; argv.splice(i, 1); return true; };
const NPLAYERS = Number(opt('--players', 1));
const ROUNDS = Number(opt('--rounds', 1));
const VERBOSE = flag('--verbose');
const MAPONLY = flag('--map');
const WORDS = (opt('--words', '') || '').split(',').filter(Boolean);
let SECONDS = Number(opt('--seconds', 0));
const ALL = flag('--all');
const FROM = Number(opt('--from', 0));
const LIMIT = Number(opt('--limit', 1e9));
const CAT = opt('--cat', null);
const PER = Number(opt('--per', 1.5));
const ONLY = (opt('--only', '') || '').split(',').filter(Boolean);
const ONLYSET = ONLY.length ? ONLY : null;
const FILMOUT = opt('--film', null); // pellicola: fotogrammi in una pagina HTML (vedi film.js)
const FILMPNG = opt('--png', null);

const B = boot({ quiet: !VERBOSE });
const { env, vm } = B;
env.floorY = 40;
const DT = 1 / 20;

// ------------------------------------------------------------ errori
const errors = new Map();
let context = 'avvio';
function record(msg) {
  msg = String(msg).replace(/\s+/g, ' ').slice(0, 400);
  const e = errors.get(msg);
  if (e) { e.n++; if (e.ctx.length < 4 && !e.ctx.includes(context)) e.ctx.push(context); } else errors.set(msg, { n: 1, ctx: [context] });
}
function guard(fn) {
  try { fn(); } catch (e) {
    if (e instanceof LuaError) record(e.luaMessage);
    else record('JS: ' + (e && e.stack ? e.stack.split('\n').slice(0, 3).join(' | ') : e));
  }
}
const SignalProto = Object.getPrototypeOf(env.workspace.signal('ChildAdded'));
SignalProto.fire = function (...args) {
  for (const c of this.conns.slice()) {
    if (!c.connected) continue;
    if (c.once) c.connected = false;
    guard(() => this.env.vm.call(c.fn, args));
  }
  this.conns = this.conns.filter((c) => c.connected);
};
env.runTasks = function () {
  let n = 0;
  while (true) {
    const due = this.tasks.filter((t) => t.time <= this.clock + 1e-9);
    if (!due.length) break;
    due.sort((a, b) => a.time - b.time || a.seq - b.seq);
    this.tasks = this.tasks.filter((t) => !due.includes(t));
    for (const t of due) guard(() => (t.native ? t.fn() : this.vm.call(t.fn, t.args)));
    if (++n > 1000) { record('scheduler: troppi task a tempo zero'); break; }
  }
};

// ------------------------------------------------------------ Humanoid:MoveTo (camminata finta, senza fisica)
const walkers = new Set();
env.methods['Humanoid.MoveTo'] = (e, s, a) => { s.simGoal = a[0]; walkers.add(s); return []; };
function walk(dt) {
  for (const h of walkers) {
    const m = h.parent;
    if (!m || !m.parent || !h.simGoal) { walkers.delete(h); continue; }
    const hrp = m.child('HumanoidRootPart') || m.props.get('PrimaryPart');
    if (!hrp || !hrp.cf) continue;
    if (hrp.props.get('Anchored')) continue;
    const p = hrp.cf.p;
    const g = h.simGoal;
    const d = new Vector3(g.x - p.x, 0, g.z - p.z);
    const dist = d.mag();
    if (dist < 0.5) continue;
    const ws = h.props.has('WalkSpeed') ? h.props.get('WalkSpeed') : 16;
    const step = d.unit().mul(Math.min(dist, ws * dt));
    const delta = new CFrame(step);
    for (const x of m.descendants()) if (x.isA('BasePart') && x.cf) x.cf = delta.mulCF(x.cf);
  }
}

// ------------------------------------------------------------ avvio
const script = B.root;
script.setParent(env.services.ServerScriptService);
const requireFn = (a) => [B.require(a[0])];
guard(() => { vm.load(script.source, script.chunkName, { script, require: requireFn })([]); });
const G = B.require(B.find('Server/Core'));
const g = (k) => G.get(k);
// il tutorial tiene i giocatori nuovi fuori dal turno: spento nei test (tranne --tutorial)
if (!process.argv.includes('--tutorial') && G.get('Config')) G.get('Config').set('Tutorial', false);

// ------------------------------------------------------------ controllo mappa: facce orizzontali complanari sovrapposte
function mapCheck() {
  const ws = env.workspace.child('ArenaIdeeMappa');
  if (!ws) return ['manca ArenaIdeeMappa'];
  const parts = ws.descendants().filter((d) => d.isA('BasePart') && d.cf && (d.props.get('Transparency') || 0) < 0.95);
  const faces = [];
  for (const p of parts) {
    const cf = p.cf;
    const size = p.props.get('Size');
    const shape = p.props.get('Shape');
    const isCyl = shape && String(shape.name || shape).includes('Cylinder');
    const isWedge = p.className === 'WedgePart';
    // asse locale che punta in su (o in giu')
    const ax = [cf.rightVector ? cf.rightVector() : null];
    const R = cf.m; // matrice 3x3 riga per riga
    const cols = [new Vector3(R[0], R[3], R[6]), new Vector3(R[1], R[4], R[7]), new Vector3(R[2], R[5], R[8])];
    const dims = [size.x, size.y, size.z];
    for (let k = 0; k < 3; k++) {
      const up = cols[k].y;
      if (Math.abs(Math.abs(up) - 1) > 1e-3) continue;
      if (isWedge && k !== 1) continue;
      // le due facce perpendicolari a questo asse
      for (const sgn of [1, -1]) {
        if (isWedge && sgn * up > 0) continue; // la cima del cuneo e' inclinata
        const y = cf.p.y + sgn * up * dims[k] / 2;
        const others = [0, 1, 2].filter((j) => j !== k);
        let poly;
        if (isCyl && k === 0) poly = { circle: true, c: cf.p, r: Math.min(dims[1], dims[2]) / 2 };
        else if (isCyl) continue;
        else poly = { circle: false, c: cf.p, a: cols[others[0]], ha: dims[others[0]] / 2, b: cols[others[1]], hb: dims[others[1]] / 2 };
        faces.push({ part: p, y, dir: sgn * up > 0 ? 1 : -1, poly });
      }
    }
  }
  const inside = (poly, x, z) => {
    if (poly.circle) return (x - poly.c.x) ** 2 + (z - poly.c.z) ** 2 < poly.r * poly.r * 0.98;
    const dx = x - poly.c.x, dz = z - poly.c.z;
    const ua = dx * poly.a.x + dz * poly.a.z, ub = dx * poly.b.x + dz * poly.b.z;
    return Math.abs(ua) < poly.ha * 0.99 && Math.abs(ub) < poly.hb * 0.99;
  };
  const sample = (poly) => {
    const pts = [];
    for (let i = -4; i <= 4; i++) for (let j = -4; j <= 4; j++) {
      if (poly.circle) pts.push([poly.c.x + (i / 4.2) * poly.r, poly.c.z + (j / 4.2) * poly.r]);
      else pts.push([poly.c.x + poly.a.x * poly.ha * i / 4.2 + poly.b.x * poly.hb * j / 4.2, poly.c.z + poly.a.z * poly.ha * i / 4.2 + poly.b.z * poly.hb * j / 4.2]);
    }
    return pts;
  };
  const problems = [];
  for (let i = 0; i < faces.length; i++) for (let j = i + 1; j < faces.length; j++) {
    const A = faces[i], Bf = faces[j];
    if (A.part === Bf.part || A.dir !== Bf.dir || Math.abs(A.y - Bf.y) > 0.02) continue;
    const hit = sample(A.poly).some(([x, z]) => inside(A.poly, x, z) && inside(Bf.poly, x, z)) || sample(Bf.poly).some(([x, z]) => inside(A.poly, x, z) && inside(Bf.poly, x, z));
    if (hit) problems.push(`${A.part.name} e ${Bf.part.name}: facce ${A.dir > 0 ? 'di sopra' : 'di sotto'} complanari a y=${A.y.toFixed(2)}`);
  }
  // la Baseplate di Studio non deve avere il pavimento allo stesso livello
  return problems;
}
if (flag('--selftest')) {
  // due parti con la cima alla stessa altezza e sovrapposte: il controllo deve trovarle
  const f = env.workspace.child('ArenaIdeeMappa');
  const a = env.create('Part', { Name: 'ProvaA', Size: new Vector3(10, 2, 10) }, f); a.cf = new CFrame(new Vector3(300, 39, 0));
  const b = env.create('Part', { Name: 'ProvaB', Size: new Vector3(6, 4, 6) }, f); b.cf = new CFrame(new Vector3(302, 38, 0));
}
const mapProblems = mapCheck();
console.log(mapProblems.length ? `MAPPA: ${mapProblems.length} sovrapposizioni complanari\n  ` + mapProblems.slice(0, 15).join('\n  ') : 'MAPPA: OK (nessuna faccia complanare sovrapposta)');
if (MAPONLY) process.exit(mapProblems.length ? 1 : 0);

// ------------------------------------------------------------ eventi verso i client
const log = [];
const tally = { announce: [], kills: 0, ideas: 0, fx: new Map(), results: null, killsBy: new Map() };
function remote(name) { return env.services.ReplicatedStorage.child('ArenaIdee').child('Remotes').child(name); }
function hook(name, fn) { remote(name).signal('OnClientEvent').conns.push({ connected: true, fn: (a) => { fn(a); return []; } }); }
const tbl = (v) => B.toJS(v, 5);
hook('Event', (a) => {
  const kind = a[0];
  const d = a[1] instanceof LuaTable ? tbl(a[1]) : a[1];
  const t = env.clock.toFixed(1);
  if (kind === 'announce') { tally.announce.push(d.text); log.push(`${t}s  ANNUNCIO ${d.text}${d.sub ? ' (' + d.sub + ')' : ''}`); }
  else if (kind === 'kill') { tally.kills++; log.push(`${t}s  KO  ${d.killer || '(vuoto)'} -> ${d.victim}  [${d.what || ''}]${d.assist ? ' assist ' + d.assist : ''}${d.void ? ' (caduta)' : ''}`); }
  else if (kind === 'idea') { tally.ideas++; if (VERBOSE) log.push(`${t}s  idea  ${d.who}: ${d.label}`); }
  else if (kind === 'results') { tally.results = d; }
  else if (kind === 'killcam') { log.push(`${t}s  KILLCAM ${d.text} (${d.sub})`); }
});
hook('Fx', (a) => { tally.fx.set(a[0], (tally.fx.get(a[0]) || 0) + 1); });

// ------------------------------------------------------------ giocatori finti
const players = [];
const lobby = new Vector3(0, 264, 12);
function spawnChar(p, i) {
  const char = env.buildRig(p.name, new CFrame(lobby.add(new Vector3(i * 4, 0, 0))));
  char.setParent(env.workspace);
  p.props.set('Character', char);
  const hum = char.child('Humanoid');
  hum.signal('Died').conns.push({ connected: true, fn: () => { env.tasks.push({ time: env.clock + 3, seq: 0, native: true, fn: () => { char.destroy(); spawnChar(p, i); } }); return []; } });
  p.signal('CharacterAdded').fire(char);
}
function addPlayer(i) {
  const p = env.create('Player', {});
  p.name = 'Giocatore' + (i + 1);
  p.props.set('UserId', 1000 + i);
  p.props.set('DisplayName', 'Player' + (i + 1));
  env.create('PlayerGui', {}, p).name = 'PlayerGui';
  p.setParent(env.services.Players);
  if (!env.localPlayer) env.localPlayer = p;
  env.services.Players.signal('PlayerAdded').fire(p);
  spawnChar(p, i);
  players.push(p);
}
context = 'ingresso';
for (let i = 0; i < NPLAYERS; i++) addPlayer(i);

// script del giocatore (la copia messa dal server in StarterPlayerScripts), per il primo giocatore
const NOCLIENT = flag('--noclient');
let clientOk = false;
if (!NOCLIENT) {
  context = 'script del giocatore';
  guard(() => {
    const sps = env.services.StarterPlayer.child('StarterPlayerScripts');
    const ls = sps && sps.child('ArenaIdeeClient');
    if (!ls) throw new LuaError('manca ArenaIdeeClient in StarterPlayerScripts');
    const fn = vm.load(ls.source, ls.chunkName, { script: ls, require: (a) => [B.require(a[0])] });
    fn([]);
    clientOk = true;
    for (const n of ['Fx', 'Fx2', 'Fx3']) { const m = ls.child(n); if (m) B.require(m).set('debug', true); }
  });
  console.log('CLIENT: ' + (clientOk ? 'caricato' : 'NON caricato'));
}

// il giocatore finto: va verso il nemico piu' vicino, tira pugni, scrive una parola ogni 3 s
const MYWORDS = WORDS.length ? WORDS : ['dragon', 'fire frog', 'vending machine', 'house', 'giant sword', 'bomb', 'laser gun', 'shark', 'tank', 'ice wall', 'tsunami', 'shield', 'rocket', 'cannon', 'bees'];
let wordI = 0;
let nextWord = 0;
function act(p) {
  const char = p.props.get('Character');
  const hrp = char && char.child('HumanoidRootPart');
  if (!hrp) return;
  let best = null, bd = 1e9;
  for (const u of g('units').arr) {
    if (!(u instanceof LuaTable) || !u.get('alive') || !u.get('isFighter') || u.get('player') === p) continue;
    const pos = B.call(g('pos'), u);
    const d = pos.sub(hrp.cf.p).mag();
    if (d < bd) { bd = d; best = pos; }
  }
  if (!best) return;
  const hum = char.child('Humanoid');
  env.methods['Humanoid.MoveTo'](env, hum, [best]);
  const look = new Vector3(best.x, hrp.cf.p.y, best.z);
  if (look.sub(hrp.cf.p).mag() > 0.5) hrp.cf = CFrame.lookAt(hrp.cf.p, look);
  remote('Use').signal('OnServerEvent').fire(p, 0, best);
  if (env.clock >= nextWord) {
    nextWord = env.clock + 3;
    remote('Idea').signal('OnServerEvent').fire(p, MYWORDS[wordI++ % MYWORDS.length]);
  }
}

// ------------------------------------------------------------ --all: ogni voce dell'archivio appare e agisce
if (ALL) {
  const Round = g('Round');
  const Ideas = g('Ideas');
  const Stats = g('Stats');
  g('Config').set('BotsFillTo', NPLAYERS + 1);
  guard(() => B.call(g('Bots').get('sync')));
  guard(() => B.call(Round.get('startCountdown')));
  for (let i = 0; i < 70; i++) guard(() => env.frame(DT));
  guard(() => B.call(Round.get('startRound')));
  Round.set('phaseEnd', 1e12);
  const SIGS = flag('--sigs');
  const BH = flag('--bh'); // comportamenti unici (Server/Behaviors): conta chi ha fatto la sua mossa
  const sigTable = SIGS && g('Signatures') ? g('Signatures').get('SIG') : null;
  const firmeTable = SIGS && g('Signatures') ? g('Signatures').get('FIRME') : null; // mosse firma (Server/Firme)
  const items = g('Archivio').get('Items').arr.filter((e) => (!CAT || String(e.get('cat')).includes(CAT)) && (!sigTable || sigTable.get(e.get('id')) !== undefined || (firmeTable && firmeTable.get(e.get('id')) !== undefined)) && (!ONLYSET || ONLYSET.includes(String(e.get('id')))));
  const list = items.slice(FROM, FROM + LIMIT);
  const p = players[0];
  const ps = g('players').get(p);
  const routes = new Map();
  const t1 = Date.now();
  const bad = [];
  let k = 0;
  const FILM = FILMOUT ? require('./film.js')(env) : null;
  for (const e of list) {
    k++;
    context = String(e.get('id')) + ' (' + e.get('k') + ')';
    if (FILM) FILM.start(String(e.get('id')) + ' - ' + String(e.get('n') || '').split(/[,|]/)[0]);
    const before = errors.size + B.out.warns.length;
    guard(() => {
      const item = B.call(Stats.get('make'), e, new LuaTable(), 0);
      const r = B.call(Ideas.get('route'), item);
      routes.set(r, (routes.get(r) || 0) + 1);
      const u = ps.get('unit');
      if (!u || !u.get('alive')) return;
      const spot = B.call(Ideas.get('frontSpot'), u);
      const hrp = u.get('root');
      B.call(Ideas.get('spawn'), ps, item, spot, hrp.cf.col(2).mul(-1));
    });
    const steps = Math.round(PER / DT);
    for (let i = 0; i < steps; i++) {
      guard(() => env.frame(DT));
      walk(DT);
      if (FILM && i % 5 === 2) guard(() => { const me = ps.get('unit'); const r = me && me.get('root'); if (r) FILM.snap(i * DT, r.cf.p); });
      if (i % 6 === 0) guard(() => {
        let aim;
        if (SIGS || BH) {
          // un bot fermo 14 studs davanti, e si mira a lui
          const me = ps.get('unit');
          const bot = g('units').arr.find((o) => o instanceof LuaTable && o.get('alive') && o.get('isFighter') && o !== me);
          if (me && bot && bot.get('root')) {
            const hrp = me.get('root');
            const front = hrp.cf.p.add(hrp.cf.col(2).mul(-14));
            bot.get('root').cf = new CFrame(new Vector3(front.x, hrp.cf.p.y, front.z));
            bot.set('invulnerable', undefined);
            aim = bot.get('root').cf.p;
          }
        }
        remote('Use').signal('OnServerEvent').fire(p, 0, aim);
      });
    }
    if (SIGS && ['orso', 'scheletro'].includes(String(e.get('id')))) {
      // firme che scattano quando la creatura e' ferita o muore
      guard(() => {
        const mine = g('units').arr.filter((o) => o instanceof LuaTable && o.get('alive') && o.get('owner') === p && o.get('item') && o.get('item').get('id') === e.get('id'));
        for (const o of mine) {
          if (String(e.get('id')) === 'orso') o.set('hp', Math.floor(o.get('maxHp') * 0.2));
          else B.call(g('kill'), o, undefined);
        }
      });
      for (let i = 0; i < Math.round(4 / DT); i++) guard(() => env.frame(DT));
    }
    guard(() => B.call(g('clearAllIdeas')));
    if (errors.size + B.out.warns.length > before) bad.push(context);
    if (k % 250 === 0) console.log(`  ${k}/${list.length}  ${((Date.now() - t1) / 1000).toFixed(0)}s`);
  }
  if (FILM) {
    FILM.write(FILMOUT, { max: 12, every: 2 });
    console.log('pellicola: ' + FILMOUT);
    if (FILMPNG) {
      const { chromium } = require('playwright');
      const pth = require('path');
      (async () => {
        const browser = await chromium.launch();
        const page = await browser.newPage({ viewport: { width: 6 * 364 + 16, height: 600 }, deviceScaleFactor: 1 });
        await page.goto('file://' + pth.resolve(FILMOUT));
        await page.waitForFunction(() => window.DONE === true);
        await page.screenshot({ path: FILMPNG, fullPage: true });
        await browser.close();
        console.log('immagine: ' + FILMPNG);
      })();
    }
  }
  console.log(`\nvoci provate: ${list.length}  strade: ${[...routes].map(([a, b]) => a + ' ' + b).join(', ')}`);
  console.log(`voci con errori: ${bad.length}  ${bad.slice(0, 20).join(' | ')}`);
  if (sigTable) {
    const st = g('Signatures').get('stats');
    const done = [], none = [];
    const fired = g('Signatures').get('fired');
    for (const e of list) { const id = e.get('id'); const n = (st && st.get(id)) || (fired && fired.get(id)); if (n) done.push(id + ' ' + Math.round(n)); else none.push(id); }
    console.log(`FIRME con danni: ${done.length}/${list.length}  ${done.join(', ')}`);
    console.log(`FIRME senza danni (da guardare): ${none.join(', ')}`);
    const us = g('Signatures').get('uses');
    console.log('effetti: ' + [...tally.fx].map(([a, b]) => a + 'x' + b).join(' '));
    console.log('usi armi: ' + list.map((e) => e.get('id')).filter((id) => us.get(id)).map((id) => id + ' ' + us.get(id)).join(', '));
  }
  if (BH && g('Behaviors')) {
    const Bh = g('Behaviors');
    const fired = Bh.get('fired'), st = Bh.get('stats'), acts = Bh.get('acts');
    const yes = [], no = [];
    for (const e of list) { const id = e.get('id'); if ((fired && fired.get(id)) || (st && st.get(id))) yes.push(id); else no.push(id + '(' + e.get('k') + ')'); }
    console.log(`COMPORTAMENTI: dati per ${Bh.get('count')} voci; mossa partita per ${yes.length}/${list.length}`);
    console.log('azioni: ' + [...acts.hash].map(([a, b]) => a + 'x' + b).join(' '));
    console.log(`senza mossa (${no.length}): ${no.slice(0, 60).join(', ')}`);
  }
  const warns = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  const wcount = new Map();
  for (const w of warns) wcount.set(w, (wcount.get(w) || 0) + 1);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} [${e.ctx.join(', ')}] ${m}`);
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${wcount.size}`);
  for (const [m, c] of [...wcount].slice(0, 30)) console.log(`  x${c} ${m}`);
  process.exit(errors.size || wcount.size ? 1 : 0);
}

// ------------------------------------------------------------ prova dell'interfaccia (scrivi, anteprima costo, Invio)
const uiProbe = {
  t0: 30, done: false, out: [],
  run() {
    this.done = true;
    const gui = players[0].child('PlayerGui').child('ArenaIdeeUI');
    const box = gui && gui.descendants().find((d) => d.name === 'IdeaBox');
    if (!box) { this.out.push('IdeaBox mancante'); return; }
    const btn = box.parent.parent.children.find((c) => c.className === 'TextButton');
    const setText = (t) => { box.props.set('Text', t); box.signal('prop:Text').fire(); };
    for (const w of ['fire dragon', 'giant fire frog', 'vending machine', 'asdfgh']) {
      setText(w);
      guard(() => env.frame(DT));
      this.out.push(`"${w}" -> bottone "${btn ? btn.props.get('Text') : '?'}"`);
    }
    setText('ice sword');
    box.signal('FocusLost').fire(true);
    this.out.push('Invio con "ice sword": casella ora "' + box.props.get('Text') + '"');
  },
};

// ------------------------------------------------------------ --elem: la contromossa elementale fa x1.5 e manda "super"
if (flag('--elem')) {
  run0(12);
  const units = g('units').arr.filter((u) => u instanceof LuaTable && u.get('isFighter') && u.get('alive'));
  const [a, b] = units;
  const mk = (k) => { const t = new LuaTable(); t.set(k, true); return t; };
  const info = (k) => { const t = new LuaTable(); t.set('fx', mk(k)); return t; };
  const hp = (u) => B.call(g('getHp'), u);
  b.set('element', 'fire');
  b.set('invulnerable', undefined); a.set('invulnerable', undefined);
  const h0 = hp(b);
  B.call(g('damage'), a, b, 10, info('water'));
  const h1 = hp(b);
  b.set('element', 'water');
  B.call(g('damage'), a, b, 10, info('water'));
  const h2 = hp(b);
  run0(0.3);
  console.log(`ELEMENTI: acqua su fuoco ${h0 - h1} danni, acqua su acqua ${h1 - h2} danni, effetti super ${tally.fx.get('super') || 0}`);
  process.exit((h0 - h1) === 15 && (h1 - h2) === 10 ? 0 : 1);
}
// ------------------------------------------------------------ --finisher: carica piena, bot vicino sotto il 35%
if (flag('--finisher')) {
  const Round = g('Round');
  guard(() => B.call(Round.get('startCountdown')));
  run0(4);
  guard(() => B.call(Round.get('startRound')));
  Round.set('phaseEnd', 1e12);
  run0(4);
  const ps = g('players').get(players[0]);
  const me = ps.get('unit');
  const bot = g('units').arr.find((o) => o instanceof LuaTable && o.get('alive') && o.get('isFighter') && o !== me);
  const hrp = me.get('root');
  bot.get('root').cf = new CFrame(hrp.cf.p.add(new Vector3(0, 0, -8)));
  bot.set('invulnerable', undefined); me.set('invulnerable', undefined);
  const hum = bot.get('hum');
  hum.props.set('Health', 40);
  ps.set('charge', 100);
  let started = false;
  guard(() => { started = B.call(g('Finisher').get('try'), ps); });
  const midInv = bot.get('invulnerable');
  run0(3);
  const killed = !bot.get('alive');
  console.log(`FINISHER: partito=${started} vittima protetta durante=${!!midInv} uccisa=${killed} usato=${ps.get('finisherUsed')} punti=${ps.get('points') || 0}`);
  let again = true;
  ps.set('charge', 100);
  guard(() => { again = B.call(g('Finisher').get('try'), ps); });
  console.log(`FINISHER: seconda volta nello stesso turno partito=${again}`);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  process.exit(started && killed && !again && !errors.size ? 0 : 1);
}
// ------------------------------------------------------------ --shop: Diario (monete alla prima idea), negozio mosse, pannelli
if (flag('--shop')) {
  const Round = g('Round');
  guard(() => B.call(Round.get('startCountdown')));
  run0(4);
  guard(() => B.call(Round.get('startRound')));
  Round.set('phaseEnd', 1e12);
  run0(4);
  const P = g('Progress');
  const ps = g('players').get(players[0]);
  const coins = () => ps.get('data').get('coins');
  const c0 = coins();
  guard(() => B.call(g('Ideas').get('submit'), players[0], 'dragon'));
  run0(2);
  const c1 = coins();
  guard(() => B.call(g('Ideas').get('submit'), players[0], 'dragon'));
  run0(2);
  const c2 = coins();
  ps.get('data').set('coins', 0);
  guard(() => B.call(P.get('request'), players[0], 'buy', 'Fenice'));
  const poorMove = ps.get('move');
  guard(() => B.call(P.get('addCoins'), ps, 500));
  guard(() => B.call(P.get('request'), players[0], 'buy', 'Fenice'));
  const boughtMove = ps.get('move');
  const left = coins();
  guard(() => B.call(P.get('request'), players[0], 'equip', 'Eclipse'));
  const eqMove = ps.get('move');
  guard(() => B.call(P.get('request'), players[0], 'equip', 'Vuoto'));
  const notOwned = ps.get('move');
  // pannelli del client
  const gui = players[0].child('PlayerGui').child('ArenaIdeeUI');
  const find = (n) => gui && gui.descendants().find((d) => d.name === n);
  const click = (b) => b && b.signal('Activated').fire();
  click(find('ShopBtn'));
  run0(0.5);
  const shopRows = find('Shop') ? find('Shop').child('List').children.filter((c) => c.className === 'Frame').length : -1;
  click(find('DiaryBtn'));
  run0(0.5);
  const diaryRows = find('Diary') ? find('Diary').child('List').descendants().filter((c) => c.className === 'Frame' && c.parent && c.parent.children.some((x) => x.className === 'UIGridLayout')).length : -1;
  const coinTxt = find('Coins') ? find('Coins').child('N').props.get('Text') : '?';
  console.log(`DIARIO: monete ${c0} -> ${c1} (prima volta) -> ${c2} (seconda volta)`);
  console.log(`NEGOZIO: senza soldi mossa=${poorMove}, comprata=${boughtMove} resto=${left}, equip Eclipse=${eqMove}, equip non posseduta=${notOwned}`);
  console.log(`UI: righe negozio=${shopRows} righe diario=${diaryRows} monete="${coinTxt}"`);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log(`  ${w}`);
  const ok = c1 > c0 && c2 === c1 && poorMove === 'Eclipse' && boughtMove === 'Fenice' && eqMove === 'Eclipse' && notOwned === 'Eclipse' && shopRows === 11 && diaryRows >= 1 && !errors.size && !ws.length;
  process.exit(ok ? 0 : 1);
}
// ------------------------------------------------------------ --combos: per ogni combo due voci che combaciano, vicine
if (flag('--combos')) {
  const Round = g('Round');
  const Ideas = g('Ideas');
  const Stats = g('Stats');
  const C = g('Combos');
  guard(() => B.call(Round.get('startCountdown')));
  run0(4);
  guard(() => B.call(Round.get('startRound')));
  Round.set('phaseEnd', 1e12);
  run0(2);
  const p = players[0];
  const ps = g('players').get(p);
  const items = g('Archivio').get('Items').arr;
  const tagged = [];
  for (const e of items) {
    guard(() => {
      const it = B.call(Stats.get('make'), e, new LuaTable(), 0);
      const tg = B.call(C.get('tagsOf'), it);
      tagged.push({ e, tg });
    });
  }
  const has = (tg, alts) => alts.some((a) => tg.get(a) === true);
  const list = C.get('LIST').arr;
  const fired = [], missed = [], nopair = [];
  for (const c of list) {
    const A = c.get('A').arr.map(String), Bl = c.get('B').arr.map(String);
    const ea = tagged.find((x) => has(x.tg, A) && !x.e.get('mystery'));
    const eb = tagged.find((x) => has(x.tg, Bl) && x !== ea && !x.e.get('mystery'));
    if (!ea || !eb) { nopair.push(c.get('id')); continue; }
    const before = (C.get('count').get(c.get('id')) || 0);
    ps.set('comboAt', undefined);
    guard(() => {
      const u = ps.get('unit');
      if (!u.get('alive')) return;
      const spot = B.call(Ideas.get('frontSpot'), u);
      const dir = u.get('root').cf.col(2).mul(-1);
      B.call(Ideas.get('spawn'), ps, B.call(Stats.get('make'), eb.e, new LuaTable(), 0), spot, dir);
    });
    run0(0.4);
    ps.set('comboAt', undefined);
    guard(() => {
      const u = ps.get('unit');
      const spot = B.call(Ideas.get('frontSpot'), u);
      const dir = u.get('root').cf.col(2).mul(-1);
      B.call(Ideas.get('spawn'), ps, B.call(Stats.get('make'), ea.e, new LuaTable(), 0), spot, dir);
    });
    run0(4);
    if (process.env.DBG) {
      const act = ps.get('active').arr.map((r) => { const us = r.get('units').arr.filter((x) => x.get('alive')); return r.get('item').get('id') + ' alive=' + r.get('alive') + ' units=' + us.length + (us[0] ? ' pos=' + (()=>{const v=B.call(g('pos'), us[0]); return v.x.toFixed(0)+','+v.y.toFixed(0)+','+v.z.toFixed(0);})() : ''); });
      console.log('DBG', c.get('id'), act.join(' | '), 'weapon=', ps.get('weapon') && ps.get('weapon').get('item').get('id'));
    }
    const after = (C.get('count').get(c.get('id')) || 0);
    if (after > before) fired.push(c.get('id'));
    else missed.push(`${c.get('id')}(${ea.e.get('id')}+${eb.e.get('id')})`);
    guard(() => B.call(g('clearAllIdeas')));
    guard(() => { const u = ps.get('unit'); if (u && u.get('alive')) B.call(g('heal'), u, 1000, u); });
    run0(0.5);
  }
  console.log(`COMBO: scattate ${fired.length}/${list.length}`);
  if (missed.length) console.log(`  non scattate (un'altra combo puo' avere precedenza): ${missed.join(', ')}`);
  if (nopair.length) console.log(`  senza coppia nell'archivio: ${nopair.join(', ')}`);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of [...new Set(ws)].slice(0, 15)) console.log(`  ${w}`);
  process.exit(!errors.size && !ws.length && fired.length >= list.length * 0.7 ? 0 : 1);
}
// ------------------------------------------------------------ --profile: salvataggio con blocco, livelli, rarita', set
if (flag('--profile')) {
  run0(3);
  const P = g('Progress');
  const ps = g('players').get(players[0]);
  const ds = env.dataStores && env.dataStores['ArenaIdee_v2'];
  const key = 'p_' + players[0].props.get('UserId');
  const out = [];
  const d = ps.get('data');
  out.push('profilo caricato=' + !!ps.get('loaded') + ' bloccato da noi=' + !!(ds && ds.data.get(key) && ds.data.get(key).get('lock')));
  // livelli
  guard(() => B.call(P.get('addXP'), ps, 1000, 'test'));
  out.push('XP 1000 -> livello ' + d.get('level') + ' xp ' + d.get('xp') + ' (atteso 5)');
  // rarita'
  const R = P.get('Rarita');
  const rn = (id) => R.get('NAMES').get(B.call(P.get('rarityOf'), id));
  out.push('rarita: dragon=' + rn('drago') + ' 6 7=' + rn('sei_sette') + ' apple=' + rn('mela') + ' house=' + rn('casa') + ' god=' + rn('legend_divine_blade'));
  // set: scopre tutti gli animali
  for (const id of ['cane', 'gatto', 'mucca', 'rana', 'pinguino', 'orso', 'lupo', 'coniglio']) guard(() => B.call(P.get('discover'), ps, id, id));
  out.push('set animali=' + !!d.get('sets').get('animals') + ' titolo=' + d.get('title'));
  // salvataggio
  guard(() => B.call(P.get('save'), ps));
  run0(0.2);
  const saved = ds && ds.data.get(key);
  out.push('salvato livello=' + (saved && saved.get('level')) + ' indice=' + (saved && [...saved.get('index').hash.keys()].length));
  // un altro server prende il blocco: non si sovrascrive
  const lk = new LuaTable(); lk.set('job', 'altro'); lk.set('t', 4102444800); saved.set('lock', lk); saved.set('coins', 7);
  ds.data.set(key, saved);
  guard(() => B.call(P.get('save'), ps));
  run0(0.2);
  out.push('con blocco di un altro server: monete salvate=' + ds.data.get(key).get('coins') + ' (atteso 7)');
  lk.set('t', 0); ds.data.get(key).set('lock', lk);
  guard(() => B.call(P.get('release'), ps));
  out.push('rilascio: blocco=' + (ds.data.get(key).get('lock') === undefined ? 'nessuno' : 'presente') + ' monete=' + ds.data.get(key).get('coins'));
  // abilita' dei livelli
  const Ab = g('Abilities');
  const u0 = ps.get('unit'); if (u0) { u0.set('invulnerable', undefined); }
  let a1 = false, a2 = false, a3 = true;
  guard(() => { a1 = B.call(Ab.get('use'), players[0], 'groundslam'); });
  guard(() => B.call(P.get('addXP'), ps, 200000, 'test'));
  guard(() => { a2 = B.call(Ab.get('use'), players[0], 'groundslam') && B.call(Ab.get('use'), players[0], 'shieldburst'); });
  guard(() => { a3 = B.call(Ab.get('use'), players[0], 'groundslam'); });
  run0(0.5);
  out.push('abilita: prima del livello=' + a1 + ' al livello ' + d.get('level') + '=' + a2 + ' subito di nuovo=' + a3);
  for (const l of out) console.log('PROFILO: ' + l);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log('  ' + w);
  process.exit(errors.size || ws.length ? 1 : 0);
}
// ------------------------------------------------------------ --missions: giornaliere, settimanale, calendario, parola del giorno
if (flag('--missions')) {
  run0(3);
  const M = g('Missions');
  const ps = g('players').get(players[0]);
  const d = ps.get('data');
  const out = [];
  const list = () => d.get('dailies').get('list');
  const ids = () => { const l = list(); const r = []; for (let i = 1; i <= 3; i++) { const m = l.get(i); if (m) r.push(m.get('id') + ':' + m.get('p') + (m.get('done') ? '!' : '')); } return r.join(' '); };
  out.push('giornaliere: ' + ids() + '  settimanale: ' + d.get('weekly').get('id') + '  calendario giorno ' + d.get('calendar').get('day'));
  const coins0 = d.get('coins');
  for (const k of ['rounds', 'points', 'discover', 'ideas', 'ko', 'combo', 'rarity4', 'win', 'podium', 'object', 'wotd'])
    guard(() => B.call(M.get('progress'), ps, k, k === 'points' ? 20000 : 50));
  out.push('dopo tanti eventi: ' + ids() + ' settimanale fatta=' + d.get('weekly').get('done') + ' monete +' + (d.get('coins') - coins0));
  // calendario: stesso giorno non avanza
  const day = d.get('calendar').get('day');
  guard(() => B.call(M.get('login'), ps));
  out.push('di nuovo login stesso giorno: giorno ' + d.get('calendar').get('day') + ' (atteso ' + day + ')');
  // giorno dopo (salti 3 giorni: non si azzera)
  d.get('calendar').set('last', d.get('calendar').get('last') - 3);
  guard(() => B.call(M.get('login'), ps));
  out.push('dopo 3 giorni di assenza: giorno ' + d.get('calendar').get('day') + ' (atteso ' + (day % 7 + 1) + ')');
  let w = ''; guard(() => { w = B.call(M.get('wordOfTheDay')); });
  out.push('parola del giorno: ' + w);
  const c1 = d.get('coins');
  d.set('wotdDay', 0);
  guard(() => B.call(M.get('onIdea'), ps, w));
  guard(() => B.call(M.get('onIdea'), ps, w));
  out.push('usata la parola del giorno 2 volte: monete +' + (d.get('coins') - c1) + ' (atteso 25)');
  for (const l of out) console.log('MISSIONI: ' + l);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log('  ' + w);
  process.exit(errors.size || ws.length ? 1 : 0);
}
// ------------------------------------------------------------ --events: GOD HOUR e codici
if (flag('--events')) {
  run0(2);
  const E = g('Events');
  const ps = g('players').get(players[0]);
  const d = ps.get('data');
  const out = [];
  // 2026-12-12 e' sabato: 17:59, 18:30, 19:00 UTC
  const sat = Date.UTC(2026, 11, 12) / 1000;
  const at = (t) => { let r; guard(() => { r = B.call(E.get('godHourAt'), t); }); return r; };
  out.push('sab 18:30 attivo=' + at(sat + 18.5 * 3600) + '  sab 17:59 attivo=' + at(sat + 17.98 * 3600) + '  sab 19:00 attivo=' + at(sat + 19 * 3600) + '  mer attivo=' + at(sat - 3 * 86400 + 18.5 * 3600));
  E.set('forced', true);
  let mul; guard(() => { mul = B.call(E.get('pointsMul')); });
  run0(6);
  const root = env.services.ReplicatedStorage.child('ArenaIdee');
  out.push('forzata: moltiplicatore punti=' + mul + ' attributo GodHour=' + root.attrs.get('GodHour'));
  E.set('forced', undefined);
  const c0 = d.get('coins');
  const r = (code) => { let x; guard(() => { x = B.call(E.get('redeem'), ps, code); }); return x; };
  out.push('codici: launch=' + r('launch') + ' di nuovo=' + r('LAUNCH') + ' falso=' + r('NOPE') + ' monete +' + (d.get('coins') - c0));
  for (const l of out) console.log('EVENTI: ' + l);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log('  ' + w);
  process.exit(errors.size || ws.length ? 1 : 0);
}
// ------------------------------------------------------------ --store: negozio Robux (ricevute idempotenti, id vuoti)
if (flag('--store')) {
  run0(3);
  const S = g('Shop');
  const ps = g('players').get(players[0]);
  ps.set('loaded', true);
  const d = ps.get('data');
  const out = [];
  const prods = g('Config').get('Products').get('products');
  const pack = prods.get(1);
  const uid = players[0].props.get('UserId');
  const info = (pid, rid) => { const t = new LuaTable(); t.set('PlayerId', uid); t.set('ProductId', pid); t.set('PurchaseId', rid); return t; };
  const dec = (x) => (x && (x.name || x.Name)) || String(x);
  let r;
  guard(() => { r = B.call(S.get('processReceipt'), info(0, 'r0')); });
  out.push('id vuoto: ' + dec(r));
  pack.set('id', 1111);
  const c0 = d.get('coins');
  guard(() => { r = B.call(S.get('processReceipt'), info(1111, 'r1')); });
  const r1 = dec(r);
  guard(() => { r = B.call(S.get('processReceipt'), info(1111, 'r1')); });
  out.push('ricevuta r1: ' + r1 + ', ripetuta: ' + dec(r) + ', monete +' + (d.get('coins') - c0) + ' (atteso 500)');
  pack.set('id', 0);
  const m0 = B.call(S.get('coinMul'), ps);
  const pp = new LuaTable(); pp.set('coins2x', true); ps.set('passes', pp);
  out.push('2x Coins: moltiplicatore ' + m0 + ' -> ' + B.call(S.get('coinMul'), ps));
  for (const l of out) console.log('NEGOZIO: ' + l);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log('  ' + w);
  process.exit(errors.size || ws.length ? 1 : 0);
}
// ------------------------------------------------------------ --teams: Team Arena
if (flag('--teams')) {
  const T = g('Teams');
  T.set('force', true);
  let left = 400; while (g('Round').get('phase') !== 'round' && left-- > 0) run0(0.5);
  const out = [];
  const of = T.get('of');
  const cnt = { red: 0, blue: 0 };
  let teamsOk = true;
  for (const [ps, t] of of.hash) { cnt[t]++; const u = ps.get('unit'); if (u && u.get('team') !== 't_' + t) teamsOk = false; }
  { let n = 0; for (const [k, ps] of g('players').hash) if (ps.get('inRound')) n++; out.push('fase ' + g('Round').get('phase') + ' in turno: ' + n + ' giocatori ' + g('players').hash.size + ' clock ' + env.clock); }
  out.push('attiva=' + T.get('active') + ' red=' + cnt.red + ' blue=' + cnt.blue + ' team sulle unita giusta=' + teamsOk);
  // fuoco amico: un compagno non e' nemico
  let mates = null, foes = null;
  const arr = [...of.hash];
  for (const [a, ta] of arr) for (const [b, tb] of arr) if (a !== b) { const ua = a.get('unit'), ub = b.get('unit'); if (!ua || !ub) continue; const e = B.call(g('isEnemy'), ua, ub); if (ta === tb) mates = e; else foes = e; }
  out.push('compagni nemici=' + mates + ' avversari nemici=' + foes);
  run0(30);
  for (const l of out) console.log('SQUADRE: ' + l);
  left = 600; while (g('Round').get('phase') !== 'results' && left-- > 0) run0(0.5);
  run0(1);
  console.log('SQUADRE: fine turno, ' + log.filter((l) => /TEAM|DRAW/.test(l)).slice(-2).join(' | '));
  left = 100; while (g('Round').get('phase') !== 'lobby' && left-- > 0) run0(0.5);
  console.log('SQUADRE: in lobby attiva=' + T.get('active'));
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log('  ' + w);
  process.exit(errors.size || ws.length ? 1 : 0);
}
// ------------------------------------------------------------ --killcam: giocata migliore e classifiche
if (flag('--killcam')) {
  const K = g('KillCam'); K.set('debug', true);
  let left = 9000, ph = '';
  let seen = null;
  while (left-- > 0) {
    ph = g('Round').get('phase');
    guard(() => env.frame(DT)); walk(DT);
    if (ph === 'round' && left % 4 === 0) for (const p of players) guard(() => act(p));
    if (ph === 'round') seen = K.get('best') ? B.call(K.get('best')) : seen;
    if (ph === 'results') break;
  }
  const b = B.call(K.get('best'));
  const out = [];
  out.push('giocata: ' + (b ? b.get('killer') + ' ' + b.get('what') + ' punti ' + b.get('score') + ' fotogrammi ' + b.get('path').arr.length : 'nessuna'));
  run0(10);
  const kc = log.filter((l) => /killcam/i.test(l)).length;
  out.push('evento killcam ai client: ' + log.filter((l) => /KILLCAM/.test(l)).slice(-1).join(''));
  // classifiche
  const ps = g('players').get(players[0]); ps.set('loaded', true);
  guard(() => B.call(K.get('addWin'), ps));
  run0(0.2);
  guard(() => B.call(K.get('refreshBoards')));
  run0(0.2);
  const top = (id) => { let t; guard(() => { t = B.call(K.get('top'), id); }); return t ? t.arr.map((r) => r.get('name') + ':' + r.get('value')).join(' ') : '-'; };
  out.push('classifiche: disc [' + top('disc') + '] first [' + top('first') + '] wins [' + top('wins') + ']');
  for (const w of B.out.warns.filter((w) => /KillCam/.test(String(w)))) console.log('WARN ' + w);
  console.log('fase ' + g('Round').get('phase') + ' clock ' + env.clock.toFixed(1) + ' ' + log.slice(-4).join(' / '));
  for (const l of out) console.log('KILLCAM: ' + l);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log('  ' + w);
  process.exit(errors.size || ws.length ? 1 : 0);
}
// ------------------------------------------------------------ --tutorial: onboarding della prima partita
if (flag('--tutorial')) {
  run0(2);
  const T = g('Tutorial');
  const ps = g('players').get(players[0]);
  const d = ps.get('data');
  const out = [];
  const tut = () => ps.get('tutorial');
  out.push('fase=' + g('Round').get('phase') + ' tutorial attivo=' + !!tut() + ' passo=' + (tut() && tut().get('step')) + ' manichino=' + !!(tut() && tut().get('dummy')));
  const coins0 = d.get('coins');
  guard(() => B.call(g('Ideas').get('submit'), players[0], 'frog'));
  run0(2.5);
  out.push('prima idea in lobby: passo=' + (tut() && tut().get('step')) + ' monete +' + (d.get('coins') - coins0) + ' rana nell indice=' + !!d.get('index').get('rana'));
  const c0 = (g('Combos') && g('Combos').get('count')) || 0;
  guard(() => B.call(g('Ideas').get('submit'), players[0], 'fire sword'));
  run0(6);
  out.push('seconda idea: combo first_combo=' + (g('Combos').get('count').get('first_combo') || 0) + ' finito=' + !!(tut() && tut().get('done')) + ' seenTutorial=' + d.get('seenTutorial') + ' starter pre-trovate=' + ['cane', 'spada', 'mela'].filter((i) => d.get('index').get(i)).length);
  out.push('portale=' + !!T.get('portal'));
  // entra a turno iniziato
  let left = 200; while (g('Round').get('phase') !== 'round' && left-- > 0) run0(0.5);
  ps.set('inRound', false);
  let j = false; guard(() => { j = B.call(T.get('join'), ps); });
  out.push('JOIN ARENA nel turno: entrato=' + j + ' inRound=' + ps.get('inRound'));
  for (const l of out) console.log('TUTORIAL: ' + l);
  console.log(`ERRORI non catturati: ${errors.size}`);
  for (const [m, e] of errors) console.log(`  x${e.n} ${m}`);
  const ws = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
  console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${ws.length}`);
  for (const w of ws.slice(0, 10)) console.log('  ' + w);
  process.exit(errors.size || ws.length ? 1 : 0);
}
function run0(sec) { for (let i = 0; i < sec / DT; i++) guard(() => env.frame(DT)); }

// ------------------------------------------------------------ tempo
const cfg = (k) => B.call(g('Config') ? () => [g('Config').get(k)] : () => [0]);
const C = g('Config');
const roundLen = C.get('FirstLobbyTime') + C.get('CountdownTime') + C.get('RoundTime') + C.get('ResultsTime');
if (!SECONDS) SECONDS = roundLen + (ROUNDS - 1) * (C.get('LobbyTime') + C.get('CountdownTime') + C.get('RoundTime') + C.get('ResultsTime')) + 2;
const root = env.services.ReplicatedStorage.child('ArenaIdee');
let lastPhase = '';
const n = Math.round(SECONDS / DT);
const t0 = Date.now();
let maxNpcs = 0, maxParts = 0;
for (let i = 0; i < n; i++) {
  const phase = root.attrs.get('Phase');
  if (phase !== lastPhase) { log.push(`${env.clock.toFixed(1)}s  FASE ${phase}`); lastPhase = phase; context = 'fase ' + phase; }
  guard(() => env.frame(DT));
  walk(DT);
  if (phase === 'round' && i % 4 === 0) for (const p of players) guard(() => act(p));
  if (phase === 'round' && clientOk && !uiProbe.done && env.clock > uiProbe.t0) uiProbe.run();
  if (i % 20 === 0) {
    const npcs = g('npcs');
    if (npcs) maxNpcs = Math.max(maxNpcs, npcs.arr.length);
    maxParts = Math.max(maxParts, env.workspace.descendants().length);
  }
}

// ------------------------------------------------------------ riassunto
console.log(log.slice(0, VERBOSE ? 1000 : 80).join('\n'));
const R = tally.results;
if (R) {
  console.log('\nRISULTATI (visti dal giocatore 1, posto ' + R.place + ', monete ' + R.coins + '):');
  for (const k of Object.keys(R.ranking)) { const r = R.ranking[k]; console.log(`  ${k}. ${r.name}${r.bot ? ' (bot)' : ''}  punti ${r.points}  KO ${r.kos}  idea migliore: ${r.best || '-'}`); }
}
const fx = [...tally.fx].sort((a, b) => b[1] - a[1]).slice(0, 25).map(([k, v]) => `${k}x${v}`).join(' ');
console.log(`\nidee scritte ${tally.ideas}, KO ${tally.kills}, npc max ${maxNpcs}, istanze max ${maxParts}, tempo di gioco ${SECONDS}s, reale ${((Date.now() - t0) / 1000).toFixed(1)}s`);
console.log('effetti: ' + fx);
const warns = B.out.warns.filter((w) => String(w).includes('[ArenaIdee]'));
const wcount = new Map();
for (const w of warns) wcount.set(w, (wcount.get(w) || 0) + 1);
if (uiProbe.out.length) console.log('\nINTERFACCIA:\n  ' + uiProbe.out.join('\n  '));
console.log(`\nERRORI non catturati: ${errors.size}`);
for (const [m, e] of errors) console.log(`  x${e.n} [${e.ctx.join(', ')}] ${m}`);
console.log(`ERRORI segnalati dal gioco ([ArenaIdee]): ${wcount.size}`);
for (const [m, c] of [...wcount].slice(0, 30)) console.log(`  x${c} ${m}`);
process.exit(errors.size || wcount.size ? 1 : 0);
