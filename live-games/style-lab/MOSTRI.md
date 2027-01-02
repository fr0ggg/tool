# Mostri

Libreria di aberrazioni per lo stile 8 "PSX ibrido". Corpi veri (mesh MakeHuman CC0, 54 ossa), riproporzionati, scolpiti, tagliati e ricuciti; ogni mostro ha una regola rotta, una faccia sua e un'andatura sua. Niente sangue, ferite, nudo o minori.

## File

Da copiare insieme nei giochi: `src/monsters.js` (ingresso), `monsters-core.js` (costruttore e contratto), `monsters-rig.js` (corpo, IK, atlante, tubi, teli), `monsters-anim.js` (vestiti, andatura, scatti comuni, capelli, denti, gonne), `monsters-vecchi.js` (gli 11), `monsters-nuovi.js` (i 7 nuovi), `monsters-abomini.js` (i 7 abomini), `monsters-posa.js` (pose e pezzi comuni), `monsters-atto.js` (scatti recitati), `monsters-scene.js` (note di scena), `monsters-volti.js` (sette facce diverse: forma + pittura), `human-base.js`, `textures.js`, `../vendor/three.module.js`.
Solo laboratorio: `monsters.html`, `src/monsters-demo.js`, `tools/shoot-monsters.js`, `monsters-nuovi.html`, `src/monsters-nuovi-demo.js`, `tools/shoot-nuovi.js`.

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

- `MONSTERS[id]` = `{ nome, descrizione, altezza, posto: 'porta' | 'corridoio', stati, gait: { speed, runSpeed }, scare: ['lunge', 'lunge2'], durations: { stato: secondi }, tempi, scena, rara }`. `scena` = dove mostrarlo, luce, entrata, distanza della camera; `rara: true` (solo `padrone`) = da evento raro.
- Istanza: `group, id, height, meta, states, state, stateTime, target, material, update, setState(nome, at?), setTarget(x, y, z), facePoint(v), contacts(), triangles(), dispose(), durations, tempi` (gli ultimi due sono i secondi veri, gia' scalati da `scareScale`).
- `opts`: `scareScale` (1 = normale, 0.7 = scatti piu' corti, >1 piu' lenti), `fps, scale, shadow, side (+1/-1: stipite di peek), glow, door { hw, h, z }, room { hw, h }, target [x, y, z]` (occhi di chi guarda, nello spazio del mostro; default `[0, 1.5, 1.25]`), `onEvent(nome, dati)`.
- Stati: `idle approach walk run turn unfold retreat reveal peek lunge lunge2`. Mancano `turn` a piegato, mani, soffitto e tremito, `peek` a soffitto: controllare `m.states`. `setState` con uno stato che manca restituisce `false` e va in `idle`.
- Uno scatto e' una piccola scena: ti nota, carica, tempo falso, attacco, tenuta viva, uscita. Dura 2,8-3,6 s, uscita compresa (`padrone` 5,5); `durations.lunge` e' la durata totale esatta.
- `MONSTERS[id].tempi.lunge` = `{ windup, beat, attack, hold, exit, end }` in secondi dall'inizio: `attack` = parte il colpo, `hold` = e' arrivato alla faccia. Il colpo sonoro forte va su `attack`, o su `hold` per quelli lenti.
- Eventi: `step { side, heavy }`, `hand { side }`, `drag`, `crack`, `breath`, `cloth`, `windup`, `beat`, `attack`, `hold`, `exit`.
- Gli occhi seguono `target` da soli. Dopo `end` rimettere `idle` o nascondere il mostro.
- Strascico, valigia, parete, piegato, compasso, groviglio e tre sono bassi: con la camera a 1,25 m la carica resta sotto il quadro. Partire da 1,8-2,2 m (vedi `scena`) e stringere su `attack`.
- Pittura a fette (telefoni): `PAINT.defer = []` prima di `buildMonster`, poi eseguire i lavori raccolti (`{ n, fn }`, `fn(i)` per i da 0 a n-1) un po' per fotogramma e chiudere con `m.rig.repaint()`. Con `null` (default) dipinge subito; i due risultati sono identici per tutti e 25.
- Se il gioco non sposta `group`, il passo avanza da solo a `gait.speed`. I piedi a terra restano fermi nel mondo anche tra un fotogramma d'animazione e l'altro.

## Gli undici

| id | regola rotta | andatura | scatti |
| --- | --- | --- | --- |
| `lungo` | testa piegata contro il soffitto | trampoliere, passi da quasi due metri | scende dal soffitto di traverso, bocca chiusa; prima le mani, poi la faccia |
| `senzavolto` | pelle tirata sopra orbite e bocca | a tentoni, mancano dei fotogrammi | una mano e il profilo che ascolta; si copre, apre, urla |
| `piegato` | spezzato all'indietro | a ponte, su mani e piedi, di schiena | faccia capovolta che gira; guancia sul bordo basso e una mano |
| `doppio` | un secondo busto dal fianco | zoppica, il peso tira da una parte | si sporge quello che dorme; due mezze facce |
| `bocca` | mandibola fino al petto | scivola, non si vede il passo | la bocca si mangia l'obiettivo; solo gli occhi, dal basso |
| `cucito` | porta la testa in mano, mano sul collo | trascina una gamba, la testa fa da lanterna | la testa appesa per i capelli, muta; la mano del collo in camera |
| `mani` | sei braccia dalla schiena | ragno sulle mani, corpo molle appeso | gabbia di mani e poi la faccia; appeso molle, alza la testa |
| `stirato` | collo di un metro e mezzo | la testa sta ferma nell'aria, poi scatta avanti | di profilo dal bordo destro; striscia e poi guarda dall'alto |
| `soffitto` | pancia contro il soffitto | fermo, poi uno scatto, poi fermo | si sgancia come un pipistrello; capelli, poi solo gli occhi |
| `lenzuolo` | due persone sotto un telo | quattro piedi fuori tempo | palmi e faccia che succhia il telo; il telo vuoto si rialza |
| `tremito` | tre facce in una | immobile, ma ogni volta piu' vicino | tripla faccia; fermo, poi parte |

## I sette nuovi

| id | regola rotta | scatti |
| --- | --- | --- |
| `torto` | busto e gambe guardano da parti opposte | si svita; appoggiato al muro, un occhio |
| `rovescio` | cammina rovesciato, pancia in su | si ferma prima, la testa si corica; sale capovolto |
| `portatesta` | la testa e' una cosa che porta | la presenta e la gira; cade dal colletto, presa al volo capovolta |
| `parete` | vive sul muro | mezza faccia lungo il muro, piano; cade dal soffitto |
| `strascico` | si trascina sulle braccia | molla con la bocca; mento sulle mani al bordo basso |
| `valigia` | sta tutto in una valigia | dito sulle labbra; mani sui tuoi occhi, poi si alza |
| `tre` | tre corpi in fila, uno solo | si impenna e cade; due facce |

## I sette abomini

| id | idea impossibile | andatura | scatti |
| --- | --- | --- | --- |
| `compasso` | piegato in due come una sdraio | apre e chiude i due telai | si ribalta in piedi, testa coricata a bocca chiusa; mani al soffitto, faccia capovolta |
| `colonna` | busti che escono da busti | le mani di sotto camminano, l'onda sale | cade come un albero; rientra in se' e mani non sue gli aprono la bocca |
| `groviglio` | ruota di braccia, al centro una faccia sempre dritta | rotola sui palmi | le braccia si aprono e il dormiente apre gli occhi; palmi sull'immagine |
| `sfasato` | meta' davanti e meta' dietro separate | le due meta' fuori tempo | la meta' dietro arriva e ti mostra la nuca; si aprono come porte |
| `cappotto` | persona vuota che si riempie d'aria | un respiro a passo | si sgonfia e torna troppo piena; piatta come un panno |
| `sedia` | uomo e sedia, una cosa sola | un angolo alla volta | dondola e ti cade addosso; si accosta e piega la testa |
| `padrone` (rara) | faccia alta quanto il corridoio, portata da mani normali | scivola a 0,26 m/s | resta solo pelle, poi si apre un occhio; le sue mani gli aprono la bocca e ne escono altre due |

## Visualizzatore e verifica

`monsters.html?m=<id>&state=<stato>&cam=porta|vicino|corridoio&t=<s>&move=0&yaw=90&z=<m>&side=-1&label=0`. Tasti: frecce = mostro/stato, C = camera, spazio = ferma, R = riparte.

```
python3 -m http.server 8411
node tools/shoot-monsters.js http://localhost:8411 [id,id|tutti] [check|walk|scare|idle|all]
```

`check`: nessun errore o NaN in ogni stato, triangoli, ms per scatto d'animazione, scivolata dei piedi (deve stare sotto 2 cm). Il resto salva `shots/mostri-tutti.png`, `mostri-camminata-<primo id>.png`, `mostri-scatto-<primo id>.png` (sei mostri per foglio).

```
node tools/shoot-nuovi.js <id,id|tutti> striscia shots/mostri-scatti-%.jpg 11 1     # i due scatti, 11 fotogrammi
node tools/shoot-nuovi.js <id,id> corpo <file-%.jpg>                                # studio, camminata, entrate
node tools/shoot-nuovi.js <id> misura                                               # scivolata, eventi, triangoli, ms
```

Fogli: `shots/mostri-finali.jpg` (le 50 pose finali a confronto), `shots/mostri-scatti-<id>.jpg`, `shots/mostri-corpo-<id>.jpg` e `-s.jpg` (i sette abomini).
