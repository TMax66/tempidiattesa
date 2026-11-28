# =====================================================================
# Soglie per l'app di monitoraggio: IN, OUT e ruolo di chi esegue
# =====================================================================
# Uso, dalla radice del repository, dopo etl_taut.R:
#   Rscript tautapp/metodo-target/soglie_monitoraggio_2026.R
#
# Ipotesi tecnica, nessun target è deciso. Serve a mostrare l'app
# completa: i riferimenti sono stimati sui soli dati 2026 (accettazioni
# DARWIN valide e consolidate con inizio dell'attesa nel 2026).
#
# Regola (la stessa per tutti i tratti): il tempo entro cui l'Istituto
# compie il tratto nel 90% dei casi, arrotondato al giorno intero.
#  1. Attesa intera dell'accettazione (IN e OUT): per ogni esame il tempo
#     dall'inizio dell'attesa (consegna, o accettazione dove manca) alla
#     fine dell'analisi, per settore + esame + eseguito in sede / altrove
#     (ripiego su esame + in sede / altrove sotto i 30 casi); per
#     l'accettazione vale il riferimento più alto fra i suoi esami.
#  2. Chi esegue per altri: per ogni esame il tempo dalla presa in carico
#     alla fine dell'analisi, per esame (almeno 30 casi). Unità = esame.
#  3. Chi accetta e invia: due soglie fisse, consegna -> ultimo invio e
#     fine dell'ultimo esame esterno -> RdP.
#  4. Trasferimento (invio -> presa in carico): solo riferimento di
#     Istituto, non attribuito a un centro.
#
# Base dei tratti 2, 3 e 4 (modifica del 28/11/2026, decisione dell'utente):
# solo consegne nel perimetro (dal 27/07/2026), cioè da quando le date di
# invio e di presa in carico sono registrate in modo completo. Prima del
# perimetro queste date esistono per poche accettazioni anomale (esami
# aggiunti o rimandati mesi dopo, attese di 100-200 giorni) che alzavano
# la soglia dell'invio da 5 a 6 giorni. Il tratto 1 resta sul 2026.
#
# Non legge il database. Scrive in tautapp/metodo-target/dati/:
#   taut_soglie_accettazioni_2026.rds   una riga per accettazione valida 2026
#   taut_soglie_esami_2026.rds          riferimento per settore + esame + sede
#   taut_soglie_esami_eseguiti_2026.rds riferimento per esame (chi esegue)
#   taut_soglie_meta_2026.rds           soglie fisse, basi, numeri di controllo
#   soglie2026_cdc_accetta.csv, soglie2026_cdc_esegue.csv
# =====================================================================

suppressMessages({
  library(data.table)
  library(here)
})
options(width = 220)

OSSERVAZIONI_MINIME <- 30
PERCENTILE <- 0.90
MIN_CDC <- 100L
DIR_DATI <- here("tautapp", "monitoraggio", "dati")
DIR_OUT <- here("tautapp", "metodo-target", "dati")
dir.create(DIR_OUT, showWarnings = FALSE, recursive = TRUE)
q3 <- function(x) as.list(setNames(as.numeric(quantile(x, c(0.5, 0.75, PERCENTILE), names = FALSE)), c("mediana", "p75", "p90")))
pct <- function(v) round(100 * mean(v, na.rm = TRUE), 1)

# --- Accettazioni ed esami del 2026 -------------------------------------
acc <- as.data.table(readRDS(file.path(DIR_DATI, "taut_accettazioni.rds")))
a <- acc[flusso == "DARWIN" & valida == TRUE & mese >= "2026-01" & !is.na(tempo_attesa),
         .(chiave, tipo_accettazione, settore, consolidata, nel_perimetro, tempo_attesa, gl_consegna_acc,
           out_chiusura, gl_fine_esterni_rdp, cdc_accettante, nome_cdc)]
rm(acc)
esami <- as.data.table(readRDS(file.path(DIR_DATI, "taut_esami.rds")))
e <- esami[e_esame == TRUE & !is.na(gl_tecnica) & !is.na(gl_pre_analitica) & chiave %in% a$chiave,
           .(chiave, nome_prodotto, esame_out, gl_pre_analitica, gl_tecnica, gl_consegna_invio, gl_invio_carico)]
rm(esami); invisible(gc())
e[a, on = "chiave", `:=`(settore = i.settore, consolidata = i.consolidata, nel_perimetro = i.nel_perimetro, consegna = i.gl_consegna_acc)]
e[, risultato := consegna + gl_pre_analitica + gl_tecnica]

# --- 1. Attesa intera: riferimento per esame e soglia dell'accettazione --
base <- e[consolidata == TRUE]
per_settore <- base[, c(.(casi = .N), q3(risultato)), by = .(settore, nome_prodotto, esame_out)]
per_esame <- base[, c(.(casi = .N), q3(risultato)), by = .(nome_prodotto, esame_out)]
rif <- unique(e[, .(settore, nome_prodotto, esame_out)])
rif <- merge(rif, per_settore, by = c("settore", "nome_prodotto", "esame_out"), all.x = TRUE)
rif <- merge(rif, per_esame, by = c("nome_prodotto", "esame_out"), all.x = TRUE, suffixes = c("", "_esame"))
rif[, livello := fifelse(!is.na(casi) & casi >= OSSERVAZIONI_MINIME, "settore + esame",
                 fifelse(!is.na(casi_esame) & casi_esame >= OSSERVAZIONI_MINIME, "solo esame", "senza riferimento"))]
for (col in c("casi", "mediana", "p75", "p90")) {
  rif[livello == "solo esame", (col) := get(paste0(col, "_esame"))]
  rif[livello == "senza riferimento", (col) := NA]
}
rif <- rif[, .(settore, nome_prodotto, esame_out, livello, casi, risultato_mediana = mediana, risultato_p75 = p75, risultato_p90 = p90)]

e[rif, on = c("settore", "nome_prodotto", "esame_out"), rif90 := i.risultato_p90]
e[is.na(rif90), rif90 := -1]
setorder(e, chiave, -rif90, nome_prodotto)
sog <- e[, .(atteso = max(rif90), esame_critico = first(nome_prodotto), critico_out = first(esame_out), esami = .N), by = chiave]
sog[atteso < 0, `:=`(atteso = NA, esame_critico = NA, critico_out = NA)]
sog[, soglia_attesa := as.integer(ceiling(atteso))]
# Soglia sui soli esami eseguiti in sede (per gli OUT chiusi da un esame interno in parallelo)
interni <- e[esame_out == FALSE, .(atteso_interni = max(rif90)), by = chiave]
interni[atteso_interni < 0, atteso_interni := NA]
sog[interni, on = "chiave", soglia_interni := as.integer(ceiling(i.atteso_interni))]
# Tratto di chi accetta negli OUT: consegna -> ultimo invio
invio <- e[esame_out == TRUE & !is.na(gl_consegna_invio), .(gl_invio = max(gl_consegna_invio)), by = chiave]
sog[invio, on = "chiave", gl_invio := i.gl_invio]
a <- merge(a, sog[, .(chiave, soglia_attesa, soglia_interni, esame_critico, critico_out, esami, gl_invio)], by = "chiave", all.x = TRUE)
a[tipo_accettazione == "IN", `:=`(soglia_interni = NA_integer_, gl_invio = NA_integer_)]

# --- 3. e 4. Soglie fisse dei tratti degli OUT ---------------------------
cons <- a[consolidata == TRUE]
out <- cons[tipo_accettazione == "OUT" & nel_perimetro == TRUE]   # tratti 3 e 4: solo perimetro
SOGLIA_INVIO <- as.integer(ceiling(quantile(out$gl_invio, PERCENTILE, na.rm = TRUE)))
SOGLIA_RDP <- as.integer(ceiling(quantile(out$gl_fine_esterni_rdp, PERCENTILE, na.rm = TRUE)))
tras <- e[esame_out == TRUE & consolidata == TRUE & nel_perimetro == TRUE & !is.na(gl_invio_carico), gl_invio_carico]
RIF_TRASFERIMENTO <- as.integer(ceiling(quantile(tras, PERCENTILE)))

# --- 2. Chi esegue per altri: presa in carico -> fine analisi -----------
ric <- as.data.table(readRDS(file.path(DIR_DATI, "taut_esami_ricevuti.rds")))
ric <- ric[chiave %in% a$chiave & !is.na(gl_carico_fine), .(chiave, cdc_accettante, cdc_erogante, nome_prodotto, gl_carico_fine)]
ric[a, on = "chiave", `:=`(consolidata = i.consolidata, nel_perimetro = i.nel_perimetro)]
rif_es <- ric[consolidata == TRUE & nel_perimetro == TRUE, c(.(casi = .N), q3(gl_carico_fine)), by = nome_prodotto]
setnames(rif_es, c("mediana", "p75", "p90"), paste0("carico_fine_", c("mediana", "p75", "p90")))
rif_es[, soglia_esecuzione := fifelse(casi >= OSSERVAZIONI_MINIME, as.integer(ceiling(carico_fine_p90)), NA_integer_)]
ric[rif_es, on = "nome_prodotto", soglia_esecuzione := i.soglia_esecuzione]
ana <- as.data.table(readRDS(file.path(DIR_DATI, "taut_anagrafica_cdc.rds")))
ric[ana, on = c(cdc_erogante = "cdc"), nome_erogante := i.nome_cdc]

# --- Scrittura -----------------------------------------------------------
meta <- list(
  eseguita_il = Sys.time(), percentile = PERCENTILE, osservazioni_minime = OSSERVAZIONI_MINIME,
  base = "accettazioni DARWIN valide e consolidate con inizio dell'attesa nel 2026; tratti con le date di processo (invio, RdP dopo gli esterni, trasferimento, presa in carico -> fine analisi) solo dal 27/07/2026",
  soglia_invio = SOGLIA_INVIO, soglia_rdp_dopo_esterni = SOGLIA_RDP, riferimento_trasferimento = RIF_TRASFERIMENTO,
  accettazioni_base = cons[, .N, by = tipo_accettazione], esami_eseguiti_base = ric[consolidata == TRUE & nel_perimetro == TRUE, .N]
)
saveRDS(as.data.frame(a[, .(chiave, tipo_accettazione, soglia_attesa, soglia_interni, esame_critico, critico_out, esami, gl_invio)]),
        file.path(DIR_OUT, "taut_soglie_accettazioni_2026.rds"))
saveRDS(as.data.frame(rif), file.path(DIR_OUT, "taut_soglie_esami_2026.rds"))
saveRDS(as.data.frame(rif_es), file.path(DIR_OUT, "taut_soglie_esami_eseguiti_2026.rds"))
saveRDS(meta, file.path(DIR_OUT, "taut_soglie_meta_2026.rds"))

# --- Numeri di controllo -------------------------------------------------
cat("Soglie fisse (giorni lavorativi): invio entro", SOGLIA_INVIO, "- RdP dopo l'ultimo esame esterno entro", SOGLIA_RDP,
    "- riferimento trasferimento", RIF_TRASFERIMENTO, "\n")
cat("\nRiferimenti per esame (attesa intera):\n"); print(rif[, .N, keyby = .(esame_out, livello)])
cat("\nRiferimenti per esame (chi esegue):", nrow(rif_es), "esami, con soglia", sum(!is.na(rif_es$soglia_esecuzione)), "\n")

riepilogo <- function(d, etichetta) {
  o <- d[tipo_accettazione == "OUT"]
  data.table(
    base = etichetta,
    n_in = d[tipo_accettazione == "IN", .N], in_senza_rif = d[tipo_accettazione == "IN", sum(is.na(soglia_attesa))],
    in_entro = d[tipo_accettazione == "IN", pct(tempo_attesa <= soglia_attesa)],
    n_out = nrow(o), out_senza_rif = sum(is.na(o$soglia_attesa)), out_entro = pct(o$tempo_attesa <= o$soglia_attesa),
    out_n_invio = sum(!is.na(o$gl_invio)), out_invio_entro = pct(o$gl_invio <= SOGLIA_INVIO),
    out_n_rdp = sum(!is.na(o$gl_fine_esterni_rdp)), out_rdp_entro = pct(o$gl_fine_esterni_rdp <= SOGLIA_RDP),
    parallelo_n = o[out_chiusura == "interno in parallelo", .N],
    parallelo_entro_interni = o[out_chiusura == "interno in parallelo", pct(tempo_attesa <= soglia_interni)]
  )
}
per <- cons[nel_perimetro == TRUE]
cat("\nIstituto:\n"); print(rbind(riepilogo(cons, "2026 consolidato"), riepilogo(per, "perimetro consolidato")))
cat("\nDistribuzione della soglia dell'attesa intera (2026 consolidato):\n")
print(dcast(cons[, .N, by = .(tipo_accettazione, giorni = pmin(soglia_attesa, 15L))], giorni ~ tipo_accettazione, value.var = "N"))
cat("\nDistribuzione dei tratti OUT (perimetro consolidato), quantili 50/75/90/95:\n")
print(rbind(invio = quantile(out$gl_invio, c(.5, .75, .9, .95), na.rm = TRUE),
            rdp = quantile(out$gl_fine_esterni_rdp, c(.5, .75, .9, .95), na.rm = TRUE),
            trasferimento = quantile(tras, c(.5, .75, .9, .95))))
rc <- ric[consolidata == TRUE]
cat("\nChi esegue: esami", nrow(rc), "- senza soglia", sum(is.na(rc$soglia_esecuzione)), "- entro soglia", pct(rc$gl_carico_fine <= rc$soglia_esecuzione),
    "% (perimetro:", pct(rc[nel_perimetro == TRUE, gl_carico_fine <= soglia_esecuzione]), "%)\n")

# --- Centri di costo -----------------------------------------------------
cdc_acc <- cons[, .(
  in_n = sum(tipo_accettazione == "IN"),
  in_entro = pct((tempo_attesa <= soglia_attesa)[tipo_accettazione == "IN"]),
  out_n = sum(tipo_accettazione == "OUT"),
  out_entro = pct((tempo_attesa <= soglia_attesa)[tipo_accettazione == "OUT"]),
  out_invio_entro = pct((gl_invio <= SOGLIA_INVIO)[tipo_accettazione == "OUT"]),
  out_rdp_entro = pct((gl_fine_esterni_rdp <= SOGLIA_RDP)[tipo_accettazione == "OUT"]),
  per_in_n = sum(tipo_accettazione == "IN" & nel_perimetro),
  per_in_entro = pct((tempo_attesa <= soglia_attesa)[tipo_accettazione == "IN" & nel_perimetro]),
  per_out_n = sum(tipo_accettazione == "OUT" & nel_perimetro),
  per_out_entro = pct((tempo_attesa <= soglia_attesa)[tipo_accettazione == "OUT" & nel_perimetro])
), by = .(cdc = nome_cdc)]
cdc_es <- rc[, .(esami = .N, senza_soglia = sum(is.na(soglia_esecuzione)), entro = pct(gl_carico_fine <= soglia_esecuzione),
                 mediana = as.numeric(median(gl_carico_fine)), p90 = as.numeric(quantile(gl_carico_fine, .9))),
             by = .(cdc = fifelse(is.na(nome_erogante), cdc_erogante, nome_erogante))]
fwrite(cdc_acc[order(-in_n)], file.path(DIR_OUT, "soglie2026_cdc_accetta.csv"), sep = ";", dec = ",")
fwrite(cdc_es[order(-esami)], file.path(DIR_OUT, "soglie2026_cdc_esegue.csv"), sep = ";", dec = ",")

fasce <- function(q) table(cut(q, c(-Inf, 85, 90, 95, Inf), right = FALSE, labels = c("sotto 85", "85-90", "90-95", "95 e oltre")))
cat("\n== Chi accetta, IN (centri con almeno", MIN_CDC, "IN):\n"); x <- cdc_acc[in_n >= MIN_CDC]
print(fasce(x$in_entro)); print(x[order(in_entro), .(cdc = substr(cdc, 1, 46), in_n, in_entro, per_in_n, per_in_entro)])
cat("\n== Chi accetta, OUT (centri con almeno", MIN_CDC, "OUT):\n"); x <- cdc_acc[out_n >= MIN_CDC]
print(fasce(x$out_entro)); print(x[order(out_entro), .(cdc = substr(cdc, 1, 46), out_n, out_entro, out_invio_entro, out_rdp_entro, per_out_n, per_out_entro)])
cat("\n== Chi esegue per altri (centri con almeno", MIN_CDC, "esami):\n"); x <- cdc_es[esami >= MIN_CDC]
print(fasce(x$entro)); print(x[order(entro), .(cdc = substr(cdc, 1, 46), esami, senza_soglia, entro, mediana, p90)])
