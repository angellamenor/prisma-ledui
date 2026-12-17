# Prisma LEdui

Respuesta educativa inclusiva para el alumnado con TEA, basada en el estándar LEdui.

## Principio de diseño

**El servidor nunca guarda datos del alumnado.** Las evaluaciones, los perfiles
y los nombres viven solo en el navegador del tutor. El servidor tiene tres
funciones:

| Función | Ruta | Qué guarda |
|---|---|---|
| Contenido versionado (ítems, fichas, prompts, umbrales) | `GET /content/latest`, `GET /content/{versión}` | El catálogo de contenido |
| Estadísticas de uso | `POST /usage` | Contadores por día y código de centro |
| Relé del test | `WS /ws/{sala}/{rol}` | Nada: reenvía en directo y olvida |

## Estructura

```
backend/
  app/            API FastAPI (main.py, buzon.py, relay.py, db.py)
  migrations/     SQL numerado; se aplica en orden y una sola vez
  migrate.py      aplica las migraciones (Railway lo lanza antes de cada despliegue)
  tests/          pruebas contra PostgreSQL real
  pytest.ini      configuración de las pruebas
frontend/
  src/engine/     motor de cálculo (niveles, revisión, plan de aula)
  src/lib/        almacenamiento local, cifrado, lector de listas, relé, estadísticas
  src/docente/    pantallas del docente
  src/alumno/     pantallas del test del alumnado
  e2e/            prueba de punta a punta con navegador (docente + alumno)
docs/             arquitectura y decisiones
```

## Trabajar en local

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
export DATABASE_URL=postgresql://postgres:postgres@localhost:5432/prisma
python migrate.py
uvicorn app.main:app --reload
pytest
```

## Despliegue en Railway

| | Rama | Dirección | Base de datos |
|---|---|---|---|
| staging | `develop` | https://prisma-ledui-staging.up.railway.app | PostgreSQL propio |
| production | `main` | https://prisma-ledui-production.up.railway.app | PostgreSQL propio |

Railway retiró la configuración en archivo (`railway.json`), así que se configura en la
interfaz. Ajustes del servicio `prisma-ledui`, **iguales en los dos entornos** salvo la rama:

| Sección | Ajuste | Valor |
|---|---|---|
| Source | Root Directory | `/backend` |
| Source | Branch | `main` (production) · `develop` (staging) |
| Source | Wait for CI | activado |
| Scale | Region | EU West |
| Deploy | Pre-deploy Command | `python migrate.py` |
| Deploy | Pre-deploy Timeout | `120` |
| Deploy | Custom Start Command | `uvicorn app.main:app --host 0.0.0.0 --port $PORT` |
| Deploy | Healthcheck Path | `/health` |
| Deploy | Serverless | desactivado (el relé necesita conexiones abiertas) |
| Variables | `DATABASE_URL` | `${{Postgres.DATABASE_URL}}` |

Build: automático (Railpack detecta Python por `requirements.txt` y `.python-version`).

Si un despliegue se queda en «waiting for CI» con GitHub en verde: Ctrl/Cmd + K →
«Deploy Latest Commit» (no «Redeploy»).

### Servicio `web` (la aplicación instalable)

Segundo servicio del mismo proyecto de Railway, desde el mismo repositorio, en los dos entornos:

| Sección | Ajuste | Valor |
|---|---|---|
| Source | Root Directory | `/frontend` |
| Source | Branch / Wait for CI | igual que el servicio de la API |
| Build | (automático) | Railpack ejecuta `npm ci` y `npm run build` |
| Deploy | Custom Start Command | `npm start` |
| Variables | `VITE_API_URL` | dirección pública de la API de ese entorno |
| Variables | `VITE_CONTENT_LOCALE` | `es-pruebas` en staging · `es` en producción |

Y en el servicio de la API, la variable `CORS_ORIGINS` con la dirección pública del servicio `web`.

## Flujo de trabajo

1. Se trabaja en ramas a partir de `develop` y se integra por *pull request*.
2. GitHub Actions ejecuta migraciones y pruebas en cada *push* y PR.
3. `develop` → Railway, entorno **staging**. `main` → Railway, entorno **production**.
4. Railway espera a que la CI pase («Wait for CI») antes de desplegar.
5. Antes de arrancar la nueva versión, Railway ejecuta `python migrate.py`.
   Si la migración falla, el despliegue se cancela y sigue la versión anterior.

## Reglas para las migraciones

- Nunca se edita una migración ya aplicada: `migrate.py` compara checksums y detiene el despliegue.
- Cada cambio de esquema es un archivo nuevo: `0004_lo_que_sea.sql`.
- El **contenido** (ítems, fichas…) no se cambia con migraciones salvo la carga inicial:
  se edita desde el panel de administración y se publica como nueva versión.
