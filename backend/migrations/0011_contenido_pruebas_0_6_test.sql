-- Versión 0.6 del contenido, creada a partir de 0.5 con la hoja «linguistica.xlsx, estructura.xlsx, regulacion.xlsx, multimodal.xlsx, social.xlsx, pensamiento-critico.xlsx».
-- Generada por tools/contenido.py: no la edites a mano; cambia la hoja y vuelve a generarla.
-- Dimensiones sustituidas · test [1, 2, 3, 4, 5, 6] · observación [1, 2, 3, 4, 5, 6] · fichas [1, 2, 3, 4, 5, 6] · medidas [1, 2, 3, 4, 5, 6]
DO $mig$
DECLARE rid int; iid int; sid int;
BEGIN
  rid := clone_release((SELECT id FROM release WHERE version = '0.5'), '0.6');
  UPDATE release SET notes = 'Test y observación de las seis dimensiones (borrador 1); O-LIN-5 reescrito como conducta observable' WHERE id = rid;
  DELETE FROM class_measure WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  DELETE FROM action_sheet WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  DELETE FROM observation_item WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  DELETE FROM test_item WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  -- Indicaciones «Con IA» (se añaden o se actualizan por su clave)
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-LIN-R1', 'Claridad lingüística (regla 1)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 1 de CLARIDAD LINGÜÍSTICA de LEdui:
- Usa frases cortas, con una sola idea en cada frase
- Usa la voz activa y el orden sujeto, verbo y complemento
- Usa vocabulario cotidiano. Si un tecnicismo es necesario, mantenlo y explícalo entre paréntesis la primera vez que aparece
- Cambia las frases hechas, metáforas, ironías y dobles sentidos por instrucciones literales
- Di exactamente qué hay que hacer, sin dar nada por supuesto
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado reescrito, sin explicaciones adicionales.', '{1}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-LIN-FIGURADO', 'Detectar lenguaje figurado (regla 1)', 'Revisa el siguiente texto aplicando la REGLA 1 de CLARIDAD LINGÜÍSTICA de LEdui y localiza las frases hechas, metáforas, ironías y dobles sentidos.
Para cada uno, indica:
- La expresión, tal como aparece
- Qué quiere decir, de forma literal
- Una alternativa literal y breve para sustituirla

TEXTO ORIGINAL:
[Pega aquí tu texto]

Devuelve únicamente una tabla con tres columnas: expresión, qué quiere decir y alternativa.', '{1}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-LIN-R1R3', 'Claridad y coherencia (reglas 1 y 3)', 'Reescribe el siguiente enunciado aplicando las REGLAS 1 y 3 de LEdui de forma complementaria.

REGLA 1 · CLARIDAD LINGÜÍSTICA:
- Usa frases cortas, con una sola idea en cada frase
- Usa la voz activa y el orden sujeto, verbo y complemento
- Usa vocabulario cotidiano. Si un tecnicismo es necesario, mantenlo y explícalo entre paréntesis la primera vez que aparece
- Cambia las frases hechas, metáforas, ironías y dobles sentidos por instrucciones literales
- Di exactamente qué hay que hacer, sin dar nada por supuesto

REGLA 3 · COHERENCIA EXPOSITIVA:
- Empieza con una frase que diga qué se va a hacer
- Ordena el contenido con una introducción, un desarrollo y un cierre
- Usa conectores que orienten: «primero», «después», «además», «por último», «recuerda que»
- Si hay conceptos clave, añade antes de la tarea un apartado «Palabras clave» con el significado de cada una y un ejemplo cotidiano
- Termina con un recordatorio de lo más importante en una o dos frases

IMPORTANTE:
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado reescrito, sin explicaciones adicionales.', '{1,3}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-LIN-GLOSARIO', 'Glosario del tema (regla 1)', 'Crea un glosario a partir del siguiente texto de clase, aplicando la REGLA 1 de CLARIDAD LINGÜÍSTICA de LEdui:
- Elige las palabras técnicas o poco frecuentes que el alumnado necesita para entender el tema
- Define cada una en una frase corta, con vocabulario cotidiano y sin usar otras palabras técnicas
- Añade a cada una un ejemplo de la vida diaria
- Ordénalas alfabéticamente

TEXTO ORIGINAL:
[Pega aquí tu texto]

Devuelve únicamente el glosario, en una tabla con tres columnas: palabra, qué significa y ejemplo.', '{1}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-LIN-EXAMEN', 'Examen con enunciados claros (reglas 1 y 3)', 'Reescribe las preguntas del siguiente examen aplicando las REGLAS 1 y 3 de LEdui, sin cambiar lo que se evalúa ni su dificultad:
- Frases cortas, en voz activa, sin dobles negaciones ni frases hechas
- Una petición en cada pregunta: si una pregunta pide varias cosas, sepárala en apartados (a, b, c)
- Indica qué tipo de respuesta se espera: una palabra, una frase, un párrafo o un cálculo
- Mantén sin explicar las palabras técnicas que forman parte de lo que se evalúa
- Respeta el orden de las preguntas y su puntuación

EXAMEN ORIGINAL:
[Pega aquí tu examen]

Devuelve únicamente el examen reescrito, sin explicaciones adicionales.', '{1,3}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-EST-R2', 'Pasos numerados (regla 2)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 2 de ESTRUCTURA GUIADA de LEdui:
- Organiza la información en pasos numerados claros
- Cada paso describe UNA sola acción o un conjunto de acciones muy relacionadas
- Usa negritas para destacar el título de cada paso
- Ordena los pasos de forma lógica y secuencial, y deja claro por dónde se empieza
- Si hay sub-pasos, usa viñetas dentro de cada paso numerado
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado reorganizado en pasos, sin explicaciones adicionales.', '{2}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-EST-R6', 'Qué se aprende, qué se entrega y cuánto tiempo (regla 6)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 6 de INTENCIÓN PEDAGÓGICA de LEdui:
- Añade una sección «¿Qué vas a aprender?» con el objetivo en una o dos frases
- Añade una sección «¿Qué tienes que entregar?» con el formato, la extensión y cómo se entrega
- Si es relevante, añade «¿Cómo se va a evaluar?» con los criterios
- Añade «¿Cuánto tiempo necesitarás?» con una estimación realista
- Haz que cada sección sea breve y responda directamente a su pregunta
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado con las secciones pedagógicas, sin explicaciones adicionales.', '{6}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-EST-R2R5R6', 'Tarea que se puede hacer sin ayuda (reglas 2, 5 y 6)', 'Reescribe el siguiente enunciado aplicando las REGLAS 2, 5 y 6 de LEdui de forma complementaria.

REGLA 6 · INTENCIÓN PEDAGÓGICA:
- Añade una sección «¿Qué vas a aprender?» con el objetivo en una o dos frases
- Añade una sección «¿Qué tienes que entregar?» con el formato, la extensión y cómo se entrega
- Si es relevante, añade «¿Cómo se va a evaluar?» con los criterios
- Añade «¿Cuánto tiempo necesitarás?» con una estimación realista

REGLA 2 · ESTRUCTURA GUIADA:
- Organiza la información en pasos numerados claros
- Cada paso describe UNA sola acción o un conjunto de acciones muy relacionadas
- Usa negritas para destacar el título de cada paso
- Ordena los pasos de forma lógica y secuencial, y deja claro por dónde se empieza
- Si hay sub-pasos, usa viñetas dentro de cada paso numerado

REGLA 5 · APRENDIZAJE AUTÓNOMO:
- Identifica los conceptos o términos que el alumno puede no conocer y explícalos dentro del propio texto («X es…», «esto significa que…»)
- Incluye un ejemplo concreto o un ejemplo resuelto
- Anticipa las dudas más probables y respóndelas («Si no sabes cómo seguir…», «Si terminas antes…»)
- Indica qué recursos puede usar (apuntes, glosario, calculadora…)

IMPORTANTE:
- Redáctalo como si el alumno no tuviera a nadie a quien preguntar
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado adaptado, sin explicaciones adicionales.', '{2,5,6}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-EST-AGENDA', 'Agenda de la sesión (regla 2)', 'A partir de la planificación de la sesión que te paso, crea una agenda para proyectar o escribir en la pizarra, aplicando la REGLA 2 de ESTRUCTURA GUIADA de LEdui:
- Entre 3 y 6 momentos, en el orden en que van a ocurrir
- Para cada momento: un título de 2 a 4 palabras, qué se hace en una frase corta y cuánto dura
- Marca cualquier cambio respecto a lo habitual (otro espacio, otro profesor, una actividad nueva) con la palabra «CAMBIO»
- Sugiere un pictograma de ARASAAC para cada momento (solo el nombre que buscarías en arasaac.org)
- No incluyas nombres ni datos de ningún alumno

PLANIFICACIÓN DE LA SESIÓN:
[Pega aquí tu planificación]

Devuelve únicamente la agenda, en una tabla con cuatro columnas: momento, qué hacemos, duración y pictograma.', '{2}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-EST-DIVIDIR', 'Dividir una tarea larga en partes (reglas 2 y 6)', 'Divide la siguiente tarea larga en partes más pequeñas, aplicando las REGLAS 2 y 6 de LEdui:
- Entre 3 y 5 partes, cada una con un resultado que se pueda comprobar
- Para cada parte: qué hay que hacer en pasos numerados, qué se entrega y cuánto tiempo lleva
- Añade al final una lista de comprobación con casillas (☐) para marcar cada parte terminada
- Mantén el mismo producto final y los mismos criterios de evaluación
- No cambies el contenido ni el nivel de exigencia de la tarea

TAREA ORIGINAL:
[Pega aquí tu tarea]

Devuelve únicamente la tarea dividida y la lista de comprobación, sin explicaciones adicionales.', '{2,6}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-REG-R4', 'Tono cercano y el error como aprendizaje (regla 4)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 4 de TONO Y MOTIVACIÓN de LEdui:
- Cambia el tono formal o imperativo por uno cercano y empático, tuteando al alumno
- Añade mensajes de ánimo breves («Puedes hacerlo», «Es normal que al principio cueste»)
- Presenta el error como parte del proceso de aprendizaje
- Transmite confianza en las capacidades del alumno
- Sin ironías, exageraciones ni bromas que se puedan entender al pie de la letra
- Si usas emojis, como mucho 1 o 2 y siempre con el mismo significado (✅ hecho, 💡 pista)
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado con el tono transformado, sin explicaciones adicionales.', '{4}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-REG-R9', 'Conectar con situaciones reales (regla 9)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 9 de CONEXIÓN PROFESIONAL Y CONTEXTUAL de LEdui:
- Introduce la actividad con un contexto real, cotidiano o profesional
- Explica para qué sirve lo que se va a aprender en situaciones concretas
- Si es posible, plantea el ejercicio como un caso real que alguien resolvería
- Conecta los conceptos abstractos con aplicaciones concretas
- Si te indico un tema de interés, úsalo como contexto de la actividad
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

NIVEL EDUCATIVO:
[Indica: Primaria, ESO, Bachillerato, FP…]

TEMA DE INTERÉS (opcional):
[Por ejemplo: los trenes, el fútbol, los videojuegos]

Devuelve únicamente el enunciado con el contexto integrado, sin explicaciones adicionales.', '{9}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-REG-R4R9', 'Tarea motivadora y sin presión (reglas 4 y 9)', 'Reescribe el siguiente enunciado aplicando las REGLAS 4 y 9 de LEdui de forma complementaria.

REGLA 9 · CONEXIÓN PROFESIONAL Y CONTEXTUAL:
- Introduce la actividad con un contexto real, cotidiano o profesional
- Explica para qué sirve lo que se va a aprender en situaciones concretas
- Si es posible, plantea el ejercicio como un caso real que alguien resolvería
- Conecta los conceptos abstractos con aplicaciones concretas

REGLA 4 · TONO Y MOTIVACIÓN:
- Cambia el tono formal o imperativo por uno cercano y empático, tuteando al alumno
- Añade mensajes de ánimo breves («Puedes hacerlo», «Es normal que al principio cueste»)
- Presenta el error como parte del proceso de aprendizaje
- Transmite confianza en las capacidades del alumno
- Sin ironías, exageraciones ni bromas que se puedan entender al pie de la letra
- Si usas emojis, como mucho 1 o 2 y siempre con el mismo significado (✅ hecho, 💡 pista)

IMPORTANTE:
- Avisa al principio de cualquier parte que pueda resultar difícil o nueva
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

TEMA DE INTERÉS (opcional):
[Indica un tema]

Devuelve únicamente el enunciado adaptado, sin explicaciones adicionales.', '{4,9}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-REG-ANTICIPAR', 'Texto para anticipar un cambio (reglas 2 y 4)', 'Escribe un texto breve para anticipar al alumnado una situación nueva o un cambio, aplicando las REGLAS 2 y 4 de LEdui:
- Explica de forma literal qué va a pasar, cuándo, dónde y con quién
- Ordena lo que va a ocurrir en pasos numerados
- Incluye qué puede hacer si se siente incómodo y a quién puede avisar
- Tono tranquilo y cercano, sin exagerar ni dramatizar
- Frases cortas, en primera persona («Mañana voy a…»)
- No incluyas nombres ni datos de ningún alumno

SITUACIÓN:
[Describe el cambio o la situación nueva: una excursión, un examen, otro profesor…]

Devuelve únicamente el texto de anticipación, sin explicaciones adicionales.', '{2,4}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-REG-CORREGIR', 'Corregir sin desmotivar (regla 4)', 'Reescribe los siguientes comentarios de corrección aplicando la REGLA 4 de TONO Y MOTIVACIÓN de LEdui:
- Empieza siempre por algo concreto que esté bien hecho
- Señala una sola mejora cada vez, la más importante, y explica cómo hacerla
- Presenta el error como parte del aprendizaje, sin juicios sobre la persona
- Frases cortas y literales, sin ironía
- No incluyas nombres ni datos de ningún alumno

COMENTARIOS ORIGINALES:
[Pega aquí tus comentarios]

Devuelve únicamente los comentarios reescritos, sin explicaciones adicionales.', '{4}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-MUL-R10', 'Varias formas de entregar (regla 10)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 10 de RECURSOS MULTIMEDIA Y MULTIMODALES de LEdui:
- Ofrece entre 3 y 5 formatos de entrega
- Incluye variedad: escrito (documento), visual (infografía, esquema, presentación), audiovisual (vídeo) y audio
- Indica brevemente las características de cada formato (duración, extensión…)
- Deja claro que todos los formatos valen lo mismo y se evalúan con los mismos criterios
- Presenta las opciones con viñetas
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado con las opciones de formato, sin explicaciones adicionales.', '{10}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-MUL-ESQUEMA', 'Esquema visual de un contenido (regla 10)', 'Convierte el siguiente texto en un esquema visual, aplicando la REGLA 10 de RECURSOS MULTIMEDIA Y MULTIMODALES de LEdui:
- Elige el organizador gráfico que mejor encaje: mapa conceptual, línea de tiempo, tabla comparativa, causa-efecto o ciclo
- Como mucho 7 elementos, cada uno con 1 a 5 palabras
- Indica cómo se conectan los elementos (flechas y una palabra que explique la relación)
- Sugiere un pictograma de ARASAAC para cada elemento (solo el nombre que buscarías en arasaac.org)
- Mantén las ideas principales del texto, sin añadir contenido nuevo

TEXTO ORIGINAL:
[Pega aquí tu texto]

Devuelve únicamente el esquema (en texto o en formato Mermaid) y la lista de pictogramas.', '{10}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-MUL-SECUENCIA', 'Secuencia de pasos con pictogramas (reglas 2 y 10)', 'Convierte las siguientes instrucciones en una secuencia visual de pasos, aplicando las REGLAS 2 y 10 de LEdui:
- Entre 3 y 8 pasos, una acción en cada uno
- Cada paso: número, frase muy corta que empiece por un verbo y el nombre de un pictograma de ARASAAC para buscarlo en arasaac.org
- El último paso indica qué hacer al terminar
- No incluyas nombres ni datos de ningún alumno

INSTRUCCIONES ORIGINALES:
[Pega aquí las instrucciones de la tarea o de la rutina]

Devuelve únicamente la secuencia, en una tabla con tres columnas: paso, qué hago y pictograma.', '{2,10}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-MUL-EXAMEN', 'Evaluar con otros formatos (regla 10)', 'A partir de la siguiente actividad de evaluación, propón formas alternativas de demostrar lo aprendido, aplicando la REGLA 10 de LEdui:
- Entre 2 y 4 alternativas (oral, esquema, demostración práctica, vídeo, presentación…)
- Para cada una: qué tiene que hacer el alumno y cómo se aplican los MISMOS criterios de evaluación
- No rebajes el nivel de exigencia ni cambies lo que se evalúa

ACTIVIDAD DE EVALUACIÓN Y CRITERIOS:
[Pega aquí la actividad y sus criterios]

Devuelve únicamente las alternativas, sin explicaciones adicionales.', '{10}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-SOC-R7', 'Trabajo con otros, con estructura (regla 7)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 7 de APRENDIZAJE COLABORATIVO de LEdui:
- Sugiere opciones de trabajo en pareja o en grupo, sin imponerlas
- Si propones trabajo con otros, especifica los roles y qué hace cada uno
- Propón fases claras (pensar solo, compartir en pareja, poner en común)
- Incluye una alternativa individual equivalente para quien la necesite
- Usa frases como «Si lo prefieres…», «Puedes trabajar con…», «Una opción es…»
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado con las opciones colaborativas, sin explicaciones adicionales.', '{7}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-SOC-ROLES', 'Tarjetas de roles para el trabajo en grupo (regla 7)', 'Crea tarjetas de roles para la siguiente actividad en grupo, aplicando las REGLAS 7 y 2 de LEdui:
- Entre 2 y 4 roles (por ejemplo: quien lee, quien escribe, quien controla el tiempo, quien presenta)
- Para cada rol: nombre, qué hace en pasos numerados y una frase que puede usar («¿Seguimos con el paso 2?»)
- Indica cómo y cuándo se cambian los roles
- Frases cortas y literales
- No incluyas nombres ni datos de ningún alumno

ACTIVIDAD:
[Pega aquí la actividad]

Devuelve únicamente las tarjetas de roles, sin explicaciones adicionales.', '{7,2}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-SOC-SITUACION', 'Explicar una situación social del aula (reglas 1 y 7)', 'Explica de forma literal la siguiente situación social del aula, para trabajarla con el alumnado, aplicando las REGLAS 1 y 7 de LEdui:
- Qué está pasando, en frases cortas
- Qué suelen pensar o esperar las demás personas, y por qué
- Dos o tres cosas que se pueden hacer o decir, con frases de ejemplo
- Sin juicios sobre la persona, sin ironía y sin dobles sentidos
- No incluyas nombres ni datos de ningún alumno

SITUACIÓN:
[Por ejemplo: pedir ayuda a un compañero, no estar de acuerdo en un grupo, esperar el turno]

Devuelve únicamente la explicación, sin explicaciones adicionales.', '{1,7}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-CRI-R8', 'Pregunta abierta de reflexión (regla 8)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 8 de PENSAMIENTO CRÍTICO Y REFLEXIÓN de LEdui:
- Añade al final una pregunta abierta de reflexión que NO tenga una respuesta única
- La pregunta debe invitar a analizar, evaluar, cuestionar o conectar con la experiencia personal
- Usa encabezados como «Reflexiona:», «Para pensar:» o «Pregunta crítica:»
- Ejemplos de inicio: «¿Por qué crees que…?», «¿Cómo afecta esto a…?», «¿Qué pasaría si…?», «¿En qué situaciones…?»
- Plantéala como opcional y deja claro que no hay una respuesta correcta
- No cambies el contenido ni el nivel de exigencia de la tarea

ENUNCIADO ORIGINAL:
[Pega aquí tu enunciado]

Devuelve únicamente el enunciado con la pregunta reflexiva, sin explicaciones adicionales.', '{8}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-CRI-NIVELES', 'Preguntas en tres niveles de profundidad (regla 8)', 'A partir del siguiente contenido, crea preguntas en tres niveles de profundidad, aplicando la REGLA 8 de LEdui:
- Nivel 1 · Comprender: 2 preguntas sobre qué dice el contenido
- Nivel 2 · Aplicar y relacionar: 2 preguntas que lo conecten con otras situaciones o contenidos
- Nivel 3 · Evaluar y crear: 2 preguntas abiertas, sin respuesta única, para debatir o investigar
- Las preguntas del nivel 3 son opcionales y no tienen una respuesta correcta

CONTENIDO:
[Pega aquí el texto o el tema]

Devuelve únicamente las preguntas, ordenadas por nivel, sin explicaciones adicionales.', '{8}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-CRI-DILEMA', 'Dilema breve para debatir (reglas 8 y 9)', 'Crea un dilema breve relacionado con el siguiente contenido, aplicando las REGLAS 8 y 9 de LEdui:
- Una situación realista, cotidiana o profesional, en 4 a 6 frases
- Dos o tres opciones razonables, sin que ninguna sea claramente la correcta
- Tres preguntas para argumentar: qué harías, por qué y qué consecuencias tendría
- Una alternativa para quien prefiera no posicionarse en público: responder por escrito

CONTENIDO:
[Pega aquí el tema]

NIVEL EDUCATIVO:
[Indica el nivel]

Devuelve únicamente el dilema y las preguntas, sin explicaciones adicionales.', '{8,9}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-CRI-PROYECTO', 'Reto de profundización (reglas 8 y 6)', 'A partir de la siguiente unidad, diseña un reto de profundización para quien necesite más desafío, aplicando las REGLAS 8 y 6 de LEdui:
- Una pregunta de investigación abierta, relacionada con la unidad
- Qué va a aprender, qué tiene que entregar (con al menos dos formatos posibles) y cuánto tiempo le llevará
- Pasos para organizar la investigación
- Una pregunta final de metacognición: qué ha aprendido y cómo lo ha aprendido
- Debe profundizar en el contenido, no añadir más cantidad de lo mismo

UNIDAD:
[Pega aquí el tema o los objetivos de la unidad]

Devuelve únicamente el reto, sin explicaciones adicionales.', '{8,6}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  -- Test del alumnado
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'LIN-01', 1, 'micro_task', '{primaria,secundaria,bachillerato,fp,otros}', 'Lenguaje · ¿Qué quiere decir?', 'La profesora dice: «¡Venga, que se nos echa el tiempo encima!». ¿Qué quiere decir?', NULL, 1) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Que tenemos que darnos prisa.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Que un reloj se nos va a caer encima.', NULL, 1.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Que va a empezar a llover.', NULL, 0.5, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'LIN-02', 1, 'micro_task', '{primaria,secundaria,bachillerato,fp,otros}', 'Lenguaje · ¿Qué quiere decir?', 'Llegas tarde a clase y el profesor te dice: «¡Qué pronto llegas hoy!». ¿Qué quiere decir?', NULL, 2) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Que he llegado tarde.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Que he llegado antes de la hora.', NULL, 1.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Que hoy la clase empieza más tarde.', NULL, 0.5, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'LIN-03', 1, 'choose_version', '{primaria,secundaria,bachillerato,fp,otros}', 'Lenguaje · ¿Con cuál sabrías qué hacer?', 'Estas dos instrucciones piden lo mismo. ¿Con cuál sabrías qué tienes que hacer?', 'Estas dos instrucciones piden lo mismo. ¿Con cuál sabrías qué tienes que hacer? Puedes elegir una de las dos, o decir que sabrías con las dos.', 3) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Instrucción A', 'Una vez finalizada la lectura, elabora un resumen que sintetice las ideas principales del texto.', NULL, 0.5, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Instrucción B', 'Lee el texto. Después, escribe en pocas líneas lo más importante.', NULL, 1.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Con las dos', 'Sabría qué hacer con las dos.', NULL, 0.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'LIN-04', 1, 'situation', '{secundaria,bachillerato,fp,otros}', 'Situación · ¿Qué te pasa?', 'En clase, el profesor usa una palabra que no conoces y sigue explicando. ¿Qué te pasa normalmente?', NULL, 4) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Por lo que dice después, entiendo lo que significa.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Pregunto o la busco, y sigo la clase.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me quedo pensando en esa palabra y me pierdo lo demás.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Ya no entiendo el resto de la explicación.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'EST-01', 2, 'choose_version', '{primaria,secundaria,bachillerato,fp,otros}', 'Tareas · ¿Con cuál sabrías empezar?', 'Estas dos tareas piden lo mismo. ¿Con cuál sabrías empezar ya?', 'Estas dos tareas piden lo mismo. ¿Con cuál sabrías empezar ya? Puedes elegir una de las dos, o decir que sabrías empezar con las dos.', 5) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Tarea A', 'Haz un trabajo sobre un río de España.', NULL, 0.5, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Tarea B', 'Elige un río, busca dónde nace y dónde termina, y escribe cinco líneas.', '[{"text": "Elige un río de España."}, {"text": "Busca dónde nace y dónde termina."}, {"text": "Escribe cinco líneas sobre él."}]'::jsonb, 1.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Con las dos', 'Sabría empezar con las dos.', NULL, 0.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'EST-02', 2, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Un cambio', 'Al llegar a clase, te dicen que hoy la clase es en otra aula y con otro profesor. ¿Qué te pasa?', NULL, 6) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Voy a la otra aula y sigo con normalidad.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me cuesta un poco, pero enseguida me acostumbro.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me cuesta concentrarme el resto de la clase.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Necesito que alguien me explique qué va a pasar ahora.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'EST-03', 2, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · ¿Qué hago ahora?', 'Terminas la tarea antes que los demás y el profesor está ayudando a otro compañero. ¿Qué haces?', NULL, 7) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Repaso lo que he hecho o busco qué más puedo hacer.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me pongo a hacer otra cosa que me gusta.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Espero sin saber qué hacer.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'EST-04', 2, 'situation', '{secundaria,bachillerato,fp,otros}', 'Situación · Un trabajo largo', 'Te mandan un trabajo para entregar dentro de dos semanas. ¿Qué suele pasar?', NULL, 8) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo divido en partes y lo voy haciendo poco a poco.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo dejo para los últimos días, pero lo entrego.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No sé por dónde empezar hasta que alguien me ayuda.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Se me olvida o no llego a terminarlo.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'REG-01', 3, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Ruido en clase', 'Estás trabajando y en clase hay mucho ruido: sillas que se mueven, voces y golpes en la mesa. ¿Qué te pasa?', NULL, 9) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Sigo trabajando sin problema.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me molesta un poco, pero sigo.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No puedo concentrarme y dejo de trabajar.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Necesito irme a un sitio más tranquilo.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'REG-02', 3, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Un ejercicio con errores', 'Te devuelven un ejercicio con varios errores marcados. ¿Qué haces?', NULL, 10) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Miro los errores y los corrijo.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me enfado un rato, pero después los miro.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me bloqueo y ya no quiero seguir con la tarea.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo guardo enseguida para no verlo.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'REG-03', 3, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Una tarea que no te interesa', 'La tarea de hoy trata de algo que no te interesa nada. ¿Qué te pasa?', NULL, 11) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'La hago igual.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me cuesta empezar, pero la hago.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Desconecto y me pongo a pensar en otras cosas.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'REG-04', 3, 'situation', '{secundaria,bachillerato,fp,otros}', 'Situación · Antes de un examen', 'Tienes un examen dentro de un rato y lo has estudiado. ¿Qué te pasa normalmente?', NULL, 12) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Estoy tranquilo.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Estoy un poco nervioso, pero lo hago bien.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me pongo tan nervioso que dejo preguntas sin hacer aunque las sepa.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me bloqueo al empezar y me cuesta mucho arrancar.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'MUL-01', 4, 'choose_version', '{primaria,secundaria,bachillerato,fp,otros}', 'Explicaciones · ¿Con cuál lo entiendes?', 'Las dos explican lo mismo. ¿Con cuál lo entiendes mejor?', 'Las dos explican lo mismo. ¿Con cuál lo entiendes mejor? Puedes elegir una de las dos, o decir que lo entiendes igual con las dos.', 13) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Explicación A', 'El sol calienta el agua del mar, que se evapora y sube. Al enfriarse, el vapor forma nubes y después cae en forma de lluvia.', NULL, 0.5, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Explicación B', 'El sol calienta el agua, sube como vapor, forma nubes y llueve.', '[{"text": "☀️ El sol calienta el agua del mar."}, {"text": "⬆️ El agua sube como vapor."}, {"text": "☁️ El vapor forma nubes."}, {"text": "🌧️ Llueve."}]'::jsonb, 1.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, 'Con las dos', 'Lo entiendo igual con las dos.', NULL, 0.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'MUL-02', 4, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Una explicación solo hablada', 'El profesor explica algo nuevo solo hablando, sin escribir nada ni enseñar imágenes. ¿Qué te pasa?', NULL, 14) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo sigo bien.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo sigo si voy tomando notas.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Entiendo algunas partes, pero no consigo unirlas.', NULL, 0.5, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me pierdo enseguida.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'MUL-03', 4, 'preference', '{primaria,secundaria,bachillerato,fp,otros}', 'Preferencias · Contar lo que sabes', 'Tienes que demostrar lo que has aprendido. ¿Cómo te sale mejor?', NULL, 15) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Escribiéndolo.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'De cualquier forma, me da igual.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Contándolo en voz alta.', NULL, 0.5, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Con un dibujo, un esquema o enseñándolo con un ejemplo.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'MUL-04', 4, 'situation', '{secundaria,bachillerato,fp,otros}', 'Situación · Seguir unas instrucciones', 'Tienes que montar algo o hacer un experimento. ¿Qué te ayuda más?', NULL, 16) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Leer las instrucciones escritas.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me ayuda cualquiera de las dos cosas.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Ver los pasos en dibujos o ver a alguien hacerlo antes.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'SOC-01', 5, 'preference', '{primaria,secundaria,bachillerato,fp,otros}', 'Preferencias · Trabajar en grupo', 'El profesor dice: «Haced esta tarea en grupos de cuatro». ¿Cómo te sientes?', NULL, 17) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Bien, me gusta trabajar en grupo.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Depende de con quién me toque.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Prefiero hacerla solo.', NULL, 0.5, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me agobio y no sé qué hacer en el grupo.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'SOC-02', 5, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Necesitas ayuda', 'Estás haciendo una tarea y no sabes seguir. El profesor está con otros compañeros. ¿Qué haces?', NULL, 18) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Pregunto a un compañero.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Espero a que el profesor venga.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me quedo parado sin preguntar a nadie.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'SOC-03', 5, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · No estás de acuerdo', 'En un trabajo en grupo, tu idea es distinta de la de los demás. ¿Qué haces?', NULL, 19) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'La explico y entre todos decidimos.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me callo y hago lo que digan los demás.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me enfado o dejo de participar.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No sé cómo decirlo.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'SOC-04', 5, 'situation', '{secundaria,bachillerato,fp,otros}', 'Situación · ¿Es una broma?', 'Unos compañeros te dicen algo y se ríen. ¿Sabes si es una broma?', NULL, 20) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Casi siempre sé si es una broma o va en serio.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'A veces no sé si es una broma o va en serio.', NULL, 1.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Casi nunca lo sé.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'CRI-01', 6, 'preference', '{primaria,secundaria,bachillerato,fp,otros}', 'Preferencias · Al terminar', 'Cuando terminas una tarea, ¿qué te gustaría hacer?', NULL, 21) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Descansar o esperar a los demás.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Otra tarea parecida.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Un reto más difícil o una pregunta para investigar.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'CRI-02', 6, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Preguntas que van más allá', 'En clase explican algo y se te ocurren preguntas que van más allá de lo que explican. ¿Te pasa?', NULL, 22) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Casi nunca.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'A veces.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Muchas veces, y me gustaría que hubiera tiempo para ellas.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'CRI-03', 6, 'preference', '{primaria,secundaria,bachillerato,fp,otros}', 'Preferencias · Fichas de repaso', 'El profesor dice: «Esta semana todos haremos las mismas fichas de repaso». ¿Cómo te sientes?', NULL, 23) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Bien, así repaso.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Normal.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me aburro porque ya lo sé, y me gustaría hacer algo distinto.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'CRI-04', 6, 'preference', '{secundaria,bachillerato,fp,otros}', 'Preferencias · Un debate', 'Os proponen debatir un tema en el que no hay una respuesta correcta. ¿Qué te parece?', NULL, 24) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Prefiero las preguntas que tienen una respuesta clara.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me da igual.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me gusta: pienso razones a favor y en contra.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  -- Cuestionario del tutor
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-1', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Interpreta al pie de la letra frases hechas, ironías o bromas (por ejemplo, entiende «échale un ojo» de forma literal).', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-2', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Necesita que le repitan o le digan con otras palabras las instrucciones orales para empezar la tarea.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-3', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Hace o responde algo distinto de lo que se le pide porque ha entendido otra cosa.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-4', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Se pierde en las explicaciones o los textos largos y no sabe decir cuál es la idea principal.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-5', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando vuelve a aparecer una palabra técnica que ya se ha explicado, la usa mal o pregunta de nuevo qué significa.', false, 5);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-EST-1', 2, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando se da una instrucción a todo el grupo, espera a ver qué hacen los demás o pregunta antes de empezar.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-EST-2', 2, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Ante un cambio que no se ha anunciado (de aula, de horario o de actividad), tarda en volver a la tarea.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-EST-3', 2, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando termina una tarea antes que el grupo, no sabe qué hacer a continuación.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-EST-4', 2, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'En las tareas de varios pasos, se salta alguno o se queda parado a mitad.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-EST-5', 2, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Necesita que le recuerden qué material tiene que traer o qué tiene que entregar.', false, 5);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-1', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando comete un error o algo no le sale, deja la tarea o se bloquea.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-2', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'En los momentos de ruido o de mucho movimiento (cambios de clase, trabajo en grupo, entradas y salidas), deja de trabajar o pide salir.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-3', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando la tarea no conecta con sus intereses, desconecta y se pone a hacer otra cosa.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-4', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Ante una actividad nueva, su nerviosismo le impide empezar.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-5', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Después de un momento de enfado o de agobio, necesita más tiempo que el resto para volver a la actividad.', false, 5);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-MUL-1', 4, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando la explicación es solo oral, pierde el hilo; cuando hay un esquema o una imagen, la sigue.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-MUL-2', 4, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Usa dibujos, esquemas o gestos para explicar lo que ha aprendido.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-MUL-3', 4, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Sigue mejor una tarea cuando los pasos están representados con imágenes o pictogramas.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-MUL-4', 4, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando puede elegir cómo responder, prefiere dibujar, señalar o enseñar en lugar de hablar o escribir.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-MUL-5', 4, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Busca apoyos visuales para orientarse (la agenda, la pizarra, el libro abierto por la página).', false, 5);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-SOC-1', 5, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'En el trabajo en grupo, se queda al margen o hace la tarea por su cuenta.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-SOC-2', 5, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando necesita ayuda, no la pide ni a los compañeros ni al profesor.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-SOC-3', 5, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando no está de acuerdo con el grupo, deja de participar o se enfada.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-SOC-4', 5, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'En el recreo o en los tiempos sin una actividad organizada, pasa la mayor parte del tiempo solo.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-SOC-5', 5, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'En las conversaciones de clase, interviene fuera de turno o sigue con su tema cuando el grupo ya ha cambiado.', false, 5);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-CRI-1', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Termina las tareas antes que el grupo y con buen resultado.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-CRI-2', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Hace preguntas que van más allá de lo que se está explicando.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-CRI-3', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Pierde el interés en las tareas repetitivas o de repaso de algo que ya domina.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-CRI-4', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Propone formas propias de resolver un problema o relaciona el tema con otros.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-CRI-5', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Participa con interés en preguntas abiertas o en debates sin una única respuesta.', false, 5);
  -- Fichas de actuación
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 1, 2, '{1,3}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Antes de un examen o de una tarea nueva, revisa el enunciado: cambia frases hechas, ironías y dobles sentidos por instrucciones literales. Por ejemplo, «échale un ojo a la página 12» pasa a «lee la página 12».', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Cuando des una instrucción importante, dila con frases cortas y en voz activa, y escríbela también en la pizarra.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'La primera vez que aparezca una palabra técnica, explícala con un ejemplo de la vida diaria.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si ves que no empieza o que hace otra cosa, pídele que te cuente con sus palabras qué tiene que hacer antes de corregirle.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa la ironía y las bromas con cuidado. Si las usas, aclara después qué querías decir.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-R1';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-FIGURADO';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 1, 3, '{1,3}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Redacta todos los enunciados, materiales y exámenes con lenguaje claro: una idea en cada frase, voz activa y vocabulario cotidiano.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Organiza cada explicación con inicio, desarrollo y cierre, y usa conectores que orienten: «primero», «después», «para terminar». Al acabar, resume lo más importante en una o dos frases.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Mantén un glosario del tema siempre a la vista, en el cuaderno o en la pared, con cada palabra técnica, su significado y un ejemplo.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'No uses lenguaje figurado ni ironía en las instrucciones. Si aparece en un texto de la materia, explica qué quiere decir.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En cada tarea, comprueba que la ha entendido: que te diga qué tiene que hacer antes de empezar. Dale las instrucciones también por escrito.', 5);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En los exámenes, haz las mismas preguntas que al resto, con enunciados claros. Así evalúas lo que sabe, y no si ha entendido el enunciado.', 6);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-R1R3';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-GLOSARIO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-EXAMEN';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 2, 2, '{2,5,6}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Al empezar una tarea nueva o un examen, indica por dónde se empieza y en qué orden: escribe los pasos numerados en la pizarra.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Anticipa los cambios de rutina (otra aula, otro horario, un profesor sustituto, una salida) con antelación y por escrito.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Al empezar la sesión, di qué se va a hacer y cuánto va a durar cada parte.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Explica qué se espera de la entrega (formato, extensión y cómo se evalúa) y, si puedes, enseña un ejemplo de trabajo terminado.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'A los pocos minutos de empezar, pasa por su sitio para comprobar que ha arrancado. Si no, ayúdale a dar el primer paso, sin hacerlo por él.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-R2';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-R6';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 2, 3, '{2,5,6}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Mantén siempre a la vista la agenda de la sesión y ve marcando lo que ya se ha hecho.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Presenta todas las tareas en pasos numerados, con una acción en cada paso. Divide las tareas largas en partes con entregas intermedias.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En cada tarea, deja escrito qué va a aprender, qué tiene que entregar y cuánto tiempo necesitará.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Prepara los materiales para que pueda trabajar sin ayuda: un ejemplo resuelto y respuestas a las dudas previsibles.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Anticipa siempre los cambios y acuerda con él un plan B: qué hacer si termina antes o si no sabe seguir.', 5);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En los exámenes, mantén el contenido y ordena las preguntas de menor a mayor dificultad, con el tiempo indicado por bloques. Si su plan de trabajo lo recoge, dale más tiempo.', 6);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-R2R5R6';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-AGENDA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-DIVIDIR';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 3, 2, '{4,9}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Avisa con antelación de lo que puede inquietarle: un examen, un cambio, una actividad con ruido o una salida.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Corrige señalando primero lo que está bien y después el siguiente paso. Presenta el error como parte del aprendizaje.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda con él una señal discreta para pedir una pausa breve y un sitio donde hacerla, mejor dentro del aula.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Cuida el ruido y la luz en los momentos de trabajo individual. Si le molestan, siéntalo lejos de la puerta y de la ventana.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si le cuesta empezar, relaciona la tarea con sus intereses o con una situación real.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R9';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 3, 3, '{4,9}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda un espacio de calma con normas claras y anticipadas: cuándo puede ir, cuánto tiempo y cómo vuelve a la tarea.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Prepara con él y con orientación un plan de regulación: qué señales avisan de que se está agobiando, qué le ayuda y qué hacer en cada caso.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Reduce los estímulos de su entorno de trabajo: sitio estable, protectores auditivos si los necesita y materiales sin elementos innecesarios. El trabajo en grupo, en espacios tranquilos.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa sus intereses como puerta de entrada a los contenidos, de forma planificada en cada unidad.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Da la retroalimentación siempre con la misma estructura y el mismo tono: primero lo conseguido y después una sola mejora.', 5);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda con la familia la misma forma de anticipar los cambios y de ayudarle a calmarse en casa y en el centro.', 6);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4R9';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-ANTICIPAR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-CORREGIR';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 4, 2, '{10}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acompaña cada explicación importante con un esquema, una imagen o una demostración, no solo con palabras.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa pictogramas de ARASAAC en las instrucciones clave y en la agenda de la sesión. Cita siempre su autoría: Sergio Palao, ARASAAC (Gobierno de Aragón), licencia CC BY-NC-SA.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Cuando la información escrita sea larga, ofrécela también en audio o léela en voz alta.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En alguna tarea de cada unidad, déjale elegir cómo entregar: por escrito, en un esquema, en audio o en una presentación.', 4);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-ESQUEMA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-R10';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 4, 3, '{10}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Presenta todo contenido nuevo en al menos dos formatos: texto y un apoyo visual o de audio.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa secuencias visuales de pasos con pictogramas para las rutinas del aula y para las tareas.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa siempre los mismos organizadores gráficos (mapa, línea de tiempo, tabla comparativa), para que los reconozca de una unidad a otra.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En la evaluación, permite formas alternativas de demostrar lo aprendido, con los mismos criterios para todos.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Activa las herramientas digitales de accesibilidad: lectura en voz alta, subtítulos y ajuste del tamaño de letra.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-SECUENCIA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-ESQUEMA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-EXAMEN';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 5, 2, '{7}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Antes de un trabajo en grupo, explica los roles y qué hace cada uno, y déjalos por escrito.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Empieza por parejas antes que por grupos grandes, y forma tú las parejas.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si en algún momento no puede trabajar con otros, ofrécele una alternativa individual equivalente.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Explica de forma explícita las normas que el grupo da por supuestas: cómo pedir el turno, cómo pedir ayuda y cómo decir que no se está de acuerdo.', 4);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-R7';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-ROLES';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 5, 3, '{7}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'El trabajo con otros empieza siempre en pareja estable, con roles anticipados y con una alternativa individual.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Organiza la tutoría entre iguales: un compañero de referencia, elegido con él y preparado para ayudarle.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En el recreo y en otros tiempos no lectivos, propón actividades estructuradas y voluntarias en las que pueda participar.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Trabaja de forma explícita las situaciones sociales del aula (pedir ayuda, discrepar, trabajar en grupo) con ejemplos y práctica.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Coordínate con orientación y con la familia, y actúa ante cualquier señal de aislamiento o de acoso.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-R7';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-ROLES';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-SITUACION';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 6, 2, '{8}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Añade a las tareas una pregunta abierta y opcional para quien quiera profundizar.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Ofrécele actividades de ampliación sobre el mismo contenido: más profundidad, no más cantidad de lo mismo.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Déjale proponer su propia pregunta o su propio caso para investigar.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si también tiene apoyo en regulación emocional, plantea la reflexión como opcional y sin respuesta correcta.', 4);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-CRI-R8';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-CRI-NIVELES';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 6, 3, '{8}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Incluye en cada unidad un reto de profundización con un producto propio.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Propón dilemas y debates breves, con la opción de argumentar por escrito.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Pídele que explique cómo ha llegado a sus respuestas, para trabajar la metacognición.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa agrupamientos flexibles para que trabaje con compañeros que comparten su interés.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Valora con orientación si necesita medidas de enriquecimiento más amplias.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-CRI-PROYECTO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-CRI-DILEMA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-CRI-NIVELES';
  -- Medidas para toda la clase
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-LIN', 1, 'Enunciados claros para todo el grupo: frases cortas, sin frases hechas ni dobles sentidos, y cada palabra técnica explicada con un ejemplo. Glosario del tema siempre a la vista.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-R1R3'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-EST', 2, 'Agenda de la sesión en la pizarra, tareas en pasos numerados e indicar siempre por dónde empezar y qué se entrega.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-R2'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-REG', 3, 'Clima previsible y tranquilo para todo el grupo: avisar de los cambios, momentos de trabajo en silencio, corregir empezando por lo que está bien y posibilidad de una pausa breve.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-MUL', 4, 'Cada explicación con apoyo visual (esquema, imagen o demostración), pictogramas en la agenda y en las instrucciones clave, y al menos una tarea por unidad con varias formas de entrega.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-ESQUEMA'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-SOC', 5, 'Trabajo cooperativo con estructura para todo el grupo: roles definidos y por escrito, primero en parejas y con una alternativa individual equivalente.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-R7'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-CRI', 6, 'Preguntas abiertas y retos opcionales en cada unidad, para que quien lo necesite pueda profundizar.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-CRI-R8'));
  -- Las indicaciones que ya no usa ninguna ficha ni medida se quitan
  DELETE FROM ai_prompt p WHERE p.release_id = rid
    AND NOT EXISTS (SELECT 1 FROM sheet_prompt sp WHERE sp.prompt_id = p.id)
    AND NOT EXISTS (SELECT 1 FROM class_measure m WHERE m.prompt_id = p.id);
  PERFORM publish_release(rid);
END $mig$;

