// La Veglia — configurazione. Tutti i valori di bilanciamento stanno qui.
window.CONFIG = {
  W: 1080, H: 1920,
  wsUrl: 'ws://localhost:8787',
  wsRetryMs: 3000,

  // Soglie regali: valore totale in diamanti (diamonds * count) del singolo evento.
  gifts: {
    oilMin: 1,        // 1-9    olio: ricarica la lanterna
    flashMin: 10,     // 10-49  lampo: rivela il segno (o conferma che è umano)
    sabotageMin: 50,  // 50-199 sabotaggio casuale: folata / timer dimezzato / doppio colpo
    bossMin: 200      // 200+   chi dona diventa il BOSS mimic
  },

  lantern: {
    start: 70, decayPerSec: 1.3,
    perLike: 0.7, maxPerLikeEvent: 18,
    oil: 40, follow: 8, share: 8,
    correctBonus: 5, gust: 35
  },

  timer: { base: 8, perHour: 0.45, perNight: 0.5, min: 4, boss: 12, lineup: 3.6, doubleFactor: 0.6 },

  hours: 6, visitorsPerHour: 4, lives: 3,
  mimic: { base: 0.30, perHour: 0.04, perNight: 0.05, max: 0.62 },

  flashSec: 3.5, restartSec: 8, dawnSec: 7,
  bossHits: 3,
  queueMax: 40,
  storageKey: 'laVeglia.v2'
};
