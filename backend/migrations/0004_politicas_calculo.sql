-- Dos decisiones del cálculo que pasan a ser configurables (pendientes de fijar con orientación):
--   discrepancy_policy: nivel provisional cuando alumno y tutor difieren ('max','teacher','student')
--   l4_teacher_only:    si puede señalarse «posible nivel 4» solo con la lectura del tutor
ALTER TABLE scoring_config
  ADD COLUMN discrepancy_policy text NOT NULL DEFAULT 'max'
             CHECK (discrepancy_policy IN ('max','teacher','student')),
  ADD COLUMN l4_teacher_only boolean NOT NULL DEFAULT false;
