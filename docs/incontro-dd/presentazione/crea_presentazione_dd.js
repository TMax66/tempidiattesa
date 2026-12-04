// Deck per l'incontro con i Direttori di Dipartimento (TAUT, dicembre 2026).
// Numeri da docs/incontro-dd/dati/numeri_dipartimenti.json (script/numeri_dipartimenti.R).
// Uso: copiare in una cartella con node_modules/pptxgenjs e i tre sfondi della skill
// izsler-template-slide, poi `node crea_presentazione_dd.js taut_dd.pptx`.
const pptxgen = require("pptxgenjs");
const fs = require("fs");
const DATI = "C:/Users/vito.tranquillo/Desktop/GitProjects/tempidiattesa/docs/incontro-dd/dati/numeri_dipartimenti.json";
const OUT = process.argv[2] || "taut_dd.pptx";
const N = JSON.parse(fs.readFileSync(DATI, "utf8"));

const VERDE = "2B563C", VERDE_CH = "66AC43", BLU = "34548F", NERO = "1A1A1A", GRIGIO = "808080";
const TINTA_V = "EAF2E4", TINTA_B = "E8EDF5", GRIGIO_CH = "F2F2F2", GIALLO = "C9A227", ROSSO = "A94442";
const F = "Calibri";
const COL_LIV = { "Oltre l'obiettivo": VERDE, "Obiettivo raggiunto": VERDE_CH, "Vicino all'obiettivo": GIALLO, "Sotto l'obiettivo": ROSSO, "Casi insufficienti": GRIGIO };

// formati italiani
const it = (x, d = 0) => {
  if (x === null || x === undefined) return "–";
  const [i, f] = Number(x).toFixed(d).split(".");
  return i.replace(/\B(?=(\d{3})+(?!\d))/g, ".") + (f ? "," + f : "");
};
const pct = x => x === null || x === undefined ? "–" : it(x, 1) + "%";
const breve = s => s.replace("Sportello di reparto – ", "Sportello ").replace("Sede Territoriale di ", "")
  .replace("Reparto ", "").replace("Laboratori ", "").replace("Laboratorio  di ", "").replace("Laboratorio ", "")
  .replace(" ( Bologna)", " Bologna").replace("Tecnologie Biologiche Applicate (TBA)", "TBA").replace(/^./, c => c.toUpperCase());

const pres = new pptxgen();
pres.defineLayout({ name: "IZSLER_4_3", width: 10, height: 7.5 });
pres.layout = "IZSLER_4_3";
pres.author = "IZSLER - Controllo di gestione";
pres.title = "Tempi di attesa dell'utenza: incontro con i Direttori di Dipartimento";
pres.theme = { headFontFace: F, bodyFontFace: F };
pres.defineSlideMaster({ title: "CONTENUTO", background: { path: "contenuto_fascia_sfondo.jpeg" } });

const T = (s, text, o) => s.addText(text, Object.assign({ fontFace: F, color: NERO, isTextBox: true, valign: "top", margin: 0 }, o));

// Struttura comune: etichetta, titolo, risposta, che cosa ne ricava il Dipartimento
function pagina(etichetta, titolo, risposta, ricava, note) {
  const s = pres.addSlide({ masterName: "CONTENUTO" });
  const we = Math.max(1.35, 0.12 * etichetta.length + 0.3);
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 1.0, w: we, h: 0.3, fill: { color: VERDE_CH }, rectRadius: 0.08, line: { type: "none" } });
  T(s, etichetta, { x: 0.6, y: 1.0, w: we, h: 0.3, fontSize: 12, bold: true, color: "FFFFFF", align: "center", valign: "middle", charSpacing: 1 });
  T(s, titolo, { x: 0.6, y: 1.36, w: 8.8, h: 0.62, fontSize: 24, bold: true, color: VERDE, valign: "middle" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 2.08, w: 8.8, h: 0.8, fill: { color: VERDE }, rectRadius: 0.08, line: { type: "none" } });
  T(s, "IN SINTESI", { x: 0.8, y: 2.08, w: 1.2, h: 0.8, fontSize: 11, bold: true, color: "CFE3C3", valign: "middle", charSpacing: 1 });
  T(s, risposta, { x: 1.95, y: 2.08, w: 7.3, h: 0.8, fontSize: 15, bold: true, color: "FFFFFF", valign: "middle" });
  if (ricava) {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 6.12, w: 8.8, h: 0.78, fill: { color: TINTA_B }, rectRadius: 0.08, line: { type: "none" } });
    T(s, [
      { text: "Che cosa ne ricava il Dipartimento  ", options: { bold: true, color: BLU } },
      { text: ricava, options: { color: NERO } },
    ], { x: 0.8, y: 6.12, w: 8.4, h: 0.78, fontSize: 13, valign: "middle" });
  }
  if (note) s.addNotes(note);
  return s;
}

// celle di tabella
const H = (t, al) => ({ text: t, options: { bold: true, color: "FFFFFF", fill: { color: VERDE }, align: al || "right", valign: "middle" } });
const L = t => ({ text: t, options: { align: "left" } });
const R = (t, o) => ({ text: t, options: Object.assign({ align: "right" }, o || {}) });
const LIV = (p, liv) => liv === undefined ? R("–", { color: GRIGIO }) : liv === "Casi insufficienti" || p === null || p === undefined
  ? R("pochi casi", { color: GRIGIO, italic: true, fontSize: 9 })
  : R(pct(p), { bold: true, color: COL_LIV[liv] });
const opzTab = (x, y, w, colW, fs, rh) => ({ x, y, w, colW, rowH: rh || 0.27, fontFace: F, fontSize: fs || 11, color: NERO, valign: "middle",
  border: { type: "solid", pt: 0.5, color: "D9D9D9" }, fill: { color: "FFFFFF" }, margin: [0, 0.05, 0, 0.05] });

function legenda(s, y) {
  const liv = [["Oltre l'obiettivo", "≥ 95%"], ["Obiettivo raggiunto", "90–95%"], ["Vicino all'obiettivo", "85–90%"], ["Sotto l'obiettivo", "< 85%"]];
  liv.forEach((l, i) => {
    const x = 0.6 + i * 2.2;
    s.addShape(pres.shapes.OVAL, { x, y: y + 0.06, w: 0.14, h: 0.14, fill: { color: COL_LIV[l[0]] }, line: { type: "none" } });
    T(s, [{ text: l[0] + " ", options: { bold: true } }, { text: l[1], options: { color: GRIGIO } }], { x: x + 0.2, y, w: 2.0, h: 0.26, fontSize: 10, valign: "middle" });
  });
}

const dip = nome => N.dipartimenti.find(d => d.dipartimento === nome);
const dipEs = nome => N.dipartimenti_esegue.find(d => d.dipartimento === nome);
const cdcDi = nome => N.cdc.filter(d => d.dipartimento === nome);
const esDi = nome => N.cdc_esegue.filter(d => d.dipartimento === nome && d.esami >= 10);
const esCdc = cdc => N.cdc_esegue.find(d => d.cdc === cdc);
const I = N.istituto[0], IE = N.istituto_esegue[0], IP = N.istituto_prevista[0];
const LOMB = "Dipartimento Area Territoriale Lombardia", ER = "Dipartimento Area Territoriale Emilia Romagna",
  SAA = "Dipartimento Sicurezza Alimentare e Ambiente", SBA = "Dipartimento Salute, Benessere Animale, Ambiente",
  RI = "Dipartimento Ricerca e Innovazione";
const PERIODO = "consegne dal 27/07 al 13/10/2026, accettazioni consolidate";

// ---------------------------------------------------------------- 1 copertina
{
  const s = pres.addSlide();
  s.background = { path: "copertina_sfondo.jpeg" };
  T(s, "Tempi di attesa dell'utenza", { x: 0.45, y: 3.55, w: 2.45, h: 0.75, fontSize: 18, bold: true, color: VERDE });
  T(s, "Monitoraggio e proposta di target: il progetto e i numeri di ciascun dipartimento", { x: 0.45, y: 4.3, w: 2.45, h: 1.3, fontSize: 13, color: NERO });
  T(s, "Direttori di Dipartimento\ndata da definire", { x: 0.45, y: 5.65, w: 2.45, h: 0.55, fontSize: 12, bold: true, color: BLU });
  T(s, "Controllo di gestione", { x: 0.45, y: 6.2, w: 2.45, h: 0.35, fontSize: 12, color: NERO });
  s.addNotes("Incontro unico con i cinque Direttori di Dipartimento, un'ora. Si presenta il progetto nella fase attuale: che cosa misura l'applicativo, la proposta di target che la Direzione generale ha visto il 30/11, i numeri di ciascun dipartimento, che cosa chiediamo ai Dipartimenti.");
}

// ---------------------------------------------------------------- 2 percorso
{
  const s = pres.addSlide({ masterName: "CONTENUTO" });
  T(s, "Il percorso dell'incontro", { x: 0.6, y: 1.0, w: 8.8, h: 0.6, fontSize: 28, bold: true, color: VERDE, valign: "middle" });
  T(s, "Un'ora: venti minuti sul metodo, venticinque sui dipartimenti, quindici per le richieste e la discussione.",
    { x: 0.6, y: 1.65, w: 8.8, h: 0.5, fontSize: 14, color: GRIGIO });
  const righe = [
    ["A che punto è il progetto", "metodo"],
    ["Che cosa misuriamo", "metodo"],
    ["La proposta: ognuno risponde del tratto che governa", "metodo"],
    ["Due ruoli: chi accetta e chi esegue", "metodo"],
    ["I cinque dipartimenti a confronto", "dipartimenti"],
    ["Un dipartimento alla volta", "dipartimenti"],
    ["Una data prevista per l'utente", "novità"],
    ["Dall'indicatore alla singola accettazione", "novità"],
    ["Che cosa i dati non dicono ancora", "limiti"],
    ["Che cosa chiediamo ai Dipartimenti", ""],
  ];
  righe.forEach((r, i) => {
    const y = 2.25 + i * 0.42;
    const ultima = i === righe.length - 1;
    s.addShape(pres.shapes.OVAL, { x: 0.6, y: y + 0.04, w: 0.36, h: 0.36, fill: { color: ultima ? BLU : VERDE }, line: { type: "none" } });
    T(s, String(i + 1), { x: 0.6, y: y + 0.04, w: 0.36, h: 0.36, fontSize: 13, bold: true, color: "FFFFFF", align: "center", valign: "middle" });
    T(s, r[0], { x: 1.15, y, w: 6.1, h: 0.44, fontSize: 16, bold: ultima, color: NERO, valign: "middle" });
    if (r[1]) {
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 7.55, y: y + 0.06, w: 1.85, h: 0.32, fill: { color: GRIGIO_CH }, rectRadius: 0.06, line: { type: "none" } });
      T(s, r[1], { x: 7.55, y: y + 0.06, w: 1.85, h: 0.32, fontSize: 11, color: GRIGIO, align: "center", valign: "middle" });
    }
  });
}

// ---------------------------------------------------------------- 3 a che punto
{
  const s = pagina("IL PROGETTO", "A che punto è il progetto",
    "L'applicativo di monitoraggio è pronto e la Direzione generale lo ha visto il 30/11. I target non sono ancora decisi.",
    "i numeri che vedete sono già quelli dell'applicativo; la proposta di target è tecnica e si può correggere con il vostro contributo.",
    "Il monitoraggio è stato ricostruito a novembre 2026: nuove regole di misura (attesa dalla consegna, giorni lavorativi senza festività, IN e OUT separati), perimetro dalle consegne del 27/07/2026, quando tutte le date del percorso sono registrate. Il 30/11 la Direzione generale ha visto l'applicativo e la proposta di target per tratto governato, con la Sede di Bergamo come esempio: l'applicativo va bene con piccole modifiche (tolto un riquadro della pagina Fasi, aggiunta la pagina Data prevista). L'applicativo è ora in prova sul server di test dell'Istituto e si aggiorna ogni mattina; dal 04/12 un clic sulle tabelle apre le singole accettazioni con le date di ogni tratto. Resta in prova per un periodo di rodaggio: la pubblicazione definitiva avverrà dopo la valutazione dei Direttori di Dipartimento. La decisione sui target spetta alla Direzione.");
  const tappe = [
    ["Novembre 2026", "Ricostruzione delle misure e dell'applicativo", GRIGIO],
    ["30 novembre", "Direzione generale: applicativo e proposta di target", VERDE],
    ["Oggi", "Direttori di Dipartimento: numeri e contributi", BLU],
    ["Prossimi passi", "Rodaggio e vostra valutazione; poi versione definitiva e target decisi dalla Direzione", GRIGIO],
  ];
  tappe.forEach((t, i) => {
    const x = 0.6 + i * 2.22, w = 2.05;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 3.25, w, h: 1.9, fill: { color: t[2] === GRIGIO ? GRIGIO_CH : t[2] }, rectRadius: 0.08, line: { type: "none" } });
    const c = t[2] === GRIGIO ? NERO : "FFFFFF";
    T(s, t[0], { x: x + 0.15, y: 3.38, w: w - 0.3, h: 0.4, fontSize: 15, bold: true, color: t[2] === GRIGIO ? VERDE : "FFFFFF" });
    T(s, t[1], { x: x + 0.15, y: 3.85, w: w - 0.3, h: 1.2, fontSize: 13, color: c });
    if (i < 3) s.addShape(pres.shapes.LINE, { x: x + w + 0.02, y: 4.2, w: 0.13, h: 0, line: { color: GRIGIO, width: 1.5, endArrowType: "triangle" } });
  });
  T(s, "Perimetro: campioni consegnati dal 27/07/2026, da quando tutte le date del percorso sono registrate. Esclusi per ora: SIGLA, latte di routine, prestazioni senza campione.",
    { x: 0.6, y: 5.35, w: 8.8, h: 0.55, fontSize: 12, italic: true, color: GRIGIO });
}

// ---------------------------------------------------------------- 4 che cosa misuriamo
{
  const s = pagina("MISURA", "Che cosa misuriamo",
    "I giorni lavorativi dalla consegna del campione all'Istituto al primo Rapporto di Prova.",
    "si misura l'attesa che l'utente vive, non quella che registra il sistema. IN e OUT non si sommano mai.",
    `Si parte dalla consegna e non dalla registrazione dell'accettazione, perché per l'utente l'attesa comincia quando lascia il campione. Sabati, domeniche e festività nazionali non contano; attesa 0 = rapporto uscito il giorno della consegna. IN: tutti gli esami eseguiti dalla struttura che riceve il campione. OUT: almeno un esame eseguito da un'altra struttura. Istituto, ${PERIODO}: ${it(I.acc)} accettazioni, ${pct(I.quota_out)} OUT. IN mediana ${I.med_in} giorni, 90° percentile ${I.p90_in}; OUT mediana ${I.med_out}, 90° percentile ${I.p90_out}.`);
  const tappe = ["Consegna", "Accettazione", "Programmazione", "Inizio analisi", "Fine analisi", "Rapporto di Prova"];
  const w = 1.3, g = 0.2;
  tappe.forEach((t, i) => {
    const x = 0.6 + i * (w + g), estremo = i === 0 || i === 5;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 3.15, w, h: 0.62, fill: { color: estremo ? BLU : GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    T(s, t, { x, y: 3.15, w, h: 0.62, fontSize: i === 5 ? 11 : 12, bold: true, color: estremo ? "FFFFFF" : NERO, align: "center", valign: "middle" });
    if (i < 5) s.addShape(pres.shapes.LINE, { x: x + w + 0.02, y: 3.46, w: g - 0.04, h: 0, line: { color: GRIGIO, width: 1.5, endArrowType: "triangle" } });
  });
  s.addShape(pres.shapes.LINE, { x: 0.6 + w / 2, y: 3.98, w: 5 * (w + g), h: 0, line: { color: VERDE, width: 2, beginArrowType: "triangle", endArrowType: "triangle" } });
  T(s, "Tempo di attesa dell'utenza, in giorni lavorativi", { x: 0.6, y: 4.05, w: 8.8, h: 0.35, fontSize: 14, bold: true, color: VERDE, align: "center" });
  const box = (x, tit, col, txt) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 4.6, w: 4.25, h: 1.3, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    T(s, tit, { x: x + 0.2, y: 4.7, w: 3.9, h: 0.35, fontSize: 16, bold: true, color: col });
    T(s, txt, { x: x + 0.2, y: 5.07, w: 3.9, h: 0.75, fontSize: 13 });
  };
  box(0.6, `IN · ${it(I.IN)} accettazioni`, BLU, `Tutti gli esami eseguiti da chi riceve il campione. Mediana ${I.med_in} giorni, 9 su 10 entro ${I.p90_in}.`);
  box(5.15, `OUT · ${it(I.OUT)} accettazioni`, VERDE, `Almeno un esame eseguito da un'altra struttura. Mediana ${I.med_out} giorni, 9 su 10 entro ${I.p90_out}.`);
}

// ---------------------------------------------------------------- 5 la regola
{
  const s = pagina("PROPOSTA", "Ognuno risponde del tratto che governa",
    "Ogni struttura è giudicata solo sui tempi che dipendono da lei, con soglie prese dai tempi reali dell'Istituto.",
    "la soglia non è un tempo ideale: è il tempo entro cui l'Istituto chiude quel tratto in 9 casi su 10. L'obiettivo è fare come la norma dell'Istituto.",
    "Soglia di ogni tratto = tempo entro cui l'Istituto, nel 2026, compie quel tratto nel 90% dei casi, a giorni interi, senza margini. IN: chi accetta esegue tutto e risponde dell'attesa intera; la soglia dipende dagli esami richiesti (il valore più alto fra gli esami dell'accettazione), da 1 a oltre 15 giorni. OUT: chi accetta governa la partenza del campione (consegna → invio, 5 giorni) e la chiusura (rientro del risultato → Rapporto di Prova, 2 giorni); trasferimento, sosta e analisi presso chi esegue non dipendono da chi accetta. L'attesa OUT intera è un esito di rete, senza livello. Chi esegue per altri risponde del tratto presa in carico → fine analisi, con una soglia per esame. Livelli uguali per tutti: 90% obiettivo, 95% livello sfidante; sotto i 30 casi nessun livello.");
  const tr = [
    { t: "Consegna → invio", chi: "Chi accetta", s: "entro 5 giorni", c: VERDE, w: 2.3 },
    { t: "Trasferimento, sosta, analisi", chi: "Rete e laboratorio che esegue", s: "soglia per esame di chi esegue", c: GRIGIO, w: 4.1 },
    { t: "Rientro → Rapporto", chi: "Chi accetta", s: "entro 2 giorni", c: VERDE, w: 2.3 },
  ];
  T(s, "OUT", { x: 0.6, y: 3.05, w: 0.6, h: 0.35, fontSize: 14, bold: true, color: VERDE });
  let x = 0.6;
  tr.forEach(o => {
    s.addShape(pres.shapes.RECTANGLE, { x, y: 3.42, w: o.w - 0.05, h: 0.95, fill: { color: o.c }, line: { type: "none" } });
    T(s, o.t, { x: x + 0.12, y: 3.47, w: o.w - 0.3, h: 0.35, fontSize: 13, bold: true, color: "FFFFFF" });
    T(s, o.chi, { x: x + 0.12, y: 3.8, w: o.w - 0.3, h: 0.27, fontSize: 11, color: "FFFFFF" });
    T(s, o.s, { x: x + 0.12, y: 4.05, w: o.w - 0.3, h: 0.27, fontSize: 11, bold: true, color: "FFFFFF" });
    x += o.w + 0.05;
  });
  T(s, "IN", { x: 0.6, y: 4.47, w: 0.6, h: 0.3, fontSize: 14, bold: true, color: BLU });
  s.addShape(pres.shapes.RECTANGLE, { x: 0.6, y: 4.8, w: 8.8, h: 0.5, fill: { color: BLU }, line: { type: "none" } });
  T(s, [{ text: "Attesa intera · chi accetta · ", options: { bold: true } }, { text: "soglia secondo gli esami richiesti (da 1 a oltre 15 giorni)" }],
    { x: 0.72, y: 4.8, w: 8.5, h: 0.5, fontSize: 13, color: "FFFFFF", valign: "middle" });
  const liv = [["Oltre l'obiettivo", "≥ 95%"], ["Obiettivo raggiunto", "90–95%"], ["Vicino all'obiettivo", "85–90%"], ["Sotto l'obiettivo", "< 85%"]];
  liv.forEach((l, i) => {
    const xx = 0.6 + i * 2.2333;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: xx, y: 5.42, w: 2.1, h: 0.6, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    s.addShape(pres.shapes.OVAL, { x: xx + 0.13, y: 5.62, w: 0.2, h: 0.2, fill: { color: COL_LIV[l[0]] }, line: { type: "none" } });
    T(s, [{ text: l[0], options: { bold: true, breakLine: true } }, { text: l[1], options: { color: GRIGIO } }], { x: xx + 0.42, y: 5.42, w: 1.65, h: 0.6, fontSize: 12, valign: "middle" });
  });
}

// ---------------------------------------------------------------- 6 due ruoli
{
  const s = pagina("RUOLI", "Due ruoli: chi accetta e chi esegue",
    "Un laboratorio può accettare campioni, eseguire esami per altri, o entrambe le cose: ha un indicatore per ciascun ruolo.",
    "anche i laboratori che non accettano hanno un indicatore loro. Gli sportelli di reparto rispondono per intero delle accettazioni che registrano.",
    `Nell'applicativo il filtro Ruolo distingue: 'Accetta' (accettazioni registrate dal centro di costo, attesa dell'utente) ed 'Esegue esami per altre strutture' (tratto presa in carico → fine analisi, soglia per esame). Istituto: ${it(IE.esami)} esami eseguiti per altre strutture, ${pct(IE.es_ok)} in soglia; mediana ${IE.med} giorno, 90° percentile ${IE.p90}. Sportelli di reparto: i codici 41CC…47CC e 550C registrano dal 2026 le accettazioni dei reparti di sede e non eseguono esami; scegliendo un laboratorio del reparto con ruolo 'Accetta' si vedono le accettazioni del suo sportello, intere. Non si dividono fra i laboratori perché dentro il reparto la data di invio non è mai registrata e la presa in carico solo in parte. La pagina Fasi mostra per ogni sportello quale laboratorio chiude le accettazioni. Il tempo fra fine analisi e Rapporto di chi esegue non è attribuibile: la data di validazione non è registrata.`);
  const card = (x, tit, col, righe) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 3.05, w: 2.85, h: 2.2, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    s.addShape(pres.shapes.RECTANGLE, { x, y: 3.05, w: 2.85, h: 0.5, fill: { color: col }, line: { type: "none" } });
    T(s, tit, { x: x + 0.15, y: 3.05, w: 2.6, h: 0.5, fontSize: 14, bold: true, color: "FFFFFF", valign: "middle" });
    T(s, righe, { x: x + 0.15, y: 3.65, w: 2.6, h: 1.55, fontSize: 13 });
  };
  card(0.6, "Accetta", BLU, [
    { text: "Le sedi territoriali, gli sportelli di reparto, alcuni laboratori.", options: { breakLine: true } },
    { text: " ", options: { fontSize: 6, breakLine: true } },
    { text: "Risponde di: ", options: { bold: true } }, { text: "attesa intera delle IN; invio e chiusura delle OUT." },
  ]);
  card(3.575, "Esegue per altri", VERDE, [
    { text: `${it(IE.esami)} esami ricevuti da altre strutture nel periodo.`, options: { breakLine: true } },
    { text: " ", options: { fontSize: 6, breakLine: true } },
    { text: "Risponde di: ", options: { bold: true } }, { text: `presa in carico → fine analisi, soglia per esame. Istituto ${pct(IE.es_ok)}.` },
  ]);
  card(6.55, "Sportello di reparto", GRIGIO, [
    { text: "Registra le accettazioni del reparto, non esegue esami.", options: { breakLine: true } },
    { text: " ", options: { fontSize: 6, breakLine: true } },
    { text: "Risponde di: ", options: { bold: true } }, { text: "le sue accettazioni, intere. Si vede quale laboratorio le chiude." },
  ]);
}

// ---------------------------------------------------------------- 7 i cinque dipartimenti
{
  const s = pagina("DIPARTIMENTI", "I cinque dipartimenti a confronto",
    "Tutti i dipartimenti eseguono per altri in obiettivo. Le differenze stanno nelle accettazioni: due aree territoriali in obiettivo, i reparti di sede più vicini alla soglia.",
    "la tabella è un quadro d'insieme, non una classifica: i dipartimenti hanno ruoli diversi e il confronto utile è fra strutture simili.",
    `Quote entro la soglia proposta, ${PERIODO}. Accettazioni per dipartimento della struttura che accetta; esami eseguiti per dipartimento di chi esegue. Istituto: IN ${pct(I.in_ok)}, invio ${pct(I.inv_ok)}, Rapporto dopo il rientro ${pct(I.rdp_ok)}, eseguiti per altri ${pct(IE.es_ok)}. Lombardia: l'invio (89,8%) è vicino all'obiettivo per Sondrio (59,9%). Sicurezza Alimentare: le OUT sono poche (5%) e partono tardi; IN 87,9%. Salute e Benessere Animale: poche OUT (61), quindi la quota sull'invio pesa poco; il ruolo principale è eseguire per altri (${it(dipEs(SBA).esami)} esami). Ricerca e Innovazione: 89 accettazioni, soprattutto esegue (${it(dipEs(RI).esami)} esami).`);
  const nomi = { [LOMB]: "Area Territoriale Lombardia", [ER]: "Area Territoriale Emilia Romagna", [SAA]: "Sicurezza Alimentare e Ambiente", [SBA]: "Salute, Benessere Animale, Ambiente", [RI]: "Ricerca e Innovazione" };
  const rows = [[H("Dipartimento", "left"), H("Accettazioni"), H("% OUT"), H("IN"), H("Invio"), H("Rapporto"), H("Esami per altri"), H("Eseguiti")]];
  [LOMB, ER, SAA, SBA, RI].forEach(n => {
    const d = dip(n), e = dipEs(n);
    rows.push([L(nomi[n]), R(it(d.acc)), R(pct(d.quota_out)), LIV(d.in_ok, d.liv_in), LIV(d.inv_ok, d.liv_inv), LIV(d.rdp_ok, d.liv_rdp), R(it(e.esami)), LIV(e.es_ok, e.liv_es)]);
  });
  rows.push([L("Istituto"), R(it(I.acc)), R(pct(I.quota_out)), LIV(I.in_ok, I.liv_in), LIV(I.inv_ok, I.liv_inv), LIV(I.rdp_ok, I.liv_rdp), R(it(IE.esami)), LIV(IE.es_ok, IE.liv_es)]
    .map(c => ({ text: c.text, options: Object.assign({}, c.options, { fill: { color: GRIGIO_CH }, bold: true }) })));
  s.addTable(rows, opzTab(0.6, 3.05, 8.8, [2.85, 1.0, 0.75, 0.75, 0.75, 0.9, 1.0, 0.8], 12, 0.37));
  legenda(s, 5.7);
}

// ---------------------------------------------------------------- 8-9 aree territoriali
function territoriale(nome, etichetta, titolo, risposta, ricava, note) {
  const s = pagina(etichetta, titolo, risposta, ricava, note);
  const rows = [[H("Sede", "left"), H("Accett."), H("% OUT"), H("IN"), H("Invio"), H("Rapporto"), H("Esami per altri"), H("Eseguiti")]];
  cdcDi(nome).forEach(c => {
    const e = esCdc(c.cdc) || {};
    rows.push([L(breve(c.nome_cdc)), R(it(c.acc)), R(it(c.quota_out, 0) + "%"), LIV(c.in_ok, c.liv_in), LIV(c.inv_ok, c.liv_inv), LIV(c.rdp_ok, c.liv_rdp), R(it(e.esami)), LIV(e.es_ok, e.liv_es)]);
  });
  const d = dip(nome), e = dipEs(nome);
  rows.push([L("Dipartimento"), R(it(d.acc)), R(it(d.quota_out, 0) + "%"), LIV(d.in_ok, d.liv_in), LIV(d.inv_ok, d.liv_inv), LIV(d.rdp_ok, d.liv_rdp), R(it(e.esami)), LIV(e.es_ok, e.liv_es)]
    .map(c => ({ text: c.text, options: Object.assign({}, c.options, { fill: { color: GRIGIO_CH }, bold: true }) })));
  const rh = Math.min(0.27, 2.85 / rows.length);
  s.addTable(rows, opzTab(0.6, 2.98, 8.8, [2.0, 0.85, 0.75, 0.9, 0.9, 1.0, 1.35, 1.05], 11, rh));
  return s;
}
{
  const d = dip(LOMB), so = N.cdc.find(c => c.cdc === "6130"), mi = N.cdc.find(c => c.cdc === "6420");
  territoriale(LOMB, "LOMBARDIA", "Dipartimento Area Territoriale Lombardia",
    `${it(d.acc)} accettazioni, ${it(d.quota_out, 0)}% OUT. IN e chiusura delle OUT in obiettivo; l'invio dei campioni è vicino all'obiettivo per Sondrio.`,
    `Sondrio invia entro 5 giorni il ${pct(so.inv_ok)} dei campioni OUT: è il primo punto da capire. Mantova, Cremona e Milano sono vicine all'obiettivo sulle IN.`,
    `Quote entro la soglia proposta, ${PERIODO}. Dipartimento: IN ${pct(d.in_ok)}, invio ${pct(d.inv_ok)}, Rapporto dopo il rientro ${pct(d.rdp_ok)}, attesa OUT intera (esito di rete, senza livello) ${pct(d.rete)}; esami eseguiti per altri ${pct(dipEs(LOMB).es_ok)}. Sondrio: OUT ${pct(so.quota_out)} delle accettazioni, mediana OUT ${so.med_out} giorni e 90° percentile ${so.p90_out}; invio ${pct(so.inv_ok)}, Rapporto dopo il rientro ${pct(so.rdp_ok)}. Sondrio ha anche 138 OUT chiuse da un esame interno iniziato dopo il rientro di quello esterno, con mediana 34 giorni (dato del 24/11, non approfondito): da verificare con la sede. Milano: invio ${pct(mi.inv_ok)}. Bergamo è l'esempio guidato presentato alla Direzione generale.`);
}
{
  const d = dip(ER), fe = N.cdc.find(c => c.cdc === "5120"), ra = N.cdc.find(c => c.cdc === "5220");
  territoriale(ER, "EMILIA ROMAGNA", "Dipartimento Area Territoriale Emilia Romagna",
    `${it(d.acc)} accettazioni, ${it(d.quota_out, 0)}% OUT. Il dipartimento più regolare: oltre l'obiettivo su invio e chiusura delle OUT, obiettivo raggiunto sulle IN.`,
    `Ferrara è sotto l'obiettivo sulle IN (${pct(fe.in_ok)} su ${it(fe.n_in)} accettazioni). Ravenna accetta solo OUT e chiude il Rapporto entro 2 giorni nell'${it(ra.rdp_ok, 0)}% dei casi.`,
    `Quote entro la soglia proposta, ${PERIODO}. Dipartimento: IN ${pct(d.in_ok)}, invio ${pct(d.inv_ok)}, Rapporto dopo il rientro ${pct(d.rdp_ok)}, attesa OUT intera (esito di rete) ${pct(d.rete)}; esami eseguiti per altri ${pct(dipEs(ER).es_ok)}. Reggio Emilia è oltre l'obiettivo su tutti e tre i tratti. Ferrara: ${it(fe.acc)} accettazioni, ${pct(fe.quota_out)} OUT; IN mediana ${fe.med_in}, 90° percentile ${fe.p90_in}. Ravenna: ${it(ra.acc)} accettazioni, tutte OUT. Forlì: invio ${pct(N.cdc.find(c => c.cdc === "5210").inv_ok)}, vicino all'obiettivo.`);
}

// ---------------------------------------------------------------- 10-12 dipartimenti con sportelli e laboratori
function reparti(nome, etichetta, titolo, risposta, ricava, note, chiude) {
  const s = pagina(etichetta, titolo, risposta, ricava, note);
  T(s, "Accettano", { x: 0.6, y: 2.98, w: 4.9, h: 0.28, fontSize: 13, bold: true, color: BLU });
  const ra = [[H("Chi accetta", "left"), H("Accett."), H("IN"), H("Invio"), H("Rapp.")]];
  cdcDi(nome).forEach(c => ra.push([L(breve(c.nome_cdc) + (c.cdc.match(/C$/) ? ` (${c.cdc})` : "")), R(it(c.acc)), LIV(c.in_ok, c.liv_in), LIV(c.inv_ok, c.liv_inv), LIV(c.rdp_ok, c.liv_rdp)]));
  s.addTable(ra, opzTab(0.6, 3.28, 4.9, [2.35, 0.65, 0.65, 0.6, 0.65], 10, Math.min(0.27, 2.0 / ra.length)));
  T(s, "Eseguono per altre strutture", { x: 5.7, y: 2.98, w: 3.7, h: 0.28, fontSize: 13, bold: true, color: VERDE });
  const re = [[H("Laboratorio", "left"), H("Esami"), H("Strutt."), H("In soglia")]];
  esDi(nome).forEach(c => re.push([L(breve(c.nome_cdc)), R(it(c.esami)), R(it(c.strutture)), LIV(c.es_ok, c.liv_es)]));
  s.addTable(re, opzTab(5.7, 3.28, 3.7, [1.9, 0.6, 0.5, 0.7], 10, Math.min(0.27, 2.0 / re.length)));
  if (chiude) T(s, chiude, { x: 0.6, y: 5.45, w: 8.8, h: 0.6, fontSize: 11, italic: true, color: GRIGIO });
  return s;
}
const chiusure = nome => {
  const sp = N.sportelli.filter(x => x.dipartimento === nome);
  const per = {};
  sp.forEach(x => { (per[x.cdc] = per[x.cdc] || []).push(x); });
  return Object.keys(per).map(k => {
    const tot = per[k].reduce((a, b) => a + b.acc, 0);
    return `${k}: ` + per[k].map(x => `${x.vinc_cdc_erogante} ${it(100 * x.acc / tot, 0)}%`).join(", ");
  }).join(" · ");
};
{
  const d = dip(SAA), c46 = N.cdc.find(c => c.cdc === "46CC"), c47 = N.cdc.find(c => c.cdc === "47CC"), c55 = N.cdc.find(c => c.cdc === "550C"), l5501 = esCdc("5501");
  reparti(SAA, "SICUREZZA ALIMENTARE", "Dipartimento Sicurezza Alimentare e Ambiente",
    `${it(d.acc)} accettazioni, quasi tutte IN, con attese più lunghe per la natura degli esami (mediana ${d.med_in}, 9 su 10 entro ${d.p90_in}). In soglia l'${it(d.in_ok, 1)}%: vicino all'obiettivo.`,
    `gli sportelli Controllo Alimenti e Produzione Primaria sono sotto l'obiettivo sulle IN; le OUT del Controllo Alimenti partono tardi. Da capire se pesano gli esami o l'organizzazione.`,
    `Quote entro la soglia proposta, ${PERIODO}. Dipartimento: IN ${pct(d.in_ok)}, invio ${pct(d.inv_ok)} su ${it(d.n_inv)} OUT, Rapporto dopo il rientro ${pct(d.rdp_ok)}. Sportello Controllo Alimenti (46CC): IN ${pct(c46.in_ok)}, invio ${pct(c46.inv_ok)} su ${it(c46.n_inv)}. Sportello Produzione Primaria (47CC): IN ${pct(c47.in_ok)} con mediana ${c47.med_in} giorni: da capire quali esami restano fuori soglia. Sportello Chimico Bologna (550C): Rapporto dopo il rientro ${pct(c55.rdp_ok)} su ${it(c55.n_rdp)} OUT. Esami per altri: Chimico Alimenti Bologna (5501) ${pct(l5501.es_ok)}; Autocontrollo alimenti (4710): nessun esame misurabile (presa in carico o soglia mancanti). Le soglie per esami fatti da un solo laboratorio sono di fatto i suoi tempi: la quota misura soprattutto la regolarità nel tempo.`,
    "Laboratorio che chiude le accettazioni IN di ciascuno sportello: " + chiusure(SAA) + ".");
}
{
  const d = dip(SBA), e = dipEs(SBA), b = N.cdc.find(c => c.cdc === "4330"), bio = esCdc("4410");
  reparti(SBA, "SALUTE ANIMALE", "Dipartimento Salute, Benessere Animale, Ambiente",
    `Il ruolo principale è eseguire per gli altri: ${it(e.esami)} esami per ${e.strutture} strutture, il ${pct(e.es_ok)} in soglia. Le accettazioni proprie sono poche (${it(d.acc)}) e in obiettivo.`,
    `Batteriologia Specializzata invia in ritardo le sue poche OUT (${pct(b.inv_ok)} entro 5 giorni su ${b.n_inv}). Biochimica Clinica registra la presa in carico solo per metà degli esami.`,
    `Quote entro la soglia proposta, ${PERIODO}. Accettazioni: IN ${pct(d.in_ok)}; le OUT sono ${d.OUT}, quindi invio (${pct(d.inv_ok)}) e Rapporto dopo il rientro (${pct(d.rdp_ok)}) dipendono quasi solo da Batteriologia Specializzata. Esami per altri: Virologia 4130 ${pct(esCdc("4130").es_ok)} su ${it(esCdc("4130").esami)} esami, Diagnostica molecolare 4320 ${pct(esCdc("4320").es_ok)}, Biochimica 4410 ${pct(bio.es_ok)} ma solo ${it(bio.n_es)} esami su ${it(bio.esami)} hanno la presa in carico. Lo sportello di Virologia (41CC) è l'esempio presentato alla Direzione generale: 89,9% sulle IN, le chiude quasi tutte il laboratorio 4130.`,
    "Laboratorio che chiude le accettazioni IN di ciascuno sportello: " + chiusure(SBA) + ".");
}
{
  const d = dip(RI), e = dipEs(RI), g = N.cdc.find(c => c.cdc === "3300");
  reparti(RI, "RICERCA E INNOVAZIONE", "Dipartimento Ricerca e Innovazione",
    `Due laboratori che soprattutto eseguono per altri: ${it(e.esami)} esami per ${e.strutture} strutture, il ${pct(e.es_ok)} in soglia. Le accettazioni proprie sono ${d.acc}.`,
    `l'indicatore che conta qui è quello di chi esegue. Sulle poche accettazioni proprie (mediana ${d.med_in} giorni sulle IN) il livello è indicativo: soglie stimate su pochi casi.`,
    `Quote entro la soglia proposta, ${PERIODO}. Epidemiologia Genomica (3300): ${it(esCdc("3300").esami)} esami per altri, ${pct(esCdc("3300").es_ok)}; ${g.acc} accettazioni proprie, IN ${pct(g.in_ok)} su ${g.n_in}, mediana ${g.med_in} giorni (sequenziamenti). Laboratorio Studi sull'ambiente ed Autenticità (3200): ${esCdc("3200").esami} esami per altri, ${pct(esCdc("3200").es_ok)} su ${esCdc("3200").n_es} con soglia; 12 accettazioni proprie. Esami di un solo laboratorio: la soglia è di fatto il suo tempo abituale.`,
    null);
}

// ---------------------------------------------------------------- 13 data prevista
{
  const s = pagina("NOVITÀ", "Una data prevista per l'utente",
    `Se alla consegna avessimo comunicato una data, sarebbe stata rispettata nell'${it(IP.rispettata, 1)}% dei casi; solo l'${it(IP.oltre5, 1)}% avrebbe superato la data di oltre 5 giorni.`,
    "è una simulazione, non una comunicazione: serve a provare il metodo prima di un'eventuale Carta dei servizi. La data è prudente: mediana 5 giorni previsti contro 3 effettivi.",
    `Pagina 'Data prevista' dell'applicativo, aggiunta dopo l'incontro con la Direzione generale. Per ogni accettazione: data alla consegna = consegna + tempo entro cui l'Istituto chiude nel 90% dei casi l'esame più lungo richiesto (stessa regola della soglia IN), stimato fuori campione sui sei mesi che finiscono 45 giorni prima del mese di consegna. Si confronta con il Rapporto effettivo. ${it(IP.n_prev)} accettazioni consolidate con data. Aggiornare la data alla programmazione non la rende più precisa: la allunga nel 30% dei casi, quindi va ripensato. Circa il 4% delle date supera i 30 giorni e non è informativo.`);
  const rows = [[H("Dipartimento", "left"), H("Accettazioni"), H("Data rispettata"), H("Oltre 5 giorni"), H("Giorni previsti"), H("Giorni effettivi")]];
  const nomi = { [LOMB]: "Area Territoriale Lombardia", [ER]: "Area Territoriale Emilia Romagna", [SAA]: "Sicurezza Alimentare e Ambiente", [SBA]: "Salute, Benessere Animale, Ambiente", [RI]: "Ricerca e Innovazione" };
  [LOMB, ER, SAA, SBA, RI].forEach(n => {
    const p = N.dipartimenti_prevista.find(x => x.dipartimento === n);
    rows.push([L(nomi[n]), R(it(p.n_prev)), R(pct(p.rispettata), { bold: true }), R(pct(p.oltre5)), R(it(p.attesi_med)), R(it(p.effettivi_med))]);
  });
  rows.push([L("Istituto"), R(it(IP.n_prev)), R(pct(IP.rispettata)), R(pct(IP.oltre5)), R(it(IP.attesi_med)), R(it(IP.effettivi_med))]
    .map(c => ({ text: c.text, options: Object.assign({}, c.options, { fill: { color: GRIGIO_CH }, bold: true }) })));
  s.addTable(rows, opzTab(0.6, 3.05, 8.8, [3.0, 1.1, 1.25, 1.15, 1.15, 1.15], 12, 0.36));
  T(s, "Giorni lavorativi, mediane. Data comunicata alla consegna; accettazioni consolidate dal 27/07/2026.", { x: 0.6, y: 5.7, w: 8.8, h: 0.3, fontSize: 11, italic: true, color: GRIGIO });
}

// ---------------------------------------------------------------- 13 bis dettaglio delle accettazioni
{
  const s = pagina("NOVITÀ", "Dall'indicatore alla singola accettazione",
    "Un clic su una riga delle tabelle apre l'elenco delle accettazioni di quel gruppo, con la data di ogni tratto.",
    "dai livelli si arriva ai campioni che li determinano: i casi segnalati si spiegano con le date alla mano.",
    "Disponibile dal 04/12/2026 nelle tabelle per livello organizzativo, per laboratorio e per esame (con il ruolo Esegue, gli esami ricevuti). Un clic sulla colonna IN o OUT apre solo quel tipo. Per ogni accettazione: consegna, accettazione, programmazione, invio e presa in carico (OUT), inizio e fine analisi, Rapporto; ogni data è seguita dai giorni lavorativi del tratto che vi termina. Le date intermedie sono quelle dell'esame che chiude per ultimo. Finestra a tutto schermo con il numero di accettazione fermo, pulsanti Solo date / Solo giorni, esito rispetto alla soglia proposta, scaricamento per Excel di tutte le righe. L'esempio è un'accettazione OUT reale consegnata il 04/08/2026: chi accetta ha inviato il campione il giorno dopo e chiuso il Rapporto il giorno stesso del rientro; i 37 giorni restanti sono trasferimento, attesa e analisi presso chi esegue.");
  T(s, "Esempio: un'accettazione OUT, attesa 38 giorni lavorativi", { x: 0.6, y: 3.0, w: 8.8, h: 0.3, fontSize: 12, bold: true, color: GRIGIO });
  const tappe = [["Consegna", "04/08"], ["Accettazione", "04/08"], ["Invio", "05/08"], ["Presa in carico", "10/08"],
    ["Inizio analisi", "28/08"], ["Fine analisi", "25/09"], ["Rapporto", "25/09"]];
  const gg = [0, 1, 3, 14, 20, 0];
  const w = 1.1, g = 0.183, y0 = 3.35;
  const xs = i => 0.6 + i * (w + g);
  tappe.forEach((t, i) => {
    const x = xs(i), estremo = i === 0 || i === 6;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: y0, w, h: 0.72, fill: { color: estremo ? BLU : GRIGIO_CH }, rectRadius: 0.06, line: { type: "none" } });
    T(s, [{ text: t[0], options: { fontSize: 10, breakLine: true } }, { text: t[1], options: { fontSize: 15, bold: true } }],
      { x, y: y0, w, h: 0.72, color: estremo ? "FFFFFF" : NERO, align: "center", valign: "middle" });
    if (i < 6) {
      s.addShape(pres.shapes.LINE, { x: x + w + 0.02, y: y0 + 0.36, w: g - 0.04, h: 0, line: { color: GRIGIO, width: 1.25, endArrowType: "triangle" } });
      T(s, gg[i] + " gg", { x: x + w - 0.3, y: y0 + 0.78, w: 0.6 + g, h: 0.26, fontSize: 11, bold: true, color: NERO, align: "center", valign: "middle" });
    }
  });
  // chi governa ciascun tratto
  const barra = (i0, i1, col, txt) => {
    const x = xs(i0) + w / 2, x1 = xs(i1) + w / 2;
    s.addShape(pres.shapes.RECTANGLE, { x, y: 4.5, w: x1 - x, h: 0.07, fill: { color: col }, line: { type: "none" } });
    T(s, txt, { x: x - 0.25, y: 4.6, w: x1 - x + 0.5, h: 0.42, fontSize: 10.5, color: col, bold: true, align: "center" });
  };
  barra(0, 2, BLU, "Chi accetta: invio in 1 giorno (soglia 5)");
  barra(2, 5, VERDE, "Chi esegue: 37 giorni fra trasferimento, attesa e analisi");
  barra(5, 6, BLU, "Chi accetta: 0 (soglia 2)");
  const card = (x, tit, txt) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 5.12, w: 2.8, h: 0.9, fill: { color: GRIGIO_CH }, rectRadius: 0.06, line: { type: "none" } });
    T(s, tit, { x: x + 0.12, y: 5.17, w: 2.56, h: 0.28, fontSize: 12, bold: true, color: VERDE });
    T(s, txt, { x: x + 0.12, y: 5.45, w: 2.56, h: 0.55, fontSize: 10.5 });
  };
  card(0.6, "Date di ogni tratto", "Ogni data con i giorni lavorativi del tratto che vi termina.");
  card(3.6, "A tutto schermo", "Numero di accettazione fermo; pulsanti Solo date / Solo giorni.");
  card(6.6, "Scarica per Excel", "L'elenco intero, con tutte le colonne, per l'analisi dei casi.");
}

// ---------------------------------------------------------------- 14 limiti
{
  const s = pagina("LIMITI", "Che cosa i dati non dicono ancora",
    "I numeri sono affidabili come monitoraggio; come valutazione sono ancora indicativi.",
    "i livelli di oggi non sono un giudizio sulle strutture: servono a capire dove guardare e a correggere la proposta prima che diventi un obiettivo.",
    "Le soglie sono stimate sugli stessi dati che giudicano; per gli esami eseguiti da un solo laboratorio (circa il 31% delle accettazioni 2026) la soglia coincide con i suoi tempi abituali. Il periodo è di undici settimane e comprende agosto. Le date di invio e presa in carico le registra chi lavora: un ritardo di registrazione appare come attesa. SIGLA è escluso finché il fornitore non corregge le date degli esami; esclusi anche il latte di routine e le prestazioni senza campione. Gli sportelli di reparto non si dividono fra i laboratori.");
  const card = (x, y, tit, txt) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: 4.3, h: 1.45, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    T(s, tit, { x: x + 0.2, y: y + 0.12, w: 3.9, h: 0.35, fontSize: 14, bold: true, color: VERDE });
    T(s, txt, { x: x + 0.2, y: y + 0.5, w: 3.9, h: 0.9, fontSize: 12 });
  };
  card(0.6, 3.05, "Soglie autoreferenziali", "Stimate sugli stessi dati che giudicano. Per un esame fatto da un solo laboratorio la soglia è il suo tempo abituale.");
  card(5.1, 3.05, "Periodo breve", "Undici settimane, agosto compreso. Le date complete esistono solo dal 27/07/2026.");
  card(0.6, 4.6, "Date registrate da chi lavora", "Una presa in carico registrata tardi appare come trasferimento lungo; dove manca, il tratto non si misura.");
  card(5.1, 4.6, "Fuori dal perimetro", "SIGLA (date degli esami da correggere), latte di routine, prestazioni senza campione.");
}

// ---------------------------------------------------------------- 15 richieste
{
  const s = pagina("RICHIESTE", "Che cosa chiediamo ai Dipartimenti",
    "Quattro contributi per trasformare la proposta in uno strumento condiviso. La decisione sui target resta alla Direzione.",
    null,
    "Proposta: i Dipartimenti ricevono la guida con i propri numeri e rispondono entro una data da concordare. Punti già emersi da approfondire: Sondrio (invio e OUT chiuse da un esame interno dopo l'esterno), Ferrara (IN), sportelli Controllo Alimenti e Produzione Primaria (IN), Batteriologia Specializzata (invio), trasferimento Bergamo–Reggio Emilia (otto giorni fra invio e presa in carico).");
  const card = (x, y, n, tit, txt, col) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: 4.3, h: 1.5, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    s.addShape(pres.shapes.OVAL, { x: x + 0.18, y: y + 0.18, w: 0.42, h: 0.42, fill: { color: col }, line: { type: "none" } });
    T(s, n, { x: x + 0.18, y: y + 0.18, w: 0.42, h: 0.42, fontSize: 15, bold: true, color: "FFFFFF", align: "center", valign: "middle" });
    T(s, tit, { x: x + 0.75, y: y + 0.15, w: 3.4, h: 0.5, fontSize: 15, bold: true, color: col, valign: "middle" });
    T(s, txt, { x: x + 0.75, y: y + 0.65, w: 3.4, h: 0.8, fontSize: 12 });
  };
  card(0.6, 3.05, "1", "Le soglie per esame", "Segnalare gli esami la cui soglia non corrisponde al tempo tecnico ragionevole.", VERDE);
  card(5.1, 3.05, "2", "Le sequenze obbligate", "Quali esami devono attendere il risultato di un altro (antibiogramma, Pestivirus, Trichinella)?", VERDE);
  card(0.6, 4.7, "3", "La registrazione delle date", "Presa in carico, invio e consegna registrati sempre e il giorno stesso: senza date il tratto non si misura.", VERDE);
  card(5.1, 4.7, "4", "I casi da approfondire", "Una spiegazione per i punti segnalati, con le singole accettazioni aperte dall'applicativo, prima che i livelli diventino obiettivi.", BLU);
  T(s, "Proposta tecnica del Controllo di gestione sui dati 2026, non decisa dalla Direzione.", { x: 0.6, y: 6.3, w: 8.8, h: 0.4, fontSize: 12, italic: true, color: GRIGIO });
}

// ---------------------------------------------------------------- 16 chiusura
{
  const s = pres.addSlide();
  s.background = { path: "chiusura_sfondo.jpeg" };
}

pres.writeFile({ fileName: OUT }).then(f => console.log("scritto", f));
