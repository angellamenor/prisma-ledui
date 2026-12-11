"""Contenido de Prisma LEdui en una hoja de cálculo (Excel / LibreOffice / Google Sheets).

Orientación y el equipo editan los textos en la hoja; esta herramienta la convierte en una
migración SQL que crea una versión nueva del contenido y la publica. El código no se toca.

  Exportar una versión publicada a una hoja (necesita DATABASE_URL):
    python tools/contenido.py exportar 0.3 contenido.xlsx [--dimensiones 1,2]

  Crear la migración de una versión nueva a partir de una o varias hojas:
    python tools/contenido.py migracion contenido.xlsx [otra.xlsx …] --base 0.3 --version 0.4 \\
        > migrations/0008_contenido_0_4.sql

Qué hace la migración:
  1. Copia la versión base en un borrador (clone_release).
  2. Por cada tabla de la hoja, sustituye en el borrador las DIMENSIONES QUE APARECEN en esa tabla.
     Lo que no está en la hoja se queda como en la versión base.
  3. Las indicaciones «Con IA» se añaden o se actualizan por su clave.
  4. Si se pasa --sql-extra archivo.sql, añade esas sentencias (para lo que no cabe en la hoja, como
     el nombre de una dimensión o una regla de convivencia). Pueden usar rid, la versión nueva.
  5. Publica la versión (la anterior del mismo idioma queda retirada).
"""
from __future__ import annotations

import argparse
import json
import os
import sys
from dataclasses import dataclass, field

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.worksheet.datavalidation import DataValidation

# ------------------------------------------------------------------ vocabulario
TIPOS = {'elegir_version': 'choose_version', 'microtarea': 'micro_task',
         'situacion': 'situation', 'preferencia': 'preference'}
TIPOS_INV = {v: k for k, v in TIPOS.items()}
ETAPAS = ['infantil', 'primaria', 'secundaria', 'bachillerato', 'fp', 'otros']
DIMENSIONES = {1: 'Lingüística', 2: 'Estructura y autonomía', 3: 'Regulación emocional y sensorial',
               4: 'Multimodal y visual', 5: 'Social y comunicativa', 6: 'Pensamiento crítico'}
NO_LO_SE = 9  # orden reservado para «No lo sé» (no puntúa)
# Indicaciones «Con IA»: si mejoran el material del docente o crean uno nuevo que lo amplía,
# y en qué materiales se aplican sobre todo. El texto puede llevar {{alumnado}}: la app lo cambia
# por la etapa y la edad del grupo al copiar la indicación.
TIPOS_IND = {'mejora': 'mejora', 'ampliación': 'ampliacion', 'ampliacion': 'ampliacion'}
USOS = {'explicaciones': 'explicaciones', 'textos': 'textos', 'tareas y exámenes': 'tareas',
        'tareas': 'tareas', 'exámenes': 'tareas', 'examenes': 'tareas'}
USOS_INV = {'explicaciones': 'explicaciones', 'textos': 'textos', 'tareas': 'tareas y exámenes'}

# Hojas y columnas. El orden de las columnas es el de la hoja; la cabecera es lo que se lee.
HOJAS = {
    'Test · preguntas': ['clave', 'dimensión', 'tipo', 'etapas', 'etiqueta', 'enunciado',
                         'texto para la voz', 'orden', '«No lo sé»'],
    'Test · opciones': ['clave pregunta', 'orden', 'etiqueta', 'texto', 'pasos (uno por línea)', 'puntuación'],
    'Observación': ['clave', 'dimensión', 'etapas', 'conducta observable', 'invertido', 'orden'],
    'Fichas · en el aula': ['dimensión', 'nivel', 'reglas LEdui', 'orden', 'orientación', 'base normativa'],
    'Fichas · con IA': ['dimensión', 'nivel', 'orden', 'clave indicación'],
    'Indicaciones IA': ['clave', 'título', 'tipo de indicación', 'dónde se aplica', 'destacada', 'reglas LEdui', 'texto'],
    'Medidas de aula': ['clave', 'dimensión', 'en el aula', 'clave indicación'],
}
# Columnas que se pueden omitir al leer (informativas: aún no se guardan en la base de datos)
OPCIONALES = {'base normativa', 'tipo de indicación', 'dónde se aplica', 'destacada'}
ANCHOS = {'base normativa': 60, 'enunciado': 60, 'texto': 60, 'conducta observable': 70, 'orientación': 90, 'título': 34,
          'en el aula': 80, 'pasos (uno por línea)': 40, 'etiqueta': 30, 'texto para la voz': 40,
          'etapas': 34, 'clave pregunta': 16, 'clave indicación': 20, 'clave': 16,
          'tipo de indicación': 14, 'dónde se aplica': 30, 'destacada': 11}


class ErrorHoja(Exception):
    pass


# ------------------------------------------------------------------ lectura
def _txt(v) -> str:
    return '' if v is None else str(v).strip()


def _int(v, donde: str) -> int:
    try:
        return int(float(v))
    except (TypeError, ValueError):
        raise ErrorHoja(f'{donde}: «{v}» no es un número entero')


def _lista_int(v, donde: str) -> list[int]:
    s = _txt(v).replace(';', ',')
    return [_int(x, donde) for x in s.split(',') if x.strip()]


def _si(v) -> bool:
    return _txt(v).lower() in ('sí', 'si', 's', 'x', '1', 'true', 'verdadero')


def _filas(wb, hoja: str) -> list[tuple[int, dict]]:
    """Filas con datos de una hoja, como diccionarios por cabecera. Una hoja ausente = vacía."""
    if hoja not in wb.sheetnames:
        return []
    ws = wb[hoja]
    cab = [_txt(c.value) for c in ws[1]]
    faltan = [c for c in HOJAS[hoja] if c not in cab and c not in OPCIONALES]
    if faltan:
        raise ErrorHoja(f'Hoja «{hoja}»: faltan las columnas {", ".join(faltan)}')
    out = []
    for n, row in enumerate(ws.iter_rows(min_row=2, values_only=True), start=2):
        d = {cab[i]: row[i] for i in range(min(len(cab), len(row))) if cab[i]}
        if any(_txt(v) for v in d.values()):
            out.append((n, d))
    return out


@dataclass
class Contenido:
    preguntas: list[dict] = field(default_factory=list)
    observacion: list[dict] = field(default_factory=list)
    fichas: dict[tuple[int, int], dict] = field(default_factory=dict)
    indicaciones: dict[str, dict] = field(default_factory=dict)
    medidas: list[dict] = field(default_factory=list)


def leer_varias(rutas: list[str]) -> Contenido:
    """Une varias hojas (p. ej., una por dimensión). Las claves no pueden repetirse entre hojas."""
    total = Contenido()
    errores = []
    for r in rutas:
        try:
            c = leer(r)
        except ErrorHoja as e:
            errores.append(f'{os.path.basename(r)}: {e}')
            continue
        claves = {p['key'] for p in total.preguntas} | {o['key'] for o in total.observacion} | {m['key'] for m in total.medidas}
        for x in c.preguntas + c.observacion + c.medidas:
            if x['key'] in claves:
                errores.append(f'{os.path.basename(r)}: la clave {x["key"]} ya está en otra hoja')
        for k, f in c.fichas.items():
            if k in total.fichas:
                errores.append(f'{os.path.basename(r)}: la ficha de la dimensión {k[0]}, nivel {k[1]} ya está en otra hoja')
            total.fichas[k] = f
        for k, p in c.indicaciones.items():
            if k in total.indicaciones and total.indicaciones[k] != p:
                errores.append(f'{os.path.basename(r)}: la indicación {k} es distinta en otra hoja')
            total.indicaciones[k] = p
        total.preguntas += c.preguntas
        total.observacion += c.observacion
        total.medidas += c.medidas
    if errores:
        raise ErrorHoja('\n'.join(errores))
    return total


def leer(ruta: str) -> Contenido:
    wb = load_workbook(ruta, data_only=True)
    c = Contenido()
    errores: list[str] = []

    def dim(v, donde):
        d = _int(v, donde)
        if d not in DIMENSIONES:
            raise ErrorHoja(f'{donde}: la dimensión debe ser de 1 a 6')
        return d

    def etapas(v, donde):
        es = [e.strip().lower() for e in _txt(v).replace(';', ',').split(',') if e.strip()]
        malas = [e for e in es if e not in ETAPAS]
        if malas or not es:
            raise ErrorHoja(f'{donde}: etapas no válidas ({", ".join(malas) or "vacío"}). Usa: {", ".join(ETAPAS)}')
        return es

    # Indicaciones IA
    for n, r in _filas(wb, 'Indicaciones IA'):
        donde = f'Indicaciones IA, fila {n}'
        try:
            k = _txt(r['clave'])
            if not k or not _txt(r['texto']) or not _txt(r['título']):
                raise ErrorHoja(f'{donde}: clave, título y texto son obligatorios')
            if k in c.indicaciones:
                raise ErrorHoja(f'{donde}: la clave {k} está repetida')
            tipo = TIPOS_IND.get(_txt(r.get('tipo de indicación')).lower() or 'mejora')
            if not tipo:
                raise ErrorHoja(f'{donde}: el tipo de indicación es «mejora» o «ampliación»')
            usos = []
            for u in _txt(r.get('dónde se aplica')).replace(';', ',').split(','):
                u = u.strip().lower()
                if not u:
                    continue
                if u not in USOS:
                    raise ErrorHoja(f'{donde}: «{u}» no vale en «dónde se aplica». Usa: explicaciones, textos, tareas y exámenes')
                if USOS[u] not in usos:
                    usos.append(USOS[u])
            c.indicaciones[k] = {'key': k, 'title': _txt(r['título']), 'text': _txt(r['texto']),
                                 'rules': _lista_int(r['reglas LEdui'], donde), 'kind': tipo,
                                 'uses': sorted(usos, key=list(USOS_INV).index), 'featured': _si(r.get('destacada'))}
        except ErrorHoja as e:
            errores.append(str(e))

    # Preguntas y opciones
    claves = {}
    for n, r in _filas(wb, 'Test · preguntas'):
        donde = f'Test · preguntas, fila {n}'
        try:
            k = _txt(r['clave'])
            tipo = TIPOS.get(_txt(r['tipo']).lower())
            if not k:
                raise ErrorHoja(f'{donde}: falta la clave')
            if k in claves:
                raise ErrorHoja(f'{donde}: la clave {k} está repetida')
            if not tipo:
                raise ErrorHoja(f'{donde}: tipo «{r["tipo"]}» no válido. Usa: {", ".join(TIPOS)}')
            if not _txt(r['enunciado']):
                raise ErrorHoja(f'{donde}: falta el enunciado')
            p = {'key': k, 'dim': dim(r['dimensión'], donde), 'type': tipo, 'stages': etapas(r['etapas'], donde),
                 'label': _txt(r['etiqueta']), 'prompt': _txt(r['enunciado']),
                 'audio': _txt(r['texto para la voz']) or None, 'sort': _int(r['orden'], donde),
                 'dont_know': _txt(r['«No lo sé»']) == '' or _si(r['«No lo sé»']), 'options': []}
            if not p['label']:
                raise ErrorHoja(f'{donde}: falta la etiqueta')
            claves[k] = p
            c.preguntas.append(p)
        except ErrorHoja as e:
            errores.append(str(e))
    for n, r in _filas(wb, 'Test · opciones'):
        donde = f'Test · opciones, fila {n}'
        try:
            k = _txt(r['clave pregunta'])
            if k not in claves:
                raise ErrorHoja(f'{donde}: no hay ninguna pregunta con la clave «{k}»')
            orden = _int(r['orden'], donde)
            if orden == NO_LO_SE:
                raise ErrorHoja(f'{donde}: el orden 9 está reservado para «No lo sé»')
            punt = r['puntuación']
            try:
                punt = float(str(punt).replace(',', '.'))
            except (TypeError, ValueError):
                raise ErrorHoja(f'{donde}: la puntuación debe ser un número de 0 a 1')
            if not 0 <= punt <= 1:
                raise ErrorHoja(f'{donde}: la puntuación debe estar entre 0 y 1')
            pasos = [s.strip() for s in _txt(r['pasos (uno por línea)']).splitlines() if s.strip()]
            texto = _txt(r['texto'])
            if not texto:
                raise ErrorHoja(f'{donde}: falta el texto de la opción')
            claves[k]['options'].append({'sort': orden, 'label': _txt(r['etiqueta']) or None, 'text': texto,
                                         'steps': [{'text': s} for s in pasos] or None, 'score': round(punt, 2)})
        except ErrorHoja as e:
            errores.append(str(e))
    for p in c.preguntas:
        if len(p['options']) < 2:
            errores.append(f'Pregunta {p["key"]}: necesita al menos 2 opciones')
        if len({o['sort'] for o in p['options']}) != len(p['options']):
            errores.append(f'Pregunta {p["key"]}: hay opciones con el mismo orden')
        p['options'].sort(key=lambda o: o['sort'])

    # Observación
    vistas = set()
    for n, r in _filas(wb, 'Observación'):
        donde = f'Observación, fila {n}'
        try:
            k = _txt(r['clave'])
            if not k or not _txt(r['conducta observable']):
                raise ErrorHoja(f'{donde}: clave y conducta son obligatorias')
            if k in vistas:
                raise ErrorHoja(f'{donde}: la clave {k} está repetida')
            vistas.add(k)
            c.observacion.append({'key': k, 'dim': dim(r['dimensión'], donde), 'stages': etapas(r['etapas'], donde),
                                  'text': _txt(r['conducta observable']), 'reversed': _si(r['invertido']),
                                  'sort': _int(r['orden'], donde)})
        except ErrorHoja as e:
            errores.append(str(e))

    # Fichas
    def ficha(d, nivel, donde):
        if nivel not in (1, 2, 3):
            raise ErrorHoja(f'{donde}: el nivel debe ser 1, 2 o 3 (el 4 no tiene ficha)')
        return c.fichas.setdefault((d, nivel), {'dim': d, 'level': nivel, 'rules': [], 'classroom': [], 'prompts': []})
    for n, r in _filas(wb, 'Fichas · en el aula'):
        donde = f'Fichas · en el aula, fila {n}'
        try:
            f = ficha(dim(r['dimensión'], donde), _int(r['nivel'], donde), donde)
            reglas = _lista_int(r['reglas LEdui'], donde)
            if reglas and f['rules'] and reglas != f['rules']:
                raise ErrorHoja(f'{donde}: las reglas no coinciden con las de las otras filas de esta ficha')
            f['rules'] = f['rules'] or reglas
            if not _txt(r['orientación']):
                raise ErrorHoja(f'{donde}: falta la orientación')
            f['classroom'].append((_int(r['orden'], donde), _txt(r['orientación'])))
        except ErrorHoja as e:
            errores.append(str(e))
    for n, r in _filas(wb, 'Fichas · con IA'):
        donde = f'Fichas · con IA, fila {n}'
        try:
            f = ficha(dim(r['dimensión'], donde), _int(r['nivel'], donde), donde)
            k = _txt(r['clave indicación'])
            if k not in c.indicaciones:
                raise ErrorHoja(f'{donde}: la indicación «{k}» no está en la hoja «Indicaciones IA»')
            f['prompts'].append((_int(r['orden'], donde), k))
        except ErrorHoja as e:
            errores.append(str(e))
    for f in c.fichas.values():
        if not f['rules']:
            errores.append(f'Ficha de la dimensión {f["dim"]}, nivel {f["level"]}: faltan las reglas LEdui')
        if not f['classroom']:
            errores.append(f'Ficha de la dimensión {f["dim"]}, nivel {f["level"]}: no tiene orientaciones «En el aula»')
        f['classroom'] = [t for _, t in sorted(f['classroom'])]
        f['prompts'] = [k for _, k in sorted(f['prompts'])]

    # Medidas de aula
    for n, r in _filas(wb, 'Medidas de aula'):
        donde = f'Medidas de aula, fila {n}'
        try:
            k = _txt(r['clave'])
            ind = _txt(r['clave indicación']) or None
            if ind and ind not in c.indicaciones:
                raise ErrorHoja(f'{donde}: la indicación «{ind}» no está en la hoja «Indicaciones IA»')
            if not k or not _txt(r['en el aula']):
                raise ErrorHoja(f'{donde}: clave y texto son obligatorios')
            c.medidas.append({'key': k, 'dim': dim(r['dimensión'], donde), 'classroom': _txt(r['en el aula']), 'prompt': ind})
        except ErrorHoja as e:
            errores.append(str(e))
    dims_medidas = [m['dim'] for m in c.medidas]
    if len(dims_medidas) != len(set(dims_medidas)):
        errores.append('Medidas de aula: solo puede haber una medida por dimensión')

    if errores:
        raise ErrorHoja('La hoja tiene errores:\n  - ' + '\n  - '.join(errores))
    return c


# ------------------------------------------------------------------ migración
def _q(s) -> str:
    if s is None:
        return 'NULL'
    return "'" + str(s).replace("'", "''") + "'"


def _arr(xs) -> str:
    return "'{" + ','.join(str(x) for x in xs) + "}'"


def migracion(c: Contenido, base: str, version: str, origen: str, notas: str = '', publicar: bool = True,
              extra: str = '') -> str:
    """extra: sentencias SQL que se añaden antes de publicar (pueden usar la variable rid de la versión nueva)."""
    dims = lambda xs: sorted({x['dim'] for x in xs})
    d_test, d_obs, d_med = dims(c.preguntas), dims(c.observacion), dims(c.medidas)
    d_fichas = sorted({d for d, _ in c.fichas})
    L = [f'-- Versión {version} del contenido, creada a partir de {base} con la hoja «{origen}».',
         '-- Generada por tools/contenido.py: no la edites a mano; cambia la hoja y vuelve a generarla.',
         f'-- Dimensiones sustituidas · test {d_test or "—"} · observación {d_obs or "—"} · '
         f'fichas {d_fichas or "—"} · medidas {d_med or "—"}',
         'DO $mig$',
         'DECLARE rid int; iid int; sid int;',
         'BEGIN',
         f'  rid := clone_release((SELECT id FROM release WHERE version = {_q(base)}), {_q(version)});',
         f'  UPDATE release SET notes = {_q(notas or f"Contenido de la hoja {origen}")} WHERE id = rid;']
    if d_med:
        L.append(f'  DELETE FROM class_measure WHERE release_id = rid AND dimension_num = ANY({_arr(d_med)});')
    if d_fichas:
        L.append(f'  DELETE FROM action_sheet WHERE release_id = rid AND dimension_num = ANY({_arr(d_fichas)});')
    if d_obs:
        L.append(f'  DELETE FROM observation_item WHERE release_id = rid AND dimension_num = ANY({_arr(d_obs)});')
    if d_test:
        L.append(f'  DELETE FROM test_item WHERE release_id = rid AND dimension_num = ANY({_arr(d_test)});')

    L.append('  -- Indicaciones «Con IA» (se añaden o se actualizan por su clave)')
    for p in c.indicaciones.values():
        L.append(f'  INSERT INTO ai_prompt (release_id, key, title, text, rule_nums, kind, uses, featured) VALUES (rid, {_q(p["key"])}, '
                 f'{_q(p["title"])}, {_q(p["text"])}, {_arr(p["rules"])}, {_q(p.get("kind", "mejora"))}, '
                 f'{_arr(p.get("uses", []))}, {str(p.get("featured", False)).lower()})\n'
                 '    ON CONFLICT (release_id, key) DO UPDATE SET title = EXCLUDED.title, text = EXCLUDED.text, rule_nums = EXCLUDED.rule_nums,\n'
                 '      kind = EXCLUDED.kind, uses = EXCLUDED.uses, featured = EXCLUDED.featured;')

    L.append('  -- Test del alumnado')
    for p in c.preguntas:
        L.append(f'  INSERT INTO test_item (release_id, key, dimension_num, item_type, stages, category_label, prompt, audio_text, sort) '
                 f'VALUES (rid, {_q(p["key"])}, {p["dim"]}, {_q(p["type"])}, {_arr(p["stages"])}, {_q(p["label"])}, '
                 f'{_q(p["prompt"])}, {_q(p["audio"])}, {p["sort"]}) RETURNING id INTO iid;')
        for o in p['options']:
            steps = _q(json.dumps(o['steps'], ensure_ascii=False)) + '::jsonb' if o['steps'] else 'NULL'
            L.append(f'  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES '
                     f'(iid, {_q(o["label"])}, {_q(o["text"])}, {steps}, {o["score"]}, {o["sort"]});')
        if p['dont_know']:
            L.append(f"  INSERT INTO test_option (item_id, label, text, steps, score, sort) VALUES (iid, NULL, 'No lo sé', NULL, NULL, {NO_LO_SE});")

    L.append('  -- Cuestionario del tutor')
    for o in c.observacion:
        L.append(f'  INSERT INTO observation_item (release_id, key, dimension_num, stages, text, reversed, sort) VALUES '
                 f'(rid, {_q(o["key"])}, {o["dim"]}, {_arr(o["stages"])}, {_q(o["text"])}, {str(o["reversed"]).lower()}, {o["sort"]});')

    L.append('  -- Fichas de actuación')
    for (d, nivel), f in sorted(c.fichas.items()):
        L.append(f'  INSERT INTO action_sheet (release_id, dimension_num, level, rule_nums) VALUES (rid, {d}, {nivel}, {_arr(f["rules"])}) RETURNING id INTO sid;')
        for i, t in enumerate(f['classroom'], 1):
            L.append(f'  INSERT INTO sheet_guideline (sheet_id, text, sort) VALUES (sid, {_q(t)}, {i});')
        for i, k in enumerate(f['prompts'], 1):
            L.append(f'  INSERT INTO sheet_prompt (sheet_id, prompt_id, sort) SELECT sid, id, {i} FROM ai_prompt WHERE release_id = rid AND key = {_q(k)};')

    L.append('  -- Medidas para toda la clase')
    for m in c.medidas:
        pid = f'(SELECT id FROM ai_prompt WHERE release_id = rid AND key = {_q(m["prompt"])})' if m['prompt'] else 'NULL'
        L.append(f'  INSERT INTO class_measure (release_id, key, dimension_num, classroom_text, prompt_id) VALUES '
                 f'(rid, {_q(m["key"])}, {m["dim"]}, {_q(m["classroom"])}, {pid});')

    L += ['  -- Las indicaciones que ya no usa ninguna ficha ni medida se quitan',
          '  DELETE FROM ai_prompt p WHERE p.release_id = rid',
          '    AND NOT EXISTS (SELECT 1 FROM sheet_prompt sp WHERE sp.prompt_id = p.id)',
          '    AND NOT EXISTS (SELECT 1 FROM class_measure m WHERE m.prompt_id = p.id);']
    if extra.strip():
        L.append('  -- Cambios que no están en la hoja (archivo --sql-extra)')
        L += ['  ' + x if x.strip() else '' for x in extra.strip().splitlines()]
    if publicar:
        L.append('  PERFORM publish_release(rid);')
    L += ['END $mig$;', '']
    return '\n'.join(L)


# ------------------------------------------------------------------ escritura
AZUL = PatternFill('solid', fgColor='3D5AD6')
GRIS = PatternFill('solid', fgColor='F4F4F6')
LETRA = Font(name='Arial', size=10)


def escribir(pack: dict, ruta: str, dims: list[int] | None = None) -> None:
    """Escribe un paquete de contenido (formato de /content/{versión}) en una hoja editable."""
    keep = (lambda d: True) if not dims else (lambda d: d in dims)
    wb = Workbook()
    lee = wb.active
    lee.title = 'Léeme'
    _leeme(lee, pack.get('version', ''))

    hojas = {h: wb.create_sheet(h) for h in HOJAS}
    for h, ws in hojas.items():
        ws.append(HOJAS[h])
        for i, c in enumerate(HOJAS[h], 1):
            cel = ws.cell(row=1, column=i)
            cel.font = Font(name='Arial', size=10, bold=True, color='FFFFFF')
            cel.fill = AZUL
            cel.alignment = Alignment(vertical='center', wrap_text=True)
            ws.column_dimensions[cel.column_letter].width = ANCHOS.get(c, 12)
        ws.freeze_panes = 'A2'
        ws.row_dimensions[1].height = 30

    usados: set[str] = set()
    for it in pack.get('test_items') or []:
        if not keep(it['dimension_num']):
            continue
        opts = it.get('options') or []
        hojas['Test · preguntas'].append([it['key'], it['dimension_num'], TIPOS_INV[it['item_type']], ', '.join(it['stages']),
                                          it['category_label'], it['prompt'], it.get('audio_text') or '', it['sort'],
                                          'sí' if any(o['sort'] == NO_LO_SE for o in opts) else 'no'])
        for o in opts:
            if o['sort'] == NO_LO_SE:
                continue
            hojas['Test · opciones'].append([it['key'], o['sort'], o.get('label') or '', o['text'],
                                             '\n'.join(s['text'] for s in (o.get('steps') or [])), o['score']])
    for o in pack.get('observation_items') or []:
        if keep(o['dimension_num']):
            hojas['Observación'].append([o['key'], o['dimension_num'], ', '.join(o['stages']), o['text'],
                                         'sí' if o.get('reversed') else 'no', o['sort']])
    for s in pack.get('sheets') or []:
        if not keep(s['dimension']):
            continue
        normas = s.get('norms') or []
        for i, t in enumerate(s.get('classroom') or [], 1):
            hojas['Fichas · en el aula'].append([s['dimension'], s['level'], ', '.join(map(str, s['rules'])), i, t,
                                                 normas[i - 1] if i <= len(normas) else ''])
        for i, k in enumerate(s.get('prompts') or [], 1):
            hojas['Fichas · con IA'].append([s['dimension'], s['level'], i, k])
            usados.add(k)
    for m in pack.get('class_measures') or []:
        if keep(m['dimension']):
            hojas['Medidas de aula'].append([m['key'], m['dimension'], m['classroom'], m.get('prompt') or ''])
            if m.get('prompt'):
                usados.add(m['prompt'])
    for p in pack.get('prompts') or []:
        if not dims or p['key'] in usados:
            hojas['Indicaciones IA'].append([p['key'], p['title'],
                                             'ampliación' if p.get('kind') == 'ampliacion' else 'mejora',
                                             ', '.join(USOS_INV[u] for u in p.get('uses') or []),
                                             'sí' if p.get('featured') else 'no',
                                             ', '.join(map(str, p['rule_nums'])), p['text']])

    for h, ws in hojas.items():
        for row in ws.iter_rows(min_row=2):
            for cel in row:
                cel.font = LETRA
                cel.alignment = Alignment(vertical='top', wrap_text=True)
        _validaciones(h, ws)
    wb.save(ruta)


def _validaciones(h: str, ws) -> None:
    def lista(col: str, valores: str, prompt: str):
        dv = DataValidation(type='list', formula1=f'"{valores}"', allow_blank=True, promptTitle=h, prompt=prompt)
        ws.add_data_validation(dv)
        dv.add(f'{col}2:{col}1000')
    cab = HOJAS[h]
    col = lambda nombre: ws.cell(row=1, column=cab.index(nombre) + 1).column_letter
    if 'dimensión' in cab:
        lista(col('dimensión'), '1,2,3,4,5,6', '1 Lingüística · 2 Estructura · 3 Regulación · 4 Multimodal · 5 Social · 6 P. crítico')
    if 'tipo' in cab:
        lista(col('tipo'), ','.join(TIPOS), 'Tipo de pregunta')
    if 'nivel' in cab:
        lista(col('nivel'), '1,2,3', 'Las fichas son de nivel 2 y 3 (el 1 lo cubre el plan de aula)')
    if 'tipo de indicación' in cab:
        lista(col('tipo de indicación'), 'mejora,ampliación', 'mejora: reescribe tu material · ampliación: crea un material nuevo que lo completa')
    for nombre in ('invertido', '«No lo sé»', 'destacada'):
        if nombre in cab:
            lista(col(nombre), 'sí,no', '')


def _leeme(ws, version: str) -> None:
    filas = [
        ('Contenido de Prisma LEdui', True),
        (f'Hoja exportada de la versión {version}. Edita los textos aquí; la aplicación no se toca.', False),
        ('', False),
        ('Cómo se usa', True),
        ('1. Cambia los textos en las hojas de colores. Cada fila es un elemento; la primera fila son las cabeceras: no las cambies.', False),
        ('2. Puedes quitar filas o añadir otras nuevas. Si añades una pregunta, ponle una clave nueva que no exista (por ejemplo, LIN-05).', False),
        ('3. Al convertir la hoja en una versión nueva, de cada hoja se sustituyen SOLO las dimensiones que aparecen en ella. Lo demás se queda como estaba.', False),
        ('4. Las indicaciones «Con IA» se añaden o se actualizan por su clave. Nunca deben incluir datos del alumno: usa marcadores como [Pega aquí tu enunciado].', False),
        ('', False),
        ('Dimensiones', True),
        *[(f'{n} · {nombre}', False) for n, nombre in DIMENSIONES.items()],
        ('', False),
        ('Valores', True),
        ('Etapas: ' + ', '.join(ETAPAS) + ' (separadas por comas).', False),
        ('Tipos de pregunta: elegir_version (dos versiones de una tarea), microtarea (¿qué quiere decir?), situacion (¿qué haces si…?), preferencia (¿cómo te sientes?).', False),
        ('Puntuación de cada opción (de 0 a 1): 0 la respuesta esperada, 1 la que muestra la dificultad típica de la dimensión y 0,5 otras respuestas. «No lo sé» se añade sola y no puntúa.', False),
        ('Pasos: en las opciones de «elegir_version», un paso por línea (Alt+Intro en Excel). Si hay pasos, se muestran en lugar del texto.', False),
        ('Observación: conductas observables, no rasgos. Escala: nunca · a veces · con frecuencia · casi siempre. «Invertido = sí» si la conducta indica MENOS necesidad.', False),
        ('Fichas: nivel 2 = cuándo intervenir (momentos concretos); nivel 3 = apoyo sistemático en todas las sesiones. Las reglas LEdui se escriben separadas por comas (1, 3).', False),
        ('Base normativa: artículo o acción en la que se apoya cada orientación (Decreto 85/2018 de CLM, Estrategia Regional de Educación Inclusiva Horizonte 2028, Plan Estratégico de Educación Inclusiva 2026-2031 del Ministerio). Es informativa: de momento no se guarda en la aplicación.', False),
    ]
    ws.column_dimensions['A'].width = 140
    for i, (t, neg) in enumerate(filas, 1):
        c = ws.cell(row=i, column=1, value=t)
        c.font = Font(name='Arial', size=14 if i == 1 else 10, bold=neg, color='3D5AD6' if neg else '1A1F33')
        c.alignment = Alignment(wrap_text=True, vertical='top')


# ------------------------------------------------------------------ línea de órdenes
def _exportar(a) -> None:
    import asyncio

    import asyncpg

    async def leer_pack():
        c = await asyncpg.connect(os.environ['DATABASE_URL'])
        try:
            raw = await c.fetchval('SELECT content_pack(id) FROM release WHERE version = $1', a.version)
        finally:
            await c.close()
        if raw is None:
            sys.exit(f'No existe la versión {a.version}')
        return json.loads(raw)

    pack = asyncio.run(leer_pack())
    dims = [int(x) for x in a.dimensiones.split(',')] if a.dimensiones else None
    escribir(pack, a.salida, dims)
    print(f'✓ {a.salida}', file=sys.stderr)


def _migracion(a) -> None:
    try:
        c = leer_varias(a.hoja)
    except ErrorHoja as e:
        sys.exit(str(e))
    extra = open(a.sql_extra, encoding='utf-8').read() if a.sql_extra else ''
    print(migracion(c, a.base, a.version, ', '.join(os.path.basename(h) for h in a.hoja), a.notas or '', not a.sin_publicar, extra))


def main(argv=None) -> None:
    ap = argparse.ArgumentParser(description='Contenido de Prisma LEdui en hoja de cálculo')
    sub = ap.add_subparsers(dest='orden', required=True)
    e = sub.add_parser('exportar', help='Exporta una versión a una hoja (necesita DATABASE_URL)')
    e.add_argument('version'); e.add_argument('salida')
    e.add_argument('--dimensiones', help='Solo estas dimensiones, p. ej. 1,2')
    e.set_defaults(f=_exportar)
    m = sub.add_parser('migracion', help='Crea la migración de una versión nueva a partir de una hoja')
    m.add_argument('hoja', nargs='+', help='Una o varias hojas (p. ej., una por dimensión)'); m.add_argument('--base', required=True); m.add_argument('--version', required=True)
    m.add_argument('--notas'); m.add_argument('--sin-publicar', action='store_true')
    m.add_argument('--sql-extra', help='Archivo con sentencias SQL para cambios que no caben en la hoja (dimensiones, reglas…)')
    m.set_defaults(f=_migracion)
    a = ap.parse_args(argv)
    a.f(a)


if __name__ == '__main__':
    main()
