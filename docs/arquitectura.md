# Arquitectura · decisiones (25-11-2026)

1. **Versión web instalable (PWA).** La app del tutor se instala desde el navegador
   y funciona sin conexión con el último paquete de contenido descargado.
2. **Datos del alumnado solo en el equipo del tutor** (IndexedDB). El alumno entra
   con código de clase y número de lista; nunca escribe su nombre.
3. **Buzón cifrado para el test (17-12-2026).** Al dar voz al alumnado, el equipo del tutor
   registra la sala (código + clave pública) y recibe un token. El navegador del alumno
   cifra con esa clave solo su número de lista, la versión, la respuesta de cada pregunta
   por posición y la telemetría en cifras, y lo deja en el buzón por HTTP. El servidor lo
   guarda sin poder leerlo hasta que el tutor lo recoge con su token y lo borra (máximo
   30 días). Funciona aunque alumno y tutor no estén en la misma red ni conectados a la vez.
   El relé WebSocket queda solo para el progreso en directo (quién está respondiendo).
4. **Contenido en base de datos, versionado.** Una versión publicada no se puede
   modificar. Cada evaluación registra la versión usada.
5. **Estadísticas solo de uso.** Contadores diarios por código de centro, etapa,
   versión, evento y referencia de contenido. Sin hora, sin identificadores de
   alumno o grupo, sin texto libre. Informes por centro con mínimo de 5.
6. **GitHub → Railway.** CI en GitHub Actions; staging desde `develop`, producción
   desde `main`; migraciones automáticas antes de cada despliegue. La configuración
   de Railway se hace en la interfaz y está documentada en el README.

## Pendiente
- Clonar una versión publicada en un nuevo borrador (endpoint de administración).
- Motor de cálculo de niveles en la app.
- Panel de edición de contenido (con autenticación).
- Umbrales y pesos definitivos (tras revisión con orientación y pilotaje).
