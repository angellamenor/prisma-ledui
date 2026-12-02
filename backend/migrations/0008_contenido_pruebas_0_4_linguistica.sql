-- Versión 0.4 del contenido, creada a partir de 0.3 con la hoja «linguistica.xlsx».
-- Generada por tools/contenido.py: no la edites a mano; cambia la hoja y vuelve a generarla.
-- Dimensiones sustituidas · test [1] · observación [1] · fichas [1] · medidas [1]
DO $mig$
DECLARE rid int; iid int; sid int;
BEGIN
  rid := clone_release((SELECT id FROM release WHERE version = '0.3'), '0.4');
  UPDATE release SET notes = 'Pruebas + Lingüística real (borrador 1) para la demo' WHERE id = rid;
  DELETE FROM class_measure WHERE release_id = rid AND dimension_num = ANY('{1}');
  DELETE FROM action_sheet WHERE release_id = rid AND dimension_num = ANY('{1}');
  DELETE FROM observation_item WHERE release_id = rid AND dimension_num = ANY('{1}');
  DELETE FROM test_item WHERE release_id = rid AND dimension_num = ANY('{1}');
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
  -- Cuestionario del tutor
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-1', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Interpreta al pie de la letra frases hechas, ironías o bromas (por ejemplo, entiende «échale un ojo» de forma literal).', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-2', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Necesita que le repitan o le digan con otras palabras las instrucciones orales para empezar la tarea.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-3', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Hace o responde algo distinto de lo que se le pide porque ha entendido otra cosa.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-4', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Se pierde en las explicaciones o los textos largos y no sabe decir cuál es la idea principal.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-LIN-5', 1, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Tiene dificultades con las palabras técnicas o nuevas del tema, aunque ya se hayan explicado.', false, 5);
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
  -- Medidas para toda la clase
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-LIN', 1, 'Enunciados claros para todo el grupo: frases cortas, sin frases hechas ni dobles sentidos, y cada palabra técnica explicada con un ejemplo. Glosario del tema siempre a la vista.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-R1R3'));
  -- Las indicaciones que ya no usa ninguna ficha ni medida se quitan
  DELETE FROM ai_prompt p WHERE p.release_id = rid
    AND NOT EXISTS (SELECT 1 FROM sheet_prompt sp WHERE sp.prompt_id = p.id)
    AND NOT EXISTS (SELECT 1 FROM class_measure m WHERE m.prompt_id = p.id);
  PERFORM publish_release(rid);
END $mig$;

