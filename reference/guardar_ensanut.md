# Guardar la ENSANUT limpia para usarla en otro programa

Escribe un CSV que Excel abre bien (UTF-8 con acentos, coma y punto
decimal), con los nombres y respuestas que se entienden, y junto a él su
diccionario. Lo que pasa en R queda igual en el archivo.

## Usage

``` r
guardar_ensanut(datos, archivo, mensajes = TRUE)
```

## Arguments

- datos:

  Tabla de
  [`leer_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/leer_ensanut.md)
  o
  [`apilar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/apilar_ensanut.md).

- archivo:

  Nombre del archivo, terminado en `.csv`.

- mensajes:

  Si es `TRUE`, dice qué guardó.

## Value

Las rutas de los archivos, de forma invisible.

## Details

Excel quita el cero inicial de claves como `01001` al abrir un CSV: si
las vas a usar ahí, impórtalas como texto.

## Examples

``` r
if (FALSE) { # interactive()
guardar_ensanut(leer_ensanut(2022), file.path(tempdir(), "hogares.csv"))
}
```
