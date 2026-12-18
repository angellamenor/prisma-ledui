// Paquete de contenido: se descarga del servidor y se guarda para funcionar sin conexión.
import { get, set } from 'idb-keyval';
import { API_URL, CONTENT_LOCALE } from './config';
import type { ContentPack, DimNum, StageCode, TestItem, ObservationItem } from '../engine';

export interface UIOption { label: string | null; text: string; steps: { text: string }[] | null; score: number | null; sort: number }
export interface UITestItem extends TestItem {
  item_type: 'choose_version' | 'micro_task' | 'situation' | 'preference';
  category_label: string;
  prompt: string;
  audio_text: string | null;
  sort: number;
  options: UIOption[];
}
export interface UIObservationItem extends ObservationItem { text: string; sort: number }
export interface Sheet { dimension: DimNum; level: number; rules: number[]; classroom: string[]; prompts: string[] }
/** mejora: reescribe el material del docente · ampliacion: crea un material nuevo que lo completa */
export type PromptKind = 'mejora' | 'ampliacion';
/** Dónde se aplica sobre todo: explicaciones, textos, tareas y exámenes */
export type PromptUse = 'explicaciones' | 'textos' | 'tareas';
export interface Prompt { key: string; title: string; text: string; kind?: PromptKind; uses?: PromptUse[]; featured?: boolean }
export interface ClassMeasure { key: string; dimension: DimNum; classroom: string; prompt: string | null }

export interface FullPack extends ContentPack {
  test_items: UITestItem[];
  observation_items: UIObservationItem[];
  frequency: { value: number; label: string }[];
  sheets: Sheet[] | null;
  prompts: Prompt[] | null;
  class_measures: ClassMeasure[] | null;
  /** Las 10 reglas LEdui (base para toda la clase) */
  rules?: { num: number; name: string; description: string; dimension_num?: number }[] | null;
}

async function fetchJson<T>(path: string): Promise<T> {
  const r = await fetch(API_URL + path);
  if (!r.ok) throw new Error(`${r.status} ${path}`);
  return r.json() as Promise<T>;
}

/** Versión publicada más reciente (o la guardada, sin conexión). */
export async function latestPack(): Promise<FullPack> {
  try {
    const { version } = await fetchJson<{ version: string }>(`/content/latest?locale=${encodeURIComponent(CONTENT_LOCALE)}`);
    return await packVersion(version);
  } catch (e) {
    const cached = await get<string>(`latest:${CONTENT_LOCALE}`);
    if (cached) { const p = await get<FullPack>(`pack:${cached}`); if (p) return comillasRectas(p); }
    throw e;
  }
}

/** Criterio de estilo: en la aplicación se usan comillas rectas ("…"), también en el contenido. */
export function comillasRectas<T>(x: T): T {
  if (typeof x === 'string') return x.replace(/[«»“”]/g, '"') as T;
  if (Array.isArray(x)) return x.map(comillasRectas) as T;
  if (x && typeof x === 'object') return Object.fromEntries(Object.entries(x).map(([k, v]) => [k, comillasRectas(v)])) as T;
  return x;
}

/** Una versión concreta: primero la guardada (las versiones publicadas no cambian). */
export async function packVersion(version: string): Promise<FullPack> {
  const cached = await get<FullPack>(`pack:${version}`);
  if (cached) return comillasRectas(cached);
  const p = await fetchJson<FullPack>(`/content/${encodeURIComponent(version)}`);
  await set(`pack:${version}`, p);
  await set(`latest:${CONTENT_LOCALE}`, version);
  return comillasRectas(p);
}

export const studentItems = (p: FullPack, stage: StageCode) =>
  p.test_items.filter(i => i.stages.includes(stage)).sort((a, b) => a.sort - b.sort);

export const observationItems = (p: FullPack, stage: StageCode) =>
  p.observation_items.filter(i => i.stages.includes(stage)).sort((a, b) => a.dimension_num - b.dimension_num || a.sort - b.sort);

export const dimName = (p: FullPack, d: DimNum) => p.dimensions.find(x => x.num === d)?.name ?? `Dimensión ${d}`;
