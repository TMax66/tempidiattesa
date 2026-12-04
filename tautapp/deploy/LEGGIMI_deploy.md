# App TAUT di monitoraggio: pubblicazione su rshiny02

**Stato: `tauttest` installata il 28/11/2026, `taut` (produzione) ancora da pubblicare.** Lo schema è quello dell'app-coge
(`BUDGET/docs/manuale_operativo/`, capitolo 4) e di PRISMA (`PRISMA/deploy/LEGGIMI_deploy.md`).

## Cartelle sul server

Shiny Server (open source, nel container Docker `invisiblefarm-shiny`; la cartella sul disco si chiama invece `invisiblefarm-shiny-t`) su rshiny02 (10.210.11.24):

| Cartella | Indirizzo | Uso |
|---|---|---|
| `/media/dati/ivf/docker/invisiblefarm-shiny-t/shiny_app/tauttest/` | `https://rshiny.izsler.it/tauttest/` | prova: ogni versione nuova passa prima di qui |
| `/media/dati/ivf/docker/invisiblefarm-shiny-t/shiny_app/taut/` | `https://rshiny.izsler.it/taut/` | produzione |

I log di Shiny Server sono in `.../invisiblefarm-shiny-t/shiny_logs/taut-shiny-*.log` (e `tauttest-shiny-*`).

Contenuto di ciascuna cartella:

```
global.R  ui.R  server.R  R/  www/  VERSIONE.txt  restart.txt
dati/     i dieci .rds: li porta ogni mattina la routine (tautapp/routine_server/), non si caricano a mano
```

L'app non ha database, credenziali o file scritti a runtime: basta leggere `dati/`.

## Prima installazione

1. **Pacchetti R sul server.** Servono `shiny` (almeno 1.8.1 per l'indicatore di attesa), `bslib`, `data.table`,
   `ggplot2` e `DT`, con R 4.1 o successivo. Le app dell'Istituto ne usano già quasi tutti. Per verificarli, su
   rshiny02 (root):

   ```
   docker exec invisiblefarm-shiny R -q -e "for (p in c('shiny','bslib','data.table','ggplot2','DT')) cat(p, tryCatch(as.character(packageVersion(p)), error = function(e) 'MANCA'), '\n')"
   ```

   Se ne manca uno, non installarlo nel container a mano: si perderebbe al primo aggiornamento dell'immagine (vedi la
   richiesta aperta al fornitore nella guida di PRISMA, capitolo 12). Va chiesto al fornitore.

2. **Pacchetto con i dati** (sul PC, dalla radice del repository):

   ```powershell
   cd C:\Users\vito.tranquillo\Desktop\GitProjects\tempidiattesa
   & "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" tautapp\deploy\crea_pacchetto_app.R --con-dati
   ```

   Il risultato è in `tautapp\deploy\pacchetto\taut\`: 17 file, circa 7 MB. Prima di crearlo, rilancia sul PC
   `etl_taut.R` e `soglie_monitoraggio_2026.R` se vuoi dati freschi.

3. **Caricamento con FileZilla.**
   - Crea la cartella `shiny_app/tauttest/` e caricaci il contenuto di `pacchetto\taut\`.
   - Carica `restart.txt` **per ultimo**.
   - Permessi: file `644`, cartelle `755`. Proprietario: lo stesso delle altre app (`vitotranquillo:vitotranquillo`),
     perché il ricevitore della routine lo rimette uguale a ogni consegna.

4. **Prova.**
   - Apri `https://rshiny.izsler.it/tauttest/`. Il primo avvio richiede circa 20 secondi.
   - Controlla:
     - la riga di stato "Dati aggiornati al ...";
     - le tessere della proposta di target (vuol dire che le soglie sono state trovate in `dati/`);
     - le pagine Quadro generale, Andamento, Fasi e Metodo;
     - il filtro Ruolo.
   - Se l'app non parte, guarda l'ultimo `shiny_logs/tauttest-shiny-*.log`.

5. **Routine dei dati.** Installa la routine (`tautapp/routine_server/LEGGIMI.md`): da quel momento `dati/` si aggiorna
   da sola ogni mattina.

6. **Produzione.** Quando `tauttest` va bene, crea `shiny_app/taut/` e ripeti i passi 3 e 4. Il ricevitore della
   routine aggiorna tutte e due le cartelle.

## Aggiornare il codice dell'app

1. Sul PC verifica la versione nuova:
   - `Rscript tautapp/monitoraggio/verifiche/prova_monitoraggio.R`;
   - avvio con `taut-monitoraggio`, porta 4571.
2. Prepara il pacchetto **senza dati**:

   ```powershell
   & "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" tautapp\deploy\crea_pacchetto_app.R
   ```

3. Con FileZilla sovrascrivi in `tauttest/` i file di codice (`global.R`, `ui.R`, `server.R`, `R/`, `www/`,
   `VERSIONE.txt`). **Non toccare `dati/`.** Carica `restart.txt` per ultimo e prova.
4. Ripeti il passo 3 in `taut/`.

Se la modifica dell'app richiede dati nuovi, va aggiornata **prima** la routine: una colonna in più nell'ETL o un file
in più vanno portati nella routine (`crea_pacchetto_routine.R`, parte C del LEGGIMI). Altrimenti l'app nuova
partirebbe sui dati vecchi. Un file in più va aggiunto anche all'elenco in `lancia_taut.sh` e in `ricevi_taut.sh`.

## Cose da non fare

- Non caricare `etl_taut.R`, `verifiche/`, `preparazione dati.R` o file `.Renviron`: lo script del pacchetto li
  esclude e si ferma se li trova.
- Non caricare a mano `dati/` mentre la routine è attiva (la mattina dopo verrebbe sostituita), salvo emergenze.
- Non pubblicare l'app di simulazione (`tautapp/simulazione/`): è uno strumento tecnico che resta sul PC.
