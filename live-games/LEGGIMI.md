# Giochi Live

Due mini giochi horror per live TikTok: **Corridoio 404** e **La Veglia**.

## Avvio con un clic (Windows)

1. Installa [Node.js](https://nodejs.org) (versione LTS), una volta sola.
2. Fai doppio clic su `Gioca.vbs`.

Non compare nessuna finestra nera e nessun indirizzo: si apre solo la finestra del
gioco, senza barra del browser. La prima volta ci mette qualche secondo in più perché
scarica ciò che serve. Chiudendo la finestra del gioco si ferma tutto.

## Impostazioni

Apri `impostazioni.txt`:

- `username=` il tuo nome utente TikTok, senza @. Vuoto = modalità di prova con eventi finti.
- `gioco=` `corridoio-404` oppure `la-veglia` per aprirlo subito. Vuoto = menu di scelta.

## In live

Avvia la live, poi `Gioca.vbs`, e cattura la finestra del gioco con TikTok LIVE Studio
in formato verticale.

Se qualcosa non parte, il motivo è scritto in `bridge/ultimo-avvio.log`.
