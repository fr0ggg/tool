# Arena delle Idee — come è fatto l'archivio

Il giocatore scrive una parola (in chat o nella barra delle idee) e il gioco gliela trasforma in
un'arma, un alleato, un veicolo, un potere... Tutto passa da **un archivio di voci**: ogni voce
dice quali parole la richiamano, che cosa fa (un *comportamento*) e che aspetto ha (un *modello*).
Il motore fa il resto. Per questo aggiungere un oggetto costa **una riga**.

## Dove stanno le cose

| File | Cosa contiene |
| --- | --- |
| `src/ArenaIdee/Shared/Archivio/Oggetti/NN_Nome.luau` | le voci, un file per categoria |
| `src/ArenaIdee/Shared/Archivio/Modificatori.luau` | parole che cambiano un oggetto (gigante, di fuoco, doppio…) |
| `src/ArenaIdee/Shared/Archivio/Ultimate.luau` | le ultimate e gli schemi ("pioggia di …", "esercito di …") |
| `src/ArenaIdee/Shared/Tipi.luau` | i 17 comportamenti, i loro parametri e i valori di base |
| `src/ArenaIdee/Shared/Modelli/Elenco.luau` | i modelli disponibili e le loro varianti |
| `src/ArenaIdee/Shared/Colori.luau` | i colori con un nome |

## Formato di un file di voci

```lua
-- Archivio: Animali
return {
	cat = "Animali",
	voci = {
		{ id = "cane", n = "cane,cagnolino,cucciolo|dog,puppy", k = "summon", m = "quad:dog", c = "pelo_marrone,pelo_chiaro", d = 12, x = { atk = "bite", hp = 110 } },
		{ id = "squalo", n = "squalo,squalo bianco|shark,great white", k = "summon", m = "fish:shark", c = "grigio,bianco", d = 30, x = { atk = "charge", hp = 200 }, desc = "Nuota nella terra e azzanna da sotto" },
	},
}
```

Una voce per riga. Campi:

| Campo | Obbligatorio | Cosa è |
| --- | --- | --- |
| `id` | sì | nome interno unico: minuscole, numeri e `_` (`palla_di_neve`) |
| `n` | sì | i nomi che la richiamano: **italiano** separati da virgole, poi `|`, poi **inglese**. Il primo nome italiano è quello mostrato al giocatore (singolare, minuscolo). Metti sinonimi, diminutivi, nomi regionali, nomi composti ("palla di neve"). Non serve il plurale: il gioco lo capisce da solo |
| `k` | sì | il comportamento (vedi sotto) |
| `m` | sì | il modello: `"ricetta"` o `"ricetta:variante"` da `Modelli/Elenco.luau` |
| `c` | no | fino a 3 colori, nomi da `Colori.luau` o `#rrggbb`: `c = "rosso,oro,nero"` (1 = principale, 2 = secondario, 3 = dettagli) |
| `s` | no | grandezza rispetto al modello naturale (1 = normale, 0.5 = metà, 2 = doppio; da 0.03 a 12) |
| `d` | no | danno (se manca: quello di base del comportamento) |
| `cd` | no | ricarica in secondi |
| `fx` | no | effetti, anche più di uno: `fx = "fire,knock"` (vedi elenco sotto) |
| `x` | no | parametri del comportamento: `x = { atk = "bite", hp = 150 }` |
| `desc` | no | frase breve in italiano su cosa succede, max 90 caratteri: rende l'oggetto speciale nell'elenco del gioco |

## I 17 comportamenti (`k`)

I valori tra parentesi sono quelli di base. Per i parametri a scelta la prima è quella di base.

| k | Cosa fa | Parametri `x` |
| --- | --- | --- |
| `melee` | arma da mischia (d 18, cd 0.55) | `reach` 5, `arc` 110 (gradi), `spin` false (colpo rotante a 360°), `hits` 1 (colpi per attacco) |
| `shoot` | spara (d 9 per colpo, cd 0.35) | `proj` bullet/arrow/ball/laser/flame/water/ice/rocket/seed/note/bubble/card/star/bolt/goo/coin/dart/nail, `speed` 140, `count` 1 (proiettili per colpo), `spread` 4, `pierce` false, `arc` false (parabola), `ammo` 0 (0 = infinite), `burst` 1 (colpi in raffica), `homing` false (insegue il nemico), `pull` false (tira il nemico verso di te), `back` false (il colpo torna indietro) |
| `throw` | lanci l'oggetto stesso (d 22, cd 1.2) | `speed` 75, `bounce` 0 (rimbalzi), `stick` false (si pianta), `back` false (torna come un boomerang), `uses` 0 (0 = infinito), `roll` false (rotola a terra), `pull` false (tira a te chi colpisce), `homing` false (insegue il nemico), `curve` 0 (curva a destra/sinistra: -1..1, come un frisbee), `splash` 0 (raggio dello schizzo all'impatto: pomodori, torte, uova) |
| `uproot` | lo strappi dal terreno, lo sollevi e lo scagli (d 55, cd 9) | `radius` 10 (area dell'impatto) |
| `bomb` | esplosivo lanciato (d 45, cd 4) | `fuse` 1.6 (secondi), `radius` 12, `cluster` 0 (bombette extra), `sticky` false |
| `summon` | evoca un alleato (d 10 per colpo, cd 14) | `hp` 120, `speed` 18, `atk` bite/shoot/explode/fly/tank/heal/charge/swarm/leap (balza addosso)/grab (afferra e tiene fermo)/decoy (esca: i nemici attaccano lei), `life` 30 (secondi), `count` 1, `drop` false (true = quando muore lascia monete e carica), `mix` false (true = con `count` > 1 ogni copia ha variante e colori diversi: folle, famiglie), `proj` ball/bullet/arrow/... (cosa spara se `atk` = shoot o fly: stessi nomi di `shoot`). I colpi dell'alleato usano gli `fx` della voce |
| `mount` | cavalcatura/veicolo che travolge (d 30, cd 12) | `speed` 55, `fly` false, `life` 20, `seats` 1, `gun` none/bullet/rocket/laser/flame/water/ice/star/arrow/note (spara mentre guidi), `trail` none/fire/glue/slip/ice/poison/coin (scia a terra), `hop` false (salta/atterra con scossa) |
| `shield` | protezione (cd 12) | `mode` bubble/front/dome/reflect, `hp` 160, `time` 6 |
| `build` | struttura sul campo (d 12, cd 14) | `mode` wall/turret/cage/tower/ramp/fort/healer/speaker (manda onde con i suoi `fx`), `hp` 300, `life` 25, `drop` false, `proj` (cosa spara la torretta, nomi di `shoot`), `aura` false (true = finché sta in piedi applica i suoi `fx` attorno) |
| `trap` | trappola a terra (d 30, cd 6) | `mode` mine/spikes/slip/glue/snare/fire/pit/shock/mud (rallenta)/root (radici che bloccano e crescono)/ice/poison/grab (afferra chi passa)/bounce (trampolino che lancia in aria)/teleport (scaglia il nemico lontano), `life` 30, `count` 1 |
| `buff` | potenzia te (cd 10) | `stat` heal/speed/jump/regen/armor/power/giant/tiny/invis/fly/gravity (gravità bassa: salti lunghi e cadi piano)/cleanse (toglie gli stati brutti e ti rende immune per `time` secondi)/reflect (rimanda indietro parte dei colpi)/lifesteal (curi una parte dei danni che fai), `amt` 1 (quanto: per heal sono punti vita, per speed/jump/power un moltiplicatore come 1.5, per armor la resistenza: 2 = prendi metà danno, per regen punti vita al secondo), `time` 8, `team` false (true = potenzia anche gli alleati vicini), `extra` none/speed/jump/power/armor/regen/heal (un secondo effetto più leggero insieme al primo) |
| `beam` | raggio continuo (d 30 al secondo, cd 6) | `range` 60, `width` 1, `time` 2.5 |
| `aura` | zona attorno a te (con `time` 1 o meno è un'onda unica) (d 14 al secondo, cd 12) | `radius` 12, `time` 6, `heal` false (cura invece di ferire), `self` none/speed/power/armor/regen/jump (intanto potenzia anche te), `ground` false (true = la nuvola resta dove l'hai lasciata invece di seguirti) |
| `strike` | colpo dove miri, dall'alto o dal terreno (d 40, cd 5) | `shape` bolt/circle/spikes/geyser/line/cone/fall/wave (onda che avanza)/rain (pioggia che dura su una zona)/pull (risucchia verso il centro)/topple (una cosa alta spunta e crolla in avanti), `radius` 10, `delay` 0.5, `count` 1, `follow` false (il colpo segue il nemico piu' vicino) |
| `move` | mobilità (cd 4) | `mode` dash/blink/grapple/glide/jetpack/superjump/teleport, `dist` 40, `time` 3, `hit` false (true = travolge chi incontri con il danno `d`) |
| `transform` | ti trasforma (d 20, cd 25) | `form` giant/tiny/ghost/stone/beast/robot/flame/liquid/hero (supereroe: vola, forte, veloce), `time` 12 |
| `force` | attira o respinge (d 8 al secondo, cd 8) | `mode` magnet/vacuum/wind/repel/vortex/gravity, `radius` 18, `power` 60, `time` 3, `cone` false (true = solo davanti a te, come un ventilatore) |

### Effetti (`fx`)

fire (brucia), ice (congela), shock (fulmina e salta al vicino), poison, explode (esplode all'impatto),
slow, stun, knock (scaraventa), heal (cura chi lo usa), sticky (niente salti), bounce, holy (extra contro i mostri),
dark (acceca), water (spinge, spegne il fuoco), wind (solleva), earth (scossa attorno), pierce (trapassa),
drain (ruba vita), confuse, shrink, gold (monete), love (incanta), sound (onda stordente), gravity (attira), sleep (addormenta finché non viene colpito).

## Quanto forte? (guida per i numeri)

L'idea è che **tutto sia divertente ma niente rompa il gioco**. Più è forte, più ricarica.

| Comportamento | Danno tipico | Ricarica tipica |
| --- | --- | --- |
| melee | 10 (coltello) … 35 (martello da guerra); armi pesanti con `knock` | 0.35 … 1.2 |
| shoot | 4 … 15 per colpo; cecchino 40 con cd 1.5; mitragliatrice 4 con cd 0.08 | 0.08 … 2.5 |
| throw | 12 … 40 | 0.6 … 3 |
| uproot | 40 (lampione) … 100 (grattacielo, cd 20) | 7 … 20 |
| bomb | 30 … 80 (atomica giocattolo con radius 25 e cd 15) | 3 … 15 |
| summon | animali piccoli: hp 40-80, life 15-25, cd 10; grossi: hp 250-600, cd 25-40 | 10 … 40 |
| mount | 20 … 50 di travolgimento | 10 … 20 |
| buff heal | `amt` 15 (biscotto) … 60 (kit medico) | 6 … 20 |

## Come scegliere bene

- **Ogni oggetto deve essere un'idea a sé.** Pensa a cosa farebbe quella cosa in un combattimento
  assurdo: il frigorifero si lancia e congela, l'aspirapolvere risucchia (`force` vacuum), il calzino
  sporco è una trappola che avvelena, la chitarra elettrica è un'arma da mischia che fulmina, l'ape
  è uno sciame (`summon` swarm count 5), il trampolino fa saltare altissimo. Varia comportamento,
  parametri ed effetti: due voci simili devono comunque comportarsi in modo diverso.
- **Il modello**: scegli la ricetta + variante più vicina in `Modelli/Elenco.luau`. Se non c'è niente
  di adatto usa la più somigliante e regola colori e `s`. I colori fanno moltissimo (una pallina
  arancione è un'arancia, verde è una lime).
- **I nomi**: tanti sinonimi italiani (anche quelli che scriverebbe un ragazzino: "cagnolino", "bici",
  "tele"), poi quelli inglesi. Non usare nomi troppo generici ("cosa", "oggetto") né parole che sono
  modificatori (gigante, piccolo, fuoco, ghiaccio, oro…: vedi `Modificatori.luau`), a meno che la voce
  sia proprio quella cosa (es. la voce "fuoco"). Una parola-modificatore usata come nome ("gigante",
  "acqua", "gomma") porta alla voce solo se è scritta da sola: "spada gigante" resta spada + gigante e
  "pippo gigante" un'idea misteriosa gigante. Un nome può stare in una voce sola: se il controllo
  dice che è già di un'altra voce, toglilo dalla tua.
- **Errori di battitura**: il parser corregge un errore fino a 8 lettere e due da 9 in su, solo con la
  stessa prima lettera e solo tasti vicini (o c/k, s/z, i/y): "pioggia" non diventa "poggio". Se una
  parola comune finisce su una voce sbagliata, la cura è darle un nome giusto in una voce adatta
  (o, se non esiste, metterla in `Normalize.NoFuzzy`).
- **Niente marchi né personaggi protetti** (niente nomi di prodotti, giochi, film, supereroi famosi):
  solo cose generiche ("supereroe", "robot gigante", "idraulico").

## Controllare il lavoro

```bash
cd tools/sim
node check-archivio.js --file Animali     # errori e doppioni del tuo file
node check-archivio.js --stats            # numeri di tutto l'archivio
node parse.js "cagnolini" "squalo gigante di fuoco" "ulti esercito di api"   # come viene capita una frase
```

Il controllo deve finire con `OK: nessun errore.` Gli avvisi su nomi doppi vanno sistemati togliendo il
nome dalla tua voce (o scegliendo un sinonimo diverso).

## Modificatori, ultimate, schemi

- Le parole come *gigante, di fuoco, d'oro, doppio, turbo, fantasma…* si combinano con qualsiasi voce:
  "casa gigante di fuoco", "fire sword", "tre bombe".
- "ulti" davanti a una parola cambia l'ultimate: "ulti tsunami", "ulti casa" (casa colossale che cade
  dal cielo), "ulti drago" (un esercito di draghi).
- Gli schemi funzionano con qualsiasi voce, anche senza "ulti": "pioggia di mucche", "esercito di
  pinguini", "tornado di squali", "re dei gatti" (un gatto colossale).
- Un nome di più parole che contiene una parola-schema ("nuvola di pioggia") vince sullo schema se è proprio una voce dell'archivio.
- Le parole che non sono in archivio diventano un'**idea misteriosa** (sempre la stessa per la stessa parola).
