# Arena delle Idee — guida per continuare il progetto in un'altra sessione di Claude

Incolla o allega questo file nel progetto Claude che ha l'MCP di Roblox Studio. Contiene tutto quello
che serve per riprendere il lavoro: cos'è il gioco, dove sta il codice, come è fatto, cosa è finito,
cosa manca e le regole da rispettare.

---

## 1. Cos'è il progetto

**Arena delle Idee** è un gioco Roblox originale di combattimento a ondate. Il giocatore scrive una parola
(nella barra in basso o in chat) e la ottiene subito come oggetto, arma, alleato o potere:

- "casa" → strappi una casa dal terreno e la scagli
- "drago di fuoco" → un drago che combatte per te, con effetto fuoco
- "spada gigante d'oro", "tre bombe", "pioggia di squali", "esercito di robot"
- "ulti tsunami" → cambia la mossa ultimate (tasto Q)

Dietro c'è un **archivio enorme**: 4.939 voci, 31.342 parole riconosciute (italiano e inglese, plurali,
sinonimi, errori di battitura tollerati), 56 modificatori (di fuoco, gigante, d'oro, doppio...),
20 ultimate e 6 schemi (pioggia di X, esercito di X, re dei X...). Una parola sconosciuta dà comunque
una "idea misteriosa", mai niente.

Il gioco è ispirato alla meccanica di "scrivi una cosa e la ottieni", ma è **originale**: niente nomi,
grafica, personaggi o marchi di altri giochi o franchise.

## 2. Dove sta il codice

- Repository GitHub: **fr0ggg/tool**, branch **`claude/roblox-sword-animation-vfx-pjxfqm`**
- Cartella: **`roblox-arena-idee/`**
- File pronto da mettere in Studio: **`roblox-arena-idee/dist/ArenaIdee.rbxmx`** (~2,8 MB)
- Pagina web per vedere ogni oggetto in 3D senza Studio ("Laboratorio delle idee"):
  https://claude.ai/artifact/3eFbbeC72aqxVKBz7ekJCv (sorgente in `tools/web/laboratorio/`)

## 3. Installazione in Studio (2 minuti)

1. Luogo nuovo (Baseplate va bene).
2. Tasto destro su **ServerScriptService** → *Insert from File...* → `dist/ArenaIdee.rbxmx`.
   Deve finire dentro ServerScriptService (uno Script "ArenaIdee" con dentro Shared, Server, Client).
3. **Play**. Lo script fa tutto da solo: sposta `Shared` in `ReplicatedStorage.ArenaIdee`, crea i
   RemoteEvent, consegna lo script client a ogni giocatore, costruisce l'arena e avvia le ondate.

In alternativa con Rojo: `rojo serve` dentro `roblox-arena-idee/` (c'è `default.project.json`).
Per rigenerare il `.rbxmx` dopo una modifica ai sorgenti: `python3 build.py`.

**IMPORTANTE: il gioco non è mai stato provato in Roblox vero.** È stato provato solo in un simulatore
fatto apposta (vedi §8). Il primo lavoro con l'MCP è premere Play, guardare l'Output e correggere.

## 4. Comandi di gioco

| | Computer | Telefono |
|---|---|---|
| Creare un'idea | scrivi nella barra in basso (Invio o T), bottone CREA; anche la chat | barra in basso |
| Suggerimenti | bottone IDEE (12 parole a caso dall'archivio) | uguale |
| Usare l'oggetto | clic sinistro (tieni premuto = ripete) o F | bottone USA (mira automatica) |
| Scegliere lo slot | tasti 1-5 | tocca lo slot |
| Ultimate | Q quando il cerchio è pieno | bottone ULTI |
| Volo | Spazio sale, Ctrl scende | |

5 slot; l'ultimate si carica col tempo e facendo danni. Classifica: Uccisioni, Idee.

## 5. Struttura dei sorgenti (`src/ArenaIdee/`)

```
init.server.luau        installazione + avvio (Script in ServerScriptService)
Shared/                 va in ReplicatedStorage.ArenaIdee
  Config.luau           tutte le impostazioni (cooldown, slot, chat, arena, ondate...)
  Normalize.luau        pulizia del testo (accenti, plurali, numeri scritti in lettere)
  Parser.luau           testo → voce + modificatori + quantità + schema (ricerca esatta, poi fuzzy)
  Tipi.luau             i 17 comportamenti e i loro parametri base
  Colori.luau           nomi dei colori usati nell'archivio
  Archivio/
    init.luau           carica tutti i file e costruisce l'indice dei nomi
    Oggetti/00_..45_*.luau   le 4.939 voci, UNA PER RIGA, 37 categorie
    Modificatori.luau   i 56 modificatori (di fuoco, gigante, d'oro, velenoso...)
    Ultimate.luau       le 20 ultimate
  Modelli/              ricette dei modelli 3D fatte con parti base (nessun asset esterno)
    Kit.luau            mattoncini (blocchi, cilindri, sfere, cunei, giunti, fumo...)
    Elenco.luau         elenco ricette: famiglia, altezza, varianti, descrizione
    Armi, Oggetti1-3, Creature1-2, Grandi   ~850 tipi di modello
Server/
  Core.luau             stato del gioco: unità, squadre, danni, stati (stun, freeze...), zone, timer
  Ideas.luau            riceve le idee, gestisce slot, cooldown, leaderstats
  Stats.luau            statistiche finali di un oggetto (danno, ricarica, misura, colore) coi modificatori
  Models.luau           costruisce il modello: prima ServerStorage/ArenaIdeeModelli/<id>, sennò la ricetta
  Kinds/*.luau          i 17 comportamenti: melee shoot throw bomb beam strike aura buff shield
                        trap build summon mount move force transform uproot
  Projectiles.luau, Npc.luau (alleati e nemici), Waves.luau (ondate), Ultimates.luau, Arena.luau
Client/ArenaIdeeClient/ va in StarterPlayerScripts
  init.client.luau      input, mira, movimento (dash, volo, cavalcature), remote
  Ui.luau               barra idee, slot, ultimate, vita, ondata, notifiche, bottone IDEE
  Anim.luau             pose delle braccia per ogni tipo di oggetto, animazione delle creature
  Fx.luau               effetti visivi (48 tipi di evento: esplosioni, raggi, fulmini, scosse...)
```

Remote: Idea, Use, Select, Ulti, Aim, Steer, State, Notify, Fx, Motion.

## 6. Formato di una voce dell'archivio

Ogni voce è una riga Lua (dettagli completi in `docs/ARCHIVIO.md`):

```lua
{ id = "casa", n = "casa,casetta,abitazione|house,home", k = "uproot", m = "house", c = "rosso_mattone,bianco",
  d = 60, cd = 9, s = 1, fx = "knock", x = { ... }, desc = "Strappi una casa dal terreno e la scagli" },
```

- `n`: nomi italiani, poi `|`, poi nomi inglesi. Ogni id e ogni nome può esistere **una sola volta**
  in tutto l'archivio.
- `k`: uno dei 17 comportamenti. `x`: i suoi parametri (raggio, velocità, proiettile, durata...).
- `m`: ricetta del modello (`ricetta` o `ricetta:variante`, vedi `Shared/Modelli/Elenco.luau`).
- `c`: fino a 3 colori; `s`: moltiplicatore di grandezza; `d`: danno; `cd`: ricarica; `fx`: effetti.

## 7. Modelli della Toolbox (il lavoro da fare con l'MCP)

Ora ogni oggetto è un modello fatto col codice (low poly, stile a blocchi). Si possono sostituire con
modelli **low poly pubblici della Toolbox**:

- Il gioco usa `ServerStorage/ArenaIdeeModelli/<id>` (un `Model` col nome dell'id della voce) al posto
  della ricetta. Lo centra, lo appoggia a terra e lo scala da solo all'altezza giusta.
- Toglie da solo script (anche ModuleScript), suoni e Humanoid dai modelli presi da fuori, perché i
  modelli gratuiti possono contenere script pericolosi. Comunque controlla prima di salvare.
- Se il davanti del modello non guarda verso -Z, metti sul Model l'attributo numerico `Yaw` (gradi).
- La lista di cosa cercare è **`tools/studio/modelli-da-cercare.tsv`** (4.938 righe), già in ordine di
  priorità. Colonne: priorità, id, nome, categoria, comportamento, altezza in studs, testo da cercare
  ("house low poly", "dragon low poly"...).
- Procedura completa e codice d'esempio in **`docs/STUDIO_MCP.md`**.
- Se nessun risultato somiglia davvero alla voce, si salta: resta il modello fatto col codice.
  Il gioco funziona anche con zero modelli della Toolbox.

## 8. Strumenti di prova (Node, senza Roblox) in `tools/sim/`

Un interprete Lua scritto in JS più una finta API Roblox costruita dalle definizioni ufficiali.

- `node check-archivio.js [--file "<categoria>"] [--stats]` → controlla tutto l'archivio (doppioni,
  parametri, ricette esistenti). Deve finire con "OK: nessun errore."
- `node parse.js "drago di fuoco" "tre bombe"` → mostra cosa capisce il parser.
  `node parse.js --cases parser-cases.txt` → 99 casi di prova.
- `node play.js casa drago --server` → fa girare il vero codice del server (e del client senza
  `--server`) su quelle parole contro nemici finti e conta danni, effetti ed errori.
  `node play.js --all [--cat "<categoria>"] --seconds 1 --server` → prova tutte le voci.
- `node gallery.js --only house,dragon --png out/x.png` → disegna i modelli in un'immagine.
- `node tools/web/laboratorio/export.js` → rigenera i dati della pagina Laboratorio.
- `node tools/studio/lista.js` → rigenera la lista dei modelli da cercare.

Stato all'ultima prova: tutte le 4.939 voci girano nel simulatore senza errori, le 20 ultimate
funzionano, il client (interfaccia, notifiche, bottone IDEE) funziona nel simulatore.
Il simulatore non sostituisce Roblox: fisica, rete, rendering e tempi veri non ci sono.

## 9. Regole del progetto (da rispettare)

- **Luau compatibile con Lua 5.1**: niente `+=`, `continue`, annotazioni di tipo, stringhe con
  backtick, if-espressioni. Niente `task.wait` nel codice del gioco (si usano `G.after` e `G.step`).
- **Niente marchi, personaggi o nomi protetti** né nell'archivio né nei modelli: solo idee generiche.
- **Mai mostrare agli altri giocatori il testo scritto da un giocatore**: si mostra solo l'etichetta
  della voce trovata (per esempio "Drago di fuoco"), così non passano parolacce o messaggi.
- Modelli presi da fuori: sempre senza script.
- Dopo ogni modifica all'archivio: `check-archivio.js` deve dire OK, e prova le parole nuove con
  `parse.js` e `play.js`.

## 10. Cosa fare adesso, in ordine

1. Inserire `dist/ArenaIdee.rbxmx` in Studio e premere **Play**.
2. Leggere l'Output: correggere ogni errore `[ArenaIdee]` o di script (primo test in Roblox vero).
   Provare in gioco una decina di parole di comportamenti diversi: casa (uproot), spada (melee),
   pistola (shoot), bomba (bomb), drago (summon), macchina (mount), scudo (shield), ulti tsunami.
3. Controllare interfaccia su computer e su telefono (emulatore di Studio).
4. Sostituire i modelli con quelli low poly della Toolbox seguendo `docs/STUDIO_MCP.md`, a blocchi di
   ~25, provando in Play e salvando (Ctrl+S) ogni volta.
5. Solo dopo: bilanciamento (danni, ondate), suoni, altre categorie dell'archivio.

## 11. Lavoro rimasto a metà

- C'era una sesta ondata di categorie in preparazione (Animali di casa, Ospedale e medicina, Feste e
  compleanni, Piscina e sport d'acqua, Montagna e neve, Giungla e deserto): **non è stata scritta**,
  nessun file è stato creato.
- Modelli richiesti e non ancora fatti (oggi usano un modello sostitutivo): caldaia a vapore,
  ventola industriale, trituratore, robot a vapore, braccio meccanico gigante, erbe aromatiche,
  ortaggi a radice, annaffiatoio, siepe a forma di animale, formicaio, insetto stecco, cicala,
  pantaloni, basco, sombrero, anello, orecchino, rossetto, smalto, ago e rocchetto, rotolo di nastro,
  morsetto, secchio con strizzatore, spruzzino, calzino, bidone con ruote. Con la Toolbox molti di
  questi si risolvono direttamente con un modello pubblico.

## 12. Aggiornamento: il gioco ora è PvP, e ci sono le mosse firma

- **Il gioco è cambiato**: ora è un'arena PvP a turni con bot (lobby, 3-2-1, partita, podio).
  Lo stato aggiornato e l'ordine delle prove in Studio sono in `docs/HANDOFF.md`, che vale più delle
  sezioni 4 e 10 qui sopra. Il banco di prova è `node tools/sim/pvp.js` (`play.js` è ritirato).
- **Comportamenti unici per ogni voce**: `Server/Behaviors.luau` + `Shared/Comportamenti/` (4953 voci).
- **Firme**: `Server/Signatures.luau` contiene 50 firme semplici. Le **mosse firma** degli oggetti stella
  sono in `Server/Firme/<id>.luau`, fatte con gli attrezzi di `Server/Scena.luau` (zampe che camminano,
  coperchi che si aprono, fauci con `S.pose`, mobili che volano, fumetti, cutscene della telecamera).
  Quando esistono, prendono il posto della firma semplice. Il manuale è `docs/FIRME.md`, e la lista dei 300
  oggetti stella con l'idea di ognuno è in `tools/stelle/stelle.tsv` (spiegata in `docs/STELLE.md`).
- **Cutscene**: il client (`Client/ArenaIdeeClient/Fx.luau`, evento "cine") muove la telecamera al
  massimo per 2,2 s, solo per chi crea l'idea e al massimo una volta ogni 15 s. Si spengono con
  `Config.Cinematics = false`.
- **Contatore delle idee più scritte**: `Server/Conteggi.luau` salva nel DataStore `ArenaIdeeConteggi`
  quante volte viene creata ogni voce (solo giocatori veri). In chat, `/topidee 30` (in Studio o come
  proprietario del gioco) mostra le più scritte: così si scoprono i veri oggetti stella e si scrivono
  prima le loro mosse firma. In Studio serve "Enable Studio Access to API Services".
- **Da provare in Studio**: scrivi casa, drago, banana (cutscene, zampe di gallina, mobili che volano,
  soffio di fuoco con le fauci aperte, bucce e boomerang). Controlla in Output la riga
  `[ArenaIdee] pronto: ... N mosse firma`.
