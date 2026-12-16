<script lang="ts">
  import { route, match, go } from '../lib/router.svelte';
  import { db, type Teacher } from '../lib/db';
  import { latestPack, type FullPack } from '../lib/content';
  import { track } from '../lib/usage';
  import { install, REQUIRE_INSTALL } from '../lib/install.svelte';
  import Prisma from '../lib/Prisma.svelte';
  import Creditos from '../lib/Creditos.svelte';
  import { live, resumeSession } from './session.svelte';
  import Instalar from './Instalar.svelte';
  import Ayuda from './Ayuda.svelte';
  import type { HelpKey } from './ayuda';
  import Grupos from './Grupos.svelte';
  import GrupoNuevo from './GrupoNuevo.svelte';
  import GrupoDetalle from './GrupoDetalle.svelte';
  import GrupoAlumnos from './GrupoAlumnos.svelte';
  import Presentacion from './Presentacion.svelte';
  import Sesion from './Sesion.svelte';
  import TestPapel from './TestPapel.svelte';
  import Observacion from './Observacion.svelte';
  import Perfil from './Perfil.svelte';
  import Plan from './Plan.svelte';
  import DatosDocente from './DatosDocente.svelte';
  import MiPerfil from './MiPerfil.svelte';
  import PasosApp, { type Paso } from './PasosApp.svelte';
  import { ui, setHelp } from './ui.svelte';

  const mustInstall = $derived(REQUIRE_INSTALL && !install.standalone);

  let pack = $state<FullPack | null>(null);
  let error = $state('');
  let center = $state<string | null | undefined>(undefined);
  let teacher = $state<Teacher | null | undefined>(undefined);

  $effect(() => {
    if (mustInstall || pack) return;
    db.centerCode().then(c => (center = c ?? null));
    db.teacher().then(t => (teacher = t ?? null));
    latestPack().then(p => { pack = p; void track('app_opened', { version: p.version }); })
      .catch(() => (error = 'No se ha podido descargar el contenido. Comprueba la conexión la primera vez que abras la aplicación.'));
    resumeSession();
  });

  // Primer uso (o instalación anterior sin datos del docente): se piden antes de nada
  const setup = $derived(center === null || teacher === null);
  // Tras el primer "Empezar", una presentación animada explica los tres pasos
  let intro = $state(false);
  function saved(c: string, t: Teacher) {
    const first = setup;
    center = c; teacher = t;
    if (first) intro = true; else go('/');
  }
  function toggleHelp() { setHelp(!ui.help); }

  const p = $derived.by(() => {
    route.path;
    return {
      nuevo: match('/grupo/nuevo'), grupo: match('/grupo/:id'), alumnos: match('/grupo/:id/alumnos'), sesion: match('/sesion'),
      obs: match('/observacion/:id/:num'), papel: match('/papel/:id'), perfil: match('/perfil/:id/:num'), plan: match('/plan/:id'),
      ajustes: match('/mi-perfil') ?? match('/ajustes'),
    };
  });
  // Paso en el que está el docente (barra superior) y grupo con el que trabaja
  const paso = $derived<Paso | null>(p.ajustes ? null : p.alumnos ? 1 : p.perfil || p.plan ? 4 : p.sesion || p.papel ? 3 : p.grupo && !p.nuevo || p.obs ? 2 : 1);
  const grupoActual = $derived(p.nuevo ? null : (p.grupo ?? p.alumnos ?? p.obs ?? p.perfil ?? p.plan ?? p.papel)?.id ?? (p.sesion ? live.session?.groupId : null) ?? null);
  const helpKey = $derived<HelpKey>(setup ? 'centro' : p.ajustes ? 'mi_perfil' : p.nuevo ? 'grupo_nuevo' : p.alumnos ? 'grupo_alumnos' : p.grupo ? 'grupo' : p.sesion ? 'sesion' : p.papel ? 'papel'
    : p.obs ? 'observacion' : p.perfil ? 'perfil' : p.plan ? 'plan' : 'grupos');
</script>

{#if mustInstall}
  <Instalar />
{:else}
  <div class="marco">
    <div class="principal">
      <header class="app-header">
        <a class="marca" href="#/" style="display:flex;align-items:center;gap:10px"><Prisma size={34} title="" />Prisma <span>LEdui</span></a>
        <span style="margin-left:auto"></span>
        {#if live.session}<a class="en-directo" href="#/sesion"><i aria-hidden="true"></i>Test en curso</a>{/if}
        {#if center && teacher}
          <a class="quien" href="#/mi-perfil" title="Mi perfil: mis datos, copia y borrado">
            <span class="ini" aria-hidden="true">{teacher.nombre.trim().charAt(0).toLocaleUpperCase('es')}</span>
            <span class="txt"><span>{teacher.nombre}</span><small>{teacher.centro} · {center}</small></span></a>
        {/if}
        <span class="ayuda-boton">
          <button type="button" class="btn peq" class:primario={ui.help} class:secundario={!ui.help} class:brilla={!ui.ayudaVista && !intro} aria-pressed={ui.help} onclick={toggleHelp}>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9.5"/><path d="M9.6 9.3a2.5 2.5 0 1 1 3.4 2.4c-.6.3-1 .9-1 1.6v.4M12 17v.3" stroke-linecap="round"/></svg>
            Ayuda</button>
          {#if !ui.ayudaVista && !intro && !setup}
            <span class="bocadillo" role="status">En cualquier momento puedes pulsar aquí y tener ayuda sobre la pantalla en la que estás.</span>
          {/if}
        </span>
      </header>
      {#if !setup && center !== undefined && teacher !== undefined && !error}<PasosApp actual={paso} grupo={grupoActual} />{/if}

      <main class="app-main">
        {#if error}
          <div class="aviso error">{error}</div>
        {:else if center === undefined || teacher === undefined}
          <p class="muted">Cargando…</p>
        {:else if setup}
          <h1>Bienvenida</h1>
          <p style="margin:0;max-width:720px">Antes de empezar, dinos quién eres y en qué centro trabajas. Estos datos se guardan solo en este equipo y aparecen en lo que imprimas, para que siempre se sepa de quién es cada perfil o plan. A las estadísticas de uso solo llega el código de centro.</p>
          <DatosDocente code={center ?? ''} teacher={teacher} boton="Empezar" onsaved={saved} />
        {:else if p.ajustes}
          <MiPerfil code={center ?? ''} teacher={teacher} onsaved={(c, t) => { center = c; teacher = t; }} />
        {:else if !pack}
          <p class="muted">Cargando contenido…</p>
        {:else}
          {#key route.path}
            {#if p.nuevo}<GrupoNuevo {pack} />
            {:else if p.alumnos}<GrupoAlumnos id={p.alumnos.id!} />
            {:else if p.plan}<Plan id={p.plan.id!} {pack} />
            {:else if p.grupo}<GrupoDetalle id={p.grupo.id!} {pack} />
            {:else if p.papel}<TestPapel id={p.papel.id!} {pack} />
            {:else if p.sesion}<Sesion {pack} />
            {:else if p.obs}<Observacion id={p.obs.id!} num={Number(p.obs.num)} {pack} />
            {:else if p.perfil}<Perfil id={p.perfil.id!} num={Number(p.perfil.num)} {pack} />
            {:else}<Grupos {pack} />{/if}
          {/key}
        {/if}
      </main>
      <Creditos />
    </div>
    {#if intro}<Presentacion onclose={() => { intro = false; go('/'); }} />{/if}
    {#if ui.help}<Ayuda key={helpKey} {pack} onclose={toggleHelp} />{/if}
  </div>
{/if}

<style>
  .marco { display: flex; min-height: 100vh; align-items: stretch; }
  .principal { flex: 1; min-width: 0; display: flex; flex-direction: column; }
  .principal :global(.app-main) { flex: 1; }
  .quien { display: flex; align-items: center; gap: 10px; text-decoration: none; color: #FFF; font-size: 14px; padding: 6px 12px 6px 6px; border-radius: 999px; }
  .quien:hover { background: rgba(255,255,255,.1); color: #FFF; }
  .quien .ini { width: 34px; height: 34px; border-radius: 50%; background: var(--magenta); display: inline-flex; align-items: center; justify-content: center; font-size: 16px; font-weight: 700; }
  .quien .txt { display: flex; flex-direction: column; line-height: 1.25; }
  .quien small { font-size: 12px; color: #C8D2EA; }
  .en-directo { display: inline-flex; align-items: center; gap: 8px; font-size: 14px; font-weight: 500; color: var(--marino); background: var(--lima); padding: 6px 14px; border-radius: 999px; text-decoration: none; }
  .en-directo i { width: 9px; height: 9px; border-radius: 50%; background: #1F6B3A; animation: latido 1.4s ease-in-out infinite; }
  @keyframes latido { 50% { transform: scale(1.5); opacity: .5; } }
  @media (prefers-reduced-motion: reduce) { .en-directo i { animation: none; } }
  .principal :global(.app-header .btn.secundario) { border-color: #FFF; }
  .ayuda-boton { position: relative; }
  .brilla { animation: brillo 1.8s ease-in-out infinite; }
  @keyframes brillo { 0%, 100% { box-shadow: 0 0 0 0 rgba(127,205,67,.9); } 50% { box-shadow: 0 0 0 9px rgba(127,205,67,0); } }
  .bocadillo { position: absolute; top: calc(100% + 12px); right: 0; z-index: 20; width: 250px; background: var(--lima); color: var(--marino); font-size: 14px; font-weight: 500; line-height: 1.35; padding: 10px 14px; border-radius: 12px; box-shadow: 0 8px 22px rgba(28,42,80,.25); }
  .bocadillo::before { content: ''; position: absolute; top: -7px; right: 26px; border: 7px solid transparent; border-top: 0; border-bottom-color: var(--lima); }
  @media (prefers-reduced-motion: reduce) { .brilla { animation: none; outline: 3px solid var(--lima); } }
</style>
