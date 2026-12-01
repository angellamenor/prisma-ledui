"""Prueba de punta a punta: un docente y un alumno en navegadores separados.

Requisitos: API en http://localhost:8000 con el contenido de prueba y la app en http://localhost:4173
(construida con VITE_CONTENT_LOCALE=es-pruebas). Uso: python e2e/recorrido.py [carpeta_capturas]
Los nombres son inventados.
"""
import re
import sys
from playwright.sync_api import sync_playwright, expect

APP = 'http://localhost:4173/'
SHOTS = sys.argv[1] if len(sys.argv) > 1 else '/tmp'
LISTA = ('Nº\tApellidos y Nombre\tExpediente\tDNI\n'
         '1.0\tPRUEBA UNO, ANA\t2025/00001\t00000001A\n'
         '2.0\tPRUEBA DOS, LUIS\t2025/00002\t00000003C\n'
         '3.0\tPRUEBA TRES, EVA\t2025/00003\t00000005E')

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
    doc = browser.new_context(viewport={'width': 1280, 'height': 800}, permissions=['clipboard-read', 'clipboard-write']).new_page()
    alu = browser.new_context(viewport={'width': 1024, 'height': 768}).new_page()
    errores = []
    for pg in (doc, alu):
        pg.on('pageerror', lambda e: errores.append(str(e)))

    # ---- Docente: modo, centro, grupo
    doc.goto(APP)
    doc.get_by_role('button', name='Docente').click()
    doc.get_by_label('Código de centro').fill('13000001')
    doc.get_by_role('button', name='Guardar').click()
    doc.get_by_role('link', name='Crear mi primer grupo').click()
    doc.get_by_label('Nombre del grupo').fill('5.º A · Prueba')
    doc.get_by_label(re.compile('pega aquí la lista')).fill(LISTA)
    expect(doc.get_by_text('3 alumnos detectados')).to_be_visible()
    expect(doc.get_by_text(re.compile('Se han descartado 3 columnas'))).to_be_visible()
    doc.screenshot(path=f'{SHOTS}/1-docente-crear-grupo.png', full_page=True)
    doc.get_by_role('button', name='Crear grupo').click()
    doc.get_by_role('button', name='Abrir la sesión del test').click()
    code = doc.locator('.grande').inner_text().replace(' · ', '')
    assert re.fullmatch(r'[A-Z0-9]{8}', code), code
    expect(doc.get_by_text('Sesión abierta')).to_be_visible()
    expect(doc.locator('.qr svg').first).to_be_visible()

    # ---- Alumno n.º 1 en tableta: necesidad en Lingüística y Estructura
    # Entra por el enlace del QR: el dispositivo pasa solo a modo alumnado y el código ya viene escrito
    alu.goto(APP + '#/unirse/' + code)
    expect(alu.get_by_label('Código de clase')).to_have_value(code[:4] + ' · ' + code[4:])
    alu.get_by_label('Tu número de lista').fill('1')
    alu.get_by_role('button', name='Empezar').click()
    expect(alu.locator('.cuenta')).to_have_text('1 de 18')
    alu.screenshot(path=f'{SHOTS}/2-alumno-pregunta-tableta.png')
    for i in range(18):
        titulo = alu.locator('h1').inner_text()
        necesita = 'Lingüística' in titulo or 'Estructura' in titulo
        opciones = alu.locator('button.opcion')
        n = opciones.count()
        elegido = None
        for k in range(n):
            t = opciones.nth(k).inner_text()
            if t.startswith('Tarea'):  # elegir versión: A sin pasos (necesidad) · B en pasos
                if (necesita and t.startswith('Tarea A')) or (not necesita and t.startswith('Tarea B')):
                    elegido = k; break
                continue
            if necesita and re.search(r'(?<!no )indica necesidad', t) and 'intermedia' not in t:
                elegido = k; break
            if not necesita and 'no indica necesidad' in t:
                elegido = k; break
        opciones.nth(elegido).click()
        if i == 1:
            alu.get_by_role('button', name='Pausa').click()
            expect(alu.get_by_role('dialog', name='En pausa')).to_be_visible()
            alu.get_by_role('button', name='Seguir').click()
        if i == 4:
            expect(doc.get_by_text(re.compile(r'En curso · \d+/18'))).to_be_visible()
        alu.get_by_role('button', name=re.compile('Siguiente|Terminar')).click()
    expect(alu.get_by_text('¡Terminado! Muchas gracias')).to_be_visible(timeout=10000)
    alu.screenshot(path=f'{SHOTS}/3-alumno-fin.png')

    # ---- Docente: llega cifrado y descifrado
    expect(doc.locator('.cifra')).to_contain_text('1')
    expect(doc.get_by_text('✓ Recibido')).to_be_visible()
    doc.screenshot(path=f'{SHOTS}/4-docente-sesion.png', full_page=True)

    # ---- Observación del alumno 1
    doc.once('dialog', lambda d: d.accept())
    doc.get_by_role('button', name='Cerrar la sesión').click()
    doc.get_by_role('link', name='Completar').first.click()
    for fs in doc.locator('fieldset').all():
        texto = fs.inner_text()
        etiqueta = 'Con frecuencia' if ('Lingüística' in texto or 'Estructura' in texto) else 'Nunca'
        fs.get_by_role('button', name=etiqueta).click()
    doc.get_by_role('link', name='Ver perfil').click()
    niveles = doc.locator('table.tabla tbody tr td:nth-child(3) .nivel').all_inner_texts()
    print('Niveles del perfil:', niveles)
    assert niveles == ['3', '3', '1', '1', '1', '1'], niveles
    expect(doc.get_by_text(re.compile('Revisar con orientación · Nivel 3 en Lingüística'))).to_be_visible()
    expect(doc.get_by_text(re.compile('usó «Escuchar»'))).to_be_visible()
    doc.get_by_role('button', name='Copiar').first.click()
    expect(doc.get_by_role('button', name='✓ Copiado')).to_be_visible()
    expect(doc.get_by_text('Apoyo sistemático').first).to_be_visible()
    doc.screenshot(path=f'{SHOTS}/5-docente-perfil.png', full_page=True)

    # ---- Plan para toda la clase
    doc.get_by_role('link', name='5.º A · Prueba').first.click()
    doc.get_by_role('link', name='Plan para toda la clase').click()
    expect(doc.get_by_role('heading', name='Plan para toda la clase')).to_be_visible()
    expect(doc.get_by_text('1 de 3 alumnos con datos')).to_be_visible()
    expect(doc.get_by_role('button', name='✓ En el plan de aula')).to_have_count(2)   # Lingüística y Estructura, propuestas por defecto
    doc.get_by_role('button', name='Añadir al plan de aula').first.click()
    expect(doc.get_by_role('button', name='✓ En el plan de aula')).to_have_count(3)
    expect(doc.get_by_role('complementary', name='Ayuda')).to_contain_text('Toda adaptación es útil')
    doc.screenshot(path=f'{SHOTS}/6-docente-plan.png', full_page=True)

    # ---- Borrar el grupo desde «Mis grupos»
    doc.get_by_role('link', name='Prisma LEdui').first.click()
    doc.once('dialog', lambda d: d.accept())
    doc.get_by_role('button', name='Borrar el grupo 5.º A · Prueba').click()
    expect(doc.get_by_text('Aún no tienes grupos')).to_be_visible()

    assert not errores, errores
    print('RECORRIDO COMPLETO OK')
    browser.close()
