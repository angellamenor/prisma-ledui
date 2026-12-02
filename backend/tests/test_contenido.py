"""Hoja de cálculo de contenido → migración (tools/contenido.py)."""
import asyncio
import json
import os
import pathlib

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
