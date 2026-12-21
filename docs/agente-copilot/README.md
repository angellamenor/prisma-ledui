# Agente Prisma LEdui en Copilot

Un solo agente para todo el profesorado, creado con Agent Builder (Copilot → Agentes → Nuevo agente → Configurar) y compartido con la organización. El docente le sube al empezar el plan de clase que descarga en Prisma LEdui (Plan de clase → "Descargar mi plan para Copilot").

No lleva archivos de conocimiento: con Copilot Chat básico, un agente con archivos subidos no lo pueden usar quienes no tienen licencia completa. Todo va en las instrucciones (menos de 8.000 caracteres).

## Campos
- **Nombre** (máx. 30): `Prisma LEdui`
- **Icono**: `icono-prisma-ledui-192.png` (PNG, 192 × 192)
- **Descripción** (máx. 1.000): `descripcion.txt`
- **Instrucciones** (máx. 8.000): `instrucciones.txt`
- **Conocimiento**: ninguno. Búsqueda web: desactivada.
- **Funcionalidades**: generador de imágenes activado, si está disponible (para "Imágenes de apoyo").

## Indicaciones sugeridas
| Título | Mensaje |
|---|---|
| Subir mi plan de clase | Te subo mi plan de clase de Prisma LEdui. Explícame qué necesita mi grupo. |
| Adaptar un texto | Adapta este texto para toda mi clase según mi plan. |
| Adaptar un examen | Adapta este examen para toda mi clase sin cambiar las preguntas ni la puntuación. |
| ¿Qué material preparo? | ¿Qué material de apoyo me conviene preparar para los alumnos que más lo necesitan? |
| ¿Cómo consigo el plan? | Todavía no tengo el plan de clase. ¿Cómo lo consigo? |

## Cómo se comporta
- Sin el plan de clase no adapta ni crea materiales: explica cómo conseguirlo en Prisma LEdui.
- Con el plan, lo primero es explicarlo: dónde está la necesidad y cuántos alumnos necesitan más o menos apoyo (perfiles anónimos y agrupados), sin nombres ni números de lista.
- Después empuja a adaptar textos para toda la clase y, tras cada adaptación, propone un material de apoyo concreto según el plan.
- No da teoría: propone, prepara y deja que el docente solo tenga que decir "sí".

## Compartir
Crear → Compartir → "Cualquier persona de la organización" y copiar el enlace. Ese enlace se pone en la variable `VITE_AGENTE_COPILOT` del servicio web (Railway): entonces el plan de clase muestra el botón "Abrir el agente Prisma LEdui".

## Cuando cambie el contenido
Si cambian las reglas o las recetas, se actualizan las instrucciones del agente (Editar → Configurar) y le llega a todo el mundo; no hay que redistribuir nada.
