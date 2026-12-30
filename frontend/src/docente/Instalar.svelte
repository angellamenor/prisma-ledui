<script lang="ts">
  // Pantalla de inicio e instalación, al estilo del portal de Educación de Castilla-La Mancha:
  // cabecera blanca, franja marino, banda azul con el título y el logo, y contenido a dos columnas.
  import Prisma from '../lib/Prisma.svelte';
  import Beta from '../lib/Beta.svelte';
  import Creditos from '../lib/Creditos.svelte';
  import RetratoInicio from './RetratoInicio.svelte';
  import DuaMapa from './DuaMapa.svelte';
  import DimensionesHex from './DimensionesHex.svelte';
  import HexAlumno from './HexAlumno.svelte';
  import { colorDim } from './colores';
  import { install, promptInstall } from '../lib/install.svelte';

  // ¿Te suena esta situación? Tres estudiantes, tres formas de ayudar (dos con TEA y necesidades distintas, uno sin informe)
  const CASOS = [
    { nombre: 'Pedro', informe: 'Con diagnóstico TEA', retrato: { piel: '#F6C9A0', pelo: '#3B2A20', camiseta: '#3D5AD6', tipo: 'corto' as const },
      titulo: 'Las palabras no siempre significan lo que parecen',
      texto: 'Tiene dificultades para comprender expresiones, dobles sentidos y mensajes que no son literales. Cuando el lenguaje es ambiguo o demasiado complejo, pierde parte de la información.',
      necesita: 'Necesita apoyo en la comprensión del lenguaje y en el acceso al significado de los mensajes.',
      niveles: { 1: 3, 2: 2 } as Record<number, number>, dims: [1, 2] },
    { nombre: 'Prado', informe: 'Con diagnóstico TEA', retrato: { piel: '#F6C9A0', pelo: '#7A4A2A', camiseta: '#F590AE', tipo: 'largo' as const },
      titulo: 'La regulación condiciona su aprendizaje',
      texto: 'Comprende las instrucciones y sabe qué tiene que hacer, pero el ruido del aula, el trabajo en grupo o una situación inesperada pueden desbordarla y bloquear su participación.',
      necesita: 'Necesita apoyo en la regulación emocional y sensorial, y en la interacción social.',
      niveles: { 3: 3, 5: 2 } as Record<number, number>, dims: [3, 5] },
    { nombre: 'José', informe: 'Sin informe', retrato: { piel: '#C98B5E', pelo: '#1E1A18', camiseta: '#4CAF6A', tipo: 'rizado' as const, gafas: true },
      titulo: 'Se bloquea cuando tiene que trabajar solo',
      texto: 'No presenta problemas de conducta ni llama especialmente la atención, pero cuando tiene que realizar una tarea de forma autónoma le cuesta organizarse, decidir por dónde empezar y secuenciar los pasos.',
      necesita: 'Necesita apoyo en la planificación, la organización y la secuenciación del trabajo, aunque no cuente con un informe.',
      niveles: { 2: 3 } as Record<number, number>, dims: [2] },
  ];


  const DIM_CORTO = ['', 'Lingüística', 'Estructura y autonomía', 'Regulación', 'Multimodal', 'Social', 'Implicación'];
  // Fecha de la última versión publicada (se fija al construir la aplicación)
  const ACTUALIZADO = new Date(__FECHA_ACTUALIZACION__).toLocaleDateString('es-ES', { day: 'numeric', month: 'long', year: 'numeric' });

  // Menú de la pantalla inicial: cada apartado en su sitio
  type Tab = 'que' | 'como' | 'normativa' | 'familias';
  const TABS: [Tab, string][] = [['que', 'Qué es'], ['como', 'Cómo funciona'], ['normativa', 'Normativa'], ['familias', 'Para las familias']];
  let tab = $state<Tab>('que');
  function ir(t: Tab) { tab = t; window.scrollTo({ top: 0, behavior: 'smooth' }); }
  // Instalar está en "Qué es": si el navegador no ofrece el botón, se muestran los pasos debajo
  let pasosInstalar = $state(false);
  function instalar() { if (install.canPrompt) void promptInstall(); else pasosInstalar = true; }

  const FASES = [
    { n: 1, t: 'Crea el grupo', d: 'Los datos se almacenan exclusivamente en el equipo personal del docente y se mantienen cifrados. El grupo se crea de forma ágil copiando y pegando el listado de alumnos y alumnas de la clase.', c: 'var(--magenta)' },
    { n: 2, t: 'Observación profesional', d: 'A partir de la información facilitada por orientación y por la familia, y de su propia observación, el docente registra las conductas del alumnado mediante un formulario ágil que recoge las seis dimensiones. Unos 10 minutos por estudiante.', c: 'var(--azul-jccm)' },
    { n: 3, t: 'Voz del alumnado', d: 'El docente puede activar un breve cuestionario para que cada alumno o alumna exprese en primera persona qué situaciones de su experiencia educativa le resultan más complicadas. Puede responder desde una tablet, el móvil o en papel, aportando una perspectiva complementaria a la observación docente.', c: 'var(--naranja)' },
    { n: 4, t: 'Perfiles y orientaciones, con y sin IA', d: 'La herramienta genera un perfil de necesidades para cada estudiante y ofrece orientaciones prácticas adaptadas a su situación, tanto individuales como generales para el conjunto de la clase. Incluye pautas para la intervención en el aula y propuestas para adaptar materiales con IA.', c: 'var(--cian)' },
  ];

  // Marco normativo: la ley de partida y los tres marcos que la concretan
  const MARCO = [
    { a: 'Estado', t: 'LOMLOE (Ley Orgánica 2/2006, modificada por la Ley Orgánica 3/2020)', d: 'Plantea las necesidades educativas especiales desde las barreras que afronta el alumnado y los apoyos que necesita (arts. 71 y 73). En Castilla-La Mancha la desarrollan la Ley 7/2010 de Educación y el Decreto 85/2018.' },
    { a: 'Castilla-La Mancha', t: 'Decreto 85/2018 de inclusión educativa', d: 'Los cuatro niveles se inspiran en su continuo de medidas: primero las de aula (art. 7) y, si las dificultades persisten, el cauce con orientación (art. 19) hacia medidas individualizadas o extraordinarias (arts. 8 y 9).' },
    { a: 'Castilla-La Mancha', t: 'Estrategia Regional de Educación Inclusiva. Horizonte 2028', d: 'Pone el acento en una mirada inclusiva, alejada del modelo clínico (Eje 1, acción 4.3.1), en la valoración funcional de las barreras y en herramientas prácticas para el profesorado.' },
    { a: 'Ministerio', t: 'Plan Estratégico de Educación Inclusiva 2026-2031', d: 'Apuesta por reducir la dependencia de las categorías diagnósticas y por herramientas que ayuden a identificar barreras y facilitadores, contando con la voz del alumnado (Ámbito 6, objetivo 2).' },
  ];

  // LEdui: el estándar se apoya en cuatro referentes
  const REFERENTES = [
    { t: 'DUA', s: 'Diseño Universal para el Aprendizaje (CAST)', d: 'Marco de referencia para diseñar el aprendizaje desde el inicio, ofreciendo distintas formas de representación, de acción y expresión y de implicación.' },
    { t: 'Lectura Fácil', s: 'Norma UNE 153101', d: 'Pautas para elaborar textos comprensibles, especialmente útiles para quien encuentra barreras en la comprensión lectora.' },
    { t: 'Materiales digitales', s: 'Norma UNE 71362', d: 'Criterios de calidad de los materiales educativos digitales, con especial atención a su diseño didáctico, accesibilidad y usabilidad.' },
    { t: 'Accesibilidad', s: 'Pautas WCAG', d: 'Recomendaciones internacionales de accesibilidad de contenidos, con énfasis en que sean perceptibles, comprensibles y utilizables.' },
  ];

  // Cuatro niveles por dimensión, con su encaje en el Decreto 85/2018
  const NIVELES = [
    { t: 'Sin apoyo específico', d: 'Orientaciones base para todo el grupo.', ref: 'Medidas de aula (art. 7) y diseño universal (art. 3.4)' },
    { t: 'Apoyo puntual', d: 'Orientaciones para momentos concretos.', ref: 'Ajustes metodológicos de aula (art. 7.2.g)' },
    { t: 'Apoyo sistemático', d: 'Orientaciones para un apoyo continuo y planificado.', ref: 'En el aula; paso previo a valorar medidas individualizadas (art. 8)' },
    { t: 'Trabajo específico con orientación', d: 'Lo deciden siempre tutoría y orientación.', ref: 'Cauce de detección y atención (art. 19)' },
  ];

  const FAQ = [
    { i: '?', c: 'var(--magenta)', p: '¿Qué es Prisma LEdui?', r: 'Una herramienta de la Consejería de Educación, Cultura y Deportes que facilita el diálogo entre el profesorado, orientación, el alumnado y las familias para comprender mejor cómo aprende cada estudiante y qué apoyos le ayudan en clase.' },
    { i: '♥', c: 'var(--naranja)', p: '¿Por qué es útil para mi hijo o hija?', r: 'Porque ofrece al profesorado orientaciones para el aula, algunas con apoyo de la IA para adaptar materiales: instrucciones más claras, apoyos visuales, anticipar los cambios o trabajar en pareja antes que en grupo. Hay orientaciones individuales y para todo el grupo, así que los ajustes suelen beneficiar a toda la clase.' },
    { i: '✚', c: 'var(--azul-jccm)', p: '¿Es un diagnóstico?', r: 'No. No diagnostica ni pone etiquetas, y no sustituye la valoración profesional. Ofrece pistas sobre posibles barreras para orientar la respuesta educativa. La evaluación psicopedagógica corresponde a orientación (Decreto 85/2018, art. 9.3).' },
    { i: '★', c: 'var(--lima)', p: '¿Para quién es?', r: 'Para todo el alumnado de la clase, tenga o no un diagnóstico o un informe. Está pensada especialmente para el alumnado con TEA, y lo que se aprende con ella sirve a todo el grupo.' },
    { i: '⌂', c: 'var(--cian)', p: '¿Quién decide usarla?', r: 'El centro. Es una medida de inclusión acordada con orientación, que se comunica a las familias.' },
    { i: '✎', c: '#E08A2E', p: '¿Qué tiene que hacer mi hijo o hija?', r: 'Nada especial. El profesorado parte de lo que observa en el aula. Si el centro lo decide, el alumnado puede responder además un cuestionario breve sobre situaciones de clase, en tableta, móvil o papel.' },
    { i: '👪', c: 'var(--jccm)', p: '¿Cómo puede participar la familia?', r: 'Compartiendo con el tutor o la tutora lo que observáis en casa: el profesorado puede tenerlo en cuenta en su observación. Para cualquier duda, habla con el tutor o la tutora o con el departamento de orientación del centro.' },
    { i: '🔒', c: '#8E6CC1', p: '¿Qué pasa con sus datos?', r: 'Se guardan solo en el equipo del docente, cifrados. No se recogen diagnósticos ni datos clínicos. Las respuestas del cuestionario viajan cifradas y solo llevan el número de lista, nunca el nombre.' },
  ];
</script>

<div class="instalar">
  <header class="inst">
    <div class="cont fila">
      <!-- Logo de la Junta: sustituir public/logo-castilla-la-mancha.png por el archivo oficial en alta resolución -->
      <img class="jccm-logo" src="logo-castilla-la-mancha.png" alt="Castilla-La Mancha" width="104" height="68">
      <span class="aviso-beta"><Beta /> Versión en pruebas</span>
      <nav class="menu" aria-label="Apartados">
        {#each TABS as [t, nombre] (t)}
          <button type="button" class:activo={tab === t} aria-current={tab === t ? 'page' : undefined} onclick={() => ir(t)}>{nombre}</button>
        {/each}
      </nav>
    </div>
  </header>
  <div class="miga"><div class="cont">Consejería de Educación, Cultura y Deportes<span class="sep"></span>Prisma LEdui<span class="sep"></span>{TABS.find(([t]) => t === tab)?.[1]}</div></div>

  {#if tab === 'que'}
  <section class="banda">
    <div class="cont dos">
      <div class="lema">
        <span class="ante-banda">Respuesta educativa inclusiva para el alumnado TEA</span>
        <h1>Abrir la mirada acompañando todas las formas de aprender</h1>
        <p>Prisma LEdui fomenta el diálogo y la colaboración entre el profesorado, los equipos de orientación, el alumnado y las familias, facilitando una mejor comprensión y atención a las necesidades individuales de cada estudiante. Una oportunidad para construir una educación en la que TODO el alumnado pueda aprender participando y sintiéndose parte.</p>
        {#if install.installed}
          <div class="ok-banda" role="status"><span class="tick" aria-hidden="true">✓</span><span><b>Ya está instalada.</b> Ábrela desde el escritorio o el menú de aplicaciones.</span></div>
        {:else}
          <button type="button" class="btn instalar-btn" onclick={instalar}>
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3v12M7 10l5 5 5-5M4 19h16"/></svg>
            Instalar Prisma LEdui</button>
          {#if pasosInstalar}
            <div class="pasos-instalar">
              {#if install.ios}
                <strong>En el iPad o iPhone (con Safari):</strong>
                <ol>
                  <li>Pulsa el botón <strong>Compartir</strong> (el cuadrado con una flecha hacia arriba).</li>
                  <li>Elige <strong>Añadir a pantalla de inicio</strong> y pulsa <strong>Añadir</strong>.</li>
                  <li>Abre <strong>Prisma LEdui</strong> desde la pantalla de inicio.</li>
                </ol>
              {:else if install.firefox}
                <p>Este navegador no permite instalar aplicaciones. Abre esta misma dirección en <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong> para instalarla.</p>
              {:else}
                <strong>Si no aparece la ventana de instalar:</strong>
                <ol>
                  <li>Usa <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong>.</li>
                  <li>Busca el icono de instalar a la derecha de la barra de direcciones, o abre el menú <strong>⋮</strong> → <strong>Instalar Prisma LEdui</strong> (en Edge: <strong>Aplicaciones → Instalar este sitio como aplicación</strong>).</li>
                  <li>Si ya la instalaste, ábrela desde el escritorio o el menú de aplicaciones.</li>
                </ol>
              {/if}
            </div>
          {/if}
          <span class="nota-instalar">Los datos del alumnado se quedan en tu equipo y funciona sin conexión.</span>
        {/if}
      </div>
      <div class="logo-grande" aria-hidden="true">
        <Prisma size={150} title="" />
        <span class="nombre">Prisma <b>LEdui</b></span>
        <Beta grande />
      </div>
    </div>
  </section>

  <main class="cont cuerpo">
    <section class="por-que">
      <h2>¿Por qué utilizar Prisma LEdui?</h2>
      <div class="suena">
        <span class="ante">¿Te suena esta situación?</span>
        <h3>Tres estudiantes, tres formas de ayudar</h3>
        <ul>
          {#each CASOS as c (c.nombre)}
            <li style:--c={colorDim(c.dims[0]!)}>
              <div class="quien">
                <RetratoInicio {...c.retrato} />
                <span><strong>{c.nombre}</strong><small class="informe" class:sin={c.informe === 'Sin informe'}>{c.informe}</small></span>
                <span class="mini-hex" title="Su hexágono de apoyos"><HexAlumno niveles={c.niveles} /></span>
              </div>
              <b class="titulo">{c.titulo}</b>
              <span class="texto-caso">{c.texto}</span>
              <span class="necesita">{c.necesita}</span>
              <span class="chips-dim">{#each c.dims as d (d)}<span class="chip-dim" style:--c={colorDim(d)}>{DIM_CORTO[d]}</span>{/each}</span>
            </li>
          {/each}
        </ul>
      </div>
      <p class="destacado">Porque un mismo diagnóstico no implica las mismas necesidades, y no tener un diagnóstico no significa no necesitar apoyo.</p>
      <div class="dos textos">
          <p>Cada estudiante vive el aprendizaje de una manera diferente. Mientras unas personas encuentran barreras en la comprensión del lenguaje, otras necesitan apoyo para estructurar las tareas y anticipar los cambios, para regular sus emociones ante el error o ante estímulos como el ruido, para comprender mejor con apoyos visuales, para relacionarse y trabajar con otras personas o para encontrar sentido y el reto adecuado en lo que aprenden. Reconocer estas diferencias es el primer paso para ofrecer a cada cual el apoyo que necesita.</p>
          <p>Prisma LEdui parte de lo que el docente observa en el aula y de la información disponible desde orientación, complementándose con la voz de las familias y del propio alumnado. A partir de toda esta información, la herramienta ayuda a identificar posibles barreras de aprendizaje y ofrece orientaciones para abordar cada situación y ajustar la respuesta educativa a las necesidades detectadas.</p>
      </div>
      <p class="clave"><strong>Herramienta de apoyo que no diagnostica ni sustituye la valoración profesional. Ofrece pistas para identificar posibles barreras de aprendizaje y orientar la respuesta educativa. Pensada especialmente para el alumnado con TEA, pero útil para toda la clase. Su uso es complementario y debe plantearse siempre como una medida de centro, consensuada con orientación.</strong></p>
      <p class="actualizado">Última actualización: {ACTUALIZADO}</p>
    </section>
  </main>
  {:else if tab === 'como'}
  <main class="cont cuerpo">
    <section>
      <h2>Cómo funciona</h2>
      <p class="intro-txt">Docentes y orientación trabajan de forma coordinada. Prisma LEdui les ayuda a transformar la información del aula en perfiles de necesidades y orientaciones prácticas para mejorar la respuesta educativa a través de 4 pasos:</p>
      <ol class="fases">
        {#each FASES as f (f.n)}
          <li style:--c={f.c}><span class="n">{f.n}</span><div><b>{f.t}</b><span>{f.d}</span></div></li>
        {/each}
      </ol>
    </section>
    <section>
      <span class="ante azul">LEdui aterriza el DUA: lo vuelve operativo y aplicable en el aula</span>
      <h2>Del <b>DUA</b> a las orientaciones</h2>
      <p class="intro-txt">Los tres principios del DUA se concretan en las diez reglas de LEdui, que forman las seis dimensiones. De cada dimensión se ofrecen orientaciones para el aula (algunas con apoyo IA), tanto individuales como para todo el grupo.</p>
      <DuaMapa />
    </section>

    <section>
      <h2>Seis dimensiones para identificar las necesidades del alumnado</h2>
      <p class="intro-txt">Cubren las necesidades más habituales del alumnado con TEA. Elige una para verla en el hexágono.</p>
      <DimensionesHex />
    </section>
    <section>
      <h2>Cada dimensión, un nivel de apoyo del 1 al 4</h2>
      <p class="intro-txt">Cada alumno o alumna recibe un nivel en cada una de las seis dimensiones. Los niveles siguen la lógica escalonada del Decreto 85/2018 y todos tienen sus orientaciones, también el nivel 1: la inclusión es de todas y todos.</p>
      <ol class="niveles">
        {#each NIVELES as nv, i (i)}<li><span class="n">{i + 1}</span><span class="nv"><b>{nv.t}</b><span>{nv.d}</span><small>{nv.ref}</small></span></li>{/each}
      </ol>
    </section>

  </main>
  {:else if tab === 'normativa'}
  <main class="cont cuerpo">
    <section>
      <span class="ante azul">La base: el estándar LEdui</span>
      <h2>LEdui, un estándar con cuatro referentes</h2>
      <p class="intro-txt">LEdui (Lectura Educativa Inclusiva) es un estándar de diez reglas que concreta el DUA en decisiones aplicables en el aula. Se construye analíticamente a partir de cuatro referentes de inclusión y accesibilidad:</p>
      <ul class="referentes">
        {#each REFERENTES as r (r.t)}
          <li><b>{r.t}</b><span class="sub">{r.s}</span><span>{r.d}</span></li>
        {/each}
      </ul>
      <div class="uclm">
        <span class="sello" aria-hidden="true">★</span>
        <div>
          <b>Desarrollado en conexión con la Universidad de Castilla-La Mancha</b>
          <p>LEdui nace de un trabajo de fin de grado en Ingeniería Informática (Escuela Superior de Informática de Ciudad Real), con validación de expertos y de profesorado de varias comunidades. El trabajo obtuvo el <strong>primer premio de los Premios UCLM a Trabajos Fin de Grado sobre Necesidades Educativas Especiales</strong> (curso 2025-2026), convocados por el Vicerrectorado de Estudiantes con el Banco Santander. Más información en <a href="https://www.ledui.org" target="_blank" rel="noopener">www.ledui.org</a>.</p>
        </div>
      </div>
    </section>
    <section>
      <span class="ante azul">El marco</span>
      <h2>Alineada con la normativa de inclusión</h2>
      <p class="intro-txt">Para implementar la herramienta Prisma LEdui, el estándar LEdui se complementa con la ley y con los tres marcos que la concretan:</p>
      <ul class="marco">
        {#each MARCO as m (m.t)}
          <li><span class="ambito">{m.a}</span><b>{m.t}</b><span>{m.d}</span></li>
        {/each}
      </ul>
      <p class="muted marco-nota">La herramienta se actualizará cuando se publique el nuevo decreto de inclusión educativa.</p>
    </section>
  </main>
  {:else if tab === 'familias'}
  <main class="cont cuerpo">
    <section class="faq-zona">
      <span class="ante">Preguntas frecuentes</span>
      <h2>Para las familias</h2>
      <p class="intro-txt">Si el centro de tu hijo o hija utiliza Prisma LEdui, esto es lo que conviene saber.</p>
      <dl class="faq">
        {#each FAQ as f (f.p)}
          <div class="qa" style:--c={f.c}>
            <dt><span class="icono-faq" aria-hidden="true">{f.i}</span>{f.p}</dt>
            <dd>{f.r}</dd>
          </div>
        {/each}
      </dl>
    </section>
  </main>
  {/if}

  <Creditos />
</div>

<style>
  .instalar { --jccm: #3D5AD6; --jccm-marino: #2B3156; min-height: 100vh; background: #FFF; display: flex; flex-direction: column; }
  .cont { width: 100%; max-width: 1180px; margin: 0 auto; padding: 0 28px; }
  .dos { display: grid; grid-template-columns: minmax(0, 1.15fr) minmax(0, 1fr); gap: 48px; align-items: center; }

  .inst { background: #FFF; }
  .fila { display: flex; align-items: center; justify-content: space-between; min-height: 86px; }
  .jccm-logo { display: block; height: 62px; width: auto; }
  .menu { display: flex; gap: 4px; flex-wrap: wrap; justify-content: flex-end; }
  .menu button { background: none; border: 0; border-bottom: 3px solid transparent; padding: 10px 14px; font: inherit; font-size: 14px; font-weight: 500; letter-spacing: .06em; text-transform: uppercase; color: var(--marino); cursor: pointer; }
  .menu button:hover { color: var(--jccm); }
  .menu button.activo { border-bottom-color: var(--jccm); color: var(--jccm); }
  .marco { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }
  .referentes { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; }
  .referentes li { display: flex; flex-direction: column; gap: 4px; background: #F2F3F5; border-top: 4px solid var(--azul-jccm); padding: 16px 18px; font-size: 14.5px; line-height: 1.45; color: var(--tinta); }
  .referentes b { font-size: 18px; font-weight: 600; color: var(--marino); }
  .referentes .sub { font-size: 13px; color: var(--azul-jccm); font-weight: 500; margin-bottom: 4px; }
  .niveles .nv { display: flex; flex-direction: column; gap: 4px; }
  .niveles .nv small { font-size: 12.5px; color: var(--gris); margin-top: 4px; }
  .marco li { display: flex; flex-direction: column; gap: 8px; background: var(--jccm-marino); color: #FFF; padding: 22px 24px; }
  .ambito { font-size: 12px; font-weight: 500; letter-spacing: .1em; text-transform: uppercase; color: #9FB0F0; }
  .marco b { font-size: 18px; font-weight: 500; line-height: 1.3; }
  .marco li > span:last-child { font-size: 14.5px; line-height: 1.55; color: #D5DAF0; }
  .niveles { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; }
  .niveles li { display: flex; gap: 12px; align-items: flex-start; background: #F2F3F5; padding: 16px 18px; font-size: 15px; line-height: 1.45; color: var(--tinta); }
  .niveles .n { flex-shrink: 0; width: 30px; height: 30px; border-radius: 50%; background: var(--jccm); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; }
  .niveles li:last-child .n { background: var(--marino); }
  .intro-txt { margin: -6px 0 18px; color: var(--gris); }
  .fases { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; }
  .faq-zona .ante { display: block; font-size: 12px; letter-spacing: .14em; text-transform: uppercase; color: var(--azul-jccm); font-weight: 500; margin-bottom: 6px; }
  .faq { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; margin: 22px 0 0; }
  .qa { background: #F6F7FB; border-left: 5px solid var(--c); padding: 20px 22px; border-radius: 0 8px 8px 0; }
  @media (max-width: 760px) { .faq { grid-template-columns: 1fr; } }
  .qa dt { display: flex; align-items: center; gap: 12px; font-size: 19px; font-weight: 500; color: var(--marino); margin-bottom: 6px; }
  .icono-faq { flex-shrink: 0; width: 32px; height: 32px; border-radius: 50%; background: var(--c); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-size: 15px; font-weight: 700; }
  .qa dd { margin: 8px 0 0 44px; font-size: 16px; line-height: 1.6; color: var(--tinta); }
  .marco-nota { margin-top: 18px; font-size: 14px; }
  .aviso-beta { display: inline-flex; align-items: center; gap: 8px; font-size: 13px; color: var(--gris); margin-right: auto; margin-left: 14px; }
  .por-que { display: flex; flex-direction: column; gap: 28px; }
  .por-que h2 { margin-bottom: 0; }
  .textos { align-items: start; gap: 36px; }
  .textos p { margin: 0; line-height: 1.65; color: var(--gris); font-size: 16px; }
  .destacado { margin: 12px auto 0; max-width: 880px; text-align: center; font-size: 26px; line-height: 1.4; font-weight: 500; color: var(--marino); }
  .destacado::before, .destacado::after { content: ''; display: block; width: 64px; height: 4px; margin: 0 auto 18px; background: linear-gradient(90deg, #C34BAE, #3D7CC9, #E07A3C, #4CAF6A); border-radius: 2px; }
  .destacado::after { margin: 18px auto 0; }
  .actualizado { margin: -12px 0 0; text-align: right; font-size: 13px; color: var(--gris); }
  .mini-hex { margin-left: auto; width: 62px; flex-shrink: 0; background: #FFF; border-radius: 14px; padding: 4px 5px 2px; }
  .informe { display: inline-block; margin-top: 3px; padding: 1px 9px; border-radius: 999px; background: rgba(159,176,240,.18); color: #C9D3FA !important; font-size: 12.5px !important; }
  .informe.sin { background: rgba(255,255,255,.08); border: 1px dashed #9FB0F0; }
  .chips-dim { display: flex; flex-wrap: wrap; gap: 6px; margin-top: auto; padding-top: 6px; }
  .chip-dim { font-size: 12.5px; font-weight: 600; padding: 3px 10px; border-radius: 999px; background: var(--c); color: #FFF; }
  .uclm { display: flex; gap: 18px; align-items: flex-start; margin-top: 18px; padding: 22px 24px; background: #FFF7F0; border-left: 5px solid #C8102E; }
  .uclm .sello { flex-shrink: 0; width: 44px; height: 44px; border-radius: 50%; background: #C8102E; color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-size: 22px; }
  .uclm b { font-size: 18px; font-weight: 500; color: var(--marino); }
  .uclm p { margin: 6px 0 0; font-size: 15.5px; line-height: 1.6; color: var(--tinta); }
  .clave { margin: 0; padding: 18px 22px; background: #EEF2FF; border-left: 5px solid var(--azul-jccm); color: var(--marino); font-size: 17px; line-height: 1.55; }
  .fases li { display: flex; flex-direction: column; gap: 10px; align-items: flex-start; background: #F2F3F5; padding: 18px 18px; border-top: 4px solid var(--c); }
  .fases .n { flex-shrink: 0; width: 36px; height: 36px; border-radius: 50%; background: var(--c); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; }
  .fases div { display: flex; flex-direction: column; gap: 6px; }
  .fases b { font-size: 17px; font-weight: 500; color: var(--marino); }
  .fases span:not(.n) { font-size: 14.5px; line-height: 1.55; color: var(--gris); }
  .miga { background: var(--jccm-marino); color: #FFF; font-size: 13px; }
  .miga .cont { min-height: 42px; display: flex; align-items: center; }
  .sep { width: 1px; height: 16px; background: rgba(255,255,255,.45); margin: 0 12px; }

  .banda { background: var(--jccm); color: #FFF; padding: 44px 0; }
  .ante-banda { display: inline-block; font-size: 13px; font-weight: 500; letter-spacing: .1em; text-transform: uppercase; color: #FFF; background: rgba(255,255,255,.16); padding: 4px 12px; border-radius: 999px; margin-bottom: 14px; }
  .lema h1 { color: #FFF; font-size: clamp(28px, 3.2vw, 40px); font-weight: 500; line-height: 1.18; margin-bottom: 18px; }
  .lema p { margin: 0 0 12px; font-size: 16px; line-height: 1.6; color: #E6EBFF; }
  /* Botón de instalar: blanco, con un brillo que lo recorre de vez en cuando */
  .instalar-btn { position: relative; overflow: hidden; margin-top: 12px; display: inline-flex; align-items: center; gap: 12px; background: #FFF; color: var(--jccm); border-radius: 999px;
    min-height: 58px; padding: 0 34px 0 28px; font-size: 18px; font-weight: 700; letter-spacing: .01em; box-shadow: 0 10px 30px rgba(0,0,0,.22), 0 0 0 4px rgba(255,255,255,.18); transition: transform .15s, box-shadow .15s; }
  .instalar-btn:hover { transform: translateY(-2px); box-shadow: 0 14px 34px rgba(0,0,0,.28), 0 0 0 6px rgba(255,255,255,.22); }
  .instalar-btn::after { content: ''; position: absolute; top: 0; left: -60%; width: 40%; height: 100%; background: linear-gradient(105deg, transparent, rgba(61,90,214,.22), transparent); transform: skewX(-20deg); animation: brillo-boton 3.2s ease-in-out infinite; }
  @keyframes brillo-boton { 0%, 55% { left: -60%; } 100% { left: 130%; } }
  @media (prefers-reduced-motion: reduce) { .instalar-btn::after { animation: none; display: none; } }
  .nota-instalar { display: block; margin-top: 10px; font-size: 13.5px; opacity: .85; }
  .pasos-instalar { margin-top: 14px; background: #FFF; color: var(--tinta); border-radius: 10px; padding: 14px 18px; font-size: 14.5px; line-height: 1.5; max-width: 560px; }
  .pasos-instalar ol { margin: 8px 0 0; padding-left: 20px; }
  .pasos-instalar p { margin: 0; color: var(--tinta); }
  .ok-banda { margin-top: 14px; display: inline-flex; align-items: center; gap: 14px; background: #FFF; color: var(--marino); border-radius: 12px; padding: 14px 20px; font-size: 16px; line-height: 1.4; box-shadow: 0 10px 28px rgba(0,0,0,.18); border-left: 6px solid #2E9D52; max-width: 560px; }
  .ok-banda .tick { flex-shrink: 0; width: 34px; height: 34px; border-radius: 50%; background: #2E9D52; color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-size: 19px; font-weight: 700; }
  .logo-grande { justify-self: center; display: flex; flex-direction: column; align-items: center; gap: 16px; background: #FFF; border-radius: 8px; padding: 40px 40px 34px; width: 100%; max-width: 400px; box-shadow: 0 18px 40px rgba(20,30,70,.28); }
  .nombre { font-size: 40px; font-weight: 700; color: var(--marino); letter-spacing: -.01em; }
  .nombre b { color: var(--azul-jccm); }

  .cuerpo { flex: 1; padding-top: 48px; padding-bottom: 56px; display: flex; flex-direction: column; gap: 52px; }
  .cuerpo h2 { font-size: 26px; font-weight: 500; color: var(--marino); margin-bottom: 16px; }

  .suena { background: var(--jccm-marino); padding: 30px 32px 34px; border-radius: 8px; box-shadow: 0 18px 40px rgba(20,30,70,.22); }
  .ante { display: block; font-size: 13px; font-weight: 500; letter-spacing: .1em; text-transform: uppercase; color: #9FB0F0; margin-bottom: 6px; }
  .ante.azul { color: var(--jccm); }
  .suena h3 { margin: 0 0 20px; font-size: 30px; font-weight: 500; color: #FFF; }
  .suena ul { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 18px; }
  .suena li { display: flex; flex-direction: column; gap: 10px; background: #363D74; padding: 18px 20px 20px; border-radius: 8px; border-top: 5px solid var(--c); color: #FFF; transition: transform .2s ease, box-shadow .2s ease; }
  .suena li:hover { transform: translateY(-3px); box-shadow: 0 10px 24px rgba(0,0,0,.25); }
  @media (prefers-reduced-motion: reduce) { .suena li { transition: none; } .suena li:hover { transform: none; } }
  .quien { display: flex; align-items: center; gap: 14px; }
  .quien strong { display: block; font-size: 20px; font-weight: 500; }
  .quien small { font-size: 14px; color: #9FB0F0; }
  .titulo { font-size: 18px; font-weight: 500; line-height: 1.3; }
  .necesita { font-size: 14.5px; line-height: 1.45; font-weight: 600; color: #DCE2FB; }
  .cuerpo h2 b { color: var(--marino); font-weight: 700; }
  .cuerpo h2:has(b) { color: var(--jccm); font-size: 34px; }


  ol { margin: 8px 0 0; padding-left: 22px; display: flex; flex-direction: column; gap: 6px; line-height: 1.5; }

  @media (max-width: 860px) {
    .dos, .suena ul, .fases, .marco, .niveles, .referentes { grid-template-columns: 1fr; gap: 14px; }
    .fila { flex-direction: column; align-items: flex-start; gap: 8px; padding: 10px 0; }
    .menu { justify-content: flex-start; } .menu button { padding: 8px 10px; font-size: 12.5px; }
    .suena { padding: 22px 18px; }
    .suena h3 { font-size: 24px; }
    .cont { padding-left: 18px; padding-right: 18px; }
    .cuerpo { padding-top: 32px; gap: 40px; }
    .banda { padding: 30px 0; }
    .logo-grande { order: -1; max-width: 340px; padding: 24px; }
    .jccm-logo { height: 52px; }
  }
</style>
