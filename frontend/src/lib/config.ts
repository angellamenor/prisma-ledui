// Configuración de despliegue (variables de Vite en tiempo de construcción).
//   VITE_API_URL         https://prisma-ledui-staging.up.railway.app
//   VITE_CONTENT_LOCALE  'es' en producción · 'es-pruebas' en staging
export const API_URL: string = (import.meta.env.VITE_API_URL as string | undefined)?.replace(/\/$/, '') || 'http://localhost:8000';
export const WS_URL: string = API_URL.replace(/^http/, 'ws');
export const CONTENT_LOCALE: string = (import.meta.env.VITE_CONTENT_LOCALE as string | undefined) || 'es';
