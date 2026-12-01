<script lang="ts">
  import { db, type Group } from '../lib/db';
  import { go } from '../lib/router.svelte';
  import type { FullPack } from '../lib/content';
  import { live, openSession } from './session.svelte';

  let { id, pack }: { id: string; pack: FullPack } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let status = $state<Record<number, { test: boolean; obs: boolean }>>({});

  async function load() {
    group = (await db.groups()).find(g => g.id === id) ?? null;
    const s: Record<number, { test: boolean; obs: boolean }> = {};
    for (const st of group?.students ?? []) s[st.num] = { test: !!(await db.result(id, st.num)), obs: !!(await db.observation(id, st.num)) };
    status = s;
  }
  load();

  const withTest = $derived(group?.students.filter(s => s.modality === 'full') ?? []);
  const sessionHere = $derived(live.session?.groupId === id);

  async function start() {
    if (!group) return;
    if (live.session && !sessionHere && !confirm('Hay otra sesión del test abierta. Se cerrará para abrir esta. ¿Continuar?')) return;
    await openSession(group, pack.version);
    go('/sesion');
  }
  async function remove() {
    if (!group || !confirm(`Se borrarán el grupo «${group.name}» y todos sus resultados de este equipo. ¿Continuar?`)) return;
    await db.deleteGroup(id); go('/');
  }
</script>

{#if group === undefined}
  <p class="muted">Cargando…</p>
{:else if group === null}
  <div class="aviso error">No se encuentra el grupo en este equipo.</div>
{:else}
  <div>
    <a href="#/">← Mis grupos</a>
    <h1>{group.name}</h1>
    <span class="muted">{pack.stages.find(s => s.code === group!.stage)?.name ?? group.stage} · {group.students.length} alumnos · {withTest.length} con test</span>
  </div>

  <section class="panel">
    <h2>Cómo se hace</h2>
    <ol class="pasos">
      <li><strong>Abre la sesión del test.</strong> Aparecerán un código QR y un código de clase.</li>
      <li><strong>Proyéctalo en el aula.</strong> Cada alumno escanea el QR con su tableta u ordenador (o escribe el código) e indica su número de lista. No hace falta que escriba su nombre.</li>
      <li><strong>Todo el grupo hace el test a la vez</strong> (unos 12–15 minutos). Así nadie queda señalado. Verás en directo quién va por dónde y quién ha terminado.</li>
      <li><strong>Cierra la sesión</strong> cuando hayan terminado. Si alguien perdió la conexión, su dispositivo guarda las respuestas y las enviará la próxima vez que abras la sesión.</li>
      <li><strong>Completa la observación</strong> de cada alumno (unos 5 minutos por alumno), cuando te venga bien. En «Solo docente», es la única fuente.</li>
      <li><strong>Consulta el perfil.</strong> Aparece en cuanto hay datos, con sus fichas de actuación. Los casos marcados se revisan con orientación.</li>
    </ol>
    <div class="botonera">
      {#if withTest.length}
        <button type="button" class="btn primario" onclick={() => (sessionHere ? go('/sesion') : start())}>{sessionHere ? 'Ver la sesión del test' : 'Abrir la sesión del test'}</button>
      {/if}
      <a class="btn secundario" href={`#/plan/${id}`}>Plan para toda la clase</a>
    </div>
  </section>

  <div class="scroll-x">
    <table class="tabla">
      <thead><tr><th>Nº</th><th>Apellidos, nombre</th><th>Test</th><th>Observación</th><th>Perfil</th></tr></thead>
      <tbody>
        {#each group.students as s (s.num)}
          <tr>
            <td class="mono">{s.num}</td>
            <td>{s.nombre}</td>
            <td>
              {#if s.modality === 'teacher_only'}<span class="chip gris">Solo docente</span>
              {:else if status[s.num]?.test}<span class="chip ok">✓ Recibido</span>
              {:else}<span class="chip">Pendiente</span>{/if}
            </td>
            <td><a class="btn peq" class:secundario={status[s.num]?.obs} class:primario={!status[s.num]?.obs} href={`#/observacion/${id}/${s.num}`}>{status[s.num]?.obs ? 'Revisar' : 'Completar'}</a></td>
            <td>
              {#if status[s.num]?.obs || status[s.num]?.test}<a href={`#/perfil/${id}/${s.num}`}>Ver perfil</a>{:else}<span class="muted">—</span>{/if}
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>

  <div class="botonera"><button type="button" class="btn secundario peq" onclick={remove}>Borrar grupo de este equipo</button></div>
{/if}

<style>
  .pasos { margin: 0; padding-left: 22px; display: flex; flex-direction: column; gap: 8px; line-height: 1.5; }
  .pasos li::marker { color: var(--azul); font-weight: 700; }
</style>
