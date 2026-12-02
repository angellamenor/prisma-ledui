// Cálculo de perfiles a partir de lo guardado en el equipo del docente (compartido por Perfil y Plan).
import { db, type Adjustments, type Group, type Observation, type Student, type TestResult } from '../lib/db';
import type { FullPack } from '../lib/content';
import { adjustLevel, computeProfile, markReviewed, type DimNum, type Profile } from '../engine';

const DIMS: DimNum[] = [1, 2, 3, 4, 5, 6];

export function buildProfile(pack: FullPack, group: Group, student: Student,
  result: TestResult | null, obs: Observation | null, adj: Adjustments): Profile {
  let p = computeProfile(pack, group.stage, student.modality, result?.answers ?? {}, obs?.answers ?? {});
  for (const d of DIMS) {
    const l = adj.adjusted[d];
    if (l && l !== p.adjusted[d]) p = adjustLevel(pack, p, d, l, { withOrientation: true });
  }
  for (const d of adj.reviewed) p = markReviewed(pack, p, d);
  return p;
}

export interface StudentProfile { student: Student; profile: Profile | null; hasTest: boolean; hasObs: boolean }

/** Perfiles de todo el grupo. Solo cuentan los alumnos con algún dato (test u observación). */
export async function groupProfiles(pack: FullPack, group: Group): Promise<StudentProfile[]> {
  const out: StudentProfile[] = [];
  for (const s of group.students) {
    const result = (await db.result(group.id, s.num)) ?? null;
    const obs = (await db.observation(group.id, s.num)) ?? null;
    const adj = await db.adjustments(group.id, s.num);
    out.push({ student: s, hasTest: !!result, hasObs: !!obs,
      profile: result || obs ? buildProfile(pack, group, s, result, obs, adj) : null });
  }
  return out;
}

/** ¿Hay datos de bastante alumnado para que el plan para toda la clase represente al grupo? */
export interface PlanGate { withData: number; total: number; needed: number; ratio: number; open: boolean }
export function planGate(pack: FullPack, total: number, withData: number): PlanGate {
  const ratio = Number(pack.scoring?.plan_min_ratio ?? 0.6);
  const needed = Math.max(1, Math.ceil(total * ratio - 1e-9));
  return { withData, total, needed, ratio, open: total > 0 && withData >= needed };
}
