<script lang="ts">
  import { db, type Group } from '../lib/db';
  import type { FullPack } from '../lib/content';
  let { pack }: { pack: FullPack } = $props();
  let groups = $state<Group[]>([]);
  db.groups().then(g => (groups = g));
  const etapa = (s: string) => pack.stages.find(x => x.code === s) ? s.charAt(0).toUpperCase() + s.slice(1) : s;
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
      <thead><tr><th>Grupo</th><th>Etapa</th><th>Alumnado</th><th>Creado</th></tr></thead>
      <tbody>
        {#each groups as g (g.id)}
          <tr>
            <td><a href={`#/grupo/${g.id}`}>{g.name}</a></td>
            <td>{etapa(g.stage)}</td>
            <td>{g.students.length}</td>
            <td>{new Date(g.createdAt).toLocaleDateString('es-ES')}</td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
{/if}
<p class="muted">Contenido en uso: versión {pack.version}. Los datos del alumnado se guardan solo en este equipo.</p>
