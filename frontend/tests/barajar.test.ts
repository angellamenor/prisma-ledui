import { describe, expect, it } from 'vitest';
import { barajarTest } from '../src/alumno/barajar';
import type { UITestItem } from '../src/lib/content';

const op = (sort: number, label: string | null = null) => ({ label, text: `op${sort}`, steps: null, score: null, sort });
const item = (key: string, options = [op(1), op(2), op(3), op(4), op(9)]) =>
  ({ key, dimension_num: 1, stages: ['primaria'], item_type: 'situation', category_label: '', prompt: key, audio_text: null, sort: 0, options }) as unknown as UITestItem;
const items = Array.from({ length: 12 }, (_, i) => item(`P${i}`));

describe('barajar el test para que no se copien', () => {
  it('cada alumno ve otro orden, siempre el mismo para él', () => {
    const a = barajarTest(items, 'ABCD2345-1').map(i => i.key);
    expect(barajarTest(items, 'ABCD2345-1').map(i => i.key)).toEqual(a);
    expect(barajarTest(items, 'ABCD2345-2').map(i => i.key)).not.toEqual(a);
    expect([...a].sort()).toEqual(items.map(i => i.key).sort());
  });
  it('"No lo sé" y "Con las dos" quedan al final; A y B se renombran según su sitio', () => {
    const it0 = item('V', [op(1, 'Tarea A'), op(2, 'Tarea B'), op(3, 'Con las dos'), op(9)]);
    for (const s of ['1', '2', '3', '4', '5', '6']) {
      const o = barajarTest([it0], s)[0]!.options;
      expect(o.map(x => x.label)).toEqual(['Tarea A', 'Tarea B', 'Con las dos', null]);
      expect(o.slice(2).map(x => x.sort)).toEqual([3, 9]);
      expect(o.slice(0, 2).map(x => x.sort).sort()).toEqual([1, 2]);
    }
  });
});
