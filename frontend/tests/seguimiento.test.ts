import { describe, expect, it } from 'vitest';
import { claveMomento, momentoDe, valorarConOrientacion } from '../src/engine';
import type { ContentPack, DimNum, Level } from '../src/engine';

const pack = {
  scoring: {},
  dimensions: [1, 2, 3, 4, 5].map(n => ({ num: n, kind: 'support' })).concat([{ num: 6, kind: 'enhancer' }]),
} as unknown as ContentPack;

const niveles = (l: Partial<Record<DimNum, Level>>) =>
  ({ 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, ...l }) as Record<DimNum, Level>;
const inst = (l: Partial<Record<DimNum, Level>>) => ({ niveles: niveles(l), fecha: '2026-10-01' });

describe('momentos del curso', () => {
  it('septiembre a diciembre es el 1.º; enero a agosto, el 2.º del curso anterior', () => {
    expect(momentoDe('2026-09-15')).toEqual({ curso: '2026-27', m: 1 });
    expect(momentoDe('2026-12-31T12:00:00')).toEqual({ curso: '2026-27', m: 1 });
    expect(momentoDe('2027-01-20')).toEqual({ curso: '2026-27', m: 2 });
    expect(momentoDe('2027-06-30')).toEqual({ curso: '2026-27', m: 2 });
    expect(claveMomento(momentoDe('2027-01-20'))).toBe('2026-27·2');
  });
});

describe('valorar con orientación', () => {
  it('se activa con patrón intenso en las mismas dimensiones en los dos momentos', () => {
    const r = valorarConOrientacion(pack, { '2026-27·1': inst({ 1: 3, 2: 3, 3: 2 }), '2026-27·2': inst({ 1: 3, 2: 4 }) });
    expect(r).toEqual({ activa: true, curso: '2026-27', dims: [1, 2] });
  });
  it('no se activa con un solo momento', () => {
    expect(valorarConOrientacion(pack, { '2026-27·1': inst({ 1: 3, 2: 3, 3: 3 }) }).activa).toBe(false);
  });
  it('no se activa si el patrón no es estable (dimensiones distintas)', () => {
    const r = valorarConOrientacion(pack, { '2026-27·1': inst({ 1: 3, 2: 3 }), '2026-27·2': inst({ 3: 3, 4: 3 }) });
    expect(r.activa).toBe(false);
    expect(r.dims).toEqual([]);
  });
  it('no se activa con una sola dimensión ni con nivel 2', () => {
    expect(valorarConOrientacion(pack, { 'a·1': inst({ 1: 3 }), 'a·2': inst({ 1: 3 }) }).activa).toBe(false);
    expect(valorarConOrientacion(pack, { 'a·1': inst({ 1: 2, 2: 2 }), 'a·2': inst({ 1: 2, 2: 2 }) }).activa).toBe(false);
  });
  it('la dimensión potenciadora no cuenta', () => {
    expect(valorarConOrientacion(pack, { 'a·1': inst({ 1: 3, 6: 3 }), 'a·2': inst({ 1: 3, 6: 3 }) }).activa).toBe(false);
  });
  it('Implicación (in_orient_rule = false) no cuenta, aunque sea de apoyo', () => {
    const p07 = { scoring: {}, dimensions: [1, 2, 3, 4, 5].map(n => ({ num: n, kind: 'support' }))
      .concat([{ num: 6, kind: 'support', in_orient_rule: false } as never]) } as unknown as ContentPack;
    const seg = { 'a·1': inst({ 1: 3, 6: 4 }), 'a·2': inst({ 1: 3, 6: 4 }) };
    expect(valorarConOrientacion(p07, seg)).toEqual({ activa: false, curso: 'a', dims: [1] });
    const seg2 = { 'a·1': inst({ 1: 3, 2: 3, 6: 4 }), 'a·2': inst({ 1: 3, 2: 3, 6: 4 }) };
    expect(valorarConOrientacion(p07, seg2).dims).toEqual([1, 2]);
  });
  it('usa el curso más reciente que tiene los dos momentos y respeta la configuración', () => {
    const seg = { '2025-26·1': inst({ 1: 3, 2: 3 }), '2025-26·2': inst({ 1: 3, 2: 3 }), '2026-27·1': inst({}) };
    expect(valorarConOrientacion(pack, seg)).toEqual({ activa: true, curso: '2025-26', dims: [1, 2] });
    const estricto = { ...pack, scoring: { orient_min_dims: 3 } } as unknown as ContentPack;
    expect(valorarConOrientacion(estricto, seg).activa).toBe(false);
  });
});
