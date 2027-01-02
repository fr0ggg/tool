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
- `legenda=` `si` o `no`: la fila dei doni in alto. Durante il gioco la accendi e spegni con il tasto **L**.

## Andare in live, passo per passo

1. Scrivi il tuo nome utente in `impostazioni.txt` e salva.
2. Avvia la live con TikTok LIVE Studio, in verticale.
3. Fai doppio clic su `Gioca.vbs` e cattura quella finestra.
4. Guarda il puntino in basso al centro: **verde** = collegato alla tua live, **rosso** = non ancora
   (riprova da solo), **giallo** = modalità di prova.
5. Fatti mandare una rosa: in alto compaiono l'@utente di chi dona, il dono e l'effetto.

La prima volta fai una live breve di prova. Il collegamento usa una libreria non ufficiale:
se TikTok cambia qualcosa può smettere di funzionare finché non viene aggiornata.

## Doni

Nomi, prezzi e immagini originali vengono scaricati da TikTok all'avvio (serve internet), anche in modalità di prova.
Se un dono qui sotto da te non esiste, viene sostituito con quello più vicino di prezzo.

| Monete | Dono | Corridoio 404 | La Veglia |
|---|---|---|---|
| 1 | Rosa | luce | olio per la lanterna |
| 5 | Cuore con le dita | luce sotto la porta giusta | lampo: si vede chi c'è davvero |
| 30 | Ciambella | amuleto, salva da un mostro | una candela (vita) |
| 100 | Festoni | sabotaggio | sabotaggio |
| 299 | Corgi | evento raro | evento raro |
| 1000 | Galassia | la caccia | arriva il boss |
| 29999 | Leone | il mostro raro | l'evento più raro |
| 5000+ | qualsiasi altro | il mostro raro | l'evento più raro |

Sotto ogni dono c'è scritto in inglese cosa fa. Nella Veglia la chat vota scrivendo `open` o `close` (oppure `apri` / `chiudi`),
nel Corridoio `left` / `right` o `1` / `2`.

Gli altri doni valgono come l'ultima riga che raggiungono con le monete. Per cambiare doni o effetti
modifica `doni.json` e riapri il gioco.

## Cosa succede in live

- **Il mostro con il nome di chi dona:** chi manda la Galassia dà nome e foto al mostro che insegue (Corridor) o al boss alla porta (Vigil).
- **Top gifter:** ogni tanto, per pochi secondi, compare chi ha donato di più nella serata. Si azzera dopo 4 ore di pausa.
- **Linea dei like:** sta sotto la legenda. Quando è piena arriva un evento raro. L'obiettivo si adatta da solo al ritmo della chat.
- **Chi indovina:** 3, 5, 10... voti giusti di fila e il nome compare per un momento.
- **La sfida di tutta la chat:** ogni 10 minuti circa. Barra rossa da svuotare in 32 secondi con like e voti
  (Corridor: `1` o `2`, la porta giusta; Vigil: `close`). Se si vince tornano le vite, se si perde ne va via una.

In `doni.json`, alla voce `regole`, puoi cambiare like da raggiungere e minuti tra una sfida e l'altra, o spegnere il top gifter.

Se qualcosa non parte, il motivo è scritto in `bridge/ultimo-avvio.log`.
