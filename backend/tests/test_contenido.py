"""Hoja de cálculo de contenido → migración (tools/contenido.py)."""
import asyncio
import json
import os
import pathlib
import re

import asyncpg
import pytest
from openpyxl import load_workbook

from tools.contenido import ErrorHoja, escribir, leer, migracion

HOJA = pathlib.Path(__file__).parents[2] / 'contenido' / 'linguistica.xlsx'


def test_hoja_linguistica_valida():
    c = leer(str(HOJA))
    assert [p['key'] for p in c.preguntas] == ['LIN-01', 'LIN-02', 'LIN-03', 'LIN-04']
    assert {p['dim'] for p in c.preguntas} == {1}
    assert len(c.observacion) == 5
    assert set(c.fichas) == {(1, 2), (1, 3)}
    # Las indicaciones nunca llevan datos del alumno: solo marcadores para pegar
    assert all('[Pega aquí' in p['text'] for p in c.indicaciones.values())


def test_errores_legibles(tmp_path):
    ruta = tmp_path / 'mala.xlsx'
    wb = load_workbook(HOJA)
    wb['Test · opciones']['F2'] = 3          # puntuación fuera de rango
    wb['Fichas · con IA']['D2'] = 'NO-EXISTE'
    wb.save(ruta)
    with pytest.raises(ErrorHoja) as e:
        leer(str(ruta))
    assert 'entre 0 y 1' in str(e.value) and 'NO-EXISTE' in str(e.value)


def _ejecutar(sql: str, version: str):
    async def run():
        c = await asyncpg.connect(os.environ['DATABASE_URL'])
        try:
            tr = c.transaction()
            await tr.start()
            await c.execute(sql)
            raw = await c.fetchval('SELECT content_pack(id) FROM release WHERE version = $1', version)
            await tr.rollback()
            return json.loads(raw)
        finally:
            await c.close()
    return asyncio.run(run())


def test_ida_y_vuelta(tmp_path):
    """Hoja → migración → base de datos → hoja → mismo contenido."""
    base = asyncio.run(_ultima('es-pruebas'))
    pack = _ejecutar(migracion(leer(str(HOJA)), base, '9.5', 'linguistica.xlsx'), '9.5')
    lin = [i for i in pack['test_items'] if i['dimension_num'] == 1]
    assert [i['key'] for i in lin] == ['LIN-01', 'LIN-02', 'LIN-03', 'LIN-04']
    assert lin[3]['stages'] == ['secundaria', 'bachillerato', 'fp', 'otros']
    assert any(o['sort'] == 9 and o['score'] is None for o in lin[0]['options'])   # «No lo sé»
    # Las demás dimensiones siguen como en la base
    assert {i['dimension_num'] for i in pack['test_items']} == {1, 2, 3, 4, 5, 6}
    ruta = tmp_path / 'vuelta.xlsx'
    escribir(pack, str(ruta), dims=[1])
    a, b = leer(str(HOJA)), leer(str(ruta))
    assert a.preguntas == b.preguntas and a.observacion == b.observacion
    assert a.fichas == b.fichas and a.indicaciones == b.indicaciones and a.medidas == b.medidas


async def _ultima(locale):
    c = await asyncpg.connect(os.environ['DATABASE_URL'])
    try:
        return await c.fetchval("SELECT version FROM release WHERE status='published' AND locale=$1", locale)
    finally:
        await c.close()


DIMENSIONES = ['estructura', 'regulacion', 'multimodal', 'social', 'implicacion']


def test_hojas_de_fichas_de_cada_dimension():
    """Las cinco hojas de fichas se leen juntas y cubren los niveles 2 y 3 de las dimensiones 2 a 6."""
    from tools.contenido import leer_varias
    c = leer_varias([str(HOJA.parent / f'{d}.xlsx') for d in DIMENSIONES])
    assert set(c.fichas) == {(d, n) for d in range(2, 7) for n in (2, 3)}
    assert sorted(m['dim'] for m in c.medidas) == [2, 3, 4, 5, 6]
    # Test del alumno: 3 ítems para Primaria y 4 para Secundaria/FP por dimensión; observación: 5 por dimensión
    for d in range(2, 7):
        assert sum('primaria' in p['stages'] for p in c.preguntas if p['dim'] == d) == 3
        assert sum('secundaria' in p['stages'] for p in c.preguntas if p['dim'] == d) == 4
        assert sum(1 for o in c.observacion if o['dim'] == d and 'infantil' in o['stages']) == 5
    # Sin lenguaje clínico en ningún texto de la hoja
    import re
    textos = [p['prompt'] for p in c.preguntas] + [o['text'] for p in c.preguntas for o in p['options']] + [o['text'] for o in c.observacion]
    assert not [t for t in textos if re.search(r'autis|\bTEA\b|diagn|trastorno|síntoma|riesgo|patolog|clínic|déficit', t, re.I)]
    assert all('[Pega aquí' in p['text'] or '[Por ejemplo' in p['text'] or '[Describe' in p['text']
               for p in c.indicaciones.values())
    # Cada orientación lleva su base normativa en la hoja
    wb = load_workbook(HOJA.parent / 'estructura.xlsx')
    ws = wb['Fichas · en el aula']
    col = [c.value for c in ws[1]].index('base normativa')
    assert all(r[col] for r in ws.iter_rows(min_row=2, values_only=True))


def test_claves_repetidas_entre_hojas(tmp_path):
    from tools.contenido import leer_varias
    with pytest.raises(ErrorHoja) as e:
        leer_varias([str(HOJA.parent / 'estructura.xlsx'), str(HOJA.parent / 'estructura.xlsx')])
    assert 'ya está en otra hoja' in str(e.value)


def test_orientaciones_revision_diciembre():
    """Indicaciones IA genéricas, de mejora o de ampliación, con dónde se aplican, un material clave
    por dimensión y la edad del alumnado; y 3 pautas en el aula por dimensión y nivel."""
    from tools.contenido import leer_varias
    c = leer_varias([str(HOJA.parent / f'{d}.xlsx') for d in ['linguistica', *DIMENSIONES]])
    ind = c.indicaciones.values()
    assert all(p['kind'] in ('mejora', 'ampliacion') and p['uses'] for p in ind)
    assert all('{{alumnado}}' in p['text'] for p in ind)
    assert not [p['key'] for p in ind if re.search(r'\benunciado', p['text'], re.I)]
    destacadas = {}
    for p in ind:
        if p['featured']:
            assert p['kind'] == 'ampliacion'
            destacadas.setdefault(p['key'].split('-')[1], []).append(p['key'])
    assert sorted(destacadas) == ['EST', 'IMP', 'LIN', 'MUL', 'REG', 'SOC']
    assert all(len(v) == 1 for v in destacadas.values())
    assert all(len(f['classroom']) == 3 for f in c.fichas.values())
    # En cada ficha, primero las mejoras y después las ampliaciones
    for f in c.fichas.values():
        tipos = [c.indicaciones[k]['kind'] for k in f['prompts']]
        assert tipos == sorted(tipos, key=['mejora', 'ampliacion'].index)


def test_columnas_de_indicacion_invalidas(tmp_path):
    ruta = tmp_path / 'mala.xlsx'
    wb = load_workbook(HOJA)
    wb['Indicaciones IA']['C2'] = 'otra cosa'
    wb['Indicaciones IA']['D3'] = 'pizarras'
    wb.save(ruta)
    with pytest.raises(ErrorHoja) as e:
        leer(str(ruta))
    assert 'mejora' in str(e.value) and 'pizarras' in str(e.value)
