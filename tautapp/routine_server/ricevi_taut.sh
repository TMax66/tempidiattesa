#!/bin/bash
# RICEVE I DATI GIORNALIERI DELL'APP TAUT SU rshiny02 (server di produzione, Docker di Shiny). Proposta del 28/11/2026.
# Si installa come /root/scripts/ricevi_taut.sh e gira dal cron di root ogni 5 minuti. Modello:
# BUDGET/app/routine_server/ricevi_monitoraggio.sh (app-coge), con casella, registro e lock propri: non tocca PRISMA, i
# controlli del datamart ne' l'app-coge.
#
# Per ogni pacchetto arrivato nella casella /home/izsleronsite/rds/TAUT/ (lo spedisce lancia_taut.sh dal server di
# estrazione), dal piu' vecchio al piu' recente:
#   1. lo considera PRONTO solo se esistono sia taut_AAAAMMGG_HHMMSS.tar.gz sia il suo .sha256 (i ".part" si ignorano);
#   2. verifica il checksum e il contenuto: ESATTAMENTE i dieci .rds attesi, file normali, ciascuno sotto i 50 MB e
#      compresso come un .rds di R;
#   3. per ogni app installata (taut e, se c'e', tauttest) lo scompatta dentro dati/ e sostituisce i file uno per uno con
#      un rename (l'app non vede mai un file a meta'); rimette il proprietario; tocca restart.txt, perche' l'app legge i
#      dati solo all'avvio;
#   4. cancella il pacchetto. Se qualcosa non torna il pacchetto va in .../TAUT/errori/ e i file in uso NON si toccano.
# Se nessuna delle due app e' ancora installata il pacchetto resta nella casella e si riprova al giro dopo.
# Ogni passo e' scritto in /var/log/taut_ricezione.log.
#
# Riga del cron (crontab -e come root):
#   */5 * * * * bash /root/scripts/ricevi_taut.sh > /dev/null 2>&1
#
# Variabili (tutte con valore predefinito, servono per provarlo altrove): TAUT_INBOX, TAUT_SHINY (cartella delle app),
# TAUT_APPS (nomi delle cartelle delle app), TAUT_PROPRIETARIO (vuoto = non cambiare proprietario), TAUT_LOG, TAUT_LOCK.
INBOX=${TAUT_INBOX:-/home/izsleronsite/rds/TAUT}
SHINY=${TAUT_SHINY:-/media/dati/ivf/docker/invisiblefarm-shiny-t/shiny_app}
APPS=${TAUT_APPS:-taut tauttest}
PROPRIETARIO=${TAUT_PROPRIETARIO-vitotranquillo:vitotranquillo}
LOG=${TAUT_LOG:-/var/log/taut_ricezione.log}
LOCK=${TAUT_LOCK:-/var/lock/taut_ricevi.lock}
ERRORI="$INBOX/errori"
MAX_BYTE=52428800
# elenco atteso, in ordine alfabetico (come lo restituisce sort)
ATTESI="taut_accettazioni_perimetro.rds
taut_anagrafica_cdc.rds
taut_data_prevista.rds
taut_esami_ricevuti.rds
taut_esami_sportello.rds
taut_meta.rds
taut_soglie_accettazioni_2026.rds
taut_soglie_esami_eseguiti_2026.rds
taut_soglie_meta_2026.rds
taut_volumi_erogante.rds"

log() { echo "$(date '+%F %T') $*" >> "$LOG"; }

[ -d "$INBOX" ] || exit 0
exec 8> "$LOCK"
flock -n 8 || exit 0       # un solo ricevitore alla volta

# registro: si tengono le ultime 2000 righe se supera i 5 MB
if [ -f "$LOG" ] && [ "$(stat -c %s "$LOG" 2>/dev/null || echo 0)" -gt 5242880 ]; then tail -n 2000 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"; fi

errore() {   # errore <pacchetto> <motivo>: il pacchetto va in errori/, i file in uso non si toccano
  local pk=$1; shift
  log "ERRORE $(basename "$pk"): $*  -> pacchetto spostato in $ERRORI"
  mkdir -p "$ERRORI"
  mv -f "$pk" "$pk.sha256" "$ERRORI/" 2>/dev/null
}

installa() {   # installa <pacchetto> <cartella app>; 0 = ok, 1 = errore (file in uso non toccati o sostituiti in parte)
  local pk=$1 app=$2 w f
  mkdir -p "$app/dati" || { log "ERRORE: non riesco a creare $app/dati"; return 1; }
  w="$app/dati/.ricezione_$(date +%s)_$$"; mkdir -p "$w"
  if ! tar -xzf "$pk" -C "$w" --no-same-owner --no-same-permissions; then rm -rf "$w"; log "ERRORE scompattazione in $app"; return 1; fi
  for f in $ATTESI; do
    # un .rds di R salvato con saveRDS() e' compresso gzip: primi due byte 1f 8b
    if [ ! -s "$w/$f" ] || [ "$(head -c 2 "$w/$f" | od -An -tx1 | tr -d ' \n')" != "1f8b" ]; then
      rm -rf "$w"; log "ERRORE $f vuoto o non e' un file .rds"; return 1
    fi
  done
  chmod 644 "$w"/*.rds
  [ -n "$PROPRIETARIO" ] && chown "$PROPRIETARIO" "$w"/*.rds
  # scambio: un rename nella stessa cartella sostituisce ogni file in un colpo solo
  for f in $ATTESI; do
    if ! mv -f "$w/$f" "$app/dati/$f"; then rm -rf "$w"; log "ERRORE sostituzione di $app/dati/$f non riuscita"; return 1; fi
  done
  rm -rf "$w"
  touch "$app/restart.txt"
  [ -n "$PROPRIETARIO" ] && chown "$PROPRIETARIO" "$app/restart.txt"
  return 0
}

processa() {   # processa <percorso del .tar.gz>; 0 = installato, 1 = rifiutato (in errori/), 2 = riprovare al giro dopo
  local pk=$1 nome elenco a installate="" fallite=""
  nome=$(basename "$pk")
  if [[ ! "$nome" =~ ^taut_[0-9]{8}_[0-9]{6}\.tar\.gz$ ]]; then errore "$pk" "nome non valido"; return 1; fi
  local presenti=""
  for a in $APPS; do [ -d "$SHINY/$a" ] && presenti="$presenti $a"; done
  if [ -z "$presenti" ]; then log "ATTESA $nome: nessuna app ($APPS) installata in $SHINY, il pacchetto resta nella casella"; return 2; fi

  (cd "$INBOX" && sha256sum -c --status "$nome.sha256") || { errore "$pk" "checksum non coincide"; return 1; }
  elenco=$(tar -tzf "$pk" 2>/dev/null | sort) || { errore "$pk" "archivio tar illeggibile"; return 1; }
  if [ "$elenco" != "$ATTESI" ]; then errore "$pk" "contenuto inatteso (ammessi solo i dieci .rds dell'app)"; return 1; fi
  if tar -tvzf "$pk" 2>/dev/null | grep -qvE '^-'; then errore "$pk" "contiene voci che non sono file normali"; return 1; fi
  if tar -tvzf "$pk" 2>/dev/null | awk -v m="$MAX_BYTE" '$3 + 0 > m { grande = 1 } END { exit grande ? 0 : 1 }'; then errore "$pk" "file troppo grande (oltre 50 MB)"; return 1; fi

  for a in $presenti; do
    if installa "$pk" "$SHINY/$a"; then installate="$installate $a"; else fallite="$fallite $a"; fi
  done
  if [ -n "$fallite" ]; then
    errore "$pk" "installazione non riuscita in:$fallite (riuscita in:${installate:- nessuna})"
    return 1
  fi
  rm -f "$pk" "$pk.sha256"
  log "OK $nome: dati/ aggiornata e app riavviata in:$installate"
  return 0
}

shopt -s nullglob
for sha in "$INBOX"/taut_*.tar.gz.sha256; do   # in ordine di nome = in ordine di tempo: l'ultimo installato e' il piu' recente
  pk=${sha%.sha256}
  if [ ! -f "$pk" ]; then log "manca il pacchetto per $(basename "$sha"): lo sposto in errori"; mkdir -p "$ERRORI"; mv -f "$sha" "$ERRORI/"; continue; fi
  processa "$pk"
done
exit 0
