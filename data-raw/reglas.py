# (patrón al inicio del texto limpio, prefijo). El resto del texto da el final del nombre.
RG=r'''
de que material es la mayor parte del?( la| las| los)?|material
cuantas personas viven normalmente en|personas_viven
en los ultimos tres meses, por falta de dinero u otros recursos, alguna vez usted o algun adulto en su hogar|alimentos_adulto
en los ultimos tres meses, por falta de dinero u otros recursos, alguna vez algun menor de 18 anos en su hogar|alimentos_menor
en los ultimos tres meses, por falta de dinero u otros recursos, alguna vez (usted|en su hogar)?|alimentos_hogar
usted o algun integrante de su hogar tiene estufa de|tiene_estufa
gastos no alimentario, mensual.*|gasto_mensual_informante
gastos no alimentario, trimestral.*|gasto_trimestral_informante
gastos no alimentario, semestral.*|gasto_semestral_informante
gastos en alimentos, ultimos 7 dias.*|gasto_alimentos_informante
gastos .*anual.*|gasto_anual_informante
(durante el (periodo|tiempo) de confinamiento[^,)]*\)?( debido a covid-19)?,?|del 1 de junio a la fecha)( \(?usted/nombre\)?)?|confinamiento
durante el confinamiento de covid-19 \([^)]*\), cuantos miembros del hogar|confinamiento_miembros
en comparacion con su consumo habitual antes de la (contingencia|pandemia) por covid-19,? ?(durante el periodo de confinamiento|considera que el consumo)?|consumo_pandemia
a causa del covid-19 \(coronavirus\),? ?(en su hogar)?( cuantos miembros de su hogar)?|covid_hogar
para el regreso a clases, las autoridades o maestros|escuela_regreso
en su hogar, como medida de proteccion personal dotaron por su cuenta a los escolares de|escolares_dotaron
si compara la situacion actual con el inicio de la pandemia a inicios del 2020, cuantos miembros|pandemia_miembros
de enero a la fecha cuantos miembros del hogar toman clases en|miembros_clases
en su lugar de trabajo las personas|trabajo_personas
en el transporte publico las personas|transporte_personas
(\(nombre\)|usted)? ?recibe o puede recibir por su trabajo|prestacion
(en|durante) los ultimos 12 meses, (\(nombre\) )?recibio( apoyo del programa)?|programa
con el dinero que recibe \(nombre\) de este programa, en que pueden gastar( ahora)? usted y su familia( que antes no podian)?|programa_gasto
como ha mejorado la vida de \(nombre\) y su familia( ha mejorado)? a raiz de que recibe este dinero|programa_mejora
(en )?que aspecto de la vida de \(nombre\) y su familia( que)? hay?a? mejorado a raiz de que recibe este dinero|programa_aspecto
(\(usted/nombre\) )?tiene derecho o acceso a servicios medicos|afiliacion
en su vida diaria,? \(nombre\),? cuanta dificultad tiene para|dificultad
que tanta dificultad (tiene|tienes) para|dificultad
(tiene|tienes)( \(nombre\))? (mucha )?dificultad(es)? para|dificultad
en comparacion con (los ninos/as|las personas) de (la misma|tu misma|su misma) edad,? (tiene \(nombre\)|tienes|tiene)( mas)? dificultad(es)? para|dificultad_comparada
c?uando( \(nombre\)| usted)? (no usas?|no utilizas?)( el| su| tu| sus| tus)?( aparato)?( ni recibes? ayuda)?,?( (tiene|tienes)( \(nombre\))? dificultad(es)? para)?|dificultad_sin_apoyo
c?uando( \(nombre\)| usted)? (usas?|utilizas?)( el| su| tu| sus| tus)?( aparato o recibes? ayuda)?,?( (tiene|tienes)( \(nombre\))? dificultad(es)? para)?|dificultad_con_apoyo
me gustaria saber con que frecuencia (se muestra|te muestras)( \(nombre\))? muy|frec_muy
\(nombre\) tiene algun problema o condicion mental como|condicion_mental
este tiempo o cuidados para \(nombre\) si pudiera lo complementarian con|cuidado_complemento
esta vivienda requiere que le realicen alguna adaptacion para personas con discapacidad como|adaptacion
en este hogar contratan|contratan
por que motivos? \(usted/nombre\) no busco atencion|motivo_no_busco_atencion
por que motivos? \(usted/nombre\) no fue atendido(\(a\))?|motivo_no_atendido
la atencion que busco \(usted/nombre\) requirio|atencion_requirio
que otra atencion recibio para este problema|otra_atencion
(cuando|quien es|que vacuna) (se )?(la |le )?(la )?pusieron ?(la)?|vacuna_covid
cuando \(usted/nombre\) presento|sintoma
cuando usted \(la mama\) estaba embarazada de \(nombre\),? ?(quien y cuantas veces la reviso durante el embarazo)?|embarazo_reviso
durante el embarazo o la atencion del parto de \(nombre\), algun personal de salud le hablo sobre( la| el| los| las)?|embarazo_le_hablaron
durante el embarazo o postparto, algun personal de salud le dio algun suplemento de…?( tabletas)?|embarazo_suplemento
en alguna consulta del nino sano, en otra consulta, en un taller o platica comunitaria, algun personal de salud( le)?|nino_sano_orientacion
que tipo de informacion le dieron( le)?|nino_sano_informacion
como parte de la consulta del nino sano, o en otra consulta, le realizaron las siguientes pruebas a \(nombre\), al menos una vez( le realizaron)?( prueba)?|nino_sano_prueba
como parte de la consulta del nino sano, o en otra|nino_sano
cuando fue la ultima vez que llevo a \(nombre\) a consulta del nino sano|nino_sano_ultima_consulta
quisiera saber cuales son las cosas con las que \(nombre\) juega cuando esta en casa. juega con:?|juega_con
cuantos dias en la ultima semana dejo a \(nombre\):?|dias_dejo_nino
quien participo en esta actividad con \(nombre\)|participo
\(nombre\) puede|nino_puede
cual es la razon por la que \(nombre\) no va a una institucion de (cuidado o educacion|educacion formal) para la primera infancia|motivo_no_guarderia
que tipo de dano (tuvo \(nombre\)|tuviste|tuvo) en( \(lea[^)]*\)…?)?|dano_en
ahora que \(nombre\) ha tenido \(o tuvo\) diarrea,? ?(a quien le ha pedido \(o pidio\) ayuda( a un \(a\)[ .]*)?)?|diarrea_ayuda
ahora que \(nombre\) ha tenido \(o tuvo\) gripa, catarro, anginas, tos, bronquitis o dolor de oidos,? ?(a quien le ha pedido \(o pidio\) ayuda( a un \(a\)[ .]*)?)?|respiratoria_ayuda
que \(otros\) liquidos le ha dado \(o dio\) a \(nombre\) durante la diarrea|diarrea_liquido
que le dio a \(nombre\) durante su enfermedad diarreica|diarrea_le_dio
que molestias debe tener \(nombre\) cuando tiene diarrea para que usted lo/la lleve al medico|diarrea_alarma
que molestias debe tener \(nombre\) cuando tiene gripa.*lleve inmediatamente al medico|respiratoria_alarma
que molestias debe tener \(nombre\) cuando tiene gripa[^?]*?al medico|respiratoria_alarma
(cuales son )?los sintomas de deshidratacion|deshidratacion_sintoma
que medicamentos? tomo \(nombre\)|medicamento
a que institucion de salud pertenece el \(la\) \(mencione[^)]*\) que atendio a \(nombre\)|institucion_atendio
(en los ultimos 12 meses, )?en el lugar donde (acudio a vacunar a \(nombre\)|acudiste a vacunarte|acudio a vacunarse),? alguien del personal de salud (le|te) dijo que no (le|te) podian aplicar la vacuna|vacuna_negada
que vacunas? fue(ron)? la que no (le|te) aplicaron|vacuna_no_aplicada
(le|te) han aplicado la vacuna contra|vacuna
pentavalente acelular dpat\+vpi\+hib( \([^)]*\))?|vacuna_pentavalente
hexavalente dpat\+vpi\+hib( \([^)]*\))?( inyectada)?|vacuna_hexavalente
hepatitis b( \([^)]*\))?|vacuna_hepatitis_b
dpt \([^)]*\)|vacuna_dpt
rotavirus \(rotateq \(rv5\)\)( \([^)]*\))?|vacuna_rotavirus_rv5
rotavirus( \([^)]*\))?|vacuna_rotavirus
neumococica conjugada( \([^)]*\))?|vacuna_neumococica
neumococica polisacarida|vacuna_neumo_polisacarida
influenza estacional( \([^)]*\))?|vacuna_influenza
influenza|vacuna_influenza
srp? \(sarampion(, | y )rubeola( y parotiditis)?\)( triple viral)?|vacuna_sarampion
sarampion y rubeola \(sr\)|vacuna_sr
sabin( \([^)]*\))?|vacuna_sabin
bcg( \([^)]*\))?|vacuna_bcg
otras vacunas( otra vacuna)?|vacuna_otra
td \([^)]*\)|vacuna_td
tdpa( \([^)]*\))?|vacuna_tdpa
vph \([^)]*\)|vacuna_vph
en promedio,? cuantos (cigarros|cigarrillos) (fuma|fumas|fumaba|fumabas)( actualmente)?|cigarrillos_fuma
con que frecuencia en los ultimos 3 meses (has|ha)|frec_3m
con que frecuencia (tomas o has tomado|toma o ha tomado)|frec_toma
durante la ultima semana( te| se)?|semana
(alguna vez )?(algun|un) medico (le|te) ha dicho que (tienes?|padeces?|tiene o ha tenido)( de)?|diagnostico
le ha dicho el medico que usted tiene \(o tuvo\)|diagnostico
alguna vez un medico le ha diagnosticado[ .]*|diagnostico
alguna vez algun medico (le|te) ha dicho que (tienes?|padeces?)( de)?|diagnostico
(debido a la diabetes,? )?que medidas preventivas ha seguido para evitar complicaciones en el ultimo ano|diabetes_prevencion
debido a la diabetes( le han?| ha)?( dicho que tiene| tenido)?|diabetes_complicacion
debido a la hipertension( le ha| ha)?( tenido| sufrido)?|hipertension_complicacion
(actualmente, )?(mencione las acciones que actualmente|que acciones) toma para el control (de los?|del|de la|de su)?|control
el tipo de tratamiento que tiene para su enfermedad renal es|renal_tratamiento
la primera vez que (tuvo|tuviste) relaciones sexuales,? que hicieron o( que)? usaron (tu|usted) o (tu|su) pareja para evitar un( embarazo)?( o una infeccion de transmision sexual)?|primera_relacion_uso
en (su|la) ultima relacion sexual, que (hicieron|utilizaron) (tu|usted) o (tu|su) pareja para evitar un( embarazo)?( o una infeccion de transmision sexual)?|ultima_relacion_uso
de cual ?\(es\) metodos? ?(\(s\))? has oido hablar|conoce_metodo
que informacion o atencion buscaste|busco_informacion
de estos embarazos cuantos han sido|embarazos
durante el embarazo,? ?(cuando visito al medico, enfermera o algun otro personal de salud, se le realizo algo de lo siguiente al menos una vez|cuando visitaste al medico, enfermera\(o\) o algun otro personal de salud, te realizaron alguna de las siguientes acciones al menos una vez…?)( le| te)?|embarazo_atencion
durante el embarazo,? te|embarazo_atencion
en la primera semana despues del parto de su ultimo\(a\) hijo\(a\) algun profesional de la salud le( dio informacion sobre| hablo sobre)?|posparto
algunas mujeres experimentan sintomas relacionados con la menopausia.*con mayor frecuencia|menopausia
en esa ultima ocasion,?( en el lugar en donde lo\(a\) atendieron,?)?( alguna persona)?|ultima_atencion
hace cuanto tiempo fue la ultima ocasion en la que acudio con un profesional de la salud para tratar|ultima_consulta
hace cuanto tiempo|hace
aproximadamente, por el uso del oxigeno en casa…?( [ab]\))?|oxigeno_casa
ahora le medire su oxigenacion|oxigenacion
ahora voy a pesar a \(nombre\)|peso
ahora voy a medir la estatura de \(nombre\)|estatura
ahora voy a medir la cintura de \(nombre\)|cintura
ahora voy a tomar la tension arterial de \(nombre\)|tension
en los primeros tres dias despues del nacimiento de \(nombre\), le dio algo de beber, aparte de su?|recien_nacido_dio
en cualquier momento de ayer o de anoche le dio a \(nombre\)[ .…]*|ayer_dio
en el dia de ayer, cuantas veces le dio a \(nombre\)|ayer_veces
de estos ultimos 12 meses cual\(es\) fue(ron)? la\(s\) actividad\(es\) fisica\(s\) en las que participaste( \([^)]*\))?|deporte
en un dia entre semana, cuantas horas de lunes a viernes pasa frente a una pantalla,?|pantalla_entresemana
en un dia de fin de semana, cuantas horas pasa frente a una pantalla,?|pantalla_finsemana
que estaba haciendo mientras estaba|actividad_mientras
en los ultimos tres meses usted o alguien en su hogar ha trabajado en alguno de los siguientes oficios|oficio_plomo
por que motivos no se/te atendio/atendiste en el|motivo_no_atendio
por que motivos? se atendio en este lugar|motivo_eligio_lugar
en que y cuanto gasto/gastaste( en)?|gasto
aproximadamente, cuanto tiempo tardo(/tardaste)? en llegar al lugar en donde le(/te)? atendieron|traslado
una vez en el lugar de atencion, cuanto tiempo aproximadamente tuvo(/tuviste)? que esperar para que lo[^ ]* ?(/te)? ?(atendieran)?|espera
cuanto tiempo duro la consulta|consulta_duracion
que tendria que cumplirse para que usted/tu\(nombre\) acudiera\(s\) al|condicion_acudir
donde se realizo los examenes de laboratorio.*solicitaron|estudios_lugar
a cual de los sellos de advertencia, le da mayor importancia en la decision de compra de los pr[^,]*|sello_importa
(que|de las siguientes opciones que le voy a mencionar, que) beneficios considera que le puede proporcionar el programa de salud casa por casa|beneficio_programa
en la primera visita, el personal de salud \([^)]*\) en su domicilio le/te reviso|visita_reviso
por que razon no toma pastillas para controlar su presion arterial|hipertension_no_toma
que tratamiento le dieron|tratamiento
(casi todo el mundo toma medicamentos y sustancias por varias razones. )?me podrias? decir si ha(s)? tomado, usado,? (o )?probado[ .…]*( [a-z]\))?|sustancia_probo
en los ultimos 12 meses ha(s)? usu?ado( [a-z]\))?|sustancia_12m
que edad (tenia|tenias) cuando (uso|usaste) .*? por pri\w+ vez( [a-z]\))?|sustancia_edad
(cuantas veces|que tan seguido|con que frecuencia) (en (su|tu) vida )?(has? )?(usado|usaste|uso) \(mencione[^)]*\)[^)]*?( [a-z]\))|sustancia_veces
(en los ultimos 12 meses,? )?has? usado \(mencione[^)]*\)[^)]*?( [a-z]\))|sustancia_12m
durante los ultimos 12 meses, un medico u otro profesional de la salud le realizo[ .…]*[a-z](\.?\d)?\)|prevencion
algun profesional de la salud te dio informacion sobre[ .…]*|informacion
donde estaba durante( la| el)?|lugar
cuanto dinero recibio \(nombre\)( en total)? por( el)?( programa)?|programa_monto
tiene alguna dificultad[ .…]*( para)?|dificultad
cerca de su casa hay[^:]*:?|cerca
con las siguientes aseveraciones:?|opinion
en el ultimo mes (te )?|ultimo_mes
gastos (no )?alimentarios?, (mensual|trimestral|semestral|anual).*?mencionar|gastos_informante
llega agua entubada a su vivienda,?( el dia)?|agua
en esta vivienda el agua, se almacena( en( un| una)?)?|almacena
el agua que se usa para beber en este hogar, (se|le)|agua_beber
cual es la principal fuente de agua que los miembros de su hogar usan para|agua_fuente
usted o alguien de la vivienda tiene|tiene
usted o algun integrante de su hogar tiene|tiene
(en|durante) las ultimas 4 semanas, con que frecuencia|frec_4sem
'''.strip().split('\n')
