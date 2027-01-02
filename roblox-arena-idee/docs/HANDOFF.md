# HANDOFF — Arena delle Idee (PvP)

Ultimo aggiornamento: 2026-12-08. Branch: `claude/roblox-sword-animation-vfx-pjxfqm`.
Design: `DESIGN_PVP.md` · Stato traguardi: `ROADMAP.md`.

**Niente di questo è stato provato in Studio.** Tutto è verificato solo nel simulatore (`tools/sim`).

## Cosa c'è (fatto nel simulatore)
- **Arena nuova** a y=40 (isola, palco centrale, 4 alture con rampe, 8 piattaforme di partenza), lobby
  sospesa a y=260 con podio. Baseplate e altre SpawnLocation nascoste. Nessuna faccia complanare
  sovrapposta (`node tools/sim/pvp.js --map` → OK). Ondate di nemici tolte (`Server/Waves.luau` eliminato).
- **Turni** (`Server/Round.luau`): lobby 20 s → 3-2-1 → partita 150 s (ultimi 30 s punti doppi) →
  risultati 8 s. KO 100, assist 40, caduta nel vuoto con credito 6 s, respawn 3 s + protezione,
  Penna d'oro all'ultimo ogni 40 s (la prossima idea diventa "pioggia di X").
- **PvP** (`Server/Ideas.luau`): vita 150, pugno (3° colpo doppio + spinta), scatto (client),
  Ispirazione (costo da `Shared/Costo.luau`, anteprima sul bottone CREATE), max 3 idee attive.
  Ciò che scrivi **appare davanti a te** dopo un cerchio runico (0,5 s) e agisce: creature (portale),
  armi (girano e volano in mano, 15 s), poteri (sfera sulla testa), oggetti (cubo), cose grandi
  (cadono dal cielo). Contorno del colore del proprietario. Agli altri arriva solo l'etichetta.
- **Bot** (`Server/Bots.luau`): riempiono fino a 4 combattenti, scrivono idee, tirano pugni.
- **Interfaccia in inglese** (`Client/ArenaIdeeClient/Ui.luau`): timer, classifica, kill feed,
  annunci, chip idee/arma, vita, Ispirazione, suggerimenti, FINISH/DASH/PUNCH su telefono,
  risultati, segnalini sui nemici.
- **Feel** (`Juice.luau`, `Fx2.luau`): shake, impact frame (2 fotogrammi, spento con
  `Config.ReducedFlashing`), FOV kick, vignetta vita bassa, entrate spettacolari, suoni 3D da
  `Shared/Suoni.luau`.
- Test: `node tools/sim/pvp.js` (1 giocatore + 3 bot, turno intero, ~38 KO, 0 errori, prova anche
  l'interfaccia: scrittura → costo → Invio); `--players 2 --rounds 2` 0 errori; `--all` tutte le
  4939 voci appaiono e agiscono, 0 errori.

- **Unicità** (traguardo 5): `Server/ModVisual.luau` (fuoco, ghiaccio, oro, veleno... visibili su
  qualsiasi modello, anche quelli della Toolbox: tinta del contorno, Fire/Smoke/Sparkles,
  particelle, luce, materiale), `Shared/Elementi.luau` (acqua > fuoco > ghiaccio > elettrico,
  ×1,5 e "SUPER!"), `Server/Signatures.luau` (30 firme, lista in `DESIGN_PVP.md`).
  Test: `node tools/sim/pvp.js --all --sigs --per 6` (tutte e 30 senza errori; mostra i danni di
  ognuna), `--elem` (×1,5 verificato).

- **Animazione procedurale** (traguardo 9, `Server/Npc.luau`: `Npc.styleFor`, `Npc.offset`):
  ogni modello, anche statico della Toolbox, si muove secondo la ricetta (cammina, saltella, vola,
  serpeggia, nuota, veicoli che vibrano, cose che fluttuano, macchine che sobbalzano quando sparano),
  entra "a molla" da terra e sussulta quando viene colpito. Attributo `AnimStyle` sul modello.
- **Finisher** (traguardo 7, `Server/Finisher.luau`): E con la barra piena su un nemico sotto il 35%
  entro 40 studs → scena di Eclipse Blade (la mossa in `ps.move`, default "Eclipse"), uccide sempre,
  una volta per turno; nei risultati il primo la esegue sul secondo senza danno. Eclipse Blade è
  dentro lo stesso `dist/ArenaIdee.rbxmx` (`ArenaIdee/Pacchetti/EclipseBlade`) e in Arena spegne i
  suoi tasti e la sua barra. Senza Eclipse Blade c'è una versione semplice. Test: `pvp.js --finisher`.

- **Parole leggendarie** (traguardo 10): `Shared/Leggende.luau` (dati) e `Server/Legends.luau`
  (abilità). "god" → Divine Blade (pilastri di luce, il terzo è JUDGMENT), "ban hammer" (BANNED!,
  vola in cielo), "sun" (sole tascabile e supernova), "time" (ferma il tempo), "king" (3 cavalieri),
  "omega" (raggio enorme), "chaos" (ogni clic diverso), "everything" (3 idee a caso), "nothing"
  (invisibile e veloce). Costo 75, una a testa per turno, colonna di luce + impact frame.
- `Shared/Modelli/Grandi.luau` diviso in Grandi + Grandi2 (ora tutti i moduli sono sotto 180 k).

## Da provare in Studio (in quest'ordine)
1. Installa `dist/ArenaIdee.rbxmx` (vedi `../GUIDA_TRASFERIMENTO.md` / `STUDIO_MCP.md`), Play.
2. Si parte in lobby sospesa; dopo 8 s 3-2-1 e teletrasporto sull'isola. Controlla: niente
   sfarfallio del pavimento, rampe dritte, podio appoggiato.
3. Scrivi "fire dragon", "vending machine", "ice sword", "rain of sharks": deve apparire davanti,
   con entrata e contorno colorato; la spada deve volare in mano. Il drago di fuoco deve avere
   fiamme vere addosso; il distributore deve sparare lattine; "golden frog" luccica.
   Prova anche alcune firme: dog, robot, ninja, cannon, banana, magnet.
   E le leggende: "god", "ban hammer", "sun", "time" (servono 75 di ispirazione).
4. Pugni e scatto (clic/F, Q) contro i bot; KO → kill feed, +100, impact frame al 3° pugno.
5. Fine turno: pannello risultati, podio in lobby.
6. **Suoni**: gli id in `Shared/Suoni.luau` vengono da ricerche web, **non verificati**. Se uno
   non suona o è sbagliato, cambia solo il numero in quella tabella.
7. Telefono (emulatore di Studio): pulsanti a destra, chip suggerimenti, tastiera.
8. Finisher: fai 2 KO, porta un bot sotto il 35%, premi E: deve partire la scena di Eclipse Blade
   (camera, impact frame) e il bot deve morire alla fine. Controlla che il tasto E/Q/R di Eclipse
   Blade e la sua barra in basso NON compaiano (in Arena li comanda il gioco). Controlla che in
   `ServerScriptService` lo Script `EclipseBlade` giri (messaggio "[EclipseBlade] pronto").

## Rischi noti
- I bot provano `CreateHumanoidModelFromDescriptionAsync`, poi la versione vecchia, poi un rig semplice.
- `tools/sim/play.js` è ritirato (stampa un avviso); il vecchio banco è in `old-play.js`. Usare `pvp.js`.
- Gli NPC sopra il vuoto usano il pavimento di riserva (non cadono).

## Archivio meme (traguardo 11)
`Shared/Archivio/Oggetti/46_Meme.luau`: 14 voci con nomi generici nostri (slenderman → Faceless
Stalker, skibidi → Dancing Toilet, siren head → Loudspeaker Giant, herobrine → Hollow Eyed Miner,
backrooms → Yellow Rooms, brainrot, 6 7, sigma, mewing, ohio, fanum tax, tung tung, mothman, obby).
"loch ness" aggiunto come sinonimo del mostro già esistente (etichetta ora "Lake Monster").
Folklore (yeti, kraken, lupo mannaro...) era già in archivio. Provato in sim (0 errori), non provato in Studio.

## Progressi (traguardo 7, resto)
`Server/Progress.luau`: monete (fine turno + Diario), Diario (prima volta di ogni voce: +`Config.CoinsPerDiscovery`,
lista solo propria, solo etichette), negozio delle 11 mosse di Eclipse Blade (Eclipse gratis, altre 150-500),
`ps.move` usata dal finisher. Remote `Shop`: ("buy", id) / ("equip", id) / ("diary").
Salvataggio: DataStore `ArenaIdee_v1` (chiave `p_<UserId>`), all'uscita, ogni 120 s e in BindToClose; se la
lettura fallisce non sovrascrive. Senza DataStore (Studio senza API, sim, bot) resta in una tabella di sessione.
UI: in alto a sinistra monete + SHOP + DIARY con pannelli. Test: `node tools/sim/pvp.js --shop`.
Non provato in Studio (in Studio serve "Enable Studio Access to API Services" per il DataStore).

## Firme v2
20 firme in più (50 in tutto), vedi DESIGN_PVP "Firme v2". Nuovi agganci in `Core.luau`: `u.parryUntil`
(parata) e `u.sleepBonus` (danni extra a chi dorme). Test: `pvp.js --all --sigs [--per 10] [--only id,...]`;
`Signatures.fired` conta le firme che non fanno danni. Non provato in Studio.

## Combo
`Shared/Combos.luau` (44 combo, formato in testa al file) + `Server/Combos.luau` (etichette, scene, controllo
all'entrata e ogni secondo). Agganci in `Ideas.spawn` (rec.pos, `Combos.later`), `giveWeapon` (arma e arma
appena lasciata), `power` (potere usato da poco). Client: `Fx2` "combo". Test: `pvp.js --combos`
(35/44 scattano nel sim; le altre sono creature che si allontanano subito o la leggenda, che il test non crea).
Non provato in Studio.
**Combo Plus** (sessione comportamenti): `Shared/CombosPlus.luau` (+265 combo, 309 in tutto, di cui 100 `x_`; `first = true` = coppia
precisa, va prima delle generiche) e `Server/CombosPlus.luau` (11 scene nuove: freeze, status, rain, fireworks,
beam, quake, clone, stampede, shield, party, tornado). Etichetta in più `g:<tag>` = etichette del comportamento
unico della voce (es. `g:music`, `g:pirate`, `g:frog`). `pvp.js --combos`: 220/309 scattano, 0 errori (le altre
come sopra: creature che si allontanano, armi, coppie già prese da una combo prima nella lista).
Ogni combo (Plus e le 44 originali, queste con righe `patch = true`) ha `v` = eventi di scena che partono con la combo
(fumetti, conti alla rovescia, scosse, arcobaleni...), emessi dal wrapper di `C.run` in `Server/CombosPlus.luau`.

## Comportamenti unici (una voce per ogni id)
- `Server/Behaviors.luau`: motore di azioni componibili. Movimenti procedurali (circa 40: hop, bounce, slither,
  flap, hover, gallop, waddle, spin, boil...) applicati con `Npc.offset` sul modello vero (mai ricostruito);
  circa 40 azioni (proj, lob, leap, dash, beam, breath, geyser, vortex, chain, summon, spew, meteor, rain,
  zone, mine, heal, shield, buff, hex, blink, drain...), passive (trail, aura, dodge, tough, fast, death).
  Creature: abilità a ciclo (`u.special`); armi: ogni `w` colpi; poteri: tutte le azioni; oggetti/strutture:
  emettitore nel punto dove sono apparsi. Le 50 firme fatte a mano restano e prendono solo movimento e passive.
- Dati: `Shared/Comportamenti/*.luau` (22 file per tema, divisi in 1/2 se superano ~140k caratteri; Behaviors legge tutta la cartella), 4953 voci, GENERATI da
  `python3 tools/comportamenti/genera.py` (`--check` per validare, `--report id,id` per vedere le voci).
  Fonti: `tools/comportamenti/concetti.txt` (circa 900 concetti tematici, DSL
  `parole ; movimento ; azioni ; TITOLO ; etichette ; suono@intonazione ; passive`) + regole per tipo +
  `mano*.txt` (letti in ordine di nome, l'ultimo vince): `mano_1..4` (1692 righe), `mano_c1..c8` (3258 voci nuove
  scritte a mano, ognuna con eventi di scena legati all'oggetto), `mano_e1..e4` (le 1691 voci vecchie arricchite con
  eventi di scena, intro, voci), `mano_v_eventi` (virus, antivirus, glitch, hacker). Oggi: tutte le 4953 voci scritte a mano
  (nessuna da concetto); titoli tutti diversi. Il generatore corregge anche `atk=` degli aiutanti (nomi di azione -> tipo valido). Il generatore garantisce che nessuna voce abbia la
  stessa firma visibile di un'altra (aggiunge varianti) e valida azioni/suoni/aspetti contro il codice.
  Le voci nuove dell'archivio: rilanciare genera.py (prende tutto da `Shared/Archivio/Oggetti`).
- Client `Fx3.luau`: effetto "sfx" (suoni anche a strati: `laser@1.3+zap2@0.8`) e 26 suoni in più nella tabella.
- **Eventi di scena** (`ACT.show` + `Client/Scena.luau`, 21 tipi: glyphs, screen, label, tint, glitch, props, bolt,
  spot, ring, confetti, holo, smoke, sparkle, beamto, bubble (fumetto), meter (barra), count (conto alla rovescia),
  flash (lampo sullo schermo di chi e' vicino), shake (telecamera che trema), rainbow, firework) e passiva `intro` (evento d'entrata): es. il virus informatico
  fa scorrere 0/1 su uno schermo, scrive HACKED! sopra i nemici, fa piovere 0/1, appare con un glitch.
  Uno `show` non consuma il turno (parte con l'azione dopo; nelle armi gli show in fondo partono con la prima azione).
- **Animazione**: 16 animazioni del corpo per le mosse (`an=`, con una scelta adatta per ogni azione), carica `wu=`,
  suono di lancio `cs=`, voce ricorrente `vo`; `Client/Anim2.luau` trasforma in articolazioni le parti dei modelli
  veri con nomi riconoscibili (ali, ruote, eliche, gambe, braccia, coda, testa, bocca, sportelli) e le anima, e fa
  una posa per tipo di mossa (attacco, magia, urlo, schianto, difesa) anche sulle articolazioni del kit.
  Da controllare in Studio: che i nomi delle parti dei modelli scaricati vengano riconosciuti.
- **Guida del formato**: `tools/comportamenti/GUIDA.md` (tutto quello che serve per scrivere una riga).
- Test: `pvp.js --all --per 2 --bh`: 4953 voci, 0 errori, mossa partita per 4009 in 2 usi. `pvp.js --all --per 3 --bh` (conta le voci che hanno fatto la loro mossa; quelle senza sono quasi tutte
  firme fatte a mano o armi che in 3 colpi non arrivano al colpo speciale). Non provato in Studio.

## Ritenzione (piano dell'altra sessione, 15 punti) — stato
- 1-3 [fatto in sim]: lobby 15 s, turno 180 s, FINAL RUSH ultimi 30 s (punti x2, ispirazione x2, ricariche armi a metà),
  podio 8 s; punti: KO 100, idea nemica distrutta 25 (`Config.PointsObject`), parola mai usata 50 (`PointsFirstDiscovery`);
  rinascita 3 s + 2 s di protezione; parola nuova nel turno +20% danni, ripetuta -25% a volta (min 50%);
  chi vola prende x2 dai raggi; il parser non restituisce mai "niente" se c'è testo (diventa Mystery Idea).
  Scelte diverse dal piano (decisioni del critico già prese): niente attesa fissa di 6 s tra le idee (c'è
  l'Ispirazione); il ciclo degli elementi resta acqua>fuoco>ghiaccio>fulmine>acqua.
  Lo scatto (Dash) resta per tutti (non sbloccato al livello 5) per non indebolire i nuovi.

- 6,7,8,10 [fatto in sim]: `Server/Progress.luau` v2 = profilo `ArenaIdee_v2` con blocco di sessione (UpdateAsync,
  scade dopo 300 s; legge una volta i dati v1), salva ogni 60 s / uscita (rilascia il blocco) / BindToClose.
  `Shared/Rarita.luau`: rarità per parola (Common..Secret, scelte a mano per drago/brainrot/6 7...; leggende = Mythic),
  monete una volta 5/10/25/50/100/250/500, 6 set a tema (8 voci) -> titolo + aura (solo estetica).
  Idea Index (bottone INDEX): set + una categoria alla volta, griglia con "?" per le voci non trovate.
  Rare+ annunciata a tutti; Epic+ prima scoperta globale (`ArenaIdee_First`, scrive solo se vuoto) ->
  cartello "Discovered by X" sopra la voce. XP: turno 50+punti/5, scoperta 20, missione 100; xpNext = 100+40*livello.
  Lv10 Double Jump (client), Lv20 Shield Burst (R), Lv30 Ground Slam (G) in `Server/Abilities.luau`; un preferito
  in più ogni 5 livelli; maestria 10/50/200 usi = contorno bronzo/argento/oro. Rookie primi 3 turni: +30% vita,
  chi lo elimina prende metà punti. Test: `pvp.js --profile` (il sim ora ha un DataStore in memoria).

- 4 [fatto in sim]: effetto "summon" per rarità (anello, scintille, suono più alto se più rara; chi la crea: lampo,
  scossone, 0.08 s di fermo); da Legendary in su: raggio dal cielo, rallentatore locale 0.5 s, banner "<RARITÀ> IDEA!".
- 5 [fatto in sim]: `Server/Tutorial.luau`. Profilo nuovo (seenTutorial=false, meno di 6 voci, 0 turni): casella
  già attiva, testo d'esempio che cambia ogni 3 s ("type anything... try: fire frog"); le idee del tutorial sono
  gratis e funzionano anche in lobby; Training Dummy (spaventapasseri, esca, rinasce) a 15 studs con linea guida
  "Your idea fights for you!"; "Now try TWO words!" -> la seconda idea fa sempre "First Combo!"; poi set Starter
  (10 voci) con 3 già trovate, Index aperto 3 s, portale JOIN ARENA in lobby (14 studs a destra dello spawn)
  che fa entrare subito nel turno in corso. Chi è nel tutorial non viene portato nel turno al via.
  Uscita dopo 120 s comunque. Test: `pvp.js --tutorial`.
- 11 [fatto in sim]: `Server/Missions.luau`. 3 giornaliere (da 20, tipi diversi, scelte con seme giorno+UserId)
  + 1 settimanale (da 6, settimana da lunedì), rinnovo 00:00 UTC; premi 50 monete + 100 XP / 300 + 300.
  Calendario 7 giorni (25..500 monete) all'ingresso, un passo per giorno nuovo, mai azzerato.
  Word of the Day: seme os.date("!%Y%m%d") su 30 voci comuni; usarla = +25 monete una volta al giorno.
  Pannello sotto il livello (solo fuori dal turno): WORD OF THE DAY, 3 missioni, settimanale, "New missions in".
  Contatori: Progress (turni, punti, scoperte, rarità, idee), Round (KO, idee nemiche, vittoria, podio),
  combo lette da ps.comboAt (non tocca Combos). Test: `pvp.js --missions`.
- 12 [fatto in sim]: `Server/Events.luau`. GOD HOUR sabato 18-19 UTC (`Config.GodHour`): punti x2 nel turno,
  primo suggerimento Mythic nel client, annuncio all'inizio/fine; attributi GodHour/GodHourAt su
  ReplicatedStorage.ArenaIdee -> conto alla rovescia vero nel pannello missioni. `Config.Codes` con scadenza
  AAAAMMGG (UTC), una volta per profilo (`data.codes`), casella "Enter code" in fondo allo SHOP.
  Test: `pvp.js --events`.
- 14 [fatto in sim]: `Server/Shop.luau` + `Config.Products` (id tutti 0 = "SOON", nessun acquisto possibile
  finché il proprietario non crea i prodotti). Pass: VIP 299 (titolo, aura oro), 2x Coins 199, +3 preferiti 149,
  Effects Pack 249 (4 aure), Idea Pass 399 (aure esclusive ai livelli 5-25). Prodotti: monete 500/1200/3000
  (49/99/199), aure 49/79/99. Server privati: si attivano nelle impostazioni del gioco. Niente tocca danni/vita/ricariche.
  ProcessReceipt idempotente (ricevuta in data.products, conferma solo dopo `Progress.saveNow` riuscito).
  Sezione STORE nello SHOP (si apre solo dal bottone), conferma con "Buy" e "No thanks" della stessa misura.
  Le aure ora si vedono: attributo Aura sul Player -> particelle nel client. Test: `pvp.js --store`.
- 13 [fatto in sim]: `Server/Teams.luau`. Un turno ogni `Config.TeamEvery` (3) è TEAM ARENA se ci sono almeno
  4 combattenti: RED contro BLUE bilanciate (2v2, 3v3 o più), amici (IsFriendsWith) nella stessa squadra,
  niente fuoco amico (stessa team sulle unità), TEAM COMBO quando idee di due compagni sono a meno di 12 studs
  (esplosione + 25 punti a testa, ogni coppia ogni 10 s), vincitore = somma punti ("RED TEAM WINS!"/"DRAW!").
  Bonus amici: +10% monete a fine turno per ogni amico nel server (max +30%). Contorno rosso/blu nel client.
  `Config.Tutorial` (spento nei test del simulatore, tranne `--tutorial`). Test: `pvp.js --teams --players 5`.
- 15 [fatto in sim]: `Server/KillCam.luau`. Posizioni dei combattenti ogni 0.2 s (ultimi 4 s); a ogni KO punteggio
  (KO di fila entro 4 s = DOUBLE/TRIPLE..., +50 in FINAL RUSH); risultati = podio 8 s + KillCam 5 s
  (`ResultsTime` 13): "PLAY OF THE ROUND: <nome>" con fantasmi al neon che rifanno i movimenti, camera che segue,
  lampo al KO (solo etichetta dell'idea). Classifiche OrderedDataStore: `ArenaIdee_Discoveries`,
  `ArenaIdee_FirstDiscoveries` (nuovo campo profilo `firsts`), `ArenaIdee_Wins_<settimana>`; tre cartelloni
  in lobby (22 studs dietro lo spawn), aggiornati ogni 120 s. Test: `pvp.js --killcam --players 3`.
  Il simulatore ora ha anche OrderedDataStore/GetSortedAsync e Players:GetPlayerByUserId.

## Prossimo passo
Provare in Studio, nell'ordine: tutorial (profilo nuovo), portale JOIN ARENA, pannello missioni in lobby,
KillCam a fine turno, cartelloni, Team Arena (Config.TeamEvery = 1 per provarla subito), STORE (deve dire SOON).
Riempire `tools/comportamenti/mano.txt` per le voci più popolari; più combo per categoria; rifinitura (bilanciamento firme, più firme per voci popolari).
