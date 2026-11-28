# Esercita tutti gli output dell'app di simulazione e confronta i numeri
# con un calcolo indipendente e con i valori dell'app precedente.
suppressMessages({library(shiny); library(data.table)})
options(width = 220)

USCITE <- c("sim_sintesi", "sim_spiegazione", "sim_grafico_soglie", "sim_grafico_unita",
            "sim_istituto_spiegazione", "sim_istituto_tabella", "sim_tabella",
            "sim_scenari_assoluto", "sim_scenari_aggiustato")
testo <- function(x) {
  if (is.list(x) && !is.null(x$html)) x <- x$html
  trimws(gsub("\\s+", " ", gsub("<[^>]+>", " ", paste(as.character(x), collapse = " "))))
}

testServer("tautapp/simulazione", {
  base <- list(periodo = c(DATA_MIN, DATA_CONSOLIDATA), sim_giorni = 3, sim_benchmark = "mediana", sim_margine = 1,
               sim_istituto = "z80", sim_obiettivo = 90, sim_tolleranza = 5, sim_livello = "struttura_complessa", sim_minimo = 50,
               dipartimento = NULL, struttura = NULL, cdc = NULL, settore = NULL)
  scenari <- list(
    predefinito = list(),
    centro_di_costo_z90 = list(sim_livello = "nome_cdc", sim_istituto = "z90", sim_benchmark = "p90", sim_margine = 2, sim_giorni = 5),
    solo_2025 = list(periodo = c(DATA_MIN, as.Date("2025-12-31"))),
    un_settore = list(settore = "Alimenti Uomo", sim_livello = "dipartimento")
  )
  for (nome in names(scenari)) {
    do.call(session$setInputs, modifyList(base, scenari[[nome]], keep.null = TRUE))
    t0 <- proc.time()[["elapsed"]]
    esito <- vapply(USCITE, function(u) tryCatch({ output[[u]]; "ok" }, error = function(e) {
      if (inherits(e, "shiny.silent.error") || inherits(e, "validation")) paste("(messaggio)", conditionMessage(e)) else paste("ERRORE:", conditionMessage(e))
    }), character(1))
    cat(sprintf("\n=== Scenario %s: %.1f s, errori: %d\n", nome, proc.time()[["elapsed"]] - t0, sum(grepl("^ERRORE", esito))))
    print(esito[esito != "ok"])
    cat("-- sintesi:", testo(output$sim_sintesi), "\n")
    if (nome == "predefinito") {
      cat("-- scenari assoluto:", testo(output$sim_scenari_assoluto), "\n")
      cat("-- scenari aggiustato:", testo(output$sim_scenari_aggiustato), "\n")
      cat("-- istituto:", testo(output$sim_istituto_spiegazione), "\n")
      u <- sim_unita(); cat("-- unità:", nrow(u), " accettazioni:", sum(u$accettazioni), "\n")
      print(u[, .(unita, accettazioni, quota_ass = round(quota_ass, 1), giudizio_ass, quota_agg = round(quota_agg, 1), giudizio_agg, da_recuperare, mesi_buono, mesi)])
      i <- sim_istituto()$unita; print(i[, .N, by = giudizio])
    }
  }
})

cat("\n\n=== Calcolo indipendente dalle tabelle\n")
a <- as.data.table(readRDS("tautapp/monitoraggio/dati/taut_accettazioni.rds"))
ta <- as.data.table(readRDS("tautapp/monitoraggio/dati/taut_tecnico_atteso.rds"))
zi <- as.data.table(readRDS("tautapp/previsione/dati/taut_atteso_istituto.rds"))
d <- a[flusso == "DARWIN" & valida == TRUE & tipo_accettazione == "IN" & consolidata == TRUE]
d <- merge(d, ta[, .(chiave, atteso_mediana)], by = "chiave", all.x = TRUE)
d <- merge(d, zi[, .(chiave, z80, esclusa)], by = "chiave", all.x = TRUE)
d[, soglia := fifelse(is.na(atteso_mediana), 3, ceiling(atteso_mediana) + 1)]
cat("accettazioni IN consolidate:", nrow(d), " entro 3 giorni:", round(100 * mean(d$tempo_attesa <= 3), 1),
    " entro aggiustato (mediana+1):", round(100 * mean(d$tempo_attesa <= d$soglia), 1), "\n")
u <- d[, .(n = .N, ass = 100 * mean(tempo_attesa <= 3), agg = 100 * mean(tempo_attesa <= soglia)), by = struttura_complessa][n >= 50]
g <- function(q) ifelse(q >= 90, "Buono", ifelse(q >= 85, "Attenzione", "Critico"))
cat("assoluto: "); print(table(factor(g(u$ass), c("Buono", "Attenzione", "Critico"))))
cat("aggiustato: "); print(table(factor(g(u$agg), c("Buono", "Attenzione", "Critico"))))
i <- d[mese >= "2026-01"]
i[, val := !is.na(z80) & !(esclusa %in% TRUE)]
cat("istituto: IN dal 2026", nrow(i), " valutabili", sum(i$val), " entro Z80", round(100 * mean(i$tempo_attesa[i$val] <= i$z80[i$val]), 1), "\n")

cat("\n=== Ponte con l'app precedente (manuale del 19/11: 268.077 IN; 72,7% entro 3 giorni)\n")
v <- a[flusso == "DARWIN" & tipo_accettazione == "IN" & data_acc <= as.Date("2026-09-29") &
         (valida == TRUE | motivo_esclusione == "prestazione senza campione" |
            (motivo_esclusione == "nessun esame con date di analisi" & FALSE))]
cat("regole precedenti ricostruite sui dati nuovi (senza le 'Maggiorazione'):", nrow(v),
    " entro 3 giorni dall'accettazione:", round(100 * mean(v$tempo_attesa_accettazione <= 3, na.rm = TRUE), 1), "\n")
