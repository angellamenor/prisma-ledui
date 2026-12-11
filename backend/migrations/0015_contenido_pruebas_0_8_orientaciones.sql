-- Versión 0.8 del contenido, creada a partir de 0.7 con la hoja «linguistica.xlsx, estructura.xlsx, regulacion.xlsx, multimodal.xlsx, social.xlsx, implicacion.xlsx».
-- Generada por tools/contenido.py: no la edites a mano; cambia la hoja y vuelve a generarla.
-- Dimensiones sustituidas · test [1, 2, 3, 4, 5, 6] · observación [1, 2, 3, 4, 5, 6] · fichas [1, 2, 3, 4, 5, 6] · medidas [1, 2, 3, 4, 5, 6]
DO $mig$
DECLARE rid int; iid int; sid int;
BEGIN
  rid := clone_release((SELECT id FROM release WHERE version = '0.7'), '0.8');
  UPDATE release SET notes = 'Orientaciones revisadas: indicaciones IA genéricas (mejora o ampliación, dónde se aplican, materiales clave, edad del alumnado) y 3 pautas en el aula por dimensión y nivel' WHERE id = rid;
  DELETE FROM class_measure WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  DELETE FROM action_sheet WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  DELETE FROM observation_item WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  DELETE FROM test_item WHERE release_id = rid AND dimension_num = ANY('{1,2,3,4,5,6}');
  -- Indicaciones «Con IA» (se añaden o se actualizan por su clave)
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-LIN-R1', 'Lenguaje claro', 'Reescribe el siguiente material aplicando la REGLA 1 de CLARIDAD LINGÜÍSTICA de LEdui:
- Usa frases cortas, con una sola idea en cada frase
- Usa la voz activa y el orden sujeto, verbo y complemento
- Usa vocabulario cotidiano. Si un tecnicismo es necesario, mantenlo y explícalo entre paréntesis la primera vez que aparece
- Cambia las frases hechas, metáforas, ironías y dobles sentidos por expresiones literales
- Di exactamente qué hay que hacer o qué se quiere decir, sin dar nada por supuesto
- Si es un examen o una tarea que se evalúa: no expliques las palabras técnicas que forman parte de lo que se evalúa y respeta el orden de las preguntas y su puntuación
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material reescrito, sin explicaciones adicionales.', '{1}', 'mejora', '{explicaciones,textos,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-LIN-FIGURADO', 'Detectar frases hechas e ironías', 'Revisa el siguiente material aplicando la REGLA 1 de CLARIDAD LINGÜÍSTICA de LEdui y localiza las frases hechas, metáforas, ironías y dobles sentidos.
Para cada uno, indica:
- La expresión, tal como aparece
- Qué quiere decir, de forma literal
- Una alternativa literal y breve para sustituirla

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente una tabla con tres columnas: expresión, qué quiere decir y alternativa.', '{1}', 'mejora', '{explicaciones,textos,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-LIN-GLOSARIO', 'Glosario del tema', 'A partir del siguiente material, crea un glosario aplicando la REGLA 1 de CLARIDAD LINGÜÍSTICA de LEdui:
- Elige las palabras técnicas o poco frecuentes que hacen falta para entender el tema
- Define cada una en una frase corta, con vocabulario cotidiano y sin usar otras palabras técnicas
- Añade a cada una un ejemplo de la vida diaria
- Ordénalas alfabéticamente

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el glosario, en una tabla con tres columnas: palabra, qué significa y ejemplo.', '{1}', 'ampliacion', '{explicaciones,textos}', true)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-LIN-R1R3', 'Lenguaje claro y bien ordenado', 'Reescribe el siguiente material aplicando las REGLAS 1 y 3 de LEdui de forma complementaria.

REGLA 1 · CLARIDAD LINGÜÍSTICA:
- Usa frases cortas, con una sola idea en cada frase
- Usa la voz activa y el orden sujeto, verbo y complemento
- Usa vocabulario cotidiano. Si un tecnicismo es necesario, mantenlo y explícalo entre paréntesis la primera vez que aparece
- Cambia las frases hechas, metáforas, ironías y dobles sentidos por expresiones literales
- Di exactamente qué hay que hacer o qué se quiere decir, sin dar nada por supuesto

REGLA 3 · COHERENCIA EXPOSITIVA:
- Empieza con una frase que diga de qué trata o qué se va a hacer
- Ordena el contenido con una introducción, un desarrollo y un cierre
- Usa conectores que orienten: «primero», «después», «además», «por último», «recuerda que»
- Termina con un recordatorio de lo más importante en una o dos frases

IMPORTANTE:
- Si es un examen o una tarea que se evalúa: no expliques las palabras técnicas que forman parte de lo que se evalúa y respeta el orden de las preguntas y su puntuación
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material reescrito, sin explicaciones adicionales.', '{1,3}', 'mejora', '{explicaciones,textos,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-LIN-RECUERDA', 'Cuadro «Lo más importante»', 'A partir del siguiente material, crea un cuadro «Lo más importante» para poner al final, aplicando las REGLAS 1 y 3 de LEdui:
- Entre 3 y 5 ideas clave, cada una en una frase corta y literal
- En el mismo orden en que aparecen en el material
- Sin añadir contenido nuevo

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el cuadro, sin explicaciones adicionales.', '{1,3}', 'ampliacion', '{explicaciones,textos}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-EST-R2', 'Pasos numerados', 'Reorganiza el siguiente material aplicando la REGLA 2 de ESTRUCTURA GUIADA de LEdui:
- Organiza la información en pasos numerados, con una sola acción en cada paso
- Destaca en negrita el título de cada paso
- Ordena los pasos de forma lógica y deja claro por dónde se empieza
- Si hay sub-pasos, usa viñetas dentro de cada paso numerado
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material organizado en pasos, sin explicaciones adicionales.', '{2}', 'mejora', '{explicaciones,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-EST-AGENDA', 'Agenda de la sesión', 'A partir de la planificación de la sesión, crea una agenda para proyectar o escribir en la pizarra, aplicando la REGLA 2 de ESTRUCTURA GUIADA de LEdui:
- Entre 3 y 6 momentos, en el orden en que van a ocurrir
- Para cada momento: un título de 2 a 4 palabras, qué se hace en una frase corta y cuánto dura
- Marca con la palabra «CAMBIO» lo que sea distinto de lo habitual (otro espacio, otro profesor, una actividad nueva)
- Sugiere un pictograma de ARASAAC para cada momento (solo el nombre que buscarías en arasaac.org)
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

PLANIFICACIÓN DE LA SESIÓN:
[Pega aquí tu planificación o tu material de la sesión]

Devuelve únicamente la agenda, en una tabla con cuatro columnas: momento, qué hacemos, duración y pictograma.', '{2}', 'ampliacion', '{explicaciones}', true)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-EST-QUE', 'Cuadro «Qué vas a aprender»', 'A partir del siguiente material, crea un cuadro breve para poner al principio, aplicando la REGLA 6 de INTENCIÓN PEDAGÓGICA de LEdui:
- «¿Qué vas a aprender?»: el objetivo en una o dos frases
- «¿Qué tienes que entregar?»: formato, extensión y cómo se entrega (si hay entrega)
- «¿Cómo se va a evaluar?»: los criterios, en frases cortas (si se evalúa)
- «¿Cuánto tiempo necesitarás?»: una estimación realista

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el cuadro, sin explicaciones adicionales.', '{6}', 'ampliacion', '{explicaciones,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-EST-R2R5R6', 'Material para trabajar sin ayuda', 'Reescribe el siguiente material aplicando las REGLAS 2, 5 y 6 de LEdui de forma complementaria.

REGLA 6 · INTENCIÓN PEDAGÓGICA:
- Empieza diciendo qué se va a aprender, qué hay que entregar y cuánto tiempo hace falta

REGLA 2 · ESTRUCTURA GUIADA:
- Organiza la información en pasos numerados, con una sola acción en cada paso
- Destaca en negrita el título de cada paso
- Ordena los pasos de forma lógica y deja claro por dónde se empieza
- Si hay sub-pasos, usa viñetas dentro de cada paso numerado

REGLA 5 · APRENDIZAJE AUTÓNOMO:
- Explica dentro del propio texto los conceptos que el alumnado puede no conocer
- Anticipa las dudas más probables y respóndelas («Si no sabes cómo seguir…», «Si terminas antes…»)
- Indica qué recursos se pueden usar (apuntes, glosario, calculadora…)

IMPORTANTE:
- Redáctalo como si no hubiera nadie a quien preguntar
- Si es un examen: no añadas pistas que den la respuesta
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material adaptado, sin explicaciones adicionales.', '{2,5,6}', 'mejora', '{textos,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-EST-DIVIDIR', 'Dividir una tarea larga en partes', 'Divide el siguiente material en partes más pequeñas, aplicando las REGLAS 2 y 6 de LEdui:
- Entre 3 y 5 partes, cada una con un resultado que se pueda comprobar
- Para cada parte: qué hay que hacer en pasos numerados, qué se entrega y cuánto tiempo lleva
- Añade al final una lista de comprobación con casillas (☐) para marcar cada parte terminada
- Mantén el mismo producto final y los mismos criterios de evaluación
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material dividido y la lista de comprobación, sin explicaciones adicionales.', '{2,6}', 'mejora', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-EST-EJEMPLO', 'Ejemplo resuelto', 'A partir del siguiente material, crea un ejemplo resuelto paso a paso, aplicando la REGLA 5 de APRENDIZAJE AUTÓNOMO de LEdui:
- Un ejercicio parecido, pero no igual, a los del material
- Resuelto en pasos numerados, explicando en cada paso qué se hace y por qué
- Al final, un consejo breve para cuando lo intente solo

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el ejemplo resuelto, sin explicaciones adicionales.', '{5}', 'ampliacion', '{explicaciones,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-REG-R4', 'Tono cercano y el error como aprendizaje', 'Reescribe el siguiente material aplicando la REGLA 4 de TONO Y MOTIVACIÓN de LEdui:
- Cambia el tono formal o imperativo por uno cercano y empático, tuteando al alumnado
- Añade mensajes de ánimo breves («Puedes hacerlo», «Es normal que al principio cueste»)
- Presenta el error como parte del aprendizaje
- Sin ironías, exageraciones ni bromas que se puedan entender al pie de la letra
- Si usas emojis, como mucho 1 o 2 y siempre con el mismo significado (✅ hecho, 💡 pista)
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material con el tono transformado, sin explicaciones adicionales.', '{4}', 'mejora', '{explicaciones,textos,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-REG-CORREGIR', 'Corregir sin desmotivar', 'Reescribe los comentarios de corrección del siguiente material aplicando la REGLA 4 de TONO Y MOTIVACIÓN de LEdui:
- Empieza siempre por algo concreto que esté bien hecho
- Señala una sola mejora cada vez, la más importante, y explica cómo hacerla
- Presenta el error como parte del aprendizaje, sin juicios sobre la persona
- Frases cortas y literales, sin ironía
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente los comentarios reescritos, sin explicaciones adicionales.', '{4}', 'mejora', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-REG-ANTICIPAR', 'Texto para anticipar', 'Escribe un texto breve para anticipar al alumnado una situación nueva o un cambio, aplicando las REGLAS 2 y 4 de LEdui:
- Explica de forma literal qué va a pasar, cuándo, dónde y con quién
- Ordena lo que va a ocurrir en pasos numerados
- Incluye qué puede hacer si se siente incómodo y a quién puede avisar
- Tono tranquilo y cercano, en primera persona («Mañana voy a…»), sin dramatizar
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

SITUACIÓN:
[Describe el cambio o la situación nueva: un examen, una excursión, otro profesor…]

Devuelve únicamente el texto de anticipación, sin explicaciones adicionales.', '{2,4}', 'ampliacion', '{explicaciones,tareas}', true)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-REG-CALMA', 'Tarjeta «Si me agobio»', 'Crea una tarjeta breve «Si me agobio» para tener a mano durante el siguiente material, aplicando las REGLAS 2 y 4 de LEdui:
- Entre 3 y 5 pasos numerados y muy cortos: parar, respirar, pedir una pausa con la señal acordada y volver a la tarea
- Qué parte del material puede hacer primero para recuperar la confianza
- Tono tranquilo, en primera persona («Paro y respiro»)
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente la tarjeta, sin explicaciones adicionales.', '{2,4}', 'ampliacion', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-MUL-R10', 'Varias formas de entregar', 'Reescribe el siguiente material aplicando la REGLA 10 de RECURSOS MULTIMEDIA Y MULTIMODALES de LEdui:
- Ofrece entre 3 y 5 formatos de entrega: escrito, visual (esquema, infografía, presentación), audio o vídeo
- Indica brevemente las características de cada formato (duración, extensión…)
- Deja claro que todos los formatos valen lo mismo y se evalúan con los mismos criterios
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material con las opciones de entrega, sin explicaciones adicionales.', '{10}', 'mejora', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-MUL-ESQUEMA', 'Esquema visual', 'Convierte el siguiente material en un esquema visual, aplicando la REGLA 10 de RECURSOS MULTIMEDIA Y MULTIMODALES de LEdui:
- Elige el organizador gráfico que mejor encaje: mapa conceptual, línea de tiempo, tabla comparativa, causa-efecto o ciclo
- Como mucho 7 elementos, cada uno con 1 a 5 palabras
- Indica cómo se conectan los elementos (flechas y una palabra que explique la relación)
- Sugiere un pictograma de ARASAAC para cada elemento (solo el nombre que buscarías en arasaac.org)
- Mantén las ideas principales, sin añadir contenido nuevo

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el esquema (en texto o en formato Mermaid) y la lista de pictogramas.', '{10}', 'ampliacion', '{explicaciones,textos}', true)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-MUL-PICTOS', 'Pasos con pictogramas', 'Convierte las instrucciones del siguiente material en una secuencia visual de pasos, aplicando las REGLAS 2 y 10 de LEdui:
- Entre 3 y 8 pasos, una acción en cada uno
- Cada paso: número, frase muy corta que empiece por un verbo y el nombre de un pictograma de ARASAAC para buscarlo en arasaac.org
- El último paso indica qué hacer al terminar
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente la secuencia, en una tabla con tres columnas: paso, qué hago y pictograma.', '{2,10}', 'ampliacion', '{explicaciones,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-MUL-EVALUAR', 'Otras formas de demostrar lo aprendido', 'A partir de la siguiente actividad de evaluación, propón formas alternativas de demostrar lo aprendido, aplicando la REGLA 10 de LEdui:
- Entre 2 y 4 alternativas (oral, esquema, demostración práctica, vídeo, presentación…)
- Para cada una: qué hay que hacer y cómo se aplican los MISMOS criterios de evaluación
- No rebajes la exigencia ni cambies lo que se evalúa

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (la tarea o el examen, con sus criterios):
[Pega aquí tu material]

Devuelve únicamente las alternativas, sin explicaciones adicionales.', '{10}', 'ampliacion', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-SOC-R7', 'Trabajo con otros, con estructura', 'Reescribe el siguiente material aplicando la REGLA 7 de APRENDIZAJE COLABORATIVO de LEdui:
- Sugiere opciones de trabajo en pareja o en grupo, sin imponerlas
- Propón fases claras: pensar solo, compartir en pareja y poner en común
- Si hay trabajo con otros, especifica los roles y qué hace cada uno
- Incluye una alternativa individual equivalente («Si lo prefieres…»)
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material con las opciones colaborativas, sin explicaciones adicionales.', '{7}', 'mejora', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-SOC-ROLES', 'Organización del equipo: tarjetas de roles', 'Crea tarjetas de roles para trabajar en grupo el siguiente material, aplicando las REGLAS 7 y 2 de LEdui:
- Entre 2 y 4 roles (por ejemplo: quien lee, quien escribe, quien controla el tiempo, quien presenta)
- Para cada rol: nombre, qué hace en pasos numerados y una frase que puede usar («¿Seguimos con el paso 2?»)
- Indica cómo y cuándo se cambian los roles
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente las tarjetas de roles, sin explicaciones adicionales.', '{7,2}', 'ampliacion', '{tareas}', true)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-SOC-SITUACION', 'Explicar una situación social', 'Explica de forma literal la siguiente situación social del aula, para trabajarla con el alumnado, aplicando las REGLAS 1 y 7 de LEdui:
- Qué está pasando, en frases cortas
- Qué suelen pensar o esperar las demás personas, y por qué
- Dos o tres cosas que se pueden hacer o decir, con frases de ejemplo
- Sin juicios sobre la persona, sin ironía y sin dobles sentidos
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

SITUACIÓN:
[Por ejemplo: pedir ayuda a un compañero, no estar de acuerdo en un grupo, esperar el turno]

Devuelve únicamente la explicación, sin explicaciones adicionales.', '{1,7}', 'ampliacion', '{explicaciones}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-R9', 'Conectar con situaciones reales', 'Reescribe el siguiente material aplicando la REGLA 9 de CONEXIÓN PROFESIONAL Y CONTEXTUAL de LEdui:
- Abre el material con un contexto real: cotidiano, del entorno o profesional
- Explica para qué sirve lo que se aprende en situaciones concretas
- Si es posible, plantea los ejercicios como casos reales que alguien resolvería
- Si te indico un tema de interés, úsalo como contexto
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

TEMA DE INTERÉS (opcional):
[Por ejemplo: los trenes, el fútbol, los videojuegos]

Devuelve únicamente el material con el contexto integrado, sin explicaciones adicionales.', '{9}', 'mejora', '{explicaciones,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-R8', 'Pregunta abierta de reflexión', 'Añade al siguiente material una pregunta abierta de reflexión, aplicando la REGLA 8 de PENSAMIENTO CRÍTICO Y REFLEXIÓN de LEdui:
- Que NO tenga una respuesta única e invite a analizar, valorar o conectar con la propia experiencia
- Con un encabezado como «Para pensar:»
- Empieza por «¿Por qué crees que…?», «¿Qué pasaría si…?» o «¿En qué situaciones…?»
- Plantéala como opcional y deja claro que no hay una respuesta correcta
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material con la pregunta, sin explicaciones adicionales.', '{8}', 'mejora', '{textos,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-CONEXION', 'Caja de conexión profesional', 'A partir del siguiente material, crea una caja «¿Para qué sirve esto?» para poner al principio, aplicando la REGLA 9 de CONEXIÓN PROFESIONAL Y CONTEXTUAL de LEdui:
- Dos o tres situaciones reales donde se usa lo que se aprende: una cotidiana, una del entorno y una profesional
- Para cada una, una frase sobre quién lo usa y para qué
- Una pregunta final que conecte con su vida («¿Dónde lo has visto tú?»)

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente la caja, sin explicaciones adicionales.', '{9}', 'ampliacion', '{explicaciones,textos}', true)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-RETO', 'Tres caminos con distinto reto', 'A partir del siguiente material, crea tres versiones con distinto nivel de reto, aplicando las REGLAS 2 y 8 de LEdui:
- Las tres trabajan el mismo objetivo de aprendizaje
- Camino A · Para empezar: con una pista o un ejemplo resuelto, y los pasos numerados
- Camino B · La tarea tal como está, con los pasos claros
- Camino C · Para ir más allá: una pregunta abierta, un caso nuevo o un producto propio (más profundidad, no más cantidad)
- Nombres neutros (Camino A, B y C), sin etiquetas de nivel; cualquiera puede elegir o cambiar de camino
- No incluyas nombres ni datos de ningún alumno

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente las tres versiones, sin explicaciones adicionales.', '{2,8}', 'ampliacion', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-R4R9', 'Material motivador y sin presión', 'Reescribe el siguiente material aplicando las REGLAS 4 y 9 de LEdui de forma complementaria.

REGLA 9 · CONEXIÓN PROFESIONAL Y CONTEXTUAL:
- Abre el material con un contexto real: cotidiano, del entorno o profesional
- Explica para qué sirve lo que se aprende en situaciones concretas
- Si es posible, plantea los ejercicios como casos reales que alguien resolvería

REGLA 4 · TONO Y MOTIVACIÓN:
- Cambia el tono formal o imperativo por uno cercano y empático, tuteando al alumnado
- Añade mensajes de ánimo breves («Puedes hacerlo», «Es normal que al principio cueste»)
- Presenta el error como parte del aprendizaje
- Sin ironías, exageraciones ni bromas que se puedan entender al pie de la letra
- Si usas emojis, como mucho 1 o 2 y siempre con el mismo significado (✅ hecho, 💡 pista)

IMPORTANTE:
- Avisa al principio de cualquier parte que pueda resultar difícil o nueva
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

TEMA DE INTERÉS (opcional):
[Indica un tema]

Devuelve únicamente el material adaptado, sin explicaciones adicionales.', '{4,9}', 'mejora', '{explicaciones,tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-ELEGIR', 'Opciones para elegir contexto y formato', 'Reescribe el siguiente material con opciones para que el alumnado elija, aplicando las REGLAS 9 y 10 de LEdui:
- Tres contextos para la misma tarea: uno de la vida diaria, uno del entorno o del mundo profesional y uno relacionado con un interés habitual a esa edad
- Dos o tres formatos de entrega (escrito, esquema, audio, presentación…)
- Todas las opciones trabajan el mismo objetivo y se evalúan con los mismos criterios
- No cambies el contenido ni el nivel de exigencia

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la longitud de las frases. Si el material es largo para esa edad, propón al final cómo dividirlo, sin quitar contenido.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el material con las opciones, sin explicaciones adicionales.', '{9,10}', 'mejora', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-PROYECTO', 'Reto de profundización', 'A partir del siguiente material, diseña un reto de profundización para quien necesite más desafío, aplicando las REGLAS 8 y 6 de LEdui:
- Una pregunta de investigación abierta, relacionada con el tema
- Qué se va a aprender, qué hay que entregar (con al menos dos formatos posibles) y cuánto tiempo llevará
- Pasos para organizar la investigación
- Una pregunta final de metacognición: qué ha aprendido y cómo lo ha aprendido
- Que profundice en el contenido, no que añada más cantidad de lo mismo

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el reto, sin explicaciones adicionales.', '{8,6}', 'ampliacion', '{tareas}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, 'P-IMP-DILEMA', 'Dilema breve para debatir', 'A partir del siguiente material, crea un dilema breve para debatir, aplicando las REGLAS 8 y 9 de LEdui:
- Una situación realista, cotidiana o profesional, en 4 a 6 frases
- Dos o tres opciones razonables, sin que ninguna sea claramente la correcta
- Tres preguntas para argumentar: qué harías, por qué y qué consecuencias tendría
- Una alternativa para quien prefiera no posicionarse en público: responder por escrito

PARA QUIÉN:
{{alumnado}}.
Ajusta a esa edad el vocabulario, los ejemplos y la extensión: cuanto menor sea el alumnado, más breve y más visual.

TU MATERIAL (una explicación, un texto, una tarea o un examen):
[Pega aquí tu material]

Devuelve únicamente el dilema y las preguntas, sin explicaciones adicionales.', '{8,9}', 'ampliacion', '{explicaciones}', false)
    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,
      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;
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
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-REG-3', 3, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando algo no sale como esperaba (pierde en un juego, se suspende una actividad), le cuesta mucho calmarse.', false, 3);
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
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-1', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Deja las tareas a medias aunque tiene lo necesario para terminarlas.', false, 1);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-2', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Cuando la tarea es de repaso o de algo que ya domina, la hace sin cuidado o desconecta.', false, 2);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-3', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Termina antes que el grupo y después se distrae o se aburre.', false, 3);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-4', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Ante una tarea que le exige esfuerzo, la abandona sin probar otra forma ni pedir ayuda.', false, 4);
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES (rid, 'O-IMP-5', 6, '{infantil,primaria,secundaria,bachillerato,fp,otros}', 'Participa poco, salvo cuando el tema conecta con sus intereses o con algo real.', false, 5);
  -- Fichas de actuación
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 1, 2, '{1,3}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Antes de una tarea o un examen, cambia las frases hechas e ironías del enunciado por instrucciones literales: «échale un ojo» pasa a «lee».', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Da las instrucciones importantes en frases cortas y escríbelas también en la pizarra.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Explica cada palabra técnica nueva con un ejemplo de la vida diaria.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-R1';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-FIGURADO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-GLOSARIO';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 1, 3, '{1,3}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Escribe todos tus materiales con lenguaje claro: una idea por frase, voz activa y palabras cotidianas.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Ten el glosario del tema siempre a la vista, con el significado y un ejemplo de cada palabra.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Antes de que empiece, pídele que te diga con sus palabras qué tiene que hacer.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-R1R3';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-FIGURADO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-GLOSARIO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 4 FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-RECUERDA';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 2, 2, '{2,5,6}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Escribe en la pizarra los pasos de la tarea, numerados, y señala por dónde se empieza.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Al empezar la sesión, di qué se va a hacer y cuánto dura cada parte.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'A los pocos minutos, comprueba que ha empezado; si no, ayúdale con el primer paso, sin hacerlo por él.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-R2';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-AGENDA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-QUE';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 2, 3, '{2,5,6}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Ten la agenda de la sesión siempre a la vista y marca lo que ya está hecho.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Divide las tareas largas en partes, cada una con su entrega y su tiempo.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Avisa por escrito de los cambios de rutina y acuerda con él qué hacer si termina antes o se atasca.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-R2R5R6';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-DIVIDIR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-AGENDA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 4 FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-EJEMPLO';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 3, 2, '{4}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Avisa con antelación de exámenes, cambios y actividades con ruido.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Al corregir, di primero lo que está bien y después una sola mejora.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda con él una señal discreta para pedir una pausa breve dentro del aula.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-CORREGIR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-ANTICIPAR';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 3, 3, '{4}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda un espacio de calma con normas claras: cuándo puede ir, cuánto tiempo y cómo vuelve a la tarea.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Dale un sitio fijo y tranquilo, lejos de la puerta y la ventana, con protectores auditivos si los necesita.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Prepara con orientación y con la familia un mismo plan para anticipar cambios y ayudarle a calmarse.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-R4';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-CORREGIR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-ANTICIPAR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 4 FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-CALMA';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 4, 2, '{10}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acompaña cada explicación importante con un esquema, una imagen o una demostración.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Pon pictogramas de ARASAAC en la agenda y en las instrucciones clave (autoría: Sergio Palao, ARASAAC, CC BY-NC-SA).', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En una tarea de cada unidad, deja elegir cómo entregar: por escrito, en esquema, en audio o en presentación.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-R10';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-ESQUEMA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-PICTOS';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 4, 3, '{10}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Presenta cada contenido nuevo en dos formatos: texto y apoyo visual o audio.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa siempre los mismos esquemas y las mismas secuencias de pasos con pictogramas, para que los reconozca.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'En la evaluación, acepta otras formas de demostrar lo aprendido, con los mismos criterios.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-R10';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-ESQUEMA';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-PICTOS';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 4 FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-EVALUAR';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 5, 2, '{7}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Antes de trabajar en grupo, reparte los roles por escrito y explica qué hace cada uno.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Empieza por parejas que formes tú, antes que por grupos grandes.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Si en algún momento no puede trabajar con otros, ofrécele una alternativa individual equivalente.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-R7';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-ROLES';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 5, 3, '{7}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Dale una pareja estable y un compañero de referencia, elegido con él y preparado para ayudarle.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Enseña con ejemplos y práctica cómo pedir ayuda, esperar el turno y decir que no está de acuerdo.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Coordínate con orientación y con la familia, y actúa ante cualquier señal de aislamiento o de acoso.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-R7';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-ROLES';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-SITUACION';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 6, 2, '{9,8}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Empieza cada tarea diciendo para qué sirve, con un ejemplo real o cercano.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Ofrece dos caminos: uno con una pista para empezar y otro con una pregunta para ir más allá.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Deja que elija algo de la tarea: el tema, el ejemplo o la forma de entregarla.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-R9';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-R8';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-CONEXION';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 4 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-RETO';
  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, 6, 3, '{9,8,6}') RETURNING id INTO sid;
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Usa sus intereses como puerta de entrada a cada unidad.', 1);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Acuerda con él metas cortas y visibles, y revisad juntos el progreso cada semana.', 2);
  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, 'Ajusta el reto: si la tarea se le queda grande, divídela en retos cortos; si se le queda corta, cámbiala por un reto de profundización, no por más cantidad.', 3);
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 1 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-R4R9';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 2 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-ELEGIR';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 3 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-CONEXION';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 4 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-RETO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 5 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-PROYECTO';
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, 6 FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-DILEMA';
  -- Medidas para toda la clase
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-LIN', 1, 'Enunciados claros para todo el grupo: frases cortas, sin frases hechas ni dobles sentidos, y cada palabra técnica explicada con un ejemplo. Glosario del tema siempre a la vista.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-LIN-GLOSARIO'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-EST', 2, 'Agenda de la sesión en la pizarra, tareas en pasos numerados e indicar siempre por dónde empezar y qué se entrega.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-EST-AGENDA'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-REG', 3, 'Clima previsible y tranquilo para todo el grupo: avisar de los cambios, momentos de trabajo en silencio, corregir empezando por lo que está bien y posibilidad de una pausa breve.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-REG-ANTICIPAR'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-MUL', 4, 'Cada explicación con apoyo visual (esquema, imagen o demostración), pictogramas en la agenda y en las instrucciones clave, y al menos una tarea por unidad con varias formas de entrega.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-MUL-ESQUEMA'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-SOC', 5, 'Trabajo cooperativo con estructura para todo el grupo: roles definidos y por escrito, primero en parejas y con una alternativa individual equivalente.', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-SOC-ROLES'));
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES (rid, 'M-IMP', 6, 'Tareas con sentido y con el reto ajustado para todo el grupo: explicar para qué sirve cada tarea, ofrecer dos o tres caminos con distinto nivel de reto y dejar elegir algo (el tema, el ejemplo o el formato).', (SELECT id FROM ai_prompt WHERE release_id = rid AND key = 'P-IMP-RETO'));
  -- Las indicaciones que ya no usa ninguna ficha ni medida se quitan
  DELETE FROM ai_prompt p WHERE p.release_id = rid
    AND NOT EXISTS (SELECT 1 FROM sheet_prompt sp WHERE sp.prompt_id = p.id)
    AND NOT EXISTS (SELECT 1 FROM class_measure m WHERE m.prompt_id = p.id);
  PERFORM publish_release(rid);
END $mig$;

