# Guida all'app Tempi di attesa dell'utenza (voce «Guida»)

Decisione dell'utente del 04/12/2026: una guida unica per **tutti gli utenti** dell'app,
come quelle di COGE (`BUDGET/app/guida/`) e PRISMA. Contiene sia i principi, i concetti e
le logiche (capitoli 2–4) sia l'uso dell'app pagina per pagina, con le schermate e la
spiegazione (capitoli 5–12), più i limiti (capitolo 13). Sostituisce nell'app la guida per
l'incontro con i Direttori di Dipartimento, che resta un documento a parte in
`docs/incontro-dd/`.

Nell'app: menu **Guida** nella barra scura, dopo "Metodo", con "Leggi nel browser" (HTML,
nuova scheda) e "Scarica il PDF". Gli indirizzi portano `?v=<data del file>` perché il
browser non mostri la copia vecchia dalla cache.

## File

| Percorso | Cosa |
|---|---|
| `guida_taut.md` | sorgente della guida (markdown, stile CdG) |
| `01_schermate.py`, `cdp.py` | catturano le schermate dall'app in locale (Chrome senza interfaccia; `cdp.py` viene da `BUDGET/app/guida/`) |
| `img/` | schermate usate dalla guida |
| `../monitoraggio/www/guida_taut.html`, `guida_taut.pdf` | guida resa, servita dall'app |

## Rigenerare

Dalla radice del repository (`tempidiattesa`):

```bash
# 1. schermate: prima avviare l'app (configurazione "taut-monitoraggio", porta 4571)
python tautapp/guida/01_schermate.py http://127.0.0.1:4571
#    (--ritagli rifà solo i ritagli delle schede, non le schermate intere)
# 2. guida in HTML e PDF (skill stile-pdf-cdg), direttamente in www/ dell'app
"/c/Program Files/R/R-4.5.3/bin/Rscript.exe" "C:/Users/vito.tranquillo/.claude/skills/stile-pdf-cdg/scripts/rendi_pdf.R" tautapp/guida/guida_taut.md --out=tautapp/monitoraggio/www
# 3. pacchetto dell'app (copia tutta www/)
"/c/Program Files/R/R-4.5.3/bin/Rscript.exe" tautapp/deploy/crea_pacchetto_app.R
```

Note sullo script delle schermate:

- l'app sul PC è lenta: lo script aspetta che non ci siano uscite visibili "in calcolo" e
  che grafici e tabelle visibili siano disegnati, per tre controlli di fila (le uscite
  delle pagine nascoste restano "in calcolo" e non contano);
- il contenuto della pagina scorre dentro un riquadro e non nella finestra: per i ritagli
  la finestra si allunga quanto quel riquadro; prima di ogni schermata intera tutti i
  riquadri tornano in cima;
- gli esempi usano la Sede Territoriale di Bergamo (6110) e, per gli sportelli, la
  Virologia (4130).

**Quando rifarla**: a ogni modifica dell'app che cambia ciò che l'utente vede (schermate e
testo), e quando cambiano regole di misura o proposta di target (testo). `dati_al` nel
front matter è la data dei dati delle schermate.
