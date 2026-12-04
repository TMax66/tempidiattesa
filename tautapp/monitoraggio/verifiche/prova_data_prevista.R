# =====================================================================
# Verifica della pagina "Data prevista" dell'app di monitoraggio
# =====================================================================
# Uso, dalla radice del repository, dopo metodo-target/data_prevista.R:
#   Rscript tautapp/monitoraggio/verifiche/prova_data_prevista.R
# Esegue ogni output della pagina con shiny::testServer in alcuni scenari
# e ricalcola le cifre principali in modo indipendente (quantile(), date
# ricontate con giorni_lavorativi()).
# =====================================================================
suppressMessages({ library(shiny); library(data.table); library(here) })
app <- here("tautapp", "monitoraggio")
old <- setwd(app); on.exit(setwd(old))
source("global.R"); for (f in list.files("R", full.names = TRUE)) source(f)
stopifnot(HA_PREVISTA)
errori <- 0L
controlla <- function(nome, ok) { cat(sprintf("%-70s %s\n", nome, if (ok) "ok" else "ERRORE")); if (!ok) errori <<- errori + 1L }

# --- 1. File: coerenza delle date con i giorni ------------------------------
dp <- as.data.table(readRDS(file.path(CARTELLA_PREVISTA, FILE_PREVISTA))$accettazioni)
k <- !is.na(dp$attesi_consegna)
controlla("data prevista alla consegna = consegna + giorni attesi",
          all(giorni_lavorativi(dp$data_inizio[k], dp$data_prevista_consegna[k]) == dp$attesi_consegna[k]))
k2 <- !is.na(dp$attesi_prog)
controlla("data aggiornata = consegna + giorni attesi aggiornati",
          all(giorni_lavorativi(dp$data_inizio[k2], dp$data_prevista_prog[k2]) == dp$attesi_prog[k2]))
controlla("scarto = effettivi - attesi", all(dp$scarto_consegna == dp$tempo_attesa - dp$attesi_consegna, na.rm = TRUE))
controlla("data prevista mai prima della consegna", all(dp$data_prevista_consegna >= dp$data_inizio, na.rm = TRUE))
controlla("comunicazione alla programmazione non prima della consegna",
          all(dp$comunicazione_prog >= dp$data_inizio - 30, na.rm = TRUE))

# --- 2. Output della pagina in vari scenari ----------------------------------
cdc_esempio <- names(sort(table(acc$cdc_accettante), decreasing = TRUE))[2]
scenari <- list(
  tutto = list(periodo = c(DATA_MIN, DATA_CONSOLIDATA), cdc = NULL, livello = "nome_cdc"),
  dipartimento = list(periodo = c(DATA_MIN, DATA_CONSOLIDATA), cdc = NULL, livello = "dipartimento"),
  un_centro = list(periodo = c(DATA_MIN, DATA_CONSOLIDATA), cdc = cdc_esempio, livello = "struttura_complessa"),
  settembre = list(periodo = as.Date(c("2026-09-01", "2026-09-30")), cdc = NULL, livello = "nome_cdc"),
  provvisori = list(periodo = c(DATA_MIN, DATA_MAX), cdc = NULL, livello = "nome_cdc"),
  vuoto = list(periodo = as.Date(c("2026-07-27", "2026-07-27")), cdc = "ZZZZ", livello = "nome_cdc")
)
for (nome in names(scenari)) {
  s <- scenari[[nome]]
  testServer(app, {
    session$setInputs(periodo = s$periodo, ruolo = "accetta", dipartimento = NULL, cdc = s$cdc, livello_prevista = s$livello)
    d <- dati_prevista()
    for (o in c("box_prevista", "grafico_prevista", "tabella_prevista_mese", "tabella_prevista_livello",
                "tabella_prevista_esami", "tabella_prevista_acc")) {
      r <- tryCatch({ output[[o]]; TRUE }, error = function(e) inherits(e, "shiny.silent.error") || grepl("Nessun", conditionMessage(e)))
      controlla(sprintf("%s: %s", nome, o), isTRUE(r))
    }
    if (nrow(d)) {
      # ricalcolo indipendente sulla stessa selezione
      p <- consolidate(acc[data_inizio >= s$periodo[1] & data_inizio <= s$periodo[2] &
                             (if (is.null(s$cdc)) TRUE else cdc_accettante %in% accettanti_di(s$cdc))])
      controlla(sprintf("%s: stesse accettazioni", nome), nrow(p) == nrow(d))
      r <- riepilogo_prevista(d)
      controlla(sprintf("%s: quota rispettata alla consegna", nome),
                isTRUE(all.equal(100 * r$rispettata / r$con_data, 100 * mean(p$scarto_consegna <= 0, na.rm = TRUE))))
      controlla(sprintf("%s: mediana attesi", nome),
                isTRUE(all.equal(r$attesi, as.numeric(quantile(p$attesi_consegna, 0.5, na.rm = TRUE)))))
      rl <- riepilogo_prevista(d, s$livello)
      g1 <- rl[[s$livello]][1]
      controlla(sprintf("%s: primo gruppo del livello", nome),
                isTRUE(all.equal(rl$effettivi[1], as.numeric(quantile(p$tempo_attesa[p[[s$livello]] == g1], 0.5)))) &&
                  rl$accettazioni[1] == sum(p[[s$livello]] == g1))
      cat(sprintf("   %s: %d accettazioni, data prevista dalla consegna rispettata nel %.1f%%\n",
                  nome, nrow(d), 100 * r$rispettata / r$con_data))
    }
  })
}
cat(if (errori) sprintf("\n%d ERRORI\n", errori) else "\nTutto ok\n")
