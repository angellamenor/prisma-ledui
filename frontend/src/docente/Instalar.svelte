<script lang="ts">
  import Prisma from '../lib/Prisma.svelte';
  import Creditos from '../lib/Creditos.svelte';
  import AvatarAlumno from './AvatarAlumno.svelte';
  import { install, promptInstall } from '../lib/install.svelte';

  // La idea de Prisma LEdui en tres alumnos (como en la presentación): dos con TEA y necesidades distintas, y uno sin informe
  const ALUMNOS = [
    { num: 3, nombre: 'Pedro', tiene: 'Con diagnóstico TEA', le_pasa: 'Entiende cada palabra al pie de la letra.', ayuda: 'Apoyo en el lenguaje' },
    { num: 6, nombre: 'Prado', tiene: 'Con diagnóstico TEA', le_pasa: 'El ruido del aula la desborda.', ayuda: 'Apoyo emocional y sensorial' },
    { num: 9, nombre: 'José', tiene: 'Sin informe', le_pasa: 'No sabe por dónde empezar la tarea.', ayuda: 'Estructura de la tarea' },
  ];
</script>

<div class="instalar">
  <header class="hero">
    <div class="logo"><Prisma size={48} title="" /><span>Prisma <b>LEdui</b></span></div>
    <h1>Descubre en qué necesita más y menos apoyo<br>cada alumno con TEA</h1>
    <p class="sub">Une lo que cuenta tu alumnado con lo que tú observas en el aula, y recibe indicaciones concretas para tus clases.</p>

    <p class="ante">Tres alumnos, tres formas de ayudar</p>
    <ul class="tres">
      {#each ALUMNOS as a (a.num)}
        <li>
          <span class="av"><AvatarAlumno num={a.num} estado="curso" progreso={1} retrato /></span>
          <strong>{a.nombre}</strong>
          <span class="tiene">{a.tiene}</span>
          <span class="pasa">{a.le_pasa}</span>
          <span class="ayuda">{a.ayuda}</span>
        </li>
      {/each}
    </ul>
    <p class="lema">Un diagnóstico no dice qué necesita un alumno en el aula.<br>Y no tenerlo no significa que no necesite nada.</p>
  </header>

  <section class="cuerpo">
    <div class="ideas">
      <div><b>Todas las voces cuentan</b><span>La del alumnado y la tuya. Agiliza la observación que ya haces: no sustituye tu criterio, lo ordena.</span></div>
      <div><b>Con IA y sin IA</b><span>Pautas listas para aplicar en clase e indicaciones para adaptar tus materiales con IA.</span></div>
      <div><b>Útil para toda la clase</b><span>Lo imprescindible para un alumno con TEA beneficia a todo el grupo: es el DUA en la práctica.</span></div>
    </div>

    <div class="instalacion">
      <h2>Instálala en tu equipo y empieza</h2>
      <p class="muted">Los datos del alumnado no salen de tu equipo, funciona sin conexión y no guarda diagnósticos.</p>

      {#if install.installed}
        <div class="aviso ok">Instalada. Ábrela desde el escritorio o el menú de aplicaciones: "Prisma LEdui". Ya puedes cerrar esta pestaña.</div>
      {:else if install.canPrompt}
        <button type="button" class="btn fuerte grande" onclick={promptInstall}>Instalar Prisma LEdui</button>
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
    </div>
  </section>
  <Creditos />
</div>

<style>
  .instalar { min-height: 100vh; background: #F4F6FC; display: flex; flex-direction: column; }
  .hero { position: relative; background: var(--marino); color: #FFF; padding: 36px 24px 40px; display: flex; flex-direction: column; align-items: center; text-align: center; gap: 16px; }
  .hero::after { content: ''; position: absolute; left: 0; right: 0; bottom: 0; height: 6px;
    background: linear-gradient(90deg, var(--magenta) 0 20%, var(--lima) 20% 40%, var(--cian) 40% 60%, var(--naranja) 60% 80%, var(--azul-jccm) 80%); }
  .logo { display: flex; align-items: center; gap: 10px; font-size: 22px; font-weight: 700; }
  .logo b { color: var(--lima); }
  .hero h1 { color: #FFF; font-size: clamp(26px, 3.4vw, 38px); font-weight: 500; max-width: 860px; }
  .sub { margin: 0; color: #C8D2EA; font-size: 18px; max-width: 640px; }
  .tres { list-style: none; margin: 12px 0 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 220px)); gap: 18px; }
  .tres li { background: rgba(255,255,255,.07); border-radius: 18px; padding: 18px 14px 16px; display: flex; flex-direction: column; align-items: center; gap: 6px; }
  .av { width: 96px; height: 100px; }
  .tres strong { font-size: 18px; }
  .tiene { font-size: 12px; color: #A9B6DA; margin-top: -4px; }
  .ante { margin: 8px 0 0; font-size: 13px; font-weight: 500; letter-spacing: .08em; text-transform: uppercase; color: #A9B6DA; }
  .pasa { font-size: 14px; color: #DDE3F3; min-height: 40px; }
  .ayuda { margin-top: 4px; font-size: 13px; font-weight: 500; color: var(--marino); background: var(--lima); border-radius: 999px; padding: 4px 12px; }
  .lema { margin: 6px 0 0; font-size: 18px; line-height: 1.5; font-weight: 500; color: #FFF; letter-spacing: .01em; }

  .cuerpo { flex: 1; width: 100%; max-width: 940px; margin: 0 auto; padding: 32px 24px 48px; display: flex; flex-direction: column; gap: 28px; }
  .ideas { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px; }
  .ideas div { background: #FFF; border-radius: 14px; padding: 16px 18px; display: flex; flex-direction: column; gap: 4px; border-top: 5px solid var(--cian); }
  .ideas div:nth-child(2) { border-color: var(--magenta); }
  .ideas div:nth-child(3) { border-color: var(--lima); }
  .ideas b { color: var(--marino); }
  .ideas span { font-size: 14px; color: var(--gris); }
  .instalacion { background: #FFF; border-radius: 18px; padding: 24px; display: flex; flex-direction: column; align-items: flex-start; gap: 12px; box-shadow: 0 10px 30px rgba(28,42,80,.08); }
  .instalacion p { margin: 0; }
  ol { margin: 0; padding-left: 22px; display: flex; flex-direction: column; gap: 8px; line-height: 1.5; }
  .grande { min-height: 56px; font-size: 18px; padding: 0 34px; }
  .pasos { background: #F6F7FB; border: 1px solid var(--linea); border-radius: 12px; padding: 18px 20px; display: flex; flex-direction: column; gap: 10px; width: 100%; }
  @media (max-width: 640px) { .tres { grid-template-columns: 1fr; } }
</style>
