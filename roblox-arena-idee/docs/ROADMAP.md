# Arena delle Idee — ROADMAP PvP

Design: `DESIGN_PVP.md`. Ogni traguardo passa prima nel simulatore (`tools/sim`), poi in Studio.
"Provato in Studio" si scrive solo quando qualcuno l'ha davvero provato.

| # | Traguardo | Stato |
|---|---|---|
| 0 | Design PvP giudicato dal critico | [fatto] |
| 1 | Via ondate; arena nuova pulita a y=40, Baseplate nascosta; lobby; macchina dei turni (Attesa → Intervallo → 3-2-1 → Partita → Risultati). Sim: un turno intero senza errori + controllo complanari | [fatto in sim, non provato in Studio] |
| 2 | PvP base: vita 150, pugno, scatto, KO/assist/caduta, respawn + protezione, punti, finale punti doppi. Sim: due finti giocatori si colpiscono fino al KO | [fatto in sim, non provato in Studio] |
| 3 | Le idee appaiono e agiscono: Ispirazione, 3 attive, vita, entrata per famiglia, bersaglio = giocatori nemici, armi in mano 15 s, mount→carica, uproot→caduta dal cielo. Sim: `play.js --all --server` in PvP, zero errori | [fatto in sim: `pvp.js --all` 4939 voci, 0 errori; non provato in Studio] |
| 4 | Bot e partita da solo. Sim: 1 umano + 3 bot per 150 s, punti per tutti, zero errori | [fatto in sim, non provato in Studio] |
| 5 | Unicità: effetti dei modificatori su qualsiasi modello, elementi, 30 firme, costo ripetizione | [fatto in sim: ModVisual, Elementi/SUPER!, 30 firme, costo ripetizione; non provato in Studio] |
| 6 | Feel e UI: freeze al colpo, shake, impact flash, annunci, kill feed, chip, telefono, suoni | [in corso: HUD inglese, kill feed, annunci, impact frame, shake, entrate (Fx2), suoni a id non verificati; non provato in Studio] |
| 7 | Mossa finale (Eclipse Blade), negozio Mosse, Diario, DataStore | [fatto in sim: finisher (`Server/Finisher.luau` + API `ServerStorage.EclipseBladeApi`), vetrina del vincitore, negozio Mosse (11 mosse, 0-500 monete), Diario (+5 monete alla prima volta di ogni voce), DataStore `ArenaIdee_v1` con ripiego di sessione (`Server/Progress.luau`); non provato in Studio] |
| 8 | Modelli Toolbox: catalogo + ricerca id + inserimento in blocco; suoni veri; bilanciamento | [catalogo e ricerca id: esclusi su richiesta (i modelli si mettono a mano in `ServerStorage/ArenaIdeeModelli/<id>`); suoni veri e bilanciamento: da fare] |

## Richieste aggiunte (2026-12-08, arrivate dalla sessione con Studio)
- Gioco tutto in **inglese** (UI, etichette "Fire Dragon", notifiche, suggerimenti). [fatto: etichette e HUD]
- **Niente catalogo modelli da qui**: i modelli li inserisce la sessione con Studio in `ServerStorage/ArenaIdeeModelli/<id>`; il codice li usa già. [preso atto]
- 9 | [fatto in sim, base: stili walk/hop/fly/slither/swim/roll/float/machine in `Npc.offset`, entrata a molla, sussulto ai colpi, sobbalzo quando spara; non provato in Studio] **Animazione procedurale di qualsiasi modello** (statico, dalla Toolbox): creature che camminano/saltellano/volano con oscillazione e squash&stretch, armi con fendente e scia, veicoli con rollio, macchine che tremano e sputano oggetti (distributore → lattine), entrata con pop-in/polvere/impact frame; campo per voce per abilità uniche | [da fare]
- 10 | [fatto in sim: 9 leggende in `Shared/Leggende.luau` + `Server/Legends.luau` (god → Divine Blade, ban hammer, sun, time, king, omega, chaos, everything, nothing), costo 75, una volta per turno; non provato in Studio] **Parole leggendarie** (es. "god" → spada divina con animazione epica, impact frame, luce, suono): fascia "legendary" con abilità e VFX unici | [da fare]
- 11 | **Archivio pop/meme/folklore**: meme dei ragazzini (brainrot, 6 7, aura, skibidi, sigma, rizz, npc...), folklore (yeti, chupacabra, lupo mannaro, kraken...), creepypasta generiche, archetipi dei giochi Roblox popolari; sempre versioni generiche con nome nostro (es. "slenderman" → "Faceless Stalker") | [fatto] (46_Meme.luau: 14 voci nuove + sinonimi; folklore già presente; provato in sim, non provato in Studio)
- Da "Survive Your Ideas" solo la meccanica: mai lista oggetti, look, testi o disposizione UI. [regola]
- 12 | [fatto in sim: 44 combo, `Shared/Combos.luau` + `Server/Combos.luau`; non provato in Studio] **Combo tra idee vicine** (scene speciali quando due oggetti sono vicini; per etichette, così vale per migliaia di modelli)
- 13 | [fatto in sim, tutti i 15 punti; non provato in Studio] **Piano di ritenzione** (fasi del turno, profilo con blocco, Index per rarità e set, prime scoperte, livelli/sblocchi/maestria, effetti per rarità, tutorial, missioni + calendario + Word of the Day, GOD HOUR + codici, Team Arena, negozio Robux solo estetico con id vuoti, KillCam + classifiche). Dettagli in HANDOFF.
