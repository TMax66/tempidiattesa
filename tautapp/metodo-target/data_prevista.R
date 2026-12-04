# =====================================================================
# Data prevista del Rapporto di Prova: simulazione di quello che l'utente
# si sentirebbe dire, confrontato con quello che è successo
# =====================================================================
# Uso, dalla radice del repository, dopo etl_taut.R:
#   Rscript tautapp/metodo-target/data_prevista.R
#
# Richiesta dell'utente del 29/11/2026, per l'app di monitoraggio dopo la
# presentazione del 30/11. Ipotesi tecnica: nessuna data viene oggi
# comunicata ai clienti.
#
# Per ogni accettazione due stime, ciascuna fatta solo con quello che si
# sarebbe saputo in quel momento:
#  1. alla consegna: per ogni esame richiesto, il tempo entro cui
#     l'Istituto arriva dalla consegna alla fine dell'analisi nel 90% dei
#     casi (stessa regola della soglia dell'accettazione in
#     soglie_monitoraggio_2026.R: settore + esame + eseguito in sede o
#     altrove, ripiego su esame + sede sotto i 30 casi); vale l'esame più
#     lungo. Comprende in media l'attesa della programmazione e della
#     seduta, che alla consegna non sono ancora note.
#  2. alla programmazione (la programmazione si fa dopo, quando il cliente
#     non c'è più: potrebbe essere una seconda comunicazione): per ogni
#     esame, data di programmazione + 90° percentile del tempo dalla
#     programmazione alla fine dell'analisi. Solo se tutti gli esami hanno
#     una data di programmazione coerente (dopo l'accettazione, non dopo
#     l'inizio dell'analisi e, per gli esami eseguiti altrove, non dopo
#     l'invio); l'esame senza riferimento tiene la stima alla consegna.
#
# Fuori campione: i riferimenti per le consegne del mese M sono stimati
# sulle accettazioni consegnate nei sei mesi che finiscono 45 giorni prima
# dell'inizio di M (quelle che all'inizio di M sono consolidate), come
# succederebbe in esercizio. Limite: qualche Rapporto di Prova di quella
# finestra è emesso dopo l'inizio di M.
#
# Non legge il database. Scrive tautapp/metodo-target/dati/taut_data_prevista.rds:
# una lista con `accettazioni` (una riga per accettazione valida DARWIN
# consegnata dal mese di inizio del perimetro) e `meta`.
# =====================================================================

suppressMessages({
  library(data.table)
  library(here)
})
options(width = 200)
source(here("tautapp", "monitoraggio", "R", "taut_funzioni.R"))   # festivi_nazionali()

OSSERVAZIONI_MINIME <- 30
PERCENTILE <- 0.90
MESI_FINESTRA <- 6
GIORNI_CONSOLIDAMENTO <- 45
DIR_DATI <- here("tautapp", "monitoraggio", "dati")
DIR_OUT <- here("tautapp", "metodo-target", "dati")
dir.create(DIR_OUT, showWarnings = FALSE, recursive = TRUE)
meta_etl <- readRDS(file.path(DIR_DATI, "taut_meta.rds"))
PRIMO_MESE <- format(as.Date(meta_etl$inizio_perimetro), "%Y-%m")

# --- Dati ----------------------------------------------------------------
acc <- as.data.table(readRDS(file.path(DIR_DATI, "taut_accettazioni.rds")))
a <- acc[flusso == "DARWIN" & valida == TRUE & !is.na(tempo_attesa),
         .(chiave, settore, data_inizio, mese, tempo_attesa, gl_consegna_acc, data_rdp)]
rm(acc)
esami <- as.data.table(readRDS(file.path(DIR_DATI, "taut_esami.rds")))
e <- esami[e_esame == TRUE & !is.na(gl_tecnica) & !is.na(gl_pre_analitica) & chiave %in% a$chiave,
           .(chiave, nome_prodotto, esame_out, gl_pre_analitica, gl_tecnica, gl_acc_programmazione, gl_prog_inizio,
             data_accettazione, data_programmazione, inizio_analisi, data_invio)]
rm(esami); invisible(gc())
e[a, on = "chiave", `:=`(settore = i.settore, data_inizio = i.data_inizio, mese = i.mese, consegna = i.gl_consegna_acc)]
# giorni lavorativi dalla consegna alla fine dell'analisi (si sommano: il
# giorno iniziale di ogni tratto non è contato)
e[, risultato := consegna + gl_pre_analitica + gl_tecnica]
e[, prog_coerente := !is.na(data_programmazione) & data_programmazione >= data_accettazione &
      data_programmazione <= inizio_analisi & (!esame_out | is.na(data_invio) | data_programmazione <= data_invio) &
      !is.na(gl_acc_programmazione) & !is.na(gl_prog_inizio)]
e[, prog_fine := fifelse(prog_coerente, gl_prog_inizio + gl_tecnica, NA_integer_)]

# --- Riferimenti di una finestra -------------------------------------------
# settore + esame + sede, ripiego su esame + sede (almeno 30 casi)
riferimenti <- function(base, valore) {
  b <- base[!is.na(get(valore))]
  ps <- b[, .(casi = .N, r = as.numeric(quantile(get(valore), PERCENTILE, names = FALSE))), by = .(settore, nome_prodotto, esame_out)][casi >= OSSERVAZIONI_MINIME]
  pe <- b[, .(casi = .N, r = as.numeric(quantile(get(valore), PERCENTILE, names = FALSE))), by = .(nome_prodotto, esame_out)][casi >= OSSERVAZIONI_MINIME]
  list(ps = ps, pe = pe)
}
assegna <- function(x, rif) {
  r <- rif$ps[x, on = c("settore", "nome_prodotto", "esame_out"), x.r]
  manca <- is.na(r)
  r[manca] <- rif$pe[x[manca], on = c("nome_prodotto", "esame_out"), x.r]
  ceiling(r)
}

mesi <- sort(unique(a$mese[a$mese >= PRIMO_MESE]))
pezzi <- vector("list", length(mesi))
finestre <- vector("list", length(mesi))
for (k in seq_along(mesi)) {
  m <- mesi[k]
  inizio_m <- as.Date(paste0(m, "-01"))
  fine_fin <- inizio_m - GIORNI_CONSOLIDAMENTO
  inizio_fin <- seq(fine_fin, by = paste0("-", MESI_FINESTRA, " months"), length.out = 2)[2]
  base <- e[data_inizio >= inizio_fin & data_inizio < fine_fin]
  r1 <- riferimenti(base, "risultato")
  r2 <- riferimenti(base, "prog_fine")
  x <- e[mese == m]
  x[, rif_consegna := assegna(x, r1)]
  x[, rif_prog := assegna(x, r2)]
  pezzi[[k]] <- x
  finestre[[k]] <- data.table(mese = m, finestra_da = inizio_fin, finestra_a = fine_fin - 1L,
                              accettazioni_finestra = uniqueN(base$chiave),
                              esami_con_programmazione = sum(base$prog_coerente))
}
x <- rbindlist(pezzi)
finestre <- rbindlist(finestre)

# --- Stima per accettazione ------------------------------------------------
x[, off_consegna := fifelse(is.na(rif_consegna), NA_real_, as.numeric(rif_consegna))]
# alla programmazione: data di programmazione + riferimento; senza
# riferimento resta la stima alla consegna di quell'esame
x[, off_prog := fifelse(prog_coerente & !is.na(rif_prog), as.numeric(consegna + gl_acc_programmazione + rif_prog), off_consegna)]
setorder(x, chiave, -off_consegna, nome_prodotto, na.last = TRUE)
s1 <- x[, .(attesi_consegna = if (all(is.na(off_consegna))) NA_integer_ else as.integer(max(off_consegna, na.rm = TRUE)),
            esame_data_consegna = nome_prodotto[1L],
            esami = .N, esami_senza_riferimento = sum(is.na(rif_consegna)),
            prog_completa = all(prog_coerente),
            comunicazione_prog = if (all(prog_coerente)) max(data_programmazione) else as.Date(NA)), by = chiave]
s1[is.na(attesi_consegna), esame_data_consegna := NA_character_]
setorder(x, chiave, -off_prog, nome_prodotto, na.last = TRUE)
s2 <- x[, .(attesi_prog = if (!all(prog_coerente) || all(is.na(off_prog))) NA_integer_ else as.integer(max(off_prog, na.rm = TRUE)),
            esame_data_prog = nome_prodotto[1L]), by = chiave]
s2[is.na(attesi_prog), esame_data_prog := NA_character_]
out <- merge(s1, s2, by = "chiave")
out <- merge(a[mese >= PRIMO_MESE, .(chiave, data_inizio, mese, tempo_attesa, data_rdp)], out, by = "chiave", all.x = TRUE)

# --- Date ------------------------------------------------------------------
# data che cade n giorni lavorativi dopo `da` (n = 0: lo stesso giorno),
# con la convenzione di giorni_lavorativi(): sabati, domeniche e festività
# nazionali esclusi
aggiungi_lavorativi <- function(da, n) {
  res <- as.Date(rep(NA_real_, length(da)))
  ok <- !is.na(da) & !is.na(n)
  if (!any(ok)) return(res)
  cal <- seq(min(da[ok]), max(da[ok]) + max(n[ok]) * 2L + 30L, by = "day")
  wd <- as.POSIXlt(cal)$wday
  anni <- as.integer(format(cal[1], "%Y")):as.integer(format(cal[length(cal)], "%Y"))
  lav <- wd >= 1 & wd <= 5 & !(cal %in% festivi_nazionali(anni))
  cum <- cumsum(lav)
  obiettivo <- cum[match(da[ok], cal)] + n[ok]
  # primo giorno in cui il conteggio raggiunge l'obiettivo (un giorno lavorativo)
  pos <- findInterval(obiettivo - 1, cum) + 1L
  d <- cal[pos]
  d[n[ok] == 0] <- da[ok][n[ok] == 0]
  res[ok] <- d
  res
}
out[, data_prevista_consegna := aggiungi_lavorativi(data_inizio, attesi_consegna)]
out[, data_prevista_prog := aggiungi_lavorativi(data_inizio, attesi_prog)]
# controllo della convenzione: rifare il conteggio dalle date
stopifnot(all(giorni_lavorativi(out$data_inizio, out$data_prevista_consegna) == out$attesi_consegna, na.rm = TRUE))
out[, `:=`(scarto_consegna = tempo_attesa - attesi_consegna, scarto_prog = tempo_attesa - attesi_prog)]

pct <- function(v) round(100 * mean(v, na.rm = TRUE), 1)
cons <- out[data_inizio <= meta_etl$data_consolidamento & data_inizio >= meta_etl$inizio_perimetro]
controllo <- cons[, .(accettazioni = .N,
                      con_data_consegna = pct(!is.na(attesi_consegna)),
                      rispettata_consegna = pct(scarto_consegna <= 0),
                      con_data_prog = pct(!is.na(attesi_prog)),
                      rispettata_prog = pct(scarto_prog <= 0),
                      rispettata_consegna_stesse = pct((scarto_consegna <= 0)[!is.na(attesi_prog)]),
                      ritardo_oltre_5_consegna = pct(scarto_consegna > 5)), by = mese][order(mese)]
meta <- list(
  eseguita_il = Sys.time(),
  data_dati = meta_etl$data_dati,
  percentile = PERCENTILE, osservazioni_minime = OSSERVAZIONI_MINIME,
  mesi_finestra = MESI_FINESTRA, giorni_consolidamento = GIORNI_CONSOLIDAMENTO,
  finestre = finestre, controllo = controllo
)
saveRDS(list(accettazioni = as.data.frame(out), meta = meta), file.path(DIR_OUT, "taut_data_prevista.rds"))

cat("Finestre dei riferimenti:\n"); print(finestre)
cat("\nControllo sulle accettazioni consolidate del perimetro:\n"); print(controllo)
cat("\nTotale:", nrow(cons), "accettazioni; data alla consegna rispettata", pct(cons$scarto_consegna <= 0),
    "%; alla programmazione", pct(cons$scarto_prog <= 0), "% su", sum(!is.na(cons$attesi_prog)), "accettazioni\n")
