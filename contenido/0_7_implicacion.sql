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
