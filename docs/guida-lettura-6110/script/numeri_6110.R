suppressMessages(library(data.table))
options(width = 230)
d <- "tautapp/monitoraggio/dati"
meta <- readRDS(file.path(d, "taut_meta.rds"))
an <- as.data.table(readRDS(file.path(d, "taut_anagrafica_cdc.rds")))
nome <- function(x) { o <- an$nome_cdc[match(x, an$cdc)]; ifelse(is.na(o), x, o) }
a <- as.data.table(readRDS(file.path(d, "taut_accettazioni_perimetro.rds")))
a <- a[valida == TRUE & !is.na(tempo_attesa) & data_inizio <= meta$data_consolidamento]
s <- a[cdc_accettante == "6110"]
q <- function(x, p) as.numeric(quantile(x, p, na.rm = TRUE))
cat("totale", nrow(s), " IN", sum(s$tipo_accettazione == "IN"), " OUT", sum(s$tipo_accettazione == "OUT"), "\n")
cat("\n== DISTRIBUZIONE\n")
print(dcast(s[, .N, by = .(tipo_accettazione, g = pmin(tempo_attesa, 16L))][, q := round(100 * N / sum(N), 1), by = tipo_accettazione], g ~ tipo_accettazione, value.var = c("N", "q")))
cat("cumulata OUT: entro 4", round(100 * mean(s[tipo_accettazione == "OUT"]$tempo_attesa <= 4), 1), " entro 7", round(100 * mean(s[tipo_accettazione == "OUT"]$tempo_attesa <= 7), 1), " entro 10", round(100 * mean(s[tipo_accettazione == "OUT"]$tempo_attesa <= 10), 1), "\n")
cat("IN: entro 0", round(100 * mean(s[tipo_accettazione == "IN"]$tempo_attesa <= 0), 1), " entro 1", round(100 * mean(s[tipo_accettazione == "IN"]$tempo_attesa <= 1), 1), "\n")
cat("\n== SETTORE\n")
print(s[, .(n = .N, mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9), entro3 = round(100 * mean(tempo_attesa <= 3), 1)), by = .(settore, tipo_accettazione)][order(settore, tipo_accettazione)])
cat("\n== POSIZIONE FRA I CENTRI DI COSTO (almeno 300 accettazioni del tipo)\n")
r <- a[, .(n = .N, entro3 = round(100 * mean(tempo_attesa <= 3), 1), mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9)), by = .(nome_cdc, tipo_accettazione)][n >= 300]
for (t in c("IN", "OUT")) { x <- r[tipo_accettazione == t][order(-entro3)]; x[, pos := .I]; cat(t, "centri:", nrow(x), "\n"); print(x) }
ro <- a[, .(n = .N, out = round(100 * mean(tipo_accettazione == "OUT"), 1)), by = nome_cdc][n >= 600][order(-out)]; print(ro)
cat("\n== SETTIMANE\n")
w <- s[, .(n = .N, mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9), entro3 = round(100 * mean(tempo_attesa <= 3), 1)), by = .(settimana, tipo_accettazione)]
w[, centro := sum(entro3 * n) / sum(n), by = tipo_accettazione][, es := sqrt(centro * (100 - centro) / n)]
w[, `:=`(inf = round(pmax(0, centro - 3 * es), 1), sup = round(pmin(100, centro + 3 * es), 1))][, fuori := entro3 < inf | entro3 > sup]
print(w[order(tipo_accettazione, settimana), .(settimana, tipo_accettazione, n, mediana, p90, entro3, centro = round(centro, 1), inf, sup, fuori)])
cat("\n== MESI (tutto il periodo, anche provvisorio)\n")
tutti <- as.data.table(readRDS(file.path(d, "taut_accettazioni_perimetro.rds")))[valida == TRUE & cdc_accettante == "6110"]
print(tutti[, .(n = .N, mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9), entro3 = round(100 * mean(tempo_attesa <= 3), 1)), by = .(mese, tipo_accettazione)][order(tipo_accettazione, mese)])
cat("\n== FASI: tabella completa (media, mediana, p90)\n")
f <- s[!is.na(vinc_gl_pre) & !is.na(vinc_gl_tecnica) & !is.na(vinc_gl_post)]
for (col in c("gl_consegna_acc", "vinc_gl_pre", "vinc_gl_tecnica", "vinc_gl_post", "tempo_attesa")) print(f[, .(fase = col, n = .N, media = round(mean(get(col)), 2), mediana = q(get(col), .5), p90 = q(get(col), .9)), by = tipo_accettazione])
cat("quota dell'attesa media OUT per fase:\n"); print(f[tipo_accettazione == "OUT", round(100 * c(consegna = mean(gl_consegna_acc), pre = mean(vinc_gl_pre), analisi = mean(vinc_gl_tecnica), post = mean(vinc_gl_post)) / mean(tempo_attesa), 1)])
print(f[tipo_accettazione == "IN", round(100 * c(consegna = mean(gl_consegna_acc), pre = mean(vinc_gl_pre), analisi = mean(vinc_gl_tecnica), post = mean(vinc_gl_post)) / mean(tempo_attesa), 1)])
cat("\n== OUT 7 tratti: media mediana p90\n")
o <- s[tipo_accettazione == "OUT" & vinc_out == TRUE & !is.na(vinc_gl_acc_programmazione) & !is.na(vinc_gl_prog_invio) & !is.na(vinc_gl_invio_carico) & !is.na(vinc_gl_carico_inizio) & !is.na(vinc_gl_tecnica) & !is.na(vinc_gl_post)]
for (col in c("gl_consegna_acc", "vinc_gl_acc_programmazione", "vinc_gl_prog_invio", "vinc_gl_invio_carico", "vinc_gl_carico_inizio", "vinc_gl_tecnica", "vinc_gl_post", "tempo_attesa")) print(o[, .(fase = col, n = .N, media = round(mean(get(col)), 2), quota = round(100 * mean(get(col)) / mean(tempo_attesa), 1), mediana = q(get(col), .5), p90 = q(get(col), .9))])
cat("per erogante (tutti, n>=15):\n")
print(o[, .(n = .N, attesa = round(mean(tempo_attesa), 1), consegna = round(mean(gl_consegna_acc), 1), acc_prog = round(mean(vinc_gl_acc_programmazione), 1), prog_invio = round(mean(vinc_gl_prog_invio), 1), trasf = round(mean(vinc_gl_invio_carico), 1), sosta = round(mean(vinc_gl_carico_inizio), 1), analisi = round(mean(vinc_gl_tecnica), 1), post = round(mean(vinc_gl_post), 1)), by = .(erogante = nome(vinc_cdc_erogante))][order(-n)][n >= 15])
cat("OUT oltre 10 giorni:", s[tipo_accettazione == "OUT" & tempo_attesa > 10, .N], " per erogante vincolante:\n")
print(s[tipo_accettazione == "OUT" & tempo_attesa > 10, .N, by = .(erogante = nome(vinc_cdc_erogante), esame = substr(vinc_esame, 1, 50))][order(-N)][1:8])
cat("OUT con esame vincolante interno:", s[tipo_accettazione == "OUT" & vinc_out == FALSE, .N], "\n")
cat("\n== OUT: CHI CHIUDE L'ACCETTAZIONE (6110 e Istituto)\n")
for (x in list(list("6110", s), list("Istituto", a))) {
  oc <- x[[2]][tipo_accettazione == "OUT" & !is.na(out_chiusura)]
  cat(x[[1]], ": OUT", nrow(oc), "\n")
  print(oc[, .(n = .N, quota = round(100 * .N / nrow(oc), 1), mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9),
               fine_esterni_rdp = q(gl_fine_esterni_rdp, .5)), by = out_chiusura][order(-n)])
}
cat("6110 'dopo l'esterno', esami che chiudono:\n")
print(s[out_chiusura == "interno dopo l'esterno", .N, by = .(esame = substr(vinc_esame, 1, 60))][order(-N)][1:8])

cat("\n== ESAMI CHE CHIUDONO PER ULTIMI\n")
for (t in c("IN", "OUT")) { tot <- s[tipo_accettazione == t, .N]; cat(t, "\n"); print(s[tipo_accettazione == t, .(n = .N, quota = round(100 * .N / tot, 1), mediana = q(tempo_attesa, .5), p90 = q(tempo_attesa, .9), analisi = q(vinc_gl_tecnica, .5)), by = .(esame = substr(vinc_esame, 1, 62), erogante = nome(vinc_cdc_erogante))][order(-n)][1:10]) }
cat("\n== RUOLI 6110\n")
ric <- as.data.table(readRDS(file.path(d, "taut_esami_ricevuti.rds")))[chiave %in% a$chiave]
inv <- ric[cdc_accettante == "6110"]
cat("inviati", nrow(inv), " misurati", sum(!is.na(inv$gl_consegna_invio)), " mediana", q(inv$gl_consegna_invio, .5), " p90", q(inv$gl_consegna_invio, .9), " entro3", round(100 * mean(inv$gl_consegna_invio <= 3, na.rm = TRUE), 1), "\n")
print(inv[, .(esami = .N, quota = round(100 * .N / nrow(inv), 1), cons_invio = q(gl_consegna_invio, .5), cons_invio_p90 = q(gl_consegna_invio, .9), trasf = q(gl_invio_carico, .5), trasf_p90 = q(gl_invio_carico, .9), carico_fine = q(gl_carico_fine, .5), carico_fine_p90 = q(gl_carico_fine, .9)), by = .(verso = nome(cdc_erogante))][order(-esami)][1:10])
er <- ric[cdc_erogante == "6110"]
cat("ricevuti", nrow(er), " misurati", sum(!is.na(er$gl_carico_fine)), " mediana", q(er$gl_carico_fine, .5), " p90", q(er$gl_carico_fine, .9), " entro3", round(100 * mean(er$gl_carico_fine <= 3, na.rm = TRUE), 1),
    " trasf: n", sum(!is.na(er$gl_invio_carico)), " mediana", q(er$gl_invio_carico, .5), " p90", q(er$gl_invio_carico, .9), " entro3", round(100 * mean(er$gl_invio_carico <= 3, na.rm = TRUE), 1), " prog dopo invio", sum(er$prog_dopo_invio), "\n")

cat("\n== CIFRE CITATE NEL TESTO (stesse regole dell'app)\n")
for (t in c("IN", "OUT")) { x <- a[tipo_accettazione == t]; cat("Istituto", t, nrow(x), " mediana", q(x$tempo_attesa, .5), " p90", q(x$tempo_attesa, .9), " entro3", round(100 * mean(x$tempo_attesa <= 3), 1), "\n") }
cat("Istituto quota OUT", round(100 * mean(a$tipo_accettazione == "OUT"), 1), "\n")
for (t in c("IN", "OUT")) cat("6110", t, "entro5", round(100 * mean(s[tipo_accettazione == t]$tempo_attesa <= 5), 1), " oltre5", round(100 * mean(s[tipo_accettazione == t]$tempo_attesa > 5), 1), "\n")
cat("consegna: 6110 dopo il giorno", sum(s$gc_consegna_acc > 0), round(100 * mean(s$gc_consegna_acc > 0), 1), "media gl", round(mean(s$gl_consegna_acc), 2),
    " | Istituto", round(100 * mean(a$gc_consegna_acc > 0), 1), "\n")
print(a[, .(n = .N, dopo = round(100 * mean(gc_consegna_acc > 0), 1)), by = nome_cdc][n >= 300][order(-dopo)][1:5])
fi <- c("gl_consegna_acc", "vinc_gl_acc_programmazione", "vinc_gl_prog_inizio", "vinc_gl_tecnica", "vinc_gl_post")
for (x in list(list("6110", s), list("Istituto", a))) {
  dd <- x[[2]][tipo_accettazione == "IN", ..fi]; ok <- complete.cases(dd)
  cat("catena IN", x[[1]], ": IN", nrow(dd), " coerenti", sum(ok), round(100 * mean(ok), 1), " medie:", paste(names(dd), round(colMeans(dd[ok]), 2), collapse = " | "), " totale", round(sum(colMeans(dd[ok])), 2), "\n")
}
fo <- c("gl_consegna_acc", "vinc_gl_acc_programmazione", "vinc_gl_prog_invio", "vinc_gl_invio_carico", "vinc_gl_carico_inizio", "vinc_gl_tecnica", "vinc_gl_post")
do <- s[tipo_accettazione == "OUT" & vinc_out == TRUE]
compl <- !is.na(do$vinc_gl_acc_invio) & !is.na(do$vinc_gl_invio_carico) & !is.na(do$vinc_gl_carico_inizio)
cat("nota OUT 6110: vincolante esterno", nrow(do), " complete", sum(compl), " prog dopo invio", sum(compl & do$vinc_prog_dopo_invio %in% TRUE), " descritte", sum(complete.cases(do[, ..fo])), "\n")
cat("p90 settimanale OUT 6110:\n"); print(w[tipo_accettazione == "OUT", .(settimana, p90)])
vp <- as.data.table(readRDS(file.path(d, "taut_volumi_erogante.rds")))[data_inizio >= meta$inizio_perimetro & data_inizio <= meta$data_consolidamento, .(esami = sum(esami), ricevuti = sum(ricevuti)), by = cdc_erogante]
vp[, quota := round(100 * ricevuti / esami, 1)][, nome := nome(cdc_erogante)]
print(vp[cdc_erogante == "6110"]); print(vp[esami >= 500][order(-quota)][1:6])
cat("ricevuti 6110 per inviante:\n"); print(er[, .N, by = .(da = nome(cdc_accettante))][order(-N)][1:4])
