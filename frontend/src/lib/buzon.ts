// Buzón del test del alumnado en el servidor (HTTP). Las respuestas viajan cifradas con la clave
// del docente y llegan aunque no estéis conectados a la vez ni en la misma red.
// Dentro solo van el número de lista y, por posición, la respuesta de cada pregunta.
import { API_URL } from './config';
import type { StageCode } from '../engine/types';

export interface SalaMeta { pubkey: JsonWebKey; version: string; stage: StageCode }

/** Lo que envía el alumno (cifrado): n = número de lista, v = versión, a = respuesta por posición
 *  (el "sort" de la opción; null si no contestó), t = [ms, escuchas, cambios, pausas] por posición */
export interface Compacto { n: number; v: string; a: (number | null)[]; t?: [number, number, number, number][] }

async function pedir(path: string, init?: RequestInit) {
  const r = await fetch(`${API_URL}${path}`, { ...init, headers: { 'Content-Type': 'application/json', ...(init?.headers ?? {}) } });
  if (!r.ok) throw Object.assign(new Error(`HTTP ${r.status}`), { status: r.status });
  return r.json();
}

export const crearSala = (code: string, pubkey: JsonWebKey, version: string, stage: StageCode): Promise<{ token: string }> =>
  pedir('/salas', { method: 'POST', body: JSON.stringify({ code, pubkey, version, stage }) });

export const verSala = (code: string): Promise<SalaMeta> => pedir(`/salas/${code}`);

export const enviarRespuesta = (code: string, id: string, payload: string) =>
  pedir(`/salas/${code}/respuestas`, { method: 'POST', body: JSON.stringify({ id, payload }) });

export const recogerRespuestas = (code: string, token: string): Promise<{ id: string; payload: string }[]> =>
  pedir(`/salas/${code}/respuestas`, { headers: { Authorization: `Bearer ${token}` } });

export const confirmarRespuesta = (code: string, token: string, id: string) =>
  pedir(`/salas/${code}/respuestas/${id}`, { method: 'DELETE', headers: { Authorization: `Bearer ${token}` } });
