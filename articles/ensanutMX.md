# Guía de ensanutMX

## El camino corto

``` r

library(ensanutMX)
library(encuestasMX)

hogares <- leer_ensanut(2022)              # descarga una vez, codifica y pone nombres
hogares <- agregar_hwise(hogares)          # escala de inseguridad hídrica
diseno  <- disenar(hogares)                # reconoce ponderador, UPM y estrato
estimar(diseno, "hwise12_inseguro", por = "region")
```

## Tres maneras de recibir los datos

| Quiero | Código |
|----|----|
| Nombres y respuestas legibles | `leer_ensanut(2022)` |
| Nombres legibles, respuestas en números | `leer_ensanut(2022, codificar = FALSE)` |
| Lo más parecido al archivo del INSP | `leer_ensanut(2022, codificar = FALSE, nombres = "originales")` |

En la tercera sólo cambian tres cosas: las columnas van en minúsculas,
la UPM se llama siempre `upm` y se agregan las claves geográficas.

## Revisar y corregir

``` r

crudos <- leer_ensanut(2022, codificar = FALSE)
r <- revisar_datos(crudos)
r                                     # lista numerada de problemas
crudos <- corregir_datos(crudos)      # pregunta cuáles
ver_correcciones(crudos)              # qué cambió, para tu bitácora
```

## Hogares con personas

``` r

personas <- leer_ensanut(2022, "integrantes")
x <- unir_tablas(personas, hogares, columnas = "hwise12_inseguro")
estimar(disenar(x), "hwise12_inseguro", por = "sexo")   # porcentaje de personas
```

## Por estado

``` r

varios <- agregar_hwise(apilar_ensanut(2021:2024))
estimar(disenar(varios), "hwise12_inseguro", por = "estado")
comparar_ediciones(varios, "hwise12_inseguro")   # cambio de un año a otro
```

Los totales salen de un año promedio, porque el ponderador se divide
entre el número de años. El original queda en `ponde_f_anual`.

## Si el sitio del INSP no responde

Baja el archivo a mano (columna csv de la página de descargas) y dáselo:

``` r

leer_ensanut(2022, archivo = "hogar_ensanut2022_w.csv.csv.zip")
```
