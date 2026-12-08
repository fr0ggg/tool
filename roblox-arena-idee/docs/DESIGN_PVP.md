# Arena delle Idee — design PvP (versione 2: decisa dal critico)

Data: 2026-12-08. Sostituisce l'arena a ondate contro nemici (bocciata dall'utente).

## Richieste dell'utente (fisse)
1. PvP: si gareggia contro altri giocatori. Via ondate di nemici, via l'arena attuale e lo z-fighting.
2. Quello che scrivi **appare nel mondo davanti a te** con un'entrata spettacolare e agisce. Niente inventario.
3. Ogni cosa è speciale: comportamento proprio, modificatori visibili sul modello (fuoco, ghiaccio, oro, gigante...).
4. Modelli belli: low poly pubblici della Toolbox (catalogo), a codice solo se servono.
5. Polish: core loop rapido e chiaro, UI bella, animazioni, impact frames, camera shake, suoni,
   abilità sbloccabili, integrare le mosse con spada già fatte (Eclipse Blade, 11 scene da 12-14 s).
6. Ispirazione da "Survive Your Ideas" solo per meccaniche e flussi.

## Cosa prendiamo dalla ricerca (meccaniche, non nomi/grafica)
- Diario delle parole: premio la prima volta che fai apparire una parola nuova (collezione, scoperta).
- Contromosse: parole che rispondono ad altre (acqua spegne fuoco...), mai poteri senza risposta.
- Limiti chiari: energia/costo per livello della parola, tetto di cose attive, lista "attivi" visibile.
- Turni di gioco standard: Attesa → Intervallo (lobby) → 3-2-1 → Partita → Risultati.
- Feel: lampo bianco + mini freeze al colpo, camera shake 0,1-0,3 s proporzionale, suoni bassi,
  numeri di danno, banner KO.
- Chi muore non deve annoiarsi: respawn rapido.
- Il testo di un giocatore non si mostra mai agli altri (solo l'etichetta della voce).

## DECISIONI FINALI (giudicate dal critico, 2026-12-08)

La bozza 1 è sotto, in fondo, solo come storia. Vale questa sezione.

1. **Tutti scrivono insieme** pagando **Ispirazione** (barra 0-100, ricarica ~10/s). Costo: livello 1 = 20,
   livello 2 = 35, livello 3 = 55, +10 per modificatore, ×1,5 con quantità. **Ripetere la stessa parola
   nello stesso turno costa +50% ogni volta** (spinge varietà e Diario).
   Omaggio al riferimento: ogni 40 s chi è **ultimo** riceve la **Penna d'oro**: la sua prossima idea
   diventa un evento globale con lo schema "pioggia di X" (rimonta).
2. **Le armi appaiono davanti a te e ti volano in mano per 15 s** (sostituiscono il pugno). Non è
   inventario: niente slot, niente tasti 1-5.
3. **Mossa finale = scena con spada di Eclipse Blade, intera.** Si carica in circa 2 KO; si usa solo su
   un nemico sotto il 35% di vita entro 40 studs; uccide sempre; entrambi protetti; **la vittima rinasce
   appena finisce la scena** (la scena è il suo tempo di respawn). Una volta per turno. A fine turno il
   vincitore la esegue sul secondo durante i risultati.
4. **Tutti contro tutti a tempo con respawn** (150 s, ultimi 30 s punti doppi). KO 100, assist 40.
5. **Temi del turno: tagliati. Talenti: tagliati.** Elementi minimi: fuoco, acqua, ghiaccio, elettrico
   presi dai modificatori/tag, ×1,5 e scritta "SUPER!". Le 11 Mosse sono gli unici sbloccabili. Diario
   delle parole tenuto (monete alla prima volta di ogni parola).

### Tagli
- Ondate, arena vecchia, nemici NPC, interfaccia delle ondate, slot.
- Idee in lobby. Click-to-target (le idee attaccano il nemico più vicino al centro della tua camera).
- **Cavalcature guidabili**: le voci "mount" diventano creature/veicoli che caricano e investono il bersaglio.
- **Uproot**: le cose grandi cadono dal cielo sul nemico davanti a te.
- Firme scritte a mano: **30 nella v1**, come dati che combinano i comportamenti esistenti (es. il
  distributore è un'evocazione ferma che spara lattine).
- Risultati 8 s, 3-2-1 tenuto.

### Aggiunte
- **Bot**: il server riempie fino a 4 combattenti con bot che si muovono, tirano pugni e scrivono una
  parola a caso dell'archivio ogni 4-7 s **dallo stesso percorso dei giocatori**. Escono quando entrano
  giocatori veri. Preferiscono parole con modello della Toolbox.
- **Anti spawn-camp**: rinasci sulla piattaforma più lontana dai nemici, 3 s di protezione che finisce se
  attacchi, niente punti per chi uccide uno protetto.
- **Si capisce di chi è cosa**: ogni giocatore ha un colore; le sue idee hanno contorno ed etichetta di
  quel colore.
- **Telefono**: 3 chip di suggerimento sopra la barra (si rinnovano dopo l'uso), bottoni grandi SCATTO,
  PUGNO, FINALE; layout che lascia spazio alla tastiera.
- **Limiti e sicurezza**: max 3 idee attive per giocatore, max 24 nel server, tetto di parti per modello;
  il server controlla costo, frequenza e distanza; chi entra a turno iniziato gioca al primo respawn;
  caduta nel vuoto = KO all'ultimo che ti ha colpito negli ultimi 6 s.
- **Feel**: mini freeze al colpo, camera shake proporzionale, lampo d'impatto, numeri di danno, kill feed,
  annunci, "idea migliore del turno" nei risultati.
- **Controllo geometria** nel simulatore: errore se due parti dell'arena sono complanari e sovrapposte.
- **Modelli Toolbox**: catalogo `models/catalogo.tsv` con le "Top 60" (+ altre), strumento che cerca gli
  id dal PC dell'utente e script che li inserisce in blocco in Studio. Finché mancano, modello a codice +
  effetti dei modificatori.

### Entrate (dalla bozza, confermate)
creature da portale con colonna di luce; cose grandi dal cielo con ombra d'avviso e impatto che fa danno;
oggetti da un cubo di luce che si apre; armi che girano in aria e volano in mano; poteri: sfera che entra
nel giocatore. Manifestazione 0,5 s con cerchio runico. Ogni idea ha una vita (15-30 s), anello nella HUD.

### Traguardi
Vedi `ROADMAP.md`.

---


## Firme v1 (giudicate dal critico, 2026-12-08) — `Server/Signatures.luau`
Regole del critico: ogni attacco ha un avviso >= 0,5 s; max ~60 danni per idea dalla firma;
dopo un controllo (stordito, congelato...) 2 s di immunità (in `G.status`).
drago (scende e soffia fuoco a cono) · distributore (lattine che rimbalzano, ventaglio finale di 6) ·
rana (lingua 12 studs che tira) · squalo (cerchio d'acqua 0,8 s, poi morso che lancia in alto) ·
spada (onda ogni 3 fendenti) · bomba (lanciata, avviso 2 s, grande spinta) · casa (+20 all'atterraggio,
riparo 8 s) · banana (3 bucce, una volta sola, mai il proprietario) · gatto (schiva il primo colpo,
"8 LIVES!") · cane (abbaia, morde e trascina verso il proprietario) · robot (linea rossa 0,6 s, laser) ·
razzo (ci sali, scatto ed esplosione) · carro armato (colpo dritto che trapassa) · ape (una puntura e
muore, un pugno la uccide) · unicorno (carica, scia che cura max 30) · tirannosauro (ruggito che
rallenta, morso 25) · pinguino (scivolata, ghiaccio 4 s) · fantasma (intangibile 3 s) · ninja (fumo
0,4 s prima, dietro, 3 colpi) · pizza (boomerang, se torna cura 10) · macchina (fari 0,8 s, investe) ·
martello (onda a terra ogni 2 colpi, saltando si evita) · cannone (arco, la 4ª è gigante) · buco nero
(tira 3 s, poi scoppia) · ombrello (al posto del trampolino: para davanti, in aria plana) · calamita
(1,2 s sullo stesso bersaglio = arma via) · paperella (5 rimbalzi) · mucca (cade, muggito, scalcia
chi sta dietro) · zombie (chi va KO diventa uno zombie 8 s, max 1) · ufo (faro 1 s, solleva e lascia cadere).
Elementi: acqua > fuoco > ghiaccio > elettrico > acqua, ×1,5 e "SUPER!" (`Shared/Elementi.luau`).

# Bozza 1 (storia, superata dalle decisioni sopra)

## Firme v2 (giudicate dal critico, 2026-12-08) — `Server/Signatures.luau`
20 firme in più (ora 50). Regole: avviso >= 0,5 s, tetto 60 danni per idea, rallentamenti/blind/confuse
con attesa per bersaglio (non sono coperti dall'immunità dei blocchi).
- lupo: ululato 0,6 s, lupi del padrone +30% velocità 3 s (ogni 10 s).
- serpente: si avvolge: slow 40% 1,5 s + 4,5 danni; stesso bersaglio ogni 5 s.
- ragno: ragnatela raggio 5 per 6 s, slow 40% finché ci stai sopra.
- scheletro: muore in un mucchio d'ossa da 15 HP; se non lo rompi in 2,5 s si rimonta al 50% (una volta).
- vampiro: morso 8, sfera rossa visibile cura il padrone di 4 (max 24).
- mago: elementi in ordine fuoco→ghiaccio→fulmine→acqua, sfera 1 s + disco 0,6 s, 10 danni.
- cavaliere: scudo frontale 2 s (assorbe 25), poi colpo di scudo 8 + spinta (ogni 8 s).
- alieno: raggio rimpicciolente (linea 0,6 s): shrink 3 s + 6 danni (ogni 9 s).
- coniglio: salto ad arco con ombra 0,5 s, 6 danni (ogni 4 s), 30 HP.
- gallina (creatura): uovo 1 s → pulcino 15 HP per 5 s (max 2).
- orso: letargo sotto il 30%: dorme 3 s (danni x1,5 se colpito), poi +30 HP; una volta.
- polpo (creatura): macchia d'inchiostro ad arco: blind 1,5 s (stesso bersaglio ogni 5 s) + 4.
- pistola: ogni 6 colpi un colpo d'oro doppio e ricarica 1,2 s.
- arco: aspettare 1 s tra due tiri rende il tiro carico: +50%, trapassa 2.
- scudo: parata 0,6 s all'alzata, il colpo torna indietro al 70% (`G.damage`, `parryUntil`).
- torta: confuse 1 s (ogni 5 s per bersaglio), 8 danni, rimbalza su un secondo entro 10 (5).
- frigorifero: lanciato, disco gelido 0,8 s, slow 50% 2 s + 8 ghiaccio.
- aspirapolvere: 3 s di risucchio a cono (piccole evocazioni ≤30 HP), poi 1–4 palle da 6.
- palla_di_neve: rotola e cresce in 3 scatti (x1,3), 8→18 danni.
- albero: 3 mele in 10 s, +10 HP a CHIUNQUE le raccolga.

## Combo — `Shared/Combos.luau` (dati) + `Server/Combos.luau` (motore)
Richiesta dell'utente: "oggetti che hanno particolari scenari se ci sono altri oggetti".
- Due idee vicine (raggio ~18; una nuova o che si incontrano dopo: controllo ogni secondo) → scena.
- Si combacia per id, ma soprattutto per etichette che valgono per migliaia di voci: `fx:` (anche dai
  modificatori), `mat:` (dai colori: legno, metallo, pietra...), `k:`, `m:`, `cat:`, `flammable`, `metal`,
  `creature`, `legend`, `any`. Vince la prima della lista (le precise prima delle generiche).
- 44 combo: 27 coppie famose (cat+mouse, vending machine+coin = JACKPOT, dragon+egg = baby dragon,
  ufo+cow, bear+honey, axe+tree = TIMBER...), legend+anything = Blessed, 16 elementali
  (fire+water = Steam Cloud, shock+water, shock+metal, magnet+metal, fire+flammable = Wildfire...).
- 15 scene generiche con parametri (cloud, zone, burst, chain, pull, pounce, eat, bless, hatch, swarm,
  jackpot, banish, launch, heal, timber): aggiungere una combo = una riga di dati.
- La scena e' di chi ha creato l'idea piu' giovane. Ogni coppia una volta, 3 s tra due combo dello
  stesso giocatore, tetto 40 danni per bersaglio, avviso visibile prima dei danni. +10 carica finisher.
- Popup "COMBO!" + nome (Fx2 `combo`: linea tra le due idee, anello, lampo, impact frame per chi la fa).

## Progressi — `Server/Progress.luau`
- Monete: fine turno (10 + 5 per KO + 60/40/25 podio) e Diario (+5 alla prima volta di ogni voce).
- Diario: solo le proprie voci, solo etichette dell'archivio (mai il testo scritto).
- Negozio: le 11 mosse finali di Eclipse Blade; Eclipse gratis, le altre 150–500, pagate in monete del gioco.
  Sezione STORE (Robux) solo estetica/economia, id dei prodotti vuoti (`Config.Products`): nessun acquisto
  possibile finché il proprietario non li crea. Mai pay-to-win, mai popup dopo una sconfitta, mai timer finti,
  niente casse a pagamento, una sola moneta.
- Salvataggio: DataStore `ArenaIdee_v2` con blocco di sessione (legge una volta `ArenaIdee_v1`); una lettura
  fallita non sovrascrive.
- Ritenzione (tutorial, missioni, eventi, squadre, killcam, classifiche): vedi HANDOFF, sezione Ritenzione.

## Proposta

### Turno (circa 3 minuti e mezzo)
- **Intervallo 20 s** su un'isola-lobby sospesa: podio del turno prima, negozio Mosse, Diario. Si può
  già scrivere (le idee in lobby sono "prove": appaiono ma non fanno danno).
- **3-2-1** e teletrasporto su piattaforme di partenza distanziate.
- **Partita 150 s, tutti contro tutti.** KO = 100 punti, assist (danno negli ultimi 8 s) = 40.
  Respawn dopo 3 s con 2 s di protezione. **Ultimi 30 s "Finale": punti doppi**, musica e luci cambiano.
- **Risultati 8 s**: podio 1-2-3, monete guadagnate che salgono, parole nuove del Diario.
- **Tema del turno** (es. "Animali", "Cibo", "Mostri"): le idee del tema costano metà energia. Spinge
  la creatività e cambia ogni turno.

### Scrivere un'idea
- Barra in basso. Invio = l'idea parte. Costo in **Ispirazione** (barra 0-100, si ricarica ~10/s):
  livello 1 = 20, livello 2 = 35, livello 3 = 55; ogni modificatore +10; quantità ×1,5.
- **Manifestazione 0,5 s**: cerchio runico a terra davanti a te (colore dell'idea), suono di carica.
- **Entrata** secondo la famiglia:
  - creature: esplodono fuori da un portale verticale con colonna di luce;
  - cose grandi (case, veicoli, edifici): cadono dal cielo con ombra d'avviso, impatto che fa danno;
  - oggetti: escono da un cubo di luce che si apre;
  - armi: appaiono girando in aria e si piantano a terra;
  - poteri (buff, scudo, trasformazione, aura): una sfera che entra nel giocatore.
- **Massimo 3 idee attive** per giocatore; la quarta fa sparire la più vecchia (puff). Ogni idea ha una
  vita (15-30 s) visibile come anello che si svuota sulla sua etichetta nella HUD.

### Come agiscono le idee
- Ogni idea è autonoma: va verso il **nemico più vicino** (o quello che stai mirando: clic su un nemico
  = "attacca lui!", tutte le tue idee si girano). Senza nemici vicini ti segue.
- Creature: inseguono e attaccano (morso, carica, soffio...).
- Armi: diventano lame/pistole volanti che orbitano attorno a te e colpiscono chi si avvicina.
- Oggetti: ognuno ha la sua azione: il distributore spara lattine, la bomba rotola ed esplode, la
  trappola aspetta, il frigorifero congela...
- Cose grandi: dopo la caduta restano come riparo (e alcune hanno un'azione: il vulcano erutta).
- Cavalcature: appaiono e tu ci sali con E.
- **Firma unica**: un livello di "azioni speciali" scritte a mano per le ~100 voci più cercate
  (distributore, rana, drago, squalo, casa, auto...) sopra i 17 comportamenti generici.
- **Modificatori visibili** su qualsiasi modello (anche della Toolbox): fuoco (fiamme + luce arancio +
  colori bruciati), ghiaccio (materiale ghiaccio, azzurro, brina), oro (colore oro, metallo, scintille),
  gigante (×2,5), mini, elettrico (scariche), velenoso (bolle verdi), fantasma (trasparente)...
- **Contromosse**: tag elementali (fuoco/acqua/ghiaccio/elettrico/terra): un'idea "acqua" fa doppio danno
  a un'idea "fuoco", ecc. Mostrato con un'icona e un "SUPER EFFICACE!" a schermo.

### Il giocatore
- Vita 150. Movimento + **scatto** (Shift / bottone) + **pugno** base (clic, 8 danni) per non essere mai
  disarmati.
- **Ultimate = Mossa speciale con spada** (le 11 di Eclipse Blade): si carica con danni e KO; tasto R
  sul nemico più vicino entro 40 studs. Scena cinematografica completa; la vittima è bloccata e protetta
  dagli altri; danno 90 (non sempre letale).
- **Sbloccabili** con le monete del turno: le 11 Mosse (la prima gratis) e 6 talenti passivi (sceglierne
  1 per turno: "Doppio pensiero" 4 idee attive, "Ispirazione rapida" +30% ricarica, "Mano pesante"
  pugno ×2, "Pelle dura" +25 vita, "Entrata potente" l'entrata fa danno doppio, "Collezionista" +50%
  monete dal Diario).
- Salvataggio con DataStore se disponibile (in Studio serve "Enable Studio Access to API Services"),
  altrimenti solo per la sessione.

### Mappe
- Arena nuova a codice **pulita**: niente parti complanari sovrapposte, tutto rialzato a y=40 sopra la
  Baseplate (che viene nascosta), isole a più livelli, rampe, ripari, bordi con caduta nel vuoto = KO
  per chi è stato spinto (KO assegnato all'ultimo che ti ha colpito).
- Lobby sospesa separata.

### UI
- Font FredokaOne/LuckiestGuy, UIStroke scuri, angoli 12 px, gradienti.
- In alto al centro: timer del turno + tema + top 3. In alto a destra: kill feed con etichette delle voci.
- In basso al centro: barra "Scrivi un'idea" grande + barra Ispirazione + 3 chip delle idee attive.
- A destra in basso: bottone Ultimate tondo con nome della Mossa. Su telefono: SCATTO, PUGNO.
- Centro: annunci grandi con rimbalzo (3-2-1, VIA!, KO!, DOPPIO KO, FINALE, VITTORIA).
- Fine turno: podio + monete + Diario. Lobby: bottoni Mosse, Talenti, Diario.

### Suoni
- Tabella `Shared/Suoni.luau` con id della libreria Roblox; se un id non va, silenzio senza errori.

## Domande aperte (per il critico)
1. Tutti scrivono insieme con energia (proposta) o scrittore a turno come il gioco di riferimento?
2. Armi autonome (orbitano) o in mano al giocatore?
3. La Mossa con spada da 12-14 s in PvP va bene intera, va accorciata, o va usata in altro modo?
4. Punti a tempo con respawn (proposta) o ultimo sopravvissuto?
5. Tema del turno, contromosse elementali, talenti: tenere tutto o tagliare per avere un loop chiaro?
6. Ordine dei traguardi di implementazione.
