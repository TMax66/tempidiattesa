# =====================================================================
# TEMPO TECNICO ATTESO (base del target aggiustato per complessità)
# =====================================================================
# Uso, dalla radice del repository, dopo etl_taut.R:
#   Rscript tautapp/monitoraggio/benchmark_taut.R
#
# Non legge il database: parte da dati/taut_esami.rds e
# dati/taut_accettazioni.rds e scrive in dati/:
#   taut_benchmark_esami.rds  tempo tecnico di riferimento per esame
#   taut_tecnico_atteso.rds   tempo tecnico atteso per accettazione IN
#
# Serve solo alla pagina "Simulazione target": non fissa nessun target.
#
# Regola (documento quadro, sezione 4):
# - tempo tecnico di un esame = giorni lavorativi da inizio a fine analisi;
# - riferimento per esame = mediana, 75° e 90° percentile del tempo
#   tecnico osservato, per settore + esame; se il gruppo ha meno di
#   OSSERVAZIONI_MINIME casi si usa il solo esame; se anche così i casi
#   sono pochi l'esame resta senza riferimento;
# - tempo tecnico atteso dell'accettazione = il più alto fra i
#   riferimenti dei suoi esami (ipotesi: esami eseguiti in parallelo).
#
# Base di stima: accettazioni IN, valide e consolidate, flusso DARWIN.
# Limite dichiarato: il riferimento è stimato sugli stessi tempi che
# poi serve a giudicare.
# =====================================================================

suppressMessages({
  library(data.table)
  library(here)
})

OSSERVAZIONI_MINIME <- 30
CARTELLA <- here("tautapp", "monitoraggio", "dati")

acc <- as.data.table(readRDS(file.path(CARTELLA, "taut_accettazioni.rds")))
esami <- as.data.table(readRDS(file.path(CARTELLA, "taut_esami.rds")))

acc_in <- acc[flusso == "DARWIN" & valida == TRUE & tipo_accettazione == "IN",
              .(chiave, settore, consolidata)]
e <- esami[e_esame == TRUE & !is.na(gl_tecnica) & chiave %in% acc_in$chiave,
           .(chiave, nome_prodotto, gl_tecnica)]
e[acc_in, on = "chiave", `:=`(settore = i.settore, consolidata = i.consolidata)]

quantili <- function(x) {
  q <- quantile(x, c(0.5, 0.75, 0.9), names = FALSE)
  list(casi = length(x), mediana = q[1], p75 = q[2], p90 = q[3])
}

base <- e[consolidata == TRUE]
per_settore <- base[, quantili(gl_tecnica), by = .(settore, nome_prodotto)]
per_esame <- base[, quantili(gl_tecnica), by = nome_prodotto]

# Riferimento per ogni coppia settore + esame presente nei dati
rif <- unique(e[, .(settore, nome_prodotto)])
rif <- merge(rif, per_settore, by = c("settore", "nome_prodotto"), all.x = TRUE)
rif <- merge(rif, per_esame, by = "nome_prodotto", all.x = TRUE, suffixes = c("", "_esame"))
rif[, livello := fifelse(!is.na(casi) & casi >= OSSERVAZIONI_MINIME, "settore + esame",
                 fifelse(!is.na(casi_esame) & casi_esame >= OSSERVAZIONI_MINIME, "solo esame",
                         "senza riferimento"))]
for (col in c("casi", "mediana", "p75", "p90")) {
  rif[livello == "solo esame", (col) := get(paste0(col, "_esame"))]
  rif[livello == "senza riferimento", (col) := NA]
}
rif <- rif[, .(settore, nome_prodotto, livello, casi, mediana, p75, p90)]

# Tempo tecnico atteso per accettazione: il riferimento più alto
e <- merge(e, rif, by = c("settore", "nome_prodotto"), all.x = TRUE)
e[, con_rif := !is.na(mediana)]
for (col in c("mediana", "p75", "p90")) e[is.na(get(col)), (col) := -1]
setorder(e, chiave, -mediana)
atteso <- e[, .(
  atteso_mediana = max(mediana),
  atteso_p75 = max(p75),
  atteso_p90 = max(p90),
  esame_riferimento = first(nome_prodotto),
  esami_con_riferimento = sum(con_rif),
  esami = .N
), by = chiave]
for (col in c("atteso_mediana", "atteso_p75", "atteso_p90")) atteso[get(col) < 0, (col) := NA]
atteso[is.na(atteso_mediana), esame_riferimento := NA]

saveRDS(as.data.frame(rif), file.path(CARTELLA, "taut_benchmark_esami.rds"))
saveRDS(as.data.frame(atteso), file.path(CARTELLA, "taut_tecnico_atteso.rds"))

cat("Riferimenti per esame:\n")
print(rif[, .N, by = livello])
cat("\nAccettazioni IN:", nrow(acc_in), "- con tempo tecnico atteso:", sum(!is.na(atteso$atteso_mediana)),
    "- senza:", nrow(acc_in) - sum(!is.na(atteso$atteso_mediana)), "\n")
cat("\nDistribuzione del tempo tecnico atteso (mediana), giorni lavorativi:\n")
print(atteso[, .N, by = .(giorni = pmin(ceiling(atteso_mediana), 10))][order(giorni)])
