# Mosse firma degli oggetti stella

Gli oggetti più scritti dai giocatori (lista in `tools/stelle/stelle.tsv`, spiegata in `docs/STELLE.md`)
hanno una **mossa firma**: codice scritto a mano solo per loro, con animazioni, effetti e a volte una
cinematica. Tutti gli altri oggetti usano uno dei 17 comportamenti generici.

## Dove e come

- Un file per oggetto: `src/ArenaIdee/Server/Firme/<id>.luau` (id della voce dell'archivio, es. `casa.luau`).
- Il gioco è PvP (vedi `docs/HANDOFF.md`): ciò che scrivi **appare davanti a te e agisce da solo**
  (creature, armi in mano, poteri, oggetti, cose grandi dal cielo). Le firme semplici sono in
  `Server/Signatures.luau` (50, fatte combinando pezzi esistenti). Una mossa firma in `Firme/<id>`
  **prende il posto** della firma semplice con lo stesso id (`Signatures.get`).
- Formato: lo stesso di Signatures (vedi il commento in cima a `Server/Signatures.luau` e a `Server/Scena.luau`).
- Le idee "misteriose" non usano mai le firme. Se una firma dà errore, il gioco lo segnala e va avanti.
- Esempi: `Firme/casa.luau` (route custom: esce da terra, zampe di gallina, corsa, schianto, tetto che
  sputa mobili, cinematica), `Firme/drago.luau` (creatura normale + onSpawn con ombra, cinematica e
  ruggito; onUnit con soffio a ventaglio e fauci che si aprono), `Firme/banana.luau` (route custom:
  bucce a ventaglio che fanno scivolare a catena + banana boomerang).

```lua
return function(G, S)
	return {
		route = "custom",                  -- facoltativo: "creature" | "weapon" | "power" | "object" | "big" | "custom"
		custom = function(rec, spot, dir)  -- route "custom": fai tutto tu (spot = punto davanti, dir = direzione)
			local u = S.owner(rec)         -- l'unita' del giocatore (u.model, u.root, u.team)
			rec.life = 8; rec.expires = G.now() + 8
		end,
		onSpawn = function(rec) end,       -- dopo lo spawn normale (rec.units = le creature)
		onUnit = function(u, rec)          -- per ogni creatura: mossa a ciclo
			u.special = { every = 5, range = 25, pause = 1, fn = function(me, target, dist) return true end }
		end,
		onLand = function(rec, unit) end,  -- route "big": all'atterraggio
		replaceUse = function(ps, item, w) return true end, -- arma: al posto del colpo normale
		onUse = function(ps, item, w) end,  -- arma/potere: dopo il colpo (w.n = numero del colpo)
		onEnd = function(rec) end,          -- quando l'idea sparisce (togli i tuoi modelli)
	}
end
```

## Regole

1. **Luau compatibile con Lua 5.1**: niente `+=`, `continue`, tipi, stringhe con backtick, if-espressioni.
   **Niente `task.wait` / `wait` / `:Wait()`**: si usano `S.seq`, `S.anim`, `S.loop`, `G.after`.
2. **PvP leale**: ogni colpo ha un **avviso visibile di almeno 0,5 s** (`S.warn`, un fumetto, un'animazione
   chiara). Tutti i danni passano `{ bag = rec }` (tetto `S.CAP` = 70 per idea; la vita di un giocatore è 150).
   Danni base piccoli (4–20 a colpo) moltiplicati per `S.mul(item)`. L'entrata non deve uccidere.
3. **I modificatori devono contare**: `S.mul(item)` per i danni, `item.colors[1..3]`, `item.size`,
   `item.fx` (fire, ice, shock, poison...), `item.count`, `item.speedMul`.
4. **Durata**: al massimo ~10 s; controlla `S.alive(rec)` nei cicli e nelle sequenze; tutto quello che crei
   sparisce da solo (`life =`, `S.fade`, `S.remove`, `onEnd`).
5. **Cinematica** (`S.cine`) solo per le stelle A: 1–2 inquadrature, al massimo 2,2 s, titolo corto in maiuscolo.
   Solo per chi crea l'idea (mai i bot), al massimo una ogni 15 s; intanto quel giocatore non prende danni.
6. **Testi**: solo testi del gioco (fumetti con `S.say` come "MUUU!", titoli). Mai il testo del giocatore.
7. **Originale**: niente personaggi, nomi, battute o mosse famose di film, cartoni o altri giochi.
8. **Prestazioni**: al massimo ~40 parti create per idea, al massimo ~3 cicli `S.loop` insieme.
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
node pvp.js --all --sigs --only <id>[,<id>...] --per 9    # crea la voce davanti a un bot fermo e la lascia agire
```

Deve finire con `voci con errori: 0`, `ERRORI non catturati: 0` e `ERRORI segnalati dal gioco ([ArenaIdee]): 0`,
e la riga `FIRME con danni` deve contare la tua voce (o `fired` se non fa danni). Nella riga `effetti`
controlla che ci siano gli effetti che ti aspetti (cine, warn, ...).
