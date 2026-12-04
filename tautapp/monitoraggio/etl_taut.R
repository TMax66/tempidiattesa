# =====================================================================
# PROCEDURA DATI DEL TEMPO DI ATTESA DELL'UTENZA (TAUT) - MONITORAGGIO
# =====================================================================
# Uso, dalla radice del repository:
#   Rscript tautapp/monitoraggio/etl_taut.R
#
# Legge la vista C4H ute_darwin_vm01 (solo SELECT) e scrive in
# tautapp/monitoraggio/dati/:
#   taut_accettazioni.rds  una riga per accettazione (per gli OUT anche
#                          chi chiude l'accettazione: out_chiusura)
#   taut_accettazioni_perimetro.rds  le sole accettazioni dei laboratori
#                          nel perimetro del monitoraggio (letta dall'app)
#   taut_esami.rds         una riga per esame, con le fasi
#   taut_esami_ricevuti.rds, taut_volumi_erogante.rds  ruolo di chi esegue
#   taut_esami_sportello.rds  esami delle accettazioni degli sportelli di
#                          reparto (chi esegue, con quali tempi)
#   taut_anagrafica_cdc.rds
#   taut_meta.rds          parametri, data dei dati, conteggi
#
# Non calcola benchmark né target: solo misura. Le regole stanno in
# R/taut_funzioni.R. Non tocca i file .rds del prototipo.
#
# L'attesa parte dalla data di consegna all'Istituto (data_ricezione)
# dove è registrata, altrimenti dalla data di accettazione. L'estrazione
# parte dal 2025 perché tempi tecnici attesi, previsione e simulazione
# hanno bisogno della storia; l'app di monitoraggio usa solo le
# accettazioni con nel_perimetro = TRUE (consegna dal 27/07/2026, da
# quando le date di processo sono complete).
#
# Connessione: variabili d'ambiente TAUT_PG_HOST, TAUT_PG_PORT,
# TAUT_PG_DB, TAUT_PG_USER, TAUT_PG_PASSWORD (es. in .Renviron, fuori
# dal repository). Se mancano, viene riusato il blocco di connessione
# di "preparazione dati.R".
# =====================================================================

suppressMessages({
  library(DBI)
  library(RPostgreSQL)
  library(data.table)
  library(here)
})

source(here("tautapp", "monitoraggio", "R", "taut_funzioni.R"), encoding = "UTF-8")

# --- Parametri --------------------------------------------------------

DATA_DA <- "2025-01-01"            # prima data di accettazione estratta
FLUSSI_ESCLUSI <- "SIGLA"          # date per esame errate in C4H (nov 2026)
SETTORI_ESCLUSI <- "6"
GIORNI_CONSOLIDAMENTO <- 45        # la vista contiene solo RdP confermati
INIZIO_PERIMETRO <- as.Date("2026-07-27")  # date di processo complete da qui
CARTELLA_OUT <- here("tautapp", "monitoraggio", "dati")

messaggio <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n")

# --- Connessione ------------------------------------------------------

connetti <- function() {
  if (nzchar(Sys.getenv("TAUT_PG_HOST"))) {
    return(dbConnect(
      RPostgreSQL::PostgreSQL(),
      host = Sys.getenv("TAUT_PG_HOST"),
      port = as.integer(Sys.getenv("TAUT_PG_PORT", "5432")),
      dbname = Sys.getenv("TAUT_PG_DB"),
      user = Sys.getenv("TAUT_PG_USER"),
      password = Sys.getenv("TAUT_PG_PASSWORD")
    ))
  }
  espr <- parse(here("tautapp", "preparazione dati.R"), encoding = "UTF-8")
  e_con <- vapply(espr, function(e) is.call(e) &&
                    identical(e[[1]], as.name("<-")) &&
                    identical(e[[2]], as.name("con")), logical(1))
  eval(espr[[which(e_con)[1]]][[3]])
}

# --- Estrazione -------------------------------------------------------
# Le colonne "date" arrivano in R come data-ora a mezzanotte italiana e
# as.Date() le sposterebbe al giorno prima: si leggono come testo.

colonne_data <- c(
  data_prelievo = "data_prelievo",
  data_ricezione = "data_ricezione",
  data_accettazione = "data_accettazione",
  data_programmazione = "dataora_programmazione",
  data_invio = "data_invio",
  data_carico = "data_carico",
  inizio_analisi = "inizio_analisi",
  fine_analisi = "fine_analisi",
  primo_rdp = "dataora_primo_rdp",
  conferma_rdp = "data_conferma_rdp"
)

con <- connetti()

messaggio("Estrazione dalla vista (da", DATA_DA, ")")
sql <- sprintf(
  "select terzaparte as flusso, cdc_cod::text as cdc_erogante,
          cdc_accettante::text as cdc_accettante,
          settore_accettazione::text as settore_cod,
          anno_accettaz::text as anno_accettaz,
          numero_accettaz::text as numero_accettaz,
          id_esame_accettaz::text as id_esame, nome_prodotto,
          se_attivita_stampa, %s
   from ute_darwin_vm01
   where data_accettazione >= date '%s' and terzaparte not in (%s)",
  paste(sprintf("to_char(%s::timestamp, 'YYYY-MM-DD') as %s",
                colonne_data, names(colonne_data)), collapse = ", "),
  DATA_DA,
  paste(sprintf("'%s'", FLUSSI_ESCLUSI), collapse = ", ")
)
esami <- as.data.table(dbGetQuery(con, sql))

vista <- dbGetQuery(con, "select max(updated) as aggiornata from ute_darwin_vm01")
albero_cdc <- as.data.table(dbReadTable(con, "ute_treenode_cdc_vm03"))
invisible(dbDisconnect(con))

data_dati <- as.Date(format(vista$aggiornata[1], tz = "Europe/Rome"))
messaggio("Righe estratte:", nrow(esami), "- vista aggiornata il", format(data_dati))

testo_a_data <- function(x) {
  valori <- unique(x)
  as.Date(valori)[match(x, valori)]
}
for (col in names(colonne_data)) set(esami, j = col, value = testo_a_data(esami[[col]]))

# --- Pulizia delle righe ----------------------------------------------

righe_estratte <- nrow(esami)
esami[, `:=`(
  cdc_accettante = unisci_cdc(cdc_accettante),
  cdc_erogante = unisci_cdc(cdc_erogante),
  chiave = paste(anno_accettaz, numero_accettaz, sep = "_")
)]
# Accettazione di reparto: codice del laboratorio (2025) e codice
# "costi comuni" (2026) riportati sullo stesso codice di reparto
esami[flusso != "ROUTINE", cdc_accettante := accettazione_di_reparto(cdc_accettante)]

esami <- esami[!(settore_cod %in% SETTORI_ESCLUSI)]
righe_dopo_settore <- nrow(esami)

# Latte (CDC 4700): solo l'attività emessa in stampa
esami <- esami[!(cdc_erogante == "4700" & se_attivita_stampa %in% "N")]
righe_dopo_latte <- nrow(esami)

esami[, non_esame := riga_non_esame(nome_prodotto)]
esami[, tipo_riga := fifelse(
  non_esame, "non esame",
  fifelse(is.na(inizio_analisi) | is.na(fine_analisi), "senza date di analisi", "esame")
)]
esami[, e_esame := tipo_riga == "esame"]
esami[, esame_out := e_esame & !esame_interno(cdc_accettante, cdc_erogante)]

# --- Tabella per accettazione ------------------------------------------

messaggio("Aggregazione per accettazione")
esami[, `:=`(
  .riem = nome_prodotto %in% esami_riemissione,
  .anomala = e_esame & inizio_analisi < data_accettazione,
  .out_completo = esame_out & !is.na(data_invio) & !is.na(data_carico)
)]

# Solo funzioni semplici (min, max, sum, first) su colonne numeriche:
# data.table le calcola in modo ottimizzato. Le date sono passate come
# interi; il minimo ignorando i mancanti usa un valore sentinella.
SENTINELLA <- 99999L
come_intero <- function(x, mancante = NA_integer_) {
  v <- as.integer(x)
  v[is.na(v)] <- mancante
  v
}
esami[, `:=`(
  .d_acc = as.integer(data_accettazione),
  .d_conf = as.integer(conferma_rdp),
  .d_prel = come_intero(data_prelievo, SENTINELLA),
  .d_ric = come_intero(data_ricezione, SENTINELLA),
  .d_primo = come_intero(primo_rdp, SENTINELLA),
  .n_esame = as.integer(e_esame), .n_out = as.integer(esame_out),
  .n_outc = as.integer(.out_completo), .n_riem = as.integer(.riem),
  .n_anom = as.integer(.anomala %in% TRUE),
  # fine dell'ultimo esame esterno e dell'ultimo interno (-1 = nessuno)
  .f_est = fifelse(esame_out, as.integer(fine_analisi), -1L),
  .f_int = fifelse(e_esame & !esame_out, as.integer(fine_analisi), -1L)
)]

acc <- esami[, .(
  flusso = first(flusso),
  anno_accettaz = first(anno_accettaz),
  numero_accettaz = first(numero_accettaz),
  cdc_accettante = first(cdc_accettante),
  settore_cod = first(settore_cod),
  data_acc = min(.d_acc),
  data_prelievo = min(.d_prel),
  data_ricezione = min(.d_ric),
  data_primo_rdp = min(.d_primo),
  data_conferma_rdp = max(.d_conf),
  n_righe = .N,
  n_esami = sum(.n_esame),
  n_esami_out = sum(.n_out),
  n_esami_out_completi = sum(.n_outc),
  n_riemissioni = sum(.n_riem),
  n_anomale = sum(.n_anom),
  out_fine_esterni = max(.f_est),
  .fine_interni = max(.f_int)
), by = chiave]

for (col in c("data_acc", "data_prelievo", "data_ricezione", "data_primo_rdp", "data_conferma_rdp")) {
  v <- acc[[col]]
  v[v == SENTINELLA] <- NA
  set(acc, j = col, value = as.Date(v, origin = "1970-01-01"))
}
for (col in c("out_fine_esterni", ".fine_interni")) {
  v <- acc[[col]]
  v[v < 0] <- NA
  set(acc, j = col, value = as.Date(v, origin = "1970-01-01"))
}
esami[, c(".d_acc", ".d_conf", ".d_prel", ".d_ric", ".d_primo", ".n_esame", ".n_out",
          ".n_outc", ".n_riem", ".n_anom", ".f_est", ".f_int") := NULL]

eroganti <- unique(esami[e_esame == TRUE, .(chiave, cdc_erogante)])[, .(n_cdc_eroganti = .N), by = chiave]
acc <- merge(acc, eroganti, by = "chiave", all.x = TRUE)
acc[is.na(n_cdc_eroganti), n_cdc_eroganti := 0L]

# Inizio dell'attesa: la consegna all'Istituto dove è registrata (e non
# successiva all'accettazione), altrimenti la registrazione
acc[, .consegna := !is.na(data_ricezione) & data_ricezione <= data_acc]
acc[, `:=`(
  data_inizio = fifelse(.consegna, data_ricezione, data_acc),
  fonte_inizio = fifelse(.consegna, "consegna", "accettazione")
)]
acc[, .consegna := NULL]

acc[, `:=`(
  tipo_accettazione = fifelse(n_esami_out > 0, "OUT", "IN"),
  riemissione = n_riemissioni > 0,
  # Evento finale: primo RdP dove registrato, conferma altrimenti
  data_rdp = fifelse(!is.na(data_primo_rdp), data_primo_rdp, data_conferma_rdp),
  fonte_rdp = fifelse(!is.na(data_primo_rdp), "primo RdP", "conferma RdP")
)]

acc[, motivo_esclusione := fcase(
  flusso == "DARWIN" & prestazione_senza_campione(numero_accettaz), "prestazione senza campione",
  n_esami == 0, "nessun esame con date di analisi",
  n_anomale > 0, "inizio analisi prima dell'accettazione",
  riemissione & is.na(data_primo_rdp), "RdP riemesso senza data del primo RdP",
  default = NA_character_
)]

acc[, `:=`(
  valida = is.na(motivo_esclusione),
  tempo_attesa = giorni_lavorativi(data_inizio, data_rdp),
  tempo_attesa_accettazione = giorni_lavorativi(data_acc, data_rdp),
  tempo_attesa_conferma = giorni_lavorativi(data_inizio, data_conferma_rdp),
  tempo_attesa_calendario = as.integer(data_rdp - data_inizio),
  gl_ricezione_accettazione = giorni_lavorativi(data_ricezione, data_acc),
  # consegna -> registrazione: 0 dove l'attesa parte dall'accettazione
  gl_consegna_acc = giorni_lavorativi(data_inizio, data_acc),
  gc_consegna_acc = as.integer(data_acc - data_inizio),   # giorni di calendario
  out_fasi_complete = n_esami_out > 0 & n_esami_out_completi == n_esami_out,
  consolidata = data_inizio <= data_dati - GIORNI_CONSOLIDAMENTO,
  nel_perimetro = data_inizio >= INIZIO_PERIMETRO,
  mese = format(data_inizio, "%Y-%m"),
  settimana = data_inizio - (as.integer(format(data_inizio, "%u")) - 1L),
  settore = etichetta_settore(settore_cod)
)]

# --- Tabella per esame: fasi ed esame vincolante osservato -------------

messaggio("Fasi per esame")
esami[acc, on = "chiave", `:=`(data_acc = i.data_acc, data_rdp = i.data_rdp, data_inizio = i.data_inizio)]
esami[, `:=`(
  gl_pre_analitica = giorni_lavorativi(data_acc, inizio_analisi),
  gl_tecnica = giorni_lavorativi(inizio_analisi, fine_analisi),
  gl_post_analitica = giorni_lavorativi(fine_analisi, data_rdp),
  gl_acc_programmazione = giorni_lavorativi(data_acc, data_programmazione),
  # NA se la programmazione risulta successiva all'inizio analisi / all'invio
  gl_prog_inizio = giorni_lavorativi(data_programmazione, inizio_analisi),
  gl_prog_invio = giorni_lavorativi(data_programmazione, data_invio),
  gl_consegna_invio = giorni_lavorativi(data_inizio, data_invio),
  gl_acc_invio = giorni_lavorativi(data_acc, data_invio),
  gl_invio_carico = giorni_lavorativi(data_invio, data_carico),
  gl_carico_inizio = giorni_lavorativi(data_carico, inizio_analisi)
)]

# Esame vincolante osservato: quello che finisce per ultimo; a parità,
# quello con la durata tecnica più lunga.
esami[, `:=`(.ord_esame = -as.integer(e_esame), .ord_fine = -as.integer(fine_analisi))]
setorder(esami, chiave, .ord_esame, .ord_fine, -gl_tecnica, na.last = TRUE)
esami[, vincolante := e_esame & !duplicated(chiave)]
esami[, c(".ord_esame", ".ord_fine") := NULL]

vinc <- esami[vincolante == TRUE, .(
  chiave,
  vinc_esame = nome_prodotto, vinc_cdc_erogante = cdc_erogante, vinc_out = esame_out,
  .vinc_inizio = inizio_analisi,
  vinc_gl_pre = gl_pre_analitica, vinc_gl_tecnica = gl_tecnica, vinc_gl_post = gl_post_analitica,
  vinc_gl_acc_programmazione = gl_acc_programmazione, vinc_gl_prog_inizio = gl_prog_inizio,
  vinc_gl_prog_invio = gl_prog_invio,
  vinc_prog_dopo_invio = !is.na(data_programmazione) & !is.na(data_invio) & data_programmazione > data_invio,
  vinc_gl_acc_invio = gl_acc_invio,
  vinc_gl_invio_carico = gl_invio_carico, vinc_gl_carico_inizio = gl_carico_inizio,
  # date dei tratti, mostrate nel dettaglio dell'app (richiesta del 03/12/2026)
  vinc_data_programmazione = data_programmazione, vinc_data_invio = data_invio,
  vinc_data_carico = data_carico, vinc_inizio_analisi = inizio_analisi,
  vinc_fine_analisi = fine_analisi
)]
acc <- merge(acc, vinc, by = "chiave", all.x = TRUE)
# data dell'ultimo invio a un altro laboratorio (fine del tratto consegna →
# invio dei target OUT), per il dettaglio dell'app
ultimo_invio <- esami[esame_out == TRUE & !is.na(data_invio), .(out_ultimo_invio = max(data_invio)), by = chiave]
acc[ultimo_invio, on = "chiave", out_ultimo_invio := i.out_ultimo_invio]

# Accettazioni OUT: chi chiude (esterno, interno in parallelo, interno
# dopo l'esterno). Non cambia IN/OUT: regola in R/taut_funzioni.R.
acc[, out_chiusura := chiusura_out(n_esami_out, .fine_interni, out_fine_esterni, .vinc_inizio)]
# dalla fine dell'ultimo esame esterno al Rapporto di Prova: il tratto
# che resta a chi accetta dopo il rientro dei risultati
acc[, gl_fine_esterni_rdp := giorni_lavorativi(out_fine_esterni, data_rdp)]
acc[, c(".fine_interni", ".vinc_inizio") := NULL]

# --- Esami ricevuti da altre strutture (ruolo di laboratorio erogante) --
# Il laboratorio che invia è il cliente del laboratorio che esegue: per
# quest'ultimo l'intervallo proprio va dalla presa in carico alla fine
# dell'analisi.

esami[, gl_carico_fine := giorni_lavorativi(data_carico, fine_analisi)]
esami[acc, on = "chiave", valida := i.valida]

ricevuti <- esami[esame_out == TRUE & valida == TRUE, .(
  chiave, data_acc, data_inizio, cdc_accettante, cdc_erogante, nome_prodotto,
  gl_consegna_invio, gl_acc_programmazione, gl_prog_invio,
  prog_dopo_invio = !is.na(data_programmazione) & !is.na(data_invio) & data_programmazione > data_invio,
  gl_acc_invio, gl_invio_carico, gl_carico_inizio, gl_carico_fine, gl_tecnica, gl_post_analitica,
  data_programmazione, data_invio, data_carico, inizio_analisi, fine_analisi, data_rdp
)]
# Esami delle accettazioni registrate dallo sportello di un reparto
# (codici "costi comuni": 41CC, 45CC, 550C...). L'accettazione resta
# dello sportello; questa tabella descrive quali laboratori ne eseguono
# gli esami e con quali tempi (decisione del 27/11/2026). interno = esame
# eseguito da un laboratorio dello stesso reparto (regola IN/OUT).
sportello <- esami[e_esame == TRUE & valida == TRUE & flusso == "DARWIN" & grepl("C$", cdc_accettante), .(
  chiave, data_inizio, cdc_accettante, cdc_erogante, interno = !esame_out,
  gl_acc_programmazione, gl_prog_inizio, gl_tecnica
)]
volumi_erogante <- esami[e_esame == TRUE & valida == TRUE, .(
  esami = .N, ricevuti = sum(esame_out)
), by = .(flusso, cdc_erogante, data_inizio)]   # per giorno di inizio dell'attesa

# --- Anagrafica dei centri di costo ------------------------------------

anagrafica <- albero_cdc[cod_ricl == "CDC", .(
  cdc = trimws(as.character(cod_cdc)),
  dipartimento = cdcdescliv1,
  struttura_complessa = cdcdescliv2,
  nome_cdc = desc_cdc
)]
anagrafica <- unique(anagrafica, by = "cdc")
anagrafica[, nome_cdc := nome_accettazione_reparto(cdc, nome_cdc, struttura_complessa)]

acc <- merge(acc, anagrafica, by.x = "cdc_accettante", by.y = "cdc", all.x = TRUE)
for (col in c("dipartimento", "struttura_complessa", "nome_cdc")) {
  acc[is.na(get(col)), (col) := "Non classificato"]
}

# --- Scrittura ----------------------------------------------------------

esami[, c(".riem", ".anomala", ".out_completo", "non_esame", "se_attivita_stampa",
          "anno_accettaz", "numero_accettaz", "settore_cod") := NULL]
acc[, c("n_riemissioni", "n_anomale", "n_esami_out_completi") := NULL]
setcolorder(acc, c("chiave", "anno_accettaz", "numero_accettaz", "flusso", "tipo_accettazione",
                   "valida", "motivo_esclusione", "consolidata"))
setorder(acc, data_inizio, chiave)

meta <- list(
  eseguita_il = Sys.time(),
  data_dati = data_dati,
  data_da = as.Date(DATA_DA),
  data_consolidamento = data_dati - GIORNI_CONSOLIDAMENTO,
  flussi_esclusi = FLUSSI_ESCLUSI,
  settori_esclusi = SETTORI_ESCLUSI,
  giorni_consolidamento = GIORNI_CONSOLIDAMENTO,
  inizio_date_nuove = as.Date("2026-07-27"),
  inizio_perimetro = INIZIO_PERIMETRO,
  # conteggi del perimetro del monitoraggio (laboratori, consegna dal 27/07/2026)
  perimetro = list(
    accettazioni = acc[flusso == "DARWIN" & nel_perimetro == TRUE, .N,
                       by = .(tipo_accettazione, valida)][order(tipo_accettazione, valida)],
    esclusioni = acc[flusso == "DARWIN" & nel_perimetro == TRUE & valida == FALSE, .N,
                     by = motivo_esclusione][order(-N)],
    fonte_inizio = acc[flusso == "DARWIN" & nel_perimetro == TRUE & valida == TRUE, .N, by = fonte_inizio],
    chiusura_out = acc[flusso == "DARWIN" & nel_perimetro == TRUE & valida == TRUE & tipo_accettazione == "OUT",
                       .N, by = out_chiusura][order(out_chiusura)]
  ),
  righe = c(estratte = righe_estratte, dopo_settore = righe_dopo_settore,
            dopo_latte = righe_dopo_latte),
  accettazioni = acc[, .N, by = .(flusso, tipo_accettazione, valida)][order(flusso, tipo_accettazione, valida)],
  esclusioni = acc[valida == FALSE, .N, by = .(flusso, motivo_esclusione)][order(flusso, -N)]
)

dir.create(CARTELLA_OUT, showWarnings = FALSE, recursive = TRUE)
saveRDS(as.data.frame(acc), file.path(CARTELLA_OUT, "taut_accettazioni.rds"))
# Sole accettazioni dei laboratori nel perimetro del monitoraggio: è la
# tabella che l'app di monitoraggio legge (si carica in pochi secondi)
saveRDS(as.data.frame(acc[flusso == "DARWIN" & nel_perimetro == TRUE]),
        file.path(CARTELLA_OUT, "taut_accettazioni_perimetro.rds"))
saveRDS(as.data.frame(esami), file.path(CARTELLA_OUT, "taut_esami.rds"))
saveRDS(as.data.frame(anagrafica), file.path(CARTELLA_OUT, "taut_anagrafica_cdc.rds"))
saveRDS(as.data.frame(ricevuti), file.path(CARTELLA_OUT, "taut_esami_ricevuti.rds"))
saveRDS(as.data.frame(volumi_erogante), file.path(CARTELLA_OUT, "taut_volumi_erogante.rds"))
saveRDS(as.data.frame(sportello), file.path(CARTELLA_OUT, "taut_esami_sportello.rds"))
saveRDS(meta, file.path(CARTELLA_OUT, "taut_meta.rds"))

messaggio("Scritte", nrow(acc), "accettazioni e", nrow(esami), "righe di esame in", CARTELLA_OUT)
print(meta$accettazioni)
print(meta$esclusioni)
