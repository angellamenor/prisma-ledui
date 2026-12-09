// Cálculo de perfiles a partir de lo guardado en el equipo del docente (compartido por Perfil y Plan).
import { db, type Adjustments, type Group, type Observation, type Student, type TestResult } from '../lib/db';
import type { FullPack } from '../lib/content';
import { adjustLevel, claveMomento, computeProfile, markReviewed, momentoDe, valorarConOrientacion,
  type DimNum, type Profile, type Seguimiento, type ValorarOrientacion } from '../engine';

const DIMS: DimNum[] = [1, 2, 3, 4, 5, 6];

export function buildProfile(pack: FullPack, group: Group, student: Student,
  result: TestResult | null, obs: Observation | null, adj: Adjustments): Profile {
  // Ya no hay modalidades: siempre se usan las dos fuentes que haya. Si el alumno no hizo la prueba,
  // cuenta solo la observación del tutor (también en grupos antiguos marcados como "solo docente").
  void student;
  let p = computeProfile(pack, group.stage, 'full', result?.answers ?? {}, obs?.answers ?? {});
  for (const d of DIMS) {
    const l = adj.adjusted[d];
    if (l && l !== p.adjusted[d]) p = adjustLevel(pack, p, d, l, { withOrientation: true });
  }
  for (const d of adj.reviewed) p = markReviewed(pack, p, d);
  return p;
}

export interface StudentProfile {
  student: Student; profile: Profile | null; hasTest: boolean; hasObs: boolean;
  /** Regla "valorar con orientación" (dos momentos del curso) */
  orientacion: ValorarOrientacion;
}

/**
 * Guarda los niveles del alumno en el momento del curso al que pertenecen sus datos (la fecha más
 * reciente de su test o su observación). Se llama al ver perfiles y ANTES de sobrescribir un test o una
 * observación, para que la instantánea de septiembre no se pierda cuando lleguen los datos de enero.
 */
export async function registrarMomento(pack: FullPack, group: Group, student: Student,
  result: TestResult | null, obs: Observation | null, adj: Adjustments, profile?: Profile): Promise<Seguimiento> {
  const seg = await db.seguimiento(group.id, student.num);
  if (!result && !obs) return seg;
  const p = profile ?? buildProfile(pack, group, student, result, obs, adj);
  const fecha = [result?.receivedAt, obs?.updatedAt].filter((x): x is string => !!x).sort().at(-1)!;
  const k = claveMomento(momentoDe(fecha));
  const niveles = { ...p.adjusted };
  if (JSON.stringify(seg[k]?.niveles) !== JSON.stringify(niveles) || seg[k]?.fecha !== fecha) {
    seg[k] = { niveles, fecha };
    await db.saveSeguimiento(group.id, student.num, seg);
  }
  return seg;
}

/** Igual que registrarMomento, leyendo los datos guardados del alumno. */
export async function registrarMomentoAlumno(pack: FullPack, group: Group, num: number) {
  const student = group.students.find(s => s.num === num);
  if (!student) return;
  const result = (await db.result(group.id, num)) ?? null;
  const obs = (await db.observation(group.id, num)) ?? null;
  await registrarMomento(pack, group, student, result, obs, await db.adjustments(group.id, num));
}

/** Perfiles de todo el grupo. Solo cuentan los alumnos con algún dato (test u observación). */
export async function groupProfiles(pack: FullPack, group: Group): Promise<StudentProfile[]> {
  const out: StudentProfile[] = [];
  for (const s of group.students) {
    const result = (await db.result(group.id, s.num)) ?? null;
    const obs = (await db.observation(group.id, s.num)) ?? null;
    const adj = await db.adjustments(group.id, s.num);
    const profile = result || obs ? buildProfile(pack, group, s, result, obs, adj) : null;
    const seg = await registrarMomento(pack, group, s, result, obs, adj, profile ?? undefined);
    out.push({ student: s, hasTest: !!result, hasObs: !!obs, profile, orientacion: valorarConOrientacion(pack, seg) });
  }
  return out;
}

/** Alumnado que hace la prueba: todo el grupo, salvo en las etapas sin prueba del alumno (Infantil). */
export function alumnadoConPrueba(pack: FullPack, group: Group): Student[] {
  return pack.stages.find(s => s.code === group.stage)?.student_test === 'none' ? [] : group.students;
}

/** Estado de un grupo: terminado cuando todo el alumnado tiene su prueba (si la etapa la tiene) y la observación del tutor. */
export async function estadoGrupo(pack: FullPack, group: Group): Promise<{ terminado: boolean; hechos: number; total: number }> {
  const conPrueba = alumnadoConPrueba(pack, group).length > 0;
  let hechos = 0;
  for (const s of group.students) {
    const ok = !!(await db.observation(group.id, s.num)) && (!conPrueba || !!(await db.result(group.id, s.num)));
    if (ok) hechos++;
  }
  const total = group.students.length;
  return { terminado: total > 0 && hechos === total, hechos, total };
}

/** ¿Hay datos de bastante alumnado para que el plan para toda la clase represente al grupo? */
export interface PlanGate { withData: number; total: number; needed: number; ratio: number; open: boolean }
export function planGate(pack: FullPack, total: number, withData: number): PlanGate {
  const ratio = Number(pack.scoring?.plan_min_ratio ?? 0.6);
  const needed = Math.max(1, Math.ceil(total * ratio - 1e-9));
  return { withData, total, needed, ratio, open: total > 0 && withData >= needed };
}
