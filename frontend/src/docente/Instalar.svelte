<script lang="ts">
  // Pantalla de inicio e instalación, con estilo institucional (Consejería): cabecera blanca, contenido sobrio,
  // la instalación arriba y tres casos de aula que muestran qué detecta Prisma LEdui y qué propone.
  import Prisma from '../lib/Prisma.svelte';
  import Creditos from '../lib/Creditos.svelte';
  import AvatarAlumno from './AvatarAlumno.svelte';
  import { colorDim } from './colores';
  import { install, promptInstall } from '../lib/install.svelte';

  // (el número de lista da al avatar el color de su barrera)
  // Dos alumnos con TEA y necesidades distintas, y uno sin informe: lo que importa es la barrera, no la etiqueta
  const CASOS = [
    { num: 10, nombre: 'Pedro', informe: 'TEA', dim: 1, barrera: 'Lingüística',
      observa: 'Entiende los enunciados al pie de la letra. Las frases hechas y las instrucciones implícitas le bloquean.',
      propone: 'Lenguaje claro y glosario del tema' },
    { num: 8, nombre: 'Prado', informe: 'TEA', dim: 3, barrera: 'Regulación emocional y sensorial',
      observa: 'Los cambios imprevistos y el ruido la desbordan. Cuando se agobia, deja de trabajar.',
      propone: 'Anticipar los cambios y un espacio de calma' },
    { num: 9, nombre: 'José', informe: 'Sin informe', dim: 2, barrera: 'Estructura y autonomía',
      observa: 'No sabe por dónde empezar una tarea larga ni qué viene después. Se queda parado.',
      propone: 'Pasos numerados y agenda de la sesión' },
  ];
</script>

<div class="instalar">
  <header class="inst">
    <span class="org">Consejería de Educación, Cultura y Deportes<small>Castilla-La Mancha</small></span>
    <span class="marca"><Prisma size={30} title="" />Prisma <b>LEdui</b></span>
  </header>
  <div class="franja" aria-hidden="true"></div>

  <main class="contenido">
    <section class="portada">
      <div class="texto">
        <span class="antetitulo">Detección de barreras de aprendizaje · TEA</span>
        <h1>Descubre qué apoyos necesita cada alumno y aplícalos en tu aula</h1>
        <p class="sub">Un test breve para el alumnado y tu observación como docente. Prisma LEdui identifica las barreras y te propone medidas concretas para el aula y para adaptar tus materiales con IA.</p>

        <div class="instalacion" id="instalar">
          {#if install.installed}
            <div class="aviso ok">Instalada. Ábrela desde el escritorio o el menú de aplicaciones: "Prisma LEdui". Ya puedes cerrar esta pestaña.</div>
          {:else if install.canPrompt}
            <button type="button" class="btn primario grande" onclick={promptInstall}>Instalar Prisma LEdui</button>
            <span class="muted">Tarda unos segundos. Después se abre en su propia ventana.</span>
          {:else if install.ios}
            <div class="pasos">
              <strong>En el iPad o iPhone (con Safari):</strong>
              <ol>
                <li>Pulsa el botón <strong>Compartir</strong> (el cuadrado con una flecha hacia arriba).</li>
                <li>Elige <strong>Añadir a pantalla de inicio</strong> y pulsa <strong>Añadir</strong>.</li>
                <li>Abre <strong>Prisma LEdui</strong> desde la pantalla de inicio.</li>
              </ol>
            </div>
          {:else if install.firefox}
            <div class="aviso revisar">Este navegador no permite instalar aplicaciones. Abre esta misma dirección en <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong> para instalarla.</div>
          {:else}
            <div class="pasos">
              <strong>Si no aparece el botón de instalar:</strong>
              <ol>
                <li>Usa <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong>.</li>
                <li>Busca el icono de instalar a la derecha de la barra de direcciones, o abre el menú <strong>⋮</strong> → <strong>Instalar Prisma LEdui</strong> (en Edge: <strong>Aplicaciones → Instalar este sitio como aplicación</strong>).</li>
                <li>Si ya la instalaste, ábrela desde el escritorio o el menú de aplicaciones.</li>
              </ol>
            </div>
          {/if}
          <span class="garantias">Los datos del alumnado no salen de tu equipo · Funciona sin conexión · No guarda diagnósticos</span>
        </div>
      </div>
    </section>

    <section>
      <h2>Mismo informe, distintas barreras</h2>
      <p class="muted intro">Dos alumnos con TEA no necesitan lo mismo, y un alumno sin informe también puede necesitar apoyo.</p>
      <ul class="casos">
        {#each CASOS as c (c.num)}
          <li style:--c={colorDim(c.dim)}>
            <div class="quien">
              <span class="av"><AvatarAlumno num={c.num} estado="curso" retrato /></span>
              <span><strong>{c.nombre}</strong><small>{c.informe}</small></span>
            </div>
            <dl>
              <dt>Lo que se observa</dt><dd>{c.observa}</dd>
              <dt>Barrera</dt><dd><span class="barrera">{c.barrera}</span></dd>
              <dt>Qué propone</dt><dd>{c.propone}</dd>
            </dl>
          </li>
        {/each}
      </ul>
    </section>

    <section class="ideas">
      <div style:--c={colorDim(1)}><b>Tu mirada importa</b><span>Tu observación completa lo que responde el alumnado.</span></div>
      <div style:--c={colorDim(2)}><b>La tecnología al servicio de las personas</b><span>Medidas listas para aplicar e indicaciones de IA para tus materiales.</span></div>
      <div style:--c={colorDim(5)}><b>Cuando uno aprende mejor, todos aprenden mejor</b><span>Lo que ayuda a un alumno sirve a toda la clase: eso es el DUA.</span></div>
    </section>
  </main>
  <Creditos />
</div>

<style>
  .instalar { min-height: 100vh; background: #FFF; display: flex; flex-direction: column; }
  .inst { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 14px 28px; background: #FFF; border-bottom: 1px solid var(--linea); flex-wrap: wrap; }
  .org { display: flex; flex-direction: column; font-size: 15px; font-weight: 500; color: var(--marino); line-height: 1.25; padding-left: 12px; border-left: 4px solid var(--azul-jccm); }
  .org small { font-size: 13px; font-weight: 400; color: var(--gris-2); }
  .marca { display: flex; align-items: center; gap: 8px; font-size: 20px; font-weight: 700; color: var(--marino); }
  .marca b { color: var(--azul-jccm); }
  .franja { height: 5px; background: linear-gradient(90deg, var(--magenta) 0 20%, var(--lima) 20% 40%, var(--cian) 40% 60%, var(--naranja) 60% 80%, var(--azul-jccm) 80%); }

  .contenido { flex: 1; width: 100%; max-width: 1040px; margin: 0 auto; padding: 36px 28px 48px; display: flex; flex-direction: column; gap: 40px; }
  .portada { background: #F4F6FC; border-radius: 6px; padding: 34px 36px; }
  .texto { display: flex; flex-direction: column; gap: 14px; max-width: 760px; }
  .antetitulo { font-size: 13px; font-weight: 500; letter-spacing: .06em; text-transform: uppercase; color: var(--azul-jccm); }
  .portada h1 { font-size: clamp(26px, 3.2vw, 36px); font-weight: 500; line-height: 1.2; }
  .sub { margin: 0; font-size: 17px; color: var(--gris); line-height: 1.55; }
  .instalacion { margin-top: 8px; display: flex; flex-direction: column; align-items: flex-start; gap: 10px; }
  .grande { min-height: 54px; font-size: 18px; padding: 0 32px; border-radius: 6px; }
  .garantias { font-size: 13px; color: var(--gris-2); }
  .pasos { background: #FFF; border: 1px solid var(--linea); border-radius: 6px; padding: 16px 18px; display: flex; flex-direction: column; gap: 10px; width: 100%; }
  ol { margin: 0; padding-left: 22px; display: flex; flex-direction: column; gap: 6px; line-height: 1.5; }

  section > h2 { font-size: 24px; font-weight: 500; }
  .intro { margin: 6px 0 18px; }
  .casos { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 16px; }
  .casos li { border: 1px solid var(--linea); border-top: 5px solid var(--c); border-radius: 6px; padding: 16px 18px 18px; display: flex; flex-direction: column; gap: 12px; background: #FFF; }
  .quien { display: flex; align-items: center; gap: 12px; }
  .quien strong { display: block; font-size: 18px; color: var(--marino); }
  .quien small { font-size: 13px; color: var(--gris-2); }
  .av { width: 52px; height: 54px; flex-shrink: 0; }
  dl { margin: 0; display: flex; flex-direction: column; gap: 4px; }
  dt { font-size: 12px; font-weight: 500; text-transform: uppercase; letter-spacing: .05em; color: var(--gris-2); margin-top: 6px; }
  dd { margin: 0; font-size: 15px; line-height: 1.45; color: var(--tinta); }
  .barrera { display: inline-block; font-size: 13px; font-weight: 500; padding: 2px 10px; border-radius: 999px;
    background: color-mix(in srgb, var(--c) 15%, #FFF); color: color-mix(in srgb, var(--c) 70%, #1A1F33); }

  .ideas { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 16px; }
  .ideas div { display: flex; flex-direction: column; gap: 4px; padding-left: 14px; border-left: 4px solid var(--c); }
  .ideas b { color: var(--marino); font-size: 16px; }
  .ideas span { font-size: 14px; color: var(--gris); }

  @media (max-width: 760px) {
    .casos, .ideas { grid-template-columns: 1fr; }
    .portada { padding: 24px 20px; }
    .contenido { padding: 24px 18px 40px; }
    .inst { padding: 12px 18px; }
  }
</style>
