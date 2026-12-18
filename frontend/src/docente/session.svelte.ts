// Sesión del test en directo (modo docente). Vive fuera de las pantallas para seguir
// recibiendo respuestas aunque el docente navegue por la aplicación.
// Las respuestas llegan por el buzón del servidor (HTTP), aunque docente y alumno no estén
// conectados a la vez ni en la misma red. El relé en directo (WebSocket) solo da el progreso.
import { packVersion, studentItems } from '../lib/content';
import { registrarMomentoAlumno } from './profiles';
import { db, type Buzon, type Group, type Session, type SessionLog, type TestResult } from '../lib/db';
import { decrypt, encryptFor, roomCode, teacherKeyPair } from '../lib/crypto';
import { nombreCorto } from '../lib/nombres';
import { teacherLink } from '../lib/relay';
import { crearSala, recogerRespuestas, confirmarRespuesta, type Compacto } from '../lib/buzon';
import { barajarTest } from '../alumno/barajar';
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
      } else if (m.type === 'quien') {
        // «¿Eres…?»: solo el nombre y las iniciales, cifrado para el dispositivo que pregunta
        const g = (await db.groups()).find(x => x.id === s.groupId);
        const st = g?.students.find(x => x.num === Number(m.num));
        if (st && m.pubkey) link?.send({ type: 'soy', id: String(m.id), payload: await encryptFor(m.pubkey as JsonWebKey, { n: nombreCorto(st.nombre) }) });
      } else if (m.type === 'result') {
        // Versiones anteriores de la app del alumnado enviaban el resultado por el relé
        try {
          const r = await decrypt<Omit<TestResult, 'receivedAt'>>(s.privateKey, String(m.payload));
          if (await guardar(s.groupId, s.version, r)) link?.send({ type: 'ack', id: String(m.id) });
        } catch {
          live.lastError = 'Ha llegado una respuesta que no se ha podido abrir. Pide al alumno que la envíe de nuevo.';
        }
      }
    },
    (o) => (live.online = o));
}

/** Guarda un test recibido (por el buzón o por el relé). Devuelve false si el número no está en el grupo. */
async function guardar(groupId: string, version: string, r: Omit<TestResult, 'receivedAt'>): Promise<boolean> {
  const g = (await db.groups()).find(x => x.id === groupId);
  if (!g?.students.some(st => st.num === r.num)) { live.lastError = `Llegó un test con el número ${r.num}, que no está en el grupo.`; return false; }
  // Antes de sobrescribir un test anterior, sus niveles quedan guardados en su momento del curso
  if (await db.result(groupId, r.num)) await packVersion(version).then(p => registrarMomentoAlumno(p, g, r.num)).catch(() => {});
  await db.saveResult(groupId, { ...r, receivedAt: new Date().toISOString() });
  if (live.session?.groupId === groupId) {
    if (!live.received.includes(r.num)) live.received.push(r.num);
    delete live.progress[r.num];
    await updateLog(live.session, e => { if (!e.nums.includes(r.num)) e.nums.push(r.num); });
  }
  void track('test_received', { stage: g.stage, version });
  return true;
}

/** Convierte lo que envía el alumno (por posición) en respuestas por pregunta: el orden se recalcula igual que en su dispositivo */
async function abrir(b: Buzon, c: Compacto): Promise<Omit<TestResult, 'receivedAt'>> {
  const pack = await packVersion(c.v);
  const items = barajarTest(studentItems(pack, b.stage), `${b.room}-${c.n}`);
  const answers: TestResult['answers'] = {};
  const telemetry: TestResult['telemetry'] = {};
  items.forEach((it, i) => {
    answers[it.key] = c.a[i] ?? null;
    const t = c.t?.[i];
    if (t) telemetry[it.key] = { ms: t[0], listens: t[1], changes: t[2], pauses: t[3] };
  });
  return { num: c.n, version: c.v, answers, telemetry, origen: 'aula' };
}

/** Recoge lo que haya en el buzón de una sesión y lo borra del servidor en cuanto está guardado */
async function recoger(b: Buzon) {
  let lista: { id: string; payload: string }[];
  try { lista = await recogerRespuestas(b.room, b.token); }
  catch (e) {
    const st = (e as { status?: number }).status;
    if (st === 403 || st === 404) await db.saveBuzones((await db.buzones()).filter(x => x.room !== b.room)); // caducado
    return;
  }
  for (const m of lista) {
    try {
      const c = await decrypt<Compacto>(b.privateKey, m.payload);
      await guardar(b.groupId, c.v, await abrir(b, c));
      await confirmarRespuesta(b.room, b.token, m.id);
    } catch {
      live.lastError = 'Ha llegado una respuesta que no se ha podido abrir. Pide al alumno que la envíe de nuevo.';
    }
  }
}

/** Recoge los tests que hayan quedado en el buzón de sesiones anteriores (hasta 30 días) */
export async function recogerPendientes(groupId?: string) {
  const limite = Date.now() - 30 * 24 * 3600 * 1000;
  const todos = await db.buzones();
  const vivos = todos.filter(b => Date.parse(b.openedAt) > limite);
  if (vivos.length !== todos.length) await db.saveBuzones(vivos);
  for (const b of vivos) if (!groupId || b.groupId === groupId) await recoger(b);
}

let sondeo: ReturnType<typeof setInterval> | null = null;
function vigilarBuzon(s: Session) {
  if (sondeo) clearInterval(sondeo);
  const tick = async () => {
    const b = (await db.buzones()).find(x => x.room === s.room);
    if (b && live.session?.room === s.room) await recoger(b);
  };
  void tick();
  sondeo = setInterval(tick, 4000);
}

async function loadReceived(s: Session) {
  const g = (await db.groups()).find(x => x.id === s.groupId);
  live.received = [];
  for (const st of g?.students ?? []) if (await db.result(s.groupId, st.num)) live.received.push(st.num);
}

export async function openSession(g: Group, version: string) {
  // Si había otra sesión abierta (de este u otro grupo), queda cerrada en su historial
  if (live.session) await closeSession();
  const { privateKey, publicJwk } = await teacherKeyPair();
  // La sala se registra en el servidor para que el alumnado pueda enviar aunque no estemos conectados
  let room = '', token = '';
  for (let i = 0; i < 3 && !token; i++) {
    room = roomCode();
    try { token = (await crearSala(room, publicJwk, version, g.stage)).token; }
    catch (e) { if ((e as { status?: number }).status !== 409) throw new Error('No hay conexión con el servidor. Comprueba la conexión a internet e inténtalo de nuevo.'); }
  }
  if (!token) throw new Error('No se ha podido abrir la sesión. Inténtalo de nuevo.');
  const s: Session = { room, groupId: g.id, version, stage: g.stage, privateKey, publicJwk, openedAt: new Date().toISOString(), token };
  await db.saveSession(s);
  await db.saveBuzones([...(await db.buzones()), { room, token, groupId: g.id, version, stage: g.stage, privateKey, openedAt: s.openedAt }]);
  const h = await db.history(g.id);
  h.unshift({ openedAt: s.openedAt, nums: [], expected: g.students.length });
  await db.saveHistory(g.id, h);
  live.session = s; live.progress = {}; live.lastError = '';
  await loadReceived(s);
  connect(s);
  vigilarBuzon(s);
  void track('test_session_started', { stage: g.stage, version });
}

export async function resumeSession() {
  const s = await db.session();
  if (!s || live.session) return;
  live.session = s;
  await loadReceived(s);
  connect(s);
  vigilarBuzon(s);
}

export async function closeSession() {
  link?.close(); link = null;
  if (sondeo) { clearInterval(sondeo); sondeo = null; }
  // Lo que quede en el buzón se recogerá al volver al grupo (el buzón sigue 30 días)
  if (live.session) { const b = (await db.buzones()).find(x => x.room === live.session!.room); if (b) await recoger(b); }
  if (live.session) await updateLog(live.session, e => { e.closedAt = new Date().toISOString(); });
  await db.closeSession();
  live.session = null; live.online = false; live.progress = {};
}
