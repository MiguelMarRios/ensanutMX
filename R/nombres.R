# nombre claro -> expresión que reconoce la pregunta (sin acentos y en minúsculas)
patrones <- list(
  hogar = c(
    techo = "material es la mayor parte del techo", paredes = "material es la mayor parte de las paredes", piso = "material es la mayor parte del piso",
    cuartos_dormir = "cuantos cuartos se usan para dormir", cuartos_total = "en total, ?cuantos cuartos tiene", cuarto_cocina = "tiene un cuarto ?\\(espacio\\) para cocinar",
    cocina_dormitorio = "donde cocinan, tambien duermen", combustible_cocina = "combustible que mas usan para cocinar", estufa = "tipo de estufa utilizan",
    electricidad = "hay luz electrica", agua_entubada = "^esta vivienda tiene agua entubada", agua_entubada_origen = "agua entubada que llega a su vivienda viene",
    agua_sin_tuberia = "entonces, ?el agua que usan en esta vivienda", drenaje = "tiene drenaje o desague", sanitario = "^el servicio sanitario",
    sanitario_compartido = "servicio sanitario lo comparten", basura = "la basura de esta vivienda", tenencia_vivienda = "^esta vivienda[ .]*$",
    personas_vivienda = "cuantas personas viven normalmente en esta vivienda", personas_hogar = "cuantas personas viven normalmente en este hogar",
    ingreso_hogar = "cuanto dinero ganan regularmente todos", calentador_agua = "tiene +calentador de agua", tinaco = "tiene +tinaco", cisterna = "tiene +cisterna o aljibe",
    medidor_luz = "tiene +medidor de luz", aire_acondicionado = "tiene +aire acondicionado", automovil = "tiene +(un )?automovil", camioneta = "tiene +camioneta",
    motocicleta = "tiene +motocicleta", television = "tiene +television", tv_paga = "tiene +servicio de tv de paga", radio = "tiene +radio", computadora = "tiene +computadora",
    celular = "tiene +telefono celular", internet = "tiene +servicio de internet", refrigerador = "tiene +refrigerador", estufa_gas = "tiene +estufa de gas",
    lavadora = "tiene +lavadora", microondas = "tiene +horno de microondas",
    hwise_preocupacion = "frecuencia usted o alguien en su hogar se preocupo de no tener suficiente agua", hwise_interrupcion = "frecuencia se ha interrumpido o disminuido el suministro",
    hwise_ropa = "suficiente agua en el hogar para lavar la ropa", hwise_planes = "tuvo que cambiar sus horarios", hwise_comida = "cambiar lo que iba a comer porque habia problemas con el agua",
    hwise_manos = "no pudo lavarse las manos despues", hwise_cuerpo = "no pudo banarse porque no habia suficiente agua", hwise_beber = "no hubo suficiente agua para beber",
    hwise_enojo = "se sintio molesto\\(a\\) por alguna situacion referente al agua", hwise_dormir = "se durmio con sed", hwise_sin_agua = "frecuencia (no )?hubo en su hogar agua",
    hwise_verguenza = "sintio verguenza o rechazo",
    agua_encargada = "encargada de organizar el agua", agua_frecuencia = "ultimas 4 semanas, ?con que frecuencia llego agua entubada", agua_horas_dia = "en promedio, ?durante cuantas horas al dia llego el agua", agua_escasez_meses = "sobre la escasez del agua|piense en la temporada en que llego menos",
    agua_escasez_duracion = "cuanto tiempo duro la temporada de (mayor )?escasez", agua_escasez_frecuencia = "temporada de escasez, ?con que frecuencia llego agua",
    agua_lunes = "agua entubada a su vivienda el dia lunes", agua_martes = "agua entubada a su vivienda el dia martes", agua_miercoles = "agua entubada a su vivienda el dia miercoles",
    agua_jueves = "agua entubada a su vivienda el dia jueves", agua_viernes = "agua entubada a su vivienda el dia viernes", agua_sabado = "agua entubada a su vivienda el dia sabado",
    agua_domingo = "agua entubada a su vivienda el dia domingo", almacena_agua = "en esta vivienda el agua, ?se almacena$", almacena_cisterna = "se almacena en una cisterna",
    almacena_tinaco = "se almacena en un tinaco", almacena_cubeta_con_tapa = "se almacena en una cubeta.* con tapa", almacena_cubeta_sin_tapa = "se almacena en una cubeta.* sin tapa",
    almacena_otro = "usan otro tipo de almacenamiento", agua_filtran = "se usa para beber en este hogar, ?se filtra", agua_hierven = "se usa para beber en este hogar, ?se hierve",
    agua_fuente_beber = "principal fuente de agua que los miembros.*(beber|tomar)", agua_fuente_cocinar = "principal fuente de agua que los miembros.*cocinar"),
  integrantes = c(
    parentesco = "que es (\\(nombre\\)|nombre).* jefe", sexo = "^sexo$", edad = "^edad$", edad_meses = "^meses$", lengua_indigena = "habla alguna lengua indigena",
    habla_espanol = "habla tambien espanol", asiste_escuela = "^\\(?nombre\\)? asiste actualmente a la escuela$", escuela_tipo = "escuela a la que asiste", escolaridad_nivel = "ultimo ano [oy] grado que aprobo.*nivel$",
    escolaridad_grado = "ultimo ano [oy] grado que aprobo.*grado$", alfabetismo = "sabe leer y escribir un recado", estado_civil = "^actualmente \\(?(usted/)?nombre\\)?[ .]*$",
    trabajo_semana = "durante la semana pasada, ?\\(?nombre\\)? trabajo", necesidad_salud = "ha tenido alguna necesidad de salud", busco_atencion = "busco atencion por esa necesidad",
    fue_atendido = "fue atendido por esa necesidad de salud"))

pregunta_plana <- function(x) trimws(gsub(" +", " ", gsub("[?\u00bf\"]", " ", plano(gsub("\u00bf", " ", x)))))

nombrar <- function(d, anio, tabla, mensajes) {
  p <- patrones[[tabla]]; dic <- attr(d, "diccionario")
  q <- pregunta_plana(dic$variables$descripcion)
  cambios <- character()
  for (nuevo in names(p)) {
    i <- which(grepl(p[[nuevo]], q) & dic$variables$variable %in% names(d) & !dic$variables$variable %in% cambios)
    # Sólo si una pregunta coincide y nada más una; ante la duda se queda la clave
    if (length(i) != 1 || nuevo %in% names(d)) next
    cambios[nuevo] <- dic$variables$variable[i]
  }
  # Las horas de cada d\u00eda repiten la misma pregunta: se reconocen por la clave vecina (h08a0401 y h08a0501)
  for (dia in grep("^agua_(lunes|martes|miercoles|jueves|viernes|sabado|domingo)$", names(cambios), value = TRUE)) {
    k <- sub("^h08a04", "h08a05", cambios[[dia]])
    if (k %in% names(d) && grepl("cuantas horas al dia", q[match(k, dic$variables$variable)])) cambios[paste0(dia, "_horas")] <- k
  }
  # Las dem\u00e1s salen de la lista de preguntas del paquete. Si el INSP cambi\u00f3 el texto, se queda la clave.
  tb <- nombres_ensanut[nombres_ensanut$tabla == tabla & nombres_ensanut$anio == anio, ]
  i <- match(dic$variables$variable, tb$clave)
  ok <- !is.na(i) & q == pregunta_plana(as.character(tb$pregunta))[i] & dic$variables$variable %in% names(d) & !dic$variables$variable %in% cambios
  for (j in which(ok)) {
    nuevo <- as.character(tb$nombre[i[j]]); clave <- dic$variables$variable[j]
    if (nuevo %in% c(names(d), names(cambios))) nuevo <- paste0(nuevo, "_", clave)
    cambios[nuevo] <- clave
  }
  if (!length(cambios)) return(d)
  at <- attributes(d)[c("encuestasMX", "codificacion", "correcciones")]
  ren <- function(v) { i <- match(v, cambios); ifelse(is.na(i), v, names(cambios)[i]) }
  names(d) <- ren(names(d))
  dic$variables$variable <- ren(dic$variables$variable); dic$codigos$variable <- ren(dic$codigos$variable)
  for (n in names(at)) if (!is.null(at[[n]])) { if (n == "codificacion") at[[n]]$variable <- ren(at[[n]]$variable); attr(d, n) <- at[[n]] }
  notas <- grep("^nota", names(d), value = TRUE)
  notas <- notas[vapply(d[notas], function(x) length(unique(stats::na.omit(x))) < 2, TRUE)]
  guarda <- attributes(d); d <- d[setdiff(names(d), notas)]
  for (n in c("encuestasMX", "codificacion", "correcciones")) if (!is.null(guarda[[n]])) attr(d, n) <- guarda[[n]]
  attr(d, "diccionario") <- dic
  avisar(mensajes, "v" = "Puse nombre claro a {length(cambios)} preguntas; {.fn preguntas_ensanut} dice qu\u00e9 es cada columna.")
  d
}

#' Qué preguntó la ENSANUT
#'
#' El diccionario de tu tabla: el nombre de cada columna, la clave original
#' del INSP, la pregunta y sus respuestas. Se puede buscar por palabra.
#'
#' @param datos Tabla de [leer_ensanut()].
#' @param buscar Opcional: palabras a buscar, con o sin acentos.
#' @return Un data frame con `variable`, `clave_insp`, `pregunta` y
#'   `respuestas`.
#' @examplesIf interactive()
#' preguntas_ensanut(leer_ensanut(2022), "almacena")
#' @export
preguntas_ensanut <- function(datos, buscar = NULL) {
  x <- encuestasMX::consultar_diccionario(datos, buscar); v <- attr(datos, "diccionario")$variables
  o <- if (is.null(v$original)) v$variable else v$original
  data.frame(variable = x$variable, clave_insp = o[match(x$variable, v$variable)], pregunta = x$descripcion, respuestas = x$respuestas)
}
