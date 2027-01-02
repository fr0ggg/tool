// Avvio con un clic: installa cio' che serve, avvia il ponte di nascosto e apre
// il gioco in una finestra senza barra degli indirizzi. Chiudendo la finestra
// si ferma tutto.
const { spawn, spawnSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const HERE = __dirname;
const ROOT = path.resolve(HERE, '..');
const LOG = path.join(HERE, 'ultimo-avvio.log');
const log = (m) => { try { fs.appendFileSync(LOG, `${new Date().toISOString()} ${m}\n`); } catch (_) {} };
try { fs.writeFileSync(LOG, ''); } catch (_) {}

function readConfig() {
  const cfg = { username: '', gioco: '', legenda: 'si' };
  try {
    for (const line of fs.readFileSync(path.join(ROOT, 'impostazioni.txt'), 'utf8').split(/\r?\n/)) {
      const m = line.match(/^\s*([a-z_]+)\s*=\s*(.*?)\s*$/i);
      if (m && !line.trim().startsWith('#')) cfg[m[1].toLowerCase()] = m[2];
    }
  } catch (_) {}
  return cfg;
}

function findBrowser() {
  const env = process.env;
  const c = [];
  if (process.platform === 'win32') {
    for (const base of [env.PROGRAMFILES, env['PROGRAMFILES(X86)'], env.LOCALAPPDATA]) {
      if (!base) continue;
      c.push(path.join(base, 'Google', 'Chrome', 'Application', 'chrome.exe'));
      c.push(path.join(base, 'Microsoft', 'Edge', 'Application', 'msedge.exe'));
      c.push(path.join(base, 'BraveSoftware', 'Brave-Browser', 'Application', 'brave.exe'));
    }
  } else if (process.platform === 'darwin') {
    c.push('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
      '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge');
  } else {
    c.push('/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser', '/usr/bin/microsoft-edge');
  }
  if (env.GIOCO_BROWSER) c.unshift(env.GIOCO_BROWSER);
  return c.find((p) => { try { return fs.existsSync(p); } catch (_) { return false; } });
}

function freePort(start) {
  const net = require('net');
  return new Promise((resolve) => {
    const tryPort = (p) => {
      const s = net.createServer();
      s.once('error', () => tryPort(p + 1));
      s.once('listening', () => s.close(() => resolve(p)));
      s.listen(p, '127.0.0.1');
    };
    tryPort(start);
  });
}

(async () => {
  if (Number(process.versions.node.split('.')[0]) < 20) log(`Node ${process.versions.node} e' vecchio: per le live serve la versione 20 o piu' recente (nodejs.org)`);
  // 1. Dipendenze (solo la prima volta)
  if (!['ws', 'tiktok-live-connector'].every((m) => fs.existsSync(path.join(HERE, 'node_modules', m, 'package.json')))) {
    log('installo le dipendenze');
    const npm = process.platform === 'win32' ? 'npm.cmd' : 'npm';
    const r = spawnSync(npm, ['install', '--no-audit', '--no-fund'], { cwd: HERE, shell: process.platform === 'win32', windowsHide: true });
    log(`npm install: codice ${r.status}`);
    if (r.status !== 0) { log(String(r.stderr || r.error || '')); process.exit(2); }
  }

  // 2. Ponte, nascosto
  const cfg = readConfig();
  const httpPort = await freePort(8080);
  const wsPort = await freePort(8787);
  const target = cfg.username ? cfg.username.replace(/^@/, '') : '--demo';
  const server = spawn(process.execPath, [path.join(HERE, 'server.js'), target], {
    cwd: HERE, windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'],
    env: { ...process.env, HTTP_PORT: String(httpPort), WS_PORT: String(wsPort) },
  });
  server.stdout.on('data', (d) => log(String(d).trim()));
  server.stderr.on('data', (d) => log(String(d).trim()));
  const stop = () => { try { server.kill(); } catch (_) {} };
  process.on('exit', stop);
  for (const sig of ['SIGINT', 'SIGTERM']) process.on(sig, () => process.exit(0));
  await new Promise((r) => setTimeout(r, 1200));

  // 3. Finestra di gioco senza barra degli indirizzi
  const page = cfg.gioco ? `${cfg.gioco.replace(/[^a-z0-9-]/gi, '')}/` : '';
  const url = `http://localhost:${httpPort}/${page}?ws=ws://localhost:${wsPort}${/^no$/i.test(cfg.legenda) ? '&legenda=no' : ''}`;
  const browser = findBrowser();
  if (!browser) {
    log('nessun browser Chrome/Edge trovato: apri a mano ' + url);
    process.exit(3);
  }
  const profile = path.join(os.tmpdir().replace(/[\\/]Temp$/i, ''), 'GiochiLive-profilo');
  const win = spawn(browser, [
    `--app=${url}`, `--user-data-dir=${profile}`, '--window-size=540,1000',
    '--autoplay-policy=no-user-gesture-required', '--no-first-run', '--no-default-browser-check',
    ...(process.env.GIOCO_BROWSER_ARGS ? process.env.GIOCO_BROWSER_ARGS.split(' ') : []),
  ], { stdio: 'ignore' });
  log('finestra aperta');
  win.on('exit', () => { log('finestra chiusa, fermo il ponte'); stop(); process.exit(0); });
})();
