import { describe, expect, it } from 'vitest';
import { alumnoArchivo, iniciales, nombreArchivo, nombreCorto } from '../src/lib/nombres';

describe('nombres abreviados', () => {
  it('nombre e iniciales de los apellidos', () => {
    expect(nombreCorto('Ejemplo Uno, Ana')).toBe('Ana E. U.');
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
    expect(iniciales('Ejemplo Uno, Ana')).toBe('AE');
    expect(iniciales('Ávila, Óscar')).toBe('ÓÁ');
  });
});

describe('nombres de archivo', () => {
  it('sin tildes ni símbolos', () => {
    expect(alumnoArchivo('Ejemplo Uno, Ana')).toBe('Ana_EU');
    expect(alumnoArchivo('Núñez, Íñigo')).toBe('Inigo_N');
    expect(nombreArchivo('SMR1 · FP', 'IES Centro de Prueba', '2026-12-02')).toBe('SMR1-FP_IES-Centro-de-Prueba_2026-12-02');
    expect(nombreArchivo('5.º A', undefined, '')).toBe('5-A');
  });
});

import { planGate } from '../src/docente/profiles';

describe('apertura del plan para toda la clase', () => {
  it('se abre con la observación de todo el alumnado', () => {
    expect(planGate(22, 21).open).toBe(false);
    expect(planGate(22, 22).open).toBe(true);
  });
  it('un grupo vacío nunca abre el plan', () => {
    expect(planGate(0, 0).open).toBe(false);
  });
});
