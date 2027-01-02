# Ponte TikTok LIVE

Collega la tua live TikTok ai giochi (`la-veglia`, `corridoio-404`): legge commenti,
like, regali, follow e condivisioni e li manda al gioco aperto nel browser.

## Uso

Serve Node.js 18 o superiore. La prima volta:

```bash
npm install
```

Per provare senza andare in live (eventi finti):

```bash
node server.js --demo
```

Per collegare una live vera (devi essere già in live):

```bash
node server.js il_tuo_username
```

Poi apri nel browser uno dei due indirizzi stampati dal ponte:

- http://localhost:8080/la-veglia/
- http://localhost:8080/corridoio-404/

e cattura quella finestra con TikTok LIVE Studio o OBS in formato verticale 9:16.

## Da sapere

- Il collegamento usa `tiktok-live-connector`, una libreria **non ufficiale**: può
  smettere di funzionare quando TikTok cambia qualcosa, e il suo servizio di firma
  ha limiti di utilizzo gratuiti.
- Il collegamento a una live vera non è stato provato in fase di sviluppo: è stata
  verificata solo la modalità demo.
- I regali "a serie" (es. tante rose di fila) hanno effetto subito: a ogni aggiornamento si
  conta solo la differenza.
- `doni.js` scarica elenco e immagini dei doni da TikTok e li tiene in `cache/`; `../doni.json`
  dice quale dono fa cosa.
- Porte: WebSocket `8787`, pagina web `8080` (modificabili con `WS_PORT` e `HTTP_PORT`).
