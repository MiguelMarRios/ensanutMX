# ¿Quién mencionó cierta respuesta?

En las preguntas de opción múltiple, la ENSANUT reparte las respuestas
de una persona en varias columnas (`..._resp_1`, `..._resp_2`...).
Contar sólo la primera deja fuera a quien la mencionó después. Esta
función busca en todas. Con pocas personas, revisa también cómo se
escribió la respuesta: `"condon"` incluye el masculino y el femenino.

## Usage

``` r
menciono(datos, pregunta, respuesta)
```

## Arguments

- datos:

  Tabla de
  [`leer_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/leer_ensanut.md)
  codificada.

- pregunta:

  Nombre de la pregunta sin `_resp_`, por ejemplo
  `"ultima_relacion_uso"`.

- respuesta:

  Texto a buscar en las respuestas, con o sin acentos.

## Value

Un vector lógico: `TRUE` si la mencionó, `FALSE` si contestó otra cosa y
`NA` si no contestó la pregunta.

## Examples

``` r
x <- data.frame(uso_resp_1 = c("Condón", "Pastillas", NA), uso_resp_2 = c(NA, "Condón", NA))
menciono(x, "uso", "condon")
#> [1] TRUE TRUE   NA
```
