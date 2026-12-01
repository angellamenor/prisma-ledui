<script lang="ts">
  import { route, match } from '../lib/router.svelte';
  import { db } from '../lib/db';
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

  const mustInstall = $derived(REQUIRE_INSTALL && !install.standalone);

  let pack = $state<FullPack | null>(null);
  let error = $state('');
  let center = $state<string | null | undefined>(undefined);
  let centerInput = $state('');
  let help = $state(localStorage.getItem('ayuda') !== 'no');

  $effect(() => {
    if (mustInstall || pack) return;
    db.centerCode().then(c => (center = c ?? null));
    latestPack().then(p => { pack = p; void track('app_opened', { version: p.version }); })
      .catch(() => (error = 'No se ha podido descargar el contenido. Comprueba la conexión la primera vez que abras la aplicación.'));
    resumeSession();
  });

  async function saveCenter() {
    if (!/^\d{8}$/.test(centerInput.trim())) return;
    await db.setCenterCode(centerInput.trim()); center = centerInput.trim();
  }
  function toggleHelp() { help = !help; localStorage.setItem('ayuda', help ? 'si' : 'no'); }

  const p = $derived.by(() => {
    route.path;
    return {
      nuevo: match('/grupo/nuevo'), grupo: match('/grupo/:id'), sesion: match('/sesion'),
      obs: match('/observacion/:id/:num'), perfil: match('/perfil/:id/:num'), plan: match('/plan/:id'),
    };
  });
  const helpKey = $derived<HelpKey>(center === null ? 'centro' : p.nuevo ? 'grupo_nuevo' : p.grupo ? 'grupo' : p.sesion ? 'sesion'
    : p.obs ? 'observacion' : p.perfil ? 'perfil' : p.plan ? 'plan' : 'grupos');
</script>

{#if mustInstall}
  <Instalar />
{:else}
  <div class="marco">
    <div class="principal">
      <header class="app-header">
        <a class="marca" href="#/" style="display:flex;align-items:center;gap:10px"><Prisma size={34} title="" />Prisma <span>LEdui</span></a>
        {#if center}<span class="muted" style="border-left:1px solid var(--linea);padding-left:14px">Centro {center}</span>{/if}
        <span style="margin-left:auto"></span>
        {#if live.session}<a class="chip ok" href="#/sesion">● Test en directo</a>{/if}
        <button type="button" class="btn peq" class:primario={help} class:secundario={!help} aria-pressed={help} onclick={toggleHelp}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9.5"/><path d="M9.6 9.3a2.5 2.5 0 1 1 3.4 2.4c-.6.3-1 .9-1 1.6v.4M12 17v.3" stroke-linecap="round"/></svg>
          Ayuda</button>
      </header>

      <main class="app-main">
        {#if error}
          <div class="aviso error">{error}</div>
        {:else if center === null}
          <h1>Bienvenida</h1>
          <section class="panel" style="max-width:640px">
            <h2>Código de tu centro</h2>
            <p class="muted" style="margin:0">Solo se usa para las estadísticas de uso (cuántos tests, qué fichas…). Nunca se envían datos del alumnado.</p>
            <label class="campo">Código de centro (8 cifras)
              <input inputmode="numeric" maxlength="8" bind:value={centerInput} placeholder="00000000"></label>
            <div class="botonera"><button class="btn fuerte" type="button" disabled={!/^\d{8}$/.test(centerInput.trim())} onclick={saveCenter}>Guardar</button></div>
          </section>
        {:else if !pack || center === undefined}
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
    {#if help}<Ayuda key={helpKey} {pack} onclose={toggleHelp} />{/if}
  </div>
{/if}

<style>
  .marco { display: flex; min-height: 100vh; align-items: stretch; }
  .principal { flex: 1; min-width: 0; display: flex; flex-direction: column; }
  .principal :global(.app-main) { flex: 1; }
</style>
