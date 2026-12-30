#' Guardar la ENSANUT limpia para usarla en otro programa
#'
#' Escribe un CSV que Excel abre bien (UTF-8 con acentos, coma y punto
#' decimal), con los nombres y respuestas que se entienden, y junto a él su
#' diccionario. Lo que pasa en R queda igual en el archivo.
#'
#' Excel quita el cero inicial de claves como `01001` al abrir un CSV: si las
#' vas a usar ahí, impórtalas como texto.
#'
#' @param datos Tabla de [leer_ensanut()] o [apilar_ensanut()].
#' @param archivo Nombre del archivo, terminado en `.csv`.
#' @param mensajes Si es `TRUE`, dice qué guardó.
#' @return Las rutas de los archivos, de forma invisible.
#' @examplesIf interactive()
#' guardar_ensanut(leer_ensanut(2022), file.path(tempdir(), "hogares.csv"))
#' @export
guardar_ensanut <- function(datos, archivo, mensajes = TRUE) {
  if (!is.data.frame(datos)) cli::cli_abort("{.arg datos} debe ser una tabla.")
  if (!grepl("[.]csv$", archivo, ignore.case = TRUE)) cli::cli_abort("El archivo debe terminar en {.file .csv}.")
  escribir <- function(x, f) {
    con <- file(f, "wb"); on.exit(close(con))
    writeBin(as.raw(c(0xEF, 0xBB, 0xBF)), con)
    tc <- textConnection("lineas", "w", local = TRUE, encoding = "UTF-8")
    utils::write.csv(x, tc, row.names = FALSE, na = ""); close(tc)
    writeLines(enc2utf8(lineas), con, useBytes = TRUE)
  }
  lineas <- NULL
  datos_planos <- as.data.frame(datos); datos_planos[] <- lapply(datos_planos, function(x) if (is.factor(x)) as.character(x) else x)
  escribir(datos_planos, archivo); f <- archivo
  if (!is.null(attr(datos, "diccionario"))) {
    f <- c(f, sub("[.]csv$", "_diccionario.csv", archivo, ignore.case = TRUE))
    escribir(preguntas_ensanut(datos), f[2])
  }
  avisar(mensajes, "v" = "Guard\u00e9 {num(nrow(datos))} registros en {.file {f[1]}}{if (length(f) > 1) ' y su diccionario al lado' else ''}.")
  invisible(f)
}
