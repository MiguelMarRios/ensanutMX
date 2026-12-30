#' @keywords internal
"_PACKAGE"

avisar <- function(mensajes, ...) if (isTRUE(mensajes)) cli::cli_inform(c(...), .envir = parent.frame())
necesita <- function(p) if (!requireNamespace(p, quietly = TRUE)) cli::cli_abort("Para esto instala el paquete {.pkg {p}}.")
num <- function(x) formatC(x, format = "d", big.mark = ",")
y_lista <- function(x) {
  x <- unique(as.character(x))
  if (length(x) < 2) return(if (length(x)) x else "")
  paste(paste(x[-length(x)], collapse = ", "), "y", x[length(x)])
}
# Sin iconv(): quitar acentos con TRANSLIT da resultados distintos en Mac, Windows y Linux
plano <- function(x) {
  x <- gsub("[\u0300-\u036f]", "", enc2utf8(as.character(x)))
  tolower(chartr("\u00e1\u00e9\u00ed\u00f3\u00fa\u00fc\u00f1\u00c1\u00c9\u00cd\u00d3\u00da\u00dc\u00d1", "aeiouunAEIOUUN", x))
}
anios_ensanut <- 2020:2025
revisar_anio <- function(anio) {
  if (!is.numeric(anio) || !length(anio) || anyNA(anio)) cli::cli_abort("{.arg anio} debe ser un a\u00f1o, como 2022.")
  mal <- setdiff(anio, anios_ensanut)
  if (length(mal)) { txt <- y_lista(mal); cli::cli_abort("La ENSANUT Continua disponible va de 2020 a 2025; no hay {txt}.") }
}
