# Datos inventados con la forma de los archivos del INSP
base <- function(anio = 2022, sep = ",", dec = ".", n = 40, upm = "upm", semilla = 1) {
  set.seed(semilla)
  d <- data.frame(FOLIO_I = sprintf("%d_%08d", anio, 1:n), entidad = rep(c(1, 9, 12, 31), each = n / 4), municipio = 1, region = 1,
                  h0112 = rep(c(1, 2, 3, 9), n / 4), h0118 = 1, nota1 = " ")
  h <- matrix(sample(1:5, n * 12, TRUE), n); h[2, 5] <- 99; h[3, 7] <- 88; d[sprintf("h08%02d", 1:12)] <- h
  d$ponde_f <- 100.25 + 1:n; d$estrato <- rep(1:2, n / 2); d$est_sel <- rep(1:2, each = n / 2); d[[upm]] <- rep(1:(n / 4), each = 4)
  dir <- tempfile("ens"); dir.create(dir); a <- setwd(dir); on.exit(setwd(a))
  w <- function(x, f, dec = ".") utils::write.table(x, f, sep = sep, dec = dec, row.names = FALSE, na = " ", qmethod = "double", fileEncoding = "UTF-8")
  w(d, "h.csv", dec)
  preg <- c("H0801 1. En las \u00faltimas 4 semanas, \u00bfcon qu\u00e9 frecuencia usted o alguien en su hogar se preocup\u00f3 de no tener suficiente agua?", paste("H08", 2:12, "pregunta", 2:12))
  v <- data.frame(variable = names(d), orden = seq_along(d), etiqueta = names(d), formato = "", tipo = ifelse(names(d) == "FOLIO_I", "string", "number"), longitud = 1, decimales = 0)
  v$etiqueta[v$variable == "h0112"] <- "H0112 \u00bfEsta vivienda tiene agua entubada..."
  v$etiqueta[v$variable == "h0118"] <- "H0118 \u00bfEsta vivienda tiene drenaje o desag\u00fce...?"
  v$etiqueta[grep("^h08", v$variable)] <- preg
  w(v, "h_variables.csv")
  k <- rbind(data.frame(variable = "h0112", valor = c(1, 2, 3, 9), etiqueta = c("dentro de la vivienda?", "s\u00f3lo en el terreno?", "no tiene agua entubada?", "No sabe")),
             do.call(rbind, lapply(sprintf("h08%02d", 1:12), function(i) data.frame(variable = i, valor = c(1:5, 88, 99), etiqueta = c("Nunca (0 veces)", "Raramente", "A veces", "Frecuentemente", "Siempre", "No aplica", "No sabe")))))
  w(k, "h_valores.csv")
  if (!nzchar(Sys.which("zip"))) testthat::skip("no hay programa zip")
  utils::zip("h.zip", c("h.csv", "h_valores.csv", "h_variables.csv"), flags = "-q", zip = "zip")
  file.path(dir, "h.zip")
}
esperado <- function(f) {
  d <- utils::read.csv(utils::unzip(f, "h.csv", exdir = tempfile())); h <- as.matrix(d[sprintf("h08%02d", 1:12)])
  h[h %in% c(88, 99)] <- NA; rowSums(matrix(pmin(h, 4) - 1, nrow(h)))
}

test_that("hay tablas de cada año y los errores orientan", {
  expect_true(all(c("hogar", "integrantes", "antropometria", "adultos") %in% ensanut_disponible(2025)$tabla))
  expect_false(any(duplicated(ensanut_disponible()[c("anio", "tabla")])))
  expect_error(ensanut_disponible(2018), "2020 a 2025"); expect_error(leer_ensanut(2022, "hogarr"), "hogar")
})
test_that("reconoce los archivos en la página del INSP", {
  b <- ensanutMX:::botones("<button name='ArchIdMDEtQ29tcG9uZW50ZSBkZSBTQUxVRC8wMS1JbmZvcm1hY2nDs24gc29icmUgZWwgaG9nYXIvaG9nYXIuY3N2LmNzdi56aXA='>")
  expect_equal(b$tabla, "hogar"); expect_equal(b$archivo, "hogar.csv.csv.zip")
})
test_that("lee, codifica y pone nombres claros", {
  h <- leer_ensanut(2022, archivo = base(), mensajes = FALSE)
  expect_equal(as.character(h$agua_entubada[1:4]), c("Dentro de la vivienda", "S\u00f3lo en el terreno", "No tiene agua entubada", NA))
  expect_true(all(c("drenaje", "hwise_preocupacion", "upm", "region_original") %in% names(h))); expect_false("nota1" %in% names(h))
  expect_equal(h$cvegeo[1], "01001"); expect_equal(h$estado[11], "Ciudad de M\u00e9xico")
  expect_equal(as.character(h$region[c(1, 11, 21, 31)]), c("Centro Norte", "Ciudad de M\u00e9xico y Estado de M\u00e9xico", "Pac\u00edfico Sur", "Pen\u00ednsula"))
  p <- preguntas_ensanut(h, "entubada"); expect_equal(p$clave_insp, "h0112")
})
test_that("los datos crudos quedan como vienen", {
  h <- leer_ensanut(2022, codificar = FALSE, nombres = "originales", archivo = base(), mensajes = FALSE)
  expect_equal(h$h0112[1:4], c(1, 2, 3, 9)); expect_equal(h$h0805[2], 99); expect_equal(h$ponde_f[1], 101.25)
  expect_true("no_sabe" %in% encuestasMX::revisar_datos(h)$tipo)
})
test_that("coma decimal con punto y coma da lo mismo que punto con coma", {
  a <- leer_ensanut(2022, archivo = base(), mensajes = FALSE); b <- leer_ensanut(2022, archivo = base(sep = ";", dec = ","), mensajes = FALSE)
  expect_equal(a$ponde_f, b$ponde_f); expect_equal(a$agua_entubada, b$agua_entubada)
})
test_that("la HWISE no confunde 88 y 99 con respuestas, en cualquier presentación", {
  f <- base(); e <- esperado(f)
  expect_true(all(is.na(e[2:3])))
  casos <- list(leer_ensanut(2022, archivo = f, mensajes = FALSE), leer_ensanut(2022, codificar = FALSE, archivo = f, mensajes = FALSE),
                leer_ensanut(2022, codificar = FALSE, nombres = "originales", archivo = f, mensajes = FALSE))
  # Sólo la pregunta 1 trae texto reconocible: con nombres mixtos se piden las originales
  expect_error(agregar_hwise(casos[[1]], mensajes = FALSE), "12 preguntas")
  h <- agregar_hwise(casos[[3]], mensajes = FALSE)
  expect_equal(h$hwise12_puntaje, unname(e)); expect_equal(h$hwise12_inseguro, unname(e) >= 12)
  cod <- encuestasMX::codificar(casos[[3]], mensajes = FALSE)
  expect_equal(agregar_hwise(cod, mensajes = FALSE)$hwise12_puntaje, unname(e))
  expect_equal(h$h0805[2], 99)   # las respuestas originales no se tocan
})
test_that("2020 no tiene HWISE", {
  h <- leer_ensanut(2020, archivo = base(2020, upm = "Upm"), nombres = "originales", mensajes = FALSE)
  expect_error(agregar_hwise(h), "alimentaria")
})
test_that("una respuesta desconocida detiene la calificación", {
  x <- as.data.frame(matrix(1, 2, 12)); names(x) <- sprintf("h08%02d", 1:12); x$h0803[1] <- 7
  expect_error(agregar_hwise(x), "no reconozco")
})
test_that("apilar divide ponderadores, separa UPM y deja fuera claves que cambian de pregunta", {
  dir <- tempfile(); dir.create(dir)
  file.copy(base(2024), file.path(dir, "ensanut_2024_hogar.zip")); file.copy(base(2025, upm = "mi_upm", semilla = 2), file.path(dir, "ensanut_2025_hogar.zip"))
  a <- leer_ensanut(2024, carpeta = dir, mensajes = FALSE); p <- apilar_ensanut(2024:2025, carpeta = dir, mensajes = FALSE)
  expect_equal(nrow(p), 80); expect_equal(as.numeric(p$ponde_f[1:40]), as.numeric(a$ponde_f) / 2); expect_equal(length(unique(p$upm)), 20)
  expect_s3_class(encuestasMX::disenar(p, mensajes = FALSE), "survey.design")
  expect_error(apilar_ensanut(2022), "leer_ensanut")
  r <- ensanutMX:::unir_respuestas(list(factor(c("SI", "No")), factor(c("S\u00ed", "No"))))
  l <- "Tabique, ladrillo, block, piedra, cantera, cemento o concreto"
  expect_equal(levels(ensanutMX:::unir_respuestas(list(l, sub("o$", "", l)))), l)
  expect_equal(levels(r), c("No", "S\u00ed")); expect_equal(as.character(r), c("S\u00ed", "No", "S\u00ed", "No"))
})
test_that("guardar_ensanut escribe un csv que se vuelve a leer igual", {
  h <- leer_ensanut(2022, archivo = base(), mensajes = FALSE); f <- tempfile(fileext = ".csv"); r <- guardar_ensanut(h, f, mensajes = FALSE)
  expect_equal(readBin(f, "raw", 3), as.raw(c(0xEF, 0xBB, 0xBF))); expect_true(all(file.exists(r)))
  x <- ensanutMX:::leer_csv(f); expect_equal(x$agua_entubada, as.character(h$agua_entubada)); expect_equal(x$cvegeo, as.character(h$cvegeo))
})
test_that("todas las preguntas de todas las tablas tienen un nombre propio", {
  n <- ensanutMX:::nombres_ensanut
  expect_gt(nrow(n), 14000)
  expect_false(anyDuplicated(n[c("tabla", "anio", "nombre")]) > 0); expect_false(anyDuplicated(n[c("tabla", "anio", "clave")]) > 0)
  expect_true(all(grepl("^[a-z][a-z0-9_]*$", levels(n$nombre))))
  expect_equal(nrow(unique(n[c("tabla", "anio")])), nrow(ensanut_disponible()))
})
test_that("buscar_ensanut dice en qu\u00e9 a\u00f1os se pregunt\u00f3", {
  b <- buscar_ensanut("se almacena tinaco", mensajes = FALSE)
  expect_true("almacena_tinaco" %in% b$nombre); expect_equal(b$anios[b$nombre == "almacena_tinaco"][1], "2022 a 2024")
  expect_true(all(buscar_ensanut("diabetes", tabla = "adultos", mensajes = FALSE)$tabla == "adultos"))
  expect_equal(ensanutMX:::rango_anios(c(2020, 2022, 2023, 2024)), "2020 y 2022 a 2024")
  expect_error(buscar_ensanut(""), "palabra")
})
test_that("menciono busca en todas las respuestas", {
  x <- data.frame(uso_resp_1 = c("Cond\u00f3n", "Pastillas", NA, "Pastillas"), uso_resp_2 = c(NA, "Cond\u00f3n", NA, NA))
  expect_equal(menciono(x, "uso", "condon"), c(TRUE, TRUE, NA, FALSE))
  expect_error(menciono(x, "otra", "condon"), "uso"); expect_warning(menciono(x, "uso", "zzz"), "Nadie")
})
test_that("completa las respuestas que faltan en el diccionario", {
  dic <- list(variables = data.frame(variable = c("sexo", "sv", "resultado_1", "completa"), descripcion = c("Sexo", "Seleccionado para sangre", "Resultado", "Completa"), tipo = "N", rango = "", original = ""),
              codigos = data.frame(variable = "completa", valor = c("1", "2"), etiqueta = c("Completa", "Incompleta")))
  k <- ensanutMX:::completar_dic(dic, "adultos", data.frame(sexo = 1:2, sv = 0:1, resultado_1 = c(1, 0), completa = 1))$codigos
  expect_equal(k$etiqueta[k$variable == "sexo"], c("Hombre", "Mujer")); expect_equal(k$etiqueta[k$variable == "sv"], c("No", "S\u00ed"))
  expect_equal(k$etiqueta[k$variable == "resultado_1" & k$valor == "2"], "Incompleta")
})
test_that("separa las respuestas pegadas en un solo n\u00famero", {
  k <- data.frame(variable = rep(c("a1", "b1"), each = 3), valor = rep(c("1", "2", "4"), 2), etiqueta = rep(c("Uno", "Dos", "Cuatro"), 2))
  r <- ensanutMX:::combinadas(list(codigos = k), data.frame(a1 = c(12, 21, 13, 4), a1a = 1, a1b = 1, b1 = 12))
  expect_equal(r$valor, "12"); expect_equal(r$etiqueta, "Uno + Dos"); expect_equal(r$variable, "a1")
})
