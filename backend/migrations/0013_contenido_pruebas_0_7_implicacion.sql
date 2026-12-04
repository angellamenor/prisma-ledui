-- Versión 0.7 del contenido, creada a partir de 0.6 con la hoja «regulacion.xlsx, implicacion.xlsx».
-- Generada por tools/contenido.py: no la edites a mano; cambia la hoja y vuelve a generarla.
-- Dimensiones sustituidas · test [3, 6] · observación [3, 6] · fichas [3, 6] · medidas [3, 6]
DO $mig$
DECLARE rid int; iid int; sid int;
BEGIN
  rid := clone_release((SELECT id FROM release WHERE version = '0.6'), '0.7');
  UPDATE release SET notes = 'Implicación (principio del DUA) sustituye a Pensamiento crítico; Regulación deja el interés y la regla 9 a Implicación (borrador 2)' WHERE id = rid;
  DELETE FROM class_measure WHERE release_id = rid AND dimension_num = ANY('{3,6}');
  DELETE FROM action_sheet WHERE release_id = rid AND dimension_num = ANY('{3,6}');
  DELETE FROM observation_item WHERE release_id = rid AND dimension_num = ANY('{3,6}');
  DELETE FROM test_item WHERE release_id = rid AND dimension_num = ANY('{3,6}');
  -- Indicaciones «Con IA» (se añaden o se actualizan por su clave)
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
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-IMP-R9', 'Conectar con situaciones reales (regla 9)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 9 de CONEXIÓN PROFESIONAL Y CONTEXTUAL de LEdui:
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
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-IMP-R4R9', 'Tarea motivadora y sin presión (reglas 4 y 9)', 'Reescribe el siguiente enunciado aplicando las REGLAS 4 y 9 de LEdui de forma complementaria.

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
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-IMP-RETO', 'Tres niveles de reto para elegir (reglas 2 y 8)', 'A partir de la siguiente tarea, crea tres versiones con distinto nivel de reto, aplicando las REGLAS 2 y 8 de LEdui:
- Las tres trabajan el mismo objetivo de aprendizaje
- Versión 1 · Para empezar: con una pista o un ejemplo resuelto, y los pasos numerados
- Versión 2 · La tarea tal como está, con los pasos claros
- Versión 3 · Para ir más allá: una pregunta abierta, un caso nuevo o un producto propio (más profundidad, no más cantidad)
- Ponles nombres neutros (Camino A, B y C), sin etiquetas de nivel
- Indica que cualquiera puede elegir cualquier camino y cambiar si lo necesita
- No incluyas nombres ni datos de ningún alumno

TAREA ORIGINAL:
[Pega aquí tu tarea o tu enunciado]

Devuelve únicamente las tres versiones, sin explicaciones adicionales.', '{2,8}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-IMP-ELEGIR', 'Opciones para elegir contexto y formato (reglas 9 y 10)', 'A partir de la siguiente tarea, crea opciones para que el alumnado elija, aplicando las REGLAS 9 y 10 de LEdui:
- Tres contextos distintos para la misma tarea: uno de la vida diaria, uno del entorno (el barrio, la localidad o el mundo profesional) y uno relacionado con un interés habitual a esa edad
- Dos o tres formatos de entrega (escrito, esquema, audio, presentación…)
- Todas las opciones trabajan el mismo objetivo y se evalúan con los mismos criterios
- No cambies el contenido ni el nivel de exigencia de la tarea

TAREA ORIGINAL:
[Pega aquí tu tarea o tu enunciado]

NIVEL EDUCATIVO:
[Indica: Primaria, ESO, Bachillerato, FP…]

Devuelve únicamente la tarea con las opciones, sin explicaciones adicionales.', '{9,10}')
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-IMP-R8', 'Pregunta abierta de reflexión (regla 8)', 'Reescribe el siguiente enunciado aplicando únicamente la REGLA 8 de PENSAMIENTO CRÍTICO Y REFLEXIÓN de LEdui:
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
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-IMP-DILEMA', 'Dilema breve para debatir (reglas 8 y 9)', 'Crea un dilema breve relacionado con el siguiente contenido, aplicando las REGLAS 8 y 9 de LEdui:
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
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums) VALUES (rid, 'P-IMP-PROYECTO', 'Reto de profundización (reglas 8 y 6)', 'A partir de la siguiente unidad, diseña un reto de profundización para quien necesite más desafío, aplicando las REGLAS 8 y 6 de LEdui:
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
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'REG-03', 3, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Después del recreo', 'Vuelves del recreo enfadado o disgustado por algo que ha pasado. ¿Qué te pasa en la clase siguiente?', NULL, 11) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Se me pasa pronto y trabajo como siempre.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me cuesta un rato, pero después trabajo.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No puedo concentrarme en toda la clase.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Necesito salir un momento para calmarme.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'REG-04', 3, 'situation', '{secundaria,bachillerato,fp,otros}', 'Situación · Antes de un examen', 'Tienes un examen dentro de un rato y lo has estudiado. ¿Qué te pasa normalmente?', NULL, 12) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Estoy tranquilo.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Estoy un poco nervioso, pero lo hago bien.', NULL, 0.0, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me pongo tan nervioso que dejo preguntas sin hacer aunque las sepa.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me bloqueo al empezar y me cuesta mucho arrancar.', NULL, 1.0, 4);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'IMP-01', 6, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Una tarea que ya sabes hacer', 'El profesor manda una tarea que ya sabes hacer muy bien. ¿Qué haces?', NULL, 21) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'La hago con cuidado, igual que las demás.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'La hago rápido y espero a los demás.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me aburro y la hago sin ganas o la dejo a medias.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'IMP-02', 6, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Una tarea que cuesta', 'La tarea de hoy es difícil y no te sale a la primera. ¿Qué haces?', NULL, 22) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo vuelvo a intentar o pido una pista.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo intento un poco y después espero a que lo corrijan.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Lo dejo: total, no me va a salir.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'IMP-03', 6, 'situation', '{primaria,secundaria,bachillerato,fp,otros}', 'Situación · Un tema nuevo', 'Empezáis un tema nuevo en clase. ¿Qué piensas?', NULL, 23) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Tengo curiosidad por ver de qué va.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me da igual, lo haré como siempre.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Pienso que no me va a servir para nada.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) VALUES (rid, 'IMP-04', 6, 'situation', '{secundaria,bachillerato,fp,otros}', 'Situación · Elegir el trabajo', 'Os dejan elegir entre varios temas para un trabajo, o proponer uno vuestro. ¿Qué haces?', NULL, 24) RETURNING id INTO iid;
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Elijo uno que me interesa y me pongo con ganas.', NULL, 0.0, 1);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Elijo el que parezca más fácil.', NULL, 0.5, 2);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'Me cuesta igual ponerme, elija el que elija.', NULL, 1.0, 3);
  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, 9);
  -- Cuestionario del tutor
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-1', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando comete un error o algo no le sale, deja la tarea o se bloquea.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-2', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'En los momentos de ruido o de mucho movimiento (cambios de clase, trabajo en grupo, entradas y salidas), deja de trabajar o pide salir.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-3', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando algo no sale como esperaba (pierde en un juego, se suspende una actividad), le cuesta mucho calmarse.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-4', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Ante una actividad nueva, su nerviosismo le impide empezar.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-5', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Después de un momento de enfado o de agobio, necesita más tiempo que el resto para volver a la actividad.', false, 5);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-1', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Deja las tareas a medias aunque tiene lo necesario para terminarlas.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-2', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando la tarea es de repaso o de algo que ya domina, la hace sin cuidado o desconecta.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-3', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Termina antes que el grupo y después se distrae o se aburre.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-4', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Ante una tarea que le exige esfuerzo, la abandona sin probar otra forma ni pedir ayuda.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-5', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Participa poco, salvo cuando el tema conecta con sus intereses o con algo real.', false, 5);
  -- Fichas de actuación
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 3, 2, '{4}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Avisa con antelación de lo que puede inquietarle: un examen, un cambio, una actividad con ruido o una salida.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Corrige señalando primero lo que está bien y después el siguiente paso. Presenta el error como parte del aprendizaje.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda con él una señal discreta para pedir una pausa breve y un sitio donde hacerla, mejor dentro del aula.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Cuida el ruido y la luz en los momentos de trabajo individual. Si le molestan, siéntalo lejos de la puerta y de la ventana.', 4);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-CORREGIR';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 3, 3, '{4}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda un espacio de calma con normas claras y anticipadas: cuándo puede ir, cuánto tiempo y cómo vuelve a la tarea.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Prepara con él y con orientación un plan de regulación: qué señales avisan de que se está agobiando, qué le ayuda y qué hacer en cada caso.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Reduce los estímulos de su entorno de trabajo: sitio estable, protectores auditivos si los necesita y materiales sin elementos innecesarios. El trabajo en grupo, en espacios tranquilos.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Da la retroalimentación siempre con la misma estructura y el mismo tono: primero lo conseguido y después una sola mejora.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda con la familia la misma forma de anticipar los cambios y de ayudarle a calmarse en casa y en el centro.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-ANTICIPAR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-CORREGIR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 6, 2, '{9,8}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Al empezar cada tarea, explica para qué sirve con un ejemplo real o cercano.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Ajusta el reto: una versión con una pista para empezar y otra con una pregunta para ir más allá.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Deja que elija algo de la tarea: el tema, el ejemplo, el orden o la forma de entregarla.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Reconoce el esfuerzo y el progreso, no solo el resultado.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si también tiene apoyo en regulación emocional, plantea los retos como opcionales y sin penalizar el error.', 5);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-R9';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-RETO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-R8';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 6, 3, '{9,8,6}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa sus intereses como puerta de entrada a los contenidos, de forma planificada en cada unidad.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda con él metas cortas y visibles, y revisad juntos el progreso cada semana.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si la tarea se le queda grande, divídela en retos cortos que pueda conseguir, con una pista para empezar.', 3);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si la tarea se le queda corta, cámbiala por un reto de profundización con un producto propio, no por más cantidad de lo mismo.', 4);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa agrupamientos flexibles para que trabaje con compañeros que comparten su interés.', 5);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si la tarea se le queda corta de forma habitual, valora con orientación medidas de enriquecimiento más amplias.', 6);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-R4R9';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-ELEGIR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-PROYECTO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 4 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-DILEMA';
  -- Medidas para toda la clase
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-REG', 3, 'Clima previsible y tranquilo para todo el grupo: avisar de los cambios, momentos de trabajo en silencio, corregir empezando por lo que está bien y posibilidad de una pausa breve.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-IMP', 6, 'Tareas con sentido y con el reto ajustado para todo el grupo: explicar para qué sirve cada tarea, ofrecer dos o tres caminos con distinto nivel de reto y dejar elegir algo (el tema, el ejemplo o el formato).', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-RETO'));
  -- Las indicaciones que ya no usa ninguna ficha ni medida se quitan
  DELETE FROM ai_prompt p WHERE p.release_id = rid
    AND NOT EXISTS (SELECT 1 FROM sheet_prompt sp WHERE sp.prompt_id = p.id)
    AND NOT EXISTS (SELECT 1 FROM class_measure m WHERE m.prompt_id = p.id);
  -- Cambios que no están en la hoja (archivo --sql-extra)
  -- Implicación sustituye a Pensamiento crítico como sexta dimensión (de apoyo, como las demás).
  UPDATE dimension SET code = 'implicacion', name = 'Implicación', short_name = 'Implicación', kind = 'support',
         question = '¿Encuentra sentido a las tareas? ¿El reto se ajusta a lo que necesita para implicarse?',
         in_orient_rule = false
   WHERE release_id = rid AND num = 6;
  -- La regla 9 (conexión con el entorno) pasa de Regulación a Implicación, junto con la regla 8.
  UPDATE ledui_rule SET dimension_num = 6 WHERE release_id = rid AND num = 9;
  -- Regla de convivencia: con Regulación alta, los retos son opcionales y sin penalizar el error.
  DELETE FROM coexistence_rule WHERE release_id = rid AND key = 'C-REG-CRIT';
  INSERT INTO coexistence_rule (release_id, key, condition, effect, applies_to) VALUES (rid, 'C-REG-IMP',
    '{"all": [{"dim": 3, "min_level": 3}, {"dim": 6, "min_level": 2}]}',
    'Los retos se plantean como opcionales, con un camino para empezar y sin penalizar el error.', '{6}');
  PERFORM publish_release(rid);
END $mig$;

