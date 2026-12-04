#!/bin/bash
# ROUTINE GIORNALIERA DEI DATI DELL'APP TAUT (monitoraggio del tempo di attesa dell'utenza). Proposta del 28/11/2026
# (installazione: guida in tautapp/routine_server/LEGGIMI.md).
# Sostituisce il lancio a mano sul PC di etl_taut.R + soglie_monitoraggio_2026.R.
# Modello: BUDGET/app/routine_server/lancia_monitoraggio.sh (app-coge): stessa strada, stessa chiave, stesse correzioni.
#
# Gira sul server di estrazione (SI-Rshiny-psn, 10.211.1.31) dal cron di root, ogni mattina:
#   1. container R: tautapp/monitoraggio/etl_taut.R (C4H in sola lettura, vista ute_darwin_vm01; sul PC circa 5 minuti)
#      e tautapp/metodo-target/soglie_monitoraggio_2026.R (proposta di target, nessun accesso al database);
#   2. spedisce i dieci .rds che l'app legge a rshiny02 nella casella TAUT, in un tar con checksum: ricevi_taut.sh li
#      mette in dati/ dell'app (taut, e tauttest se c'e') e tocca restart.txt.
# Se il passo 1 non riscrive TUTTI i dieci file non si spedisce nulla: l'app resta sui dati del giorno prima (la data dei
# dati e' nella riga di stato dell'app).
#
# Il lancio e' riuscito se i dieci file sono stati riscritti durante QUESTO lancio (piu' recenti del segnaposto
# log/.inizio), non dal codice di uscita: con l'app-coge "docker compose run" e' rimasto appeso una volta dopo la fine del
# container. Per lo stesso motivo il comando ha "< /dev/null" e un tetto di 60 minuti (poi SIGTERM, e SIGKILL dopo 60 s).
#
# Password: SOLO nel file .env accanto al compose (righe C4H_*, modello: env.esempio), mai nel codice. Qui sotto vengono
# passate a etl_taut.R con i nomi che lo script si aspetta (TAUT_PG_*). Se mancano ci si ferma subito: nel container non
# c'e' "preparazione dati.R", quindi il ripiego dello script del PC non puo' scattare.
# Si lancia anche a mano:   bash /media/dati/ivf/docker/taut-monitoraggio/codice/tautapp/routine_server/lancia_taut.sh
# Riga del cron (UTC; 05:30 UTC = 06:30 in Italia d'inverno, 07:30 d'estate; dopo PRISMA alle 03:00, i controlli del
# datamart alle 04:30 e l'app-coge alle 05:00, che legge lo stesso C4H):
#   30 5 * * * bash /media/dati/ivf/docker/taut-monitoraggio/codice/tautapp/routine_server/lancia_taut.sh > /dev/null 2>&1
BASE=${TAUT_BASE:-/media/dati/ivf/docker/taut-monitoraggio}
DEST_HOST=${TAUT_DEST_HOST:-izsleronsite@10.210.11.24}
DEST_DIR=${TAUT_DEST_DIR:-/home/izsleronsite/rds/TAUT}
cd "$BASE" || { echo "ERRORE: manca la cartella $BASE"; exit 1; }
mkdir -p log

exec 9> "$BASE/log/.lock"
flock -n 9 || { echo "$(date '+%F %T') un'altra esecuzione e' ancora in corso: esco" >> "$BASE/log/ultimo_lancio.txt"; exit 0; }

LOG="log/lancio_$(date +%Y%m%d_%H%M).txt"
DIR_DATI="$BASE/codice/tautapp/monitoraggio/dati"
DIR_SOGLIE="$BASE/codice/tautapp/metodo-target/dati"
# i dieci file che l'app legge (global.R); l'ETL ne scrive altri (taut_accettazioni.rds, taut_esami.rds) che restano qui
FILE_DATI="taut_meta.rds taut_anagrafica_cdc.rds taut_accettazioni_perimetro.rds taut_esami_ricevuti.rds taut_volumi_erogante.rds taut_esami_sportello.rds"
FILE_SOGLIE="taut_soglie_accettazioni_2026.rds taut_soglie_esami_eseguiti_2026.rds taut_soglie_meta_2026.rds taut_data_prevista.rds"

# comando dentro il container: credenziali C4H_* -> TAUT_PG_*, poi ETL, soglie e data prevista
CMD='[ -n "$C4H_HOST" ] && [ -n "$C4H_PASSWORD" ] || { echo "ERRORE: credenziali C4H mancanti nel .env (righe C4H_*)"; exit 2; }
export TAUT_PG_HOST="$C4H_HOST" TAUT_PG_PORT="${C4H_PORT:-5432}" TAUT_PG_DB="$C4H_DBNAME" TAUT_PG_USER="$C4H_USER" TAUT_PG_PASSWORD="$C4H_PASSWORD"
Rscript tautapp/monitoraggio/etl_taut.R && Rscript tautapp/metodo-target/soglie_monitoraggio_2026.R && Rscript tautapp/metodo-target/data_prevista.R'

STATO=ERRORE
RC=-
{
  echo "=== lancio $(date '+%F %T %Z')"
  if [ ! -f "$BASE/.env" ]; then
    echo "ERRORE: manca il file $BASE/.env (righe C4H_*; modello: env.esempio)"
  else
    touch "$BASE/log/.inizio"
    timeout -k 60 3600 docker compose run --rm -T taut-monitoraggio sh -c "$CMD" < /dev/null
    RC=$?
    echo "=== container finito con codice $RC ($(date '+%F %T'))"
    vecchi=""
    for f in $FILE_DATI; do [ "$DIR_DATI/$f" -nt "$BASE/log/.inizio" ] || vecchi="$vecchi $f"; done
    for f in $FILE_SOGLIE; do [ "$DIR_SOGLIE/$f" -nt "$BASE/log/.inizio" ] || vecchi="$vecchi $f"; done
    if [ -z "$vecchi" ]; then
      [ "$RC" != 0 ] && echo "ATTENZIONE: il comando docker non e' terminato da solo (codice $RC), ma i dieci file erano gia' stati scritti: si spedisce"
      ts=$(date +%Y%m%d_%H%M%S); pk="taut_${ts}.tar.gz"
      tmp=$(mktemp -d /tmp/taut_invio.XXXXXX)
      mkdir "$tmp/f"
      for f in $FILE_DATI; do cp -p "$DIR_DATI/$f" "$tmp/f/"; done
      for f in $FILE_SOGLIE; do cp -p "$DIR_SOGLIE/$f" "$tmp/f/"; done
      (cd "$tmp/f" && tar -czf "$tmp/$pk" $FILE_DATI $FILE_SOGLIE) && (cd "$tmp" && sha256sum "$pk" > "$pk.sha256")
      SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=30)
      if scp -q "${SSH_OPTS[@]}" "$tmp/$pk" "$DEST_HOST:$DEST_DIR/$pk.part" \
         && scp -q "${SSH_OPTS[@]}" "$tmp/$pk.sha256" "$DEST_HOST:$DEST_DIR/$pk.sha256.part" \
         && ssh "${SSH_OPTS[@]}" "$DEST_HOST" "cd '$DEST_DIR' && mv '$pk.part' '$pk' && mv '$pk.sha256.part' '$pk.sha256'"; then
        echo "consegnato $pk a $DEST_HOST:$DEST_DIR"; STATO=OK
      else
        echo "ERRORE: consegna non riuscita (il lancio di domani riprova con i dati nuovi)"
      fi
      rm -rf "$tmp"
    else
      echo "ERRORE: file non riscritti in questo lancio:$vecchi (codice $RC): non si spedisce nulla, l'app resta sui dati di ieri"
    fi
  fi
} >> "$LOG" 2>&1

echo "$(date '+%F %T') $STATO (container: codice $RC) - dettaglio in $LOG" > log/ultimo_lancio.txt
find log -name 'lancio_*.txt' -mtime +60 -delete 2>/dev/null
[ "$STATO" = OK ]
