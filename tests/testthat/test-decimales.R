test_that("la coma es decimal o de miles según el separador del archivo", {
  dic <- list(variables = data.frame(variable = "w", tipo = "N"))
  p <- function(x, sep) { d <- data.frame(w = x); attr(d, "sep") <- sep; a_numeros(d, dic)$w }
  expect_equal(p(c("1250,4", "980"), ";"), c(1250.4, 980))
  expect_equal(p(c("1,250.4", "980"), ","), c(1250.4, 980))
  expect_equal(p(c("1,250", "980", NA), ","), c(1250, 980, NA))
})
