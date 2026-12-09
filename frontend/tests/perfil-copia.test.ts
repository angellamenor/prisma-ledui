import 'fake-indexeddb/auto';
import { beforeEach, describe, expect, it } from 'vitest';
import { clear, get, set } from 'idb-keyval';
import { db, exportarPerfil, importarPerfil, leerCopia, type Group } from '../src/lib/db';
import { comillasRectas } from '../src/lib/content';

const grupo = (id: string, name: string): Group =>
  ({ id, name, stage: 'primaria', createdAt: '2026-12-01T00:00:00Z', students: [{ num: 1, nombre: 'Ejemplo, Ana', modality: 'full' }] });

describe('Copia del perfil del docente', () => {
  beforeEach(async () => { await clear(); });

  it('exporta los datos del docente y de sus grupos, pero no la sesión ni el contenido', async () => {
    await db.setTeacher({ nombre: 'Docente de prueba', centro: 'Centro inventado', localidad: 'Villa', provincia: 'Toledo' });
    await db.setCenterCode('45000000');
    await db.saveGroup(grupo('g1', '1º A'));
    await db.saveObservation('g1', 1, { answers: { 'O-1': 2 }, updatedAt: '2026-12-02' });
    await db.saveHistory('g1', [{ openedAt: '2026-12-02T09:00:00Z', nums: [1], expected: 1 }]);
    await set('pack:0.7', { version: '0.7' });
    await set('usage', [1]);
    await set('mode', 'docente');

    const c = await exportarPerfil();
    expect(Object.keys(c.datos).sort()).toEqual(['centerCode', 'groups', 'hist:g1', 'obs:g1:1', 'teacher']);
    expect(leerCopia(JSON.parse(JSON.stringify(c)))?.grupos).toBe(1);
  });

  it('rechaza archivos que no son una copia', () => {
    expect(leerCopia({ hola: 1 })).toBeNull();
    expect(leerCopia({ app: 'prisma-ledui', formato: 1, exportadoEl: '', datos: { session: {} } })).toBeNull();
  });

  it('al importar suma los grupos y sustituye por completo los que ya estaban', async () => {
    await db.saveGroup(grupo('g1', 'Viejo'));
    await db.saveObservation('g1', 1, { answers: { 'O-1': 3 }, updatedAt: '2026-11-01' });
    await db.saveAdjustments('g1', 1, { adjusted: { 1: 3 }, reviewed: [] });
    await db.saveGroup(grupo('g0', 'Solo en este equipo'));

    await importarPerfil({ app: 'prisma-ledui', formato: 1, exportadoEl: '2026-12-09', datos: {
      teacher: { nombre: 'Otra', centro: 'C', localidad: 'L', provincia: 'Cuenca' },
      groups: [grupo('g1', 'Nuevo'), grupo('g2', 'Otro')],
      'obs:g1:1': { answers: { 'O-1': 1 }, updatedAt: '2026-12-02' },
    } });

    expect((await db.groups()).map(g => g.name).sort()).toEqual(['Nuevo', 'Otro', 'Solo en este equipo']);
    expect((await db.observation('g1', 1))?.answers).toEqual({ 'O-1': 1 });
    expect(await get('adj:g1:1')).toBeUndefined(); // lo antiguo del grupo sustituido no se mezcla
    expect((await db.teacher())?.nombre).toBe('Otra');
  });
});

describe('Comillas', () => {
  it('el contenido se muestra con comillas rectas', () => {
    expect(comillasRectas({ a: ['entiende «échale un ojo»', 1, null], b: { c: '“hola”' } }))
      .toEqual({ a: ['entiende "échale un ojo"', 1, null], b: { c: '"hola"' } });
  });
});
