<script lang="ts">
  import { db, type Group } from '../lib/db';
  import type { FullPack } from '../lib/content';
  import { live, closeSession } from './session.svelte';
  import { PASOS } from './PasosApp.svelte';
  let { pack }: { pack: FullPack } = $props();
  let groups = $state<Group[]>([]);
  db.groups().then(g => (groups = g));
  const etapa = (s: string) => pack.stages.find(x => x.code === s)?.name ?? s;

  async function remove(g: Group) {
    if (!confirm(`Se borrarán el grupo "${g.name}" y todos sus resultados de este equipo. No se puede deshacer. ¿Continuar?`)) return;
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
  <section class="inicio">
    <h2>Así funciona Prisma LEdui</h2>
    <ol class="tres">
      {#each PASOS as p (p.n)}
        <li style:--c={p.color}>
          <span class="n">{p.n}</span>
          <svg viewBox="0 0 64 64" aria-hidden="true" class="ico">
            {#if p.n === 1}<rect x="10" y="8" width="44" height="50" rx="8" /><path d="M22 24h20M22 34h20M22 44h12" />
            {:else if p.n === 2}<rect x="14" y="6" width="36" height="52" rx="7" /><path d="M26 50h12" /><path d="M24 26l6 6 11-12" />
            {:else}<path d="M32 6 54.5 19v26L32 58 9.5 45V19Z" /><path d="M32 6v52M9.5 19l45 26M54.5 19l-45 26" opacity=".4" />{/if}
          </svg>
          <strong>{p.titulo}</strong>
          <span>{p.n === 1 ? 'Pega la lista de tu clase. Los nombres se quedan en este equipo.'
            : p.n === 2 ? 'Todo el grupo responde a la vez desde sus dispositivos y tú completas tu observación.'
            : 'Cada alumno tiene su perfil con medidas para el aula, y el grupo, su plan para toda la clase.'}</span>
        </li>
      {/each}
    </ol>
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
  .inicio { background: var(--marino); color: #FFF; border-radius: 20px; padding: 28px; display: flex; flex-direction: column; gap: 22px; }
  .inicio h2 { color: #FFF; font-size: 30px; }
  .inicio .btn.fuerte { background: var(--lima); color: var(--marino); font-weight: 700; }
  .tres { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; }
  .tres li { position: relative; background: #FFF; color: var(--tinta); border-radius: 16px; padding: 22px 20px 20px; display: flex; flex-direction: column; gap: 8px; border-top: 8px solid var(--c); }
  .tres .n { position: absolute; top: -18px; right: 16px; width: 42px; height: 42px; border-radius: 50%; background: var(--c); color: #FFF; font-family: var(--rotulo); font-size: 26px; display: inline-flex; align-items: center; justify-content: center; border: 3px solid var(--marino); }
  .tres .ico { width: 52px; height: 52px; fill: none; stroke: var(--c); stroke-width: 4; stroke-linecap: round; stroke-linejoin: round; }
  .tres strong { font-family: var(--rotulo); font-weight: 400; font-size: 24px; color: var(--marino); }
  .tres span { font-size: 14px; color: var(--gris); }
  .sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); }
</style>
