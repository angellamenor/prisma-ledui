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

  // Empezar de cero en este equipo (útil para hacer pruebas)
  let confirmando = $state(false);
  let borrando = $state(false);
  async function borrarTodo() {
    borrando = true;
    if (live.session) await closeSession();
    await db.borrarTodo();
    location.hash = '/';
    location.reload();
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

<section class="reinicio">
  {#if !confirmando}
    <div class="botonera" style="justify-content:space-between">
      <span class="muted">¿Quieres empezar de cero en este equipo?</span>
      <button type="button" class="btn secundario peq" onclick={() => (confirmando = true)}>Borrar todos los datos de este equipo</button>
    </div>
  {:else}
    <div class="aviso revisar" role="alert" style="flex-direction:column;align-items:flex-start;gap:6px">
      <strong>Se borrará todo lo guardado en este navegador y no se podrá recuperar:</strong>
      <span>tus datos y los del centro, todos los grupos, el alumnado, los resultados del test, las observaciones, los perfiles, el seguimiento del curso y el historial de sesiones. La aplicación volverá a preguntar quién la usa.</span>
      <span>No afecta a otros equipos ni a las estadísticas de uso ya enviadas.</span>
    </div>
    <div class="botonera">
      <button type="button" class="btn peligro" disabled={borrando} onclick={borrarTodo}>{borrando ? 'Borrando…' : 'Sí, borrarlo todo'}</button>
      <button type="button" class="btn secundario" disabled={borrando} onclick={() => (confirmando = false)}>Cancelar</button>
    </div>
  {/if}
</section>

<style>
  .reinicio { margin-top: 28px; padding-top: 16px; border-top: 1px solid var(--linea); display: flex; flex-direction: column; gap: 12px; }
  .peligro { background: #B3261E; color: #FFF; border-color: #B3261E; }
  .peligro:hover:not(:disabled) { background: #8C1D18; }
  .sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); }
</style>
