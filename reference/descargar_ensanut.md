# Descargar una base de la ENSANUT

Baja el archivo del sitio del INSP y lo guarda, así que cada base se
descarga una sola vez. El sitio pide apretar un botón en una página
larga; la función lo encuentra por ti, aunque el INSP cambie el nombre
del archivo al corregirlo.

## Usage

``` r
descargar_ensanut(
  anio,
  tabla = "hogar",
  carpeta = NULL,
  otra_vez = FALSE,
  mensajes = TRUE
)
```

## Arguments

- anio:

  Año de la encuesta, de 2020 a 2025.

- tabla:

  Nombre corto de la tabla; ver
  [`ensanut_disponible()`](https://miguelmarrios.github.io/ensanutMX/reference/ensanut_disponible.md).

- carpeta:

  Dónde guardar. Por omisión, una carpeta de caché tuya.

- otra_vez:

  Si es `TRUE`, descarga aunque ya exista. Útil porque el INSP corrige
  sus bases de vez en cuando.

- mensajes:

  Si es `TRUE`, dice qué bajó.

## Value

La ruta del zip, de forma invisible. Trae la base y sus dos diccionarios
(variables y respuestas).

## References

Condiciones y documentación: <https://ensanut.insp.mx/>.

## Examples

``` r
if (FALSE) { # interactive()
descargar_ensanut(2022, "hogar")
}
```
