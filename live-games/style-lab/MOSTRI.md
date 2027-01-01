# Mostri

Libreria di aberrazioni per lo stile 8 "PSX ibrido". Corpi veri (mesh MakeHuman CC0, 54 ossa), riproporzionati, scolpiti, tagliati e ricuciti; ogni mostro ha una regola rotta, una faccia sua e un'andatura sua. Niente sangue, ferite, nudo o minori.

## File

Da copiare insieme nei giochi: `src/monsters.js` (ingresso), `monsters-core.js` (costruttore e contratto), `monsters-rig.js` (corpo, IK, atlante, tubi, teli), `monsters-anim.js` (vestiti, andatura, scatti comuni, capelli, denti, gonne), `monsters-vecchi.js` (gli 11), `monsters-nuovi.js` (i nuovi), `human-base.js`, `textures.js`, `../vendor/three.module.js`.
Solo laboratorio: `monsters.html`, `src/monsters-demo.js`, `tools/shoot-monsters.js`.

## Uso

```js
import { MONSTERS, buildMonster } from './src/monsters.js';
const m = buildMonster('mani', { M: world.M, T: world.T, noND: world.noND, mats: world.mats }, { onEvent: (nome, dati) => suono(nome, dati) });
world.scene.add(m.group);                                   // origine a terra, guarda verso +z, metri
m.setState('walk');
m.group.position.z += MONSTERS.mani.gait.speed * dt;        // lo sposta il gioco: il passo segue la distanza percorsa
m.update(idle(t));                                          // a ogni frame, legge solo .time
m.facePoint(v);                                             // posizione della faccia nel mondo, per la camera
```

- `MONSTERS[id]` = `{ nome, descrizione, altezza, posto: 'porta' | 'corridoio', stati, gait: { speed, runSpeed }, scare: ['lunge', 'lunge2'], durations: { stato: secondi } }`.
- Istanza: `group, id, height, meta, states, state, stateTime, target, material, update, setState(nome, at?), setTarget(x, y, z), facePoint(v), contacts(), triangles(), dispose()`.
- `opts`: `fps, scale, shadow, side (+1/-1: stipite di peek), glow, door { hw, h, z }, room { hw, h }, target [x, y, z]` (occhi di chi guarda, nello spazio del mostro; default `[0, 1.5, 1.25]`), `onEvent(nome, dati)`.
- Stati: `idle approach walk run turn unfold retreat reveal peek lunge lunge2`. Mancano `turn` a piegato, mani, soffitto e tremito, `peek` a soffitto: controllare `m.states`. `setState` con uno stato che manca restituisce `false` e va in `idle`.
- Uno scatto = attesa, attacco (0,1-0,4 s), tenuta viva, rientro; `durations.lunge` e' la durata totale.
- Eventi: `step { side, heavy }`, `hand { side }`, `drag`, `crack`, `breath`, `cloth`, `attack`, `hold`.
- Se il gioco non sposta `group`, il passo avanza da solo a `gait.speed`. I piedi a terra restano fermi nel mondo anche tra un fotogramma d'animazione e l'altro.

## Gli undici

| id | regola rotta | andatura | scatti |
| --- | --- | --- | --- |
| `lungo` | testa piegata contro il soffitto | trampoliere, passi da quasi due metri | si piega giu' dal soffitto; prima le mani |
| `senzavolto` | pelle tirata sopra orbite e bocca | a tentoni, mancano dei fotogrammi | mani sul vetro poi la faccia; esce di lato |
| `piegato` | spezzato all'indietro | a ponte, su mani e piedi, di schiena | si alza con la testa rovesciata; da sotto |
| `doppio` | un secondo busto dal fianco | zoppica, il peso tira da una parte | due facce guancia a guancia; di lato |
| `bocca` | mandibola fino al petto | scivola, non si vede il passo | mandibola che si apre; risale dal basso |
| `cucito` | porta la testa in mano, mano sul collo | trascina una gamba, la testa fa da lanterna | ti spinge la testa in faccia; la ritira su capovolta |
| `mani` | sei braccia dalla schiena | ragno sulle mani, corpo molle appeso | tutte le mani addosso; sale al soffitto e cala |
| `stirato` | collo di un metro e mezzo | la testa sta ferma nell'aria, poi scatta avanti | colpo di serpente; striscia a terra e risale |
| `soffitto` | pancia contro il soffitto | fermo, poi uno scatto, poi fermo | si sgancia e cala; scende piano e scatta |
| `lenzuolo` | due persone sotto un telo | quattro piedi fuori tempo | la faccia nel telo; si affloscia e si rialza |
| `tremito` | tre facce in una | immobile, ma ogni volta piu' vicino | si ferma di colpo ed e' li'; tre salti |

## Visualizzatore e verifica

`monsters.html?m=<id>&state=<stato>&cam=porta|vicino|corridoio&t=<s>&move=0&yaw=90&z=<m>&side=-1&label=0`. Tasti: frecce = mostro/stato, C = camera, spazio = ferma, R = riparte.

```
python3 -m http.server 8411
node tools/shoot-monsters.js http://localhost:8411 [id,id|tutti] [check|walk|scare|idle|all]
```

`check`: nessun errore o NaN in ogni stato, triangoli, ms per scatto d'animazione, scivolata dei piedi (deve stare sotto 2 cm). Il resto salva `shots/mostri-tutti.png`, `mostri-camminata-<primo id>.png`, `mostri-scatto-<primo id>.png` (sei mostri per foglio).
