// Almacenamiento local (IndexedDB) del dispositivo. Nada de esto sale del equipo,
// salvo los contadores de uso (usage.ts), que no contienen datos personales.
import type { Seguimiento } from '../engine/seguimiento';
import { get, set, del, keys, clear } from 'idb-keyval';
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

/** Datos del docente y de su centro. Solo en este equipo: se usan en las cabeceras de impresión. */
export interface Teacher {
  nombre: string;
  centro: string;      // nombre del centro
  localidad: string;
  provincia: Provincia;
}
export const PROVINCIAS = ['Albacete', 'Ciudad Real', 'Cuenca', 'Guadalajara', 'Toledo'] as const;
export type Provincia = typeof PROVINCIAS[number];
/** Los códigos de centro de CLM empiezan por el código INE de la provincia */
export const PROVINCIA_POR_CODIGO: Record<string, Provincia> = { '02': 'Albacete', '13': 'Ciudad Real', '16': 'Cuenca', '19': 'Guadalajara', '45': 'Toledo' };

/** Una apertura de la sesión del test (historial del grupo) */
export interface SessionLog {
  openedAt: string;
  closedAt?: string;
  /** Números de lista de los tests recibidos durante esta sesión */
  nums: number[];
  /** Alumnos con test en el grupo cuando se abrió */
  expected: number;
}

/** Envío del alumno pendiente de confirmar por el tutor. */
export interface Outbox { room: string; id: string; num: number; payload: string; done: number; total: number }

export const db = {
  mode: () => get<DeviceMode>('mode'),
  setMode: (m: DeviceMode | null) => (m ? set('mode', m) : del('mode')),
  centerCode: () => get<string>('centerCode'),
  setCenterCode: (c: string) => set('centerCode', c),

  /**
   * Deja el equipo como recién instalado: borra todo lo guardado (perfil del dispositivo, datos del
   * docente, grupos, resultados, observaciones, seguimiento, contenido descargado y preferencias).
   * La aplicación instalada no se desinstala.
   */
  async borrarTodo() {
    await clear();
    try { localStorage.clear(); sessionStorage.clear(); } catch { /* sin almacenamiento */ }
    for (const c of document.cookie.split(';')) {
      const nombre = (c.split('=')[0] ?? '').trim();
      if (nombre) document.cookie = `${nombre}=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/`;
    }
  },
  teacher: () => get<Teacher>('teacher'),
  setTeacher: (t: Teacher) => set('teacher', t),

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
    for (const k of await keys()) if (typeof k === 'string' && (k.includes(`:${id}:`) || k === `plan:${id}` || k === `hist:${id}`)) await del(k);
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

  /** Niveles de cada alumno en cada momento del curso (regla «valorar con orientación»). Solo niveles. */
  seguimiento: async (g: string, n: number) => (await get<Seguimiento>(`seg:${g}:${n}`)) ?? {},
  saveSeguimiento: (g: string, n: number, s: Seguimiento) => set(`seg:${g}:${n}`, s),

  /** Historial de sesiones del test del grupo, de la más reciente a la más antigua */
  history: async (g: string) => (await get<SessionLog[]>(`hist:${g}`)) ?? [],
  saveHistory: (g: string, h: SessionLog[]) => set(`hist:${g}`, h),

  session: () => get<Session>('session'),
  saveSession: (s: Session) => set('session', s),
  closeSession: () => del('session'),

  outbox: () => get<Outbox>('outbox'),
  saveOutbox: (o: Outbox) => set('outbox', o),
  clearOutbox: () => del('outbox'),
};

export const newId = () => crypto.randomUUID();
