-- Buzón del test del alumnado: las respuestas llegan aunque el docente y el alumno no estén
-- conectados a la vez ni en la misma red.
--   sala        una por sesión de test: clave pública del docente (no es un dato personal), versión y etapa.
--               token_hash: huella del secreto que solo tiene el equipo del docente (para leer y borrar).
--   sala_respuesta  respuestas cifradas con la clave pública del docente. El servidor no puede leerlas:
--               dentro solo van el número de lista y la respuesta de cada pregunta, por posición.
-- Todo caduca a los 30 días; una respuesta se borra en cuanto el equipo del docente confirma que la tiene.
CREATE TABLE sala (
  code        text PRIMARY KEY CHECK (code ~ '^[A-Z0-9]{8}$'),
  pubkey      jsonb NOT NULL,
  version     text NOT NULL,
  stage       text NOT NULL,
  token_hash  text NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT now(),
  expires_at  timestamptz NOT NULL DEFAULT now() + interval '30 days'
);

CREATE TABLE sala_respuesta (
  id          uuid PRIMARY KEY,
  sala        text NOT NULL REFERENCES sala(code) ON DELETE CASCADE,
  payload     text NOT NULL CHECK (length(payload) <= 64000),
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX sala_respuesta_sala ON sala_respuesta (sala);
