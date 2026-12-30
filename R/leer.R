#' Leer la ENSANUT lista para analizar
#'
#' Descarga la base (o usa tu archivo) y la entrega con nombres que se
#' entienden, respuestas en lugar de números y claves completas. Si prefieres
#' los datos tal como los publica el INSP, usa `codificar = FALSE` y
#' `nombres = "originales"`.
#'
#' Los CSV de la ENSANUT han circulado en dos formatos: con coma y punto
#' decimal, y con punto y coma y coma decimal. Leer uno como si fuera el otro
#' arruina los ponderadores sin avisar. Aquí se detecta el formato en cada
#' archivo.
#'
#' @section Columnas que agrega:
#' `anio`, `cve_ent`, `estado`, `cvegeo` (si la base trae municipio),
#' `region` (las ocho regiones de la ENSANUT 2022, iguales en todos los años)
#' y `ambito` (Rural, Urbano o Metropolitano). La UPM se llama siempre `upm`.
#'
#' @section Nombres claros:
#' La misma clave puede ser otra pregunta en otro año: `h0118` es el
#' sanitario compartido en 2020 y el drenaje en 2021. Por eso los nombres se
#' asignan leyendo el texto de la pregunta, no la clave. Todas las preguntas
#' de todas las tablas tienen nombre, armado con las palabras de la propia
#' pregunta; [preguntas_ensanut()] da el texto completo y la clave del INSP.
#'
#' Cuando se podía contestar más de una opción, las columnas terminan en
#' `_resp_1`, `_resp_2`...: son varias respuestas de la misma persona. Para
#' saber quién mencionó una opción hay que buscarla en todas; ver
#' [menciono()]. Con nombres claros se quitan además las columnas `nota...`, que sólo
#' separan secciones del cuestionario.
#'
#' @section Códigos sin diccionario:
#' En `integrantes`, el INSP dejó de documentar dos códigos que sigue usando:
#' 0 en el nivel de escolaridad (en 2020 era "Ninguno") y 999 en la edad. Aquí
#' el primero queda como "Ninguno" y el segundo, como vacío. También faltan las
#' respuestas del sexo en varias tablas (adultos de 2021, 2024 y 2025, entre
#' otras). Se agregaron después de comparar cada persona con la tabla
#' `integrantes`.
#'
#' @param anio Año, de 2020 a 2025.
#' @param tabla Nombre corto de la tabla; ver [ensanut_disponible()].
#' @param codificar `TRUE` pone las respuestas y deja vacíos los "no sabe" y
#'   "no aplica"; `FALSE` deja los números originales.
#' @param nombres `"claros"` u `"originales"`.
#' @param archivo Opcional: zip o csv que ya tengas, o un `.dta` o `.sav` del
#'   INSP. Así no se descarga nada.
#' @param carpeta Carpeta de descargas; ver [descargar_ensanut()].
#' @param mensajes Si es `TRUE`, narra lo que hizo.
#' @return Un data frame con su diccionario y su diseño muestral guardados,
#'   listo para `encuestasMX::disenar()` y [agregar_hwise()].
#' @examplesIf interactive()
#' hogares <- leer_ensanut(2022)
#' crudos <- leer_ensanut(2022, codificar = FALSE, nombres = "originales")
#' @export
leer_ensanut <- function(anio, tabla = "hogar", codificar = TRUE, nombres = c("claros", "originales"),
                         archivo = NULL, carpeta = NULL, mensajes = TRUE) {
  revisar_anio(anio)
  if (length(anio) != 1) cli::cli_abort("Para juntar varios a\u00f1os usa {.fn apilar_ensanut}.")
  nombres <- match.arg(nombres); tabla <- revisar_tabla(anio, tabla)
  if (is.null(archivo)) archivo <- descargar_ensanut(anio, tabla, carpeta, mensajes = mensajes)
  p <- abrir_base(archivo)
  d <- p$datos; dic <- p$dic
  if (is.null(dic)) {
    avisar(mensajes, "i" = "El archivo no trae diccionario; uso el del INSP.")
    dic <- abrir_base(descargar_ensanut(anio, tabla, carpeta, mensajes = mensajes))$dic
  }
  sep <- attr(d, "sep"); d <- d[!duplicated(names(d))]; attr(d, "sep") <- sep
  dic$variables <- dic$variables[!duplicated(dic$variables$variable), ]
  dic <- completar_dic(dic, tabla, d)
  d <- a_numeros(d, dic); attr(d, "sep") <- NULL
  reg <- diseno_de(d, tabla)
  if (identical(reg$upm_original, "mi_upm")) { names(d)[names(d) == "mi_upm"] <- "upm"; dic$variables$variable[dic$variables$variable == "mi_upm"] <- "upm" }
  d <- geografia(d, anio)
  attr(d, "diccionario") <- dic
  attr(d, "encuestasMX") <- list(encuesta = "ensanut", edicion = as.integer(anio), tabla = tabla, trimestre = NULL, registro = reg$registro)
  avisar(mensajes, "v" = "ENSANUT {anio}, tabla {tabla}: {num(nrow(d))} registros y {ncol(d)} columnas.")
  if (nombres == "claros") d <- nombrar(d, anio, tabla, mensajes)
  if (codificar) d <- encuestasMX::codificar(d, mensajes = mensajes)
  for (v in names(nuevas_columnas)) if (v %in% names(d)) attr(d[[v]], "label") <- nuevas_columnas[[v]]
  if (!codificar) avisar(mensajes, "i" = "Son los c\u00f3digos originales. {.fn revisar_datos} busca errores y {.fn codificar} pone las respuestas.")
  d
}

nuevas_columnas <- list(anio = "A\u00f1o de la ENSANUT", cve_ent = "Clave del estado", estado = "Estado", cvegeo = "Clave del municipio",
                        region = "Regi\u00f3n ENSANUT (ocho regiones, definici\u00f3n de 2022)", ambito = "Tama\u00f1o de la localidad")

abrir_base <- function(archivo) {
  if (!file.exists(archivo)) cli::cli_abort("No existe {.file {archivo}}.")
  ext <- tolower(tools::file_ext(archivo))
  if (ext == "zip") {
    f <- utils::unzip(archivo, list = TRUE)$Name; f <- f[!grepl("__MACOSX", f)]
    tmp <- tempfile("ensanut"); dir.create(tmp); on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
    utils::unzip(archivo, exdir = tmp)
    q <- file.path(tmp, f); q <- q[grepl("[.](csv|dta|sav)$", q, ignore.case = TRUE)]
    q <- q[!grepl("_(valores|variables)[.]csv$", q, ignore.case = TRUE)]
    if (!length(q)) cli::cli_abort("El zip no trae una base en csv, dta o sav.")
    return(abrir_base(q[1]))
  }
  if (ext %in% c("dta", "sav")) return(abrir_haven(archivo, ext))
  if (ext != "csv") cli::cli_abort("Usa un archivo {.file .zip}, {.file .csv}, {.file .dta} o {.file .sav}.")
  d <- leer_csv(archivo); names(d) <- tolower(names(d))
  raiz <- sub("[.]csv$", "", archivo, ignore.case = TRUE); fv <- paste0(raiz, "_variables.csv"); fc <- paste0(raiz, "_valores.csv")
  dic <- NULL
  if (file.exists(fv) && file.exists(fc)) {
    v <- leer_csv(fv); k <- leer_csv(fc); names(v) <- tolower(names(v)); names(k) <- tolower(names(k))
    dic <- armar_dic(v$variable, v$etiqueta, v$tipo, k$variable, k$valor, k$etiqueta)
  }
  list(datos = d, dic = dic)
}

abrir_haven <- function(archivo, ext) {
  necesita("haven")
  d <- as.data.frame(if (ext == "dta") haven::read_dta(archivo) else haven::read_sav(archivo)); names(d) <- tolower(names(d))
  et <- vapply(d, function(x) { l <- attr(x, "label", exact = TRUE); if (is.null(l)) "" else l[1] }, "")
  k <- lapply(names(d), function(n) { l <- attr(d[[n]], "labels", exact = TRUE); if (length(l)) data.frame(v = n, x = as.character(unname(l)), e = names(l)) })
  k <- do.call(rbind, k)
  tipo <- ifelse(vapply(d, is.numeric, TRUE), "number", "string")
  d[] <- lapply(d, function(x) { x <- haven::zap_formats(haven::zap_label(haven::zap_labels(x))); attributes(x) <- NULL; x })
  list(datos = d, dic = armar_dic(names(d), et, tipo, k$v, k$x, k$e))
}

armar_dic <- function(variable, etiqueta, tipo, cv, cx, ce) {
  # "H0112 ¿Esta vivienda...": la clave repetida al inicio estorba. "8.a.3." también.
  desc <- trimws(sub("^(H|h)[0-9][0-9A-Za-z_]*[.]? +", "", etiqueta)); desc <- trimws(sub("^[0-9][.][a-z][.][0-9A-Z.]*(ESP)?[.]? *", "", desc))
  e <- trimws(gsub("_", " ", sub("^.*,,,, *", "", ce)))
  entera <- grepl("^\u00bf.*[?]$", e); e[entera] <- gsub("^\u00bf|[?]$", "", e[entera])
  suelto <- grepl("[?]$", e) & !grepl("\u00bf", e); e[suelto] <- trimws(sub("[?]+$", "", e[suelto]))
  # Las respuestas vienen a veces en min\u00fasculas y a veces no, seg\u00fan el a\u00f1o
  e <- paste0(toupper(substr(e, 1, 1)), substr(e, 2, nchar(e)))
  # "<ninguno>" es una respuesta que el INSP dej\u00f3 sin nombre: 88 y 99 significan lo mismo en todo el cuestionario
  sin <- e == "<ninguno>"; cn <- trimws(cx)
  e[sin & cn %in% c("88", "888")] <- "No responde"; e[sin & cn %in% c("99", "999")] <- "No sabe"
  q <- !(e == "<ninguno>"); cv <- cv[q]; cx <- cx[q]; e <- e[q]
  list(variables = data.frame(variable = tolower(variable), descripcion = trimws(gsub(" +", " ", desc)),
                              tipo = ifelse(tipo %in% c("number", "integer"), "N", "C"), rango = "", original = tolower(variable)),
       codigos = data.frame(variable = tolower(cv), valor = trimws(cx), etiqueta = e))
}

# Todo se lee como texto, para no perder ceros ni adivinar tipos; el separador se cuenta en el encabezado
leer_csv <- function(f) {
  con <- file(f, "rb"); b <- readBin(con, "raw", 2e5); close(con)
  l1 <- rawToChar(b[seq_len(c(which(b == as.raw(10)), length(b))[1])])
  cuenta <- function(s) lengths(regmatches(l1, gregexpr(s, l1, fixed = TRUE, useBytes = TRUE)))
  sep <- if (cuenta(";") > cuenta(",")) ";" else ","
  utf8 <- validUTF8(rawToChar(readBin(f, "raw", file.size(f))[]))
  d <- if (requireNamespace("data.table", quietly = TRUE))
    as.data.frame(data.table::fread(f, sep = sep, colClasses = "character", encoding = if (utf8) "UTF-8" else "Latin-1", quote = "\"", header = TRUE, showProgress = FALSE, na.strings = NULL))
  else utils::read.table(f, header = TRUE, sep = sep, quote = "\"", colClasses = "character", check.names = FALSE, comment.char = "", na.strings = character(), fileEncoding = if (utf8) "UTF-8" else "latin1")
  names(d) <- gsub("^\ufeff|\"", "", names(d))
  # El archivo usa un espacio para lo que se saltó por pase
  d[] <- lapply(d, function(x) { x <- trimws(enc2utf8(x)); x[x == ""] <- NA; x })
  attr(d, "sep") <- sep
  d
}

# Sólo pasa a número lo que el diccionario llama numérico y se deja leer completo
a_numeros <- function(d, dic) {
  n <- dic$variables$variable[dic$variables$tipo == "N"]
  for (v in intersect(n, names(d))) {
    x <- d[[v]]; if (!is.character(x)) next
    y <- x
    # En un archivo separado por ";" la coma es decimal; en uno separado por "," s\u00f3lo puede ser de miles
    if (any(grepl(",", x, fixed = TRUE))) y <- if (identical(attr(d, "sep"), ",")) { if (all(is.na(x) | grepl("^-?[0-9]{1,3}(,[0-9]{3})*([.][0-9]+)?$|^-?[0-9]*[.]?[0-9]+$", x))) gsub(",", "", x, fixed = TRUE) else x } else sub(",", ".", x, fixed = TRUE)
    if (all(is.na(y) | grepl("^-?[0-9]*[.]?[0-9]+([eE][-+]?[0-9]+)?$", y))) d[[v]] <- as.numeric(y)
  }
  d
}

# Dos c\u00f3digos que se usan todos los a\u00f1os y faltan en alg\u00fan diccionario. El 0 de escolaridad est\u00e1
# en el de 2020 ("Ninguno") y despu\u00e9s se omiti\u00f3: quienes lo tienen siguen sin grado aprobado.
completar_dic <- function(dic, tabla, d) {
  dic <- completar_generales(dic, tabla, d)
  if (tabla != "integrantes") return(dic)
  mas <- data.frame(variable = c("h0317a", "h0303"), valor = c("0", "999"), etiqueta = c("Ninguno", "No sabe"))
  mas <- mas[mas$variable %in% dic$variables$variable & !paste(mas$variable, mas$valor) %in% paste(dic$codigos$variable, dic$codigos$valor), ]
  dic$codigos <- rbind(mas, dic$codigos)
  dic
}

# Columnas que el diccionario deja sin respuestas. El sexo (1 y 2) se comprob\u00f3 persona por persona contra
# la tabla de integrantes; la necesidad de salud y la afiliaci\u00f3n tambi\u00e9n. "resultado_n" usa los c\u00f3digos de "completa".
completar_generales <- function(dic, tabla, d) {
  v <- dic$variables; k <- dic$codigos
  tiene <- unique(k$variable)
  pon <- function(variable, valor, etiqueta) data.frame(variable = rep(variable, each = length(valor)), valor = rep(as.character(valor), length(variable)), etiqueta = rep(etiqueta, length(variable)))
  falta <- function(x) setdiff(intersect(x, v$variable), tiene)
  mas <- list()
  x <- falta(c("sexo", "h0302", "sexo_j")); if (length(x)) mas$sexo <- pon(x, 1:2, c("Hombre", "Mujer"))
  x <- falta(paste0("resultado_", 1:4))
  if (length(x)) {
    base <- k[k$variable == "completa" & !is.na(suppressWarnings(as.numeric(k$valor))), ]
    if (nrow(base) > 1) { base <- base[!duplicated(base$valor) & base$valor != "0", ]; mas$res <- pon(x, c("0", base$valor), c("No hizo falta otra visita", sub(" *[(]Favor de continuar[)]", "", base$etiqueta))) }
  }
  if (tabla == "adultos" && length(falta("h0406"))) mas$nec <- pon("h0406", 1:2, c("S\u00ed", "No, o no tuvo necesidad de salud"))
  if (tabla == "utilizadores" && length(falta("uh0310_m")))
    mas$afi <- pon("uh0310_m", c(1:11, 99), c("IMSS", "ISSSTE", "ISSSTE estatal", "PEMEX", "Defensa", "Marina", "IMSS Bienestar", "Seguro privado", "Otra instituci\u00f3n",
                                              "Ninguna", "Ten\u00eda Seguro Popular en 2018 o usa centros de salud", "No sabe"))
  # Marcas de 0 y 1: "seleccionado para...", "registro con..."
  m <- v$variable[grepl("^(selec|registro con|hogar (con|sin) disc)", plano(v$descripcion))]; m <- falta(m)
  m <- m[vapply(m, function(z) all(suppressWarnings(as.numeric(d[[z]])) %in% c(0, 1, NA)) && !all(is.na(d[[z]])), TRUE)]
  if (length(m)) mas$sel <- pon(m, 0:1, c("No", "S\u00ed"))
  if (length(mas)) dic$codigos <- rbind(k, do.call(rbind, unname(mas)))
  dic$codigos <- rbind(dic$codigos, combinadas(dic, d))
  dic
}

# Hay columnas que pegan varias respuestas en un solo n\u00famero: 12 es "1 y 2", 0609 es "06 y 09". S\u00f3lo se separan
# cuando existe la versi\u00f3n en columnas (a1202a, a1202b...) o est\u00e1 comprobado que la pregunta aceptaba varias.
combinadas <- function(dic, d) {
  k <- dic$codigos; n <- names(d)
  v <- unique(k$variable)
  v <- v[v %in% n & (paste0(v, "a") %in% n & paste0(v, "b") %in% n | v %in% c("h0409", "a0207"))]
  L <- lapply(v, function(z) {
    kz <- k[k$variable == z, ]; w <- max(nchar(kz$valor[!kz$valor %in% c("77", "88", "99")]), 0L); if (!w %in% 1:2) return(NULL)
    x <- setdiff(unique(as.character(stats::na.omit(d[[z]]))), kz$valor); x <- x[grepl("^[0-9]+$", x) & nchar(x) > w & nchar(x) %% w == 0]
    e <- vapply(x, function(y) {
      p <- substring(y, seq(1, nchar(y), w), seq(w, nchar(y), w))
      if (is.unsorted(as.integer(p), strictly = TRUE) || !all(p %in% kz$valor)) "" else paste(kz$etiqueta[match(p, kz$valor)], collapse = " + ")
    }, "")
    if (any(e != "")) data.frame(variable = z, valor = x[e != ""], etiqueta = unname(e[e != ""]))
  })
  do.call(rbind, L)
}

diseno_de <- function(d, tabla) {
  n <- names(d)
  upm <- intersect(c("upm", "mi_upm"), n)[1]; est <- intersect(c("est_sel", "est_var"), n)[1]
  fac <- c(intersect(c("ponde_f"), n), grep("^(ponde|pondef|ponderador|w_)", n, value = TRUE))[1]
  llave <- if (tabla == "hogar" || tabla == "bienestar") "folio_i" else paste(intersect(c("folio_i", "folio_int"), n), collapse = ", ")
  # En los cuestionarios de alimentos cada persona ocupa muchos renglones
  if (grepl("_(alimentos|tortillas|suplementos|descripcion|obtencion)$", tabla)) llave <- paste0(llave, ", .renglon")
  completo <- !is.na(upm) && !is.na(est) && !is.na(fac)
  list(upm_original = upm,
       registro = list(encuesta = "ensanut", familia = "ensanut", tabla = tabla, unidad = if (tabla == "hogar") "hogares" else "personas",
                       llaves = llave, diseno = completo, upm = if (completo) "upm" else NA, estrato = est, factor = fac,
                       niveles = "nacional, regi\u00f3n, urbano y rural; por entidad, s\u00f3lo al juntar 2020 a 2024",
                       serie = "ENSANUT Continua (desde 2020)", panel = FALSE, validada = tabla == "hogar"))
}

# Regiones de la ENSANUT 2022 (doi:10.21149/14788). Cada año trae otra codificación; ésta es una sola.
regiones <- c("Pac\u00edfico Norte" = "02,03,18,25,26", "Frontera" = "05,08,19,28", "Pac\u00edfico Centro" = "06,14,16", "Centro Norte" = "01,10,11,22,24,32",
              "Centro" = "13,29,30", "Ciudad de M\u00e9xico y Estado de M\u00e9xico" = "09,15", "Pac\u00edfico Sur" = "12,17,20,21", "Pen\u00ednsula" = "04,07,23,27,31")

geografia <- function(d, anio) {
  e <- intersect(c("entidad", "entidad1"), names(d))[1]; m <- intersect(c("municipio", "municipio1"), names(d))[1]
  dos <- function(x, w) { n <- suppressWarnings(as.integer(x)); ifelse(is.na(n), NA, formatC(n, width = w, flag = "0")) }
  d$anio <- rep(as.integer(anio), nrow(d))
  if (!is.na(e)) {
    d$cve_ent <- dos(d[[e]], 2)
    cat <- territorioMX::estados
    d$estado <- cat$nombre_estado[match(d$cve_ent, cat$cve_ent)]
    if (!is.na(m)) d$cvegeo <- ifelse(is.na(d[[m]]), NA, paste0(d$cve_ent, dos(d[[m]], 3)))
    if ("region" %in% names(d)) names(d)[names(d) == "region"] <- "region_original"
    r <- rep(names(regiones), lengths(strsplit(regiones, ","))); names(r) <- unlist(strsplit(regiones, ","))
    d$region <- factor(unname(r[d$cve_ent]), levels = names(regiones))
  }
  if ("estrato" %in% names(d)) d$ambito <- factor(suppressWarnings(as.integer(d$estrato)), 1:3, c("Rural", "Urbano", "Metropolitano"))
  d
}
