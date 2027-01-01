# La Veglia

Mini-gioco horror per le LIVE di TikTok. Sei dietro la porta di casa, di notte, dalle 00:00 alle 06:00.
Qualcuno bussa: è una persona vera (uno spettatore) o un **mimic** che la imita? Hai due tasti: **apri** o **sbarra**.
Lo schermo è quasi solo la scena: niente pannelli, barre o cornici. Le uniche scritte sono il nome di chi bussa e, a fine partita, i numeri.

Grafica: scena 3D (three.js) nello stile "PSX ibrido" spostato verso il lato PS2 (480x854 interni ingranditi senza filtro,
texture in pixel art, retino fine, nebbia leggera). `?low=1` la porta a 360x640 per i computer lenti.

## Come si apre

Serve un server statico qualsiasi (i moduli JS non partono da `file://`):

```
cd live-games/la-veglia
python3 -m http.server 8080
# poi apri http://localhost:8080/
```

Nessuna build, nessuna dipendenza esterna, nessun CDN (three.js è in `lab/vendor/`).
Formato 9:16 (1080x1920 logici), si adatta alla finestra. Serve WebGL.

## Comandi (solo due)

Il mondo è il comando: non ci sono tasti disegnati.

| Azione | Tocco / mouse | Tastiera |
|---|---|---|
| Apri la porta / "resta dentro" | metà destra dello schermo (lato maniglia) | `A` o `←` |
| Sbarra la porta / "fuori" | metà sinistra dello schermo (lato spranga) | `S` o `→` |
| Inizia | tocca lo schermo | `Spazio` / `Invio` |
| Audio sì/no | | `M` |
| Pannello debug | | `D` |

Nei primi turni due piccoli segni in basso (spranga a sinistra, porta a destra) ricordano i due lati, poi spariscono.
L'audio (tutto generato con WebAudio) parte dopo il primo tocco o tasto.

## Regole in breve

- Ogni ora bussano 4 visitatori. Dietro il vetro smerigliato vedi la persona; sotto il vetro, piccolo, il suo nome.
- **Umano**: apri → entra in casa (anima salvata). Se lo sbarri o lasci scadere il tempo perdi una candela.
- **Mimic**: ha **un solo** dettaglio sbagliato. Sbarralo. Se lo apri (o scade il tempo) entra: perdi una candela e lui si nasconde tra i salvati.
- **Controllo in casa**: dopo un paio di visite i sospetti sfilano uno alla volta nell'ingresso. Stessi due lati: destra = resta, sinistra = fuori. Il dettaglio sbagliato del mimic compare a scatti. Un solo tentativo: se butti fuori un umano (o nessuno) perdi un'anima.
- **Boss** (regalo grande): sembra normale e ogni tanto mostra il vero volto. Sbarra solo in quel momento, 3 volte (un'asse per colpo). Sbarrare prima toglie tempo; aprire o far scadere il tempo lo fa entrare.
- 3 candele = 3 errori. A zero: schermata finale (ora, notte, anime, record, classifiche) e ripartenza automatica dopo ~8 s. All'alba (06:00) +1 candela e la notte dopo è più difficile.
- Record e classifiche (top 5 anime salvate, top 5 regali) restano in `localStorage` e si vedono solo nella schermata finale.

### La vera forma

Alla porta un mimic sembra una persona qualunque con un solo dettaglio sbagliato. Se gli apri, sulla soglia si trasforma
in un mostro (senza sangue: fanno paura forma e movimento) e ti arriva addosso; il dettaglio era un indizio vero
(collo lungo → Lo Stirato, sorriso → La Bocca, troppe dita → Le Mani o Il Cucito, niente ombra → Il Tremito o Sotto il Lenzuolo...).
Il mimic nascosto, quando lo butti fuori, se ne va con la sua vera forma. Il boss è un mostro fin dall'inizio, contro il vetro:
sbarra quando scosta i capelli e mostra la faccia (la luce delle scale si alza).

### I dettagli sbagliati (tutti visivi, nessuno da leggere)

troppe dita · sorriso troppo largo · collo piegato · terzo occhio · braccio troppo lungo · collo troppo lungo ·
occhi gialli a fessura che sbattono di lato · il fiato non appanna il vetro · nessuna ombra · ombra con le corna.

### Dove sono le informazioni (tutte dentro la scena)

- **Vite**: tre candele vere sulla mensola a destra della porta. Una si spegne a ogni errore.
- **Ora**: l'orologio a muro (una notte = un giro da mezzanotte alle sei).
- **Anime salvate**: i cappotti appesi a sinistra (col colore di chi è entrato) e un numerino tenue sopra.
- **Luce dei like**: è la luminosità reale della scena e della lanterna in basso a destra. Scende da sola.
- **Tempo per decidere**: non c'è una barra. Chi è fuori bussa sempre più in fretta, la luce delle scale trema, parte il battito, i bordi si scuriscono.
- **Consiglio della chat**: un alone tenue dal lato della maniglia (apri) o della spranga (sbarra).
- **Regali / follow / share**: una riga piccola in alto a sinistra (avatar + nome) che svanisce; l'effetto si vede nel mondo.

## Cosa fanno gli spettatori

| Evento | Effetto |
|---|---|
| Commento | lo spettatore entra in coda: sarà uno dei prossimi a bussare (nome + avatar) |
| Commento con "apri" / "chiudi" / "sbarra" | voto: alone sul lato maniglia o sul lato spranga (uno a testa per visitatore, non vincolante) |
| Like | olio nella lanterna: più luce nella scena. Con poca luce si vede peggio, mai niente |
| Follow / Share | piccolo bonus di luce + riga col nome |
| Regalo 1–9 diamanti | olio: molta luce |
| Regalo 10–49 | lampo: un cerchio sottile sul dettaglio sbagliato, oppure (se è umano) si accende il lato della maniglia |
| Regalo 50–199 | sabotaggio a caso: folata (spegne quasi la lanterna), tempo dimezzato al prossimo visitatore, oppure un secondo visitatore subito dopo |
| Regalo 200+ | chi ha regalato diventa il BOSS mimic col suo nome |

Le soglie (diamanti x quantità) e tutti i numeri del gioco sono in `js/config.js` (`CONFIG.gifts`, ecc.).
Niente dipende da tempi stretti della chat: gli eventi possono arrivare in ritardo.

## Parametri URL

- `?ws=ws://host:porta` — indirizzo del bridge (default `ws://localhost:8787`; `?ws=off` lo disattiva). Riconnessione silenziosa ogni 3 s; senza server il gioco funziona lo stesso.
- `?demo=1` — spettatori finti che commentano, mettono like, regalano.
- `?autoplay=1` — un'IA preme i tasti (sbagliando ogni tanto).
- `?speed=N` — velocità del tempo (per i test).
- `?mute=1` — senza audio.
- `?low=1` — scena a 360x640 invece di 480x854; `?low=0` — sempre 480x854. Senza parametro il gioco decide da solo: se sulla schermata iniziale resta sotto 24 fps per qualche secondo, lo ricorda e riparte a 360x640.
- `?monsters=0` — spegne i mostri e torna allo spavento semplice.

## Eventi

Un'unica funzione `handleLiveEvent(evt)` (globale), chiamata dal WebSocket (un JSON per messaggio) e dal pannello debug:

```
{type:"comment", user:{id,name,avatar}, text}
{type:"like",    user, count}
{type:"gift",    user, giftName, diamonds, count}
{type:"follow",  user}
{type:"share",   user}
```

## File

- `index.html` — due canvas sovrapposti: WebGL (scena) e 2D (i pochi segni sopra).
- `js/config.js` — tutti i numeri. `js/game.js` — regole, stato, segni 2D. `js/live.js` — WebSocket, demo, pannello debug.
- `js/audio.js` — suoni procedurali. `js/art.js` — avatar e piccole icone della schermata finale.
- `js/scene3d.js` — l'ingresso dell'appartamento, la porta, candele, orologio, cappotti, i visitatori 3D e i loro dettagli sbagliati.
- `lab/` — copia **non modificata** di `style-lab/src`, `style-lab/vendor` e `style-lab/assets` (pipeline "PSX ibrido", materiali, texture, `buildFigure`, `buildMonster`). Per aggiornare basta ricopiare quelle cartelle. I corpi usano la mesh base di MakeHuman (CC0): crediti e licenze in `lab/assets/CREDITS.md` e `lab/assets/makehuman/`.
