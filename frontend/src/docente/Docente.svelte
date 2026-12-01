<script lang="ts">
  import { route, match } from '../lib/router.svelte';
  import { db } from '../lib/db';
  import { latestPack, type FullPack } from '../lib/content';
  import { track } from '../lib/usage';
  import { live, resumeSession } from './session.svelte';
  import Prisma from '../lib/Prisma.svelte';
  import Grupos from './Grupos.svelte';
  import GrupoNuevo from './GrupoNuevo.svelte';
  import GrupoDetalle from './GrupoDetalle.svelte';
  import Sesion from './Sesion.svelte';
  import Observacion from './Observacion.svelte';
  import Perfil from './Perfil.svelte';

  let { onchangemode }: { onchangemode: () => void } = $props();

  let pack = $state<FullPack | null>(null);
  let error = $state('');
  let center = $state<string | null | undefined>(undefined);
  let centerInput = $state('');

  db.centerCode().then(c => (center = c ?? null));
  latestPack().then(p => { pack = p; void track('app_opened', { version: p.version }); })
    .catch(() => (error = 'No se ha podido descargar el contenido. Comprueba la conexión la primera vez que abras la aplicación.'));
  resumeSession();

  async function saveCenter() {
    if (!/^\d{8}$/.test(centerInput.trim())) return;
    await db.setCenterCode(centerInput.trim()); center = centerInput.trim();
  }
  async function changeMode() {
    if (!confirm('Este dispositivo dejará de estar en modo docente. Los grupos guardados se conservan. ¿Continuar?')) return;
    await db.setMode(null); onchangemode();
  }

  const p = $derived.by(() => {
    route.path;
    return {
      nuevo: match('/grupo/nuevo'), grupo: match('/grupo/:id'), sesion: match('/sesion'),
      obs: match('/observacion/:id/:num'), perfil: match('/perfil/:id/:num'),
    };
  });
</script>

<header class="app-header">
  <a class="marca" href="#/" style="display:flex;align-items:center;gap:10px"><Prisma size={34} title="" />Prisma <span>LEdui</span></a>
  {#if center}<span class="muted" style="border-left:1px solid var(--linea);padding-left:14px">Centro {center}</span>{/if}
  {#if live.session}
    <a class="chip ok" href="#/sesion" style="margin-left:auto">● Test en directo</a>
  {/if}
  <button type="button" class="btn secundario peq" style:margin-left={live.session ? '0' : 'auto'} onclick={changeMode}>Cambiar modo del dispositivo</button>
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
  {#if p.nuevo}
    <GrupoNuevo {pack} />
  {:else if p.grupo}
    <GrupoDetalle id={p.grupo.id!} {pack} />
  {:else if p.sesion}
    <Sesion {pack} />
  {:else if p.obs}
    <Observacion id={p.obs.id!} num={Number(p.obs.num)} {pack} />
  {:else if p.perfil}
    <Perfil id={p.perfil.id!} num={Number(p.perfil.num)} {pack} />
  {:else}
    <Grupos {pack} />
  {/if}
  {/key}
  {/if}
</main>
