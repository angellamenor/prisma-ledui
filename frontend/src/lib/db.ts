// Almacenamiento local (IndexedDB) del dispositivo. Nada de esto sale del equipo,
// salvo los contadores de uso (usage.ts), que no contienen datos personales.
import type { Seguimiento } from '../engine/seguimiento';
import { get, set, del, keys, clear } from 'idb-keyval';
import type { DimNum, Level, Modality, StageCode, StudentAnswers, TeacherAnswers } from '../engine';

export type DeviceMode = 'docente' | 'alumnado';

export interface Student { num: number; nombre: string; modality: Modality }
export interface Group {
  id: string; name: string; stage: StageCode; createdAt: string; students: Student[];
  /** Colocación en la vista de aula: número de lista → sitio (0, 1, 2…, por filas) */
  asientos?: Record<number, number>;
  /** Columnas de la vista de aula */
  columnas?: number;
}

/** Conducta de respuesta por ítem (D14): contexto, no puntúa en la primera versión. */
export interface ItemTelemetry { ms: number; listens: number; changes: number; pauses: number }

export interface TestResult {
  num: number;
  version: string;
  answers: StudentAnswers;
  telemetry: Record<string, ItemTelemetry>;
  receivedAt: string;
  /** 'papel': respuestas pasadas por el docente desde la hoja impresa */
  origen?: 'aula' | 'papel';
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
  /** Secreto para recoger las respuestas del buzón del servidor */
  token?: string;
}

/** Buzón de una sesión: se sigue recogiendo aunque la sesión se cierre (30 días). No se exporta. */
export interface Buzon { room: string; token: string; groupId: string; version: string; stage: StageCode; privateKey: CryptoKey; openedAt: string }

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

  /** Borra todo lo guardado de un alumno que sale del grupo (prueba, observación, ajustes y seguimiento). */
  borrarDatosAlumno: async (g: string, n: number) => {
    for (const k of ['res', 'obs', 'adj', 'seg']) await del(`${k}:${g}:${n}`);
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

  /** Niveles de cada alumno en cada momento del curso (regla "valorar con orientación"). Solo niveles. */
  seguimiento: async (g: string, n: number) => (await get<Seguimiento>(`seg:${g}:${n}`)) ?? {},
  saveSeguimiento: (g: string, n: number, s: Seguimiento) => set(`seg:${g}:${n}`, s),

  /** Historial de sesiones del test del grupo, de la más reciente a la más antigua */
  history: async (g: string) => (await get<SessionLog[]>(`hist:${g}`)) ?? [],
  saveHistory: (g: string, h: SessionLog[]) => set(`hist:${g}`, h),

  session: () => get<Session>('session'),
  saveSession: (s: Session) => set('session', s),
  closeSession: () => del('session'),

  buzones: async () => (await get<Buzon[]>('buzones')) ?? [],
  saveBuzones: (b: Buzon[]) => set('buzones', b),

  outbox: () => get<Outbox>('outbox'),
  saveOutbox: (o: Outbox) => set('outbox', o),
  clearOutbox: () => del('outbox'),
};

export const newId = () => crypto.randomUUID();

/* ---------- Exportar e importar el perfil del docente ---------- */

/** Claves de un grupo: resultados, observaciones, ajustes, plan, seguimiento e historial de sesiones */
const DATOS_GRUPO = /^(res|obs|adj|seg):[^:]+:\d+$|^(plan|hist):[^:]+$/;

export interface CopiaPerfil {
  app: 'prisma-ledui';
  formato: 1;
  exportadoEl: string;
  datos: Record<string, unknown>;
}

/**
 * Todo lo del docente en un solo archivo, para llevarlo a otro equipo: sus datos, el código de centro,
 * los grupos con el alumnado y todo lo trabajado con ellos. No incluye la sesión abierta (su clave
 * privada no sale del equipo), el contenido descargado ni los contadores de uso.
 */
export async function exportarPerfil(): Promise<CopiaPerfil> {
  const datos: Record<string, unknown> = {};
  for (const k of await keys()) {
    if (typeof k !== 'string') continue;
    if (k === 'teacher' || k === 'centerCode' || k === 'groups' || DATOS_GRUPO.test(k)) datos[k] = await get(k);
  }
  return { app: 'prisma-ledui', formato: 1, exportadoEl: new Date().toISOString(), datos };
}

/** Comprueba que un archivo es una copia de Prisma LEdui y cuenta lo que trae. */
export function leerCopia(x: unknown): { copia: CopiaPerfil; grupos: number } | null {
  const c = x as CopiaPerfil;
  if (!c || c.app !== 'prisma-ledui' || c.formato !== 1 || typeof c.datos !== 'object' || !c.datos) return null;
  const grupos = c.datos.groups;
  if (grupos !== undefined && !Array.isArray(grupos)) return null;
  for (const k of Object.keys(c.datos)) if (!(k === 'teacher' || k === 'centerCode' || k === 'groups' || DATOS_GRUPO.test(k))) return null;
  return { copia: c, grupos: (grupos as Group[] | undefined)?.length ?? 0 };
}

/**
 * Incorpora una copia a este equipo. Los datos del docente se sustituyen; los grupos se suman a los
 * que ya hay (si un grupo ya existe, la copia lo sustituye con todo lo suyo).
 */
export async function importarPerfil(c: CopiaPerfil) {
  const d = c.datos;
  if (d.teacher) await set('teacher', d.teacher);
  if (typeof d.centerCode === 'string') await set('centerCode', d.centerCode);
  const nuevos = (d.groups as Group[] | undefined) ?? [];
  const todos = (await get<Group[]>('groups')) ?? [];
  for (const g of nuevos) {
    const i = todos.findIndex(x => x.id === g.id);
    if (i >= 0) {
      // Se sustituye entero: se borra antes lo que hubiera de ese grupo en este equipo
      for (const k of await keys()) if (typeof k === 'string' && DATOS_GRUPO.test(k) && k.split(':')[1] === g.id) await del(k);
      todos[i] = g;
    } else todos.push(g);
  }
  await set('groups', todos);
  for (const [k, v] of Object.entries(d)) if (DATOS_GRUPO.test(k)) await set(k, v);
}
