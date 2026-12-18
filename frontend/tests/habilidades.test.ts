import { describe, expect, it } from 'vitest';
import { habilidades, habilidadesPara, zipHabilidad } from '../src/lib/habilidades';
import { crc32 } from '../src/lib/zip';
import type { FullPack } from '../src/lib/content';

const pack = {
  rules: [{ num: 1, name: 'Claridad lingüística', description: 'Frases cortas.' }],
  prompts: [
    { key: 'P-LIN-GLOSARIO', title: 'Glosario del tema', kind: 'ampliacion', featured: true, text: 'Crea un glosario.\n\nPARA QUIÉN:\n{{alumnado}}.\n\nTU MATERIAL:\n[Pega aquí tu material]' },
    { key: 'P-MUL-PICTOS', title: 'Pasos con pictogramas', kind: 'ampliacion', text: 'Pictos para {{alumnado}}.' },
    { key: 'P-LIN-R1', title: 'Lenguaje claro', kind: 'mejora', text: 'Reescribe.' },
  ],
} as unknown as FullPack;

describe('habilidades de Copilot', () => {
  const hs = habilidades(pack);
  it('solo las recetas que crean materiales de apoyo, más imágenes de apoyo', () => {
    expect(hs.map(h => h.nombre)).toEqual(['ledui-glosario-del-tema', 'ledui-pasos-con-pictogramas', 'ledui-imagenes-de-apoyo']);
  });
  it('nombre válido y cabecera YAML sencilla', () => {
    for (const h of hs) {
      expect(h.nombre).toMatch(/^[a-z0-9-]{1,64}$/);
      expect(h.skill.startsWith(`---\nname: ${h.nombre}\ndescription: "`)).toBe(true);
      const desc = h.skill.split('\n')[2]!;
      expect(desc).toMatch(/^[\x20-\x7E]+$/);
    }
  });
  it('asépticas: sin huecos del docente ni datos del grupo', () => {
    for (const h of hs) {
      expect(h.skill).not.toContain('{{');
      expect(h.skill).not.toContain('[Pega aquí');
      expect(h.skill).toContain('Nunca pidas ni escribas nombres');
    }
  });
  it('refuerzo de una ficha: sus recetas y, en Multimodal, las imágenes', () => {
    expect(habilidadesPara(pack, ['P-MUL-PICTOS'], 4).map(h => h.nombre)).toEqual(['ledui-pasos-con-pictogramas', 'ledui-imagenes-de-apoyo']);
  });
  it('zip con SKILL.md en la raíz', () => {
    expect(crc32(new TextEncoder().encode('123456789'))).toBe(0xCBF43926);
    const z = zipHabilidad(hs[0]!);
    expect(new DataView(z.buffer).getUint32(0, true)).toBe(0x04034b50);
    expect(new TextDecoder().decode(z.slice(30, 38))).toBe('SKILL.md');
  });
});

import { asistenteGrupo, nombreAsistente } from '../src/lib/habilidades';

describe('asistente del grupo para Copilot', () => {
  const pack2 = { ...pack, dimensions: [{ num: 1, name: 'Lingüística' }, { num: 4, name: 'Multimodal y visual' }] } as unknown as FullPack;
  const a = asistenteGrupo(pack2, {
    grupo: '5.º A · Prueba', etapa: 'Educación Primaria (de 6 a 12 años)', docente: 'Docente de Prueba', centro: 'CEIP Prueba',
    total: 22, observados: 22, revisar: 2, fecha: '18/12/2026',
    necesidades: [{ dim: 1, n: 7, ratio: 7 / 22, prioridad: 'Prioridad media', n3: 3 }, { dim: 4, n: 0, ratio: 0, prioridad: '', n3: 0 }],
    medidas: [{ dim: 1, aula: 'Enunciados claros.' }],
  });
  it('un solo paquete con SKILL.md y sus referencias', () => {
    expect(a.nombre).toBe('prisma-ledui-5-a-prueba');
    expect(Object.keys(a.archivos)).toEqual(['SKILL.md', 'references/adaptar.md', 'references/materiales.md']);
    expect(a.archivos['SKILL.md']!.startsWith('---\nname: prisma-ledui-5-a-prueba\ndescription: "')).toBe(true);
    expect(a.archivos['SKILL.md']!.split('\n')[2]).toMatch(/^[\x20-\x7E]+$/);
  });
  it('lleva el plan sin identificar a nadie', () => {
    const t = a.archivos['SKILL.md']!;
    expect(t).toContain('| Lingüística | 7 de 22 (32 %) | 3 | Prioridad media |');
    expect(t).toContain('Enunciados claros.');
    expect(t).toContain('Docente de Prueba');
    expect(t).toContain('consulte en **Prisma LEdui**');
    expect(t).not.toMatch(/n\.?º\s*\d/);
  });
  it('las recetas llevan la etapa del grupo', () => {
    expect(a.archivos['references/materiales.md']).toContain('Educación Primaria (de 6 a 12 años).');
    expect(a.archivos['references/adaptar.md']).toContain('Lenguaje claro');
    expect(Object.values(a.archivos).join('')).not.toContain('{{');
  });
  it('nombre válido aunque el grupo tenga símbolos', () => {
    expect(nombreAsistente('1º Bach - C')).toMatch(/^[a-z0-9]+(-[a-z0-9]+)*$/);
  });
});
