# Arena delle Idee — come si scrivono i modelli

Ogni oggetto del gioco è costruito **da codice** con dei blocchi Roblox (Part, sfere, cilindri, cunei):
niente mesh né immagini da caricare. Un modello è una **ricetta**: una funzione Luau che disegna con il
*kit* (`src/ArenaIdee/Shared/Modelli/Kit.luau`, leggi il commento in cima per tutti i metodi).

Chi vuole può anche usare modelli presi dalla Toolbox di Roblox Studio: basta metterli in
`ServerStorage/ArenaIdeeModelli` con il nome dell'`id` della voce (es. `casa`) e il gioco userà quelli.

## Dove stanno

- `Shared/Modelli/Elenco.luau` — elenco delle ricette: famiglia, altezza indicativa, varianti, descrizione.
- `Shared/Modelli/<Modulo>.luau` — le ricette vere (`Armi`, `Oggetti1`, `Oggetti2`, `Oggetti3`, `Grandi`, `Creature1`, `Creature2`).
  Ogni modulo ritorna una tabella `{ nome_ricetta = function(k, p) ... end }`.

## Convenzioni (uguali per tutte le ricette)

- Il **Root** è nell'origine: è il punto dove la mano impugna (armi e cose tenute in mano) oppure
  il centro della base (tutto il resto: l'oggetto sta "in piedi" sopra y = 0).
- **+Y è su** (per le armi: verso la punta), **-Z è il davanti** (il muso di un animale, il davanti
  di un'auto, il filo della lama).
- Grandezza **naturale** (un personaggio Roblox è alto ~5 studs): segui l'altezza indicativa
  dell'elenco. La scala la applica il kit.
- Colori: `1` = principale, `2` = secondario, `3` = dettagli/accento. Per cose che hanno sempre lo
  stesso colore (occhi, vetro, gomme delle ruote) usa un nome fisso: `"nero"`, `"bianco"`, `"vetro"`, `"gomma"`.
- Pochi pezzi: **armi e oggetti 4–30, creature 10–40, edifici e veicoli 15–60** (al massimo 80).
  Ogni pezzo costa a Roblox: niente dettagli invisibili.
- **Ogni variante deve essere riconoscibile** da sola, a colpo d'occhio: forma diversa, non solo colori.
  La variante arriva in `p.v` (stringa, `""` = la prima/di base). Una variante sconosciuta = quella di base.
- Punti speciali con `k:mark`: `Tip` (punta di un'arma), `Muzzle` (da dove escono i proiettili),
  `Seat` (dove si siede chi cavalca), `Head` (testa di una creatura).
- Creature: le zampe/braccia/ali/coda che si devono muovere vanno create con `k:joint("LegFL", pos)`
  (il motore le anima): `LegFL LegFR LegBL LegBR` (quadrupedi), `LegL LegR ArmL ArmR` (bipedi),
  `WingL WingR`, `Tail`, `Head`, `Jaw`. Il punto del joint è l'attacco (spalla, anca): i pezzi dentro
  il joint pendono verso -Y.

## Il cuneo (wedge)

Il cuneo ha la base in basso (-Y), la parete verticale verso +Z e la pendenza che sale da -Z a +Z.
Per una punta simmetrica (spada) servono due cunei girati sull'asse Y di +90 e -90 gradi, con le pareti
che si toccano al centro (guarda `R.sword` in `Armi.luau`).

## Controllare a occhio

```bash
cd tools/sim
node gallery.js --only quad --png out/quad.png       # tutte le varianti di una ricetta in un'immagine
node gallery.js --family Creature --png out/c.png     # una famiglia intera
node gallery.js                                       # out/galleria.html con tutto
```

Apri il PNG e guardalo davvero: proporzioni, pezzi staccati o compenetrati male, orientamento (il
davanti verso -Z: nella galleria la camera guarda da davanti-destra), variante riconoscibile.
La galleria segnala anche errori, pezzi troppi e altezze lontane da quelle dell'elenco.

## Regole del codice

Luau "semplice", perché gira anche nel simulatore: niente `+=`, `continue`, annotazioni di tipo,
stringhe con backtick, `if` usati come espressione. Solo i metodi del kit: niente `Instance.new` a mano.
