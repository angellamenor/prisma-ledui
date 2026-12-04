# Decisiones sobre el cálculo de niveles y las fichas

Acordadas el 26-11-2026. Las marcadas con ⚙ son parámetros del contenido
(se cambian sin tocar código y se revisarán tras el pilotaje).

## Cómo se calcula el nivel

**D1 · Discrepancia alumno/tutor.** Si las dos lecturas difieren en 2 niveles o más, no se
promedian: se muestra el nivel **más alto** como **provisional**, con las dos lecturas al lado,
y el caso queda resaltado hasta que tutor y orientación lo marcan como revisado.
⚙ `discrepancy_policy = 'max'`

**D2 · «Solo docente».** Nunca se avisa de «posible nivel 4»: el aviso exige que coincidan
alumno y tutor. El tutor puede llevar el caso a orientación por su cuenta.
⚙ `l4_teacher_only = false`

**D3 · Pesos alumno / tutor.** ⚙
| Etapa | Alumno | Tutor |
|---|---|---|
| Infantil | — | 100 % |
| Primaria | 35 % | 65 % |
| Secundaria y FP | 50 % | 50 % |

**D4 · Umbrales.** ⚙ Nivel 2 desde 0,35 · nivel 3 desde 0,65 · posible nivel 4 desde 0,85
(ambas fuentes). Orientativamente: «a veces» en todo → nivel 1; «con frecuencia» en todo → nivel 3.

## Qué recibe cada nivel

**D5 · Nivel 1.** Sin ficha individual. En la ficha del alumno solo aparecen las dimensiones
de nivel 2 y 3. El nivel 1 lo cubre el plan de aula y se ve en el hexágono.

**D6 · Niveles 2 y 3: fichas distintas.**
- Nivel 2: *cuándo intervenir*, en momentos concretos y cuando hace falta.
- Nivel 3: apoyo sistemático y planificado, en todas las sesiones.
Hay que redactar 10 fichas de apoyo (5 dimensiones × 2 niveles) más las 2 de Pensamiento crítico.

**D7 · Pensamiento crítico (dimensión potenciadora).** *Sustituida por D27 (contenido 0.7).*
- Nivel 2: profundidad puntual (preguntas abiertas y dilemas breves, opcionales, en algunas tareas).
- Nivel 3: ampliación en cada tarea + autonomía (elegir enfoque o formato, o proponer su propia pregunta).
- Si Regulación está alta: el reto es siempre opcional y sin respuesta correcta (regla de convivencia).

**D8 · Nivel 4: resumen funcional para orientación.** Incluye:
1. Dimensiones afectadas y hexágono completo.
2. Las dos lecturas (alumno y tutor) con las respuestas concretas a cada ítem.
3. Observaciones del tutor (texto libre, opcional), con el aviso «No incluyas diagnósticos ni datos clínicos».
4. Al pie: «Resumen funcional de necesidades en el aula. No es un diagnóstico ni una evaluación psicopedagógica.»

No se incluyen historia de ajustes ni medidas probadas: se comentan en la reunión con orientación.
El resumen se queda en el equipo del tutor.

## El test

**D9 · Número de ítems por dimensión.** ⚙
| | Primaria | Secundaria y FP | Infantil |
|---|---|---|---|
| Test del alumno | 3 (18 ítems, ~12 min) | 4 (24 ítems, ~15 min) | — |
| Cuestionario del tutor | 5 (30 ítems) | 5 (30 ítems) | 5 (30 ítems) |

**D10 · Puntuación de las opciones.** ⚙ Pauta común: 0 la respuesta esperada, 1 la que muestra
la dificultad típica de la dimensión y 0,5 por defecto para otras respuestas incorrectas.
Orientación revisa cada ítem y puede cambiarla. «No lo sé» no puntúa.
El test se afinará de forma continua.

## Pendiente derivado de estas decisiones
- Actualizar el documento técnico: «entre 3 y 4 ítems» → D9 (y que el cuestionario del tutor
  tiene 5); resumen del nivel 4 según D8.
- Contenido 0.2: «Va a empezar a llover» pasa de 0,7 a 0,5 (D10); redactar fichas de nivel 2
  (D6) y de Pensamiento crítico (D7); ítems del tutor hasta 5 por dimensión (D9).

---

# Decisiones de diseño y uso (30-11-2026)

**D11 · Línea visual.** Pantallas del docente alineadas con el Portal del Personal Docente:
Roboto, azul `#3D5AD6`, azul noche `#252B54`, paneles grises, tablas de cabecera azul, avisos con
barra inferior y botones Cancelar · Anterior · Siguiente. Pantallas del alumnado en Atkinson
Hyperlegible Next (lectura fácil), texto de 22–28 px.

**D12 · Pantalla de referencia: 1024 × 768.** El test se diseña y prueba primero en tabletas y
portátiles pequeños; si funciona ahí, funciona en el resto.

**D13 · Una aplicación, dos modos por dispositivo.** La misma aplicación instalable pregunta la
primera vez «¿Quién va a usar este dispositivo?»:
- Modo docente: grupos, test, observación, perfiles y fichas; los datos del alumnado solo en ese equipo.
- Modo alumnado: solo código de clase y test; no guarda nombres ni resultados, solo respuestas
  pendientes de enviar. El docente puede preparar las tabletas del aula.

**D14 · Tiempo y conducta de respuesta.** Se registran por ítem el tiempo, los usos de «Escuchar»,
los cambios de respuesta y las pausas. Viajan cifrados al tutor (no van a estadísticas). El alumno
nunca ve un cronómetro. En la primera versión es información de contexto en el perfil (comparada
con su propio grupo), no puntúa. Tras el pilotaje se decide si entra en el cálculo de Lingüística.

**D15 · Alta del alumnado solo copiando y pegando.** No se suben archivos. El docente copia filas
del Excel del listado de clase (o solo la columna de nombres) y las pega. La aplicación localiza la
columna «Apellidos y Nombre» y descarta en el momento el resto (expediente, DNI, fecha de
nacimiento, tutores, domicilio, teléfonos), sin guardarlo. Normaliza mayúsculas, detecta repetidos
y líneas sin coma, y numera por orden pegado o alfabético.

# Ajustes tras la primera prueba en staging (01-12-2026)

**D16 · Etapas.** Se añaden **Bachillerato** y **Otros (EOI, adultos…)**, con la versión completa
del test y el mismo peso alumno/tutor (50/50). Publicadas en las versiones de contenido 0.2 (es) y
0.3 (es-pruebas). Para no modificar versiones publicadas se crea `clone_release()`, que copia una
versión en un borrador nuevo.

**D17 · Entrada del alumnado por QR.** Al abrir la sesión, el docente ve y puede proyectar un QR que
lleva a la aplicación con el código ya escrito; si el dispositivo no tenía modo, pasa a modo alumnado.
El código se muestra siempre como `ABCD · 2345`, también mientras el alumno lo escribe.

**D18 · Identidad visual.** Logo de Prisma LEdui en vectorial en cabeceras, pantalla de modo,
entrada del alumnado e iconos de la aplicación. Animación de bienvenida (la luz cruza la pantalla, el
prisma se ilumina y se abre el arcoíris), una vez por sesión, se salta con un toque y se omite si el
sistema pide menos movimiento. Iconos de docente (ante la pizarra) y alumno (con mochila).

**D19 · Textos.** Sin ejemplos reales en los campos: ni código ni nombre de centro de ejemplo; la
lista de alumnado solo muestra el formato («Apellidos, Nombre»). Alta de alumnado: «Escribe los nombres… o cópialos de
algún listado (por ejemplo, el Excel de Delphos)». Pasos del grupo explicados en seis puntos.

# Interfaz del docente (01-12-2026, segunda revisión)

**D20 · Instalación obligatoria para el docente.** En modo docente, fuera de la aplicación instalada
solo se muestra la pantalla «Instala Prisma LEdui en este equipo» (botón en Chrome/Edge;
instrucciones en iPad/iPhone; aviso en navegadores sin instalación, como Firefox). Se desactiva solo
para las pruebas automáticas (`VITE_REQUIRE_INSTALL=false`). Desaparece «Cambiar modo del dispositivo».

**D21 · Elegir perfil en un toque.** Primera pantalla: «¿Quién eres?» con dos botones, Docente y
Alumno o alumna, sin textos adicionales ni botón Continuar.

**D22 · Plan para toda la clase.** Pantalla por grupo con: hexágono del grupo (% de la clase que
necesita apoyo por dimensión), reparto por niveles, medidas de aula ordenadas por alumnos que las
necesitan (prioridad, «En el aula», «Con IA», añadir al plan), alumnos atendidos y adaptaciones
individuales ahorradas, casos para revisar con orientación e impresión del plan. Propuesta inicial:
dimensiones de apoyo que necesita al menos el 20 % de la clase.

**D23 · Hexágono por sectores.** Cada dimensión es un sector; cuanto más relleno e intenso, más
apoyo. Sector vacío = nada específico. Pensamiento crítico en ámbar con la etiqueta «Reto» (hasta el contenido 0.6; desde
la 0.7, las seis dimensiones en azul: D27).
Provisional con borde discontinuo ámbar. Leyenda y frase explicativa siempre visibles.

**D24 · Panel de ayuda lateral.** Botón «Ayuda» en la cabecera que despliega a la derecha la ayuda
de la pantalla actual (recuerda si estaba abierto). Textos editables desde el contenido (`ui_text`,
clave `ayuda.<pantalla>`), con textos por defecto en la aplicación.

**D25 · Créditos.** Pie en todas las pantallas del docente, en la de elegir perfil y en la entrada
del alumnado: «Prisma LEdui es un desarrollo del Servicio de Innovación Educativa de la Dirección
General de Innovación Educativa y Centros · Consejería de Educación, Cultura y Deportes de
Castilla-La Mancha».

**D26 · Borrar grupos** desde «Mis grupos», con confirmación; si el grupo tenía la sesión del test
abierta, se cierra.

# Implicación sustituye a Pensamiento crítico (04-12-2026)

**D27 · Sexta dimensión: Implicación.** Pensamiento crítico se leía al revés que las demás (más
relleno = más reto, en ámbar) y generaba confusión. Desde el contenido 0.7, la sexta dimensión es
**Implicación**, de apoyo como las otras cinco: más relleno = más apoyo para que el alumno se
implique. Toma el nombre del principio de implicación del DUA (se valoró «Motivación», pero se
prefirió el término del DUA) y se apoya en las reglas LEdui 9 (conexión con el
entorno) y 8 (pensamiento crítico), más la 4 (tono y motivación) en algunas indicaciones.
- Mide barreras del contexto, no rasgos del alumno: sentido de la tarea, reto ajustado, perseverancia
  y poder elegir. Nunca «está desmotivado».
- El reto no se pierde: un alumno se desconecta tanto si la tarea le supera como si se le queda
  corta. Las fichas recogen los dos casos (retos cortos con pista / reto de profundización) y, si la
  tarea se le queda corta de forma habitual, valorar con orientación medidas de enriquecimiento.
- Pensamiento crítico pasa a ser un recurso de esta dimensión (indicaciones P-IMP-R8, DILEMA y
  PROYECTO), no un eje propio.
- **Fuera de la regla «valorar con orientación»** (columna `dimension.in_orient_rule = false`): una
  barrera de implicación casi nunca justifica por sí sola comentarlo con orientación; se atiende en el
  aula. Sí puede subirse a nivel 4 con orientación, como cualquier dimensión.
- **Regulación deja el interés a Implicación**: sale la pregunta «Una tarea que no te interesa» (REG-03)
  y la observación sobre desconectar cuando la tarea no conecta con sus intereses; entran una
  situación emocional (después del recreo) y una de calma tras un contratiempo. Las indicaciones de la
  regla 9 (P-REG-R9, P-REG-R4R9) pasan a Implicación (P-IMP-R9, P-IMP-R4R9). La regla 9 pasa a
  pertenecer a la dimensión 6.
- Regla de convivencia C-REG-CRIT → **C-REG-IMP**: con Regulación en nivel 3 y Implicación en 2 o más,
  los retos son opcionales, con un camino para empezar y sin penalizar el error.
- El contenido de producción (`es`, 0.2) sigue con Pensamiento crítico hasta que se publique allí: la
  aplicación mantiene el ámbar solo para ese contenido.
