# Confronto fra le tabelle prima (copia del 15/11) e dopo le nuove regole.
# Uso: Rscript verifica_etl.R <cartella prima> <cartella dopo>
suppressMessages(library(data.table))
options(width = 200)
arg <- commandArgs(trailingOnly = TRUE)
prima <- as.data.table(readRDS(file.path(arg[1], "taut_accettazioni.rds")))
dopo <- as.data.table(readRDS(file.path(arg[2], "taut_accettazioni.rds")))
esami <- as.data.table(readRDS(file.path(arg[2], "taut_esami.rds")))
meta <- readRDS(file.path(arg[2], "taut_meta.rds"))
cat("Prima:", nrow(prima), "accettazioni. Dopo:", nrow(dopo), "\n")

m <- merge(prima[, .(chiave, flusso, valida_p = valida, motivo_p = motivo_esclusione, ta_p = tempo_attesa,
                     tipo_p = tipo_accettazione, data_acc_p = data_acc, rdp_p = data_rdp)],
           dopo, by = c("chiave", "flusso"))
cat("In comune:", nrow(m), " solo prima:", nrow(prima) - nrow(m), " solo dopo:", nrow(dopo) - nrow(m), "\n")

cat("\n== 1. Validità: prima x dopo (accettazioni in comune)\n")
print(m[, .N, by = .(flusso, valida_p, valida, motivo = fifelse(valida, "", motivo_esclusione))][order(flusso, valida_p, valida, -N)])

cat("\n== 2. Chi era valido e ora non lo è: motivo e natura\n")
x <- m[valida_p == TRUE & valida == FALSE]
print(x[, .N, by = .(motivo_esclusione, serie9 = as.numeric(numero_accettaz) >= 9e6, vinc_esame = fifelse(is.na(vinc_esame), "(nessun esame)", "esame presente"))])

cat("\n== 3. Misura dall'accettazione: identica a prima? (valide prima e dopo, stesse date)\n")
v <- m[valida_p == TRUE & valida == TRUE]
cat("valide prima e dopo:", nrow(v), "\n")
cat("data_acc cambiata:", v[, sum(data_acc != data_acc_p)], " data_rdp cambiata:", v[, sum(data_rdp != rdp_p)], "\n")
s <- v[data_acc == data_acc_p & data_rdp == rdp_p]
cat("tempo_attesa_accettazione (dopo) diverso da tempo_attesa (prima):", s[, sum(tempo_attesa_accettazione != ta_p)], "su", nrow(s), "\n")
cat("tipo cambiato:", v[, sum(tipo_accettazione != tipo_p)], "\n")
print(v[tipo_accettazione != tipo_p, .N, by = .(tipo_p, tipo_accettazione, anno_accettaz)])

cat("\n== 4. Dove cambia il tempo di attesa\n")
v[, diff := tempo_attesa - tempo_attesa_accettazione]
print(v[, .(n = .N, cambiate = sum(diff != 0), consegna = sum(fonte_inizio == "consegna")), by = .(anno = substr(mese, 1, 4), flusso)][order(flusso, anno)])
cat("cambiate senza consegna anticipata (deve essere 0):", v[diff != 0 & !(fonte_inizio == "consegna" & data_inizio < data_acc), .N], "\n")
cat("differenze negative (deve essere 0):", v[diff < 0, .N], "\n")
cat("2025: tempo_attesa diverso da prima:", v[anno_accettaz == "2025" & data_rdp == rdp_p, sum(tempo_attesa != ta_p)], "\n")
print(v[, .N, by = .(mese, fonte_inizio)][, dcast(.SD, mese ~ fonte_inizio, value.var = "N", fill = 0)][mese >= "2026-04"])

cat("\n== 5. Ricalcolo indipendente dell'attesa (giorno per giorno, R base) su 2.000 accettazioni del perimetro\n")
source(file.path(dirname(arg[2]), "R", "taut_funzioni.R"), encoding = "UTF-8")
set.seed(1)
p <- dopo[flusso == "DARWIN" & valida == TRUE & nel_perimetro == TRUE]
camp <- p[sample(.N, 2000)]
fest <- festivi_nazionali(2026:2027)
lento <- function(da, a) {
  if (a <= da) return(0L)
  g <- seq(da + 1, a, by = "day")
  sum(!(format(g, "%u") %in% c("6", "7")) & !(g %in% fest))
}
ind <- mapply(lento, camp$data_inizio, camp$data_rdp)
cat("diversi:", sum(ind != camp$tempo_attesa), "su 2000\n")
ini <- fifelse(!is.na(camp$data_ricezione), camp$data_ricezione, camp$data_acc)
cat("data_inizio diversa dalla regola:", sum(ini != camp$data_inizio), "\n")

cat("\n== 6. Somma delle fasi = attesa (perimetro, accettazioni con fasi)\n")
f <- p[!is.na(vinc_gl_pre) & !is.na(vinc_gl_tecnica) & !is.na(vinc_gl_post)]
cat("con fasi:", nrow(f), "su", nrow(p), "\n")
cat("somma 4 fasi diversa dall'attesa:", f[, sum(gl_consegna_acc + vinc_gl_pre + vinc_gl_tecnica + vinc_gl_post != tempo_attesa)], "\n")
fi <- f[!is.na(vinc_gl_acc_programmazione) & !is.na(vinc_gl_prog_inizio)]
cat("catena IN/OUT con programmazione coerente:", nrow(fi), " somma diversa:",
    fi[, sum(gl_consegna_acc + vinc_gl_acc_programmazione + vinc_gl_prog_inizio + vinc_gl_tecnica + vinc_gl_post != tempo_attesa)], "\n")
fo <- f[tipo_accettazione == "OUT" & vinc_out == TRUE & !is.na(vinc_gl_acc_programmazione) & !is.na(vinc_gl_prog_invio) &
          !is.na(vinc_gl_invio_carico) & !is.na(vinc_gl_carico_inizio)]
cat("percorso OUT a 7 tratti:", nrow(fo), " somma diversa:",
    fo[, sum(gl_consegna_acc + vinc_gl_acc_programmazione + vinc_gl_prog_invio + vinc_gl_invio_carico +
               vinc_gl_carico_inizio + vinc_gl_tecnica + vinc_gl_post != tempo_attesa)], "\n")

cat("\n== 7. Perimetro\n")
cat("data dei dati:", format(meta$data_dati), " consolidamento:", format(meta$data_consolidamento), " inizio perimetro:", format(meta$inizio_perimetro), "\n")
print(meta$perimetro)
cat("prestazioni serie 9 rimaste valide:", dopo[valida == TRUE & flusso == "DARWIN" & as.numeric(numero_accettaz) >= 9e6, .N], "\n")
cat("Maggiorazione semplice come esame vincolante:", dopo[valida == TRUE & vinc_esame %in% "Maggiorazione semplice", .N], "\n")
cat("consegna dopo accettazione nel perimetro:", p[!is.na(data_ricezione) & data_ricezione > data_acc, .N], "\n")
print(p[, .(n = .N, consolidate = sum(consolidata), mediana = as.numeric(median(tempo_attesa)), p90 = as.numeric(quantile(tempo_attesa, .9)),
            entro3 = round(100 * mean(tempo_attesa <= 3), 1), entro3_da_acc = round(100 * mean(tempo_attesa_accettazione <= 3), 1)), by = .(tipo_accettazione, consolidata)])

cat("\n== 8. Accettazioni OUT: chi chiude (regola del 24/11/2026)\n")
if ("out_chiusura" %in% names(dopo)) {
  cat("IN con indicazione (deve essere 0):", dopo[tipo_accettazione == "IN" & !is.na(out_chiusura), .N],
      " OUT senza indicazione (deve essere 0):", dopo[tipo_accettazione == "OUT" & is.na(out_chiusura), .N], "\n")
  # ricalcolo indipendente dalla tabella degli esami, senza la funzione della procedura
  es <- esami[e_esame == TRUE & chiave %in% dopo[tipo_accettazione == "OUT", chiave]]
  fo <- tapply(as.integer(es$fine_analisi[es$esame_out]), es$chiave[es$esame_out], max)
  fi <- tapply(as.integer(es$fine_analisi[!es$esame_out]), es$chiave[!es$esame_out], max)
  int <- es[esame_out == FALSE]
  # fra gli interni che finiscono per ultimi, quello con l'analisi più lunga (inizio più lontano)
  int <- int[as.integer(fine_analisi) == fi[chiave]]
  ini <- tapply(as.integer(int$inizio_analisi), int$chiave, min)
  o <- dopo[tipo_accettazione == "OUT", .(chiave, flusso, valida, nel_perimetro, consolidata, out_chiusura, tempo_attesa, vinc_out,
                                         out_fine_esterni, gl_fine_esterni_rdp, data_rdp)]
  o[, `:=`(fo = fo[chiave], fi = fi[chiave], ini = ini[chiave])]
  o[, atteso := fifelse(is.na(fi) | fi <= fo, "esterno", fifelse(ini < fo, "interno in parallelo", "interno dopo l'esterno"))]
  cat("diversi dal ricalcolo indipendente (deve essere 0):", o[atteso != out_chiusura, .N], "su", nrow(o), "\n")
  cat("fine dell'ultimo esterno diversa (deve essere 0):", o[as.integer(out_fine_esterni) != fo, .N], "\n")
  cat("chiude un interno ma esame vincolante esterno (deve essere 0):", o[out_chiusura != "esterno" & vinc_out == TRUE, .N], "\n")
  # come per le fasi: in circa il 3% degli OUT il Rapporto di Prova è datato prima della fine dell'esame esterno
  cat("fine esterni -> RdP non calcolabile fra le valide (RdP prima della fine dell'ultimo esterno):", o[valida == TRUE & is.na(gl_fine_esterni_rdp), .N],
      " di cui per altra causa (deve essere 0):", o[valida == TRUE & is.na(gl_fine_esterni_rdp) & !(data_rdp < out_fine_esterni), .N], "\n")
  cat("-- perimetro, valide e consolidate\n")
  print(o[flusso == "DARWIN" & valida == TRUE & nel_perimetro == TRUE & consolidata == TRUE,
          .(n = .N, mediana = as.numeric(median(tempo_attesa)), p90 = as.numeric(quantile(tempo_attesa, .9)),
            entro3 = round(100 * mean(tempo_attesa <= 3), 1)), by = out_chiusura][order(out_chiusura)][, quota := round(100 * n / sum(n), 1)][])
  cat("-- tutto dal 2025, valide\n")
  print(o[flusso == "DARWIN" & valida == TRUE, .N, by = out_chiusura][order(out_chiusura)][, quota := round(100 * N / sum(N), 1)][])
  print(meta$perimetro$chiusura_out)
}

cat("\n== 9. Colonne già presenti prima: valori cambiati (accettazioni in comune)\n")
comuni <- setdiff(intersect(names(prima), names(dopo)), c("chiave", "flusso"))
mm <- merge(prima, dopo, by = c("chiave", "flusso"), suffixes = c(".p", ".d"))
diversi <- vapply(comuni, function(col) {
  x <- mm[[paste0(col, ".p")]]; y <- mm[[paste0(col, ".d")]]
  sum(!(is.na(x) & is.na(y)) & (is.na(x) != is.na(y) | x != y), na.rm = TRUE)
}, numeric(1))
print(diversi[diversi > 0])
cat("accettazioni con tipo IN/OUT diverso:", diversi[["tipo_accettazione"]], "\n")

vol <- as.data.table(readRDS(file.path(arg[2], "taut_volumi_erogante.rds")))
cat("volumi: righe", nrow(vol), " esami", sum(vol$esami), " = esami validi", esami[e_esame == TRUE & valida == TRUE, .N], "\n")
