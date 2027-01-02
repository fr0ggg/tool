// La Veglia — copione degli scenari unici e degli eventi rari: solo dati e suoni. La messa in scena 3D è in js/scenari.js.
// Regola di ogni scenario, leggibile a colpo d'occhio: una cosa giusta (apri) o una cosa sbagliata (sbarra). Stessi due tasti.
(function () {
  'use strict';
  const r = (a, b) => a + Math.random() * (b - a);
  // cut = quando la scena cambia (al buio); arrive = prima di bussare; lead = attesa prima dello scatto del mostro; extra = secondi in più per guardare
  // mon = mostri adatti (se la libreria ha meta.scena = id, quelli vengono prima); beds = tappeti sonori [nome, volume, velocità]
  // leave: 'hall' = chi è accolto entra dalla porta normale; 'dark' = la scena si chiude al buio
  const SCN = {
    // manca la luce: in ginocchio davanti alla buca delle lettere. Scarpe... o mani al posto dei piedi
    fessura: { cut: 1.0, arrive: 3.3, lead: 1.0, extra: 2, mon: ['piegato', 'strascico', 'lenzuolo', 'tre', 'compasso', 'sedia'], beds: [['wind', 0.35, 0.8], ['breath', 0.35, 0.8]],
      start(p) { p('flicker'); p('powerDown', { delay: 0.35 }); p('cloth', { delay: 1.1, vol: 0.5 }); p('doorCreak', { delay: 1.9, rate: 1.6, vol: 0.6 }); }, knock(p, h) { p(h ? 'knockHard' : 'knock', { dist: 0.6, rate: 0.9 }); } },
    // qualcuno bussa da dentro l'armadio
    armadio: { cut: 0.9, arrive: 3.2, lead: 0.9, extra: 1.5, mon: ['valigia', 'portatesta', 'senzavolto', 'bocca', 'cappotto'], beds: [['clock', 0.5, 0.75]],
      start(p) { p('stepWood', { delay: 0.2, pan: 0.6, vol: 0.6 }); p('stepWood', { delay: 0.6, pan: 0.2, vol: 0.6 }); p('doorCreak', { delay: 1.8, rate: 0.8, vol: 0.5 }); }, knock(p, h) { for (let i = 0; i < 3; i++) p(h ? 'knockHard' : 'knock', { delay: i * 0.24, rate: 0.78, pan: 0 }); } },
    // due persone: una coppia che si tiene stretta, oppure la stessa persona due volte
    coppia: { cut: 0.9, arrive: 2.6, lead: 0.7, extra: 1.5, mon: ['doppio', 'tre', 'sfasato'], beds: [['buzz', 0.25, 0.9]],
      start(p) { p('switch', { dist: 2 }); p('switch', { dist: 2, delay: 1.3, rate: 1.1 }); }, knock(p, h) { p(h ? 'knockHard' : 'knock', { pan: -0.3 }); p(h ? 'knockHard' : 'knock', { pan: 0.3, delay: 0.02 }); p('knock', { pan: -0.3, delay: 0.25 }); p('knock', { pan: 0.3, delay: 0.27 }); } },
    // qualcuno che hai già fatto entrare bussa di nuovo da fuori: quale dei due è vero?
    ritorno: { cut: 0.9, arrive: 3.4, lead: 0.9, extra: 3, mon: null, beds: [['breath', 0.4, 0.9]], need: 1, twoSided: true,
      start(p) { p('flicker', { vol: 0.7 }); for (let i = 0; i < 4; i++) p('stepWood', { delay: 1.1 + i * 0.5, pan: -0.9 + i * 0.1, vol: 0.55 }); }, knock(p, h) { for (let i = 0; i < 3; i++) p(h ? 'knockHard' : 'knock', { delay: i * 0.2 }); } },
    // lo spioncino: la lente deforma tutto, e dietro chi bussa c'è spazio per qualcos'altro
    spioncino: { cut: 0.9, arrive: 2.9, lead: 1.0, extra: 2, mon: ['soffitto', 'parete', 'stirato'], beds: [['breath', 0.55, 0.7], ['buzz', 0.2, 0.7]],
      start(p) { p('stepWood', { delay: 0.1, vol: 0.5 }); p('stepWood', { delay: 0.5, vol: 0.5 }); p('metal', { delay: 1.0, vol: 0.35, rate: 1.5 }); }, knock(p, h) { p(h ? 'knockHard' : 'knock', { dist: 0.5 }); p('knock', { dist: 0.5, delay: 0.24 }); } },
    // le scale sono allagate: chi sta a galla, chi sta sotto e guarda in su
    acqua: { cut: 1.0, arrive: 3.3, lead: 0.9, extra: 1.5, mon: ['strascico', 'lenzuolo', 'stirato', 'groviglio'], beds: [['wind', 0.3, 0.45], ['drip', 0.5, 0.8]],
      start(p) { p('pipe', { vol: 0.8 }); for (let i = 0; i < 6; i++) p('drip', { delay: 0.5 + i * 0.37, pan: r(-0.6, 0.6) }); p('boom', { delay: 1, rate: 0.6, vol: 0.35 }); }, knock(p, h) { p('glassHand', { rate: 0.7 }); p('glassHand', { rate: 0.66, delay: 0.5 }); } },
    // fuori non c'è più il pianerottolo: un campo, di notte. Chi ha una lanterna cammina; chi non ce l'ha è ogni volta più vicino
    campo: { cut: 1.0, arrive: 3.6, lead: 0.6, extra: 2.5, mon: ['lungo', 'tremito', 'bocca', 'compasso'], beds: [['wind', 0.8, 0.85]],
      start(p) { p('wind', { delay: 0.6, vol: 0.8 }); p('thunder', { delay: 2.2, vol: 0.35, rate: 0.7 }); }, knock(p) { p('wind', { vol: 0.5, rate: 1.3 }); } },
    // oltre la porta c'è di nuovo il tuo ingresso, con te dentro
    copia: { cut: 1.0, arrive: 3.2, lead: 0.5, extra: 2, mon: ['senzavolto', 'rovescio', 'torto', 'sedia'], beds: [['clock', 0.7, 0.6], ['breath', 0.25, 0.9]],
      start(p) { p('lock', { delay: 0.5 }); p('doorCreak', { delay: 0.8, rate: 0.7 }); p('reverse', { delay: 0.3, vol: 0.4, rate: 0.7 }); }, knock(p) { p('knock', { dist: 2.5, rate: 0.9 }); p('knock', { dist: 2.5, rate: 0.9, delay: 0.25 }); p('knock', { dist: 6, rate: 0.85, delay: 0.5, vol: 0.6 }); } },
    // una luce fortissima dietro il vetro: si vede solo l'ombra, e l'ombra ogni tanto non è la sua
    controluce: { cut: 0.9, arrive: 2.8, lead: 0.7, extra: 2.5, mon: ['cucito', 'mani', 'tre', 'strascico', 'colonna', 'groviglio'], beds: [['buzz', 0.6, 0.55]],
      start(p) { p('powerDown', {}); p('powerUp', { delay: 1.0, rate: 0.7 }); }, knock(p, h) { p(h ? 'knockHard' : 'knock', {}); p('knock', { delay: 0.22 }); } },
    // non la porta: il balcone, al quinto piano
    finestra: { cut: 0.9, arrive: 3.2, lead: 0.8, extra: 1.5, mon: ['soffitto', 'rovescio', 'strascico', 'colonna'], beds: [['wind', 0.7, 1.1]],
      start(p) { p('stepWood', { delay: 0.2, pan: -0.5, vol: 0.6 }); p('cloth', { delay: 1, vol: 0.5 }); p('thunder', { delay: 1.3, vol: 0.4 }); }, knock(p, h) { for (let i = 0; i < 3; i++) p('glassTap', { delay: i * 0.2, rate: h ? 0.8 : 1, vol: h ? 1.3 : 1 }); } }
  };

  // Eventi rari. tier: c = ogni ~15 visitatori, r = ~40, u = ~150 (ultra: solo la creatura rara della libreria, meta.rara)
  // fx(g, pressed) a fine evento: g = { candle(n), light(n), slow() , hurry() }; key = si può reagire con uno dei due tasti
  const RARE = {
    biglia: { tier: 'c', dur: 6.2, go(p) { for (let i = 0; i < 6; i++) p('glassTap', { delay: 0.35 + i * i * 0.05, vol: 0.5 - i * 0.05, rate: 1.9 }); for (let i = 0; i < 5; i++) p('glassTap', { delay: 4.1 + i * 0.28, vol: 0.28, rate: 1.9 }); } },
    sedia: { tier: 'c', dur: 7.0, go(p) { p('drag', { delay: 0.5, pan: -0.8, rate: 1.1 }); p('drag', { delay: 1.9, pan: -0.5 }); p('drag', { delay: 3.3, pan: -0.1, rate: 0.95 }); p('crack', { delay: 5.2, vol: 0.4, rate: 0.6 }); } },
    falena: { tier: 'c', dur: 7.5, go(p) { for (let i = 0; i < 7; i++) p('cloth', { delay: 0.2 + i * 0.45, vol: 0.35, rate: 2.2, pan: Math.sin(i * 2) * 0.7 }); p('glassTap', { delay: 3.7, vol: 0.5, rate: 0.8 }); } },
    candela: { tier: 'c', dur: 6.0, go(p) { p('doorCreak', { delay: 0.3, rate: 1.6, vol: 0.5 }); p('cloth', { delay: 0.9, vol: 0.4 }); p('matchLight', { delay: 4.3 }); }, fx(g) { g.candle(1); g.light(12); } },
    corteo: { tier: 'r', dur: 9.0, cut: 1, go(p) { for (let i = 0; i < 15; i++) p('stepStone', { delay: 0.3 + i * 0.5, dist: 1.6, vol: 0.55, rate: 0.85, pan: 0.5 - i * 0.05 }); p('boom', { delay: 0.2, vol: 0.3, rate: 0.5 }); p('whisper', { delay: 7.0, vol: 0.6 }); } },
    pioggia: { tier: 'r', dur: 8.0, go(p) { for (let i = 0; i < 9; i++) p('drip', { delay: 0.2 + i * 0.3, rate: 0.5, pan: r(-0.8, 0.8), vol: 0.5 }); p('reverse', { delay: 0.2, vol: 0.5, rate: 0.6 }); for (let i = 0; i < 12; i++) p('drip', { delay: 6.5 + i * 0.05, rate: r(0.8, 1.3), pan: r(-0.9, 0.9) }); } },
    lontano: { tier: 'r', dur: 7.5, go(p) { p('reverse', { vol: 0.6, rate: 0.5 }); for (let i = 0; i < 7; i++) p('heart', { delay: 0.8 + i * 0.75, vol: 0.5 + i * 0.07 }); p('doorSlam', { delay: 6.7, vol: 0.6 }); } },
    occhio: { tier: 'r', dur: 7.5, cut: 1, go(p) { p('boom', { delay: 0.3, vol: 0.45, rate: 0.55 }); p('breathClose', { delay: 1.6, rate: 0.5, vol: 0.7 }); p('breathClose', { delay: 4.4, rate: 0.5, vol: 0.9 }); }, fx(g) { g.light(-14); } },
    portina: { tier: 'r', dur: 8.0, go(p) { p('lock', { delay: 0.6, rate: 1.9, vol: 0.5, pan: 0.5 }); p('doorCreak', { delay: 1.0, rate: 2.1, vol: 0.45, pan: 0.5 }); for (let i = 0; i < 6; i++) p('stepWood', { delay: 2.2 + i * 0.22, rate: 2.2, vol: 0.3, pan: 0.5 }); p('doorClose', { delay: 7.0, rate: 2.0, vol: 0.4, pan: 0.5 }); }, fx(g) { g.light(30); } },
    braccio: { tier: 'r', dur: 7.0, key: true, go(p) { p('crack', { delay: 0.5, rate: 0.6 }); p('crack', { delay: 1.5, rate: 0.7 }); p('crack', { delay: 2.6, rate: 0.65 }); p('crack', { delay: 3.7, rate: 0.6 }); p('breath', { delay: 1.0, vol: 0.6 }); }, fx(g, pressed) { if (!pressed) g.candle(-1); else g.light(10); } },
    lanterna: { tier: 'r', dur: 7.5, go(p) { p('candleOut', { vol: 0.8 }); for (let i = 0; i < 5; i++) p('stepWood', { delay: 1.1 + i * 0.55, dist: 3 - i * 0.5, vol: 0.5, rate: 0.85 }); p('matchLight', { delay: 2.0, vol: 0.8 }); p('metal', { delay: 5.7, vol: 0.4 }); }, fx(g) { g.light(100); } },
    alba: { tier: 'r', dur: 9.5, go(p) { p('dawn', { delay: 0.4, vol: 0.8 }); p('reverse', { delay: 7.2, vol: 0.9, rate: 0.7 }); p('powerDown', { delay: 8.3 }); }, fx(g) { g.candle(1); g.light(40); } },
    rara: { tier: 'u', dur: 10, go(p) { p('powerDown', {}); p('boom', { delay: 1.3, rate: 0.5, vol: 0.5 }); p('riser', { delay: 2.5, vol: 0.35, rate: 0.6 }); p('breathClose', { delay: 5.2, rate: 0.6, vol: 0.9 }); }, fx(g) { g.candle(3); g.light(100); } }
  };
  const RATE = { c: 1 / 15, r: 1 / 40, u: 1 / 150 };

  // il meno visto per primo: niente si ripete finché non sono usciti tutti gli altri
  function least(ids, seen, avoid) {
    const c = ids.filter((k) => k !== avoid), q = c.length ? c : ids; if (!q.length) return null;
    const lo = Math.min(...q.map((k) => seen[k] || 0)), p = q.filter((k) => (seen[k] || 0) === lo); return p[Math.floor(Math.random() * p.length)];
  }
  window.VEventi = { SCN, RARE, RATE, least };
})();
