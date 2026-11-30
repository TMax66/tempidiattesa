---
titolo: "Leggere l'applicativo di monitoraggio dei tempi di attesa"
sottotitolo: "Un caso guidato: Sede Territoriale di Bergamo (centro di costo 6110) — campioni consegnati dal 27/07 al 13/10/2026"
destinatari: "Responsabile del Controllo di gestione, per l'incontro con la Direzione generale"
dicitura: "Documento di studio del Controllo di gestione"
dati_al: "27/11/2026"
piede: "IZSLER - Controllo di gestione - TAUT, lettura guidata del centro 6110"
indice: true
numera_sezioni: true
capitoli_a_pagina_nuova: false
---

<style>figure img { max-height: 175mm; } table { break-inside: avoid; page-break-inside: avoid; } nav.indice { column-count: 2; column-gap: 8mm; } nav.indice li { break-inside: avoid; }</style>

Questo documento accompagna, schermata per schermata, la lettura di una sede attraverso l'applicativo di monitoraggio del tempo di attesa dell'utenza. La sede scelta è Bergamo. Lo scopo è doppio: mostrare *come si usa* l'applicativo, cioè in che ordine si aprono le pagine e che cosa si chiede a ciascuna, e mostrare *che cosa se ne ricava* sul piano gestionale. Il testo segue il percorso che si farà a schermo durante l'incontro: quadro generale, proposta di target, fasi, esami eseguiti per altre strutture. Ogni capitolo si chiude con le informazioni che quella pagina consegna a chi dirige.

Tutti i numeri sono quelli che l'applicativo mostra con il filtro "Centro di costo = Sede Territoriale di Bergamo" e il periodo proposto all'apertura. L'applicativo affianca ai tempi una **proposta di target**: è una proposta tecnica del Controllo di gestione, costruita sui dati del 2026, e non è stata decisa dalla Direzione. La guida la presenta come tale.

# Prima di aprire l'applicativo: tre cose da dire

**Che cosa si misura.** Il tempo di attesa è il numero di giorni lavorativi fra il giorno in cui il campione viene *consegnato* all'Istituto e il giorno del primo Rapporto di Prova. Si parte dalla consegna e non dalla registrazione dell'accettazione, perché per l'utente l'attesa comincia quando lascia il campione. Sabati, domeniche e festività nazionali non contano; un'attesa di 0 significa che il rapporto è uscito lo stesso giorno della consegna.

**IN e OUT.** Un'accettazione è IN quando tutti gli esami richiesti sono eseguiti dalla sede che ha ricevuto il campione; è OUT quando almeno un esame è eseguito da un'altra struttura dell'Istituto. Sono due percorsi diversi e l'applicativo non li somma mai in un solo numero: li mostra affiancati, in blu e in giallo.

**Il periodo.** L'applicativo considera i campioni consegnati dal 27/07/2026, cioè da quando le date di consegna, programmazione, invio e presa in carico sono registrate in modo completo. All'apertura propone il periodo *consolidato*, fino al 13/10/2026: un'accettazione entra nei dati solo quando il rapporto è emesso, quindi le settimane più recenti contengono soltanto le pratiche chiuse in fretta e mostrerebbero tempi più brevi del reale. Per Bergamo il periodo contiene 2.105 accettazioni: undici settimane complete, agosto compreso, più i primi due giorni della dodicesima.

::: {.riquadro}
**Come si imposta il caso.** Nella barra a sinistra, alla voce "Centro di costo", si sceglie "Sede Territoriale di Bergamo (6110)". Sotto, la voce "Ruolo" dice da quale punto di vista si guarda la sede. Con "Accetta i campioni", la scelta proposta, si vedono le accettazioni registrate dalla sede e l'attesa dell'utente. Con "Esegue esami per altre strutture" si vedono gli esami che la sede esegue su campioni accettati da altri. Il filtro vale per tutte le pagine.
:::

# Quadro generale: due sedi in una

La prima pagina risponde alla domanda più semplice: quanto aspetta l'utente che porta un campione a Bergamo?

![Pagina "Quadro generale", Sede di Bergamo, ruolo "Accetta i campioni": i riquadri di sintesi per IN (blu) e OUT (giallo). Il quarto riquadro di ogni riga, con il bordo tratteggiato, è la proposta di target.](img/01_quadro_finestra.png)

Ogni riga ha tre riquadri descrittivi: numero di accettazioni, mediana e 90° percentile. Il quarto riquadro è la proposta di target, che si legge nel capitolo successivo.

I riquadri descrittivi raccontano subito che a Bergamo convivono due realtà. Le accettazioni IN sono 866. La mediana è 0: più della metà dei rapporti esce il giorno stesso della consegna. Il 90° percentile è 4: nove accettazioni su dieci si chiudono entro quattro giorni lavorativi. Le accettazioni OUT sono 1.239, con mediana 5 giorni e 90° percentile 12.

Il primo dato da far notare non è però un tempo: è una proporzione. Su 2.105 accettazioni, 1.239 sono OUT, il 58,9%. Nell'intero Istituto la quota è il 39,8%. Per sei utenti su dieci che consegnano a Bergamo, la risposta dipende anche da un altro laboratorio.

## La distribuzione

Sotto i riquadri, il grafico mostra *come* si distribuiscono le attese, non solo il loro valore tipico.

![Riquadro "Distribuzione del tempo di attesa": quota di accettazioni per giorni lavorativi di attesa.](img/03_quadro_distribuzione.png)

Per le IN la barra più alta è quella dello zero: il 53,0% delle accettazioni si chiude nel giorno di consegna e il 67,6% entro il giorno lavorativo successivo. La coda è corta: oltre i cinque giorni resta il 3,0%.

Per le OUT la forma è un'altra. Nessuna accettazione si chiude in giornata. Le barre crescono fino a 3–5 giorni e poi scendono lentamente. Entro 4 giorni è chiuso il 41,1% delle accettazioni, entro 7 il 71,8%, entro 10 l'85,6%. Resta un 14,4%, 178 accettazioni, che supera i dieci giorni lavorativi: due settimane di calendario.

## La posizione fra le sedi

In fondo alla pagina una tabella confronta le unità: dipartimenti, strutture complesse o centri di costo. Per collocare Bergamo fra le sedi lombarde si toglie il filtro sul centro di costo e si sceglie, alla voce "Dipartimento", il Dipartimento Area Territoriale Lombardia. Con il livello "Centro di costo" la tabella mostra le nove sedi del dipartimento.

![Tabella "Confronto per livello organizzativo", Dipartimento Area Territoriale Lombardia, livello Centro di costo. Le colonne con il livello colorato sono la proposta di target.](img/04_quadro_lombardia.png)

| | Bergamo | Istituto |
|---|---:|---:|
| IN: mediana (giorni lavorativi) | 0 | 3 |
| IN: 90° percentile | 4 | 7 |
| OUT: mediana | 5 | 5 |
| OUT: 90° percentile | 12 | 11 |
| Quota di accettazioni OUT | 58,9% | 39,8% |

: Bergamo e l'Istituto, periodo 27/07–13/10/2026

Sulle IN Bergamo è fra le sedi più rapide; sulle OUT è in linea con l'Istituto. Fra le sedi con almeno 600 accettazioni la sua quota di OUT è la quinta più alta.

::: {.riquadro}
**Che cosa consegna questa pagina.** Bergamo non ha *un* tempo di attesa: ne ha due. Sugli esami che esegue in proprio la risposta arriva in giornata nella metà dei casi. Sugli esami che invia, l'utente aspetta in mediana una settimana di calendario e in un caso su sette più di due. Poiché le OUT sono la maggioranza, l'esperienza tipica dell'utente di Bergamo è quella gialla, non quella blu. Un solo numero medio per la sede nasconderebbe entrambe le cose.
:::

# La proposta di target: come si legge

Il quarto riquadro di ogni riga e le colonne colorate della tabella sono la proposta di target. La riga di stato in alto lo ricorda: "Target: proposta tecnica sui dati 2026, non decisa dalla Direzione". Questo capitolo spiega come è costruita e che cosa dice di Bergamo.

## Il principio: ognuno risponde del tratto che governa

La proposta non chiede a ogni sede lo stesso numero di giorni. Gli esami hanno tempi tecnici molto diversi: una ricerca di Trichinella si chiude in giornata, una ricerca di Listeria richiede giorni di coltura. E non tutta l'attesa dipende da chi accetta il campione. Per questo la regola ha due parti.

1. **Una soglia per ogni tratto, presa dall'Istituto.** La soglia è il tempo entro cui l'Istituto, nel 2026, compie quel tratto nel 90% dei casi, arrotondato al giorno intero e senza margini aggiunti. Per i tratti che usano le date di invio e di presa in carico, registrate in modo completo solo da fine luglio, la stima usa le consegne dal 27/07/2026.
2. **Ogni centro di costo è giudicato sul tratto che governa.**
   - **IN**: chi accetta esegue tutti gli esami, quindi risponde dell'attesa intera. La soglia dipende dagli esami richiesti. Per ogni esame si prende il tempo, dalla consegna alla fine dell'analisi, entro cui l'Istituto chiude il 90% dei casi. All'accettazione si applica il valore più alto fra i suoi esami.
   - **OUT**: chi accetta governa due tratti. Il primo va dalla consegna all'invio del campione al laboratorio che esegue: soglia di 5 giorni lavorativi. Il secondo va dal rientro del risultato al Rapporto di Prova: soglia di 2 giorni. Il resto, cioè trasferimento, sosta e analisi presso chi esegue, non dipende da chi accetta.
   - **Chi esegue per altri** risponde del tratto dalla presa in carico del campione alla fine dell'analisi, con una soglia per esame. Si vede scegliendo il ruolo "Esegue esami per altre strutture" (capitolo 5).

L'attesa intera delle accettazioni OUT è mostrata, ma senza livello. È un **esito di rete**: dipende da più laboratori e dal trasporto, e non la si attribuisce alla sola sede che ha accettato. La sua soglia segue la stessa regola delle IN: per ogni esame, il tempo dalla consegna alla fine dell'analisi entro cui l'Istituto chiude il 90% dei casi (per gli esami eseguiti altrove si usano i tempi di quando sono eseguiti altrove); all'accettazione si applica il valore più alto fra i suoi esami.

## I livelli

La quota di accettazioni (o di esami) chiuse entro la soglia si traduce in un livello. Poiché ogni soglia è il tempo entro cui l'Istituto completa il tratto nel 90% dei casi, il 90% è l'obiettivo: lavorare come la norma dell'Istituto. Il 95% è il livello sfidante.

| Livello | Quota entro soglia | Lettura |
|---|---|---|
| Oltre l'obiettivo | 95% o più | Meglio della norma dell'Istituto: è il livello sfidante |
| Obiettivo raggiunto | dal 90% al 95% | Lavora come la norma dell'Istituto: è l'obiettivo, quello che si chiede a tutti |
| Vicino all'obiettivo | dall'85% al 90% | Un po' sotto la norma: c'è da capire dove si perde tempo |
| Sotto l'obiettivo | meno dell'85% | Chiaramente sotto la norma dell'Istituto |
| Casi insufficienti | meno di 30 casi | La quota è mostrata, il livello no |

: Livelli della proposta di target

Poiché le soglie vengono dagli stessi dati che giudicano, l'Istituto nel suo insieme sta per costruzione intorno al 90%. Nel periodo le cifre sono: IN 90,9%, invio 92,2%, Rapporto di Prova dopo il rientro 93,6%. Il livello dice quindi se una sede fa come, meglio o peggio della media dei colleghi sugli stessi esami e sugli stessi tratti. Non dice se i tempi dell'Istituto siano adeguati in assoluto. Le quote si calcolano sulle sole accettazioni consolidate.

## Bergamo

| Tratto governato | Soglia | Casi | Entro soglia | Livello |
|---|---|---:|---:|---|
| IN: attesa intera | secondo gli esami (mediana 1 giorno) | 866 | 95,5% | Oltre l'obiettivo |
| OUT: consegna → invio | 5 giorni | 1.228 | 94,5% | Obiettivo raggiunto |
| OUT: rientro del risultato → Rapporto di Prova | 2 giorni | 1.183 | 98,1% | Oltre l'obiettivo |
| OUT: attesa intera (esito di rete, non attribuito) | secondo gli esami (mediana 7 giorni) | 1.239 | 88,8% | – |

: Proposta di target, Sede di Bergamo, periodo 27/07–13/10/2026

**IN.** La soglia mediana è di 1 giorno, perché quasi metà delle accettazioni IN di Bergamo (400 su 866) chiude con una ricerca di Trichinella sui suini. La soglia arriva a 5 giorni per le accettazioni con Salmonella o Listeria. Bergamo rispetta la soglia nel 95,5% dei casi. Restano fuori 39 accettazioni: 11 chiuse da Listeria, 9 da Salmonella, 6 da Trichinella. La Listeria è l'esame su cui la sede è meno regolare: rispetta la soglia nell'82% dei casi.

**OUT, i tratti di Bergamo.** Il campione parte entro cinque giorni nel 94,5% dei casi: obiettivo raggiunto, sopra l'Istituto (92,2%) ma appena sotto il 95% del livello sfidante. Restano fuori 68 accettazioni, quasi tutte partite fra il sesto e il nono giorno. Il rapporto esce entro due giorni dal rientro del risultato nel 98,1% dei casi: oltre l'obiettivo.

**OUT, l'esito di rete.** L'attesa intera rientra nella soglia nell'88,8% dei casi, quanto nell'Istituto (88,7%). Ne restano fuori 139 accettazioni, distribuite su più laboratori di destinazione. È la stessa lettura che la pagina Fasi farà nel dettaglio: Bergamo fa bene la sua parte, e il tempo in più si forma dopo la partenza del campione.

Fra le sedi lombarde Bergamo è l'unica oltre l'obiettivo sulle IN; nessuna è oltre l'obiettivo su tutti e tre i tratti governati. Nell'Istituto lo è solo Reggio Emilia. Su tutti i centri di costo, i livelli sono questi:

| Livello | IN | OUT: invio | OUT: rientro → RdP |
|---|---:|---:|---:|
| Oltre l'obiettivo | 3 | 9 | 7 |
| Obiettivo raggiunto | 14 | 7 | 8 |
| Vicino all'obiettivo | 5 | 2 | 1 |
| Sotto l'obiettivo | 4 | 3 | 5 |
| Casi insufficienti | 3 | 8 | 8 |

: Centri di costo per livello, periodo 27/07–13/10/2026 (29 centri, sportelli di reparto compresi)

## La tenuta nel tempo: la carta di controllo

Il livello riassume il periodo intero. Per vedere se la sede è stata regolare settimana per settimana si apre la pagina Andamento, che mostra una carta di controllo per ogni tratto governato.

![Pagina "Andamento", Sede di Bergamo: quota entro la soglia proposta per settimana di consegna, con i limiti di controllo.](img/05_andamento_carta.png)

Ogni punto è la quota della settimana entro la soglia. La linea tratteggiata è la quota della sede nel periodo, la fascia colorata il campo di oscillazione che ci si aspetta per effetto del caso: è più larga nelle settimane con pochi casi. Un punto fuori dalla fascia viene cerchiato. Significa che quella settimana si è discostata più di quanto spieghi il caso, ed è un'indicazione da approfondire, non un giudizio. Le linee punteggiate grigie ricordano l'obiettivo (90%) e il livello sfidante, oltre l'obiettivo (95%). L'ultima settimana, in grigio, non è ancora consolidata.

Per Bergamo nessuna settimana esce dai limiti su nessuno dei tre tratti. La quota IN oscilla fra il 91,5% e il 98,8%. L'invio parte dall'87,7% nella settimana del 27/07 e poi resta fra il 92% e il 98%, sempre dentro la fascia. I livelli della sede, oltre l'obiettivo sulle IN e sul Rapporto di Prova, obiettivo raggiunto sull'invio, sono quindi stabili e non dipendono da poche settimane buone o cattive. Con più casi, come in un dipartimento o nell'Istituto, la quota varia anche per la diversa composizione di laboratori ed esami. Per questo i limiti vengono allargati con una correzione statistica (carta p' di Laney), così da non segnalare come anomale le oscillazioni normali.

::: {.riquadro}
**Che cosa consegna questa pagina.** Sui tratti che governa, Bergamo raggiunge l'obiettivo o lo supera: è oltre l'obiettivo sulle IN e sulla chiusura dopo il rientro del risultato, ha l'obiettivo raggiunto sull'invio. L'attesa OUT intera è nella media della rete. Un target sull'attesa intera assegnato alla sola sede la giudicherebbe su tempi che non controlla. La proposta separa le due cose.
:::

# Fasi: dove si forma l'attesa

Il Quadro generale dice *quanto* si aspetta. La pagina Fasi dice *dove* si accumula il tempo, e per questo è la pagina con più contenuto gestionale. Il principio è uno solo: l'utente riceve il rapporto quando è concluso l'ultimo esame, quindi l'attesa di un'accettazione si legge lungo l'esame che finisce per ultimo.

## Il primo sguardo: quattro tratti

![Pagina "Fasi", riquadro "Dove si forma l'attesa". Ogni barra è l'attesa media, divisa nei tratti che la compongono.](img/08_fasi_generali.png)

Il grafico mostra *medie*, perché sono le sole grandezze che si sommano: i tratti, messi in fila, danno l'attesa media. La tabella sotto aggiunge mediana e 90° percentile di ogni tratto.

Per le IN la barra è corta, 1,4 giorni lavorativi in media, e si divide così: 0,1 fra consegna e registrazione, 0,5 prima dell'inizio dell'analisi, 0,8 di analisi, quasi nulla dopo. Più della metà dell'attesa è analisi: è il tempo dell'esame, non dell'organizzazione.

Per le OUT la barra è di 6,7 giorni, e il colore che domina è quello del tratto "prima dell'analisi": 4,5 giorni, i due terzi dell'attesa. L'analisi vera e propria pesa 1,3 giorni, quanto nelle IN o poco più. Il tratto finale, dalla fine dell'analisi al rapporto, vale 0,9 giorni contro lo zero delle IN.

Qui sta il messaggio centrale da consegnare alla Direzione: **negli esami inviati ad altri laboratori non è l'analisi a essere lenta; è il tempo che passa prima che l'analisi cominci.** Il resto della pagina serve ad aprire quel tratto.

## Dalla consegna alla registrazione

![Riquadro "Dalla consegna alla registrazione".](img/09_fasi_consegna.png)

Questo riquadro misura il primo passaggio, quello che ha motivato la scelta di contare dalla consegna. A Bergamo riguarda poco: 101 accettazioni su 2.105, il 4,8%, sono state registrate in un giorno successivo a quello della consegna, e il tratto vale in media 0,08 giorni lavorativi. Nell'intero Istituto la quota è il 18,1%, con sedi che superano il 35%.

Per Bergamo, quindi, misurare dalla consegna o dall'accettazione cambia poco. Il riquadro va comunque mostrato, perché è il punto in cui la Direzione vede che la misura parte dal momento che conta per l'utente e che, in altre sedi, quel passaggio ha un peso diverso.

## Le accettazioni IN: la catena completa

![Riquadro "Accettazioni IN: dalla consegna al Rapporto di Prova".](img/10_fasi_in.png)

Per le IN il tratto "prima dell'analisi" si apre in due: dall'accettazione alla *programmazione* dell'esame, e dalla programmazione all'inizio dell'analisi. La nota in testa dichiara su quante accettazioni la catena è leggibile: 818 su 866, il 94,5%; nelle altre la data di programmazione manca o risulta successiva all'inizio dell'analisi.

La catena di Bergamo, in giorni lavorativi medi: consegna → accettazione 0,10; accettazione → programmazione 0,09; programmazione → inizio analisi 0,38; analisi 0,70; fine analisi → rapporto 0,04. In tutto 1,31 giorni. La programmazione avviene di fatto alla registrazione, e fra la fine dell'analisi e il rapporto non passa tempo. L'unico tratto di attesa che non sia lavoro analitico è quello fra programmazione e inizio analisi, meno di mezza giornata; nell'Istituto lo stesso tratto vale 1,3 giorni.

## Le accettazioni OUT: chi chiude l'accettazione

![Riquadro "Accettazioni OUT: chi chiude l'accettazione".](img/10b_fasi_out_chiusura.png)

Prima di seguire il percorso del campione OUT conviene verificare una premessa: che l'attesa di un'accettazione OUT dipenda davvero dall'esame inviato fuori. Un'accettazione è OUT appena un esame è eseguito altrove, ma può accadere che l'esame inviato finisca presto e che a chiudere l'accettazione sia un esame eseguito in sede. Il riquadro divide le accettazioni OUT in tre gruppi, secondo l'esame che finisce per ultimo: un esame eseguito da un'altra struttura; un esame interno svolto *in parallelo* a quello esterno, che dipende quindi dalla sede; un esame interno iniziato *dopo* la fine di quello esterno, come un antibiogramma che segue un'identificazione fatta altrove.

Per Bergamo la premessa regge del tutto. Su 1.239 accettazioni OUT, in 1.233 (99,5%) l'ultimo esame a finire è quello inviato; nelle altre 6 è un esame interno in parallelo; nessuna appartiene al terzo gruppo. L'attesa OUT di Bergamo è quindi, a tutti gli effetti, l'attesa degli esami inviati, e la scomposizione che segue la descrive per intero.

Nell'Istituto il quadro è meno netto: l'esame esterno chiude il 92,5% delle accettazioni OUT, l'interno in parallelo il 2,9%, l'interno iniziato dopo l'esterno il 4,6%, con mediana 6 giorni e 90° percentile 34. Il riquadro va quindi mostrato soprattutto quando si passa ad altre sedi: lì una parte dell'attesa OUT può dipendere da esami che la sede esegue in proprio. La classificazione IN e OUT non cambia: il riquadro aggiunge un'informazione, non sposta accettazioni da un gruppo all'altro.

## Le accettazioni OUT: il percorso del campione

![Riquadro "Accettazioni OUT: percorso del campione", con il dettaglio per laboratorio che esegue.](img/11_fasi_out.png)

È il riquadro più ricco. Segue il campione dalla sede che lo accetta al laboratorio che esegue l'esame, in sette tratti, e a ciascuno associa chi lo governa. La nota dichiara il perimetro: delle 1.218 accettazioni OUT in cui l'esame che chiude per ultimo è eseguito altrove, 1.148 hanno invio e presa in carico registrati in sequenza coerente; in 22 la programmazione risulta successiva all'invio, cioè fatta dal laboratorio che riceve; quelle descritte, con tutti i tratti calcolabili, sono 1.085.

| Tratto | Chi lo governa | Giorni medi | Quota dell'attesa | Mediana | 90° percentile |
|---|---|---:|---:|---:|---:|
| Consegna → accettazione | Bergamo | 0,08 | 1,3% | 0 | 0 |
| Accettazione → programmazione | Bergamo | 0,19 | 3,0% | 0 | 0 |
| Programmazione → invio | Bergamo | 1,49 | 23,8% | 1 | 3 |
| Invio → presa in carico | trasferimento | 1,44 | 23,0% | 1 | 4 |
| Presa in carico → inizio analisi | chi esegue | 1,29 | 20,6% | 1 | 4 |
| Analisi | chi esegue | 0,91 | 14,5% | 0 | 2 |
| Fine analisi → Rapporto di Prova | chi esegue e Bergamo | 0,87 | 13,8% | 1 | 1 |
| **Attesa** | | **6,27** | **100%** | 5 | 11 |

: Il percorso delle accettazioni OUT di Bergamo (1.085 accettazioni)

La lettura va fatta per responsabilità. Bergamo governa i primi tre tratti: 1,8 giorni, il 28% dell'attesa, quasi tutti nel tratto fra programmazione e invio, cioè il tempo in cui il campione, già registrato e programmato, aspetta di partire. Il trasferimento vale 1,44 giorni, il 23%. Il laboratorio che esegue governa la sosta prima dell'analisi e l'analisi: 2,2 giorni, il 35%. La chiusura vale il restante 14%.

In altre parole: **su un'attesa OUT di poco più di sei giorni, la sede che ha accettato il campione ne controlla meno di due.** Tre giorni e mezzo dipendono dal trasporto e dal laboratorio di destinazione. È la ragione per cui un obiettivo sull'attesa OUT assegnato alla sola sede che accetta le chiederebbe di rispondere di tempi che non governa.

### Il dettaglio per laboratorio che esegue

Sotto la tabella, il selettore "Dettaglio per" permette di ripetere la scomposizione per centro di costo che accetta o per centro di costo che esegue. Con una sola sede filtrata è la seconda scelta a essere utile, perché mostra che l'attesa OUT di Bergamo non è una: dipende dalla destinazione.

| Laboratorio che esegue | Accettazioni | Attesa media | Fino all'invio | Trasferimento | Sosta prima dell'analisi | Analisi | Chiusura |
|---|---:|---:|---:|---:|---:|---:|---:|
| Laboratori Reparto Virologia | 398 | 7,3 | 2,2 | 1,7 | 2,1 | 0,5 | 0,8 |
| Sede Territoriale di Brescia | 253 | 4,7 | 1,2 | 1,0 | 0,8 | 1,1 | 0,5 |
| Sede Territoriale di Binago | 158 | 2,8 | 1,7 | 0,0 | 0,2 | 0,0 | 0,9 |
| Laboratori Reparto Controllo Alimenti | 94 | 5,6 | 1,3 | 0,1 | 0,9 | 2,0 | 1,4 |
| Sede Territoriale di Reggio Emilia | 59 | 11,2 | 1,2 | 8,1 | 0,0 | 1,1 | 0,8 |

: Attesa OUT di Bergamo per laboratorio che esegue l'esame che chiude per ultimo (giorni lavorativi medi; "fino all'invio" somma i primi tre tratti)

Tre righe meritano un commento a voce.

*Virologia* è la destinazione principale e ha l'attesa media più alta fra quelle con molti casi, 7,3 giorni. Il tempo è distribuito: due giorni prima dell'invio, quasi due di trasferimento, due di sosta presso il reparto prima che l'analisi cominci. L'analisi in sé dura mezza giornata.

*Binago* è il caso opposto: 2,8 giorni, trasferimento nullo, analisi in giornata. Quasi tutta l'attesa è il tempo prima dell'invio.

*Reggio Emilia* è il caso che la pagina fa emergere da sola: 59 accettazioni con attesa media di 11,2 giorni, di cui 8,1 fra l'invio e la presa in carico. Sosta e analisi sono rapide; il tempo è tutto nel passaggio fra le due sedi.

## Gli esami che chiudono per ultimi

L'ultimo riquadro della pagina dà un nome agli esami. Elenca, per IN o per OUT, quali esami determinano più spesso la chiusura dell'accettazione, chi li esegue e con quali tempi.

![Riquadro "Esami che chiudono per ultimi l'accettazione", accettazioni OUT.](img/12_fasi_esami_out.png)

Per le OUT i primi sei esami coprono metà delle accettazioni:

- anticorpi BHV1/Rinotracheite Infettiva Bovina, eseguito a Brescia: 164 accettazioni, mediana 4, 90° percentile 5;
- anticorpi Anemia infettiva equina, eseguito a Binago: 152, mediana 3, 90° percentile 4;
- Usutu virus, eseguito in Virologia: 104, mediana 7, 90° percentile 8;
- *Escherichia coli* produttori di shiga tossina, eseguito dal Controllo Alimenti: 68, mediana 4;
- anticorpi Brucella, eseguito a Brescia: 63, mediana 4;
- *Anaplasma phagocytophilum*, eseguito a Reggio Emilia: 58, mediana 11, 90° percentile 16.

Passando a "IN" si vede perché la sede è così rapida sugli esami propri: la ricerca di Trichinella, nelle sue varianti, è l'esame che chiude il 64% delle accettazioni IN, con mediana 0. Salmonella (mediana 3) e Listeria (mediana 4) spiegano la parte della distribuzione fra 3 e 5 giorni: sono esami con tempi tecnici di coltura.

![Stesso riquadro, accettazioni IN.](img/13_fasi_esami_in.png)

Incrociando questo elenco con la coda vista nel Quadro generale si ottiene una risposta precisa. Delle 178 accettazioni OUT oltre i dieci giorni, 32 chiudono con Anaplasma a Reggio Emilia, 18 con anticorpi Pestivirus in Virologia, 17 con un sequenziamento genomico. Una parte della coda ha quindi un nome, una destinazione e un tratto.

::: {.riquadro}
**Che cosa consegna questa pagina.** Tre informazioni operative.

1. Sugli esami propri la sede non ha attese organizzative da recuperare: l'attesa è l'analisi.
2. Sugli esami inviati, il tratto che la sede governa è quello fra programmazione e invio: un giorno e mezzo in media, da leggere insieme al calendario dei trasporti.
3. L'attesa OUT dipende dalla coppia sede–destinazione più che dalla sede. Il caso di Reggio Emilia (otto giorni fra invio e presa in carico) è un punto da chiarire con le due sedi: può essere un tempo reale di trasporto, una spedizione a cadenza fissa, oppure una presa in carico registrata in ritardo rispetto all'arrivo.
:::

# Il ruolo "Esegue esami per altre strutture"

Fin qui Bergamo è stata guardata come sede che *accetta* i campioni. Ma un laboratorio fa anche altro: esegue esami su campioni accettati da altre sedi. Per vederlo basta cambiare, nella barra a sinistra, la voce "Ruolo" in "Esegue esami per altre strutture". Il centro di costo resta Bergamo; cambiano l'unità e il tratto misurato. L'unità diventa l'esame ricevuto, e il tratto va dalla presa in carico del campione alla fine dell'analisi: è il tratto che chi esegue governa.

![Pagina "Quadro generale", ruolo "Esegue esami per altre strutture", Sede di Bergamo.](img/14_esegue_sintesi.png)

Nel periodo Bergamo ha eseguito 290 esami su campioni accettati da altre sedi, quasi tutti da Binago (248). Per 231 è registrata la presa in carico. Su questi il tratto ha mediana 1 giorno lavorativo e 90° percentile 9.

Anche qui c'è la proposta di target. Per ogni esame la soglia è il tempo, dalla presa in carico alla fine dell'analisi, entro cui l'Istituto chiude il 90% dei casi. Gli esami con meno di 30 casi dal 27/07/2026 restano senza soglia: per Bergamo sono il 20%, nell'Istituto il 7,8%. Sui 211 esami con soglia, Bergamo è nei tempi nel 97,6% dei casi: oltre l'obiettivo. L'Istituto è al 94,5%. Il trasferimento, cioè il tempo fra l'invio e la presa in carico, ha un riferimento di Istituto di 2 giorni. È mostrato solo per informazione e non è attribuito a nessuna delle due sedi.

## Le fasi degli esami ricevuti

Con questo ruolo la pagina Fasi cambia contenuto e mostra il percorso dell'esame ricevuto: trasferimento, sosta prima dell'analisi, analisi.

![Pagina "Fasi", ruolo "Esegue esami per altre strutture": i tratti del percorso degli esami ricevuti da Bergamo.](img/15_esegue_fasi.png)

Per Bergamo il trasferimento in arrivo è immediato (mediana 0), perché i campioni arrivano in gran parte da Binago. Seguono due tabelle: il dettaglio per centro di costo che invia e gli esami più frequenti.

![Riquadro "Dettaglio per centro di costo che invia".](img/16_esegue_invianti.png)

![Riquadro "Esami più frequenti".](img/17_esegue_esami.png)

## Quanto pesa ciascun ruolo

Per Bergamo questo ruolo è marginale: gli esami eseguiti per altri sono il 13,4% di quelli eseguiti nel periodo. La pagina Metodo ha una tabella, "Quanto pesa ciascun ruolo, per centro di costo", che mostra per quali laboratori sia invece il ruolo principale. La Diagnostica molecolare, la Biochimica clinica e la Virologia eseguono fra l'83% e il 91% dei loro esami su campioni accettati da altri. Per loro il cliente diretto è la sede che invia, e il ruolo da guardare è "Esegue esami per altre strutture".

![Pagina "Metodo", tabella "Quanto pesa ciascun ruolo, per centro di costo".](img/18_metodo_ruoli.png)

::: {.riquadro}
**Che cosa consegna questa pagina.** La distinzione fra *ciò che l'utente aspetta* e *ciò di cui il centro di costo risponde*. Bergamo risponde per intero delle 866 accettazioni IN, dei due tratti governati delle 1.239 OUT e del tratto fra presa in carico e fine analisi dei 290 esami ricevuti. Sono misure diverse: la sede è oltre l'obiettivo su tutte, tranne l'invio, dove ha l'obiettivo raggiunto. L'attesa OUT intera non è un risultato della sede: è un risultato della rete.
:::

# In sintesi: che cosa dire alla Direzione

Il caso di Bergamo è utile proprio perché non è omogeneo. In tre pagine l'applicativo lo rende leggibile e propone come valutarlo.

1. **Quadro generale.** L'utente di Bergamo vive due esperienze. Quando l'esame è eseguito in sede, la risposta arriva in giornata nella metà dei casi. Quando l'esame è inviato, l'attesa mediana è di una settimana di calendario. Le accettazioni inviate sono il 58,9%, contro il 39,8% dell'Istituto.
2. **Proposta di target.** Ogni centro di costo è giudicato sul tratto che governa, con soglie prese dai tempi dell'Istituto. Bergamo è oltre l'obiettivo sulle IN (95,5%) e sul Rapporto di Prova dopo il rientro (98,1%) e ha l'obiettivo raggiunto sull'invio (94,5%, sopra l'Istituto). L'attesa OUT intera (88,8%) è un esito di rete, nella media dell'Istituto.
3. **Fasi.** Nelle OUT i due terzi dell'attesa si formano prima dell'inizio dell'analisi. La sede governa 1,8 giorni su 6,3; il resto è trasferimento, sosta presso chi esegue, analisi e chiusura. Il percorso verso Reggio Emilia ha otto giorni fra invio e presa in carico.
4. **Esami eseguiti per altri.** Ruolo marginale per Bergamo (290 esami), anch'esso oltre l'obiettivo (97,6%).

L'informazione gestionale che ne deriva non è un giudizio sulla sede ma un'indicazione su *dove intervenire*. Non sul lavoro di Bergamo, bensì sui collegamenti fra Bergamo e i laboratori di destinazione, in particolare su trasporto e presa in carico.

::: {.domande}
## Domande che il caso apre {.unnumbered .unlisted}

- Per la Direzione: la regola "ognuno risponde del tratto che governa" è quella da adottare? E i livelli 90% (obiettivo) e 95% (livello sfidante) sono quelli giusti?
- Per la Direzione: l'attesa OUT intera resta un indicatore di rete, senza un responsabile, oppure va assegnata a qualcuno, ad esempio a chi coordina i trasporti?
- Per Bergamo e Reggio Emilia: gli otto giorni fra invio e presa in carico sono tempo di trasporto, una spedizione a cadenza fissa o una registrazione tardiva della presa in carico?
- Per la sede: le accettazioni con Listeria rispettano la soglia nell'82% dei casi. È un tempo tecnico di conferma o un'attesa organizzativa?
- Per la Virologia: i due giorni di sosta fra presa in carico e inizio analisi sono legati a sedute analitiche a giorni fissi?
:::

::: {.limiti}
## Che cosa questi dati non consentono di dire {.unnumbered .unlisted}

- **La proposta non è decisa.** Soglie e livelli sono un'ipotesi tecnica del Controllo di gestione; la Direzione può cambiarli.
- **Soglie stimate sugli stessi dati.** La soglia è il 90° percentile dell'Istituto nel 2026 (dal 27/07 per i tratti con le date di invio e presa in carico). Dice se una sede fa come la media dei colleghi, non se i tempi siano adeguati per l'utente. Per un esame eseguito da un solo laboratorio la soglia è, di fatto, quella del laboratorio stesso.
- **Esami senza soglia.** Gli esami con meno di 30 casi dal 27/07/2026 non hanno soglia e non entrano nella quota (per Bergamo, ruolo "esegue", il 20% degli esami).
- **Periodo breve.** Undici settimane, con agosto: i livelli sono indicativi.
- **Le date le registra chi lavora.** La presa in carico è registrata dal laboratorio che riceve: un ritardo di registrazione appare come trasferimento. Il caso di Reggio Emilia va verificato prima di essere citato come tempo di trasporto.
- **Medie e mediane.** Le scomposizioni per tratti usano le medie, che risentono dei casi lunghi. Il caso tipico è descritto dalle mediane, che però non si sommano.
- **Tratto finale non divisibile.** Fra la fine dell'analisi e il rapporto ci sono la validazione di chi esegue e la firma di chi accetta: la data di validazione non è nei dati.
- **Perimetro.** Sono esclusi l'attività registrata nel nuovo sistema SIGLA, il latte di routine e le prestazioni senza campione.
- **Esame che chiude per ultimo.** Le fasi descrivono l'esame che ha determinato la chiusura, non tutti gli esami dell'accettazione.
:::

# Traccia per la dimostrazione a schermo

Una sequenza di circa dieci minuti, da seguire con l'applicativo aperto.

1. **Apertura.** Leggere la riga di stato in alto: attesa dalla consegna, consegne dal 27/07/2026, dati consolidati fino al 13/10/2026, target come proposta tecnica non decisa. Mostrare i riquadri dell'Istituto: IN mediana 3, OUT mediana 5, IN entro soglia 90,9% (obiettivo raggiunto).
2. **Confronto fra le sedi.** Scegliere il Dipartimento Area Territoriale Lombardia: la tabella mostra le nove sedi con i livelli. Bergamo è l'unica oltre l'obiettivo sulle IN.
3. **Filtro.** Scegliere "Sede Territoriale di Bergamo (6110)" nel centro di costo. Far notare che le OUT sono più delle IN e che i loro tempi sono diversi (IN mediana 0, OUT mediana 5).
4. **Proposta di target.** Leggere il riquadro IN (95,5%, oltre l'obiettivo) e quello OUT: invio con l'obiettivo raggiunto (94,5%), Rapporto di Prova dopo il rientro oltre l'obiettivo (98,1%), l'attesa intera all'88,8% come esito di rete.
5. **Tenuta nel tempo.** Aprire la pagina Andamento: tre carte di controllo, nessuna settimana di Bergamo fuori dai limiti. Tornare al Quadro generale.
6. **Distribuzione.** Indicare la barra dello zero nelle IN e la coda a destra nelle OUT.
7. **Fasi.** Mostrare le due barre: quella OUT è dominata dal tratto prima dell'analisi. Nel riquadro "chi chiude l'accettazione" far notare che a Bergamo il 99,5% delle OUT è chiuso dall'esame inviato. Scendere al percorso OUT, leggere i sette tratti, poi scegliere "centro di costo che esegue" e indicare la riga di Reggio Emilia.
8. **Esami.** Nell'ultimo riquadro passare da OUT a IN: Trichinella in giornata.
9. **Ruolo.** Cambiare il ruolo in "Esegue esami per altre strutture": 290 esami, 97,6% entro la soglia dell'esame.
10. **Chiusura.** Tornare al ruolo "Accetta i campioni" e togliere il filtro: la stessa lettura si ripete per ogni centro di costo e dipartimento.
