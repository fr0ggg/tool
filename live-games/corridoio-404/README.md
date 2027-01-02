# Corridoio 404

Mini-gioco horror per le LIVE di TikTok. Un corridoio in 3D (stile PS2/PS1, quasi realistico, senza interfaccia),
in fondo due porte: dietro una c'è qualcosa. Guarda gli indizi, scegli, vai avanti.
Lo streamer gioca, la chat vota e i regali aiutano o sabotano.

## Come aprirlo

Serve un piccolo server locale (i moduli JS non partono da `file://`):

```
cd live-games/corridoio-404
python3 -m http.server 8080
```

Poi apri `http://localhost:8080/` nel browser e cattura la finestra in 9:16.
Nessuna installazione, nessuna build, nessuna dipendenza da internet (three.js è in `vendor/`).

## Comandi

Sullo schermo non ci sono bottoni: le porte sono i bottoni.

| Azione | Tasti / tocco |
|---|---|
| Porta sinistra | tocca la porta (o la metà sinistra dello schermo), `←` oppure `A` |
| Porta destra | tocca la porta (o la metà destra), `→` oppure `D` |
| Inizia | tocco, `Invio` o `Spazio` |
| Audio on/off | `M` |
| Pannello di test | `` ` `` oppure `F2` |

## Come si legge lo schermo (quasi niente interfaccia)

- **Tempo**: la lampada del corridoio si abbassa e sfarfalla sempre più in fretta, il battito sale, i bordi si chiudono.
- **Luce (like)**: è la luminosità vera della scena e della torcia. Follow e condivisioni ricaricano di più.
- **Vite**: tre candele sulla mensola tra le due porte; si spengono.
- **Voti della chat** (`1` / `sinistra` / `sx`, `2` / `destra` / `dx`): puntini fiochi sull'architrave di ogni porta.
  È solo un consiglio; se il tempo scade si apre la porta più votata.
- **Stanza**: numero piccolo in alto a sinistra e targhe sulle porte. Il record compare solo a fine partita.
- **Amuleto**: un ciondolo appeso alla lampada; si spezza al posto tuo.
- **Regali**: una riga piccola (avatar + nome) per 2 secondi in alto a destra; l'effetto si vede nel mondo.

| Diamanti (× quantità) | Effetto |
|---|---|
| 1–9 | Ricarica la luce |
| 10–49 | Aiuto: un amuleto, oppure una luce calda forte sotto la porta sicura |
| 50–199 | Sabotaggio: buio, porte scambiate, tempo dimezzato o indizio falso |
| 200+ | LA CACCIA: per 5 stanze il tempo è dimezzato, la luce diventa rossa e un'ombra ti segue |

Ogni 10 stanze c'è una prova (le porte si illuminano in sequenza: ripetila; oppure scelte veloci in fuga)
e cambia l'ambiente: hotel, ospedale, scuola, cantina, poi varianti.

## Movimento, porte, spaventi, atmosfera

- **Camminata in prima persona** (`js3d/walk.js`): i passi nascono dai metri percorsi (oscillazione, peso da un piede all'altro, piccolo colpo all'appoggio), lo sguardo deriva piano, la torcia segue con un attimo di ritardo. Il suono del passo cambia col pavimento (moquette, legno, pietra).
- **Oltre la porta** c'è un tratto vero di corridoio (pareti, soffitto, lampada morta, un lume in fondo nella nebbia): ci entri camminando nel buio e ne esci nel tratto successivo, senza stacco.
- **Porte con carattere**: normale, lenta che cigola, incastrata (due strattoni e cede), spinta da dentro, maniglia che scende e poi una lunga attesa. Il modo in cui si apre **non dipende** da cosa c'è dietro. Ogni tanto la porta si richiude di schianto alle tue spalle.
- **Spaventi** (`js3d/scares.js`), otto coreografie a rotazione: sbircia dallo stipite e ti viene addosso; una valigia sulla soglia si apre; ti volti e arriva di corsa dal corridoio; dentro non c'è niente e poi è dietro di te; buio-luce ed è più vicino, tre volte; scende dall'alto; in fondo, lento, poi corre; gira intorno allo stipite mentre entri. Più l'arrivo dal corridoio (prove) e un **falso spavento** oltre la porta giusta. Ognuna: attesa, colpo, tenuta, camera buttata indietro. Un solo lampo per spavento, mai più di 3 bui al secondo.
- **Atmosfera** (`js3d/atmo.js`), rara, una cosa alla volta, molte stanze ferme: lampada che muore e riparte, luci che si spengono verso di te, una maniglia che si muove da sola, la porta da cui sei entrato che si chiude mentre ti volti (più avanti c'è qualcuno nello spiraglio), qualcosa che esce da una tenda laterale ed entra nell'altra, un'ombra sotto la porta, il quadro che cade, un pannello del soffitto che si sposta, uno spiffero che gonfia tende e pianta, il fiato che si vede, un lampo da fuori. Sempre: pulviscolo, falene intorno alla lampada in alcune stanze, macchie che aumentano con la profondità.
- **La Caccia**: chi ti segue corre davvero e si avvicina mentre il tempo finisce; lo vedi quando ti volti entrando e in due occhiate alle spalle mentre scegli.
- Parametri per le prove: `scare=rush|case|behind|backrun|blink|drop|sprint|grab|corridor`, `var=1|2` (quale dei due scatti), `door=normal|creak|stuck|pushed|long`, `safe=false`, `atmo=<evento>`, `vlit=1` (tutta la luce per vertice).

## Chi c'è dietro la porta sbagliata

Non una persona: una delle 24 aberrazioni (più una, rarissima) di `retro/monsters.js`. Ognuna ha due scatti diversi, che si alternano. Niente sangue: fanno paura la forma e il movimento.

- Più vai avanti, peggiori sono. Dalla stanza 1: Senza Volto, La Bocca, Il Torto, Il Rovescio, Il Lungo. Dalla 3: Portatesta, Lenzuolo, Piegato, Cappotto. Dalla 6: Doppio, Cucito, Tremito, Sfasato, Sedia. Dalla 10: Stirato, Valigia, Parete, Soffitto, Compasso. Dalla 15: Mani, Strascico, I Tre, Groviglio, Colonna.
- Lo stesso mostro non torna prima di circa 6 stanze.
- Prove ogni 10 stanze: uno dei più forti (Mani, Groviglio, Tre, Colonna, Strascico, Soffitto, Compasso).
- La Caccia: chi ti segue corre davvero, con il suo passo, ed è lo stesso per tutta la caccia.
- I mostri si costruiscono solo mentre lo schermo è nero, così il gioco non scatta.
- Chi esce, quando, da dove e con quale inquadratura si cambia in cima a `js3d/creature.js` (`PLAN`, `KINDS`, `FRAME`). La messa in scena è in `js3d/scares.js`.

- Ogni scatto è una piccola scena (ti nota, carica, si ferma, attacca, faccia, se ne va). I tempi li dice la libreria (`tempi`); camera, luce e suono li seguono. Tutto lo spavento dura al massimo 4,3 secondi.

## Stanze uniche

Ogni 4-6 stanze (la prima tra la 3 e la 5) il corridoio non è più un corridoio. La scelta resta: sinistra o destra. Nessuna torna prima di aver visto le altre. Codice: `js3d/scenari.js`, regole in `CONFIG.scene`.

| `scena=` | Cosa succede |
|---|---|
| `acqua` | Il corridoio è allagato e riflette qualcuno che non c'è |
| `sottosopra` | Cammini sul soffitto |
| `ascensore` | Dentro una cabina con due porte d'acciaio; qualcosa apre la botola |
| `torre` | Tromba delle scale vista dal fondo, qualcuno scende |
| `corsia` | Dormitorio: sotto un lenzuolo c'è qualcosa |
| `armadi` | Sei a letto, due armadi |
| `allunga` | Il corridoio si allunga mentre guardi |
| `specchio` | Bagno: nello specchio non sei solo |
| `tavola` | Una cena di invitati fermi |

## Eventi rari

Comuni (circa 1 stanza su 15), rari (1 su 40), rarissimo (1 su 150). Prima escono quelli mai visti. Un regalo da 200+ diamanti ne fa partire uno 35 volte su 100, e la Caccia comincia dalla stanza dopo. Codice: `js3d/rari.js`, regole in `CONFIG.rari`.

- Comuni: `treno`, `orme`, `sedia`, `falene`, `neve` (il tempo si ferma), `lumini`.
- Rari: `folla`, `occhio` (guarda la porta sbagliata), `sopra`, `dono` e `botola` (regalano qualcosa).
- Rarissimo: `rara`, il Padrone. Si vede solo qui.

## Sul telefono, da soli

`js/mobile.js` si accende solo con `window.MOBILE = true` messo prima degli script del gioco (oppure `?mobile=1` per provarlo). Senza, non cambia nulla.

- Schermo pieno in verticale da 3:4 a 9:22,5: la larghezza della vista resta quella, cambia l'altezza. Di traverso il riquadro sta al centro.
- Tocco: metà sinistra o destra. La prima volta due tocchi pulsano sulle porte. Icona del muto solo sul titolo.
- Nessuna chat e nessun collegamento: la luce cala in 35 secondi e si riguadagna a ogni porta giusta; caccia e sabotaggi arrivano da soli. Se il tempo finisce, si apre la porta sbagliata. Dopo la fine si riparte con un tocco.
- 30 fotogrammi al secondo, risoluzione 360 di larghezza che sale a 480 o scende a 300 da sola, pausa quando la pagina non si vede.
- Le regole si cambiano in cima a `js/mobile.js`.

## Parametri URL

| Parametro | Significato |
|---|---|
| `ws=ws://host:porta` | Sorgente eventi (default `ws://localhost:8787`, riprova ogni 3 s). `ws=off` la disattiva |
| `mobile=1` | Modo telefono (vedi sopra) |
| `demo=1` | Spettatori finti (voti, like, regali) |
| `autoplay=1` | Gioca da solo (`skill=0..1` quanto è bravo, default 0.8) |
| `speed=N` | Velocità del tempo di gioco (per i test) |
| `room=N` | Parte dalla stanza N |
| `res=360` | Forza la risoluzione interna bassa (360x640). Di default è 480x854 e scende da sola se il PC è lento |
| `res=480` | Blocca la risoluzione a 480x854 (niente discesa automatica) |
| `mon=<id>` | Solo per le prove: dietro la porta sbagliata c'è sempre quel mostro (`senzavolto`, `bocca`, `torto`, `rovescio`, `lungo`, `portatesta`, `lenzuolo`, `piegato`, `doppio`, `cucito`, `tremito`, `stirato`, `valigia`, `parete`, `soffitto`, `compasso`, `groviglio`, `colonna`, `cappotto`, `sfasato`, `sedia`, `mani`, `strascico`, `tre`) |
| `scena=<id>` | Solo per le prove: ogni stanza è quella stanza unica. `no` = mai |
| `raro=<id>` | Solo per le prove: ogni stanza ha quell'evento raro. `no` = mai |
| `sight=1` | Solo per le prove: l'avvistamento lontano oltre la porta giusta a ogni stanza |

## Eventi in ingresso

Messaggi JSON sul WebSocket, gestiti da `handleLiveEvent(evt)` in `js/game.js`:

```
{type:"comment", user:{id,name,avatar}, text}
{type:"like",    user, count}
{type:"gift",    user, giftName, diamonds, count}
{type:"follow",  user}
{type:"share",   user}
```

## File

- `js/` logica, audio, HUD 2D, collegamento live (script classici)
- `js3d/` scena three.js: `world.js` (corridoio, porte, indizi, camera, luci), `walk.js`, `scares.js`, `atmo.js`, `side.js` (tende, porta alle spalle, pianta, tremolio delle luci limitato a 3 cali al secondo), `loops.js` (ronzio, orologio, vento, respiro), `creature.js` (quale mostro, quando, inquadratura), `material.js`, `tex.js`
- `retro/` copie non modificate dei moduli di `style-lab` (stile 8 "PSX ibrido": `post.js`, `textures.js`, `figure.js`, `human-base.js`, `monsters.js`, `icons.js`, `pipeline.js`...): per aggiornare il look basta ricopiarli
- `vendor/` three.js

- `js/snd.js` ponte verso l'audio: il gioco chiama solo `Snd.*`, che usa `AudioSys.play/loop/monster/scare/ambience`.

## Crediti

- Corpo umano di base (`retro/human-base.js`): derivato dalla base mesh, dallo scheletro e dai pesi di MakeHuman (https://github.com/makehumancommunity/makehuman), Copyright (c) 2020-2021 Data Collection AB, Joel Palmius, Jonas Hauquier, licenza CC0 1.0 Universal. Dettagli e testi della licenza in `retro/assets/CREDITS.md` e `retro/assets/makehuman/`.
- three.js (`vendor/`): licenza MIT.
