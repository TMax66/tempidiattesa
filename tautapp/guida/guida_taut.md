---
titolo: "Guida all'app Tempi di attesa dell'utenza"
sottotitolo: "Principi, regole di misura e uso dell'applicativo di monitoraggio, pagina per pagina"
destinatari: "Utenti dell'applicativo: Direzione, Direttori di Dipartimento, responsabili delle strutture e dei laboratori, Controllo di gestione"
dicitura: "Guida d'uso del Controllo di gestione"
dati_al: "27/11/2026"
piede: "IZSLER - Controllo di gestione - Guida all’app Tempi di attesa dell’utenza"
indice: true
numera_sezioni: true
capitoli_a_pagina_nuova: true
---

# L'app in breve

L'app **Tempi di attesa dell'utenza** misura quanto tempo passa fra la consegna di un
campione all'Istituto e l'emissione del Rapporto di Prova, per ogni struttura che accetta
campioni e per ogni laboratorio che esegue esami per altre strutture. Serve a vedere dove
si forma l'attesa e a confrontare le strutture con regole uguali per tutti.

- **Chi la usa**: Direzione, Direttori di Dipartimento, responsabili delle strutture e dei
  laboratori, Controllo di gestione. Tutti vedono i dati di tutte le strutture.
- **Sola lettura**: nessuna schermata modifica i dati.
- **Aggiornamento**: ogni mattina, nei giorni feriali, una procedura automatica legge i
  dati del sistema informativo dell'Istituto e aggiorna l'app. La data dei dati è nella
  riga di stato.
- **Fase di prova**: l'app è in rodaggio sul server di test. La pubblicazione definitiva
  avverrà dopo la valutazione dei Direttori di Dipartimento. La proposta di target che
  l'app mostra è una proposta tecnica del Controllo di gestione, non decisa dalla
  Direzione (capitolo 4).

La guida ha due parti. I capitoli 2–4 spiegano **che cosa si misura e con quali regole**:
sono la base per leggere qualsiasi numero dell'app. I capitoli 5–12 descrivono **le
schermate**, una per una, con quello che si vede e come si usa.

## Le parti fisse della pagina

![Il Quadro generale all'apertura: tutto l'Istituto, ruolo «Accetta i campioni»](img/01_quadro_generale.png)

| Elemento | Dove | Che cosa contiene |
|---|---|---|
| Barra scura | in alto | il nome dell'app e le pagine: Quadro generale, Andamento, Fasi, Data prevista, Metodo; il menu **Guida** apre questa guida nel browser o la scarica in PDF |
| Riga di stato | sotto la barra | che cosa si misura, da quale data partono le consegne, la data dei dati, la data fino a cui i dati sono consolidati, l'avviso sulla proposta di target |
| Filtri | colonna a sinistra | periodo, dipartimento, centro di costo, ruolo (capitolo 5). La freccia in alto chiude la colonna per lasciare più spazio alle tabelle |
| Piede | in basso | IZSLER · Controllo di gestione |

: Le parti fisse della pagina

![Il menu Guida nella barra](img/15_menu_guida.png)

I filtri valgono per tutte le pagine: si sceglie una volta la struttura e il periodo, poi
si passa da una pagina all'altra.

# Che cosa si misura

## Il tempo di attesa dell'utenza

Il **tempo di attesa dell'utenza** è il numero di **giorni lavorativi** fra la consegna
del campione all'Istituto e il primo Rapporto di Prova.

- Il giorno della consegna non si conta; sabati, domeniche e festività nazionali sono
  esclusi. Attesa 0 vuol dire Rapporto emesso il giorno stesso della consegna.
- **Si parte dalla consegna, non dall'accettazione.** La data di accettazione è quella in
  cui il campione viene registrato: un campione consegnato quando l'accettazione è chiusa
  viene registrato il primo giorno utile, ma per l'utente l'attesa è cominciata prima.
  Dove la data di consegna non è registrata, l'attesa parte dalla data di accettazione
  (la pagina Metodo dice in quanti casi).
- **Si arriva al primo Rapporto di Prova**, cioè al momento in cui l'utente riceve il
  risultato. Dove manca si usa la data di conferma del Rapporto. Le accettazioni con un
  Rapporto riemesso e senza data del primo Rapporto sono escluse, perché la riemissione
  allungherebbe l'attesa.

## L'accettazione, unità di misura

L'unità è l'**accettazione** (anno e numero). Un'accettazione può comprendere più esami;
l'utente riceve il Rapporto quando **tutti** gli esami richiesti sono conclusi. Per questo
l'attesa si misura sull'accettazione intera e non sul singolo esame.

L'**esame che chiude per ultimo** è quello la cui analisi finisce per ultima: è l'esame
che determina quando l'accettazione si può chiudere. Le fasi dell'attesa (capitolo 9) si
leggono lungo questo esame.

## IN e OUT

Le accettazioni sono di due tipi, che l'app tiene sempre separati e non somma mai:

- **IN**: tutti gli esami sono eseguiti dalla struttura che ha accettato il campione;
- **OUT**: almeno un esame è eseguito da un'altra struttura dell'Istituto.

Per gli sportelli di reparto (capitolo 3) un'accettazione è IN se gli esami sono eseguiti
dai laboratori dello stesso reparto. Note, opinioni e altre righe che non sono esami non
contano. Le due famiglie hanno attese diverse per natura: le OUT comprendono l'invio del
campione e il trasferimento a un'altra sede.

## Il periodo e i dati consolidati

**Perimetro.** L'app considera i campioni consegnati dal **27/07/2026**: da quella data
tutte le date del percorso (consegna, programmazione, invio, presa in carico, primo
Rapporto di Prova) sono registrate in modo completo. Le date precedenti mancano e non
saranno recuperate.

**Dati consolidati e provvisori.** Nel sistema informativo un'accettazione compare solo
quando il Rapporto di Prova è emesso. Le consegne più recenti sono quindi incomplete, e
proprio nel modo peggiore: mancano le accettazioni ancora aperte, cioè quelle con
l'attesa più lunga. Per questo:

- si considerano **consolidate** le consegne di almeno 45 giorni prima della data dei dati;
  la data limite è nella riga di stato ("Consolidati fino al …");
- il periodo proposto all'apertura finisce a quella data;
- se si allarga il periodo oltre, l'app avvisa che una parte dei dati è provvisoria, e le
  quote rispetto alla proposta di target si calcolano comunque solo sulle accettazioni
  consolidate.

::: {.riquadro}
**Mediana e 90° percentile.** La mediana è il valore entro cui si chiude almeno metà delle
accettazioni; il 90° percentile quello entro cui se ne chiudono nove su dieci. L'attesa è
in giorni interi e molte accettazioni hanno la stessa attesa: una mediana di 3 giorni
dice che *almeno* metà si chiude entro 3 giorni, non esattamente metà. Il 90° percentile
descrive i casi lunghi, che la mediana non vede.
:::

## Che cosa resta fuori

- **Prestazioni senza campione**: le accettazioni numerate da 9.000.000 in su (smaltimento
  carcasse, gestione di materiale arrivato con corrieri, sopralluoghi, elaborazioni di
  dati). Hanno attesa zero e falserebbero le statistiche.
- **Accettazioni registrate nel nuovo sistema SIGLA**, finché il fornitore non corregge le
  date dei singoli esami nella fonte.
- **Latte di routine**: è un flusso a sé, con tempi propri.
- Accettazioni senza date di analisi, o con l'inizio dell'analisi registrato prima
  dell'accettazione.

La pagina Metodo riporta quante accettazioni sono escluse e per quale motivo.

# Ruoli e sportelli di reparto

## Due ruoli per ogni centro di costo

Un centro di costo può **accettare campioni** dagli utenti ed **eseguire esami per altre
strutture**. I due ruoli hanno misure diverse, che non si sommano: la prima riguarda
l'utente, la seconda il servizio reso alla struttura che invia. Nell'app si sceglie con il
filtro **Ruolo**.

| Ruolo | Che cosa si conta | Tratto misurato |
|---|---|---|
| Accetta i campioni | le accettazioni registrate dal centro | l'attesa dell'utente, dalla consegna al Rapporto di Prova |
| Esegue esami per altre strutture | gli esami ricevuti da altre strutture | dalla presa in carico del campione alla fine dell'analisi |

: I due ruoli

Per chi esegue per altri il tratto si ferma alla fine dell'analisi: la data in cui chi
esegue valida il proprio risultato non è registrata, quindi il tempo fra la fine
dell'analisi e il Rapporto non si può attribuire a un solo laboratorio. Gli esami che un
laboratorio esegue per la propria struttura (o per lo sportello del proprio reparto) sono
interni: non compaiono nel ruolo "Esegue".

## Gli sportelli di reparto

In alcuni reparti della sede i campioni sono registrati da uno **sportello comune del
reparto** (codici 41CC…47CC e 550C), non dal laboratorio. Lo sportello non è un
laboratorio: non esegue esami, è la porta d'ingresso dei laboratori del reparto.

- Gli sportelli non sono nell'elenco dei centri di costo. Scegliendo un laboratorio del
  reparto con il ruolo "Accetta i campioni", l'app mostra le accettazioni del suo
  sportello, **intere**: non vengono divise fra i laboratori.
- Il motivo: dentro il reparto la data di invio del campione al laboratorio non è
  registrata e la presa in carico lo è solo in parte, quindi il tempo di ciascun
  laboratorio sarebbe impreciso.
- La pagina Fasi mostra quale laboratorio esegue gli esami di ciascuno sportello e quale
  chiude le accettazioni (capitolo 9).

## Chi chiude un'accettazione OUT

Un'accettazione è OUT se almeno un esame è eseguito altrove, ma l'attesa la decide
l'esame che finisce per ultimo. L'app distingue tre casi:

- **esterno**: l'ultimo esame a finire è eseguito da un'altra struttura (è il caso più
  frequente, oltre nove su dieci);
- **interno in parallelo**: l'ultimo a finire è interno ed era già iniziato prima che
  finisse l'esame esterno; l'attesa dipende da chi accetta;
- **interno dopo l'esterno**: l'ultimo a finire è interno ed è iniziato dopo la fine
  dell'esame esterno, ad esempio un antibiogramma dopo un'identificazione fatta altrove.

La classificazione IN e OUT non cambia: descrive il percorso del campione ed è nota al
momento dell'accettazione.

# La proposta di target

::: {.riquadro}
**Proposta tecnica, non decisa.** Le soglie e i livelli che l'app mostra sono una proposta
del Controllo di gestione costruita sui dati del 2026. La decisione sui target spetta
alla Direzione. La riga di stato lo ricorda in ogni pagina.
:::

## Il principio: ognuno risponde del tratto che governa

La proposta non chiede a tutte le strutture lo stesso numero di giorni: gli esami hanno
tempi tecnici diversi e non tutta l'attesa dipende da chi accetta il campione.

1. **Una soglia per ogni tratto, presa dall'Istituto.** La soglia è il tempo entro cui
   l'Istituto, nel 2026, compie quel tratto nel 90% dei casi, arrotondato al giorno intero,
   senza margini.
2. **Ogni centro di costo è giudicato sul tratto che governa.**

| Chi | Tratto | Soglia |
|---|---|---|
| Chi accetta, accettazioni IN | attesa intera, dalla consegna al Rapporto | propria di ogni accettazione: la più lunga fra quelle degli esami richiesti (da 1 a oltre 15 giorni) |
| Chi accetta, accettazioni OUT | dalla consegna all'ultimo invio a un'altra struttura | 5 giorni |
| Chi accetta, accettazioni OUT | dal rientro dell'ultimo risultato esterno al Rapporto | 2 giorni |
| Chi esegue per altri | dalla presa in carico alla fine dell'analisi | propria di ogni esame |

: Tratti e soglie della proposta

- L'**attesa intera delle OUT** è mostrata come esito di rete, senza livello: dipende da
  più strutture e dal trasporto.
- Le OUT chiuse da un esame **interno in parallelo** si giudicano come le IN, con la soglia
  dei soli esami interni.
- La soglia di un esame IN cambia con il tipo di esame: per questo i centri con esami
  lunghi non sono penalizzati.

## I livelli

Per ogni tratto l'app calcola la **quota entro soglia**: la percentuale di accettazioni (o
di esami) che hanno rispettato la loro soglia. La quota si traduce in un livello.

| Livello | Quota entro soglia | Lettura |
|---|---|---|
| Oltre l'obiettivo | 95% o più | meglio della norma dell'Istituto: è il livello sfidante |
| Obiettivo raggiunto | dal 90% al 95% | lavora come la norma dell'Istituto |
| Vicino all'obiettivo | dall'85% al 90% | un po' sotto la norma: va capito dove si perde tempo |
| Sotto l'obiettivo | meno dell'85% | sotto la norma dell'Istituto |
| Casi insufficienti | meno di 30 casi | la quota si mostra, il livello no |

: I livelli della proposta

Le quote si calcolano solo sulle accettazioni **consolidate** del periodo scelto e che
hanno una soglia. Poiché le soglie vengono dagli stessi dati che giudicano, l'Istituto sta
per costruzione intorno al 90%: il livello dice se una struttura lavora come la media
dei colleghi sugli stessi esami e sugli stessi tratti, non se i tempi dell'Istituto siano
adeguati in assoluto.

# I filtri

La colonna dei filtri, a sinistra, vale per tutte le pagine.

| Filtro | Che cosa fa |
|---|---|
| **Periodo di consegna** | le accettazioni con la consegna del campione fra le due date. All'apertura va dal 27/07/2026 alla data di consolidamento; si può allargare fino alla data dei dati, ma le consegne più recenti sono provvisorie (capitolo 2) e l'app lo segnala con un avviso in cima alla pagina |
| **Dipartimento** | uno o più dipartimenti; vuoto = tutti. Restringe anche l'elenco dei centri di costo |
| **Centro di costo** | uno o più centri di costo, cercabili per nome o codice; vuoto = tutti. Per i laboratori dei reparti di sede, con il ruolo "Accetta i campioni", si vedono le accettazioni dello sportello del reparto (capitolo 3) |
| **Ruolo** | "Accetta i campioni" oppure "Esegue esami per altre strutture" (capitolo 3). Sotto il filtro una riga ricorda che cosa si sta misurando |

: I filtri

Dipartimento e centro di costo si riferiscono alla struttura **che accetta** con il ruolo
"Accetta i campioni" e alla struttura **che esegue** con il ruolo "Esegue esami per altre
strutture". Se la selezione non contiene casi, la pagina lo dice invece di mostrare
tabelle vuote.

# Quadro generale

La prima pagina riassume l'attesa della selezione: tessere con i numeri principali, la
distribuzione dei giorni di attesa e il confronto fra le strutture. Nell'esempio è
selezionata la Sede Territoriale di Bergamo.

![Quadro generale: la selezione di un centro di costo](img/05_quadro_bergamo.png)

## Le tessere

Le tessere sono su due righe, sempre separate: **IN** (blu) e **OUT** (giallo). Ogni riga
ha:

- **Accettazioni**: quante accettazioni della selezione;
- **Mediana** e **90° percentile** dell'attesa, in giorni lavorativi;
- una tessera con il bordo tratteggiato per la **proposta di target**:
  - per le IN, *Attesa entro la soglia dell'accettazione*: la quota di accettazioni chiuse
    entro la propria soglia, con il livello;
  - per le OUT, i due tratti governati da chi accetta (*consegna → invio entro 5 giorni* e
    *rientro del risultato → Rapporto entro 2 giorni*), ciascuno con quota e livello, e
    l'attesa intera OUT come esito di rete, senza livello.

Il bordo tratteggiato distingue ciò che è proposta da ciò che è misura.

Sopra le tessere possono comparire due avvisi: uno se il periodo comprende consegne
provvisorie, l'altro se i centri scelti eseguono anche esami per altre strutture (in quel
caso si vedono con il ruolo "Esegue esami per altre strutture").

## La distribuzione dell'attesa

Il grafico mostra, separatamente per IN e OUT, la quota di accettazioni per ogni numero di
giorni lavorativi di attesa. L'ultima barra (16+) raccoglie le attese oltre 15 giorni. Una
distribuzione concentrata a sinistra vuol dire attese brevi e regolari; una coda lunga a
destra vuol dire una parte di casi che si allunga molto, anche quando la mediana è bassa.

## Il confronto per livello organizzativo

![Confronto per livello organizzativo: centri di costo dell'Istituto](img/02_confronto_livello.png)

La tabella mette a confronto le strutture della selezione. Il menu in alto sceglie il
livello: **dipartimento**, **struttura complessa** o **centro di costo**. Per ogni riga:

- **IN**: accettazioni, mediana, 90° percentile e quota entro soglia con il livello;
- **OUT**: accettazioni, mediana, 90° percentile, quota delle OUT sul totale, quota
  dell'invio entro 5 giorni e del Rapporto entro 2 giorni dal rientro, con il livello.

Le colonne si ordinano con un clic sul titolo; il campo **Cerca** filtra le righe per
nome. La tabella è più larga della pagina: le ultime colonne si raggiungono scorrendo a
destra, oppure chiudendo la colonna dei filtri con la freccia in alto.

**Un clic su una riga apre l'elenco delle accettazioni di quella struttura** (capitolo 7).
La colonna su cui si clicca decide che cosa si apre: una colonna IN apre solo le IN, una
colonna OUT solo le OUT, il nome della struttura le apre tutte.

# Il dettaglio delle accettazioni

Dalle tabelle per struttura, per laboratorio e per esame si arriva alle **singole
accettazioni** (o ai singoli esami, con il ruolo "Esegue"). È lo strumento per capire un
numero: dall'indicatore si passa ai campioni che lo determinano.

![Il dettaglio: le accettazioni IN di un centro di costo, dalla più lunga](img/03_dettaglio.png)

## Che cosa contiene

La finestra occupa tutto lo schermo. Il titolo dice il gruppo cliccato e il tipo (IN, OUT
o tutte); sotto, quante righe ci sono. Le accettazioni sono ordinate **dalla più lunga**.
Per ogni accettazione:

- **chi e che cosa**: numero di accettazione, centro di costo, tipo, esame che chiude per
  ultimo, chi lo esegue;
- **le date di ogni tratto**, in grigio, ciascuna seguita in nero dai **giorni lavorativi
  del tratto che termina in quella data**;
- **la proposta**: la soglia dell'accettazione (per le IN) e l'**esito**: entro o oltre la
  soglia; per le OUT invio oltre e/o Rapporto oltre; "senza soglia" se non ce n'è una;
  "provvisoria" se la consegna è dopo la data di consolidamento.

| Data | Giorni che la seguono |
|---|---|
| Consegna | – |
| Accettazione | consegna → accettazione |
| Programmazione | per le OUT, accettazione → programmazione |
| Invio e presa in carico (OUT) | programmazione → invio; trasferimento |
| Inizio analisi | accettazione → inizio analisi (per le OUT presa in carico → inizio) |
| Fine analisi | durata dell'analisi |
| Rapporto di prova | fine analisi → Rapporto; poi l'attesa intera, consegna → Rapporto |
| Ultimo invio, rientro dell'ultimo esame esterno (OUT) | consegna → ultimo invio; rientro → Rapporto: i due tratti della proposta OUT |

: Le date e i giorni nel dettaglio

Le date intermedie sono quelle dell'esame che chiude per ultimo. Una data vuota vuol dire
che non è stata registrata: in quel caso anche i giorni del tratto restano vuoti.

## Come si usa

![Il dettaglio con il pulsante «Solo date»: il percorso di ogni accettazione giorno per giorno](img/04_dettaglio_solo_date.png)

- Il **numero di accettazione** resta fermo a sinistra quando si scorre verso destra; i
  titoli delle colonne restano fermi in alto quando si scorre verso il basso.
- I pulsanti **Tutte le colonne**, **Solo date**, **Solo giorni** riducono le colonne:
  "Solo date" mostra il percorso del campione giorno per giorno, "Solo giorni" la durata
  dei tratti. Le colonne descrittive (centro di costo, tipo, esame, esito) restano sempre.
- I campi sotto i titoli **filtrano** le righe: per testo, per intervallo di numeri o di
  date. Un clic sul titolo ordina la colonna.
- **Scarica per Excel** salva l'elenco intero in un file che Excel apre direttamente, con
  tutte le colonne e le date in formato gg/mm/aaaa. Lo scaricamento non tiene conto dei
  filtri della finestra.
- Ai livelli dipartimento e struttura complessa, sopra l'elenco c'è un riepilogo per il
  livello sottostante.
- **Chiudi** (o un clic fuori dalla finestra) torna alla pagina.

Il dettaglio si apre dalle tabelle *Confronto per livello organizzativo* (Quadro
generale), dalle tabelle degli *sportelli di reparto*, del *percorso del campione OUT* e
degli *esami che chiudono per ultimi* (Fasi), e dalle tabelle del ruolo "Esegue". Nella
pagina Data prevista il clic su una riga filtra invece la tabella "Accettazione per
accettazione" della stessa pagina.

# Andamento

La pagina mostra come cambiano le misure nel tempo, settimana per settimana o mese per
mese.

![Andamento: la carta di controllo sulla quota entro soglia, un pannello per tratto](img/06_andamento.png)

In alto si sceglie il **periodo** (settimana o mese) e la **misura**:

- **Quota entro la soglia proposta: carta di controllo** (proposta all'apertura): un
  pannello per ogni tratto governato: IN, OUT invio, OUT Rapporto dopo il rientro, oppure
  il tratto di chi esegue;
- **Mediana** e **90° percentile** dell'attesa;
- **Numero di casi**.

::: {.riquadro}
**Come si legge la carta di controllo.**

- Ogni **punto** è la quota di casi del periodo chiusi entro la soglia proposta.
- La **linea tratteggiata colorata** è la quota della selezione su tutti i periodi completi.
- La **fascia** sono i limiti di variazione attesi per il caso (tre errori standard): si
  allarga quando i casi del periodo sono pochi. Quando i casi sono molti (un dipartimento,
  l'Istituto) i limiti sono allargati con la correzione di Laney, perché la quota varia
  anche per la diversa composizione di laboratori ed esami da un periodo all'altro.
- Un **punto fuori dalla fascia** (cerchiato) segnala un periodo che si discosta più di
  quanto spieghi il caso: è un periodo da guardare, non un giudizio.
- I **punti vuoti** sono periodi con meno di 30 casi, senza limiti.
- L'**area grigia** è l'ultimo periodo, che comprende giorni non ancora consolidati: è
  mostrato, ma escluso dalla linea centrale e senza limiti.
- Le **linee punteggiate grigie** sono i livelli della proposta: 90% (obiettivo) e 95%
  (oltre l'obiettivo).
:::

Sotto il grafico, la tabella **Serie** riporta per ogni periodo e tratto i casi, quelli
entro soglia, la quota, la linea centrale, i limiti e il segnale (fuori dai limiti o
provvisorio). La serie è ancora breve: la lettura è indicativa.

# Fasi

La pagina mostra **dove si forma l'attesa**: quanto pesano i tratti prima, durante e dopo
l'analisi, e per le OUT il percorso del campione fra le strutture. Le fasi sono quelle
dell'esame che chiude per ultimo l'accettazione.

## Dove si forma l'attesa e la catena delle IN

![Fasi: dove si forma l'attesa e la catena delle accettazioni IN](img/07_fasi_attesa.png)

- **Dove si forma l'attesa**: quattro fasi: dalla consegna alla registrazione
  dell'accettazione, prima dell'analisi (accettazione → inizio), analisi (inizio → fine),
  dopo l'analisi (fine → Rapporto). Il grafico mostra i giorni medi, che sommati danno
  l'attesa media; la tabella mediana e 90° percentile.
- **Accettazioni IN: dalla consegna al Rapporto di Prova**: la stessa attesa scomposta in
  cinque tratti, con la programmazione. Si usa solo dove la data di programmazione è
  coerente (fra l'accettazione e l'inizio dell'analisi); la nota in alto dice quante
  accettazioni restano fuori e perché.

## Le accettazioni OUT

![Fasi: chi chiude le accettazioni OUT e il percorso del campione](img/08_fasi_out.png)

- **Chi chiude l'accettazione**: quante OUT sono chiuse da un esame esterno, da un esame
  interno in parallelo o da un esame interno iniziato dopo l'esterno (capitolo 3), con
  mediana, 90° percentile e, per le interne in parallelo, la quota entro la soglia dei soli
  esami interni.
- **Percorso del campione**: per le OUT chiuse da un esame esterno, i tratti di chi accetta
  (consegna, programmazione, invio), il trasferimento (dall'invio alla presa in carico) e i
  tratti di chi esegue (sosta prima dell'analisi, analisi), fino al Rapporto. Il dettaglio
  si legge **per centro di costo che accetta** o **per centro di costo che esegue**; un clic
  su una riga apre le accettazioni con tutte le date del percorso.

## Gli esami che chiudono per ultimi

![Fasi: gli esami che chiudono per ultimi le accettazioni](img/09_fasi_esami.png)

La tabella elenca gli esami che più spesso chiudono le accettazioni della selezione (IN
oppure OUT, a scelta), con chi li esegue, quante accettazioni chiudono, la quota sul totale
e l'attesa. Serve a vedere quali esami determinano i tempi più lunghi. Un clic su una riga
apre le accettazioni chiuse da quell'esame.

## Gli sportelli di reparto

![Fasi: chi esegue gli esami delle accettazioni di uno sportello di reparto](img/12_fasi_sportello.png)

Il riquadro compare quando la selezione comprende un laboratorio di un reparto con
sportello. Per ogni sportello e laboratorio:

- **colonne sugli esami**: quanti esami il laboratorio esegue per lo sportello, in quante
  accettazioni, e i tempi degli esami (programmazione → inizio, analisi), che non si
  sommano all'attesa;
- **colonne sull'accettazione**: quante accettazioni il laboratorio **chiude** (esegue
  l'esame che finisce per ultimo) e l'attesa intera dell'utente; ogni accettazione è
  contata una volta sola.

La riga "Altre strutture (OUT)" raccoglie gli esami inviati fuori dal reparto. Un clic su
una riga apre le accettazioni che quel laboratorio chiude.

# Il ruolo "Esegue esami per altre strutture"

Con il ruolo "Esegue esami per altre strutture" le pagine Quadro generale, Andamento e Fasi
descrivono gli **esami ricevuti** da altre strutture, nel tratto che chi esegue governa:
dalla presa in carico del campione alla fine dell'analisi.

![Quadro generale con il ruolo «Esegue esami per altre strutture»](img/10_quadro_esegue.png)

- **Quadro generale**: esami ricevuti, mediana e 90° percentile del tratto, quota di esami
  entro la soglia dell'esame (proposta). Il tratto si misura solo sugli esami con la data
  di presa in carico registrata: la tessera dice quanti sono. Seguono la distribuzione e il
  confronto per livello; un clic su una riga apre gli esami di quella struttura con tutte
  le date (programmazione, invio, presa in carico, inizio e fine analisi, Rapporto).
- **Andamento**: la carta di controllo sulla quota di esami entro soglia.
- **Fasi**: i tratti dell'esame ricevuto (trasferimento, sosta prima dell'analisi,
  analisi), il dettaglio per **centro di costo che invia** e gli **esami più frequenti**.

![Fasi con il ruolo «Esegue»: tratti dell'esame ricevuto e centri che inviano](img/11_fasi_esegue.png)

# Data prevista

La pagina simula una **data prevista del Rapporto di Prova** per ogni accettazione e la
confronta con il Rapporto effettivo. È una **misura interna di performance del
laboratorio**: oggi nessuna data viene comunicata ai clienti, e se e come comunicarla è
ancora da decidere. Si vede con il ruolo "Accetta i campioni" e solo sulle accettazioni
consolidate.

![Data prevista](img/13_data_prevista.png)

**Come è calcolata.** Per ogni esame richiesto si prende il tempo entro cui l'Istituto
arriva dalla consegna alla fine dell'analisi nel 90% dei casi (per settore, esame ed
esecuzione in sede o altrove); per l'accettazione vale l'esame più lungo, la stessa regola
della soglia IN. A differenza della soglia, i riferimenti di ogni mese sono stimati sulle
consegne dei **sei mesi precedenti**, consolidate all'inizio del mese: la simulazione usa
solo quello che si sarebbe saputo in quel momento.

Che cosa si vede:

- **tessere**: accettazioni con data, quota di date rispettate, quota con oltre 5 giorni
  di ritardo, giorni previsti ed effettivi (mediane);
- **scarto fra giorni effettivi e attesi**: a sinistra dello zero il Rapporto è arrivato
  prima della data prevista, a destra dopo;
- **tenuta nel tempo**, per mese di consegna;
- **confronto per livello organizzativo** ed **esami che fissano la data**: l'esame che
  fissa la data è quello con il tempo previsto più lungo; una quota bassa di date
  rispettate indica un riferimento da rivedere, o esami a cui spesso se ne aggiungono altri
  (conferme, antibiogrammi);
- **accettazione per accettazione**: consegna, esami, esame che fissa la data, data
  prevista, Rapporto, scarto. Un clic su una riga delle due tabelle precedenti filtra
  questa tabella; il pulsante **Mostra tutte** toglie il filtro.

# Metodo

![Metodo](img/14_metodo.png)

La pagina Metodo riassume nell'app le regole descritte nei capitoli 2–4 e riporta tre
tabelle di controllo:

- **Quanto pesa ciascun ruolo, per centro di costo**: accettazioni IN e OUT ed esami
  ricevuti da altre strutture, per capire per quali centri conta di più il ruolo "Esegue";
- **Accettazioni considerate** e **accettazioni escluse e motivo** nel periodo;
- **Da quale data parte l'attesa**: dalla consegna o, dove manca, dall'accettazione.

# Limiti e avvertenze

::: {.limiti}
## Che cosa i dati non consentono ancora di dire {.unnumbered .unlisted}

- **Soglie autoreferenziali.** Le soglie sono stimate sugli stessi dati che giudicano. Per
  gli esami eseguiti da un solo laboratorio la soglia coincide con i suoi tempi abituali e
  la quota misura soprattutto la regolarità.
- **Periodo breve.** Le date complete esistono dal 27/07/2026: le serie sono di pochi mesi
  e i livelli sono indicativi.
- **Date registrate da chi lavora.** Una presa in carico registrata tardi appare come un
  trasferimento lungo; dove una data manca, il tratto non si misura. Nel dettaglio si
  vedono le date così come sono registrate, anche quando non sono coerenti (ad esempio una
  programmazione dopo l'inizio dell'analisi).
- **Sportelli di reparto.** Le loro accettazioni non si dividono fra i laboratori; i
  laboratori dietro uno sportello non hanno un indicatore proprio come chi accetta.
- **Chi esegue per altri.** L'indicatore distingue ancora poco fra i centri e si basa su
  pochi mesi di dati; il tratto dopo la fine dell'analisi non è attribuibile.
- **Fuori dalla misura.** SIGLA (finché il fornitore non corregge le date degli esami),
  latte di routine, prestazioni senza campione.
:::

Errori, dati che non tornano e funzioni mancanti si segnalano al Controllo di gestione.
