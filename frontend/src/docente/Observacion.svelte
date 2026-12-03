<script lang="ts">
  import { db, type Group } from '../lib/db';
  import { observationItems, dimName, type FullPack } from '../lib/content';
  import { go } from '../lib/router.svelte';
  import { track } from '../lib/usage';
  import { registrarMomentoAlumno } from './profiles';
  import type { DimNum, TeacherAnswers } from '../engine';

  let { id, num, pack }: { id: string; num: number; pack: FullPack } = $props();

  let group = $state<Group | null>(null);
  let answers = $state<TeacherAnswers>({});
  let wasComplete = false;
  // Antes del primer cambio, los niveles con la observación anterior quedan guardados en su momento del curso
  let previoRegistrado = false;

  // El componente se recrea al cambiar de ruta ({#key} en Docente.svelte)
  // svelte-ignore state_referenced_locally
  db.groups().then(gs => (group = gs.find(g => g.id === id) ?? null));
  // svelte-ignore state_referenced_locally
  db.observation(id, num).then(o => { if (o) { answers = { ...o.answers }; wasComplete = true; } });

  const student = $derived(group?.students.find(s => s.num === num));
  const items = $derived(group ? observationItems(pack, group.stage) : []);
  const byDim = $derived(([1, 2, 3, 4, 5, 6] as DimNum[]).map(d => ({ d, items: items.filter(i => i.dimension_num === d) })).filter(x => x.items.length));
  const answered = $derived(items.filter(i => answers[i.key] !== undefined).length);

  async function pick(key: string, v: 0 | 1 | 2 | 3) {
    answers[key] = v;
    if (!previoRegistrado && group) { previoRegistrado = true; await registrarMomentoAlumno(pack, group, num); }
    await db.saveObservation(id, num, { answers: $state.snapshot(answers), updatedAt: new Date().toISOString() });
    if (!wasComplete && items.every(i => answers[i.key] !== undefined)) {
      wasComplete = true;
      void track('observation_done', { stage: group?.stage, version: pack.version });
    }
  }
  const next = $derived(group?.students.find(s => s.num > num));
</script>

{#if group && student}
  <div>
    <a href={`#/grupo/${id}`}>← {group.name}</a>
    <h1>Observación · {student.nombre}</h1>
    <span class="muted">{answered} de {items.length} respondidas · se guarda automáticamente</span>
  </div>
  <div class="aviso">Piensa en las últimas semanas de clase. Marca con qué frecuencia observas cada conducta.</div>

  {#each byDim as grp (grp.d)}
    <section class="panel">
      <h2>{dimName(pack, grp.d)}</h2>
      {#each grp.items as it (it.key)}
        <fieldset class="item">
          <legend>{it.text}</legend>
          <div class="frec">
            {#each pack.frequency as f (f.value)}
              <button type="button" class="btn peq" class:primario={answers[it.key] === f.value} class:secundario={answers[it.key] !== f.value}
                aria-pressed={answers[it.key] === f.value} onclick={() => pick(it.key, f.value as 0 | 1 | 2 | 3)}>{f.label}</button>
            {/each}
          </div>
        </fieldset>
      {/each}
    </section>
  {/each}

  <div class="botonera">
    <a class="btn secundario" href={`#/grupo/${id}`}>Volver al grupo</a>
    <a class="btn primario" href={`#/perfil/${id}/${num}`}>Ver perfil</a>
    {#if next}<button type="button" class="btn fuerte" onclick={() => go(`/observacion/${id}/${next.num}`)}>Siguiente alumno →</button>{/if}
  </div>
{:else}
  <p class="muted">Cargando…</p>
{/if}

<style>
  .item { border: 0; margin: 0; padding: 12px 0; border-top: 1px solid #E0E1E8; display: flex; flex-wrap: wrap; gap: 10px 20px; align-items: center; }
  .item legend { float: left; flex: 1 1 320px; font-size: 15px; padding: 0; margin: 0; }
  .frec { display: flex; flex-wrap: wrap; gap: 8px; }
  .frec .btn { min-height: 40px; min-width: 110px; }
</style>
