<script lang="ts">
  // Pantalla de inicio e instalación, al estilo del portal de Educación de Castilla-La Mancha:
  // cabecera blanca, franja marino, banda azul con el título y el logo, y contenido a dos columnas.
  import Prisma from '../lib/Prisma.svelte';
  import Creditos from '../lib/Creditos.svelte';
  import RetratoInicio from './RetratoInicio.svelte';
  import DuaMapa from './DuaMapa.svelte';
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

  const CLAVES = [
    { t: 'Cada alumno necesita una respuesta diferente', d: 'Identifica barreras individuales y propone apoyos adaptados a las necesidades de cada alumno.',
      i: 'M12 3a4 4 0 1 1 0 8 4 4 0 0 1 0-8zM4 21c0-4 3.6-7 8-7s8 3 8 7' },
    { t: 'Todas las miradas importan', d: 'La voz del alumno, la observación del docente y la experiencia del orientador se complementan para comprender mejor las necesidades y construir respuestas conjuntamente.',
      i: 'M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12zM12 9a3 3 0 1 1 0 6 3 3 0 0 1 0-6z' },
    { t: 'La tecnología al servicio de la inclusión', d: 'Ofrece medidas listas para aplicar en el aula y orientaciones apoyadas en Inteligencia Artificial para adaptar los materiales educativos.',
      i: 'M4 5h16v11H4zM9 20h6M12 16v4M8 9.5l2 2 4-4' },
    { t: 'Cuando uno aprende mejor, todos aprendemos mejor', d: 'Los apoyos diseñados para responder a necesidades individuales pueden beneficiar a todo el grupo, favoreciendo la participación, la colaboración y el sentimiento de pertenencia.',
      i: 'M8 8a3 3 0 1 1 0-6 3 3 0 0 1 0 6zM16 8a3 3 0 1 1 0-6 3 3 0 0 1 0 6zM2 20c0-3.3 2.7-6 6-6 1.5 0 2.9.6 4 1.5 1.1-.9 2.5-1.5 4-1.5 3.3 0 6 2.7 6 6' },
  ];

  // Menú de la pantalla inicial: cada apartado en su sitio
  type Tab = 'que' | 'como' | 'familias' | 'instalar';
  const TABS: [Tab, string][] = [['que', 'Qué es'], ['como', 'Cómo funciona'], ['familias', 'Familias y normativa'], ['instalar', 'Instalar']];
  let tab = $state<Tab>('que');
  function ir(t: Tab) { tab = t; window.scrollTo({ top: 0, behavior: 'smooth' }); }
  const verInstalar = () => ir('instalar');

  const FASES = [
    { n: 1, t: 'Tu observación', d: 'Cada docente responde por cada alumno con lo que observa en clase y lo que le informa orientación.', c: 'var(--azul-jccm)' },
    { n: 2, t: 'Voz del alumnado (opcional)', d: 'Un test breve, en el aula con dispositivos o en papel. Complementa la mirada docente; no la sustituye.', c: 'var(--naranja)' },
    { n: 3, t: 'Perfil y apoyos', d: 'Prisma propone medidas para el aula y orientaciones para adaptar tus materiales con Copilot.', c: 'var(--lima)' },
  ];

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
     <h2>¿Por qué utilizar Prisma LEdui?</h2>
     <div class="dos por-que">
      <div class="texto">
        <p class="destacado">Porque un mismo diagnóstico no implica las mismas necesidades y no tener un diagnóstico no significa no necesitar apoyo.</p>
      </div>
      <div class="texto">
        <p>Cada alumno experimenta el aprendizaje de una manera diferente. Mientras algunos pueden encontrar barreras en la comprensión del lenguaje, otros pueden necesitar apoyo para gestionar los cambios, regular sus emociones o estructurar las tareas.</p>
        <p>Prisma LEdui ayuda a identificar estas barreras a partir de la información aportada por el propio alumnado y de la observación docente, favoreciendo la coordinación con el orientador para construir una respuesta educativa compartida y ajustada a cada situación.</p>
      </div>
     </div>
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
    </section>

    <div class="ir-como"><button type="button" class="btn primario" onclick={() => ir('como')}>Cómo funciona →</button></div>
  </main>
  {:else if tab === 'como'}
  <main class="cont cuerpo">
    <section>
      <h2>Cómo funciona</h2>
      <p class="intro-txt">Es un acuerdo de centro: equipo docente y orientación deciden juntos cuándo y cómo usarlo.</p>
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
      <h2>Una mirada que transforma la intervención educativa</h2>
      <ul class="claves">
        {#each CLAVES as k (k.t)}
          <li>
            <svg viewBox="0 0 24 24" width="34" height="34" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d={k.i} /></svg>
            <div><b>{k.t}</b><span>{k.d}</span></div>
          </li>
        {/each}
      </ul>
    </section>

  </main>
  {:else if tab === 'familias'}
  <main class="cont cuerpo estrecho">
    <section>
      <h2>Familias y normativa</h2>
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
  .ir-como { display: flex; justify-content: center; }
  .intro-txt { margin: -6px 0 18px; color: var(--gris); }
  .fases { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 14px; }
  .fases li { display: flex; gap: 14px; align-items: flex-start; background: #F2F3F5; padding: 20px 22px; border-top: 4px solid var(--c); }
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
  .lema h1 { color: #FFF; font-size: clamp(28px, 3.2vw, 40px); font-weight: 500; line-height: 1.18; margin-bottom: 18px; }
  .lema p { margin: 0 0 12px; font-size: 16px; line-height: 1.6; color: #E6EBFF; }
  .btn.blanco { margin-top: 10px; background: #FFF; color: var(--jccm); border-radius: 4px; min-height: 50px; padding: 0 30px; font-size: 16px; font-weight: 500; }
  .ok-banda { display: inline-block; margin-top: 10px; font-weight: 500; }
  .logo-grande { justify-self: center; display: flex; flex-direction: column; align-items: center; gap: 16px; background: #FFF; border-radius: 8px; padding: 40px 40px 34px; width: 100%; max-width: 400px; box-shadow: 0 18px 40px rgba(20,30,70,.28); }
  .nombre { font-size: 40px; font-weight: 700; color: var(--marino); letter-spacing: -.01em; }
  .nombre b { color: var(--azul-jccm); }

  .cuerpo { flex: 1; padding-top: 48px; padding-bottom: 56px; display: flex; flex-direction: column; gap: 52px; }
  .cuerpo h2 { font-size: 26px; font-weight: 500; color: var(--marino); margin-bottom: 16px; }
  .por-que { align-items: start; }
  .por-que .texto p:last-child { margin-bottom: 0; }
  .texto p { margin: 0 0 14px; font-size: 16px; line-height: 1.65; color: var(--gris); }
  .texto .destacado { font-size: 19px; line-height: 1.5; font-weight: 500; color: var(--marino); border-left: 5px solid var(--jccm); padding-left: 16px; }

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
  .texto-caso { font-size: 14.5px; line-height: 1.5; color: #D5DAF0; }
  .necesita { font-size: 14.5px; line-height: 1.45; font-weight: 700; }
  .cuerpo h2 b { color: var(--marino); font-weight: 700; }
  .cuerpo h2:has(b) { color: var(--jccm); font-size: 34px; }

  .claves { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }
  .claves li { display: flex; gap: 18px; align-items: flex-start; background: #F2F3F5; padding: 22px 24px; border-top: 4px solid var(--jccm); }
  .claves svg { flex-shrink: 0; color: var(--jccm); margin-top: 2px; }
  .claves div { display: flex; flex-direction: column; gap: 6px; }
  .claves b { font-size: 17px; font-weight: 500; color: var(--marino); }
  .claves span { font-size: 14.5px; line-height: 1.55; color: var(--gris); }

  .caja-instalar { background: #E9ECF8; padding: 28px 32px; scroll-margin-top: 20px; }
  .caja-instalar .dos { align-items: start; }
  .caja-instalar h2 { margin-bottom: 8px; }
  .caja-instalar p { margin: 0; color: var(--gris); }
  .caja-instalar .grande { min-height: 52px; font-size: 17px; padding: 0 30px; border-radius: 4px; background: var(--jccm); margin-bottom: 8px; }
  ol { margin: 8px 0 0; padding-left: 22px; display: flex; flex-direction: column; gap: 6px; line-height: 1.5; }

  @media (max-width: 860px) {
    .dos, .claves, .suena ul, .fases, .normas { grid-template-columns: 1fr; gap: 20px; }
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
