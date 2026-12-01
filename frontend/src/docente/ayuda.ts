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

## El código de centro
Solo se usa para las estadísticas de uso (cuántos tests se hacen, qué fichas se consultan…). Nunca se envían datos del alumnado.

## Tus datos
Nombres, respuestas, perfiles y fichas se guardan únicamente en este equipo.`,

  grupos: `Aquí están los grupos guardados en este equipo.

## Qué puedes hacer
- Crear un grupo nuevo pegando la lista de clase.
- Entrar en un grupo para abrir el test, completar la observación o ver perfiles y el plan para toda la clase.

## Importante
Los grupos viven en este equipo. Si cambias de ordenador, no se trasladan solos.`,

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

  grupo: `## El proceso
1. Abre la sesión del test y proyecta el QR.
2. Todo el grupo hace el test a la vez, así nadie queda señalado.
3. Completa la observación de cada alumno.
4. Consulta los perfiles y el plan para toda la clase.

## Estado de cada alumno
- Test: «Recibido» cuando sus respuestas han llegado a este equipo.
- Observación: tu cuestionario sobre el alumno (unos 5 minutos).
- Perfil: disponible en cuanto hay test u observación.`,

  sesion: `Mientras esta pantalla esté abierta, las respuestas del alumnado llegan directamente a este equipo.

## Cómo se conectan
- Escanean el QR con la tableta o el ordenador, o escriben el código de clase.
- Indican su número de lista. No escriben su nombre.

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
- Ámbar: pensamiento crítico. No es una dificultad: indica que necesita más reto.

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

## Tiempo de respuesta
Es información de contexto: no cuenta en el nivel.

## Fichas
Solo aparecen para los niveles 2 y 3. Cada ficha tiene orientaciones «En el aula» y, opcionalmente, indicaciones para IA que no incluyen datos del alumno.`,

  plan: `Toda adaptación es útil para toda la clase. Este plan reúne las medidas que más alumnos necesitan, para aplicarlas a todo el grupo.

## Cómo leerlo
- El hexágono del grupo muestra qué parte de la clase necesita apoyo en cada dimensión.
- Prioridad alta: lo necesita el 40 % o más de la clase; media: entre el 20 % y el 39 %.
- «Adaptaciones que no hace falta preparar por separado»: cuántas adaptaciones individuales quedan cubiertas por las medidas elegidas.

## Las medidas
Cada medida tiene una orientación «En el aula» y una indicación «Con IA» para adaptar tus materiales. Añade al plan las que vayas a aplicar; puedes imprimirlo.

## Casos individuales
Al final aparecen los alumnos que conviene revisar con orientación, además de este plan.`,
};
