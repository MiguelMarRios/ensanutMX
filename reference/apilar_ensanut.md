# Juntar varios años de la ENSANUT

Cada año de la ENSANUT Continua representa al país, a sus regiones y a
lo urbano y rural, pero **no a los estados**. Para estimar por estado el
INSP junta los años. Esta función lo hace: usa las preguntas presentes
en todos los años, divide los ponderadores entre el número de años, para
que sumen un año promedio, y mantiene separadas las unidades de muestreo
de cada uno.

## Usage

``` r
apilar_ensanut(
  anios = 2021:2024,
  tabla = "hogar",
  todas = FALSE,
  carpeta = NULL,
  mensajes = TRUE
)
```

## Arguments

- anios:

  Años a juntar. Para inseguridad hídrica por estado, 2021 a 2024.

- tabla:

  Nombre corto de la tabla.

- todas:

  Si es `TRUE`, conserva también las preguntas que faltan en algún año,
  con `NA` donde no se hicieron.

- carpeta, mensajes:

  Como en
  [`leer_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/leer_ensanut.md).

  Los años se juntan por respuesta y no por número, porque el mismo
  número puede ser otra respuesta en otro año. Para trabajar con los
  códigos originales, lee cada año con
  `leer_ensanut(..., codificar = FALSE)`.

## Value

Un data frame con todos los años y la columna `anio`.

## References

Romero-Martínez M et al. (2024).
[doi:10.21149/16455](https://doi.org/10.21149/16455) .

## Examples

``` r
if (FALSE) { # interactive()
h <- agregar_hwise(apilar_ensanut(2021:2024))
}
```
