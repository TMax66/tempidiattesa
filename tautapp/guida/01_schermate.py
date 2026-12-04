"""Schermate della guida all'app TAUT, catturate dall'app in locale.

Prima avviare l'app (configurazione "taut-monitoraggio", porta 4571), poi dalla
radice del repository:
    python tautapp/guida/01_schermate.py [http://127.0.0.1:4571]
Scrive i PNG in tautapp/guida/img/. Solo libreria standard Python + Chrome.
Stesso metodo della guida dell'app COGE (BUDGET/app/guida/), da cui viene cdp.py.
"""
import base64, os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cdp import Chrome

URL = next((a for a in sys.argv[1:] if a.startswith("http")), "http://127.0.0.1:4571")
DIR_IMG = os.path.join("tautapp", "guida", "img")
os.makedirs(DIR_IMG, exist_ok=True)
LARGHEZZA, ALTEZZA, SCALA = 1360, 860, 1.5

c = Chrome()


def finestra(h=ALTEZZA):
    c.cmd("Emulation.setDeviceMetricsOverride", width=LARGHEZZA, height=int(h), deviceScaleFactor=SCALA, mobile=False)


def js(codice, attesa=2.0):
    v = c.js(codice)
    time.sleep(attesa)
    return v


PRONTO = """(() => {
  if (!window.Shiny || document.documentElement.classList.contains('shiny-busy')) return false;
  const vis = s => [...document.querySelectorAll(s)].filter(e => e.offsetParent);
  if (vis('.recalculating').length) return false;   // le pagine nascoste restano "in calcolo"
  if (!vis('.shiny-plot-output').every(e => e.querySelector('img'))) return false;
  if (!vis('.datatables').every(e => e.querySelector('tbody tr'))) return false;
  return true; })()"""


def calmo(limite=600):
    """Attende che Shiny abbia finito: niente in calcolo, grafici e tabelle visibili disegnati,
    per tre controlli di fila (l'app sul PC è lenta)."""
    time.sleep(2)
    di_fila = 0
    for _ in range(limite):
        di_fila = di_fila + 1 if c.js(PRONTO) else 0
        if di_fila >= 3:
            time.sleep(2)
            return
        time.sleep(1)
    raise RuntimeError("Shiny non ha finito")


def aspetta(testo, limite=240):
    for _ in range(limite * 2):
        if c.js(f"document.body.innerText.includes({testo!r})"):
            calmo()
            return
        time.sleep(0.5)
    raise RuntimeError("non compare: " + testo)


IN_CIMA = "window.scrollTo(0, 0); document.querySelectorAll('*').forEach(e => { if (e.scrollTop) e.scrollTop = 0; })"


def salva(nome, img):
    with open(os.path.join(DIR_IMG, nome + ".png"), "wb") as f:
        f.write(base64.b64decode(img["data"]))


def scatta(nome, altezza=ALTEZZA):
    """La finestra visibile, dall'alto della pagina (anche i riquadri interni che scorrono)."""
    js(IN_CIMA, 0.5)
    finestra(altezza)
    time.sleep(2)
    salva(nome, c.cmd("Page.captureScreenshot", format="png"))
    finestra()
    print("ok", nome)


def ritaglia(nome, elementi, margine=10):
    """L'area comune degli elementi scelti da `elementi` (espressione JS che dà un array)."""
    js("window.scrollTo(0, 0); document.querySelectorAll('.piede').forEach(e => e.style.display = 'none')", 0.5)
    # il contenuto scorre dentro un riquadro della pagina, non nella finestra: la finestra
    # si allunga quanto quel riquadro, così tutto è visibile senza scorrere
    h = c.js(f"""(() => {{ const el = {elementi}; if (!el.length) return 0;
      let sc = el[0].parentElement;
      while (sc && !(sc.scrollHeight > sc.clientHeight + 5 && /(auto|scroll)/.test(getComputedStyle(sc).overflowY))) sc = sc.parentElement;
      if (!sc) return document.documentElement.scrollHeight;
      sc.scrollTop = 0; return sc.getBoundingClientRect().top + sc.scrollHeight + 40; }})()""")
    finestra(max(h, ALTEZZA))
    time.sleep(3)
    calmo()
    r = c.js(f"(() => {{ const el = {elementi}; if (!el.length) return null; const q = el.map(e => e.getBoundingClientRect());"
             "return [Math.min(...q.map(x => x.left)), Math.min(...q.map(x => x.top)),"
             "Math.max(...q.map(x => x.right)), Math.max(...q.map(x => x.bottom))]; })()")
    if r is None:
        raise RuntimeError("nessun elemento per " + nome)
    x0, y0, x1, y1 = r[0] - margine, r[1] - margine, r[2] + margine, r[3] + margine
    salva(nome, c.cmd("Page.captureScreenshot", format="png",
                      clip={"x": max(x0, 0), "y": max(y0, 0), "width": x1 - x0, "height": y1 - y0, "scale": 1}))
    finestra()
    js("document.querySelectorAll('.piede').forEach(e => e.style.display = '')", 0.3)
    print("ok", nome, round(y1 - y0))


def carte(*titoli):
    """Le schede (card) visibili il cui titolo contiene uno dei testi."""
    t = ",".join(repr(x) for x in titoli)
    return (f"[...document.querySelectorAll('.card')].filter(e => e.offsetParent && "
            f"[{t}].some(x => (e.querySelector('.card-header')?.innerText || '').includes(x)))")


def pagina(nome):
    js(f"document.querySelector('.navbar a.nav-link[data-value=\"{nome}\"]').click()", 1)
    calmo()


def ruolo(valore):
    js(f"document.querySelector('input[name=ruolo][value={valore}]').click()", 1)
    calmo()


def centro(codici):
    lista = "[" + ",".join(repr(x) for x in codici) + "]"
    js(f"$('#cdc')[0].selectize.setValue({lista})", 1)
    calmo()


SOLO_RITAGLI = "--ritagli" in sys.argv
if SOLO_RITAGLI:
    _scatta = scatta
    def scatta(nome, altezza=ALTEZZA):
        print("salto", nome)

finestra()
c.cmd("Page.enable")
c.cmd("Page.navigate", url=URL)
aspetta("Confronto per livello organizzativo")

# --- Quadro generale, Istituto -----------------------------------------------
scatta("01_quadro_generale", 980)
ritaglia("02_confronto_livello", carte("Confronto per livello organizzativo"))

# --- Dettaglio: clic sulla riga di Bergamo, colonna IN -------------------------
js("""(() => { const r = [...document.querySelectorAll('#tabella_livello tbody tr')]
      .find(tr => tr.innerText.includes('Sede Territoriale di Bergamo'));
      r.scrollIntoView(); r.querySelectorAll('td')[1].click(); })()""", 1)
aspetta("Scarica per Excel")
time.sleep(4)
scatta("03_dettaglio")
js("document.querySelector('input[name=colonne_dettaglio][value=date]').click()", 1)
calmo()
time.sleep(3)
scatta("04_dettaglio_solo_date")
js("document.querySelector('.modal .btn[data-dismiss], .modal .btn[data-bs-dismiss]').click()", 2)

# --- Bergamo ---------------------------------------------------------------
centro(["6110"])
scatta("05_quadro_bergamo", 980)

pagina("Andamento")
aspetta("Serie")
scatta("06_andamento", 980)

pagina("Fasi")
aspetta("Dove si forma l'attesa")
ritaglia("07_fasi_attesa", carte("Dove si forma l'attesa", "Accettazioni IN: dalla consegna"))
ritaglia("08_fasi_out", carte("chi chiude l'accettazione", "percorso del campione"))
ritaglia("09_fasi_esami", carte("Esami che chiudono per ultimi"))

# --- Ruolo esegue (Bergamo) ------------------------------------------------------
ruolo("esegue")
pagina("Quadro generale")
aspetta("presa in carico")
scatta("10_quadro_esegue", 980)
pagina("Fasi")
ritaglia("11_fasi_esegue", carte("tratti del percorso", "centro di costo che invia"))
ruolo("accetta")

# --- Sportello di reparto: Virologia ---------------------------------------------
centro(["4130"])
pagina("Fasi")
aspetta("sportelli di reparto")
ritaglia("12_fasi_sportello", carte("sportelli di reparto"))

# --- Data prevista e Metodo, Istituto ------------------------------------------------
centro([])
pagina("Data prevista")
aspetta("Scarto fra giorni effettivi")
scatta("13_data_prevista", 980)
pagina("Metodo")
aspetta("Che cosa si misura")
scatta("14_metodo", 980)

# --- Menu Guida aperto -------------------------------------------------------------
js("[...document.querySelectorAll('.navbar .dropdown-toggle')].find(e => e.innerText.includes('Guida')).click()", 1.5)
ritaglia("15_menu_guida", "[document.querySelector('.navbar'), [...document.querySelectorAll('.navbar .dropdown-menu')].find(e => e.offsetParent)]", 0)

c.chiudi()
