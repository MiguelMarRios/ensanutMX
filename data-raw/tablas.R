# Lista de tablas por año, a partir de las páginas de descarga del INSP
source("../R/ensanutMX-package.R", encoding = "UTF-8", local = TRUE); source("../R/descargar.R", encoding = "UTF-8", local = TRUE)
tablas_ensanut <- do.call(rbind, lapply(2020:2025, function(a) {
  b <- botones(paste(readLines(sprintf("trabajo/ens/d%d.html", a), encoding = "UTF-8", warn = FALSE), collapse = "\n"))
  if (anyDuplicated(b$tabla)) print(b[b$tabla %in% b$tabla[duplicated(b$tabla)], c("tabla", "ruta")])
  p <- strsplit(dirname(b$ruta), "/"); limpia <- function(x) trimws(gsub("^[0-9]+- *", "", x))
  data.frame(anio = a, tabla = b$tabla, componente = ifelse(grepl("SALUD", b$ruta), "Salud", "Nutrici\u00f3n"),
             descripcion = vapply(p, function(x) paste(unique(limpia(x[-1])), collapse = ": "), ""))
}))
tablas_ensanut <- tablas_ensanut[!duplicated(tablas_ensanut[1:2]), ]
print(table(tablas_ensanut$tabla, tablas_ensanut$anio)); save(tablas_ensanut, file = "../R/sysdata.rda", compress = "xz", version = 3)

# Nombres claros de todas las columnas. Se arman con nombres_preguntas.py a partir del texto de cada pregunta.
lee <- function(f) utils::read.delim(f, quote = "", colClasses = "character", encoding = "UTF-8")
n <- lee("trabajo/tmp/inv/nombres.tsv"); p <- lee("trabajo/tmp/inv/preg2.tsv")
i <- match(paste(n$tabla, n$anio, n$clave), paste(p$tabla, p$anio, p$variable)); stopifnot(!anyNA(i))
nombres_ensanut <- data.frame(tabla = factor(n$tabla), anio = as.integer(n$anio), clave = factor(n$clave), nombre = factor(n$nombre), pregunta = factor(enc2utf8(p$original[i])))
save(tablas_ensanut, nombres_ensanut, file = "../R/sysdata.rda", compress = "xz", version = 3)
print(file.size("../R/sysdata.rda")); print(dim(nombres_ensanut))
