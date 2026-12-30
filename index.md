# ensanutMX

English \|
[Español](https://miguelmarrios.github.io/ensanutMX/README.es.md)

Mexico’s health and nutrition survey, ready to analyse.

Download the ENSANUT and you get columns called `h08a09b`, answers
stored as numbers, a 99 that means “don’t know”, and codes that point to
a different question each year. `ensanutMX` downloads the files from the
National Institute of Public Health (INSP) and returns readable names
and answers. If you prefer the raw data, you can have that too.

Function names, columns and messages are in Spanish, like the survey.

## Installation

``` r

# install.packages("pak")
pak::pak("MiguelMarRios/ensanutMX")
```

## How it works

``` r

library(ensanutMX)

hogares <- leer_ensanut(2022)
#> ✔ ENSANUT 2022, tabla hogar: 10,465 registros y 178 columnas.
#> ✔ Puse nombre claro a 112 preguntas; `preguntas_ensanut()` dice qué es cada columna.
#> ✔ Codifiqué 87 variables con sus respuestas y dejé 3 como cantidades.
#> ℹ 1,995 respuestas “no sabe” o “no especificado” quedaron vacías; las que más:
#>   agua_frecuencia (1,112), ingreso_hogar (538), agua_escasez_frecuencia (149) y
#>   agua_escasez_meses (65).
hogares[1:3, c("estado", "ambito", "agua_entubada", "almacena_tinaco", "ingreso_hogar")]
#>           estado        ambito         agua_entubada almacena_tinaco     ingreso_hogar
#> 1 Aguascalientes Metropolitano Dentro de la vivienda              Sí 6,000-9,999 pesos
#> 2 Aguascalientes Metropolitano Dentro de la vivienda            <NA>    1- 5,999 pesos
#> 3 Aguascalientes Metropolitano Dentro de la vivienda              No 6,000-9,999 pesos
```

What is each column? Search by word:

``` r

preguntas_ensanut(hogares, "escasez")[, 1:3]
#>                  variable clave_insp
#> 1      agua_escasez_meses     h08a06
#> 2   agua_escasez_duracion     h08a07
#> 3 agua_escasez_frecuencia     h08a08
#>                                                                                                                                                                                                                                     pregunta
#> 1 Ahora le voy a preguntar sobre la escasez del agua. Por favor, piense en la temporada en que llegó menos agua y con menos frecuencia durante los últimos 12 meses. ¿En qué mes empezó la temporada en la que escaseó más el agua en su viv
#> 2                                                                                                                                                                                         ¿Cuánto tiempo duró la temporada de mayor escasez?
#> 3                                                                                                                                                    Durante la temporada de escasez, ¿Con qué Frecuencia llegó agua entubada a su vivienda…
```

Was it asked in other years, or in another table?
[`buscar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/buscar_ensanut.md)
tells you without downloading anything:

``` r

buscar_ensanut("almacena tinaco")[, 1:3]
#> ℹ 1 pregunta con "almacena tinaco".
#>   tabla          nombre       anios
#> 1 hogar almacena_tinaco 2022 a 2024
```

`ensanut_disponible(2022)` lists every table of that year: households,
members, adults, anthropometry, food, lead and more.

## Water insecurity without the 99 mistake

The HWISE items use 88 for “not applicable” and 99 for “don’t know”.
Left in place, they count as the most severe answer and push prevalence
up by 1 to 1.8 points.

``` r

hogares <- agregar_hwise(hogares)
#> ℹ HWISE-12: 1,859 de 10,356 hogares (18.0%) con inseguridad hídrica, con puntaje de 12 o
#>   más.
#> ! 109 hogares sin puntaje por preguntas sin respuesta.
#> ✔ Columnas agregadas: hwise12_puntaje, hwise12_inseguro y hwise12_respondidas.

library(encuestasMX)
estimar(disenar(hogares), "hwise12_inseguro", por = "ambito")
#> ✔ ENSANUT Continua 2022: 432 UPM en 94 estratos, factor ponde_f.
#> ✔ Proporción de hwise12_inseguro en 3 grupos, con intervalos al 90 %.
#>          ambito estimacion error_estandar        cv       li       ls n_muestra precision
#> 1         Rural   17.20764       1.971024 11.454359 13.96559 20.44968      2349      alta
#> 2        Urbano   13.57004       1.628556 12.001115 10.89130 16.24878      2958      alta
#> 3 Metropolitano   17.94016       1.396391  7.783604 15.64330 20.23702      5049      alta
```

INSP published 17.2% for rural areas in 2022.

## Questions with more than one answer

ENSANUT spreads those answers over several columns: `..._resp_1`,
`..._resp_2`. Counting only the first one loses people.
[`menciono()`](https://miguelmarrios.github.io/ensanutMX/reference/menciono.md)
looks in all of them:

``` r

adultos <- leer_ensanut(2021, "adultos")
adultos$usa_dieta <- menciono(adultos, "tratamiento_lleva_controlar_azucar", "plan de alimentación")
```

## State estimates: several years together

A single ENSANUT year does not represent the states.
[`apilar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/apilar_ensanut.md)
pools the years, adjusts the weights and keeps the sampling units apart:

``` r

varios <- agregar_hwise(apilar_ensanut(2021:2024))
#> ✔ Junté 4 años (2021, 2022, 2023 y 2024): 40,024 registros y 107 columnas en común.
#> ℹ Los ponderadores están divididos entre 4: los totales son de un año promedio.
#> ℹ HWISE-12: 6,414 de 39,566 hogares (16.2%) con inseguridad hídrica, con puntaje de 12 o
#>   más.
#> ! 458 hogares sin puntaje por preguntas sin respuesta.
#> ✔ Columnas agregadas: hwise12_puntaje, hwise12_inseguro y hwise12_respondidas.
#> ! La pregunta 11 cambió de redacción en 2022: menciónalo si comparas 2021 con los demás
#>   años.
e <- estimar(disenar(varios, mensajes = FALSE), "hwise12_inseguro", por = "estado", mensajes = FALSE)
head(e[order(-e$estimacion), c("estado", "estimacion", "li", "ls", "precision")], 4)
#>                 estado estimacion       li       ls precision
#> 12            Guerrero   30.63380 17.39869 43.86891  moderada
#> 3  Baja California Sur   29.00290 21.00997 36.99583  moderada
#> 15              México   23.30683 19.59358 27.02008      alta
#> 13             Hidalgo   23.26466 19.33115 27.19817      alta
```

## Raw data, checks and the fixes you choose

``` r

crudos <- leer_ensanut(2021, codificar = FALSE, nombres = "originales", mensajes = FALSE)
revisar_datos(crudos)
#> ✖ [1:11] “No sabe” o “no especificado” guardado como un código: entraría a los cálculos
#>   (11 variables)
#>   h0811 (15), h0802 (7), h0812 (7), h0801 (5), h0805 (5), h0808 (4) y 5 más. Ejemplo: 99
#>   = No sabe
#>   Se puede corregir: Dejarlos vacíos.
#> ✖ [12:23] “No aplica” guardado como un código: la pregunta no le tocaba a esos casos (12
#>   variables)
#>   h0802 (68), h0811 (66), h0808 (33), h0806 (29), h0810 (29), h0812 (27) y 6 más.
#>   Ejemplo: 88 = No aplica
#>   Se puede corregir: Dejarlos vacíos.
#> ! [24:25] Códigos que no están en el diccionario (2 variables)
#>   region_s (1,090) y h1003 (31). Ejemplo: 10
#>   Se puede corregir: Dejarlos vacíos, si confirmas que son errores de captura.
#> ! [26:68] “No sabe” o “no especificado” guardado como un código: entraría a los cálculos
#>   (43 variables)
#>   h1001 (1,946), h0327 (919), h1103l (172), h1103k (72), h1103i (65), h1103g (57) y 37
#>   más. Ejemplo: 6 = No sabe
#>   Se puede corregir: Dejarlos vacíos.
#> ℹ [69:70] “No aplica” guardado como un código: la pregunta no le tocaba a esos casos (2
#>   variables)
#>   h1518 (5,394) y h1501 (4,964). Ejemplo: 9 = No aplica
#>   Se puede corregir: Dejarlos vacíos.
#> Corrige con `corregir_datos(datos)` y elige, o por número: `corregir_datos(datos, c(1,
#> 2))`.
```

`corregir_datos(crudos)` asks which problems to fix;
`corregir_datos(crudos, "todo")` fixes those with a safe solution.
Doubtful cases are flagged and left alone.
[`ver_correcciones()`](https://rdrr.io/pkg/encuestasMX/man/ver_correcciones.html)
shows what changed.

## Take it to Excel, Stata or Python

``` r

guardar_ensanut(hogares, "hogares_2022.csv")
```

Writes a clean CSV with its dictionary next to it.

## Why you can trust it

The tests reproduce published figures from the real files:

| Figure | Published | This package |
|----|----|----|
| HWISE 2021, national and rural | 16.3% and 15.2% | same |
| HWISE 2022, national and rural | 16.5% and 17.2% | same |
| HWISE 2021–2024, national | 16.1% (39,566 households) | same |
| Guerrero, Baja California Sur, State of Mexico | 30.6%, 29.0% and 23.3% | same |

Sources: [Muñoz-Espinosa et al. 2023](https://doi.org/10.21149/14788)
and [2025](https://doi.org/10.21149/17044). Run them with
`Sys.setenv(ENSANUTMX_VALIDAR = "true")`.

## Limitations

- **2020 has no HWISE.** Its `h0801` to `h0812` codes are food
  insecurity items; the package stops if you try to use them.
- **Item 11 was reworded** in 2022. Keep it in mind when comparing 2021
  with later years.
- **Readable names** cover every question in every table. The most used
  ones in `hogar` and `integrantes` were written by hand; the rest are
  built from the words of each question and can be long or clipped. Read
  the full question with
  [`preguntas_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/preguntas_ensanut.md)
  before interpreting a variable.
- **Answers missing from INSP’s dictionary:** sex had no labels in
  several tables (adults in 2021, 2024 and 2025, for example). They were
  added after checking each person against the members table: 162,635 of
  162,677 match. Codes that still have no official explanation are kept
  and flagged, never guessed.
- **Sampling design** is checked against published figures for the
  `hogar` table. In other tables it is recognised from column names;
  confirm it in the methodological note.
- **No microdata included.** Files are downloaded from INSP to your
  computer. Cite INSP when you use them.

## Sources

Instituto Nacional de Salud Pública, [ENSANUT
Continua](https://ensanut.insp.mx/). Independent package, not affiliated
with INSP.

Written with help from Claude, an AI model by Anthropic; the author
reviewed the code and the results.

## Credit

Created by Miguel Ángel Martínez Ríos ([ORCID
0000-0002-6101-4663](https://orcid.org/0000-0002-6101-4663)).

- **Free to use, adapt and share**, also in paid work, under the
  [AGPL-3](https://miguelmarrios.github.io/ensanutMX/LICENSE.md): keep
  the author’s credit, and if you distribute a tool built on this code,
  or offer it online, publish its source code under the same licence.
- **Closed products:** if you do not want to publish your code, write to
  <p42538@correo.uia.mx> for a commercial licence.
- **Names and logos** are not covered by the licence: do not use them
  for your own product or to suggest endorsement.
- **Data** belong to the institutions that produced them. Credit them
  too.

If you use it in an article, report, map, class or news story, cite it
as:

> Martínez Ríos, M. Á. (2026). *ensanutMX: Descarga y codifica la
> ENSANUT con nombres claros* (version 0.1.3).
> <https://github.com/MiguelMarRios/ensanutMX>

Cite the institution that produced the data too.
