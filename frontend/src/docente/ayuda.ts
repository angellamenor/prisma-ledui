// Textos de ayuda del panel lateral, por pantalla.
// Se pueden sobrescribir desde el contenido (tabla ui_text, clave "ayuda.<pantalla>") sin desplegar código.
// Formato: párrafos separados por una línea en blanco; líneas que empiezan por "- " = lista;
// una línea que empieza por "## " = subtítulo.

export type HelpKey = 'grupos' | 'grupo_nuevo' | 'grupo' | 'sesion' | 'observacion' | 'perfil' | 'plan' | 'centro' | 'mi_perfil' | 'grupo_alumnos' | 'papel';

export const HELP_TITLES: Record<HelpKey, string> = {
  centro: 'Qué es Prisma LEdui', grupos: 'Mis grupos', grupo_nuevo: 'Crear un grupo', grupo: 'El grupo',
  sesion: 'Test', observacion: 'Observación del tutor', perfil: 'Perfil del alumno', plan: 'Plan para toda la clase',
  mi_perfil: 'Mi perfil', grupo_alumnos: 'Editar el grupo', papel: 'Test en papel',
};

export const HELP_DEFAULT: Record<HelpKey, string> = {
  centro: `Prisma LEdui te ayuda a detectar barreras de aprendizaje en todo tu alumnado y te propone apoyos para el aula. No diagnostica ni sustituye la valoración de orientación.

## Cómo funciona
1. Crea el grupo con la lista de clase.
2. Haz tu observación de cada alumno, con lo que ves en clase y lo que te informa orientación.
3. Si quieres, da voz al alumnado: un test breve en el aula o en papel. Complementa tu observación.
4. Lee el perfil y los apoyos, y adapta tus materiales con Copilot.

## Tus datos no salen de este equipo
Todo se ejecuta en tu navegador y se guarda solo aquí: nombres, respuestas, perfiles y tus datos. No hay ninguna base de datos con información del alumnado.

## Qué se conecta a internet
- La prueba: las respuestas viajan cifradas para tu equipo; el servidor solo las guarda, sin poder leerlas, hasta que tu equipo las recoge (como mucho 30 días). Solo llevan el número de lista y las respuestas.
- Las estadísticas de uso: solo cuántas veces se usa, con el código de centro.`,

  mi_perfil: `Se abre pulsando tu nombre en la barra superior.

## Mis datos
Aparecen en lo que imprimas. Se guardan solo en este equipo.

## Llevar mi perfil a otro equipo
"Descargar mi perfil" crea un archivo con tus datos, tus grupos y todo lo trabajado con ellos. En el otro equipo, pulsa tu nombre en la barra superior y luego "Cargar una copia". Guarda el archivo en un lugar seguro: contiene los nombres del alumnado.

## Borrar todos los datos
Deja la aplicación como recién instalada. No se puede deshacer.`,

  grupos: `Aquí están tus grupos. Entra en uno para pasar la prueba o ver los perfiles y el plan de aula.

- En verde, los grupos terminados: todo el alumnado ha hecho su prueba y tú tu observación.
- "Editar" sirve para añadir alumnos que llegan, quitar a quien se va o corregir un nombre.
- Los grupos se guardan solo en este equipo. Para llevarlos a otro ordenador, pulsa tu nombre en la barra superior y usa "Descargar mi perfil".`,

  grupo_alumnos: `- Corrige un nombre escribiendo encima.
- "Quitar" da de baja a un alumno y borra todo lo suyo al guardar.
- Los alumnos nuevos se añaden al final, con el siguiente número de lista. Usa el formato "Apellidos, Nombre".
- Los demás conservan su número, así que no hay que repetir la prueba.`,

  grupo_nuevo: `## Respeta el formato
Un alumno por línea, con el formato "Apellidos, Nombre": primero los apellidos, luego una coma y después el nombre. Por ejemplo: García López, Ana.

- Puedes copiar la columna de nombres del listado de clase (por ejemplo, de Delphos): ya viene con ese formato.
- Las líneas sin coma se marcan para que compruebes qué es nombre y qué apellidos.
- Los repetidos se ignoran.

## Número de lista
El alumnado entra en la prueba solo con su número de lista. Si en tu clase se usan habitualmente números de lista que el alumnado ya conoce, pega la lista en ese orden y numera por "Orden pegado". Lo habitual es el orden alfabético por apellidos.

Son obligatorios el nombre del grupo, la etapa y al menos un alumno.`,

  grupo: `## El orden
1. Observación docente: pulsa el botón del ojo. Va al primer alumno pendiente.
2. Dar voz al alumnado: se activa cuando has validado la observación de todo el grupo. El recuadro de arriba te dice en qué punto estás.

## El aula de un vistazo
Cada ficha es un alumno, con su nombre y las iniciales de sus apellidos.
- Hexágono gris y dormido: falta tu observación. Al pulsar, la abres.
- Hexágono despierto, con colores: ya está tu observación. Los sectores resaltados son las dimensiones que conviene atender.
- Fondo azul claro: tu observación hecha. Fondo verde: además, el alumno ha dado su voz.
- Ojo: tu observación. Persona hablando: la voz del alumnado. Son los mismos iconos de los botones de arriba.

Con la observación hecha, al pulsar una ficha eliges "Editar observaciones" o "Ver orientaciones".

## Dar voz al alumnado
Se abre aquí mismo: código, QR (también puedes pulsarlo, es un enlace) y "Proyectar en el aula". Si no hay dispositivos, dentro tienes la opción de hacerlo en papel.
- Mientras esperan, los hexágonos parecen esperar; cuando un alumno se conecta, su ficha se pone naranja claro, su hexágono habla y arriba ves cuántas preguntas lleva (por ejemplo, 7/18).
- Funciona aunque los dispositivos no estén en la misma red: cada alumno envía solo su número de lista y sus respuestas, cifradas para tu equipo.
- Si cierras la sesión antes de tiempo, lo que llegue después se recoge al volver al grupo (durante 30 días).

## Organizar clase
Pulsa "Organizar clase" y arrastra cada ficha a su sitio (o toca la ficha y después el sitio). Se guarda sola. La vista "Lista" muestra lo mismo en una tabla.

## Plan para toda la clase
Aparece cuando empiezas tu observación y se activa cuando has hecho la de todo el alumnado.

## Editar o borrar el grupo
Desde Mis grupos.`,
  sesion: `La voz del alumnado se lleva desde la página del grupo.`,
  papel: `Para centros donde no se usan dispositivos en el aula.

## 1. Imprime
Cada alumno tiene su hoja, con su número de lista y las preguntas en un orden distinto. Imprime o guarda como PDF.

## 2. Pasa las respuestas
- A mano: elige el número y marca la letra de cada pregunta.
- Con Copilot: copia la orientación, adjunta las hojas escaneadas y pega aquí lo que te devuelva. Revisa la vista previa antes de guardar.

Las hojas llevan solo el número de lista, no el nombre.`,

  observacion: `Piensa en las últimas semanas de clase y marca con qué frecuencia observas cada conducta.

- Todas están marcadas de inicio en "Nunca". Es lo habitual en la mayoría de los casos: cambia solo las conductas que hayas observado de forma concreta.
- Pulsa "Validar" para guardar y volver al grupo.
- En Primaria tu observación pesa un 65 % del resultado; en Secundaria, Bachillerato y FP, un 50 %. Si el alumno no ha hecho la prueba, y en Infantil, cuenta solo tu observación.`,

  perfil: `## Cómo leer el hexágono
Cada sector es una dimensión. Cuanto más relleno e intenso, más apoyo necesita. Un sector vacío no requiere nada específico.
- Cada dimensión tiene su color, el mismo en la observación, el perfil y el plan de aula.
- Color suave: apoyo puntual (nivel 2).
- Color intenso: apoyo sistemático (nivel 3).
- Color pleno, hasta el borde: con orientación (nivel 4).
- Implicación se lee igual: más relleno, más apoyo para que se implique (sentido de la tarea, reto ajustado, poder elegir). Incluye al alumno al que la tarea se le queda corta y necesita más reto.

## Los niveles
- 1: base. Le basta con el DUA y el plan para toda la clase.
- 2: apoyo en momentos concretos (exámenes, actividades nuevas, cambios).
- 3: apoyo sistemático, en todas las sesiones.
- 4: el aula no basta; se coordina con orientación. Solo se activa conjuntamente.

## Ajustar un nivel
Puedes subir o bajar cualquier nivel con − y +. Se conservan el nivel medido y el tuyo.

## Revisar
- "El alumno informa de necesidades no observadas": el alumno marca un nivel alto (3 o más) y bastante por encima de lo que tú observas. Se muestra su nivel como provisional (borde discontinuo) para que lo habléis con orientación.
- Si eres tú quien ve más de lo que el alumno cuenta, manda tu observación y no hay aviso.
- Posible nivel 4: ambos coinciden en valores extremos.
Pulsa "¿Revisado?" cuando lo hayáis hablado.

## Seguimiento del curso
La herramienta se aplica dos veces por curso: de septiembre a diciembre y de enero a junio. De cada aplicación se guardan solo los niveles.
- Si en las dos aplicaciones aparece nivel 3 o más en las mismas áreas (al menos dos), el perfil recomienda comentarlo con el equipo de orientación, como prevé el Decreto 85/2018 (art. 19).
- Implicación no cuenta para esta recomendación: se atiende en el aula con sus fichas.
- Es una recomendación para hablarlo, no una conclusión sobre el alumno.
- Un perfil sin barreras no descarta dificultades: el seguimiento continúa en el día a día y en la siguiente aplicación.

## Tiempo de respuesta
Es información de contexto: no cuenta en el nivel.

## Fichas
Solo aparecen para los niveles 2 y 3. Cada ficha tiene tres orientaciones "En el aula" y un bloque "Con IA".

## Con IA: toda la clase y refuerzo
- Los textos (explicaciones, tareas, exámenes) se adaptan para toda la clase: está en el plan de clase.
- Aquí tienes el refuerzo para este alumno: habilidades de Copilot que crean materiales de apoyo (un glosario, una agenda, pictogramas, imágenes…).
- Descárgala y, en Copilot, ve a Complementos → Agregar → Cargar habilidad. Solo se instala una vez y sirve para cualquier alumno y grupo.
- Las habilidades no llevan ningún dato tuyo, del grupo ni del alumno. Cuando la uses, nunca escribas nombres: basta con la etapa y la edad.

## Imprimir
Con "Imprimir el perfil". La hoja lleva el nombre del alumno con las iniciales de sus apellidos, el grupo, tus datos, el centro y las fechas del test y de la observación. Al guardar como PDF, el nombre de archivo ya viene puesto (por ejemplo, Ana_EU_Grupo_Centro_2026-12-02).`,

  plan: `Toda mejora pensada para un alumno suele ser útil para toda la clase. Este plan reúne las medidas que más alumnos necesitan, para aplicarlas a todo el grupo.

## Cómo leerlo
- El hexágono del grupo muestra qué parte de la clase necesita apoyo en cada dimensión.
- Prioridad alta: lo necesita el 40 % o más de la clase; media: entre el 20 % y el 39 %.

## Cuándo está disponible
Cuando has hecho la observación docente de todo el alumnado.

## Las medidas para toda la clase
Cada medida dice qué hacer "En el aula" y, en "Con Copilot · Transforma tus textos para toda la clase", las orientaciones para reescribir tus explicaciones, textos, tareas o exámenes con Copilot: copia, abre Copilot y pega tu material. Ya llevan la etapa y la edad del grupo, nunca datos del alumnado.

Añade al plan las que vayas a aplicar; puedes imprimirlo. Al imprimir se incluyen el grupo, tus datos y los del centro, y el nombre de archivo propuesto ya los lleva.

## Materiales de apoyo con Copilot
Habilidades para que Copilot cree recursos de refuerzo a partir de tu material: glosarios, agendas, pictogramas, esquemas, imágenes de apoyo… Salen primero las recomendadas para tu grupo.
1. Descarga la habilidad (.zip, no hace falta abrirlo).
2. En Copilot: Complementos → Agregar → Cargar habilidad.
3. En un chat nuevo, pide el material con tus palabras y adjunta o pega el tuyo.
No llevan ningún dato tuyo, del grupo ni del alumnado.

## Casos individuales
Al final aparecen los alumnos que conviene revisar con orientación, además de este plan.`,
};
