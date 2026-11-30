// Estadísticas de uso (solo modo docente): contadores por día, sin datos personales.
// Se acumulan en el equipo y se envían en lotes; si no hay conexión, se reintentan.
import { get, set } from 'idb-keyval';
import { API_URL } from './config';
import { db } from './db';

type Ev = 'app_opened' | 'class_created' | 'test_session_started' | 'test_received' | 'observation_done'
  | 'level_adjusted_up' | 'level_adjusted_down' | 'sheet_viewed' | 'prompt_copied' | 'measure_added';

interface Count { day: string; center_code: string; stage: string; version: string; event: Ev; ref: string; count: number }

const today = () => new Date().toISOString().slice(0, 10);

export async function track(event: Ev, opts: { stage?: string; version: string; ref?: string }) {
  const center = await db.centerCode();
  if (!center) return;
  const q = (await get<Count[]>('usage')) ?? [];
  const k = { day: today(), center_code: center, stage: opts.stage ?? '-', version: opts.version, event, ref: opts.ref ?? '-' };
  const hit = q.find(c => c.day === k.day && c.stage === k.stage && c.version === k.version && c.event === k.event && c.ref === k.ref);
  if (hit) hit.count++; else q.push({ ...k, count: 1 });
  await set('usage', q);
  void flush();
}

let flushing = false;
export async function flush() {
  if (flushing) return;
  flushing = true;
  try {
    const q = (await get<Count[]>('usage')) ?? [];
    if (!q.length) return;
    const r = await fetch(`${API_URL}/usage`, { method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ counts: q.slice(0, 200) }) });
    if (r.ok || r.status === 422) await set('usage', q.slice(200)); // 422: datos no válidos, se descartan
  } catch { /* sin conexión: se reintenta en el siguiente evento */ } finally { flushing = false; }
}
