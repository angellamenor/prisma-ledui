-- Indicaciones «Con IA»: de qué tipo son y dónde se aplican (anexo B, revisión de diciembre).
--   kind      'mejora' si reescriben el material del docente; 'ampliacion' si crean un material nuevo
--             que lo completa (glosario, agenda, esquema, tarjetas de roles…).
--   uses      en qué materiales se aplican sobre todo: explicaciones, textos, tareas (tareas y exámenes).
--   featured  material clave de la dimensión: la app lo destaca.
-- Las versiones ya publicadas reciben los valores por defecto (mejora, sin usos, no destacada).
ALTER TABLE ai_prompt
  ADD COLUMN kind     text    NOT NULL DEFAULT 'mejora' CHECK (kind IN ('mejora', 'ampliacion')),
  ADD COLUMN uses     text[]  NOT NULL DEFAULT '{}' CHECK (uses <@ '{explicaciones,textos,tareas}'::text[]),
  ADD COLUMN featured boolean NOT NULL DEFAULT false;

-- clone_release copia también las columnas nuevas
CREATE OR REPLACE FUNCTION clone_release(src int, new_version text) RETURNS int AS $$
DECLARE dst int;
BEGIN
  INSERT INTO release (version, locale, notes, based_on)
    SELECT new_version, locale, 'Copia de ' || version, id FROM release WHERE id = src
    RETURNING id INTO dst;

  INSERT INTO stage            SELECT dst, code, name, student_test, weight_student, note, sort FROM stage WHERE release_id = src;
  INSERT INTO dimension        SELECT dst, num, code, name, short_name, kind, question, in_orient_rule FROM dimension WHERE release_id = src;
  INSERT INTO ledui_rule       SELECT dst, num, name, description, dua_principle, dimension_num FROM ledui_rule WHERE release_id = src;
  INSERT INTO level_def        SELECT dst, level, meaning, decree_equiv FROM level_def WHERE release_id = src;
  INSERT INTO scoring_config   SELECT dst, threshold_level2, threshold_level3, possible_l4_min, discrepancy_levels,
                                      min_answered_ratio, discrepancy_policy, l4_teacher_only, plan_min_ratio, orient_min_level, orient_min_dims FROM scoring_config WHERE release_id = src;
  INSERT INTO frequency_option SELECT dst, value, label FROM frequency_option WHERE release_id = src;
  INSERT INTO priority_band    SELECT dst, min_ratio, label FROM priority_band WHERE release_id = src;
  INSERT INTO ui_text          SELECT dst, key, text FROM ui_text WHERE release_id = src;
  INSERT INTO coexistence_rule (release_id, key, condition, effect, applies_to)
    SELECT dst, key, condition, effect, applies_to FROM coexistence_rule WHERE release_id = src;
  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort)
    SELECT dst, key, dimension_num, stages, text, reversed, sort FROM observation_item WHERE release_id = src;

  -- Ítems del test y sus opciones (nuevos id)
  CREATE TEMP TABLE _map_item ON COMMIT DROP AS SELECT id AS old_id, nextval('test_item_id_seq') AS new_id FROM test_item WHERE release_id = src;
  INSERT INTO test_item (id, release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, context, sort)
    SELECT m.new_id, dst, t.key, t.dimension_num, t.item_type, t.stages, t.category_label, t.prompt, t.audio_text, t.context, t.sort
    FROM test_item t JOIN _map_item m ON m.old_id = t.id;
  INSERT INTO test_option (item_id, label, text, steps, pictograms, score, sort)
    SELECT m.new_id, o.label, o.text, o.steps, o.pictograms, o.score, o.sort FROM test_option o JOIN _map_item m ON m.old_id = o.item_id;

  -- Indicaciones «Con IA», fichas y medidas de aula
  CREATE TEMP TABLE _map_prompt ON COMMIT DROP AS SELECT id AS old_id, nextval('ai_prompt_id_seq') AS new_id FROM ai_prompt WHERE release_id = src;
  INSERT INTO ai_prompt (id, release_id, key, title, text, rule_nums, kind, uses, featured)
    SELECT m.new_id, dst, p.key, p.title, p.text, p.rule_nums, p.kind, p.uses, p.featured FROM ai_prompt p JOIN _map_prompt m ON m.old_id = p.id;
  CREATE TEMP TABLE _map_sheet ON COMMIT DROP AS SELECT id AS old_id, nextval('action_sheet_id_seq') AS new_id FROM action_sheet WHERE release_id = src;
  INSERT INTO action_sheet (id, release_id, dimension_num, level, rule_nums)
    SELECT m.new_id, dst, a.dimension_num, a.level, a.rule_nums FROM action_sheet a JOIN _map_sheet m ON m.old_id = a.id;
  INSERT INTO sheet_guideline (sheet_id, text, sort)
    SELECT m.new_id, g.text, g.sort FROM sheet_guideline g JOIN _map_sheet m ON m.old_id = g.sheet_id;
  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort)
    SELECT ms.new_id, mp.new_id, sp.sort FROM sheet_prompt sp
    JOIN _map_sheet ms ON ms.old_id = sp.sheet_id JOIN _map_prompt mp ON mp.old_id = sp.prompt_id;
  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id)
    SELECT dst, c.key, c.dimension_num, c.classroom_text, mp.new_id FROM class_measure c LEFT JOIN _map_prompt mp ON mp.old_id = c.prompt_id
    WHERE c.release_id = src;

  DROP TABLE _map_item; DROP TABLE _map_prompt; DROP TABLE _map_sheet;
  RETURN dst;
END $$ LANGUAGE plpgsql;
