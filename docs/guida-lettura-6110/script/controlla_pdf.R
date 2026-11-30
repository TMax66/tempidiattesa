f <- "docs/guida-lettura-6110/guida-lettura-6110.pdf"
# cartella delle immagini di controllo: primo argomento, altrimenti una cartella temporanea
arg <- commandArgs(trailingOnly = TRUE)
out <- if (length(arg) >= 1) arg[1] else file.path(tempdir(), "pdf")
dir.create(out, showWarnings = FALSE)
t <- pdftools::pdf_text(f)
cat("pagine", length(t), "\n")
for (i in seq_along(t)) {
  righe <- trimws(strsplit(t[i], "\n")[[1]]); righe <- righe[nzchar(righe)]
  cat(i, ":", nchar(t[i]), "car. | inizio:", substr(righe[1], 1, 60), "| piede:", gsub(" +", " ", righe[length(righe)]), "\n")
}
invisible(pdftools::pdf_convert(f, dpi = 55, filenames = file.path(out, sprintf("p%02d.png", seq_along(t))), verbose = FALSE))
# mosaico per un controllo rapido
library(png)
imgs <- lapply(list.files(out, pattern = "^p[0-9]+\\.png$", full.names = TRUE), readPNG)
h <- dim(imgs[[1]])[1]; w <- dim(imgs[[1]])[2]
for (g in list(1:8, 9:16)) {
  g <- g[g <= length(imgs)]
  png(file.path(out, sprintf("mosaico_%02d.png", g[1])), width = w * 4, height = h * 2)
  par(mfrow = c(2, 4), mar = c(0, 0, 0, 0))
  for (i in g) { plot.new(); rasterImage(imgs[[i]][, , 1:3], 0, 0, 1, 1); box(col = "grey") }
  dev.off()
}
