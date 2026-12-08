# Guida: scrivere il comportamento di un oggetto (righe `mano_*.txt`)

Ogni oggetto dell'archivio ha una riga. Il generatore (`python3 tools/comportamenti/genera.py`) le trasforma in
`src/ArenaIdee/Shared/Comportamenti/*.luau`, e il motore `Server/Behaviors.luau` le esegue.
Le righe dei file `mano_*.txt` vincono su tutto; se un id compare in piu' file vince il file con il nome che viene
DOPO in ordine alfabetico (es. `mano_v_eventi.txt` batte `mano_c3.txt`, che batte `mano_2.txt`).
Controllo senza scrivere niente: `python3 tools/comportamenti/genera.py --check` (deve non stampare "PROBLEMI").

## Formato (8 campi separati da " ; " con gli spazi)

```
id ; movimento ; azioni ; TITOLO ; etichette ; suono ; passive ; voce
```

- **id**: l'id esatto dell'oggetto.
- **movimento** (come si muove sempre il modello): bob hop bounce spin twirl wobble pulse sway waddle scuttle gallop
  stomp slither flap hover drift float tilt jitter march pounce shake roll tumble flip glide swim crawl rock orbit sink
  peck strut vibrate levitate dance creep zigzag boil
- **azioni**: da 1 a 5, separate da " | ". Una creatura le fa a turno (una ogni 3-5 s); un'arma ogni tot colpi; un
  potere tutte insieme; una struttura le fa da ferma. **Un'azione `show` (solo scena) non consuma il turno: parte
  insieme all'azione dopo.** Quindi `show ... | hex ...` = "evento di scena + effetto" nello stesso momento.
- **TITOLO**: nome dell'abilita' in INGLESE, MAIUSCOLO, max 16 caratteri, mai ripetuto.
- **etichette**: 2-5 parole inglesi minuscole separate da virgola (servono alle COMBO: usa quelle che esistono,
  es. fire water ice electric metal wood animal food music magic tech screen robot space ghost undead holy dark
  love sleep funny trick party toy sports vehicle bird bug fish plant tree candy sweet sound light gold coin...).
- **suono**: il suono della voce di azione. `chiave@intonazione` oppure a strati `laser@1.3+zap2@0.8+bass@0.6`
  (max 4 strati, partono a 40 ms uno dall'altro: colpo + coda + basso = suono "pieno").
- **passive** (facoltative, "-" se nessuna, separate da " | "):
  `trail z=<zona>` scia mentre si muove · `dodge n=1` · `tough k=1.3` · `fast k=1.4` ·
  `death act=<azione> ...parametri` (lo fa quando muore) · `intro act=show ...parametri` (EVENTO D'ENTRATA)
- **voce** (facoltativa): un suono ogni 5-9 s con un cenno del corpo (abbaia, ronza, bippa): `slap@1.9`, `beep@1.6+blip@2`.

## Suoni
assist beep bigExplosion can clank click coin create cube dash died explosion finale fire go heal hit hover ice ko
land laser manifest metal nocost orb poof portal punch punchFinal punchMiss quake shield shoot skydrop slash spin
splash swing thunder type unlock victory zap fire2 scifi thud ding ding2 pop bass whoosh shimmer lunge swish body
boom casings slap ting sonic shatter zap2 airgun swoosh metalhit blade crack pow blip
Intonazione 0.5-2.0: bassa = grosso/pesante, alta = piccolo/buffo.

## Azioni (parametri; tutti facoltativi)
Parametri validi per OGNI azione: `an=` animazione del corpo · `cs=` suono di lancio (anche a strati) ·
`wu=` secondi di carica prima del colpo (0.3-1.5: si prepara, ronza, cerchio d'avviso a terra) · `s=` suono d'impatto.

| azione | cosa fa | parametri |
|---|---|---|
| proj | spara proiettili | d n look sp spr arc bounce burst size fx kb |
| ring | anello di proiettili | n look d sp |
| lob | lancia a parabola, puo' lasciare una zona | d n r look z zt t fx |
| nova | onda tutt'intorno | d r st stt kb fx |
| leap | salta sul bersaglio | d r z flip=1 fx |
| dash | carica in linea | d t sp dist z kb fx |
| beam | raggio | d rg w fx |
| strike | colpi dal cielo in fila | d n r gap st stt z fx |
| geyser | getto da terra che lancia in aria | d r up st look fx |
| pull / push | tira / spinge | d rg pw st stt |
| breath | soffio a cono, lascia zona | d rg z fx |
| spin | trottola | d r t |
| orbit | cose che girano intorno | d n r look t |
| spew | sputa tante cosine (heal>0: alcune curano) | d n heal look |
| summon | evoca aiutanti | n hp d t scale atk(bite fly tank cast decoy heal shoot swarm) mv |
| heal / shield / buff | cura / scudo / potenziamento (stat = speed power jump regen armor lifesteal reflect) | amt r t stat |
| hex | stato sul nemico | st stt rg d |
| blink | teletrasporto e colpo | d rg |
| wave | onde che avanzano | d n r look step |
| mine | mine | d n r st stt t size |
| drop | lascia monete/cure | amt n coin=1 |
| roar | urlo con stato | r st stt d |
| vortex | vortice che risucchia | r t pw lift d |
| chain | fulmine a catena | d n rg fx |
| drain | ruba vita | d rg k |
| rage | furia | amt t |
| vanish | sparisce e riappare colpendo | t d r |
| bounce | rimbalza sui nemici | d n |
| meteor | meteorite | d r z kb |
| rain | pioggia di proiettili | d n r look |
| zone | zona a terra | z r t self=1 |
| spray | spruzzo | d n look sp |
| boomerang | boomerang | look d |
| lift | solleva in aria | d rg t up |
| aura | aura | z r t |
| mimic | copia/confonde | d rg stt |
| drop_on | gli cade addosso | d r rg st stt |
| **show** | **EVENTO DI SCENA (vedi sotto)** | k tx c c2 n r dur mode size on rg s |

- look (proiettili): bullet arrow ball laser flame water ice rocket seed note bubble card star bolt goo coin dart nail
- zone (z): fire ice poison slip glue mud heal coin shock water dark holy sleep love confuse sticky wind sound lava gravity
- stati (st): stun slow freeze blind charm confuse glue sleep
- fx (elemento del danno): fire ice poison shock water dark holy love sound wind earth gold gravity sleep confuse sticky drain
- an (animazione del corpo durante l'azione): recoil lunge rear slam squash twist nod wiggle tremble puff bow hopk roll
  dive spin leap windup shake grow flipk (se manca, ogni azione ne ha una adatta)
- Danni d: 3-18 per colpo (il motore scala e mette un tetto).

## show: gli EVENTI DI SCENA (la parte divertente)
Solo effetti visivi (niente danni): servono a far succedere cose speciali legate a COSA E' l'oggetto.
`show k=<tipo> tx=<testo> c=<colore esadecimale> c2=<secondo colore> n= r= dur= mode= size= on= rg= s=<suono>`
- `on=me` (default, sull'oggetto) · `on=target` (sul bersaglio) · `on=enemies` (su ogni nemico vicino, max 6, entro rg)
  · `on=area` (nel punto mirato)
- `tx`: niente spazi, i `_` diventano spazi. Niente `;` `|` `#`. Simboli unicode ok: ♥ ♪ ♫ ★ ☠ ⚡ ❄ ✿ ▓ ░ $ ? ! Z

| k | cosa si vede | parametri utili |
|---|---|---|
| glyphs | simboli che piovono/esplodono/salgono/girano | tx (i simboli), mode = rain burst rise orbit swirl, n, r, dur, size |
| screen | schermo sopra l'oggetto con righe che scorrono | tx (parole separate da _ che vengono mescolate), dur |
| label | scritta grande che salta fuori | tx ("HACKED!", "BONK!", "404", "MOO!"), on=enemies per metterla sui colpiti |
| tint | colora il modello a impulsi | c, dur, on=enemies (es. nemici che diventano verdi) |
| glitch | sfarfallio di colori + quadratini | c c2 dur |
| props | pezzetti che schizzano e rimbalzano | mode = cube ball cyl wedge, n, r, size, c c2 |
| bolt | fulmine dal cielo | c, on |
| spot | colonna di luce | c r dur |
| ring | anelli che si allargano a terra | c c2 n r |
| confetti | coriandoli | c c2 n r |
| holo | ologramma che gira con scritta | tx mode=ball dur size |
| smoke | sbuffi di fumo | c c2 n r |
| sparkle | scintille | c c2 n r |
| beamto | raggio dall'oggetto al punto | c size dur, on=target/enemies |
| bubble | fumetto che parla, scritto lettera per lettera | tx (la frase, _ = spazio) c size dur |
| meter | barra che si riempie con %, poi FULL! lampeggiante | tx (etichetta: FUSE, CHARGE) c c2 dur |
| count | conto alla rovescia sopra la cosa | n (da quanto parte, max 10) tx (parola finale: BOOM!) c c2 dur size |
| flash | lampo di colore sullo schermo di chi e' vicino | c r dur |
| shake | la telecamera di chi e' vicino trema | r size (forza) dur |
| rainbow | arcobaleno ad arco sopra la cosa | r dur |
| firework | razzetti che salgono ed esplodono | c c2 n r |

## Esempio (virus informatico)
```
virus_informatico ; jitter ; show k=screen tx=01_10_ERROR_0x0F_HACK c=22ff55 c2=ff3355 dur=3 an=tremble cs=zap2@1.4 | hex st=confuse stt=2 rg=18 d=6 | show k=label tx=HACKED! c=22ff55 on=enemies s=blip@1.6 | show k=glyphs tx=01 c=22ff55 mode=rain n=30 r=8 dur=3 | chain d=8 n=4 rg=14 fx=shock ; SYSTEM INFECTED ; tech,electric,screen,trick ; zap2@1.3+blip@1.8 ; intro act=show k=glitch c=22ff55 c2=ff2266 dur=1.5 ; beep@1.6+blip@2
```
Il computer appare con un glitch; sullo schermo scorrono 0 e 1 verdi mentre confonde i nemici; sopra i nemici
compare "HACKED!"; poi piovono 0 e 1 e un fulmine a catena salta tra i nemici.

Altre idee nello stesso spirito: la mucca → `show k=label tx=MOO! on=enemies` + push; la slot machine →
`show k=screen tx=7_7_7_BAR_CHERRY` + `show k=props mode=ball c=ffd700` + drop coin=1; il frigorifero → `show k=smoke
c=dff6ff` + freeze; il DJ → `show k=glyphs tx=♪♫ mode=orbit` + `show k=ring` + roar st=confuse; il fantasma →
`show k=tint on=enemies c=bfefff` + st=blind; il dentista → `show k=label tx=OPEN_WIDE!` ...
