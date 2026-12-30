# Buscar en todas las preguntas de la ENSANUT

Dice en qué tabla y en qué años se preguntó algo, sin descargar nada.
Sirve para planear un análisis antes de bajar las bases.

## Usage

``` r
buscar_ensanut(palabras, tabla = NULL, anio = NULL, mensajes = TRUE)
```

## Arguments

- palabras:

  Palabras a buscar en la pregunta o en su nombre, con o sin acentos.
  Deben aparecer todas.

- tabla, anio:

  Opcional: limita la búsqueda.

- mensajes:

  Si es `TRUE`, dice cuántas encontró.

## Value

Un data frame con `tabla`, `nombre`, `anios` y `pregunta` (la redacción
más reciente).

## Examples

``` r
buscar_ensanut("almacena tinaco")
#> ℹ 1 pregunta con "almacena tinaco".
#>   tabla          nombre       anios
#> 1 hogar almacena_tinaco 2022 a 2024
#>                                               pregunta
#> 1 ¿En esta vivienda el agua, se almacena en un tinaco?
buscar_ensanut("diabetes", tabla = "adultos")
#> ℹ 112 preguntas con "diabetes".
#>       tabla                                                 nombre       anios
#> 1   adultos                                diagnostico_prediabetes 2023 a 2025
#> 2   adultos                                   diagnostico_diabetes 2021 a 2025
#> 3   adultos                       tipo_diabetes_diagnostico_medico        2025
#> 4   adultos                                   edad_medico_diabetes 2021 a 2025
#> 5   adultos                 veces_acudio_medico_controlar_diabetes 2024 y 2025
#> 6   adultos                               ultima_consulta_diabetes 2021 a 2025
#> 7   adultos                         ultima_consulta_diabetes_meses 2021 a 2025
#> 8   adultos                         ultima_consulta_diabetes_anios 2021 a 2025
#> 9   adultos                           acudio_cuidado_surtir_receta        2025
#> 10  adultos                              acudio_cuidado_sentia_mal        2025
#> 11  adultos                      acudio_cuidado_control_enfermedad        2025
#> 12  adultos            acudio_cuidado_revisar_funcionando_requiere        2025
#> 13  adultos                         acudio_cuidado_cita_programada        2025
#> 14  adultos                                    acudio_cuidado_otro        2025
#> 15  adultos          ultima_atencion_invito_participar_grupo_mutua 2021 a 2025
#> 16  adultos        ultima_atencion_receto_insulina_diabetes_a0306l 2024 y 2025
#> 17  adultos                    veces_hospitalizado_debido_diabetes 2022 a 2025
#> 18  adultos                     pago_hospitalizado_debido_diabetes 2022 a 2025
#> 19  adultos                      paga_pastillas_insulina_controlar 2022 a 2025
#> 20  adultos                   razon_no_insulina_medico_no_aconsejo        2025
#> 21  adultos                razon_no_insulina_considero_no_necesito        2025
#> 22  adultos                           razon_no_insulina_sigo_dieta        2025
#> 23  adultos                 razon_no_insulina_sigo_plan_ejercicios        2025
#> 24  adultos                        razon_no_insulina_no_creo_hacen        2025
#> 25  adultos            razon_no_insulina_clinica_nunca_medicamento        2025
#> 26  adultos                     razon_no_insulina_no_tengo_comprar        2025
#> 27  adultos                                 razon_no_insulina_otro        2025
#> 28  adultos               diabetes_prevencion_toma_aspirina_diaria        2025
#> 29  adultos                      diabetes_prevencion_revision_pies        2025
#> 30  adultos                   diabetes_prevencion_microalbuminuria        2025
#> 31  adultos                   diabetes_prevencion_medicion_presion        2025
#> 32  adultos     diabetes_prevencion_aplicacion_influenza_neumococo        2025
#> 33  adultos  diabetes_prevencion_medicion_colesterol_trigliceridos        2025
#> 34  adultos diabetes_prevencion_disminuir_concentracion_colesterol        2025
#> 35  adultos   diabetes_prevencion_toma_medicamento_control_presion        2025
#> 36  adultos                         diabetes_prevencion_dejo_fumar        2025
#> 37  adultos                    diabetes_prevencion_revision_dental        2025
#> 38  adultos       diabetes_prevencion_recibio_educacion_enfermedad        2025
#> 39  adultos                 diabetes_prevencion_electrocardiograma        2025
#> 40  adultos            diabetes_prevencion_acude_grupo_ayuda_mutua        2025
#> 41  adultos                               diabetes_prevencion_otro        2025
#> 42  adultos          diabetes_prevencion_no_realiza_ninguna_medida        2025
#> 43  adultos    diabetes_prevencion_medicion_glucosa_sangre_capilar        2025
#> 44  adultos             diabetes_complicacion_ulceras_piernas_pies 2021 a 2025
#> 45  adultos            diabetes_complicacion_amputado_parte_cuerpo 2021 a 2025
#> 46  adultos                    diabetes_complicacion_perdido_vista 2021 a 2025
#> 47  adultos                         diabetes_complicacion_dialisis 2021 a 2025
#> 48  adultos          diabetes_complicacion_sufrido_infarto_corazon 2021 a 2025
#> 49  adultos                 diabetes_complicacion_infarto_cerebral 2021 a 2025
#> 50  adultos                    diabetes_complicacion_pie_diabetico 2021 a 2025
#> 51  adultos            diabetes_complicacion_sufrio_coma_diabetico 2021 a 2025
#> 52  adultos  diabetes_complicacion_bajado_punto_episodio_aparicion 2021 a 2025
#> 53  adultos             diabetes_complicacion_neuropatia_diabetica 2023 a 2025
#> 54  adultos            diabetes_complicacion_retinopatia_diabetica 2023 a 2025
#> 55  adultos                          prevencion_deteccion_diabetes 2023 a 2025
#> 56  adultos                         institucion_deteccion_diabetes 2021 a 2025
#> 57  adultos           presentaba_sintoma_prueba_deteccion_diabetes 2021 a 2025
#> 58  adultos                  entregaron_resultado_estudio_diabetes 2021 a 2025
#> 59  adultos                  diagnostico_resultado_dieron_diabetes        2025
#> 60  adultos        recibio_tratamiento_medico_diagnostico_diabetes 2023 a 2025
#> 61  adultos                 motivo_no_recibio_tratamiento_diabetes 2021 a 2025
#> 62  adultos      consultas_seguimiento_partir_diagnostico_diabetes 2023 a 2025
#> 63  adultos             acudio_profesional_cuidado_diabetes_resp_1        2024
#> 64  adultos             acudio_profesional_cuidado_diabetes_resp_2        2024
#> 65  adultos             acudio_profesional_cuidado_diabetes_resp_3        2024
#> 66  adultos             acudio_profesional_cuidado_diabetes_resp_4        2024
#> 67  adultos             acudio_profesional_cuidado_diabetes_resp_5        2024
#> 68  adultos             acudio_profesional_cuidado_diabetes_resp_6        2024
#> 69  adultos                 razon_no_usa_pastillas_insulina_resp_1 2023 y 2024
#> 70  adultos                 razon_no_usa_pastillas_insulina_resp_2 2023 y 2024
#> 71  adultos                 razon_no_usa_pastillas_insulina_resp_3 2023 y 2024
#> 72  adultos                 razon_no_usa_pastillas_insulina_resp_4 2023 y 2024
#> 73  adultos                 razon_no_usa_pastillas_insulina_resp_5 2023 y 2024
#> 74  adultos                 razon_no_usa_pastillas_insulina_resp_6 2023 y 2024
#> 75  adultos                 razon_no_usa_pastillas_insulina_resp_7 2023 y 2024
#> 76  adultos                 razon_no_usa_pastillas_insulina_resp_8 2023 y 2024
#> 77  adultos                             diabetes_prevencion_resp_1 2021 a 2024
#> 78  adultos                             diabetes_prevencion_resp_2 2021 a 2024
#> 79  adultos                             diabetes_prevencion_resp_3 2021 a 2024
#> 80  adultos                             diabetes_prevencion_resp_4 2021 a 2024
#> 81  adultos                             diabetes_prevencion_resp_5 2021 a 2024
#> 82  adultos                             diabetes_prevencion_resp_6 2021 a 2024
#> 83  adultos                             diabetes_prevencion_resp_7 2021 a 2024
#> 84  adultos                             diabetes_prevencion_resp_8 2021 a 2024
#> 85  adultos                             diabetes_prevencion_resp_9 2021 a 2024
#> 86  adultos                            diabetes_prevencion_resp_10 2021 a 2024
#> 87  adultos                            diabetes_prevencion_resp_11 2021 a 2024
#> 88  adultos                            diabetes_prevencion_resp_12 2021 a 2024
#> 89  adultos                            diabetes_prevencion_resp_13 2021 a 2024
#> 90  adultos                            diabetes_prevencion_resp_14 2021 a 2024
#> 91  adultos                            diabetes_prevencion_resp_15 2021 a 2024
#> 92  adultos                            diabetes_prevencion_resp_16 2021 a 2024
#> 93  adultos                            diabetes_prevencion_resp_17 2021 a 2024
#> 94  adultos                            diabetes_prevencion_resp_18 2021 a 2024
#> 95  adultos                            diabetes_prevencion_resp_19 2021 a 2024
#> 96  adultos                            diabetes_prevencion_resp_20 2021 a 2024
#> 97  adultos                            diabetes_prevencion_resp_21 2021 a 2024
#> 98  adultos                            diabetes_prevencion_resp_22 2021 a 2024
#> 99  adultos                      padre_diabetes_azucar_alta_sangre 2021 a 2024
#> 100 adultos                      madre_diabetes_azucar_alta_sangre 2021 a 2024
#> 101 adultos                    hermano_diabetes_azucar_alta_sangre 2021 a 2024
#> 102 adultos                            diagnostico_dieron_diabetes 2021 a 2024
#> 103 adultos          veces_frec_acudio_controlar_diabetes_a0303num 2021 a 2023
#> 104 adultos                    acudio_profesional_cuidado_diabetes        2023
#> 105 adultos                   acudio_cuidado_principal_motivo_cual        2023
#> 106 adultos               ultima_atencion_receto_insulina_diabetes        2023
#> 107 adultos                               diabetes_prevencion_cual 2021 y 2022
#> 108 adultos                diabetes_complicacion_disminuido_vision 2021 y 2022
#> 109 adultos                  acudio_controlar_hipertension_control        2022
#> 110 adultos                                     deteccion_diabetes 2021 y 2022
#> 111 adultos                           recibio_tratamiento_diabetes 2021 y 2022
#> 112 adultos                   veces_frec_acudio_controlar_diabetes        2021
#>                                                                                                                                                                                                                                        pregunta
#> 1                                                                                                                                                                                     3.A ¿Algún médico le ha dicho que tiene/tuvo prediabetes?
#> 2                                                                                                                                                             3.1 ¿Algún médico le ha dicho que tiene diabetes (o alta el azúcar en la sangre)?
#> 3                                                                                                                                                                              3.1a ¿Cuál fue el tipo de diabetes que le diagnóstico el médico?
#> 4                                                                                                                                        3.2 ¿Qué edad tenía usted cuando el médico le dijo que tenía diabetes (o alta el azúcar en la sangre)?
#> 5                                                                                                        En los últimos 12 meses, ¿cuántas veces acudió al médico para controlar su diabetes (sin contar las visitas al servicio de urgencias)?
#> 6                                                                                                                            ¿Hace cuánto tiempo fue la última ocasión en la que acudió con un profesional de la salud para tratar su diabetes?
#> 7                                                                                                                      ¿Hace cuánto tiempo fue la última ocasión en la que acudió con un profesional de la salud para tratar su diabetes MESES?
#> 8                                                                                                                       ¿Hace cuánto tiempo fue la última ocasión en la que acudió con un profesional de la salud para tratar su diabetes AÑOS?
#> 9                                                                                          A0304B La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo? ,Para surtir su receta
#> 10                                                                                          A0304B La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo? ,Porque se sentía mal
#> 11                                                                              A0304B La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo? ,Para el control de su enfermedad
#> 12                                    A0304B La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo? ,Para revisar que el tratamiento está funcionando o requiere modificaciones
#> 13                                                                               A0304B La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo? ,Porque tenía la cita programada
#> 14                                                                                            A0304B La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo? ,Otro (especifique)
#> 15                                                                                                                  En esa última ocasión, ¿alguna persona lo invitó a participar en algún Grupo de ayuda mutua para el control de su diabetes?
#> 16                                                                                                                                              En esa última ocasión, ¿alguna persona le recetó algún medicamento o insulina para la diabetes?
#> 17                                                                        En los últimos 12 meses, ¿cuántas veces estuvo hospitalizado(a) debido a su diabetes (descontrol de su azúcar, infecciones, problemas en el pie o en la circulación)?
#> 18                                                                                                                                                                 ¿Cuánto pagó la última vez que estuvo hospitalizado(a) debido a su diabetes?
#> 19                                                                                                                                Normalmente, ¿cuánto paga por sus pastillas y/o tratamiento de insulina para controlar su diabetes en un mes?
#> 20                                                                                                                                       A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,El doctor no me aconsejó
#> 21                                                                                                                                   A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,Considero que no lo necesito
#> 22                                                                                                                                                 A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,Sigo una dieta
#> 23                                                                                                                                     A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,Sigo un plan de ejercicios
#> 24                                                                                                                      A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,No creo en los medicamentos/ me hacen mal
#> 25                                                                                                                          A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,La clínica nunca tiene mi medicamento
#> 26                                                                                                                   A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,No tengo dinero para comprar los medicamento
#> 27                                                                                                                                                           A0314A Por qué razón no usa pastillas o insulina para controlar su diabetes? ,Otro
#> 28                                                                                                      A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Toma una aspirina diaria.
#> 29                                                                                                              A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Revisión de pies.
#> 30                                                                       A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Microalbuminuria (con recolección de orina de 24 horas).
#> 31                                                                                               A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Medición de la presión arterial.
#> 32                                                                              A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Aplicación de vacuna contra influenza o neumococo
#> 33                                                                                   A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Medición del colesterol y los triglicéridos.
#> 34  A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Toma un medicamento para disminuir la concentración de colesterol (pravastatina, atorvastatina, simvastatina, rosuvastatina).
#> 35                         A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Toma un medicamento para el control de su presión arterial (enalapril, captopril, tenormin diurético).
#> 36                                                                                                                 A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Dejó de fumar.
#> 37                                                                                                               A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Revisión dental.
#> 38                                                                                         A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Recibió educación sobre su enfermedad.
#> 39                                                                                                            A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Electrocardiograma.
#> 40                                                                                            A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Acude a algún grupo de ayuda mutua.
#> 41                                                                                                                          A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Otro.
#> 42                                                                                          A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,No realiza ninguna medida preventiva.
#> 43                                                                                  A0315 Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? ,Medición de glucosa en sangre capilar en casa
#> 44                                                                                                                                                                                   ¿Debido a la diabetes ha tenido úlceras en piernas o pies?
#> 45                                                                                                                                                                               ¿Debido a la diabetes le han amputado alguna parte del cuerpo?
#> 46                                                                                                                                                                                                   ¿Debido a la diabetes ha perdido la vista?
#> 47                                                                                                                                                                                                 ¿Debido a la diabetes le han hecho diálisis?
#> 48                                                                                                                                                                                   ¿Debido a la diabetes ha sufrido de un infarto al corazón?
#> 49                                                                                                                                                                                         ¿Debido a la diabetes ha tenido un infarto cerebral?
#> 50                                                                                                                                                                                               ¿Debido a la diabetes ha tenido pie diabético?
#> 51                                                                                                                                                                                           ¿Debido a la diabetes sufrió de un coma diabético?
#> 52                    ¿Debido a la diabetes se le ha bajado el azúcar hasta el punto de tener un episodio de aparición súbita de sudoración, confusión o pérdida de conocimiento, que requirió ayuda de una tercera persona para su resolución?
#> 53                                                                                                                                                                           ¿Debido a la diabetes le han dicho que tiene neuropatía diabética?
#> 54                                                                                                                                                                          ¿Debido a la diabetes le han dicho que tiene retinopatía diabética?
#> 55                                                                                                                          A1001G Durante los últimos 12 meses, un médico u otro profesional de la salud le realizó… g) detección de diabetes?
#> 56                                                                                                                                                                                               A1002G ¿En qué institución le dieron servicio?
#> 57                                                                                                                                                            A1003G ¿Presentaba algún síntoma por el que le realizaron la prueba de detección?
#> 58                                                                                                                                                                                              A1004G ¿Le entregaron el resultado del estudio?
#> 59                                                                                                                                                                                               A1005G ¿Qué diagnóstico o resultado le dieron?
#> 60                                                                                                                                                                        A1006G ¿Recibió tratamiento médico para este diagnóstico o resultado?
#> 61                                                                                                                                                                                  A1007G ¿Cuál es la causa por la que no recibió tratamiento?
#> 62                                                                                                                                        A1008G ¿Ha tenido consultas de seguimiento a partir de su diagnóstico, resultado o de su tratamiento?
#> 63                                                                                                                  3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo?
#> 64                                                                                                                  3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo?
#> 65                                                                                                                  3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo?
#> 66                                                                                                                  3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo?
#> 67                                                                                                                  3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo?
#> 68                                                                                                                  3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo?
#> 69                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 70                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 71                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 72                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 73                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 74                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 75                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 76                                                                                                                                                                  3.14a Por qué razón no usa pastillas o insulina para controlar su diabetes?
#> 77                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 78                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 79                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 80                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 81                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 82                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 83                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 84                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 85                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 86                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 87                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 88                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 89                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 90                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 91                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 92                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 93                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 94                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 95                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 96                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 97                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 98                                                                                                                                       Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año?
#> 99                                                                                                                                                                                  ¿Su PADRE tiene o tuvo diabetes o azúcar alta en la sangre?
#> 100                                                                                                                                                                                 ¿Su MADRE tiene o tuvo diabetes o azúcar alta en la sangre?
#> 101                                                                                                                                                                            ¿Su HERMANO(A) tiene o tuvo diabetes o azúcar alta en la sangre?
#> 102                                                                                                                                                                                                          A1005G ¿Qué diagnóstico le dieron?
#> 103                                                                                                      En los últimos 12 meses, ¿cuántas veces y con qué frecuencia acudió al médico para controlar su diabetes (o azúcar alta en la sangre)?
#> 104                                                                                                                 3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo?
#> 105                                                                                                     3.4b La última vez que acudió con el profesional de la salud para el cuidado de su diabetes, ¿cuál fue el principal motivo? Especifique
#> 106                                                                                                      En esa última ocasión, en el lugar en donde lo(a) atendieron, ¿alguna persona le recetó algún medicamento o insulina para la diabetes?
#> 107                                                                                                                          Debido a la diabetes, ¿qué medidas preventivas ha seguido para evitar complicaciones en el último año? Especifique
#> 108                                                                                                                                                                                           ¿Debido a la diabetes le ha disminuido la visión?
#> 109                                                                                                                                 ¿La última vez que acudió al médico para controlar su hipertensión también fue para control de su diabetes?
#> 110                                                                                                                                                                                                            A1001G g) detección de diabetes?
#> 111                                                                                                                                                                                                                A1006G ¿Recibió tratamiento?
#> 112                                                                                                      En los últimos 12 meses, ¿cuántas veces y con qué frecuencia acudió al médico para controlar su diabetes (o azúcar alta en la sangre)?
```
