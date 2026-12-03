// Sesión del test en directo (modo docente). Vive fuera de las pantallas para seguir
// recibiendo respuestas aunque el docente navegue por la aplicación.
import { packVersion } from '../lib/content';
import { registrarMomentoAlumno } from './profiles';
import { db, type Group, type Session, type SessionLog, type TestResult } from '../lib/db';
import { decrypt, roomCode, teacherKeyPair } from '../lib/crypto';
import { teacherLink } from '../lib/relay';
import { track } from '../lib/usage';

export const live = $state({
  session: null as Session | null,
  online: false,
  received: [] as number[],                          // números de lista ya recibidos
  progress: {} as Record<number, { done: number; total: number }>,
  lastError: '',
});

let link: ReturnType<typeof teacherLink> | null = null;

/** Actualiza la entrada del historial que corresponde a la sesión s */
async function updateLog(s: Session, fn: (e: SessionLog) => void) {
  const h = await db.history(s.groupId);
  const e = h.find(x => x.openedAt === s.openedAt);
  if (!e) return;
  fn(e);
  await db.saveHistory(s.groupId, h);
}

function connect(s: Session) {
  link?.close();
  link = teacherLink(s.room, { type: 'hello', pubkey: s.publicJwk, version: s.version, stage: s.stage },
    async (m) => {
      if (m.type === 'progress') {
        live.progress[Number(m.num)] = { done: Number(m.done), total: Number(m.total) };
      } else if (m.type === 'result') {
        try {
          const r = await decrypt<Omit<TestResult, 'receivedAt'>>(s.privateKey, String(m.payload));
          const groups = await db.groups();
          const g = groups.find(x => x.id === s.groupId);
          if (!g?.students.some(st => st.num === r.num)) { live.lastError = `Llegó un test con el número ${r.num}, que no está en el grupo.`; return; }
          // Antes de sobrescribir un test anterior, sus niveles quedan guardados en su momento del curso
          if (await db.result(s.groupId, r.num)) {
            await packVersion(s.version).then(p => registrarMomentoAlumno(p, g, r.num)).catch(() => {});
          }
          await db.saveResult(s.groupId, { ...r, receivedAt: new Date().toISOString() });
          if (!live.received.includes(r.num)) live.received.push(r.num);
          await updateLog(s, e => { if (!e.nums.includes(r.num)) e.nums.push(r.num); });
          delete live.progress[r.num];
          link?.send({ type: 'ack', id: String(m.id) });
          void track('test_received', { stage: s.stage, version: s.version });
        } catch {
          live.lastError = 'Ha llegado una respuesta que no se ha podido abrir. Pide al alumno que la envíe de nuevo.';
        }
      }
    },
    (o) => (live.online = o));
}

async function loadReceived(s: Session) {
  const g = (await db.groups()).find(x => x.id === s.groupId);
  live.received = [];
  for (const st of g?.students ?? []) if (await db.result(s.groupId, st.num)) live.received.push(st.num);
}

export async function openSession(g: Group, version: string) {
  // Si había otra sesión abierta (de este u otro grupo), queda cerrada en su historial
  if (live.session) await updateLog(live.session, e => { e.closedAt ??= new Date().toISOString(); });
  const { privateKey, publicJwk } = await teacherKeyPair();
  const s: Session = { room: roomCode(), groupId: g.id, version, stage: g.stage, privateKey, publicJwk, openedAt: new Date().toISOString() };
  await db.saveSession(s);
  const h = await db.history(g.id);
  h.unshift({ openedAt: s.openedAt, nums: [], expected: g.students.filter(x => x.modality === 'full').length });
  await db.saveHistory(g.id, h);
  live.session = s; live.progress = {}; live.lastError = '';
  await loadReceived(s);
  connect(s);
  void track('test_session_started', { stage: g.stage, version });
}

export async function resumeSession() {
  const s = await db.session();
  if (!s || live.session) return;
  live.session = s;
  await loadReceived(s);
  connect(s);
}

export async function closeSession() {
  link?.close(); link = null;
  if (live.session) await updateLog(live.session, e => { e.closedAt = new Date().toISOString(); });
  await db.closeSession();
  live.session = null; live.online = false; live.progress = {};
}
