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
  import Sesion from './Sesion.svelte';
  import Observacion from './Observacion.svelte';
  import Perfil from './Perfil.svelte';
  import Plan from './Plan.svelte';
  import DatosDocente from './DatosDocente.svelte';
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
  function saved(c: string, t: Teacher) {
    const first = setup;
    center = c; teacher = t;
    if (!first) go('/');
  }
  function toggleHelp() { setHelp(!ui.help); }

  const p = $derived.by(() => {
    route.path;
    return {
      nuevo: match('/grupo/nuevo'), grupo: match('/grupo/:id'), sesion: match('/sesion'),
      obs: match('/observacion/:id/:num'), perfil: match('/perfil/:id/:num'), plan: match('/plan/:id'), ajustes: match('/ajustes'),
    };
  });
  const helpKey = $derived<HelpKey>(setup || p.ajustes ? 'centro' : p.nuevo ? 'grupo_nuevo' : p.grupo ? 'grupo' : p.sesion ? 'sesion'
    : p.obs ? 'observacion' : p.perfil ? 'perfil' : p.plan ? 'plan' : 'grupos');
</script>

{#if mustInstall}
  <Instalar />
{:else}
  <div class="marco">
    <div class="principal">
      <header class="app-header">
        <a class="marca" href="#/" style="display:flex;align-items:center;gap:10px"><Prisma size={34} title="" />Prisma <span>LEdui</span></a>
        {#if center && teacher}
          <a class="quien" href="#/ajustes" title="Cambiar mis datos">
            <span>{teacher.nombre}</span><span class="muted">{teacher.centro} · {center}</span></a>
        {/if}
        <span style="margin-left:auto"></span>
        {#if live.session}<a class="chip ok" href="#/sesion">● Test en directo</a>{/if}
        <button type="button" class="btn peq" class:primario={ui.help} class:secundario={!ui.help} aria-pressed={ui.help} onclick={toggleHelp}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9.5"/><path d="M9.6 9.3a2.5 2.5 0 1 1 3.4 2.4c-.6.3-1 .9-1 1.6v.4M12 17v.3" stroke-linecap="round"/></svg>
          Ayuda</button>
      </header>

      <main class="app-main">
        {#if error}
          <div class="aviso error">{error}</div>
        {:else if center === undefined || teacher === undefined}
          <p class="muted">Cargando…</p>
        {:else if setup}
          <h1>Bienvenida</h1>
          <p style="margin:0;max-width:720px">Antes de empezar, dinos quién eres y en qué centro trabajas. Aparecerá en los perfiles y planes que imprimas, para que siempre se sepa de quién son.</p>
          <DatosDocente code={center ?? ''} teacher={teacher} onsaved={saved} />
        {:else if p.ajustes}
          <a href="#/">← Mis grupos</a>
          <h1>Mis datos</h1>
          <DatosDocente code={center ?? ''} teacher={teacher} onsaved={saved} oncancel={() => go('/')} />
        {:else if !pack}
          <p class="muted">Cargando contenido…</p>
        {:else}
          {#key route.path}
            {#if p.nuevo}<GrupoNuevo {pack} />
            {:else if p.plan}<Plan id={p.plan.id!} {pack} />
            {:else if p.grupo}<GrupoDetalle id={p.grupo.id!} {pack} />
            {:else if p.sesion}<Sesion {pack} />
            {:else if p.obs}<Observacion id={p.obs.id!} num={Number(p.obs.num)} {pack} />
            {:else if p.perfil}<Perfil id={p.perfil.id!} num={Number(p.perfil.num)} {pack} />
            {:else}<Grupos {pack} />{/if}
          {/key}
        {/if}
      </main>
      <Creditos />
    </div>
    {#if ui.help}<Ayuda key={helpKey} {pack} onclose={toggleHelp} />{/if}
  </div>
{/if}

<style>
  .marco { display: flex; min-height: 100vh; align-items: stretch; }
  .principal { flex: 1; min-width: 0; display: flex; flex-direction: column; }
  .principal :global(.app-main) { flex: 1; }
  .quien { display: flex; flex-direction: column; line-height: 1.25; border-left: 1px solid var(--linea); padding-left: 14px; text-decoration: none; color: var(--tinta); font-size: 14px; }
  .quien .muted { font-size: 12px; }
  .quien:hover span:first-child { color: var(--azul); }
</style>
