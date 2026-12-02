import { describe, expect, it } from 'vitest';
import { alumnoArchivo, iniciales, nombreArchivo, nombreCorto } from '../src/lib/nombres';

describe('nombres abreviados', () => {
  it('nombre e iniciales de los apellidos', () => {
    expect(nombreCorto('Calvo González, Iker')).toBe('Iker C. G.');
    expect(nombreCorto('  Andújar   Gil,  Jorge ')).toBe('Jorge A. G.');
    expect(nombreCorto('Ruiz, Ana María')).toBe('Ana María R.');
  });
  it('se saltan las partículas', () => {
    expect(nombreCorto('de la Fuente Ruiz, Lucía')).toBe('Lucía F. R.');
    expect(nombreCorto('Do Santos Kramer, Víctor')).toBe('Víctor D. S. K.');
    expect(nombreCorto('Prueba Dos, Luis')).toBe('Luis P. D.');
  });
  it('sin coma: primera palabra = nombre', () => {
    expect(nombreCorto('Lucía Pérez Gil')).toBe('Lucía P. G.');
    expect(nombreCorto('Lucía')).toBe('Lucía');
  });
  it('iniciales para el avatar', () => {
    expect(iniciales('Calvo González, Iker')).toBe('IC');
    expect(iniciales('Ávila, Óscar')).toBe('ÓÁ');
  });
});

describe('nombres de archivo', () => {
  it('sin tildes ni símbolos', () => {
    expect(alumnoArchivo('Calvo González, Iker')).toBe('Iker_CG');
    expect(alumnoArchivo('Núñez, Íñigo')).toBe('Inigo_N');
    expect(nombreArchivo('SMR1 · FP', 'CIFP Virgen de Gracia', '2026-12-02')).toBe('SMR1-FP_CIFP-Virgen-de-Gracia_2026-12-02');
    expect(nombreArchivo('5.º A', undefined, '')).toBe('5-A');
  });
});

import { planGate } from '../src/docente/profiles';
import type { FullPack } from '../src/lib/content';

describe('umbral del plan para toda la clase', () => {
  const pack = (r?: number) => ({ scoring: r === undefined ? {} : { plan_min_ratio: r } }) as unknown as FullPack;
  it('60 % por defecto, redondeando hacia arriba', () => {
    expect(planGate(pack(), 22, 13)).toMatchObject({ needed: 14, open: false });
    expect(planGate(pack(), 22, 14)).toMatchObject({ needed: 14, open: true });
    expect(planGate(pack(), 10, 6)).toMatchObject({ needed: 6, open: true });
  });
  it('se configura desde el contenido', () => {
    expect(planGate(pack(0.5), 22, 11).open).toBe(true);
    expect(planGate(pack(0.7), 3, 2)).toMatchObject({ needed: 3, open: false });
  });
  it('un grupo vacío nunca abre el plan', () => {
    expect(planGate(pack(), 0, 0).open).toBe(false);
  });
});
