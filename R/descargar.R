#' Tablas de la ENSANUT Continua
#'
#' Qué bases publica el INSP cada año y con qué nombre corto pedirlas aquí.
#'
#' @param anio Opcional: uno o varios años, de 2020 a 2025.
#' @return Un data frame con `anio`, `tabla`, `componente` y `descripcion`.
#' @examples
#' ensanut_disponible(2022)
#' @export
ensanut_disponible <- function(anio = NULL) {
  d <- tablas_ensanut
  if (!is.null(anio)) { revisar_anio(anio); d <- d[d$anio %in% anio, ] }
  rownames(d) <- NULL
  d
}

#' Descargar una base de la ENSANUT
#'
#' Baja el archivo del sitio del INSP y lo guarda, así que cada base se
#' descarga una sola vez. El sitio pide apretar un botón en una página larga;
#' la función lo encuentra por ti, aunque el INSP cambie el nombre del
#' archivo al corregirlo.
#'
#' @param anio Año de la encuesta, de 2020 a 2025.
#' @param tabla Nombre corto de la tabla; ver [ensanut_disponible()].
#' @param carpeta Dónde guardar. Por omisión, una carpeta de caché tuya.
#' @param otra_vez Si es `TRUE`, descarga aunque ya exista. Útil porque el
#'   INSP corrige sus bases de vez en cuando.
#' @param mensajes Si es `TRUE`, dice qué bajó.
#' @return La ruta del zip, de forma invisible. Trae la base y sus dos
#'   diccionarios (variables y respuestas).
#' @references Condiciones y documentación: <https://ensanut.insp.mx/>.
#' @examplesIf interactive()
#' descargar_ensanut(2022, "hogar")
#' @export
descargar_ensanut <- function(anio, tabla = "hogar", carpeta = NULL, otra_vez = FALSE, mensajes = TRUE) {
  revisar_anio(anio); if (length(anio) != 1) cli::cli_abort("Descarga un a\u00f1o a la vez, o usa {.fn apilar_ensanut}.")
  tabla <- revisar_tabla(anio, tabla)
  if (is.null(carpeta)) carpeta <- getOption("ensanutMX.carpeta", tools::R_user_dir("ensanutMX", "cache"))
  dir.create(carpeta, recursive = TRUE, showWarnings = FALSE)
  destino <- file.path(carpeta, paste0("ensanut_", anio, "_", tabla, ".zip"))
  if (file.exists(destino) && !otra_vez) return(invisible(destino))
  url <- paste0("https://ensanut.insp.mx/encuestas/ensanutcontinua", anio, "/descargas.php")
  ayuda <- c("i" = "Puedes bajarla a mano de {.url {url}} (columna csv) y leerla con {.code leer_ensanut({anio}, \"{tabla}\", archivo = \"el_archivo.zip\")}.")
  pagina <- tryCatch(rawToChar(pedir(url)$content), error = function(e) NULL)
  if (is.null(pagina)) cli::cli_abort(c("El sitio de la ENSANUT no respondi\u00f3.", ayuda))
  b <- botones(pagina); b <- b[b$tabla %in% tabla, ]
  if (!nrow(b)) cli::cli_abort(c("No encontr\u00e9 la tabla {.val {tabla}} en la p\u00e1gina de {anio}. Quiz\u00e1 el INSP la movi\u00f3.", ayuda))
  avisar(mensajes, "i" = "Descargando {.file {b$archivo[1]}} del INSP...")
  tmp <- tempfile(fileext = ".zip")
  cuerpo <- paste0(curl::curl_escape(b$boton[1]), "=")
  r <- tryCatch(pedir(url, cuerpo), error = function(e) NULL)
  if (is.null(r) || !identical(r$content[1:2], charToRaw("PK"))) cli::cli_abort(c("La descarga no se complet\u00f3.", ayuda))
  writeBin(r$content, tmp)
  if (!file.copy(tmp, destino, overwrite = TRUE)) cli::cli_abort("No pude guardar en {.file {carpeta}}.")
  unlink(tmp)
  avisar(mensajes, "v" = "Guard\u00e9 la ENSANUT {anio}, tabla {tabla} ({round(length(r$content) / 1e6, 1)} MB).")
  invisible(destino)
}

pedir <- function(url, cuerpo = NULL) {
  h <- curl::new_handle(useragent = "ensanutMX (paquete de R)", timeout = 600, connecttimeout = 30)
  if (!is.null(cuerpo)) curl::handle_setopt(h, copypostfields = cuerpo)
  for (i in 1:3) {
    r <- tryCatch(curl::curl_fetch_memory(url, handle = h), error = function(e) e)
    if (!inherits(r, "error") && r$status_code == 200) return(r)
    if (i < 3) Sys.sleep(2 * i)
  }
  stop("sin respuesta")
}

# Cada archivo es un botón cuyo nombre lleva la ruta en base64
botones <- function(html) {
  Encoding(html) <- "UTF-8"
  m <- regmatches(html, gregexpr("name='ArchId[A-Za-z0-9+/=_-]+'", html))[[1]]
  b <- gsub("^name='|'$", "", m)
  ruta <- vapply(sub("^ArchId", "", b), de_base64, "", USE.NAMES = FALSE)
  k <- grepl("[.]csv[.]zip$", ruta)
  data.frame(boton = b[k], tabla = id_tabla(ruta[k]), archivo = basename(ruta[k]), ruta = ruta[k])
}

de_base64 <- function(x) {
  v <- match(strsplit(gsub("=", "", x), "")[[1]], c(LETTERS, letters, 0:9, "+", "/")) - 1L
  bits <- as.vector(vapply(v, function(n) as.integer(intToBits(n))[6:1], integer(6)))
  bits <- bits[seq_len(length(bits) %/% 8 * 8)]
  s <- rawToChar(as.raw(colSums(matrix(bits, 8) * 2^(7:0)))); Encoding(s) <- "UTF-8"
  s
}

# Nombre corto a partir de las carpetas del INSP, que son más estables que el nombre del archivo
id_tabla <- function(ruta) {
  p <- plano(dirname(ruta)); f <- plano(basename(ruta))
  base <- ifelse(grepl("indice de bienestar.*residentes", p), "bienestar_integrantes",
    ifelse(grepl("indice de bienestar", p), "bienestar",
    ifelse(grepl("informacion sobre el hogar", p), "hogar",
    ifelse(grepl("informacion sobre los residentes", p), "integrantes",
    ifelse(grepl("casa por casa", p), "salud_casa",
    ifelse(grepl("utilizadores", p), "utilizadores",
    ifelse(grepl("salud de adultos", p), "adultos",
    ifelse(grepl("salud de adolescentes", p), "adolescentes",
    ifelse(grepl("salud de (ninos|menores)", p), "menores",
    ifelse(grepl("antropometria", p), "antropometria",
    ifelse(grepl("actividad fisica.*ninos", p), "actividad_fisica_menores",
    ifelse(grepl("actividad fisica", p), "actividad_fisica_adultos",
    ifelse(grepl("consumo en preescolares", p), "frecuencia_preescolares",
    ifelse(grepl("consumo en escolares", p), "frecuencia_escolares",
    ifelse(grepl("frecuencia de consumo", p), "frecuencia_adultos",
    ifelse(grepl("revisita del recordatorio", p), "r24h_revisita",
    ifelse(grepl("recordatorio de 24", p), "r24h",
    ifelse(grepl("lactancia", p), "lactancia",
    ifelse(grepl("plomo", p), "plomo",
    ifelse(grepl("etiquetado", p), "etiquetado",
    ifelse(grepl("muestras sanguineas", p), "sangre", "otra")))))))))))))))))))))
  u <- plano(basename(dirname(ruta)))
  extra <- ifelse(base %in% c("frecuencia_preescolares", "frecuencia_escolares", "frecuencia_adultos", "r24h", "r24h_revisita"),
    ifelse(grepl("- alimentos", u), "_alimentos", ifelse(grepl("tortilla", u), "_tortillas", ifelse(grepl("suplementos", u), "_suplementos",
      ifelse(grepl("descripcion", u), "_descripcion", ifelse(grepl("obtencion", u), "_obtencion", ""))))),
    ifelse(base == "sangre", ifelse(grepl("diabetes", u), "_diabetes", ifelse(grepl("covid", u), "_covid", ifelse(grepl("hepatitis", u), "_hepatitis",
      ifelse(grepl("glucosa", u), "_glucosa", ifelse(grepl("hemoglobina", u), "_hemoglobina", ifelse(grepl("micronutrimentos", u), "_micronutrimentos", "")))))), ""))
  paste0(base, extra)
}

revisar_tabla <- function(anio, tabla) {
  hay <- tablas_ensanut$tabla[tablas_ensanut$anio == anio]
  t <- plano(trimws(tabla[1])); alias <- c(residentes = "integrantes", hogares = "hogar", ninos = "menores", personas = "integrantes")
  if (t %in% names(alias)) t <- alias[[t]]
  if (!t %in% hay) {
    cerca <- hay[agrepl(t, hay, max.distance = 0.3) | startsWith(hay, substr(t, 1, 4))]
    txt <- y_lista(if (length(cerca)) cerca else utils::head(hay, 8))
    cli::cli_abort(c("La ENSANUT {anio} no tiene una tabla {.val {tabla}}.", "i" = "{if (length(cerca)) 'Se parecen' else 'Algunas son'}: {txt}. Todas en {.code ensanut_disponible({anio})}."))
  }
  t
}
