# Agregar la inseguridad hídrica (HWISE)

Califica las 12 preguntas de la escala HWISE de 0 a 3 y clasifica al
hogar. Los hogares que contestaron "no sabe" o "no aplica" en alguna
quedan sin puntaje, que es el criterio del INSP. Sin ese paso, un 99
cuenta como si fuera la respuesta más grave: en 2021 a 2024 eso infla la
prevalencia nacional entre 1 y 1.8 puntos porcentuales.

## Usage

``` r
agregar_hwise(hogares, version = c("12", "4"), mensajes = TRUE)
```

## Arguments

- hogares:

  Tabla `hogar` de
  [`leer_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/leer_ensanut.md)
  o
  [`apilar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/apilar_ensanut.md).

- version:

  `"12"` (corte de 12 puntos) o `"4"` (corte de 4).

- mensajes:

  Si es `TRUE`, resume el resultado.

## Value

`hogares` con `hwise12_puntaje`, `hwise12_inseguro` y
`hwise12_respondidas` (o `hwise4_...`).

## Details

Sirve con datos codificados o crudos, con nombres claros u originales.
La ENSANUT preguntó la escala de 2021 a 2025; en 2020 las mismas claves
(`h0801` a `h0812`) son de inseguridad **alimentaria**, y la función se
detiene.

La pregunta 11 cambió: en 2021 decía "hubo en su hogar agua no potable"
y desde 2022 dice "NO hubo en su hogar agua apta". Tenlo en cuenta al
comparar 2021 con años posteriores.

## References

Young SL et al. (2019).
[doi:10.1136/bmjgh-2019-001750](https://doi.org/10.1136/bmjgh-2019-001750)
.

Muñoz-Espinosa A et al. (2023).
[doi:10.21149/14788](https://doi.org/10.21149/14788) .

## Examples

``` r
# Tres hogares inventados: el tercero contestó "No sabe" (99) en una pregunta
x <- as.data.frame(matrix(c(1, 4, 2), 3, 12)); names(x) <- sprintf("h08%02d", 1:12)
x$h0805[3] <- 99
agregar_hwise(x)[, c("hwise12_puntaje", "hwise12_inseguro")]
#> ℹ HWISE-12: 1 de 2 hogares (50.0%) con inseguridad hídrica, con puntaje de 12 o
#>   más.
#> ! 1 hogar sin puntaje por preguntas sin respuesta.
#> ✔ Columnas agregadas: hwise12_puntaje, hwise12_inseguro y hwise12_respondidas.
#>   hwise12_puntaje hwise12_inseguro
#> 1               0            FALSE
#> 2              36             TRUE
#> 3              NA               NA
```
