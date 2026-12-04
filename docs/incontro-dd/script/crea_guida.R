# Compone la guida per i Direttori di Dipartimento: sostituisce i segnaposto {{...}} del
# modello con le tabelle costruite da dati/numeri_dipartimenti.json (numeri_dipartimenti.R).
# Uso (dalla radice del repository): Rscript docs/incontro-dd/script/crea_guida.R
suppressMessages(library(jsonlite))
D <- "docs/incontro-dd"
N <- fromJSON(file.path(D, "dati", "numeri_dipartimenti.json"))
num <- function(x, d = 0) ifelse(is.na(x), "–", formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ","))
pct <- function(x) ifelse(is.na(x), "–", paste0(num(x, 1), "%"))
corto <- c("Oltre l'obiettivo" = "oltre", "Obiettivo raggiunto" = "obiettivo", "Vicino all'obiettivo" = "vicino",
           "Sotto l'obiettivo" = "sotto", "Casi insufficienti" = "pochi casi")
liv <- function(p, l) ifelse(is.na(l), "–", ifelse(l == "Casi insufficienti", "pochi casi", paste0(pct(p), " ", corto[l])))
breve <- function(s) {
  s <- sub("Sportello di reparto – ", "Sportello ", s); s <- sub("Sede Territoriale di ", "", s)
  s <- sub("^Reparto ", "", sub("Sportello Reparto ", "Sportello ", s)); s <- sub("^Laboratori ", "", s)
  s <- sub("^Laboratorio  di ", "", s); s <- sub("^Laboratorio ", "", s); s <- sub(" ( Bologna)", " Bologna", s, fixed = TRUE)
  s <- sub("Tecnologie Biologiche Applicate (TBA)", "TBA", s, fixed = TRUE)
  paste0(toupper(substr(s, 1, 1)), substring(s, 2))
}
riga <- function(...) paste0("| ", paste(..., sep = " | "), " |")
dip_nomi <- c("Dipartimento Area Territoriale Lombardia", "Dipartimento Area Territoriale Emilia Romagna",
              "Dipartimento Sicurezza Alimentare e Ambiente", "Dipartimento Salute, Benessere Animale, Ambiente",
              "Dipartimento Ricerca e Innovazione")
dp <- N$dipartimenti; de <- N$dipartimenti_esegue; pr <- N$dipartimenti_prevista
I <- N$istituto; IE <- N$istituto_esegue; IP <- N$istituto_prevista

tab_dip <- function() {
  r <- c(riga("Dipartimento", "Accettazioni", "% OUT", "IN", "Invio", "Rapporto", "Esami per altri", "Eseguiti in soglia"),
         "|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|")
  for (n in dip_nomi) {
    d <- dp[dp$dipartimento == n, ]; e <- de[de$dipartimento == n, ]
    r <- c(r, riga(sub("Dipartimento ", "", n), num(d$acc), pct(d$quota_out), liv(d$in_ok, d$liv_in), liv(d$inv_ok, d$liv_inv),
                   liv(d$rdp_ok, d$liv_rdp), num(e$esami), liv(e$es_ok, e$liv_es)))
  }
  c(r, riga("**Istituto**", num(I$acc), pct(I$quota_out), liv(I$in_ok, I$liv_in), liv(I$inv_ok, I$liv_inv), liv(I$rdp_ok, I$liv_rdp),
            num(IE$esami), liv(IE$es_ok, IE$liv_es)), "", ": Quote entro la soglia proposta e livello, per dipartimento")
}
tab_acc <- function(n) {
  c <- N$cdc[N$cdc$dipartimento == n, ]
  r <- c(riga("Chi accetta", "Accettazioni", "% OUT", "IN mediana / p90", "IN", "Invio", "Rapporto", "OUT intera (rete)"),
         "|------------------------------|-------:|-----:|--------:|-----------:|-----------:|-----------:|--------:|")
  for (i in seq_len(nrow(c))) {
    x <- c[i, ]
    nome <- breve(x$nome_cdc); if (grepl("C$", x$cdc)) nome <- paste0(nome, " (", x$cdc, ")")
    r <- c(r, riga(nome, num(x$acc), paste0(num(x$quota_out, 0), "%"),
                   if (x$IN > 0) paste0(num(x$med_in, 0), " / ", num(x$p90_in, 0)) else "–",
                   liv(x$in_ok, x$liv_in), liv(x$inv_ok, x$liv_inv), liv(x$rdp_ok, x$liv_rdp), pct(x$rete)))
  }
  d <- dp[dp$dipartimento == n, ]
  c(r, riga("**Dipartimento**", num(d$acc), paste0(num(d$quota_out, 0), "%"), paste0(num(d$med_in), " / ", num(d$p90_in)),
            liv(d$in_ok, d$liv_in), liv(d$inv_ok, d$liv_inv), liv(d$rdp_ok, d$liv_rdp), pct(d$rete)), "",
    paste0(": ", sub("Dipartimento ", "", n), ": centri di costo che accettano (mediana e p90 in giorni lavorativi)"))
}
tab_es <- function(n) {
  c <- N$cdc_esegue[N$cdc_esegue$dipartimento == n, ]
  r <- c(riga("Laboratorio", "Esami", "Strutture servite", "Mediana / p90", "Esami con soglia", "In soglia"), "|------------------------------|------:|-------:|-------:|-------:|-----------:|")
  for (i in seq_len(nrow(c))) {
    x <- c[i, ]
    r <- c(r, riga(breve(x$nome_cdc), num(x$esami), num(x$strutture), if (is.na(x$med)) "–" else paste0(num(x$med), " / ", num(x$p90, 0)),
                   num(x$n_es), liv(x$es_ok, x$liv_es)))
  }
  c(r, "", paste0(": ", sub("Dipartimento ", "", n), ": esami eseguiti per altre strutture, presa in carico → fine analisi"))
}
tab_prev <- function() {
  r <- c(riga("Dipartimento", "Accettazioni con data", "Data rispettata", "Oltre 5 giorni di ritardo", "Giorni previsti (mediana)", "Giorni effettivi (mediana)"),
         "|------------------------------|------:|-------:|-------:|-------:|-----------:|")
  for (n in dip_nomi) {
    p <- pr[pr$dipartimento == n, ]
    r <- c(r, riga(sub("Dipartimento ", "", n), num(p$n_prev), pct(p$rispettata), pct(p$oltre5), num(p$attesi_med), num(p$effettivi_med)))
  }
  c(r, riga("**Istituto**", num(IP$n_prev), pct(IP$rispettata), pct(IP$oltre5), num(IP$attesi_med), num(IP$effettivi_med)), "",
    ": Data prevista comunicata alla consegna, simulazione")
}
sportelli <- function(n) {
  s <- N$sportelli[N$sportelli$dipartimento == n, ]
  if (nrow(s) == 0) return("")
  out <- character()
  for (k in unique(s$cdc)) {
    x <- s[s$cdc == k, ]; tot <- sum(x$acc)
    lab <- vapply(x$vinc_cdc_erogante, function(e) { m <- N$cdc_esegue$nome_cdc[N$cdc_esegue$cdc == e]; if (length(m)) breve(m[1]) else e }, "")
    out <- c(out, paste0("- **", k, "**: ", paste0(lab, " (", x$vinc_cdc_erogante, ") ", num(100 * x$acc / tot, 0), "%", collapse = ", "),
                         " delle ", num(tot), " accettazioni IN."))
  }
  paste(out, collapse = "\n")
}
sost <- list(
  "{{TAB_DIP}}" = tab_dip(), "{{TAB_PREV}}" = tab_prev(),
  "{{ACC_LOMB}}" = tab_acc(dip_nomi[1]), "{{ES_LOMB}}" = tab_es(dip_nomi[1]),
  "{{ACC_ER}}" = tab_acc(dip_nomi[2]), "{{ES_ER}}" = tab_es(dip_nomi[2]),
  "{{ACC_SAA}}" = tab_acc(dip_nomi[3]), "{{ES_SAA}}" = tab_es(dip_nomi[3]), "{{SP_SAA}}" = sportelli(dip_nomi[3]),
  "{{ACC_SBA}}" = tab_acc(dip_nomi[4]), "{{ES_SBA}}" = tab_es(dip_nomi[4]), "{{SP_SBA}}" = sportelli(dip_nomi[4]),
  "{{ACC_RI}}" = tab_acc(dip_nomi[5]), "{{ES_RI}}" = tab_es(dip_nomi[5]))
testo <- readLines(file.path(D, "script", "guida_modello.md"), encoding = "UTF-8")
for (k in names(sost)) {
  i <- which(testo == k)
  if (length(i) != 1) stop("segnaposto mancante: ", k)
  testo <- c(testo[seq_len(i - 1)], sost[[k]], testo[-seq_len(i)])
}
if (any(grepl("{{", testo, fixed = TRUE))) stop("segnaposti non sostituiti")
writeLines(enc2utf8(testo), file.path(D, "guida-direttori-dipartimento.md"), useBytes = TRUE)
cat("scritto", file.path(D, "guida-direttori-dipartimento.md"), "\n")
