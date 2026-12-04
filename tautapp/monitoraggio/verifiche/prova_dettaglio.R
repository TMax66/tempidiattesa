# Prova del dettaglio (clic sulle righe delle tabelle aggregate, 03/12/2026):
# per ogni tabella cliccabile il numero di righe della finestra deve
# coincidere con il conteggio della riga cliccata.
# Uso (dalla radice del repository): Rscript tautapp/monitoraggio/verifiche/prova_dettaglio.R
suppressMessages({library(shiny); library(data.table)})
source("tautapp/monitoraggio/R/taut_funzioni.R")
testServer("tautapp/monitoraggio", {
  session$setInputs(periodo = c(DATA_MIN, DATA_CONSOLIDATA), ruolo = "accetta", livello = "dipartimento",
    livello_esegue = "nome_cdc", passo = "settimana", misura = "mediana", out_per = "nome_cdc", tipo_esami = "OUT",
    livello_prevista = "nome_cdc", dipartimento = NULL, cdc = NULL)
  mostra <- function(et) { x <- dettaglio()$righe; cat(sprintf("%-28s %6d righe  col: %s\n", et, nrow(x), paste(names(x), collapse=" | "))); }
  output$tabella_livello
  t <- tabelle$livello; print(t[1:2, 1:5])
  session$setInputs(tabella_livello_clic = list(riga = 1, colonna = 1)); mostra("livello dip IN")
  stopifnot(nrow(dettaglio()$righe) == t$accettazioni_IN[1])
  session$setInputs(tabella_livello_clic = list(riga = 1, colonna = 6)); mostra("livello dip OUT")
  session$setInputs(livello = "nome_cdc"); output$tabella_livello; t <- tabelle$livello
  session$setInputs(tabella_livello_clic = list(riga = 2, colonna = 0)); mostra(paste("cdc tutto", t$gruppo[2]))
  stopifnot(nrow(dettaglio()$righe) == t$accettazioni_IN[2] + t$accettazioni_OUT[2])
  print(head(dettaglio()$righe, 3))
  # date e giorni coerenti (03/12/2026): ogni tratto ricalcolato dalle sue date
  r <- dettaglio()$righe
  gl <- function(a, b) giorni_lavorativi(r[[a]], r[[b]])
  stopifnot(all(gl("Accettazione", "Inizio analisi") == r$`Accettazione → inizio analisi (gg)`, na.rm = TRUE),
            all(gl("Inizio analisi", "Fine analisi") == r$`Analisi (gg)`, na.rm = TRUE),
            all(gl("Fine analisi", "Rapporto di prova") == r$`Fine analisi → RdP (gg)`, na.rm = TRUE),
            all(gl("Consegna", "Rapporto di prova") == r$`Attesa consegna → RdP (gg)`, na.rm = TRUE),
            all(gl("Consegna", "Ultimo invio") == r$`Consegna → ultimo invio (gg)`, na.rm = TRUE),
            all(gl("Rientro ultimo esame esterno", "Rapporto di prova") == r$`Rientro → RdP (gg)`, na.rm = TRUE))
  cat("date e giorni coerenti su", nrow(r), "accettazioni
")
  output$tabella_sportello; session$setInputs(tabella_sportello_clic = list(riga = 1, colonna = 4)); mostra("sportello")
  stopifnot(nrow(dettaglio()$righe) == tabelle$sportello$chiude[1])
  output$tabella_out_cdc; session$setInputs(tabella_out_cdc_clic = list(riga = 1, colonna = 1)); mostra("out_cdc")
  stopifnot(nrow(dettaglio()$righe) == tabelle$out_cdc$accettazioni[1])
  session$setInputs(out_per = "erogante"); output$tabella_out_cdc; session$setInputs(tabella_out_cdc_clic = list(riga = 1, colonna = 1)); mostra("out_cdc erogante")
  stopifnot(nrow(dettaglio()$righe) == tabelle$out_cdc$accettazioni[1])
  output$tabella_esami; session$setInputs(tabella_esami_clic = list(riga = 3, colonna = 2)); mostra("esami OUT")
  stopifnot(nrow(dettaglio()$righe) == tabelle$esami$accettazioni[3])
  session$setInputs(ruolo = "esegue")
  output$tabella_livello_esegue; session$setInputs(tabella_livello_esegue_clic = list(riga = 1, colonna = 1)); mostra("esegue livello")
  stopifnot(nrow(dettaglio()$righe) == tabelle$livello_esegue$esami[1])
  print(head(dettaglio()$righe, 3))
  r <- dettaglio()$righe
  stopifnot(all(giorni_lavorativi(r$`Presa in carico`, r$`Fine analisi`) == r$`Presa in carico → fine analisi (gg)`, na.rm = TRUE),
            all(giorni_lavorativi(r$Invio, r$`Presa in carico`) == r$`Trasferimento (gg)`, na.rm = TRUE))
  cat("date e giorni coerenti su", nrow(r), "esami
")
  output$tabella_esegue_invianti; session$setInputs(tabella_esegue_invianti_clic = list(riga = 1, colonna = 1)); mostra("esegue invianti")
  stopifnot(nrow(dettaglio()$righe) == tabelle$esegue_invianti$esami[1])
  output$tabella_esegue_esami; session$setInputs(tabella_esegue_esami_clic = list(riga = 2, colonna = 1)); mostra("esegue esami")
  stopifnot(nrow(dettaglio()$righe) == tabelle$esegue_esami$esami[2])
  session$setInputs(ruolo = "accetta")
  output$tabella_prevista_livello; session$setInputs(tabella_prevista_livello_clic = list(riga = 1, colonna = 1))
  cat("filtro:", filtro_prevista()$etichetta, "\n"); output$tabella_prevista_acc; output$filtro_prevista_nota
  output$tabella_prevista_esami; session$setInputs(tabella_prevista_esami_clic = list(riga = 1, colonna = 1)); cat("filtro:", filtro_prevista()$etichetta, "\n")
  session$setInputs(togli_filtro_prevista = 1); stopifnot(is.null(filtro_prevista()))
  output$tabella_dettaglio; f <- output$scarica_dettaglio; cat(readLines(f, 3, encoding="UTF-8"), sep="
")
  cat("tutto ok\n")
})
