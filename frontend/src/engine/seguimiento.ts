// Seguimiento a lo largo del curso y regla «valorar con orientación».
//
// La herramienta se aplica en dos momentos del curso: el 1.º de septiembre a diciembre y el 2.º de enero
// a agosto. De cada alumno se guarda una instantánea de sus niveles (ajustados) por momento: solo niveles
// de 1 a 4 por dimensión, nunca respuestas, diagnósticos ni datos de salud.
//
// La regla se activa solo si, en los DOS momentos del mismo curso, aparece un patrón intenso
// (nivel ≥ orient_min_level) en las MISMAS dimensiones de apoyo, y son al menos orient_min_dims.
// Las dimensiones con in_orient_rule = false (Implicación) no cuentan.
// No da puntuación ni nombra ninguna condición: solo recomienda comentarlo con orientación.
import type { ContentPack, DimNum, Level } from './types';

export interface Momento { curso: string; m: 1 | 2 }
export type Instantanea = { niveles: Record<DimNum, Level>; fecha: string };
/** Instantáneas de un alumno, por clave de momento («2026-27·1») */
export type Seguimiento = Record<string, Instantanea>;

export function momentoDe(fecha: string | Date): Momento {
  const d = new Date(fecha);
  const y = d.getFullYear(), mes = d.getMonth() + 1;
  return mes >= 9 ? { curso: `${y}-${String(y + 1).slice(2)}`, m: 1 } : { curso: `${y - 1}-${String(y).slice(2)}`, m: 2 };
}
export const claveMomento = (m: Momento) => `${m.curso}·${m.m}`;

export interface ValorarOrientacion {
  activa: boolean;
  /** Curso del que salen los dos momentos comparados (el más reciente que tiene los dos) */
  curso: string | null;
  /** Dimensiones de apoyo con patrón intenso en los dos momentos */
  dims: DimNum[];
}

export function valorarConOrientacion(pack: ContentPack, seg: Seguimiento): ValorarOrientacion {
  const minNivel = Number(pack.scoring?.orient_min_level ?? 3);
  const minDims = Number(pack.scoring?.orient_min_dims ?? 2);
  const apoyo = pack.dimensions.filter(d => d.kind === 'support' && d.in_orient_rule !== false).map(d => d.num);
  const cursos = [...new Set(Object.keys(seg).map(k => k.split('·')[0]))].sort().reverse();
  for (const curso of cursos as string[]) {
    const a = seg[`${curso}·1`], b = seg[`${curso}·2`];
    if (!a || !b) continue;
    const dims = apoyo.filter(d => (a.niveles[d] ?? 1) >= minNivel && (b.niveles[d] ?? 1) >= minNivel);
    return { activa: dims.length >= minDims, curso, dims };
  }
  return { activa: false, curso: null, dims: [] };
}
