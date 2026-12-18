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
| Subir mi plan de clase | Te subo mi plan de clase de Prisma LEdui. ¿Qué necesidades hay en mi aula y por dónde empiezo? |
| Adaptar un material | Adapta este material para toda la clase con las reglas LEdui. |
| Glosario del tema | Hazme un glosario de este tema. |
| Agenda de la sesión | Crea la agenda visual de esta sesión. |
| Imágenes de apoyo | Crea imágenes de apoyo para las ideas clave de este tema. |
| Sin plan todavía | No tengo plan de clase. Trabajamos con el LEdui base. |

## Compartir
Crear → Compartir → "Cualquier persona de la organización" y copiar el enlace. Ese enlace se pone en la variable `VITE_AGENTE_COPILOT` del servicio web (Railway): entonces el plan de clase muestra el botón "Abrir el agente Prisma LEdui".

## Cuando cambie el contenido
Si cambian las reglas o las recetas, se actualizan las instrucciones del agente (Editar → Configurar) y le llega a todo el mundo; no hay que redistribuir nada.
