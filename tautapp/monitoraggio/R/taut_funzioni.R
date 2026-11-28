# =====================================================================
# Regole condivise del tempo di attesa dell'utenza (TAUT)
# =====================================================================
# Unico punto in cui sono scritte le convenzioni di misura. Il file è
# usato dalla procedura dati (etl_taut.R) e dall'applicativo: Shiny
# carica da solo i file della cartella R/.
# Usa solo R base.
# =====================================================================

# --- Festività nazionali ---------------------------------------------

pasqua <- function(anno) {
  # Algoritmo gregoriano anonimo (Meeus/Jones/Butcher)
  a <- anno %% 19; b <- anno %/% 100; c <- anno %% 100
  d <- b %/% 4; e <- b %% 4; f <- (b + 8) %/% 25; g <- (b - f + 1) %/% 3
  h <- (19 * a + b - d - g + 15) %% 30
  i <- c %/% 4; k <- c %% 4
  l <- (32 + 2 * e + 2 * i - h - k) %% 7
  m <- (a + 11 * h + 22 * l) %/% 451
  mese <- (h + l - 7 * m + 114) %/% 31
  giorno <- ((h + l - 7 * m + 114) %% 31) + 1
  as.Date(sprintf("%d-%02d-%02d", anno, mese, giorno))
}

festivi_nazionali <- function(anni) {
  fissi <- c("01-01", "01-06", "04-25", "05-01", "06-02", "08-15",
             "11-01", "12-08", "12-25", "12-26")
  out <- as.Date(as.vector(outer(anni, fissi, paste, sep = "-")))
  out <- c(out, pasqua(anni) + 1)                      # lunedì dell'Angelo
  # San Francesco (4 ottobre), festa nazionale dal 2026
  anni_sf <- anni[anni >= 2026]
  if (length(anni_sf) > 0) out <- c(out, as.Date(paste0(anni_sf, "-10-04")))
  sort(unique(out))
}

# --- Giorni lavorativi ------------------------------------------------
# Giorni dal lunedì al venerdì fra due date: il giorno iniziale non è
# contato, quello finale sì (stessa data = 0). Con festivi = TRUE le
# festività nazionali non sono contate. NA se manca una data o se la
# fine precede l'inizio.

giorni_lavorativi <- function(data_inizio, data_fine, festivi = TRUE) {
  data_inizio <- as.Date(data_inizio)
  data_fine <- as.Date(data_fine)
  out <- rep(NA_integer_, length(data_inizio))
  ok <- !is.na(data_inizio) & !is.na(data_fine) & data_fine >= data_inizio
  if (!any(ok)) return(out)

  da <- min(data_inizio[ok])
  a <- max(data_fine[ok])
  calendario <- seq(da, a, by = "day")
  giorno_sett <- as.POSIXlt(calendario)$wday            # 0 = domenica
  lavorativo <- giorno_sett >= 1 & giorno_sett <= 5
  if (festivi) {
    anni <- as.integer(format(da, "%Y")):as.integer(format(a, "%Y"))
    lavorativo <- lavorativo & !(calendario %in% festivi_nazionali(anni))
  }
  cumulato <- cumsum(lavorativo)
  i0 <- as.integer(data_inizio[ok] - da) + 1L
  i1 <- as.integer(data_fine[ok] - da) + 1L
  out[ok] <- as.integer(cumulato[i1] - cumulato[i0])
  out
}

# --- Centri di costo --------------------------------------------------

# Codici accorpati (laboratori confluiti in un unico centro)
unisci_cdc <- function(x) {
  x <- trimws(as.character(x))
  x[x %in% c("5311", "531C")] <- "5312"
  x[x %in% c("4520", "4530", "4540")] <- "4500"
  # Ricodifica del 2026: lo stesso laboratorio compare con due codici
  # (Virologia 4110/4130, Controllo Alimenti 4600/4610). Si tiene il
  # codice con il nome generico "Laboratori Reparto ...".
  x[x == "4110"] <- "4130"
  x[x == "4610"] <- "4600"
  x
}

# Accettazione di reparto. In alcuni reparti della sede chi accetta è
# il reparto, non un laboratorio: fino al 2025 l'accettazione era
# registrata sul codice di un laboratorio (es. 4110), dal 2026 sul
# codice "costi comuni" del reparto (41CC). Sono la stessa cosa: si
# riporta tutto sul codice di reparto, così la serie non si spezza e
# gli esami eseguiti nel reparto restano interni anche nel 2025.
# Chimica (45CC) e Bologna (550C) usavano già il codice di reparto.
# Vale solo per il codice accettante e non per il latte routine.
# Si applica dopo unisci_cdc: la Virologia compare quindi come 4130
# (il 4110 del 2025 è già stato riportato su 4130).
CDC_ACCETTAZIONE_REPARTO <- c(
  "4130" = "41CC", "4200" = "42CC", "4320" = "43CC",
  "4410" = "44CC", "4600" = "46CC", "4700" = "47CC"
)

accettazione_di_reparto <- function(cdc_accettante) {
  nuovo <- CDC_ACCETTAZIONE_REPARTO[cdc_accettante]
  ifelse(is.na(nuovo), cdc_accettante, unname(nuovo))
}

# Nome mostrato per i codici di reparto al posto di "Costi comuni ..."
nome_accettazione_reparto <- function(cdc, nome_cdc, struttura_complessa) {
  ifelse(grepl("C$", cdc),
         paste0(struttura_complessa, " – accettazione di reparto"),
         nome_cdc)
}

# Accettazione registrata sul centro "costi comuni" di un reparto
# (codice che termina per C: 41CC, 45CC, 550C, ...) ed esame eseguito
# da un laboratorio dello stesso reparto: l'esame è interno.
esame_interno <- function(cdc_accettante, cdc_erogante) {
  cdc_accettante == cdc_erogante |
    (grepl("C$", cdc_accettante) &
       substr(cdc_accettante, 1, 2) == substr(cdc_erogante, 1, 2))
}

# --- Accettazioni OUT: chi chiude ---------------------------------------
# Un'accettazione è OUT se almeno un esame è eseguito da un'altra
# struttura: descrive il percorso del campione e si sa già
# all'accettazione. L'attesa però la decide l'esame che finisce per
# ultimo, che può essere interno. Per questo ogni accettazione OUT ha
# anche l'indicazione di chi la chiude (decisione del 24/11/2026):
#   esterno                 l'ultimo esame a finire è eseguito altrove;
#                           vale anche se interno ed esterno finiscono lo
#                           stesso giorno e se tutti gli esami sono fuori
#   interno in parallelo    l'ultimo a finire è interno ed era iniziato
#                           prima della fine dell'ultimo esame esterno:
#                           l'attesa dipende tutta da chi accetta
#   interno dopo l'esterno  l'ultimo a finire è interno ed è iniziato il
#                           giorno della fine dell'ultimo esterno o dopo
#                           (es. antibiogramma dopo l'identificazione):
#                           l'attesa è in parte dell'esterno
# IN e OUT non cambiano: è un'indicazione in più, NA per gli IN.
# Argomenti, per accettazione: numero di esami esterni, fine dell'ultimo
# esame interno (NA se non ce ne sono), fine dell'ultimo esame esterno,
# inizio dell'esame che chiude l'accettazione (esame vincolante).

LIVELLI_CHIUSURA_OUT <- c("esterno", "interno in parallelo", "interno dopo l'esterno")

chiusura_out <- function(n_esami_out, fine_interni, fine_esterni, inizio_chiude) {
  fine_interni <- as.integer(fine_interni)
  fine_esterni <- as.integer(fine_esterni)
  inizio_chiude <- as.integer(inizio_chiude)
  out <- rep(NA_character_, length(n_esami_out))
  e_out <- !is.na(n_esami_out) & n_esami_out > 0
  chiude_interno <- e_out & !is.na(fine_interni) & !is.na(fine_esterni) & fine_interni > fine_esterni
  out[e_out] <- "esterno"
  out[chiude_interno & inizio_chiude < fine_esterni] <- "interno in parallelo"
  out[chiude_interno & inizio_chiude >= fine_esterni] <- "interno dopo l'esterno"
  out
}

# --- Righe che non sono esami -----------------------------------------

esami_riemissione <- c(
  "Motivi di riemissione del Rapporto di Prova",
  "Motivi di mancata esecuzione di prove richieste"
)

riga_non_esame <- function(nome_prodotto) {
  nome_prodotto %in% c(esami_riemissione, "Invio ad altri laboratori",
                       "Maggiorazione semplice") |
    grepl("^Note alle prove", nome_prodotto) |
    grepl("^Opinioni ed interpretazioni", nome_prodotto)
}

# --- Prestazioni senza campione ---------------------------------------
# Le accettazioni con numero da 9.000.000 in su non sono campioni
# conferiti da un utente: smaltimento carcasse, gestione del materiale
# arrivato con corrieri, sopralluoghi, elaborazioni di dati. Hanno una
# sola riga, nessuna data di consegna o di prelievo e attesa sempre 0.
# Sono escluse dalla misura (decisione del 23/11/2026).

NUMERO_PRESTAZIONI_SENZA_CAMPIONE <- 9000000

prestazione_senza_campione <- function(numero_accettaz) {
  n <- suppressWarnings(as.numeric(numero_accettaz))
  !is.na(n) & n >= NUMERO_PRESTAZIONI_SENZA_CAMPIONE
}

# --- Settore di accettazione ------------------------------------------

etichetta_settore <- function(codice) {
  codice <- as.character(codice)
  out <- rep("Altro", length(codice))
  out[codice == "1"] <- "Sanità Animale"
  out[codice == "2"] <- "Alimenti Uomo"
  out[codice == "3"] <- "Alimenti Zootecnici"
  out[codice == "4"] <- "Altri Controlli (cosmetici, ambientali..)"
  out
}
