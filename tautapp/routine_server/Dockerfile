# IMMAGINE PER LA ROUTINE GIORNALIERA DELL'APP TAUT (R + client PostgreSQL). Proposta del 28/11/2026.
# Copia di BUDGET/app/routine_server/Dockerfile (routine dell'app-coge) senza il driver ODBC di SQL Server: TAUT legge
# solo C4H (vista ute_darwin_vm01, PostgreSQL) con RPostgreSQL.
# Si costruisce UNA volta sul server di estrazione (SI-Rshiny-psn) con "docker compose build". Immagine separata da
# quelle di PRISMA, dei controlli del datamart e dell'app-coge: una modifica qui non tocca le altre routine.
# Il codice NON e' dentro l'immagine: lo monta il compose (cartella codice/), quindi per aggiornarlo basta sostituire i file.
#
# Argomenti modificabili alla costruzione (docker compose build --build-arg NOME=valore):
#   R_BASE     immagine di partenza (default rocker/r-ver:4.4, Ubuntu 22.04)
#   CRAN_REPO  dove prendere i pacchetti R gia' compilati (default: Posit Package Manager per Ubuntu 22.04)
ARG R_BASE=rocker/r-ver:4.4
FROM ${R_BASE}

ARG CRAN_REPO=https://p3m.dev/cran/__linux__/jammy/latest
ENV DEBIAN_FRONTEND=noninteractive TZ=Europe/Rome LANG=en_US.UTF-8

# libpq: la libreria client di PostgreSQL che serve a RPostgreSQL
RUN apt-get update \
 && apt-get install -y --no-install-recommends libpq5 libpq-dev tzdata ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# pacchetti R usati da tautapp/monitoraggio/etl_taut.R e da tautapp/metodo-target/soglie_monitoraggio_2026.R
RUN R -q -e "options(repos = c(CRAN = '${CRAN_REPO}')); install.packages(c('DBI','RPostgreSQL','data.table','here'), Ncpus = 4)" \
 && R -q -e "for (p in c('DBI','RPostgreSQL','data.table','here')) { library(p, character.only = TRUE); cat(p, as.character(packageVersion(p)), '\n') }" \
 && rm -rf /tmp/downloaded_packages /tmp/Rtmp*

WORKDIR /app
