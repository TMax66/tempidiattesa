function(input, output, session) {

  # --- Filtri: dipartimento -> centro di costo, ruolo -----------------------
  # Decisioni del 27/11/2026: nessuna soglia; il centro di costo si
  # sceglie fra i laboratori (gli sportelli di reparto seguono i loro
  # laboratori, vedi global.R); il ruolo decide che cosa si misura:
  #   accetta  accettazioni registrate dal centro (o dal suo sportello):
  #            attesa dell'utente dalla consegna al Rapporto di Prova;
  #   esegue   esami eseguiti su campioni accettati da altre strutture:
  #            tratto dalla presa in carico alla fine dell'analisi.

  observe({
    updateSelectizeInput(session, "dipartimento",
                         choices = sort(unique(DIPARTIMENTO_CDC)),
                         selected = isolate(input$dipartimento))
  })

  observe({
    scelte <- SCELTE_CDC
    if (length(input$dipartimento)) scelte <- scelte[DIPARTIMENTO_CDC[scelte] %in% input$dipartimento]
    updateSelectizeInput(session, "cdc", choices = scelte,
                         selected = intersect(isolate(input$cdc), scelte))
  })

  ruolo <- reactive(if (identical(input$ruolo, "esegue")) "esegue" else "accetta")

  output$spiega_ruolo <- renderUI({
    helpText(if (ruolo() == "accetta") {
      "Accettazioni registrate dal centro di costo (per i laboratori dei reparti di sede, dallo sportello del reparto): attesa dell'utente dalla consegna al Rapporto di Prova."
    } else {
      "Esami eseguiti dal centro di costo su campioni accettati da altre strutture: tempo dalla presa in carico alla fine dell'analisi."
    })
  })

  periodo <- reactive({
    req(input$periodo[1], input$periodo[2])
    input$periodo
  })

  # Accettazioni della selezione (ruolo "accetta"). Una sola copia per
  # tutti i filtri; se la selezione comprende tutto si usa la tabella
  # così com'è. Chi usa dati() non deve modificarla sul posto (niente :=
  # senza copy()).
  dati <- reactive({
    p <- periodo()
    ok <- acc$data_inizio >= p[1] & acc$data_inizio <= p[2]
    if (length(input$dipartimento)) ok <- ok & acc$dipartimento %in% input$dipartimento
    if (length(input$cdc)) ok <- ok & acc$cdc_accettante %in% accettanti_di(input$cdc)
    if (all(ok)) acc else acc[ok]
  })

  # Esami eseguiti per altre strutture (ruolo "esegue")
  dati_esegue <- reactive({
    p <- periodo()
    ok <- ricevuti$data_inizio >= p[1] & ricevuti$data_inizio <= p[2]
    if (length(input$dipartimento)) ok <- ok & ricevuti$dipartimento_erogante %in% input$dipartimento
    if (length(input$cdc)) ok <- ok & ricevuti$cdc_erogante %in% input$cdc
    ricevuti[ok]
  })

  include_provvisori <- reactive(periodo()[2] > DATA_CONSOLIDATA)

  # --- Quadro generale -------------------------------------------------

  output$avviso_provvisori <- renderUI({
    if (!include_provvisori()) return(NULL)
    div(class = "alert alert-warning",
        sprintf("Il periodo selezionato comprende campioni consegnati dopo il %s: sono dati provvisori. Mancano le accettazioni non ancora chiuse, quindi i tempi risultano più brevi del reale.",
                data_it(DATA_CONSOLIDATA)))
  })

  # Avvisi sulla selezione: sportelli compresi, attività nell'altro ruolo
  output$avviso_selezione <- renderUI({
    sel <- input$cdc
    if (!length(sel)) return(NULL)
    note <- list()
    if (ruolo() == "accetta") {
      sp <- unique(unname(SPORTELLO_DI[intersect(sel, names(SPORTELLO_DI))]))
      if (length(sp)) {
        note <- c(note, list(sprintf(
          "La selezione comprende le accettazioni di %s, che registra i campioni per i laboratori del reparto. Le accettazioni sono intere, non divise fra laboratori: la pagina Fasi mostra quale laboratorio ne esegue gli esami.",
          paste(nome_cdc_da_codice(sp), collapse = ", "))))
      }
      altri <- sum(dati_esegue()$cdc_erogante %in% sel)
      if (altri > 0) {
        note <- c(note, list(sprintf(
          "Nel periodo i centri selezionati eseguono anche %s esami su campioni accettati da altre strutture: si vedono con il ruolo \"Esegue esami per altre strutture\".",
          num(altri))))
      }
    } else {
      sp <- unique(unname(SPORTELLO_DI[intersect(sel, names(SPORTELLO_DI))]))
      if (length(sp)) {
        note <- c(note, list(
          "Gli esami eseguiti per lo sportello del proprio reparto non sono \"per altre strutture\": sono accettazioni IN del reparto e si vedono con il ruolo \"Accetta i campioni\", nella pagina Fasi."))
      }
    }
    if (!length(note)) return(NULL)
    div(class = "alert alert-info", lapply(note, function(n) div(n)))
  })

  # Indicatori di sintesi nello stile PRISMA / COGE: riquadri bianchi
  # con il colore della serie sul bordo superiore.
  riquadro <- function(titolo, valore) {
    div(div(class = "t", titolo), div(class = "v", valore))
  }

  gruppo_riquadri <- function(colore, titolo, sottotitolo, voci, extra = NULL) {
    div(class = "gruppo-kpi", style = paste0("--c:", colore),
        div(class = "titolo-gruppo", tags$i(class = "tacca"), titolo, tags$small(sottotitolo)),
        div(class = if (is.null(extra)) "kpi" else "kpi con-target",
            lapply(names(voci), function(n) riquadro(n, voci[[n]])),
            extra))
  }

  # --- Proposta di target (dati 2026, vedi global.R) ---------------------
  # Quote sulle sole accettazioni (o esami) consolidate e con soglia;
  # livello solo con almeno MIN_CASI_LIVELLO casi.
  livello_target <- function(quota, n) {
    fifelse(n < MIN_CASI_LIVELLO, "Casi insufficienti",
            fifelse(quota >= 95, "Oltre l'obiettivo", fifelse(quota >= 90, "Obiettivo raggiunto",
                                                      fifelse(quota >= 85, "Vicino all'obiettivo", "Sotto l'obiettivo"))))
  }
  CLASSE_LIVELLO <- c(`Oltre l'obiettivo` = "ok", `Obiettivo raggiunto` = "ok", `Vicino all'obiettivo` = "at", `Sotto l'obiettivo` = "no", `Casi insufficienti` = "na")
  badge <- function(l) span(class = paste("liv", CLASSE_LIVELLO[[l]]), l)
  quota_entro <- function(tempo, soglia) {
    soglia <- rep_len(soglia, length(tempo))
    ok <- !is.na(tempo) & !is.na(soglia)
    n <- sum(ok)
    list(n = n, entro = sum(tempo[ok] <= soglia[ok]), quota = if (n) 100 * mean(tempo[ok] <= soglia[ok]) else NA_real_)
  }
  consolidate <- function(d) d[d$data_inizio <= DATA_CONSOLIDATA]
  valore_livello <- function(q) {
    if (q$n == 0) return(span(class = "text-muted", "–"))
    span(tags$b(perc(q$quota)), " ", badge(livello_target(q$quota, q$n)))
  }
  # stessa cosa in HTML, per le tabelle
  html_livello <- function(entro, n) {
    q <- 100 * entro / n
    l <- livello_target(q, n)
    fifelse(n == 0, "–", sprintf('%s <span class="liv %s">%s</span>', perc(q), CLASSE_LIVELLO[l], l))
  }

  riga_riquadri <- function(riep, tipo, sottotitolo, extra = NULL) {
    r <- riep[tipo_accettazione == tipo]
    if (nrow(r) == 0 || r$accettazioni == 0) {
      return(div(class = "alert alert-secondary", paste("Nessuna accettazione", tipo, "nella selezione.")))
    }
    gruppo_riquadri(COLORI_TIPO[[tipo]], tipo, sottotitolo, list(
      `Accettazioni` = num(r$accettazioni),
      `Mediana (giorni lav.)` = num(r$mediana, 1),
      `90° percentile (giorni lav.)` = num(r$p90, 1)
    ), extra)
  }

  target_in <- function(dc) {
    i <- dc[dc$tipo_accettazione == "IN"]
    q <- quota_entro(i$tempo_attesa, i$soglia_attesa)
    div(class = "target",
        div(class = "t", "Attesa entro la soglia dell'accettazione · proposta"),
        div(class = "riga", span(class = "v", if (q$n) perc(q$quota) else "–"),
            if (q$n) badge(livello_target(q$quota, q$n))),
        div(class = "nota", {
          ms <- quant(i$soglia_attesa, 0.5)
          sprintf("Soglia secondo gli esami richiesti (mediana %s %s) · %s accettazioni consolidate",
                  num(ms), if (isTRUE(ms == 1)) "giorno" else "giorni", num(q$n))
        }))
  }

  target_out <- function(dc) {
    o <- dc[dc$tipo_accettazione == "OUT"]
    inv <- quota_entro(o$gl_invio, SOGLIA_INVIO)
    rdp <- quota_entro(o$gl_fine_esterni_rdp, SOGLIA_RDP)
    rete <- quota_entro(o$tempo_attesa, o$soglia_attesa)
    div(class = "target",
        div(class = "riga", span(class = "lab", sprintf("Consegna → invio entro %s giorni", SOGLIA_INVIO)), valore_livello(inv)),
        div(class = "riga", span(class = "lab", sprintf("Rientro del risultato → RdP entro %s giorni", SOGLIA_RDP)), valore_livello(rdp)),
        div(class = "riga sotto", span(class = "lab", "Attesa intera entro soglia · esito di rete, non attribuito"),
            span(class = "text-muted", if (rete$n) perc(rete$quota) else "–")))
  }

  output$box_sintesi <- renderUI({
    d <- dati()
    riep <- riepilogo(d, per = "tipo_accettazione")
    dc <- if (HA_SOGLIE) consolidate(d) else NULL
    tagList(
      riga_riquadri(riep, "IN", "la struttura che accetta governa tutta l'attesa",
                    if (HA_SOGLIE) target_in(dc)),
      riga_riquadri(riep, "OUT", "almeno un esame eseguito da un'altra struttura: chi accetta governa due tratti",
                    if (HA_SOGLIE) target_out(dc))
    )
  })

  output$grafico_distribuzione <- renderPlot({
    d <- dati()
    validate(need(nrow(d) > 0, "Nessuna accettazione nella selezione."))
    g <- d[, .(n = .N), by = .(tipo_accettazione, giorni = pmin(tempo_attesa, 16L))]
    g[, quota := 100 * n / sum(n), by = tipo_accettazione]
    ggplot(g, aes(giorni, quota, fill = tipo_accettazione)) +
      geom_col(width = 0.8) +
      facet_wrap(~tipo_accettazione, ncol = 2) +
      scale_fill_manual(values = COLORI_TIPO, guide = "none") +
      scale_x_continuous(breaks = 0:16, labels = c(0:15, "16+")) +
      labs(x = "Giorni lavorativi di attesa", y = "% delle accettazioni") +
      tema_grafici
  })

  output$tabella_livello <- renderDT({
    d <- dati()
    validate(need(nrow(d) > 0, "Nessuna accettazione nella selezione."))
    liv <- input$livello
    r <- riepilogo(d, per = c(liv, "tipo_accettazione"))
    setnames(r, liv, "gruppo")
    largo <- dcast(r, gruppo ~ tipo_accettazione, value.var = c("accettazioni", "mediana", "p90"))
    for (col in c("accettazioni_IN", "accettazioni_OUT")) {
      if (!col %in% names(largo)) largo[, (col) := 0L]
      largo[is.na(get(col)), (col) := 0L]
    }
    for (col in c("mediana_IN", "p90_IN", "mediana_OUT", "p90_OUT")) {
      if (!col %in% names(largo)) largo[, (col) := NA_real_]
    }
    largo[, quota_out := 100 * accettazioni_OUT / (accettazioni_IN + accettazioni_OUT)]
    largo <- largo[order(-(accettazioni_IN + accettazioni_OUT)),
                   .(gruppo, accettazioni_IN, mediana_IN, p90_IN,
                     accettazioni_OUT, mediana_OUT, p90_OUT, quota_out)]
    nomi <- c(names(LIVELLI)[LIVELLI == liv],
              "IN: accettazioni", "IN: mediana", "IN: 90° perc.",
              "OUT: accettazioni", "OUT: mediana", "OUT: 90° perc.",
              "Quota OUT (%)")
    if (HA_SOGLIE) {
      # proposta di target: sulle accettazioni consolidate, una sola
      # aggregazione per tutta la tabella
      dc <- consolidate(d)
      e_in <- dc$tipo_accettazione == "IN" & !is.na(dc$soglia_attesa)
      e_inv <- dc$tipo_accettazione == "OUT" & !is.na(dc$gl_invio)
      e_rdp <- dc$tipo_accettazione == "OUT" & !is.na(dc$gl_fine_esterni_rdp)
      g <- dc[[liv]]
      somma <- function(x) { s <- rowsum(as.numeric(x), g); setNames(s[, 1], rownames(s)) }
      n_in <- somma(e_in); ok_in <- somma(e_in & dc$tempo_attesa <= dc$soglia_attesa)
      n_inv <- somma(e_inv); ok_inv <- somma(e_inv & dc$gl_invio <= SOGLIA_INVIO)
      n_rdp <- somma(e_rdp); ok_rdp <- somma(e_rdp & dc$gl_fine_esterni_rdp <= SOGLIA_RDP)
      prendi <- function(v) { x <- unname(v[largo$gruppo]); x[is.na(x)] <- 0; x }
      largo[, target_in := html_livello(prendi(ok_in), prendi(n_in))]
      largo[, target_invio := html_livello(prendi(ok_inv), prendi(n_inv))]
      largo[, target_rdp := html_livello(prendi(ok_rdp), prendi(n_rdp))]
      setcolorder(largo, c("gruppo", "accettazioni_IN", "mediana_IN", "p90_IN", "target_in",
                           "accettazioni_OUT", "mediana_OUT", "p90_OUT", "quota_out", "target_invio", "target_rdp"))
      nomi <- c(nomi[1:4], "IN: entro soglia (proposta)", nomi[5:8],
                sprintf("OUT: invio entro %s gg", SOGLIA_INVIO), sprintf("OUT: RdP entro %s gg dal rientro", SOGLIA_RDP))
    }
    datatable(
      largo, rownames = FALSE, escape = FALSE, colnames = nomi,
      options = list(pageLength = 25, dom = "ftp", language = list(search = "Cerca:"))
    ) |>
      formatRound(c("mediana_IN", "p90_IN", "mediana_OUT", "p90_OUT", "quota_out"), 1, dec.mark = ",") |>
      formatRound(c("accettazioni_IN", "accettazioni_OUT"), 0, mark = ".", dec.mark = ",")
  })

  # Ruolo "esegue"

  output$box_sintesi_esegue <- renderUI({
    e <- dati_esegue()
    if (nrow(e) == 0) return(div(class = "alert alert-secondary", "Nessun esame eseguito per altre strutture nella selezione."))
    misurati <- sum(!is.na(e$gl_carico_fine))
    extra <- NULL
    if (HA_SOGLIE) {
      ec <- consolidate(e)
      q <- quota_entro(ec$gl_carico_fine, ec$soglia_esecuzione)
      senza <- if (nrow(ec)) 100 * mean(is.na(ec$soglia_esecuzione)) else NA_real_
      extra <- div(class = "target",
                   div(class = "t", "Esami entro la soglia dell'esame · proposta"),
                   div(class = "riga", span(class = "v", if (q$n) perc(q$quota) else "–"),
                       if (q$n) badge(livello_target(q$quota, q$n))),
                   div(class = "nota", sprintf("%s esami consolidati con soglia; senza soglia (esame con meno di 30 casi dal 27/07/2026): %s. Trasferimento: riferimento di Istituto %s giorni, solo informativo.",
                                               num(q$n), perc(senza), RIFERIMENTO_TRASFERIMENTO)))
    }
    gruppo_riquadri(COLORE_ESEGUE, "Esegue per altre strutture",
                    sprintf("dalla presa in carico alla fine dell'analisi (misurati %s esami su %s)", num(misurati), num(nrow(e))),
                    list(
                      `Esami ricevuti` = num(nrow(e)),
                      `Mediana (giorni lav.)` = num(quant(e$gl_carico_fine, 0.5), 1),
                      `90° percentile (giorni lav.)` = num(quant(e$gl_carico_fine, 0.9), 1)
                    ), extra)
  })

  output$grafico_distribuzione_esegue <- renderPlot({
    x <- dati_esegue()$gl_carico_fine
    x <- x[!is.na(x)]
    validate(need(length(x) > 0, "Nessun esame con la data di presa in carico nella selezione."))
    conteggi <- tabulate(pmin(pmax(x, 0L), 16L) + 1L, 17)
    g <- data.frame(giorni = 0:16, quota = 100 * conteggi / sum(conteggi))
    ggplot(g, aes(giorni, quota)) +
      geom_col(width = 0.8, fill = COLORE_ESEGUE) +
      scale_x_continuous(breaks = 0:16, labels = c(0:15, "16+")) +
      labs(x = "Giorni lavorativi dalla presa in carico alla fine dell'analisi", y = "% degli esami") +
      tema_grafici
  })

  LIVELLI_EROGANTE <- c(dipartimento = "dipartimento_erogante", struttura_complessa = "struttura_erogante",
                        nome_cdc = "nome_erogante")

  output$tabella_livello_esegue <- renderDT({
    e <- dati_esegue()
    validate(need(nrow(e) > 0, "Nessun esame eseguito per altre strutture nella selezione."))
    liv <- LIVELLI_EROGANTE[[input$livello_esegue]]
    tot <- quantili_lista(e[, c(liv, "gl_carico_fine"), with = FALSE][, n := 1L], "n", liv)
    cf <- quantili_lista(e, "gl_carico_fine", liv, c(mediana = 0.5, p90 = 0.9))
    tr <- quantili_lista(e, "gl_invio_carico", liv, c(trasf = 0.5))
    r <- data.table(gruppo = tot[[liv]], esami = tot$casi)
    r[, misurati := cf$casi[match(gruppo, cf[[liv]])]]
    r[, mediana := cf$mediana[match(gruppo, cf[[liv]])]]
    r[, p90 := cf$p90[match(gruppo, cf[[liv]])]]
    r[, trasferimento := tr$trasf[match(gruppo, tr[[liv]])]]
    r[is.na(misurati), misurati := 0L]
    r <- r[order(-esami)]
    nomi <- c(names(LIVELLI)[LIVELLI == input$livello_esegue], "Esami ricevuti", "con presa in carico",
              "Carico → fine analisi: mediana", "Carico → fine analisi: 90° perc.", "Trasferimento: mediana")
    if (HA_SOGLIE) {
      ec <- consolidate(e)
      ok <- !is.na(ec$gl_carico_fine) & !is.na(ec$soglia_esecuzione)
      g <- ec[[liv]]
      somma <- function(x) { s <- rowsum(as.numeric(x), g); setNames(s[, 1], rownames(s)) }
      n <- somma(ok); entro <- somma(ok & ec$gl_carico_fine <= ec$soglia_esecuzione)
      prendi <- function(v) { x <- unname(v[r$gruppo]); x[is.na(x)] <- 0; x }
      r[, target := html_livello(prendi(entro), prendi(n))]
      nomi <- c(nomi, "Entro la soglia dell'esame (proposta)")
    }
    datatable(
      r, rownames = FALSE, escape = FALSE, colnames = nomi,
      options = list(pageLength = 25, dom = "ftp", language = list(search = "Cerca:"))
    ) |>
      formatRound(c("mediana", "p90", "trasferimento"), 1, dec.mark = ",") |>
      formatRound(c("esami", "misurati"), 0, mark = ".", dec.mark = ",")
  })

  # --- Andamento ---------------------------------------------------------
  # Due letture della stessa serie per periodo di consegna:
  #  - descrittiva (mediana, 90° percentile, numero di casi): con il ruolo
  #    "accetta" per IN e OUT, con il ruolo "esegue" sul tratto presa in
  #    carico -> fine analisi;
  #  - carta di controllo per proporzioni (carta p) sulla quota entro la
  #    soglia proposta, un pannello per tratto governato. Solo periodi
  #    consolidati; linea centrale = quota complessiva della selezione sui
  #    periodi interi; limiti a tre errori standard, calcolati solo con
  #    almeno MIN_CASI_LIVELLO casi nel periodo.

  passo <- reactive(if (identical(input$passo, "mese_data")) "mese_data" else "settimana")
  carta_attiva <- reactive(HA_SOGLIE && identical(input$misura, "entro_soglia"))
  # periodo provvisorio: contiene giorni dopo la data di consolidamento
  provvisorio_da <- reactive(DATA_CONSOLIDATA - if (passo() == "mese_data") 27 else 6)

  COLORI_TRATTO <- c(COLORI_TIPO, Esegue = COLORE_ESEGUE)

  serie <- reactive({
    p <- passo()
    if (ruolo() == "accetta") {
      d <- dati()
      validate(need(nrow(d) > 0, "Nessuna accettazione nella selezione."))
      s <- riepilogo(d, per = c(p, "tipo_accettazione"))
      setnames(s, c(p, "tipo_accettazione", "accettazioni"), c("periodo", "tratto", "casi"))
      s[, colore := tratto]
    } else {
      e <- dati_esegue()
      validate(need(nrow(e) > 0, "Nessun esame eseguito per altre strutture nella selezione."))
      tot <- quantili_lista(e[, c(p, "gl_carico_fine"), with = FALSE][, n := 1L], "n", p)
      cf <- quantili_lista(e, "gl_carico_fine", p, c(mediana = 0.5, p90 = 0.9))
      s <- data.table(periodo = tot[[p]], casi = tot$casi)
      s[, mediana := cf$mediana[match(periodo, cf[[p]])]]
      s[, p90 := cf$p90[match(periodo, cf[[p]])]]
      s[, `:=`(tratto = "Esegue per altre strutture: presa in carico → fine analisi", colore = "Esegue")]
    }
    s[, provvisorio := periodo > provvisorio_da()]
    setorder(s, tratto, periodo)
    s[]
  })

  # Casi con soglia ed entro soglia per periodo e tratto (solo consolidati)
  serie_carta <- reactive({
    req(HA_SOGLIE)
    p <- passo()
    if (ruolo() == "accetta") {
      d <- consolidate(dati())
      validate(need(nrow(d) > 0, "Nessuna accettazione consolidata nella selezione."))
      tratti <- list(
        list(nome = "IN: attesa intera entro la soglia dell'accettazione", breve = "IN", colore = "IN",
             ok = d$tipo_accettazione == "IN" & !is.na(d$soglia_attesa),
             entro = d$tempo_attesa <= d$soglia_attesa),
        list(nome = sprintf("OUT: consegna → invio entro %s giorni", SOGLIA_INVIO), breve = "OUT invio", colore = "OUT",
             ok = d$tipo_accettazione == "OUT" & !is.na(d$gl_invio),
             entro = d$gl_invio <= SOGLIA_INVIO),
        list(nome = sprintf("OUT: rientro del risultato → Rapporto di Prova entro %s giorni", SOGLIA_RDP), breve = "OUT RdP", colore = "OUT",
             ok = d$tipo_accettazione == "OUT" & !is.na(d$gl_fine_esterni_rdp),
             entro = d$gl_fine_esterni_rdp <= SOGLIA_RDP)
      )
    } else {
      d <- consolidate(dati_esegue())
      validate(need(nrow(d) > 0, "Nessun esame consolidato nella selezione."))
      tratti <- list(
        list(nome = "Esegue per altre strutture: presa in carico → fine analisi entro la soglia dell'esame", breve = "Esegue", colore = "Esegue",
             ok = !is.na(d$gl_carico_fine) & !is.na(d$soglia_esecuzione),
             entro = d$gl_carico_fine <= d$soglia_esecuzione)
      )
    }
    per <- d[[p]]
    s <- rbindlist(lapply(tratti, function(t) {
      if (!any(t$ok)) return(NULL)
      n <- rowsum(as.integer(t$ok), per)
      k <- rowsum(as.integer(t$ok & t$entro %in% TRUE), per)
      data.table(tratto = t$nome, breve = t$breve, colore = t$colore, periodo = as.Date(rownames(n)), casi = n[, 1], entro = k[, 1])
    }))
    validate(need(nrow(s) > 0 && sum(s$casi) > 0, "Nessun caso con soglia nella selezione."))
    s <- s[casi > 0]
    s[, tratto := factor(tratto, levels = unique(vapply(tratti, `[[`, "", "nome")))]
    setorder(s, tratto, periodo)
    s[, quota := 100 * entro / casi]
    s[, provvisorio := periodo > provvisorio_da()]
    # linea centrale per tratto, sui periodi interi (base R: niente by)
    base <- !s$provvisorio
    num_c <- tapply(s$entro[base], s$tratto[base], sum)
    den_c <- tapply(s$casi[base], s$tratto[base], sum)
    s[, centro := 100 * as.numeric(num_c[as.character(tratto)] / den_c[as.character(tratto)])]
    es <- sqrt(s$centro * (100 - s$centro) / s$casi)
    calcola <- !s$provvisorio & s$casi >= MIN_CASI_LIVELLO
    # Correzione di Laney (carta p'): con molti casi per periodo i limiti
    # binomiali sono troppo stretti, perché la quota varia anche per la
    # diversa composizione di laboratori ed esami. Il fattore è la
    # dispersione dei punteggi z fra periodi consecutivi, stimata con la
    # mediana dei range mobili / 0,954 (robusta: un solo periodo anomalo
    # non allarga i limiti fino a nascondere sé stesso); si usa solo per
    # allargare (minimo 1), quindi con pochi casi resta la carta p classica.
    z <- (s$quota - s$centro) / es
    fattore <- vapply(split(seq_len(nrow(s)), s$tratto), function(i) {
      i <- i[calcola[i]]
      if (length(i) < 3) return(1)
      max(1, median(abs(diff(z[i]))) / 0.954)
    }, numeric(1))
    s[, fattore := as.numeric(fattore[as.character(tratto)])]
    s[, limite_inf := fifelse(calcola, pmax(0, centro - 3 * es * fattore), NA_real_)]
    s[, limite_sup := fifelse(calcola, pmin(100, centro + 3 * es * fattore), NA_real_)]
    s[, segnale := fifelse(s$provvisorio, "provvisorio",
                   fifelse(!calcola, "casi insufficienti",
                   fifelse(quota < limite_inf, "sotto i limiti",
                   fifelse(quota > limite_sup, "sopra i limiti", ""))))]
    setorder(s, tratto, periodo)
    s[]
  })

  etichetta_misura <- reactive({
    if (carta_attiva()) return("Quota entro la soglia proposta, per tratto governato: carta di controllo (%)")
    tempo <- if (ruolo() == "accetta") "del tempo di attesa" else "del tempo dalla presa in carico alla fine dell'analisi"
    switch(input$misura,
           mediana = paste("Mediana", tempo, "(giorni lavorativi)"),
           p90 = paste("90° percentile", tempo, "(giorni lavorativi)"),
           casi = if (ruolo() == "accetta") "Numero di accettazioni" else "Numero di esami ricevuti",
           "")
  })

  output$titolo_andamento <- renderText(etichetta_misura())

  asse_x <- function(g) {
    g + (if (passo() == "mese_data") scale_x_date(date_labels = "%b %Y", date_breaks = "1 month")
         else scale_x_date(date_labels = "%d/%m", date_breaks = "2 weeks")) +
      labs(x = if (passo() == "mese_data") "Mese di consegna" else "Settimana di consegna (lunedì)", y = NULL)
  }
  area_provvisoria <- function(g, s) {
    if (!any(s$provvisorio)) return(g)
    mezzo <- if (passo() == "mese_data") 14 else 3
    g + annotate("rect", xmin = min(s$periodo[s$provvisorio]) - mezzo, xmax = max(s$periodo) + mezzo,
                 ymin = -Inf, ymax = Inf, fill = "grey60", alpha = 0.18)
  }

  output$grafico_andamento <- renderPlot({
    if (carta_attiva()) {
      s <- serie_carta()
      rif <- data.frame(y = c(95, 90), etichetta = c("Oltre l'obiettivo 95%", "Obiettivo 90%"))
      y_min <- floor(min(c(s$quota[!s$provvisorio], s$limite_inf, 85), na.rm = TRUE) / 5) * 5
      g <- ggplot(s, aes(periodo, quota, colour = colore))
      g <- area_provvisoria(g, s)
      g <- g +
        geom_hline(data = rif, aes(yintercept = y), colour = "grey45", linetype = "dotted", linewidth = 0.5) +
        # etichette dei livelli a destra dei dati, in uno spazio aggiunto all'asse
        expand_limits(x = max(s$periodo) + if (passo() == "mese_data") 40 else 13) +
        geom_text(data = rif, aes(x = max(s$periodo) + if (passo() == "mese_data") 16 else 5, y = y, label = etichetta),
                  inherit.aes = FALSE, hjust = 0, vjust = 0.5, size = 3.2, colour = "grey35") +
        geom_ribbon(aes(ymin = limite_inf, ymax = limite_sup, fill = colore), alpha = 0.13, colour = NA) +
        geom_line(aes(y = centro), linetype = "dashed", linewidth = 0.6) +
        geom_line(linewidth = 0.9) +
        geom_point(aes(shape = casi >= MIN_CASI_LIVELLO), size = 2.2, fill = "white", stroke = 1) +
        geom_point(data = s[segnale %in% c("sotto i limiti", "sopra i limiti")], shape = 21, size = 5,
                   stroke = 1.2, fill = NA, colour = "black") +
        facet_wrap(~tratto, ncol = 1) +
        scale_shape_manual(values = c(`TRUE` = 16, `FALSE` = 21), guide = "none") +
        scale_colour_manual(values = COLORI_TRATTO, guide = "none") +
        scale_fill_manual(values = COLORI_TRATTO, guide = "none") +
        coord_cartesian(ylim = c(y_min, 100))
      return(asse_x(g) + tema_grafici)
    }
    s <- copy(serie())
    s[, valore := get(input$misura)]
    g <- ggplot(s, aes(periodo, valore, colour = colore))
    g <- area_provvisoria(g, s)
    g <- g +
      geom_line(linewidth = 0.9) +
      geom_point(size = 1.8) +
      facet_wrap(~tratto, ncol = 1, scales = if (input$misura == "casi") "free_y" else "fixed") +
      scale_colour_manual(values = COLORI_TRATTO, guide = "none")
    asse_x(g) + tema_grafici
  })

  output$nota_andamento <- renderUI({
    note <- list()
    if (carta_attiva()) {
      s <- serie_carta()
      centri <- unique(s[, .(breve, centro, fattore)])
      note <- c(note, list(
        "Carta di controllo per proporzioni (carta p). Ogni punto è la quota di casi del periodo chiusi entro la soglia proposta. La linea tratteggiata colorata è la quota complessiva della selezione nei periodi interi; la fascia sono i limiti a tre errori standard, che si allargano quando i casi sono pochi. Quando i casi sono molti (un dipartimento, l'Istituto) i limiti sono allargati con la correzione di Laney (carta p'), perché la quota varia anche per la diversa composizione di laboratori ed esami da un periodo all'altro. Un punto fuori dalla fascia (cerchiato) segnala un periodo che si discosta più di quanto spieghi il caso: è da guardare, non è un giudizio. Le linee punteggiate grigie sono i livelli della proposta: obiettivo 90%, oltre l'obiettivo 95%.",
        sprintf("Punti vuoti: periodi con meno di %s casi, senza limiti. Linea centrale: %s.", MIN_CASI_LIVELLO,
                paste(sprintf("%s %s%s", centri$breve, perc(centri$centro),
                      ifelse(centri$fattore >= 1.05, sprintf(" (limiti allargati di %s volte)", num(centri$fattore, 1)), "")), collapse = "; ")),
        "Lettura indicativa: la serie è breve e le soglie sono stimate sugli stessi dati del 2026."))
      fuori <- s[segnale %in% c("sotto i limiti", "sopra i limiti")]
      if (nrow(fuori)) {
        note <- c(note, list(tags$b(paste0("Periodi fuori dai limiti: ", paste(sprintf("%s, %s %s (%s, %s)",
          fuori$breve, if (passo() == "mese_data") "mese di" else "settimana del",
          format(fuori$periodo, if (passo() == "mese_data") "%m/%Y" else "%d/%m"), perc(fuori$quota), fuori$segnale), collapse = "; "), "."))))
      }
      if (any(s$provvisorio)) note <- c(note, list("L'area grigia è un periodo che comprende giorni non ancora consolidati: è mostrato ma escluso dalla linea centrale e senza limiti."))
    } else if (any(serie()$provvisorio)) {
      note <- c(note, list("L'area grigia indica i periodi provvisori."))
    }
    if (!length(note)) return(NULL)
    tagList(lapply(note, function(n) div(n)))
  })

  output$tabella_andamento <- renderDT({
    intest_periodo <- if (passo() == "mese_data") "Mese (primo giorno)" else "Settimana (lunedì)"
    if (carta_attiva()) {
      s <- serie_carta()[, .(periodo, tratto, casi, entro, quota, centro, limite_inf, limite_sup, segnale)]
      setorder(s, -periodo, tratto)
      return(datatable(
        s, rownames = FALSE,
        colnames = c(intest_periodo, "Tratto", "Casi con soglia", "Entro soglia", "Quota (%)", "Linea centrale (%)",
                     "Limite inferiore", "Limite superiore", "Segnale"),
        options = list(pageLength = 12, dom = "tp")
      ) |>
        formatDate("periodo", method = "toLocaleDateString", params = list("it-IT")) |>
        formatRound(c("quota", "centro", "limite_inf", "limite_sup"), 1, dec.mark = ",") |>
        formatRound(c("casi", "entro"), 0, mark = ".", dec.mark = ","))
    }
    s <- serie()[, .(periodo, tratto, casi, mediana, p90,
                     stato = fifelse(provvisorio, "provvisorio", "consolidato"))]
    setorder(s, -periodo, tratto)
    datatable(
      s, rownames = FALSE,
      colnames = c(intest_periodo, "Tipo", if (ruolo() == "accetta") "Accettazioni" else "Esami ricevuti",
                   "Mediana", "90° perc.", "Stato"),
      options = list(pageLength = 12, dom = "tp")
    ) |>
      formatDate("periodo", method = "toLocaleDateString", params = list("it-IT")) |>
      formatRound(c("mediana", "p90"), 1, dec.mark = ",") |>
      formatRound("casi", 0, mark = ".", dec.mark = ",")
  })

  # --- Fasi --------------------------------------------------------------
  # Tutte le fasi sono riferite all'esame che chiude per ultimo
  # l'accettazione e sono in giorni lavorativi: la somma delle fasi di
  # un'accettazione è la sua attesa, quindi le medie si sommano.

  ETICHETTE_FASI <- c(
    gl_consegna_acc = "Consegna → registrazione",
    vinc_gl_pre = "Prima dell'analisi",
    vinc_gl_tecnica = "Analisi",
    vinc_gl_post = "Dopo l'analisi"
  )
  ETICHETTE_FASI_IN <- c(
    gl_consegna_acc = "Consegna → accettazione",
    vinc_gl_acc_programmazione = "Accettazione → programmazione",
    vinc_gl_prog_inizio = "Programmazione → inizio analisi",
    vinc_gl_tecnica = "Analisi",
    vinc_gl_post = "Fine analisi → Rapporto di Prova"
  )
  ETICHETTE_FASI_OUT <- c(
    gl_consegna_acc = "Chi accetta: consegna → accettazione",
    vinc_gl_acc_programmazione = "Chi accetta: accettazione → programmazione",
    vinc_gl_prog_invio = "Chi accetta: programmazione → invio",
    vinc_gl_invio_carico = "Trasferimento: invio → presa in carico",
    vinc_gl_carico_inizio = "Chi esegue: presa in carico → inizio analisi",
    vinc_gl_tecnica = "Chi esegue: analisi",
    vinc_gl_post = "Fine analisi → Rapporto di Prova"
  )
  ETICHETTE_FASI_ESEGUE <- c(
    gl_invio_carico = "Trasferimento: invio → presa in carico",
    gl_carico_inizio = "Presa in carico → inizio analisi",
    gl_tecnica = "Analisi"
  )
  COLORI_FASI <- c("#8a94a1", "#3a55a4", "#6f8fd6", "#2a9d8f", "#e0a800", "#c0504d", "#7a6fb0")

  fasi_lunghe <- function(d, etichette, per = "tipo_accettazione") {
    colonne <- names(etichette)
    completi <- d[complete.cases(d[, ..colonne]), c(per, colonne), with = FALSE]
    if (nrow(completi) == 0) return(NULL)
    r <- rbindlist(lapply(colonne, function(col) {
      l <- quantili_lista(completi, col, per, c(mediana = 0.5, p90 = 0.9), media = TRUE)
      l$accettazioni <- l$casi
      l$fase <- factor(rep(etichette[[col]], length(l$casi)), levels = etichette)
      l[c(per, "fase", "accettazioni", "media", "mediana", "p90")]
    }))
    r[do.call(order, c(unname(as.list(r)[c(per, "fase")]), list(method = "radix")))]
  }

  grafico_fasi <- function(r, asse, colori = COLORI_FASI) {
    ggplot(r, aes(media, .data[[asse]], fill = fase)) +
      geom_col(position = position_stack(reverse = TRUE), width = 0.6) +
      scale_fill_manual(values = colori) +
      labs(x = "Giorni lavorativi (media)", y = NULL) +
      tema_grafici +
      guides(fill = guide_legend(nrow = if (nlevels(r$fase) > 5) 3 else 2))
  }

  tabella_fasi <- function(r, con_tipo = FALSE, unita = "Accettazioni") {
    t <- data.frame(
      Fase = as.character(r$fase), n = num(r$accettazioni),
      Media = num(r$media, 1), Mediana = num(r$mediana, 1), `90° percentile` = num(r$p90, 1),
      check.names = FALSE
    )
    names(t)[2] <- unita
    if (con_tipo) cbind(Tipo = r$tipo_accettazione, t) else t
  }

  fasi_generali <- reactive(fasi_lunghe(dati(), ETICHETTE_FASI))

  output$grafico_fasi <- renderPlot({
    r <- fasi_generali()
    validate(need(!is.null(r), "Nessuna accettazione nella selezione."))
    grafico_fasi(r, "tipo_accettazione")
  })

  output$tabella_fasi <- renderTable({
    r <- fasi_generali()
    req(r)
    tabella_fasi(r, con_tipo = TRUE)
  }, align = "llrrrr")

  # Dalla consegna alla registrazione dell'accettazione

  output$nota_consegna <- renderUI({
    d <- dati()
    validate(need(nrow(d) > 0, "Nessuna accettazione nella selezione."))
    n <- nrow(d)
    dopo <- sum(d$gc_consegna_acc > 0)
    senza <- sum(d$fonte_inizio == "accettazione")
    p(class = "text-muted", sprintf(
      "Accettazioni nella selezione: %s. In %s (%s) il campione è stato registrato in un giorno successivo a quello della consegna. In %s (%s) la data di consegna non è registrata: per queste l'attesa parte dalla data di accettazione.",
      num(n), num(dopo), perc(100 * dopo / n), num(senza), perc(100 * senza / n)))
  })

  output$grafico_consegna <- renderPlot({
    d <- dati()
    req(nrow(d) > 0)
    conteggi <- tabulate(pmin(d$gl_consegna_acc, 5L) + 1L, 6)
    g <- data.frame(giorni = 0:5, quota = 100 * conteggi / sum(conteggi))
    ggplot(g, aes(giorni, quota)) +
      geom_col(fill = "#8a94a1", width = 0.75) +
      geom_text(aes(label = paste0(num(quota, 1), "%")), vjust = -0.4, size = 3.6, colour = "#5b6573") +
      scale_x_continuous(breaks = 0:5, labels = c(0:4, "5+")) +
      scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
      labs(x = "Giorni lavorativi fra consegna e registrazione", y = "% delle accettazioni") +
      tema_grafici
  })

  output$tabella_consegna <- renderDT({
    d <- dati()
    req(nrow(d) > 0)
    unita <- d$nome_cdc
    somma <- function(x) rowsum(as.numeric(x), unita)[, 1]
    n <- somma(rep(1, nrow(d)))
    r <- data.table(
      unita = names(n), accettazioni = n,
      dopo = 100 * somma(d$gc_consegna_acc > 0) / n,
      due = 100 * somma(d$gl_consegna_acc >= 2) / n,
      media = somma(d$gl_consegna_acc) / n,
      senza = 100 * somma(d$fonte_inizio == "accettazione") / n
    )
    r <- r[order(-dopo)]
    datatable(
      r, rownames = FALSE,
      colnames = c("Centro di costo", "Accettazioni", "Registrate dopo il giorno di consegna (%)",
                   "Dopo 2 o più giorni lavorativi (%)", "Giorni lavorativi medi", "Senza data di consegna (%)"),
      options = list(pageLength = 8, dom = "ftp", language = list(search = "Cerca:"), order = list())
    ) |>
      formatRound(c("dopo", "due", "senza"), 1, dec.mark = ",") |>
      formatRound("media", 2, dec.mark = ",") |>
      formatRound("accettazioni", 0, mark = ".", dec.mark = ",")
  })

  # Accettazioni IN: catena completa, con la programmazione

  dati_in <- reactive({
    dati()[tipo_accettazione == "IN",
           .(gl_consegna_acc, vinc_gl_pre, vinc_gl_acc_programmazione, vinc_gl_prog_inizio,
             vinc_gl_tecnica, vinc_gl_post)]
  })

  output$nota_in <- renderUI({
    d <- dati_in()
    if (nrow(d) == 0) return(div(class = "alert alert-secondary", "Nessuna accettazione IN nella selezione."))
    # stessa condizione della tabella: tutti i tratti della catena presenti
    coerenti <- sum(complete.cases(d[, names(ETICHETTE_FASI_IN), with = FALSE]))
    p(class = "text-muted", sprintf(
      "Accettazioni IN nella selezione: %s. In %s (%s) la programmazione dell'esame che chiude per ultimo cade fra l'accettazione e l'inizio dell'analisi e tutti i tratti sono calcolabili: sono quelle descritte qui. Nelle altre la programmazione manca o risulta registrata dopo l'inizio dell'analisi; restano nel riquadro in alto, nel tratto \"prima dell'analisi\" non diviso.",
      num(nrow(d)), num(coerenti), perc(100 * coerenti / nrow(d))))
  })

  fasi_in <- reactive({
    d <- dati_in()
    if (nrow(d) == 0) return(NULL)
    d <- copy(d)[, tutte := "IN"]
    fasi_lunghe(d, ETICHETTE_FASI_IN, per = "tutte")
  })

  output$grafico_fasi_in <- renderPlot({
    r <- fasi_in()
    req(r)
    grafico_fasi(r, "tutte")
  })

  output$tabella_fasi_in <- renderTable({
    r <- fasi_in()
    req(r)
    tabella_fasi(r)
  }, align = "lrrrr")

  # Accettazioni degli sportelli di reparto: chi esegue gli esami
  # (decisione del 27/11/2026). L'accettazione resta dello sportello;
  # ogni accettazione è contata una volta, nel laboratorio dell'esame
  # che chiude per ultimo; i tempi sugli esami sono del laboratorio.

  sportello_dati <- reactive({
    if (is.null(esami_sportello)) return(NULL)
    d <- dati()
    d <- d[e_sportello(d$cdc_accettante), c("chiave", "cdc_accettante", "nome_cdc", "tempo_attesa", "vinc_cdc_erogante"), with = FALSE]
    if (nrow(d) == 0) return(NULL)
    e <- esami_sportello[chiave %in% d$chiave]
    e[, lab := fifelse(interno, cdc_erogante, "altre")]
    d <- copy(d)[, lab := fifelse(!is.na(vinc_cdc_erogante) & esame_interno(cdc_accettante, vinc_cdc_erogante),
                                  vinc_cdc_erogante, "altre")]
    gr <- c("cdc_accettante", "lab")
    chiave_di <- function(x) paste(x$cdc_accettante, x$lab, sep = "\r")
    es <- quantili_lista(copy(e)[, n := 1L], "n", gr)
    ac <- quantili_lista(unique(e[, .(chiave, cdc_accettante, lab)])[, n := 1L], "n", gr)
    pi <- quantili_lista(e, "gl_prog_inizio", gr, c(prog_inizio = 0.5))
    an <- quantili_lista(e, "gl_tecnica", gr, c(analisi = 0.5))
    ch <- quantili_lista(d, "tempo_attesa", gr, c(mediana = 0.5, p90 = 0.9))
    r <- data.table(cdc_accettante = es$cdc_accettante, lab = es$lab, esami = es$casi)
    k <- chiave_di(r)
    r[, acc_esegue := ac$casi[match(k, chiave_di(ac))]]
    r[, chiude := ch$casi[match(k, chiave_di(ch))]]
    r[, mediana := ch$mediana[match(k, chiave_di(ch))]]
    r[, p90 := ch$p90[match(k, chiave_di(ch))]]
    r[, prog_inizio := pi$prog_inizio[match(k, chiave_di(pi))]]
    r[, analisi := an$analisi[match(k, chiave_di(an))]]
    r[is.na(chiude), chiude := 0L]
    tot <- rowsum(r$chiude, r$cdc_accettante)
    r[, quota := 100 * chiude / tot[match(cdc_accettante, rownames(tot)), 1]]
    r[, sportello := nome_cdc_da_codice(cdc_accettante)]
    r[, laboratorio := fifelse(lab == "altre", "Altre strutture (OUT)", paste0(nome_cdc_da_codice(lab), " (", lab, ")"))]
    r[order(sportello, lab == "altre", -chiude)]
  })

  output$ha_sportello <- reactive(!is.null(sportello_dati()))
  outputOptions(output, "ha_sportello", suspendWhenHidden = FALSE)

  output$nota_sportello <- renderUI({
    r <- sportello_dati()
    req(r)
    n_acc <- sum(r$chiude)
    p(class = "text-muted", sprintf(
      "Accettazioni registrate dagli sportelli di reparto nella selezione: %s. Gli sportelli non eseguono esami: li eseguono i laboratori del reparto o, per le accettazioni OUT, altre strutture.",
      num(n_acc)))
  })

  output$tabella_sportello <- renderDT({
    r <- sportello_dati()
    req(r)
    sel <- input$cdc
    t <- r[, .(sportello, laboratorio, esami, acc_esegue, chiude, quota, mediana, p90, prog_inizio, analisi, lab)]
    datatable(
      t, rownames = FALSE,
      colnames = c("Sportello", "Laboratorio che esegue", "Esami", "Accettazioni in cui esegue",
                   "Accettazioni che chiude", "Quota (%)", "Attesa: mediana", "Attesa: 90° perc.",
                   "Programm. → inizio: mediana esami", "Analisi: mediana esami", "codice"),
      options = list(pageLength = 15, dom = "ftp", language = list(search = "Cerca:"), ordering = FALSE,
                     columnDefs = list(list(visible = FALSE, targets = 10)))
    ) |>
      formatRound(c("quota", "mediana", "p90", "prog_inizio", "analisi"), 1, dec.mark = ",") |>
      formatRound(c("esami", "acc_esegue", "chiude"), 0, mark = ".", dec.mark = ",") |>
      formatStyle("lab", target = "row",
                  fontWeight = styleEqual(c(sel, "nessuno"), c(rep("bold", length(sel)), "normal")),
                  backgroundColor = styleEqual(c(sel, "nessuno"), c(rep("#eef2fb", length(sel)), "white")))
  })

  # Accettazioni OUT: chi chiude l'accettazione (esterno, interno in
  # parallelo, interno dopo l'esterno). Regola in R/taut_funzioni.R.

  ETICHETTE_CHIUSURA_OUT <- c(
    "esterno" = "Chiude un esame eseguito da un'altra struttura",
    "interno in parallelo" = "Chiude un esame interno, in parallelo all'esterno",
    "interno dopo l'esterno" = "Chiude un esame interno, iniziato dopo l'esterno"
  )

  chiusura_out_dati <- reactive({
    d <- dati()
    d <- d[d$tipo_accettazione == "OUT" & !is.na(d$out_chiusura), c("out_chiusura", "tempo_attesa"), with = FALSE]
    if (nrow(d) == 0) return(NULL)
    r <- riepilogo(d, "out_chiusura")
    tutti <- riepilogo(d, NULL)
    tutti$out_chiusura <- "tutti"
    r <- rbind(r, tutti, use.names = TRUE)
    r[match(c(LIVELLI_CHIUSURA_OUT, "tutti"), r$out_chiusura, nomatch = 0)]
  })

  output$nota_out_chiusura <- renderUI({
    r <- chiusura_out_dati()
    if (is.null(r)) return(div(class = "alert alert-secondary", "Nessuna accettazione OUT nella selezione."))
    n <- r$accettazioni[r$out_chiusura == "tutti"]
    interni <- sum(r$accettazioni[r$out_chiusura %in% LIVELLI_CHIUSURA_OUT[2:3]])
    p(class = "text-muted", sprintf(
      "Accettazioni OUT nella selezione: %s. In %s (%s) l'esame che chiude per ultimo è eseguito dalla struttura che ha accettato il campione: l'esame inviato fuori è finito prima.",
      num(n), num(interni), perc(100 * interni / n)))
  })

  output$tabella_out_chiusura <- renderTable({
    r <- chiusura_out_dati()
    req(r)
    n <- r$accettazioni[r$out_chiusura == "tutti"]
    t <- data.frame(
      `Chi chiude` = ifelse(r$out_chiusura == "tutti", "Tutte le accettazioni OUT",
                            ETICHETTE_CHIUSURA_OUT[r$out_chiusura]),
      Accettazioni = num(r$accettazioni), `Quota degli OUT` = perc(100 * r$accettazioni / n),
      Mediana = num(r$mediana, 1), `90° percentile` = num(r$p90, 1),
      check.names = FALSE
    )
    if (HA_SOGLIE) {
      # proposta: gli OUT chiusi da un esame interno in parallelo contano
      # per chi accetta come gli IN, con la soglia dei soli esami interni
      dc <- consolidate(dati())
      pa <- dc[dc$tipo_accettazione == "OUT" & dc$out_chiusura %in% "interno in parallelo"]
      q <- quota_entro(pa$tempo_attesa, pa$soglia_interni)
      t[["Entro la soglia degli esami interni (proposta)"]] <- ifelse(
        r$out_chiusura == "interno in parallelo" & q$n > 0,
        sprintf("%s (%s)", perc(q$quota), livello_target(q$quota, q$n)), "–")
    }
    t
  }, align = "lrrrrr")

  # Accettazioni OUT: percorso del campione

  dati_out <- reactive({
    dati()[tipo_accettazione == "OUT" & vinc_out == TRUE,
           .(nome_cdc, vinc_cdc_erogante, tempo_attesa, gl_consegna_acc,
             vinc_gl_acc_programmazione, vinc_gl_prog_invio, vinc_prog_dopo_invio,
             vinc_gl_acc_invio, vinc_gl_invio_carico, vinc_gl_carico_inizio, vinc_gl_tecnica, vinc_gl_post)]
  })

  output$nota_out <- renderUI({
    d <- dati_out()
    if (nrow(d) == 0) {
      return(div(class = "alert alert-secondary",
                 "Nessuna accettazione OUT nella selezione in cui l'esame che chiude per ultimo è eseguito da un'altra struttura."))
    }
    complete <- !is.na(d$vinc_gl_acc_invio) & !is.na(d$vinc_gl_invio_carico) & !is.na(d$vinc_gl_carico_inizio)
    dopo <- complete & d$vinc_prog_dopo_invio %in% TRUE
    # stessa condizione della tabella: tutti i tratti del percorso presenti
    descritte <- complete.cases(d[, names(ETICHETTE_FASI_OUT), with = FALSE])
    p(class = "text-muted", sprintf(
      "Accettazioni OUT in cui l'esame che chiude per ultimo è eseguito da un'altra struttura: %s. Di queste, %s (%s) hanno invio e presa in carico registrati e in sequenza coerente. In %s (%s) la programmazione risulta successiva all'invio: è fatta dal laboratorio che riceve il campione, o registrata in ritardo, e queste accettazioni non entrano nella scomposizione. Le accettazioni descritte qui, con tutti i tratti calcolabili, sono %s.",
      num(nrow(d)), num(sum(complete)), perc(100 * sum(complete) / nrow(d)),
      num(sum(dopo)), perc(100 * sum(dopo) / max(1, sum(complete))), num(sum(descritte))))
  })

  fasi_out <- reactive({
    d <- dati_out()
    if (nrow(d) == 0) return(NULL)
    d <- copy(d)[, tutte := "OUT"]
    fasi_lunghe(d, ETICHETTE_FASI_OUT, per = "tutte")
  })

  output$grafico_fasi_out <- renderPlot({
    r <- fasi_out()
    req(r)
    grafico_fasi(r, "tutte")
  })

  output$tabella_fasi_out <- renderTable({
    r <- fasi_out()
    req(r)
    tabella_fasi(r)
  }, align = "lrrrr")

  output$tabella_out_cdc <- renderDT({
    d <- dati_out()
    req(nrow(d) > 0)
    d <- copy(d)[, erogante := nome_cdc_da_codice(vinc_cdc_erogante)]
    per <- input$out_per
    colonne <- names(ETICHETTE_FASI_OUT)
    d <- d[complete.cases(d[, ..colonne])]
    req(nrow(d) > 0)
    # medie: come nel grafico, i tratti sommati danno l'attesa media
    r <- d[, .(
      accettazioni = .N,
      attesa = mean(tempo_attesa),
      consegna = mean(gl_consegna_acc),
      programmazione = mean(vinc_gl_acc_programmazione),
      invio = mean(vinc_gl_prog_invio),
      trasferimento = mean(vinc_gl_invio_carico),
      sosta = mean(vinc_gl_carico_inizio),
      analisi = mean(vinc_gl_tecnica),
      dopo = mean(vinc_gl_post)
    ), by = per][order(-accettazioni)]
    datatable(
      r, rownames = FALSE,
      colnames = c(if (per == "nome_cdc") "Centro di costo che accetta" else "Centro di costo che esegue",
                   "Accettazioni", "Attesa media", "Consegna → accett.", "Accett. → programm.",
                   "Programm. → invio", "Trasferimento", "Carico → inizio", "Analisi", "Dopo l'analisi"),
      caption = "Medie in giorni lavorativi: i tratti sommati danno l'attesa media.",
      options = list(pageLength = 15, dom = "ftp", language = list(search = "Cerca:"))
    ) |>
      formatRound(3:10, 1, dec.mark = ",") |>
      formatRound("accettazioni", 0, mark = ".", dec.mark = ",")
  })

  output$tabella_esami <- renderDT({
    d <- dati()[tipo_accettazione == input$tipo_esami,
                .(esame = vinc_esame, erogante = nome_cdc_da_codice(vinc_cdc_erogante),
                  tempo_attesa, vinc_gl_tecnica)]
    validate(need(nrow(d) > 0, "Nessuna accettazione nella selezione."))
    gruppi <- c("esame", "erogante")
    r <- quantili_lista(d, "tempo_attesa", gruppi, c(mediana = 0.5, p90 = 0.9))
    a <- quantili_lista(d, "vinc_gl_tecnica", gruppi, c(analisi = 0.5))
    r$accettazioni <- r$casi
    r$analisi <- a$analisi[match(paste(r$esame, r$erogante, sep = "\r"), paste(a$esame, a$erogante, sep = "\r"))]
    r$quota <- 100 * r$accettazioni / sum(r$accettazioni)
    setDT(r)
    setorder(r, -accettazioni)
    datatable(
      r[, .(esame, erogante, accettazioni, quota, mediana, p90, analisi)], rownames = FALSE,
      colnames = c("Esame che chiude per ultimo", "Centro di costo che esegue", "Accettazioni", "Quota (%)",
                   "Attesa: mediana", "Attesa: 90° perc.", "Durata analisi: mediana"),
      options = list(pageLength = 15, dom = "ftp", language = list(search = "Cerca:"))
    ) |>
      formatRound(c("quota", "mediana", "p90", "analisi"), 1, dec.mark = ",") |>
      formatRound("accettazioni", 0, mark = ".", dec.mark = ",")
  })

  # Ruolo "esegue": tratti dell'esame ricevuto

  output$nota_esegue <- renderUI({
    e <- dati_esegue()
    if (nrow(e) == 0) return(div(class = "alert alert-secondary", "Nessun esame eseguito per altre strutture nella selezione."))
    completi <- sum(complete.cases(e[, names(ETICHETTE_FASI_ESEGUE), with = FALSE]))
    p(class = "text-muted", sprintf(
      "Esami eseguiti per altre strutture nella selezione: %s. Con invio e presa in carico registrati e tutti i tratti calcolabili: %s (%s). Esami programmati dopo l'invio, cioè dal laboratorio che riceve il campione: %s (%s).",
      num(nrow(e)), num(completi), perc(100 * completi / nrow(e)),
      num(sum(e$prog_dopo_invio)), perc(100 * mean(e$prog_dopo_invio))))
  })

  fasi_esegue <- reactive({
    e <- dati_esegue()
    if (nrow(e) == 0) return(NULL)
    e <- e[, names(ETICHETTE_FASI_ESEGUE), with = FALSE][, tutte := "Esami ricevuti"]
    fasi_lunghe(e, ETICHETTE_FASI_ESEGUE, per = "tutte")
  })

  output$grafico_fasi_esegue <- renderPlot({
    r <- fasi_esegue()
    validate(need(!is.null(r), "Nessun esame con tutti i tratti calcolabili nella selezione."))
    grafico_fasi(r, "tutte", c("#2a9d8f", "#e0a800", "#c0504d"))
  })

  output$tabella_fasi_esegue <- renderTable({
    r <- fasi_esegue()
    req(r)
    tabella_fasi(r, unita = "Esami")
  }, align = "lrrrr")

  output$tabella_esegue_invianti <- renderDT({
    e <- dati_esegue()
    validate(need(nrow(e) > 0, "Nessun esame eseguito per altre strutture nella selezione."))
    r <- e[, .(
      esami = .N,
      misurati = sum(!is.na(gl_carico_fine)),
      trasferimento = quant(gl_invio_carico, 0.5),
      carico_fine = quant(gl_carico_fine, 0.5),
      carico_fine_p90 = quant(gl_carico_fine, 0.9)
    ), by = .(inviante = nome_cdc_da_codice(cdc_accettante))][order(-esami)]
    datatable(
      r, rownames = FALSE,
      colnames = c("Centro di costo che invia", "Esami ricevuti", "con presa in carico", "Trasferimento: mediana",
                   "Carico → fine analisi: mediana", "Carico → fine analisi: 90° perc."),
      options = list(pageLength = 10, dom = "ftp", language = list(search = "Cerca:"))
    ) |>
      formatRound(4:6, 1, dec.mark = ",") |>
      formatRound(c("esami", "misurati"), 0, mark = ".", dec.mark = ",")
  })

  output$tabella_esegue_esami <- renderDT({
    e <- dati_esegue()
    validate(need(nrow(e) > 0, "Nessun esame eseguito per altre strutture nella selezione."))
    r <- e[, .(
      esami = .N,
      carico_fine = quant(gl_carico_fine, 0.5),
      carico_fine_p90 = quant(gl_carico_fine, 0.9),
      analisi = quant(gl_tecnica, 0.5)
    ), by = .(esame = nome_prodotto, erogante = nome_erogante)][order(-esami)]
    datatable(
      r, rownames = FALSE,
      colnames = c("Esame", "Centro di costo che esegue", "Esami ricevuti", "Carico → fine analisi: mediana",
                   "Carico → fine analisi: 90° perc.", "Durata analisi: mediana"),
      options = list(pageLength = 10, dom = "ftp", language = list(search = "Cerca:"))
    ) |>
      formatRound(4:6, 1, dec.mark = ",") |>
      formatRound("esami", 0, mark = ".", dec.mark = ",")
  })

  # --- Metodo ------------------------------------------------------------------

  volumi_periodo <- reactive({
    p <- periodo()
    v <- volumi_erogante[data_inizio >= p[1] & data_inizio <= p[2]]
    if (nrow(v) == 0) return(data.table(cdc_erogante = character(), esami = integer(), ricevuti = integer()))
    # rowsum restituisce i gruppi in ordine: stesso ordine di sort(unique())
    data.table(cdc_erogante = sort(unique(v$cdc_erogante)),
               esami = as.integer(rowsum(v$esami, v$cdc_erogante)[, 1]),
               ricevuti = as.integer(rowsum(v$ricevuti, v$cdc_erogante)[, 1]))
  })

  output$tabella_ruoli <- renderDT({
    p <- periodo()
    a <- acc[data_inizio >= p[1] & data_inizio <= p[2],
             .(acc_in = sum(tipo_accettazione == "IN"), acc_out = sum(tipo_accettazione == "OUT")),
             by = .(cdc = cdc_accettante)]
    v <- volumi_periodo()[, .(cdc = cdc_erogante, esami, ricevuti)]
    r <- merge(a, v, by = "cdc", all = TRUE)
    for (col in c("acc_in", "acc_out", "esami", "ricevuti")) r[is.na(get(col)), (col) := 0L]
    validate(need(nrow(r) > 0, "Nessuna attività nel periodo."))
    r[, `:=`(
      centro = nome_cdc_da_codice(cdc),
      quota_out = fifelse(acc_in + acc_out > 0, 100 * acc_out / (acc_in + acc_out), NA_real_),
      quota_ricevuti = fifelse(esami > 0, 100 * ricevuti / esami, NA_real_)
    )]
    setorder(r, -quota_ricevuti, na.last = TRUE)
    datatable(
      r[, .(centro, cdc, acc_in, acc_out, quota_out, esami, ricevuti, quota_ricevuti)], rownames = FALSE,
      colnames = c("Centro di costo", "Codice", "Accettazioni IN", "Accettazioni OUT", "Quota OUT (%)",
                   "Esami eseguiti", "di cui per altre strutture", "Quota per altre strutture (%)"),
      options = list(pageLength = 10, dom = "ftp", language = list(search = "Cerca:"))
    ) |>
      formatRound(c("quota_out", "quota_ricevuti"), 1, dec.mark = ",") |>
      formatRound(c("acc_in", "acc_out", "esami", "ricevuti"), 0, mark = ".", dec.mark = ",")
  })

  output$testo_metodo <- renderUI({
    tagList(
      tags$ul(
        tags$li(tags$b("Unità di analisi: "), "l'accettazione (anno e numero). L'utente riceve il Rapporto di Prova quando tutti gli esami richiesti sono conclusi."),
        tags$li(tags$b("Tempo di attesa dell'utenza: "), "giorni lavorativi dalla data di consegna del campione all'Istituto al primo Rapporto di Prova. Il giorno di consegna non è contato; sabati, domeniche e festività nazionali sono esclusi."),
        tags$li(tags$b("Perché la consegna e non l'accettazione: "), "la data di accettazione è quella in cui il campione viene registrato. Un campione conferito quando l'accettazione è chiusa viene registrato il primo giorno utile, ma per l'utente è stato consegnato prima. Dove la data di consegna non è registrata l'attesa parte dalla data di accettazione (tabella qui sotto)."),
        tags$li(tags$b("Periodo: "), sprintf("campioni consegnati dal %s, cioè da quando le date di consegna, programmazione, invio, presa in carico e primo Rapporto di Prova sono registrate in modo completo.", data_it(meta$inizio_perimetro))),
        tags$li(tags$b("Primo Rapporto di Prova: "), "è la data in cui l'utente riceve il risultato. Dove manca si usa la data di conferma del Rapporto di Prova; le accettazioni con rapporto riemesso e senza data del primo rapporto sono escluse."),
        tags$li(tags$b("Ruolo: "), "ogni centro di costo può accettare campioni ed eseguire esami per altre strutture. Con il ruolo \"Accetta i campioni\" si misura l'attesa dell'utente sulle accettazioni registrate dal centro. Con il ruolo \"Esegue esami per altre strutture\" si misurano gli esami ricevuti, nel tratto che il centro governa: dalla presa in carico alla fine dell'analisi. Le due misure non si sommano: la prima riguarda l'utente, la seconda il servizio reso alla struttura che invia."),
        tags$li(tags$b("Sportelli di reparto: "), "in alcuni reparti della sede i campioni sono registrati da uno sportello comune del reparto, non dal laboratorio. Scegliendo un laboratorio di quel reparto con il ruolo \"Accetta i campioni\" si vedono le accettazioni del suo sportello, intere: non vengono divise fra i laboratori. La pagina Fasi mostra quale laboratorio ne esegue gli esami e con quali tempi."),
        tags$li(tags$b("IN e OUT: "), "IN se tutti gli esami sono eseguiti dalla struttura che accetta, OUT se almeno uno è eseguito da un'altra struttura. Per gli sportelli di reparto un'accettazione è IN se gli esami sono eseguiti dai laboratori dello stesso reparto. Note, opinioni e altre righe che non sono esami non contano."),
        tags$li(tags$b("Chi chiude un'accettazione OUT: "), "l'attesa è decisa dall'esame che finisce per ultimo. Nella maggior parte degli OUT è un esame eseguito da un'altra struttura; in una parte è un esame interno, perché quello inviato fuori è finito prima. La pagina Fasi distingue i due casi e, per il secondo, se l'esame interno era già in corso (in parallelo) o è iniziato dopo la fine dell'esame esterno. La classificazione IN e OUT resta quella descritta sopra."),
        tags$li(tags$b("Fasi: "), "riferite all'esame che finisce per ultimo, cioè quello che determina la chiusura dell'accettazione: consegna → accettazione → programmazione → inizio analisi → fine analisi → Rapporto di Prova; per gli esami eseguiti da un'altra struttura si aggiungono invio e presa in carico."),
        tags$li(tags$b("Mediana e 90° percentile: "), "l'attesa è contata in giorni interi e molte accettazioni hanno la stessa attesa. Una mediana di 3 giorni dice che almeno metà delle accettazioni si chiude entro 3 giorni, non esattamente metà."),
        tags$li(tags$b("Dati provvisori: "), sprintf("nella fonte un'accettazione compare solo quando il Rapporto di Prova è emesso. I campioni consegnati negli ultimi %s giorni sono quindi incompleti e sbilanciati verso i tempi brevi.", meta$giorni_consolidamento)),
        tags$li(tags$b("Fuori dalla misura: "), sprintf("le prestazioni senza campione (numero di accettazione da 9.000.000: smaltimento carcasse, gestione di materiale arrivato con corrieri, sopralluoghi, elaborazioni di dati); l'attività registrata nel sistema %s, in attesa della correzione delle date per esame; il latte di routine.", paste(meta$flussi_esclusi, collapse = ", "))),
        if (HA_SOGLIE) tags$li(tags$b("Proposta di target (ipotesi tecnica, non decisa dalla Direzione): "),
          sprintf("ogni soglia è il tempo entro cui l'Istituto compie un tratto nel 90%% dei casi, stimato sulle accettazioni consolidate del 2026 (per i tratti che usano le date di invio e di presa in carico, solo dal 27/07/2026, quando queste date sono complete) e arrotondato al giorno intero, senza margine. Ogni centro di costo è giudicato sul tratto che governa. Accettazioni IN: attesa intera, con la soglia della singola accettazione (la più lunga fra quelle degli esami richiesti): le soglie cambiano da un centro all'altro perché tengono conto del tipo di esami. Accettazioni OUT: dalla consegna all'invio entro %s giorni e dal rientro del risultato al Rapporto di Prova entro %s giorni; l'attesa intera OUT è un esito di rete e non è attribuita a un solo centro. OUT chiuse da un esame interno in parallelo: come gli IN, con la soglia dei soli esami interni. Esami eseguiti per altre strutture: dalla presa in carico alla fine dell'analisi, con la soglia dell'esame; il trasferimento ha un riferimento di Istituto di %s giorni, solo informativo.", SOGLIA_INVIO, SOGLIA_RDP, RIFERIMENTO_TRASFERIMENTO)),
        if (HA_SOGLIE) tags$li(tags$b("Livelli: "),
          sprintf("obiettivo raggiunto con almeno il 90%% entro soglia, cioè lavorando come la norma dell'Istituto; oltre l'obiettivo con almeno il 95%% (livello sfidante); vicino all'obiettivo dall'85%%; sotto l'obiettivo sotto l'85%%. Il livello non è mostrato con meno di %s casi. Le quote si calcolano sulle sole accettazioni consolidate del periodo selezionato e con una soglia; gli esami eseguiti per altri con meno di 30 casi dal 27/07/2026 non hanno soglia.", MIN_CASI_LIVELLO)),
        if (HA_SOGLIE) tags$li(tags$b("Avvertenze sulla proposta: "),
          "le soglie sono stimate sugli stessi dati che giudicano, quindi la quota dell'Istituto sta vicino al 90% per costruzione: conta il confronto fra centri. Per gli esami eseguiti da un solo laboratorio (centri chimici) la soglia coincide con i tempi di quel laboratorio. I laboratori dietro uno sportello di reparto non hanno un indicatore proprio come chi accetta: vale quello dello sportello. L'indicatore di chi esegue per altri oggi distingue poco fra i centri e si basa su quattro mesi di dati.")
        else tags$li(tags$b("Nessun target: "), "questa versione descrive i tempi e non contiene soglie né obiettivi.")
      ),
      p(class = "text-muted",
        sprintf("Dati aggiornati al %s. Campioni consegnati dal %s.", data_it(meta$data_dati), data_it(meta$inizio_perimetro)))
    )
  })

  output$tabella_meta_acc <- renderTable({
    t <- as.data.table(meta$perimetro$accettazioni)[valida == TRUE]
    data.frame(Tipo = t$tipo_accettazione, Accettazioni = num(t$N))
  }, align = "lr")

  output$tabella_meta_escl <- renderTable({
    t <- as.data.table(meta$perimetro$esclusioni)
    data.frame(Motivo = t$motivo_esclusione, Accettazioni = num(t$N))
  }, align = "lr")

  output$tabella_meta_inizio <- renderTable({
    t <- as.data.table(meta$perimetro$fonte_inizio)
    data.frame(`L'attesa parte da` = ifelse(t$fonte_inizio == "consegna", "data di consegna", "data di accettazione (consegna non registrata)"),
               Accettazioni = num(t$N), Quota = perc(100 * t$N / sum(t$N)), check.names = FALSE)
  }, align = "lrr")
}
