<script lang="ts">
  import { db, type Group } from '../lib/db';
  import type { FullPack } from '../lib/content';
  import { live, closeSession } from './session.svelte';
  import { estadoGrupo } from './profiles';
  let { pack }: { pack: FullPack } = $props();
  let groups = $state<Group[]>([]);
  let estado = $state<Record<string, { terminado: boolean; hechos: number; total: number }>>({});
  async function load() {
    groups = await db.groups();
    const e: typeof estado = {};
    for (const g of groups) e[g.id] = await estadoGrupo(pack, g);
    estado = e;
  }
  load();
  const etapa = (s: string) => pack.stages.find(x => x.code === s)?.name ?? s;

  async function remove(g: Group) {
    if (!confirm(`Se borrarán el grupo "${g.name}" y todos sus resultados de este equipo. No se puede deshacer. ¿Continuar?`)) return;
    if (live.session?.groupId === g.id) await closeSession();
    await db.deleteGroup(g.id);
    await load();
  }
</script>

<div class="botonera" style="justify-content:space-between">
  <h1>Mis grupos</h1>
  <a class="btn primario" href="#/grupo/nuevo">Crear un grupo</a>
</div>

{#if groups.length === 0}
  <section class="vacio">
    <svg viewBox="0 0 64 64" aria-hidden="true"><rect x="8" y="14" width="48" height="38" rx="8" /><path d="M8 26h48M22 14v-4h20v4" /></svg>
    <strong>Aún no tienes grupos</strong>
  </section>
{:else}
  <div class="scroll-x">
    <table class="tabla">
      <thead><tr><th>Grupo</th><th>Etapa</th><th>Alumnado</th><th>Estado</th><th><span class="sr">Acciones</span></th></tr></thead>
      <tbody>
        {#each groups as g (g.id)}
          {@const e = estado[g.id]}
          <tr class:terminado={e?.terminado}>
            <td><a href={`#/grupo/${g.id}`}>{g.name}</a></td>
            <td>{etapa(g.stage)}</td>
            <td>{g.students.length}</td>
            <td>
              {#if e?.terminado}<span class="chip hecho">✓ Prueba terminada</span>
              {:else if e}<span class="chip falta">{e.hechos} de {e.total} terminados</span>{/if}
            </td>
            <td class="acciones">
              <a class="btn secundario peq" href={`#/grupo/${g.id}/alumnos`} aria-label={`Editar el alumnado de ${g.name}`}>
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13 7l4 4"/></svg>
                Editar</a>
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

<style>
  .vacio { border: 2px dashed #C9CEDF; border-radius: 18px; padding: 48px 24px; display: flex; flex-direction: column; align-items: center; gap: 12px; color: var(--gris-2); }
  .vacio svg { width: 56px; height: 56px; fill: none; stroke: #B3BAD3; stroke-width: 3; stroke-linecap: round; stroke-linejoin: round; }
  .vacio strong { font-weight: 500; font-size: 17px; }
  .acciones { text-align: right; white-space: nowrap; }
  .acciones .btn + .btn { margin-left: 6px; }
  tr.terminado td { background: #EAF7EE; }
  .chip.hecho { background: #3FA35B; color: #FFF; border-color: #3FA35B; font-weight: 500; }
  .chip.falta { background: #FDECEA; color: #A3261C; border-color: #F2B8B2; }
  .sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); }
</style>
