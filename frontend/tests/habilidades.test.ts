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

import { planCopilot, archivoPlan } from '../src/lib/habilidades';

describe('plan para el agente de Copilot', () => {
  const pack2 = { ...pack, dimensions: [{ num: 1, name: 'Lingüística' }, { num: 4, name: 'Multimodal y visual' }] } as unknown as FullPack;
  const t = planCopilot(pack2, {
    grupo: '5.º A · Prueba', etapa: 'Educación Primaria (de 6 a 12 años)', docente: 'Docente de Prueba', centro: 'CEIP Prueba',
    total: 22, observados: 22, revisar: 2, fecha: '18/12/2026',
    niveles: [{ dim: 1, n: [15, 4, 3, 0] }, { dim: 4, n: [22, 0, 0, 0] }],
    medidas: [{ dim: 1, nivel: 3, aula: 'Enunciados claros.' }],
    perfiles: [{ 1: 1, 4: 1 }, { 1: 3, 4: 2 }, { 1: 2, 4: 1 }, { 1: 3, 4: 2 }, { 1: 1, 4: 1 }],
  });
  it('lleva el plan por nivel y dimensión, sin identificar a nadie', () => {
    expect(t).toContain('| Lingüística | 15 | 4 | 3 | 0 | Refuerzo sistemático |');
    expect(t).toContain('| Multimodal y visual | 22 | 0 | 0 | 0 | LEdui base |');
    expect(t).toContain('- Lingüística (Refuerzo sistemático): Enunciados claros.');
    expect(t).toContain('Docente: Docente de Prueba');
    expect(t).toContain('Casos para revisar con orientación: 2');
    expect(t).not.toMatch(/n\.?º\s*\d/);
  });
  it('agrupa los perfiles de más a menos necesidad, sin identificar', () => {
    const i = t.indexOf('PERFILES DEL ALUMNADO');
    expect(i).toBeGreaterThan(0);
    const bloque = t.slice(i).split('\n').filter(l => l.startsWith('- ')).slice(0, 3);
    expect(bloque).toEqual([
      '- 2 estudiantes: apoyo sistemático en Lingüística; apoyo puntual en Multimodal y visual.',
      '- 1 estudiante: apoyo puntual en Lingüística.',
      '- 2 estudiantes: sin necesidad de refuerzo (les basta el LEdui base).',
    ]);
  });
  it('nombre de archivo sencillo', () => {
    expect(archivoPlan('5.º A · Prueba')).toBe('Plan-Prisma-LEdui-5-a-prueba.txt');
  });
});
