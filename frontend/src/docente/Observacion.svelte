<script lang="ts">
  import { db, type Group } from '../lib/db';
  import { observationItems, dimName, type FullPack } from '../lib/content';
  import { go } from '../lib/router.svelte';
  import { track } from '../lib/usage';
  import { registrarMomentoAlumno } from './profiles';
  import AvatarAlumno from './AvatarAlumno.svelte';
  import { colorDim } from './colores';
  import type { DimNum, TeacherAnswers } from '../engine';

  let { id, num, pack }: { id: string; num: number; pack: FullPack } = $props();

  let group = $state<Group | null>(null);
  let answers = $state<TeacherAnswers>({});
  let wasComplete = false;
  let guardando = $state(false);

  // El componente se recrea al cambiar de ruta ({#key} en Docente.svelte)
  // svelte-ignore state_referenced_locally
  db.groups().then(gs => (group = gs.find(g => g.id === id) ?? null));
  // svelte-ignore state_referenced_locally
  db.observation(id, num).then(o => { if (o) { answers = { ...o.answers }; wasComplete = true; } });
  // Próximo alumno sin observación (después de este, y si no, desde el principio): para hacerlas una a una
  let proximo = $state<number | null>(null);
  $effect(() => {
    const g = group;
    if (!g) return;
    (async () => {
      const sin: number[] = [];
      for (const s of g.students) if (s.num !== num && !(await db.observation(id, s.num))) sin.push(s.num);
      proximo = sin.find(n => n > num) ?? sin[0] ?? null;
    })();
  });

  const student = $derived(group?.students.find(s => s.num === num));
  const items = $derived(group ? observationItems(pack, group.stage) : []);
  const byDim = $derived(([1, 2, 3, 4, 5, 6] as DimNum[]).map(d => ({ d, items: items.filter(i => i.dimension_num === d) })).filter(x => x.items.length));
  // Lo habitual es no observar la conducta: todas empiezan en "Nunca" (la frecuencia más baja)
  const NUNCA = $derived(Math.min(...pack.frequency.map(f => f.value)) as 0 | 1 | 2 | 3);
  const valor = (key: string) => answers[key] ?? NUNCA;
  const marcadas = $derived(items.filter(i => valor(i.key) !== NUNCA).length);

  function pick(key: string, v: 0 | 1 | 2 | 3) { answers[key] = v; }

  async function validar(seguir = false) {
    if (!group || guardando) return;
    guardando = true;
    // Antes de sobrescribir, los niveles con la observación anterior quedan guardados en su momento del curso
    await registrarMomentoAlumno(pack, group, num);
    const completas: TeacherAnswers = {};
    for (const it of items) completas[it.key] = valor(it.key);
    await db.saveObservation(id, num, { answers: completas, updatedAt: new Date().toISOString() });
    if (!wasComplete) void track('observation_done', { stage: group.stage, version: pack.version });
    go(seguir && proximo !== null ? `/observacion/${id}/${proximo}` : `/grupo/${id}`);
  }
</script>

{#if group && student}
  <div>
    <a href={`#/grupo/${id}`}>← {group.name}</a>
    <div class="titular">
      <span class="retrato"><AvatarAlumno num={student.num} estado="curso" retrato /></span>
      <div><h1>Observación · {student.nombre}</h1>
    <span class="muted">{marcadas === 0 ? 'Todas en "Nunca"' : `${marcadas} de ${items.length} conductas observadas`}</span></div>
    </div>
  </div>
  <div class="aviso">Piensa en las últimas semanas de clase. Todas están marcadas de inicio en "Nunca": cambia solo las conductas que hayas observado.</div>

  {#each byDim as grp (grp.d)}
    <section class="panel dim" style:--c={colorDim(grp.d)}>
      <h2>{dimName(pack, grp.d)}</h2>
      {#each grp.items as it (it.key)}
        <fieldset class="item">
          <legend>{it.text}</legend>
          <div class="frec">
            {#each pack.frequency as f (f.value)}
              <button type="button" class="btn peq" class:primario={valor(it.key) === f.value} class:secundario={valor(it.key) !== f.value}
                aria-pressed={valor(it.key) === f.value} onclick={() => pick(it.key, f.value as 0 | 1 | 2 | 3)}>{f.label}</button>
            {/each}
          </div>
        </fieldset>
      {/each}
    </section>
  {/each}

  <div class="botonera">
    <button type="button" class="btn fuerte validar" disabled={guardando} onclick={() => validar()}>
      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>
      Validar</button>
    {#if proximo !== null}
      {@const sig = group.students.find(s => s.num === proximo)}
      <button type="button" class="btn primario validar" disabled={guardando} onclick={() => validar(true)}>
        Validar y próximo alumno
        <small class="sig">nº {proximo}{sig ? ` · ${sig.nombre.split(',')[1]?.trim() ?? sig.nombre}` : ''}</small> →</button>
    {/if}
  </div>
{:else}
  <p class="muted">Cargando…</p>
{/if}

<style>
  .sig { font-weight: 400; opacity: .85; font-size: 13px; }
  .titular { display: flex; align-items: center; gap: 14px; margin-top: 6px; }
  .retrato { width: 64px; height: 68px; flex-shrink: 0; }
  .dim { border-top: 6px solid var(--c); }
  .dim h2 { display: flex; align-items: center; gap: 10px; }
  .dim h2::before { content: ''; width: 14px; height: 14px; border-radius: 4px; background: var(--c); }
  .item { border: 0; margin: 0; padding: 12px 0; border-top: 1px solid #E0E1E8; display: flex; flex-wrap: wrap; gap: 10px 20px; align-items: center; }
  .item legend { float: left; flex: 1 1 320px; font-size: 15px; padding: 0; margin: 0; }
  .frec { display: flex; flex-wrap: wrap; gap: 8px; }
  .frec .btn { min-height: 40px; min-width: 110px; }
  .validar { min-width: 180px; }
</style>
