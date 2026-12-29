// Textos de ayuda del panel lateral, por pantalla.
// Se pueden sobrescribir desde el contenido (tabla ui_text, clave "ayuda.<pantalla>") sin desplegar código.
// Formato: párrafos separados por una línea en blanco; líneas que empiezan por "- " = lista;
// una línea que empieza por "## " = subtítulo.

export type HelpKey = 'grupos' | 'grupo_nuevo' | 'grupo' | 'sesion' | 'observacion' | 'perfil' | 'plan' | 'centro' | 'mi_perfil' | 'grupo_alumnos' | 'papel';

export const HELP_TITLES: Record<HelpKey, string> = {
  centro: 'Qué es Prisma LEdui', grupos: 'Mis grupos', grupo_nuevo: 'Crear un grupo', grupo: 'El grupo',
  sesion: 'Test', observacion: 'Observación docente', perfil: 'Perfil individual', plan: 'Plan para toda la clase',
  mi_perfil: 'Mi perfil', grupo_alumnos: 'Editar el grupo', papel: 'Test en papel',
};

export const HELP_DEFAULT: Record<HelpKey, string> = {
  centro: `Prisma LEdui te ayuda a detectar barreras de aprendizaje en todo tu alumnado y te propone apoyos para el aula. No diagnostica ni sustituye la valoración de orientación.

## Cómo funciona
1. Crea el grupo con la lista de clase.
2. Haz tu observación de cada alumno o alumna, con lo que ves en clase y lo que te informa orientación.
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
- "Editar" sirve para añadir a quien llega, quitar a quien se va o corregir un nombre.
- Los grupos se guardan solo en este equipo. Para llevarlos a otro ordenador, pulsa tu nombre en la barra superior y usa "Descargar mi perfil".`,

  grupo_alumnos: `- Corrige un nombre escribiendo encima.
- "Quitar" da de baja a un alumno o alumna y borra todo lo suyo al guardar.
- Las altas se añaden al final, con el siguiente número de lista. Usa el formato "Apellidos, Nombre".
- Los demás conservan su número, así que no hay que repetir la prueba.`,

  grupo_nuevo: `## Respeta el formato
Una persona por línea, con el formato "Apellidos, Nombre": primero los apellidos, luego una coma y después el nombre. Por ejemplo: García López, Ana.

- Puedes copiar la columna de nombres del listado de clase (por ejemplo, de Delphos): ya viene con ese formato.
- Las líneas sin coma se marcan para que compruebes qué es nombre y qué apellidos.
- Los repetidos se ignoran.

## Número de lista
El alumnado entra en la prueba solo con su número de lista. Si en tu clase se usan habitualmente números de lista que el alumnado ya conoce, pega la lista en ese orden y numera por "Orden pegado". Lo habitual es el orden alfabético por apellidos.

Son obligatorios el nombre del grupo, la etapa y al menos un alumno o alumna.`,

  grupo: `## Tres pasos, en orden (arriba a la derecha)
1. Observación docente: va a la primera observación pendiente.
2. Voz del alumnado: se activa cuando has hecho la observación de todo el grupo.
3. Plan de clase: las medidas para toda la clase y tu plan para el agente de Copilot. También se activa con la observación de todo el grupo.
Lo que se puede pulsar va en color; lo que aún no, en gris y con candado. El paso que toca ahora, además, late. Al crear un grupo, una visita guiada te los presenta.

## El aula de un vistazo
Cada ficha corresponde a un alumno o alumna, con su número de lista, su nombre y las iniciales de sus apellidos.
- Hexágono gris y dormido: falta tu observación. Al pulsar, la haces.
- Hexágono despierto, con colores: ya está tu observación. Al pulsar, ves sus orientaciones. Los sectores resaltados son las dimensiones que conviene atender.
- Fondo azul claro: tu observación hecha. Fondo verde: además, ha respondido el test.
- Ojo: tu observación. Persona hablando: la voz del alumnado.
- "Valorar con orientación": barreras persistentes en varias áreas en los dos momentos del curso.
- Admiración naranja (!): hay algo que revisar en su perfil, por ejemplo, que el test recoge necesidades que no has observado. Entra y revísalo.

## Dar voz al alumnado
Se abre aquí mismo: código, QR (también puedes pulsarlo) y "Proyectar en el aula". Si no hay dispositivos, dentro tienes la opción de hacerlo en papel.
- El alumnado escribe el código y su número de lista, y la app pregunta "¿Eres…?" para confirmar la identidad.
- Mientras esperan, los hexágonos parecen esperar; cuando alguien responde, su ficha se pone naranja claro y ves cuántas preguntas lleva.
- Funciona aunque los dispositivos no estén en la misma red: cada dispositivo envía solo el número de lista y sus respuestas, cifradas para tu equipo.
- Si cierras la sesión antes de tiempo, lo que llegue después se recoge al volver al grupo (durante 30 días).

## Editar o borrar el grupo
Desde Mis grupos.`,
  sesion: `La voz del alumnado se lleva desde la página del grupo.`,
  papel: `Para centros donde no se usan dispositivos en el aula.

## 1. Imprime
Cada alumno o alumna tiene su hoja, con su número de lista y las preguntas en un orden distinto. Imprime o guarda como PDF.

## 2. Pasa las respuestas
- A mano: elige el número y marca la letra de cada pregunta.
- Con Copilot: copia la orientación, adjunta las hojas escaneadas y pega aquí lo que te devuelva. Revisa la vista previa antes de guardar.

Las hojas llevan solo el número de lista, no el nombre.`,

  observacion: `Piensa en las últimas semanas de clase y marca con qué frecuencia observas cada conducta.

- Todas están marcadas de inicio en "Nunca". Es lo habitual en la mayoría de los casos: cambia solo las conductas que hayas observado de forma concreta.
- Pulsa "Validar" para guardar y volver al grupo.
- En Primaria tu observación pesa un 65 % del resultado; en Secundaria, Bachillerato y FP, un 50 %. Si no se ha hecho la prueba, y en Infantil, cuenta solo tu observación.`,

  perfil: `## Cómo leer el hexágono
Cada sector es una dimensión. Todo el alumnado parte del LEdui base (nivel 1), que llena el interior del hexágono. Cuanto más crece e intensifica un sector, más apoyo necesita.
- Cada dimensión tiene su color, el mismo en la observación, el perfil y el plan de clase.
- Interior suave: LEdui base (nivel 1).
- Más grande: apoyo puntual (nivel 2).
- Más grande e intenso: apoyo sistemático (nivel 3).
- Hasta el borde: con orientación (nivel 4).

## Los niveles
- 1: base. Le basta con el DUA y el plan para toda la clase.
- 2: apoyo en momentos concretos (exámenes, actividades nuevas, cambios).
- 3: apoyo sistemático, en todas las sesiones.
- 4: el aula no basta; se coordina con orientación. Solo se activa conjuntamente.

## Ajustar un nivel
Puedes subir o bajar cualquier nivel con − y +. Se conservan el nivel medido y el tuyo.

## Revisar
- Una admiración naranja (!) junto al nivel indica algo que revisar. Pasa el ratón por encima para ver el motivo; por ejemplo, "el test recoge necesidades no observadas": marca un nivel alto (3 o más) y bastante por encima de lo que tú observas. Habladlo con orientación.
- Si eres tú quien ve más de lo que recoge el test, manda tu observación y no hay aviso.
- Posible nivel 4: ambos coinciden en valores extremos.
Pulsa "¿Revisado?" cuando lo hayáis hablado.

## Seguimiento del curso
La herramienta se aplica dos veces por curso: de septiembre a diciembre y de enero a junio. De cada aplicación se guardan solo los niveles.
- Si en las dos aplicaciones aparece nivel 3 o más en las mismas áreas (al menos dos), el perfil recomienda comentarlo con el equipo de orientación, como prevé el Decreto 85/2018 (art. 19).
- Implicación no cuenta para esta recomendación: se atiende en el aula con sus fichas.
- Es una recomendación para hablarlo, no una conclusión sobre nadie.
- Un perfil sin barreras no descarta dificultades: el seguimiento continúa en el día a día y en la siguiente aplicación.

## Tiempo de respuesta
Es información de contexto: no cuenta en el nivel.

## Fichas
Solo aparecen para los niveles 2 y 3. Cada ficha tiene tres orientaciones "En el aula" y un bloque "Con apoyo IA".

## Con apoyo IA
Todo lo que te llevas a Copilot está en el plan de clase: allí descargas tu plan para el agente Prisma LEdui, que adapta los textos para toda la clase y crea los materiales de apoyo. En cada ficha verás qué materiales de apoyo le vendrán especialmente bien: pídeselos al agente.

## Imprimir
Con "Imprimir el perfil". La hoja lleva el nombre con las iniciales de sus apellidos, el grupo, tus datos, el centro y las fechas del test y de la observación. Al guardar como PDF, el nombre de archivo ya viene puesto (por ejemplo, Ana_EU_Grupo_Centro_2026-12-02).`,

  plan: `El plan de clase reúne, dimensión a dimensión, las medidas para aplicar a todo el grupo.

## Cómo funciona
Toda mejora inclusiva ayuda a todo el alumnado, tenga o no necesidades reconocidas. El plan se construye solo, dimensión a dimensión:
- LEdui base: para todas las dimensiones, las reglas LEdui.
- Refuerzo puntual: si alguien del grupo necesita apoyo en esa dimensión, se añade su medida de aula.
- Refuerzo sistemático: si alguno necesita apoyo sistemático, se intensifica.
- Con orientación: si alguno llega al nivel 4, además se coordina con orientación.
Se actualiza cada vez que completas observaciones o llegan tests.

## Las dos pestañas
- Orientaciones a aplicar: pulsa una dimensión (en el orden de siempre, de Lingüística a Implicación) para ver sus medidas: primero los refuerzos que necesita esta clase y después la base LEdui. Se abre en la primera dimensión con refuerzo. "Imprimir el plan" imprime todas las dimensiones.
- Apoyo IA: cómo llevarte el plan al agente Prisma LEdui de Copilot.

## El hexágono del grupo
Toda la clase parte del LEdui base, que llena el interior. Un sector crece en cuanto alguien del grupo necesita más apoyo en esa dimensión, hasta su nivel más alto.

## Cuándo está disponible
Cuando has hecho la observación docente de todo el alumnado.

## Imprimir
El botón "Imprimir el plan" está en la pestaña de orientaciones. Al imprimir se incluyen el grupo, tus datos y los del centro, y el nombre de archivo propuesto ya los lleva.

## Agente Prisma LEdui en Copilot
Cuando has hecho la observación de todo el alumnado puedes llevarte el plan a Copilot.
1. Pulsa "Descargar mi plan para Copilot" (un archivo de texto).
2. En Copilot, abre el agente "Prisma LEdui" y, al empezar, sube el archivo con el botón +.
3. Pregúntale por tu plan o pídele que adapte tu material o cree un material de apoyo.
El plan lleva tu nombre, el centro, la etapa y cuánto alumnado hay en cada nivel, pero nunca nombres ni números de lista: para saber quiénes son, consulta Prisma LEdui. Si cambia el plan, descárgalo de nuevo.

## Casos individuales
Al final aparecen los casos que conviene revisar con orientación, además de este plan.`,
};
