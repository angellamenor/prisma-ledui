// Configuración de despliegue (variables de Vite en tiempo de construcción).
//   VITE_API_URL         https://prisma-ledui-staging.up.railway.app
//   VITE_CONTENT_LOCALE  'es' en producción · 'es-pruebas' en staging
//   VITE_AGENTE_COPILOT  enlace para compartir del agente Prisma LEdui en Copilot (si no está, no sale el botón)
export const API_URL: string = (import.meta.env.VITE_API_URL as string | undefined)?.replace(/\/$/, '') || 'http://localhost:8000';
export const WS_URL: string = API_URL.replace(/^http/, 'ws');
export const CONTENT_LOCALE: string = (import.meta.env.VITE_CONTENT_LOCALE as string | undefined) || 'es';

/** Enlace del agente Prisma LEdui en Copilot (compartido en la organización) */
export const AGENTE_COPILOT: string = (import.meta.env.VITE_AGENTE_COPILOT as string | undefined) || '';
