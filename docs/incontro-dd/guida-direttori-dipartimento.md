---
titolo: "Tempi di attesa dell'utenza: il monitoraggio e i numeri dei dipartimenti"
sottotitolo: "Guida per l'incontro con i Direttori di Dipartimento — campioni consegnati dal 27/07 al 13/10/2026"
destinatari: "Direttori di Dipartimento"
dicitura: "Documento di lavoro del Controllo di gestione"
dati_al: "27/11/2026"
piede: "IZSLER - Controllo di gestione - TAUT, guida per i Direttori di Dipartimento"
indice: true
numera_sezioni: true
capitoli_a_pagina_nuova: false
---

<style>table { break-inside: avoid; page-break-inside: avoid; } nav.indice { column-count: 2; column-gap: 8mm; } nav.indice li { break-inside: avoid; }</style>

Questo documento accompagna l'incontro con i Direttori di Dipartimento sul monitoraggio del tempo di attesa dell'utenza. Riassume che cosa misura l'applicativo, come è costruita la proposta di target vista dalla Direzione generale il 30/11/2026, come si legge l'applicativo per il proprio dipartimento e quali sono i numeri di ciascuno dei cinque dipartimenti. Si chiude con i limiti dei dati e con le richieste ai Dipartimenti.

I numeri sono quelli dell'applicativo: campioni consegnati dal 27/07 al 13/10/2026, accettazioni consolidate, dati al 27/11/2026. La proposta di target è una proposta tecnica del Controllo di gestione costruita sui dati del 2026: non è stata decisa dalla Direzione.

# Il progetto in questa fase

Il monitoraggio è stato ricostruito nel novembre 2026, con nuove regole di misura e un nuovo applicativo. Il 30/11/2026 la Direzione generale ha visto l'applicativo e la proposta di target, con la Sede di Bergamo come esempio guidato. L'applicativo è stato confermato con due modifiche: è stato tolto un riquadro della pagina Fasi ed è stata aggiunta la pagina "Data prevista" (capitolo 12). Dal 04/12/2026 un clic su una riga delle tabelle apre l'elenco delle singole accettazioni, con la data di ogni tratto (capitolo 5).

L'applicativo è in prova sul server di test dell'Istituto e si aggiorna ogni mattina. Resterà in prova per un periodo di rodaggio: la pubblicazione nella versione definitiva avverrà dopo la valutazione dei Direttori di Dipartimento.

In questa fase ai Dipartimenti si chiede di leggere i propri numeri e di contribuire a correggere la proposta prima che la Direzione decida i target (capitolo 13).

# Che cosa si misura

Il **tempo di attesa dell'utenza** è il numero di giorni lavorativi fra la consegna del campione all'Istituto e il primo Rapporto di Prova. Sabati, domeniche e festività nazionali non si contano; attesa 0 significa rapporto emesso il giorno stesso della consegna. Dove la data di consegna non è registrata, l'attesa parte dalla data di accettazione.

L'unità è l'**accettazione**: l'utente riceve il rapporto quando tutti gli esami richiesti sono chiusi. Le accettazioni sono di due tipi, che l'applicativo non somma mai:

- **IN**: tutti gli esami sono eseguiti dalla struttura che ha ricevuto il campione;
- **OUT**: almeno un esame è eseguito da un'altra struttura dell'Istituto.

Il **perimetro** comprende i campioni consegnati dal 27/07/2026, da quando tutte le date del percorso (consegna, programmazione, invio, presa in carico, primo Rapporto) sono registrate. Restano esclusi per ora le accettazioni registrate in SIGLA, il latte di routine e le prestazioni senza campione. Nel periodo l'Istituto conta 44.502 accettazioni consolidate, il 39,8% OUT; le IN hanno mediana 3 giorni e 90° percentile 7, le OUT mediana 5 e 90° percentile 11.

::: {.riquadro}
**Accettazioni consolidate.** Un'accettazione entra nei dati solo quando il Rapporto è emesso. Le consegne più recenti sono quindi incomplete: mancano proprio quelle con l'attesa più lunga. Le quote si calcolano solo sulle consegne di almeno 45 giorni prima della data dei dati; per i dati al 27/11/2026 il limite è il 13/10/2026.
:::

# La proposta di target

## Il principio: ognuno risponde del tratto che governa

La proposta non chiede a ogni struttura lo stesso numero di giorni: gli esami hanno tempi tecnici diversi e non tutta l'attesa dipende da chi accetta il campione.

1. **Una soglia per ogni tratto, presa dall'Istituto.** La soglia è il tempo entro cui l'Istituto, nel 2026, compie quel tratto nel 90% dei casi, a giorni interi e senza margini.
2. **Ogni centro di costo è giudicato sul tratto che governa.**
   - **IN**: chi accetta esegue tutto e risponde dell'attesa intera. La soglia dipende dagli esami richiesti: all'accettazione si applica il valore più alto fra i suoi esami, da 1 a oltre 15 giorni.
   - **OUT**: chi accetta governa la partenza del campione (dalla consegna all'invio, soglia 5 giorni) e la chiusura (dal rientro del risultato al Rapporto, soglia 2 giorni). Trasferimento, sosta e analisi presso chi esegue non dipendono da chi accetta.
   - **Chi esegue per altri** risponde del tratto dalla presa in carico alla fine dell'analisi, con una soglia per esame.

L'attesa intera delle OUT è mostrata come **esito di rete**, senza livello: dipende da più strutture e dal trasporto.

## I livelli

| Livello | Quota entro soglia | Lettura |
|---|---|---|
| Oltre l'obiettivo | 95% o più | Meglio della norma dell'Istituto: è il livello sfidante |
| Obiettivo raggiunto | dal 90% al 95% | Lavora come la norma dell'Istituto |
| Vicino all'obiettivo | dall'85% al 90% | Un po' sotto la norma: va capito dove si perde tempo |
| Sotto l'obiettivo | meno dell'85% | Sotto la norma dell'Istituto |
| Casi insufficienti | meno di 30 casi | La quota si mostra, il livello no |

: Livelli della proposta di target

Poiché le soglie vengono dagli stessi dati che giudicano, l'Istituto sta per costruzione intorno al 90%: IN 90,9%, invio 92,2%, Rapporto dopo il rientro 93,6%, esami eseguiti per altri 94,5%. Il livello dice se una struttura lavora come la media dei colleghi sugli stessi esami e sugli stessi tratti; non dice se i tempi dell'Istituto siano adeguati in assoluto.

# Due ruoli e gli sportelli di reparto

Un centro di costo può avere due ruoli, ciascuno con il proprio indicatore. Nell'applicativo si sceglie con il filtro **Ruolo**.

- **Accetta**: accettazioni registrate dal centro di costo. Indicatori: attesa intera delle IN, invio e chiusura delle OUT.
- **Esegue esami per altre strutture**: esami ricevuti da altre strutture. Indicatore: presa in carico → fine analisi, con soglia per esame. Il tempo fra la fine dell'analisi e il Rapporto non si attribuisce a chi esegue, perché la sua data di validazione non è registrata.

Gli **sportelli di reparto** (codici 41CC…47CC e 550C) registrano dal 2026 le accettazioni dei reparti di sede e non eseguono esami. Le loro accettazioni non si dividono fra i laboratori: dentro il reparto la data di invio non è mai registrata e la presa in carico solo in parte, quindi il tempo di ciascun laboratorio sarebbe impreciso. Scegliendo un laboratorio del reparto con ruolo "Accetta", l'applicativo mostra le accettazioni del suo sportello, intere; la pagina Fasi mostra quale laboratorio le chiude. Gli esami che un laboratorio esegue per il proprio sportello sono interni e non compaiono nel ruolo "Esegue".

# Come leggere l'applicativo per il proprio dipartimento

Nella barra laterale si sceglie il **Dipartimento**, poi eventualmente un **Centro di costo**, e il **Ruolo**. Il periodo proposto all'apertura è il perimetro intero.

1. **Quadro generale.** Due righe di riquadri, IN e OUT, con numero di accettazioni, mediana, 90° percentile e, con bordo tratteggiato, la quota entro la soglia proposta con il livello. Sotto, la distribuzione dei giorni di attesa e la tabella per centro di costo, struttura complessa o dipartimento.
2. **Andamento.** La quota entro soglia settimana per settimana, come carta di controllo: un punto fuori dalla fascia segnala una settimana da approfondire, non un giudizio. Le ultime settimane, non consolidate, sono in grigio.
3. **Fasi.** Dove si forma l'attesa: prima dell'analisi, analisi, dopo l'analisi. Per le OUT, il percorso del campione (fino all'invio, trasferimento, sosta e analisi presso chi esegue, chiusura) e il dettaglio per laboratorio di destinazione; per gli sportelli, quale laboratorio chiude le accettazioni.
4. **Data prevista.** La simulazione della data di consegna del Rapporto (capitolo 12).
5. **Metodo.** Regole di misura, perimetro, esclusioni e peso dei due ruoli per ciascun laboratorio.

::: {.riquadro}
**Dall'indicatore alla singola accettazione.** Nelle tabelle per livello organizzativo, per laboratorio e per esame, un clic su una riga apre l'elenco delle accettazioni di quel gruppo (o degli esami, con il ruolo "Esegue"), dalla più lunga. Un clic sulla colonna IN o OUT apre solo le accettazioni di quel tipo.

- Per ogni accettazione si leggono le **date di ogni tratto**: consegna, accettazione, programmazione, inizio e fine analisi, Rapporto di Prova; per le OUT anche l'invio, la presa in carico, l'ultimo invio e il rientro dell'ultimo esame esterno. Ogni data è seguita dai giorni lavorativi del tratto che vi termina. Le date intermedie sono quelle dell'esame che chiude per ultimo.
- La finestra occupa tutto lo schermo; il numero di accettazione e i titoli restano fermi mentre si scorre. I pulsanti "Solo date" e "Solo giorni" riducono le colonne.
- Accanto a ogni accettazione c'è l'esito rispetto alla soglia proposta; i filtri in testa alle colonne restringono l'elenco.
- "Scarica per Excel" salva l'elenco intero, con tutte le colonne.

È lo strumento per rispondere ai punti segnalati (capitolo 13): dall'indicatore si arriva ai campioni che lo determinano.
:::

# I cinque dipartimenti a confronto

Nella tabella le accettazioni sono attribuite al dipartimento della struttura che accetta, gli esami eseguiti per altri al dipartimento di chi esegue. Accanto alla quota è indicato il livello.

::: {.fs75}
| Dipartimento | Accettazioni | % OUT | IN | Invio | Rapporto | Esami per altri | Eseguiti in soglia |
|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|
| Area Territoriale Lombardia | 19.915 | 47,2% | 91,4% obiettivo | 89,8% vicino | 92,4% obiettivo | 8.110 | 95,6% oltre |
| Area Territoriale Emilia Romagna | 15.865 | 49,8% | 92,8% obiettivo | 95,7% oltre | 95,4% oltre | 12.312 | 94,3% obiettivo |
| Sicurezza Alimentare e Ambiente | 6.658 | 5,0% | 87,9% vicino | 83,9% sotto | 84,2% sotto | 2.779 | 93,8% obiettivo |
| Salute, Benessere Animale, Ambiente | 1.975 | 3,1% | 90,7% obiettivo | 41,2% sotto | 77,2% sotto | 17.531 | 94,2% obiettivo |
| Ricerca e Innovazione | 89 | 14,6% | 78,6% sotto | pochi casi | pochi casi | 708 | 93,5% obiettivo |
| **Istituto** | 44.502 | 39,8% | 90,9% obiettivo | 92,2% obiettivo | 93,6% obiettivo | 41.440 | 94,5% obiettivo |

: Quote entro la soglia proposta e livello, per dipartimento
:::

I dipartimenti hanno ruoli diversi: le due aree territoriali accettano quasi la metà dei campioni come OUT, i reparti di sede accettano poche OUT e lavorano soprattutto per gli altri. Il confronto utile è fra strutture con lo stesso ruolo, più che fra dipartimenti. Sull'invio e sul Rapporto dopo il rientro, i dipartimenti con poche OUT hanno quote calcolate su poche decine di casi.

# Dipartimento Area Territoriale Lombardia

::: {.fs75}
| Chi accetta | Accettazioni | % OUT | IN mediana / p90 | IN | Invio | Rapporto | OUT intera (rete) |
|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|
| Brescia | 5.182 | 47% | 2 / 4 | 93,6% obiettivo | 93,4% obiettivo | 93,4% obiettivo | 93,5% |
| Lodi | 3.008 | 36% | 2 / 5 | 92,3% obiettivo | 93,6% obiettivo | 88,0% vicino | 83,7% |
| Mantova | 2.972 | 41% | 2 / 5 | 86,0% vicino | 93,3% obiettivo | 92,1% obiettivo | 73,6% |
| Bergamo | 2.105 | 59% | 0 / 4 | 95,5% oltre | 94,5% obiettivo | 98,1% oltre | 88,8% |
| Sondrio | 1.716 | 56% | 1 / 4 | 91,0% obiettivo | 59,9% sotto | 82,9% sotto | 85,3% |
| Cremona | 1.569 | 44% | 3 / 5 | 89,5% vicino | 93,8% obiettivo | 91,8% obiettivo | 83,8% |
| Milano | 1.257 | 60% | 3 / 7 | 88,3% vicino | 86,1% vicino | 96,1% oltre | 86,0% |
| Binago | 1.151 | 49% | 1 / 3 | 93,3% obiettivo | 96,3% oltre | 92,5% obiettivo | 89,2% |
| Pavia | 955 | 46% | 1 / 4 | 92,8% obiettivo | 96,1% oltre | 97,3% oltre | 85,2% |
| **Dipartimento** | 19.915 | 47% | 2 / 5 | 91,4% obiettivo | 89,8% vicino | 92,4% obiettivo | 86,4% |

: Area Territoriale Lombardia: centri di costo che accettano (mediana e p90 in giorni lavorativi)
:::

::: {.fs75}
| Laboratorio | Esami | Strutture servite | Mediana / p90 | Esami con soglia | In soglia |
|------------------------------|------:|-------:|-------:|-------:|-----------:|
| Pavia | 2.226 | 16 | 1 / 4 | 2.028 | 96,4% oltre |
| Cremona | 2.219 | 12 | 2 / 4 | 2.188 | 95,3% oltre |
| Brescia | 1.761 | 17 | 1 / 4 | 1.529 | 92,7% obiettivo |
| Mantova | 590 | 13 | 1 / 3 | 534 | 96,4% oltre |
| Lodi | 435 | 8 | 0 / 2 | 407 | 99,3% oltre |
| Binago | 409 | 10 | 0 / 1 | 388 | 99,5% oltre |
| Bergamo | 290 | 7 | 1 / 9 | 211 | 97,6% oltre |
| Milano | 180 | 13 | 6 / 13 | 158 | 93,0% obiettivo |

: Area Territoriale Lombardia: esami eseguiti per altre strutture, presa in carico → fine analisi
:::

- Sulle IN il dipartimento è al 91,4%; Mantova (86,0%), Milano (88,3%) e Cremona (89,5%) sono vicine all'obiettivo, Bergamo è oltre (95,5%).
- Sull'invio la quota del dipartimento (89,8%) è vicina all'obiettivo per effetto di Sondrio, che invia entro 5 giorni il 59,9% dei campioni OUT e chiude il Rapporto entro 2 giorni dal rientro nell'82,9% dei casi. Le OUT di Sondrio hanno 90° percentile di 36 giorni. Sondrio ha anche 138 OUT chiuse da un esame interno iniziato dopo il rientro di quello esterno, con mediana 34 giorni (dato del 24/11/2026, non approfondito).
- Bergamo è l'esempio guidato presentato alla Direzione generale (guida di lettura del centro 6110).

# Dipartimento Area Territoriale Emilia Romagna

::: {.fs75}
| Chi accetta | Accettazioni | % OUT | IN mediana / p90 | IN | Invio | Rapporto | OUT intera (rete) |
|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|
| Forlì | 3.822 | 32% | 3 / 5 | 92,7% obiettivo | 89,9% vicino | 94,9% obiettivo | 88,2% |
| Parma | 2.777 | 66% | 3 / 5 | 91,0% obiettivo | 97,5% oltre | 96,6% oltre | 93,6% |
| Reggio Emilia | 2.655 | 44% | 2 / 4 | 97,5% oltre | 98,0% oltre | 96,5% oltre | 94,1% |
| Modena | 2.543 | 48% | 2 / 5 | 91,9% obiettivo | 96,7% oltre | 94,7% obiettivo | 90,9% |
| Bologna | 1.882 | 46% | 2 / 7 | 92,1% obiettivo | 93,8% obiettivo | 93,2% obiettivo | 88,9% |
| Piacenza | 1.433 | 71% | 3 / 5 | 94,9% obiettivo | 98,8% oltre | 97,8% oltre | 93,3% |
| Ferrara | 609 | 72% | 3 / 7 | 69,0% sotto | 91,1% obiettivo | 93,4% obiettivo | 91,1% |
| Ravenna | 144 | 100% | – | pochi casi | 100,0% oltre | 84,7% sotto | 87,5% |
| **Dipartimento** | 15.865 | 50% | 2 / 5 | 92,8% obiettivo | 95,7% oltre | 95,4% oltre | 91,6% |

: Area Territoriale Emilia Romagna: centri di costo che accettano (mediana e p90 in giorni lavorativi)
:::

::: {.fs75}
| Laboratorio | Esami | Strutture servite | Mediana / p90 | Esami con soglia | In soglia |
|------------------------------|------:|-------:|-------:|-------:|-----------:|
| Bologna | 2.921 | 16 | 1 / 4 | 2.678 | 93,3% obiettivo |
| Reggio Emilia | 2.599 | 17 | 1 / 2 | 2.225 | 95,5% oltre |
| Parma | 2.175 | 11 | 2 / 5 | 2.041 | 91,2% obiettivo |
| Modena | 2.097 | 10 | 0 / 1 | 1.991 | 94,9% obiettivo |
| Piacenza | 1.185 | 9 | 2 / 3 | 869 | 95,5% oltre |
| Forlì | 1.064 | 12 | 1 / 3 | 888 | 98,5% oltre |
| Ferrara | 271 | 5 | 1 / 3 | 145 | 97,9% oltre |

: Area Territoriale Emilia Romagna: esami eseguiti per altre strutture, presa in carico → fine analisi
:::

- Il dipartimento è oltre l'obiettivo sull'invio (95,7%) e sul Rapporto dopo il rientro (95,4%), con obiettivo raggiunto sulle IN (92,8%). Reggio Emilia è oltre l'obiettivo su tutti e tre i tratti.
- Ferrara è sotto l'obiettivo sulle IN: 69,0% su 171 accettazioni, con 90° percentile di 7 giorni.
- Ravenna accetta solo OUT (144) e chiude il Rapporto entro 2 giorni dal rientro nell'84,7% dei casi.
- Il trasferimento da Bergamo verso Reggio Emilia (otto giorni medi fra invio e presa in carico su 59 accettazioni) è stato segnalato alla Direzione generale come punto da verificare: trasporto o registrazione tardiva della presa in carico.

# Dipartimento Sicurezza Alimentare e Ambiente

::: {.fs75}
| Chi accetta | Accettazioni | % OUT | IN mediana / p90 | IN | Invio | Rapporto | OUT intera (rete) |
|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|
| Sportello Chimica Alimenti e Mangimi (45CC) | 3.303 | 1% | 6 / 17 | 89,6% vicino | pochi casi | pochi casi | 36,4% |
| Sportello Chimico degli Alimenti Bologna (550C) | 1.732 | 3% | 5 / 13 | 91,6% obiettivo | 100,0% oltre | 43,6% sotto | 96,1% |
| Sportello Controllo Alimenti (46CC) | 1.054 | 10% | 4 / 7 | 80,6% sotto | 52,9% sotto | 68,7% sotto | 77,1% |
| Sportello Produzione Primaria (47CC) | 569 | 27% | 2 / 5 | 76,8% sotto | 100,0% oltre | 100,0% oltre | 92,9% |
| **Dipartimento** | 6.658 | 5% | 5 / 14 | 87,9% vicino | 83,9% sotto | 84,2% sotto | 84,6% |

: Sicurezza Alimentare e Ambiente: centri di costo che accettano (mediana e p90 in giorni lavorativi)
:::

::: {.fs75}
| Laboratorio | Esami | Strutture servite | Mediana / p90 | Esami con soglia | In soglia |
|------------------------------|------:|-------:|-------:|-------:|-----------:|
| Reparto Controllo Alimenti | 990 | 16 | 2 / 5 | 780 | 92,2% obiettivo |
| Chimica Alimenti e Mangimi | 985 | 18 | 1 / 21 | 791 | 95,8% oltre |
| Analisi Latte | 549 | 15 | 0 / 1 | 515 | 96,3% oltre |
| Reparto Chimico Alimenti Bologna | 220 | 8 | 2 / 6 | 101 | 78,2% sotto |
| Analisi autocontrollo alimenti | 28 | 4 | 3 / 10 | 0 | pochi casi |
| Residui Fitosanitari | 5 | 1 | – | 0 | pochi casi |
| Micotossine e tossine vegetali | 2 | 1 | – | 0 | pochi casi |

: Sicurezza Alimentare e Ambiente: esami eseguiti per altre strutture, presa in carico → fine analisi
:::

Laboratorio che chiude le accettazioni IN di ciascuno sportello:

- **45CC**: Chimica Alimenti e Mangimi (4500) 89%, Residui Fitosanitari (4510) 11% delle 3.279 accettazioni IN.
- **46CC**: Reparto Controllo Alimenti (4600) 100% delle 949 accettazioni IN.
- **47CC**: Analisi Latte (4700) 100% delle 414 accettazioni IN.
- **550C**: Reparto Chimico Alimenti Bologna (5501) 77%, Micotossine e tossine vegetali (5502) 23% delle 1.681 accettazioni IN.

- Le accettazioni sono quasi tutte IN, con attese più lunghe per la natura degli esami (mediana 5 giorni, 90° percentile 14). La soglia tiene conto degli esami: il dipartimento è all'87,9%, vicino all'obiettivo.
- Gli sportelli Controllo Alimenti (46CC, 80,6%) e Produzione Primaria (47CC, 76,8%) sono sotto l'obiettivo sulle IN. Le OUT del Controllo Alimenti partono entro 5 giorni nel 52,9% dei casi.
- Lo sportello Chimico degli Alimenti di Bologna (550C) chiude il Rapporto entro 2 giorni dal rientro nel 43,6% delle sue 39 OUT.
- Fra gli esami per altri, i Laboratori del Reparto Chimico Alimenti di Bologna (5501) sono al 78,2%. Per il Laboratorio analisi autocontrollo alimenti (4710) nessun esame è misurabile.
- Molti esami chimici sono eseguiti da un solo laboratorio: la loro soglia coincide con il suo tempo abituale e la quota misura soprattutto la regolarità nel tempo.

# Dipartimento Salute, Benessere Animale, Ambiente

::: {.fs75}
| Chi accetta | Accettazioni | % OUT | IN mediana / p90 | IN | Invio | Rapporto | OUT intera (rete) |
|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|
| Sportello Virologia (41CC) | 1.291 | 1% | 2 / 4 | 89,9% vicino | pochi casi | pochi casi | 61,1% |
| Batteriologia Specializzata | 375 | 8% | 3 / 10 | 93,0% obiettivo | 12,5% sotto | 81,2% sotto | 96,9% |
| Sportello TBA (43CC) | 142 | 0% | 2 / 3 | 95,5% oltre | pochi casi | pochi casi | – |
| Sportello Officina Farmaceutica (44CC) | 85 | 2% | 1 / 3 | 91,0% obiettivo | pochi casi | pochi casi | – |
| Sportello Virus Vescicolari e TSE (42CC) | 54 | 0% | 2 / 3 | 90,6% obiettivo | pochi casi | pochi casi | – |
| Diagnostica TSE e biotecnologie | 28 | 32% | 3 / 5 | pochi casi | pochi casi | pochi casi | 100,0% |
| **Dipartimento** | 1.975 | 3% | 2 / 4 | 90,7% obiettivo | 41,2% sotto | 77,2% sotto | 86,4% |

: Salute, Benessere Animale, Ambiente: centri di costo che accettano (mediana e p90 in giorni lavorativi)
:::

::: {.fs75}
| Laboratorio | Esami | Strutture servite | Mediana / p90 | Esami con soglia | In soglia |
|------------------------------|------:|-------:|-------:|-------:|-----------:|
| Reparto Virologia | 9.126 | 17 | 2 / 4 | 8.737 | 92,8% obiettivo |
| Diagnostica molecolare e analisi genomiche | 4.507 | 19 | 0 / 2 | 4.323 | 95,4% oltre |
| Biochimica Clinica | 1.839 | 18 | 0 / 2 | 1.017 | 97,3% oltre |
| Batteriologia Specializzata | 1.715 | 19 | 1 / 3 | 1.643 | 96,2% oltre |
| Diagnostica TSE e biotecnologie | 219 | 12 | 0 / 1 | 162 | 96,3% oltre |
| Reparto Virus Vescicolari e TSE | 123 | 14 | 0 / 1 | 120 | 96,7% oltre |
| Biobanca, colture cellulari e convalida dei processi produttivi | 2 | 1 | – | 0 | pochi casi |

: Salute, Benessere Animale, Ambiente: esami eseguiti per altre strutture, presa in carico → fine analisi
:::

Laboratorio che chiude le accettazioni IN di ciascuno sportello:

- **41CC**: Reparto Virologia (4130) 100% delle 1.273 accettazioni IN.
- **42CC**: Reparto Virus Vescicolari e TSE (4200) 100% delle 54 accettazioni IN.
- **43CC**: Diagnostica molecolare e analisi genomiche (4320) 68%, Biobanca, colture cellulari e convalida dei processi produttivi (4310) 32% delle 142 accettazioni IN.
- **44CC**: Biochimica Clinica (4410) 100% delle 83 accettazioni IN.

- Il ruolo principale del dipartimento è eseguire per altri: 17.531 esami per 23 strutture, il 94,2% in soglia. La Virologia (4130) da sola ne esegue 9.126 per 17 strutture (92,8%).
- Le accettazioni proprie sono 1.975, quasi tutte IN, al 90,7%. Lo sportello di Virologia (41CC, 89,9%) è l'esempio di sportello presentato alla Direzione generale.
- Le OUT sono 61: invio e Rapporto dopo il rientro dipendono quasi solo dalla Batteriologia Specializzata, che invia entro 5 giorni il 12,5% delle sue 32 OUT.
- La Biochimica Clinica (4410) registra la presa in carico per 1.017 dei 1.839 esami ricevuti: per gli altri il tratto non si misura.

# Dipartimento Ricerca e Innovazione

::: {.fs75}
| Chi accetta | Accettazioni | % OUT | IN mediana / p90 | IN | Invio | Rapporto | OUT intera (rete) |
|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|
| Epidemiologia Genomica | 77 | 17% | 18 / 31 | 82,3% sotto | pochi casi | pochi casi | 100,0% |
| Studi sull'ambiente ed Autenticità | 12 | 0% | 6 / 10 | pochi casi | pochi casi | pochi casi | – |
| **Dipartimento** | 89 | 15% | 16 / 31 | 78,6% sotto | pochi casi | pochi casi | 100,0% |

: Ricerca e Innovazione: centri di costo che accettano (mediana e p90 in giorni lavorativi)
:::

::: {.fs75}
| Laboratorio | Esami | Strutture servite | Mediana / p90 | Esami con soglia | In soglia |
|------------------------------|------:|-------:|-------:|-------:|-----------:|
| Epidemiologia Genomica | 629 | 17 | 11 / 14 | 621 | 93,7% obiettivo |
| Studi sull'ambiente ed Autenticità | 79 | 12 | 7 / 17 | 36 | 88,9% vicino |

: Ricerca e Innovazione: esami eseguiti per altre strutture, presa in carico → fine analisi
:::

- I due laboratori eseguono soprattutto per altri: 708 esami per 17 strutture, il 93,5% in soglia.
- Le accettazioni proprie sono 89, quasi tutte di Epidemiologia Genomica, con attese lunghe (mediana 17,5 giorni sulle IN). La quota sulle IN (82,3% su 62 accettazioni) è indicativa: le soglie di questi esami sono stimate su pochi casi e su un solo laboratorio.

# Una data prevista per l'utente

La pagina "Data prevista", aggiunta dopo l'incontro con la Direzione generale, simula la comunicazione all'utente della data del Rapporto. Per ogni accettazione la data alla consegna è la consegna più il tempo entro cui l'Istituto chiude nel 90% dei casi l'esame più lungo richiesto, la stessa regola della soglia IN. I riferimenti sono stimati fuori campione: per le consegne di un mese si usano i sei mesi che finiscono 45 giorni prima dell'inizio del mese. La data si confronta con il Rapporto effettivo.

::: {.fs75}
| Dipartimento | Accettazioni con data | Data rispettata | Oltre 5 giorni di ritardo | Giorni previsti (mediana) | Giorni effettivi (mediana) |
|------------------------------|------:|-------:|-------:|-------:|-----------:|
| Area Territoriale Lombardia | 19.761 | 87,7% | 1,3% | 4 | 3 |
| Area Territoriale Emilia Romagna | 15.611 | 91,1% | 1,3% | 5 | 3 |
| Sicurezza Alimentare e Ambiente | 6.172 | 85,3% | 2,4% | 7 | 5 |
| Salute, Benessere Animale, Ambiente | 1.809 | 86,5% | 1,7% | 3 | 2 |
| Ricerca e Innovazione | 82 | 79,3% | 8,5% | 26 | 15 |
| **Istituto** | 43.435 | 88,5% | 1,5% | 5 | 3 |

: Data prevista comunicata alla consegna, simulazione
:::

La data comunicata alla consegna sarebbe stata rispettata nell'88,5% dei casi; l'1,5% avrebbe superato la data di oltre 5 giorni. La data è prudente: mediana 5 giorni previsti contro 3 effettivi. Aggiornare la data alla programmazione non la rende più precisa, perché la allunga nel 30% dei casi: questa parte va ripensata. Circa il 4% delle date supera i 30 giorni e non è informativo per l'utente.

È una simulazione, non una comunicazione: oggi nessuna data viene comunicata ai clienti. Nell'applicativo è una misura interna di performance del laboratorio e si calcola solo dalla consegna; serve anche a provare il metodo prima di un'eventuale Carta dei servizi.

::: {.limiti}
## Che cosa i dati non consentono ancora di dire {.unnumbered .unlisted}

- **Soglie autoreferenziali.** Le soglie sono stimate sugli stessi dati che giudicano. Per gli esami eseguiti da un solo laboratorio (circa il 31% delle accettazioni 2026) la soglia coincide con i suoi tempi abituali.
- **Periodo breve.** Undici settimane, agosto compreso: i livelli sono indicativi.
- **Date registrate da chi lavora.** Una presa in carico registrata tardi appare come trasferimento lungo; dove una data manca, il tratto non si misura.
- **Sportelli di reparto.** Le loro accettazioni non si dividono fra i laboratori del reparto.
- **Fuori dal perimetro.** SIGLA (finché il fornitore non corregge le date degli esami), latte di routine, prestazioni senza campione.
:::

# Che cosa si chiede ai Dipartimenti

1. **Le soglie per esame.** Segnalare gli esami la cui soglia non corrisponde a un tempo tecnico ragionevole.
2. **Le sequenze obbligate.** Indicare quali esami devono attendere il risultato di un altro, ad esempio antibiogramma dopo l'identificazione, anticorpi Pestivirus o PRRS, Trichinella: oggi queste accettazioni OUT pesano sull'attesa come le altre.
3. **La registrazione delle date.** Presa in carico, invio e consegna registrati sempre e il giorno stesso: senza date il tratto non si misura.
4. **I casi da approfondire.** Una spiegazione per i punti segnalati nel proprio dipartimento, prima che i livelli diventino obiettivi. Le singole accettazioni, con le date di ogni tratto, si aprono con un clic sulle tabelle dell'applicativo e si scaricano per Excel.
5. **Il rodaggio.** Usare l'applicativo nel periodo di prova e segnalare errori, dati che non tornano e funzioni mancanti, prima della pubblicazione definitiva.

La decisione sui target resta alla Direzione.

::: {.domande}
## Punti da approfondire emersi dai dati {.unnumbered .unlisted}

- Sondrio: invio delle OUT e OUT chiuse da un esame interno dopo il rientro di quello esterno.
- Ferrara: attesa delle IN.
- Sportelli Controllo Alimenti e Produzione Primaria: attesa delle IN; invio delle OUT del Controllo Alimenti.
- Sportello Chimico degli Alimenti di Bologna: Rapporto dopo il rientro del risultato.
- Batteriologia Specializzata: invio delle OUT.
- Bergamo–Reggio Emilia: otto giorni fra invio e presa in carico.
- Biochimica Clinica: registrazione della presa in carico.
:::
