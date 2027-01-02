# Le stelle dell'Arena — le 300 idee con la mossa firma

Oggi tutte le 4939 voci dell'archivio usano uno dei 17 comportamenti generici (`k`). Le **stelle**
sono le circa 300 parole che i giocatori scriveranno più spesso: per queste vogliamo una
**mossa firma** scritta a mano, cioè un'animazione, degli effetti e (per le più famose) una piccola
scena tutta loro, in modo che "casa" o "drago" non sembrino mai un oggetto qualsiasi.

L'elenco "macchina" sta in `tools/stelle/stelle.tsv` (colonne `tier`, `id`, `nome`, `k`, `idea`),
ordinato per popolarità prevista. Questa pagina è la stessa lista, da leggere.

## Cosa vogliono dire le fasce

| Fascia | Quante | Cosa ricevono |
| --- | --- | --- |
| **A** | 40 (1–40) | **Mini-scena** solo per chi la usa: inquadratura di 1,5–3 s con bande nere e titolo, poi la mossa firma completa. Nell'idea la scena è la parte che inizia con "Cine:" |
| **B** | 110 (41–150) | **Mossa firma** con animazione ed effetti propri, senza scena |
| **C** | 150 (151–300) | **Tocco firma**: il comportamento resta quello generico, ma con un'animazione o un effetto speciale che lo rende diverso |

## Come è stata scelta la lista

- **Prima la popolarità**: le parole che un bambino o una bambina di 8–14 anni scriverebbe per prime
  in un gioco così: oggetti famosi, armi, animali, mostri e creature fantasy, dinosauri, veicoli,
  cibo, forze della natura, edifici, cose di casa che fanno ridere (water, ciabatta, mutande…) e le
  parole da internet e dai giochi (noob, admin, gol, boss finale…).
- **Tutto `00_Base.luau` è dentro** (27 voci), perché sono le idee più classiche.
- **Solo id che esistono** nell'archivio. Quando una parola comune porta a un id diverso, si usa
  quello che sceglie il parser (`cd tools/sim && node parse.js "parola"`): "ninja" → `guerriero_ninja`,
  "t-rex" → `tirannosauro`, "buco nero" → `buco_nero_oggetto`, "tartaruga" → `testuggine`,
  "computer" → `computer_fisso`, "pirata" → `capitano_pirata`.
- **Restano fuori le parole che portano a un'ultimate** e non a una voce dell'archivio: vulcano,
  tornado/uragano, meteorite/meteora, terremoto, tsunami (sono già spettacolari a modo loro). Per il
  vento a mulinello è dentro `tornado_piccolo` ("mulinello", "vortice d'aria"). Restano fuori anche le
  parole che sono solo modificatori (oro, acqua, veleno, cioccolato…), che non hanno una voce loro.
- **Varietà**: 28 file dell'archivio su 37 e tutti i 17 comportamenti, ma la popolarità viene prima
  della varietà: per questo animali, fantasy, armi e veicoli sono i gruppi più grandi.
- **Le idee** si possono fare in Roblox con parti e modelli mossi nel tempo (tween e lerp), le
  articolazioni dei modelli procedurali (LegFL/LegFR/LegBL/LegBR/LegL/LegR, ArmL/ArmR, WingL/WingR,
  Tail, Head, Jaw), zampe, ruote e ali aggiunte agli oggetti, ante e coperchi come parti separate,
  particelle, luci, esplosioni, effetti sui nemici (spinta, stordito, congelato, in fiamme),
  fumetti con il testo ("MUUU!"), alleati evocati e, solo per la fascia A, inquadratura con bande
  nere e titolo. Tono leggero e da cartone animato: niente sangue, personaggi protetti da copyright,
  marchi o citazioni di altri giochi o film.

## Fascia A — mini-scena + mossa firma (1–40)

| # | id | nome | k | mossa firma |
| --- | --- | --- | --- | --- |
| 1 | `casa` | casa | uproot | Cine: la casa trema e le spuntano zampe di gallina. Corre verso i nemici pestando (scosse a terra), poi il tetto si apre come un coperchio e sputa divani, frigo e sedie a raffica. |
| 2 | `drago` | drago | summon | Cine: il drago atterra alle tue spalle e ruggisce in camera. Fa un giro in volo sull'arena e scende in picchiata disegnando una S di fuoco a terra; chi ci passa brucia. |
| 3 | `spada` | spada | melee | Cine: la spada si pianta a terra e brilla. La estrai di scatto: fendente rotante a 360° con anello di luce, poi la lanci, infilza 3 nemici in fila e torna da sola in mano. |
| 4 | `macchina` | macchina | mount | Cine: inquadratura bassa sui fari che si accendono e sgommata nel fumo. Spuntano due razzi sul cofano: derapata che spazza via i nemici e clacson "BEEP BEEP" che stordisce chi è davanti. |
| 5 | `bomba` | bomba | bomb | Cine: zoom sulla miccia che sfrigola. Alla bomba spuntano i piedini, corre ridacchiando verso il nemico più vicino, inciampa, rimbalza tre volte e fa BOOM a fungo con anello d'urto. |
| 6 | `razzo` | razzo | shoot | Cine: conto alla rovescia 3-2-1 sullo schermo. Ci sali sopra e decolli in verticale, ti fermi in alto al rallentatore e il razzo picchia sul gruppo più grosso: esplosione e nemici in aria. |
| 7 | `squalo` | squalo | summon | Cine: una pinna taglia il terreno, musichetta di tensione. Lo squalo nuota sottoterra lasciando un solco, salta fuori a bocca spalancata sotto un nemico, lo ingoia e lo risputa lontano. |
| 8 | `tirannosauro` | tirannosauro | summon | Cine: passi che fanno tremare la camera, poi ruggito in primo piano con onda d'urto. Carica a testa bassa, azzanna e scuote un nemico (Jaw), poi pestone che stordisce tutti in cerchio. |
| 9 | `robot` | robot | summon | Cine: il robot si assembla pezzo per pezzo in aria e atterra in posa. Il petto si apre e spara mini-missili a ricerca, poi i piedi diventano razzi per un pugno volante sul nemico più forte. |
| 10 | `mucca` | mucca | throw | Cine: la mucca guarda in camera: "MUUU?". Si gonfia come un pallone, sale in cielo e ricade come una meteora pezzata: onda di latte che fa scivolare i nemici e campanaccio gigante che li stordisce. |
| 11 | `banana` | banana | trap | Cine: la sbucci al rallentatore, buccia per buccia. Lanci la buccia: i nemici scivolano a catena "WHOAA!"; poi la banana diventa un boomerang giallo che rimbalza fra loro e torna in mano. |
| 12 | `cane` | cane | summon | Cine: il cane scodinzola e abbaia in camera "BAU!". Scava, sparisce e riemerge sotto un nemico mordendogli la caviglia; poi corre in cerchio attorno al gruppo e lo lega col guinzaglio. |
| 13 | `gatto` | gatto | summon | Cine: il gatto si stiracchia, sbadiglia e ti ignora. Poi scatta: graffi a zig-zag fra i nemici con scia di segni, soffia "FFSST!" e fa cadere un vaso gigante su chi resta in piedi. |
| 14 | `aereo` | aereo | mount | Cine: decollo dalla pista con le ruote che rientrano. Fai un giro della morte con scia di fumo colorato e sganci una fila di bombette col paracadute lungo la linea di volo. |
| 15 | `treno` | treno | mount | Cine: fischio "CIUF CIUF!" e i binari si posano da soli davanti a te. La locomotiva sfreccia travolgendo tutto, poi i vagoni si staccano e rotolano sui nemici come birilli giganti. |
| 16 | `fulmine` | fulmine | strike | Cine: il cielo si oscura, la camera guarda le nuvole che lampeggiano. Cadono 5 fulmini che saltano a catena da un nemico all'altro; l'ultimo lascia un cratere che fulmina chi lo tocca. |
| 17 | `zombie` | zombie | summon | Cine: una mano spunta dal terreno in primo piano. Escono tre zombie barcollanti "CERVEEELLI..."; chi viene morso diventa verdolino e combatte per te per qualche secondo. |
| 18 | `fantasma` | fantasma | transform | Cine: luci che sfarfallano e un "BUUU!" gigante. Diventi trasparente e attraversi i nemici: chi attraversi resta paralizzato dalla paura (punto esclamativo), poi un urlo spettrale li spinge via. |
| 19 | `guerriero_ninja` | guerriero ninja | summon | Cine: il ninja appare in una nuvola di fumo, primo piano sugli occhi. Si sdoppia in 4 copie che lanciano shuriken insieme, poi spariscono nel fumo e riappaiono alle spalle dei nemici. |
| 20 | `pizza` | pizza | throw | Cine: la pizza gira in aria sul dito, scia di farina. La lanci come un disco che rimbalza fra i nemici lasciando fili di mozzarella che li incollano; al ritorno ogni spicchio ti cura. |
| 21 | `carro_armato` | carro armato | summon | Cine: la torretta ruota lentamente verso la camera. Il cannone spara un colpo enorme col rinculo che fa sobbalzare il carro; i cingoli appiattiscono i nemici come frittelle (poi si rigonfiano). |
| 22 | `martello` | martello | melee | Cine: alzi il martello, si ingrandisce tre volte in controluce. Lo abbatti a terra: crepe a stella che si allargano, nemici sbalzati in aria che ricadono storditi con le stelline in testa. |
| 23 | `lava` | lava | strike | Cine: il terreno si spacca e brilla d'arancione. Un fiume di lava avanza a serpentina verso i nemici, che saltellano "AHI AHI!"; poi la lava si raffredda in rocce che restano come muro. |
| 24 | `ghiaccio` | ghiaccio | strike | Cine: soffio gelato in primo piano, lo schermo si brina ai bordi. Un'onda di ghiaccio congela i nemici in blocchi; li prendi a calci e scivolano come dischi da hockey contro gli altri. |
| 25 | `fuoco` | fuoco | aura | Cine: accendi un fiammifero e la fiamma ti avvolge. Diventi una torcia vivente che lascia impronte di fuoco; dopo pochi secondi esplodi in un anello di fiamme e resti tutto fumante. |
| 26 | `unicorno` | unicorno | mount | Cine: l'unicorno nitrisce davanti a un arcobaleno che compare. Galoppi in groppa lasciando una scia arcobaleno che ti cura e rallenta i nemici; il corno spara glitter che li fa girare in tondo. |
| 27 | `alieno` | alieno | summon | Cine: un disco atterra fra luci e nebbia, l'alieno scende e saluta. Col raggio rimpicciolente rende i nemici minuscoli con la vocina, poi li raccoglie uno per uno in un barattolo. |
| 28 | `dinosauro` | dinosauro | summon | Cine: un uovo gigante cade, si crepa e ne esce un cucciolo che cresce a scatti fino a diventare enorme. Fa una codata rotante che spazza i nemici e un verso che li fa fuggire. |
| 29 | `pistola` | pistola | shoot | Cine: fai girare la pistola sul dito, poi colpo al rallentatore con la camera che segue il proiettile. Il proiettile rimbalza su 3 nemici con un "PING!" ciascuno e il caricatore vola via. |
| 30 | `buco_nero_oggetto` | buco nero | bomb | Cine: tutto si fa buio, la luce si piega in un vortice viola. Il buco nero risucchia nemici, sassi e oggetti a spirale rimpicciolendoli; dopo 3 secondi li risputa in un'esplosione di stelle. |
| 31 | `mostro` | mostro | summon | Cine: un armadio trema e le ante si spalancano. Esce un mostro peloso pieno di denti che ingoia il primo nemico in un boccone, fa un rutto che spinge via gli altri e rimbalza qua e là. |
| 32 | `cacca` | cacca | trap | Cine: musichetta ridicola, la cacca compare con occhioni e sorriso, mosche intorno. La lanci e dove atterra si alza una puzza verde: i nemici barcollano e scappano tappandosi il naso. |
| 33 | `spada_laser` | spada laser | melee | Cine: la lama si accende con un ronzio crescente che illumina il viso. Respingi i proiettili nemici, poi lanci la spada come un disco di luce rotante che taglia una fila e torna in mano. |
| 34 | `pallone` | pallone | throw | Cine: telecronaca "PALLA AL CENTRO...". Palleggi tre volte e tiri al volo: il pallone infuocato rimbalza fra i nemici come in un flipper, poi spunta una porta e parte la scritta "GOOOL!". |
| 35 | `leone` | leone | summon | Cine: una roccia spunta dal terreno, il leone ci sale e ruggisce con la criniera al vento. Il ruggito è un'onda visibile che fa arretrare tutti; poi balza sul nemico più forte e lo blocca. |
| 36 | `elefante` | elefante | mount | Cine: l'elefante alza la proboscide e barrisce "PRRRUUU!". Aspira acqua dal terreno e la spruzza come un idrante, poi si impenna e ricade facendo tremare tutta l'arena. |
| 37 | `nave_pirata` | nave pirata | summon | Cine: la nave emerge dal terreno come dal mare, vele che si gonfiano. Naviga sul prato fra onde finte, fa una bordata di cannoni da un lato e lancia l'ancora che aggancia e trascina un nemico. |
| 38 | `scheletro` | scheletro | summon | Cine: un mucchio di ossa si ricompone saltellando. Lo scheletro balla, si smonta e lancia le proprie ossa come boomerang; poi si ricompone di colpo accanto al nemico più vicino. |
| 39 | `ufo` | ufo | beam | Cine: luci colorate in cielo e un suono strano "UUuuIIIuu". Il disco si ferma sopra un nemico, lo solleva col raggio traente, lo fa girare in aria e lo sgancia sugli altri come una bomba. |
| 40 | `balena` | balena | uproot | Cine: per un attimo il terreno diventa mare e la balena salta fuori in primo piano. Lo spruzzo dello sfiatatoio sbalza i nemici in aria, poi ricade di pancia con uno SPLASH che li travolge. |

## Fascia B — mossa firma (41–150)

| # | id | nome | k | mossa firma |
| --- | --- | --- | --- | --- |
| 41 | `scoreggia` | scoreggia | aura | Parte una nuvola verde con suono di trombone: i nemici diventano verdi, tossiscono e scappano. Se la nuvola tocca il fuoco esplode in un BOOM puzzolente che li lancia in aria. |
| 42 | `vampiro` | vampiro | summon | Si scompone in uno sciame di pipistrelli che vola sui nemici, si ricompone alle spalle del più forte e gli ruba energia (scia rossa) che cura te. Il mantello si apre come due ali. |
| 43 | `mago` | mago | summon | Il mago batte il bastone e disegna un cerchio di rune a terra: le rune volano sui nemici, si attaccano e li trasformano in ranocchi saltellanti per 4 secondi. |
| 44 | `strega` | strega | summon | La strega gira in volo sulla scopa e versa una pozione dal calderone: chi è sotto diventa una zucca che rotola via. Risata "IH IH IH!" in fumetto. |
| 45 | `lupo_mannaro` | lupo mannaro | transform | Luna piena alle tue spalle, pelo che cresce, ululato: ti trasformi. Corri a quattro zampe, salti sui nemici con graffi a X e un ululato finale che li paralizza dalla paura. |
| 46 | `capitano_pirata` | capitano pirata | summon | Il capitano grida "ALL'ARREMBAGGIO!" e lancia l'uncino con la corda che tira a sé un nemico; poi fa rotolare un barile che travolge l'intera fila. |
| 47 | `scudo` | scudo | shield | Pianti lo scudo a terra e si espande in una cupola luminosa che rimanda i proiettili a chi li ha sparati. Quando si rompe, i pezzi volano via colpendo i nemici vicini. |
| 48 | `gallina` | gallina | shoot | La gallina corre in cerchio impazzita chiocciando e depone uova a raffica: ogni uovo si schiude in un pulcino che becca i piedi. L'ultimo uovo è d'oro ed esplode in coriandoli. |
| 49 | `maiale` | maiale | trap | Il maiale si rotola creando una pozza di fango scivolosa, poi carica a testa bassa "OINK!" e i nemici scivolano uno dopo l'altro come birilli. |
| 50 | `serpente` | serpente | summon | Il serpente striscia a zig-zag, si avvolge attorno a un nemico stritolandolo (stordito), poi sibila "SSSS" e scatta in avanti con un morso di veleno verde. |
| 51 | `ragno` | ragno | trap | Il ragno si cala dall'alto su un filo e tesse una ragnatela gigante fra due punti: i nemici restano appiccicati e lui li impacchetta in bozzoli che rotolano via. |
| 52 | `ape` | ape | summon | L'ape chiama uno sciame che forma una freccia nel cielo e punge i nemici in sequenza; chi è punto si gonfia, diventa lento e goffo. "BZZZ" in fumetto. |
| 53 | `tigre` | tigre | summon | La tigre si acquatta e diventa semi-invisibile fra le strisce d'erba, poi balza lontanissimo con un triplo graffio e corre subito verso il bersaglio successivo. |
| 54 | `lupo` | lupo | summon | Il lupo ulula e arrivano due lupi spettrali azzurri: corrono in cerchio attorno ai nemici stringendo il giro, poi si lanciano tutti insieme al centro. |
| 55 | `orso` | orso | summon | L'orso si alza su due zampe, ruggisce e stritola un nemico in un abbraccio; poi lo lancia lontano e scuote un albero da cui cadono alveari ronzanti. |
| 56 | `scimmia` | scimmia | summon | La scimmia salta di testa in testa sui nemici (balzo a catena) lasciando bucce di banana dietro di sé; alla fine si batte il petto e fa una pernacchia. |
| 57 | `coniglio` | coniglio | summon | Il coniglio scava un tunnel, spunta sotto i nemici scalciando con le zampe posteriori, poi salta altissimo e ricade a orecchie tese come un martello. Lascia carote che curano. |
| 58 | `cavallo` | cavallo | mount | Il cavallo si impenna nitrendo e galoppa travolgendo tutto; a fine corsa scalcia all'indietro e i ferri di cavallo volano sui nemici come proiettili. |
| 59 | `pinguino` | pinguino | summon | Il pinguino crea una pista di ghiaccio davanti a sé e ci scivola di pancia travolgendo i nemici come birilli; a fine corsa si tuffa e congela chi è vicino. |
| 60 | `delfino` | delfino | summon | Il delfino salta fuori dal terreno come dall'acqua in archi successivi colpendo i nemici di muso, poi emette un fischio a ultrasuoni (anelli visibili) che li stordisce. |
| 61 | `polpo` | polpo | shoot | Il polpo afferra fino a 4 nemici con i tentacoli e li sbatte uno contro l'altro, poi spruzza una nuvola d'inchiostro che li acceca e li fa girare a vuoto. |
| 62 | `coccodrillo` | coccodrillo | trap | Il coccodrillo resta immobile come un tronco, poi scatta a fauci spalancate e gira su sé stesso col nemico in bocca, sbalzando via gli altri con la coda. |
| 63 | `kraken` | kraken | summon | Tentacoli enormi escono dal terreno attorno ai nemici, li stringono, li sollevano e li sbattono giù; al centro emerge per un attimo un occhio gigante che li paralizza. |
| 64 | `yeti` | yeti | summon | Lo yeti rotola una palla di neve gigante e la lancia: i nemici restano incastrati dentro come in un pupazzo; poi ruggisce e una mini-valanga scende dall'alto. |
| 65 | `mummia` | mummia | summon | La mummia lancia le bende come fruste che legano i nemici, li trascina a sé e li avvolge in un bozzolo, poi un sarcofago si chiude su di loro con un TONF. |
| 66 | `golem` | golem | summon | Il golem si forma alzando i sassi del terreno, si stacca un braccio e lo lancia come un macigno (il braccio ricresce); pestone finale che solleva colonne di pietra. |
| 67 | `slime` | slime | summon | Lo slime rimbalza sui nemici inglobandoli (si vedono dentro, rallentati), poi si divide in tre slime più piccoli che schizzano in direzioni diverse. |
| 68 | `demone` | demone | summon | Il demone apre un cerchio di fuoco a terra da cui escono catene ardenti che afferrano i nemici, poi batte le ali e alza una colonna di fiamme verso il cielo. |
| 69 | `angelo` | angelo | summon | L'angelo scende in una colonna di luce con un coro "AAAH". Le piume che cadono curano te e gli alleati, mentre l'aureola vola come un disco luminoso sui nemici. |
| 70 | `fata` | fata | summon | La fata vola in spirale lasciando polvere luccicante: chi viene toccato fluttua in aria indifeso per 3 secondi, mentre tu ricevi uno scudo di brillantini. |
| 71 | `genio` | genio | summon | Il genio esce in un turbine di fumo viola: "ESPRIMI UN DESIDERIO!". A caso fa piovere monete, trasforma un nemico in capretta o ti regala un super-scudo. |
| 72 | `fenice` | fenice | summon | La fenice vola sopra i nemici lasciando una pioggia di piume infuocate; quando finisce la vita esplode in fiamme e rinasce da un uovo di brace curandoti. |
| 73 | `megalodonte` | megalodonte | summon | Il terreno ondeggia come mare: il megalodonte sale in verticale a bocca spalancata, ingoia un gruppo di nemici e li risputa ricoperti di alghe. |
| 74 | `velociraptor` | velociraptor | summon | Tre raptor si chiamano con versi acuti, aggirano i nemici sui lati e saltano tutti insieme artigli avanti, poi ripartono di corsa verso un altro gruppo. |
| 75 | `triceratopo` | triceratopo | mount | Il triceratopo raspa la terra e carica a corna basse: il primo nemico resta incastrato sulle corna e viene usato come ariete contro tutti gli altri. |
| 76 | `pterodattilo` | pterodattilo | mount | Lo pterodattilo plana dall'alto, afferra un nemico con le zampe, lo porta su con uno strillo e lo lascia cadere su un altro gruppo. |
| 77 | `mammut` | mammut | summon | Il mammut avanza a proboscide alzata e usa le zanne curve come una pala che solleva i nemici; lascia impronte gelate su cui si scivola. |
| 78 | `elicottero` | elicottero | mount | Le pale alzano un vortice che spinge via i nemici; dall'elicottero scende un cavo con una calamita che aggancia un nemico e lo fa roteare come una fionda. |
| 79 | `moto` | moto | mount | Impennata con scintille, una rampa spunta dal nulla, salto e atterraggio in mezzo ai nemici con onda d'urto; la scia di gomma bruciata rallenta chi la tocca. |
| 80 | `bicicletta` | bicicletta | mount | Pedali sempre più veloce (gambe a mulinello cartoon), suoni il campanello "DRIN DRIN" che stordisce e fai un balzo con la bici atterrando sui nemici. |
| 81 | `skateboard` | skateboard | mount | La tavola gira in aria in un trick, poi grindi su un corrimano che si crea davanti a te e scendi travolgendo i nemici; alla fine calci lo skate come proiettile. |
| 82 | `sottomarino` | sottomarino | shoot | Il sottomarino si immerge nel terreno lasciando fuori solo il periscopio che gira; poi lancia siluri sotterranei che esplodono sotto i nemici in colonne d'acqua. |
| 83 | `astronave` | astronave | mount | L'astronave entra in un salto spaziale: sparisce in una scia di stelle e riappare alle spalle dei nemici con una raffica di laser colorati. |
| 84 | `camion` | camion | mount | Il camion suona un clacson assordante (cono d'urto), frena di colpo e il cassone si ribalta riversando sabbia e pneumatici che rotolano sui nemici. |
| 85 | `autobus` | autobus | mount | L'autobus si ferma, le porte si aprono con un "PSSS" e scendono passeggeri arrabbiati che spingono i nemici; poi riparte travolgendo tutto. |
| 86 | `ambulanza` | ambulanza | mount | La sirena "NINO NINO" cura gli alleati vicini; poi le porte posteriori si spalancano e una barella parte come un siluro, investe i nemici e torna indietro. |
| 87 | `auto_polizia` | auto della polizia | mount | Le luci rosso-blu stordiscono, il megafono urla "FERMI TUTTI!" e dal finestrino spunta un braccio meccanico che ammanetta il nemico più vicino. |
| 88 | `ruspa` | ruspa | mount | La ruspa abbassa la pala e spinge avanti un'onda di terra che raccoglie i nemici, poi la solleva e li scarica in un mucchio coprendoli di terra. |
| 89 | `monster_truck` | monster truck | mount | Il monster truck salta su una fila di nemici schiacciandoli; le ruote enormi fanno da molle e a ogni atterraggio rimbalza più in alto. |
| 90 | `mech` | mech | transform | Entri nel mech e il portellone si chiude; i passi fanno tremare il terreno, dalle spalle partono missili e il braccio diventa un pugno a razzo che torna indietro. |
| 91 | `dinamite` | dinamite | bomb | Accendi la miccia e il candelotto scappa da solo sulle gambette mentre tu corri via; esplode in un BOOM a forma di stella lasciando una buca fumante. |
| 92 | `granata` | granata | bomb | Togli la sicura e la granata rotola come una boccia fra i nemici; prima di esplodere si divide in 3 granatine che saltano in direzioni diverse. |
| 93 | `bazooka` | bazooka | shoot | Bazooka in spalla, il mirino si stringe sul bersaglio e il razzo parte a spirale lasciando fumo; l'esplosione fa volare i nemici e il rinculo ti spinge indietro. |
| 94 | `cannone` | cannone | shoot | Ti infili nel cannone e vieni sparato come palla umana: voli fra i nemici travolgendoli e atterri con una capriola, mentre il cannone spara un ultimo colpo. |
| 95 | `fucile` | fucile | shoot | Mirino con zoom, il colpo attraversa tre nemici in fila lasciando una scia di luce; il bossolo vola via con un tintinnio. |
| 96 | `minigun` | minigun | shoot | Le canne girano con un ronzio crescente, parte una raffica che ti fa arretrare piano e i bossoli si accumulano a montagnola ai tuoi piedi. |
| 97 | `lanciafiamme` | lanciafiamme | beam | Un getto di fuoco a ventaglio che puoi muovere: chi è colpito corre in giro col sedere in fiamme "AHIAHI!" e incendia gli altri nemici che tocca. |
| 98 | `arco` | arco | shoot | Tendi l'arco e la freccia si carica di luce; la scocchi verso il cielo e si divide in una pioggia di frecce che cade su un'area segnata a terra. |
| 99 | `katana` | katana | melee | Rinfoderi lentamente la katana, poi uno scatto fulmineo: attraversi i nemici in linea e, un attimo dopo, compaiono le linee dei tagli e cadono tutti insieme. |
| 100 | `ascia` | ascia | melee | Lanci l'ascia che gira come una ruota, rimbalza fra due nemici e si pianta a terra; tiri la corda legata al manico e torna a te colpendo chi è sul percorso. |
| 101 | `boomerang` | boomerang | throw | Il boomerang vola disegnando un grande 8 e colpisce tutti sul percorso; al ritorno lo prendi al volo con uno sbuffo di vento. |
| 102 | `martello_del_tuono` | martello del tuono | throw | Alzi il martello al cielo e un fulmine lo carica; lo lanci fra i nemici con scie elettriche, poi lo richiami e torna fulminando chi incontra. |
| 103 | `tridente` | tridente | melee | Pianti il tridente e partono tre getti d'acqua a ventaglio che sbalzano via i nemici, seguiti da un'onda circolare che li trascina lontano. |
| 104 | `catapulta` | catapulta | build | La catapulta si monta da sola asse per asse; carichi un masso (o a volte una mucca!) e lo lanci in parabola sui nemici con crepe all'impatto. |
| 105 | `palla_di_fuoco` | palla di fuoco | shoot | Il fuoco cresce fra le tue mani fino a diventare grande come te; la lanci, rotola bruciando i nemici ed esplode in tante palline che rimbalzano. |
| 106 | `palla_di_neve` | palla di neve | throw | Lanci la palla di neve che rotolando si ingrandisce e ingloba i nemici; alla fine si ferma e diventa un pupazzo di neve con i nemici incastrati dentro. |
| 107 | `laser` | laser | beam | Il raggio parte da un cristallo in mano e rimbalza su specchi che compaiono in aria, colpendo a zig-zag tutti i nemici dell'area. |
| 108 | `calamita` | calamita | force | La calamita attira verso di te nemici e oggetti di metallo; quando sono vicini inverti la polarità e vengono sparati via con un "BOING". |
| 109 | `portale` | portale | move | Apri due portali, uno sotto i nemici e uno in cielo: cadono, riescono dall'alto, ricadono... il giro si ripete tre volte e poi atterrano storditi. |
| 110 | `pugno` | pugno | melee | Carichi il pugno facendo il mulinello col braccio (scia di vento), poi il guantone si ingrandisce 5 volte e sbalza il nemico fino al bordo dell'arena. |
| 111 | `castello` | castello | build | Il castello sale dal terreno torre dopo torre; sulle mura spuntano arcieri e il ponte levatoio si abbatte schiacciando i nemici davanti. |
| 112 | `grattacielo` | grattacielo | uproot | Il grattacielo spunta dal terreno come una pianta che cresce, poi cade come un albero tagliato sui nemici, con vetri e scrivanie che volano. |
| 113 | `piramide` | piramide | strike | La piramide sale dal terreno sotto i nemici e li solleva; le pareti si aprono sparando sabbia, poi un sarcofago scivola giù dalla rampa e li travolge. |
| 114 | `torre_eiffel` | torre eiffel | uproot | Strappi la torre dal terreno e la usi come una mazza gigante ruotando su te stesso; alla fine la pianti a terra come un chiodo con onda d'urto. |
| 115 | `albero` | albero | uproot | Strappi l'albero con le radici che si dimenano e lo usi come scopa per spazzare via i nemici; poi lo scuoti e cadono mele sulle loro teste. |
| 116 | `macigno` | macigno | uproot | Una collinetta spunta dal terreno e il macigno rotola giù travolgendo i nemici a rimbalzi; alla fine si spacca in sassi che continuano a rotolare. |
| 117 | `sole` | sole | aura | Il sole scende vicino a te con gli occhiali da sole: i nemici sudano e diventano rossi come aragoste, poi un raggio caldo si concentra sul più forte. |
| 118 | `luna` | luna | buff | La luna sale in cielo e la gravità cala: i nemici fluttuano lenti come astronauti; un raggio d'argento li fa addormentare con le "ZZZ". |
| 119 | `asteroide` | asteroide | mount | Sali sull'asteroide e lo cavalchi come una tavola da surf spaziale; schianto finale con cratere e schegge luminose che colpiscono chi è vicino. |
| 120 | `nuvola` | nuvola | mount | Salti su una nuvola soffice e voli; quando passi sopra i nemici la nuvola diventa grigia e fa piovere grandine e piccoli fulmini. |
| 121 | `onda` | onda | strike | Un'onda gigante si alza dietro di te, compare una tavola e ci surfi sopra travolgendo tutto; i nemici restano fradici e rallentati. |
| 122 | `arcobaleno` | arcobaleno | move | Crei un ponte arcobaleno su cui scivoli in alto, poi ti tuffi giù con una scia di colori; chi la tocca cambia colore a caso e gira stordito. |
| 123 | `hamburger` | hamburger | buff | L'hamburger si apre come una bocca e i suoi strati (pane, carne, insalata) volano come dischi sui nemici; poi addenti quello che resta e ti curi. |
| 124 | `torta` | torta | throw | Spiaccichi una torta in faccia al nemico che resta accecato dalla crema; poi la torta si moltiplica in una pila altissima che crolla sugli altri. |
| 125 | `cono_gelato` | cono gelato | throw | Il gelato si scioglie in una pozza scivolosa che gela i piedi dei nemici; poi lanci il cono a punta in giù che si pianta come una trivella. |
| 126 | `uovo` | uovo | throw | L'uovo rotola, si crepa e ne esce un pulcino gigante arrabbiato che becca i nemici; i gusci restano a terra come trappole scivolose. |
| 127 | `anguria` | anguria | throw | Spacchi l'anguria e spari i semi a raffica come una mitragliatrice; la buccia diventa una slitta su cui scivoli travolgendo i nemici. |
| 128 | `ananas` | ananas | bomb | L'ananas rimbalza e il ciuffo di foglie gira come un'elica facendolo volare sopra i nemici, poi esplode in una pioggia di pezzi di frutta. |
| 129 | `hot_dog` | hot dog | summon | All'hot dog spuntano zampette e corre come un bassotto abbaiando; spruzza ketchup e senape dalle estremità e i nemici ci scivolano sopra. |
| 130 | `popcorn` | popcorn | bomb | Lanci un sacchetto che scoppietta: i popcorn saltano ovunque in esplosioni a catena che fanno saltellare i nemici come chicchi in padella. |
| 131 | `water` | water | trap | Un water compare sotto il nemico, lo risucchia con lo sciacquone "FLUSH!" in un vortice e lo risputa lontano, tutto gocciolante. |
| 132 | `carta_igienica` | carta igienica | throw | Lanci il rotolo che si srotola in volo e lega i nemici come mummie; poi tiri il capo della carta e li fai girare su sé stessi come trottole. |
| 133 | `frigorifero` | frigorifero | throw | Apri lo sportello: un soffio gelido congela i nemici davanti e partono cibi a raffica (uova, salami, budini) come proiettili. |
| 134 | `televisore` | televisore | aura | Lo schermo si accende con una spirale ipnotica e i nemici restano fermi a guardare; poi fa "ZZZT" e una scarica di neve elettrica li colpisce. |
| 135 | `cellulare` | cellulare | strike | Il cellulare scatta una foto col flash accecante che stordisce; poi lo schermo si crepa, la batteria si surriscalda ed esplode in uno sbuffo di fumo. |
| 136 | `babbo_natale` | babbo natale | summon | Babbo Natale passa in slitta volante e lancia regali dal sacco: "OH OH OH!". I pacchi esplodono in coriandoli e nastri che legano i nemici. |
| 137 | `pupazzo_di_neve` | pupazzo di neve | summon | Tre palle di neve rotolano e si impilano da sole; il pupazzo lancia il naso-carota come una freccia e spara palle di neve dalla testa. |
| 138 | `nonna` | nonna | summon | La nonna arriva con lo scialle e lancia polpette fumanti, poi insegue i nemici col mestolo di legno. "MANGIA CHE TI FA BENE!" e ti cura con un piatto di pasta. |
| 139 | `noob` | noob | summon | Il noob corre a caso, inciampa e cade, ma ogni caduta fa per sbaglio un'onda d'urto; chi lo colpisce rimbalza via e lui esulta "HO VINTO?!". |
| 140 | `rutto` | rutto | strike | Un rutto enorme con onde sonore verdi che fanno tremare lo schermo: i nemici vengono spinti indietro con i capelli scompigliati. |
| 141 | `pipistrello` | pipistrello | summon | Uno stormo di pipistrelli gira attorno al nemico; gli anelli sonori lo disorientano e lo fanno camminare all'indietro per qualche secondo. |
| 142 | `aquila` | aquila | summon | L'aquila sale altissima, un'ombra si allarga sul nemico, poi picchiata velocissima con scia d'aria: lo afferra e lo lascia cadere da molto in alto. |
| 143 | `gorilla` | gorilla | strike | Il gorilla si batte il petto con onde d'urto visibili, salta sui nemici, li solleva come sacchi e li lancia; finale con doppio pugno a terra. |
| 144 | `giraffa` | giraffa | melee | La giraffa allunga il collo a dismisura e lo usa come una frusta colpendo i nemici in cerchio; chiude con un calcio e un verso buffo. |
| 145 | `rinoceronte` | rinoceronte | summon | Il rinoceronte raspa e sbuffa fumo dalle narici, poi carica a testa bassa sfondando tutto e lancia in aria i nemici con il corno. |
| 146 | `pagliaccio` | pagliaccio | trap | Il pagliaccio lancia torte, poi tira fuori un fiore dalla giacca che spruzza acqua; chiude gonfiando un palloncino gigante a forma di cane che scoppia. |
| 147 | `cavaliere` | cavaliere | summon | Il cavaliere carica a cavallo con la lancia tesa e travolge una fila di nemici, poi smonta con un fendente circolare pieno di scintille. |
| 148 | `supereroe` | supereroe | buff | Il supereroe atterra in posa con crepe a terra, poi vola a pugno teso attraverso i nemici; il mantello sventola e solleva una folata di vento. |
| 149 | `pompiere` | pompiere | summon | Il pompiere srotola la manichetta che si agita come un serpente e spara acqua potentissima; poi appoggia una scala che si abbatte sui nemici. |
| 150 | `ali` | ali | move | Ti spuntano ali enormi: voli in verticale, chiudi le ali e ricadi in picchiata come un proiettile; quando le riapri parte una pioggia di piume. |

## Fascia C — tocco firma (151–300)

| # | id | nome | k | mossa firma |
| --- | --- | --- | --- | --- |
| 151 | `mamma` | mamma | aura | La mamma chiama il tuo nome a tutto volume: i nemici si bloccano terrorizzati, poi lei li spedisce "IN CASTIGO" in un angolo dell'arena con il dito puntato. |
| 152 | `troll` | troll | summon | Il troll strappa un pezzo di ponte e lo usa come clava; ogni colpo fa decollare i nemici e lui ride così forte che trema il terreno. |
| 153 | `jetpack` | jetpack | move | Il jetpack si accende con un ruggito: voli e il getto di fuoco brucia i nemici sotto di te. |
| 154 | `teletrasporto` | teletrasporto | move | Sparisci in un lampo e riappari alle spalle del nemico, mentre nel punto da cui sei sparito avviene un'esplosione. |
| 155 | `invisibilita` | invisibilita | buff | Diventi invisibile e si vedono solo le impronte; i nemici si guardano intorno confusi con un "?". |
| 156 | `goblin` | goblin | summon | Una banda di goblin ridacchia, sfila le monete ai nemici e lancia bombette fatte in casa che scoppiano in fumo verde. |
| 157 | `sirena` | sirena | summon | La sirena canta: note musicali fluttuano verso i nemici che camminano incantati verso di lei, poi la coda gigante li spazza via. |
| 158 | `mazza_da_baseball` | mazza da baseball | melee | Fai un fuoricampo: il nemico vola in cielo e diventa una stellina che brilla con un "DING". |
| 159 | `fionda` | fionda | shoot | Tendi l'elastico fino a farlo diventare lunghissimo; il sasso parte e rimbalza su più nemici. |
| 160 | `idra` | idra | summon | L'idra sputa fuoco, ghiaccio e veleno dalle tre teste insieme; se una testa viene colpita ne spuntano due. |
| 161 | `cerbero` | cerbero | summon | Le tre teste abbaiano fiamme in tre direzioni diverse, poi corre e ogni testa morde un nemico diverso. |
| 162 | `orca` | orca | mount | L'orca salta fuori dal terreno, una codata lancia i nemici in aria e lei li rimanda lontano di testa come palloni. |
| 163 | `granchio` | granchio | trap | Il granchio corre di lato velocissimo pizzicando le caviglie con le chele: chi viene pizzicato saltella su un piede "AHIA!". |
| 164 | `nave` | nave | mount | La nave lancia l'ancora che cade come un martello, poi la sirena di bordo fa un "TUUU" che spinge via i nemici. |
| 165 | `jet` | jet | strike | Il jet passa a bassa quota e rompe il muro del suono con un BANG che stordisce, poi sgancia missili a ricerca. |
| 166 | `auto_da_corsa` | auto da corsa | mount | Semaforo rosso-giallo-verde, partenza a razzo con fiamme dagli scarichi e sorpasso che travolge i nemici. |
| 167 | `razzo_spaziale` | razzo spaziale | mount | Conto alla rovescia e decollo con una nuvola di fumo enorme che spinge via e acceca i nemici a terra. |
| 168 | `dinosauro_robot` | dinosauro robot | mount | Cavalchi un T-rex di metallo: la mascella si apre e spara un laser a ventaglio, i passi lasciano crepe elettriche e la coda d'acciaio gira come una frusta. |
| 169 | `squalo_col_laser` | squalo col laser | summon | Lo squalo nuota nel terreno, emerge con un cannone laser sulla testa, prende la mira con un puntino rosso sul nemico e spara un raggio che attraversa tutta la fila. |
| 170 | `supervelocita` | supervelocita | buff | Corri così veloce da lasciare una scia di fulmini; i nemici girano come trottole nel vento. |
| 171 | `volare` | volare | buff | Ti alzi in volo con una spinta e un'onda d'urto, poi scendi in picchiata a pugno teso. |
| 172 | `occhi_laser` | occhi laser | beam | Gli occhi diventano rossi e spari due raggi che lasciano una scia di fuoco sul terreno. |
| 173 | `onda_energetica` | onda energetica | beam | Carichi una sfera di energia fra le mani a coppa che cresce e cresce, poi parte un raggio enorme. |
| 174 | `shuriken` | shuriken | shoot | Lanci 5 shuriken a ventaglio che si piantano nei nemici ed esplodono in sbuffi di fumo. |
| 175 | `pistola_ad_acqua` | pistola ad acqua | shoot | Un getto d'acqua lunghissimo che spinge via i nemici e lascia pozzanghere scivolose. |
| 176 | `cecchino` | fucile da cecchino | shoot | Il mirino si stringe sullo schermo; il colpo attraversa tutta l'arena lasciando una scia rossa. |
| 177 | `mitraglietta` | mitraglietta | shoot | Raffica a ventaglio con bossoli che schizzano ovunque e ricarica rapida in capriola. |
| 178 | `fucile_a_pompa` | fucile a pompa | shoot | "CLACK-CLACK" e colpo a ventaglio che spinge indietro i nemici di molti metri. |
| 179 | `lanciamissili` | lanciamissili | shoot | Sei missili salgono in cielo girando, poi scendono ognuno su un bersaglio diverso. |
| 180 | `mina` | mina | trap | La mina si nasconde sottoterra con un "BIP"; chi la calpesta vola in aria. |
| 181 | `fuochi_d_artificio` | fuoco d'artificio | shoot | I fuochi salgono ed esplodono in figure (cuori, stelle) che ricadono sui nemici come scintille. |
| 182 | `nunchaku` | nunchaku | melee | Fai girare i nunchaku così veloci da formare un disco di colpi che respinge anche i proiettili. |
| 183 | `balestra` | balestra | shoot | La balestra spara un dardo con la corda: il nemico colpito viene tirato fino ai tuoi piedi. |
| 184 | `frusta` | frusta | melee | La frusta schiocca, si allunga e si avvolge attorno a un nemico che viene trascinato verso di te. |
| 185 | `lancia` | lancia | melee | Lanci la lancia che si pianta a terra con un'onda d'urto, poi la richiami con un fischio. |
| 186 | `torretta` | torretta | build | La torretta si monta da sola, ruota la testa cercando nemici e spara raffiche automatiche. |
| 187 | `minotauro` | minotauro | summon | Il minotauro raspa e carica; muri da labirinto salgono attorno ai nemici intrappolandoli, poi colpisce con l'ascia. |
| 188 | `golem_di_lava` | golem di lava | summon | Il golem di lava esce da una pozza ribollente, si stacca pezzi incandescenti e li lancia come meteore; le sue impronte restano accese e bruciano. |
| 189 | `golem_spazzatura` | golem di spazzatura | summon | Il golem si forma risucchiando lattine e sacchetti, lancia bucce e bottiglie, poi crolla in una montagna di rifiuti che seppellisce i nemici. |
| 190 | `scopa_volante` | scopa volante | mount | Voli sulla scopa che lascia una scia di stelline e, con un incantesimo, la scopa spazza via i nemici come polvere. |
| 191 | `tappeto_volante` | tappeto volante | mount | Il tappeto ti porta in volo, poi si arrotola attorno ai nemici come un involtino e li fa rotolare via. |
| 192 | `ciclope` | ciclope | summon | Il ciclope apre l'occhio enorme e spara un raggio che pietrifica, poi lancia un masso che manda in pezzi i nemici di pietra. |
| 193 | `pegaso` | pegaso | mount | Pegaso vola in alto lasciando scie di nuvole, poi scende in picchiata con gli zoccoli che lampeggiano. |
| 194 | `mostro_di_loch_ness` | mostro di loch ness | strike | Un laghetto compare sotto i nemici e ne esce un collo lunghissimo che sale fino al cielo e cala come un martello; poi sparisce lasciando solo bolle. |
| 195 | `go_kart` | go kart | mount | Il go-kart fa una derapata lunghissima con scintille colorate, poi un turbo con fiammata blu e un salto su una rampa. |
| 196 | `stella` | stella | buff | Una stella luminosa ti gira intorno come un satellite colpendo i nemici vicini, poi la lanci ed esplode in stelline. |
| 197 | `pianeta` | pianeta | throw | Lanci il pianeta come una boccia: i suoi anelli tagliano e i nemici vengono attirati nella sua orbita. |
| 198 | `tornado_piccolo` | mulinello | force | Un mulinello d'aria raccoglie foglie e nemici, li fa girare in alto e poi li sparpaglia intorno. |
| 199 | `vento` | vento | force | Una folata visibile trascina via foglie, cappelli e nemici facendoli roteare in aria. |
| 200 | `neve` | neve | strike | Una nevicata fitta copre l'arena: i nemici rallentano e si trasformano piano in pupazzi di neve. |
| 201 | `valanga` | valanga | strike | Una montagna di neve spunta dietro i nemici e si stacca una valanga che li travolge, lasciandoli sepolti con solo la testa fuori. |
| 202 | `esplosione` | esplosione | aura | Gridi "KABOOM!" ed esplode tutto intorno a te con un fungo di fumo e scritte da fumetto. |
| 203 | `fungo` | fungo | trap | Il fungo saltella e sparge spore colorate: i nemici vedono doppio e camminano a zig-zag. |
| 204 | `cactus` | cactus | trap | Il cactus spara spine in tutte le direzioni; chi lo tocca salta per aria "AHIA!". |
| 205 | `pianta_carnivora` | pianta carnivora | summon | La pianta carnivora spunta sotto un nemico e lo inghiotte, poi lo risputa con un rutto. |
| 206 | `fagioli_magici` | fagioli magici | trap | Pianti i fagioli e una pianta gigante cresce in pochi secondi sollevando i nemici fino alle nuvole; poi le foglie si piegano e li lasciano cadere. |
| 207 | `sabbie_mobili` | sabbie mobili | trap | Le sabbie mobili risucchiano lentamente i nemici fino al collo e li tengono intrappolati. |
| 208 | `nuvola_temporalesca` | nuvola temporalesca | build | Una nuvola nera ti segue sopra la testa e fulmina tutti i nemici che si avvicinano. |
| 209 | `telecinesi` | telecinesi | uproot | Sollevi i nemici col pensiero, li fai fluttuare e li sbatti l'uno contro l'altro. |
| 210 | `calcio` | calcio | melee | Un calcio rotante crea un mulinello di vento che spinge via tutti in cerchio. |
| 211 | `schiaffo` | schiaffo | melee | Uno schiaffo così forte che il nemico gira su sé stesso 5 volte e resta con la guancia rossa. |
| 212 | `bacio` | bacio | shoot | Lanci un bacio che vola come un cuore rosa: il nemico colpito si innamora e combatte per te. |
| 213 | `abbraccio` | abbraccio | melee | Un abbraccio stritolante con cuoricini che volano: il nemico viene stretto e poi lanciato via. |
| 214 | `starnuto` | starnuto | force | Un "ETCIU!" gigante spinge via i nemici con una nuvola di goccioline e fazzoletti volanti. |
| 215 | `magia` | magia | shoot | La bacchetta disegna stelle nell'aria e una scintilla trasforma il nemico in qualcosa di buffo a caso. |
| 216 | `rimpicciolire` | rimpicciolirsi | buff | Diventi minuscolo e velocissimo, corri fra i piedi dei nemici e li fai inciampare. |
| 217 | `crescere` | crescere | buff | Diventi gigante: ogni passo fa tremare la terra e schiacci i nemici come formichine. |
| 218 | `gravita` | gravita | force | La gravità si inverte: i nemici cadono verso il cielo e poi ricadono a terra con un TONF. |
| 219 | `elettricita` | elettricita | shoot | Scariche elettriche saltano fra i nemici vicini e li fanno ballare come burattini. |
| 220 | `mela` | mela | buff | Lanci la mela in alto: cade in testa al nemico accendendogli una lampadina, poi la mangi e ti curi. |
| 221 | `patata` | patata | bomb | La patata diventa bollente e salta da un nemico all'altro: chi la tiene quando scoppia vola via. |
| 222 | `pomodoro` | pomodoro | throw | Il pomodoro maturo esplode in faccia ai nemici in uno splash rosso che li acceca. |
| 223 | `ciambella` | ciambella | throw | La ciambella rotola come una ruota lasciando una scia di glassa appiccicosa piena di zuccherini che scoppiettano sotto i piedi dei nemici. |
| 224 | `tavoletta_cioccolato` | tavoletta di cioccolato | shield | La tavoletta si spezza in quadretti che lanci a raffica; poi il cioccolato si scioglie in una pozza appiccicosa. |
| 225 | `spaghetti` | spaghetti | trap | Gli spaghetti si allungano come lacci e legano i nemici; poi rotola una polpetta gigante che li travolge. |
| 226 | `patatine_fritte` | patatine fritte | shoot | Le patatine schizzano dal cartoccio come frecce dorate e piovono sui nemici, seguite da una pioggia di ketchup. |
| 227 | `lecca_lecca` | lecca lecca | melee | La spirale colorata del lecca lecca gira e ipnotizza; poi lo usi come mazza con un colpo zuccheroso. |
| 228 | `sushi` | sushi | throw | Un nastro trasportatore compare a terra: i nemici scivolano sul riso e il wasabi li fa sputare fuoco. |
| 229 | `peperoncino` | peperoncino | beam | Mangi il peperoncino: diventi rosso, il fumo ti esce dalle orecchie e sputi una fiammata. |
| 230 | `carota` | carota | throw | Lanci la carota come una freccia; un coniglio salta fuori dal terreno per prenderla e travolge i nemici. |
| 231 | `caffe` | caffè | buff | Bevi il caffè: tremi tutto e ti muovi a scatti velocissimi con una raffica di colpi. |
| 232 | `gomma_da_masticare` | gomma da masticare | trap | Mastichi e gonfi una bolla enorme che scoppia e appiccica i nemici al terreno. |
| 233 | `cola_e_mentine` | cola e mentine | strike | Metti le mentine nella bottiglia: un geyser di bibita ti spara in volo e lava via i nemici. |
| 234 | `padella` | padella | melee | Un colpo di padella con un "DONG!": il nemico vede uccellini girargli intorno alla testa. |
| 235 | `sedia` | sedia | melee | Spacchi la sedia sulla schiena del nemico con schegge di legno, poi la usi come trampolino. |
| 236 | `letto` | letto | buff | Salti sul letto e rimbalzi altissimo; i cuscini volano come proiettili e il materasso schiaccia. |
| 237 | `divano` | divano | build | Il divano corre su quattro zampette e inghiotte i nemici fra i cuscini, poi li sputa con le molle. |
| 238 | `aspirapolvere` | aspirapolvere | force | L'aspirapolvere risucchia i nemici che diventano minuscoli e finiscono nel sacchetto, che poi scoppia. |
| 239 | `lavatrice` | lavatrice | force | La lavatrice centrifuga: i nemici vengono risucchiati, girano dentro e escono storditi e profumati. |
| 240 | `microonde` | microonde | bomb | Il nemico finisce nel microonde: gira, si gonfia come un popcorn e salta fuori con un "DING". |
| 241 | `ombrello` | ombrello | shield | Apri l'ombrello come scudo che respinge i colpi, poi lo usi per planare lentamente come un paracadute. |
| 242 | `specchio` | specchio | shield | Lo specchio rimanda indietro i colpi dei nemici e mostra loro un riflesso così brutto che scappano. |
| 243 | `ciabatta` | ciabatta | throw | La ciabatta volante insegue i nemici che scappano e colpisce sempre: "TAC!". |
| 244 | `mutande` | mutande | throw | Le mutande partono come una fionda e si infilano sulla testa dei nemici accecandoli. |
| 245 | `computer_fisso` | computer | shoot | Il computer mostra una schermata blu che congela tutti i nemici, poi si riavvia con un'esplosione. |
| 246 | `console` | console | transform | Prendi il controller e comandi un nemico come un personaggio, facendolo combattere per te. |
| 247 | `trampolino` | trampolino | move | Il trampolino lancia te e i nemici in aria; tu atterri sopra di loro con un pestone. |
| 248 | `pozione` | pozione | buff | Bevi la pozione e succede qualcosa a caso: diventi gigante, minuscolo, velocissimo o invisibile. |
| 249 | `corona` | corona | buff | Indossi la corona: i nemici si inchinano davanti a te per qualche secondo e non attaccano. |
| 250 | `diamante` | diamante | shield | Il diamante scompone la luce in raggi colorati su tutti i nemici, poi diventa uno scudo di cristallo. |
| 251 | `moneta` | moneta | throw | Lanci la moneta: testa, pioggia di monetine sui nemici; croce, una moneta gigante cade su di loro. |
| 252 | `forziere` | forziere | summon | Il forziere apre il coperchio pieno di denti e insegue i nemici; quando si chiude lascia cadere monete. |
| 253 | `tesoro` | tesoro | bomb | Il tesoro esplode in monete e gioielli che colpiscono; i nemici si fermano a raccoglierli. |
| 254 | `regalo` | regalo | bomb | Il regalo si scarta da solo: dentro c'è una sorpresa a caso, un pupazzo a molla, un razzo o coriandoli. |
| 255 | `pugno_a_molla` | pugno a molla | trap | Una scatola innocente resta a terra; quando un nemico si avvicina si apre di scatto con un "BOING" e un guantone su una molla lo spedisce lontano. |
| 256 | `palloncino` | palloncino | buff | Ti aggrappi al palloncino e voli, poi lo fai scoppiare sopra i nemici con un BANG che li stordisce. |
| 257 | `orsacchiotto` | orsacchiotto | summon | L'orsacchiotto si anima, diventa enorme, abbraccia i nemici morbidamente e poi li lancia lontano. |
| 258 | `salvagente` | salvagente | shield | Lanci il salvagente che si allarga e si infila attorno a tre nemici in fila legandoli insieme; poi tiri la corda e li trascini verso di te. |
| 259 | `muro` | muro | build | Il muro sale dal terreno e poi cade in avanti come una tessera del domino sui nemici. |
| 260 | `torre` | torre | build | La torre sale dal terreno sotto di te e ti porta in alto; dalla cima lanci massi sui nemici. |
| 261 | `ponte` | ponte | build | Un ponte si costruisce davanti a te; quando i nemici ci passano sopra crolla e cadono in un fossato. |
| 262 | `scuola` | scuola | aura | Suona la campanella: i nemici si siedono ai banchi a fare i compiti e restano fermi qualche secondo. |
| 263 | `re` | re | buff | Il re alza lo scettro e chiama le guardie reali che marciano in fila sui nemici a lance tese. |
| 264 | `principessa` | principessa | shield | La principessa fa una giravolta e il vestito si allarga come una campana-scudo, poi lancia la tiara come un boomerang. |
| 265 | `poliziotto` | poliziotto | summon | Il poliziotto fischia "ALT!" bloccando i nemici, ammanetta il più vicino e la sirena stordisce gli altri. |
| 266 | `supercane` | supercane | summon | Il cane col mantello vola a zampe tese, abbaia un'onda d'urto e riacchiappa al volo i proiettili nemici come fossero bastoncini, riportandoli a te. |
| 267 | `dottore` | dottore | summon | Il dottore ti cura con una luce verde e lancia cerotti giganti che incollano i nemici al terreno. |
| 268 | `cuoco` | cuoco | summon | Il cuoco lancia padelle e mestoli come proiettili, poi una pizza gigante cade sui nemici. |
| 269 | `scienziato_pazzo` | scienziato pazzo | transform | Lo scienziato pazzo mescola provette che esplodono in colori a caso trasformando i nemici in cose buffe. |
| 270 | `astronauta` | astronauta | buff | L'astronauta toglie la gravità: i nemici fluttuano con lui, poi atterra con un pestone e ricadono tutti. |
| 271 | `vichingo` | vichingo | summon | Il vichingo suona il corno da guerra, carica con l'ascia e lancia lo scudo come un disco. |
| 272 | `samurai` | samurai | summon | Il samurai medita, poi un taglio velocissimo: petali di ciliegio volano e i nemici cadono insieme. |
| 273 | `gladiatore` | gladiatore | summon | Il gladiatore lancia la rete che intrappola i nemici e poi li colpisce con il tridente. |
| 274 | `papa` | papà | summon | Il papà racconta una battuta terribile: i nemici svengono dalla noia; poi accende il barbecue. |
| 275 | `hacker` | hacker | strike | L'hacker digita velocissimo: piove codice verde e i nemici glitchano e si bloccano. |
| 276 | `admin` | admin | strike | L'admin cala dal cielo con un martello gigante e fa piovere la scritta "BANNATO" sui nemici. |
| 277 | `boss_finale` | boss finale | summon | Compare una barra della vita gigante in cima allo schermo e il boss entra a passi pesanti: pugno a terra, pioggia di fiamme e carica finale, una fase dopo l'altra. |
| 278 | `calciatore` | calciatore | shoot | Il calciatore fa una rovesciata e il pallone parte come una cannonata; poi esulta con una scivolata. |
| 279 | `albero_di_natale` | albero di natale | build | L'albero si accende di luci colorate e spara palline natalizie esplosive; la stella in cima brilla. |
| 280 | `befana` | befana | summon | La befana vola sulla scopa e lancia carbone sui nemici e caramelle a te. |
| 281 | `tre_porcellini` | tre porcellini | summon | I porcellini costruiscono in fila una casa di paglia, una di legno e una di mattoni: i nemici le sfondano una dopo l'altra finché i mattoni crollano su di loro. |
| 282 | `zucca` | zucca | mount | La zucca si illumina, ride, rotola sui nemici ed esplode in semi e scintille. |
| 283 | `chitarra_elettrica` | chitarra elettrica | melee | Assolo di chitarra: le note diventano fulmini sui nemici, finale con la chitarra sbattuta a terra. |
| 284 | `batteria` | batteria | strike | Suoni la batteria e ogni colpo fa tremare il terreno; finale con i piatti che volano come dischi. |
| 285 | `palla_discoteca` | palla da discoteca | throw | La palla da discoteca sale e gira: i riflessi di luce colpiscono i nemici che si mettono a ballare a ritmo, storditi, mentre parte la musica. |
| 286 | `pianoforte` | pianoforte | strike | Il pianoforte cade dal cielo sui nemici con un accordo stonato "DLONG". |
| 287 | `pallone_basket` | pallone da basket | throw | Palleggi e fai una schiacciata: un canestro compare sopra un nemico e il pallone gli piomba in testa. |
| 288 | `drone` | drone | summon | Il drone vola sopra i nemici, li inquadra con un mirino e sgancia piccole bombe. |
| 289 | `bacchetta_magica` | bacchetta magica | shoot | La bacchetta spara una scia di stelle che trasforma i nemici in coniglietti per qualche secondo. |
| 290 | `gol` | gol | shoot | Gridi "GOOOL!": la folla esulta e un pallone gigante parte verso il nemico più vicino. |
| 291 | `rana` | rana | move | La rana salta altissimo e srotola una lingua lunghissima che cattura un nemico e lo tira a sé. "CRA CRA" in fumetto. |
| 292 | `panda` | panda | summon | Il panda rotola come una palla bianca e nera travolgendo i nemici, poi si siede a sgranocchiare bambù e si cura. |
| 293 | `volpe` | volpe | move | La volpe crea tre copie di sé: i nemici attaccano quelle sbagliate, che svaniscono in fumo, mentre la vera morde alle spalle. |
| 294 | `criceto` | criceto | transform | Il criceto corre in una pallina trasparente che rotola travolgendo i nemici; poi riempie le guance e sputa semi a raffica. |
| 295 | `toro` | toro | summon | Al toro compare davanti un drappo rosso: sbuffa fumo, carica a testa bassa e lancia i nemici in aria con le corna. |
| 296 | `puzzola` | puzzola | aura | La puzzola alza la coda: una nuvola viola puzzolentissima fa svenire i nemici con gli occhi a X. |
| 297 | `ippopotamo` | ippopotamo | summon | L'ippopotamo spalanca la bocca in un mega sbadiglio che aspira i nemici, poi ci si siede sopra con un TONF. |
| 298 | `axolotl` | axolotl | aura | L'axolotl sorride e rigenera te e sé stesso, poi spara bolle rosa che stordiscono chi viene colpito. |
| 299 | `canguro` | canguro | move | Il canguro rimbalza sulla coda come su una molla e sferra un doppio calcio; dal marsupio esce un cucciolo con i guantoni. |
| 300 | `capibara` | capibara | aura | Il capibara è così tranquillo che i nemici vicini si calmano e smettono di attaccare; poi li spinge in una pozza. |

## Lista 2 (301-500)

Le 200 parole che ci aspettiamo subito dopo le prime 300. Stanno in `tools/stelle/stelle2.tsv`
(stesse colonne, ordinate per popolarità prevista) e sono tutte di **fascia D**: mossa firma
corta, con parti animate, fumetti e un finale a sorpresa, ma **senza scena** (niente inquadratura).

- **Stesse regole della prima lista**: solo id che esistono nell'archivio (controllati con uno
  script su `Archivio/Oggetti/*.luau`), nessun id già in `stelle.tsv`, e per ogni parola l'id che
  sceglie il parser ("uccello" → `passero`, "tigre dai denti a sciabola" → `smilodonte`,
  "telecomando" → `telecomando_tv`, "elfo" → `elfo_di_natale`, "rizz" → `carisma`).
- **Niente marchi né personaggi famosi**: restano fuori anche le voci di `46_Meme` legate a un
  personaggio o a una persona reale (Slender Man, Herobrine, Skibidi Toilet, Siren Head,
  Tung Tung Tung Sahur, Fanum), le voci "alla Mario" o "alla Minecraft" di `30_Giochi`
  e quelle poco adatte ai bambini (molotov, C4, tirapugni, energy drink, slot machine).
- **Internet**: 17 parole da internet e dai giochi online con una voce generica: sigma, 6 7,
  brainrot, mewing, ohio, obby, backrooms, rizz (`carisma`), lag, glitch, gg, afk, impostore,
  npc, game over, cringe e rage quit.
- **Varietà**: 29 file dell'archivio su 37 e tutti i 17 comportamenti.

| Gruppo | Quante |
| --- | --- |
| Animali, dinosauri, mare e insetti | 32 |
| Internet, giochi online, parole e cose buffe | 20 |
| Fantasy, horror, feste e fiabe | 19 |
| Oggetti, giocattoli, scuola e moda | 17 |
| Cibo | 16 |
| Persone e mestieri | 14 |
| Armi | 13 |
| Poteri ed elementi | 13 |
| Natura e spazio | 13 |
| Veicoli | 12 |
| Sport, musica, tecnologia e scienza | 12 |
| Casa | 11 |
| Edifici e luoghi | 8 |

## Lista 3 (501-700)

Le 200 parole che ci aspettiamo dopo le prime 500. Stanno in `tools/stelle/stelle3.tsv` (stesse
colonne di `stelle2.tsv`) e sono tutte di **fascia E**: mossa firma corta come la fascia D, con un
avviso ben visibile (cerchio, ombra, fumetto, conto alla rovescia) e un finale a sorpresa, **senza scena**.
L'ordine è per popolarità prevista: prima le ~50 parole più probabili, poi i gruppi alternati.

- **Stesse regole**: solo id che esistono nell'archivio, con lo stesso `k`; nessun id che ha già una
  firma in `Server/Firme` (né in `stelle.tsv`/`stelle2.tsv`), nessun doppione; ogni `nome` è stato
  provato con `node tools/sim/parse.js` e porta proprio a quell'id, senza modificatori
  ("pistola laser" → `pistola_a_raggi`, "lampada magica" → `lampada_genio`, "pasta" → `pastasciutta`,
  "errore 404" → `pagina_404`, "macchinina radiocomandata" → `auto_radiocomandata`).
- **Idee diverse da quelle che ci sono già**: ogni idea è stata confrontata (parole in comune) con le
  510 mosse esistenti e riscritta quando somigliava troppo (es. `mimic` non è un forziere coi denti come
  `forziere`, `pianta_di_fagioli` non sale alle nuvole come `fagioli_magici`, `tappeto` non si
  arrotola come `tappeto_volante`).
- **Fuori**: armi poco adatte (molotov, C4, tirapugni, lanciagranate, motosega), figure religiose o
  quasi (acqua santa, esorcismo, giudizio divino, ira di Zeus, tridente di Poseidone, valchiria,
  paladino, diavoletto), folklore da trattare con cura (wendigo, chupacabra), cose che rifanno un gioco
  o un film (blocchi e funghi "alla Mario", scatola da spia), le parole che portano a un id con la
  firma (ragnatela → `ragno`, bolle di sapone → `sparabolle`, magnete → `calamita`) e i doppioni di idee
  già fatte (pipistrello vampiro, slitta di Babbo Natale, pozione di forza, palloncino a elio).
- **Internet**: 20 parole da internet e dai giochi online con una voce generica: ciao, no, ez, op, pro,
  skin, emote, respawn, speedrun, level up, ban, bot, like, meme, emoji, ko, errore 404, miniboss,
  wow e dab.
- **Varietà**: 25 file dell'archivio e tutti i 17 comportamenti.

| Gruppo | Quante |
| --- | --- |
| Animali, dinosauri, mare e insetti | 32 |
| Internet, giochi online e parole | 20 |
| Fantasy, horror, feste e fiabe | 18 |
| Oggetti, giocattoli e scuola | 18 |
| Cibo | 16 |
| Poteri e mosse | 14 |
| Persone e mestieri | 12 |
| Natura e spazio | 12 |
| Casa | 11 |
| Veicoli | 11 |
| Sport, musica e tecnologia | 11 |
| Armi | 9 |
| Edifici e luoghi | 9 |
| Cose buffe, bagno e scienza | 7 |

## Lista 4 (701-900)

Altre 200 parole, in `tools/stelle/stelle4.tsv` (stesse colonne), tutte di **fascia F**: stesse regole
della fascia E (mossa firma corta, avviso di almeno mezzo secondo, finale a sorpresa, niente scena).
Qui la colonna `idea` parte vuota (`-`): l'idea la inventa chi scrive la mossa, dopo aver cercato fra le
710 firme già fatte per non ripetersi, e la descrive nel commento in cima al file.

- **Stesse regole di scelta**: solo id dell'archivio, senza firma, senza doppioni; ogni `nome` porta
  proprio a quell'id (`node tools/stelle/check-stelle.js`: 900/900).
- **Varietà**: animali, fantasy, edifici, veicoli, natura, cibo, casa, oggetti, musica, mestieri, poteri,
  parole di gioco e di internet, scienza; blocchi da 10 mescolati fra le categorie.
- **Fuori**: le stesse esclusioni della lista 3 (lanciagranate, motosega, valchiria, paladino), più
  negromante e ghoul.

## Lista 5 (901-1100)

Altre 200 parole in `tools/stelle/stelle5.tsv`, **fascia G**, con le stesse regole della fascia F
(idea inventata da chi scrive la mossa, descritta nel commento in cima al file). Ci sono le ultime
parole provate dal parser: animali, sport, mestieri, spazio, feste, fiabe (nella versione delle fiabe,
mai come in un film), internet e computer, robot, poteri elementali (muro di ghiaccio, frusta di fuoco,
clone d'ombra, lama di vento). `check-stelle.js`: 1100/1100.

- **Fuori**, oltre alle esclusioni delle liste 3 e 4: siringa, bisturi, guerra, monaco shaolin, i
  doppioni di idee già fatte (pipistrello vampiro, slitta di Babbo Natale, pozione di forza, palloncini
  a elio), le cose che rifanno un gioco o un film (blocco misterioso, fungo che fa crescere, gatto con
  gli stivali, sette nani) e le parole troppo generiche per una mossa (sale, piatto, porta, mano…).

## Lista 6 (1101-1300)

Altre 200 parole in `tools/stelle/stelle6.tsv`, **fascia H**, con le stesse regole della fascia F
(idea inventata da chi scrive la mossa, descritta nel commento in cima al file). Prese dalle voci
dell'archivio ancora senza firma, controllate col parser una per una (`check-stelle.js`: 1300/1300):
armi strane, animali, incantesimi e creature fantasy, edifici, veicoli, natura e cielo, cibo italiano,
oggetti di casa, strumenti musicali, macchine da scienziato pazzo.

- **Fuori**, oltre alle esclusioni delle liste precedenti: luoghi e cose religiose (chiesa, tempio,
  preghiera, miracolo, esorcismo, acqua santa, karma), figure di culture e folklore reali (wendigo,
  uccello del tuono, drago cinese, totem, bambola voodoo, banshee, fachiro), monumenti veri, armi e
  mezzi militari veri (molotov, c4, panzer, bombardiere), cose mediche e ausili (sedia a rotelle,
  stampella, siringa), soldi e azzardo (carta di credito, lotteria, roulette) e gli stereotipi sulle
  persone (casalinga, hippie, torero).

## Lista 7 (1301-1500)

Altre 200 parole in `tools/stelle/stelle7.tsv`, **fascia I**, stesse regole della fascia F. Prese
dall'archivio come la lista 6 e controllate col parser: altre armi, creature, incantesimi, cibi,
oggetti di casa, mestieri e veicoli. Esclusioni uguali alla lista 6.

## Lista 8 (1501-1700)

Altre 200 parole in `tools/stelle/stelle8.tsv`, **fascia J**: soprattutto cose di tutti i giorni
(casa, cucina, natura, veicoli, personaggi da circo e da spettacolo). Il gioco sta nel trasformare
l'oggetto comune in una gag a cartone animato. Esclusioni uguali alla lista 6.

## Lista 9 (1701-1900)

Altre 200 parole in `tools/stelle/stelle9.tsv`, **fascia K**: superpoteri generici, umori e parole
del corpo, azioni, generi e strumenti musicali, arte e scuola, giochi da cortile, meteo, città,
mestieri, dolci italiani e del mondo, vacanze e viaggi.

- I superpoteri restano generici: mai il nome, il costume o la frase di un supereroe famoso.
- Umori e parole del corpo restano gentili e buffi, senza prendere in giro l'aspetto di nessuno.
- Generi musicali e mestieri non diventano stereotipi su chi li suona o li fa.
- Scienza, tecnologia e moda sono rimaste fuori per una lista 10.

## Lista 10 (1901-2100)

Altre 200 parole in `tools/stelle/stelle10.tsv`, **fascia L**: viaggi, scienza, tecnologia, moda,
spazio e alieni, Halloween, addobbi d'inverno, sport, strumenti e oggetti di casa.

- Gli alieni e le astronavi hanno un aspetto nostro: niente navi, tute o creature di film famosi,
  niente loghi di agenzie spaziali, niente bandiere.
- Tecnologia e internet senza marche, app o siti veri.
- La moda non prende in giro l'aspetto di nessuno, e i capi tipici restano capi generici, non
  caricature di un paese.
- Halloween resta da cartone: zucche, lenzuola e pipistrelli buffi, mai sangue o paura vera.

## Lista 11 (2101-2300)

Altre 200 parole in `tools/stelle/stelle11.tsv`, **fascia M**: incantesimi degli elementi e modi di
dire sul tempo, giocattoli e giostre, parole generiche da videogioco, circo e teatro, scuola e
ufficio, scherzi e qualche oggetto di città.

- Giocattoli e giostre sono generici: niente marche, personaggi o parchi a tema veri.
- Le parole da videogioco restano generiche: mai i potenziamenti, gli oggetti o i suoni famosi di un
  gioco preciso.
- Gli scherzi sono innocui (molle, coriandoli, schiuma), mai cattivi.

## Lista 12 (2301-2500)

Altre 200 parole in `tools/stelle/stelle12.tsv`, **fascia N**: attrezzi e piante del giardino,
pulizie, bucato e bagno, riciclo, insetti e animaletti, robot e giocattoli a carica, attrezzi da
officina e fai da te.

- Insetti e animaletti sono da cartone, mai primi piani schifosi.
- Il bagno resta pulito e buffo (bolle, schiuma, paperelle), senza battute da gabinetto.
- I robot hanno un aspetto nostro, mai quello di robot famosi di film o giocattoli.
- Gli attrezzi elettrici non tagliano né feriscono nessuno: fanno segatura, scintille, colla, nastro.

## Lista 13 (2501-2700)

Altre 200 parole in `tools/stelle/stelle13.tsv`, **fascia O**: parole buffe sul corpo e sugli umori,
scherzi innocui, computer e internet, esperimenti di scienza e fisica, giochi da tavolo e giocattoli.

- Le parole sul corpo non prendono mai in giro l'aspetto di nessuno: la gag è il gesto (batti cinque,
  pelle d'oca, pancia che brontola).
- Computer e internet senza app, siti o marche veri, e niente pirateria o truffe.
- La scienza è un esperimento da cartone, senza sostanze pericolose vere.
- I giochi da tavolo non mostrano soldi, scommesse o il tabellone di un gioco famoso.

## Lista 14 (2701-2900)

Altre 200 parole in `tools/stelle/stelle14.tsv`, **fascia P**: mare e spiaggia, meteo, viaggi,
piatti e cibo, musica, scuola.

- Il cibo non è mai disgustoso e un piatto è solo un piatto: niente caricature di popoli.
- I viaggi non mostrano compagnie aeree, marche o monumenti come loghi.
- Il meteo resta da cartone: niente disastri veri con vittime.
- La musica non usa canzoni, gruppi o marche di strumenti veri.
- Le battute sulla scuola sono gentili: non si prendono in giro insegnanti o alunni, niente voti umilianti.
- Niente cose pericolose da imitare (fuoco, elettricità, sostanze chimiche).

## Lista 15 (2901-3100)

Altre 200 parole in `tools/stelle/stelle15.tsv`, **fascia Q**: attrezzatura e poteri da supereroe
generico, attrezzi e fai da te, giardino, moda e vestiti, città, mestieri.

- I supereroi sono originali e generici: niente costumi, simboli, frasi o poteri di eroi famosi.
- Gli attrezzi non fanno male in modo realistico (solo botte da cartone, niente utensili elettrici puntati su qualcuno).
- Mestieri e persone sono mostrati con simpatia, mai presi in giro; la moda non prende in giro corpi o aspetto.
- Niente cose pericolose da imitare (fuoco, elettricità, sostanze chimiche).

## Lista 16 (3101-3300)

Altre 200 parole in `tools/stelle/stelle16.tsv`, **fascia R**: cibo italiano, dolci e bibite, giochi
da cortile e feste, sport, parti del corpo, verbi d'azione, robot di casa e animali meccanici, spazio,
scuola, insetti, musica, emozioni, preistoria, accessori, viaggi e turisti, mestieri, pulizie.

- Le parti del corpo e gli insetti fanno ridere senza puzze, sporco o battute da bagno.
- Il cibo non diventa un'arma vera (niente manganelli): solo gag da cartone; niente cibo bollente che ustiona.
- Le emozioni sono mostrate con gentilezza, la tristezza non viene derisa.
- Turisti, lingue e paesi non vengono presi in giro; niente monumenti veri derisi.
- Niente soldi, niente ipnosi o controllo della mente, niente fuoco, elettricità o sostanze chimiche.

## Lista 17 (3301-3500)

Altre 200 parole in `tools/stelle/stelle17.tsv`, **fascia S**: dolci delle feste, festa e foto,
gadget, robot coi mestieri, ingranaggi a vapore, cibo giapponese e cibo di strada dal mondo, bagno e
bellezza, casa, oggetti di tutti i giorni, gioielli, sartoria e scrittura, giochi e simboli, fiori,
erbe e orto, giardino, fattoria, falegnameria, piccoli animali e natura.

- I cibi del mondo si festeggiano: niente caricature di popoli, accenti, bandiere o costumi.
- Niente ipnosi (palo del barbiere), niente cibo bollente, niente insetti schiacciati o catturati per farli soffrire.
- Le feste sono mostrate senza simboli religiosi.
- Niente soldi, fuoco, elettricità o sostanze chimiche da imitare.

## Lista 18 (3501-3660)

Le ultime 160 parole dell'archivio senza mossa firma, in `tools/stelle/stelle18.tsv`, **fascia T**:
edifici e natura, persone e famiglia, superpoteri, parole astratte e di tutti i giorni (basta, ok,
mistero, nulla, vita, verità, sfida, scusa...), cantiere, piatti dal mondo, giardino, pulizie,
insetti, robot di fabbrica, abiti da lavoro. Dopo questa lista restano senza firma solo le parole
scartate apposta (doppioni, nomi troppo simili ad altri, temi non adatti).

- Le parole astratte diventano un personaggio o una scenetta visiva della parola.
- I piatti del mondo si festeggiano: niente caricature di popoli; il piccante è una faccina "HOT!", senza fuoco.
- Le macchine di fabbrica (presse, punzonatrici) schiacciano solo in modo cartone animato.
- Niente soldi, fuoco, elettricità, sostanze chimiche, oggetti medici o ipnosi.
