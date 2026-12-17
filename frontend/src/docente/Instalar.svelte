<script lang="ts">
  // Pantalla de inicio e instalación, al estilo del portal de Educación de Castilla-La Mancha:
  // cabecera blanca, franja marino, banda azul con el título y el logo, y contenido a dos columnas.
  import Prisma from '../lib/Prisma.svelte';
  import Creditos from '../lib/Creditos.svelte';
  import RetratoInicio from './RetratoInicio.svelte';
  import DuaMapa from './DuaMapa.svelte';
  import DimensionesHex from './DimensionesHex.svelte';
  import { colorDim } from './colores';
  import { install, promptInstall } from '../lib/install.svelte';

  // ¿Te suena esta situación? Tres alumnos, tres formas de ayudar (dos con TEA y necesidades distintas, uno sin informe)
  const CASOS = [
    { nombre: 'Pedro', informe: 'Con diagnóstico TEA', retrato: { piel: '#F6C9A0', pelo: '#3B2A20', camiseta: '#3D5AD6', tipo: 'corto' as const },
      titulo: 'Entiende cada palabra al pie de la letra',
      texto: '"Échale un ojo al ejercicio" le desconcierta. Si el enunciado no le dice por dónde empezar, no empieza.',
      necesita: 'Necesita apoyo en el lenguaje y en la estructura de la tarea.' },
    { nombre: 'Prado', informe: 'Con diagnóstico TEA', retrato: { piel: '#F6C9A0', pelo: '#7A4A2A', camiseta: '#F590AE', tipo: 'largo' as const },
      titulo: 'Comprende las instrucciones sin dificultad',
      texto: 'Pero el ruido del aula la desborda, el trabajo en grupo la bloquea y un error inesperado acaba con su sesión.',
      necesita: 'Necesita apoyo en la regulación emocional y sensorial, y en lo social.' },
    { nombre: 'José', informe: 'Sin informe', retrato: { piel: '#C98B5E', pelo: '#1E1A18', camiseta: '#4CAF6A', tipo: 'rizado' as const, gafas: true },
      titulo: 'Nadie lo ha valorado',
      texto: 'Su tutora ve que, como Pedro, se pierde con las instrucciones abiertas y no sabe por dónde empezar.',
      necesita: 'Necesita apoyo en la estructura de la tarea, aunque no tenga informe.' },
  ];


  // Menú de la pantalla inicial: cada apartado en su sitio
  type Tab = 'que' | 'como' | 'familias' | 'instalar';
  const TABS: [Tab, string][] = [['que', 'Qué es'], ['como', 'Cómo funciona'], ['familias', 'Normativa y familias'], ['instalar', 'Instalar']];
  let tab = $state<Tab>('que');
  function ir(t: Tab) { tab = t; window.scrollTo({ top: 0, behavior: 'smooth' }); }
  const verInstalar = () => ir('instalar');

  const FASES = [
    { n: 1, t: 'Crea el grupo', d: 'Pega la lista de clase, por ejemplo desde Delphos. Los nombres se quedan en tu equipo.', c: 'var(--magenta)' },
    { n: 2, t: 'Tu observación', d: 'Conductas del aula, cinco por dimensión: nunca, a veces, con frecuencia o casi siempre. Unos 10 minutos por alumno.', c: 'var(--azul-jccm)' },
    { n: 3, t: 'Voz del alumnado (opcional)', d: 'Un test breve en tableta, móvil o papel. Todos a la vez: nadie queda señalado y nadie se puntúa.', c: 'var(--naranja)' },
    { n: 4, t: 'Perfil de apoyos', d: 'Cada alumno dibuja su hexágono: cuanto más relleno un sector, más apoyo necesita ahí. Puedes ajustar cada nivel.', c: 'var(--cian)' },
    { n: 5, t: 'Orientaciones, con y sin IA', d: 'Pautas directas para el aula y orientaciones para adaptar tus materiales con Copilot. La IA nunca recibe datos del alumno.', c: 'var(--lima)' },
  ];
  const QUE_ES = [
    { t: 'Para tutoría y orientación', d: 'Agiliza la observación que el docente ya hace en el aula. No sustituye su criterio: lo ordena.', c: 'var(--azul-jccm)' },
    { t: 'Con IA y sin IA', d: 'Pautas listas para aplicar en clase y orientaciones para adaptar materiales con Copilot.', c: 'var(--naranja)' },
    { t: 'Útil para toda la clase', d: 'Lo imprescindible para un alumno con TEA beneficia a todo el grupo: es el DUA en la práctica.', c: 'var(--lima)' },
  ];

  // Marco normativo (presentación de Prisma LEdui, diapositiva "Marco de referencia")
  const MARCO = [
    { a: 'Castilla-La Mancha', t: 'Decreto 85/2018 de inclusión educativa', d: 'Ordena las medidas de forma escalonada: de aula, individualizadas y extraordinarias. Los niveles de la herramienta siguen esa misma lógica.' },
    { a: 'Castilla-La Mancha', t: 'Estrategia Regional de Educación Inclusiva. Horizonte 2028', d: 'Valoración funcional de barreras, mirada inclusiva y no clínica, prácticas basadas en la evidencia y herramientas prácticas de detección.' },
    { a: 'Ministerio', t: 'Plan Estratégico de Educación Inclusiva 2026-2031', d: 'Evaluación preventiva y universal, sin depender de categorías diagnósticas, con la voz del alumnado y una IA con criterios éticos.' },
  ];
  const NIVELES = ['Sin apoyo específico: basta el DUA para todo el grupo', 'Apoyo puntual, en momentos concretos', 'Apoyo sistemático, continuo y planificado', 'Con orientación. Nunca lo asigna el test solo'];

  const TEXTO_FAMILIAS = `El centro utiliza Prisma LEdui, una herramienta de la Consejería de Educación, Cultura y Deportes para detectar barreras de aprendizaje en todo el alumnado y adaptar la enseñanza en el aula. Es una medida de inclusión a nivel de centro (Decreto 85/2018). No es un diagnóstico ni una valoración psicopedagógica. Los datos se guardan solo en el equipo del docente y no incluyen información clínica.`;
  let copiado = $state(false);
  async function copiarFamilias() {
    try { await navigator.clipboard.writeText(TEXTO_FAMILIAS); copiado = true; setTimeout(() => (copiado = false), 3000); } catch { copiado = false; }
  }
</script>

<div class="instalar">
  <header class="inst">
    <div class="cont fila">
      <!-- Logo de la Junta: sustituir public/logo-castilla-la-mancha.png por el archivo oficial en alta resolución -->
      <img class="jccm-logo" src="logo-castilla-la-mancha.png" alt="Castilla-La Mancha" width="104" height="68">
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
        <span class="ante-banda">Respuesta educativa inclusiva para el alumnado con TEA</span>
        <h1>Abriendo la mirada para acompañar todas las formas de aprender</h1>
        <p>Una herramienta para identificar barreras de aprendizaje y comprender mejor las necesidades individuales del alumnado. Prisma LEdui fomenta el diálogo y la colaboración entre docentes, orientadores y alumnos para construir una mirada compartida.</p>
        <p>Ofrece orientaciones claras y medidas concretas, partiendo del DUA y con el apoyo de la Inteligencia Artificial, que empoderan al docente para decidir qué apoyos ofrecer y cómo adaptar la enseñanza, creando oportunidades para que TODOS los alumnos puedan aprender y participar.</p>
        {#if install.installed}
          <span class="ok-banda">✓ Ya está instalada. Ábrela desde el escritorio o el menú de aplicaciones.</span>
        {:else}
          <button type="button" class="btn blanco" onclick={install.canPrompt ? promptInstall : verInstalar}>Instalar Prisma LEdui</button>
        {/if}
      </div>
      <div class="logo-grande" aria-hidden="true">
        <Prisma size={150} title="" />
        <span class="nombre">Prisma <b>LEdui</b></span>
      </div>
    </div>
  </section>

  <main class="cont cuerpo">
    <section>
      <h2>¿Qué es Prisma LEdui?</h2>
      <p class="intro-txt">Una herramienta para que el docente descubra en qué necesita más y menos apoyo cada alumno con TEA, y reciba orientaciones concretas para su aula.</p>
      <ul class="que-es">
        {#each QUE_ES as q (q.t)}<li style:--c={q.c}><b>{q.t}</b><span>{q.d}</span></li>{/each}
      </ul>
    </section>

    <section class="suena">
      <span class="ante">¿Te suena esta situación?</span>
      <h3>Tres alumnos, tres formas de ayudar</h3>
      <ul>
        {#each CASOS as c (c.nombre)}
          <li>
            <div class="quien">
              <RetratoInicio {...c.retrato} />
              <span><strong>{c.nombre}</strong><small>{c.informe}</small></span>
            </div>
            <b class="titulo">{c.titulo}</b>
            <span class="texto-caso">{c.texto}</span>
            <span class="necesita">{c.necesita}</span>
          </li>
        {/each}
      </ul>
      <p class="cierre">Un diagnóstico no dice qué necesita un alumno en el aula. Y no tenerlo no significa que no necesite nada.</p>
    </section>
  </main>
  {:else if tab === 'como'}
  <main class="cont cuerpo">
    <section>
      <h2>Cómo funciona</h2>
      <p class="intro-txt">Un acuerdo de centro: equipo docente y orientación deciden juntos cuándo y cómo usarlo.</p>
      <ol class="fases">
        {#each FASES as f (f.n)}
          <li style:--c={f.c}><span class="n">{f.n}</span><div><b>{f.t}</b><span>{f.d}</span></div></li>
        {/each}
      </ol>
    </section>
    <section>
      <span class="ante azul">LEdui aterriza el DUA: lo vuelve operativo y aplicable en el aula</span>
      <h2>Todo nace del <b>DUA</b></h2>
      <DuaMapa />
    </section>

    <section>
      <h2>Seis dimensiones, un hexágono por alumno</h2>
      <p class="intro-txt">Cubren las necesidades más frecuentes del alumnado con TEA. Elige una para verla en el hexágono.</p>
      <DimensionesHex />
    </section>

  </main>
  {:else if tab === 'familias'}
  <main>
  <div class="cont cuerpo">
    <section>
      <h2>Alineada con la normativa de inclusión</h2>
      <p class="intro-txt">La LOMLOE sitúa el Diseño Universal para el Aprendizaje como principio para atender a la diversidad. Prisma LEdui toma como referencia tres marcos:</p>
      <ul class="marco">
        {#each MARCO as m (m.t)}
          <li><span class="ambito">{m.a}</span><b>{m.t}</b><span>{m.d}</span></li>
        {/each}
      </ul>
    </section>
    <section>
      <h2>Cuatro niveles de apoyo, escalonados como el decreto</h2>
      <ol class="niveles">
        {#each NIVELES as nv, i (i)}<li><span class="n">{i + 1}</span><span>{nv}</span></li>{/each}
      </ol>
    </section>
  </div>
  <div class="cont cuerpo estrecho sin-arriba">
    <section>
      <h2>Información para el centro y las familias</h2>
      <dl class="normas">
        <dt>Una medida de centro</dt>
        <dd>Se enmarca en las medidas de inclusión educativa a nivel de centro del Decreto 85/2018 de inclusión educativa de Castilla-La Mancha (art. 6). Se actualizará cuando se publique el nuevo decreto.</dd>
        <dt>No es una valoración psicopedagógica</dt>
        <dd>No diagnostica ni sustituye la evaluación psicopedagógica de orientación, que es la que permite adoptar medidas extraordinarias (art. 9.3).</dd>
        <dt>Para todo el alumnado</dt>
        <dd>Su finalidad es detectar barreras de aprendizaje en todo el alumnado, no solo en quien tiene un diagnóstico, y actuar de forma preventiva desde el aula (art. 4.5).</dd>
        <dt>Un acuerdo de centro</dt>
        <dd>Equipo directivo, equipo docente y orientación acuerdan cómo usarlo e informan a las familias.</dd>
        <dt>Privacidad</dt>
        <dd>Los datos del alumnado se guardan solo en el equipo del docente. No se recogen diagnósticos ni datos clínicos.</dd>
      </dl>
    </section>
    <section class="modelo">
      <h3>Texto para informar a las familias</h3>
      <p>{TEXTO_FAMILIAS}</p>
      <button type="button" class="btn secundario" onclick={copiarFamilias}>{copiado ? '✓ Copiado' : 'Copiar el texto'}</button>
    </section>
  </div>
  </main>
  {:else}
  <main class="cont cuerpo">
    <section class="caja-instalar">
      <div class="dos">
        <div>
          <h2>Instálala en tu equipo</h2>
          <p>Los datos del alumnado no salen de tu equipo, funciona sin conexión y no guarda diagnósticos.</p>
        </div>
        <div>
          {#if install.installed}
            <div class="aviso ok">Instalada. Ábrela desde el escritorio o el menú de aplicaciones: "Prisma LEdui". Ya puedes cerrar esta pestaña.</div>
          {:else if install.canPrompt}
            <button type="button" class="btn primario grande" onclick={promptInstall}>Instalar Prisma LEdui</button>
            <p class="muted">Tarda unos segundos. Después se abre en su propia ventana.</p>
          {:else if install.ios}
            <strong>En el iPad o iPhone (con Safari):</strong>
            <ol>
              <li>Pulsa el botón <strong>Compartir</strong> (el cuadrado con una flecha hacia arriba).</li>
              <li>Elige <strong>Añadir a pantalla de inicio</strong> y pulsa <strong>Añadir</strong>.</li>
              <li>Abre <strong>Prisma LEdui</strong> desde la pantalla de inicio.</li>
            </ol>
          {:else if install.firefox}
            <div class="aviso revisar">Este navegador no permite instalar aplicaciones. Abre esta misma dirección en <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong> para instalarla.</div>
          {:else}
            <strong>Si no aparece el botón de instalar:</strong>
            <ol>
              <li>Usa <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong>.</li>
              <li>Busca el icono de instalar a la derecha de la barra de direcciones, o abre el menú <strong>⋮</strong> → <strong>Instalar Prisma LEdui</strong> (en Edge: <strong>Aplicaciones → Instalar este sitio como aplicación</strong>).</li>
              <li>Si ya la instalaste, ábrela desde el escritorio o el menú de aplicaciones.</li>
            </ol>
          {/if}
        </div>
      </div>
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
  .marco { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 14px; }
  .marco li { display: flex; flex-direction: column; gap: 8px; background: var(--jccm-marino); color: #FFF; padding: 22px 24px; }
  .ambito { font-size: 12px; font-weight: 500; letter-spacing: .1em; text-transform: uppercase; color: #9FB0F0; }
  .marco b { font-size: 18px; font-weight: 500; line-height: 1.3; }
  .marco li > span:last-child { font-size: 14.5px; line-height: 1.55; color: #D5DAF0; }
  .niveles { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; }
  .niveles li { display: flex; gap: 12px; align-items: flex-start; background: #F2F3F5; padding: 16px 18px; font-size: 15px; line-height: 1.45; color: var(--tinta); }
  .niveles .n { flex-shrink: 0; width: 30px; height: 30px; border-radius: 50%; background: var(--jccm); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; }
  .niveles li:last-child .n { background: var(--marino); }
  .sin-arriba { padding-top: 0; }
  .intro-txt { margin: -6px 0 18px; color: var(--gris); }
  .fases { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 12px; }
  .que-es { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 14px; }
  .que-es li { display: flex; flex-direction: column; gap: 6px; background: #F2F3F5; padding: 20px 22px; border-top: 4px solid var(--c); }
  .que-es b { font-size: 18px; font-weight: 500; color: var(--marino); }
  .que-es span { font-size: 15px; line-height: 1.55; color: var(--gris); }
  .cierre { margin: 20px 0 0; font-size: 19px; font-weight: 500; color: #FFF; line-height: 1.4; }
  .fases li { display: flex; flex-direction: column; gap: 10px; align-items: flex-start; background: #F2F3F5; padding: 18px 18px; border-top: 4px solid var(--c); }
  .fases .n { flex-shrink: 0; width: 36px; height: 36px; border-radius: 50%; background: var(--c); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; }
  .fases div { display: flex; flex-direction: column; gap: 6px; }
  .fases b { font-size: 17px; font-weight: 500; color: var(--marino); }
  .fases span:not(.n) { font-size: 14.5px; line-height: 1.55; color: var(--gris); }
  .estrecho { max-width: 860px; }
  .normas { margin: 0; display: grid; grid-template-columns: 240px 1fr; gap: 14px 24px; }
  .normas dt { font-weight: 500; color: var(--marino); font-size: 17px; }
  .normas dd { margin: 0; color: var(--gris); line-height: 1.6; }
  .modelo { background: #F2F3F5; padding: 22px 24px; border-left: 5px solid var(--jccm); }
  .modelo h3 { margin: 0 0 8px; font-size: 18px; font-weight: 500; color: var(--marino); }
  .modelo p { margin: 0 0 14px; line-height: 1.6; color: var(--tinta); }
  .miga { background: var(--jccm-marino); color: #FFF; font-size: 13px; }
  .miga .cont { min-height: 42px; display: flex; align-items: center; }
  .sep { width: 1px; height: 16px; background: rgba(255,255,255,.45); margin: 0 12px; }

  .banda { background: var(--jccm); color: #FFF; padding: 44px 0; }
  .ante-banda { display: inline-block; font-size: 13px; font-weight: 500; letter-spacing: .1em; text-transform: uppercase; color: #FFF; background: rgba(255,255,255,.16); padding: 4px 12px; border-radius: 999px; margin-bottom: 14px; }
  .lema h1 { color: #FFF; font-size: clamp(28px, 3.2vw, 40px); font-weight: 500; line-height: 1.18; margin-bottom: 18px; }
  .lema p { margin: 0 0 12px; font-size: 16px; line-height: 1.6; color: #E6EBFF; }
  .btn.blanco { margin-top: 10px; background: #FFF; color: var(--jccm); border-radius: 4px; min-height: 50px; padding: 0 30px; font-size: 16px; font-weight: 500; }
  .ok-banda { display: inline-block; margin-top: 10px; font-weight: 500; }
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
  .suena li { display: flex; flex-direction: column; gap: 8px; background: #363D74; padding: 18px 20px; border-radius: 8px; color: #FFF; }
  .quien { display: flex; align-items: center; gap: 14px; }
  .quien strong { display: block; font-size: 20px; font-weight: 500; }
  .quien small { font-size: 14px; color: #9FB0F0; }
  .titulo { font-size: 18px; font-weight: 500; line-height: 1.3; }
  .necesita { font-size: 14.5px; line-height: 1.45; font-weight: 700; }
  .cuerpo h2 b { color: var(--marino); font-weight: 700; }
  .cuerpo h2:has(b) { color: var(--jccm); font-size: 34px; }


  .caja-instalar { background: #E9ECF8; padding: 28px 32px; scroll-margin-top: 20px; }
  .caja-instalar .dos { align-items: start; }
  .caja-instalar h2 { margin-bottom: 8px; }
  .caja-instalar p { margin: 0; color: var(--gris); }
  .caja-instalar .grande { min-height: 52px; font-size: 17px; padding: 0 30px; border-radius: 4px; background: var(--jccm); margin-bottom: 8px; }
  ol { margin: 8px 0 0; padding-left: 22px; display: flex; flex-direction: column; gap: 6px; line-height: 1.5; }

  @media (max-width: 860px) {
    .dos, .suena ul, .fases, .normas, .marco, .niveles, .que-es { grid-template-columns: 1fr; gap: 14px; }
    .normas { gap: 4px; } .normas dd { margin-bottom: 10px; }
    .fila { flex-direction: column; align-items: flex-start; gap: 8px; padding: 10px 0; }
    .menu { justify-content: flex-start; } .menu button { padding: 8px 10px; font-size: 12.5px; }
    .suena { padding: 22px 18px; }
    .suena h3 { font-size: 24px; }
    .cont { padding-left: 18px; padding-right: 18px; }
    .cuerpo { padding-top: 32px; gap: 40px; }
    .banda { padding: 30px 0; }
    .logo-grande { order: -1; max-width: 340px; padding: 24px; }
    .jccm-logo { height: 52px; }
    .caja-instalar { padding: 22px 20px; }
  }
</style>
