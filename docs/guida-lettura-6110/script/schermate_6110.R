# Schermate dell'app di monitoraggio filtrata sulla Sede di Bergamo (6110)
# Versione del 27/11/2026: filtro Ruolo, proposta di target, Andamento con la carta di controllo, niente pagina Ruoli.
# Uso: Rscript schermate_6110.R <cartella immagini>, con l'app avviata sulla porta 4571.
suppressMessages(library(chromote)); options(chromote.timeout = 180)
arg <- commandArgs(trailingOnly = TRUE)
dir_out <- arg[1]
dir.create(dir_out, showWarnings = FALSE, recursive = TRUE)
b <- NULL
for (i in 1:8) {
  b <- tryCatch(ChromoteSession$new(), error = function(e) { cat("  (sessione non pronta:", conditionMessage(e), ")
"); NULL })
  if (!is.null(b)) break
  Sys.sleep(10)
}
stopifnot(!is.null(b))
b$Emulation$setDeviceMetricsOverride(width = 1500, height = 1500, deviceScaleFactor = 1, mobile = FALSE)
cat("sessione pronta
")
b$default_timeout <- 180
js <- function(x) {
  for (i in 1:6) {
    r <- tryCatch(b$Runtime$evaluate(x, awaitPromise = TRUE, timeout_ = 120)$result$value, error = function(e) e)
    if (!inherits(r, "error")) return(r)
    cat("  (riprovo:", conditionMessage(r), ")
"); Sys.sleep(10)
  }
  stop(r)
}
attendi <- function(sec = 7) {
  Sys.sleep(1.5)
  for (i in 1:120) {
    occupato <- js("document.documentElement.classList.contains('shiny-busy') || document.querySelectorAll('.tab-pane.active .recalculating').length > 0")
    if (!isTRUE(occupato)) break
    Sys.sleep(0.5)
  }
  Sys.sleep(sec)
}
pagina <- function(nome) {
  js(sprintf("[...document.querySelectorAll('a.nav-link')].find(x => x.textContent.trim() === '%s').click(); true", nome))
  attendi()
  # identificativi sulle schede della pagina attiva
  js("document.querySelectorAll('.tab-pane.active .card').forEach((c, i) => c.id = 'scheda' + (i + 1)); document.querySelectorAll('.tab-pane.active .bslib-grid').forEach((c, i) => c.id = 'griglia' + (i + 1)); true")
}
finestra <- function(altezza = NULL) invisible(NULL)
scatta <- function(file, selettore = NULL) {
  f <- file.path(dir_out, file)
  js("document.querySelectorAll('.piede').forEach(e => e.style.display = 'none'); true")
  if (is.null(selettore)) {
    js("document.querySelectorAll('.tab-pane.active .card')[0].scrollIntoView({block: 'end'}); document.querySelector('.stato').scrollIntoView({block: 'start'}); true"); Sys.sleep(2)
    clip <- list(x = 0, y = 0, width = 1500, height = 950, scale = 2)
  } else {
    js(sprintf("document.querySelector('%s').scrollIntoView({block: 'start'}); true", selettore))
    Sys.sleep(3)
    r <- jsonlite::fromJSON(js(sprintf("(() => { const el = [...document.querySelectorAll('%s')].filter(e => e.offsetParent !== null); const rs = el.map(e => e.getBoundingClientRect()); const x = Math.min(...rs.map(r => r.left)), y = Math.min(...rs.map(r => r.top)); return JSON.stringify({x: x, y: y, w: Math.max(...rs.map(r => r.right)) - x, h: Math.max(...rs.map(r => r.bottom)) - y, vh: window.innerHeight}); })()", selettore)))
    clip <- list(x = max(0, r$x - 6), y = max(0, r$y - 6), width = r$w + 12, height = r$h + 12, scale = 2)
    cat("  y", round(r$y), "h", round(r$h), "finestra", r$vh, "
")
  }
  img <- b$Page$captureScreenshot(format = "png", clip = clip)
  writeBin(jsonlite::base64_dec(img$data), f)
  cat(file, round(clip$width), "x", round(clip$height), "
")
}


# individua la scheda visibile della pagina attiva il cui titolo contiene un testo
scheda <- function(testo) {
  ok <- js(sprintf("(() => { document.querySelectorAll('#bersaglio').forEach(e => e.removeAttribute('id')); const c = [...document.querySelectorAll('.tab-pane.active .card')].filter(c => c.offsetParent !== null && (c.querySelector('.card-header')?.textContent || '').includes('%s')); if (c.length) c[0].id = 'bersaglio'; return c.length; })()", testo))
  if (!isTRUE(ok >= 1)) stop("scheda non trovata: ", testo)
  "#bersaglio"
}
filtro <- function(dip = NULL, cdc = NULL) {
  js(sprintf("$('#dipartimento')[0].selectize.setValue(%s); true", jsonlite::toJSON(if (is.null(dip)) character(0) else dip)))
  attendi(4)
  js(sprintf("$('#cdc')[0].selectize.setValue(%s); true", jsonlite::toJSON(if (is.null(cdc)) character(0) else cdc)))
  attendi(7)
  cat("filtro:", js("JSON.stringify([Shiny.shinyapp.$inputValues.dipartimento, Shiny.shinyapp.$inputValues.cdc, Shiny.shinyapp.$inputValues.ruolo])"), "\n")
}
ruolo <- function(r) { js(sprintf("$('input[name=ruolo][value=%s]').prop('checked', true).trigger('change'); true", r)); attendi(7) }

b$Page$navigate("http://127.0.0.1:4571")
for (i in 1:60) { Sys.sleep(5); if (identical(js("typeof Shiny !== 'undefined' && !!Shiny.shinyapp && Shiny.shinyapp.isConnected() && !!document.getElementById('cdc').selectize"), TRUE)) break }
cat("app pronta\n"); attendi(6)

# confronto fra le sedi del dipartimento di Bergamo
pagina("Quadro generale")
filtro(dip = "Dipartimento Area Territoriale Lombardia")
scatta("04_quadro_lombardia.png", scheda("Confronto per livello organizzativo"))

# Bergamo, ruolo "accetta"
filtro(cdc = "6110")
pagina("Quadro generale")
scatta("01_quadro_finestra.png", "#box_sintesi > *")
scatta("03_quadro_distribuzione.png", scheda("Distribuzione del tempo di attesa"))
pagina("Andamento")
scatta("05_andamento_carta.png", scheda("carta di controllo"))

pagina("Fasi")
scatta("08_fasi_generali.png", scheda("Dove si forma"))
scatta("09_fasi_consegna.png", scheda("Dalla consegna alla registrazione"))
scatta("10_fasi_in.png", scheda("Accettazioni IN: dalla consegna"))
scatta("10b_fasi_out_chiusura.png", scheda("chi chiude"))
js("$('input[name=out_per][value=erogante]').prop('checked', true).trigger('change'); true"); attendi(6)
scatta("11_fasi_out.png", scheda("percorso del campione"))
js("$('input[name=tipo_esami][value=OUT]').prop('checked', true).trigger('change'); true"); attendi(6)
scatta("12_fasi_esami_out.png", scheda("Esami che chiudono per ultimi"))
js("$('input[name=tipo_esami][value=IN]').prop('checked', true).trigger('change'); true"); attendi(6)
scatta("13_fasi_esami_in.png", scheda("Esami che chiudono per ultimi"))

# Bergamo, ruolo "esegue"
ruolo("esegue")
pagina("Quadro generale")
scatta("14_esegue_sintesi.png", "#box_sintesi_esegue > *")
pagina("Fasi")
scatta("15_esegue_fasi.png", scheda("tratti del percorso"))
scatta("16_esegue_invianti.png", scheda("centro di costo che invia"))
scatta("17_esegue_esami.png", scheda("Esami più frequenti"))

# Metodo: peso dei ruoli (tutti i centri)
ruolo("accetta")
pagina("Metodo")
scatta("18_metodo_ruoli.png", scheda("Quanto pesa ciascun ruolo"))
b$close()
