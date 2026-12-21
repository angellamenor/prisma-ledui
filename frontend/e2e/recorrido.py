"""Prueba de punta a punta: un docente y un alumno en navegadores separados.

Requisitos: API en http://localhost:8000 con el contenido de prueba y la app en http://localhost:4173
(construida con VITE_CONTENT_LOCALE=es-pruebas). Uso: python e2e/recorrido.py [carpeta_capturas]
Los nombres son inventados.
"""
import re
import sys
from playwright.sync_api import sync_playwright, expect

APP = 'http://localhost:4173/'
LITERALES = ('se nos va a caer encima', 'antes de la hora', 'Lee el texto. Después')
ESTRUCTURA = ('Tarea B', 'Necesito que alguien me explique', 'Espero sin saber qué hacer')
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
    # Datos del docente: la provincia se rellena sola con el código (13 = Ciudad Real)
    expect(doc.get_by_role('button', name='Empezar')).to_be_disabled()
    doc.get_by_label('Nombre y apellidos').fill('Docente de Prueba')
    doc.get_by_label('Código de centro').fill('13000001')
    doc.get_by_label('Nombre del centro').fill('CIFP Centro de Prueba')
    doc.get_by_label('Localidad').fill('Localidad de Prueba')
    expect(doc.get_by_label('Provincia')).to_have_value('Ciudad Real')
    doc.screenshot(path=f'{SHOTS}/0-docente-datos.png', full_page=True)
    doc.get_by_role('button', name='Empezar').click()
    expect(doc.locator('.quien')).to_contain_text('CIFP Centro de Prueba')
    # Tras "Empezar", una presentación animada explica los tres pasos
    expect(doc.get_by_text('Así funciona Prisma LEdui')).to_be_visible()
    doc.wait_for_timeout(2500)
    doc.screenshot(path=f'{SHOTS}/0b-presentacion-1.png')
    doc.get_by_role('button', name='Siguiente').click()
    doc.wait_for_timeout(4000)
    doc.screenshot(path=f'{SHOTS}/0c-presentacion-2.png')
    doc.get_by_role('button', name='Siguiente').click()
    doc.wait_for_timeout(2500)
    doc.screenshot(path=f'{SHOTS}/0d-presentacion-3.png')
    doc.get_by_role('button', name='Ir a Mis grupos').click()
    expect(doc.get_by_text('Aún no tienes grupos')).to_be_visible()
    # La ayuda empieza cerrada y el botón brilla con un bocadillo hasta que se pulsa por primera vez
    expect(doc.locator('.bocadillo')).to_be_visible()
    expect(doc.get_by_role('complementary', name='Ayuda')).to_have_count(0)
    doc.screenshot(path=f'{SHOTS}/0e-mis-grupos-vacio.png', full_page=True)
    doc.get_by_role('button', name='Ayuda').click()
    expect(doc.locator('.bocadillo')).to_have_count(0)
    expect(doc.get_by_role('complementary', name='Ayuda')).to_be_visible()
    doc.get_by_role('link', name='Crear un grupo').click()
    expect(doc.get_by_role('button', name='Crear grupo')).to_be_disabled()   # nombre, etapa y alumnado obligatorios
    doc.get_by_label(re.compile('Nombre del grupo')).fill('5.º A · Prueba')
    doc.get_by_label(re.compile('pega aquí la lista')).fill(LISTA)
    expect(doc.get_by_text('3 alumnos detectados')).to_be_visible()
    expect(doc.get_by_role('button', name='Crear grupo')).to_be_disabled()   # falta la etapa: no hay etapa por defecto
    expect(doc.get_by_text('Falta la etapa.')).to_be_visible()
    doc.get_by_label(re.compile('Etapa')).select_option(label='Primaria')
    doc.screenshot(path=f'{SHOTS}/1-docente-crear-grupo.png', full_page=True)
    doc.get_by_role('button', name='Crear grupo').click()
    # Visita guiada por los tres pasos de arriba
    expect(doc.locator('.burbuja')).to_contain_text('1 · Observación docente')
    doc.wait_for_timeout(400); doc.screenshot(path=f'{SHOTS}/1a-docente-visita-1.png')
    doc.get_by_role('button', name='Siguiente →').click()
    expect(doc.locator('.burbuja')).to_contain_text('2 · Voz del alumnado')
    doc.wait_for_timeout(400); doc.screenshot(path=f'{SHOTS}/1a-docente-visita-2.png')
    doc.get_by_role('button', name='Siguiente →').click()
    expect(doc.locator('.burbuja')).to_contain_text('3 · Plan de clase')
    doc.get_by_role('button', name='Entendido').click()
    expect(doc.locator('.velo')).to_have_count(0)
    expect(doc.locator('.aula .ficha')).to_have_count(3)                    # el aula: una ficha por alumno
    expect(doc.locator('.aula .ficha svg.dormido')).to_have_count(3)        # sin observación: hexágonos dormidos
    expect(doc.locator('.aula .ficha').first).to_contain_text('Ana P. U.')  # nombre e iniciales
    expect(doc.locator('.boton-grupo.activo')).to_contain_text('Observación docente')   # el paso 1 llama la atención
    voz = doc.get_by_role('button', name=re.compile('Voz del alumnado'))
    expect(voz).to_have_attribute('aria-disabled', 'true')
    voz.hover()
    expect(doc.locator('.tip[data-tip]').first).to_have_attribute('data-tip', re.compile('Se activa al terminar la observación docente'))
    expect(doc.get_by_role('button', name='Lista')).to_have_count(0)            # solo la vista de aula
    expect(doc.get_by_role('button', name='Organizar clase')).to_have_count(0)
    expect(doc.locator('a.boton-grupo', has_text='Plan de clase')).to_have_count(0)   # paso 3 apagado
    doc.screenshot(path=f'{SHOTS}/1b-docente-grupo-nuevo.png', full_page=True)

    # ---- Observación docente de los tres: el nº 1 con necesidad en Lingüística y Estructura
    doc.get_by_role('link', name=re.compile('Observación docente')).click()   # va al primer alumno pendiente
    expect(doc.locator('fieldset').first).to_be_visible()
    for fs in doc.locator('fieldset').all():
        texto = fs.inner_text()
        etiqueta = 'Con frecuencia' if ('Lingüística' in texto or 'Estructura' in texto) else 'Nunca'
        expect(fs.get_by_role('button', name='Nunca')).to_have_attribute('aria-pressed', 'true')   # por defecto
        fs.get_by_role('button', name=etiqueta).click()
    expect(doc.get_by_role('link', name='Ver perfil')).to_have_count(0)
    expect(doc.get_by_role('button', name=re.compile('Validar y próximo alumno'))).to_contain_text('nº 2')   # para hacerlas una a una
    doc.screenshot(path=f'{SHOTS}/4c-docente-observacion.png', full_page=True)
    doc.get_by_role('button', name='Validar', exact=True).click()
    expect(doc.get_by_role('heading', level=1, name='5.º A · Prueba')).to_be_visible()
    ficha1 = doc.locator('.aula .ficha').first
    expect(ficha1).to_have_class(re.compile('observada'))                     # fondo azul claro
    expect(ficha1.locator('svg.dormido')).to_have_count(0)                    # despierto, con sus colores
    expect(doc.locator('a.boton-grupo', has_text='Plan de clase')).to_have_count(0)   # el plan, con todas las observaciones
    # nº 2 y nº 3: todo en "Nunca" (valor por defecto). Validar y pasar al siguiente, una a una
    doc.get_by_role('link', name=re.compile('Observación docente')).click()
    expect(doc.get_by_role('heading', level=1)).to_contain_text('Luis')
    doc.get_by_role('button', name=re.compile('Validar y próximo alumno')).click()
    expect(doc.get_by_role('heading', level=1)).to_contain_text('Eva')
    expect(doc.get_by_role('button', name=re.compile('Validar y próximo alumno'))).to_have_count(0)   # era la última
    doc.get_by_role('button', name='Validar', exact=True).click()
    expect(doc.get_by_role('heading', level=1, name='5.º A · Prueba')).to_be_visible()
    expect(doc.locator('a.boton-grupo', has_text='Plan de clase')).to_be_visible()      # paso 3 encendido
    expect(doc.locator('.boton-grupo.activo')).to_contain_text('Voz del alumnado')   # ahora toca el paso 2
    doc.screenshot(path=f'{SHOTS}/4d-docente-aula.png', full_page=True)

    # ---- Dar voz al alumnado: se abre en la misma página del grupo
    doc.get_by_role('button', name=re.compile('Voz del alumnado')).click()
    code = re.sub(r'[\s·]', '', doc.locator('.codigo .grande').inner_text())
    assert re.fullmatch(r'[A-Z0-9]{8}', code), code
    expect(doc.get_by_text('Sesión abierta')).to_be_visible()
    expect(doc.locator('a.qr svg').first).to_be_visible()
    expect(doc.locator('a.qr')).to_have_attribute('href', re.compile(r'^https?://[^/]+/unirse$'))   # el QR también es un enlace
    expect(doc.get_by_role('link', name='¿Sin dispositivos? Hazlo en papel')).to_be_visible()
    expect(doc.locator('.aula .ficha svg.espera')).to_have_count(3)          # esperando a que se conecten
    doc.screenshot(path=f'{SHOTS}/3a-docente-sesion-abierta.png', full_page=True)
    doc.get_by_role('button', name='Proyectar en el aula').click()
    doc.screenshot(path=f'{SHOTS}/3c-proyeccion.png')
    doc.get_by_role('button', name='Cerrar', exact=True).click()

    # ---- Alumno n.º 1 en tableta: necesidad en Lingüística y Estructura
    # Entra por el QR (paso 1): el dispositivo pasa solo a modo alumnado; luego escribe el código (2) y su número (3)
    alu.goto(APP + 'unirse')   # lo que lleva el QR: una dirección web normal
    expect(alu.get_by_text('Has abierto la prueba')).to_be_visible()
    alu.get_by_label(re.compile('código')).fill(code)
    expect(alu.get_by_label(re.compile('código'))).to_have_value(code[:4] + ' · ' + code[4:])
    alu.get_by_label(re.compile('número de lista')).fill('1')
    alu.screenshot(path=f'{SHOTS}/2a-alumno-entrar.png')
    alu.get_by_role('button', name='Empezar').click()
    expect(alu.get_by_role('heading', name='¿Eres Ana P. U.?')).to_be_visible()   # se lo pregunta al equipo del docente, cifrado
    alu.screenshot(path=f'{SHOTS}/2a2-alumno-eres.png')
    alu.get_by_role('button', name='No').click()                                  # se ha equivocado de número
    expect(alu.get_by_label(re.compile('número de lista'))).to_have_value('')
    alu.get_by_label(re.compile('número de lista')).fill('1')
    alu.get_by_role('button', name='Empezar').click()
    alu.get_by_role('button', name='Sí').click()
    expect(alu.locator('.cuenta')).to_have_text('1 de 18')
    alu.screenshot(path=f'{SHOTS}/2-alumno-pregunta-tableta.png')
    for i in range(18):
        opciones = alu.locator('button.opcion')
        n = opciones.count()
        # Contenido real (contenido/*.xlsx): en Lingüística y Estructura se elige la respuesta que muestra
        # la barrera; en el resto, la primera opción del contenido (data-orden=1), que es siempre la
        # respuesta esperada (puntúa 0). Las preguntas y las opciones salen barajadas.
        elegido = next(k for k in range(n) if opciones.nth(k).get_attribute('data-orden') == '1')
        for k in range(n):
            if any(t in opciones.nth(k).inner_text() for t in LITERALES + ESTRUCTURA):
                elegido = k
        if i == 0:
            expect(alu.get_by_role('button', name='Siguiente →')).to_have_count(0)   # sin contestar no se avanza
            alu.screenshot(path=f'{SHOTS}/2b-alumno-linguistica.png')
        if i == 3:   # la pausa
            alu.get_by_role('button', name='Pausa').click()
            expect(alu.get_by_role('dialog', name='En pausa')).to_be_visible()
            alu.get_by_role('button', name='Seguir', exact=True).last.click()
        opciones.nth(elegido).click()
        if i == 4:
            expect(ficha1.locator('svg.habla')).to_be_visible()               # se ha conectado: habla
            expect(ficha1).to_have_class(re.compile('respondiendo'))          # fondo naranja claro
            expect(ficha1.locator('.hechas')).to_have_text('4/18')            # preguntas respondidas
            doc.screenshot(path=f'{SHOTS}/3b-docente-sesion-en-curso.png')
        if i < 17:   # al elegir pasa sola a la siguiente
            expect(alu.locator('.cuenta')).to_have_text(f'{i + 2} de 18')
        else:   # pantalla aparte: ¿Enviar respuestas?
            expect(alu.get_by_text('¿Enviar respuestas?')).to_be_visible()
            fin = alu.get_by_role('button', name='Terminar')
            expect(fin).to_be_in_viewport()
            alu.screenshot(path=f'{SHOTS}/2c-alumno-terminar.png')
            fin.click()
    expect(alu.get_by_text('¡Terminado! Muchas gracias')).to_be_visible(timeout=10000)
    alu.screenshot(path=f'{SHOTS}/3-alumno-fin.png')

    # ---- Docente: llega por el buzón, cifrado, y se descifra
    expect(doc.locator('.contador')).to_contain_text('1/3 han terminado', timeout=10000)
    expect(ficha1).to_have_class(re.compile('convoz'))                        # fondo verde: observación y voz
    expect(ficha1).to_have_class(re.compile('atender'))                       # niveles 3 en Lingüística y Estructura
    expect(ficha1.locator('.alerta-ficha')).to_be_visible()                  # hay algo que revisar: la admiración llama a entrar
    expect(ficha1.locator('polygon.alto')).to_have_count(2)                   # sectores resaltados
    doc.screenshot(path=f'{SHOTS}/4-docente-sesion.png', full_page=True)

    # ---- Alumno n.º 2: termina después de que el docente cierre la sesión (y sin el relé en directo)
    alu.get_by_role('button', name='Volver al inicio').click()
    alu.get_by_label(re.compile('código')).fill(code)
    alu.get_by_label(re.compile('número de lista')).fill('2')
    alu.get_by_role('button', name='Empezar').click()
    alu.get_by_role('button', name='Sí').click()
    for i in range(17):
        alu.locator('button.opcion[data-orden="1"]').click()
        expect(alu.locator('.cuenta')).to_have_text(f'{i + 2} de 18')
    doc.once('dialog', lambda d: d.accept())
    doc.get_by_role('button', name='Cerrar la sesión').click()
    expect(doc.get_by_text('Sesión abierta')).to_have_count(0)
    alu.locator('button.opcion[data-orden="1"]').click()
    alu.get_by_role('button', name='Terminar').click()
    expect(alu.get_by_text('¡Terminado! Muchas gracias')).to_be_visible(timeout=10000)
    doc.reload()                                                              # al volver al grupo se recoge del buzón
    expect(doc.locator('.resumen')).to_contain_text('Voz del alumnado 2/3', timeout=10000)

    # Historial (desplegable): una sesión, cerrada
    doc.locator('details.historial summary').click()
    expect(doc.locator('details.historial table')).to_contain_text('de 3')
    expect(doc.get_by_role('button', name=re.compile('Borrar grupo'))).to_have_count(0)
    doc.screenshot(path=f'{SHOTS}/4b-docente-grupo.png', full_page=True)

    # ---- Al pulsar la ficha: editar observaciones o ver orientaciones
    ficha1.click()                                                             # con observación: sus orientaciones
    expect(doc.get_by_role('heading', level=1)).to_contain_text('Ana P. U.')   # anonimizado
    expect(doc.locator('table.tabla tbody tr')).to_have_count(6)
    niveles = doc.locator('table.tabla tbody tr td:nth-child(2) .nivel').all_inner_texts()
    print('Niveles del perfil:', niveles)
    assert niveles == ['3', '3', '1', '1', '1', '1'], niveles
    expect(doc.locator('table .alerta[title="Revisar: el alumno informa de necesidades no observadas"]')).to_have_count(2)   # alumno alto, docente bajo
    expect(doc.get_by_text('Revisar · Lingüística')).to_have_count(0)        # sin textos arriba
    expect(doc.locator('.niveles-leyenda')).to_contain_text('3 · Sistemático')
    expect(doc.locator('.mats li svg.icono-apoyo').first).to_be_visible()
    expect(doc.get_by_text(re.compile('usó "Escuchar"'))).to_be_visible()
    # Con IA en la ficha: todo lo de Copilot está en el plan; aquí, qué materiales le vienen bien
    expect(doc.get_by_role('link', name='plan para toda la clase').first).to_be_visible()
    expect(doc.locator('.mats').first).to_contain_text('Glosario del tema')
    # Cabecera de impresión y nombre de archivo
    cab = doc.locator('.cab-impresion')
    for t in ('Ana P. U. · n.º 1', 'Docente de Prueba', 'CIFP Centro de Prueba (13000001)', 'Localidad de Prueba (Ciudad Real)', 'test '):
        expect(cab).to_contain_text(t)
    doc.evaluate("dispatchEvent(new Event('beforeprint'))")
    titulo = doc.evaluate('document.title')
    print('Archivo al imprimir:', titulo)
    assert re.fullmatch(r'Ana_PU_5-A-Prueba_CIFP-Centro-de-Prueba_\d{4}-\d{2}-\d{2}', titulo), titulo
    doc.evaluate("dispatchEvent(new Event('afterprint'))")
    doc.emulate_media(media='print')
    doc.screenshot(path=f'{SHOTS}/5b-docente-perfil-impresion.png', full_page=True)
    doc.emulate_media(media='screen')
    doc.screenshot(path=f'{SHOTS}/5-docente-perfil.png', full_page=True)

    # ---- Test en papel (dentro de "Dar voz"): lo que devuelve Copilot con las hojas escaneadas del nº 3
    doc.get_by_role('link', name='5.º A · Prueba').first.click()
    doc.get_by_role('button', name=re.compile('Voz del alumnado')).click()
    doc.get_by_role('link', name='¿Sin dispositivos? Hazlo en papel').click()
    expect(doc.get_by_role('heading', level=1, name='Test en papel')).to_be_visible()
    expect(doc.locator('.hojas .hoja')).to_have_count(3)                       # una hoja por alumno, para imprimir
    doc.get_by_label('Respuesta de Copilot').fill('3: 1A 2B 3A 4X')
    expect(doc.locator('.vista')).to_contain_text('Nº 3')
    expect(doc.locator('.vista')).to_contain_text('3 respuestas')
    doc.screenshot(path=f'{SHOTS}/5d-docente-papel.png', full_page=True)
    doc.emulate_media(media='print')
    doc.pdf(path=f'{SHOTS}/5d-hojas-papel.pdf', format='A4')   # lo que sale al imprimir o guardar en PDF
    doc.emulate_media(media='screen')
    doc.get_by_role('button', name='Guardar 1 alumno').click()
    expect(doc.get_by_text('Guardadas las respuestas de 1 alumno.')).to_be_visible()
    doc.get_by_role('link', name='← 5.º A · Prueba').click()
    doc.once('dialog', lambda d: d.accept())
    doc.get_by_role('button', name='Cerrar la sesión').click()
    expect(doc.locator('.boton-grupo.activo')).to_contain_text('Plan de clase')   # pasos 1 y 2 hechos: ahora toca el 3
    expect(doc.locator('.aula .ficha.convoz')).to_have_count(3)
    expect(doc.locator('.aula .ficha').first).to_contain_text('Ana P. U.')      # en orden de lista
    # ---- Editar el alumnado desde Mis grupos: se va el nº 3 y llega uno nuevo (nº 4)
    doc.get_by_role('link', name='Prisma LEdui').first.click()
    expect(doc.get_by_text('✓ Prueba terminada')).to_be_visible()
    doc.screenshot(path=f'{SHOTS}/5d-mis-grupos.png')
    doc.get_by_role('link', name='Editar el alumnado de 5.º A · Prueba').click()
    doc.get_by_role('button', name='Quitar').nth(2).click()
    doc.get_by_label(re.compile('Uno por línea')).fill('Nuevo Alumno, Pepe')
    doc.screenshot(path=f'{SHOTS}/5e-editar-grupo.png', full_page=True)
    doc.once('dialog', lambda d: d.accept())
    doc.get_by_role('button', name='Guardar cambios').click()
    nuevo = doc.locator('.aula a.ficha', has_text='Pepe N. A.')               # ficha nueva, nº 4, en un sitio libre y dormida
    expect(nuevo).to_be_visible()
    expect(nuevo.locator('.num')).to_have_text('4')
    expect(nuevo.locator('svg.dormido')).to_be_visible()
    expect(doc.locator('.aula .ficha')).to_have_count(3)
    expect(doc.get_by_text('Eva P. T.')).to_have_count(0)
    expect(doc.locator('a.boton-grupo', has_text='Plan de clase')).to_have_count(0)   # falta la observación de Pepe
    doc.get_by_role('link', name=re.compile('Observación docente')).click()
    expect(doc.get_by_role('heading', level=1)).to_contain_text('Pepe')
    doc.get_by_role('button', name='Validar', exact=True).click()
    doc.locator('a.boton-grupo', has_text='Plan de clase').click()
    expect(doc.get_by_role('heading', level=1, name='Plan para toda la clase')).to_be_visible()
    expect(doc.locator('p.linea')).to_contain_text('3 de 3 alumnos')            # datos en una sola línea
    expect(doc.get_by_role('button', name=re.compile('plan de aula'))).to_have_count(0)   # el plan se hace solo
    expect(doc.get_by_role('tab', name='Orientaciones a aplicar')).to_have_attribute('aria-selected', 'true')
    expect(doc.locator('.dim-b')).to_have_count(6)                           # una por dimensión, en el orden de siempre
    expect(doc.locator('.dim-b').first).to_contain_text('Lingüística')
    expect(doc.locator('.dim-b.on')).to_contain_text('Lingüística')           # abre la primera con refuerzo
    expect(doc.locator('.grupo-dim:visible .medida-item').first).to_contain_text('Refuerzo sistemático')
    doc.locator('.dim-b', has_text='Implicación').click()
    expect(doc.locator('.grupo-dim:visible .medida-item').first).to_contain_text('LEdui base')
    expect(doc.get_by_role('button', name='Imprimir el plan')).to_be_visible()
    doc.get_by_role('tab', name='Apoyo IA').click()
    # Transformar los textos para toda la clase con Copilot
    # El plan para el agente Prisma LEdui de Copilot: un archivo de texto, sin identificar a nadie
    expect(doc.locator('.copilot-hab h2')).to_contain_text('Tu mejor aliado para llevar el plan al aula')
    with doc.expect_download() as d:
        doc.get_by_role('button', name='Descargar plan de clase').click()
    assert d.value.suggested_filename == 'Plan-Prisma-LEdui-5-a-prueba.txt', d.value.suggested_filename
    plan = open(d.value.path(), encoding='utf-8').read()
    assert '| Lingüística | 2 | 0 | 1 | 0 | Refuerzo sistemático |' in plan, plan
    assert 'Docente: Docente de Prueba' in plan
    assert 'PERFILES DEL ALUMNADO' in plan and '- 1 alumno: apoyo sistemático en Lingüística y Estructura.' in plan, plan
    print(plan[plan.index('PERFILES'):].split('\n\n')[0])
    for nombre in ('Ana', 'Luis', 'Pepe', 'Prueba Uno'):
        assert not re.search(rf'\b{nombre}\b', plan), f'el plan no debe llevar nombres: {nombre}'
    expect(doc.get_by_role('complementary', name='Ayuda')).to_contain_text('Toda mejora inclusiva ayuda a todo el alumnado')
    doc.screenshot(path=f'{SHOTS}/6-docente-plan.png', full_page=True)

    # ---- Mi perfil: descargar la copia
    doc.locator('.quien').click()
    expect(doc.get_by_role('heading', level=1, name='Mi perfil')).to_be_visible()
    with doc.expect_download() as d:
        doc.get_by_role('button', name='Descargar mi perfil').click()
    copia = f'{SHOTS}/copia-perfil.json'
    d.value.save_as(copia)
    doc.screenshot(path=f'{SHOTS}/7-docente-mi-perfil.png', full_page=True)

    # ---- Borrar el grupo desde "Mis grupos"
    doc.get_by_role('link', name='Prisma LEdui').first.click()
    doc.once('dialog', lambda d: d.accept())
    doc.get_by_role('button', name='Borrar el grupo 5.º A · Prueba').click()
    expect(doc.get_by_text('Aún no tienes grupos')).to_be_visible()

    # ---- Cargar la copia: vuelve el grupo con sus perfiles
    doc.goto(APP + '#/mi-perfil')
    doc.locator('input[type=file]').set_input_files(copia)
    expect(doc.get_by_text('La copia trae 1 grupo')).to_be_visible()
    doc.get_by_role('button', name='Cargar la copia').click()
    expect(doc.get_by_role('link', name='5.º A · Prueba', exact=True)).to_be_visible(timeout=10000)
    doc.get_by_role('link', name='5.º A · Prueba', exact=True).click()
    expect(doc.locator('.aula a.ficha[aria-label*="ver orientaciones"]')).to_have_count(3)

    assert not errores, errores
    # ---- Borrar todos los datos del equipo (desde Mi perfil): vuelve a "¿Quién eres?" y no queda nada
    doc.goto(APP + '#/mi-perfil')
    doc.get_by_role('button', name='Borrar todos los datos').click()
    doc.screenshot(path=f'{SHOTS}/9-docente-borrar-todo.png', full_page=True)
    doc.get_by_role('button', name='Sí, borrarlo todo').click()
    expect(doc.get_by_role('button', name='Docente')).to_be_visible(timeout=10000)
    assert doc.evaluate("new Promise(r => { const q = indexedDB.open('keyval-store'); q.onsuccess = () => { const t = q.result.transaction('keyval').objectStore('keyval').count(); t.onsuccess = () => r(t.result); }; })") == 0
    print('RECORRIDO COMPLETO OK')
    browser.close()
