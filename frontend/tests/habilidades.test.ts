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
