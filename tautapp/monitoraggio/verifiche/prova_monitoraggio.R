# Esercita tutti gli output dell'app di monitoraggio senza browser e
# confronta i numeri principali con un calcolo indipendente.
# Uso (dalla radice del repository): Rscript prova_monitoraggio.R
# Versione del 27/11/2026: filtro Ruolo, sportelli di reparto, nessuna
# soglia, pagina Andamento non mostrata (i suoi output restano provati).
# Sera del 27/11/2026: pagina Andamento di nuovo mostrata, con la carta di
# controllo sulla quota entro la soglia proposta (scenari "carta_*").
suppressMessages({library(shiny); library(data.table)})
options(width = 220)

USCITE <- c("avviso_provvisori", "avviso_selezione", "spiega_ruolo",
            "box_sintesi", "grafico_distribuzione", "tabella_livello",
            "box_sintesi_esegue", "grafico_distribuzione_esegue", "tabella_livello_esegue",
            "titolo_andamento", "grafico_andamento", "nota_andamento", "tabella_andamento",
            "grafico_fasi", "tabella_fasi", "nota_consegna", "grafico_consegna", "tabella_consegna",
            "nota_in", "grafico_fasi_in", "tabella_fasi_in",
            "nota_sportello", "tabella_sportello",
            "nota_out_chiusura", "tabella_out_chiusura", "nota_out", "grafico_fasi_out", "tabella_fasi_out", "tabella_out_cdc", "tabella_esami",
            "nota_esegue", "grafico_fasi_esegue", "tabella_fasi_esegue", "tabella_esegue_invianti", "tabella_esegue_esami",
            "tabella_ruoli", "testo_metodo", "tabella_meta_acc", "tabella_meta_escl", "tabella_meta_inizio")

testo <- function(x) {
  x <- tryCatch(x, error = function(e) paste("(messaggio)", conditionMessage(e)))
  if (is.list(x) && !is.null(x$html)) x <- x$html
  x <- gsub("<[^>]+>", " ", paste(as.character(x), collapse = " "))
  trimws(gsub("\\s+", " ", x))
}

testServer("tautapp/monitoraggio", {
  base <- list(periodo = c(DATA_MIN, DATA_CONSOLIDATA), ruolo = "accetta", livello = "nome_cdc", livello_esegue = "nome_cdc",
               passo = "settimana", misura = "mediana", out_per = "nome_cdc", tipo_esami = "OUT")
  scenari <- list(
    predefinito = list(),
    tutto_il_periodo_mese = list(periodo = c(DATA_MIN, DATA_MAX), passo = "mese_data", misura = "p90", livello = "struttura_complessa"),
    bergamo = list(cdc = "6110", out_per = "erogante", tipo_esami = "IN"),
    sportello_chimica = list(cdc = "4500"),
    due_lab_stesso_sportello = list(cdc = c("4500", "4510"), livello = "dipartimento"),
    esegue_tutti = list(ruolo = "esegue", livello_esegue = "dipartimento"),
    esegue_diagnostica_molecolare = list(ruolo = "esegue", cdc = "4320"),
    esegue_dipartimento = list(ruolo = "esegue", dipartimento = sort(unique(DIPARTIMENTO_CDC))[1], livello_esegue = "struttura_complessa"),
    esegue_senza_ricevuti = list(ruolo = "esegue", cdc = "6130"),
    selezione_vuota = list(periodo = c(DATA_MIN, DATA_MIN - 1)),
    carta_istituto = list(misura = "entro_soglia"),
    carta_bergamo_settimana = list(cdc = "6110", misura = "entro_soglia"),
    carta_bergamo_mese_tutto = list(cdc = "6110", misura = "entro_soglia", passo = "mese_data", periodo = c(DATA_MIN, DATA_MAX)),
    carta_esegue = list(ruolo = "esegue", misura = "entro_soglia"),
    andamento_esegue_casi = list(ruolo = "esegue", cdc = "4320", misura = "casi", passo = "mese_data"),
    carta_vuota = list(misura = "entro_soglia", periodo = c(DATA_MIN, DATA_MIN - 1))
  )
  for (nome in names(scenari)) {
    args <- modifyList(c(base, list(dipartimento = NULL, cdc = NULL)), scenari[[nome]], keep.null = TRUE)
    do.call(session$setInputs, args)
    t0 <- proc.time()[["elapsed"]]
    esito <- vapply(USCITE, function(u) {
      r <- tryCatch({ output[[u]]; "ok" }, error = function(e) {
        if (inherits(e, "shiny.silent.error") || inherits(e, "validation")) paste("(messaggio)", conditionMessage(e)) else paste("ERRORE:", conditionMessage(e))
      })
      r
    }, character(1))
    cat(sprintf("\n=== Scenario %s: %s output, %.1f s, errori: %d\n", nome, length(esito), proc.time()[["elapsed"]] - t0, sum(grepl("^ERRORE", esito))))
    print(esito[esito != "ok"])
    cat("-- avviso:", testo(output$avviso_selezione), "\n")
    if (nome %in% c("predefinito", "bergamo", "sportello_chimica")) {
      cat("-- sintesi:", testo(output$box_sintesi), "\n")
      cat("-- consegna:", testo(output$nota_consegna), "\n")
      cat("-- IN:", testo(output$nota_in), "\n")
      cat("-- OUT chi chiude:", testo(output$nota_out_chiusura), "\n"); cat(testo(output$tabella_out_chiusura), "\n")
      cat("-- OUT:", testo(output$nota_out), "\n")
      cat("-- fasi:\n"); cat(testo(output$tabella_fasi), "\n")
      cat("-- ha sportello:", !is.null(sportello_dati()), "\n")
    }
    if (nome == "sportello_chimica") {
      cat("-- sportello:", testo(output$nota_sportello), "\n")
      print(sportello_dati()[, .(cdc_accettante, lab, esami, acc_esegue, chiude, quota = round(quota, 1), mediana, p90, prog_inizio, analisi)])
    }
    if (grepl("^esegue", nome)) {
      cat("-- sintesi esegue:", testo(output$box_sintesi_esegue), "\n")
      cat("-- nota esegue:", testo(output$nota_esegue), "\n")
      cat("-- fasi esegue:", testo(output$tabella_fasi_esegue), "\n")
    }
    if (grepl("^carta_(istituto|bergamo_settimana|esegue)$", nome)) {
      cat("-- nota andamento:", testo(output$nota_andamento), "
")
      sc <- serie_carta()
      print(sc[, .(breve, periodo, casi, entro, quota = round(quota, 1), centro = round(centro, 1),
                   fattore = round(fattore, 2), inf = round(limite_inf, 1), sup = round(limite_sup, 1), segnale)])
      assign(paste0("CARTA_", nome), copy(sc), envir = globalenv())
    }
    if (nome == "predefinito") {
      cat("-- metodo:\n", testo(output$tabella_meta_acc), "\n", testo(output$tabella_meta_escl), "\n", testo(output$tabella_meta_inizio), "\n")
      assign("PERIODO", c(DATA_MIN, DATA_CONSOLIDATA), envir = globalenv())
    }
  }
})

cat("\n\n=== Calcolo indipendente dalle tabelle (quantile() di R, nessuna funzione dell'app)\n")
q <- function(x, p) as.numeric(quantile(x, p, na.rm = TRUE))
a <- as.data.table(readRDS("tautapp/monitoraggio/dati/taut_accettazioni.rds"))
a <- a[flusso == "DARWIN" & valida == TRUE & nel_perimetro == TRUE & data_inizio >= PERIODO[1] & data_inizio <= PERIODO[2]]
f <- function(d) d[, .(accettazioni = .N, mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9)), by = tipo_accettazione][order(tipo_accettazione)]
cat("-- periodo predefinito\n"); print(f(a))
cat("-- Bergamo (6110)\n"); print(f(a[cdc_accettante == "6110"]))
cat("-- laboratorio 4500 = sportello 45CC\n"); print(f(a[cdc_accettante == "45CC"]))
cat("-- fasi medie (4 tratti)\n")
print(a[!is.na(vinc_gl_pre) & !is.na(vinc_gl_tecnica) & !is.na(vinc_gl_post),
        .(n = .N, consegna = round(mean(gl_consegna_acc), 1), pre = round(mean(vinc_gl_pre), 1), analisi = round(mean(vinc_gl_tecnica), 1),
          post = round(mean(vinc_gl_post), 1), attesa = round(mean(tempo_attesa), 1)), by = tipo_accettazione][order(tipo_accettazione)])
cat("-- OUT: chi chiude (periodo predefinito)\n")
print(a[tipo_accettazione == "OUT", .(accettazioni = .N, mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9)), by = out_chiusura][order(out_chiusura)])

cat("-- sportello 45CC: chi esegue (dagli esami, regola IN/OUT)\n")
e <- as.data.table(readRDS("tautapp/monitoraggio/dati/taut_esami.rds"))
s <- a[cdc_accettante == "45CC"]
es <- e[chiave %in% s$chiave & e_esame == TRUE]
es[, lab := ifelse(esame_out, "altre", cdc_erogante)]
s[, lab := ifelse(substr(vinc_cdc_erogante, 1, 2) == "45", vinc_cdc_erogante, "altre")]
r1 <- es[, .(esami = .N, acc_esegue = uniqueN(chiave), prog_inizio = q(gl_prog_inizio, .5), analisi = q(gl_tecnica, .5)), by = lab]
r2 <- s[, .(chiude = .N, mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9)), by = lab]
print(merge(r1, r2, by = "lab", all = TRUE)[order(-esami)])

cat("-- proposta di target (soglie 2026 della sessione Metodo, accettazioni ed esami consolidati)\n")
cs <- "tautapp/metodo-target/dati"
if (file.exists(file.path(cs, "taut_soglie_accettazioni_2026.rds"))) {
  sa <- as.data.table(readRDS(file.path(cs, "taut_soglie_accettazioni_2026.rds")))
  se <- as.data.table(readRDS(file.path(cs, "taut_soglie_esami_eseguiti_2026.rds")))
  sm <- readRDS(file.path(cs, "taut_soglie_meta_2026.rds"))
  b <- merge(a, sa[, .(chiave, soglia_attesa, soglia_interni, gl_invio)], by = "chiave", all.x = TRUE)
  pc <- function(x) round(100 * mean(x, na.rm = TRUE), 1)
  for (x in list(list("Istituto", b), list("Bergamo", b[cdc_accettante == "6110"]), list("sportello 45CC", b[cdc_accettante == "45CC"]))) {
    i <- x[[2]][tipo_accettazione == "IN"]; o <- x[[2]][tipo_accettazione == "OUT"]; pa <- o[out_chiusura == "interno in parallelo"]
    cat(x[[1]], ": IN entro", pc(i$tempo_attesa <= i$soglia_attesa), " invio", pc(o$gl_invio <= sm$soglia_invio),
        " RdP", pc(o$gl_fine_esterni_rdp <= sm$soglia_rdp_dopo_esterni), " OUT intera", pc(o$tempo_attesa <= o$soglia_attesa),
        " parallelo", pc(pa$tempo_attesa <= pa$soglia_interni), "\n")
  }
  rr <- as.data.table(readRDS("tautapp/monitoraggio/dati/taut_esami_ricevuti.rds"))[chiave %in% a$chiave]
  rr <- merge(rr, se[, .(nome_prodotto, soglia_esecuzione)], by = "nome_prodotto", all.x = TRUE)
  cat("-- carta di controllo, Bergamo IN e invio per settimana (ricalcolo con data.table, consolidati)
")
  bb <- b[cdc_accettante == "6110" & data_inizio <= DATA_CONSOLIDATA]
  bb[, settimana := data_inizio - ((as.integer(data_inizio) + 3L) %% 7L)]
  ind <- rbind(
    bb[tipo_accettazione == "IN" & !is.na(soglia_attesa), .(tratto = "IN", casi = .N, entro = sum(tempo_attesa <= soglia_attesa)), by = .(periodo = settimana)],
    bb[tipo_accettazione == "OUT" & !is.na(gl_invio), .(tratto = "OUT: consegna", casi = .N, entro = sum(gl_invio <= sm$soglia_invio)), by = .(periodo = settimana)],
    bb[tipo_accettazione == "OUT" & !is.na(gl_fine_esterni_rdp), .(tratto = "OUT: rientro", casi = .N, entro = sum(gl_fine_esterni_rdp <= sm$soglia_rdp_dopo_esterni)), by = .(periodo = settimana)])
  ind[, prov := periodo > DATA_CONSOLIDATA - 6]
  ind[, centro := 100 * sum(entro[!prov]) / sum(casi[!prov]), by = tratto]
  ind[, quota := 100 * entro / casi]
  setorder(ind, tratto, periodo)
  # carta p' di Laney, fattore minimo 1, sui periodi interi con almeno 30 casi
  ind[, z := (quota - centro) / sqrt(centro * (100 - centro) / casi)]
  ind[, fatt := { u <- !prov & casi >= 30; if (sum(u) < 3) 1 else max(1, median(abs(diff(z[u]))) / 0.954) }, by = tratto]
  ind[, inf := pmax(0, centro - 3 * sqrt(centro * (100 - centro) / casi) * fatt)]
  app <- CARTA_carta_bergamo_settimana[, .(tratto = as.character(tratto), periodo, casi_app = casi, entro_app = entro, centro_app = centro, inf_app = limite_inf)]
  app[, tratto := ifelse(grepl("^IN", tratto), "IN", ifelse(grepl("invio", tratto), "OUT: consegna", "OUT: rientro"))]
  cf <- merge(ind, app, by = c("tratto", "periodo"), all = TRUE)
  cat("righe", nrow(cf), " differenze casi", cf[casi != casi_app | is.na(casi_app), .N], " entro", cf[entro != entro_app | is.na(entro_app), .N],
      " centro max scarto", max(abs(cf$centro - cf$centro_app)), " limite inf max scarto (casi >= 30, non provvisori)",
      max(abs(cf[casi >= 30 & !prov]$inf - cf[casi >= 30 & !prov]$inf_app)), "
")
  cat("esegue tutti: entro", pc(rr$gl_carico_fine <= rr$soglia_esecuzione), " 4320:", pc(rr[cdc_erogante == "4320"]$gl_carico_fine <= rr[cdc_erogante == "4320"]$soglia_esecuzione), "\n")
}

cat("-- esegue per altri: 4320 e tutti (presa in carico -> fine analisi)\n")
ric <- as.data.table(readRDS("tautapp/monitoraggio/dati/taut_esami_ricevuti.rds"))[chiave %in% a$chiave]
for (x in list(list("4320", ric[cdc_erogante == "4320"]), list("tutti", ric))) {
  d <- x[[2]]
  cat(x[[1]], ": esami", nrow(d), " misurati", sum(!is.na(d$gl_carico_fine)), " mediana", q(d$gl_carico_fine, .5), " p90", q(d$gl_carico_fine, .9),
      " trasferimento medio", round(mean(d$gl_invio_carico[complete.cases(d[, .(gl_invio_carico, gl_carico_inizio, gl_tecnica)])]), 2), "\n")
}
