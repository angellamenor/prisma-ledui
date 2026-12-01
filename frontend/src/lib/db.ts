// Almacenamiento local (IndexedDB) del dispositivo. Nada de esto sale del equipo,
// salvo los contadores de uso (usage.ts), que no contienen datos personales.
import { get, set, del, keys } from 'idb-keyval';
import type { DimNum, Level, Modality, StageCode, StudentAnswers, TeacherAnswers } from '../engine';

export type DeviceMode = 'docente' | 'alumnado';

export interface Student { num: number; nombre: string; modality: Modality }
export interface Group { id: string; name: string; stage: StageCode; createdAt: string; students: Student[] }

/** Conducta de respuesta por ítem (D14): contexto, no puntúa en la primera versión. */
export interface ItemTelemetry { ms: number; listens: number; changes: number; pauses: number }

export interface TestResult {
  num: number;
  version: string;
  answers: StudentAnswers;
  telemetry: Record<string, ItemTelemetry>;
  receivedAt: string;
}
export interface Observation { answers: TeacherAnswers; updatedAt: string }
export interface Adjustments {
  adjusted: Partial<Record<DimNum, Level>>;
  reviewed: DimNum[];
  /** Observaciones del resumen del nivel 4 (D8). Nunca diagnósticos ni datos clínicos. */
  notes?: string;
}

export interface Session {
  room: string;
  groupId: string;
  version: string;
  stage: StageCode;
  privateKey: CryptoKey;
  publicJwk: JsonWebKey;
  openedAt: string;
}

/** Envío del alumno pendiente de confirmar por el tutor. */
export interface Outbox { room: string; id: string; num: number; payload: string; done: number; total: number }

export const db = {
  mode: () => get<DeviceMode>('mode'),
  setMode: (m: DeviceMode | null) => (m ? set('mode', m) : del('mode')),
  centerCode: () => get<string>('centerCode'),
  setCenterCode: (c: string) => set('centerCode', c),

  groups: async () => (await get<Group[]>('groups')) ?? [],
  saveGroup: async (g: Group) => {
    const all = (await get<Group[]>('groups')) ?? [];
    const i = all.findIndex(x => x.id === g.id);
    if (i >= 0) all[i] = g; else all.push(g);
    await set('groups', all);
  },
  deleteGroup: async (id: string) => {
    const all = ((await get<Group[]>('groups')) ?? []).filter(g => g.id !== id);
    await set('groups', all);
    for (const k of await keys()) if (typeof k === 'string' && k.includes(`:${id}:`)) await del(k);
  },

  result: (g: string, n: number) => get<TestResult>(`res:${g}:${n}`),
  saveResult: (g: string, r: TestResult) => set(`res:${g}:${r.num}`, r),
  observation: (g: string, n: number) => get<Observation>(`obs:${g}:${n}`),
  saveObservation: (g: string, n: number, o: Observation) => set(`obs:${g}:${n}`, o),
  adjustments: async (g: string, n: number) => (await get<Adjustments>(`adj:${g}:${n}`)) ?? { adjusted: {}, reviewed: [] },
  saveAdjustments: (g: string, n: number, a: Adjustments) => set(`adj:${g}:${n}`, a),

  /** Medidas elegidas para el plan de aula del grupo (dimensiones) */
  plan: (g: string) => get<DimNum[]>(`plan:${g}`),
  savePlan: (g: string, dims: DimNum[]) => set(`plan:${g}`, dims),

  session: () => get<Session>('session'),
  saveSession: (s: Session) => set('session', s),
  closeSession: () => del('session'),

  outbox: () => get<Outbox>('outbox'),
  saveOutbox: (o: Outbox) => set('outbox', o),
  clearOutbox: () => del('outbox'),
};

export const newId = () => crypto.randomUUID();
