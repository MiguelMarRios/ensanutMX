#' Agregar la inseguridad hídrica (HWISE)
#'
#' Califica las 12 preguntas de la escala HWISE de 0 a 3 y clasifica al hogar.
#' Los hogares que contestaron "no sabe" o "no aplica" en alguna quedan sin
#' puntaje, que es el criterio del INSP. Sin ese paso, un 99 cuenta como si
#' fuera la respuesta más grave: en 2021 a 2024 eso infla la prevalencia
#' nacional entre 1 y 1.8 puntos porcentuales.
#'
#' Sirve con datos codificados o crudos, con nombres claros u originales. La
#' ENSANUT preguntó la escala de 2021 a 2025; en 2020 las mismas claves
#' (`h0801` a `h0812`) son de inseguridad **alimentaria**, y la función se
#' detiene.
#'
#' La pregunta 11 cambió: en 2021 decía "hubo en su hogar agua no potable" y
#' desde 2022 dice "NO hubo en su hogar agua apta". Tenlo en cuenta al comparar
#' 2021 con años posteriores.
#'
#' @param hogares Tabla `hogar` de [leer_ensanut()] o [apilar_ensanut()].
#' @param version `"12"` (corte de 12 puntos) o `"4"` (corte de 4).
#' @param mensajes Si es `TRUE`, resume el resultado.
#' @return `hogares` con `hwise12_puntaje`, `hwise12_inseguro` y
#'   `hwise12_respondidas` (o `hwise4_...`).
#' @references Young SL et al. (2019). \doi{10.1136/bmjgh-2019-001750}.
#'
#'   Muñoz-Espinosa A et al. (2023). \doi{10.21149/14788}.
#' @examples
#' # Tres hogares inventados: el tercero contestó "No sabe" (99) en una pregunta
#' x <- as.data.frame(matrix(c(1, 4, 2), 3, 12)); names(x) <- sprintf("h08%02d", 1:12)
#' x$h0805[3] <- 99
#' agregar_hwise(x)[, c("hwise12_puntaje", "hwise12_inseguro")]
#' @export
agregar_hwise <- function(hogares, version = c("12", "4"), mensajes = TRUE) {
  version <- match.arg(as.character(version[1]), c("12", "4"))
  a <- attr(hogares, "encuestasMX")
  ed <- if (is.null(a)) NULL else a$edicion
  if (2020 %in% ed) cli::cli_abort(c("La ENSANUT 2020 no pregunt\u00f3 la escala HWISE.", "i" = "Sus claves h0801 a h0816 son de inseguridad alimentaria. La HWISE empieza en 2021."))
  item <- hwiseMX::items_hwise()$item
  claros <- paste0("hwise_", item); claves <- sprintf("h08%02d", 1:12)
  cols <- if (all(claros %in% names(hogares))) claros else if (all(claves %in% names(hogares))) claves else
    cli::cli_abort(c("No encuentro las 12 preguntas de la HWISE.", "i" = "Usa la tabla {.val hogar} de {.fn leer_ensanut}."))
  t <- hogares; at <- attributes(hogares)
  t[cols] <- lapply(hogares[cols], calificar_respuesta)
  names(cols) <- item
  r <- hwiseMX::calcular_hwise(t, cols, version = version, mensajes = mensajes)
  nuevas <- setdiff(names(r), names(t))
  for (n in nuevas) hogares[[n]] <- r[[n]]
  for (n in c("encuestasMX", "diccionario", "codificacion", "correcciones")) if (!is.null(at[[n]])) attr(hogares, n) <- at[[n]]
  if (isTRUE(mensajes) && 2021 %in% ed && length(ed) > 1) cli::cli_inform(c("!" = "La pregunta 11 cambi\u00f3 de redacci\u00f3n en 2022: menci\u00f3nalo si comparas 2021 con los dem\u00e1s a\u00f1os."))
  hogares
}

# De código (1 a 5, 88, 99) o de respuesta ("Nunca (0 veces...)") a 0-3
calificar_respuesta <- function(x) {
  s <- plano(trimws(as.character(x)))
  s <- sub("[.]0+$", "", s)
  r <- rep(NA_real_, length(s))
  r[s == "1" | startsWith(s, "nunca")] <- 0
  r[s == "2" | grepl("^(raramente|rara vez)", s)] <- 1
  r[s == "3" | startsWith(s, "a veces")] <- 2
  r[s %in% c("4", "5") | grepl("^(frecuentemente|siempre)", s)] <- 3
  otro <- !is.na(x) & is.na(r) & !s %in% c("88", "99", "", "na") & !grepl("^no (sabe|aplica|responde)", s)
  if (any(otro)) { ej <- y_lista(utils::head(unique(as.character(x)[otro]), 3)); cli::cli_abort("Hay respuestas de la HWISE que no reconozco: {ej}.") }
  r
}
