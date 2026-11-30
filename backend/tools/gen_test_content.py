"""Genera la migración con el contenido de prueba «0.0 · pruebas» (locale es-pruebas).

Textos reconocibles como de prueba, longitudes realistas (algunas exageradas a propósito)
y todos los tipos de ítem. Puntuación según D10: 0 esperada · 1 dificultad típica · 0,5 otras.

Uso: python tools/gen_test_content.py > migrations/0005_contenido_pruebas.sql
"""

DIMS = {1: 'Lingüística', 2: 'Estructura', 3: 'Regulación', 4: 'Multimodal', 5: 'Social', 6: 'P. crítico'}
CODES = {1: 'LIN', 2: 'EST', 3: 'REG', 4: 'MUL', 5: 'SOC', 6: 'CRI'}
TYPES = ['choose_version', 'micro_task', 'situation', 'preference']
LABELS = {'choose_version': 'Elige la que te ayuda más', 'micro_task': '¿Qué quiere decir?',
          'situation': 'Situación · ¿Qué te ayuda?', 'preference': '¿Cómo te sientes?'}


def q(s):
    return "'" + s.replace("'", "''") + "'" if s is not None else 'NULL'


out = ["-- Contenido de PRUEBA para comprobar el funcionamiento (no es contenido real).",
       "-- Release propia con locale 'es-pruebas': solo la usa el entorno de staging.",
       "INSERT INTO release (id, version, locale, notes) VALUES (100, '0.0', 'es-pruebas', 'Contenido de prueba');"]

# Copia de la estructura base de la release 1
for t, cols in [('stage', 'code,name,student_test,weight_student,note,sort'),
                ('dimension', 'num,code,name,short_name,kind,question'),
                ('ledui_rule', 'num,name,description,dua_principle,dimension_num'),
                ('level_def', 'level,meaning,decree_equiv'),
                ('frequency_option', 'value,label'),
                ('priority_band', 'min_ratio,label')]:
    out.append(f"INSERT INTO {t} (release_id,{cols}) SELECT 100,{cols} FROM {t} WHERE release_id=1;")
out.append("INSERT INTO scoring_config (release_id,threshold_level2,threshold_level3,possible_l4_min,discrepancy_levels,"
           "min_answered_ratio,discrepancy_policy,l4_teacher_only) VALUES (100,0.35,0.65,0.85,2,0.5,'max',false);")

item_id = 1000
sort = 0
for d in range(1, 7):
    for i in range(1, 5):  # 4 ítems: los 3 primeros en todas las etapas con test, el 4.º solo Secundaria y FP
        item_id += 1
        sort += 1
        typ = TYPES[(d + i) % 4]
        stages = "{primaria,secundaria,fp}" if i <= 3 else "{secundaria,fp}"
        largo = ' Este enunciado es largo a propósito para comprobar que la pantalla lo muestra bien en una tableta pequeña sin cortar el texto.' if i == 2 else ''
        prompt = f'Pregunta de prueba {i} · {DIMS[d]}. ¿Qué opción eliges?{largo}'
        key = f'P-{CODES[d]}-{i}'
        out.append(f"INSERT INTO test_item (id,release_id,key,dimension_num,item_type,stages,category_label,prompt,audio_text,sort) VALUES "
                   f"({item_id},100,{q(key)},{d},{q(typ)},'{stages}',{q(LABELS[typ] + ' · prueba')},{q(prompt)},NULL,{sort});")
        if typ == 'choose_version':
            opts = [('Tarea A', 'Opción A: versión sin pasos (indica necesidad)', None, 1.0),
                    ('Tarea B', 'Opción B: versión en pasos (no indica necesidad)',
                     '[{"text":"Primer paso de prueba."},{"text":"Segundo paso de prueba."},{"text":"Tercer paso de prueba."}]', 0.0)]
        elif typ == 'micro_task':
            opts = [(None, 'Respuesta esperada (no indica necesidad)', None, 0.0),
                    (None, 'Interpretación literal (indica necesidad)', None, 1.0),
                    (None, 'Otra respuesta incorrecta (cuenta la mitad)', None, 0.5)]
        else:
            opts = [(None, 'Opción de prueba que no indica necesidad', None, 0.0),
                    (None, 'Opción de prueba que indica necesidad', None, 1.0),
                    (None, 'Opción de prueba intermedia', None, 0.5),
                    (None, 'Opción de prueba con un texto bastante más largo que las demás, que también indica necesidad', None, 1.0)]
        for k, (label, text, steps, score) in enumerate(opts, 1):
            out.append(f"INSERT INTO test_option (item_id,label,text,steps,score,sort) VALUES "
                       f"({item_id},{q(label)},{q(text)},{q(steps) + '::jsonb' if steps else 'NULL'},{score},{k});")
        out.append(f"INSERT INTO test_option (item_id,label,text,steps,score,sort) VALUES ({item_id},NULL,'No lo sé',NULL,NULL,9);")

for d in range(1, 7):
    for i in range(1, 6):
        out.append(f"INSERT INTO observation_item (release_id,key,dimension_num,stages,text,sort) VALUES "
                   f"(100,{q(f'O-{CODES[d]}-{i}')},{d},'{{infantil,primaria,secundaria,fp}}',"
                   f"{q(f'Conducta observable de prueba {i} · {DIMS[d]}.')},{i});")

pid = 1000
for d in range(1, 7):
    for lvl in (2, 3):
        pid += 1
        out.append(f"INSERT INTO ai_prompt (id,release_id,key,title,text,rule_nums) VALUES ({pid},100,{q(f'PP-{CODES[d]}-{lvl}')},"
                   f"{q(f'Indicación de prueba · {DIMS[d]} · nivel {lvl}')},{q('Texto de prueba de una indicación para IA. Actividad: [pega aquí la actividad]')},'{{1}}');")
        out.append(f"INSERT INTO action_sheet (id,release_id,dimension_num,level,rule_nums) VALUES ({pid},100,{d},{lvl},'{{1}}');")
        n = 2 if lvl == 2 else 4
        for k in range(1, n + 1):
            out.append(f"INSERT INTO sheet_guideline (sheet_id,text,sort) VALUES ({pid},{q(f'Orientación de prueba {k} · {DIMS[d]} · nivel {lvl}.')},{k});")
        out.append(f"INSERT INTO sheet_prompt (sheet_id,prompt_id,sort) VALUES ({pid},{pid},1);")
    out.append(f"INSERT INTO class_measure (release_id,key,dimension_num,classroom_text,prompt_id) VALUES "
               f"(100,{q(f'MP-{CODES[d]}')},{d},{q(f'Medida de aula de prueba · {DIMS[d]}.')},{pid});")

out.append("INSERT INTO coexistence_rule (release_id,key,condition,effect,applies_to) SELECT 100,key,condition,effect,applies_to FROM coexistence_rule WHERE release_id=1;")
out.append("SELECT publish_release(100);")
print('\n'.join(out))
