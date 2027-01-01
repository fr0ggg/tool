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

## Parametri URL

| Parametro | Significato |
|---|---|
| `ws=ws://host:porta` | Sorgente eventi (default `ws://localhost:8787`, riprova ogni 3 s). `ws=off` la disattiva |
| `demo=1` | Spettatori finti (voti, like, regali) |
| `autoplay=1` | Gioca da solo (`skill=0..1` quanto è bravo, default 0.8) |
| `speed=N` | Velocità del tempo di gioco (per i test) |
| `room=N` | Parte dalla stanza N |
| `res=360` | Forza la risoluzione interna bassa (360x640). Di default è 480x854 e scende da sola se il PC è lento |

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
- `js3d/` scena three.js: `world.js` (corridoio, porte, indizi, creatura, camera), `material.js`, `tex.js`
- `retro/` copie non modificate dei moduli di `style-lab` (stile 8 "PSX ibrido": `post.js`, `textures.js`, `figure.js`, `icons.js`, `pipeline.js`...): per aggiornare il look basta ricopiarli
- `vendor/` three.js
