-- Versión 0.5 del contenido, creada a partir de 0.4 con la hoja «estructura.xlsx, regulacion.xlsx, multimodal.xlsx, social.xlsx, pensamiento-critico.xlsx».
-- Generada por tools/contenido.py: no la edites a mano; cambia la hoja y vuelve a generarla.
-- Dimensiones sustituidas · test — · observación — · fichas [2, 3, 4, 5, 6] · medidas [2, 3, 4, 5, 6]
DO $mig$
DECLARE rid int; iid int; sid int;
BEGIN
  rid := clone_release((SELECT id FROM release WHERE version = '0.4'), '0.5');
  UPDATE release SET notes = 'Fichas, indicaciones «Con IA» y medidas de aula de las dimensiones 2 a 6 (borrador 1)' WHERE id = rid;
  DELETE FROM class_measure WHERE release_id = rid AND dimension_num = ANY('{2,3,4,5,6}');
  DELETE FROM action_sheet WHERE release_id = rid AND dimension_num = ANY('{2,3,4,5,6}');
  -- Indicaciones «Con IA» (se añaden o se actualizan por su clave)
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
  -- Cuestionario del tutor
  -- Fichas de actuación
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

