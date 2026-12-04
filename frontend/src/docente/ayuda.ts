// Textos de ayuda del panel lateral, por pantalla.
// Se pueden sobrescribir desde el contenido (tabla ui_text, clave «ayuda.<pantalla>») sin desplegar código.
// Formato: párrafos separados por una línea en blanco; líneas que empiezan por «- » = lista;
// una línea que empieza por «## » = subtítulo.

export type HelpKey = 'grupos' | 'grupo_nuevo' | 'grupo' | 'sesion' | 'observacion' | 'perfil' | 'plan' | 'centro';

export const HELP_TITLES: Record<HelpKey, string> = {
  centro: 'Primeros pasos', grupos: 'Mis grupos', grupo_nuevo: 'Crear un grupo', grupo: 'El grupo',
  sesion: 'Test en directo', observacion: 'Observación del tutor', perfil: 'Perfil del alumno', plan: 'Plan para toda la clase',
};

export const HELP_DEFAULT: Record<HelpKey, string> = {
  centro: `Prisma LEdui ayuda a identificar qué apoyos necesita cada alumno en el aula y a convertirlos en medidas concretas, siguiendo el estándar LEdui y el Diseño Universal para el Aprendizaje (DUA).

## Tus datos y los del centro
Tu nombre, el centro, la localidad y la provincia aparecen en los perfiles y planes que imprimas, para que siempre se sepa de quién son y quién los hizo. Se guardan solo en este equipo. Puedes cambiarlos pulsando tu nombre, arriba.

## El código de centro
Es lo único que llega a las estadísticas de uso (cuántos tests se hacen, qué fichas se consultan…). Nunca se envían datos del alumnado ni tu nombre.

## Los datos del alumnado
Nombres, respuestas, perfiles y fichas se guardan únicamente en este equipo.`,

  grupos: `Aquí están los grupos guardados en este equipo.

## Qué puedes hacer
- Crear un grupo nuevo pegando la lista de clase.
- Entrar en un grupo para abrir el test, completar la observación o ver perfiles y el plan para toda la clase.

## Importante
Los grupos viven en este equipo. Si cambias de ordenador, no se trasladan solos.

## Empezar de cero
Al final de esta pantalla puedes borrar todos los datos de este equipo: grupos, resultados, perfiles y tus datos. Sirve, por ejemplo, para hacer pruebas. No se puede deshacer.`,

  grupo_nuevo: `## La lista de alumnos
Escribe un alumno por línea con el formato «Apellidos, Nombre», o pega filas del listado de clase (por ejemplo, el Excel de Delphos).

- Si pegas filas completas, solo se lee la columna de los nombres. DNI, domicilio, teléfonos y demás columnas se descartan al momento y no se guardan.
- Las líneas sin coma se marcan para que compruebes qué es nombre y qué apellidos.
- Los repetidos se ignoran.

## Número de lista
El alumnado se identifica en el test solo con su número de lista. Puedes numerar por el orden en que pegas o por orden alfabético.

## Modalidad del test
- Completa: responden el alumno y el tutor.
- Solo docente: responde solo el tutor. Útil cuando el test no es adecuado para el alumno o ya hay información suficiente.
En Infantil todo es «Solo docente».`,

  grupo: `## Paso a paso
1. Abre la sesión del test. Aparecen un código QR y un código de clase.
2. Proyéctalo en el aula. Cada alumno escanea el QR con su tableta u ordenador (o escribe el código) e indica su número de lista. No escribe su nombre.
3. Todo el grupo hace el test a la vez (unos 12–15 minutos). Así nadie queda señalado. Verás en directo quién está respondiendo y quién ha terminado.
4. Cierra la sesión cuando hayan terminado. Si alguien perdió la conexión, su dispositivo guarda las respuestas y las envía la próxima vez que abras la sesión.
5. Completa la observación de cada alumno (unos 5 minutos por alumno) cuando te venga bien. En «Solo docente» es la única fuente.
6. Consulta el perfil. Aparece en cuanto hay datos, con sus fichas de actuación. Los casos marcados se revisan con orientación.

## Estado de cada alumno
- Test: «Recibido» cuando sus respuestas han llegado a este equipo.
- Observación: tu cuestionario sobre el alumno.
- Perfil: disponible en cuanto hay test u observación.

## Plan para toda la clase
Se activa cuando hay perfil de una parte suficiente del grupo (el 60 %, salvo que el contenido diga otra cosa). Con pocos perfiles, el plan describiría a unos pocos alumnos y no al grupo.

## Historial de sesiones
Cada vez que abres la sesión del test queda anotada: fecha, hora de apertura y cierre, y cuántos tests llegaron.`,

  sesion: `Mientras esta pantalla esté abierta, las respuestas del alumnado llegan directamente a este equipo.

## Cómo se conectan
- Escanean el QR con la tableta o el ordenador, o escriben el código de clase.
- Indican su número de lista. No escriben su nombre.

## Lo que ves
- Cada alumno aparece como un muñeco con su nombre y las iniciales de sus apellidos, para poder proyectar la pantalla sin mostrar nombres completos.
- Gris: sin empezar. Azul, con un anillo que se va llenando: respondiendo. Verde: terminado.

## Privacidad
Las respuestas viajan cifradas: solo este equipo puede abrirlas. El servidor las reenvía en el momento y no guarda nada.

## Si algo falla
- Si un alumno pierde la conexión, su dispositivo guarda las respuestas y las envía al reconectar.
- Si cierras la sesión antes de tiempo, las enviará la próxima vez que la abras para ese grupo.`,

  observacion: `Responde pensando en las últimas semanas de clase: con qué frecuencia observas cada conducta.

- Nunca · A veces · Con frecuencia · Casi siempre.
- Se guarda automáticamente al marcar cada respuesta.
- En Primaria tu observación pesa un 65 % del resultado; en Secundaria, Bachillerato y FP, un 50 %. En Infantil y en «Solo docente» es la única fuente.`,

  perfil: `## Cómo leer el hexágono
Cada sector es una dimensión. Cuanto más relleno e intenso, más apoyo necesita. Un sector vacío no requiere nada específico.
- Azul claro: apoyo puntual (nivel 2).
- Azul intenso: apoyo sistemático (nivel 3).
- Azul noche: con orientación (nivel 4).
- Implicación se lee igual: más relleno, más apoyo para que se implique (sentido de la tarea, reto ajustado, poder elegir). Incluye al alumno al que la tarea se le queda corta y necesita más reto.

## Los niveles
- 1: base. Le basta con el DUA y el plan para toda la clase.
- 2: apoyo en momentos concretos (exámenes, actividades nuevas, cambios).
- 3: apoyo sistemático, en todas las sesiones.
- 4: el aula no basta; se coordina con orientación. Solo se activa conjuntamente.

## Ajustar un nivel
Puedes subir o bajar cualquier nivel con − y +. Se conservan el nivel medido y el tuyo.

## Casos para revisar
- Nivel 3 en una dimensión de apoyo.
- Alumno y tutor difieren dos niveles o más: se muestra el más alto como provisional (borde discontinuo).
- Posible nivel 4: ambos coinciden en valores extremos.
Pulsa «Revisado» cuando lo hayáis hablado.

## Seguimiento del curso
La herramienta se aplica dos veces por curso: de septiembre a diciembre y de enero a junio. De cada aplicación se guardan solo los niveles.
- Si en las dos aplicaciones aparece nivel 3 o más en las mismas áreas (al menos dos), el perfil recomienda comentarlo con el equipo de orientación, como prevé el Decreto 85/2018 (art. 19).
- Implicación no cuenta para esta recomendación: se atiende en el aula con sus fichas.
- Es una recomendación para hablarlo, no una conclusión sobre el alumno.
- Un perfil sin barreras no descarta dificultades: el seguimiento continúa en el día a día y en la siguiente aplicación.

## Tiempo de respuesta
Es información de contexto: no cuenta en el nivel.

## Fichas
Solo aparecen para los niveles 2 y 3. Cada ficha tiene orientaciones «En el aula» y, opcionalmente, indicaciones para IA que no incluyen datos del alumno.

## Usar una indicación con IA
1. Pulsa «Copiar» (está junto al título y también al final de «Ver la indicación»).
2. Pégala en tu asistente de IA con Ctrl+V.
3. Sustituye lo que va entre corchetes, por ejemplo [Pega aquí tu enunciado], por tu material. Nunca pongas nombres ni datos del alumno.

## Imprimir
Con «Imprimir el perfil». La hoja lleva el nombre del alumno con las iniciales de sus apellidos, el grupo, tus datos, el centro y las fechas del test y de la observación. Al guardar como PDF, el nombre de archivo ya viene puesto (por ejemplo, Ana_EU_Grupo_Centro_2026-12-02).`,

  plan: `Toda adaptación es útil para toda la clase. Este plan reúne las medidas que más alumnos necesitan, para aplicarlas a todo el grupo.

## Cómo leerlo
- El hexágono del grupo muestra qué parte de la clase necesita apoyo en cada dimensión.
- Prioridad alta: lo necesita el 40 % o más de la clase; media: entre el 20 % y el 39 %.
- «Adaptaciones que no hace falta preparar por separado»: cuántas adaptaciones individuales quedan cubiertas por las medidas elegidas.

## Cuándo está disponible
Cuando hay perfil de al menos el 60 % del grupo. Arriba se indica con cuántos alumnos se ha calculado.

## Las medidas
Cada medida tiene una orientación «En el aula» y una indicación «Con IA» para adaptar tus materiales. Añade al plan las que vayas a aplicar; puedes imprimirlo. Al imprimir se incluyen el grupo, tus datos y los del centro, y el nombre de archivo propuesto ya los lleva.

## Casos individuales
Al final aparecen los alumnos que conviene revisar con orientación, además de este plan.`,
};
