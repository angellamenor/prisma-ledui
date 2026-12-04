# Editar el contenido con una hoja de cálculo

Los ítems del test, la observación del tutor, las fichas, las indicaciones «Con IA» y las
medidas de aula se editan en una hoja de cálculo (`contenido/*.xlsx`). La hoja se convierte en
una migración que crea una **versión nueva** del contenido y la publica. El código no se toca.

## Flujo

1. **Editar la hoja.** Orientación o el equipo cambian los textos en Excel, LibreOffice o
   Google Sheets (descargada como .xlsx). La pestaña «Léeme» explica cada columna.
   Para partir de lo que hay publicado:
   `DATABASE_URL=… python tools/contenido.py exportar 0.4 contenido.xlsx --dimensiones 2`
2. **Generar la migración** (desde `backend/`):
   ```bash
   python tools/contenido.py migracion ../contenido/linguistica.xlsx [otras hojas…] \
       --base 0.4 --version 0.5 --notas "Qué cambia" \
       > migrations/0009_contenido_0_5.sql
   ```
   Si la hoja tiene errores (una puntuación fuera de 0–1, una indicación que no existe…),
   la herramienta los lista con la hoja y la fila, y no genera nada.
3. **Subir a `develop`.** La CI aplica la migración en una base de datos limpia; staging se
   actualiza solo. Para producción, el mismo camino de siempre (pull request a `main`).

## Qué sustituye

- De cada pestaña se sustituyen **solo las dimensiones que aparecen en ella**. Una hoja con
  solo Lingüística deja las otras cinco dimensiones como estaban en la versión base.
- Las indicaciones «Con IA» se añaden o se actualizan por su clave; las que ninguna ficha ni
  medida usa se quitan.
- «No lo sé» se añade sola a cada pregunta (salvo que se marque «no») y no puntúa.
- La versión base debe ser del mismo idioma: `es` (producción) o `es-pruebas` (staging).
- Lo que no cabe en la hoja (nombre o tipo de una dimensión, reglas de convivencia…) va en un
  archivo SQL que se pasa con `--sql-extra`; sus sentencias pueden usar `rid`, la versión nueva.
  Ejemplo: `contenido/0_7_implicacion.sql`.

## Versiones

| Versión | Idioma | Contenido |
|---|---|---|
| 0.3 | es-pruebas | Textos de prueba en las seis dimensiones |
| 0.4 | es-pruebas | Lingüística real (borrador 1, `contenido/linguistica.xlsx`); el resto, de prueba |
| 0.5 | es-pruebas | Fichas, indicaciones «Con IA» y medidas de aula reales de las seis dimensiones (borrador 1). Test y observación reales solo en Lingüística |
| 0.6 | es-pruebas | Test y observación reales de las seis dimensiones (borrador 1). Ya no queda texto de prueba |
| 0.7 | es-pruebas | **Implicación sustituye a Pensamiento crítico** (de apoyo y fuera de la regla de orientación). Regulación deja el interés y la regla 9 a Implicación. Hojas `regulacion.xlsx` y `implicacion.xlsx` más `0_7_implicacion.sql` (`--sql-extra`) |

## Criterios de redacción de los ítems

- Conductas observables en situaciones concretas del aula, no juicios generales.
- El alumno no se autoevalúa: elige qué hace o qué le funciona en una situación.
- Sin lenguaje clínico en ningún ítem ni en ninguna salida (lo comprueba una prueba automática).
- Sin copiar ni parafrasear ítems de instrumentos de cribado o diagnóstico (M-CHAT, CAST, EDUTEA, ADOS…).
- Prisma LEdui no detecta ni descarta ninguna condición: identifica barreras y deriva a orientación.

## Hojas actuales (`contenido/`)

Una hoja por dimensión, cada una con test, observación, fichas, indicaciones y medida:
`linguistica.xlsx`, `estructura.xlsx`, `regulacion.xlsx`, `multimodal.xlsx`, `social.xlsx` y
`implicacion.xlsx`. Se pueden convertir juntas: la herramienta acepta varias hojas y
avisa si una clave se repite.

Cada orientación «En el aula» lleva en la columna **base normativa** el artículo o la acción en la
que se apoya: Decreto 85/2018 de inclusión educativa de Castilla-La Mancha (D), Estrategia Regional
de Educación Inclusiva Horizonte 2028 (E, con su eje y acción) y Plan Estratégico de Educación
Inclusiva 2026-2031 del Ministerio (P, con su ámbito y objetivo). Esa columna es informativa:
todavía no se guarda en la aplicación.
