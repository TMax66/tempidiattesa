# Routine giornaliera dei dati dell'app TAUT: guida passo passo

**Stato: installata il 28/11/2026.**
- **Ricevitore:** su rshiny02, cron ogni 5 minuti.
- **App:** in `shiny_app/tauttest/`.
- **Immagine:** `taut/monitoraggio:1`, costruita su SI-Rshiny-psn.
- **Primo lancio a mano (17:21 UTC):**
  - durata 80 secondi in tutto, di cui 39 di estrazione;
  - 2.188.645 righe, vista C4H aggiornata al 27/11;
  - percentuali identiche a quelle del PC;
  - consegnato e installato in `tauttest`.
- **Cron delle 05:30 UTC (parte D):** attivato il 28/11. Il 29/11 (domenica) l'app mostrava ancora il 27/11, ma è normale: la vista C4H non si aggiorna nel fine settimana (sezione 6). Il primo controllo che dice qualcosa è lunedì 30/11, quando l'app deve mostrare il 30/11.
- **Aggiornata il 04/12/2026** (commit `1dfc04f`): ETL con le date dei tratti per il dettaglio dell'app, dieci file con
  `taut_data_prevista.rds`, nuovo `ricevi_taut.sh` su rshiny02. Lancio a mano alle 09:35 UTC: 2.196.806 righe, consegna
  installata in `tauttest` alle 09:40.
- **Da fare:** la pubblicazione in `taut`.

Ricalca la routine dell'app-coge
(`BUDGET/app/routine_server/`, attiva dal 26/11/2026): stessi server, stessa chiave, stessa casella di consegna, stesse
correzioni. Le procedure generali (PuTTY, FileZilla, permessi, cron, Docker) sono in
`_MANUALI/fondamenti/04_server.md`.

## 0. Cosa stiamo installando

```
   SERVER DI ESTRAZIONE                                       SERVER DELL'APP
   SI-Rshiny-psn (10.211.1.31)                                rshiny02 (10.210.11.24, rshiny.izsler.it)
   ┌──────────────────────────────────────────┐               ┌──────────────────────────────────────────┐
   │ ogni mattina alle 05:30 UTC il cron      │               │ ogni 5 minuti il cron lancia             │
   │ lancia un container con R che:           │   scp         │ ricevi_taut.sh, che:                     │
   │  1. estrae da C4H (etl_taut.R)           │ ────────────▶ │  1. controlla il pacchetto arrivato      │
   │  2. calcola le soglie proposte           │  pacchetto    │  2. sostituisce i dieci file di dati/    │
   │     (soglie_monitoraggio_2026.R) e la    │  .tar.gz      │     in taut/ (e tauttest/ se c'è)        │
   │     data prevista (data_prevista.R)      │               │                                          │
   │  3. spedisce i dieci .rds dell'app       │               │  3. tocca restart.txt                    │
   └──────────────────────────────────────────┘               └──────────────────────────────────────────┘
     /media/dati/ivf/docker/taut-monitoraggio                  casella /home/izsleronsite/rds/TAUT
```

- **L'app non interroga mai il database**: legge solo `dati/`. C4H lo legge la routine, in sola lettura (vista
  `ute_darwin_vm01` e tabella `ute_treenode_cdc_vm03`).
- **I dieci file consegnati**:
  - da `etl_taut.R`: `taut_meta`, `taut_anagrafica_cdc`, `taut_accettazioni_perimetro`, `taut_esami_ricevuti`,
    `taut_volumi_erogante`, `taut_esami_sportello`;
  - da `soglie_monitoraggio_2026.R`: `taut_soglie_accettazioni_2026`, `taut_soglie_esami_eseguiti_2026`,
    `taut_soglie_meta_2026`;
  - da `data_prevista.R` (simulazione della data prevista del Rapporto di Prova, pagina "Data prevista"):
    `taut_data_prevista`.

  Sul server le soglie stanno in `dati/` con il resto. `global.R` le cerca prima lì e poi in `../metodo-target/dati`,
  che è la cartella del PC.
- **Gli orari del cron sono in UTC**: 05:30 UTC corrisponde alle 06:30 italiane d'inverno e alle 07:30 d'estate.
  - Prima partono PRISMA (03:00 UTC), i controlli del datamart (04:30) e l'app-coge (05:00).
  - L'app-coge legge lo stesso C4H in circa un minuto, quindi le due routine non si sovrappongono.
- **Se qualcosa va storto non si spedisce nulla**: l'app resta sui dati del giorno prima.
  - Il lancio è riuscito solo se **tutti e dieci** i file sono stati riscritti durante quel lancio.
  - Se l'ETL va ma le soglie no, non si spedisce: dati nuovi con soglie vecchie lascerebbero senza soglia le
    accettazioni nuove.
- **Simulazione e altri script** (`benchmark_taut.R`, `previsione/confronto_target.R`, `riferimenti_target.R`)
  restano sul PC: servono all'app tecnica di simulazione, che non va sul server.

## 1. Cosa serve prima di cominciare

| Cosa | Dove lo trovi |
|---|---|
| PuTTY su **10.211.1.31** e **10.210.11.24** con `sudo -i` | come per PRISMA e l'app-coge |
| FileZilla SFTP (porta 22) su entrambi | stesse credenziali di PuTTY |
| Credenziali di C4H | **già sul server**: nel `.env` dei controlli del datamart (`/media/dati/ivf/docker/datamart-controlli/.env`). Si copiano da lì, non si riscrivono |
| La chiave di root del server di estrazione verso `izsleronsite@10.210.11.24` | è quella di PRISMA e dell'app-coge, già funzionante: non va creata |
| L'app installata in `shiny_app/tauttest/` (ed eventualmente `taut/`) | guida `tautapp/deploy/LEGGIMI_deploy.md` |

Le password non passano mai dal PC, dalla chat o dalle mail: si copiano da un `.env` all'altro sul server.

**L'utente del database** è quello dei controlli del datamart. Prima del primo lancio va verificato che possa leggere
la vista `ute_darwin_vm01` e la tabella `ute_treenode_cdc_vm03`. L'app-coge legge la stessa vista, quindi è molto
probabile. Se il lancio dà `permission denied`, va chiesto ai Sistemi Informativi.

## 2. Parte A, sul PC: preparare i file

```powershell
cd C:\Users\vito.tranquillo\Desktop\GitProjects\tempidiattesa
& "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" tautapp\routine_server\crea_pacchetto_routine.R
```

Deve finire con `Pronto in ...tautapp/routine_server/pacchetto` e le righe di `VERSIONE.txt`. Ottieni:

```
tautapp\routine_server\pacchetto\
   1_mittente\taut-monitoraggio\   va sul server di estrazione (solo codice: niente dati, niente password)
   2_ricevente\ricevi_taut.sh      va su rshiny02
```

## 3. Parte B, su rshiny02 (10.210.11.24): il ricevitore

### B1. Di chi sono i file dell'app

PuTTY su `10.210.11.24`, `sudo -i`:

```
ls -l /media/dati/ivf/docker/invisiblefarm-shiny-t/shiny_app/tauttest/ /media/dati/ivf/docker/invisiblefarm-shiny-t/shiny_app/tauttest/dati/
```

Guarda proprietario e gruppo (terza e quarta colonna). Il ricevitore li rimette uguali a ogni consegna.
- Il valore già scritto nello script è `vitotranquillo:vitotranquillo`, lo stesso dell'app-coge.
- **Se è diverso, fermati**: va cambiato in `ricevi_taut.sh` (`TAUT_PROPRIETARIO`).

### B2. Installare il ricevitore

1. Con FileZilla carica `2_ricevente\ricevi_taut.sh` in una cartella **nuova** di `/tmp`, per esempio
   `/tmp/taut-20261201`. Se la cartella esiste già, FileZilla può non sovrascrivere.
2. In PuTTY, dopo `sudo -i`:

```
mkdir -p /home/izsleronsite/rds/TAUT
chown izsleronsite:izsleronsite /home/izsleronsite/rds/TAUT
chmod 755 /home/izsleronsite/rds/TAUT
cp /tmp/taut-20261201/ricevi_taut.sh /root/scripts/ricevi_taut.sh
chown root:root /root/scripts/ricevi_taut.sh
chmod 700 /root/scripts/ricevi_taut.sh
grep -c $'\r' /root/scripts/ricevi_taut.sh
bash -n /root/scripts/ricevi_taut.sh && echo sintassi-ok
bash /root/scripts/ricevi_taut.sh; echo "uscita: $?"
```

Devi vedere `0`, `sintassi-ok` e `uscita: 0`: la casella è vuota, quindi lo script non fa niente.

### B3. Farlo girare ogni 5 minuti

```
crontab -l > /root/prisma_raccolta/crontab_rshiny02_prima_taut.txt
(crontab -l; echo '*/5 * * * * bash /root/scripts/ricevi_taut.sh > /dev/null 2>&1') | crontab -
crontab -l
```

- L'ultima riga deve essere quella nuova.
- Le righe di `ricevi_prisma.sh`, `ricevi_datamart.sh` e `ricevi_monitoraggio.sh` restano com'erano.
- Il registro è in `/var/log/taut_ricezione.log`.

## 4. Parte C, sul server di estrazione (10.211.1.31)

### C1. Caricare i file

1. Con FileZilla (`sftp://10.211.1.31`) carica la cartella `1_mittente` in una cartella **nuova** di `/tmp`, per
   esempio `/tmp/taut-20261201`.
2. In PuTTY, dopo `sudo -i`:

```
cp -a /tmp/taut-20261201/1_mittente/taut-monitoraggio /media/dati/ivf/docker/
cd /media/dati/ivf/docker/taut-monitoraggio
chown -R root:root /media/dati/ivf/docker/taut-monitoraggio
ls -la . codice codice/tautapp
cat VERSIONE.txt
grep -rlI $'\r' codice Dockerfile docker-compose.yml ; echo "controllo terminazioni di riga finito"
```

Devi vedere:
- nella cartella: `Dockerfile`, `VERSIONE.txt`, `codice`, `docker-compose.yml`, `env.esempio`, `log`;
- in `codice/`: il file `.here` e la cartella `tautapp` (con `monitoraggio`, `metodo-target`, `routine_server`);
- prima della riga "controllo ... finito", nessun nome di file.

### C2. Il file `.env`, copiando dai controlli del datamart

```
cd /media/dati/ivf/docker/taut-monitoraggio
grep -E '^C4H_(HOST|PORT|DBNAME|USER|PASSWORD)=' ../datamart-controlli/.env > .env
chmod 600 .env
ls -l .env
cut -d= -f1 .env
grep -c '^[A-Z0-9_]*=.' .env
```

Devi vedere:
- `-rw-------`;
- cinque nomi: `C4H_HOST`, `C4H_PORT`, `C4H_DBNAME`, `C4H_USER`, `C4H_PASSWORD`. `cut` mostra solo i nomi, non i
  valori;
- il numero `5`, cioè le righe che hanno un valore dopo l'`=`.

Se ne mancano, il `.env` del datamart usa nomi diversi: fermati e guarda `cut -d= -f1 ../datamart-controlli/.env`.

### C3. Costruire l'immagine (una volta sola, 5-15 minuti)

```
cd /media/dati/ivf/docker/taut-monitoraggio
nohup docker compose build > log/costruzione_immagine.txt 2>&1 &
tail -f log/costruzione_immagine.txt
```

- Ctrl+C smette di guardare, ma la costruzione continua.
- Alla fine devi vedere le versioni di `DBI`, `RPostgreSQL`, `data.table` e `here`, e il nome `taut/monitoraggio:1`.
- Per controllare: `docker images | grep taut`.
- Se compaiono errori su `p3m.dev`, usa `docker compose build --build-arg CRAN_REPO=https://cloud.r-project.org`.
  È più lento perché compila.

### C4. Primo lancio a mano: estrazione, soglie e consegna

Prima carica l'app in `tauttest` (guida di deploy): se non c'è nessuna app, il pacchetto resta in attesa nella casella.

```
cd /media/dati/ivf/docker/taut-monitoraggio
bash codice/tautapp/routine_server/lancia_taut.sh
cat log/ultimo_lancio.txt
```

- Il prompt torna da solo. Sul server il lancio dura circa 80 secondi, contro i 5 minuti del PC.
- FileZilla può caricare `taut-monitoraggio` direttamente nella cartella di `/tmp`, senza `1_mittente`. Va bene lo stesso: cambia solo il percorso del `cp`. Se il file nascosto `codice/.here` non è arrivato, crealo con `touch codice/.here`.
- `ultimo_lancio.txt` deve dire `OK (container: codice 0)`.

In ogni caso guarda il dettaglio:

```
cat $(ls -t log/lancio_*.txt | head -n 1)
```

Devi vedere, nell'ordine:
- `Righe estratte: ...` (circa 2,2 milioni a fine novembre 2026) con `vista aggiornata il` ieri o oggi;
- i messaggi dello script delle soglie;
- `consegnato taut_....tar.gz`.

Mentre gira, da un'altra finestra PuTTY: `docker stats --no-stream taut_monitoraggio` mostra la memoria. Il tetto
del compose è 6 GB.

| Messaggio nel log | Significato |
|---|---|
| `credenziali C4H mancanti nel .env` | il `.env` non ha le righe `C4H_*`: rifai C2 |
| `could not connect`, `timed out` | il server non raggiunge C4H: `docker compose run --rm -T taut-monitoraggio echo ok`, poi il controllo di rete come per l'app-coge |
| `permission denied for ...` | l'utente del datamart non legge la vista o la tabella dei centri di costo: chiedi ai Sistemi Informativi |
| `file non riscritti in questo lancio: ...` | uno dei due script si è fermato: la causa è qualche riga sopra nello stesso log |
| `Killed` o codice 137 | memoria finita: alza `mem_limit` nel `docker-compose.yml` (per esempio a 8g) |
| `consegna non riuscita` | dati prodotti ma non spediti: prova `ssh izsleronsite@10.210.11.24 ls rds/` |

### C5. Controllare l'arrivo su rshiny02

Su rshiny02, entro 5 minuti:

```
tail -n 5 /var/log/taut_ricezione.log
ls -l /media/dati/ivf/docker/invisiblefarm-shiny-t/shiny_app/tauttest/dati/
```

- Nel registro deve comparire `OK taut_...: dati/ aggiornata e app riavviata in: tauttest`.
- I dieci file devono avere l'ora di adesso e lo stesso proprietario di prima.
- Nel browser, su `https://rshiny.izsler.it/tauttest/`, la riga di stato deve mostrare la data dei dati di oggi o di
  ieri.

**Confronto con il PC (facoltativo, una volta).** Lo stesso giorno lancia l'ETL anche sul PC e copia `dati/` del
server sul PC con FileZilla. Poi, dalla radice del repository:

```powershell
& "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" tautapp\monitoraggio\verifiche\verifica_etl.R <cartella PC> <cartella server>
```

Le differenze devono essere zero, o limitate alle accettazioni confermate fra i due lanci.

## 5. Parte D: attivare il mattino

Sul server di estrazione (root):

```
crontab -l > /root/prisma_raccolta/crontab_prima_di_taut.txt
(crontab -l; echo '30 5 * * * bash /media/dati/ivf/docker/taut-monitoraggio/codice/tautapp/routine_server/lancia_taut.sh > /dev/null 2>&1') | crontab -
crontab -l
```

- Le righe di PRISMA (`0 3`), dei controlli (`30 4`) e dell'app-coge (`0 5`) restano com'erano.
- La prova vera è la mattina dopo.

Quando `tauttest` va bene, installa `taut` (guida di deploy). Dal giro successivo il ricevitore aggiorna tutte e due
le app.

## 6. Ogni mattina: come controllare

Apri l'app. La data "Dati aggiornati al" non è il giorno dell'estrazione ma l'ultimo aggiornamento della vista C4H
(`max(updated)` di `ute_darwin_vm01`), che si carica verso le 02:45 solo dal lunedì al venerdì. Quindi dal lunedì al venerdì la data deve essere di oggi;
sabato e domenica resta quella di venerdì, ed è normale.

La verifica del 29/11 (domenica) mostrava il 27/11: era corretta, perché la vista non si aggiornava dal 27/11 alle
02:44. Se la data è più vecchia del previsto, sul server di estrazione:

```
cat /media/dati/ivf/docker/taut-monitoraggio/log/ultimo_lancio.txt
```

| Cosa leggi | Significato |
|---|---|
| `OK` con la data di stamattina | la routine è andata; se l'app è vecchia guarda il ricevitore: `tail /var/log/taut_ricezione.log` su rshiny02 |
| `ERRORE (container: codice N)` | i dati non sono stati prodotti: leggi l'ultimo `log/lancio_*.txt` (tabella di C4) |
| la data è vecchia | il cron non è partito: `journalctl -u cron --since yesterday \| tail` |

Su rshiny02 un pacchetto rifiutato finisce in `/home/izsleronsite/rds/TAUT/errori/` e il motivo è nel registro.

## 7. Operazioni abituali

I comandi si danno sul server di estrazione, come root, in `/media/dati/ivf/docker/taut-monitoraggio`, salvo diversa
indicazione.

**Ogni modifica a `etl_taut.R`, `R/taut_funzioni.R` o `soglie_monitoraggio_2026.R` va portata anche qui.** Altrimenti
il server continua a calcolare con la versione vecchia. Una modifica all'app (`global.R`, `server.R`...) si porta invece
con la guida di deploy.

| Voglio... | Come |
|---|---|
| rifare subito i dati e consegnarli | `bash codice/tautapp/routine_server/lancia_taut.sh` |
| **aggiornare il codice della routine** | vedi la procedura sotto |
| cambiare la password di C4H | rifai C2 (o `nano .env`: nessuna virgoletta, nessuno spazio attorno a `=`, un `$` si scrive `$$`), poi C4 |
| rifare l'immagine (solo se cambia il `Dockerfile`) | `docker compose build` |

Per aggiornare il codice della routine:
1. Sul PC rifai il pacchetto (parte A) e caricalo in una cartella **nuova** di `/tmp`.
2. Sostituisci `codice/`: `mv codice codice.vecchio && cp -a /tmp/<cartella>/1_mittente/taut-monitoraggio/codice . && chown -R root:root codice`.
3. Controlla con `cat VERSIONE.txt` e rilancia a mano (C4).
4. Quando il lancio è andato: `rm -rf codice.vecchio`.

`codice/` si sostituisce per intero, perché quello che la routine ci scrive si rifà a ogni lancio.

**A gennaio 2027.** Lo script delle soglie ha l'anno 2026 scritto nel codice e nei nomi dei file. Prima di
cambiarlo va deciso con la Direzione su quale anno stimare le soglie. Il cambio va fatto insieme in quattro posti:
- lo script;
- `global.R`;
- `lancia_taut.sh`;
- `ricevi_taut.sh`.

## 8. Cose da non fare

- **Mai** `docker system prune -a` né `docker image prune -a`: cancellerebbero anche le immagini di PRISMA, dei
  controlli del datamart e dell'app-coge.
- Non toccare immagini, cron, `.env` o ricevitori delle altre routine. Questa routine legge il `.env` del datamart una
  sola volta, all'installazione (C2).
- Non caricare a mano in `taut/dati/` file preparati sul PC mentre la routine è attiva: la mattina dopo verrebbero
  sostituiti. Per un giorno va bene, se serve.
- Non mettere `preparazione dati.R` nel pacchetto né sul server: ha le credenziali scritte in chiaro.
- Non scrivere password nel repository, in chat o in mail: il `.env` non esce dal server.

## 9. Per tornare indietro

- Sul server di estrazione: `crontab -e` e metti `#` davanti alla riga `lancia_taut.sh`.
- Su rshiny02: `crontab -e` e metti `#` davanti alla riga `ricevi_taut.sh`.
  - L'app resta sull'ultimo dato arrivato.
  - Da lì si torna al caricamento a mano dal PC: `crea_pacchetto_app.R --con-dati`, poi FileZilla.
- Le copie del cron prima dell'installazione sono in `/root/prisma_raccolta/crontab_prima_di_taut.txt` (estrazione) e
  `/root/prisma_raccolta/crontab_rshiny02_prima_taut.txt` (rshiny02).

## 10. Mappa dei file

| File | Dove | A cosa serve |
|---|---|---|
| `crea_pacchetto_routine.R` | PC, `tautapp/routine_server/` | prepara il pacchetto (parte A) |
| `Dockerfile`, `docker-compose.yml`, `env.esempio` | radice di `taut-monitoraggio/` | immagine `taut/monitoraggio:1` (R 4.4, client PostgreSQL, DBI, RPostgreSQL, data.table, here), contenitore, modello del `.env` |
| `codice/` | montata in `/app` | stessa struttura del progetto: `.here`, `tautapp/monitoraggio/` (`etl_taut.R`, `R/taut_funzioni.R`, `dati/`), `tautapp/metodo-target/` (script delle soglie, `dati/`), `tautapp/routine_server/lancia_taut.sh` |
| `lancia_taut.sh` | `codice/tautapp/routine_server/`, cron 05:30 UTC | avvia il container, controlla i dieci file, li spedisce; scrive `log/` (60 giorni) |
| `ricevi_taut.sh` | rshiny02, `/root/scripts/`, cron ogni 5 minuti | controlla il pacchetto, sostituisce i dieci file in `taut/dati/` e `tauttest/dati/`, tocca `restart.txt` |
| `/var/log/taut_ricezione.log`, `/home/izsleronsite/rds/TAUT/errori/` | rshiny02 | registro del ricevitore e pacchetti rifiutati |
