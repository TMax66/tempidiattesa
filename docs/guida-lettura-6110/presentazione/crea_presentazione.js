const pptxgen = require("pptxgenjs");
const path = require("path");
const IMG = "C:/Users/vito.tranquillo/Desktop/GitProjects/tempidiattesa/docs/guida-lettura-6110/img/";
const OUT = process.argv[2] || "taut_dg.pptx";

const VERDE = "2B563C", VERDE_CH = "66AC43", BLU = "34548F", NERO = "1A1A1A", GRIGIO = "808080";
const TINTA_V = "EAF2E4", TINTA_B = "E8EDF5", GRIGIO_CH = "F2F2F2";
const F = "Calibri";

const pres = new pptxgen();
pres.defineLayout({ name: "IZSLER_4_3", width: 10, height: 7.5 });
pres.layout = "IZSLER_4_3";
pres.author = "IZSLER - Controllo di gestione";
pres.title = "Tempi di attesa dell'utenza: il caso Bergamo";
pres.theme = { headFontFace: F, bodyFontFace: F };

pres.defineSlideMaster({ title: "CONTENUTO", background: { path: "contenuto_fascia_sfondo.jpeg" } });

const T = (s, text, o) => s.addText(text, Object.assign({ fontFace: F, color: NERO, isTextBox: true, valign: "top", margin: 0 }, o));

// Struttura comune: numero della domanda, domanda, risposta, informazione per la Direzione
function domanda(n, testo, risposta, direzione, note) {
  const s = pres.addSlide({ masterName: "CONTENUTO" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 1.0, w: 1.35, h: 0.3, fill: { color: VERDE_CH }, rectRadius: 0.08, line: { type: "none" } });
  T(s, `DOMANDA ${n}`, { x: 0.6, y: 1.0, w: 1.35, h: 0.3, fontSize: 12, bold: true, color: "FFFFFF", align: "center", valign: "middle", charSpacing: 1 });
  T(s, testo, { x: 0.6, y: 1.36, w: 8.8, h: 0.62, fontSize: 24, bold: true, color: VERDE, valign: "middle" });
  // risposta
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 2.08, w: 8.8, h: 0.8, fill: { color: VERDE }, rectRadius: 0.08, line: { type: "none" } });
  T(s, "RISPOSTA", { x: 0.8, y: 2.08, w: 1.2, h: 0.8, fontSize: 11, bold: true, color: "CFE3C3", valign: "middle", charSpacing: 1 });
  T(s, risposta, { x: 1.95, y: 2.08, w: 7.3, h: 0.8, fontSize: 16, bold: true, color: "FFFFFF", valign: "middle" });
  // informazione per la Direzione
  if (direzione) {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 6.12, w: 8.8, h: 0.78, fill: { color: TINTA_B }, rectRadius: 0.08, line: { type: "none" } });
    T(s, [
      { text: "Che cosa ne ricava la Direzione  ", options: { bold: true, color: BLU } },
      { text: direzione, options: { color: NERO } },
    ], { x: 0.8, y: 6.12, w: 8.4, h: 0.78, fontSize: 14, valign: "middle" });
  }
  if (note) s.addNotes(note);
  return s;
}

// ---------------------------------------------------------------- 1 copertina
{
  const s = pres.addSlide();
  s.background = { path: "copertina_sfondo.jpeg" };
  T(s, "Tempi di attesa dell'utenza", { x: 0.45, y: 3.55, w: 2.45, h: 0.75, fontSize: 18, bold: true, color: VERDE });
  T(s, "Monitoraggio e proposta di target: il caso della Sede di Bergamo, in otto domande", { x: 0.45, y: 4.3, w: 2.45, h: 1.3, fontSize: 13, color: NERO });
  T(s, "Direzione generale\n30 novembre 2026", { x: 0.45, y: 5.65, w: 2.45, h: 0.55, fontSize: 12, bold: true, color: BLU });
  T(s, "Controllo di gestione", { x: 0.45, y: 6.2, w: 2.45, h: 0.35, fontSize: 12, color: NERO });
  s.addNotes("Presentazione del nuovo applicativo di monitoraggio dei tempi di attesa dell'utenza. Si usa una sede reale, Bergamo, come caso guidato: ogni slide è una domanda che la Direzione può fare all'applicativo, con la risposta che l'applicativo dà e l'informazione che se ne ricava.");
}

// ---------------------------------------------------------------- 2 percorso
{
  const s = pres.addSlide({ masterName: "CONTENUTO" });
  T(s, "Il percorso: otto domande", { x: 0.6, y: 1.0, w: 8.8, h: 0.6, fontSize: 28, bold: true, color: VERDE, valign: "middle" });
  T(s, "Ogni domanda corrisponde a una pagina dell'applicativo; la risposta è quella che l'applicativo dà per Bergamo (campioni consegnati dal 27/07 al 13/10/2026).",
    { x: 0.6, y: 1.65, w: 8.8, h: 0.55, fontSize: 14, color: GRIGIO });
  const righe = [
    ["Che cosa misuriamo?", "Metodo"],
    ["Quanto aspetta l'utente che porta un campione a Bergamo?", "Quadro generale"],
    ["Come giudicare una sede solo sui tempi che governa?", "Proposta di target"],
    ["Bergamo rispetta la proposta?", "Quadro generale"],
    ["È un risultato stabile o di poche settimane buone?", "Andamento"],
    ["Dove si forma l'attesa degli esami inviati ad altri laboratori?", "Fasi"],
    ["L'attesa dipende dal laboratorio a cui si invia?", "Fasi"],
    ["Che cosa deve decidere la Direzione?", ""],
  ];
  righe.forEach((r, i) => {
    const y = 2.35 + i * 0.5;
    s.addShape(pres.shapes.OVAL, { x: 0.6, y: y + 0.04, w: 0.36, h: 0.36, fill: { color: i === 7 ? BLU : VERDE }, line: { type: "none" } });
    T(s, String(i + 1), { x: 0.6, y: y + 0.04, w: 0.36, h: 0.36, fontSize: 13, bold: true, color: "FFFFFF", align: "center", valign: "middle" });
    T(s, r[0], { x: 1.15, y: y, w: 6.1, h: 0.44, fontSize: 16, bold: i === 7, color: NERO, valign: "middle" });
    if (r[1]) {
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 7.55, y: y + 0.06, w: 1.85, h: 0.32, fill: { color: GRIGIO_CH }, rectRadius: 0.06, line: { type: "none" } });
      T(s, r[1], { x: 7.55, y: y + 0.06, w: 1.85, h: 0.32, fontSize: 11, color: GRIGIO, align: "center", valign: "middle" });
    }
  });
  s.addNotes("Il percorso dura circa dieci minuti con l'applicativo aperto. A destra la pagina dell'applicativo in cui si trova la risposta: la stessa lettura si ripete per qualunque centro di costo o dipartimento cambiando il filtro.");
}

// ---------------------------------------------------------------- 3 che cosa misuriamo
{
  const s = domanda(1, "Che cosa misuriamo?",
    "I giorni lavorativi dalla consegna del campione all'Istituto al primo Rapporto di Prova.",
    "si misura l'attesa che l'utente vive, non quella che registra il sistema. Dal 27/07/2026 tutte le date del percorso sono registrate.",
    "Si parte dalla consegna e non dalla registrazione dell'accettazione, perché per l'utente l'attesa comincia quando lascia il campione. Sabati, domeniche e festività nazionali non contano. Attesa 0 = rapporto uscito il giorno stesso della consegna. IN: tutti gli esami eseguiti dalla sede che riceve il campione. OUT: almeno un esame eseguito da un'altra struttura. L'applicativo non somma mai IN e OUT in un solo numero. Periodo: consegne dal 27/07/2026, consolidate fino al 13/10/2026 (le accettazioni entrano nei dati solo a rapporto emesso).");
  const tappe = ["Consegna", "Accettazione", "Programmazione", "Inizio analisi", "Fine analisi", "Rapporto di Prova"];
  const w = 1.3, g = 0.2, x0 = 0.6;
  tappe.forEach((t, i) => {
    const x = x0 + i * (w + g);
    const estremo = i === 0 || i === 5;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 3.15, w, h: 0.62, fill: { color: estremo ? BLU : GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    T(s, t, { x, y: 3.15, w, h: 0.62, fontSize: i === 5 ? 11 : 12, bold: true, color: estremo ? "FFFFFF" : NERO, align: "center", valign: "middle" });
    if (i < 5) s.addShape(pres.shapes.LINE, { x: x + w + 0.02, y: 3.46, w: g - 0.04, h: 0, line: { color: GRIGIO, width: 1.5, endArrowType: "triangle" } });
  });
  // parentesi: tempo di attesa
  s.addShape(pres.shapes.LINE, { x: 0.6 + w / 2, y: 3.98, w: 5 * (w + g), h: 0, line: { color: VERDE, width: 2, beginArrowType: "triangle", endArrowType: "triangle" } });
  T(s, "Tempo di attesa dell'utenza, in giorni lavorativi", { x: 0.6, y: 4.05, w: 8.8, h: 0.35, fontSize: 14, bold: true, color: VERDE, align: "center" });
  // IN / OUT
  const box = (x, tit, col, txt) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 4.6, w: 4.25, h: 1.3, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    T(s, tit, { x: x + 0.2, y: 4.7, w: 3.9, h: 0.35, fontSize: 16, bold: true, color: col });
    T(s, txt, { x: x + 0.2, y: 5.07, w: 3.9, h: 0.75, fontSize: 14 });
  };
  box(0.6, "IN", BLU, "Tutti gli esami eseguiti dalla sede che ha ricevuto il campione.");
  box(5.15, "OUT", VERDE, "Almeno un esame eseguito da un'altra struttura dell'Istituto. Mai sommata alle IN.");
}

// ---------------------------------------------------------------- 4 quanto aspetta
{
  const s = domanda(2, "Quanto aspetta l'utente che porta un campione a Bergamo?",
    "Dipende: in giornata se l'esame è fatto in sede, una settimana di calendario se è inviato altrove.",
    "Bergamo non ha un tempo di attesa, ne ha due. Sei utenti su dieci vivono quello più lungo, perché il 59% delle accettazioni è OUT (Istituto 40%).",
    "Pagina Quadro generale, filtro Centro di costo = Sede Territoriale di Bergamo. IN: 866 accettazioni, mediana 0 giorni (più della metà dei rapporti esce il giorno della consegna), 90° percentile 4. OUT: 1.239 accettazioni, mediana 5, 90° percentile 12; nessuna si chiude in giornata, il 14% (178) supera i dieci giorni lavorativi. Il dato da far notare non è un tempo ma una proporzione: 58,9% di OUT contro il 39,8% dell'Istituto. Un solo numero medio per la sede nasconderebbe entrambe le cose.");
  const pannello = (x, tit, col, n, med, p90, nota) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 3.1, w: 2.75, h: 2.8, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    T(s, tit, { x: x + 0.2, y: 3.2, w: 2.4, h: 0.35, fontSize: 15, bold: true, color: col });
    T(s, `${n} accettazioni`, { x: x + 0.2, y: 3.55, w: 2.4, h: 0.3, fontSize: 12, color: GRIGIO });
    T(s, med, { x: x + 0.2, y: 3.9, w: 1.15, h: 0.85, fontSize: 48, bold: true, color: col, valign: "middle" });
    T(s, "giorni\nmediana", { x: x + 0.95, y: 3.98, w: 1.3, h: 0.7, fontSize: 12, color: NERO, valign: "middle" });
    T(s, `9 su 10 entro ${p90} giorni`, { x: x + 0.2, y: 4.8, w: 2.4, h: 0.32, fontSize: 13, bold: true });
    T(s, nota, { x: x + 0.2, y: 5.15, w: 2.4, h: 0.7, fontSize: 12, color: NERO });
  };
  pannello(0.6, "IN: esame fatto in sede", BLU, "866", "0", 4, "Il 53% dei rapporti esce il giorno stesso della consegna.");
  pannello(3.5, "OUT: esame inviato", VERDE, "1.239", "5", 12, "Nessuna in giornata; il 14% supera i 10 giorni lavorativi.");
  s.addChart(pres.charts.BAR, [{ name: "Quota OUT", labels: ["Bergamo", "Istituto"], values: [58.9, 39.8] }], {
    x: 6.45, y: 3.1, w: 2.95, h: 2.8, barDir: "col", chartColors: [VERDE, GRIGIO],
    showTitle: true, title: "Quota di accettazioni OUT (%)", titleFontFace: F, titleFontSize: 12, titleColor: NERO,
    showValue: true, dataLabelPosition: "outEnd", dataLabelFormatCode: "0.0", dataLabelFontFace: F, dataLabelFontSize: 13, dataLabelColor: NERO, dataLabelFontBold: true,
    valAxisHidden: true, valAxisMinVal: 0, valAxisMaxVal: 75, valGridLine: { style: "none" }, catGridLine: { style: "none" },
    catAxisLabelFontFace: F, catAxisLabelFontSize: 12, catAxisLabelColor: NERO, showLegend: false, barGapWidthPct: 60,
  });
}

// ---------------------------------------------------------------- 5 la regola
{
  const s = domanda(3, "Come giudicare una sede solo sui tempi che governa?",
    "Ognuno risponde del tratto che governa, con soglie prese dai tempi reali dell'Istituto.",
    "è una proposta tecnica, non decisa: soglie e livelli si possono cambiare. Dice se una sede fa come i colleghi, non se i tempi siano adeguati in assoluto.",
    "Soglia di ogni tratto = tempo entro cui l'Istituto, nel 2026, compie quel tratto nel 90% dei casi, a giorni interi, senza margini (per i tratti che usano invio e presa in carico, sulle consegne dal 27/07/2026). IN: chi accetta esegue tutto e risponde dell'attesa intera; la soglia dipende dagli esami richiesti (si prende il valore più alto fra gli esami dell'accettazione). OUT: chi accetta governa la partenza del campione (consegna → invio, 5 giorni) e la chiusura (rientro del risultato → Rapporto di Prova, 2 giorni). Trasferimento, sosta e analisi presso chi esegue non dipendono da chi accetta: l'attesa OUT intera è mostrata come esito di rete, senza livello. Chi esegue per altri risponde del tratto presa in carico → fine analisi, con una soglia per esame. Per costruzione l'Istituto sta intorno al 90%.");
  // catena OUT con i responsabili
  const tr = [
    { t: "Consegna → invio", chi: "Sede che accetta", s: "entro 5 giorni", c: VERDE, w: 2.3 },
    { t: "Trasferimento, sosta, analisi", chi: "Rete e laboratorio che esegue", s: "soglia propria di chi esegue", c: GRIGIO, w: 4.1 },
    { t: "Rientro → Rapporto", chi: "Sede che accetta", s: "entro 2 giorni", c: VERDE, w: 2.3 },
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
  T(s, [{ text: "Attesa intera · sede che accetta · ", options: { bold: true } }, { text: "soglia secondo gli esami richiesti" }],
    { x: 0.72, y: 4.8, w: 8.0, h: 0.5, fontSize: 13, color: "FFFFFF", valign: "middle" });
  // livelli
  const liv = [["Oltre l'obiettivo", "≥ 95%", VERDE], ["Obiettivo raggiunto", "90–95%", VERDE_CH], ["Vicino all'obiettivo", "85–90%", "C9A227"], ["Sotto l'obiettivo", "< 85%", "A94442"]];
  liv.forEach((l, i) => {
    const xx = 0.6 + i * 2.2333;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: xx, y: 5.42, w: 2.1, h: 0.6, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    s.addShape(pres.shapes.OVAL, { x: xx + 0.13, y: 5.62, w: 0.2, h: 0.2, fill: { color: l[2] }, line: { type: "none" } });
    T(s, [{ text: l[0], options: { bold: true, breakLine: true } }, { text: l[1], options: { color: GRIGIO } }], { x: xx + 0.42, y: 5.42, w: 1.65, h: 0.6, fontSize: 12, valign: "middle" });
  });
}

// ---------------------------------------------------------------- 6 Bergamo rispetta
{
  const s = domanda(4, "Bergamo rispetta la proposta di target?",
    "Sì: oltre l'obiettivo sulle IN e sulla chiusura delle OUT, obiettivo raggiunto sull'invio dei campioni.",
    "sui tratti che governa Bergamo è allo standard dell'Istituto o sopra. L'attesa OUT intera (88,8%) è nella media della rete: non è un risultato della sede.",
    "Si leggono i quarti riquadri, con il bordo tratteggiato. IN 95,5% entro la soglia dell'accettazione (Istituto 90,9%): restano fuori 39 accettazioni, soprattutto Listeria e Salmonella. Invio entro 5 giorni 94,5% (Istituto 92,2%): obiettivo raggiunto, appena sotto il 95%; 68 campioni partiti fra il sesto e il nono giorno. Rapporto entro 2 giorni dal rientro del risultato 98,1% (Istituto 93,6%). Attesa OUT intera 88,8% contro 88,7% dell'Istituto, mostrata senza livello. Fra le sedi lombarde Bergamo è l'unica oltre l'obiettivo sulle IN; nell'Istituto solo Reggio Emilia è oltre l'obiettivo su tutti e tre i tratti.");
  const H = (t, al) => ({ text: t, options: { bold: true, color: "FFFFFF", fill: { color: VERDE }, align: al || "left" } });
  const liv = (t, c) => ({ text: t, options: { bold: true, color: c } });
  const C = (t, o) => ({ text: t, options: Object.assign({ align: "right" }, o || {}) });
  const g = t => ({ text: t, options: { color: GRIGIO } });
  const rows = [
    [H("Tratto governato"), H("Soglia"), H("Bergamo", "right"), H("Istituto", "right"), H("Livello")],
    ["IN: attesa intera", "secondo gli esami", C("95,5%", { bold: true }), C("90,9%"), liv("Oltre l'obiettivo", VERDE)],
    ["OUT: consegna → invio", "5 giorni", C("94,5%", { bold: true }), C("92,2%"), liv("Obiettivo raggiunto", VERDE_CH)],
    ["OUT: rientro risultato → Rapporto", "2 giorni", C("98,1%", { bold: true }), C("93,6%"), liv("Oltre l'obiettivo", VERDE)],
    [g("OUT: attesa intera (esito di rete)"), g("secondo gli esami"), C("88,8%", { color: GRIGIO }), C("88,7%", { color: GRIGIO }), { text: "non attribuito", options: { color: GRIGIO, italic: true } }],
  ];
  s.addTable(rows, { x: 0.6, y: 3.1, w: 8.8, colW: [3.05, 1.65, 1.0, 1.0, 2.1], rowH: 0.48, fontFace: F, fontSize: 14, color: NERO, valign: "middle",
    border: { type: "solid", pt: 0.75, color: "D9D9D9" }, fill: { color: "FFFFFF" } });
  T(s, "Quota di accettazioni consolidate entro la soglia, 27/07–13/10/2026. Nell'applicativo: Quadro generale, quarto riquadro di ogni riga.",
    { x: 0.6, y: 5.6, w: 8.8, h: 0.3, fontSize: 11, color: GRIGIO, italic: true });
}

// ---------------------------------------------------------------- 7 stabilità
{
  const s = domanda(5, "È un risultato stabile o di poche settimane buone?",
    "Stabile: in nessuna settimana Bergamo esce dai limiti di controllo, su nessuno dei tre tratti.",
    "il livello non dipende da poche settimane fortunate. La carta segnala da sola le settimane anomale: un punto fuori dalla fascia è da approfondire, non è un giudizio.",
    "Pagina Andamento, misura 'Quota entro la soglia proposta: carta di controllo'. Ogni punto è la quota della settimana; la linea tratteggiata è la quota della sede nel periodo; la fascia è l'oscillazione attesa per effetto del caso (più larga con pochi casi). Le linee punteggiate grigie sono obiettivo 90% e oltre l'obiettivo 95%; l'ultima settimana, grigia, non è consolidata. IN fra 91,5% e 98,8%; invio dall'87,7% della prima settimana poi fra 92% e 98%. Per selezioni grandi (dipartimento, Istituto) i limiti sono allargati con la correzione di Laney, per non segnalare oscillazioni normali dovute alla diversa composizione di laboratori ed esami.");
  const h = 2.95, w = h * 2288 / 1225;
  s.addImage({ path: "carta.png", x: 0.6, y: 3.05, w, h });
  const xt = 0.6 + w + 0.25, wt = 9.4 - xt;
  T(s, [
    { text: "IN", options: { bold: true, color: BLU, breakLine: true } },
    { text: "fra 91,5% e 98,8%", options: { breakLine: true } },
    { text: " ", options: { fontSize: 6, breakLine: true } },
    { text: "Invio", options: { bold: true, color: VERDE, breakLine: true } },
    { text: "87,7% nella prima settimana, poi fra 92% e 98%", options: { breakLine: true } },
    { text: " ", options: { fontSize: 6, breakLine: true } },
    { text: "Rientro → Rapporto", options: { bold: true, color: VERDE, breakLine: true } },
    { text: "quasi sempre sopra il 95%" },
  ], { x: xt, y: 3.15, w: wt, h: 2.8, fontSize: 14 });
}

// ---------------------------------------------------------------- 8 dove si forma
{
  const s = domanda(6, "Dove si forma l'attesa degli esami inviati?",
    "Prima che l'analisi cominci. Su 6,3 giorni di attesa OUT, Bergamo ne governa 1,8.",
    "negli esami inviati non è l'analisi a essere lenta. Il tempo in più si forma dopo la partenza del campione: trasporto e presa in carico.",
    "Pagina Fasi, riquadro 'Accettazioni OUT: percorso del campione' (1.085 accettazioni con tutti i tratti calcolabili). Medie in giorni lavorativi, perché le medie si sommano. Bergamo: consegna → accettazione 0,08, accettazione → programmazione 0,19, programmazione → invio 1,49 (il campione registrato aspetta di partire): 1,8 giorni, il 28%. Trasferimento (invio → presa in carico) 1,44, il 23%. Laboratorio che esegue: sosta prima dell'analisi 1,29 e analisi 0,91, il 35%. Chiusura (fine analisi → rapporto) 0,87, il 14%. Per confronto le IN: 1,3 giorni, più della metà analisi. Premessa verificata: nel 99,5% delle OUT di Bergamo chiude l'accettazione proprio l'esame inviato.");
  const seg = [
    { v: 1.76, t: "Bergamo\nfino all'invio", c: VERDE },
    { v: 1.44, t: "Trasferimento", c: GRIGIO },
    { v: 2.20, t: "Laboratorio che esegue\nsosta + analisi", c: BLU },
    { v: 0.87, t: "Chiusura", c: VERDE_CH },
  ];
  const scala = 7.6 / 6.27, x0 = 1.8;
  T(s, "OUT", { x: 0.6, y: 3.5, w: 1.1, h: 0.35, fontSize: 15, bold: true, color: VERDE });
  T(s, "6,3 giorni", { x: 0.6, y: 3.85, w: 1.2, h: 0.35, fontSize: 12, color: GRIGIO });
  let x = x0;
  seg.forEach(o => {
    const w = o.v * scala;
    s.addShape(pres.shapes.RECTANGLE, { x, y: 3.45, w: w - 0.03, h: 0.75, fill: { color: o.c }, line: { type: "none" } });
    T(s, o.v.toFixed(1).replace(".", ","), { x, y: 3.45, w: w - 0.03, h: 0.75, fontSize: 20, bold: true, color: "FFFFFF", align: "center", valign: "middle" });
    T(s, o.t, { x, y: 4.25, w: w - 0.03, h: 0.55, fontSize: 11, color: NERO, align: "center" });
    x += w;
  });
  T(s, "IN", { x: 0.6, y: 5.0, w: 1.1, h: 0.3, fontSize: 15, bold: true, color: BLU });
  T(s, "1,4 giorni", { x: 0.6, y: 5.32, w: 1.2, h: 0.3, fontSize: 12, color: GRIGIO });
  const segIn = [
    { v: 0.6, t: "0,6", c: VERDE },
    { v: 0.8, t: "0,8", c: BLU },
  ];
  let xi = x0;
  segIn.forEach(o => {
    const w = o.v * scala;
    s.addShape(pres.shapes.RECTANGLE, { x: xi, y: 5.05, w: w - 0.03, h: 0.55, fill: { color: o.c }, line: { type: "none" } });
    T(s, o.t, { x: xi, y: 5.05, w: w - 0.03, h: 0.55, fontSize: 14, bold: true, color: "FFFFFF", align: "center", valign: "middle" });
    xi += w;
  });
  T(s, [
    { text: "0,6 ", options: { bold: true, color: VERDE } }, { text: "prima dell'analisi (registrazione e programmazione)", options: { breakLine: true } },
    { text: "0,8 ", options: { bold: true, color: BLU } }, { text: "analisi; dopo l'analisi quasi zero" },
  ], { x: xi + 0.15, y: 4.98, w: 9.4 - xi - 0.15, h: 0.7, fontSize: 12, color: NERO, valign: "middle" });
  T(s, "Giorni lavorativi medi lungo l'esame che chiude l'accettazione", { x: 0.6, y: 5.72, w: 8.8, h: 0.3, fontSize: 11, italic: true, color: GRIGIO });
}

// ---------------------------------------------------------------- 9 destinazione
{
  const s = domanda(7, "L'attesa dipende dal laboratorio a cui si invia?",
    "Sì, molto: da 2,8 giorni verso Binago a 11,2 verso Reggio Emilia, di cui 8,1 fra invio e presa in carico.",
    "l'attesa OUT dipende dalla destinazione più che dalla sede. Bergamo–Reggio Emilia va chiarito: trasporto, spedizione a cadenza fissa o presa in carico registrata tardi?",
    "Pagina Fasi, percorso OUT, 'Dettaglio per centro di costo che esegue'. Virologia: destinazione principale (398), 7,3 giorni distribuiti fra prima dell'invio, trasferimento e sosta presso il reparto; l'analisi dura mezza giornata. Binago: 2,8 giorni, trasferimento nullo, analisi in giornata. Reggio Emilia: 59 accettazioni, 11,2 giorni di cui 8,1 fra invio e presa in carico; sosta e analisi rapide (esame tipico: Anaplasma phagocytophilum). Attenzione: la presa in carico la registra chi riceve, quindi un ritardo di registrazione appare come trasferimento: il dato va verificato con le due sedi prima di citarlo come tempo di trasporto.");
  const lab = ["Reggio Emilia (59)", "Virologia (398)", "Controllo Alimenti (94)", "Brescia (253)", "Binago (158)"];
  const d = { // ordine come lab
    "Bergamo fino all'invio": [1.2, 2.2, 1.3, 1.2, 1.7],
    "Trasferimento": [8.1, 1.7, 0.1, 1.0, 0.0],
    "Sosta prima dell'analisi": [0.0, 2.1, 0.9, 0.8, 0.2],
    "Analisi": [1.1, 0.5, 2.0, 1.1, 0.0],
    "Chiusura": [0.8, 0.8, 1.4, 0.5, 0.9],
  };
  const serie = Object.keys(d).map(k => ({ name: k, labels: lab.slice().reverse(), values: d[k].slice().reverse() }));
  s.addChart(pres.charts.BAR, serie, {
    x: 0.6, y: 2.98, w: 6.4, h: 3.05, barDir: "bar", barGrouping: "stacked",
    chartColors: [VERDE, GRIGIO, BLU, "8FA3C9", VERDE_CH],
    showLegend: true, legendPos: "b", legendFontFace: F, legendFontSize: 10, legendColor: NERO,
    catAxisLabelFontFace: F, catAxisLabelFontSize: 11, catAxisLabelColor: NERO,
    valAxisLabelFontFace: F, valAxisLabelFontSize: 10, valAxisLabelColor: GRIGIO, valAxisMaxVal: 12, valAxisMajorUnit: 2,
    valGridLine: { color: "E0E0E0", size: 0.5 }, catGridLine: { style: "none" }, barGapWidthPct: 45,
    showValue: false,
  });
  const tot = [["Reggio Emilia", "11,2"], ["Virologia", "7,3"], ["Controllo Alimenti", "5,6"], ["Brescia", "4,7"], ["Binago", "2,8"]];
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 7.2, y: 3.05, w: 2.2, h: 2.9, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
  T(s, "Attesa media OUT (giorni)", { x: 7.35, y: 3.12, w: 1.95, h: 0.5, fontSize: 12, bold: true });
  tot.forEach((r, i) => {
    T(s, r[0], { x: 7.35, y: 3.65 + i * 0.44, w: 1.35, h: 0.4, fontSize: 12, valign: "middle", bold: i === 0 });
    T(s, r[1], { x: 8.65, y: 3.65 + i * 0.44, w: 0.6, h: 0.4, fontSize: 16, bold: true, color: i === 0 ? VERDE : NERO, align: "right", valign: "middle" });
  });
}

// ---------------------------------------------------------------- 7a laboratorio che non accetta
{
  const s = domanda("7A", "E un laboratorio che non accetta campioni?",
    "Si giudica sul suo tratto: dalla presa in carico alla fine dell'analisi. La Virologia lo chiude in soglia nel 92,8% degli esami.",
    "ogni laboratorio ha un indicatore suo, anche se non accetta. Misura il tratto che governa, non l'attesa intera dell'utente.",
    "App: ruolo 'Esegue esami per altre strutture', centro di costo Laboratori Reparto Virologia (4130), consegne dal 27/07/2026, esami consolidati. 9.126 esami ricevuti da 17 strutture; 8.737 consolidati con soglia; 2,4% senza soglia (esame con meno di 30 casi). Soglia per esame: tempo entro cui l'Istituto chiude il tratto presa in carico → fine analisi nel 90% dei casi. Tratti (8.818 esami con tutte le date): trasferimento 1,5 giorni medi (mediana 1, p90 3), sosta prima dell'analisi 1,8 (1 / 4), analisi 0,5 (0 / 1). Il trasferimento non è attribuito: riferimento di Istituto 2 giorni, solo informativo. Invianti principali: Brescia 30%, Bergamo 13%, Sondrio 11%, Lodi 9%, Milano 8%. Esami più frequenti: Influenza A, HEV anticorpi, Pestivirus anticorpi, Aujeszky gE, West Nile.");
  // tre numeri a sinistra
  const num = (y, v, t, col) => {
    T(s, v, { x: 0.6, y, w: 2.6, h: 0.55, fontSize: 30, bold: true, color: col });
    T(s, t, { x: 0.6, y: y + 0.55, w: 2.6, h: 0.45, fontSize: 11, color: GRIGIO });
  };
  num(3.05, "9.126", "esami eseguiti per 17 strutture (Brescia, Bergamo, Sondrio...)", BLU);
  num(4.05, "2 · 4", "giorni lavorativi: mediana e 90° percentile, presa in carico → fine analisi", BLU);
  num(5.05, "92,8%", "entro la soglia dell'esame: obiettivo raggiunto", VERDE);
  // barra dei tratti a destra
  const x0 = 3.6, sc = 5.8 / 3.8;
  T(s, "Percorso medio di un esame ricevuto (giorni lavorativi)", { x: x0, y: 3.1, w: 5.8, h: 0.3, fontSize: 12, bold: true, color: NERO });
  const seg = [
    { v: 1.5, t: "Trasferimento\nnon attribuito", c: GRIGIO },
    { v: 1.8, t: "Sosta prima\ndell'analisi", c: BLU },
    { v: 0.5, t: "Analisi", c: VERDE },
  ];
  let x = x0;
  seg.forEach(o => {
    const w = o.v * sc;
    s.addShape(pres.shapes.RECTANGLE, { x, y: 3.5, w: w - 0.03, h: 0.7, fill: { color: o.c }, line: { type: "none" } });
    T(s, o.v.toFixed(1).replace(".", ","), { x, y: 3.5, w: w - 0.03, h: 0.7, fontSize: 18, bold: true, color: "FFFFFF", align: "center", valign: "middle" });
    T(s, o.t, { x, y: 4.25, w: w - 0.03, h: 0.5, fontSize: 11, color: NERO, align: "center" });
    x += w;
  });
  const xg = x0 + 1.5 * sc;
  s.addShape(pres.shapes.LINE, { x: xg, y: 4.85, w: 2.3 * sc - 0.03, h: 0, line: { color: VERDE, width: 2, beginArrowType: "triangle", endArrowType: "triangle" } });
  T(s, "tratto governato dal laboratorio: è quello giudicato", { x: xg, y: 4.92, w: 2.3 * sc, h: 0.3, fontSize: 11, bold: true, color: VERDE, align: "center" });
  T(s, "La soglia è per esame: il tempo entro cui l'Istituto chiude quel tratto nel 90% dei casi. Il tempo fra la fine dell'analisi e il Rapporto di Prova non è attribuibile: la data di validazione di chi esegue non è registrata.",
    { x: x0, y: 5.35, w: 5.8, h: 0.65, fontSize: 11, italic: true, color: GRIGIO });
}

// ---------------------------------------------------------------- 7b sportelli di reparto
{
  const s = domanda("7B", "Chi risponde delle accettazioni degli sportelli di reparto?",
    "Lo sportello, per intero. Le sue accettazioni non si dividono fra i laboratori, ma si vede chi le chiude.",
    "per ora il livello è dello sportello. Per attribuirlo ai laboratori va registrato il passaggio del campione dallo sportello al laboratorio.",
    "Gli sportelli di reparto sono i codici 'costi comuni' (41CC…47CC, 550C): dal 2026 registrano le accettazioni dei reparti di sede. Non eseguono esami. Nell'app, scegliendo un laboratorio con ruolo 'Accetta', si vedono le accettazioni dello sportello del suo reparto, intere. Esempio Virologia (sportello 41CC), consegne dal 27/07/2026: 1.291 accettazioni (1.273 IN, 18 OUT). IN: mediana 2, p90 4, 89,9% entro soglia, vicino all'obiettivo. Chiude l'accettazione il laboratorio 4130 in 1.277 casi (98,9%), mediana 2, p90 4; altre strutture in 14 casi. Perché non si attribuisce: sugli esami interni al reparto la data di invio non è mai registrata e la presa in carico solo in parte (0–9% chimica, 50–60% Virologia/Biochimica), quindi il passaggio si legge solo dalla programmazione. Scelta dell'utente: attribuzione scartata perché i tempi sarebbero imprecisi. Riquadro nell'app: pagina Fasi, 'Accettazioni degli sportelli di reparto: chi esegue gli esami'.");
  // catena
  const box = (x, w, tit, sub, col) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 3.15, w, h: 1.15, fill: { color: col }, rectRadius: 0.08, line: { type: "none" } });
    T(s, tit, { x: x + 0.1, y: 3.22, w: w - 0.2, h: 0.4, fontSize: 14, bold: true, color: "FFFFFF", align: "center" });
    T(s, sub, { x: x + 0.1, y: 3.62, w: w - 0.2, h: 0.62, fontSize: 11, color: "FFFFFF", align: "center" });
  };
  box(0.6, 1.7, "Utente", "consegna il campione", GRIGIO);
  box(2.75, 2.6, "Sportello di reparto", "Virologia (41CC): registra 1.291 accettazioni, non esegue esami", VERDE);
  box(5.8, 3.6, "Laboratorio Virologia (4130)", "esegue e chiude 1.277 accettazioni (98,9%); 14 le chiudono altre strutture", BLU);
  [[2.3, 2.75], [5.35, 5.8]].forEach(([a, b]) => s.addShape(pres.shapes.LINE, { x: a + 0.03, y: 3.72, w: b - a - 0.06, h: 0, line: { color: GRIGIO, width: 2, endArrowType: "triangle" } }));
  T(s, "passaggio non registrato", { x: 4.6, y: 4.35, w: 2.0, h: 0.3, fontSize: 11, italic: true, color: "A94442", align: "center" });
  // due colonne
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 4.8, w: 4.3, h: 1.15, fill: { color: TINTA_V }, rectRadius: 0.08, line: { type: "none" } });
  T(s, [
    { text: "Che cosa si vede", options: { bold: true, color: VERDE, breakLine: true } },
    { text: "IN dello sportello: mediana 2, p90 4 giorni; 89,9% entro soglia, vicino all'obiettivo. Nell'app la Virologia, ruolo \"Accetta\", mostra queste accettazioni." },
  ], { x: 0.75, y: 4.85, w: 4.0, h: 1.05, fontSize: 12, valign: "middle" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 5.1, y: 4.8, w: 4.3, h: 1.15, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
  T(s, [
    { text: "Perché non si divide fra i laboratori", options: { bold: true, color: "A94442", breakLine: true } },
    { text: "Dentro il reparto la data di invio non c'è mai e la presa in carico solo in parte: il tempo del laboratorio sarebbe impreciso." },
  ], { x: 5.25, y: 4.85, w: 4.0, h: 1.05, fontSize: 12, valign: "middle" });
}

// ---------------------------------------------------------------- 10 decisioni
{
  const s = domanda(8, "Che cosa deve decidere la Direzione?",
    "Tre scelte per rendere la proposta un sistema di valutazione, e una verifica da avviare.",
    null,
    "Le prime tre sono decisioni della Direzione: senza di esse l'applicativo resta uno strumento di monitoraggio con una proposta tecnica. La quarta è una verifica operativa. Limiti da ricordare: soglie stimate sugli stessi dati che giudicano (per un esame fatto da un solo laboratorio la soglia è di fatto la sua); periodo breve, undici settimane con agosto, livelli indicativi; le date le registra chi lavora; esclusi SIGLA, latte di routine e prestazioni senza campione.");
  const card = (x, y, n, tit, txt, col) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: 4.3, h: 1.45, fill: { color: GRIGIO_CH }, rectRadius: 0.08, line: { type: "none" } });
    s.addShape(pres.shapes.OVAL, { x: x + 0.18, y: y + 0.18, w: 0.42, h: 0.42, fill: { color: col }, line: { type: "none" } });
    T(s, n, { x: x + 0.18, y: y + 0.18, w: 0.42, h: 0.42, fontSize: 15, bold: true, color: "FFFFFF", align: "center", valign: "middle" });
    T(s, tit, { x: x + 0.75, y: y + 0.15, w: 3.4, h: 0.5, fontSize: 15, bold: true, color: col, valign: "middle" });
    T(s, txt, { x: x + 0.75, y: y + 0.65, w: 3.4, h: 0.75, fontSize: 13 });
  };
  card(0.6, 3.1, "1", "La regola", "Adottare il principio \"ognuno risponde del tratto che governa\"?", VERDE);
  card(5.1, 3.1, "2", "I livelli", "Confermare l'obiettivo al 90% (la norma dell'Istituto) e il livello sfidante al 95%?", VERDE);
  card(0.6, 4.7, "3", "L'attesa OUT intera", "Resta un indicatore di rete o va assegnata a un responsabile, ad esempio a chi coordina i trasporti?", VERDE);
  card(5.1, 4.7, "4", "Una verifica", "Bergamo–Reggio Emilia: otto giorni fra invio e presa in carico. Trasporto o registrazione tardiva?", BLU);
  T(s, "Proposta tecnica del Controllo di gestione sui dati 2026, non decisa dalla Direzione. Periodo breve (11 settimane): livelli indicativi.",
    { x: 0.6, y: 6.3, w: 8.8, h: 0.5, fontSize: 12, italic: true, color: GRIGIO });
}

// ---------------------------------------------------------------- 11 chiusura
{
  const s = pres.addSlide();
  s.background = { path: "chiusura_sfondo.jpeg" };
}

pres.writeFile({ fileName: OUT }).then(f => console.log("scritto", f));
