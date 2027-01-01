'use strict';
// CORRIDOIO 404 - rendering procedurale. La scena e' disegnata a bassa risoluzione (look retro sgranato)
// e ingrandita senza smoothing; l'HUD (solo icone e numeri) e' nitido.

const cv = document.getElementById('c');
let ctx = cv.getContext('2d');
const mainCtx = ctx;
let RS = 1;
const FONT = '"Arial Black","Arial Narrow",Impact,"Helvetica Neue",Arial,sans-serif';
const PALE = '#f2ecdc', GOLD = '#ffd36b', RED = '#ff4d5e', INK = '#050308', VL = '#58c7d6', VR = '#f0934a';
const HUD_RES = 360;
function resize() {
  const ww = window.innerWidth, wh = window.innerHeight;
  const s = Math.min(ww / W, wh / H);
  const cw = Math.max(1, Math.floor(W * s)), ch = Math.max(1, Math.floor(H * s));
  cv.style.width = cw + 'px'; cv.style.height = ch + 'px';
  const bw = HUD_RES;                 // HUD a bassa risoluzione (1 pixel HUD = 1 pixel della scena 3D), upscale nearest
  cv.width = bw; cv.height = Math.round(bw * H / W);
  const gl = document.getElementById('gl'); if (gl) { gl.style.width = cw + 'px'; gl.style.height = ch + 'px'; }
  RS = bw / W;
}
window.addEventListener('resize', resize);
resize();

function txt(s, x, y, size, color, align, maxW) {
  ctx.font = '900 ' + size + 'px ' + FONT;
  ctx.fillStyle = color; ctx.textAlign = align || 'left'; ctx.textBaseline = 'alphabetic';
  if (maxW) ctx.fillText(s, x, y, maxW); else ctx.fillText(s, x, y);
}
function rr(x, y, w, h, r) {
  ctx.beginPath(); ctx.moveTo(x + r, y); ctx.lineTo(x + w - r, y); ctx.quadraticCurveTo(x + w, y, x + w, y + r);
  ctx.lineTo(x + w, y + h - r); ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h); ctx.lineTo(x + r, y + h);
  ctx.quadraticCurveTo(x, y + h, x, y + h - r); ctx.lineTo(x, y + r); ctx.quadraticCurveTo(x, y, x + r, y); ctx.closePath();
}
function circle(x, y, r) { ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2); }
function pad3(n) { return ('000' + n).slice(-3); }
function easeOut(p) { p = clamp(p, 0, 1); return 1 - (1 - p) * (1 - p); }
function flick(T, seed) { return Math.sin(T * 31 + seed) + Math.sin(T * 17.3 + seed * 2) + Math.sin(T * 7.1 + seed * 3) > 0.25; }
function clueA(c, room) {
  let a = c.weak ? 0.5 : 1;
  if (room.brief && room.t > 1.6 && (room.t - 1.6) % 2.8 < 2.1) a = 0;     // compare solo per brevi momenti
  if (c.fake) { const ph = (room.t + c.ph) % 2.3; if (ph < 0.18) a = 0; }
  return a;
}


// ---------- icone (nessun testo) ----------
const ICON_CACHE = {}, ICON_PX = 5, ICON_N = 36;
function drawIcon(name, x, y, s, col) {      // icone in pixel art: disegnate piccole, bordo netto, ingrandite senza filtro
  const px = window.PX_ICONS && window.PX_ICONS[name];      // icone 16x16 di style-lab, dove esistono
  if (px) { const w = 104 * s; ctx.save(); ctx.imageSmoothingEnabled = false; ctx.drawImage(px, x - w / 2, y - w / 2, w, w); ctx.restore(); return; }
  const key = name + '|' + col;
  let ic = ICON_CACHE[key];
  if (!ic) {
    ic = document.createElement('canvas'); ic.width = ic.height = ICON_N;
    const c2 = ic.getContext('2d'), keep = ctx;
    ctx = c2; c2.setTransform(1 / ICON_PX, 0, 0, 1 / ICON_PX, ICON_N / 2, ICON_N / 2);
    drawIconVec(name, 0, 0, 1, col);
    ctx = keep;
    const im = c2.getImageData(0, 0, ICON_N, ICON_N), d = im.data;
    for (let i = 3; i < d.length; i += 4) d[i] = d[i] > 96 ? 255 : 0;
    c2.putImageData(im, 0, 0);
    ICON_CACHE[key] = ic;
  }
  const w = ICON_N * ICON_PX * s;
  ctx.save(); ctx.imageSmoothingEnabled = false; ctx.drawImage(ic, x - w / 2, y - w / 2, w, w); ctx.restore();
}
function drawIconVec(name, x, y, s, col) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s, s);
  ctx.strokeStyle = col; ctx.fillStyle = col; ctx.lineWidth = 7; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  switch (name) {
    case 'luce':
      ctx.beginPath(); ctx.moveTo(0, -42); ctx.bezierCurveTo(34, -6, 30, 38, 0, 38); ctx.bezierCurveTo(-30, 38, -34, -6, 0, -42); ctx.fill();
      ctx.fillStyle = '#fff7d6'; ctx.beginPath(); ctx.ellipse(0, 18, 9, 15, 0, 0, Math.PI * 2); ctx.fill(); break;
    case 'amuleto':
      ctx.beginPath(); ctx.moveTo(-26, -40); ctx.lineTo(0, -10); ctx.lineTo(26, -40); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(0, -14); ctx.lineTo(24, 12); ctx.lineTo(0, 40); ctx.lineTo(-24, 12); ctx.closePath(); ctx.stroke();
      circle(0, 13, 7); ctx.fill(); break;
    case 'occhio':
      ctx.beginPath(); ctx.moveTo(-40, 0); ctx.quadraticCurveTo(0, -38, 40, 0); ctx.quadraticCurveTo(0, 38, -40, 0); ctx.closePath(); ctx.stroke();
      circle(0, 0, 12); ctx.fill(); break;
    case 'blackout':
      circle(0, -8, 24); ctx.stroke(); ctx.beginPath(); ctx.moveTo(-10, 22); ctx.lineTo(10, 22); ctx.moveTo(-8, 34); ctx.lineTo(8, 34);
      ctx.moveTo(-36, -40); ctx.lineTo(36, 40); ctx.stroke(); break;
    case 'shuffle':
      ctx.beginPath(); ctx.moveTo(-36, -16); ctx.lineTo(30, -16); ctx.moveTo(14, -32); ctx.lineTo(32, -16); ctx.lineTo(14, 0);
      ctx.moveTo(36, 18); ctx.lineTo(-30, 18); ctx.moveTo(-14, 2); ctx.lineTo(-32, 18); ctx.lineTo(-14, 34); ctx.stroke(); break;
    case 'timer':
      ctx.beginPath(); ctx.moveTo(-24, -36); ctx.lineTo(24, -36); ctx.lineTo(-24, 36); ctx.lineTo(24, 36); ctx.closePath(); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(-12, 30); ctx.lineTo(12, 30); ctx.lineTo(0, 12); ctx.closePath(); ctx.fill(); break;
    case 'fake': txt('?', 0, 30, 90, col, 'center'); break;
    case 'caccia':
      [-1, 1].forEach(sd => { ctx.beginPath(); ctx.ellipse(sd * 24, 0, 20, 8, sd * 0.45, 0, Math.PI * 2); ctx.fill(); }); break;
    case 'regalo':
      ctx.strokeRect(-30, -10, 60, 44); ctx.strokeRect(-36, -26, 72, 16);
      ctx.beginPath(); ctx.moveTo(0, -26); ctx.lineTo(0, 34); ctx.moveTo(0, -26); ctx.lineTo(-16, -42); ctx.moveTo(0, -26); ctx.lineTo(16, -42); ctx.stroke(); break;
    case 'trofeo':
      ctx.beginPath(); ctx.moveTo(-24, -34); ctx.lineTo(24, -34); ctx.lineTo(18, 2); ctx.quadraticCurveTo(0, 18, -18, 2); ctx.closePath(); ctx.fill();
      ctx.fillRect(-5, 8, 10, 18); ctx.fillRect(-20, 26, 40, 10);
      ctx.lineWidth = 6; ctx.beginPath(); ctx.arc(-26, -18, 12, Math.PI * 0.5, Math.PI * 1.5); ctx.stroke();
      ctx.beginPath(); ctx.arc(26, -18, 12, Math.PI * 1.5, Math.PI * 0.5); ctx.stroke(); break;
    case 'cuore':
      ctx.beginPath(); ctx.moveTo(0, 34); ctx.bezierCurveTo(-56, -6, -30, -46, 0, -16); ctx.bezierCurveTo(30, -46, 56, -6, 0, 34); ctx.fill(); break;
    case 'check':
      ctx.lineWidth = 12; ctx.beginPath(); ctx.moveTo(-28, 2); ctx.lineTo(-8, 24); ctx.lineTo(30, -24); ctx.stroke(); break;
    case 'diamante':
      ctx.beginPath(); ctx.moveTo(-32, -12); ctx.lineTo(-16, -30); ctx.lineTo(16, -30); ctx.lineTo(32, -12); ctx.lineTo(0, 34); ctx.closePath(); ctx.fill(); break;
    case 'tap':
      ctx.lineWidth = 6; circle(0, -30, 26); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(-12, -30); ctx.lineTo(-12, 30); ctx.quadraticCurveTo(-12, 56, 14, 56); ctx.lineTo(24, 56); ctx.quadraticCurveTo(44, 56, 44, 34); ctx.lineTo(44, 8);
      ctx.quadraticCurveTo(44, -4, 12, -2); ctx.lineTo(12, -30); ctx.arc(0, -30, 12, 0, Math.PI, true); ctx.closePath(); ctx.fill(); break;
    default: break;
  }
  ctx.restore();
}
function drawAvatar(u, x, y, r, ring) {
  const a = avatarOf(u);
  circle(x, y, r); ctx.fillStyle = hsl(a.hue, 40, 32); ctx.fill();
  if (a.img && a.img.complete && a.img.naturalWidth) {
    ctx.save(); circle(x, y, r); ctx.clip();
    try { ctx.drawImage(a.img, x - r, y - r, r * 2, r * 2); } catch (e) { a.img = null; }
    ctx.restore();
  } else txt(u.name.charAt(0).toUpperCase(), x, y + r * 0.42, r * 1.15, '#fff', 'center');
  ctx.lineWidth = Math.max(3, r * 0.1); ctx.strokeStyle = ring || 'rgba(255,255,255,.4)'; circle(x, y, r); ctx.stroke();
}

// ---------- ambiente ----------
function lightOn(room) {
  const fl = room.blackout ? { on: 0.45, per: 2.6 } : room.flick;
  if (!fl) return true;
  return (room.t + 0.25) % fl.per < fl.on;
}

// ---------- HUD (icone e numeri) ----------
function drawCandle(x, y, lit, s) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s || 1, s || 1);
  ctx.fillStyle = lit ? '#e9e1c8' : '#55524a'; rr(-17, 0, 34, 74, 6); ctx.fill();
  ctx.fillStyle = 'rgba(0,0,0,.25)'; ctx.fillRect(4, 6, 10, 64);
  ctx.strokeStyle = '#222'; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(0, -10); ctx.stroke();
  if (lit) {
    const f = Math.sin(S.time * 11 + x) * 3;
    ctx.shadowColor = '#ffb030'; ctx.shadowBlur = 30; ctx.fillStyle = '#ffc94d';
    ctx.beginPath(); ctx.moveTo(f, -52); ctx.quadraticCurveTo(17, -22, 0, -8); ctx.quadraticCurveTo(-17, -22, f, -52); ctx.fill();
    ctx.shadowBlur = 0; ctx.fillStyle = '#fff7d6'; ctx.beginPath(); ctx.ellipse(0, -18, 5, 9, 0, 0, Math.PI * 2); ctx.fill();
  } else {
    const w = Math.sin(S.time * 2 + x) * 6;
    ctx.strokeStyle = 'rgba(200,200,200,.35)'; ctx.lineWidth = 4; ctx.beginPath();
    ctx.moveTo(0, -12); ctx.bezierCurveTo(14 + w, -30, -12 - w, -48, 4 + w, -70); ctx.stroke();
  }
  ctx.restore();
}
function drawPips(n, done, y, col) {
  const x0 = 540 - (n - 1) * 27;
  for (let i = 0; i < n; i++) {
    circle(x0 + i * 54, y, 17); ctx.fillStyle = 'rgba(0,0,0,.7)'; ctx.fill();
    if (i < done) { circle(x0 + i * 54, y, 12); ctx.fillStyle = col; ctx.fill(); }
    ctx.lineWidth = 4; ctx.strokeStyle = col; circle(x0 + i * 54, y, 17); ctx.stroke();
  }
  return x0;
}

function drawHUD() {
  const th = S.theme, T = S.time, room = S.room, b = room.boss;
  let hg = ctx.createLinearGradient(0, 0, 0, SCENE_Y + 40);
  hg.addColorStop(0, 'rgba(4,4,6,.96)'); hg.addColorStop(0.75, 'rgba(4,4,6,.8)'); hg.addColorStop(1, 'rgba(4,4,6,0)');
  ctx.fillStyle = hg; ctx.fillRect(0, 0, W, SCENE_Y + 40);
  txt(pad3(Math.max(0, S.roomN)), 42, 248, 138, PALE);
  const rec = S.newRecord && S.roomN >= S.record;
  drawIcon('trofeo', 388, 206, 0.8, rec ? GOLD : '#8a8578');
  txt(String(S.record), 426, 226, 50, rec ? GOLD : '#8a8578');
  // amuleti appesi
  for (let i = 0; i < S.amulets; i++) {
    const x = 620 + i * 84, sw = Math.sin(T * 2 + i) * 0.12;
    ctx.save(); ctx.translate(x, 100); ctx.rotate(sw);
    ctx.strokeStyle = '#8a7a50'; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(0, 44); ctx.stroke();
    ctx.shadowColor = GOLD; ctx.shadowBlur = 20; drawIcon('amuleto', 0, 92, 1.05, GOLD);
    ctx.restore();
  }
  for (let i = 0; i < CONFIG.lives; i++) drawCandle(826 + i * 82, 166, i < S.lives);
  // timer
  const fr = timerFrac(), lowT = fr < 0.3, chase = S.caccia.left > 0;
  ctx.fillStyle = '#1b1b20'; rr(48, 262, 984, 30, 8); ctx.fill();
  if (fr > 0) {
    ctx.fillStyle = chase || lowT ? RED : th.accent;
    if (lowT && Math.sin(T * 18) > 0) ctx.fillStyle = '#ffffff';
    rr(48, 262, Math.max(16, 984 * fr), 30, 8); ctx.fill();
  }
  // caccia: occhi + nome di chi ha inviato il regalo + stanze rimaste
  let pipY = 338;
  if (chase && S.state !== 'gameover' && S.state !== 'title') {
    ctx.fillStyle = 'rgba(150,0,20,.92)'; rr(120, 310, 840, 62, 31); ctx.fill();
    drawIcon('caccia', 180, 341, 0.9, '#fff');
    txt(S.caccia.name.toUpperCase(), 240, 355, 40, '#fff', 'left', 420);
    for (let i = 0; i < CONFIG.caccia.rooms; i++) { circle(716 + i * 46, 341, 13); ctx.fillStyle = i < S.caccia.left ? '#fff' : 'rgba(0,0,0,.45)'; ctx.fill(); }
    pipY = 410;
  }
  // boss: solo pallini di avanzamento
  if (b && S.state === 'boss' && b.phase !== 'intro') {
    const done = b.type === 'rito' ? b.input : b.r;
    const x0 = drawPips(b.total, done, pipY, GOLD);
    if (b.type === 'rito') drawIcon(b.phase === 'show' ? 'occhio' : 'tap', x0 - 70, pipY - (b.phase === 'show' ? 0 : 8), 0.55, GOLD);
  }

  // zona bassa
  hg = ctx.createLinearGradient(0, SCENE_Y + SCENE_H - 50, 0, H);
  hg.addColorStop(0, 'rgba(4,4,6,0)'); hg.addColorStop(0.12, 'rgba(4,4,6,.82)'); hg.addColorStop(1, 'rgba(4,4,6,.97)');
  ctx.fillStyle = hg; ctx.fillRect(0, SCENE_Y + SCENE_H - 50, W, H);
  // barra dei voti a due colori (solo consiglio)
  const tot = S.voteCounts[0] + S.voteCounts[1];
  ctx.fillStyle = '#1b1b20'; rr(48, 1414, 984, 40, 10); ctx.fill();
  if (tot) {
    const p = S.voteCounts[0] / tot, wl = Math.round(984 * p);
    ctx.save(); rr(48, 1414, 984, 40, 10); ctx.clip();
    ctx.fillStyle = VL; ctx.fillRect(48, 1414, wl, 40); ctx.fillStyle = VR; ctx.fillRect(48 + wl, 1414, 984 - wl, 40);
    ctx.fillStyle = '#060608'; ctx.fillRect(48 + wl - 3, 1414, 6, 40);
    ctx.restore();
    if (S.voteCounts[0]) txt(String(S.voteCounts[0]), 64, 1445, 30, '#000');
    if (S.voteCounts[1]) txt(String(S.voteCounts[1]), 1016, 1445, 30, '#000', 'right');
  }
  // i due pulsanti
  const active = S.state === 'room' || (S.state === 'boss' && (b.phase === 'input' || b.phase === 'pick')) || S.state === 'title';
  BTN.forEach((r, i) => {
    const col = i ? VR : VL, fl = S.btnFlash[i], pulse = active ? 0.5 + 0.5 * Math.sin(T * (lowT ? 14 : 5)) : 0;
    ctx.save(); ctx.globalAlpha = active ? 1 : 0.45;
    ctx.fillStyle = fl > 0 ? col : '#111116'; rr(r.x, r.y, r.w, r.h, 30); ctx.fill();
    ctx.strokeStyle = col; ctx.lineWidth = 8 + pulse * 4; rr(r.x, r.y, r.w, r.h, 30); ctx.stroke();
    const cx = r.x + r.w / 2, cy = r.y + r.h / 2, sd = i ? 1 : -1;
    ctx.fillStyle = fl > 0 ? '#000' : col;
    ctx.beginPath(); ctx.moveTo(cx + sd * 92, cy); ctx.lineTo(cx - sd * 8, cy - 70); ctx.lineTo(cx - sd * 8, cy - 28); ctx.lineTo(cx - sd * 92, cy - 28);
    ctx.lineTo(cx - sd * 92, cy + 28); ctx.lineTo(cx - sd * 8, cy + 28); ctx.lineTo(cx - sd * 8, cy + 70); ctx.closePath(); ctx.fill();
    // fumetto con la cifra da scrivere in chat
    const bx = i ? r.x + r.w - 78 : r.x + 78;
    ctx.fillStyle = col; rr(bx - 34, r.y + 18, 68, 56, 14); ctx.fill();
    ctx.beginPath(); ctx.moveTo(bx - 10, r.y + 72); ctx.lineTo(bx, r.y + 90); ctx.lineTo(bx + 12, r.y + 72); ctx.fill();
    txt(String(i + 1), bx, r.y + 62, 42, '#000', 'center');
    ctx.restore();
  });
  // luce: fiamma + barra, i cuori (like) la ricaricano
  const lowL = S.light < 0.2;
  drawIcon('luce', 84, 1734, 0.85, lowL && Math.sin(T * 10) > 0 ? RED : GOLD);
  ctx.fillStyle = '#1b1b20'; rr(140, 1712, 700, 44, 10); ctx.fill();
  const lg = ctx.createLinearGradient(140, 0, 840, 0); lg.addColorStop(0, '#b8741a'); lg.addColorStop(1, '#ffe08a');
  ctx.fillStyle = lowL ? RED : lg;
  if (S.light > 0.005) { rr(140, 1712, Math.max(20, 700 * S.light), 44, 10); ctx.fill(); }
  ctx.strokeStyle = '#8a8578'; ctx.lineWidth = 6; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(912, 1734); ctx.lineTo(868, 1734); ctx.moveTo(886, 1718); ctx.lineTo(868, 1734); ctx.lineTo(886, 1750); ctx.stroke();
  drawIcon('cuore', 980, 1736, (lowL ? 1.0 + 0.2 * Math.sin(T * 10) : 0.9), lowL ? RED : '#e86a8a');
  S.hearts.forEach(h => { ctx.globalAlpha = 1 - h.t; drawIcon('cuore', h.x, h.y, 0.35, '#ff8aa8'); });
  ctx.globalAlpha = 1;
  // spettatori che ti seguono
  const n = S.anime.length;
  for (let i = 0; i < n; i++) {
    const a = S.anime[n - 1 - i];
    const x = 96 + i * 127, y = 1822 + Math.sin(T * 3 + i * 1.3) * 5;
    ctx.save(); ctx.globalAlpha = clamp((T - a.born) / 0.3, 0, 1) * (i === 0 ? 1 : 0.85);
    drawAvatar(a, x, y, 38, i === 0 ? GOLD : null);
    txt(a.name.slice(0, 9), x, y + 64, 20, '#c9c3b4', 'center', 122);
    ctx.restore();
  }
}

function drawBanner() {
  if (!S.banners.length) return;
  const b = S.banners[0], p = easeOut(b.t / 0.25);
  const col = b.kind === 'bad' ? RED : GOLD;
  ctx.font = '900 40px ' + FONT;
  const nw = Math.min(520, ctx.measureText(b.u.name).width), w = 110 + nw + 190, x = 540 - w / 2, y = 1290;
  ctx.save(); ctx.translate((1 - p) * -W, 0);
  ctx.fillStyle = 'rgba(8,8,12,.95)'; rr(x, y, w, 100, 50); ctx.fill();
  ctx.strokeStyle = col; ctx.lineWidth = 6; rr(x, y, w, 100, 50); ctx.stroke();
  drawAvatar(b.u, x + 52, y + 50, 38, col);
  txt(b.u.name, x + 106, y + 64, 40, '#fff', 'left', 520);
  ctx.strokeStyle = col; ctx.lineWidth = 8; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  ctx.beginPath(); ctx.moveTo(x + w - 168, y + 30); ctx.lineTo(x + w - 146, y + 50); ctx.lineTo(x + w - 168, y + 70); ctx.stroke();
  drawIcon(b.icon, x + w - 78, y + 50, 0.85, col);
  ctx.restore();
}

// creatura vista da vicino: quasi umana, ma sbagliata. Niente sangue.
function drawScare() {
  const sc = S.scare, p = clamp(S.t / DUR.scare, 0, 1);
  if (p > 0.2) {
    ctx.save(); ctx.shadowColor = '#000'; ctx.shadowBlur = 20;
    if (sc.saved) {   // l'amuleto si spezza
      const k = clamp((p - 0.2) / 0.5, 0, 1);
      ctx.shadowColor = GOLD; ctx.shadowBlur = 60;
      ctx.save(); ctx.translate(540 - k * 60, 1270); ctx.rotate(-k * 0.5); ctx.beginPath(); ctx.rect(-200, -200, 200, 400); ctx.clip(); drawIcon('amuleto', 0, 0, 3.4, GOLD); ctx.restore();
      ctx.save(); ctx.translate(540 + k * 60, 1270); ctx.rotate(k * 0.5); ctx.beginPath(); ctx.rect(0, -200, 200, 400); ctx.clip(); drawIcon('amuleto', 0, 0, 3.4, GOLD); ctx.restore();
    } else {
      for (let i = 0; i < CONFIG.lives; i++) drawCandle(420 + i * 120, 1275, i < S.lives, 1.5);
      if (sc.name) txt(sc.name.toUpperCase(), 540, 1235, 60, RED, 'center', 1000);
    }
    ctx.restore();
  }
}

function drawGameOver() {
  const p = easeOut(S.t / 0.6);
  ctx.fillStyle = 'rgba(2,1,3,' + 0.95 * p + ')'; ctx.fillRect(0, 0, W, H);
  for (let i = 0; i < CONFIG.lives; i++) drawCandle(400 + i * 140, 330, false, 2);
  txt(pad3(S.roomN), 540, 760, 300, PALE, 'center');
  drawIcon('trofeo', 440, 880, 1.3, S.newRecord ? GOLD : '#8a8578');
  txt(String(S.record), 500, 912, 84, S.newRecord ? GOLD : '#8a8578');
  [['votes', 'check', '#7dffb0', 1060], ['gifts', 'diamante', '#8fd0ff', 1300]].forEach(r => {
    const list = lbTop(r[0], 5);
    drawIcon(r[1], 96, r[3], 1.2, r[2]);
    list.forEach((e, i) => {
      const x = 260 + i * 172;
      drawAvatar(e, x, r[3], 56, i === 0 ? GOLD : null);
      txt(String(e.n), x, r[3] + 104, 38, r[2], 'center');
    });
  });
  const left = clamp(1 - S.t / CONFIG.restartDelay, 0, 1);   // conto alla rovescia ad anello
  ctx.lineWidth = 16; ctx.strokeStyle = '#26262c'; circle(540, 1610, 84); ctx.stroke();
  ctx.strokeStyle = GOLD; ctx.lineCap = 'round'; ctx.beginPath(); ctx.arc(540, 1610, 84, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * left); ctx.stroke();
  txt(String(Math.max(0, Math.ceil(CONFIG.restartDelay - S.t))), 540, 1642, 90, GOLD, 'center');
}
function drawTitle() {
  ctx.fillStyle = 'rgba(2,1,3,.72)'; ctx.fillRect(0, 0, W, 1400);
  txt('CORRIDOIO', 540, 600, 150, PALE, 'center', 1000);
  const gl = Math.sin(S.time * 17) > -0.8 ? 1 : 0.3;
  ctx.save(); ctx.globalAlpha = gl; ctx.shadowColor = RED; ctx.shadowBlur = 40;
  txt('404', 540, 850, 290, RED, 'center'); ctx.restore();
  const k = (S.time * 0.9) % 1;
  ctx.save(); ctx.strokeStyle = GOLD; ctx.lineWidth = 8;
  ctx.globalAlpha = 1 - k; circle(540, 1050, 50 + k * 90); ctx.stroke();
  ctx.globalAlpha = 1; drawIcon('tap', 540, 1110 + Math.sin(S.time * 5.6) * 8, 2, GOLD);
  ctx.restore();
  drawIcon('trofeo', 470, 1320, 1, GOLD); txt(String(S.record), 520, 1346, 70, GOLD);
}

function render() {
  ctx = mainCtx;
  ctx.setTransform(RS, 0, 0, RS, 0, 0);
  ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  ctx.clearRect(0, 0, W, H); ctx.imageSmoothingEnabled = false;
  if (window.Scene3D) window.Scene3D.render();       // la scena e' in 3D (js3d/world.js), sul canvas WebGL sotto a questo
  if (window.Scene3D) {                               // dissolvenze e vignette sopra la scena, sotto l'HUD
    const f = window.Scene3D.fx;
    if (f.red > 0) { const g = ctx.createRadialGradient(540, 850, 300, 540, 850, 1050); g.addColorStop(0, 'rgba(120,0,10,0)'); g.addColorStop(1, 'rgba(120,0,10,' + f.red + ')'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }
    if (f.fade > 0) { ctx.fillStyle = 'rgba(0,0,0,' + f.fade + ')'; ctx.fillRect(0, 0, W, H); }
    if (f.flash > 0) { ctx.fillStyle = 'rgba(255,255,255,' + Math.min(1, f.flash) + ')'; ctx.fillRect(0, 0, W, H); }
  }
  if (S.state === 'scare') { drawHUD(); drawScare(); }
  else {
    drawHUD();
    const b = S.room.boss;
    if (S.state === 'boss' && b.phase === 'intro') {    // annuncio boss: solo occhi che si aprono nel buio
      const p = easeOut(b.pt / 0.4), o = Math.min(1, b.pt / 0.5);
      ctx.fillStyle = 'rgba(20,0,4,' + 0.78 * p + ')'; ctx.fillRect(0, SCENE_Y, W, SCENE_H);
      ctx.save(); ctx.shadowColor = '#fff'; ctx.shadowBlur = 50; ctx.translate(540, 820); ctx.scale(1, o);
      drawIcon('caccia', 0, 0, 6 + Math.sin(S.time * 9) * 0.2, '#fff'); ctx.restore();
      drawPips(b.total, 0, 1040, GOLD);
    }
    if (S.state === 'bossend') {
      const p = easeOut(S.t / 0.4);
      ctx.save(); ctx.shadowColor = GOLD; ctx.shadowBlur = 80;
      drawIcon('amuleto', 450, 820, 3.2 * p, GOLD); drawIcon('luce', 650, 820, 2.6 * p, GOLD); ctx.restore();
    }
    if (S.state === 'gameover') drawGameOver();
    if (S.state === 'title') drawTitle();
    drawBanner();
  }
}
