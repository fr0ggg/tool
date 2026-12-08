# Eclipse Blade — 11 mosse finali con spada per Roblox

Undici scene d'attacco complete, ognuna lunga 12–14 secondi, pronte da mettere in un gioco Roblox.
Ogni mossa ha la sua spada, i suoi colori, la sua coreografia, la sua regia e i suoi impact frame
disegnati fotogramma per fotogramma, in stile anime.

Tutto è fatto **da codice**: animazione, spade, effetti, camera, impact frame.
Non c'è niente da caricare su Roblox (niente animazioni, mesh o immagini): importi un file e funziona.

## Le mosse

| Mossa | Spada e colori | Cosa la rende unica | Kanji | Durata |
| --- | --- | --- | --- | --- |
| **Lama dell'Eclissi** | spada lunga, viola e magenta | fulmine, raffica in aria, eclissi e taglio iai che esplode in ritardo | 斬 | 12,9 s |
| **Fenice Cremisi** | spadone a due mani, arancio e cremisi | lo spadone cade dal cielo, il terreno erutta, picchiata della fenice | 炎 | 12,6 s |
| **Zero Assoluto** | katana di ghiaccio, azzurro e bianco | duello fermo e preciso: affondi, prigione di cristallo, il tempo si ferma, un solo taglio | 氷 | 13,6 s |
| **Giudizio del Tuono** | stocco, giallo elettrico | chi attacca sparisce e colpisce da sei lati, gabbia di fulmini, il fulmine cade a spalle girate | 雷 | 11,8 s |
| **Mietitore d'Ombre** | lama curva, nero e cremisi | si affonda nella propria ombra, quattro cloni, spine nere, falciata nel buio | 影 | 13,7 s |
| **Lama Stellare** | spada lunga, oro su blu notte | i tagli appuntano una costellazione, pioggia di meteore, supernova | 星 | 13,1 s |
| **Danza dei Petali** | katana, rosa ciliegio | piroette attorno al bersaglio, il percorso disegna un fiore, i petali sbocciano alla fine | 桜 | 12,9 s |
| **Drago Ascendente** | sciabola larga, giada e oro | un drago a segmenti porta il bersaglio in cielo: tutta la mossa è verticale | 龍 | 13,3 s |
| **Mille Lame** | spada-bacchetta, argento e ciano | chi attacca non tocca quasi mai il bersaglio: dirige lame evocate da cerchi magici | 剣 | 12,7 s |
| **Fenditura del Vuoto** | lama di cristallo, bianco e nero con un solo blu | ogni fendente apre uno squarcio nello spazio; ci si entra e si esce da un altro | 虚 | 13,3 s |
| **Gemelle Tempesta** | due sciabole, turchese | corpo a corpo senza respiro, trottola, ciclone e una X di vento dall'alto | 嵐 | 11,7 s |

## Installazione (2 minuti)

1. Apri il tuo gioco in **Roblox Studio**.
2. Trascina `dist/EclipseBlade.rbxmx` dentro la finestra di Studio
   (oppure tasto destro su **ServerScriptService** → *Insert from File…*).
3. Controlla che lo script `EclipseBlade` stia in **ServerScriptService**. Se è finito in Workspace, spostalo lì.
4. Premi **Play**.

Lo script si installa da solo: crea i RemoteEvent, consegna lo script del giocatore e
fa comparire un **Manichino** di prova vicino allo spawn.

Chi usa [Rojo](https://rojo.space) può invece sincronizzare la cartella con `default.project.json`.

## Come si usa

- **Scegli la mossa**: tasti **Q** / **R** (controller: croce direzionale sinistra / destra),
  oppure le frecce della barra in basso, che serve soprattutto su telefono.
- **Attacca**: avvicinati a un bersaglio (entro 70 studs) e premi **E** (controller: **Y**; telefono: bottone touch).
- La mossa sceglie il bersaglio più vicino e più al centro dello schermo.
- Poi c'è una ricarica di 15 secondi (il bottone touch mostra il conto alla rovescia).

Da un tuo script (per esempio un Tool o un menu abilità):

```lua
-- dal client: fa partire una mossa precisa
game.ReplicatedStorage.EclipseBlade.Remotes.Request:FireServer(modelloDelBersaglio, "Fenice")

-- da qualsiasi script: cambia la mossa scelta dal giocatore
player:SetAttribute("EclipseBladeMove", "Drago")
```

I nomi da usare sono quelli di `Config.Moves`: `Eclipse`, `Fenice`, `ZeroAssoluto`, `Tuono`, `Ombra`,
`Stellare`, `Petali`, `Drago`, `MilleLame`, `Vuoto`, `Tempesta`.
Il server ricontrolla comunque distanza, ricarica, che la mossa esista e che il bersaglio sia vivo.

## Personalizzare

Tutto quello che serve di solito sta in `Shared/Config` (dentro lo script, in Studio):

| Voce | A cosa serve |
| --- | --- |
| `Moves` | Quali mosse sono attive e in che ordine: togli una riga per disattivarla. La prima è quella scelta all'inizio |
| `Key`, `GamepadKey` | Tasto d'attacco da PC e da controller |
| `PrevKey`, `NextKey`, `GamepadPrevKey`, `GamepadNextKey` | Tasti per cambiare mossa |
| `ShowMoveBar` | Barra in basso con il nome della mossa e le frecce |
| `Range`, `Cooldown`, `TotalDamage` | Distanza, ricarica, danno totale (100 = uccide) |
| `DamageByMove` | Danno diverso per una mossa sola, per esempio `{ Eclipse = 60 }` |
| `CanTargetPlayers` | `false` = colpisce solo gli NPC |
| `ProtectDuringCutscene` | ForceField invisibile sui due personaggi durante la scena |
| `SpawnTestDummy` | Manichino di prova: **mettilo `false` nel gioco vero** |
| `CinematicCamera`, `Letterbox` | Camera cinematografica e bande nere |
| `ImpactFrames`, `Kanji` | Impact frame e kanji finale |
| `ReducedFlashing` | `true` = niente lampi a tutto schermo |
| `Sounds` | Suoni accesi o spenti |
| `Palette` | I colori della Lama dell'Eclissi; ogni altra mossa ha la sua tavolozza in cima al suo file |
| `Textures`, `SoundIds` | Texture delle particelle e suoni |

**Attenzione ai lampi.** Gli impact frame alternano bianco e nero a tutto schermo per pochi fotogrammi.
Per chi è fotosensibile può essere un problema: valuta di tenere `ReducedFlashing = true`
oppure di offrire l'opzione ai giocatori.

**Texture e suoni.** Di base uso quelli già presenti dentro Roblox, così non devi caricare niente.
Sono generici: se carichi i tuoi, metti gli id in `Config.Textures` e `Config.SoundIds`
(`"rbxassetid://NUMERO"`). `Slash` e `Trail` sono vuoti apposta: riempili per dare una texture
ai fendenti e alla scia della spada.

## Com'è fatta una mossa

Ogni mossa sono due file con lo stesso nome:

- `Shared/Moves/<Nome>` — solo dati: tavolozza, spada, pose, spostamenti, camera, la lista degli eventi
  con i loro tempi e gli impact frame, un fotogramma alla volta.
- `Client/…/Scenes/<Nome>` — cosa fa ogni evento di quella mossa (quali effetti partono).

Il resto è in comune:

- `Shared/MoveKit` — le convenzioni (spazio della scena, pose, tempi) e gli attrezzi per scrivere una mossa.
- `Shared/MoveList` — il registro delle mosse attive, letto da `Config.Moves`.
- `Client/…/Director` — gli eventi generici, uguali per tutte le mosse.
- `Client/…/Vfx` — i mattoni degli effetti: mezzelune, anelli, fulmini, detriti, crateri, cristalli,
  tornado, spade spettrali.
- `Client/…/ImpactFrames` — disegna gli impact frame.
- `Client/…/SwordBuilder` — costruisce le spade (spada lunga, spadone, katana, stocco, sciabola, cristallo).

Per aggiungere una mossa tua: copia i due file di una mossa esistente, cambia `Id` e `Name`,
e aggiungi il nome a `Config.Moves`.

### Gli impact frame

Sono disegnati a mano, fotogramma per fotogramma: sfondo, silhouette, raggi, linee di velocità,
macchie d'inchiostro, tratteggio, crepe, anelli, kanji, scossa di camera. I più importanti restano
a schermo qualche fotogramma in più, come una vignetta di manga su carta, e il tratto "trema"
leggermente come nei disegni animati.

## Come funziona, in breve

- Il **server** controlla la richiesta, blocca i due personaggi, avvisa tutti i client e applica il danno
  negli stessi istanti dei colpi. Il colpo mortale arriva solo alla fine.
- Ogni **client** riproduce la scena per conto suo: muove i giunti dei personaggi a ogni fotogramma,
  costruisce spada ed effetti, e (solo per chi attacca e chi subisce) guida camera e impact frame.
- Gli impact frame usano un `ColorCorrectionEffect` locale per appiattire il mondo in bianco o nero,
  degli `Highlight` per le silhouette e una `ScreenGui` per tutto il resto del disegno.

## Cosa è stato verificato e cosa no

Questo progetto è stato scritto senza poter aprire Roblox Studio, e in questo ambiente non è stato
possibile usare nemmeno gli strumenti ufficiali di Luau. Per non consegnare codice mai eseguito,
in `tools/sim` c'è un piccolo simulatore fatto apposta: un interprete Lua e un "Roblox finto" i cui nomi
di classi, proprietà, metodi ed enum sono controllati contro le definizioni ufficiali dell'API.

Verificato nel simulatore, per **tutte le 11 mosse**:

- script del server e del giocatore girano dall'inizio alla fine senza errori né avvisi;
- nessuna proprietà, metodo o enum inesistente, nessun tipo sbagliato, nessuna variabile globale dimenticata;
- danni e tempi coincidono con i colpi; a fine scena non resta niente in giro (effetti, camera, ancoraggi);
- ogni mossa funziona due volte di fila, con un personaggio R6, con i lampi ridotti e senza camera,
  bande e kanji, e con impact frame e suoni spenti;
- pose e inquadrature sono state controllate a occhio sull'anteprima.

**Non** verificato, perché serve Roblox vero:

- l'aspetto finale (luci, materiali, texture delle particelle, bloom) e i suoni;
- che gli `Highlight` restino pieni sopra il `ColorCorrectionEffect` come previsto: è la tecnica usuale
  per gli impact frame, ma va guardata in Studio;
- l'orientamento della punta delle spade (un `WedgePart`): se la punta risulta girata, in `SwordBuilder`
  basta ruotare di 180° il `C0` del pezzo `Tip`;
- le prestazioni su telefoni lenti (alcune mosse creano molti pezzi insieme) e il comportamento con molta latenza.

Limiti noti:

- le scene ignorano muri e ostacoli: funzionano al meglio in un'arena aperta e piana;
- con personaggi **R6** si muove il corpo intero ma non braccia e gambe (le pose sono pensate per R15),
  e in alcuni momenti la spada entra nel terreno;
- il bersaglio viene ancorato per tutta la scena, anche se è un giocatore.

## Anteprima senza Roblox

`dist/anteprima.html` è una ricostruzione semplificata (personaggi a blocchi, niente texture) ottenuta
facendo girare gli script veri nel simulatore. Si apre in qualsiasi browser: scegli la mossa dal menu,
poi play, pausa, avanti di un fotogramma alla volta e camera libera. Pesa circa 12 MB perché contiene
tutte le 11 scene.

## Rigenerare i file

```bash
python3 build.py                      # ricrea dist/EclipseBlade.rbxmx dai sorgenti in src/

# simulatore (serve Node 18+ e il file globalTypes.d.luau del progetto luau-lsp)
cd tools/sim
node list-moves.js globalTypes.d.luau                           # elenco delle mosse e durate
node run-sim.js globalTypes.d.luau --move Fenice --check        # controllo completo di una mossa
node run-sim.js globalTypes.d.luau --move Fenice --twice        # due usi di fila
node run-sim.js globalTypes.d.luau --move Fenice --r6           # attaccante R6
node run-sim.js globalTypes.d.luau --move Fenice --config '{"ReducedFlashing":true}'
node posecheck.js globalTypes.d.luau - --move Fenice --all      # dove finiscono mani, piedi e spada in ogni posa
node run-sim.js globalTypes.d.luau --move Fenice --record fenice.json   # registra la scena

# anteprima: un file solo, oppure una cartella che carica le scene una alla volta (serve un server web)
node build-preview.js --out ../../dist/anteprima.html Fenice="Fenice Cremisi"=fenice.json Eclipse="Lama dell'Eclissi"=eclipse.json
node build-preview.js --split --out sito/index.html Fenice="Fenice Cremisi"=fenice.json
```

I sorgenti sono scritti in un Luau "semplice" (niente `+=`, `continue` o annotazioni di tipo) proprio
perché il simulatore possa eseguirli: se modifichi gli script e vuoi continuare a usarlo, resta in quello stile.
