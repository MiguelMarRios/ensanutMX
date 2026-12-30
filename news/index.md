# Changelog

## ensanutMX 0.1.3

- Cambia la licencia de MIT a AGPL-3. Para productos cerrados hay
  licencia comercial con el autor, y los nombres y logos no van
  incluidos: ver COMERCIAL.md.

## ensanutMX 0.1.2

- Al leer un archivo propio separado por comas, “1,250.4” se entiende
  como mil doscientos cincuenta. En los separados por punto y coma, la
  coma sigue siendo decimal.

## ensanutMX 0.1.1

- El nombre lleva MX en mayúsculas: ahora es
  [`library(ensanutMX)`](https://github.com/MiguelMarRios/ensanutMX),
  antes [`library(ensanutmx)`](https://rdrr.io/r/base/library.html). Las
  funciones son las mismas.
- Usa hwiseMX, el nuevo nombre de aguamx.
- Logo nuevo.

## ensanutMX 0.1.0

- Nombres claros para todas las preguntas de todas las tablas, de 2020 a
  2025.
- [`buscar_ensanut()`](https://miguelmarrios.github.io/ensanutMX/reference/buscar_ensanut.md)
  dice en qué tabla y años se preguntó algo.
  [`menciono()`](https://miguelmarrios.github.io/ensanutMX/reference/menciono.md)
  busca en las preguntas de varias respuestas.
- Primera versión: descarga, lectura con nombres y respuestas legibles,
  revisión de errores, escala HWISE, varios años juntos y exportación a
  CSV con su diccionario.
