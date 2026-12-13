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

  let cajaInstalar: HTMLElement | undefined = $state();
  const verInstalar = () => cajaInstalar?.scrollIntoView({ behavior: 'smooth', block: 'start' });
</script>

<div class="instalar">
  <header class="inst">
    <div class="cont fila">
      <!-- Logo de la Junta: sustituir public/logo-castilla-la-mancha.png por el archivo oficial en alta resolución -->
      <img class="jccm-logo" src="logo-castilla-la-mancha.png" alt="Castilla-La Mancha" width="104" height="68">
      {#if !install.installed}
        <button type="button" class="btn primario" onclick={install.canPrompt ? promptInstall : verInstalar}>Instalar</button>
      {/if}
    </div>
  </header>
  <div class="miga"><div class="cont">Consejería de Educación, Cultura y Deportes<span class="sep"></span>Prisma LEdui</div></div>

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

    <section class="caja-instalar" bind:this={cajaInstalar}>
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
  <Creditos />
</div>

<style>
  .instalar { --jccm: #3D5AD6; --jccm-marino: #2B3156; min-height: 100vh; background: #FFF; display: flex; flex-direction: column; }
  .cont { width: 100%; max-width: 1180px; margin: 0 auto; padding: 0 28px; }
  .dos { display: grid; grid-template-columns: minmax(0, 1.15fr) minmax(0, 1fr); gap: 48px; align-items: center; }

  .inst { background: #FFF; }
  .fila { display: flex; align-items: center; justify-content: space-between; min-height: 86px; }
  .jccm-logo { display: block; height: 62px; width: auto; }
  .inst .btn { border-radius: 4px; min-height: 40px; padding: 0 20px; background: var(--jccm); }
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
    .dos, .claves, .suena ul { grid-template-columns: 1fr; gap: 20px; }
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
