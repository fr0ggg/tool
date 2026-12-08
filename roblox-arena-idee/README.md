# Arena delle Idee

Gioco di combattimento per Roblox (originale): **scrivi una parola e diventa la tua arma**.
"casa" = strappi una casa dal terreno e la lanci, "drago" = un drago combatte per te,
"spada di fuoco gigante", "tre bombe", "pioggia di cani", "ulti tsunami" (cambia l'ultimate)...
Si combatte contro ondate di nemici sempre più forti (oppure tra giocatori, se attivi il PvP).

- **2531 oggetti** in 19 categorie, **15.764 nomi** riconosciuti (italiano e inglese, plurali, errori di battitura)
- **56 modificatori** (di fuoco, gigante, d'oro, veloce, tre/doppio...) che si combinano con qualsiasi oggetto
- **17 comportamenti**: corpo a corpo, sparo, lancio, bomba, strappa-e-lancia, evocazione, cavalcatura,
  scudo, costruzione, trappola, potenziamento, raggio, aura, colpo dal cielo, movimento, trasformazione, forza
- **20 ultimate** e gli schemi "pioggia di ...", "esercito di ...", "muro di ..."
- **oltre 1000 modelli 3D** fatti dal codice (127 ricette con varianti: armi, animali, mostri, case, castelli, veicoli, cibo, pianeti...);
  puoi sostituirli con modelli tuoi della Toolbox
- parola sconosciuta = **idea misteriosa** (sempre la stessa per la stessa parola)

## Installazione (2 minuti)

1. Apri Roblox Studio con un luogo nuovo (Baseplate va benissimo).
2. Trascina `dist/ArenaIdee.rbxmx` nella finestra di Studio (oppure tasto destro su **ServerScriptService**
   → *Insert from File...*). Deve finire dentro **ServerScriptService**.
3. Premi **Play**. Fa tutto da solo: crea l'arena, i comandi, l'interfaccia e fa partire le ondate.

Con Rojo: `rojo serve` (c'è già `default.project.json`).
Per rigenerare il file dopo una modifica: `python3 build.py`.

## Come si gioca

| | Computer | Telefono / tablet |
|---|---|---|
| Creare un'idea | scrivi nella barra in basso (Invio o T per andarci) e **CREA**; va bene anche la chat | barra in basso |
| Usare l'oggetto | clic sinistro (tieni premuto per ripetere) o **F** | pulsante **USA** (la mira va da sola sul nemico davanti) |
| Scegliere lo slot | tasti **1-5** (di nuovo lo stesso = mani libere) | tocca lo slot |
| Ultimate | **Q** quando il cerchio è pieno | pulsante **ULTI** |
| Cambiare ultimate | scrivi `ulti tsunami`, `ulti drago`, `pioggia di squali`... | uguale |
| In volo | Spazio sale, Ctrl scende | |

Hai 5 slot: un'idea nuova prende il primo libero (o sostituisce la più vecchia). L'ultimate si carica
col tempo e facendo danni.

## Impostazioni

Tutto in `src/ArenaIdee/Shared/Config.luau` (o nello Script `ArenaIdee > Shared > Config` dentro Studio):
vita del giocatore, PvP, attesa tra un'idea e l'altra, numero di slot, ondate (quanti nemici, ogni quante
ondate un boss), dimensione dell'arena, limiti (evocazioni, costruzioni, trappole), numeri dei danni,
effetti meno lampeggianti.

## Usare modelli della Toolbox

Crea in **ServerStorage** una cartella `ArenaIdeeModelli` e mettici dei Model chiamati come l'**id** di una
voce dell'archivio (per esempio `casa`, `drago`, `spada`): verranno usati al posto di quelli fatti dal codice.
Gli script dentro i modelli vengono tolti, il modello viene ridimensionato e appoggiato a terra da solo.
Gli id sono nei file di `src/ArenaIdee/Shared/Archivio/Oggetti/`.

## Com'è fatto

```
src/ArenaIdee/
  init.server.luau        installazione e avvio
  Shared/                 (va in ReplicatedStorage)
    Config.luau           impostazioni
    Normalize, Parser     dal testo all'idea (plurali, errori, modificatori, schemi)
    Archivio/             oggetti (un file per categoria), modificatori, ultimate
    Tipi.luau             i 17 comportamenti e i loro parametri
    Modelli/              Kit (mattoncini 3D) + ricette dei modelli
  Server/
    Core                  unità, danni, effetti di stato, zone, spinte
    Stats, Models         numeri dell'oggetto e costruzione del modello
    Projectiles, Npc      proiettili; alleati e nemici
    Ideas                 slot, uso, ultimate, stato da mandare al giocatore
    Kinds/                un modulo per comportamento
    Ultimates, Waves, Arena
  Client/ArenaIdeeClient  interfaccia, comandi, animazioni, effetti
```

Come aggiungere oggetti: `docs/ARCHIVIO.md`. Come fare modelli: `docs/MODELLI.md`.

## Strumenti di prova (Node.js, senza Roblox)

In `tools/sim` c'è un Roblox simulato (Lua + API finta costruita dalle definizioni ufficiali; serve
`tools/sim/globalTypes.d.luau` dal progetto luau-lsp):

- `node play.js` avvia il gioco intero, fa entrare un giocatore che scrive idee e le usa contro i nemici;
  `--all` prova tutte le 2531 voci, `--ults` tutte le ultimate
- `node parse.js "drago di fuoco"` mostra cosa capisce il parser; `--cases parser-cases.txt` i casi di prova
- `node check-archivio.js --stats` controlla l'archivio (doppioni, campi, modelli)
- `node gallery.js --only drago,casa --png out/x.png` disegna i modelli

**Importante:** finora il gioco è stato provato solo in questo simulatore (tutte le voci e le ultimate
girano senza errori), non ancora dentro Roblox Studio vero: fisica, rete e grafica reali potrebbero
richiedere ritocchi.
