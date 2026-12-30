# Qué preguntó la ENSANUT

El diccionario de tu tabla: el nombre de cada columna, la clave original
del INSP, la pregunta y sus respuestas. Se puede buscar por palabra.

## Usage

``` r
preguntas_ensanut(datos, buscar = NULL)
```

## Arguments

- datos:

  Tabla de
  [`leer_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/leer_ensanut.md).

- buscar:

  Opcional: palabras a buscar, con o sin acentos.

## Value

Un data frame con `variable`, `clave_insp`, `pregunta` y `respuestas`.

## Examples

``` r
if (FALSE) { # interactive()
preguntas_ensanut(leer_ensanut(2022), "almacena")
}
```
