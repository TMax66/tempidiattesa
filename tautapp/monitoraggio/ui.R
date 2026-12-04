# Decisioni del 27/11/2026: nessuna soglia descrittiva unica; nel
# pomeriggio l'utente ha deciso di mostrare la proposta di target per
# tratto governato (soglie sui dati 2026, vedi global.R); filtro per ruolo del
# centro di costo; niente filtro settore né struttura complessa; pagina
# Andamento con la carta di controllo sulla proposta; la pagina "Ruoli del
# laboratorio" è assorbita dal filtro Ruolo.

filtri <- sidebar(
  width = 320,
  title = "Filtri",
  dateRangeInput(
    "periodo", "Periodo di consegna",
    start = DATA_MIN, end = DATA_CONSOLIDATA,
    min = DATA_MIN, max = DATA_MAX,
    format = "dd/mm/yyyy", language = "it", separator = " – ", weekstart = 1
  ),
  helpText(sprintf(
    "Campioni consegnati dal %s. Dati consolidati fino al %s: le accettazioni più recenti sono incomplete, perché nella fonte entrano solo a Rapporto di Prova emesso.",
    data_it(DATA_MIN), data_it(DATA_CONSOLIDATA)
  )),
  selectizeInput("dipartimento", "Dipartimento", choices = NULL, multiple = TRUE,
                 options = list(placeholder = "Tutti")),
  selectizeInput("cdc", "Centro di costo", choices = NULL, multiple = TRUE,
                 options = list(placeholder = "Tutti")),
  radioButtons("ruolo", "Ruolo", choices = c(
    "Accetta i campioni" = "accetta",
    "Esegue esami per altre strutture" = "esegue"
  )),
  uiOutput("spiega_ruolo")
)

# Pagina Andamento: nascosta la mattina del 27/11/2026 insieme alla soglia
# unica, rimostrata la sera (utente) con la carta di controllo sulla quota
# entro la soglia proposta, per ogni tratto governato.
pagina_andamento <- nav_panel(
  "Andamento",
  layout_columns(
    col_widths = c(3, 5),
    radioButtons("passo", "Periodo", choices = c("Settimana" = "settimana", "Mese" = "mese_data"), inline = TRUE),
    selectInput("misura", "Misura", choices = c(
      if (HA_SOGLIE) c("Quota entro la soglia proposta: carta di controllo" = "entro_soglia"),
      "Mediana (giorni lavorativi)" = "mediana",
      "90° percentile (giorni lavorativi)" = "p90",
      "Numero di casi" = "casi"
    ), width = "100%")
  ),
  card(
    card_header(textOutput("titolo_andamento")),
    plotOutput("grafico_andamento", height = 560),
    card_footer(uiOutput("nota_andamento"))
  ),
  card(card_header("Serie"), DTOutput("tabella_andamento"))
)

versionato <- function(f) {
  t <- file.mtime(file.path("www", f))
  if (is.na(t)) f else paste0(f, "?v=", format(t, "%Y%m%d%H%M%S"))
}

ACCETTA <- "input.ruolo == 'accetta'"
ESEGUE <- "input.ruolo == 'esegue'"

page_navbar(
  id = "pagina",
  title = tagList(tags$i(class = "marchio"), "Tempi di attesa"),
  window_title = "Tempo di attesa dell'utenza – Monitoraggio",
  theme = bs_theme(version = 5, primary = "#3a55a4"),
  sidebar = filtri,
  fillable = FALSE,
  header = tagList(
    tags$head(tags$link(rel = "stylesheet", type = "text/css", href = "taut.css"),
              # porta in vista una tabella (dettaglio della pagina Data prevista)
              tags$script(HTML("$(document).on('shiny:connected', function() {
                Shiny.addCustomMessageHandler('scorri', function(id) {
                  var el = document.getElementById(id); if (el) el.scrollIntoView({behavior: 'smooth', block: 'start'});
                });
              });"))),
    # indicatore di calcolo in corso (rotella sugli output, barra in alto)
    if (exists("useBusyIndicators", asNamespace("shiny"))) shiny::useBusyIndicators(),
    div(class = "stato",
        span(span(class = "pallino verde"), "Monitoraggio del tempo di attesa dell'utenza"),
        span("Attesa dalla ", tags$b("consegna"), " al Rapporto di Prova"),
        span("Consegne dal ", tags$b(data_it(DATA_MIN))),
        span("Dati aggiornati al ", tags$b(data_it(meta$data_dati))),
        span("Consolidati fino al ", tags$b(data_it(DATA_CONSOLIDATA))),
        span(span(class = "pallino giallo"),
             if (HA_SOGLIE) "Target: proposta tecnica sui dati 2026, non decisa dalla Direzione" else "Solo monitoraggio: nessun target"))
  ),
  footer = div(class = "piede", "IZSLER · Controllo di gestione"),

  nav_panel(
    "Quadro generale",
    uiOutput("avviso_provvisori"),
    uiOutput("avviso_selezione"),
    conditionalPanel(
      ACCETTA,
      uiOutput("box_sintesi"),
      card(
        card_header("Distribuzione del tempo di attesa"),
        plotOutput("grafico_distribuzione", height = 320),
        card_footer("Quota di accettazioni per giorni lavorativi di attesa. L'ultima barra raccoglie le attese oltre 15 giorni.")
      ),
      card(
        card_header(
          div(class = "d-flex justify-content-between align-items-center",
              "Confronto per livello organizzativo",
              selectInput("livello", NULL, choices = LIVELLI, selected = "nome_cdc", width = "220px"))
        ),
        DTOutput("tabella_livello"),
        card_footer(class = "suggerimento", "Clic su una riga per l'elenco delle accettazioni, scaricabile in Excel: la colonna cliccata sceglie IN o OUT, il nome del gruppo le mostra tutte.")
      )
    ),
    conditionalPanel(
      ESEGUE,
      uiOutput("box_sintesi_esegue"),
      card(
        card_header("Distribuzione del tempo dalla presa in carico alla fine dell'analisi"),
        plotOutput("grafico_distribuzione_esegue", height = 320),
        card_footer("Quota di esami ricevuti per giorni lavorativi fra la presa in carico del campione e la fine dell'analisi. Solo gli esami con la data di presa in carico registrata. L'ultima barra raccoglie gli esami oltre 15 giorni.")
      ),
      card(
        card_header(
          div(class = "d-flex justify-content-between align-items-center",
              "Confronto per livello organizzativo",
              selectInput("livello_esegue", NULL, choices = LIVELLI, selected = "nome_cdc", width = "220px"))
        ),
        DTOutput("tabella_livello_esegue"),
        card_footer(class = "suggerimento", "Clic su una riga per l'elenco degli esami, scaricabile in Excel.")
      )
    )
  ),

  pagina_andamento,

  nav_panel(
    "Fasi",
    conditionalPanel(
      ACCETTA,
      card(
        card_header("Dove si forma l'attesa"),
        plotOutput("grafico_fasi", height = 220),
        tableOutput("tabella_fasi"),
        card_footer("Fasi dell'esame che chiude per ultimo l'accettazione: dalla consegna alla registrazione dell'accettazione, prima dell'analisi (accettazione → inizio), analisi (inizio → fine), dopo l'analisi (fine → Rapporto di Prova). Il grafico mostra i giorni medi, che sommati danno l'attesa media; la tabella mostra mediana e 90° percentile.")
      ),
      card(
        card_header("Accettazioni IN: dalla consegna al Rapporto di Prova"),
        uiOutput("nota_in"),
        plotOutput("grafico_fasi_in", height = 170),
        tableOutput("tabella_fasi_in"),
        card_footer("Catena: consegna → accettazione → programmazione → inizio analisi → fine analisi → Rapporto di Prova, lungo l'esame che chiude per ultimo.")
      ),
      conditionalPanel(
        "output.ha_sportello",
        card(
          card_header("Accettazioni degli sportelli di reparto: chi esegue gli esami"),
          uiOutput("nota_sportello"),
          DTOutput("tabella_sportello"),
          card_footer("Clic su una riga per l'elenco delle accettazioni che il laboratorio chiude, scaricabile in Excel. Ogni accettazione resta dello sportello che l'ha registrata. Colonne sull'accettazione (accettazioni che chiude, attesa): ogni accettazione è contata una volta, nel laboratorio che esegue l'esame che finisce per ultimo, e l'attesa è quella intera dell'utente. Colonne sugli esami (programmazione → inizio, analisi): tempi degli esami eseguiti da quel laboratorio, che non si sommano all'attesa. \"Altre strutture\": esami inviati fuori dal reparto (accettazioni OUT).")
        )
      ),
      card(
        card_header("Accettazioni OUT: chi chiude l'accettazione"),
        uiOutput("nota_out_chiusura"),
        tableOutput("tabella_out_chiusura"),
        card_footer("Un'accettazione è OUT se almeno un esame è eseguito da un'altra struttura, ma l'attesa la decide l'esame che finisce per ultimo. Esterno: l'ultimo esame a finire è eseguito altrove (anche quando interno ed esterno finiscono lo stesso giorno). Interno in parallelo: l'ultimo a finire è interno ed era già iniziato prima della fine dell'ultimo esame esterno; l'attesa dipende da chi accetta. Interno dopo l'esterno: l'ultimo a finire è interno ed è iniziato dopo la fine dell'ultimo esame esterno, ad esempio un antibiogramma dopo l'identificazione. La classificazione IN e OUT non cambia.")
      ),
      card(
        card_header("Accettazioni OUT: percorso del campione"),
        uiOutput("nota_out"),
        plotOutput("grafico_fasi_out", height = 210),
        tableOutput("tabella_fasi_out"),
        div(class = "d-flex align-items-center gap-3",
            "Dettaglio per",
            radioButtons("out_per", NULL, inline = TRUE,
                         choices = c("centro di costo che accetta" = "nome_cdc", "centro di costo che esegue" = "erogante"))),
        DTOutput("tabella_out_cdc"),
        card_footer(class = "suggerimento", "Clic su una riga per l'elenco delle accettazioni, scaricabile in Excel.")
      ),
      card(
        card_header(
          div(class = "d-flex justify-content-between align-items-center",
              "Esami che chiudono per ultimi l'accettazione",
              radioButtons("tipo_esami", NULL, choices = c("IN", "OUT"), selected = "OUT", inline = TRUE))
        ),
        DTOutput("tabella_esami"),
        card_footer(class = "suggerimento", "Clic su una riga per l'elenco delle accettazioni, scaricabile in Excel.")
      )
    ),
    conditionalPanel(
      ESEGUE,
      card(
        card_header("Esami eseguiti per altre strutture: tratti del percorso"),
        uiOutput("nota_esegue"),
        plotOutput("grafico_fasi_esegue", height = 170),
        tableOutput("tabella_fasi_esegue"),
        card_footer("Tratti dell'esame ricevuto: trasferimento (dall'invio alla presa in carico, registrata da chi riceve), sosta prima dell'analisi (dalla presa in carico all'inizio) e analisi. Il tratto governato da chi esegue va dalla presa in carico alla fine dell'analisi. La data in cui chi esegue valida il risultato non è disponibile: il tratto fra la fine dell'analisi e il Rapporto di Prova non è attribuibile a un solo laboratorio.")
      ),
      card(
        card_header("Dettaglio per centro di costo che invia"),
        DTOutput("tabella_esegue_invianti"),
        card_footer(class = "suggerimento", "Clic su una riga per l'elenco degli esami, scaricabile in Excel.")
      ),
      card(
        card_header("Esami più frequenti"),
        DTOutput("tabella_esegue_esami"),
        card_footer(class = "suggerimento", "Clic su una riga per l'elenco degli esami, scaricabile in Excel.")
      )
    )
  ),

  # Pagina Data prevista (richiesta del 29/11/2026): simulazione della data
  # che si potrebbe comunicare all'utente, solo con il file di
  # metodo-target/data_prevista.R
  if (HA_PREVISTA) nav_panel(
    "Data prevista",
    conditionalPanel(
      ESEGUE,
      div(class = "alert alert-secondary",
          "La data prevista riguarda l'utente che consegna il campione: si vede con il ruolo \"Accetta i campioni\".")
    ),
    conditionalPanel(
      ACCETTA,
      div(class = "alert alert-warning",
          tags$b("Simulazione, ipotesi tecnica. "),
          "Misura interna di performance del laboratorio: oggi nessuna data viene comunicata ai clienti (se e come comunicarla è ancora da decidere). Per ogni accettazione la pagina calcola la data prevista a partire dalla consegna del campione, con gli esami richiesti, e la confronta con il giorno in cui è stato emesso il Rapporto di Prova. Solo accettazioni consolidate."),
      uiOutput("box_prevista"),
      card(
        card_header("Scarto fra giorni effettivi e giorni attesi"),
        plotOutput("grafico_prevista", height = 320),
        card_footer("Giorni lavorativi effettivi meno giorni attesi: a sinistra dello zero il Rapporto di Prova è arrivato prima della data prevista, a destra dopo. Le barre estreme raccolgono gli scarti oltre 15 giorni.")
      ),
      card(card_header("Tenuta nel tempo, per mese di consegna"), tableOutput("tabella_prevista_mese"),
           card_footer("I riferimenti di ogni mese sono stimati sulle consegne dei sei mesi precedenti, consolidate all'inizio del mese.")),
      card(
        card_header(
          div(class = "d-flex justify-content-between align-items-center",
              "Confronto per livello organizzativo",
              selectInput("livello_prevista", NULL, choices = LIVELLI, selected = "nome_cdc", width = "220px"))
        ),
        DTOutput("tabella_prevista_livello")
      ),
      card(
        card_header("Esami che fissano la data alla consegna"),
        DTOutput("tabella_prevista_esami"),
        card_footer("L'esame che fissa la data è quello con il tempo previsto più lungo fra gli esami richiesti. Una quota bassa di date rispettate indica un riferimento da rivedere, o esami che spesso se ne aggiungono altri (conferme, antibiogrammi).")
      ),
      card(
        card_header("Accettazione per accettazione"),
        uiOutput("filtro_prevista_nota"),
        DTOutput("tabella_prevista_acc"),
        card_footer("Scarto = giorni effettivi − giorni attesi (positivo: ritardo). Giorni lavorativi dalla consegna: sabati, domeniche e festività nazionali esclusi.")
      )
    )
  ),

  nav_panel(
    "Metodo",
    card(
      card_header("Che cosa si misura"),
      uiOutput("testo_metodo")
    ),
    card(
      card_header("Quanto pesa ciascun ruolo, per centro di costo"),
      DTOutput("tabella_ruoli"),
      card_footer("Periodo selezionato. Gli sportelli di reparto accettano per i laboratori del reparto e non eseguono esami. I centri con una quota alta di esami ricevuti da altri lavorano soprattutto per altre strutture: per loro il ruolo da guardare è \"Esegue esami per altre strutture\".")
    ),
    layout_columns(
      card(card_header("Accettazioni considerate"), tableOutput("tabella_meta_acc")),
      card(card_header("Accettazioni escluse e motivo"), tableOutput("tabella_meta_escl")),
      card(card_header("Da quale data parte l'attesa"), tableOutput("tabella_meta_inizio"))
    )
  ),

  # Guida all'app (04/12/2026): principi, regole di misura e uso pagina per
  # pagina, con le schermate. Sorgente e schermate in tautapp/guida/ (README);
  # resa con la skill stile-pdf-cdg in www/guida_taut.html e .pdf.
  # ?v=<data del file>: dopo un aggiornamento il browser non mostra la copia vecchia.
  if (file.exists(file.path("www", "guida_taut.html"))) nav_menu(
    "Guida",
    nav_item(tags$a(class = "dropdown-item", href = versionato("guida_taut.html"), target = "_blank", rel = "noopener",
                    "Leggi nel browser")),
    nav_item(tags$a(class = "dropdown-item", href = versionato("guida_taut.pdf"), download = "Guida_app_Tempi_di_attesa.pdf",
                    "Scarica il PDF"))
  )
)
