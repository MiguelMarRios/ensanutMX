# Tablas de la ENSANUT Continua

Qué bases publica el INSP cada año y con qué nombre corto pedirlas aquí.

## Usage

``` r
ensanut_disponible(anio = NULL)
```

## Arguments

- anio:

  Opcional: uno o varios años, de 2020 a 2025.

## Value

Un data frame con `anio`, `tabla`, `componente` y `descripcion`.

## Examples

``` r
ensanut_disponible(2022)
#>    anio                               tabla componente
#> 1  2022                               hogar      Salud
#> 2  2022                         integrantes      Salud
#> 3  2022                           bienestar      Salud
#> 4  2022                             menores      Salud
#> 5  2022                        adolescentes      Salud
#> 6  2022                             adultos      Salud
#> 7  2022                        utilizadores      Salud
#> 8  2022                       antropometria  Nutrición
#> 9  2022             frecuencia_preescolares  Nutrición
#> 10 2022   frecuencia_preescolares_alimentos  Nutrición
#> 11 2022   frecuencia_preescolares_tortillas  Nutrición
#> 12 2022 frecuencia_preescolares_suplementos  Nutrición
#> 13 2022                frecuencia_escolares  Nutrición
#> 14 2022      frecuencia_escolares_alimentos  Nutrición
#> 15 2022      frecuencia_escolares_tortillas  Nutrición
#> 16 2022    frecuencia_escolares_suplementos  Nutrición
#> 17 2022                  frecuencia_adultos  Nutrición
#> 18 2022        frecuencia_adultos_alimentos  Nutrición
#> 19 2022        frecuencia_adultos_tortillas  Nutrición
#> 20 2022      frecuencia_adultos_suplementos  Nutrición
#> 21 2022                                r24h  Nutrición
#> 22 2022                      r24h_alimentos  Nutrición
#> 23 2022                    r24h_descripcion  Nutrición
#> 24 2022                      r24h_obtencion  Nutrición
#> 25 2022                    r24h_suplementos  Nutrición
#> 26 2022                       r24h_revisita  Nutrición
#> 27 2022             r24h_revisita_alimentos  Nutrición
#> 28 2022           r24h_revisita_descripcion  Nutrición
#> 29 2022             r24h_revisita_obtencion  Nutrición
#> 30 2022           r24h_revisita_suplementos  Nutrición
#> 31 2022                           lactancia  Nutrición
#> 32 2022            actividad_fisica_menores  Nutrición
#> 33 2022            actividad_fisica_adultos  Nutrición
#> 34 2022                               plomo  Nutrición
#> 35 2022                        sangre_covid  Nutrición
#> 36 2022                      sangre_glucosa  Nutrición
#>                                                                                                                                                             descripcion
#> 1                                                                                                                     Cuestionario de hogar: Información sobre el hogar
#> 2                                                                                                               Cuestionario de hogar: Información sobre los residentes
#> 3                                                                                                                            Cuestionario de hogar: Indice de bienestar
#> 4                                                                                                                           Cuestionario de salud de niños (0 a 9 años)
#> 5                                                                                                                  Cuestionario de salud de adolescentes (10 a 19 años)
#> 6                                                                                                                      Cuestionario de salud de adultos (20 años o más)
#> 7                                                                                                                    Cuestionario de utilizadores de servicios de salud
#> 8                                                                                                                      Cuestionario de antropometría y tensión arterial
#> 9                                                                            Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en preescolares
#> 10                                        Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en preescolares: Frecuencia de consumo - Alimentos
#> 11                           Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en preescolares: Frecuencia de consumo - Complemento (tortilla)
#> 12                                      Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en preescolares: Frecuencia de consumo - Suplementos
#> 13                                                                              Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en escolares
#> 14                                           Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en escolares: Frecuencia de consumo - Alimentos
#> 15                              Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en escolares: Frecuencia de consumo - Complemento (tortilla)
#> 16                                         Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en escolares: Frecuencia de consumo - Suplementos
#> 17                                                 Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en adolescentes y adultos (12 años o más)
#> 18              Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en adolescentes y adultos (12 años o más): Frecuencia de consumo - Alimentos
#> 19 Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en adolescentes y adultos (12 años o más): Frecuencia de consumo - Complemento (tortilla)
#> 20            Cuestionarios de frecuencia de consumo de alimentos: Frecuencia de consumo en adolescentes y adultos (12 años o más): Frecuencia de consumo - Suplementos
#> 21                                                                                Cuestionario de recordatorio de 24 horas: Primera visita del recordatorio de 24 horas
#> 22                                          Cuestionario de recordatorio de 24 horas: Primera visita del recordatorio de 24 horas: Recordatorio de 24 horas - Alimentos
#> 23                       Cuestionario de recordatorio de 24 horas: Primera visita del recordatorio de 24 horas: Recordatorio de 24 horas - Descripción de los alimentos
#> 24                         Cuestionario de recordatorio de 24 horas: Primera visita del recordatorio de 24 horas: Recordatorio de 24 horas - Obtención de los alimentos
#> 25                                        Cuestionario de recordatorio de 24 horas: Primera visita del recordatorio de 24 horas: Recordatorio de 24 horas - Suplementos
#> 26                                                                                      Cuestionario de recordatorio de 24 horas: Revisita del recordatorio de 24 horas
#> 27                                                Cuestionario de recordatorio de 24 horas: Revisita del recordatorio de 24 horas: Recordatorio de 24 horas - Alimentos
#> 28                             Cuestionario de recordatorio de 24 horas: Revisita del recordatorio de 24 horas: Recordatorio de 24 horas - Descripción de los alimentos
#> 29                               Cuestionario de recordatorio de 24 horas: Revisita del recordatorio de 24 horas: Recordatorio de 24 horas - Obtención de los alimentos
#> 30                                              Cuestionario de recordatorio de 24 horas: Revisita del recordatorio de 24 horas: Recordatorio de 24 horas - Suplementos
#> 31                                                                                         Cuestionario de lactancia materna y prácticas de alimentación complementaria
#> 32                                                                                            Cuestionario de actividad física: Actividad física - Niños (10 a 14 años)
#> 33                                                                           Cuestionario de actividad física: Actividad física - Adolescente y adultos (15 años o más)
#> 34                                                                                Cuestionario de niveles de plomo en niños de 1 a 4 años de edad y mujeres embarazadas
#> 35                                                                                         Cuestionario formato de muestras sanguíneas: Muestras de sangre para covid19
#> 36                                                                                         Cuestionario formato de muestras sanguíneas: Muestras de sangre para glucosa
```
