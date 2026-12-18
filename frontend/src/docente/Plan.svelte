<script lang="ts">
  // Plan para toda la clase: parte de la idea de que toda adaptación es útil para todo el grupo.
  //   1. Medidas de aula y cómo transformar los textos para toda la clase (recetas «de mejora», para Copilot)
  //   2. Habilidades de Copilot para crear materiales de apoyo (glosarios, pictogramas, imágenes…), para descargar
  import { db, type Group, type Teacher } from '../lib/db';
  import { dimName, type FullPack } from '../lib/content';
  import { track } from '../lib/usage';
  import { groupSummary, rankMeasures, type DimNum } from '../engine';
  import Hexagono from './Hexagono.svelte';
  import { colorDim } from './colores';
  import TarjetaIndicacion from './TarjetaIndicacion.svelte';
  import { groupProfiles, planGate, type StudentProfile } from './profiles';
  import { fechaArchivo, fechaCorta, nombreArchivo, nombreCorto } from '../lib/nombres';
  import CabeceraImpresion from './CabeceraImpresion.svelte';
  import HabilidadesCopilot from './HabilidadesCopilot.svelte';
  import ComoInstalar from './ComoInstalar.svelte';
  import { dimDeClave } from '../lib/habilidades';

  let { id, pack }: { id: string; pack: FullPack } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let rows = $state<StudentProfile[]>([]);
  let chosen = $state<DimNum[]>([]);
  let loaded = $state(false);
  let teacher = $state<Teacher | null>(null);
  db.teacher().then(t => (teacher = t ?? null));

  async function load() {
    group = (await db.groups()).find(g => g.id === id) ?? null;
    if (!group) return;
    rows = await groupProfiles(pack, group);
    loaded = true;
    const saved = await db.plan(id);
    // Propuesta inicial: las dimensiones de apoyo que necesita al menos el 20 % de la clase
    chosen = saved ?? summary.filter(s => s.ratio >= 0.2 && pack.dimensions.find(d => d.num === s.dim)?.kind === 'support').map(s => s.dim);
  }
  load();

  const profiles = $derived(rows.flatMap(r => (r.profile ? [r.profile] : [])));
  const summary = $derived(groupSummary(pack, profiles));
  const ranked = $derived(rankMeasures(summary));
  const review = $derived(rows.filter(r => r.profile && (r.profile.review.length || r.orientacion.activa)));
  const gate = $derived(planGate(group?.students.length ?? 0, rows.filter(r => r.hasObs).length));
  // Fecha de los datos: la más reciente de los tests y observaciones del grupo
  let lastData = $state<string | null>(null);
  $effect(() => {
    const g = group;
    if (!g) return;
    (async () => {
      const ds: string[] = [];
      for (const s of g.students) {
        const r = await db.result(g.id, s.num); if (r) ds.push(r.receivedAt);
        const o = await db.observation(g.id, s.num); if (o) ds.push(o.updatedAt);
      }
      lastData = ds.sort().at(-1) ?? null;
    })();
  });
  const archivo = $derived(nombreArchivo('Plan', group?.name, teacher?.centro, fechaArchivo(lastData ?? new Date())));
  const kind = (d: DimNum) => pack.dimensions.find(x => x.num === d)?.kind ?? 'support';
  const measure = (d: DimNum) => pack.class_measures?.find(m => m.dimension === d);
  // Transformaciones de textos de cada dimensión (recetas «de mejora»), primero la clave
  const mejoras = (d: DimNum) => (pack.prompts ?? []).filter(p => (p.kind ?? 'mejora') === 'mejora' && dimDeClave(p.key) === d)
    .sort((a, b) => Number(!!b.featured) - Number(!!a.featured));
  // Dimensiones que el grupo necesita: sus habilidades salen primero
  const necesita = $derived(summary.filter(s => s.need > 0).map(s => s.dim));

  async function toggle(d: DimNum) {
    const on = chosen.includes(d);
    chosen = on ? chosen.filter(x => x !== d) : [...chosen, d];
    await db.savePlan(id, $state.snapshot(chosen));
    if (!on) void track('measure_added', { stage: group?.stage, version: pack.version, ref: measure(d)?.key ?? `dim:${d}` });
  }
  function copiada(key: string) {
    void track('prompt_copied', { stage: group?.stage, version: pack.version, ref: key });
  }
  const pct = (r: number) => `${Math.round(r * 100)} %`;
</script>

{#if group === undefined || (group && !loaded)}
  <p class="muted">Cargando…</p>
{:else if group === null}
  <div class="aviso error">No se encuentra el grupo en este equipo.</div>
{:else}
  <div>
    <a class="no-print" href={`#/grupo/${id}`}>← {group.name}</a>
    <div class="botonera" style="justify-content:space-between">
      <h1>Plan para toda la clase</h1>
      {#if gate.open}<button type="button" class="btn secundario peq no-print" onclick={() => print()}>Imprimir el plan</button>{/if}
    </div>
    <span class="muted">{group.name} · basado en {profiles.length} de {group.students.length} alumnos</span>
  </div>

  <div class="aviso">Toda adaptación es útil para toda la clase. Las medidas de este plan se aplican a todo el grupo: nadie queda señalado y se benefician también quienes no tienen ninguna necesidad reconocida.</div>

  {#if !gate.open}
    <section class="panel"><h2>Falta tu observación de algún alumno</h2>
      <p style="margin:0">El plan para toda la clase estará disponible cuando hayas hecho la observación docente de todo el grupo. Llevas {gate.observados} de {gate.total}.</p>
      <div><a class="btn primario" href={`#/grupo/${id}`}>Volver al grupo</a></div></section>
  {:else}
    <CabeceraImpresion titulo="Plan para toda la clase" {archivo} filas={[
      ['Grupo', `${group.name} · ${pack.stages.find(s => s.code === group!.stage)?.name ?? group.stage}`],
      ['Basado en', `${profiles.length} de ${group.students.length} alumnos`],
      ['Datos hasta el', lastData ? fechaCorta(lastData) : '—'],
    ]} />
    <div class="dos">
      <section class="tarjeta">
        <h3>Necesidades del grupo</h3>
        <Hexagono mode="grupo" sectors={summary.map(s => ({ label: pack.dimensions.find(d => d.num === s.dim)?.short_name ?? '', kind: kind(s.dim), ratio: s.ratio }))} />
      </section>
      <div style="display:flex;flex-direction:column;gap:16px;min-width:0">
        <section class="tarjeta">
          <h3>Cómo se reparte la clase</h3>
          {#each summary as s (s.dim)}
            {@const n = profiles.length}
            <div class="fila">
              <span class="nombre"><span class="punto" style:background={colorDim(s.dim)}></span>{dimName(pack, s.dim)}</span>
              <span class="barra" role="img" aria-label={`${s.distribution[1]} sin apoyo, ${s.distribution[2]} apoyo puntual, ${s.distribution[3]} sistemático, ${s.distribution[4]} con orientación`}>
                <span style:width={`${s.distribution[2] / n * 100}%`} style:background={kind(s.dim) === 'enhancer' ? '#F6C98B' : '#9FB0EC'}></span>
                <span style:width={`${s.distribution[3] / n * 100}%`} style:background={kind(s.dim) === 'enhancer' ? '#E08600' : '#3D5AD6'}></span>
                <span style:width={`${s.distribution[4] / n * 100}%`} style:background="#252B54"></span>
              </span>
              <span class="muted cuantos">{s.need} · {pct(s.ratio)}</span>
            </div>
          {/each}
          <span class="muted" style="font-size:12px">Barra: alumnos con apoyo puntual (claro), sistemático (intenso) o con orientación (oscuro).{pack.dimensions.some(d => d.kind === 'enhancer') ? ' En ámbar, alumnos que necesitan reto.' : ''}</span>
        </section>
      </div>
    </div>

    <h2>Medidas para toda la clase</h2>
    <span class="muted" style="margin-top:-12px">Ordenadas por número de alumnos que las necesitan. Cada una dice qué hacer en el aula y cómo transformar tus textos con Copilot para todo el grupo. Añade al plan las que vayas a aplicar.</span>
    <div class="medidas">
      {#each ranked as s (s.dim)}
        {@const m = measure(s.dim)}
        {@const ms = mejoras(s.dim)}
        {@const on = chosen.includes(s.dim)}
        <article class="medida" class:on>
          <div class="botonera">
            <strong><span class="punto" style:background={colorDim(s.dim)}></span>{dimName(pack, s.dim)}</strong>
            <span class="chip" class:revisar={s.priority === 'Reto' || s.priority === 'Prioridad media'} class:gris={s.priority === 'Prioridad baja'}>{s.priority}</span>
            <span class="muted" style="margin-left:auto">Beneficia a <strong>{s.need}</strong> · {pct(s.ratio)}</span>
          </div>
          {#if m}
            <div class="bloque"><span class="etq ok">En el aula</span><span>{m.classroom}</span></div>
            {#if ms.length}
              <details class="textos no-print">
                <summary><span class="etq">Con Copilot</span> Transforma tus textos para toda la clase <span class="muted">({ms.length})</span></summary>
                <p class="muted nota-textos">Copia la orientación, abre Copilot y pega tu explicación, texto, tarea o examen: lo reescribe para todo el grupo.</p>
                <div class="lista-textos">{#each ms as pr (pr.key)}<TarjetaIndicacion prompt={pr} stage={group.stage} alCopiar={() => copiada(pr.key)} />{/each}</div>
              </details>
            {/if}
          {:else}
            <span class="muted">Medida pendiente de redactar en esta versión del contenido.</span>
          {/if}
          <button type="button" class="btn peq no-print" class:primario={on} class:secundario={!on} onclick={() => toggle(s.dim)}>{on ? '✓ En el plan de aula' : 'Añadir al plan de aula'}</button>
        </article>
      {/each}
    </div>

    {#if review.length}
      <section class="panel">
        <h2>Además, casos para revisar con orientación</h2>
        <ul style="margin:0;padding-left:20px;display:flex;flex-direction:column;gap:6px">
          {#each review as r (r.student.num)}
            <li><a href={`#/perfil/${id}/${r.student.num}`}><span class="no-print">{r.student.nombre}</span><span class="solo-print">{nombreCorto(r.student.nombre)}</span></a> · {[...(r.orientacion.activa ? ['barreras persistentes en varias áreas en las dos aplicaciones del curso'] : []),
                ...r.profile!.review.map(x => `${x.reason === 'level3' ? 'nivel 3' : x.reason === 'discrepancy' ? 'discrepancia' : 'posible nivel 4'} en ${dimName(pack, x.dim)}`)].join(', ')}</li>
          {/each}
        </ul>
      </section>
    {/if}
  {/if}

  <section class="copilot-hab">
    <div class="cab-hab">
      <h2>Materiales de apoyo con Copilot</h2>
      <p>Habilidades para que Copilot cree, a partir de tu material, recursos de refuerzo: glosarios, pictogramas, esquemas, imágenes de apoyo… No llevan ningún dato tuyo, del grupo ni del alumnado.</p>
    </div>
    <ComoInstalar />
    <HabilidadesCopilot {pack} recomendadas={gate.open ? necesita : []} />
  </section>
{/if}

<style>
  .punto { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 8px; vertical-align: 1px; }
  .dos { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; align-items: start; }
  .tarjeta { border: 1px solid var(--linea); border-radius: 14px; padding: 18px; display: flex; flex-direction: column; gap: 10px; }
  .fila { display: flex; align-items: center; gap: 10px; font-size: 13px; }
  .fila .nombre { width: 200px; flex-shrink: 0; }
  .barra { flex: 1; display: flex; height: 12px; border-radius: 4px; overflow: hidden; background: #EEF0F6; }
  .cuantos { width: 80px; text-align: right; font-size: 13px; }
  .medidas { display: grid; grid-template-columns: repeat(auto-fit, minmax(360px, 1fr)); gap: 16px; }
  .medida { border: 2px solid var(--linea); border-radius: 14px; padding: 16px 18px; display: flex; flex-direction: column; gap: 12px; align-items: flex-start; }
  .medida .botonera { width: 100%; }
  .medida.on { border-color: var(--azul); box-shadow: 0 4px 14px rgba(61,90,214,.12); }
  .bloque { display: flex; gap: 10px; align-items: flex-start; font-size: 14px; }
  .etq { font-size: 12px; font-weight: 700; padding: 3px 8px; border-radius: 6px; background: var(--bruma); color: #2A3FA8; flex-shrink: 0; }
  .etq.ok { background: var(--hoja-fondo); color: var(--hoja-osc); }
  .textos { width: 100%; font-size: 14px; }
  .textos summary { cursor: pointer; display: flex; align-items: center; gap: 8px; font-weight: 500; color: var(--marino); list-style: none; }
  .textos summary::-webkit-details-marker { display: none; }
  .textos summary::after { content: '▾'; margin-left: auto; color: var(--gris); }
  .textos[open] summary::after { content: '▴'; }
  .nota-textos { margin: 8px 0; font-size: 13px; }
  .lista-textos { display: flex; flex-direction: column; gap: 8px; }
  .copilot-hab { display: flex; flex-direction: column; gap: 14px; margin-top: 10px; padding: 22px; border-radius: 16px; background: linear-gradient(180deg, #F2F4FD, #FFF 70%); border: 1px solid #DCE2F6; }
  .cab-hab h2 { margin: 0 0 4px; }
  .cab-hab p { margin: 0; color: var(--gris); font-size: 15px; }
  @media print { .medida:not(.on) { display: none; } .copilot-hab { display: none; } }
</style>
