# Mosse firma degli oggetti stella

Gli oggetti più scritti dai giocatori (lista in `tools/stelle/stelle.tsv`, spiegata in `docs/STELLE.md`)
hanno una **mossa firma**: codice scritto a mano solo per loro, con animazioni, effetti e a volte una
cinematica. Tutti gli altri oggetti usano uno dei 17 comportamenti generici.

## Dove e come

- Un file per oggetto: `src/ArenaIdee/Server/Firme/<id>.luau` (id della voce dell'archivio, es. `casa.luau`).
- Il gioco la usa da solo: se esiste `Firme/<id>`, quando il giocatore usa l'oggetto parte `F.use`
  al posto del comportamento normale. Se `F.use` dà errore, il gioco usa il comportamento normale.
- Le idee "misteriose" non usano mai le mosse firma.
- Attrezzi: `src/ArenaIdee/Server/Scena.luau` (leggi il commento in cima: è l'elenco completo).
- Esempi già fatti: `Firme/casa.luau` (stella A, cinematica + zampe + corsa + tetto che sputa mobili),
  `Firme/drago.luau` (evocazione con cinematica + soffio di fuoco quando combatte da solo),
  `Firme/banana.luau` (bucce che fanno scivolare a catena + banana boomerang).

```lua
return function(G, S)
	local F = {}
	F.cdMul = 1            -- facoltativo: moltiplica la ricarica dell'oggetto
	function F.use(u, item, aim, ps)
		-- u = chi la usa (u.model, u.root, u.team, u.player), item = l'oggetto, aim.pos = punto mirato
	end
	-- facoltativo, per le evocazioni: mossa speciale dell'alleato ogni F.npcCd secondi
	F.npcCd = 6
	function F.npc(npc, target, dist)
		-- npc.model, npc.pos, npc.facing, npc.dmg, npc.fx; target = nemico; ritorna i secondi di pausa
		return 1.2
	end
	return F
end
```

## Regole

1. **Luau compatibile con Lua 5.1**: niente `+=`, `continue`, tipi, stringhe con backtick, if-espressioni.
   **Niente `task.wait` / `wait` / `:Wait()`**: si usano `S.seq`, `S.anim`, `S.loop`, `G.after`.
2. **I modificatori devono contare**: usa `item.d` (danno), `item.colors[1..3]`, `item.size`,
   `item.fx` (insieme di effetti: fire, ice, shock, poison...), `item.count` (copie), `item.speedMul`.
   "drago di ghiaccio gigante" deve essere più grande e congelare.
3. **Durata**: la mossa intera dura al massimo ~6 secondi; tutto quello che crei sparisce da solo
   (`life =`, `S.fade`, `S.remove`). Niente oggetti che restano per sempre.
4. **Potenza**: simile al comportamento normale dell'oggetto (guarda `d`, `cd` e `k` della voce);
   una mossa più spettacolare non deve essere 5 volte più forte. Danno totale a bersaglio circa 1–2× `item.d`.
5. **Cinematica** (`S.cine`) solo per le stelle A: 1,5–3 s in tutto, 1–3 inquadrature, sempre con un titolo
   corto in maiuscolo. Il gioco la mostra al massimo una volta ogni 15 s (le altre volte solo il titolo).
   Gli altri giocatori non si fermano: la mossa deve funzionare anche durante la cinematica.
6. **Testi**: solo testi del gioco (fumetti con `S.say` come "MUUU!", "BOOM!", titoli). Mai il testo
   scritto dal giocatore.
7. **Originale**: niente personaggi, nomi, battute o mosse famose di film, cartoni o altri giochi.
8. **Prestazioni**: al massimo ~40 parti create per uso, al massimo ~3 cicli `S.loop` attivi insieme.
9. Non modificare altri file oltre a `Server/Firme/<id>.luau` (se manca un attrezzo, dillo nel resoconto).

## Effetti (S.fx(nome, dati)) e i loro campi

c = Color3, pos = Vector3, r = raggio, from/to = Vector3, model = Model, time = secondi.

- `boom`: c, pos, r
- `blast`: c, pos, r
- `nova`: big, c, pos, r
- `pulse`: c, pos, r
- `pop`: c, pos, r
- `poof`: c, pos, r
- `quake`: big, pos, r
- `crater`: pos, r
- `pit`: pos, r
- `thud`: pos, r
- `uproot`: pos, r
- `build`: c, pos, r
- `spawn`: c, pos, r
- `spikes`: c, pos, r
- `warn`: c, pos, r, time
- `bolt`: big, c, from, to
- `line`: big, c, from, to, w
- `beamhit`: c, pos
- `muzzle`: c, pos
- `blink`: c, from, to
- `cone`: c, dir, from, range
- `swing`: arc, c, model, n, reach, spin
- `dash`: c, model
- `jump`: c, pos
- `grab`: model, target
- `grapple`: c, model, to
- `bite`: model, pos
- `shieldhit`: model, pos
- `jet`: model, time
- `aura`: c, model, r, time
- `buff`: c, model, stat, time
- `status`: model, name, time
- `heal`: amt, pos
- `hit`: amt, c, pos
- `coins`: pos
- `drop`: c, pos
- `fuse`: pos, time
- `geyser`: c, pos, r
- `force`: c, mode, model, pos, r, time
- `vortex`: c, pos, r, time
- `cloud`: c, pos, r, time
- `trap`: c, mode, pos

Stati (`S.status(bersaglio, nome, secondi)`): stun, freeze, burn, slow, sleep, confuse, charm, glue,
sticky, shrink, lift, grab. Colori degli effetti: `G.fxColor(item.fx, colore_di_riserva)`.

Ricette dei modelli per `S.prop(ricetta, variante, colori, altezza)`: vedi
`src/ArenaIdee/Shared/Modelli/Elenco.luau` (nome = { famiglia, altezza, "varianti/...", descrizione }).
I giunti delle creature (per `S.pose`): Head, Jaw, Tail, WingL, WingR, ArmL, ArmR, LegL, LegR, LegFL, LegFR, LegBL, LegBR.

## Come provarla (obbligatorio)

```
cd tools/sim
node play.js <parola> --seconds 8            # con il client (effetti e cinematica)
node play.js <parola> --server --seconds 8   # solo server
```

Deve finire con `ERRORI non catturati: 0` e `ERRORI segnalati dal gioco ([ArenaIdee]): 0`, senza righe
`mossa firma` negli errori, e la riga dell'oggetto deve mostrare danni e gli effetti che ti aspetti.
La prima riga dice quante mosse firma sono state caricate: controlla che la tua sia contata.
Prova anche con un modificatore (`"<parola> di fuoco gigante"`) e con due copie (`"due <parola>"`).
