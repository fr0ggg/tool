# Eclipse Blade — mossa finale con spada per Roblox

Una scena d'attacco completa, lunga circa 12 secondi, pronta da mettere in un gioco Roblox:
spada evocata dal cielo, scatto, combo a terra, lancio in aria, raffica di tagli, schianto,
carica sotto un'eclissi, taglio iai e finale con impact frame disegnati fotogramma per fotogramma.

Tutto è fatto **da codice**: animazione, spada, effetti, camera, impact frame.
Non c'è niente da caricare su Roblox (niente animazioni, mesh o immagini): importi un file e funziona.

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

- Avvicinati a un bersaglio (entro 70 studs) e premi **E** (controller: **Y**; telefono: bottone **ECLISSE**).
- La mossa sceglie il bersaglio più vicino e più al centro dello schermo.
- Poi c'è una ricarica di 15 secondi (il bottone touch mostra il conto alla rovescia).

Per farla partire da un tuo script (per esempio da un Tool o da un tuo menu abilità), dal client:

```lua
game.ReplicatedStorage.EclipseBlade.Remotes.Request:FireServer(modelloDelBersaglio)
```

Il server ricontrolla comunque distanza, ricarica e che il bersaglio sia vivo.

## La scena

| Momento | Cosa succede |
| --- | --- |
| 0.0 s | Aura, il braccio va al cielo |
| 0.75 s | Un fulmine pianta la spada nella mano |
| 1.35 s | Guardia bassa, la lama si carica |
| 2.07 s | Scatto e primo taglio (impact frame) |
| 2.50 – 2.85 s | Taglio ascendente e discendente |
| 3.30 s | Montante: il bersaglio vola in aria |
| 3.95 – 4.70 s | Raffica di sei tagli in aria |
| 5.40 s | Lama d'energia gigante e schianto a terra, con cratere |
| 6.15 s | Atterraggio, eclissi, carica |
| 7.63 s | Taglio iai: tutto si ferma in bianco e nero |
| 8.70 s | La lama si scrolla, i tagli esplodono (impact frame finale con kanji) |
| 9.90 s | La spada si dissolve, la camera torna al giocatore |

I tempi sono quelli della coreografia: a ogni impact frame il tempo si ferma un attimo (hitstop),
quindi la durata reale è di circa 12,3 secondi.

## Personalizzare

Tutto quello che serve di solito sta in `Shared/Config` (dentro lo script, in Studio):

| Voce | A cosa serve |
| --- | --- |
| `Key`, `GamepadKey`, `ButtonTitle` | Tasto, tasto del controller, scritta del bottone touch |
| `Range`, `Cooldown`, `TotalDamage` | Distanza, ricarica, danno totale (100 = uccide) |
| `CanTargetPlayers` | `false` = colpisce solo gli NPC |
| `ProtectDuringCutscene` | ForceField invisibile sui due personaggi durante la scena |
| `SpawnTestDummy` | Manichino di prova: **mettilo `false` nel gioco vero** |
| `CinematicCamera`, `Letterbox` | Camera cinematografica e bande nere |
| `ImpactFrames`, `Kanji` | Impact frame e kanji finale |
| `ReducedFlashing` | `true` = niente lampi bianco/nero a tutto schermo |
| `Palette` | I colori di spada ed effetti |
| `Textures`, `SoundIds` | Texture delle particelle e suoni |

**Attenzione ai lampi.** Gli impact frame alternano bianco e nero a tutto schermo per pochi fotogrammi.
Per chi è fotosensibile può essere un problema: valuta di tenere `ReducedFlashing = true`
oppure di offrire l'opzione ai giocatori.

**Texture e suoni.** Di base uso quelli già presenti dentro Roblox, così non devi caricare niente.
Sono generici: se carichi i tuoi, metti gli id in `Config.Textures` e `Config.SoundIds`
(`"rbxassetid://NUMERO"`). `Slash` e `Trail` sono vuoti apposta: riempili per dare una texture
ai fendenti e alla scia della spada.

Per cambiare la scena vera e propria:

- `Shared/Choreography` — pose, spostamenti, camera e la lista degli eventi con i loro tempi.
- `Shared/ImpactFrameData` — gli impact frame, un fotogramma alla volta (sfondo, silhouette, raggi, tagli, kanji, scossa di camera).
- `Client/…/Director` — cosa fa ogni evento (quali effetti partono).
- `Client/…/Vfx` — i mattoni degli effetti: mezzelune, anelli, fulmini, detriti, cratere, eclissi.

## Come funziona, in breve

- Il **server** controlla la richiesta, blocca i due personaggi, avvisa tutti i client e applica il danno
  negli stessi istanti dei colpi. Il colpo mortale arriva solo alla fine.
- Ogni **client** riproduce la scena per conto suo: muove i giunti dei personaggi a ogni fotogramma,
  costruisce spada ed effetti, e (solo per chi attacca e chi subisce) guida camera e impact frame.
- Gli impact frame usano un `ColorCorrectionEffect` locale per appiattire il mondo in bianco o nero,
  degli `Highlight` per le silhouette e una `ScreenGui` per raggi, tagli e kanji.

## Cosa è stato verificato e cosa no

Questo progetto è stato scritto senza poter aprire Roblox Studio. Per non consegnare codice mai eseguito,
in `tools/sim` c'è un piccolo simulatore fatto apposta: un interprete Lua e un "Roblox finto" i cui nomi
di classi, proprietà, metodi ed enum sono controllati contro le definizioni ufficiali dell'API.

Verificato nel simulatore:

- script del server e del giocatore girano dall'inizio alla fine senza errori né avvisi;
- nessuna proprietà, metodo o enum inesistente, nessun tipo sbagliato, nessuna variabile globale dimenticata;
- danni e tempi coincidono con i colpi; a fine scena non resta niente in giro (effetti, camera, ancoraggi);
- la mossa funziona due volte di fila, con un personaggio R6, e con ogni opzione di `Config` accesa o spenta;
- pose e inquadrature sono state controllate a occhio su `dist/anteprima.html`.

**Non** verificato, perché serve Roblox vero:

- l'aspetto finale (luci, materiali, texture delle particelle, bloom) e i suoni;
- che gli `Highlight` restino pieni sopra il `ColorCorrectionEffect` come previsto: è la tecnica usuale
  per gli impact frame, ma va guardata in Studio;
- l'orientamento della punta della spada (un `WedgePart`): se la punta risulta girata, in `SwordBuilder`
  basta ruotare di 180° il `C0` del pezzo `Tip`;
- le prestazioni su telefoni lenti e il comportamento con molta latenza.

Limiti noti:

- la scena ignora muri e ostacoli: funziona al meglio in un'arena aperta e piana;
- con personaggi **R6** si muove il corpo intero ma non braccia e gambe (le pose sono pensate per R15);
- il bersaglio viene ancorato per tutta la scena, anche se è un giocatore.

## Anteprima senza Roblox

`dist/anteprima.html` è una ricostruzione semplificata (personaggi a blocchi, niente texture) ottenuta
facendo girare gli script veri nel simulatore. Si apre in qualsiasi browser: play, pausa, avanti di un
fotogramma alla volta e camera libera.

## Rigenerare i file

```bash
python3 build.py                      # ricrea dist/EclipseBlade.rbxmx dai sorgenti in src/

# simulatore (serve Node 18+ e il file globalTypes.d.luau del progetto luau-lsp)
cd tools/sim
node run-sim.js globalTypes.d.luau                      # controllo completo
node run-sim.js globalTypes.d.luau --twice              # due usi di fila
node run-sim.js globalTypes.d.luau --r6                 # attaccante R6
node run-sim.js globalTypes.d.luau --config '{"ReducedFlashing":true}'
node run-sim.js globalTypes.d.luau --record rec.json    # registra la scena
node build-preview.js rec.json ../../dist/anteprima.html
```

I sorgenti sono scritti in un Luau "semplice" (niente `+=`, `continue` o annotazioni di tipo) proprio
perché il simulatore possa eseguirli: se modifichi gli script e vuoi continuare a usarlo, resta in quello stile.
