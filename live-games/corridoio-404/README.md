# Corridoio 404

Mini-gioco horror per le LIVE di TikTok. Un corridoio in 3D (stile PS1/PS2 con texture in pixel art),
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

| Azione | Tasti / tocco |
|---|---|
| Porta sinistra | `←` oppure `A`, o tocca la metà sinistra |
| Porta destra | `→` oppure `D`, o tocca la metà destra |
| Inizia | tocco, `Invio` o `Spazio` |
| Audio on/off | `M` |
| Pannello di test | `` ` `` oppure `F2` |

## Cosa fa la chat

- Commento `1` / `sinistra` / `sx` oppure `2` / `destra` / `dx`: voto (barra a due colori). È solo un consiglio;
  se il tempo scade si apre la porta più votata.
- Like: ricaricano la torcia (la scena si illumina davvero). Follow e condivisioni danno una ricarica più grande.
- Regali (diamanti × quantità):

| Diamanti | Effetto |
|---|---|
| 1–9 | Ricarica la luce |
| 10–49 | Aiuto: un amuleto (assorbe un incontro) oppure la porta sicura si illumina |
| 50–199 | Sabotaggio: buio, porte scambiate, tempo dimezzato o indizio falso |
| 200+ | LA CACCIA: per 5 stanze il tempo è dimezzato e compare il nome di chi l'ha lanciata |

Ogni 10 stanze c'è una prova (ripeti la sequenza di porte che lampeggiano, oppure scelte veloci in fuga)
e cambia l'ambiente: hotel, ospedale, scuola, cantina, poi varianti.

## Parametri URL

| Parametro | Significato |
|---|---|
| `ws=ws://host:porta` | Sorgente eventi (default `ws://localhost:8787`, riprova ogni 3 s). `ws=off` la disattiva |
| `demo=1` | Spettatori finti (voti, like, regali) |
| `autoplay=1` | Gioca da solo (`skill=0..1` quanto è bravo, default 0.8) |
| `speed=N` | Velocità del tempo di gioco (per i test) |
| `room=N` | Parte dalla stanza N |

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
