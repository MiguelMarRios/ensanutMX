# Leer la ENSANUT lista para analizar

Descarga la base (o usa tu archivo) y la entrega con nombres que se
entienden, respuestas en lugar de números y claves completas. Si
prefieres los datos tal como los publica el INSP, usa
`codificar = FALSE` y `nombres = "originales"`.

## Usage

``` r
leer_ensanut(
  anio,
  tabla = "hogar",
  codificar = TRUE,
  nombres = c("claros", "originales"),
  archivo = NULL,
  carpeta = NULL,
  mensajes = TRUE
)
```

## Arguments

- anio:

  Año, de 2020 a 2025.

- tabla:

  Nombre corto de la tabla; ver
  [`ensanut_disponible()`](https://miguelmarrios.github.io/ensanutMX/reference/ensanut_disponible.md).

- codificar:

  `TRUE` pone las respuestas y deja vacíos los "no sabe" y "no aplica";
  `FALSE` deja los números originales.

- nombres:

  `"claros"` u `"originales"`.

- archivo:

  Opcional: zip o csv que ya tengas, o un `.dta` o `.sav` del INSP. Así
  no se descarga nada.

- carpeta:

  Carpeta de descargas; ver
  [`descargar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/descargar_ensanut.md).

- mensajes:

  Si es `TRUE`, narra lo que hizo.

## Value

Un data frame con su diccionario y su diseño muestral guardados, listo
para
[`encuestasMX::disenar()`](https://rdrr.io/pkg/encuestasMX/man/disenar.html)
y
[`agregar_hwise()`](https://miguelmarrios.github.io/ensanutMX/reference/agregar_hwise.md).

## Details

Los CSV de la ENSANUT han circulado en dos formatos: con coma y punto
decimal, y con punto y coma y coma decimal. Leer uno como si fuera el
otro arruina los ponderadores sin avisar. Aquí se detecta el formato en
cada archivo.

## Columnas que agrega

`anio`, `cve_ent`, `estado`, `cvegeo` (si la base trae municipio),
`region` (las ocho regiones de la ENSANUT 2022, iguales en todos los
años) y `ambito` (Rural, Urbano o Metropolitano). La UPM se llama
siempre `upm`.

## Nombres claros

La misma clave puede ser otra pregunta en otro año: `h0118` es el
sanitario compartido en 2020 y el drenaje en 2021. Por eso los nombres
se asignan leyendo el texto de la pregunta, no la clave. Todas las
preguntas de todas las tablas tienen nombre, armado con las palabras de
la propia pregunta;
[`preguntas_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/preguntas_ensanut.md)
da el texto completo y la clave del INSP.

Cuando se podía contestar más de una opción, las columnas terminan en
`_resp_1`, `_resp_2`...: son varias respuestas de la misma persona. Para
saber quién mencionó una opción hay que buscarla en todas; ver
[`menciono()`](https://miguelmarrios.github.io/ensanutMX/reference/menciono.md).
Con nombres claros se quitan además las columnas `nota...`, que sólo
separan secciones del cuestionario.

## Códigos sin diccionario

En `integrantes`, el INSP dejó de documentar dos códigos que sigue
usando: 0 en el nivel de escolaridad (en 2020 era "Ninguno") y 999 en la
edad. Aquí el primero queda como "Ninguno" y el segundo, como vacío.
También faltan las respuestas del sexo en varias tablas (adultos de
2021, 2024 y 2025, entre otras). Se agregaron después de comparar cada
persona con la tabla `integrantes`.

## Examples

``` r
if (FALSE) { # interactive()
hogares <- leer_ensanut(2022)
crudos <- leer_ensanut(2022, codificar = FALSE, nombres = "originales")
}
```
