# =============================================================================
# APP TAUT DI MONITORAGGIO — pacchetto per rshiny02
# =============================================================================
# SCOPO:  preparare la cartella da caricare con FileZilla in
#         shiny_app/tauttest/ (prova) e poi shiny_app/taut/ (produzione).
#         Modello: BUDGET/app/strumenti/prepara_pacchetto.R e
#         PRISMA/deploy/crea_pacchetto.R.
# INPUT:  tautapp/monitoraggio/{global.R, ui.R, server.R, R/, www/}
#         con --con-dati anche i dieci .rds che l'app legge
#         (tautapp/monitoraggio/dati/ e tautapp/metodo-target/dati/)
# OUTPUT: tautapp/deploy/pacchetto/taut/ (esclusa da git)
# USO:    dalla radice del repository (tempidiattesa):
#         & "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" tautapp\deploy\crea_pacchetto_app.R
#         & "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" tautapp\deploy\crea_pacchetto_app.R --con-dati
# =============================================================================
# Senza --con-dati il pacchetto contiene solo il codice: i dati sul server
# li porta ogni mattina la routine (tautapp/routine_server/). --con-dati
# serve solo alla prima installazione, prima che la routine sia attiva.
# Sul server le soglie stanno in dati/ insieme al resto: global.R le cerca
# prima lì e poi in ../metodo-target/dati (sul PC).
# restart.txt va caricato PER ULTIMO: Shiny Server riavvia l'app quando
# cambia.

args <- commandArgs(trailingOnly = TRUE)
CON_DATI <- "--con-dati" %in% args

APP <- here::here("tautapp", "monitoraggio")
OUT <- here::here("tautapp", "deploy", "pacchetto", "taut")

ferma <- function(...) { message("ERRORE: ", ...); if (interactive()) stop("pacchetto non creato", call. = FALSE) else quit(status = 1) }
copia <- function(da, a) {
  if (!file.exists(da)) ferma("manca ", da)
  dir.create(dirname(a), recursive = TRUE, showWarnings = FALSE)
  if (!file.copy(da, a, overwrite = TRUE, copy.date = TRUE)) ferma("copia non riuscita: ", da)
}

unlink(dirname(OUT), recursive = TRUE)
dir.create(OUT, recursive = TRUE)

# --- codice dell'app ----------------------------------------------------------
CODICE <- c("global.R", "ui.R", "server.R",
            file.path("R", list.files(file.path(APP, "R"), pattern = "\\.R$")),
            file.path("www", list.files(file.path(APP, "www"))))
for (f in CODICE) copia(file.path(APP, f), file.path(OUT, f))

# --- dati (solo prima installazione) -------------------------------------------
FILE_DATI <- c("taut_meta.rds", "taut_anagrafica_cdc.rds", "taut_accettazioni_perimetro.rds",
               "taut_esami_ricevuti.rds", "taut_volumi_erogante.rds", "taut_esami_sportello.rds")
FILE_SOGLIE <- c("taut_soglie_accettazioni_2026.rds", "taut_soglie_esami_eseguiti_2026.rds", "taut_soglie_meta_2026.rds",
                 "taut_data_prevista.rds")
if (CON_DATI) {
  for (f in FILE_DATI) copia(file.path(APP, "dati", f), file.path(OUT, "dati", f))
  for (f in FILE_SOGLIE) copia(here::here("tautapp", "metodo-target", "dati", f), file.path(OUT, "dati", f))
}

# --- versione e riavvio ----------------------------------------------------------
git <- function(...) tryCatch(system2("git", c("-C", here::here(), ...), stdout = TRUE, stderr = FALSE), error = function(e) "?")
sporco <- length(git("status", "--porcelain", "--", file.path("tautapp", "monitoraggio"))) > 0
meta <- readRDS(file.path(APP, "dati", "taut_meta.rds"))
writeLines(c(sprintf("pacchetto del %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
             sprintf("commit %s%s", git("rev-parse", "--short", "HEAD")[1],
                     if (sporco) " con modifiche non committate (o file non ancora in git)" else ""),
             if (CON_DATI) sprintf("dati inclusi: %d file, data dei dati %s", length(FILE_DATI) + length(FILE_SOGLIE),
                                   format(meta$data_dati %||% NA))
             else "solo codice: i dati li porta la routine notturna"),
           file.path(OUT, "VERSIONE.txt"))
writeLines(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), file.path(OUT, "restart.txt"))

# --- controlli finali ------------------------------------------------------------
tutti <- list.files(OUT, recursive = TRUE, all.files = TRUE)
vietati <- tutti[basename(tutti) %in% c(".Renviron", ".env", "preparazione dati.R") | grepl("^etl|verifiche/", tutti)]
if (length(vietati)) ferma("file che non devono andare sul server: ", paste(vietati, collapse = ", "))
if (!CON_DATI && any(grepl("\\.(rds|csv)$", tutti))) ferma("dati nel pacchetto senza --con-dati")
cat(sprintf("Pronto in %s (%d file, %.1f MB)\n", OUT, length(tutti),
            sum(file.size(file.path(OUT, tutti))) / 1024^2))
cat(readLines(file.path(OUT, "VERSIONE.txt")), sep = "\n")
