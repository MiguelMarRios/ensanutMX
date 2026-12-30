#' Juntar varios años de la ENSANUT
#'
#' Cada año de la ENSANUT Continua representa al país, a sus regiones y a lo
#' urbano y rural, pero **no a los estados**. Para estimar por estado el INSP
#' junta los años. Esta función lo hace: usa las preguntas presentes en todos
#' los años, divide los ponderadores entre el número de años, para que sumen
#' un año promedio, y mantiene separadas las unidades de muestreo de cada uno.
#'
#' @param anios Años a juntar. Para inseguridad hídrica por estado, 2021 a
#'   2024.
#' @param tabla Nombre corto de la tabla.
#' @param carpeta,mensajes Como en [leer_ensanut()].
#'
#'   Los años se juntan por respuesta y no por número, porque el mismo número
#'   puede ser otra respuesta en otro año. Para trabajar con los códigos
#'   originales, lee cada año con `leer_ensanut(..., codificar = FALSE)`.
#' @param todas Si es `TRUE`, conserva también las preguntas que faltan en
#'   algún año, con `NA` donde no se hicieron.
#' @return Un data frame con todos los años y la columna `anio`.
#' @references Romero-Martínez M et al. (2024). \doi{10.21149/16455}.
#' @examplesIf interactive()
#' h <- agregar_hwise(apilar_ensanut(2021:2024))
#' @export
apilar_ensanut <- function(anios = 2021:2024, tabla = "hogar", todas = FALSE, carpeta = NULL, mensajes = TRUE) {
  revisar_anio(anios); anios <- sort(unique(as.integer(anios)))
  if (length(anios) < 2) cli::cli_abort("Para un solo a\u00f1o usa {.fn leer_ensanut}.")
  L <- lapply(anios, function(a) leer_ensanut(a, tabla, carpeta = carpeta, mensajes = FALSE))
  regs <- lapply(L, function(x) attr(x, "encuestasMX")$registro)
  sin <- anios[!vapply(regs, `[[`, TRUE, "diseno")]
  if (length(sin)) { txt <- y_lista(sin); cli::cli_abort("La tabla {.val {tabla}} no trae el dise\u00f1o muestral en {txt}.") }
  for (i in seq_along(L)) {
    names(L[[i]])[names(L[[i]]) == regs[[i]]$factor] <- "ponde_f"; names(L[[i]])[names(L[[i]]) == regs[[i]]$estrato] <- "est_sel"
    L[[i]]$ponde_f_anual <- as.numeric(L[[i]]$ponde_f); L[[i]]$ponde_f <- L[[i]]$ponde_f_anual / length(anios)
    L[[i]]$upm <- paste(anios[i], L[[i]]$upm); L[[i]]$est_sel <- paste(anios[i], L[[i]]$est_sel)
  }
  v <- if (todas) Reduce(union, lapply(L, names)) else Reduce(intersect, lapply(L, names))
  # Una columna sin nombre claro es una clave, y la misma clave puede ser otra pregunta: se comparan sus textos
  preg <- lapply(L, function(x) { q <- attr(x, "diccionario")$variables; stats::setNames(substr(pregunta_plana(q$descripcion), 1, 60), q$variable) })
  claras <- c(names(patrones[[tabla]]), names(nuevas_columnas), "folio_i", "folio_int", "upm", "est_sel", "ponde_f", "ponde_f_anual", "estrato")
  # Un nombre claro ya garantiza que es la misma pregunta; s\u00f3lo se comparan las que conservan su clave
  con_nombre <- unique(unlist(lapply(L, function(x) { z <- attr(x, "diccionario")$variables; z$variable[z$variable != z$original] })))
  claras <- c(claras, con_nombre)
  distinta <- vapply(v, function(n) { t <- stats::na.omit(vapply(preg, function(p) unname(p[n]), "")); !n %in% claras && length(unique(t)) > 1 }, TRUE)
  fuera <- v[distinta]; v <- v[!distinta]
  L0 <- L
  L <- lapply(L, function(x) { x <- as.data.frame(x); for (n in setdiff(v, names(x))) x[[n]] <- NA; x[v] })
  out <- L[[1]][0, , drop = FALSE]
  cols <- lapply(v, function(n) {
    p <- lapply(L, `[[`, n)
    if (any(vapply(p, is.factor, TRUE))) unir_respuestas(p)
    else if (all(vapply(p, function(z) is.numeric(z) || all(is.na(z)), TRUE))) as.numeric(unlist(p)) else as.character(unlist(lapply(p, as.character)))
  })
  out <- as.data.frame(stats::setNames(cols, v)); out$anio <- as.integer(out$anio)
  for (n in v) { l <- attr(L[[length(L)]][[n]], "label"); if (!is.null(l)) attr(out[[n]], "label") <- l }
  out$.edicion <- as.character(out$anio)
  reg <- regs[[length(regs)]]; reg$factor <- "ponde_f"; reg$estrato <- "est_sel"; reg$upm <- "upm"
  attr(out, "encuestasMX") <- list(encuesta = "ensanut", edicion = anios, tabla = tabla, trimestre = NULL, registro = reg, codificada = TRUE, apilada = TRUE, olas = as.character(anios))
  dic <- attr(L0[[length(L0)]], "diccionario")
  attr(out, "diccionario") <- lapply(dic, function(x) x[x$variable %in% v, ])
  if (isTRUE(mensajes)) {
    cli::cli_inform(c("v" = "Junt\u00e9 {length(anios)} a\u00f1os ({y_lista(anios)}): {num(nrow(out))} registros y {length(v)} columnas en com\u00fan.",
                      "i" = "Los ponderadores est\u00e1n divididos entre {length(anios)}: los totales son de un a\u00f1o promedio."))
    if (length(fuera)) { txt <- y_lista(utils::head(fuera, 5)); cli::cli_inform(c("!" = "Dej\u00e9 fuera {length(fuera)} clave{?s} que en otro a\u00f1o {?es/son} otra pregunta: {txt}{if (length(fuera) > 5) ', entre otras' else ''}.")) }
    if (!all(2021:2024 %in% anios)) cli::cli_inform(c("!" = "Para estimar por estado el INSP junta de 2020 o 2021 a 2024. Con estos a\u00f1os, usa regiones."))
  }
  out
}

# "S\u00ed", "SI" y "s\u00ed." son la misma respuesta escrita distinto; se queda la redacci\u00f3n del a\u00f1o m\u00e1s reciente
unir_respuestas <- function(p) {
  llave <- function(x) gsub("[^a-z0-9]", "", gsub("percibieron", "perciben", gsub("companer", "pareja", gsub("[aeo]\\([aeo]\\)", "", plano(x)))))
  niv <- unlist(lapply(rev(p), function(z) if (is.factor(z)) levels(z) else stats::na.omit(unique(as.character(z)))))
  niv <- niv[!duplicated(llave(niv))]; k <- llave(niv)
  # El diccionario de algunos a\u00f1os corta las respuestas largas: "...cemento o concret"
  a <- vapply(seq_along(k), function(i) { j <- which(startsWith(k, k[i]) & nchar(k) > nchar(k[i])); if (nchar(k[i]) >= 40 && length(j) == 1) j else i }, 1L)
  i <- a[match(llave(unlist(lapply(p, as.character))), k)]; queda <- sort(unique(a))
  factor(niv[i], levels = niv[queda])
}
