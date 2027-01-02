'use strict';
// CORRIDOIO 404 - strato 2D sopra la scena 3D (js3d/world.js).
// Minimalista: quasi tutto e' nel mondo (candele = vite, lampada = tempo, torcia = like, puntini sopra le porte = voti).
// Qui restano solo: numero della stanza piccolo, una riga per i regali, vignetta, titolo e fine partita.

const cv = document.getElementById('c');
const ctx = cv.getContext('2d');
let RS = 1, VH = H;      // VH = altezza disegnata: 1920 sempre, tranne sul telefono (segue lo schermo)
const FONT = '"Helvetica Neue","Segoe UI","Roboto",Arial,sans-serif';
const INK = 'rgba(232,226,210,';     // bianco sporco, sempre a bassa opacita'

function resize() {
  if (window.MOB) {
    const m = MOB.measure(), gl = document.getElementById('gl');
    VH = W / m.ratio;
    const bw = Math.max(1, Math.round(m.w * Math.min(window.devicePixelRatio || 1, 1.5, 720 / m.w))), bh = Math.max(1, Math.round(bw / m.ratio));
    if (cv.width !== bw || cv.height !== bh) { cv.width = bw; cv.height = bh; }
    [cv, gl].forEach(e => { if (e) { e.style.left = m.left + 'px'; e.style.top = m.top + 'px'; e.style.width = m.w + 'px'; e.style.height = m.h + 'px'; } });
    RS = bw / W; return;
  }
  const ww = window.innerWidth, wh = window.innerHeight;
  const s = Math.min(ww / W, wh / H);
  const cw = Math.max(1, Math.floor(W * s)), ch = Math.max(1, Math.floor(H * s));
  cv.style.width = cw + 'px'; cv.style.height = ch + 'px';
  const dpr = Math.min(window.devicePixelRatio || 1, 1.5);      // sopra la scena ci sono solo sfumature e un numero: non serve di piu'
  const bw = Math.min(Math.round(cw * dpr), 1080);
  cv.width = bw; cv.height = Math.round(bw * H / W);
  const gl = document.getElementById('gl'); if (gl) { gl.style.width = cw + 'px'; gl.style.height = ch + 'px'; }
  RS = bw / W;
}
if (!window.MOB) window.addEventListener('resize', resize);
resize();

// testo sottile, neutro, leggermente condensato
function txt(s, x, y, size, alpha, align, spacing) {
  ctx.save();
  ctx.translate(x, y); ctx.scale(0.86, 1);
  ctx.font = '300 ' + size + 'px ' + FONT;
  if ('letterSpacing' in ctx) ctx.letterSpacing = (spacing || 0) + 'px';
  ctx.fillStyle = INK + alpha + ')'; ctx.textAlign = align || 'left'; ctx.textBaseline = 'alphabetic';
  ctx.fillText(s, 0, 0);
  ctx.restore();
}
function circle(x, y, r) { ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2); }
function pad3(n) { return ('000' + n).slice(-3); }
function easeOut(p) { p = clamp(p, 0, 1); return 1 - (1 - p) * (1 - p); }

// ---------- funzioni condivise con la scena 3D ----------
function flick(T, seed) {      // lampadina che salta: al massimo un calo ogni 0,4 s (mai piu' di tre lampi al secondo)
  const t = T / 0.4 + seed, c = Math.floor(t), h = k => { const s = Math.sin(c * 12.9898 + k * 78.233 + seed) * 43758.5453; return s - Math.floor(s); };
  const f = t - c, a = h(2) * 0.4; return !(h(1) < 0.85 && f > a && f < a + 0.25 + h(3) * 0.3);
}
function clueA(c, room) {
  let a = c.weak ? 0.5 : 1;
  if (room.brief && room.t > 1.6 && (room.t - 1.6) % 2.8 < 2.1) a = 0;     // compare solo per brevi momenti
  if (c.fake) { const ph = (room.t + c.ph) % 2.3; if (ph < 0.18) a = 0; }
  return a;
}
function lightOn(room) {
  const fl = room.blackout ? { on: 0.45, per: 2.6 } : room.flick;
  if (!fl) return true;
  return (room.t + 0.25) % fl.per < fl.on;
}

function drawAvatar(u, x, y, r, alpha) {
  const a = avatarOf(u);
  ctx.save(); ctx.globalAlpha = alpha;
  circle(x, y, r); ctx.fillStyle = hsl(a.hue, 18, 26); ctx.fill();
  if (a.img && a.img.complete && a.img.naturalWidth) {
    ctx.save(); circle(x, y, r); ctx.clip();
    try { ctx.drawImage(a.img, x - r, y - r, r * 2, r * 2); } catch (e) { a.img = null; }
    ctx.restore();
  } else { ctx.globalAlpha = alpha * 0.8; txt(u.name.replace('@', '').charAt(0).toUpperCase(), x, y + r * 0.36, r * 1.05, 0.9, 'center'); }
  ctx.restore();
}

// una sola riga, piccola, in un angolo: avatar + nome di chi ha fatto il regalo. L'effetto si vede nel mondo.
function drawGiftLine() {
  const b = S.banners[0];
  if (!b || b.t > 2.2) return;
  const a = clamp(b.t / 0.25, 0, 1) * clamp((2.2 - b.t) / 0.6, 0, 1);
  const red = b.kind === 'caccia' || b.icon === 'caccia';
  ctx.save(); ctx.globalAlpha = a;
  ctx.save(); ctx.translate(1032, 86); ctx.scale(0.86, 1);
  ctx.font = '300 34px ' + FONT; ctx.textAlign = 'right'; ctx.textBaseline = 'alphabetic';
  ctx.fillStyle = red ? 'rgba(214,120,110,.7)' : INK + '.6)';
  const name = b.u.name.length > 18 ? b.u.name.slice(0, 17) + '…' : b.u.name;
  ctx.fillText(name, 0, 0);
  const w = ctx.measureText(name).width * 0.86;
  ctx.restore();
  drawAvatar(b.u, 1032 - w - 34, 74, 20, 0.7);
  ctx.restore();
}

function render() {
  ctx.setTransform(RS, 0, 0, RS, 0, 0);
  ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  ctx.clearRect(0, 0, W, VH + 2);
  const ky = VH / H;      // 1 su PC
  const st = S.state;
  let fx = { fade: 0, red: 0, flash: 0, vig: 0 };
  if (window.Scene3D) { window.Scene3D.render(); fx = window.Scene3D.fx; }       // la scena e' sul canvas WebGL sotto a questo

  if (ky !== 1) { ctx.save(); ctx.scale(1, ky); }
  // vignetta: si chiude piano mentre il tempo finisce (non c'e' nessuna barra)
  const v = 0.5 + 0.45 * clamp(fx.vig, 0, 1);
  const g = ctx.createRadialGradient(540, 900, 980 - 520 * clamp(fx.vig, 0, 1), 540, 900, 1250);
  g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,' + v + ')');
  ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  if (fx.red > 0) { const r = ctx.createRadialGradient(540, 900, 380, 540, 900, 1150); r.addColorStop(0, 'rgba(90,0,6,0)'); r.addColorStop(1, 'rgba(90,0,6,' + fx.red + ')'); ctx.fillStyle = r; ctx.fillRect(0, 0, W, H); }
  if (fx.fade > 0) { ctx.fillStyle = 'rgba(0,0,0,' + fx.fade + ')'; ctx.fillRect(0, 0, W, H); }
  if (fx.flash > 0) { ctx.fillStyle = 'rgba(255,236,200,' + Math.min(1, fx.flash) + ')'; ctx.fillRect(0, 0, W, H); }
  if (ky !== 1) ctx.restore();

  if (st === 'title') {
    txt('CORRIDOIO 404', 540, 250 * ky, 40, 0.5, 'center', 14);
    if (!window.MOB) {
    const k = (S.time * 0.7) % 1, ry = 1620;                                  // tocco: un piccolo anello che pulsa
    ctx.strokeStyle = INK + (0.4 * (1 - k)) + ')'; ctx.lineWidth = 2; circle(540, ry, 14 + k * 26); ctx.stroke();
    ctx.fillStyle = INK + '.35)'; circle(540, ry, 7); ctx.fill();
    }
  } else if (st === 'gameover') {
    const p = easeOut(S.t / 1.2);
    ctx.fillStyle = 'rgba(0,0,0,' + 0.93 * p + ')'; ctx.fillRect(0, 0, W, VH + 2);
    const gy = (VH - H) / 2;
    txt(pad3(S.roomN), 540, 930 + gy, 120, 0.7 * p, 'center', 10);
    ctx.fillStyle = INK + (0.25 * p) + ')'; ctx.fillRect(500, 975 + gy, 80, 1.5);
    txt(pad3(S.record), 540, 1040 + gy, 44, (S.newRecord ? 0.7 : 0.38) * p, 'center', 6);
  } else {
    const sf = window.MOB ? MOB.safe : null, su = sf ? W / MOB.w : 0;
    txt(pad3(Math.max(0, S.roomN)), 48 + (sf ? sf.l * su : 0), 92 + (sf ? sf.t * su : 0), 46, 0.42, 'left', 4);
  }
  if (window.MOB) MOB.draw(ctx, VH); else if (st !== 'gameover') drawGiftLine();
}
