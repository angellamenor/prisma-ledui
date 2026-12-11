import { describe, expect, it } from 'vitest';
import { personalizar, textoAlumnado } from '../src/docente/alumnado';

describe('indicaciones con la edad del alumnado', () => {
  it('cambia {{alumnado}} por la etapa y la edad del grupo', () => {
    const t = personalizar('PARA QUIÉN:\n{{alumnado}}.\nAjusta la extensión a esa edad.', 'primaria');
    expect(t).toContain('Educación Primaria (de 6 a 12 años).');
    expect(t).not.toContain('{{');
  });
  it('sin etapa deja un hueco entre corchetes para que lo complete el docente', () => {
    expect(textoAlumnado(undefined)).toContain('[indica la etapa y la edad]');
  });
});
