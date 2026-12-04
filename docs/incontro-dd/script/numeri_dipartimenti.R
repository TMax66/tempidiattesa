# Numeri per dipartimento per l'incontro con i Direttori di Dipartimento.
# Carica i dati come l'app di monitoraggio (global.R + R/) e applica le stesse regole:
# accettazioni ed esami consolidati del perimetro, con soglia; livelli 95/90/85, minimo 30 casi.
# Uso (dalla radice del repository): Rscript docs/incontro-dd/script/numeri_dipartimenti.R
# Scrive docs/incontro-dd/dati/numeri_dipartimenti.json (letto dal generatore del deck) e stampa le tabelle.
suppressMessages({library(shiny); library(data.table); library(jsonlite)})
options(width = 230)
radice <- getwd()
setwd("tautapp/monitoraggio")
source("global.R")
for (f in list.files("R", full.names = TRUE)) source(f)
setwd(radice)
stopifnot(HA_SOGLIE)
q <- function(x, p) if (all(is.na(x))) NA_real_ else as.numeric(quantile(x, p, na.rm = TRUE))
pc <- function(x) if (length(x) == 0) NA_real_ else round(100 * mean(x), 1)
livello <- function(p, n) ifelse(n < MIN_CASI_LIVELLO | is.na(p), "Casi insufficienti",
  ifelse(p >= 95, "Oltre l'obiettivo", ifelse(p >= 90, "Obiettivo raggiunto", ifelse(p >= 85, "Vicino all'obiettivo", "Sotto l'obiettivo"))))
a <- copy(acc[data_inizio >= DATA_MIN & data_inizio <= DATA_CONSOLIDATA])
ric <- copy(ricevuti[data_inizio >= DATA_MIN & data_inizio <= DATA_CONSOLIDATA])
ric[, `:=`(dipartimento = dipartimento_erogante, cdc = cdc_erogante, nome_cdc = nome_erogante)]
cat("periodo", format(DATA_MIN), format(DATA_CONSOLIDATA), " soglie invio", SOGLIA_INVIO, " rdp", SOGLIA_RDP, "\n")

tab <- function(d, by) {
  r <- d[, {
    i <- tipo_accettazione == "IN"; o <- !i
    ki <- i & !is.na(soglia_attesa); kv <- o & !is.na(gl_invio); kr <- o & !is.na(gl_fine_esterni_rdp); ko <- o & !is.na(soglia_attesa)
    .(acc = .N, IN = sum(i), OUT = sum(o), quota_out = pc(o),
      med_in = q(tempo_attesa[i], .5), p90_in = q(tempo_attesa[i], .9),
      med_out = q(tempo_attesa[o], .5), p90_out = q(tempo_attesa[o], .9),
      n_in = sum(ki), in_ok = pc(tempo_attesa[ki] <= soglia_attesa[ki]),
      n_inv = sum(kv), inv_ok = pc(gl_invio[kv] <= SOGLIA_INVIO),
      n_rdp = sum(kr), rdp_ok = pc(gl_fine_esterni_rdp[kr] <= SOGLIA_RDP),
      rete = pc(tempo_attesa[ko] <= soglia_attesa[ko]))
  }, by = by]
  r[, `:=`(liv_in = livello(in_ok, n_in), liv_inv = livello(inv_ok, n_inv), liv_rdp = livello(rdp_ok, n_rdp))][]
}
tab_es <- function(e, by) {
  r <- e[, {
    k <- !is.na(gl_carico_fine) & !is.na(soglia_esecuzione)
    .(esami = .N, strutture = uniqueN(cdc_accettante), med = q(gl_carico_fine, .5), p90 = q(gl_carico_fine, .9),
      n_es = sum(k), es_ok = pc(gl_carico_fine[k] <= soglia_esecuzione[k]))
  }, by = by]
  r[, liv_es := livello(es_ok, n_es)][]
}
prev <- function(d, by) {
  if (!HA_PREVISTA) return(NULL)
  d[!is.na(scarto_consegna), .(n_prev = .N, rispettata = pc(scarto_consegna <= 0), oltre5 = pc(scarto_consegna > 5),
                                 attesi_med = q(attesi_consegna, .5), effettivi_med = q(tempo_attesa, .5)), by = by]
}

ist <- tab(a, NULL); ist_es <- tab_es(ric, NULL); ist_prev <- prev(a, NULL)
cat("\n== ISTITUTO\n"); print(ist); print(ist_es); print(ist_prev)

dip <- tab(a, "dipartimento")[order(-acc)]
dip_es <- tab_es(ric, "dipartimento")
dip_prev <- prev(a, "dipartimento")
cat("\n== DIPARTIMENTI (accetta)\n"); print(dip)
cat("\n== DIPARTIMENTI (esegue per altri)\n"); print(dip_es[order(-esami)])
cat("\n== DIPARTIMENTI (data prevista alla consegna)\n"); print(dip_prev)

a[, cdc := cdc_accettante]
cdc <- tab(a, c("dipartimento", "cdc", "nome_cdc"))[order(dipartimento, -acc)]
cdc_es <- tab_es(ric, c("dipartimento", "cdc", "nome_cdc"))[order(dipartimento, -esami)]
cat("\n== CENTRI DI COSTO CHE ACCETTANO\n"); print(cdc, nrows = 200)
cat("\n== CENTRI DI COSTO CHE ESEGUONO PER ALTRI\n"); print(cdc_es, nrows = 200)
cat("\n== LIVELLI PER DIPARTIMENTO (centri di costo che accettano)\n")
for (x in c("liv_in", "liv_inv", "liv_rdp")) { cat(x, "\n"); print(dcast(cdc[, .N, by = c("dipartimento", x)], as.formula(paste("dipartimento ~", x)), value.var = "N", fill = 0)) }
cat("liv_es\n"); print(dcast(cdc_es[, .N, by = c("dipartimento", "liv_es")], dipartimento ~ liv_es, value.var = "N", fill = 0))

# sportelli: chi chiude (esame vincolante) le accettazioni di ciascuno sportello
sp <- a[cdc_accettante %in% unname(SPORTELLO_DI) & tipo_accettazione == "IN",
        .(acc = .N), by = c("dipartimento", "cdc", "vinc_cdc_erogante")][order(dipartimento, cdc, -acc)]
cat("\n== SPORTELLI: laboratorio che chiude le accettazioni IN\n"); print(sp, nrows = 100)

meta_dd <- list(periodo = c(format(DATA_MIN), format(DATA_CONSOLIDATA)), soglia_invio = SOGLIA_INVIO, soglia_rdp = SOGLIA_RDP,
             min_casi = MIN_CASI_LIVELLO, data_dati = format(meta$data_dati %||% DATA_MAX))
write_json(list(meta = meta_dd, istituto = ist, istituto_esegue = ist_es, istituto_prevista = ist_prev,
                dipartimenti = dip, dipartimenti_esegue = dip_es, dipartimenti_prevista = dip_prev,
                cdc = cdc, cdc_esegue = cdc_es, sportelli = sp),
           "docs/incontro-dd/dati/numeri_dipartimenti.json", dataframe = "rows", na = "null", auto_unbox = TRUE, digits = NA, pretty = TRUE)
cat("\nscritto docs/incontro-dd/dati/numeri_dipartimenti.json\n")
