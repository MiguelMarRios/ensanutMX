#' Buscar en todas las preguntas de la ENSANUT
#'
#' Dice en qué tabla y en qué años se preguntó algo, sin descargar nada. Sirve
#' para planear un análisis antes de bajar las bases.
#'
#' @param palabras Palabras a buscar en la pregunta o en su nombre, con o sin
#'   acentos. Deben aparecer todas.
#' @param tabla,anio Opcional: limita la búsqueda.
#' @param mensajes Si es `TRUE`, dice cuántas encontró.
#' @return Un data frame con `tabla`, `nombre`, `anios` y `pregunta` (la
#'   redacción más reciente).
#' @examples
#' buscar_ensanut("almacena tinaco")
#' buscar_ensanut("diabetes", tabla = "adultos")
#' @export
buscar_ensanut <- function(palabras, tabla = NULL, anio = NULL, mensajes = TRUE) {
  w <- strsplit(trimws(plano(paste(palabras, collapse = " "))), " +")[[1]]
  if (!length(w) || !any(nzchar(w))) cli::cli_abort("Escribe al menos una palabra.")
  n <- nombres_ensanut
  if (!is.null(anio)) { revisar_anio(anio); n <- n[n$anio %in% anio, ] }
  if (!is.null(tabla)) {
    mal <- setdiff(tabla, levels(n$tabla)); if (length(mal)) { txt <- y_lista(mal); cli::cli_abort("No hay una tabla llamada {txt}. M\u00edralas en {.fn ensanut_disponible}.") }
    n <- n[n$tabla %in% tabla, ]
  }
  if (!nrow(n)) return(data.frame(tabla = character(), nombre = character(), anios = character(), pregunta = character()))
  t <- paste(gsub("_", " ", levels(n$nombre))[n$nombre], pregunta_plana(levels(n$pregunta))[n$pregunta])
  n <- n[Reduce(`&`, lapply(w, function(x) grepl(x, t, fixed = TRUE))), ]
  n$tabla <- as.character(n$tabla); n$nombre <- as.character(n$nombre); n$pregunta <- as.character(n$pregunta)
  # hogar e integrantes tienen adem\u00e1s nombres cortos puestos a mano
  for (tt in intersect(names(patrones), n$tabla)) for (a in unique(n$anio[n$tabla == tt])) {
    todo <- nombres_ensanut[nombres_ensanut$tabla == tt & nombres_ensanut$anio == a, ]; q <- pregunta_plana(as.character(todo$pregunta))
    for (nuevo in names(patrones[[tt]])) {
      i <- which(grepl(patrones[[tt]][[nuevo]], q))
      if (length(i) == 1) n$nombre[n$tabla == tt & n$anio == a & n$clave == todo$clave[i]] <- nuevo
    }
  }
  if (nrow(n)) {
    n <- n[order(-n$anio), ]; k <- paste(n$tabla, n$nombre)
    out <- n[!duplicated(k), c("tabla", "nombre", "pregunta")]
    out$anios <- vapply(split(n$anio, factor(k, unique(k))), rango_anios, "")
    out <- out[order(out$tabla), c("tabla", "nombre", "anios", "pregunta")]
  } else out <- data.frame(tabla = character(), nombre = character(), anios = character(), pregunta = character())
  rownames(out) <- NULL
  avisar(mensajes, "i" = "{nrow(out)} pregunta{if (nrow(out) == 1) '' else 's'} con {.val {palabras}}.")
  out
}

rango_anios <- function(a) {
  a <- sort(unique(a)); g <- split(a, cumsum(c(TRUE, diff(a) > 1)))
  y_lista(vapply(g, function(x) if (length(x) > 2) paste(x[1], "a", x[length(x)]) else y_lista(x), ""))
}
