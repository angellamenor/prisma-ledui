<script lang="ts">
  import { db, type Group } from '../lib/db';
  import type { FullPack } from '../lib/content';
  import { live, closeSession } from './session.svelte';
  let { pack }: { pack: FullPack } = $props();
  let groups = $state<Group[]>([]);
  db.groups().then(g => (groups = g));
  const etapa = (s: string) => pack.stages.find(x => x.code === s)?.name ?? s;

  async function remove(g: Group) {
    if (!confirm(`Se borrarán el grupo «${g.name}» y todos sus resultados de este equipo. No se puede deshacer. ¿Continuar?`)) return;
    if (live.session?.groupId === g.id) await closeSession();
    await db.deleteGroup(g.id);
    groups = await db.groups();
  }
</script>

<div class="botonera" style="justify-content:space-between">
  <h1>Mis grupos</h1>
  <a class="btn primario" href="#/grupo/nuevo">Crear un grupo</a>
</div>

{#if groups.length === 0}
  <section class="panel">
    <h2>Aún no tienes grupos</h2>
    <p style="margin:0">Crea un grupo pegando la lista de tu clase. Después podrás abrir el test, completar la observación y ver los perfiles.</p>
    <div><a class="btn fuerte" href="#/grupo/nuevo">Crear mi primer grupo</a></div>
  </section>
{:else}
  <div class="scroll-x">
    <table class="tabla">
      <thead><tr><th>Grupo</th><th>Etapa</th><th>Alumnado</th><th>Creado</th><th><span class="sr">Acciones</span></th></tr></thead>
      <tbody>
        {#each groups as g (g.id)}
          <tr>
            <td><a href={`#/grupo/${g.id}`}>{g.name}</a></td>
            <td>{etapa(g.stage)}</td>
            <td>{g.students.length}</td>
            <td>{new Date(g.createdAt).toLocaleDateString('es-ES')}</td>
            <td style="text-align:right">
              <button type="button" class="btn secundario peq" aria-label={`Borrar el grupo ${g.name}`} onclick={() => remove(g)}>
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/></svg>
                Borrar</button>
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
{/if}
<p class="muted">Contenido en uso: versión {pack.version}. Los datos del alumnado se guardan solo en este equipo.</p>

<style>
  .sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); }
</style>
