# =====================================================================
# Monitoraggio del tempo di attesa dell'utenza (TAUT) - dati
# =====================================================================
# L'app legge solo le tabelle prodotte da etl_taut.R nella cartella
# dati/. Le regole di misura stanno in R/taut_funzioni.R, formati e
# funzioni di calcolo in R/taut_app_funzioni.R: Shiny li carica da solo,
# dopo questo file (qui quindi non si possono ancora usare).
#
# Perimetro (decisioni del 23/11/2026): accettazioni dei laboratori
# consegnate dal 27/07/2026 (nel_perimetro), attesa contata dalla data
# di consegna all'Istituto. Il latte routine non è mostrato. Qui non ci
# sono target: la simulazione dei target è un'app separata
# (tautapp/simulazione).
# =====================================================================

library(shiny)
library(bslib)
library(data.table)
library(ggplot2)
library(DT)

meta <- readRDS(file.path("dati", "taut_meta.rds"))
anagrafica <- as.data.table(readRDS(file.path("dati", "taut_anagrafica_cdc.rds")))

# taut_accettazioni_perimetro.rds contiene già le sole accettazioni dei
# laboratori nel perimetro (la tabella completa è dieci volte più grande)
acc <- as.data.table(readRDS(file.path("dati", "taut_accettazioni_perimetro.rds")))
acc <- acc[flusso == "DARWIN" & valida == TRUE & !is.na(tempo_attesa) & nel_perimetro == TRUE]
acc[, mese_data := as.Date(paste0(mese, "-01"))]

# Esami eseguiti per accettazioni di altre strutture (ruolo di erogante)
ricevuti <- as.data.table(readRDS(file.path("dati", "taut_esami_ricevuti.rds")))
ricevuti <- ricevuti[chiave %in% acc$chiave]
# Esami eseguiti da ogni laboratorio, per giorno di consegna
volumi_erogante <- as.data.table(readRDS(file.path("dati", "taut_volumi_erogante.rds")))
volumi_erogante <- volumi_erogante[flusso == "DARWIN" & data_inizio >= meta$inizio_perimetro]
ricevuti[, dipartimento_erogante := anagrafica$dipartimento[match(cdc_erogante, anagrafica$cdc)]]
ricevuti[, struttura_erogante := anagrafica$struttura_complessa[match(cdc_erogante, anagrafica$cdc)]]
ricevuti[, nome_erogante := anagrafica$nome_cdc[match(cdc_erogante, anagrafica$cdc)]]
for (col in c("dipartimento_erogante", "struttura_erogante", "nome_erogante")) ricevuti[is.na(get(col)), (col) := "Non classificato"]
# periodi della pagina Andamento, come in acc (settimana = lunedì)
ricevuti[, settimana := data_inizio - ((as.integer(data_inizio) + 3L) %% 7L)]
ricevuti[, mese_data := as.Date(format(data_inizio, "%Y-%m-01"))]
# Esami delle accettazioni degli sportelli di reparto (chi esegue)
esami_sportello <- if (file.exists(file.path("dati", "taut_esami_sportello.rds"))) {
  as.data.table(readRDS(file.path("dati", "taut_esami_sportello.rds")))[chiave %in% acc$chiave]
} else NULL

DATA_MIN <- meta$inizio_perimetro
DATA_MAX <- max(acc$data_inizio)
DATA_CONSOLIDATA <- meta$data_consolidamento

# --- Proposta di target (decisione dell'utente del 27/11/2026) ---------
# Soglie stimate dalla sessione "Metodo aggiustamento per complessità"
# sui dati 2026 (tautapp/metodo-target/soglie_monitoraggio_2026.R, da
# rilanciare dopo ogni ETL). È una proposta tecnica, non decisa dalla
# Direzione. Ogni soglia è il tempo entro cui l'Istituto compie il
# tratto nel 90% dei casi; ogni centro è giudicato sul tratto che
# governa. Senza i file l'app funziona e non mostra la proposta.
# Cartella: dati/ sul server (la routine notturna consegna lì anche le
# soglie), ../metodo-target/dati sul PC. Vale la prima che le ha tutte.
FILE_SOGLIE <- c("taut_soglie_accettazioni_2026.rds", "taut_soglie_esami_eseguiti_2026.rds", "taut_soglie_meta_2026.rds")
CARTELLA_SOGLIE <- Find(function(d) all(file.exists(file.path(d, FILE_SOGLIE))),
                        c("dati", file.path("..", "metodo-target", "dati")))
HA_SOGLIE <- !is.null(CARTELLA_SOGLIE)
if (HA_SOGLIE) {
  local({
    sa <- as.data.table(readRDS(file.path(CARTELLA_SOGLIE, "taut_soglie_accettazioni_2026.rds")))
    i <- match(acc$chiave, sa$chiave)
    acc[, `:=`(soglia_attesa = sa$soglia_attesa[i], soglia_interni = sa$soglia_interni[i], gl_invio = sa$gl_invio[i])]
    se <- as.data.table(readRDS(file.path(CARTELLA_SOGLIE, "taut_soglie_esami_eseguiti_2026.rds")))
    ricevuti[, soglia_esecuzione := se$soglia_esecuzione[match(nome_prodotto, se$nome_prodotto)]]
    SOGLIE_META <<- readRDS(file.path(CARTELLA_SOGLIE, "taut_soglie_meta_2026.rds"))
  })
  SOGLIA_INVIO <- SOGLIE_META$soglia_invio                    # consegna -> invio (OUT)
  SOGLIA_RDP <- SOGLIE_META$soglia_rdp_dopo_esterni           # rientro risultato -> RdP (OUT)
  RIFERIMENTO_TRASFERIMENTO <- SOGLIE_META$riferimento_trasferimento
} else {
  acc[, `:=`(soglia_attesa = NA_integer_, soglia_interni = NA_integer_, gl_invio = NA_integer_)]
  ricevuti[, soglia_esecuzione := NA_integer_]
}
MIN_CASI_LIVELLO <- 30   # sotto: "casi insufficienti" (decisione dell'utente)

LIVELLI <- c(
  "Dipartimento" = "dipartimento",
  "Struttura complessa" = "struttura_complessa",
  "Centro di costo" = "nome_cdc"
)

# --- Sportelli di reparto (decisione del 27/11/2026) -------------------
# In alcuni reparti della sede i campioni sono registrati da uno
# sportello comune (codici "costi comuni": 41CC, 45CC, 550C...), non dal
# laboratorio. Lo sportello non è un laboratorio: è la faccia "accetta"
# dei laboratori del suo reparto. Nei filtri si scelgono i laboratori;
# scegliendo un laboratorio con il ruolo "accetta" si vedono le
# accettazioni del suo sportello, intere e non divise fra laboratori.
# Nelle tabelle per centro di costo lo sportello resta una riga propria.
e_sportello <- function(cdc) grepl("C$", cdc)
COLORE_ESEGUE <- "#2a9d8f"   # ruolo "esegue esami per altre strutture"
anagrafica[e_sportello(cdc), nome_cdc := paste("Sportello di reparto –", struttura_complessa)]
acc[e_sportello(cdc_accettante), nome_cdc := paste("Sportello di reparto –", struttura_complessa)]

nome_cdc_da_codice <- function(codice) {
  out <- anagrafica$nome_cdc[match(codice, anagrafica$cdc)]
  ifelse(is.na(out), codice, out)
}

# Centri di costo selezionabili: chi accetta o esegue esami, senza gli
# sportelli. Etichetta con il codice, per distinguere nomi simili.
local({
  codici <- sort(unique(c(acc$cdc_accettante, volumi_erogante$cdc_erogante)))
  codici <- codici[!e_sportello(codici)]
  etichette <- paste0(nome_cdc_da_codice(codici), " (", codici, ")")
  ordine <- order(etichette)
  SCELTE_CDC <<- setNames(codici[ordine], etichette[ordine])
})
DIPARTIMENTO_CDC <- setNames(anagrafica$dipartimento[match(SCELTE_CDC, anagrafica$cdc)], SCELTE_CDC)
DIPARTIMENTO_CDC[is.na(DIPARTIMENTO_CDC)] <- "Non classificato"

# Sportello di ogni laboratorio: lo sportello dello stesso reparto
# (struttura complessa), se il reparto ne ha uno.
local({
  sp <- anagrafica[e_sportello(cdc), .(sportello = cdc, struttura_complessa)]
  lab <- anagrafica[!e_sportello(cdc), .(cdc, struttura_complessa)]
  m <- merge(lab, sp, by = "struttura_complessa")
  SPORTELLO_DI <<- setNames(m$sportello, m$cdc)
})

# Codici accettanti che corrispondono a una selezione di laboratori
accettanti_di <- function(cdc) unique(c(cdc, unname(SPORTELLO_DI[intersect(cdc, names(SPORTELLO_DI))])))

# L'app usa solo queste colonne: tenere le altre in memoria rallenta
# ogni selezione (le tabelle vengono copiate a ogni filtro).
COLONNE_APP <- c(
  "chiave", "data_inizio", "mese", "mese_data", "settimana", "tipo_accettazione", "tempo_attesa",
  "cdc_accettante", "dipartimento", "struttura_complessa", "nome_cdc", "settore",
  "fonte_inizio", "gl_consegna_acc", "gc_consegna_acc",
  "vinc_esame", "vinc_cdc_erogante", "vinc_out", "out_chiusura",
  "vinc_gl_pre", "vinc_gl_tecnica", "vinc_gl_post",
  "vinc_gl_acc_programmazione", "vinc_gl_prog_inizio", "vinc_gl_prog_invio", "vinc_prog_dopo_invio",
  "vinc_gl_acc_invio", "vinc_gl_invio_carico", "vinc_gl_carico_inizio",
  "gl_fine_esterni_rdp", "soglia_attesa", "soglia_interni", "gl_invio"
)
acc <- acc[, ..COLONNE_APP]
invisible(gc())
