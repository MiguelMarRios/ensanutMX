#' ¿Quién mencionó cierta respuesta?
#'
#' En las preguntas de opción múltiple, la ENSANUT reparte las respuestas de
#' una persona en varias columnas (`..._resp_1`, `..._resp_2`...). Contar sólo
#' la primera deja fuera a quien la mencionó después. Esta función busca en
#' todas. Con pocas personas, revisa también cómo se escribió la respuesta:
#' `"condon"` incluye el masculino y el femenino.
#'
#' @param datos Tabla de [leer_ensanut()] codificada.
#' @param pregunta Nombre de la pregunta sin `_resp_`, por ejemplo
#'   `"ultima_relacion_uso"`.
#' @param respuesta Texto a buscar en las respuestas, con o sin acentos.
#' @return Un vector lógico: `TRUE` si la mencionó, `FALSE` si contestó otra
#'   cosa y `NA` si no contestó la pregunta.
#' @examples
#' x <- data.frame(uso_resp_1 = c("Condón", "Pastillas", NA), uso_resp_2 = c(NA, "Condón", NA))
#' menciono(x, "uso", "condon")
#' @export
menciono <- function(datos, pregunta, respuesta) {
  cols <- grep(paste0("^\\Q", pregunta, "\\E(_resp_[0-9]+)?$"), names(datos), value = TRUE, perl = TRUE)
  if (!length(cols)) {
    hay <- unique(sub("_resp_[0-9]+$", "", grep("_resp_[0-9]+$", names(datos), value = TRUE))); txt <- y_lista(utils::head(hay, 6))
    cli::cli_abort(c("No hay una pregunta de varias respuestas llamada {.val {pregunta}}.", if (length(hay)) c("i" = "En esta tabla est\u00e1n, entre otras: {txt}.")))
  }
  m <- vapply(cols, function(v) { x <- as.character(datos[[v]]); ifelse(is.na(x), NA, grepl(plano(respuesta), plano(x), fixed = TRUE)) }, logical(nrow(datos)))
  m <- matrix(m, nrow(datos))
  if (!any(m, na.rm = TRUE)) cli::cli_warn("Nadie dio una respuesta que contenga {.val {respuesta}}. Revisa c\u00f3mo est\u00e1 escrita.")
  ifelse(rowSums(!is.na(m)) == 0, NA, rowSums(m, na.rm = TRUE) > 0)
}
