# Cifre della proposta di target citate nella guida di Bergamo (6110).
# Carica i dati come l'app (global.R + R/) e applica le stesse regole:
# accettazioni ed esami consolidati, con soglia; livelli 95/90/85, minimo 30 casi.
# Uso (dalla radice del repository): Rscript docs/guida-lettura-6110/script/numeri_target_6110.R
suppressMessages({library(shiny); library(data.table)})
options(width = 230)
setwd("tautapp/monitoraggio")
source("global.R")
for (f in list.files("R", full.names = TRUE)) source(f)
stopifnot(HA_SOGLIE)
q <- function(x, p) as.numeric(quantile(x, p, na.rm = TRUE))
livello <- function(p, n) ifelse(n < MIN_CASI_LIVELLO, "Casi insufficienti", ifelse(p >= 95, "Traguardo", ifelse(p >= 90, "Atteso", ifelse(p >= 85, "Attenzione", "Sotto"))))
a <- acc[data_inizio >= DATA_MIN & data_inizio <= DATA_CONSOLIDATA]
cat("periodo", format(DATA_MIN), format(DATA_CONSOLIDATA), " soglie invio", SOGLIA_INVIO, " rdp", SOGLIA_RDP, " trasf", RIFERIMENTO_TRASFERIMENTO, "\n")

tab <- function(d, by) {
  d[, .(IN = sum(tipo_accettazione == "IN"),
        n_in = sum(tipo_accettazione == "IN" & !is.na(soglia_attesa)),
        in_ok = round(100 * mean((tempo_attesa <= soglia_attesa)[tipo_accettazione == "IN" & !is.na(soglia_attesa)]), 1),
        OUT = sum(tipo_accettazione == "OUT"),
        n_inv = sum(tipo_accettazione == "OUT" & !is.na(gl_invio)),
        inv_ok = round(100 * mean((gl_invio <= SOGLIA_INVIO)[tipo_accettazione == "OUT" & !is.na(gl_invio)]), 1),
        n_rdp = sum(tipo_accettazione == "OUT" & !is.na(gl_fine_esterni_rdp)),
        rdp_ok = round(100 * mean((gl_fine_esterni_rdp <= SOGLIA_RDP)[tipo_accettazione == "OUT" & !is.na(gl_fine_esterni_rdp)]), 1),
        rete = round(100 * mean((tempo_attesa <= soglia_attesa)[tipo_accettazione == "OUT" & !is.na(soglia_attesa)]), 1)),
    by = by][, `:=`(liv_in = livello(in_ok, n_in), liv_inv = livello(inv_ok, n_inv), liv_rdp = livello(rdp_ok, n_rdp))][]
}
cat("\n== ISTITUTO\n"); print(tab(a, NULL))
b <- a[cdc_accettante == "6110"]
cat("\n== BERGAMO\n"); print(tab(b, NULL))
bi <- b[tipo_accettazione == "IN"]
cat("soglia IN Bergamo: mediana", q(bi$soglia_attesa, .5), " distribuzione:\n"); print(bi[, .N, by = soglia_attesa][order(soglia_attesa)][, q := round(100 * N / sum(N), 1)][])
cat("IN Bergamo fuori soglia:", bi[tempo_attesa > soglia_attesa, .N], " senza soglia:", bi[is.na(soglia_attesa), .N], "\n")
cat("esami che chiudono le IN fuori soglia:\n"); print(bi[tempo_attesa > soglia_attesa, .N, by = .(esame = substr(vinc_esame, 1, 60), soglia_attesa)][order(-N)][1:8])
cat("soglie per esame che chiude IN (piu frequenti):\n"); print(bi[, .(n = .N, soglia = q(soglia_attesa, .5), entro = round(100 * mean(tempo_attesa <= soglia_attesa, na.rm = TRUE), 1)), by = .(esame = substr(vinc_esame, 1, 60))][order(-n)][1:6])
bo <- b[tipo_accettazione == "OUT"]
cat("OUT Bergamo: invio fuori soglia", bo[gl_invio > SOGLIA_INVIO, .N], " rdp fuori", bo[gl_fine_esterni_rdp > SOGLIA_RDP, .N], " rete fuori", bo[tempo_attesa > soglia_attesa, .N], " soglia attesa OUT mediana", q(bo$soglia_attesa, .5), "\n")
cat("OUT rete fuori soglia per erogante vincolante:\n"); print(bo[tempo_attesa > soglia_attesa, .N, by = .(erogante = vinc_cdc_erogante)][order(-N)][1:6])
pa <- bo[out_chiusura == "interno in parallelo"]; cat("parallelo: n", nrow(pa), " entro", sum(pa$tempo_attesa <= pa$soglia_interni, na.rm = TRUE), "\n")

cat("\n== CENTRI DI COSTO (tabella dell'app al livello centro di costo)\n")
r <- tab(a, "nome_cdc")
print(r[order(-(IN + OUT))])
for (x in c("liv_in", "liv_inv", "liv_rdp")) { cat(x, ":\n"); print(table(r[[x]])) }
cat("\n== DIPARTIMENTO DI BERGAMO:", unique(b$dipartimento), "\n")
print(tab(a[dipartimento == unique(b$dipartimento)], "nome_cdc")[order(-(IN + OUT))])

cat("\n== ESEGUE (ricevuti)\n")
ric <- ricevuti[data_inizio >= DATA_MIN & data_inizio <= DATA_CONSOLIDATA]
es <- function(e) {
  ok <- !is.na(e$gl_carico_fine) & !is.na(e$soglia_esecuzione)
  cat(" esami", nrow(e), " con carico", sum(!is.na(e$gl_carico_fine)), " mediana", q(e$gl_carico_fine, .5), " p90", q(e$gl_carico_fine, .9),
      " | con soglia", sum(ok), " entro", round(100 * mean(e$gl_carico_fine[ok] <= e$soglia_esecuzione[ok]), 1), livello(100 * mean(e$gl_carico_fine[ok] <= e$soglia_esecuzione[ok]), sum(ok)),
      " senza soglia", round(100 * mean(is.na(e$soglia_esecuzione)), 1), " trasf mediana", q(e$gl_invio_carico, .5), "\n")
}
cat("Istituto"); es(ric); cat("Bergamo"); es(ric[cdc_erogante == "6110"])
eb <- ric[cdc_erogante == "6110"]
print(eb[, .(n = .N, soglia = q(soglia_esecuzione, .5), mediana = q(gl_carico_fine, .5), entro = round(100 * mean(gl_carico_fine <= soglia_esecuzione, na.rm = TRUE), 1)), by = .(esame = substr(nome_prodotto, 1, 60))][order(-n)][1:6])
print(eb[, .N, by = .(da = cdc_accettante)][order(-N)][1:4])
cat("tutti i ricevuti (anche non consolidati) Bergamo:", ricevuti[cdc_erogante == "6110", .N], "\n")
