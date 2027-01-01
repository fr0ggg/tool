# Mostri

Libreria di aberrazioni per lo stile 8 "PSX ibrido". Ogni mostro parte dall'anatomia vera (canone a 8 teste) e rompe UNA regola in modo evidente. Niente sangue, ferite o ossa: fanno paura forma, proporzioni, immobilità e movimento a scatti.

File: `src/monsters.js` (libreria), `monsters.html` + `src/monsters-demo.js` (visualizzatore), `tools/shoot-monsters.js` (verifica e screenshot).

## Uso

```js
import { MONSTERS, buildMonster } from './src/monsters.js';
const m = buildMonster('stirato', { M: world.M, T: world.T, noND: world.noND, mats: world.mats });
world.scene.add(m.group);        // origine a terra, guarda verso +z, metri
m.setState('peek');              // 'idle' | 'approach' | 'reveal' | 'lunge' | 'peek'
m.update(idle(t));               // a ogni frame; legge solo .time
```

- `MONSTERS[id]` = `{ nome, descrizione, altezza, posto: 'porta' | 'corridoio', stati }`.
- `buildMonster(id, kit, opts)` restituisce `{ id, group, height, meta, states, state, stateTime, target, material, update(idleState), setState(nome, at?), setTarget(x, y, z), triangles(), dispose() }`.
- `opts`: `fps` (passo dell'animazione a scatti), `scale`, `shadow`, `side` (+1 / -1: da quale stipite sbircia), `glow`, `door: { hw, h, z }`, `room: { hw, h }`, `target: [x, y, z]` (dove sono gli occhi di chi guarda, nello spazio del mostro, durante lo scatto; default `[0, 1.5, 1.25]`).
- `setState` restituisce `false` e torna a `idle` se il mostro non ha quello stato.
- `approach` anima sul posto: è il gioco a spostare `group.position`.
- `peek`: l'origine va al centro della soglia; il muro è `door.z` metri davanti all'origine (0.12 nel corridoio della demo).

## I mostri

| id | nome | regola rotta |
| --- | --- | --- |
| `lungo` | Il Lungo | gambe e braccia lunghe il doppio, testa contro il soffitto |
| `senzavolto` | Senza Volto | nessuna faccia, solo pelle tesa |
| `piegato` | Il Piegato | schiena piegata al contrario, testa rovesciata |
| `doppio` | Il Doppio | due busti su un bacino solo |
| `bocca` | La Bocca | mascella fino allo sterno, dentro è nero |
| `cucito` | Il Cucito | mano sul collo, testa su un braccio, mani al posto dei piedi |
| `mani` | Le Mani | otto braccia che reggono il corpo appeso |
| `stirato` | Lo Stirato | collo di un metro e mezzo |
| `soffitto` | Quello sul Soffitto | cammina sul soffitto, solo i capelli cadono |
| `lenzuolo` | Sotto il Lenzuolo | troppe teste, braccia e piedi sotto un lenzuolo |
| `tremito` | Il Tremito | corpo immobile, testa che vibra fino a sparire |

## Visualizzatore

`monsters.html?m=<id>&state=<stato>&cam=porta|vicino|corridoio&t=<secondi>` (`t` ferma il tempo; `label=0` nasconde la scritta; `side=-1` sbircia dall'altro stipite).
Tasti: frecce sinistra/destra = mostro, su/giù = stato, C = camera, spazio = ferma, R = riparte lo stato.

## Verifica

```
python3 -m http.server 8411
node tools/shoot-monsters.js http://localhost:8411
```

Controlla zero errori per ogni mostro e stato e salva in `shots/`: `mostri-<id>.png`, `mostri-<id>-vicino.png`, `mostri-<id>-movimento.png`, `mostri-tutti.png`.

## Come sono fatti

Un mostro è una sola mesh dinamica con un solo atlante pixel art da 256 px e il materiale della scena (`kit.M`, opzioni `fig` e `char`): luci, nebbia, contorno e dither arrivano dalla pipeline, senza shader o passate in più. Busti, arti e colli sono sezioni ellittiche fatte scorrere lungo catene di ossa e ricalcolate sulla CPU solo quando scatta l'orologio dell'animazione (8-10 fps; 30 per Il Tremito). Il Tremito usa una seconda mesh trasparente per le copie della testa: serve `kit.noND`.
