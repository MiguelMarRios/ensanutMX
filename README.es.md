# ensanutMX

[English](https://miguelmarrios.github.io/ensanutMX/README.md) \|
Español

[![R-CMD-check](https://github.com/MiguelMarRios/ensanutMX/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/MiguelMarRios/ensanutMX/actions/workflows/R-CMD-check.yaml)

La ENSANUT, lista para analizar.

Quien baja la Encuesta Nacional de Salud y Nutrición se encuentra con
columnas como `h08a09b`, respuestas en números, un 99 que quiere decir
“no sabe” y claves que cambian de pregunta de un año a otro. `ensanutMX`
descarga la base del sitio del INSP y la entrega con nombres y
respuestas que se entienden. Si prefieres los datos crudos, también.

## Instalación

``` r

# install.packages("pak")
pak::pak("MiguelMarRios/ensanutMX")
```

## Así funciona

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

¿Qué es cada columna? Búscala por palabra:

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

¿Se preguntó eso en otros años o en otra tabla?
[`buscar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/buscar_ensanut.md)
lo dice sin descargar nada:

``` r

buscar_ensanut("almacena tinaco")[, 1:3]
#> ℹ 1 pregunta con "almacena tinaco".
#>   tabla          nombre       anios
#> 1 hogar almacena_tinaco 2022 a 2024
```

`ensanut_disponible(2022)` lista todas las tablas del año: hogares,
integrantes, adultos, antropometría, alimentos, plomo y más.

## Inseguridad hídrica sin el error del 99

La escala HWISE usa 88 para “no aplica” y 99 para “no sabe”. Si no se
quitan, cuentan como la respuesta más grave y la prevalencia sale entre
1 y 1.8 puntos más alta.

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

El INSP publicó 17.2 % para lo rural en 2022.

## Cuando se podía contestar más de una opción

La ENSANUT reparte esas respuestas en varias columnas: `..._resp_1`,
`..._resp_2`. Si cuentas sólo la primera, pierdes gente.
[`menciono()`](https://miguelmarrios.github.io/ensanutMX/reference/menciono.md)
busca en todas:

``` r

adultos <- leer_ensanut(2021, "adultos")
adultos$usa_dieta <- menciono(adultos, "tratamiento_lleva_controlar_azucar", "plan de alimentación")
```

## Por estado: varios años juntos

Un solo año de la ENSANUT no representa a los estados.
[`apilar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/apilar_ensanut.md)
junta los años, ajusta los ponderadores y separa las unidades de
muestreo:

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

## Datos crudos, revisión y correcciones a tu gusto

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

`corregir_datos(crudos)` te pregunta cuáles arreglar;
`corregir_datos(crudos, "todo")` arregla los que tienen una solución
segura. Lo dudoso se señala y se queda como está.
[`ver_correcciones()`](https://rdrr.io/pkg/encuestasMX/man/ver_correcciones.html)
dice qué cambió.

## Llevártela a Excel, Stata o Python

``` r

guardar_ensanut(hogares, "hogares_2022.csv")
```

Guarda un CSV limpio y su diccionario al lado.

## Lo que lo hace confiable

Las pruebas reproducen las cifras publicadas con las bases reales:

| Cifra | Publicada | El paquete |
|----|----|----|
| HWISE 2021, nacional y rural | 16.3 % y 15.2 % | igual |
| HWISE 2022, nacional y rural | 16.5 % y 17.2 % | igual |
| HWISE 2021 a 2024, nacional | 16.1 % (39,566 hogares) | igual |
| Guerrero, Baja California Sur, Estado de México | 30.6 %, 29.0 % y 23.3 % | igual |

Fuentes: [Muñoz-Espinosa et al. 2023](https://doi.org/10.21149/14788) y
[2025](https://doi.org/10.21149/17044). Corren con
`Sys.setenv(ENSANUTMX_VALIDAR = "true")`.

## Cuidados

- **2020 no tiene HWISE.** Sus claves `h0801` a `h0812` son de
  inseguridad alimentaria; el paquete se detiene si intentas usarlas.
- **La pregunta 11 cambió** de redacción en 2022. Tenlo en cuenta al
  comparar 2021 con los años siguientes.
- **Nombres claros:** los tienen todas las preguntas de todas las
  tablas. Los de las variables más usadas de `hogar` e `integrantes`
  están puestos a mano; los demás se arman con las palabras de cada
  pregunta y a veces salen largos o cortados. Antes de interpretar una
  variable, lee la pregunta completa con
  [`preguntas_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/preguntas_ensanut.md).
- **Respuestas que faltan en el diccionario del INSP:** el sexo venía
  sin etiqueta en varias tablas (adultos de 2021, 2024 y 2025, por
  ejemplo). Se agregó después de compararlo persona por persona con la
  tabla de integrantes: coincide en 162,635 de 162,677 casos. Los
  códigos que siguen sin explicación oficial se conservan señalados, no
  se inventan.
- **Diseño muestral:** está comprobado con cifras publicadas en la tabla
  `hogar`. En las demás se reconoce por el nombre de las columnas;
  confírmalo en la nota metodológica.
- **No trae microdatos.** Los descarga del INSP a tu computadora. Cita
  al INSP al usarlos.

## Fuentes

Instituto Nacional de Salud Pública, [ENSANUT
Continua](https://ensanut.insp.mx/). Paquete independiente: no es del
INSP.

Paquete escrito con ayuda de Claude, un modelo de IA de Anthropic; el
autor revisó el código y los resultados.

## Crédito

Hecho por Miguel Ángel Martínez Ríos ([ORCID
0000-0002-6101-4663](https://orcid.org/0000-0002-6101-4663)).

- **Puedes usarlo, adaptarlo y compartirlo**, también en trabajo pagado,
  con la licencia
  [AGPL-3](https://miguelmarrios.github.io/ensanutMX/LICENSE.md):
  conserva el crédito del autor y, si distribuyes una herramienta hecha
  con este código o la ofreces por internet, publica su código con la
  misma licencia.
- **Productos cerrados:** si no quieres publicar tu código, escribe a
  <p42538@correo.uia.mx> para acordar una licencia comercial.
- **Los nombres y los logos** no van incluidos en la licencia: no los
  uses para tu propio producto ni para sugerir respaldo.
- **Los datos** son de las instituciones que los produjeron. Dales
  crédito también.

Si lo usas en un artículo, reporte, mapa, clase o nota, cítalo así:

> Martínez Ríos, M. Á. (2026). *ensanutMX: Descarga y codifica la
> ENSANUT con nombres claros* (versión 0.1.3).
> <https://github.com/MiguelMarRios/ensanutMX>

Cita también a la institución que produjo los datos.
