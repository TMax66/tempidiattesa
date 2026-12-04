# =============================================================================
# ROUTINE GIORNALIERA DELL'APP TAUT — pacchetto per i server
# =============================================================================
# SCOPO:  preparare i file da caricare con FileZilla sul server di estrazione
#         (mittente) e su rshiny02 (ricevitore). Modello:
#         BUDGET/app/routine_server/crea_pacchetto_routine.R (app-coge).
# INPUT:  tautapp/routine_server/*, gli script che la routine lancia
#         (tautapp/monitoraggio/etl_taut.R con R/taut_funzioni.R,
#         tautapp/metodo-target/soglie_monitoraggio_2026.R)
# OUTPUT: tautapp/routine_server/pacchetto/ (esclusa da git):
#           1_mittente/taut-monitoraggio/  -> server di estrazione
#           2_ricevente/ricevi_taut.sh     -> rshiny02
#           LEGGIMI.md, CONTENUTO.txt
# USO:    dalla radice del repository (tempidiattesa):
#         & "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" tautapp\routine_server\crea_pacchetto_routine.R
# =============================================================================
# I file di testo si copiano con le terminazioni di riga di Linux (quelle di
# Windows farebbero fallire gli script di shell). Nessun dato: la routine
# rifà tutto da C4H a ogni lancio. Il pacchetto non contiene password: si
# ferma se trova .Renviron, .env o "preparazione dati.R" (che ha le
# credenziali scritte in chiaro e che etl_taut.R userebbe come ripiego).
# Dentro codice/ c'e' la stessa struttura del progetto, cosi' here::here()
# funziona nel container: la cartella codice/ si puo' sostituire per intero a
# ogni aggiornamento (quello che la routine scrive li' dentro si rifa' ogni
# mattina).

R_DIR  <- here::here("tautapp", "routine_server")
OUT    <- file.path(R_DIR, "pacchetto")
MITT   <- file.path(OUT, "1_mittente", "taut-monitoraggio")
CODICE <- file.path(MITT, "codice")

ferma <- function(...) { message("ERRORE: ", ...); if (interactive()) stop("pacchetto non creato", call. = FALSE) else quit(status = 1) }

copia_lf <- function(da, a) {   # file di testo, terminazioni di riga LF
  if (!file.exists(da)) ferma("manca ", da)
  dir.create(dirname(a), recursive = TRUE, showWarnings = FALSE)
  x <- readBin(da, "raw", file.size(da))
  writeBin(x[x != as.raw(13)], a)
}

unlink(OUT, recursive = TRUE)
dir.create(file.path(MITT, "log"), recursive = TRUE)

# --- mittente: immagine, compose, modello del .env --------------------------
for (f in c("Dockerfile", "docker-compose.yml", "env.esempio")) copia_lf(file.path(R_DIR, f), file.path(MITT, f))

# --- codice montato in /app ----------------------------------------------------
SCRIPT <- c(file.path("tautapp", "monitoraggio", "etl_taut.R"),
            file.path("tautapp", "monitoraggio", "R", "taut_funzioni.R"),
            file.path("tautapp", "metodo-target", "soglie_monitoraggio_2026.R"),
            file.path("tautapp", "metodo-target", "data_prevista.R"),
            file.path("tautapp", "routine_server", "lancia_taut.sh"))
dir.create(CODICE, showWarnings = FALSE)
invisible(file.create(file.path(CODICE, ".here")))   # segna la radice del progetto per here::here()
for (f in SCRIPT) copia_lf(here::here(f), file.path(CODICE, f))
dir.create(file.path(CODICE, "tautapp", "monitoraggio", "dati"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(CODICE, "tautapp", "metodo-target", "dati"), recursive = TRUE, showWarnings = FALSE)

# --- ricevente e guida ---------------------------------------------------------
copia_lf(file.path(R_DIR, "ricevi_taut.sh"), file.path(OUT, "2_ricevente", "ricevi_taut.sh"))
copia_lf(file.path(R_DIR, "LEGGIMI.md"), file.path(OUT, "LEGGIMI.md"))

# --- versione ------------------------------------------------------------------
git <- function(...) tryCatch(system2("git", c("-C", here::here(), ...), stdout = TRUE, stderr = FALSE), error = function(e) "?")
sporco <- length(git("status", "--porcelain", "--", SCRIPT, file.path("tautapp", "routine_server"))) > 0
writeLines(c(sprintf("pacchetto del %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
             sprintf("commit %s%s", git("rev-parse", "--short", "HEAD")[1],
                     if (sporco) " con modifiche non committate (o file non ancora in git)" else "")),
           file.path(MITT, "VERSIONE.txt"))

# --- controlli finali ------------------------------------------------------------
tutti <- list.files(OUT, recursive = TRUE, all.files = TRUE, full.names = TRUE)
if (any(basename(tutti) %in% c(".Renviron", ".env", "preparazione dati.R"))) ferma("nel pacchetto c'e' un file di credenziali")
testo <- tutti[grepl("\\.(sh|R|yml|md|esempio)$|Dockerfile$", tutti)]
cr <- testo[vapply(testo, function(f) any(readBin(f, "raw", file.size(f)) == as.raw(13)), logical(1))]
if (length(cr)) ferma("terminazioni di riga di Windows in: ", paste(basename(cr), collapse = ", "))

rel <- sub(paste0("^", OUT, "/"), "", tutti)
writeLines(c("CONTENUTO DEL PACCHETTO (vedi LEGGIMI.md)", "",
             "1_mittente/taut-monitoraggio/ -> server di estrazione 10.211.1.31, in /media/dati/ivf/docker/ (passando da /tmp)",
             "2_ricevente/ricevi_taut.sh    -> rshiny02 10.210.11.24, in /root/scripts/ (passando da /tmp)", "",
             sort(rel)), file.path(OUT, "CONTENUTO.txt"))
cat(sprintf("Pronto in %s (%d file, %.2f MB)\n", OUT, length(tutti), sum(file.size(tutti)) / 1024^2))
cat(readLines(file.path(MITT, "VERSIONE.txt")), sep = "\n")
