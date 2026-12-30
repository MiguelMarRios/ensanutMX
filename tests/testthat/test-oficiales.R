# Cifras publicadas por el INSP. Descarga las bases, así que sólo corre con ENSANUTMX_VALIDAR = "true".
skip_if_not(identical(Sys.getenv("ENSANUTMX_VALIDAR"), "true"), "cifras publicadas (define ENSANUTMX_VALIDAR = \"true\")")
est <- function(x, por = NULL) encuestasMX::estimar(encuestasMX::disenar(x, mensajes = FALSE), "hwise12_inseguro", por = por, mensajes = FALSE)
un_anio <- function(a) agregar_hwise(leer_ensanut(a, mensajes = FALSE), mensajes = FALSE)

test_that("2021 y 2022: doi:10.21149/14788", {
  for (z in list(c(2021, 16.3, 15.2, 12463, 36256.7), c(2022, 16.5, 17.2, 10356, 37092.7))) {
    h <- un_anio(z[1]); r <- est(h); a <- est(h, "ambito")
    expect_equal(round(r$estimacion, 1), z[2]); expect_equal(r$n_muestra, z[4])
    expect_equal(round(a$estimacion[a$ambito == "Rural"], 1), z[3])
    expect_equal(round(sum(h$ponde_f[!is.na(h$hwise12_inseguro)]) / 1000, 1), z[5])
  }
})
test_that("2021 a 2024, nacional y por estado: doi:10.21149/17044", {
  p <- agregar_hwise(apilar_ensanut(2021:2024, mensajes = FALSE), mensajes = FALSE); r <- est(p)
  expect_equal(round(r$estimacion, 1), 16.1); expect_equal(r$n_muestra, 39566)
  e <- est(p, "estado"); v <- stats::setNames(round(e$estimacion, 1), e$estado)
  expect_equal(unname(v[c("Guerrero", "Baja California Sur", "Oaxaca", "M\u00e9xico", "Ciudad de M\u00e9xico", "Chihuahua", "Aguascalientes")]), c(30.6, 29.0, 22.3, 23.3, 16.9, 7.3, 23.1))
})
