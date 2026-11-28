# =====================================================================
# Funzioni condivise dagli applicativi TAUT (monitoraggio e simulazione)
# =====================================================================
# Formati, riepiloghi dell'attesa e aspetto dei grafici. Il file è
# caricato da Shiny per l'app di monitoraggio (cartella R/, dopo
# global.R) e con source() dall'app di simulazione. Contiene solo
# definizioni: richiede data.table e ggplot2 già caricati.
# =====================================================================

# --- Formati ----------------------------------------------------------

num <- function(x, decimali = 0) {
  ifelse(is.na(x), "–",
         format(round(x, decimali), big.mark = ".", decimal.mark = ",",
                nsmall = decimali, trim = TRUE, scientific = FALSE))
}
perc <- function(x) ifelse(is.na(x), "–", paste0(num(x, 1), "%"))
data_it <- function(x) format(x, "%d/%m/%Y")

quant <- function(x, p) {
  if (all(is.na(x))) return(NA_real_)
  as.numeric(quantile(x, p, na.rm = TRUE, names = FALSE))
}

# --- Riepilogo dell'attesa --------------------------------------------
# Una riga per gruppo: accettazioni, mediana, 75° e 90° percentile,
# quota chiusa entro la soglia (descrittiva, non è un target).

# I conteggi e i quantili per gruppo sono calcolati con R base
# (codici_gruppo, quantili_lista): su questa installazione ogni
# raggruppamento di data.table ha un costo fisso alto, anche su poche
# righe, e le pagine ne facevano decine. I risultati sono identici a
# quelli di quantile() gruppo per gruppo.

riepilogo <- function(dt, per = NULL, soglia = 3) {
  l <- quantili_lista(dt, "tempo_attesa", per, c(mediana = 0.5, p75 = 0.75, p90 = 0.9), soglia = soglia)
  names(l)[names(l) == "casi"] <- "accettazioni"
  l$entro_soglia <- 100 * l$entro / l$accettazioni
  l$entro <- NULL
  setDT(l)[]
}

# Codice intero dei gruppi definiti da una o più colonne. Restituisce
# id (un codice 1..k per riga), k e le chiavi dei k gruppi, in ordine.
codici_gruppo <- function(dt, per) {
  if (is.null(per)) return(list(id = rep(1L, nrow(dt)), k = 1L, chiavi = list()))
  id <- numeric(nrow(dt))
  livelli <- list()
  for (col in per) {
    v <- dt[[col]]
    u <- sort(unique(v), method = "radix", na.last = TRUE)
    livelli[[col]] <- u
    id <- id * length(u) + (match(v, u) - 1)
  }
  usati <- sort(unique(id))
  chiavi <- list()
  resto <- usati
  for (col in rev(per)) {
    m <- length(livelli[[col]])
    chiavi[[col]] <- livelli[[col]][resto %% m + 1]
    resto <- resto %/% m
  }
  list(id = match(id, usati), k = length(usati), chiavi = chiavi[per])
}

# Quantili di una colonna di interi per gruppo, letti dai conteggi.
# Lista con: le chiavi del gruppo, casi (valori non mancanti), una voce
# per ogni quantile richiesto (regola di quantile(), tipo 7), media (se
# richiesta) ed entro = casi con valore <= soglia (se è data una
# soglia). Una posizione per gruppo, in ordine di gruppo; i gruppi con
# soli valori mancanti non compaiono.
quantili_lista <- function(dt, valore, per = NULL, probs = c(mediana = 0.5), soglia = NULL, media = FALSE) {
  g <- codici_gruppo(dt, per)
  x <- dt[[valore]]
  stopifnot(is.integer(x) || is.logical(x))
  ok <- !is.na(x)
  gid <- g$id[ok]
  x <- as.integer(x[ok])
  vuoto <- length(x) == 0
  xmin <- if (vuoto) 0L else min(x)
  m <- if (vuoto) 1 else max(x) - xmin + 1
  cod <- (gid - 1) * m + (x - xmin)
  u <- sort(unique(cod))
  n <- tabulate(match(cod, u), length(u))      # casi per gruppo e valore
  cg <- u %/% m + 1                            # gruppo
  cx <- u %% m + xmin                          # valore
  presenti <- unique(cg)
  pos <- match(cg, presenti)
  casi_g <- if (vuoto) integer() else as.vector(rowsum(n, pos, reorder = FALSE))
  casi <- casi_g[pos]
  cum <- cumsum(n) - c(0, cumsum(casi_g))[pos]
  prima <- cum - n
  out <- lapply(g$chiavi, function(v) v[presenti])
  out$casi <- as.integer(casi_g)
  for (nome in names(probs)) {
    h <- (casi - 1) * probs[[nome]]
    k1 <- floor(h) + 1
    k2 <- pmin(k1 + 1, casi)
    r1 <- which(prima < k1 & k1 <= cum)        # una posizione per gruppo
    r2 <- which(prima < k2 & k2 <= cum)
    out[[nome]] <- cx[r1] + (h[r1] - floor(h[r1])) * (cx[r2] - cx[r1])
  }
  if (media) out$media <- if (vuoto) numeric() else as.vector(rowsum(n * cx, pos, reorder = FALSE)) / casi_g
  if (!is.null(soglia)) out$entro <- if (vuoto) numeric() else as.vector(rowsum(n * (cx <= soglia), pos, reorder = FALSE))
  out
}

quantili_gruppi <- function(...) setDT(quantili_lista(...))[]

# --- Giudizio a tre livelli (solo app di simulazione) ------------------

LIVELLI_GIUDIZIO <- c("Buono", "Attenzione", "Critico")
COLORI_GIUDIZIO <- c(Buono = "#2a9d8f", Attenzione = "#e0a800", Critico = "#c0504d")
giudizio <- function(quota_entro, obiettivo, tolleranza) {
  fifelse(quota_entro >= obiettivo, "Buono",
          fifelse(quota_entro >= obiettivo - tolleranza, "Attenzione", "Critico"))
}

# --- Aspetto ------------------------------------------------------------

COLORI_TIPO <- c(IN = "#3a55a4", OUT = "#e0a800")

tema_grafici <- theme_minimal(base_size = 13, base_family = "sans") +
  theme(
    panel.grid.minor = element_blank(),
    legend.position = "top",
    legend.title = element_blank(),
    text = element_text(colour = "#1f2a3c"),
    axis.text = element_text(colour = "#5b6573"),
    panel.grid.major = element_line(colour = "#eceff3"),
    strip.text = element_text(face = "bold", hjust = 0)
  )
