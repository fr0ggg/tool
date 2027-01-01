'use strict';
// CORRIDOIO 404 - configurazione. Tutti i valori sono modificabili senza toccare il resto del codice.
const CONFIG = {
  ws: 'ws://localhost:8787',          // bridge degli eventi LIVE (override con ?ws=URL, ?ws=off per disattivare)
  wsRetryMs: 3000,
  lives: 3,
  timer: {
    start: 10,            // secondi alla stanza 1
    min: 4,               // minimo
    perRoom: 0.15,        // secondi tolti per ogni stanza
    cacciaMul: 0.5,       // durante LA CACCIA
    sabotageMul: 0.5,     // sabotaggio "tempo dimezzato"
    zeroLightSpeed: 1.6   // a luce zero il timer corre piu' veloce
  },
  light: {
    start: 0.8,
    decayPerSec: 1 / 50,  // la luce si consuma in ~50s
    perLike: 0.012,       // luce per ogni like
    follow: 0.10,
    share: 0.15,
    cheapGift: 0.6,
    found: 0.35           // fiammella trovata dietro una porta
  },
  // Fasce regalo, calcolate su diamanti * quantita'
  gifts: {
    cheapMax: 9,          // 1-9    -> ricarica luce
    lowMax: 49,           // 10-49  -> amuleto oppure la porta sicura si illumina
    midMax: 199           // 50-199 -> sabotaggio casuale ; 200+ -> LA CACCIA
  },
  caccia: { rooms: 5 },
  amulet: { max: 2, dropChance: 0.08 },   // amuleti: automatici, assorbono un incontro
  lightDropChance: 0.15,
  revealSecs: 3,          // durata del bagliore sulla porta sicura
  boss: { every: 10, likeTime: 0.04 },   // secondi aggiunti per ogni like durante un boss
  themeEvery: 10,
  restartDelay: 8,        // secondi di game over prima del riavvio automatico
  animeMax: 8             // avatar degli spettatori mostrati
};
