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
   python tools/contenido.py migracion ../contenido/linguistica.xlsx \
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

## Versiones

| Versión | Idioma | Contenido |
|---|---|---|
| 0.3 | es-pruebas | Textos de prueba en las seis dimensiones |
| 0.4 | es-pruebas | Lingüística real (borrador 1, `contenido/linguistica.xlsx`); el resto, de prueba |
