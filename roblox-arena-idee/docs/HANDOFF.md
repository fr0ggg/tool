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

## Da provare in Studio (in quest'ordine)
1. Installa `dist/ArenaIdee.rbxmx` (vedi `../GUIDA_TRASFERIMENTO.md` / `STUDIO_MCP.md`), Play.
2. Si parte in lobby sospesa; dopo 8 s 3-2-1 e teletrasporto sull'isola. Controlla: niente
   sfarfallio del pavimento, rampe dritte, podio appoggiato.
3. Scrivi "fire dragon", "vending machine", "ice sword", "rain of sharks": deve apparire davanti,
   con entrata e contorno colorato; la spada deve volare in mano. Il drago di fuoco deve avere
   fiamme vere addosso; il distributore deve sparare lattine; "golden frog" luccica.
   Prova anche alcune firme: dog, robot, ninja, cannon, banana, magnet.
4. Pugni e scatto (clic/F, Q) contro i bot; KO → kill feed, +100, impact frame al 3° pugno.
5. Fine turno: pannello risultati, podio in lobby.
6. **Suoni**: gli id in `Shared/Suoni.luau` vengono da ricerche web, **non verificati**. Se uno
   non suona o è sbagliato, cambia solo il numero in quella tabella.
7. Telefono (emulatore di Studio): pulsanti a destra, chip suggerimenti, tastiera.

## Rischi noti
- `Players:CreateHumanoidModelFromDescription` nei bot (dentro pcall, ricade su un rig semplice);
  da passare a `...Async`.
- `Shared/Modelli/Grandi.luau` è 201 k caratteri (sopra il limite di 180 k): da dividere.
- `tools/sim/play.js` è il vecchio banco (slot/ondate): rotto, usare `pvp.js`.
- Gli NPC sopra il vuoto usano il pavimento di riserva (non cadono).

## Prossimo passo
Traguardo 9 (animazione procedurale di qualsiasi modello statico), poi 7 (finisher Eclipse
Blade), 10 (parole leggendarie), 11 (archivio meme/folklore).
